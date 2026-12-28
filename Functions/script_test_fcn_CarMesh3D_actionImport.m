% script_test_fcn_CarMesh3D_actionImport.m
% Tests fcn_CarMesh3D_actionImport: the action "import the model" (row TR17
% of the transitions table).
%
% EVERYTHING IS DONE IN A NEW FOLDER UNDER tempdir, on one demo copy of
% 2009_Honda_Fit_Sport made into a NEW vehicle: its meshes, edits, flips,
% checks and cache are moved into <test folder>\Stash, so that it holds a
% script and parameters and no mesh. It stands in as the LIBRARY's copy; the
% working copy is made from it. No real script is run: a stand-in Runner
% puts the mesh files back from the stash. Every folder handed to an action
% is checked against tempdir first.
%
% Expect about three minutes. The test folder is left where it is. Its path
% is printed.

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_actionImport
%   % * First write (drafted with Claude)
%   % * After a review (drafted with Claude): a Runner that leaves a mesh
%   %   % and says it did not finish

% TO-DO:
%
% (none)

%% Set up the workspace
close all;

% For automatic testing only: the test folders under tempdir, the new
% vehicle, the working copy, and what must be the same at the end
vehicleID = '2009_Honda_Fit_Sport';
numFiguresBefore = numel(findall(groot, 'Type', 'figure'));
numTimersBefore = numel(timerfindall);
tempRoot = char(java.io.File(tempdir).getCanonicalPath());
testRoot = [tempname '_CarMesh3D_actionImport'];
mkdir(fullfile(testRoot, 'Library'));
mkdir(fullfile(testRoot, 'Working'));
mkdir(fullfile(testRoot, 'Stash'));
testRoot = char(java.io.File(testRoot).getCanonicalPath());
fprintf(1, 'The test folder is: %s (it is left there: nothing is deleted by code)\n', testRoot);
demoFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=fullfile(testRoot, 'Library'), FigNum=-1);
libraryFolder = demoFiles.Folder;
workingFolder = fullfile(testRoot, 'Working', vehicleID);
stashFolder = fullfile(testRoot, 'Stash');
fcn_INTERNAL_mustBeTemp(tempRoot, libraryFolder, workingFolder, stashFolder);
assert(~strcmpi(libraryFolder, demoFiles.SourceFolder));

% (the files a new vehicle does not have yet, moved aside)
notYet = {['vehicleMesh_' vehicleID '.mat'], ['rawMesh_' vehicleID '.mat'], ['vehicleLevels_' vehicleID '.mat'], ...
    ['vehicleOutline_' vehicleID '.mat'], ['labelEdits_' vehicleID '.mat'], ['faceFlips_' vehicleID '.mat'], ...
    ['lampFunctions_' vehicleID '.csv'], ['meshHistory_' vehicleID '.csv'], 'cache', 'checks', 'versions'};
for ith_name = 1:numel(notYet)
    source = fullfile(libraryFolder, notYet{ith_name});
    if isfile(source) || isfolder(source)
        movefile(source, fullfile(stashFolder, notYet{ith_name}));
    end
end
assert(isfile(fullfile(stashFolder, ['vehicleMesh_' vehicleID '.mat'])) && isfile(fullfile(stashFolder, 'cache', 'stage1_mesh.mat')));

fprintf(1,'Making the working copy of the new vehicle...\n');
[~, copyInfo] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionMakeWorkingCopy, libraryFolder, workingFolder, 'Who', 'TESTER', 'FigNum', -1);
assert(isempty(copyInfo.Refused), 'The working copy could not be made: %s', copyInfo.Refused);
libraryBytes = fcn_INTERNAL_bytes(libraryFolder);
standIn = @(folder, scriptFile) fcn_INTERNAL_standIn(folder, scriptFile, stashFolder, tempRoot);

%% TEST case: a dry run says what would happen and writes nothing
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: a dry run\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionImport, workingFolder, libraryFolder, 'Runner', standIn, 'FlagDryRun', true);
assert(~info.FlagDone && info.FlagDryRun && info.FlagAllowed && isempty(info.Refused), 'Not as expected: %s', info.Reason);
assert(info.DryRun.FlagAllowed && numel(info.DryRun.Steps) >= 1 && isequal(state, info.StateBefore));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A dry run changed a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: without its parameters the import cannot start (RL53)
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: no parameters file\n', figNum);
% For automatic testing only: the parameters moved aside, and put back
parametersName = ['vehicleParameters_' vehicleID '.mat'];
movefile(fullfile(workingFolder, parametersName), fullfile(stashFolder, parametersName));
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionImport, workingFolder, libraryFolder, 'Runner', standIn);
assert(~info.FlagDone && ~info.FlagAllowed && ~isempty(info.Refused) && isempty(info.Broken), 'Not refused: %s', info.Refused);
fprintf(1, '  %s\n', info.Refused);
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
movefile(fullfile(stashFolder, parametersName), fullfile(workingFolder, parametersName));
assert(isempty(findobj('Number',figNum)));

%% TEST case: the default Runner is not built yet
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: the default Runner\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionImport, workingFolder, libraryFolder, 'Who', 'TESTER');
assert(info.FlagAllowed && ~info.FlagDone && contains(info.Refused, 'not built yet') && isempty(info.Broken), ...
    'Not as expected: %s %s', info.Refused, strjoin(info.Broken, ' | '));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'The default Runner changed a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: a Runner that leaves a mesh and says it did not finish
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: a mesh left with no record\n', figNum);
journalBefore = fcn_CarMesh3D_recordJournal(workingFolder);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionImport, workingFolder, libraryFolder, ...
    'Runner', @(folder, scriptFile) fcn_INTERNAL_standInFails(folder, scriptFile, stashFolder, tempRoot), 'Who', 'TESTER');
assert(info.FlagAllowed && ~info.FlagDone && contains(info.Refused, 'left in the working copy with no build record') && isempty(info.Broken), ...
    'Not as expected: %s %s', info.Refused, strjoin(info.Broken, ' | '));
assert(~info.Records.FlagBuildRecordWritten && ~info.Records.FlagJournalWritten);
assert(height(fcn_CarMesh3D_recordJournal(workingFolder)) == height(journalBefore));
% For automatic testing only: what the stand-in left is moved aside, so that
% the vehicle has no mesh again
leftFolder = fullfile(testRoot, 'LeftBehind');
fcn_INTERNAL_mustBeTemp(tempRoot, leftFolder);
mkdir(leftFolder);
movefile(fullfile(workingFolder, ['vehicleMesh_' vehicleID '.mat']), leftFolder);
movefile(fullfile(workingFolder, ['rawMesh_' vehicleID '.mat']), leftFolder);
movefile(fullfile(workingFolder, 'cache', 'stage1_mesh.mat'), leftFolder);
assert(isempty(findobj('Number',figNum)));

%% DEMO case: import the model
figNum = 10001;
titleString = sprintf('DEMO case: import the model');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
journalBefore = fcn_CarMesh3D_recordJournal(workingFolder);

% For automatic testing only: the two folders are under tempdir
fcn_INTERNAL_mustBeTemp(tempRoot, workingFolder, libraryFolder);

% workingFolder: the new vehicle's working copy: its mesh is made in it
% libraryFolder: the vehicle's folder in the library (here a demo copy):
% it is only read
% standIn: what makes the mesh files (here a stand-in, no script is run)
% Who: who does it
[state, info] = fcn_CarMesh3D_actionImport(workingFolder, libraryFolder, Runner=standIn, Who='TESTER');

% Check variable types and sizes
assert(isstruct(state) && isscalar(state) && isstruct(info) && isscalar(info));
fprintf(1, '%s\n', info.Steps{:});
fprintf(1, 'Row %s. Broken promises (%d): %s\n', info.RowID, numel(info.Broken), strjoin(info.Broken, ' | '));

% Check variable values: done, row TR17, two journal lines, step 0 done
assert(info.FlagAllowed && isempty(info.Refused), 'Refused: %s', info.Refused);
assert(info.FlagDone && isempty(info.Broken) && strcmp(info.RowID, 'TR17'), 'A promise is broken: %s', strjoin(info.Broken, ' | '));
assert(strcmp(state.Import.State, 'done'), 'Step 0 reads %s: %s', state.Import.State, state.Import.Reason);
journal = fcn_CarMesh3D_recordJournal(workingFolder);
assert(height(journal) == height(journalBefore) + 2 && info.JournalLinesAdded == 2);
assert(journal.Action(end) == "import the model" && journal.Who(end) == "TESTER");
assert(isequal(fcn_INTERNAL_bytes(libraryFolder), libraryBytes), 'The library folder changed.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: with a mesh there is nothing to import
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: a mesh exists\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionImport, workingFolder, libraryFolder, 'Runner', standIn);
assert(~info.FlagDone && ~info.FlagAllowed && contains(info.Refused, 'noMesh') && isempty(info.Broken), 'Not refused: %s', info.Refused);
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
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty figNum\n',figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionImport, libraryFolder, libraryFolder, 'FigNum', []);
assert(~info.FlagDone && ~info.FlagAllowed && ~isempty(info.Refused));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionImport, libraryFolder, libraryFolder, 'FlagDryRun', true, 'FigNum', -1);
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
    fcn_CarMesh3D_actionImport(fullfile(tempdir, 'noSuchFolder_CarMesh3D', vehicleID), libraryFolder);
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

%% fcn_INTERNAL_standIn
function [flagFinished, failText] = fcn_INTERNAL_standIn(folder, scriptFile, stashFolder, tempRoot)
% The stand-in Runner: the raw mesh, the stage-1 cache and the built mesh
% copied from the stash into the working copy
fcn_INTERNAL_mustBeTemp(tempRoot, folder, stashFolder);
assert(isfile(scriptFile), 'The Runner was not handed the vehicle''s script.');
[~, vehicleID] = fileparts(folder);
if ~isfolder(fullfile(folder, 'cache'))
    mkdir(fullfile(folder, 'cache'));
end
names = {['rawMesh_' vehicleID '.mat'], fullfile('cache', 'stage1_mesh.mat'), ['vehicleMesh_' vehicleID '.mat']};
for ith_name = 1:numel(names)
    copyfile(fullfile(stashFolder, names{ith_name}), fullfile(folder, names{ith_name}));
end
flagFinished = true;
failText = '';
end % Ends fcn_INTERNAL_standIn

%% fcn_INTERNAL_standInFails
function [flagFinished, failText] = fcn_INTERNAL_standInFails(folder, scriptFile, stashFolder, tempRoot)
% A stand-in Runner that makes the mesh files and then says it did not finish
fcn_INTERNAL_standIn(folder, scriptFile, stashFolder, tempRoot);
flagFinished = false;
failText = 'the stand-in stopped after making the mesh';
end % Ends fcn_INTERNAL_standInFails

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
