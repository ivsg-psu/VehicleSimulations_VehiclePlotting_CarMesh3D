% script_test_fcn_CarMesh3D_actionSaveFaceFlips.m
% Tests fcn_CarMesh3D_actionSaveFaceFlips: the action "save the face flips"
% (rows TR07, TR19, TR03 and FT03 of the transitions table).
%
% EVERYTHING IS DONE IN A NEW FOLDER UNDER tempdir, on one demo copy of
% 2009_Honda_Fit_Sport: it stands in as the LIBRARY's copy, in
% <test folder>\Library\<ID>, and the working copy is made beside it by
% fcn_CarMesh3D_actionMakeWorkingCopy, in <test folder>\Working\<ID>. Every
% folder handed to an action is checked against tempdir first.
%
% In a fresh working copy gate 1 is not passed, so flips are refused (FT03).
% The test then answers gate 1 through layer 1, on its check's fingerprint.
%
% Expect about five minutes. The test folder is left where it is. Its path
% is printed.

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_actionSaveFaceFlips
%   % * First write (drafted with Claude)
%   % * The dead end of RL77 and row TR19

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
testRoot = [tempname '_CarMesh3D_actionSaveFaceFlips'];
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
oldFlips = fcn_CarMesh3D_recordFaceFlips(workingFolder);
assert(~isempty(oldFlips.Points), 'This test needs a vehicle that has face flips.');
% (the flips without the last one)
newFlips = struct('Points', oldFlips.Points(1:end-1, :), 'Normals', oldFlips.Normals(1:end-1, :), 'NumFaces', oldFlips.NumFaces);

%% TEST case: flips while gate 1 is not passed are refused (FT03)
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: gate 1 not passed (one full gather)\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveFaceFlips, workingFolder, libraryFolder, newFlips, 'Who', 'TESTER');
assert(~info.FlagDone && ~info.FlagAllowed && contains(info.Refused, 'FT03') && isempty(info.Broken), 'Not refused as expected: %s', info.Refused);
assert(isequal(state, info.StateBefore) && strcmp(state.Kind, 'working'));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: the library folder cannot be saved into
% (allowed names one row: here gate 1 is not passed in the library either,
% so it names FT03 before it would name FT04)
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: the library folder is refused (one full gather)\n', figNum);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveFaceFlips, libraryFolder, libraryFolder, newFlips, 'Who', 'TESTER');
assert(~info.FlagDone && ~info.FlagAllowed && contains(info.Refused, {'FT03', 'FT04'}) && isempty(info.Broken), 'Not refused as expected: %s', info.Refused);
assert(strcmp(state.Kind, 'library'));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% For automatic testing only: gate 1 answered Yes, through layer 1
fprintf(1,'Reading gate 1''s check (one full gather), then answering it...\n');
context = fcn_CarMesh3D_actionBegin(workingFolder, 'saveFaceFlips', LibraryFolder=libraryFolder);
gateFact = context.Facts.Gate(1);
assert(gateFact.Ran && gateFact.Pass, 'The check of gate 1 did not run or does not pass on the Fit: %s %s', gateFact.Problem, gateFact.CheckText);
[~, ~, answerInfo] = fcn_CarMesh3D_recordAnswers(workingFolder, Key=gateFact.Key, Answer='Yes', Fingerprint=gateFact.Fingerprint, Who='TESTER');
assert(answerInfo.FlagWritten, answerInfo.Refused);

%% TEST case: a dry run says what would happen and writes nothing
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: a dry run (one full gather)\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveFaceFlips, workingFolder, libraryFolder, newFlips, 'FlagDryRun', true);
assert(~info.FlagDone && info.FlagDryRun && info.FlagAllowed && isempty(info.Refused), 'Not as expected: %s', info.Reason);
assert(info.DryRun.FlagAllowed && numel(info.DryRun.Steps) >= 1 && isequal(state, info.StateBefore));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A dry run changed a file.');
assert(isempty(findobj('Number',figNum)));

%% DEMO case: save face flips
figNum = 10001;
titleString = sprintf('DEMO case: save face flips');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
journalBefore = fcn_CarMesh3D_recordJournal(workingFolder);

% For automatic testing only: the two folders are under tempdir
fcn_INTERNAL_mustBeTemp(tempRoot, workingFolder, libraryFolder);

% workingFolder: the vehicle's working copy: the flips are saved in it
% libraryFolder: the vehicle's folder in the library (here a demo copy):
% it is only read
% newFlips: all the flips the file is to hold: Points, Normals, NumFaces
% Who: who does it
[state, info] = fcn_CarMesh3D_actionSaveFaceFlips(workingFolder, libraryFolder, newFlips, Who='TESTER');

% Check variable types and sizes
assert(isstruct(state) && isscalar(state) && isstruct(info) && isscalar(info));
fprintf(1, '%s\n', info.Steps{:});
fprintf(1, 'Row %s. Broken promises (%d): %s\n', info.RowID, numel(info.Broken), strjoin(info.Broken, ' | '));

% Check variable values: done, row TR07, three journal lines
assert(info.FlagAllowed && isempty(info.Refused), 'Refused: %s', info.Refused);
assert(info.FlagDone && isempty(info.Broken) && strcmp(info.RowID, 'TR07'), 'A promise is broken: %s', strjoin(info.Broken, ' | '));
savedFlips = fcn_CarMesh3D_recordFaceFlips(workingFolder);
assert(isequal(savedFlips.Points, newFlips.Points) && isequal(savedFlips.Normals, newFlips.Normals) ...
    && isequal(savedFlips.NumFaces, newFlips.NumFaces) && strcmp(savedFlips.Who, 'TESTER'), 'The file does not hold the flips given.');
prints = fcn_CarMesh3D_recordFingerprints(workingFolder);
restedOn = fcn_CarMesh3D_recordRestedOn(workingFolder, 'flips');
assert(isequal(restedOn.Fingerprints, struct('Covers', info.Records.Covers, 'Flips', prints.Flips)) && ~isempty(info.Records.Covers));
journal = fcn_CarMesh3D_recordJournal(workingFolder);
assert(height(journal) == height(journalBefore) + 3 && info.JournalLinesAdded == 3);
assert(journal.Action(end) == "save face flips" && journal.Who(end) == "TESTER");
assert(isequal(fcn_INTERNAL_bytes(libraryFolder), libraryBytes), 'The library folder changed.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: the same flips again: nothing changed (TR03)
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: nothing changed (two full gathers)\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveFaceFlips, workingFolder, libraryFolder, newFlips, 'Who', 'TESTER');
assert(info.FlagDone && isempty(info.Refused) && isempty(info.Broken) && strcmp(info.RowID, 'TR03') && info.JournalLinesAdded == 0, ...
    'Not as expected: %s %s', info.Refused, strjoin(info.Broken, ' | '));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A save with nothing changed wrote a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: flips the writer refuses (FT06)
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: the writer refuses (two full gathers)\n', figNum);
badFlips = newFlips;
badFlips.Points(1, 1) = NaN;
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveFaceFlips, workingFolder, libraryFolder, badFlips, 'Who', 'TESTER');
assert(~info.FlagDone && info.FlagAllowed && contains(info.Refused, 'finite') && isempty(info.Broken), ...
    'Not refused as expected: %s %s', info.Refused, strjoin(info.Broken, ' | '));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused save wrote a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: a writer that stops with an error is reported, and nothing changes (RL80)
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: the flips file cannot be written (two full gathers)\n', figNum);
% For automatic testing only: the flips file made read-only, and put back
lockedFile = fullfile(workingFolder, sprintf('faceFlips_%s.mat', vehicleID));
fcn_INTERNAL_mustBeTemp(tempRoot, lockedFile);
fileattrib(lockedFile, '-w');
cleanupLock = onCleanup(@() fileattrib(lockedFile, '+w'));
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveFaceFlips, workingFolder, libraryFolder, oldFlips, 'Who', 'TESTER');
clear cleanupLock   % (put back)
assert(info.FlagAllowed && ~info.FlagDone && contains(info.Refused, 'stopped with an error') && isempty(info.Broken), ...
    'Not as expected: %s %s', info.Refused, strjoin(info.Broken, ' | '));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A failed save changed a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: the same flips confirmed after the covers changed (TR19, RL77)
% As a person goes through it, on a working copy of its own: gate 1 Yes,
% flips saved, a label save that changes the covers, gate 1 Yes again, and
% then the SAME flips saved.
figNum = 20007;
fprintf(1,'Figure %.0f: TEST case: the same flips on changed covers (about two minutes)\n', figNum);
% For automatic testing only: the second demo copy and its working copy
mkdir(fullfile(testRoot, 'second', 'Library'));
mkdir(fullfile(testRoot, 'second', 'Working'));
secondFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=fullfile(testRoot, 'second', 'Library'), FigNum=-1);
secondLibrary = secondFiles.Folder;
secondWorking = fullfile(testRoot, 'second', 'Working', vehicleID);
fcn_INTERNAL_mustBeTemp(tempRoot, secondLibrary, secondWorking);
assert(~strcmpi(secondLibrary, secondFiles.SourceFolder));
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionMakeWorkingCopy, secondLibrary, secondWorking, 'Who', 'TESTER', 'FigNum', -1);
assert(isempty(info.Refused), 'The working copy could not be made: %s', info.Refused);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionAnswerGate, secondWorking, secondLibrary, 1, 'Yes', 'Who', 'TESTER');
assert(info.FlagDone, 'Gate 1: %s %s', info.Refused, strjoin(info.Broken, ' | '));
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveFaceFlips, secondWorking, secondLibrary, newFlips, 'Who', 'TESTER');
assert(info.FlagDone && strcmp(info.RowID, 'TR07'), '%s %s', info.Refused, strjoin(info.Broken, ' | '));

% (two plain body faces painted as glass, picked by their centres as the
% painter picks them: they become covers)
labeledMesh = fcn_CarMesh3D_meshForm(secondWorking, 'labeled', FigNum=-1);
bodyIndex = find(strcmp(labeledMesh.LabelPartNames, 'body'), 1);
bodyFaces = find(labeledMesh.LabelFacePart == bodyIndex & ~any(labeledMesh.LabelFaceAlsoParts, 2), 2);
assert(numel(bodyFaces) == 2, 'The labeled mesh has no two plain body faces.');
faceCentres = zeros(2, 3);
for ithFace = 1:2
    faceCentres(ithFace, :) = mean(labeledMesh.Vertices(labeledMesh.Faces(bodyFaces(ithFace), :), :), 1);
end
glassEdit = struct('Part', 'glass', 'Name', 'test: two body faces painted as glass', 'Points', faceCentres, 'PointTolerance', 0.005);
secondEdits = fcn_CarMesh3D_recordLabelEdits(secondWorking);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveLabelEdits, secondWorking, secondLibrary, [secondEdits(:); {glassEdit}], 'Mode', 'markCovers', 'Who', 'TESTER');
assert(info.FlagDone && strcmp(info.RowID, 'TR02'), 'Row %s: %s %s', info.RowID, info.Refused, strjoin(info.Broken, ' | '));
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionAnswerGate, secondWorking, secondLibrary, 1, 'Yes', 'Who', 'TESTER');
assert(info.FlagDone, 'Gate 1 again: %s %s', info.Refused, strjoin(info.Broken, ' | '));

% THE DEAD END: step 2 is out of date and gate 2 cannot be answered
assert(strcmp(state.Steps(2).State, 'outOfDate'), 'Step 2 reads %s: %s', state.Steps(2).State, state.Steps(2).Reason);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionAnswerGate, secondWorking, secondLibrary, 2, 'Yes', 'Who', 'TESTER');
assert(~info.FlagAllowed && ~info.FlagDone && ~isempty(info.Refused), 'Gate 2 was not refused.');
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused answer changed a file.');

% THE WAY OUT: the same flips saved
listingBefore = fcn_INTERNAL_bytes(secondWorking);
flipsLineBefore = listingBefore(startsWith(listingBefore, 'faceFlips_'));
assert(numel(flipsLineBefore) == 1);
restedBefore = fcn_CarMesh3D_recordRestedOn(secondWorking, 'flips');
journalBefore = fcn_CarMesh3D_recordJournal(secondWorking);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveFaceFlips, secondWorking, secondLibrary, newFlips, 'Who', 'TESTER');
assert(info.FlagDone && isempty(info.Refused) && isempty(info.Broken) && strcmp(info.RowID, 'TR19'), ...
    'Row %s: %s %s', info.RowID, info.Refused, strjoin(info.Broken, ' | '));
listingAfter = fcn_INTERNAL_bytes(secondWorking);
assert(isequal(listingAfter(startsWith(listingAfter, 'faceFlips_')), flipsLineBefore), 'The flips file was rewritten.');
restedAfter = fcn_CarMesh3D_recordRestedOn(secondWorking, 'flips');
assert(~strcmp(restedAfter.Fingerprints.Covers, restedBefore.Fingerprints.Covers) ...
    && strcmp(restedAfter.Fingerprints.Covers, info.Records.Covers) ...
    && strcmp(restedAfter.Fingerprints.Flips, restedBefore.Fingerprints.Flips), 'The rested-on record does not hold the covers of now.');
journal = fcn_CarMesh3D_recordJournal(secondWorking);
assert(height(journal) == height(journalBefore) + 2 && info.JournalLinesAdded == 2 && journal.Action(end) == "save face flips");
assert(strcmp(state.Steps(2).State, 'done'), 'Step 2 reads %s: %s', state.Steps(2).State, state.Steps(2).Reason);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionAnswerGate, secondWorking, secondLibrary, 2, 'Yes', 'FlagDryRun', true);
assert(info.FlagAllowed && isempty(info.Refused), 'Gate 2 is still refused: %s', info.Refused);

% (once more: nothing changed, nothing written)
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveFaceFlips, secondWorking, secondLibrary, newFlips, 'Who', 'TESTER');
assert(info.FlagDone && isempty(info.Refused) && isempty(info.Broken) && strcmp(info.RowID, 'TR03') && info.JournalLinesAdded == 0, ...
    'Row %s: %s %s', info.RowID, info.Refused, strjoin(info.Broken, ' | '));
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
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty figNum (one full gather)\n',figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveFaceFlips, libraryFolder, libraryFolder, newFlips, 'FigNum', []);
assert(~info.FlagDone && ~info.FlagAllowed && ~isempty(info.Refused));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1 (one full gather)\n',figNum);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveFaceFlips, libraryFolder, libraryFolder, newFlips, 'FlagDryRun', true, 'FigNum', -1);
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
    fcn_CarMesh3D_actionSaveFaceFlips(fullfile(tempdir, 'noSuchFolder_CarMesh3D', vehicleID), libraryFolder, newFlips);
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
