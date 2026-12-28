% script_test_fcn_CarMesh3D_actionBuild.m
% Tests fcn_CarMesh3D_actionBuild: the action "build" (rows TR08, TR20,
% TR24 and FT02 of the transitions table).
%
% EVERYTHING IS DONE IN A NEW FOLDER UNDER tempdir, on one demo copy of
% 2009_Honda_Fit_Sport: it stands in as the LIBRARY's copy, in
% <test folder>\Library\<ID>, and the working copy is made beside it by
% fcn_CarMesh3D_actionMakeWorkingCopy, in <test folder>\Working\<ID>. Every
% folder handed to an action is checked against tempdir first. The cases hand
% the action a stand-in Runner, but for two: the time limit, which uses the
% default Runner on a stand-in SCRIPT (it waits and returns before its first
% real line), and the LAST one, the real build, which is SWITCHED OFF
% (flagRunRealBuild = false).
%
% WHY THE REAL BUILD IS OFF: A REAL BUILD FROM A FOLDER OUTSIDE THE REPO
% RESOLVES TO THE REPO'S OWN LargeData AND CAN MOVE A RAW MESH INTO IT OR
% DELETE AN OLDER ONE THERE (the vehicle's script, about lines 509-518), AND
% A SCRIPT WHOSE REFERENCE-LIST FLAG IS 1 REWRITES README.md AND
% Data\referenceVehicles.csv. IT IS SWITCHED ON ONLY DELIBERATELY. It is
% skipped, with a line saying so, when LargeData has no model of the vehicle.
%
% A PROMISE THAT THE ROW'S CHECK REPORTS AS BROKEN is collected in the list
% "promises" and asserted empty at the END of this script, so that every
% case runs.
%
% Expect about ten minutes without the real build. The test folder is left
% where it is. Its path is printed.

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_actionBuild
%   % * First write (drafted with Claude)
%   % * After a review (drafted with Claude): row TR20; a missing build
%   %   % record; the script's journal line; a percent sign; the time limit;
%   %   % the real build off by default
%   % * Row TR24 (ruling RL86; drafted with Claude): the two cases that
%   %   % asserted a refusal now assert TR24, each on its own copy

% TO-DO:
%
% (none)

%% Set up the workspace
close all;

% For automatic testing only
flagRunRealBuild = false;   % (see WHY THE REAL BUILD IS OFF above)
vehicleID = '2009_Honda_Fit_Sport';
pathBefore = path;
numFiguresBefore = numel(findall(groot, 'Type', 'figure'));
numTimersBefore = numel(timerfindall);
promises = cell(1, 0);
tempRoot = char(java.io.File(tempdir).getCanonicalPath());
testRoot = [tempname '_CarMesh3D_actionBuild'];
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
assert(size(oldFlips.Points, 1) >= 2, 'This test needs a vehicle that has two face flips or more.');
% (the same flips in the other order: a change of the flips file that turns
% the same faces)
newFlips = struct('Points', flipud(oldFlips.Points), 'Normals', flipud(oldFlips.Normals), 'NumFaces', oldFlips.NumFaces);
meshFile = fullfile(workingFolder, sprintf('vehicleMesh_%s.mat', vehicleID));
stageFile = fullfile(workingFolder, 'checks', sprintf('stage1RestedOn_%s.mat', vehicleID));
runnerNever = @(folder) error('CarMesh3D:testRunner', 'The runner must not be called here (%s).', folder);

%% TEST case: build refused while gate 2 is not passed (FT02)
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: gate 2 not passed (one full gather)\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionBuild, workingFolder, libraryFolder, 'Runner', runnerNever, 'Who', 'TESTER');
assert(~info.FlagDone && ~info.FlagAllowed && contains(info.Refused, 'FT02') && isempty(info.Broken), 'Not refused as expected: %s', info.Refused);
assert(isequal(state, info.StateBefore) && strcmp(state.Kind, 'working'));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% For automatic testing only: gate 1 Yes, the flips saved, gate 2 Yes
fprintf(1,'Gate 1, the flips, gate 2 (about a minute)...\n');
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionAnswerGate, workingFolder, libraryFolder, 1, 'Yes', 'Who', 'TESTER');
assert(info.FlagDone, 'Gate 1: %s %s', info.Refused, strjoin(info.Broken, ' | '));
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveFaceFlips, workingFolder, libraryFolder, newFlips, 'Who', 'TESTER');
assert(info.FlagDone && strcmp(info.RowID, 'TR07'), '%s %s', info.Refused, strjoin(info.Broken, ' | '));
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionAnswerGate, workingFolder, libraryFolder, 2, 'Yes', 'Who', 'TESTER');
assert(info.FlagDone && strcmp(info.RowID, 'TR04'), 'Gate 2: %s %s %s', info.RowID, info.Refused, strjoin(info.Broken, ' | '));
assert(~isfile(stageFile));

%% TEST case: a dry run says what would happen, runs nothing and writes nothing
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: a dry run (one full gather)\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionBuild, workingFolder, libraryFolder, 'Runner', runnerNever, 'FlagDryRun', true);
assert(~info.FlagDone && info.FlagDryRun && info.FlagAllowed && isempty(info.Refused), 'Not as expected: %s', info.Reason);
assert(info.DryRun.FlagAllowed && numel(info.DryRun.Steps) >= 1 && isequal(state, info.StateBefore));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A dry run changed a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: a Runner that stops with an error
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: the Runner fails (two full gathers)\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionBuild, workingFolder, libraryFolder, ...
    'Runner', @(folder) error('CarMesh3D:testRunner', 'the stand-in failed'), 'Who', 'TESTER');
assert(info.FlagAllowed && ~info.FlagDone && contains(info.Refused, 'the stand-in failed') && isempty(info.Broken), ...
    'Not as expected: %s %s', info.Refused, strjoin(info.Broken, ' | '));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A failed build changed a file.');
assert(isempty(findobj('Number',figNum)));
fcn_INTERNAL_noChildLeft(info);

%% TEST case: a Runner that changes nothing while the inputs differ from the build record (TR24)
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: the Runner builds nothing, the record is stale (four full gathers)\n', figNum);
% For automatic testing only: on a copy of the working copy, so that the
% cases below find the working copy as it was
staleFolder = fullfile(testRoot, 'WorkingStale', vehicleID);
fcn_INTERNAL_mustBeTemp(tempRoot, staleFolder);
copyfile(workingFolder, staleFolder);
staleMesh = fullfile(staleFolder, sprintf('vehicleMesh_%s.mat', vehicleID));
meshBefore = fcn_INTERNAL_readBytes(staleMesh);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionBuild, staleFolder, libraryFolder, 'Runner', @(folder) folder, 'Who', 'TESTER');
assert(info.FlagDone && isempty(info.Refused) && isempty(info.Broken) && strcmp(info.RowID, 'TR24') && info.JournalLinesAdded == 3, ...
    'Not as expected: %s %s %s', info.RowID, info.Refused, strjoin(info.Broken, ' | '));
assert(isequal(fcn_INTERNAL_readBytes(staleMesh), meshBefore), 'The mesh changed.');
fcn_INTERNAL_recordMatches(staleFolder);
assert(isequal(fcn_INTERNAL_bytes(libraryFolder), libraryBytes), 'The library folder changed.');
fcn_INTERNAL_noChildLeft(info);
% (the dead end is gone: a further build with nothing changed)
afterRefresh = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionBuild, staleFolder, libraryFolder, 'Runner', @(folder) folder, 'Who', 'TESTER');
assert(info.FlagDone && isempty(info.Refused) && isempty(info.Broken) && strcmp(info.RowID, 'TR20'), ...
    'Not as expected: %s %s %s', info.RowID, info.Refused, strjoin(info.Broken, ' | '));
assert(isequal(fcn_INTERNAL_bytes(testRoot), afterRefresh), 'A build with nothing changed wrote a file.');
assert(isempty(findobj('Number',figNum)));
fcn_INTERNAL_noChildLeft(info);

%% TEST case: a Runner that succeeds and leaves the mesh, with no build record
figNum = 20007;
fprintf(1,'Figure %.0f: TEST case: no build record (two full gathers)\n', figNum);
% For automatic testing only: a copy of the working copy, its build record
% moved aside
noRecordFolder = fullfile(testRoot, 'WorkingNoRecord', vehicleID);
fcn_INTERNAL_mustBeTemp(tempRoot, noRecordFolder);
copyfile(workingFolder, noRecordFolder);
recordFile = fullfile(noRecordFolder, 'checks', sprintf('buildInputs_%s.mat', vehicleID));
asideFile = fullfile(testRoot, 'buildInputs_aside.mat');
fcn_INTERNAL_mustBeTemp(tempRoot, recordFile, asideFile);
assert(isfile(recordFile), 'The working copy has no build record.');
movefile(recordFile, asideFile);
meshBefore = fcn_INTERNAL_readBytes(fullfile(noRecordFolder, sprintf('vehicleMesh_%s.mat', vehicleID)));
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionBuild, noRecordFolder, libraryFolder, 'Runner', @(folder) folder, 'Who', 'TESTER');
assert(info.FlagDone && isempty(info.Refused) && isempty(info.Broken) && strcmp(info.RowID, 'TR24'), ...
    'Not as expected: %s %s %s', info.RowID, info.Refused, strjoin(info.Broken, ' | '));
assert(isequal(fcn_INTERNAL_readBytes(fullfile(noRecordFolder, sprintf('vehicleMesh_%s.mat', vehicleID))), meshBefore), 'The mesh changed.');
fcn_INTERNAL_recordMatches(noRecordFolder);
assert(isempty(findobj('Number',figNum)));
fcn_INTERNAL_noChildLeft(info);

%% DEMO case: build
figNum = 10001;
titleString = sprintf('DEMO case: build, with a stand-in Runner');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
journalBefore = fcn_CarMesh3D_recordJournal(workingFolder);

% For automatic testing only: the two folders are under tempdir, and the
% stand-in for the build (it moves one corner of the built mesh by 1 um)
fcn_INTERNAL_mustBeTemp(tempRoot, workingFolder, libraryFolder);
standIn = @(folder) fcn_INTERNAL_changeMesh(tempRoot, folder);

% workingFolder: the vehicle's working copy: it is built in place
% libraryFolder: the vehicle's folder in the library (here a demo copy):
% it is only read
% Runner: runs the build; left out, the vehicle's own script is run
% Who: who does it
[state, info] = fcn_CarMesh3D_actionBuild(workingFolder, libraryFolder, Runner=standIn, Who='TESTER');

% Check variable types and sizes
assert(isstruct(state) && isscalar(state) && isstruct(info) && isscalar(info));
fprintf(1, '%s\n', info.Steps{:});
fprintf(1, 'Row %s. Broken promises (%d): %s\n', info.RowID, numel(info.Broken), strjoin(info.Broken, ' | '));

% Check variable values: the records hold the fingerprints after the build
assert(info.FlagAllowed && isempty(info.Refused) && strcmp(info.RowID, 'TR08'), 'Refused: %s', info.Refused);
promises = [promises, info.Broken];
prints = fcn_CarMesh3D_recordFingerprints(workingFolder);
assert(~strcmp(info.Records.MeshBefore, info.Records.MeshAfter) && strcmp(info.Records.MeshAfter, prints.Mesh));
buildRecord = fcn_CarMesh3D_recordBuildInputs(workingFolder);
assert(strcmp(buildRecord.Labels, prints.Labels) && strcmp(buildRecord.Flips, prints.Flips) && strcmp(buildRecord.Script, prints.Script) ...
    && strcmp(buildRecord.Parameters, prints.Parameters) && strcmp(buildRecord.RawMesh, prints.RawMesh), 'The build record does not hold the inputs.');
stageRecord = fcn_CarMesh3D_recordRestedOn(workingFolder, 'stage1');
assert(isequal(stageRecord.Fingerprints, struct('Flips', prints.Flips, 'RawMesh', prints.RawMesh, 'Script', prints.Script, ...
    'Parameters', prints.Parameters)) && strcmp(stageRecord.Who, 'TESTER'), 'The stage-1 record does not hold what the cache was made from.');
journal = fcn_CarMesh3D_recordJournal(workingFolder);
assert(height(journal) == height(journalBefore) + 3 && info.JournalLinesAdded == 3);
assert(journal.Action(end) == "build" && journal.Who(end) == "TESTER");
fprintf(1, 'State after: step 3 %s, gate 3 %s\n', state.Steps(3).State, state.Gates(3).State);
assert(strcmp(state.Steps(3).State, 'done'), 'Step 3 reads %s: %s', state.Steps(3).State, state.Steps(3).Reason);
assert(strcmp(state.Gates(3).State, 'implied'), 'Gate 3 reads %s', state.Gates(3).State);
assert(isequal(fcn_INTERNAL_bytes(libraryFolder), libraryBytes), 'The library folder changed.');
assert(isempty(findobj('Number',figNum)));
fcn_INTERNAL_noChildLeft(info);

%% TEST case: a build that changes nothing (same inputs, same mesh)
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: nothing changed (two full gathers)\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionBuild, workingFolder, libraryFolder, 'Runner', @(folder) folder, 'Who', 'TESTER');
assert(info.FlagAllowed && isempty(info.Broken) && info.JournalLinesAdded == 0, 'Not as expected: %s %s', info.Refused, strjoin(info.Broken, ' | '));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A build with nothing changed wrote a file.');
assert(info.FlagDone && isempty(info.Refused) && strcmp(info.RowID, 'TR20'), 'Not done: %s %s', info.RowID, info.Refused);
assert(isempty(findobj('Number',figNum)));
fcn_INTERNAL_noChildLeft(info);

%% TEST case: nothing changed, and the script adds its own journal line
figNum = 20008;
fprintf(1,'Figure %.0f: TEST case: the script''s journal line (two full gathers)\n', figNum);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionBuild, workingFolder, libraryFolder, ...
    'Runner', @(folder) fcn_INTERNAL_scriptLine(tempRoot, folder), 'Who', 'TESTER');
assert(info.FlagDone && isempty(info.Refused) && isempty(info.Broken) && strcmp(info.RowID, 'TR20') && info.JournalLinesAdded == 1, ...
    'Not as expected: %s %s', info.Refused, strjoin(info.Broken, ' | '));
assert(isempty(findobj('Number',figNum)));
fcn_INTERNAL_noChildLeft(info);

%% TEST case: a working folder whose path holds a percent sign
figNum = 20009;
fprintf(1,'Figure %.0f: TEST case: a percent sign in the path (two full gathers)\n', figNum);
% For automatic testing only: the working copy copied into such a folder
percentFolder = fullfile(testRoot, 'Working%TEMP%', vehicleID);
fcn_INTERNAL_mustBeTemp(tempRoot, percentFolder);
copyfile(workingFolder, percentFolder);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionBuild, percentFolder, libraryFolder, 'Runner', runnerNever, 'Who', 'TESTER');
assert(info.FlagAllowed && ~info.FlagDone && contains(info.Refused, 'percent sign') && isempty(info.Broken), ...
    'Not as expected: %s %s', info.Refused, strjoin(info.Broken, ' | '));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused build changed a file.');
assert(isempty(findobj('Number',figNum)));
fcn_INTERNAL_noChildLeft(info);

%% TEST case: the default Runner is stopped at its time limit
figNum = 20010;
fprintf(1,'Figure %.0f: TEST case: the time limit (a second MATLAB, stopped after 90 s)...\n', figNum);
% For automatic testing only: the working copy's script made to note its
% process number, wait, and RETURN before its first real line; put back after
scriptFile = fullfile(workingFolder, sprintf('script_CarMesh3D_vehicle_%s.m', vehicleID));
pidFile = fullfile(testRoot, 'childPid.txt');
fcn_INTERNAL_mustBeTemp(tempRoot, scriptFile, pidFile);
scriptBytes = fcn_INTERNAL_readBytes(scriptFile);
prefix = sprintf('fid = fopen(''%s'', ''w''); fprintf(fid, ''%%d'', feature(''getpid'')); fclose(fid);\npause(600);\nreturn;\n', pidFile);
fcn_INTERNAL_writeBytes(scriptFile, [uint8(prefix(:)); scriptBytes]);
assert(startsWith(fileread(scriptFile), prefix), 'The stand-in script is not in place.');
recordsBefore = fcn_INTERNAL_bytes(fullfile(workingFolder, 'checks'));
meshBytes = fcn_INTERNAL_readBytes(meshFile);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionBuild, workingFolder, libraryFolder, 'MaxSeconds', 90, 'Who', 'TESTER');
fcn_INTERNAL_writeBytes(scriptFile, scriptBytes);
assert(info.FlagAllowed && ~info.FlagDone && contains(info.Refused, 'did not end within') && isempty(info.Broken), ...
    'Not as expected: %s %s', info.Refused, strjoin(info.Broken, ' | '));
assert(~isempty(info.Records.Process), 'No process was started.');
fcn_INTERNAL_noChildLeft(info);
assert(isfile(pidFile), 'The second MATLAB never reached the script.');
childNumber = str2double(fileread(pidFile));
flagGone = false;
try
    childProcess = System.Diagnostics.Process.GetProcessById(childNumber);
    flagGone = childProcess.HasExited;
catch
    flagGone = true;   % (there is no process with that number)
end
assert(flagGone, 'The second MATLAB (process %d) is still running.', childNumber);
assert(isequal(fcn_INTERNAL_bytes(fullfile(workingFolder, 'checks')), recordsBefore), 'A stopped build changed a record.');
assert(isequal(fcn_INTERNAL_readBytes(meshFile), meshBytes), 'A stopped build changed the mesh.');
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
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionBuild, libraryFolder, libraryFolder, 'Runner', runnerNever, 'FigNum', []);
assert(~info.FlagDone && ~info.FlagAllowed && ~isempty(info.Refused));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1 (one full gather)\n',figNum);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionBuild, libraryFolder, libraryFolder, 'Runner', runnerNever, 'FlagDryRun', true, 'FigNum', -1);
assert(~info.FlagDone && ~info.FlagAllowed && info.FlagDryRun && ~info.DryRun.FlagAllowed && ~isempty(info.Refused));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% BUG cases
% (none)

%% TEST case: ONE real build, with the default Runner (last: it takes minutes)
figNum = 20006;
if flagRunRealBuild
    % (is there a model of the vehicle in LargeData to build from?)
    workingFiles = fcn_CarMesh3D_findVehicleFiles(workingFolder, FigNum=-1);
    if ~contains(lower(workingFiles.DownloadRoot), [filesep 'largedata' filesep]) || isempty(workingFiles.ModelFiles)
        fprintf(1,'Figure %.0f: TEST case: the real build SKIPPED: LargeData has no model of %s.\n', figNum, vehicleID);
        flagRunRealBuild = false;
    end
end
if flagRunRealBuild
    fprintf(1,'Figure %.0f: TEST case: the real build (several minutes)...\n', figNum);
    % For automatic testing only: the flips saved again in their first
    % order, so that the script builds the mesh again, and gate 2 answered
    [~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveFaceFlips, workingFolder, libraryFolder, oldFlips, 'Who', 'TESTER');
    assert(info.FlagDone && strcmp(info.RowID, 'TR07'), '%s %s', info.Refused, strjoin(info.Broken, ' | '));
    [~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionAnswerGate, workingFolder, libraryFolder, 2, 'Yes', 'Who', 'TESTER');
    assert(info.FlagDone, 'Gate 2: %s %s', info.Refused, strjoin(info.Broken, ' | '));
    % (the download's folder, which the script reads: it must not change)
    workingFiles = fcn_CarMesh3D_findVehicleFiles(workingFolder, FigNum=-1);
    downloadBefore = fcn_INTERNAL_listing(workingFiles.DownloadRoot);
    workingBefore = fcn_INTERNAL_bytes(workingFolder);
    journalBefore = fcn_CarMesh3D_recordJournal(workingFolder);
    [state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionBuild, workingFolder, libraryFolder, 'Who', 'TESTER');
    fprintf(1, 'THE REAL BUILD took %.0f s (the action %.0f s).\n', info.Records.BuildSeconds, info.Seconds);
    changedLines = setxor(workingBefore, fcn_INTERNAL_bytes(workingFolder));
    changedNames = unique(extractBefore(changedLines, '|'));
    fprintf(1, 'Changed in the working copy: %s\n', strjoin(changedNames, ', '));
    journal = fcn_CarMesh3D_recordJournal(workingFolder);
    for ith_line = height(journalBefore) + 1:height(journal)
        fprintf(1, 'Journal: %s | %s | %s\n', journal.Who(ith_line), journal.Action(ith_line), journal.Details(ith_line));
    end
    assert(info.FlagAllowed && isempty(info.Refused), 'Refused: %s', info.Refused);
    promises = [promises, info.Broken];
    prints = fcn_CarMesh3D_recordFingerprints(workingFolder);
    buildRecord = fcn_CarMesh3D_recordBuildInputs(workingFolder);
    assert(strcmp(buildRecord.Flips, prints.Flips) && strcmp(info.Records.MeshAfter, prints.Mesh));
    assert(strcmp(state.Steps(3).State, 'done'), 'Step 3 reads %s: %s', state.Steps(3).State, state.Steps(3).Reason);
    assert(isfile(fullfile(workingFolder, 'buildLog.txt')));
    assert(isequal(fcn_INTERNAL_listing(workingFiles.DownloadRoot), downloadBefore), 'The build changed the download''s folder.');
    assert(isequal(fcn_INTERNAL_bytes(libraryFolder), libraryBytes), 'The library folder changed.');
    assert(isempty(findobj('Number',figNum)));
    fcn_INTERNAL_noChildLeft(info);
end

%% Nothing is left open
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore && numel(timerfindall) == numTimersBefore);
assert(isequal(path, pathBefore), 'The MATLAB path changed.');

%% Every promise of the rows was kept
assert(isempty(promises), 'Broken promises: %s', strjoin(promises, ' | '));

%% Fail conditions
if 1==0
    %% A working folder that does not exist
    fcn_CarMesh3D_actionBuild(fullfile(tempdir, 'noSuchFolder_CarMesh3D', vehicleID), libraryFolder);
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

%% fcn_INTERNAL_changeMesh
function fcn_INTERNAL_changeMesh(tempRoot, folder)
% The stand-in build: one corner of the built mesh moved by 1 um, and the
% mesh file saved again
fcn_INTERNAL_mustBeTemp(tempRoot, folder);
[~, vehicleID] = fileparts(folder);
meshFile = fullfile(folder, sprintf('vehicleMesh_%s.mat', vehicleID));
contents = load(meshFile);
contents.vehicleMesh.Vertices(1, 3) = contents.vehicleMesh.Vertices(1, 3) + 1e-6;
save(meshFile, '-struct', 'contents');
end % Ends fcn_INTERNAL_changeMesh

%% fcn_INTERNAL_recordMatches
function fcn_INTERNAL_recordMatches(folder)
% The build record holds the fingerprints of the five inputs of now
prints = fcn_CarMesh3D_recordFingerprints(folder, FigNum=-1);
buildRecord = fcn_CarMesh3D_recordBuildInputs(folder, FigNum=-1);
assert(strcmp(buildRecord.Labels, prints.Labels) && strcmp(buildRecord.Flips, prints.Flips) && strcmp(buildRecord.Script, prints.Script) ...
    && strcmp(buildRecord.Parameters, prints.Parameters) && strcmp(buildRecord.RawMesh, prints.RawMesh), 'The build record does not hold the inputs.');
end % Ends fcn_INTERNAL_recordMatches

%% fcn_INTERNAL_noChildLeft
function fcn_INTERNAL_noChildLeft(info)
% The process the default Runner started, when it started one, has ended
if isfield(info.Records, 'Process') && ~isempty(info.Records.Process)
    assert(info.Records.Process.HasExited, 'A process the build started is still running.');
end
end % Ends fcn_INTERNAL_noChildLeft

%% fcn_INTERNAL_scriptLine
function fcn_INTERNAL_scriptLine(tempRoot, folder)
% A stand-in build that changes nothing and adds the journal line the
% vehicle's script adds
fcn_INTERNAL_mustBeTemp(tempRoot, folder);
fcn_CarMesh3D_recordJournal(folder, Action='built', Who='script', FigNum=-1);
end % Ends fcn_INTERNAL_scriptLine

%% fcn_INTERNAL_readBytes
function bytes = fcn_INTERNAL_readBytes(fileName)
% A file's bytes
fileID = fopen(fileName, 'r');
bytes = fread(fileID, Inf, '*uint8');
fclose(fileID);
end % Ends fcn_INTERNAL_readBytes

%% fcn_INTERNAL_writeBytes
function fcn_INTERNAL_writeBytes(fileName, bytes)
% A file written with exactly these bytes
fileID = fopen(fileName, 'w');
fwrite(fileID, bytes, 'uint8');
fclose(fileID);
end % Ends fcn_INTERNAL_writeBytes

%% fcn_INTERNAL_listing
function listing = fcn_INTERNAL_listing(folder)
% Every file under a folder: its name, length and time of last change
entries = dir(fullfile(folder, '**', '*'));
entries = entries(~[entries.isdir]);
listing = cell(numel(entries), 1);
for ith_entry = 1:numel(entries)
    listing{ith_entry} = sprintf('%s|%d|%.6f', fullfile(entries(ith_entry).folder, entries(ith_entry).name), ...
        entries(ith_entry).bytes, entries(ith_entry).datenum);
end
listing = sort(listing);
end % Ends fcn_INTERNAL_listing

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
