% script_test_fcn_CarMesh3D_actionSaveLabelEdits.m
% Tests fcn_CarMesh3D_actionSaveLabelEdits: the action "save the label
% edits" (rows TR02, TR16 and TR03 of the transitions table).
%
% EVERYTHING IS DONE IN A NEW FOLDER UNDER tempdir, on one demo copy of
% 2009_Honda_Fit_Sport: it stands in as the LIBRARY's copy, in
% <test folder>\Library\<ID>, and the working copy is made beside it by
% fcn_CarMesh3D_actionMakeWorkingCopy, in <test folder>\Working\<ID>. Every
% folder handed to an action is checked against tempdir first.
%
% Expect about four minutes. The test folder is left where it is. Its path
% is printed.

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_actionSaveLabelEdits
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
testRoot = [tempname '_CarMesh3D_actionSaveLabelEdits'];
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
libraryBytes = fcn_INTERNAL_bytes(libraryFolder);
oldEdits = fcn_CarMesh3D_recordLabelEdits(workingFolder);
assert(~isempty(oldEdits), 'This test needs a vehicle that has label edits.');
% (one edit made twice: the file changes, the labels do not)
newEdits = [oldEdits(:); oldEdits(end)];

%% TEST case: a dry run says what would happen and writes nothing
% (before the DEMO case)
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: a dry run (one full gather)\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveLabelEdits, workingFolder, libraryFolder, newEdits, 'Mode', 'markCovers', 'FlagDryRun', true);
assert(~info.FlagDone && info.FlagDryRun && info.FlagAllowed && isempty(info.Refused) && isempty(info.Broken), 'Not as expected: %s', info.Reason);
assert(info.DryRun.FlagAllowed && numel(info.DryRun.Steps) >= 1 && isequal(state, info.StateBefore));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A dry run changed a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: the library folder cannot be saved into (FT04)
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: the library folder is refused (one full gather)\n', figNum);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveLabelEdits, libraryFolder, libraryFolder, newEdits, 'Mode', 'markCovers', 'Who', 'TESTER');
assert(~info.FlagDone && ~info.FlagAllowed && contains(info.Refused, 'FT04') && isempty(info.Broken), 'Not refused as expected: %s', info.Refused);
assert(isequal(state, info.StateBefore) && strcmp(state.Kind, 'library'));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% DEMO case: save label edits
figNum = 10001;
titleString = sprintf('DEMO case: save label edits');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
journalBefore = fcn_CarMesh3D_recordJournal(workingFolder);

% For automatic testing only: the two folders are under tempdir
fcn_INTERNAL_mustBeTemp(tempRoot, workingFolder, libraryFolder);

% workingFolder: the vehicle's working copy: the edits are saved in it
% libraryFolder: the vehicle's folder in the library (here a demo copy):
% it is only read
% newEdits: all the label edits the file is to hold, one structure each
% Mode: the painter's mode: 'markCovers' or 'nameLamps'
% Who: who does it
[state, info] = fcn_CarMesh3D_actionSaveLabelEdits(workingFolder, libraryFolder, newEdits, Mode='markCovers', Who='TESTER');

% Check variable types and sizes
assert(isstruct(state) && isscalar(state) && isstruct(info) && isscalar(info));
fprintf(1, '%s\n', info.Steps{:});
fprintf(1, 'Row %s. Broken promises (%d): %s\n', info.RowID, numel(info.Broken), strjoin(info.Broken, ' | '));

% Check variable values: done, row TR16 (the covers are the same), two journal lines
assert(info.FlagAllowed && isempty(info.Refused), 'Refused: %s', info.Refused);
assert(info.FlagDone && isempty(info.Broken), 'A promise is broken: %s', strjoin(info.Broken, ' | '));
assert(strcmp(info.RowID, 'TR16'), 'Row %s; covers: "%s" then "%s". %s', info.RowID, info.Records.CoversBefore, info.Records.CoversAfter, info.Records.CoversWhy);
assert(isequal(fcn_CarMesh3D_recordLabelEdits(workingFolder), newEdits), 'The file does not hold the edits given.');
journal = fcn_CarMesh3D_recordJournal(workingFolder);
assert(height(journal) == height(journalBefore) + 2 && info.JournalLinesAdded == 2);
assert(journal.Action(end) == "save label edits" && journal.Action(end-1) == "label edits saved" && journal.Who(end) == "TESTER");
assert(isequal(fcn_INTERNAL_bytes(libraryFolder), libraryBytes), 'The library folder changed.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: the same edits again: nothing changed (TR03)
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: nothing changed (two full gathers)\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveLabelEdits, workingFolder, libraryFolder, newEdits, 'Mode', 'markCovers', 'Who', 'TESTER');
assert(info.FlagDone && isempty(info.Refused) && isempty(info.Broken) && strcmp(info.RowID, 'TR03') && info.JournalLinesAdded == 0, ...
    'Not as expected: %s %s', info.Refused, strjoin(info.Broken, ' | '));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A save with nothing changed wrote a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: an edit with no picking filter is refused by the writer (FT06)
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: the writer refuses (two full gathers)\n', figNum);
badEdits = [newEdits; {struct('Name', 'an edit that picks nothing')}];
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveLabelEdits, workingFolder, libraryFolder, badEdits, 'Mode', 'markCovers', 'Who', 'TESTER');
assert(~info.FlagDone && info.FlagAllowed && contains(info.Refused, 'no picking filter') && isempty(info.Broken), ...
    'Not refused as expected: %s %s', info.Refused, strjoin(info.Broken, ' | '));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused save wrote a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: a writer that stops with an error is reported, and nothing changes (RL80)
figNum = 20007;
fprintf(1,'Figure %.0f: TEST case: the edits file cannot be written (two full gathers)\n', figNum);
% For automatic testing only: the edits file made read-only, and put back
lockedFile = fullfile(workingFolder, sprintf('labelEdits_%s.mat', vehicleID));
fcn_INTERNAL_mustBeTemp(tempRoot, lockedFile);
fileattrib(lockedFile, '-w');
cleanupLock = onCleanup(@() fileattrib(lockedFile, '+w'));
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveLabelEdits, workingFolder, libraryFolder, oldEdits, 'Mode', 'markCovers', 'Who', 'TESTER');
clear cleanupLock   % (put back)
assert(info.FlagAllowed && ~info.FlagDone && contains(info.Refused, 'stopped with an error') && isempty(info.Broken), ...
    'Not as expected: %s %s', info.Refused, strjoin(info.Broken, ' | '));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A failed save changed a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: fewer edits: the row follows the covers (TR02 or TR16)
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: only the first edit kept (two full gathers)\n', figNum);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveLabelEdits, workingFolder, libraryFolder, newEdits(1), 'Mode', 'markCovers', 'Who', 'TESTER');
fprintf(1, 'Row %s. %s\n', info.RowID, info.Records.CoversWhy);
assert(info.FlagDone && isempty(info.Refused) && isempty(info.Broken), 'Not as expected: %s %s', info.Refused, strjoin(info.Broken, ' | '));
flagSameCovers = ~isempty(info.Records.CoversBefore) && strcmp(info.Records.CoversBefore, info.Records.CoversAfter);
assert((flagSameCovers && strcmp(info.RowID, 'TR16')) || (~flagSameCovers && strcmp(info.RowID, 'TR02')));
assert(isequal(fcn_CarMesh3D_recordLabelEdits(workingFolder), newEdits(1)));
assert(isequal(fcn_INTERNAL_bytes(libraryFolder), libraryBytes), 'The library folder changed.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: "no edits" moves the file aside and deletes nothing (RL65)
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: no edits (four full gathers)\n', figNum);
editsFile = fullfile(workingFolder, sprintf('labelEdits_%s.mat', vehicleID));
fileID = fopen(editsFile, 'r');
bytesBefore = fread(fileID, Inf, '*uint8');
fclose(fileID);
journalBefore = fcn_CarMesh3D_recordJournal(workingFolder);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveLabelEdits, workingFolder, libraryFolder, {}, 'Mode', 'markCovers', 'Who', 'TESTER');
assert(info.FlagDone && isempty(info.Refused) && isempty(info.Broken) && any(strcmp(info.RowID, {'TR02', 'TR16'})), ...
    'Not as expected: %s %s', info.Refused, strjoin(info.Broken, ' | '));
assert(~isfile(editsFile) && isfile(info.Records.Writer.SetAsideFile));
fileID = fopen(info.Records.Writer.SetAsideFile, 'r');
assert(isequal(fread(fileID, Inf, '*uint8'), bytesBefore), 'The file moved aside does not have the same bytes.');
fclose(fileID);
[~, editsInfo] = fcn_CarMesh3D_recordLabelEdits(workingFolder);
prints = fcn_CarMesh3D_recordFingerprints(workingFolder);
assert(~editsInfo.Exists && isempty(prints.Labels), 'The folder does not read as "no edits saved".');
[~, listInfo] = fcn_CarMesh3D_recordFolderFingerprint(workingFolder);
assert(~any(contains(listInfo.Files, 'labeledits_')));
journal = fcn_CarMesh3D_recordJournal(workingFolder);
assert(height(journal) == height(journalBefore) + 2 && info.JournalLinesAdded == 2);
assert(journal.Action(end-1) == "label edits set aside" && journal.Action(end) == "save label edits");
assert(isequal(fcn_INTERNAL_bytes(libraryFolder), libraryBytes), 'The library folder changed.');
% (again: nothing left to remove, nothing written)
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveLabelEdits, workingFolder, libraryFolder, [], 'Mode', 'markCovers', 'Who', 'TESTER');
assert(info.FlagDone && isempty(info.Broken) && strcmp(info.RowID, 'TR03') && info.JournalLinesAdded == 0, 'Not as expected: %s %s', info.Refused, strjoin(info.Broken, ' | '));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A save with nothing changed wrote a file.');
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
% (no mode named: refused, ruling RL20)
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty figNum (one full gather)\n',figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveLabelEdits, workingFolder, libraryFolder, newEdits, 'FigNum', []);
assert(~info.FlagDone && ~info.FlagAllowed && ~isempty(info.Refused));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1 (one full gather)\n',figNum);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveLabelEdits, libraryFolder, libraryFolder, newEdits, 'Mode', 'markCovers', 'FlagDryRun', true, 'FigNum', -1);
assert(~info.FlagDone && ~info.FlagAllowed && info.FlagDryRun && ~info.DryRun.FlagAllowed && ~isempty(info.Refused));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% BUG cases
% (none)

%% Nothing is left open
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore && numel(timerfindall) == numTimersBefore);

%% Fail conditions
if 1==0
    %% A working folder that does not exist
    fcn_CarMesh3D_actionSaveLabelEdits(fullfile(tempdir, 'noSuchFolder_CarMesh3D', vehicleID), libraryFolder, newEdits, Mode='markCovers');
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
function listing = fcn_INTERNAL_bytes(folder)
% Every file under a folder as lines of text in a fixed order: its name
% inside the folder, its length, a hash of its bytes and its time of last
% change. The same lines before and after mean that nothing in it was
% written, added or removed.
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
    listing{ith_entry} = sprintf('%s|%d|%s|%.6f', fullName(numel(folder) + 2:end), numel(bytes), ...
        sprintf('%02x', typecast(digest.digest(), 'uint8')), entries(ith_entry).datenum);
end
listing = sort(listing);
end % Ends fcn_INTERNAL_bytes
