% script_test_fcn_CarMesh3D_actionMakeWorkingCopy.m
% Tests fcn_CarMesh3D_actionMakeWorkingCopy: the action "make a working
% copy" (row TR01 of the transitions table; ruling RL61 of the process
% design's section 11.9).
%
% EVERYTHING IS DONE IN NEW FOLDERS UNDER tempdir, on demo copies of
% 2009_Honda_Fit_Sport: a demo copy stands in as the LIBRARY's copy, in
% <test folder>\Library\<ID>, and the working copy is made beside it by
% the action, in <test folder>\Working\<ID>, so that
% fcn_CarMesh3D_processGather tells the kinds of folder as it would for
% the real ones. (A second pair, Library2 and Working2, is for the dry
% run.) No folder inside the repo is ever handed to an action: every
% folder is checked against tempdir first.
%
% A full gather takes about 15 seconds, and this script makes about ten
% of them: expect about three minutes. The test folder is left where it
% is: nothing is deleted by code, but for one file of the test's own demo
% copy (its flips file, removed before any action, for the case of a
% vehicle with no flips). Its path is printed.
%
% THE JOURNAL (ruling RL70): the copy's journal holds the action's own
% line and one line of each record writer; no promise is broken by that. A
% line planted by hand IS reported.

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_actionMakeWorkingCopy
%   % * First write (drafted with Claude)

% TO-DO:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_actionMakeWorkingCopy
%   % * A vehicle with no stage-1 cache (no rested-on record is then
%   %   % written): it needs a second vehicle

%% Set up the workspace
close all;

% For automatic testing only: the test folders under tempdir, and what
% must be the same at the end
vehicleID = '2009_Honda_Fit_Sport';
numFiguresBefore = numel(findall(groot, 'Type', 'figure'));
numTimersBefore = numel(timerfindall);
tempRoot = char(java.io.File(tempdir).getCanonicalPath());
testRoot = [tempname '_CarMesh3D_actionMakeWorkingCopy'];
mkdir(fullfile(testRoot, 'Library'));
mkdir(fullfile(testRoot, 'Working'));
mkdir(fullfile(testRoot, 'Library2'));
mkdir(fullfile(testRoot, 'Working2'));
testRoot = char(java.io.File(testRoot).getCanonicalPath());
fprintf(1, 'The test folder is: %s (it is left there: nothing is deleted by code)\n', testRoot);
demoFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=fullfile(testRoot, 'Library'), FigNum=-1);
libraryFolder = demoFiles.Folder;
workingFolder = fullfile(testRoot, 'Working', vehicleID);
demoFiles2 = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=fullfile(testRoot, 'Library2'), FigNum=-1);
libraryFolder2 = demoFiles2.Folder;
workingFolder2 = fullfile(testRoot, 'Working2', vehicleID);
% (NEVER a path inside the repo: every folder handed on starts with tempdir)
fcn_INTERNAL_mustBeTemp(tempRoot, libraryFolder, workingFolder, libraryFolder2, workingFolder2);
assert(~strcmpi(libraryFolder, demoFiles.SourceFolder) && ~strcmpi(libraryFolder2, demoFiles.SourceFolder));
libraryBytes = fcn_INTERNAL_bytes(libraryFolder);
libraryPrints = fcn_CarMesh3D_recordFingerprints(libraryFolder);
libraryFolderPrint = fcn_CarMesh3D_recordFolderFingerprint(libraryFolder);

%% DEMO case: make a working copy of a vehicle
figNum = 10001;
titleString = sprintf('DEMO case: make a working copy of a vehicle');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
fprintf(1,'Making the working copy (two full gathers, about 35 s)...\n');

% For automatic testing only: the two folders are under tempdir
fcn_INTERNAL_mustBeTemp(tempRoot, libraryFolder, workingFolder);

% libraryFolder: the vehicle's folder in the library (here a demo copy)
% workingFolder: where the working copy is made: a folder of the same
% name that is not there yet, in a folder that is
% Who: who does it, for the records and the journal
[state, info] = fcn_CarMesh3D_actionMakeWorkingCopy(libraryFolder, workingFolder, Who='TESTER');

% Check variable types and sizes
assert(isstruct(state) && isscalar(state) && isstruct(info) && isscalar(info));
assert(all(isfield(info, {'FlagDone', 'Refused', 'Broken', 'NotChecked', 'FilesWritten', 'JournalLinesAdded', 'StateBefore', 'Seconds', ...
    'FlagDryRun', 'LibraryFolder', 'WorkingFolder', 'Steps', 'Copy', 'Records', 'DryRun'})));
fprintf(1, '%s\n', info.Steps{:});
fprintf(1, 'Broken promises (%d): %s\n', numel(info.Broken), strjoin(info.Broken, ' | '));
fprintf(1, 'Not checked (%d): %s\n', numel(info.NotChecked), strjoin(info.NotChecked, ' | '));

% Check variable values: it ran to its end
assert(info.FlagAllowed && isempty(info.Refused), 'Refused: %s', info.Refused);
assert(strcmpi(info.WorkingFolder, workingFolder) && strcmpi(info.LibraryFolder, libraryFolder) && strcmpi(info.FolderAfter, workingFolder));
assert(strcmp(info.RowID, 'TR01') && strcmp(info.StateBefore.Kind, 'library'));
assert(info.FlagDone && isempty(info.Broken), 'A promise of row TR01 is broken: %s', strjoin(info.Broken, ' | '));

% Nothing is plotted
assert(isempty(findobj('Number',figNum)));

%% TEST case: the library is not changed in any byte
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: the library is as it was\n', figNum);
assert(isequal(fcn_INTERNAL_bytes(libraryFolder), libraryBytes), 'The library folder changed.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: the copy holds the library's files, and exactly what ruling RL61 lists besides
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: what the copy holds\n', figNum);
libraryContents = fcn_INTERNAL_bytes(libraryFolder, false);
copyContents = fcn_INTERNAL_bytes(workingFolder, false);
% (in the library and not in the copy, byte for byte: only what a commit leaves out, but for cache\)
notCopied = setdiff(libraryContents, copyContents);
notCopiedNames = regexprep(notCopied, '\|.*$', '');
flagLeftOut = startsWith(notCopiedNames, 'meshHistory_') | strcmp(notCopiedNames, 'buildLog.txt');
assert(all(flagLeftOut), 'Not copied, or not the same bytes: %s', strjoin(notCopiedNames(~flagLeftOut), ', '));
% (the stage-1 cache travels: ruling RL68)
cacheLine = libraryContents(startsWith(libraryContents, ['cache' filesep 'stage1_mesh.mat|']));
assert(isscalar(cacheLine) && ismember(cacheLine, copyContents), 'The copy''s cache\stage1_mesh.mat does not have the library''s bytes.');
assert(all(ismember(libraryContents(startsWith(libraryContents, ['cache' filesep])), copyContents)), 'A file of cache\ was not copied.');
% (in the copy and not in the library: the start record, the build record
% (the Fit has none), the flips' rested-on record, the journal)
added = setdiff(regexprep(copyContents, '\|.*$', ''), regexprep(libraryContents, '\|.*$', ''));
expected = {sprintf('workingCopyStart_%s.mat', vehicleID)};
if info.Records.FlagBuildRecordWritten
    expected{end+1} = fullfile('checks', sprintf('buildInputs_%s.mat', vehicleID));
end
if info.Records.FlagRestedOnWritten
    expected{end+1} = fullfile('checks', sprintf('flipsRestedOn_%s.mat', vehicleID));
end
journalName = sprintf('meshHistory_%s.csv', vehicleID);
assert(isempty(setxor(setdiff(added, {journalName}), expected)), 'New in the copy: %s. Expected: %s.', strjoin(added, ', '), strjoin(expected, ', '));
assert(info.Records.FlagStartWritten && info.Records.FlagBuildRecordWritten && info.Records.FlagRestedOnWritten && info.Records.FlagJournalWritten, ...
    'On the Fit all three records and the journal line are expected. Build record: %s. Rested-on: %s.', info.Records.BuildRecordWhy, info.Records.RestedOnWhy);

% The start record: the library's six fingerprints and its whole-folder fingerprint
startRecord = fcn_CarMesh3D_recordRestedOn(workingFolder, 'start');
expectedStart = libraryPrints;
expectedStart.Folder = libraryFolderPrint.Fingerprint;
assert(isequal(startRecord.Fingerprints, expectedStart) && strcmp(startRecord.Who, 'TESTER') && numel(expectedStart.Folder) == 64);
assert(~isfile(fullfile(libraryFolder, sprintf('workingCopyStart_%s.mat', vehicleID))));
% The build record: the copy's own five inputs (D020)
copyPrints = fcn_CarMesh3D_recordFingerprints(workingFolder);
buildRecord = fcn_CarMesh3D_recordBuildInputs(workingFolder);
for name = {'Labels', 'Flips', 'Script', 'Parameters', 'RawMesh'}
    assert(strcmp(buildRecord.(name{1}), copyPrints.(name{1})));
end
% The flips' rested-on record: the covers and the flips' own fingerprint (CG18, CG30)
[labeledMesh, source] = fcn_CarMesh3D_meshForm(workingFolder, 'labeled');
assert(strcmp(source.Base, 'stage1') && ~source.FlagFallback);
labelPrints = fcn_CarMesh3D_meshLabelFingerprints(labeledMesh);
restedOn = fcn_CarMesh3D_recordRestedOn(workingFolder, 'flips');
assert(isequal(restedOn.Fingerprints, struct('Covers', labelPrints.Covers, 'Flips', copyPrints.Flips)) && strcmp(restedOn.Who, 'TESTER'));
% The journal: the action's own line is the last, by TESTER; the library's lines were not copied
journal = fcn_CarMesh3D_recordJournal(workingFolder);
assert(journal.Action(end) == "working copy made" && journal.Who(end) == "TESTER" && contains(journal.Details(end), expectedStart.Folder));
assert(nnz(journal.Action == "working copy made") == 1 && info.JournalLinesAdded == height(journal));
fprintf(1, 'The copy''s journal has %d line(s): %s\n', height(journal), strjoin(journal.Action, '; '));
% (and one line of each record writer: start, build inputs, flips rested-on)
assert(height(journal) == 4, 'The copy''s journal: %s', strjoin(journal.Action, '; '));
assert(isempty(findobj('Number',figNum)));

%% TEST case: the state returned is the new working copy's, with the library known unchanged
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: the state of the new copy\n', figNum);
assert(strcmp(state.Kind, 'working') && isequal(state.Flags.isWorkingCopy, true));
assert(isequal(state.Flags.libraryUnchanged, true), 'The library is not known unchanged in the new copy''s state.');
findingCodes = cell(1, 0);
if ~isempty(state.Findings)
    findingCodes = {state.Findings.Code};
end
assert(~any(strcmp(findingCodes, 'ON11')) && ~any(strcmp(findingCodes, 'ON08')), 'Findings of the new copy: %s', strjoin(findingCodes, ', '));
% (step 3: built, by the record; the copy's two new records are "not committed" yet)
assert(strcmp(state.Steps(3).State, 'done'));
fprintf(1, 'The new copy: class %s, %d of 6 checks passed; %s; step 7: %s\n', state.Class, state.NumPassed, state.Next, state.Steps(7).Reason);
assert(isempty(findobj('Number',figNum)));

%% TEST case: a vehicle with no flips; and a line planted by hand in the copy's journal is reported
% (ruling RL72: no flips, no rested-on record, and no promise broken. Then
% RL70: the same check is made again after a foreign line is added by
% hand, and it is named.)
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: a vehicle with no flips (three full gathers, about 50 s)\n', figNum);
mkdir(fullfile(testRoot, 'Library3'));
mkdir(fullfile(testRoot, 'Working3'));
demoFiles3 = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=fullfile(testRoot, 'Library3'), FigNum=-1);
libraryFolder3 = demoFiles3.Folder;
workingFolder3 = fullfile(testRoot, 'Working3', vehicleID);
fcn_INTERNAL_mustBeTemp(tempRoot, libraryFolder3, workingFolder3);
assert(~strcmpi(libraryFolder3, demoFiles.SourceFolder));
% For automatic testing only: the test's own demo copy loses its flips file
flipsFile3 = fullfile(libraryFolder3, sprintf('faceFlips_%s.mat', vehicleID));
assert(isfile(flipsFile3));
delete(flipsFile3);
context3 = fcn_CarMesh3D_actionBegin(libraryFolder3, 'makeWorkingCopy', WorkingFolder=workingFolder3, FigNum=-1);
[~, info3] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionMakeWorkingCopy, libraryFolder3, workingFolder3, 'Who', 'TESTER', 'FigNum', -1);
assert(info3.FlagDone && isempty(info3.Broken) && ~info3.Records.FlagRestedOnWritten && contains(info3.Records.RestedOnWhy, 'no flips'), ...
    'Refused "%s", broken: %s', info3.Refused, strjoin(info3.Broken, ' | '));
fcn_CarMesh3D_recordJournal(workingFolder3, Action='a foreign line', Who='TESTER', FigNum=-1);
[~, checked] = fcn_CarMesh3D_actionEnd(context3, info3, FigNum=-1);
assert(~checked.FlagDone && isscalar(checked.Broken) && contains(checked.Broken{1}, 'does not account for') ...
    && contains(checked.Broken{1}, 'a foreign line'), strjoin(checked.Broken, ' | '));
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
% (a second working copy of the same vehicle is refused: one exists. A
% refused action writes nothing and returns the state before.)
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty figNum: a second copy is refused (one full gather, about 15 s)\n',figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionMakeWorkingCopy, libraryFolder, workingFolder, 'Who', 'TESTER', 'FigNum', []);
assert(~info.FlagDone && ~info.FlagAllowed && contains(info.Refused, 'noWorkingCopy') && isempty(info.Broken), info.Refused);
assert(isequal(state, info.StateBefore) && strcmp(state.Kind, 'library'));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% Basic fast mode - NO FIGURE, FAST MODE
% (a dry run, on the second pair of folders: it says what would happen and writes nothing)
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1: a dry run (one full gather, about 15 s)\n',figNum);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionMakeWorkingCopy, libraryFolder2, workingFolder2, 'FlagDryRun', true, 'FigNum', -1);
assert(~info.FlagDone && info.FlagDryRun && info.FlagAllowed && isempty(info.Refused) && isempty(info.Broken));
assert(info.DryRun.FlagAllowed && numel(info.DryRun.Steps) >= 5 && isstruct(info.DryRun.Folder), strjoin(info.DryRun.Steps, ' | '));
assert(isequal(state, info.StateBefore) && strcmp(state.Kind, 'library'));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore) && ~isfolder(workingFolder2), 'A dry run changed a file.');
assert(isempty(findobj('Number',figNum)));

%% BUG cases
% (none)

%% Nothing is left open
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore && numel(timerfindall) == numTimersBefore);

%% Fail conditions
if 1==0
    %% A library folder that does not exist
    fcn_CarMesh3D_actionMakeWorkingCopy(fullfile(tempdir, 'noSuchFolder_CarMesh3D', vehicleID), fullfile(tempdir, 'Working', vehicleID));

    %% A Who that is not text
    fcn_CarMesh3D_actionMakeWorkingCopy(libraryFolder2, workingFolder2, Who=5);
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
