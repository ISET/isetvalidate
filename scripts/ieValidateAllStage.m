function result = ieValidateAllStage(stage,runDir,mode)
% Run one stage of the full validation run and save its result
%
% Synopsis
%    result = ieValidateAllStage(stage,runDir,[mode])
%
% Description
%    Called by ieValidateAllRun.sh, once per stage, each in its own MATLAB
%    process. Runs the stage with the machinery that already exists in
%    ISETCam, ISETBio and isetvalidate, and writes <runDir>/<stage>.json
%    with the counts and the names of what failed or was skipped. The
%    path must already be set up (tbUse) before this is called.
%
% Inputs
%    stage  - One of
%               isetcamUnit, isetcamTutorials, isetcamSamples,
%               isetbioUnit, isetbioTutorials, isetbioSamples,
%               rdt,
%               isetcamExamples, isetbioExamples, csfgeneratorExamples,
%               csfgeneratorTutorials
%    runDir - Directory for the result file
%    mode   - 'full' (default) or 'core', passed to the ISETCam and
%             ISETBio runners that take a mode
%
% See also
%    ieValidateAllRun.sh, ieValidateAllSummary

if (nargin < 3 || isempty(mode)), mode = 'full'; end

result = struct('stage',stage,'mode',mode,'state','running', ...
    'nPassed',0,'nFailed',0,'nSkipped',0, ...
    'failed',{{}},'skipped',{{}},'note','','errorReport','', ...
    'startedAt',char(datetime('now')),'finishedAt','','seconds',0);
localSave(result,runDir);

set(0,'DefaultFigureVisible','off');
stageTimer = tic;
try
    switch (stage)
        case 'isetcamUnit'
            result = localUnit(result,ieUnitTest);
        case 'isetcamTutorials'
            result = localRunner(result,ieTutorialTest('mode',mode));
        case 'isetcamSamples'
            result = localRunner(result,ieSampleTest('mode',mode));
        case 'isetbioUnit'
            result = localUnit(result,isetbioUnitTest(mode));
        case 'isetbioTutorials'
            result = localRunner(result,isetbioTutorialTest('mode',mode));
        case 'isetbioSamples'
            result = localRunner(result,isetbioSampleTest('mode',mode));
        case 'rdt'
            result = localRDT(result);
        case 'isetcamExamples'
            result = localExamples(result,ieExamples('isetcam'));
        case 'isetbioExamples'
            result = localExamples(result,ieExamples('isetbio'));
        case 'csfgeneratorExamples'
            result = localExamples(result,ieExamples('csfgenerator'));
        case 'csfgeneratorTutorials'
            result = localReport(result,ieValidate('csfgenerator','tutorials'));
        otherwise
            error('Unknown stage %s',stage);
    end
    result.state = 'completed';
catch ME
    result.state = 'error';
    result.errorReport = getReport(ME,'extended','hyperlinks','off');
    fprintf(2,'%s\n',result.errorReport);
end
result.seconds = toc(stageTimer);
result.finishedAt = char(datetime('now'));
localSave(result,runDir);

end

function localSave(result,runDir)
fid = fopen(fullfile(runDir,[result.stage '.json']),'w');
fprintf(fid,'%s',jsonencode(result,'PrettyPrint',true));
fclose(fid);
end

function result = localUnit(result,testResults)
if (isempty(testResults))
    result.note = 'No tests found';
    return;
end
failed = [testResults.Failed];
skipped = [testResults.Incomplete] & ~failed;
result.nPassed = sum([testResults.Passed]);
result.nFailed = sum(failed);
result.nSkipped = sum(skipped);
result.failed = {testResults(failed).Name};
result.skipped = {testResults(skipped).Name};
end

function result = localRunner(result,run)
status = {run.results.status};
files = {run.results.file};
isFailed = strcmp(status,'Failed');
isSkipped = strcmp(status,'Skipped');
result.nPassed = sum(strcmp(status,'Passed'));
result.nFailed = sum(isFailed);
result.nSkipped = sum(isSkipped);
result.failed = files(isFailed);
result.skipped = files(isSkipped);
result.note = sprintf('Runner output: %s',run.runDir);
nNotRun = numel(run.plannedFiles) - numel(run.results);
if (nNotRun > 0 || ~strcmp(run.state,'Completed'))
    error('Runner stopped early: state %s, %d of %d planned files have a result. See %s', ...
        run.state,numel(run.results),numel(run.plannedFiles),run.runDir);
end
end

function result = localRDT(result)
prefs = getpref('isetbio','projectSpecificPreferences');
if (~exist(prefs.alternateFullDataDir,'dir'))
    error('RDT ground truth folder not found: %s',prefs.alternateFullDataDir);
end
obj = ieValidateRDTFullAll;
summary = [obj.summaryReport{:}];
if (isempty(summary))
    result.note = 'No validation scripts were run';
    return;
end
failed = [summary.fullFailed];
names = arrayfun(@(s) strtrim(s.text{1}),summary,'UniformOutput',false);
result.nPassed = sum(~failed);
result.nFailed = sum(failed);
result.failed = names(failed);
end

function result = localExamples(result,examples)
names = examples.names(:)';
status = examples.status(:)';
result.nPassed = sum(status > 0);
result.nFailed = sum(status < 0);
result.failed = names(status < 0);
result.note = sprintf('Counts are files. %d examples ran in the passing files; %d files have no runnable examples.', ...
    sum(status(status > 0)),sum(status == 0));
end

function result = localReport(result,report)
lines = strtrim(strsplit(report,newline));
lines = lines(contains(lines,' -- '));
names = cellfun(@(s) strtrim(extractBefore(s,' -- ')),lines,'UniformOutput',false);
isBroken = contains(lines,'BROKEN');
isSkipped = contains(lines,'SKIPPED');
result.nPassed = sum(contains(lines,'OK!'));
result.nFailed = sum(isBroken);
result.nSkipped = sum(isSkipped);
result.failed = names(isBroken);
result.skipped = names(isSkipped);
end
