#!/bin/bash
#
# Run every validation stage for ISETCam, ISETBio and ISETBioCSFGenerator,
# each in its own MATLAB process, and write a summary.
#
# Usage:
#   scripts/ieValidateAllRun.sh [--mode full|core] [--stages "s1 s2 ..."]
#                               [--timeout-hours N] [--run-dir DIR]
#
#   --mode           Passed to the ISETCam and ISETBio runners. Default full.
#   --stages         Subset of stages to run, in the order given. Default all.
#   --timeout-hours  Kill a stage that runs longer than this. Default 48.
#   --run-dir        Where to write. Default local/validateAll/<timestamp>.
#                    Give an existing run directory to rerun some stages in
#                    place; the summary then covers every stage with a result
#                    in that directory.
#
# Set MATLAB to the matlab executable to override the default, which is the
# newest /Applications/MATLAB_R*.app.
#
# Output, in the run directory:
#   versions.txt    host, MATLAB, and the commit of each repository
#   <stage>.log     everything the stage printed
#   <stage>.json    counts and names of failed and skipped items
#   status.tsv      stage, MATLAB exit code, seconds, timed out (0/1)
#   summary.md      the summary, also copied to outputfiles/<date>/
#
# See also ieValidateAllStage.m, ieValidateAllSummary.m and
# .github/skills/validate-all/SKILL.md.

ALL_STAGES="isetcamUnit isetcamTutorials isetcamSamples \
isetbioUnit isetbioTutorials isetbioSamples \
rdt \
isetcamExamples isetbioExamples csfgeneratorExamples \
csfgeneratorTutorials"

MODE=full
STAGES="$ALL_STAGES"
TIMEOUT_HOURS=48
RUN_DIR=""

while [ $# -gt 0 ]; do
    case "$1" in
        --mode) MODE="$2"; shift 2 ;;
        --stages) STAGES="$2"; shift 2 ;;
        --timeout-hours) TIMEOUT_HOURS="$2"; shift 2 ;;
        --run-dir) RUN_DIR="$2"; shift 2 ;;
        *) echo "Unknown argument: $1" >&2; exit 2 ;;
    esac
done

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TOOLBOX_DIR="$(dirname "$REPO_DIR")"

if [ -z "$MATLAB" ]; then
    MATLAB="$(ls -d /Applications/MATLAB_R*.app 2>/dev/null | sort | tail -1)/bin/matlab"
fi
if [ ! -x "$MATLAB" ]; then
    echo "MATLAB executable not found: $MATLAB" >&2
    exit 2
fi

STAMP="$(date +%Y-%m-%d_%H%M%S)"
if [ -z "$RUN_DIR" ]; then
    RUN_DIR="$REPO_DIR/local/validateAll/$STAMP"
fi
mkdir -p "$RUN_DIR" || exit 2
RUN_DIR="$(cd "$RUN_DIR" && pwd)"

{
    echo "started: $(date '+%Y-%m-%d %H:%M:%S')"
    echo "host: $(hostname -s)"
    echo "matlab: $MATLAB"
    echo "mode: $MODE"
    echo "stages: $(echo $STAGES)"
    for repo in isetvalidate isetcam isetbio ISETBioCSFGenerator UnitTestToolbox ExampleTestToolbox; do
        dir="$TOOLBOX_DIR/$repo"
        if [ -d "$dir/.git" ]; then
            dirty=""
            [ -n "$(git -C "$dir" status --porcelain 2>/dev/null)" ] && dirty=" (uncommitted changes)"
            echo "repo: $repo $(git -C "$dir" rev-parse --abbrev-ref HEAD) $(git -C "$dir" rev-parse --short HEAD)$dirty"
        else
            echo "repo: $repo not found at $dir"
        fi
    done
} > "$RUN_DIR/versions.txt"
cat "$RUN_DIR/versions.txt"

TIMEOUT_SECONDS=$(( TIMEOUT_HOURS * 3600 ))

for stage in $STAGES; do
    case "$stage" in
        csfgenerator*) setup="tbUse({'ISETBioCSFGenerator','isetvalidate'});" ;;
        *) setup="tbUse('isetvalidate');" ;;
    esac
    command="$setup ieValidateAllStage('$stage','$RUN_DIR','$MODE');"

    # v_ibioRDT_oi draws even when plots are off, and that crashes a later
    # script in R2025b when MATLAB has no display. So rdt runs with one.
    case "$stage" in
        rdt) displayFlag="" ;;
        *) displayFlag="-nodisplay" ;;
    esac

    echo "[$(date '+%Y-%m-%d %H:%M:%S')] start $stage"
    rm -f "$RUN_DIR/$stage.json"
    startSeconds=$(date +%s)
    "$MATLAB" $displayFlag -batch "$command" < /dev/null > "$RUN_DIR/$stage.log" 2>&1 &
    pid=$!

    timedOut=0
    while kill -0 "$pid" 2>/dev/null; do
        sleep 20
        if [ $(( $(date +%s) - startSeconds )) -gt "$TIMEOUT_SECONDS" ]; then
            timedOut=1
            pkill -9 -P "$pid" 2>/dev/null
            kill -9 "$pid" 2>/dev/null
            break
        fi
    done
    wait "$pid" 2>/dev/null
    exitCode=$?
    seconds=$(( $(date +%s) - startSeconds ))

    # Keep one line per stage, the latest
    if [ -f "$RUN_DIR/status.tsv" ]; then
        grep -v "^$stage	" "$RUN_DIR/status.tsv" > "$RUN_DIR/status.tsv.tmp"
        mv "$RUN_DIR/status.tsv.tmp" "$RUN_DIR/status.tsv"
    fi
    printf '%s\t%s\t%s\t%s\n' "$stage" "$exitCode" "$seconds" "$timedOut" >> "$RUN_DIR/status.tsv"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] end   $stage (exit $exitCode, $seconds s, timed out $timedOut)"
done

echo "finished: $(date '+%Y-%m-%d %H:%M:%S')" >> "$RUN_DIR/versions.txt"

"$MATLAB" -nodisplay -batch "addpath('$REPO_DIR/scripts'); addpath('$REPO_DIR'); ieValidateAllSummary('$RUN_DIR');" \
    < /dev/null > "$RUN_DIR/summary.log" 2>&1
if [ -f "$RUN_DIR/summary.md" ]; then
    cat "$RUN_DIR/summary.md"
else
    echo "Summary was not written. See $RUN_DIR/summary.log" >&2
    exit 1
fi
