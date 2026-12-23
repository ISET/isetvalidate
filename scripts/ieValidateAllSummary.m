function summaryText = ieValidateAllSummary(runDir)
% Write and print the summary of a full validation run
%
% Synopsis
%    summaryText = ieValidateAllSummary(runDir)
%
% Description
%    Reads versions.txt, status.tsv and the <stage>.json files that
%    ieValidateAllRun.sh and ieValidateAllStage leave in runDir, and
%    writes runDir/summary.md. A copy goes to
%    isetvalidate/outputfiles/<date>/validateAll_summary_<run name>.md.
%    Needs only isetvalidate/scripts and isetvalidateRootPath on the path.
%
% See also
%    ieValidateAllRun.sh, ieValidateAllStage

stageOrder = {'isetcamUnit','isetcamTutorials','isetcamSamples', ...
    'isetbioUnit','isetbioTutorials','isetbioSamples','rdt', ...
    'isetcamExamples','isetbioExamples','csfgeneratorExamples', ...
    'csfgeneratorTutorials'};
stageLabels = {'ISETCam unit tests','ISETCam tutorials','ISETCam samples', ...
    'ISETBio unit tests','ISETBio tutorials','ISETBio samples','ISETBio RDT validations', ...
    'ISETCam examples','ISETBio examples','ISETBioCSFGenerator examples', ...
    'ISETBioCSFGenerator tutorials'};

% Driver status, one line per stage that was launched
status = struct('stage',{},'exitCode',{},'seconds',{},'timedOut',{});
statusFile = fullfile(runDir,'status.tsv');
if (exist(statusFile,'file'))
    fid = fopen(statusFile,'r');
    c = textscan(fid,'%s%f%f%f','Delimiter','\t');
    fclose(fid);
    for ii = 1:numel(c{1})
        status(end+1) = struct('stage',c{1}{ii},'exitCode',c{2}(ii), ...
            'seconds',c{3}(ii),'timedOut',c{4}(ii)); %#ok<AGROW>
    end
end

out = {};
out{end+1} = '# Full validation run';
out{end+1} = '';
versionsFile = fullfile(runDir,'versions.txt');
if (exist(versionsFile,'file'))
    versionLines = strsplit(strtrim(fileread(versionsFile)),newline);
    for ii = 1:numel(versionLines)
        out{end+1} = ['- ' versionLines{ii}]; %#ok<AGROW>
    end
end
out{end+1} = ['- run directory: ' runDir];
out{end+1} = '';
out{end+1} = '| Stage | Result | Passed | Failed | Skipped | Time |';
out{end+1} = '|---|---|---|---|---|---|';

details = {};
nBad = 0;
nRun = 0;
for ss = 1:numel(stageOrder)
    stage = stageOrder{ss};
    jsonFile = fullfile(runDir,[stage '.json']);
    st = status(strcmp({status.stage},stage));
    if (~exist(jsonFile,'file') && isempty(st))
        continue;
    end
    nRun = nRun + 1;

    r = [];
    if (exist(jsonFile,'file'))
        r = jsondecode(fileread(jsonFile));
    end
    if (~isempty(st))
        seconds = st(end).seconds;
    elseif (~isempty(r))
        seconds = r.seconds;
    else
        seconds = NaN;
    end

    stageDetails = {};
    if (isempty(r))
        verdict = 'NOT STARTED';
        counts = {'-','-','-'};
        stageDetails{end+1} = 'MATLAB ended before the stage began (path setup or startup failed).'; %#ok<AGROW>
    else
        counts = {num2str(r.nPassed),num2str(r.nFailed),num2str(r.nSkipped)};
        switch (r.state)
            case 'completed'
                if (r.nFailed > 0)
                    verdict = 'FAILURES';
                else
                    verdict = 'ok';
                end
            case 'error'
                verdict = 'ERROR';
                counts = {'-','-','-'};
                stageDetails{end+1} = 'The stage stopped with an error, so its counts are not available:'; %#ok<AGROW>
                stageDetails = [stageDetails, {'```'}, strsplit(strtrim(r.errorReport),newline), {'```'}]; %#ok<AGROW>
            otherwise
                counts = {'-','-','-'};
                if (~isempty(st) && st(end).timedOut)
                    verdict = 'TIMED OUT';
                    stageDetails{end+1} = 'Killed by the driver at the time limit.'; %#ok<AGROW>
                elseif (isempty(st))
                    verdict = 'RUNNING';
                else
                    verdict = 'CRASHED';
                    stageDetails{end+1} = sprintf('MATLAB exited (code %d) before the stage finished.',st(end).exitCode); %#ok<AGROW>
                end
        end
        if (~isempty(r.note))
            stageDetails{end+1} = r.note; %#ok<AGROW>
        end
        stageDetails = [stageDetails, localList('Failed',r.failed), localList('Skipped',r.skipped)]; %#ok<AGROW>
    end
    if (~strcmp(verdict,'ok'))
        nBad = nBad + 1;
    end

    out{end+1} = sprintf('| %s | %s | %s | %s | %s | %s |',stageLabels{ss},verdict, ...
        counts{1},counts{2},counts{3},localDuration(seconds)); %#ok<AGROW>
    details = [details, {'',['## ' stageLabels{ss} ': ' verdict],''}, stageDetails, ...
        {'',['Log: ' fullfile(runDir,[stage '.log'])]}]; %#ok<AGROW>
end

out{end+1} = '';
if (nRun == 0)
    out{end+1} = 'No stage results found.';
elseif (nBad == 0)
    out{end+1} = sprintf('All %d stages ran with no failures.',nRun);
else
    out{end+1} = sprintf('%d of %d stages need attention.',nBad,nRun);
end
out = [out, details];

summaryText = strjoin(out,newline);
summaryFile = fullfile(runDir,'summary.md');
localWrite(summaryFile,summaryText);

[~,runName] = fileparts(runDir);
outputDir = fullfile(isetvalidateRootPath,'outputfiles',char(datetime('now','Format','yyyy-MM-dd')));
if (~exist(outputDir,'dir'))
    mkdir(outputDir);
end
localWrite(fullfile(outputDir,['validateAll_summary_' runName '.md']),summaryText);

if (nargout == 0)
    fprintf('%s\n',summaryText);
    clear summaryText
end

end

function lines = localList(label,names)
if (isempty(names))
    lines = {};
    return;
end
names = cellstr(names);
lines = [{'',sprintf('%s (%d):',label,numel(names)),''}, ...
    cellfun(@(s) ['- ' s],names(:)','UniformOutput',false)];
end

function str = localDuration(seconds)
if (isnan(seconds))
    str = '-';
elseif (seconds < 60)
    str = sprintf('%d s',round(seconds));
elseif (seconds < 3600)
    str = sprintf('%.1f min',seconds/60);
else
    str = sprintf('%.1f h',seconds/3600);
end
end

function localWrite(fileName,fileText)
fid = fopen(fileName,'w');
fprintf(fid,'%s\n',fileText);
fclose(fid);
end
