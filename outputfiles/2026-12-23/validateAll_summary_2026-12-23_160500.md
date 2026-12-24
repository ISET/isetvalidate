# Full validation run

- started: 2026-12-23 21:38:23
- host: Davids-MacBook-Pro-841
- matlab: /Applications/MATLAB_R2025b.app/bin/matlab
- mode: full
- stages: rdt
- repo: isetvalidate main 1b2a52f (uncommitted changes)
- repo: isetcam main 86ebc1fd
- repo: isetbio main e22776c0c
- repo: ISETBioCSFGenerator main a8bffed
- repo: UnitTestToolbox master baa319c
- repo: ExampleTestToolbox master 89b1372
- finished: 2026-12-23 21:41:03
- run directory: /Users/dhb/Documents/MATLAB/toolboxes/isetvalidate/local/validateAll/2026-12-23_160500

| Stage | Result | Passed | Failed | Skipped | Time |
|---|---|---|---|---|---|
| ISETCam unit tests | ok | 218 | 0 | 0 | 2.7 min |
| ISETCam tutorials | ok | 43 | 0 | 1 | 3.3 min |
| ISETCam samples | ok | 130 | 0 | 7 | 10.0 min |
| ISETBio unit tests | FAILURES | 117 | 1 | 0 | 1.7 min |
| ISETBio tutorials | ok | 62 | 0 | 13 | 16.0 min |
| ISETBio samples | ok | 43 | 0 | 16 | 7.0 min |
| ISETBio RDT validations | ok | 28 | 0 | 0 | 2.7 min |
| ISETCam examples | ok | 250 | 0 | 0 | 5.3 min |
| ISETBio examples | ok | 73 | 0 | 0 | 14.4 min |
| ISETBioCSFGenerator examples | ok | 17 | 0 | 0 | 1.2 h |
| ISETBioCSFGenerator tutorials | ok | 23 | 0 | 1 | 34.4 min |

1 of 11 stages need attention.

## ISETCam unit tests: ok


Log: /Users/dhb/Documents/MATLAB/toolboxes/isetvalidate/local/validateAll/2026-12-23_160500/isetcamUnit.log

## ISETCam tutorials: ok

Runner output: /Users/dhb/Documents/MATLAB/toolboxes/isetcam/local/2026-12-23_160754_ieTutorialTest

Skipped (1):

- /Users/dhb/Documents/MATLAB/toolboxes/isetcam/tutorials/gui/t_guiISETPref.m

Log: /Users/dhb/Documents/MATLAB/toolboxes/isetvalidate/local/validateAll/2026-12-23_160500/isetcamTutorials.log

## ISETCam samples: ok

Runner output: /Users/dhb/Documents/MATLAB/toolboxes/isetcam/local/2026-12-23_161114_ieSampleTest

Skipped (7):

- /Users/dhb/Documents/MATLAB/toolboxes/isetcam/samples/data/s_daylights.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetcam/samples/development/s_sensorIRSimulation.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetcam/samples/development/s_spectraNatural.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetcam/samples/development/s_stereoFundamentals.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetcam/samples/gui/s_initFont.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetcam/samples/sensor/readrawsensor/s_Raw2ISET.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetcam/samples/sensor/s_sensorIMX490.m

Log: /Users/dhb/Documents/MATLAB/toolboxes/isetvalidate/local/validateAll/2026-12-23_160500/isetcamSamples.log

## ISETBio unit tests: FAILURES


Failed (1):

- test_mRGCMosaicPrebakedGoldenValues/testSurroundConnectivityKnownDegenerateCells

Log: /Users/dhb/Documents/MATLAB/toolboxes/isetvalidate/local/validateAll/2026-12-23_160500/isetbioUnit.log

## ISETBio tutorials: ok

Runner output: /Users/dhb/Documents/MATLAB/toolboxes/isetbio/local/2026-12-23_162255_isetbioTutorialTest

Skipped (13):

- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/tutorials/data/t_data_daylights.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/tutorials/data/t_data_rgcWatson.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/tutorials/eyemovement/underDevelopmentReplaceConeMosaicHex/t_fixationalEMConeSampling.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/tutorials/eyemovement/underDevelopmentReplaceConeMosaicHex/t_fixationalEMTimeSampling.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/tutorials/eyemovement/underDevelopmentReplaceConeMosaicHex/t_fixationalEyeMovementsToIsomerizations.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/tutorials/mrgc/t_mRGCMosaicSynthesizeAtStage1.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/tutorials/mrgc/t_mRGCMosaicSynthesizeAtStage2.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/tutorials/mrgc/t_mRGCMosaicSynthesizeAtStage3.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/tutorials/outersegment/underDevelopment_os/t_osCurrentsVsLuminanceLevel.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/tutorials/sceneEye/t_eyeDoF.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/tutorials/sceneEye/t_eyeFOV.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/tutorials/sceneEye/t_eyeFocalDistance.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/tutorials/sceneEye/t_eyeIntro.m

Log: /Users/dhb/Documents/MATLAB/toolboxes/isetvalidate/local/validateAll/2026-12-23_160500/isetbioTutorials.log

## ISETBio samples: ok

Runner output: /Users/dhb/Documents/MATLAB/toolboxes/isetbio/local/2026-12-23_163858_isetbioSampleTest

Skipped (16):

- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/samples/iset3d/s_ISET3dcmosaic.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/samples/iset3d/s_cmosaicISET3d.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/samples/library/s_mosaicLibrary.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/samples/mouse/s_mouseCones.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/samples/sceneEye/s_cropWindow.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/samples/sceneEye/s_eyeAccommodate.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/samples/sceneEye/s_eyeArizona.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/samples/sceneEye/s_eyeDiffraction.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/samples/sceneEye/s_eyeLeGrand.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/samples/sceneEye/s_eyeMovement3D.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/samples/sceneEye/s_eyeNavarro.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/samples/sceneEye/s_eyeRetinaDistance.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/samples/sceneEye/s_eyeStereo.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/samples/sceneEye/s_retinaShape.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/samples/sceneEye/s_schematicEyeModels.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/samples/sceneEye/s_vergenceAccomm.m

Log: /Users/dhb/Documents/MATLAB/toolboxes/isetvalidate/local/validateAll/2026-12-23_160500/isetbioSamples.log

## ISETBio RDT validations: ok


Log: /Users/dhb/Documents/MATLAB/toolboxes/isetvalidate/local/validateAll/2026-12-23_160500/rdt.log

## ISETCam examples: ok

Counts are files. 462 examples ran in the passing files; 1278 files have no runnable examples.

Log: /Users/dhb/Documents/MATLAB/toolboxes/isetvalidate/local/validateAll/2026-12-23_160500/isetcamExamples.log

## ISETBio examples: ok

Counts are files. 100 examples ran in the passing files; 1454 files have no runnable examples.

Log: /Users/dhb/Documents/MATLAB/toolboxes/isetvalidate/local/validateAll/2026-12-23_160500/isetbioExamples.log

## ISETBioCSFGenerator examples: ok

Counts are files. 17 examples ran in the passing files; 86 files have no runnable examples.

Log: /Users/dhb/Documents/MATLAB/toolboxes/isetvalidate/local/validateAll/2026-12-23_160500/csfgeneratorExamples.log

## ISETBioCSFGenerator tutorials: ok


Skipped (1):

- /Users/dhb/Documents/MATLAB/toolboxes/ISETBioCSFGenerator/tutorials/t_rasterAOSLO_FullBiophysicalOS.m

Log: /Users/dhb/Documents/MATLAB/toolboxes/isetvalidate/local/validateAll/2026-12-23_160500/csfgeneratorTutorials.log
