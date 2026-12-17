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
- MATLAB is `/Applications/MATLAB_R2026a.app/bin/matlab`. For long runs use
  `-nodisplay -batch` so figure windows do not take over the screen.
  `usejava('desktop')` returns false in R2026a even in the desktop; use
  `matlab.desktop.editor.isEditorAvailable` or `usejava('awt')` instead.
- `ieExamples` (ExampleTestToolbox) catches errors and does not print them. To see
  why an example failed, run the example text yourself inside a try/catch and
  print `getReport(ME)`. It also stops a file at its first failing example, so
  later examples in that file are not reached.
- Skip markers: `% ETTBSkip` inside an example block skips that block in
  `ieExamples`. `% UTTBSkip` skips a file in the old `ieValidate` tutorial runs.
  `% SkipFile` and `% SkipUnlessFull` are read only by the newer runners in
  `isetcam/validate` (`ieTutorialTest`, `isetbioTutorialTest`, and the sample
  runners).

## Open work: example and tutorial failures (status 2026-12-17)

Remove this section once the TODO list below is done.

### What was run

On 2026-12-17, in separate `-nodisplay -batch` sessions: `ieExamples('isetcam')`,
`ieExamples('isetbio')`, `ieExamples('csfgenerator')`, and
`ieValidate('csfgenerator','tutorials')`. Summaries are in
`outputfiles/2026-12-17/` and `logfiles/2026-12-17/` (untracked, not committed).

Code state at the end of the day: isetcam `tests_dhb` at `c4049c5f`, isetbio
`tests_dhb` at `36c48f07` (includes a merge of isetbio `main` through
`04a89b05`), ISETBioCSFGenerator `main` at `19ebcf2`. All pushed.

### Resolved on 2026-12-17

- ISETCam examples: the two failures (`wvfPupilFunction`, `imagehc2rgb`) were
  no-display artefacts. Fixed in isetcam `c4049c5f`.
- The second `ieContentsUpdate` example rewrote `isetbio/utility/Contents.m`
  during the example run. Marked `% ETTBSkip` in isetcam `927a8fb8`. David has
  posted an issue about `ieContentsUpdate` dropping entries for files that exist.
- `t_mRGCMosaicSynthesizeAtStage1/2/3` in isetbio are treated as a set. All three
  carry `% SkipFile` and `% UTTBSkip` in the header and `% ETTBSkip` in the
  examples block (isetbio `7ca143ac`), so no runner executes them.

### With Nicolas (handed off 2026-12-17, do not fix here)

1. `isetbio/wrappers/optics/computePSFandOTF.m` line 62 has a deliberate
   `error('trace where it came from')`, added in `eca75cdf` on 2026-12-17. It is
   on isetbio `main` and `tests_dhb`. It stops `t_spatialCSF` and everything that
   uses the same Polans optics path before any threshold is computed.
2. `Unrecognized field name "StrehlRatioOptimizedParams"` at
   `ISETBioCSFGenerator/computeFunctions/noiseFreeResponse/nreNoiseFreeMetaContrast.m`
   line 160. Hits `t_isoresponseLMplaneEllipses`, `t_spatialCSF_mRGCExamples`,
   and the sixth (mRGC) call in the `t_spatialCSF` examples block.
3. Stage tutorials: Stage 2 defaults do not run stage 2C, so Stage 3 cannot find
   `centerConnectedOverlap`. With that supplied, Stage 3 fails on
   `Unrecognized field name "zeroedPistonAndTiltZernikeCoefficients"` in
   `RGCMosaicConstructor.helper.optics.optimizedStrehlRatioPSF`.
4. A stray `options.neuronType` line with no semicolon in the Stage 1 tutorial.

### ISETBioCSFGenerator threshold mismatches

Five cases failed the 1% validation check against current ISETCam. These are the
values computed on 2026-12-17 before the isetbio merge, with the stored values
they were compared to:

| Case | Computed | Stored |
|---|---|---|
| `t_spatialCSF` examples, call 1 | 0.0393, 0.0787, 0.1459, 0.6844 | 0.0418, 0.0783, 0.1540, 0.6759 |
| `t_spatialCSF_EMExamples`, example 1 | 0.0187, 0.0347, 0.0746, 0.4078 | 0.0194, 0.0368, 0.0766, 0.4235 |
| `t_spatialCSF_TemporalFilterExamples`, example 1 | 0.0200, 0.0353, 0.0714, 0.2962 | 0.0208, 0.0370, 0.0770, 0.3300 |
| `t_spatialCSFCMosaicEyeMovementsPhotocurrent` tutorial | 0.0106, 0.0185, 0.0577, 0.2123 | 0.0108, 0.0203, 0.0613, 0.2277 |
| `t_BerkeleyAOTumblingEThreshold`, example 1 | 0.030 deg | 0.027 deg |

Each run stopped at its first mismatch, so the later validated calls in those
files have no current-code numbers yet.

The hypothesis is that these shifts come from the ISETCam image irradiance fix
(`bfed930f`, PRs #46 and #47, merged 2026-11-19). The test was to rerun with
current isetbio and ISETBioCSFGenerator against ISETCam at `663e219f`, the last
commit before PR #46, with the `computePSFandOTF` error line bypassed:

| Case | Against pre-irradiance ISETCam |
|---|---|
| `t_BerkeleyAOTumblingEThreshold` | passes validation (0.027 deg) |
| `t_spatialCSF` examples | calls 1 to 5 pass validation; call 6 hits the Strehl field bug |
| `t_spatialCSF_EMExamples` | both validated calls pass |
| `t_spatialCSF_TemporalFilterExamples` | first 6 validated calls pass; run stopped by hand before the rest |
| `t_spatialCSFCMosaicEyeMovementsPhotocurrent` | NOT RUN (run stopped by hand before reaching it) |

So every validated call that completed against pre-irradiance ISETCam passed,
and none failed. The test is incomplete for the last calls of the temporal
filter examples and for the photocurrent tutorial. The plan is to rerun all of
them against pre-irradiance ISETCam once Nicolas's fixes are in.

Note that the photocurrent tutorial was already marked broken in the 2026-07-21
run, before the irradiance change.

### How to repeat the old-ISETCam test

The scratch checkout used for this is temporary and may be gone. To recreate it:

```
git -C ../isetcam worktree prune
git -C ../isetcam worktree add --detach <somewhere>/isetcam_pre_irradiance 663e219f
```

Then, after `tbUse`, remove every path entry under the working isetcam, add
`genpath` of the old checkout, and confirm `which('oiCalculateIrradiance')`
points into it. Do not switch the branch of the working isetcam checkout.
Remove the worktree with `git -C ../isetcam worktree remove <dir>` when done.

### TODO, in order

1. Wait for Nicolas to fix items 1 to 4 above, then pull isetbio and
   ISETBioCSFGenerator.
2. Rerun `ieValidate('csfgenerator','tutorials')`. Tutorials must pass before the
   examples that call them can. Before the merge, 22 of 24 passed, 1 was broken
   (the photocurrent tutorial), and 1 was skipped
   (`t_rasterAOSLO_FullBiophysicalOS`).
3. Rerun `ieExamples('csfgenerator')` and collect the computed thresholds for
   every validated call, not just the first in each file.
4. Rerun all five threshold cases against pre-irradiance ISETCam (see above)
   with Nicolas's fixes in, to finish the test that was cut short.
5. If the old-ISETCam test passed for all five cases, update the stored
   `validationThresholds` in the ISETBioCSFGenerator tutorials to the values
   computed with current code. Recompute them after Nicolas's fixes; do not
   paste the 2026-12-17 numbers above without rerunning.
6. Rerun `ieExamples('isetbio')` and `ieExamples('isetcam')` to confirm they are
   clean. Expect the Stage tutorials to be skipped until Nicolas has them
   running as a set from a clean checkout, at which point the skip markers
   should come off.
7. Decide whether to commit `outputfiles/2026-12-17/` and
   `logfiles/2026-12-17/`.
