% script_test_fcn_CarMesh3D_actionSaveLampFunctions.m
% Tests fcn_CarMesh3D_actionSaveLampFunctions: the action "save the lamp
% functions" (rows TR09 and TR03 of the transitions table).
%
% EVERYTHING IS DONE IN A NEW FOLDER UNDER tempdir, on one demo copy of
% 2009_Honda_Fit_Sport: it stands in as the LIBRARY's copy, in
% <test folder>\Library\<ID>, and the working copy is made beside it by
% fcn_CarMesh3D_actionMakeWorkingCopy, in <test folder>\Working\<ID>. Every
% folder handed to an action is checked against tempdir first.
%
% In a fresh working copy gates 1 and 2 are not passed, so the save is
% refused. The test then answers both through layer 1, each on its check's
% fingerprint.
%
% Expect about three minutes. The test folder is left where it is. Its path
% is printed.

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_actionSaveLampFunctions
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
testRoot = [tempname '_CarMesh3D_actionSaveLampFunctions'];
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
lampFile = fullfile(workingFolder, sprintf('lampFunctions_%s.csv', vehicleID));
% (the matrix as read now, with one value of the first lamp changed)
oldTable = fcn_CarMesh3D_lampFunctions(workingFolder, FigNum=-1);
newTable = oldTable;
newTable.LowBeam(1) = 0.5;
if oldTable.LowBeam(1) == 0.5
    newTable.LowBeam(1) = 0.25;
end
newTable.Default{1} = 'edited';
newTable.Source{1} = 'set by the test';

%% TEST case: refused while gate 1 is not passed
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: gate 1 not passed (one full gather)\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveLampFunctions, workingFolder, libraryFolder, newTable, 'Who', 'TESTER');
assert(~info.FlagDone && ~info.FlagAllowed && contains(info.Refused, 'gate 1') && isempty(info.Broken), 'Not refused as expected: %s', info.Refused);
assert(isequal(state, info.StateBefore) && strcmp(state.Kind, 'working'));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: the library folder cannot be saved into
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: the library folder is refused (one full gather)\n', figNum);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveLampFunctions, libraryFolder, libraryFolder, newTable, 'Who', 'TESTER');
assert(~info.FlagDone && ~info.FlagAllowed && ~isempty(info.Refused) && isempty(info.Broken), 'Not refused as expected: %s', info.Refused);
assert(strcmp(state.Kind, 'library'));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% For automatic testing only: gates 1 and 2 answered Yes, through layer 1
fprintf(1,'Reading the gates'' checks (one full gather), then answering them...\n');
context = fcn_CarMesh3D_actionBegin(workingFolder, 'saveLampFunctions', LibraryFolder=libraryFolder);
for ith_gate = 1:2
    gateFact = context.Facts.Gate(ith_gate);
    assert(gateFact.Ran && gateFact.Pass, 'The check of gate %d did not run or does not pass on the Fit: %s %s', ith_gate, gateFact.Problem, gateFact.CheckText);
    [~, ~, answerInfo] = fcn_CarMesh3D_recordAnswers(workingFolder, Key=gateFact.Key, Answer='Yes', Fingerprint=gateFact.Fingerprint, Who='TESTER');
    assert(answerInfo.FlagWritten, answerInfo.Refused);
end

%% TEST case: a dry run says what would happen and writes nothing
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: a dry run (one full gather)\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveLampFunctions, workingFolder, libraryFolder, newTable, 'FlagDryRun', true);
assert(~info.FlagDone && info.FlagDryRun && info.FlagAllowed && isempty(info.Refused), 'Not as expected: %s', info.Reason);
assert(info.DryRun.FlagAllowed && numel(info.DryRun.Steps) >= 1 && isequal(state, info.StateBefore));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A dry run changed a file.');
assert(isempty(findobj('Number',figNum)));

%% DEMO case: save lamp functions
figNum = 10001;
titleString = sprintf('DEMO case: save lamp functions');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
journalBefore = fcn_CarMesh3D_recordJournal(workingFolder);

% For automatic testing only: the two folders are under tempdir
fcn_INTERNAL_mustBeTemp(tempRoot, workingFolder, libraryFolder);

% workingFolder: the vehicle's working copy: the matrix is saved in it
% libraryFolder: the vehicle's folder in the library (here a demo copy):
% it is only read
% newTable: the matrix, its changed rows marked 'edited'
% Who: who does it
[state, info] = fcn_CarMesh3D_actionSaveLampFunctions(workingFolder, libraryFolder, newTable, Who='TESTER');

% Check variable types and sizes
assert(isstruct(state) && isscalar(state) && isstruct(info) && isscalar(info));
fprintf(1, '%s\n', info.Steps{:});
fprintf(1, 'Row %s. Broken promises (%d): %s\n', info.RowID, numel(info.Broken), strjoin(info.Broken, ' | '));

% Check variable values: done, row TR09, one journal line
assert(info.FlagAllowed && isempty(info.Refused), 'Refused: %s', info.Refused);
assert(info.FlagDone && isempty(info.Broken) && strcmp(info.RowID, 'TR09'), 'A promise is broken: %s', strjoin(info.Broken, ' | '));
assert(isfile(lampFile));
savedTable = fcn_CarMesh3D_lampFunctions(workingFolder, FigNum=-1);
assert(isequal(savedTable.Unit, newTable.Unit) && savedTable.LowBeam(1) == newTable.LowBeam(1) ...
    && strcmp(savedTable.Default{1}, 'edited') && strcmp(savedTable.Source{1}, 'set by the test'), 'The file does not hold what was given.');
journal = fcn_CarMesh3D_recordJournal(workingFolder);
assert(height(journal) == height(journalBefore) + 1 && info.JournalLinesAdded == 1);
assert(journal.Action(end) == "save lamp functions" && journal.Who(end) == "TESTER");
assert(isequal(fcn_INTERNAL_bytes(libraryFolder), libraryBytes), 'The library folder changed.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: the same matrix again: nothing changed (TR03)
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: nothing changed (two full gathers)\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveLampFunctions, workingFolder, libraryFolder, newTable, 'Who', 'TESTER');
assert(info.FlagDone && isempty(info.Refused) && isempty(info.Broken) && strcmp(info.RowID, 'TR03') && info.JournalLinesAdded == 0, ...
    'Not as expected: %s %s', info.Refused, strjoin(info.Broken, ' | '));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A save with nothing changed wrote a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: a matrix the writer would not keep as given is refused
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: an edited row given back as a default (two full gathers)\n', figNum);
backTable = newTable;
backTable.LowBeam(1) = oldTable.LowBeam(1);
backTable.Default{1} = 'yes';
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveLampFunctions, workingFolder, libraryFolder, backTable, 'Who', 'TESTER');
assert(~info.FlagDone && info.FlagAllowed && contains(info.Refused, 'would not be saved as given') && isempty(info.Broken), ...
    'Not refused as expected: %s %s', info.Refused, strjoin(info.Broken, ' | '));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused save wrote a file.');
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
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty figNum (one full gather)\n',figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveLampFunctions, libraryFolder, libraryFolder, newTable, 'FigNum', []);
assert(~info.FlagDone && ~info.FlagAllowed && ~isempty(info.Refused));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1 (one full gather)\n',figNum);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveLampFunctions, libraryFolder, libraryFolder, newTable, 'FlagDryRun', true, 'FigNum', -1);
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
    fcn_CarMesh3D_actionSaveLampFunctions(fullfile(tempdir, 'noSuchFolder_CarMesh3D', vehicleID), libraryFolder, newTable);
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
