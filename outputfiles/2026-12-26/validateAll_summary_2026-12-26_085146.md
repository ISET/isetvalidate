# Full validation run

- started: 2026-12-26 12:40:47
- host: Davids-MBP-841
- matlab: /Applications/MATLAB_R2026b.app/bin/matlab
- mode: full
- stages: isetbioTutorials
- repo: isetvalidate main 44a5098 (uncommitted changes)
- repo: isetcam main 86ebc1fd
- repo: isetbio main 63c1c4be2 (uncommitted changes)
- repo: ISETBioCSFGenerator main bfb8374
- repo: UnitTestToolbox master baa319c
- repo: ExampleTestToolbox master 89b1372
- finished: 2026-12-26 13:00:49
- run directory: /Users/dhb/Documents/MATLAB/toolboxes/isetvalidate/local/validateAll/2026-12-26_085146

| Stage | Result | Passed | Failed | Skipped | Time |
|---|---|---|---|---|---|
| ISETCam unit tests | ok | 218 | 0 | 0 | 2.7 min |
| ISETCam tutorials | ok | 43 | 0 | 1 | 3.7 min |
| ISETCam samples | ok | 130 | 0 | 7 | 9.7 min |
| ISETBio unit tests | FAILURES | 117 | 1 | 0 | 2.3 min |
| ISETBio tutorials | ok | 65 | 0 | 10 | 20.0 min |
| ISETBio samples | ok | 43 | 0 | 16 | 7.4 min |
| ISETBio RDT validations | ok | 28 | 0 | 0 | 3.0 min |
| ISETCam examples | ok | 250 | 0 | 0 | 5.7 min |
| ISETBio examples | ok | 73 | 0 | 0 | 17.7 min |
| ISETBioCSFGenerator examples | ok | 17 | 0 | 0 | 1.1 h |
| ISETBioCSFGenerator tutorials | ok | 23 | 0 | 1 | 29.7 min |

1 of 11 stages need attention.

## ISETCam unit tests: ok


Log: /Users/dhb/Documents/MATLAB/toolboxes/isetvalidate/local/validateAll/2026-12-26_085146/isetcamUnit.log

## ISETCam tutorials: ok

Runner output: /Users/dhb/Documents/MATLAB/toolboxes/isetcam/local/2026-12-26_085446_ieTutorialTest

Skipped (1):

- /Users/dhb/Documents/MATLAB/toolboxes/isetcam/tutorials/gui/t_guiISETPref.m

Log: /Users/dhb/Documents/MATLAB/toolboxes/isetvalidate/local/validateAll/2026-12-26_085146/isetcamTutorials.log

## ISETCam samples: ok

Runner output: /Users/dhb/Documents/MATLAB/toolboxes/isetcam/local/2026-12-26_085828_ieSampleTest

Skipped (7):

- /Users/dhb/Documents/MATLAB/toolboxes/isetcam/samples/data/s_daylights.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetcam/samples/development/s_sensorIRSimulation.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetcam/samples/development/s_spectraNatural.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetcam/samples/development/s_stereoFundamentals.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetcam/samples/gui/s_initFont.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetcam/samples/sensor/readrawsensor/s_Raw2ISET.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetcam/samples/sensor/s_sensorIMX490.m

Log: /Users/dhb/Documents/MATLAB/toolboxes/isetvalidate/local/validateAll/2026-12-26_085146/isetcamSamples.log

## ISETBio unit tests: FAILURES


Failed (1):

- test_mRGCMosaicPrebakedGoldenValues/testSurroundConnectivityKnownDegenerateCells

Log: /Users/dhb/Documents/MATLAB/toolboxes/isetvalidate/local/validateAll/2026-12-26_085146/isetbioUnit.log

## ISETBio tutorials: ok

Runner output: /Users/dhb/Documents/MATLAB/toolboxes/isetbio/local/2026-12-26_124108_isetbioTutorialTest

Skipped (10):

- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/tutorials/data/t_data_daylights.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/tutorials/data/t_data_rgcWatson.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/tutorials/eyemovement/underDevelopmentReplaceConeMosaicHex/t_fixationalEMConeSampling.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/tutorials/eyemovement/underDevelopmentReplaceConeMosaicHex/t_fixationalEMTimeSampling.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/tutorials/eyemovement/underDevelopmentReplaceConeMosaicHex/t_fixationalEyeMovementsToIsomerizations.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/tutorials/outersegment/underDevelopment_os/t_osCurrentsVsLuminanceLevel.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/tutorials/sceneEye/t_eyeDoF.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/tutorials/sceneEye/t_eyeFOV.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/tutorials/sceneEye/t_eyeFocalDistance.m
- /Users/dhb/Documents/MATLAB/toolboxes/isetbio/tutorials/sceneEye/t_eyeIntro.m

Log: /Users/dhb/Documents/MATLAB/toolboxes/isetvalidate/local/validateAll/2026-12-26_085146/isetbioTutorials.log

## ISETBio samples: ok

Runner output: /Users/dhb/Documents/MATLAB/toolboxes/isetbio/local/2026-12-26_092131_isetbioSampleTest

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

Log: /Users/dhb/Documents/MATLAB/toolboxes/isetvalidate/local/validateAll/2026-12-26_085146/isetbioSamples.log

## ISETBio RDT validations: ok


Log: /Users/dhb/Documents/MATLAB/toolboxes/isetvalidate/local/validateAll/2026-12-26_085146/rdt.log

## ISETCam examples: ok

Counts are files. 462 examples ran in the passing files; 1278 files have no runnable examples.

Log: /Users/dhb/Documents/MATLAB/toolboxes/isetvalidate/local/validateAll/2026-12-26_085146/isetcamExamples.log

## ISETBio examples: ok

Counts are files. 100 examples ran in the passing files; 1454 files have no runnable examples.

Log: /Users/dhb/Documents/MATLAB/toolboxes/isetvalidate/local/validateAll/2026-12-26_085146/isetbioExamples.log

## ISETBioCSFGenerator examples: ok

Counts are files. 17 examples ran in the passing files; 86 files have no runnable examples.

Log: /Users/dhb/Documents/MATLAB/toolboxes/isetvalidate/local/validateAll/2026-12-26_085146/csfgeneratorExamples.log

## ISETBioCSFGenerator tutorials: ok


Skipped (1):

- /Users/dhb/Documents/MATLAB/toolboxes/ISETBioCSFGenerator/tutorials/t_rasterAOSLO_FullBiophysicalOS.m

Log: /Users/dhb/Documents/MATLAB/toolboxes/isetvalidate/local/validateAll/2026-12-26_085146/csfgeneratorTutorials.log
