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

Code state: the isetcam and isetbio `tests_dhb` branches (isetcam `ffaf81e1`,
isetbio `a8faa8d2`, which includes Nicolas's fixes of 2026-12-18 to 12-20) are
merged into `main` and the branches are deleted. Work on `main` in all four
repositories. ISETBioCSFGenerator `main` is at `a8bffed`.

Run summaries are in `outputfiles/2026-12-17/`, `outputfiles/2026-12-21/` and the
matching `logfiles/` folders (committed 2026-12-22).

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

### Stage tutorials, lattice gallery and R2027a (2026-12-22)

- Stage tutorials (`t_mRGCMosaicSynthesizeAtStage1/2/3` in isetbio): run in
  order with default arguments from a clean start (no
  `isetbio/local/rgcResources/intermediateFiles`), all three ran to completion
  in R2026a and in the R2027a prerelease. "Ran to completion" means no error;
  the output was not inspected. Their examples were not run. All three still
  carry `% SkipFile` and `% UTTBSkip` in the header and `% ETTBSkip` in the
  examples, so no runner executes them.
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

### Not verified here

- The photocurrent tutorial has not been rerun since the check on its second
  call was removed. Its first call passed in two runs on 2026-12-22.
- The isetbio and isetcam test suites and example runs, and the RDT full
  validation, have not been run since Nicolas's commits of 2026-12-18 to 12-20
  or since the 2026-12-22 changes above.

### TODO, in order

1. When Nicolas makes the photocurrent noise reproducible: pull, run the second
   call of `t_spatialCSFCMosaicEyeMovementsPhotocurrent` twice to confirm the
   thresholds repeat, then restore its `validationThresholds` with fresh values.
   Expect that the fix may also move other stored thresholds; step 2 will show
   which, and those then need updating too.
2. Rerun `ieValidate('csfgenerator','tutorials')` and
   `ieExamples('csfgenerator')` in full to confirm a clean pass on current code.
3. Rerun `ieExamples('isetbio')` and `ieExamples('isetcam')`, the isetbio and
   isetcam test suites, and `ieValidateRDTFullAll`, to confirm they are clean.
4. Work through the R2027a list in isetbio's `CLAUDE.md`, including a full run
   of the suites in R2027a.

Deferred (David, 2026-12-23: come back to this, not in the first pass):

- Stage tutorials: run their examples in order. Once they are OK, change the
  three from `% SkipFile` to `% SkipUnlessFull` as a set, so they run only in
  full mode. Decide then what to do with their `% UTTBSkip` and `% ETTBSkip`
  markers.
