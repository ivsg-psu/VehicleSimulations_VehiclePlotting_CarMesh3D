% script_test_fcn_CarMesh3D_actionSetAside.m
% Tests fcn_CarMesh3D_actionSetAside: the action "set a working copy
% aside" (row TR14 of the transitions table; rulings RL30 and RL61 of the
% process design's section 11.9).
%
% EVERYTHING IS DONE IN A NEW FOLDER UNDER tempdir, on demo copies of
% 2009_Honda_Fit_Sport: a demo copy stands in as the LIBRARY's copy, in
% <test folder>\Library\<ID>; the working copy is made beside it by
% fcn_CarMesh3D_actionMakeWorkingCopy, in <test folder>\Working\<ID>; and
% the set-aside copy lands in <test folder>\Working\<ID>_setAside_<time>.
% No folder inside the repo is ever handed to an action: every folder is
% checked against tempdir first.
%
% A full gather takes about 15 seconds, and this script makes about seven
% of them: expect two to three minutes. The test folder is left where it
% is: nothing is deleted by code. Its path is printed.

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_actionSetAside
%   % * First write (drafted with Claude)

% TO-DO:
%
% (none)

%% Set up the workspace
close all;

% For automatic testing only: the test folders under tempdir, the working
% copy, and what must be the same at the end
vehicleID = '2009_Honda_Fit_Sport';
numFiguresBefore = numel(findall(groot, 'Type', 'figure'));
numTimersBefore = numel(timerfindall);
tempRoot = char(java.io.File(tempdir).getCanonicalPath());
testRoot = [tempname '_CarMesh3D_actionSetAside'];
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
% (something a person did in the copy, so that it is worth setting aside)
fileID = fopen(fullfile(workingFolder, 'notesOfTheTest.txt'), 'w');
fprintf(fileID, 'unfinished work\n');
fclose(fileID);
libraryBytes = fcn_INTERNAL_bytes(libraryFolder);
oldCopyBytes = fcn_INTERNAL_bytes(workingFolder);

%% TEST case: a dry run says what would happen and writes nothing
% (before the DEMO case, which needs the working copy as it is)
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: a dry run (one full gather, about 15 s)\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSetAside, workingFolder, libraryFolder, 'FlagDryRun', true);
assert(~info.FlagDone && info.FlagDryRun && info.FlagAllowed && isempty(info.Refused) && isempty(info.Broken) && isempty(info.SetAsideFolder));
assert(info.DryRun.FlagAllowed && numel(info.DryRun.Steps) >= 2 && isstruct(info.DryRun.Folder), strjoin(info.DryRun.Steps, ' | '));
assert(isequal(state, info.StateBefore) && strcmp(state.Kind, 'working'));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A dry run changed a file.');
assert(isempty(findobj('Number',figNum)));

%% DEMO case: set a working copy aside and start again from the library
figNum = 10001;
titleString = sprintf('DEMO case: set a working copy aside and start again from the library');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
fprintf(1,'Setting the copy aside and making a fresh one (four full gathers, about 70 s)...\n');

% For automatic testing only: the two folders are under tempdir
fcn_INTERNAL_mustBeTemp(tempRoot, workingFolder, libraryFolder);

% workingFolder: the vehicle's working copy
% libraryFolder: the vehicle's folder in the library (here a demo copy)
% Who: who does it, for the records and the journal
[state, info] = fcn_CarMesh3D_actionSetAside(workingFolder, libraryFolder, Who='TESTER');

% Check variable types and sizes
assert(isstruct(state) && isscalar(state) && isstruct(info) && isscalar(info));
assert(all(isfield(info, {'FlagDone', 'Refused', 'Broken', 'NotChecked', 'FilesWritten', 'JournalLinesAdded', 'StateBefore', 'Seconds', ...
    'FlagDryRun', 'LibraryFolder', 'WorkingFolder', 'SetAsideFolder', 'Steps', 'Rename', 'MakeWorkingCopy', 'DryRun'})));
fprintf(1, '%s\n', info.Steps{:});
fprintf(1, 'Broken promises (%d): %s\n', numel(info.Broken), strjoin(info.Broken, ' | '));
fprintf(1, 'Not checked (%d): %s\n', numel(info.NotChecked), strjoin(info.NotChecked, ' | '));

% Check variable values: it ran to its end; the old copy has the set-aside name, beside the working copy
assert(info.FlagAllowed && isempty(info.Refused), 'Refused: %s', info.Refused);
assert(strcmp(info.RowID, 'TR14') && strcmpi(info.FolderAfter, workingFolder) && strcmp(info.StateBefore.Kind, 'working'));
setAsideFolder = info.SetAsideFolder;
fcn_INTERNAL_mustBeTemp(tempRoot, setAsideFolder);
[setAsideParent, setAsideName] = fileparts(setAsideFolder);
assert(strcmpi(setAsideParent, fileparts(workingFolder)) && ~isempty(regexp(setAsideName, ['^' vehicleID '_setAside_\d{4}_\d{2}_\d{2}_\d{6}$'], 'once')), setAsideName);
assert(isfolder(setAsideFolder) && isfolder(workingFolder));
assert(info.FlagDone && isempty(info.Broken), 'A promise is broken: %s', strjoin(info.Broken, ' | '));

% Nothing is plotted
assert(isempty(findobj('Number',figNum)));

%% TEST case: every file of the old copy is byte for byte the same under the new name
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: the set-aside copy\n', figNum);
assert(isequal(fcn_INTERNAL_bytes(setAsideFolder), oldCopyBytes), 'A file of the set-aside copy changed (its bytes or its time).');
% (gather knows the folder as a set-aside copy, by its name)
setAsideFacts = fcn_CarMesh3D_processGather(setAsideFolder);
assert(strcmp(setAsideFacts.Kind, 'setAside') && strcmp(setAsideFacts.ID, vehicleID));
% (what the action's own check could not compare is said, not hidden)
assert(any(contains(info.NotChecked, 'SetAsideFiles')));
assert(isempty(findobj('Number',figNum)));

%% TEST case: the fresh copy is a valid working copy, and the library is as it was
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: the fresh copy and the library\n', figNum);
assert(isequal(fcn_INTERNAL_bytes(libraryFolder), libraryBytes), 'The library folder changed.');
assert(strcmp(state.Kind, 'working') && isequal(state.Flags.isWorkingCopy, true) && isequal(state.Flags.libraryUnchanged, true));
findingCodes = cell(1, 0);
if ~isempty(state.Findings)
    findingCodes = {state.Findings.Code};
end
assert(~any(ismember(findingCodes, {'ON08', 'ON11'})), 'Findings of the fresh copy: %s', strjoin(findingCodes, ', '));
assert(~isfile(fullfile(workingFolder, 'notesOfTheTest.txt')) && isfile(fullfile(setAsideFolder, 'notesOfTheTest.txt')));
startRecord = fcn_CarMesh3D_recordRestedOn(workingFolder, 'start');
libraryFolderPrint = fcn_CarMesh3D_recordFolderFingerprint(libraryFolder);
assert(strcmp(startRecord.Fingerprints.Folder, libraryFolderPrint.Fingerprint) && strcmp(startRecord.Who, 'TESTER'));
% (the row's one journal line is the fresh copy's "working copy made")
journal = fcn_CarMesh3D_recordJournal(workingFolder);
assert(nnz(journal.Action == "working copy made") == 1 && journal.Who(end) == "TESTER" && info.JournalLinesAdded == height(journal));
% (besides it, one line of each record writer: start, build inputs, flips rested-on)
assert(height(journal) == 4, 'The fresh copy''s journal: %s', strjoin(journal.Action, '; '));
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
% (a set-aside copy cannot itself be set aside: it is no working copy. A
% refused action writes nothing and returns the state before.)
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty figNum: a set-aside copy is refused\n',figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSetAside, setAsideFolder, libraryFolder, 'FigNum', []);
assert(~info.FlagDone && ~info.FlagAllowed && ~isempty(info.Refused) && isempty(info.Broken) && isempty(info.SetAsideFolder));
assert(isequal(state, info.StateBefore) && strcmp(state.Kind, 'setAside'));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% Basic fast mode - NO FIGURE, FAST MODE
% (the library's copy cannot be set aside: refused, and nothing written)
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1: the library folder is refused (one full gather, about 15 s)\n',figNum);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSetAside, libraryFolder, libraryFolder, 'FigNum', -1);
assert(~info.FlagDone && ~info.FlagAllowed && contains(info.Refused, 'FT04') && isempty(info.SetAsideFolder), 'Not refused as expected: %s', info.Refused);
assert(isequal(state, info.StateBefore) && strcmp(state.Kind, 'library'));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: folders that do not belong together are refused, not an error
% (a set-aside folder given as the library: its name is not the vehicle's)
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: folders that do not belong together\n', figNum);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSetAside, workingFolder, setAsideFolder, 'FigNum', -1);
assert(~info.FlagDone && ~info.FlagAllowed && contains(info.Refused, 'do not belong together') && contains(info.Refused, 'same vehicle'), info.Refused);
assert(isempty(state) && isempty(info.Broken) && isempty(info.SetAsideFolder));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% BUG cases
% (none)

%% Nothing is left open
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore && numel(timerfindall) == numTimersBefore);

%% Fail conditions
if 1==0
    %% A working folder that does not exist
    fcn_CarMesh3D_actionSetAside(fullfile(tempdir, 'noSuchFolder_CarMesh3D', vehicleID), libraryFolder);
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
