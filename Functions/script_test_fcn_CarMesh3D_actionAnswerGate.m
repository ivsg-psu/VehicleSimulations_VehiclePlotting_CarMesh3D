% script_test_fcn_CarMesh3D_actionAnswerGate.m
% Tests fcn_CarMesh3D_actionAnswerGate: the action "answer a gate" (rows
% TR04, TR05, TR06 and FT01 of the transitions table).
%
% EVERYTHING IS DONE IN A NEW FOLDER UNDER tempdir, on demo copies of
% 2009_Honda_Fit_Sport: a demo copy stands in as the LIBRARY's copy, and
% the working copy is made beside it by
% fcn_CarMesh3D_actionMakeWorkingCopy. No folder inside the repo is ever
% handed to an action: every folder is checked against tempdir first. On a
% fresh copy of the Fit the saved answers to gates 1 and 2 are out of date
% and both checks pass.
%
% CASES AND THEIR ROWS: answer No (TR06); answer Yes, check passing
% (TR04); a held gate (FT01); the library folder (FT04); a gate with no
% check (ruling RL26); the writer's refusal (FT06); a dry run.
%
% NOT TESTED: TR05 (Yes with a failing check): no check of the Fit fails,
% and this test does not edit its mesh.
%
% A full gather takes about 15 seconds: expect about five minutes. The test
% folder is left where it is. Its path is printed.

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_actionAnswerGate
%   % * First write (drafted with Claude)
%   % * The repeat that writes nothing is checked against row TR21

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
testRoot = [tempname '_CarMesh3D_actionAnswerGate'];
mkdir(fullfile(testRoot, 'Library'));
mkdir(fullfile(testRoot, 'Working'));
testRoot = char(java.io.File(testRoot).getCanonicalPath());
fprintf(1, 'The test folder is: %s (it is left there: nothing is deleted by code)\n', testRoot);
demoFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=fullfile(testRoot, 'Library'), FigNum=-1);
libraryFolder = demoFiles.Folder;
workingFolder = fullfile(testRoot, 'Working', vehicleID);
fcn_INTERNAL_mustBeTemp(tempRoot, libraryFolder, workingFolder);
assert(~strcmpi(libraryFolder, demoFiles.SourceFolder));
fprintf(1,'Making the working copy (two full gathers, about 35 s)...\n');
[~, copyInfo] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionMakeWorkingCopy, libraryFolder, workingFolder, 'Who', 'TESTER', 'FigNum', -1);
assert(isempty(copyInfo.Refused), 'The working copy could not be made: %s', copyInfo.Refused);
libraryBytes = fcn_INTERNAL_bytes(libraryFolder);

%% TEST case: a dry run says what would happen and writes nothing
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: a dry run (about 15 s)\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionAnswerGate, workingFolder, libraryFolder, 1, 'Yes', 'FlagDryRun', true);
assert(~info.FlagDone && info.FlagDryRun && info.FlagAllowed && isempty(info.Refused) && isempty(info.Broken), 'Dry run: %s', info.Refused);
assert(info.DryRun.FlagAllowed && numel(info.DryRun.Steps) == 1);
assert(isequal(state, info.StateBefore) && strcmp(state.Gates(1).State, 'stale'));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A dry run changed a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: refused on the library folder (FT04), and for a held gate with no check
% (on the fresh copy gate 1 is out of date, so it holds gate 3: FT01)
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: two refusals (about 30 s)\n', figNum);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionAnswerGate, libraryFolder, libraryFolder, 1, 'Yes', 'Who', 'TESTER');
assert(~info.FlagDone && ~info.FlagAllowed && contains(info.Refused, 'FT04') && isempty(info.Broken), 'Not refused as expected: %s', info.Refused);
assert(isequal(state, info.StateBefore) && strcmp(state.Kind, 'library'));
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionAnswerGate, workingFolder, libraryFolder, 3, 'Yes', 'Who', 'TESTER');
assert(~info.FlagDone && ~info.FlagAllowed && contains(info.Refused, 'FT01'), 'Not refused as expected: %s', info.Refused);
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: an answer the writer refuses writes nothing
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: the writer''s refusal (about 30 s)\n', figNum);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionAnswerGate, workingFolder, libraryFolder, 1, 'Maybe', 'Who', 'TESTER');
assert(info.FlagAllowed && ~info.FlagDone && contains(info.Refused, 'Yes or No') && isempty(info.Broken), '%s | %s', info.Refused, strjoin(info.Broken, ' | '));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused answer changed a file.');
assert(isempty(findobj('Number',figNum)));

%% DEMO case: answer gate 1 with No
figNum = 10001;
titleString = sprintf('DEMO case: answer gate 1 with No');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
fprintf(1,'Answering (two full gathers, about 30 s)...\n');
journalBefore = fcn_CarMesh3D_recordJournal(workingFolder, FigNum=-1);

% For automatic testing only: the two folders are under tempdir
fcn_INTERNAL_mustBeTemp(tempRoot, workingFolder, libraryFolder);

% workingFolder: the vehicle's working copy, where the answer is saved
% libraryFolder: the vehicle's folder in the library (here a demo copy)
% 1: the gate's number
% 'No': the answer
% Who: who answers
[state, info] = fcn_CarMesh3D_actionAnswerGate(workingFolder, libraryFolder, 1, 'No', Who='TESTER');

% Check variable types and sizes
assert(isstruct(state) && isscalar(state) && isstruct(info) && isscalar(info));
fprintf(1, '%s\n', info.Steps{:});

% Check variable values: row TR06
assert(info.FlagDone && isempty(info.Broken), 'Refused "%s"; broken: %s', info.Refused, strjoin(info.Broken, ' | '));
assert(strcmp(info.RowID, 'TR06') && info.JournalLinesAdded == 1);
assert(strcmp(state.Gates(1).State, 'failed') && all([state.Gates(2:end).FlagHeld]));
answers = fcn_CarMesh3D_recordAnswers(workingFolder, FigNum=-1);
assert(any(answers.Key == "lampsAndGlass" & answers.Answer == "No" & answers.Who == "TESTER" & answers.Problem));
journal = fcn_CarMesh3D_recordJournal(workingFolder, FigNum=-1);
assert(height(journal) == height(journalBefore) + 1 && strcmp(char(journal.Action(end)), 'answered lampsAndGlass: No'));
assert(isequal(fcn_INTERNAL_bytes(libraryFolder), libraryBytes), 'The library folder changed.');

% Nothing is plotted
assert(isempty(findobj('Number',figNum)));

%% TEST case: a held gate cannot be answered (FT01)
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: gate 2 is held (about 15 s)\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionAnswerGate, workingFolder, libraryFolder, 2, 'Yes', 'Who', 'TESTER');
assert(~info.FlagDone && ~info.FlagAllowed && contains(info.Refused, 'FT01') && isempty(info.Broken), 'Not refused as expected: %s', info.Refused);
assert(isequal(state, info.StateBefore) && state.Gates(2).FlagHeld);
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: gate 1 Yes passes it (TR04); the same answer again writes nothing; then gate 2
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: Yes to gate 1, again, and to gate 2 (about 90 s)\n', figNum);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionAnswerGate, workingFolder, libraryFolder, 1, 'yes', 'Who', 'TESTER');
assert(info.FlagDone && isempty(info.Broken), 'Refused "%s"; broken: %s', info.Refused, strjoin(info.Broken, ' | '));
assert(strcmp(info.RowID, 'TR04') && info.JournalLinesAdded == 1 && strcmp(state.Gates(1).State, 'passed') && ~state.Gates(2).FlagHeld);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionAnswerGate, workingFolder, libraryFolder, 1, 'Yes', 'Who', 'TESTER');
assert(info.FlagDone && isempty(info.Refused) && isempty(info.Broken) && strcmp(info.RowID, 'TR21') && info.JournalLinesAdded == 0 ...
    && ~info.Records.Writer.FlagWritten, '%s | %s', info.Refused, strjoin(info.Broken, ' | '));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A repeated answer changed a file.');
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionAnswerGate, workingFolder, libraryFolder, 2, 'Yes', 'Who', 'TESTER');
assert(info.FlagDone && isempty(info.Broken), 'Refused "%s"; broken: %s', info.Refused, strjoin(info.Broken, ' | '));
assert(strcmp(info.RowID, 'TR04') && strcmp(state.Gates(2).State, 'passed'));
assert(isequal(fcn_INTERNAL_bytes(libraryFolder), libraryBytes), 'The library folder changed.');
% (gate 3, now not held: refused because it has no check, ruling RL26)
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionAnswerGate, workingFolder, libraryFolder, 3, 'Yes', 'Who', 'TESTER');
assert(~info.FlagDone && ~info.FlagAllowed && contains(info.Refused, 'no check'), 'Not refused as expected: %s', info.Refused);
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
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
% (not run separately: every run of this action reads the folder whole;
% the fast mode call below covers it)

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1 (about 15 s)\n',figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionAnswerGate, libraryFolder, libraryFolder, 1, 'No', 'FlagDryRun', true, 'FigNum', -1);
assert(~info.FlagDone && ~info.FlagAllowed && info.FlagDryRun && ~isempty(info.Refused));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% BUG cases
% (none)

%% Nothing is left open
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore && numel(timerfindall) == numTimersBefore);

%% Fail conditions
if 1==0
    %% A working folder that does not exist
    fcn_CarMesh3D_actionAnswerGate(fullfile(tempdir, 'noSuchFolder_CarMesh3D', vehicleID), libraryFolder, 1, 'Yes');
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
