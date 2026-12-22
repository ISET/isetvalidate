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

## Open work: example and tutorial failures (status 2026-12-22)

Remove this section once the TODO list below is done.

### Where things stand

ISETBioCSFGenerator tutorials and examples are clean on current code, with one
validation check removed (see "Open issue" below). The isetbio and isetcam
example runs have not been repeated since 2026-12-17.

Code state: isetcam `tests_dhb` at `c4049c5f`, isetbio `tests_dhb` at `90b79103`
(includes Nicolas's fixes of 2026-12-18 to 12-20 and a merge of isetbio `main`),
ISETBioCSFGenerator `main` at `a8c5a2f`. All pushed. The pull requests from the
two `tests_dhb` branches into `main` were still open on 2026-12-21; David is
waiting for Brian Wandell to review them.

Run summaries are in `outputfiles/2026-12-17/`, `outputfiles/2026-12-21/` and the
matching `logfiles/` folders (untracked, not committed).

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

### Not verified here

- Stage tutorials (`t_mRGCMosaicSynthesizeAtStage1/2/3` in isetbio): Nicolas
  committed "Fixed mRGCTutorials Stages 1 - 3" on `tests_dhb`, but they have not
  been run here since. As of isetbio `7ca143ac` all three carried `% SkipFile`
  and `% UTTBSkip` in the header and `% ETTBSkip` in the examples block; check
  whether those markers are still there.
- The photocurrent tutorial has not been rerun since the check on its second
  call was removed. Its first call passed in two runs on 2026-12-22.

### TODO, in order

1. When Nicolas makes the photocurrent noise reproducible: pull, run the second
   call of `t_spatialCSFCMosaicEyeMovementsPhotocurrent` twice to confirm the
   thresholds repeat, then restore its `validationThresholds` with fresh values.
   Expect that the fix may also move other stored thresholds; step 2 will show
   which, and those then need updating too.
2. Rerun `ieValidate('csfgenerator','tutorials')` and
   `ieExamples('csfgenerator')` in full to confirm a clean pass on current code.
3. Rerun `ieExamples('isetbio')` and `ieExamples('isetcam')` to confirm they are
   clean. Run the Stage tutorials as a set from a clean checkout; if they work,
   take the skip markers off.
4. Follow the two `tests_dhb` pull requests through to merge.
5. Decide whether to commit the `outputfiles/` and `logfiles/` folders for
   2026-12-17 and 2026-12-21.
