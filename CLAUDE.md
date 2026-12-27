# isetvalidate: notes for Claude

## Running things here

- Set up the MATLAB path with `tbUse('isetvalidate')`. Since 2026-12-12 this also
  loads isetbio and isetcam. For ISETBioCSFGenerator work use
  `tbUse({'ISETBioCSFGenerator','isetvalidate'})`.
- The isetbio local hook (`~/Documents/MATLAB/localHookFolder/isetbioLocalHook.m`)
  only picks the RDT listing script `ieValidateRDTListAllValidationDirs` when
  isetvalidate is on the path at the time the hook runs. Loading isetbio without
  isetvalidate leaves a stale `listingScript` preference behind.
- RDT ground truth lives in Dropbox at
  `David Brainard/ISETBioValidationFiles/gradleFiles/validationFull`. The hook has
  `generateGroundTruthDataIfNotFound` true, so do not run `ieValidateRDTFullAll`
  while that folder is missing or partly synced.
- MATLAB is `/Applications/MATLAB_R2026a.app/bin/matlab` on David's M5 laptop
  (where the runs up to 2026-12-22 were done). His other laptop
  (`Davids-MacBook-Pro-841`, 64 GB RAM) has
  `/Applications/MATLAB_R2025b.app` and, since 2026-12-24, R2026b
  (`/Applications/MATLAB_R2026b.app`; the full run of 2026-12-26 used it). For long runs use
  `-nodisplay -batch` so figure windows do not take over the screen.
- To run everything unattended, use the `validate-all` skill
  (`scripts/ieValidateAllRun.sh`). It runs eleven stages, each in its own
  MATLAB, and writes a summary to `outputfiles/<date>/`.
- The RDT validations crash MATLAB R2025b under `-nodisplay`: `v_ibioRDT_oi`
  forces `generatePlots` true and draws, and MATLAB then segfaults when a later
  script draws (the log shows it during `v_ibioRDT_osLinearFilters`, which is
  not at fault). With a display (`-batch` alone) all 28 pass, so the driver runs
  the `rdt` stage that way. Not tested without a display in R2026a or R2026b.
  `usejava('desktop')` returns false in R2026a even in the desktop; use
  `matlab.desktop.editor.isEditorAvailable` or `usejava('awt')` instead.
- `ieExamples` (ExampleTestToolbox) catches errors and does not print them. To see
  why an example failed, run the example text yourself inside a try/catch and
  print `getReport(ME)`. It also stops a file at its first failing example, so
  later examples in that file are not reached.
- A `matlab -batch` run that prints all its output and then returns exit code
  1, with no error and no crash dump: suspect MATLAB's `imageViewer` app.
  `matlab -batch "imageViewer(rand(20,20,3))"` does this in R2025b and R2026b,
  with or without a display and with no toolboxes loaded; deleting figures
  afterwards does not help. Found 2026-12-26 by running `ieExamples` one
  ISETCam folder, then one file, per MATLAB process and recording each exit
  code. The one call in an example (`Demosaic`) is now commented out.
  `isetcam/gui/ieViewer.m` still calls `imageViewer`. Checked and ruled out
  along the way: `finish.m`, figure close and delete callbacks, timers, the
  parallel pool, MEX files, and caught errors.
- Skip markers: `% ETTBSkip` inside an example block skips that block in
  `ieExamples`. `% UTTBSkip` skips a file in the old `ieValidate` tutorial runs.
  `% SkipFile` and `% SkipUnlessFull` are read only by the newer runners in
  `isetcam/validate` (`ieTutorialTest`, `isetbioTutorialTest`, and the sample
  runners). Those newer runners also skip a file that has `% UTTBSkip`, in
  every mode, so a file with both `% SkipUnlessFull` and `% UTTBSkip` never
  runs.

## Open work: example and tutorial failures (status 2026-12-26)

Remove this section once the TODO list below is done.

### Where things stand

Full `validate-all` runs on 2026-12-23 (R2025b) and 2026-12-26 (R2026b), both
in full mode on the R2025b laptop, were clean in 10 of 11 stages; the
exception both times is one ISETBio unit test (see "What was run").
ISETBioCSFGenerator still has one validation check removed (see "Open issue"
below).

Code state: the isetcam and isetbio `tests_dhb` branches (isetcam `ffaf81e1`,
isetbio `a8faa8d2`, which includes Nicolas's fixes of 2026-12-18 to 12-20) are
merged into `main` and the branches are deleted. Work on `main` in all four
repositories. ISETBioCSFGenerator `main` is at `a8bffed`.

Run summaries are in `outputfiles/2026-12-17/`, `outputfiles/2026-12-21/`,
`outputfiles/2026-12-23/`, `outputfiles/2026-12-26/` and the matching `logfiles/` folders.

### What was run

- 2026-12-17: `ieExamples('isetcam')`, `ieExamples('isetbio')`,
  `ieExamples('csfgenerator')`, `ieValidate('csfgenerator','tutorials')`.
- 2026-12-21, after pulling Nicolas's fixes: the two csfgenerator runs again.
  Tutorials: 22 passed, 1 failed (photocurrent tutorial, threshold mismatch),
  1 skipped (`t_rasterAOSLO_FullBiophysicalOS`). Examples: 14 passed, 3 failed
  (threshold mismatches in the EM, temporal filter and tumbling E files).
- 2026-12-22, after updating stored thresholds: the example runner on
  `t_BerkeleyAOTumblingEThreshold`, `t_spatialCSF_EMExamples`,
  `t_spatialCSF_TemporalFilterExamples` and `t_spatialCSF_mRGCExamples`. All four
  pass, every validated call. The full csfgenerator runs were not repeated.
- 2026-12-23: the full `validate-all` run, R2025b, full mode, on isetcam
  `86ebc1fd`, isetbio `e22776c0c`, ISETBioCSFGenerator `a8bffed`. Summary in
  `outputfiles/2026-12-23/validateAll_summary_2026-12-23_160500.md`.
  - ISETCam: unit tests 218 passed; tutorials 43 passed, 1 skipped; samples 130
    passed, 7 skipped; examples 250 files, none failed.
  - ISETBio: unit tests 117 passed, 1 failed; tutorials 62 passed, 13 skipped;
    samples 43 passed, 16 skipped; examples 73 files, none failed.
  - RDT validations: 28 passed, after the stage was changed to run with a
    display (see "Running things here").
  - ISETBioCSFGenerator: examples 17 files, none failed; tutorials 23 passed, 1
    skipped (`t_rasterAOSLO_FullBiophysicalOS`).
  - The failing unit test is
    `test_mRGCMosaicPrebakedGoldenValues/testSurroundConnectivityKnownDegenerateCells`.
    It expects RGCs 156, 264, 282 and 303 to have NaN surround weights and
    finds none. Not investigated. It fails the same way in R2026b.
- 2026-12-26: the full `validate-all` run again, R2026b Update 4, full mode,
  on isetcam `86ebc1fd`, isetbio `63c1c4be2`, ISETBioCSFGenerator `bfb8374`.
  Summary in `outputfiles/2026-12-26/validateAll_summary_2026-12-26_085146.md`.
  No crashes. Every count matched the 2026-12-23 run, with the same single
  unit test failure, except ISETBio tutorials (next item).
  - The ISETBio tutorials stage was rerun after `% UTTBSkip` was removed from
    the three Stage tutorials: 65 passed, 10 skipped (62 and 13 before). The
    summary file's header shows the rerun's start time and stage list.
  - The RDT stage ran with a display, so the no-display crash is untested in
    R2026b.
  - The ISETCam examples stage returned exit code 1 after saving complete
    results, as it did on 2026-12-23. The cause was the `imageViewer` call in
    a `Demosaic` example (see "Running things here"), since commented out.
    Rerun on 2026-12-27 (R2026b) with that edit: exit code 0, 250 files, none
    failed.

### Resolved

- ISETCam examples: the two failures (`wvfPupilFunction`, `imagehc2rgb`) were
  no-display artefacts. Fixed in isetcam `c4049c5f`.
- The second `ieContentsUpdate` example rewrote `isetbio/utility/Contents.m`
  during the example run. Marked `% ETTBSkip` in isetcam `927a8fb8`. David has
  posted an issue about `ieContentsUpdate` dropping entries for files that exist.
- The deliberate `error('trace where it came from')` in
  `isetbio/wrappers/optics/computePSFandOTF.m` is commented out (Nicolas).
  `t_spatialCSF` and the tutorials on the same optics path run again.
- The `StrehlRatioOptimizedParams` field error in `nreNoiseFreeMetaContrast.m` is
  fixed (Nicolas). `t_isoresponseLMplaneEllipses`, `t_spatialCSF_mRGCExamples`
  and the sixth `t_spatialCSF` example call run.
- Stored thresholds are updated in ISETBioCSFGenerator. Nicolas updated
  `t_spatialCSF` (five calls) and `t_spatialCSF_mRGCExamples` in `ef7d441`. We
  updated the first call of the photocurrent tutorial (`6dc4660`) and the EM,
  temporal filter and tumbling E examples (`a8c5a2f`), each with a dated
  comment. The unused `validationThresholdsForZ1Z2Z3setTo0` alternates were
  deleted.

### Basis for the threshold updates

The updates assume the shifts come from the ISETCam image irradiance fix
(`bfed930f`, PRs #46 and #47, merged 2026-11-19). Evidence:

- On 2026-12-17, with ISETCam at `663e219f` (the last commit before PR #46),
  every validated call that completed passed against the old stored values:
  tumbling E, `t_spatialCSF` calls 1 to 5, both EM calls, and the first six
  temporal filter calls. The seventh temporal filter call and the photocurrent
  tutorial were never run against old ISETCam, and David decided not to finish
  that test.
- Seed test on 2026-12-21: rerunning two `t_spatialCSF` calls with rng seeds 1
  to 8 moved the thresholds by about 5 to 10% (standard deviation across seeds).
  That is as large as the shifts being explained. So the stored values are
  reproducible only because the seed is fixed, and the 1% check is a "nothing
  changed at all" check.

To repeat the old-ISETCam test, make a detached worktree:

```
git -C ../isetcam worktree prune
git -C ../isetcam worktree add --detach <somewhere>/isetcam_pre_irradiance 663e219f
```

Then, after `tbUse`, remove every path entry under the working isetcam, add
`genpath` of the old checkout, and confirm `which('oiCalculateIrradiance')`
points into it. Do not switch the branch of the working isetcam checkout.
Remove the worktree with `git -C ../isetcam worktree remove <dir>` when done.

### Open issue: photocurrent noise is not reproducible (with Nicolas)

The second validated call in `t_spatialCSFCMosaicEyeMovementsPhotocurrent`
(`'whichNoisyInstanceNre', 'Photocurrent'`) gives different thresholds on
identical runs. Two runs on 2026-12-22 gave `[0.0257 0.0530 0.1550 0.5346]` and
`[0.0196 0.0521 0.1380 0.5609]`. The first call (Gaussian noise) reproduces
exactly.

Likely cause, from reading the code and not confirmed by experiment:
`ISETBioCSFGenerator/computeFunctions/noisyInstances/nreNoisyInstancesPhotocurrentNoise.m`
calls `osAddNoise` inside a `parfor` loop, and parallel workers use their own
random streams, so the rng seed does not control the noise.

The validation check on that call was removed in `a8c5a2f`, with a comment in
the tutorial recording the old stored values. A note to Nicolas about it was
drafted on 2026-12-22 for David to send. The same information is in `ISETBioCSFGenerator/CLAUDE.md`. Do not fix
the noise code here unless David asks.

Fixing this may shift other stored validation values. Changing how the noise is
seeded can change the sequence of random draws elsewhere in a run, so calls that
pass today could fail the 1% check afterwards. That is expected and easy to mop
up (recompute and update the stored values), but plan for it.

### Stage tutorials, lattice gallery and R2027a (2026-12-22)

- Stage tutorials (`t_mRGCMosaicSynthesizeAtStage1/2/3` in isetbio): run in
  order with default arguments from a clean start (no
  `isetbio/local/rgcResources/intermediateFiles`), all three ran to completion
  in R2026a and in the R2027a prerelease. "Ran to completion" means no error;
  the output was not inspected. For the R2025b runs and the examples, see
  "Stage tutorials and their examples in R2025b" below.
- Lattice generation (which Stage 1 does by default) used to write into
  `isetbio/data/datafiles/rgc/lattices` and `.../cones/lattices`, leaving
  untracked files in the tracked tree. It now writes to
  `isetbio/local/lattices/{rgc,cones}` via `retinalattice.galleryDir` (isetbio
  `7e216e0b`). Lattices someone generated into the old folders must be moved
  by hand; there is no fallback lookup. After the move, Stage 1,
  `test_dataPaths` and a small `cMosaic` build were checked in R2026a; Stages
  2 and 3 were not rerun.
- The isetbio local hook template's fallback `validationRootDir` is now
  `isetbio/local/validation` (same commit). David's own
  `~/Documents/MATLAB/localHookFolder/isetbioLocalHook.m` was changed to
  match. Neither has been exercised since.
- R2027a prerelease is at `/Applications/MATLAB_R2027a/matlab.root/bin/matlab`.
  It removed the `GraphicsSmoothing` figure property, which broke `ieFigure`;
  that is guarded in isetcam `ffaf81e1` (not rerun in R2026a since the edit).
  The remaining R2027a items are listed in isetbio's `CLAUDE.md` under "Open
  Work: MATLAB R2027a Prerelease Glitches".

### `t_rasterAOSLO_FullBiophysicalOS` is skipped for size (2026-12-24)

Run directly with default settings in R2025b on the R2025b laptop (64 GB RAM), it did
not finish. David is writing to Nicolas about it.

- Retinal images took about 46 minutes to compute and an hour to save. The
  file (`ISETBioCSFGenerator/local/t_rasterAOSLO_FullBiophysicalOS/results/`)
  was 140 GB; each of its three image lists is about 90 GB once loaded.
- MATLAB was then killed (exit 137, no error, no crash dump) in the cone
  excitations phase, at `oiArbitrarySequence` on the background images. A
  second run started from the saved file died at the same step after 7
  minutes, with system swap climbing from 5 GB to 64 GB. So it ran out of
  memory.
- Cone excitations, photocurrents and the video were never reached.
- The tutorial now carries `% SkipFile` next to Nicolas's `% UTTBSkip`, with
  a comment giving the reason. The output folder was deleted.

### Stage tutorials and their examples in R2025b (2026-12-24 to 12-26)

Run on the R2025b laptop with `-nodisplay`, from a clean start (empty
`isetbio/local/lattices`, no `intermediateFiles`). "Ran" means no error; the
output was not inspected.

- Tutorials with default arguments (2026-12-24): all three ran, in 1.0, 0.8
  and 6.8 minutes. Stage 3 with defaults does sub-stage 3A only.
- Examples (2026-12-24 and 12-25), each call run separately and in order with
  a scratch runner, ignoring `% ETTBSkip`: 24 of 26 calls ran.
  - Stage 1: 3 of 3, about 9 minutes.
  - Stage 2: 9 of 11, about 6.7 hours. The two 7 degree mosaic calls take
    about 3.2 hours each. The two failures are immediate and look like stale
    examples: `macaqueTemporal9DegsMosaic` is not in
    `synthesizedRGCmosaicNames`, and the `VSS2024TalkTemporal9DegsMosaic`
    call loads a stage 2A mosaic file that no earlier example generates.
  - Stage 3: 12 of 12, about 2.6 hours, 1.9 of them in the 25 degree stage 3A
    call.
- Each file's examples are one `%{ %}` block, so `ieExamples` treats them as
  one example per file. They keep `% ETTBSkip`, now with a comment in each
  file giving these results; the two failing Stage 2 examples each have a
  comment above them. The examples must be run in order.
- On 2026-12-26 the three tutorials were changed from `% SkipFile` to
  `% SkipUnlessFull`. The runner sorts file paths, so they run as Stage 1,
  2, 3. With `% UTTBSkip` still present the runner skipped them, so that
  marker was removed too. They then passed through `isetbioTutorialTest` in
  full mode under R2026b, from a clean start (0.5, 0.4 and 7.4 minutes).
- Logs: `local/stageTutorials_R2025b/` and `local/stageExamples_R2025b/`
  (untracked, on the R2025b laptop only).

### Not verified here

- Nothing has been run in R2026a since Nicolas's commits of 2026-12-18 to 12-20;
  the 2026-12-23 run was R2025b and the 2026-12-26 run R2026b.

### TODO, in order

1. When Nicolas makes the photocurrent noise reproducible: pull, run the second
   call of `t_spatialCSFCMosaicEyeMovementsPhotocurrent` twice to confirm the
   thresholds repeat, then restore its `validationThresholds` with fresh values.
   Expect that the fix may also move other stored thresholds; step 2 will show
   which, and those then need updating too.
2. After step 1, rerun `validate-all` to confirm a clean pass.
3. `testSurroundConnectivityKnownDegenerateCells` failure: Nicolas is looking
   into it (David, 2026-12-24). Do not investigate it here; check that it
   passes once he has pushed a fix.
4. Work through the R2027a list in isetbio's `CLAUDE.md`, including a full run
   of the suites in R2027a.

Still open on the Stage tutorials (done otherwise, 2026-12-26):

- The two failing Stage 2 examples (probably for Nicolas).
