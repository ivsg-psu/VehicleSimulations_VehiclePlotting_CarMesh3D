% script_test_fcn_CarMesh3D_processReport.m
% Tests fcn_CarMesh3D_processReport
% The report of a vehicle folder's process state, as text (layer 3 of the
% process design, its sections 6.6 and 6.8). The tests show: every step
% and gate appears once, in order, with the state word, the reason,
% "open" and "held" exactly as fcn_CarMesh3D_processDecide gives them;
% the text for a state equals the text for the folder the state came
% from, apart from the first line and the notices; a finding and a
% notice both appear under "Needs attention" and are labelled apart; a
% fact that is not known appears under "Not known" and the report does
% not stop; depth 'quick' prints no state word; the evidence adds lines
% and removes none; nothing is written; and the same folder gives the
% same text twice. Everything is done on demo copies of the Fit in a new
% folder under tempdir, never on a real vehicle's folder; the folder is
% left there and its path is printed.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processReport
%   % * First write (drafted with Claude)
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processReport
%   % * Case 20008 (drafted with Claude; provisional, open question
%   %   % Q180): a stage-1 mesh made before its inputs changed is one
%   %   % line under the notices, and changes nothing else in the report

% TO-DO:
%
% (none)

%% Set up the workspace
close all;

% For automatic testing only: two demo copies of the Fit in a new folder
% under tempdir, and what must be the same at the end
vehicleID = '2009_Honda_Fit_Sport';
pathBefore = path;
cleanupPath = onCleanup(@() path(pathBefore));
numFiguresBefore = numel(findall(groot, 'Type', 'figure'));
numTimersBefore = numel(timerfindall);
testRoot = [tempname '_CarMesh3D_processReport'];
mkdir(testRoot);
fprintf(1, 'The test folders are under: %s\n', testRoot);
fprintf(1, 'Making two demo copies of the vehicle (a few seconds)...\n');
demoFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=testRoot, FigNum=-1);
demoFolder = demoFiles.Folder;
realFolder = demoFiles.SourceFolder;
secondFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=fullfile(testRoot, 'noStage1'), FigNum=-1);
secondFolder = secondFiles.Folder;
% (the copies are inside the test folder, and are not the vehicle's own folder)
canonicalRoot = lower(char(java.io.File(testRoot).getCanonicalPath()));
assert(startsWith(lower(demoFolder), canonicalRoot) && ~strcmpi(demoFolder, realFolder));
assert(startsWith(lower(secondFolder), canonicalRoot) && ~strcmpi(secondFolder, realFolder) && ~strcmpi(secondFolder, demoFolder));
fprintf(1, 'Reading every file of the real vehicle''s folder, to show at the end that none changed (a few seconds)...\n');
realBefore = fcn_INTERNAL_snapshot(realFolder);
asideFolder = fullfile(testRoot, 'movedAside');   % (files moved out of a copy go here: nothing is deleted)
mkdir(asideFolder);
tables = fcn_CarMesh3D_processSteps;
% (the state words of the design file's section 6.3, as whole words)
stateWords = {'cannotStart', 'notDone', 'done', 'outOfDate', 'notChecked', 'passed', 'failed', 'stale', 'implied'};
stateWordPattern = ['(?<![A-Za-z])(' strjoin(stateWords, '|') ')(?![A-Za-z])'];

%% DEMO case: the report of a vehicle's folder, as text
figNum = 10001;
titleString = sprintf('DEMO case: the report of a vehicle''s folder, as text');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% For automatic testing only: every file of the test folder, before
before = fcn_INTERNAL_snapshot(testRoot);
fprintf(1, 'The report of the folder (it loads the meshes and runs both gate checks: about 15 to 30 s)...\n');
firstTimer = tic;

% folder: the vehicle's folder (here a demo copy of the Fit)
reportText = fcn_CarMesh3D_processReport(demoFolder);

secondsFirst = toc(firstTimer);
after = fcn_INTERNAL_snapshot(testRoot);
fprintf(1, 'A full report of the Fit, the first in this session: %.1f s\n', secondsFirst);

% Check variable types and sizes: one row of text, of several lines
assert(ischar(reportText) && isrow(reportText));
reportLines = strsplit(reportText, newline, 'CollapseDelimiters', false);
assert(numel(reportLines) > 25 && reportText(end) ~= newline);

% Check variable values
% (the function wrote nothing, anywhere in the test folder)
assert(isempty(fcn_INTERNAL_changedFiles(before, after)), 'The report changed a file.');
% (the first line names the folder)
assert(contains(lower(reportLines{1}), lower(vehicleID)) && startsWith(reportLines{1}, 'Process report of the folder '));
% (every step, 0 to 7, and every gate, 1 to 6, once and in order, each
% gate after its own step and before the next step)
[stepNumbers, stepAt] = fcn_INTERNAL_numbered(reportLines, '^step (\d+) ');
[gateNumbers, gateAt] = fcn_INTERNAL_numbered(reportLines, '^  gate (\d+) ');
assert(isequal(stepNumbers, 0:7), 'steps printed: %s', mat2str(stepNumbers));
assert(isequal(gateNumbers, 1:6), 'gates printed: %s', mat2str(gateNumbers));
for ithGate = 1:6
    assert(gateAt(ithGate) > stepAt(ithGate + 1) && gateAt(ithGate) < stepAt(ithGate + 2));
end
% (the blocks, in order)
blockAt = cellfun(@(start) find(startsWith(reportLines, start), 1), {'Kind of folder: ', 'Class: ', 'Needs attention', '  Findings (', '  Notices (', ...
    'The ladder', 'You are here: ', 'Not known'}, 'UniformOutput', false);
assert(~any(cellfun(@isempty, blockAt)) && issorted([blockAt{:}], 'strictascend'));
assert(blockAt{6} < stepAt(1) && stepAt(end) < blockAt{7});
assert(nnz(~cellfun(@isempty, regexp(reportLines, '^\d+ of 6 checks passed$', 'once'))) == 1);

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% DEMO case: the report of a state, printed in the command window
figNum = 10002;
titleString = sprintf('DEMO case: the report of a state, printed in the command window');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% For automatic testing only: the state of the same folder, worked out
% here by the three functions the report calls
fprintf(1, 'The facts of the folder (about 15 s)...\n');
facts = fcn_CarMesh3D_processGather(demoFolder, Depth='full');
[folderClass, findings] = fcn_CarMesh3D_processClassify(facts, Tables=tables);
state = fcn_CarMesh3D_processDecide(facts, folderClass, findings, Tables=tables);

% state: the state of a folder, as fcn_CarMesh3D_processDecide returns
% it. With no output asked for, the report is printed.
fcn_CarMesh3D_processReport(state);

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the text for a state is the text for its folder, apart from the first line and the notices
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: a state against the folder it came from\n', figNum);
stateText = fcn_CarMesh3D_processReport(state);
stateLines = strsplit(stateText, newline, 'CollapseDelimiters', false);
assert(isequal(fcn_INTERNAL_withoutHealth(stateLines), fcn_INTERNAL_withoutHealth(reportLines)), 'The two texts differ outside the notices.');
% (the state's report says that no file and no journal was read)
assert(contains(stateLines{1}, 'No file was read') && ~contains(stateText, demoFolder));
noticeLinesOfState = fcn_INTERNAL_healthBlock(stateLines);
assert(isscalar(noticeLinesOfState) && contains(noticeLinesOfState{1}, 'not looked for') && contains(noticeLinesOfState{1}, 'journal'));
% (printed with no output asked for: the same text; with an output: nothing printed)
printed = evalc('fcn_CarMesh3D_processReport(state);');
assert(strcmp(printed, [stateText newline]));
printed = evalc('quietText = fcn_CarMesh3D_processReport(state);');
assert(isempty(printed) && strcmp(quietText, stateText));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: every word of the ladder is the state's own
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: the state words, reasons, open and held, as decide gives them\n', figNum);
assert(strcmp(reportLines{blockAt{1}}, ['Kind of folder: ' state.Kind]) && strcmp(reportLines{blockAt{2}}, ['Class: ' state.Class]));
allSteps = [state.Import, state.Steps];
for ithStep = 1:numel(allSteps)
    stepLine = reportLines{stepAt(ithStep)};
    wordPrinted = regexp(stepLine, stateWordPattern, 'match');
    if isempty(allSteps(ithStep).State)
        assert(isempty(wordPrinted) && contains(stepLine, '(no state)'));
    else
        assert(isequal(wordPrinted, {allSteps(ithStep).State}), 'step line: %s', stepLine);
    end
    assert(contains(stepLine, allSteps(ithStep).Name));
    % (the ladder's own word, decide's FlagOpen: never "may run")
    assert(endsWith(stepLine, ' open on the ladder') && endsWith(stepLine, ' not open on the ladder') == ~allSteps(ithStep).FlagOpen);
    % (the reason, exactly, on the next line)
    assert(strcmp(strtrim(reportLines{stepAt(ithStep) + 1}), allSteps(ithStep).Reason));
end
for ithGate = 1:numel(state.Gates)
    gateLine = reportLines{gateAt(ithGate)};
    wordPrinted = regexp(gateLine, stateWordPattern, 'match');
    if isempty(state.Gates(ithGate).State)
        assert(isempty(wordPrinted) && contains(gateLine, '(no state)'));
    else
        assert(isequal(wordPrinted, {state.Gates(ithGate).State}), 'gate line: %s', gateLine);
    end
    assert(contains(gateLine, state.Gates(ithGate).Question));
    if state.Gates(ithGate).FlagHeld
        assert(endsWith(gateLine, sprintf('held by gate %d', state.Gates(ithGate).HeldBy)));
    else
        assert(~contains(gateLine, 'held by'));
    end
    assert(strcmp(strtrim(reportLines{gateAt(ithGate) + 1}), state.Gates(ithGate).Reason));
end
% (whether an action may run is fcn_CarMesh3D_processAllowed's answer,
% printed apart from the ladder's word, under the step or gate it is of:
% kind, number, action key, mode, target)
askList = {'step', 0, 'importModel', '', []; 'step', 1, 'saveLabelEdits', 'markCovers', []; 'step', 2, 'saveFaceFlips', '', []; ...
    'step', 3, 'build', '', []; 'step', 4, 'saveLabelEdits', 'nameLamps', []; 'step', 5, 'saveLampFunctions', '', []; ...
    'step', 6, 'saveReviewAnswers', '', []; 'step', 6, 'approveReview', '', []; 'step', 7, 'commit', '', []; ...
    'gate', 1, 'answerGate', '', 1; 'gate', 2, 'answerGate', '', 2};
itemAt = sort([stepAt, gateAt, blockAt{7}]);
yesNo = {'no', 'yes'};
for ithAsk = 1:size(askList, 1)
    [flagAllowed, reason] = fcn_CarMesh3D_processAllowed(state, askList{ithAsk, 3}, Tables=tables, Target=askList{ithAsk, 5}, Mode=askList{ithAsk, 4});
    modeText = '';
    if ~isempty(askList{ithAsk, 4})
        modeText = sprintf(' (%s)', askList{ithAsk, 4});
    end
    expectedLine = sprintf('may run now: %s%s: %s. %s', askList{ithAsk, 3}, modeText, yesNo{flagAllowed + 1}, reason);
    if strcmp(askList{ithAsk, 1}, 'step')
        startAt = stepAt(askList{ithAsk, 2} + 1);
    else
        startAt = gateAt(askList{ithAsk, 2});
    end
    endAt = itemAt(find(itemAt > startAt, 1));
    assert(nnz(strcmp(strtrim(reportLines(startAt + 1:endAt - 1)), expectedLine)) == 1, 'Not printed once under its %s %d: %s', ...
        askList{ithAsk, 1}, askList{ithAsk, 2}, expectedLine);
end
% (every such line is inside the ladder, and no step's own line says "may run")
mayRunAt = find(startsWith(strtrim(reportLines), 'may run now: '));
assert(numel(mayRunAt) >= size(askList, 1) && all(mayRunAt > blockAt{6} & mayRunAt < blockAt{7}) && ~any(contains(reportLines(stepAt), 'may run')));
fprintf(1, 'A build may run now on this copy: %d (the folder''s kind is %s)\n', fcn_CarMesh3D_processAllowed(state, 'build', Tables=tables), state.Kind);
% (you are here, the next thing, the count)
hereLine = reportLines{blockAt{7}};
if isempty(state.YouAreHere.Kind)
    assert(contains(hereLine, 'nowhere'));
else
    assert(startsWith(hereLine, sprintf('You are here: %s %d', state.YouAreHere.Kind, state.YouAreHere.Number)));
end
% (the next thing to do, in decide's own words, on the line after)
assert(strcmp(reportLines{blockAt{7} + 1}, state.Next));
assert(any(strcmp(reportLines, sprintf('%d of 6 checks passed', state.NumPassed))));
% (every finding of the state, by its code and text, in the findings' part)
findingsPart = reportLines(blockAt{4} + 1:blockAt{5} - 1);
if isempty(state.Findings)
    assert(isequal(findingsPart, {'    none'}));
end
for ithFinding = 1:numel(state.Findings)
    assert(any(strcmp(findingsPart, sprintf('    finding %s: %s', state.Findings(ithFinding).Code, state.Findings(ithFinding).Text))));
end
% (every fact the state lists as not known, under "Not known")
notKnownPart = reportLines(blockAt{8} + 1:end);
for ithFact = 1:numel(state.NotKnown)
    assert(any(contains(notKnownPart, state.NotKnown{ithFact})), 'Not under "Not known": %s', state.NotKnown{ithFact});
end
% (the notices' part holds exactly the notices of the health check)
[notices, healthInfo] = fcn_CarMesh3D_processHealth(demoFolder);
noticesPart = fcn_INTERNAL_healthBlock(reportLines);
assert(nnz(startsWith(noticesPart, '    notice ')) == numel(notices));
if isempty(notices)
    assert(strcmp(noticesPart{1}, '    none'));
end
% (the files the health check could not compare with the journal are
% said in one line, so that "none" does not read as "all is well": on a
% fresh copy of the Fit, whose journal has no fingerprint, both files)
notComparedLines = noticesPart(contains(noticesPart, 'could not be compared with the journal'));
assert(size(healthInfo.FilesNotComparable, 1) == 2 && isscalar(notComparedLines));
assert(startsWith(notComparedLines{1}, '    2 file(s) could not be compared with the journal: ') && all(cellfun(@(name) contains(notComparedLines{1}, name), ...
    healthInfo.FilesNotComparable(:, 1))) && contains(notComparedLines{1}, 'no line with a fingerprint'));
fprintf(1, 'The copy of the Fit: class %s, %d finding(s), %d notice(s), %d fact(s) not known, %d of 6 passed\n', state.Class, numel(state.Findings), ...
    numel(notices), numel(state.NotKnown), state.NumPassed);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a state with fields missing is printed as far as it goes, with no error
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: a state of another shape\n', figNum);
smallState = struct('Steps', struct('Name', {'One', 'Two'}, 'State', {'done', ''}), 'Gates', struct('Question', {'Is it so?'}, 'State', {'stale'}));
smallText = fcn_CarMesh3D_processReport(smallState);
smallLines = strsplit(smallText, newline, 'CollapseDelimiters', false);
assert(contains(smallText, '(the state does not say)') && nnz(startsWith(smallLines, 'step ')) == 2 && nnz(startsWith(smallLines, '  gate ')) == 1);
assert(any(contains(smallLines, 'step 2') & contains(smallLines, '(no state)')) && any(contains(smallLines, 'gate 1') & contains(smallLines, 'stale')));
% (a set-aside copy has no ladder: the report says only that)
asideState = state;
asideState.Kind = 'setAside';
asideText = fcn_CarMesh3D_processReport(asideState);
assert(contains(asideText, 'set aside') && isempty(regexp(asideText, '(^|\n)step \d', 'once')) && ~contains(asideText, 'The ladder'));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a finding and a notice under "Needs attention", labelled apart; a fact that is not known
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: a copy with no stage-1 cache\n', figNum);
% (the second copy's stage-1 cache is moved out of it, inside the test
% folder: the covers of the labels are then not known, and the missing
% cache is a finding of the repair table)
cacheFile = fullfile(secondFolder, 'cache', 'stage1_mesh.mat');
assert(isfile(cacheFile), 'The Fit has no stage-1 cache: this test needs one.');
movefile(cacheFile, fullfile(asideFolder, 'stage1_mesh.mat'));
% (and a notice is made: the label edits are saved through their layer-1
% writer, which writes a journal line with the fingerprint, and then
% changed behind the journal's back, by a load and a save in the copy)
secondEdits = fcn_CarMesh3D_recordLabelEdits(secondFolder);
[~, secondWrite] = fcn_CarMesh3D_recordLabelEdits(secondFolder, Edits=secondEdits(1:end-1), Who='theTest');
assert(secondWrite.FlagWritten && secondWrite.FlagJournalWritten);
secondEditsFile = fullfile(secondFolder, sprintf('labelEdits_%s.mat', vehicleID));
saved = load(secondEditsFile, 'labelEditsAfterSimplify');
labelEditsAfterSimplify = saved.labelEditsAfterSimplify(1:end-1);
save(secondEditsFile, 'labelEditsAfterSimplify');
secondNotices = fcn_CarMesh3D_processHealth(secondFolder);
assert(isscalar(secondNotices) && strcmp(secondNotices.Code, 'ON02'), 'The second copy does not give the one notice this test needs.');
fprintf(1, 'The report of the second copy (about 15 s)...\n');
secondText = fcn_CarMesh3D_processReport(secondFolder);   % (it must not stop with an error)
secondLines = strsplit(secondText, newline, 'CollapseDelimiters', false);
attentionAt = find(strcmp(secondLines, 'Needs attention'), 1);
findingsAt = find(startsWith(secondLines, '  Findings ('), 1);
noticesAt = find(startsWith(secondLines, '  Notices ('), 1);
ladderAt = find(strcmp(secondLines, 'The ladder'), 1);
findingAt = find(startsWith(secondLines, '    finding '));
noticeAt = find(startsWith(secondLines, '    notice '));
assert(~isempty(findingAt), 'No finding is printed for a copy with no stage-1 cache.');
assert(numel(noticeAt) == numel(secondNotices));
% ("Needs attention" comes before the ladder; the findings in their part,
% the notices in theirs)
assert(attentionAt < findingsAt && all(findingAt > findingsAt & findingAt < noticesAt) && all(noticeAt > noticesAt & noticeAt < ladderAt));
% (each says what it is, its evidence and its repair)
assert(any(startsWith(secondLines(findingAt), '    finding ON01: ')));
for ithNotice = 1:numel(secondNotices)
    assert(strcmp(secondLines{noticeAt(ithNotice)}, sprintf('    notice %s: %s', secondNotices(ithNotice).Code, secondNotices(ithNotice).Text)));
    assert(strcmp(strtrim(secondLines{noticeAt(ithNotice) + 1}), ['evidence: ' secondNotices(ithNotice).Evidence]));
    assert(startsWith(strtrim(secondLines{noticeAt(ithNotice) + 2}), ['repair: ' secondNotices(ithNotice).Repair]));
end
assert(startsWith(strtrim(secondLines{findingAt(1) + 1}), 'evidence: ') && startsWith(strtrim(secondLines{findingAt(1) + 2}), 'repair: '));
% (the headings say where each comes from)
assert(contains(secondLines{findingsAt}, 'classify') && contains(secondLines{noticesAt}, 'journal') && contains(secondLines{noticesAt}, 'not part of the state'));
% (something is not known, it is listed, and the ladder is still whole)
notKnownAt = find(startsWith(secondLines, 'Not known'), 1);
secondNotKnown = secondLines(notKnownAt + 1:end);
assert(~isempty(secondNotKnown) && ~any(startsWith(secondNotKnown, '  nothing')), 'Nothing is listed under "Not known".');
assert(any(contains(secondNotKnown, 'Covers')), 'The covers are not listed as not known: %s', strjoin(secondNotKnown, ' | '));
assert(isequal(fcn_INTERNAL_numbered(secondLines, '^step (\d+) '), 0:7) && isequal(fcn_INTERNAL_numbered(secondLines, '^  gate (\d+) '), 1:6));
assert(any(contains(secondLines, '(no state)')));
fprintf(1, 'The second copy: %d finding(s), %d notice(s), %d line(s) under "Not known"\n', numel(findingAt), numel(noticeAt), numel(secondNotKnown));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: depth 'quick' is the file view only, with no state word
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: depth quick\n', figNum);
before = fcn_INTERNAL_snapshot(testRoot);
quickText = fcn_CarMesh3D_processReport(demoFolder, Depth='quick');
after = fcn_INTERNAL_snapshot(testRoot);
assert(isempty(fcn_INTERNAL_changedFiles(before, after)), 'The quick report changed a file.');
quickLines = strsplit(quickText, newline, 'CollapseDelimiters', false);
assert(startsWith(quickLines{1}, 'No state is worked out at depth ''quick'''));
wordsFound = regexp(quickText, stateWordPattern, 'match');
assert(isempty(wordsFound), 'State words in the quick report: %s', strjoin(unique(wordsFound), ', '));
assert(~any(startsWith(quickLines, 'step ')) && ~any(startsWith(quickLines, '  gate ')) && ~contains(quickText, 'You are here'));
% (the files and the fingerprints are there)
fingerprints = fcn_CarMesh3D_recordFingerprints(demoFolder);
fingerprintNames = fieldnames(fingerprints);
for ithName = 1:numel(fingerprintNames)
    assert(contains(quickText, fingerprints.(fingerprintNames{ithName})), 'The fingerprint of %s is not in the quick report.', fingerprintNames{ithName});
end
filesNow = fcn_CarMesh3D_recordFiles(demoFolder);
fileNames = fieldnames(filesNow.Exists);
for ithName = 1:numel(fileNames)
    assert(nnz(~cellfun(@isempty, regexp(quickLines, ['^\s+' fileNames{ithName} '\s+there: (yes|no)'], 'once'))) == 1, 'The file %s is not listed once.', fileNames{ithName});
end
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the evidence adds lines and removes none
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: FlagEvidence (about 15 s)\n', figNum);
evidenceText = fcn_CarMesh3D_processReport(demoFolder, FlagEvidence=true);
evidenceLines = strsplit(evidenceText, newline, 'CollapseDelimiters', false);
assert(numel(evidenceLines) > numel(reportLines));
% (every line of the plain report is there, in the same order)
lastAt = 0;
for ithLine = 1:numel(reportLines)
    nextAt = find(strcmp(evidenceLines(lastAt + 1:end), reportLines{ithLine}), 1);
    assert(~isempty(nextAt), 'With the evidence, this line is gone or out of order: %s', reportLines{ithLine});
    lastAt = lastAt + nextAt;
end
% (each step's and gate's evidence, and the seconds gather spent)
assert(nnz(startsWith(strtrim(evidenceLines), 'evidence: ')) >= 8 + 6);
for ithStep = 1:numel(allSteps)
    if ~isempty(allSteps(ithStep).Evidence)
        assert(any(strcmp(strtrim(evidenceLines), ['evidence: ' allSteps(ithStep).Evidence])));
    end
end
assert(any(startsWith(evidenceLines, 'Seconds gather spent')) && any(~cellfun(@isempty, regexp(evidenceLines, '^  Total\s+[\d\.]+ s$', 'once'))));
assert(any(startsWith(evidenceLines, 'From the folder')) && contains(evidenceText, fingerprints.Labels));
% (given a state, the evidence adds lines too and removes none; no folder's part)
stateEvidenceLines = strsplit(fcn_CarMesh3D_processReport(state, FlagEvidence=true), newline, 'CollapseDelimiters', false);
assert(numel(stateEvidenceLines) > numel(stateLines) && all(ismember(stateLines, stateEvidenceLines)) && ~any(startsWith(stateEvidenceLines, 'From the folder')));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the same folder gives the same text twice
figNum = 20007;
fprintf(1,'Figure %.0f: TEST case: the report again (about 15 s)\n', figNum);
againTimer = tic;
againText = fcn_CarMesh3D_processReport(demoFolder);
secondsAgain = toc(againTimer);
assert(strcmp(againText, reportText), 'The same folder gave another text.');
fprintf(1, 'A full report of the Fit, repeated in the same session: %.1f s (the first took %.1f s)\n', secondsAgain, secondsFirst);
% (the options that hand folders to gather are taken; a library given: the report still stands)
libraryText = fcn_CarMesh3D_processReport(demoFolder, LibraryFolder=secondFolder, Depth='quick');
assert(contains(libraryText, 'Library') && startsWith(libraryText, 'No state is worked out'));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a stage-1 mesh made before its inputs changed is one line under the notices (provisional, Q180)
figNum = 20008;
fprintf(1,'Figure %.0f: TEST case: the stage-1 mesh made from other flips (two reports, about 40 s)\n', figNum);
% (the second copy gets its stage-1 cache back, and a record that says
% the cache was made from the folder's inputs as they are now: no line)
stageLineStart = '    the stage-1 mesh was made before these inputs changed: ';
movefile(fullfile(asideFolder, 'stage1_mesh.mat'), cacheFile);
secondNow = fcn_CarMesh3D_recordFingerprints(secondFolder);
matching = struct('Flips', secondNow.Flips, 'RawMesh', secondNow.RawMesh, 'Script', secondNow.Script, 'Parameters', secondNow.Parameters);
[~, restedInfo] = fcn_CarMesh3D_recordRestedOn(secondFolder, 'stage1', Fingerprints=matching);
assert(restedInfo.FlagWritten, 'The stage-1 record was not written: %s', restedInfo.Refused);
matchingLines = strsplit(fcn_CarMesh3D_processReport(secondFolder), newline, 'CollapseDelimiters', false);
assert(~any(startsWith(matchingLines, stageLineStart)));
% (the record says other flips and another script: the line is there, in
% the notices' part, after the health check's own lines, and names both)
wrong = matching;
wrong.Flips = repmat('0', 1, 64);
wrong.Script = repmat('0', 1, 64);
[~, restedInfo] = fcn_CarMesh3D_recordRestedOn(secondFolder, 'stage1', Fingerprints=wrong);
assert(restedInfo.FlagWritten, 'The stage-1 record was not written: %s', restedInfo.Refused);
otherLines = strsplit(fcn_CarMesh3D_processReport(secondFolder), newline, 'CollapseDelimiters', false);
otherNotices = fcn_INTERNAL_healthBlock(otherLines);
assert(nnz(startsWith(otherLines, stageLineStart)) == 1 && startsWith(otherNotices{end}, stageLineStart));
assert(strcmp(otherNotices{end}, [stageLineStart 'Flips, Script. Gates 1 and 2 are judged on it as it is; ' ...
    'a build that runs writes the record of what it was made from again.']));
% (it is no notice of the health check, and nothing else in the report
% changed: the state does not read it)
assert(nnz(startsWith(otherNotices, '    notice ')) == nnz(startsWith(fcn_INTERNAL_healthBlock(matchingLines), '    notice ')));
assert(isequal(otherLines(~startsWith(otherLines, stageLineStart)), matchingLines), 'The stage-1 line changed more of the report than itself.');
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Fast Mode Tests
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  ______        _     __  __           _        _______        _
% |  ____|      | |   |  \/  |         | |      |__   __|      | |
% | |__ __ _ ___| |_  | \  / | ___   __| | ___     | | ___  ___| |_ ___
% |  __/ _` / __| __| | |\/| |/ _ \ / _` |/ _ \    | |/ _ \/ __| __/ __|
% | | | (_| \__ \ |_  | |  | | (_) | (_| |  __/    | |  __/\__ \ |_\__ \
% |_|  \__,_|___/\__| |_|  |_|\___/ \__,_|\___|    |_|\___||___/\__|___/
%
%
% See: http://patorjk.com/software/taag/#p=display&f=Big&t=Fast%20Mode%20Tests
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% Basic fast mode - NO FIGURE
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty figNum\n',figNum);
fastText = fcn_CarMesh3D_processReport(state, FigNum=[]);
assert(strcmp(fastText, stateText));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
fastText = fcn_CarMesh3D_processReport(state, FigNum=-1);
assert(strcmp(fastText, stateText));
fastQuick = fcn_CarMesh3D_processReport(demoFolder, Depth='quick', FigNum=-1);
assert(strcmp(fastQuick, quickText));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Fast mode still checks the depth - NO FIGURE, FAST MODE
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode, a depth that is not known is an error\n',figNum);
for flagFast = [false true]
    errorID = '';
    try
        if flagFast
            fcn_CarMesh3D_processReport(state, Depth='deep', FigNum=-1);
        else
            fcn_CarMesh3D_processReport(state, Depth='deep');
        end
    catch depthError
        errorID = depthError.identifier;
    end
    assert(strcmp(errorID, 'CarMesh3D:badInput'), 'A wrong depth gave no error, or another: "%s"', errorID);
end
% (a first input that is neither a folder nor a state)
errorID = '';
try
    fcn_CarMesh3D_processReport(7);
catch inputError
    errorID = inputError.identifier;
end
assert(strcmp(errorID, 'CarMesh3D:badInput'));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Nothing left behind, and the real vehicle untouched
fprintf(1, 'Reading every file of the real vehicle''s folder again (a few seconds)...\n');
realAfter = fcn_INTERNAL_snapshot(realFolder);
assert(isempty(fcn_INTERNAL_changedFiles(realBefore, realAfter)), 'A file of the real vehicle changed.');
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);
assert(numel(timerfindall) == numTimersBefore);
assert(isequal(path, pathBefore));
fprintf(1, 'Left in place (not removed): %s\n', testRoot);

%% BUG cases
% (none)

%% Fail conditions
if 1==0
    %% The folder does not exist
    fcn_CarMesh3D_processReport('Z:\noSuchFolder\2009_Honda_Fit_Sport');

    %% A depth that is not known
    fcn_CarMesh3D_processReport(demoFolder, Depth='deep');
end

%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   ______                _   _
%  |  ____|              | | (_)
%  | |__ _   _ _ __   ___| |_ _  ___  _ __  ___
%  |  __| | | | '_ \ / __| __| |/ _ \| '_ \/ __|
%  | |  | |_| | | | | (__| |_| | (_) | | | \__ \
%  |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Functions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_numbered
function [numbers, lineAt] = fcn_INTERNAL_numbered(textLines, pattern)
% The numbers of the lines that match a pattern with one number in it
% (the steps' lines, or the gates'), in the order printed, and where
tokens = regexp(textLines, pattern, 'tokens', 'once');
lineAt = find(~cellfun(@isempty, tokens));
numbers = cellfun(@(token) str2double(token{1}), tokens(lineAt));
end % Ends fcn_INTERNAL_numbered

%% fcn_INTERNAL_healthBlock
function blockLines = fcn_INTERNAL_healthBlock(textLines)
% The notices' part of a report: the lines after the heading "  Notices ("
% up to the next empty line
headingAt = find(startsWith(textLines, '  Notices ('), 1);
emptyAt = find(cellfun(@isempty, textLines));
endAt = emptyAt(find(emptyAt > headingAt, 1));
blockLines = textLines(headingAt + 1:endAt - 1);
end % Ends fcn_INTERNAL_healthBlock

%% fcn_INTERNAL_withoutHealth
function keptLines = fcn_INTERNAL_withoutHealth(textLines)
% A report without its first line (the folder, which a state does not
% hold) and without the notices' part
headingAt = find(startsWith(textLines, '  Notices ('), 1);
emptyAt = find(cellfun(@isempty, textLines));
endAt = emptyAt(find(emptyAt > headingAt, 1));
keptLines = textLines([2:headingAt, endAt:numel(textLines)]);
end % Ends fcn_INTERNAL_withoutHealth

%% fcn_INTERNAL_snapshot
function snapshot = fcn_INTERNAL_snapshot(folder)
% Every file under a folder, each with the fingerprint of its bytes: a
% map from the file's name inside the folder to that fingerprint
snapshot = containers.Map('KeyType', 'char', 'ValueType', 'char');
listing = dir(fullfile(folder, '**', '*'));
listing = listing(~[listing.isdir]);
for ithFile = 1:numel(listing)
    fullName = fullfile(listing(ithFile).folder, listing(ithFile).name);
    fileID = fopen(fullName, 'r');
    bytes = fread(fileID, Inf, '*uint8');
    fclose(fileID);
    snapshot(fullName(numel(folder)+2:end)) = fcn_CarMesh3D_fingerprint(bytes);
end
end % Ends fcn_INTERNAL_snapshot

%% fcn_INTERNAL_changedFiles
function changed = fcn_INTERNAL_changedFiles(before, after)
% The files that were added, removed or changed between two snapshots
% (sorted names; {} when the two are the same)
names = union(before.keys, after.keys);
changed = {};
for ithName = 1:numel(names)
    name = names{ithName};
    if ~(isKey(before, name) && isKey(after, name) && strcmp(before(name), after(name)))
        changed{end+1} = name; %#ok<AGROW>
    end
end
changed = sort(changed);
end % Ends fcn_INTERNAL_changedFiles
