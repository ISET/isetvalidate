---
name: validate-all
description: Run the complete unattended validation of ISETCam, ISETBio and ISETBioCSFGenerator from isetvalidate (unit tests, tutorials, samples, RDT validations, examples) and report a summary. Use when asked to run everything, do a full validation run, or check the whole suite after changes or on a new MATLAB version.
---

# Full validation run

One shell driver runs eleven stages in order, each in its own MATLAB process,
and writes a summary. Run it without stopping to ask questions. Do not fix
anything while it runs; the job is to run and report.

Every stage runs with `-nodisplay` except `rdt`, which needs a display: figure
windows appear on screen for the few minutes it runs. Without one,
`v_ibioRDT_oi` (which draws even when plots are off) makes MATLAB R2025b crash
in a later script.

## Stages

| Stage | What runs |
|---|---|
| `isetcamUnit` | `ieUnitTest` |
| `isetcamTutorials` | `ieTutorialTest('mode',mode)` |
| `isetcamSamples` | `ieSampleTest('mode',mode)` |
| `isetbioUnit` | `isetbioUnitTest(mode)` |
| `isetbioTutorials` | `isetbioTutorialTest('mode',mode)` |
| `isetbioSamples` | `isetbioSampleTest('mode',mode)` |
| `rdt` | `ieValidateRDTFullAll` |
| `isetcamExamples` | `ieExamples('isetcam')` |
| `isetbioExamples` | `ieExamples('isetbio')` |
| `csfgeneratorExamples` | `ieExamples('csfgenerator')` |
| `csfgeneratorTutorials` | `ieValidate('csfgenerator','tutorials')` |

`mode` is `full` unless the user asks for `core`. Full mode also runs files
marked `% SkipUnlessFull` and the `FullOnly` ISETBio unit tests.

## Before launching

1. Run `git status -sb` in isetvalidate, isetcam, isetbio and
   ISETBioCSFGenerator (siblings of this repository). Report uncommitted
   changes or commits that are not pushed. If the user asked for a run on
   committed code, stop and say so; otherwise carry on, since the driver
   records the state in `versions.txt`.
2. Check the RDT ground truth folder exists and is not empty:
   `~/Aguirre-Brainard Lab Dropbox/David Brainard/ISETBioValidationFiles/gradleFiles/validationFull`
   (on other machines, see `isetbioLocalHook.m`). If it is missing, leave the
   `rdt` stage out with `--stages` and say so in the report. The local hook
   regenerates ground truth that it cannot find, which would make the
   validation meaningless.
3. Do not pull any repository unless asked.

## Launch

From the isetvalidate root, in the background:

```
scripts/ieValidateAllRun.sh > local/validateAll_console.log 2>&1
```

Options: `--mode core`, `--stages "rdt isetbioUnit"`, `--timeout-hours N`
(per stage, default 48), `--run-dir DIR`. Set `MATLAB=/path/to/bin/matlab` to
choose the MATLAB version; the default is the newest `/Applications/MATLAB_R*.app`.

The whole run takes many hours. Wait for the background job to finish; do not
poll often. The console log gets one line when each stage starts and ends.
Never start a second run while one is going: the stages share preferences,
`local` folders and the parallel pool.

## Output

In `local/validateAll/<timestamp>/` (not tracked by git):

- `versions.txt`: host, MATLAB, mode, commit of each repository.
- `<stage>.log`: everything the stage printed.
- `<stage>.json`: counts and the names of failed and skipped items.
- `status.tsv`: stage, MATLAB exit code, seconds, timed out.
- `summary.md`: the summary. A copy goes to
  `outputfiles/<date>/validateAll_summary_<timestamp>.md`, which is tracked.

The stages' own machinery also writes where it always has: the ISETCam and
ISETBio runners in `<repo>/local/<timestamp>_<runner>/`, and `ieExamples` and
`ieValidate` in `outputfiles/<date>/` and `logfiles/<date>/` here.

## When it finishes

1. Read `summary.md`. Verdicts: `ok`, `FAILURES` (the stage ran, some items
   failed), `ERROR` (the stage function threw), `CRASHED` (MATLAB died),
   `TIMED OUT`, `NOT STARTED` (path setup failed).
2. For a stage that crashed, timed out or stopped early, find the file it was
   on from the end of `<stage>.log`, or from `progress.log` in the runner's
   directory. Rerun that one stage once into the same run directory:

   ```
   scripts/ieValidateAllRun.sh --run-dir local/validateAll/<timestamp> --stages "<stage>"
   ```

   If it dies again at the same place, report that and move on.
3. To see why an item failed: tutorial and sample runners record the error in
   their checkpoint (`ieTestReport(<runDir>,'List',{'failed'})`); for
   `ieExamples`, which hides errors, run the example text in a try/catch and
   print `getReport(ME)`. Do this only for a short list of failures; it is
   optional for the report.
4. Give the user the summary table, the failed items by stage, anything that
   did not run, and the path of the run directory. Say which MATLAB version
   and which commits were tested. Do not commit the output files unless asked.

## Known at the time of writing (2026-12-23)

- The validation check on the second call of
  `t_spatialCSFCMosaicEyeMovementsPhotocurrent` is removed because photocurrent
  noise is not reproducible. See `CLAUDE.md`.
- `ieExamples` stops a file at its first failing example and counts files,
  not examples.
- `ieUnitTest` has no mode argument; it always runs every ISETCam test.

## To regenerate the summary alone

```matlab
addpath(fullfile(isetvalidateRootPath,'scripts'));
ieValidateAllSummary('<run directory>');
```
