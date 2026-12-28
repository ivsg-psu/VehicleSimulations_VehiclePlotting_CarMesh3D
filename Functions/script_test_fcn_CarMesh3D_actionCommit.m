% script_test_fcn_CarMesh3D_actionCommit.m
% Tests fcn_CarMesh3D_actionCommit: the action "save to the library" (row
% TR11 of the transitions table; decision D014; rulings RL7, RL24, RL34,
% RL61, RL62 and RL68 of the process design's section 11.9).
%
% EVERYTHING IS DONE IN A NEW FOLDER UNDER tempdir, on demo copies of
% 2009_Honda_Fit_Sport: a demo copy stands in as the LIBRARY's copy, in
% <test folder>\Library\<ID>, and the working copy is made beside it by
% fcn_CarMesh3D_actionMakeWorkingCopy, in <test folder>\Working\<ID>. THE
% ONLY "LIBRARY" THIS TEST COMMITS INTO IS THAT DEMO COPY. No folder
% inside the repo is ever handed to an action: every folder is checked
% against tempdir first.
%
% HOW THE ALLOWED COMMIT IS REACHED. A fresh copy of the Fit cannot be
% committed: its saved answers to gates 1 and 2 are out of date (that is
% the real state of that vehicle), and the test checks that refusal
% first. The actions that answer a gate and approve the review do not
% exist yet, so the test then writes, into its own working copy and
% through the writers of layer 1 (fcn_CarMesh3D_recordAnswers): the
% answer Yes to gate 1 and to gate 2, each on its check's fingerprint of
% now, and the review's approval again, resting on the answers as they
% then are. Together with the build record and the rested-on record that
% making the working copy wrote, all six gates are then passed or
% implied.
%
% A full gather takes about 15 seconds, and this script makes about nine
% of them: expect three to four minutes. The test folder is left where it
% is (the committed working copy goes to the Recycle Bin through the
% action). Its path is printed.
%
% THE JOURNAL (rulings RL62, RL70): the library's journal gains the
% working copy's lines and then the commit's one line; no promise is
% broken by that. A line planted by hand IS reported.
%
% NOT RUN HERE, only read: a sync that stops part-way; a library that
% does not equal the working copy after the sync; the Recycle Bin
% refusing the old working copy; a commit refused because the library
% changed (the state with finding ON08 is made in
% script_test_fcn_CarMesh3D_actionEnd, and allowed's refusal of it is
% tested in script_test_fcn_CarMesh3D_processAllowed).

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_actionCommit
%   % * First write (drafted with Claude)

% TO-DO:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_actionCommit
%   % * Reach the allowed commit through the actions that answer a gate
%   %   % and approve the review, once they exist

%% Set up the workspace
close all;

% For automatic testing only: the test folders under tempdir, the working
% copy, and what must be the same at the end
vehicleID = '2009_Honda_Fit_Sport';
numFiguresBefore = numel(findall(groot, 'Type', 'figure'));
numTimersBefore = numel(timerfindall);
tempRoot = char(java.io.File(tempdir).getCanonicalPath());
testRoot = [tempname '_CarMesh3D_actionCommit'];
mkdir(fullfile(testRoot, 'Library'));
mkdir(fullfile(testRoot, 'Working'));
testRoot = char(java.io.File(testRoot).getCanonicalPath());
fprintf(1, 'The test folder is: %s (it is left there: nothing is deleted by code)\n', testRoot);
demoFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=fullfile(testRoot, 'Library'), FigNum=-1);
libraryFolder = demoFiles.Folder;
workingFolder = fullfile(testRoot, 'Working', vehicleID);
% (NEVER a path inside the repo: every folder handed on starts with tempdir)
fcn_INTERNAL_mustBeTemp(tempRoot, libraryFolder, workingFolder);
assert(~strcmpi(libraryFolder, demoFiles.SourceFolder));
fprintf(1,'Making the working copy (two full gathers, about 35 s)...\n');
[~, copyInfo] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionMakeWorkingCopy, libraryFolder, workingFolder, 'Who', 'TESTER', 'FigNum', -1);
assert(isempty(copyInfo.Refused), 'The working copy could not be made: %s', copyInfo.Refused);

%% TEST case: a fresh copy of the Fit cannot be committed, and the reason names the gate
% (before the DEMO case, which needs the gates answered)
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: a commit refused (one full gather, about 15 s)\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionCommit, workingFolder, libraryFolder, 'Who', 'TESTER');
assert(~info.FlagDone && ~info.FlagAllowed && ~info.FlagLibraryCommitted && isempty(info.Broken));
assert(contains(info.Refused, 'TR11') && contains(info.Refused, 'gate 1') && contains(info.Refused, 'stale'), 'Not refused as expected: %s', info.Refused);
assert(isequal(state, info.StateBefore) && strcmp(state.Kind, 'working') && strcmp(state.Gates(1).State, 'stale'));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused commit changed a file.');
fprintf(1, 'Refused: %s\n', info.Refused);
assert(isempty(findobj('Number',figNum)));

%% TEST case: a dry run of the refused commit says so and writes nothing
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: a dry run, refused (one full gather, about 15 s)\n', figNum);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionCommit, workingFolder, libraryFolder, 'FlagDryRun', true);
assert(~info.FlagDone && info.FlagDryRun && ~info.FlagAllowed && ~info.DryRun.FlagAllowed && contains(info.Refused, 'gate 1') && isempty(info.DryRun.Steps));
assert(isequal(state, info.StateBefore));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A dry run changed a file.');
assert(isempty(findobj('Number',figNum)));

%% For automatic testing only: the gates answered and the review approved, through layer 1
% (see the header: the actions that do this do not exist yet)
fprintf(1,'Reading the gates'' checks (one full gather, about 15 s), then answering them and approving the review...\n');
context = fcn_CarMesh3D_actionBegin(workingFolder, 'commit', LibraryFolder=libraryFolder);
for ith_gate = 1:2
    gateFact = context.Facts.Gate(ith_gate);
    assert(gateFact.Ran && gateFact.Pass, 'The check of gate %d did not run or does not pass on the Fit: %s %s', ith_gate, gateFact.Problem, gateFact.CheckText);
    [~, ~, answerInfo] = fcn_CarMesh3D_recordAnswers(workingFolder, Key=gateFact.Key, Answer='Yes', Fingerprint=gateFact.Fingerprint, Who='TESTER');
    assert(answerInfo.FlagWritten, answerInfo.Refused);
end
answers = fcn_CarMesh3D_recordAnswers(workingFolder);
[~, ~, decideInfo] = fcn_CarMesh3D_recordAnswers(workingFolder, Decision='Approve', RestedOn=answers, Who='TESTER');
assert(decideInfo.FlagWritten, decideInfo.Refused);
% (the library's stage-1 cache is made different from the working copy's
% by hand, so that "the commit carries cache\" is shown by bytes that
% differ before it: ruling RL68. The cache is not among the files whose
% fingerprint says "the library changed".)
cacheName = fullfile('cache', 'stage1_mesh.mat');
fileID = fopen(fullfile(libraryFolder, cacheName), 'a');
fwrite(fileID, uint8('changed by the test'));
fclose(fileID);

%% TEST case: a dry run of the allowed commit says what would happen and writes nothing
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: a dry run, allowed (one full gather, about 15 s)\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionCommit, workingFolder, libraryFolder, 'FlagDryRun', true, 'FigNum', -1);
assert(info.FlagAllowed, 'With gates 1 and 2 answered Yes and the review approved again, the commit is still refused: %s', info.Refused);
assert(~info.FlagDone && info.FlagDryRun && info.DryRun.FlagAllowed && numel(info.DryRun.Steps) >= 5 && isstruct(info.DryRun.Folder) && ~info.FlagLibraryCommitted, ...
    strjoin(info.DryRun.Steps, ' | '));
assert(isequal(state, info.StateBefore) && all(ismember({state.Gates.State}, {'passed', 'implied'})) && ~any([state.Gates.FlagHeld]));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A dry run changed a file.');
assert(isempty(findobj('Number',figNum)));

%% DEMO case: save the working copy to the library
figNum = 10001;
titleString = sprintf('DEMO case: save the working copy to the library');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
fprintf(1,'Committing (four full gathers, about 70 s)...\n');
workingContents = fcn_INTERNAL_bytes(workingFolder, false);
workingFolderPrint = fcn_CarMesh3D_recordFolderFingerprint(workingFolder);
libraryFolderPrintBefore = fcn_CarMesh3D_recordFolderFingerprint(libraryFolder);
libraryJournalBefore = fcn_CarMesh3D_recordJournal(libraryFolder);
workingJournalBefore = fcn_CarMesh3D_recordJournal(workingFolder);
assert(~strcmp(workingFolderPrint.Fingerprint, libraryFolderPrintBefore.Fingerprint));

% For automatic testing only: the two folders are under tempdir
fcn_INTERNAL_mustBeTemp(tempRoot, workingFolder, libraryFolder);
% (what begin notes now, for the planted-line check after the commit)
plantedContext = fcn_CarMesh3D_actionBegin(workingFolder, 'commit', LibraryFolder=libraryFolder, FigNum=-1);

% workingFolder: the vehicle's working copy
% libraryFolder: the vehicle's folder in the library (here a demo copy)
% Who: who does it, for the journal and the records
[state, info] = fcn_CarMesh3D_actionCommit(workingFolder, libraryFolder, Who='TESTER');

% Check variable types and sizes
assert(isstruct(state) && isscalar(state) && isstruct(info) && isscalar(info));
assert(all(isfield(info, {'FlagDone', 'Refused', 'Broken', 'NotChecked', 'FilesWritten', 'JournalLinesAdded', 'StateBefore', 'Seconds', ...
    'FlagDryRun', 'LibraryFolder', 'WorkingFolder', 'Steps', 'FlagLibraryCommitted', 'FlagLibraryEqualsWorkingCopy', 'LibraryFingerprintBefore', ...
    'LibraryFingerprintAfter', 'FlagJournalWritten', 'FlagJournalCarried', 'JournalLinesNotCarried', 'Sync', 'Recycle', 'MakeWorkingCopy', 'DryRun'})));
fprintf(1, '%s\n', info.Steps{:});
fprintf(1, 'Broken promises (%d): %s\n', numel(info.Broken), strjoin(info.Broken, ' | '));
fprintf(1, 'Not checked (%d): %s\n', numel(info.NotChecked), strjoin(info.NotChecked, ' | '));

% Check variable values: it ran to its end
assert(info.FlagAllowed && isempty(info.Refused), 'Refused or stopped: %s', info.Refused);
assert(info.FlagLibraryCommitted && info.FlagLibraryEqualsWorkingCopy && info.FlagJournalWritten && strcmp(info.RowID, 'TR11'));
assert(strcmpi(info.FolderAfter, workingFolder) && numel(info.Steps) == 5);
assert(info.FlagDone && isempty(info.Broken), 'A promise of row TR11 is broken: %s', strjoin(info.Broken, ' | '));

% Nothing is plotted
assert(isempty(findobj('Number',figNum)));

%% TEST case: the library equals the working copy that was committed
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: the library after the commit\n', figNum);
libraryFolderPrint = fcn_CarMesh3D_recordFolderFingerprint(libraryFolder);
assert(strcmp(libraryFolderPrint.Fingerprint, workingFolderPrint.Fingerprint), 'The library''s whole-folder fingerprint is not the committed working copy''s.');
assert(strcmp(info.LibraryFingerprintAfter, libraryFolderPrint.Fingerprint) && strcmp(info.LibraryFingerprintBefore, libraryFolderPrintBefore.Fingerprint));
libraryContents = fcn_INTERNAL_bytes(libraryFolder, false);
% (byte for byte: every file of the working copy but the start record and its journal)
workingNames = regexprep(workingContents, '\|.*$', '');
flagStays = strcmp(workingNames, sprintf('workingCopyStart_%s.mat', vehicleID)) | startsWith(workingNames, 'meshHistory_') | strcmp(workingNames, 'buildLog.txt');
missing = setdiff(workingContents(~flagStays), libraryContents);
assert(isempty(missing), 'Not in the library with the working copy''s bytes: %s', strjoin(regexprep(missing, '\|.*$', ''), ', '));
% (the stage-1 cache was carried: the library's now has the working copy's bytes: ruling RL68)
cacheLine = workingContents(startsWith(workingContents, [cacheName '|']));
assert(isscalar(cacheLine) && ismember(cacheLine, libraryContents), 'The library''s cache\stage1_mesh.mat does not have the working copy''s bytes.');
% (the start record never goes to the library: D023)
assert(~isfile(fullfile(libraryFolder, sprintf('workingCopyStart_%s.mat', vehicleID))));
% (the journal: the library's lines as they were, then every line of the
% working copy it did not hold, in order (RL62), then the commit's line)
libraryJournal = fcn_CarMesh3D_recordJournal(libraryFolder);
assert(info.FlagJournalCarried && info.JournalLinesNotCarried == 0 && height(workingJournalBefore) > 0);
assert(isequal(libraryJournal(1:end-1, :), [libraryJournalBefore; info.CarriedLines]));
assert(all(ismember(workingJournalBefore, libraryJournal)) && info.JournalLinesAdded == height(info.CarriedLines) + 1);
assert(libraryJournal.Action(end) == "committed" && libraryJournal.Who(end) == "TESTER" && contains(libraryJournal.Details(end), libraryFolderPrint.Fingerprint));
fprintf(1, 'Carried %d line(s). The commit''s line: %s\n', height(info.CarriedLines), libraryJournal.Details(end));
% (a line planted by hand in the library's journal is reported: the same
% check of the promises, made again with it there)
fcn_CarMesh3D_recordJournal(libraryFolder, Action='a foreign line', Who='TESTER', FigNum=-1);
[~, checked] = fcn_CarMesh3D_actionEnd(plantedContext, info, FigNum=-1);
assert(~checked.FlagDone && nnz(contains(checked.Broken, 'does not account for') & contains(checked.Broken, 'a foreign line')) == 1 ...
    && isscalar(checked.Broken), strjoin(checked.Broken, ' | '));
assert(isempty(findobj('Number',figNum)));

%% TEST case: the fresh working copy starts from the library as committed
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: the fresh working copy\n', figNum);
assert(isfolder(workingFolder) && strcmp(state.Kind, 'working') && isequal(state.Flags.libraryUnchanged, true));
startRecord = fcn_CarMesh3D_recordRestedOn(workingFolder, 'start');
assert(strcmp(startRecord.Fingerprints.Folder, libraryFolderPrint.Fingerprint) && strcmp(startRecord.Who, 'TESTER'));
% ("nothing to commit": no file differs from the library's; step 7 is done)
assert(isequal(state.Flags.workingCopyWithChanges, false) && strcmp(state.Steps(7).State, 'done'), 'Step 7 of the fresh copy: %s', state.Steps(7).Reason);
assert(all(ismember({state.Gates.State}, {'passed', 'implied'})));
findingCodes = cell(1, 0);
if ~isempty(state.Findings)
    findingCodes = {state.Findings.Code};
end
assert(~any(ismember(findingCodes, {'ON08', 'ON11'})), 'Findings of the fresh copy: %s', strjoin(findingCodes, ', '));
% (the edits and the answers are what was committed, byte for byte, cache\ included)
freshContents = fcn_INTERNAL_bytes(workingFolder, false);
missing = setdiff(workingContents(~flagStays), freshContents);
assert(isempty(missing), 'Not in the fresh copy with the committed bytes: %s', strjoin(regexprep(missing, '\|.*$', ''), ', '));
% (the fresh copy needed no new build record or rested-on record: the library has them now)
assert(~info.MakeWorkingCopy.Records.FlagBuildRecordWritten && ~info.MakeWorkingCopy.Records.FlagRestedOnWritten && info.MakeWorkingCopy.Records.FlagStartWritten);
freshJournal = fcn_CarMesh3D_recordJournal(workingFolder);
fprintf(1, 'The fresh copy''s journal has %d line(s): %s\n', height(freshJournal), strjoin(freshJournal.Action, '; '));
% (the action's own line, and the start record's: the other records came
% from the library)
assert(height(freshJournal) == 2 && nnz(freshJournal.Action == "working copy made") == 1, strjoin(freshJournal.Action, '; '));
assert(isempty(findobj('Number',figNum)));

%% TEST case: a journal that cannot be carried: nothing is touched, and a retry succeeds (RL71)
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: the library''s journal cannot be written, then can (six full gathers)\n', figNum);
% For automatic testing only: a new file in the working copy (so that a sync
% would show), and the library's journal made read-only, and put back
noteName = 'testNote.txt';
fileID = fopen(fullfile(workingFolder, noteName), 'w');
fwrite(fileID, uint8('made by the test'));
fclose(fileID);
libraryBytes = fcn_INTERNAL_bytes(libraryFolder);
libraryJournalFile = fullfile(libraryFolder, sprintf('meshHistory_%s.csv', vehicleID));
assert(startsWith(lower(libraryJournalFile), lower(tempRoot)) && isfile(libraryJournalFile));
fileattrib(libraryJournalFile, '-w');
cleanupJournal = onCleanup(@() fileattrib(libraryJournalFile, '+w'));
warningState = warning('off', 'CarMesh3D:journalNotWritten');
cleanupWarning = onCleanup(@() warning(warningState));
libraryJournalBefore = fcn_CarMesh3D_recordJournal(libraryFolder);
workingBytes = fcn_INTERNAL_bytes(workingFolder);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionCommit, workingFolder, libraryFolder, 'Who', 'TESTER');
clear cleanupJournal cleanupWarning   % (both put back)
assert(info.FlagAllowed, 'Refused by allowed: %s', info.Refused);
assert(~info.FlagDone && ~info.FlagLibraryCommitted && ~info.FlagJournalCarried && contains(info.Refused, 'could not be carried') ...
    && contains(info.Refused, 'was kept'), 'Not stopped as expected: %s', info.Refused);
assert(any(contains(info.Broken, 'RL62')) && isscalar(info.Broken), strjoin(info.Broken, ' | '));
assert(isfolder(workingFolder) && isempty(info.Sync) && isempty(info.Recycle) && isempty(info.MakeWorkingCopy) && strcmp(state.Kind, 'working'));
assert(isequal(fcn_INTERNAL_bytes(workingFolder), workingBytes), 'The working copy changed.');
assert(isequal(fcn_INTERNAL_bytes(libraryFolder), libraryBytes), 'The library folder changed.');
assert(isequal(fcn_CarMesh3D_recordJournal(libraryFolder), libraryJournalBefore));
% (the journal is writable again: the same call succeeds)
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionCommit, workingFolder, libraryFolder, 'Who', 'TESTER');
assert(info.FlagDone && isempty(info.Refused) && isempty(info.Broken) && info.FlagJournalCarried, ...
    'The retry: %s | %s', info.Refused, strjoin(info.Broken, ' | '));
assert(isfile(fullfile(libraryFolder, noteName)));
assert(isempty(findobj('Number',figNum)));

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
% (the library's copy cannot be committed into itself: refused, nothing written)
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty figNum: the library folder is refused (one full gather, about 15 s)\n',figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionCommit, libraryFolder, libraryFolder, 'FigNum', []);
assert(~info.FlagDone && ~info.FlagAllowed && ~info.FlagLibraryCommitted && ~isempty(info.Refused) && strcmp(state.Kind, 'library'));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused commit changed a file.');
assert(isempty(findobj('Number',figNum)));

%% Basic fast mode - NO FIGURE, FAST MODE
% (the dry run of the allowed commit, above, ran with FigNum=-1; here the
% inputs that are checked in every mode)
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
flagStopped = false;
try
    fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionCommit, workingFolder, libraryFolder, 'Who', 5, 'FigNum', -1);
catch whoError
    flagStopped = strcmp(whoError.identifier, 'CarMesh3D:badInput');
end
assert(flagStopped, 'A Who that is not text must stop the commit before anything is read or written, in fast mode too.');
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore));
assert(isempty(findobj('Number',figNum)));

%% BUG cases
% (none)

%% Nothing is left open
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore && numel(timerfindall) == numTimersBefore);

%% Fail conditions
if 1==0
    %% A working folder that does not exist
    fcn_CarMesh3D_actionCommit(fullfile(tempdir, 'noSuchFolder_CarMesh3D', vehicleID), libraryFolder);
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

%% fcn_INTERNAL_mustBeTemp
function fcn_INTERNAL_mustBeTemp(tempRoot, varargin)
% Stops unless every folder given, made canonical, lies inside tempdir's
% canonical path: no test may hand an action a folder of the repo
for ith_folder = 1:numel(varargin)
    canonical = char(java.io.File(char(varargin{ith_folder})).getCanonicalPath());
    assert(startsWith(lower(canonical), [lower(tempRoot) filesep]), 'This folder is not under tempdir, so no action may be given it: %s', canonical);
end
end % Ends fcn_INTERNAL_mustBeTemp

%% fcn_INTERNAL_act
function varargout = fcn_INTERNAL_act(tempRoot, actionFunction, folderOne, folderTwo, varargin)
% Calls an action on two folders, and refuses any folder that is not
% under tempdir
fcn_INTERNAL_mustBeTemp(tempRoot, folderOne, folderTwo);
[varargout{1:nargout}] = actionFunction(folderOne, folderTwo, varargin{:});
end % Ends fcn_INTERNAL_act

%% fcn_INTERNAL_bytes
function listing = fcn_INTERNAL_bytes(folder, flagTimes)
% Every file under a folder as lines of text in a fixed order: its name
% inside the folder, its length and a hash of its bytes, and (unless
% flagTimes is false) its time of last change. The same lines before and
% after mean that nothing in it was written, added or removed.
if nargin < 2
    flagTimes = true;
end
entries = dir(fullfile(folder, '**', '*'));
entries = entries(~[entries.isdir]);
listing = cell(numel(entries), 1);
for ith_entry = 1:numel(entries)
    fullName = fullfile(entries(ith_entry).folder, entries(ith_entry).name);
    fileID = fopen(fullName, 'r');
    bytes = fread(fileID, Inf, '*uint8');
    fclose(fileID);
    digest = java.security.MessageDigest.getInstance('MD5');
    if ~isempty(bytes)
        digest.update(bytes);
    end
    line = sprintf('%s|%d|%s', fullName(numel(folder) + 2:end), numel(bytes), sprintf('%02x', typecast(digest.digest(), 'uint8')));
    if flagTimes
        line = sprintf('%s|%.6f', line, entries(ith_entry).datenum);
    end
    listing{ith_entry} = line;
end
listing = sort(listing);
end % Ends fcn_INTERNAL_bytes
