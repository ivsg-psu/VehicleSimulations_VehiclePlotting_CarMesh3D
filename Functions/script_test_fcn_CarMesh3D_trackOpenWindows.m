% script_test_fcn_CarMesh3D_trackOpenWindows.m
% Tests fcn_CarMesh3D_trackOpenWindows, and that a CarMesh3D window
% (fcn_CarMesh3D_windowShell) keeps its file while open and removes it on
% any close. Writes only into a temporary folder.

% REVISION HISTORY:
%
% 2026_12_10 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_CarMesh3D_trackOpenWindows
%   % * First write (W018, D006, Q134 A)

% TO-DO:
%
% (none)

%% Set up the workspace
close all;
testFolder = fullfile(tempname, 'openWindows');
testCleanup = onCleanup(@() rmdir(fileparts(testFolder), 's'));

%% DEMO case: a window's file, written and removed
figNum = 10001;
fprintf(1,'Figure %.0f: DEMO case: open, list, close\n', figNum);
flagFile = fcn_CarMesh3D_trackOpenWindows('open', Window='fcn_CarMesh3D_main', Vehicle='2009 Honda Fit Sport', Folder=testFolder);
assert(isfile(flagFile) && startsWith(flagFile, testFolder));
fileText = fileread(flagFile);
assert(contains(fileText, 'Window: fcn_CarMesh3D_main') && contains(fileText, 'Vehicle: 2009 Honda Fit Sport'));
assert(contains(fileText, sprintf('MATLAB process ID: %d', feature('getpid'))), 'This MATLAB''s process ID');
openNow = fcn_CarMesh3D_trackOpenWindows('list', Folder=testFolder);
assert(numel(openNow) == 1 && openNow.FlagAlive && openNow.FlagThisMATLAB && strcmp(openNow.Vehicle, '2009 Honda Fit Sport'));
assert(fcn_CarMesh3D_trackOpenWindows('close', File=flagFile));
assert(~isfile(flagFile) && isempty(fcn_CarMesh3D_trackOpenWindows('list', Folder=testFolder)));

%% TEST case: two windows of one kind get two files; update changes the vehicle
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: two windows, update\n', figNum);
fileOne = fcn_CarMesh3D_trackOpenWindows('open', Window='fcn_CarMesh3D_viewLabels', Vehicle='A', Folder=testFolder);
fileTwo = fcn_CarMesh3D_trackOpenWindows('open', Window='fcn_CarMesh3D_viewLabels', Vehicle='A', Folder=testFolder);
assert(~strcmp(fileOne, fileTwo));
assert(fcn_CarMesh3D_trackOpenWindows('update', File=fileTwo, Vehicle='B', Folder=testFolder));
openNow = fcn_CarMesh3D_trackOpenWindows('list', Folder=testFolder);
assert(numel(openNow) == 2 && isequal(sort({openNow.Vehicle}), {'A', 'B'}));
fcn_CarMesh3D_trackOpenWindows('close', File=fileOne);
fcn_CarMesh3D_trackOpenWindows('close', File=fileTwo);
assert(~fcn_CarMesh3D_trackOpenWindows('close', File=fileTwo), 'Closing twice is harmless');

%% TEST case: a file left by a MATLAB that is no longer running is a crash; one still running is not
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: left by a crash\n', figNum);
liveFile = fcn_CarMesh3D_trackOpenWindows('open', Window='fcn_CarMesh3D_main', Vehicle='Live', Folder=testFolder);
% (a file as a crashed MATLAB leaves it: a process ID no process has)
crashFile = fullfile(testFolder, 'fcnCarMesh3Dmain_4294967_20261210_120000000.txt');
fid = fopen(crashFile, 'w');
fprintf(fid, 'Window: fcn_CarMesh3D_main\nVehicle: Crashed\nMATLAB process ID: 4294967\nMATLAB started: 2026-12-10 11:00:00\nOpened: 2026-12-10 12:00:00\n');
fclose(fid);
% (and one whose process ID is in use, by a process started at another
% time: the ID was reused after a crash; here this MATLAB's own ID)
reusedID = feature('getpid');
reusedFile = fullfile(testFolder, sprintf('fcnCarMesh3Dmain_%d_20261210_120000000.txt', reusedID));
fid = fopen(reusedFile, 'w');
fprintf(fid, 'Window: fcn_CarMesh3D_main\nVehicle: Reused\nMATLAB process ID: %d\nMATLAB started: 1999-01-01 00:00:00\nOpened: 2026-12-10 12:00:00\n', reusedID);
fclose(fid);
openNow = fcn_CarMesh3D_trackOpenWindows('list', Folder=testFolder);
assert(numel(openNow) == 3);
flagAlive = containers.Map({openNow.Vehicle}, {openNow.FlagAlive});
assert(flagAlive('Live') && ~flagAlive('Crashed') && ~flagAlive('Reused'), 'Live is alive; Crashed and Reused are not');
crashed = fcn_CarMesh3D_trackOpenWindows('clearCrashed', Folder=testFolder);
assert(numel(crashed) == 2 && ~isfile(crashFile) && ~isfile(reusedFile) && isfile(liveFile), 'Only the crashed files are removed');
fcn_CarMesh3D_trackOpenWindows('close', File=liveFile);

%% TEST case: a CarMesh3D window keeps its file while open, and removes it on every kind of close
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: the window shell\n', figNum);
% (a hidden window, as tests build, writes no file into the default folder)
defaultFolder = fullfile(fileparts(fileparts(which('fcn_CarMesh3D_trackOpenWindows'))), 'Working', 'openWindows');
filesBefore = dir(fullfile(defaultFolder, '*.txt'));
hiddenShell = fcn_CarMesh3D_windowShell('fcn_CarMesh3D_viewOrientation', FlagVisible=false, Vehicle='Hidden test');
filesHidden = dir(fullfile(defaultFolder, '*.txt'));
assert(numel(filesHidden) == numel(filesBefore), 'A hidden window (a test) writes no file');
assert(isempty(getappdata(hiddenShell.Figure, 'CarMesh3D_openWindowFile')));
delete(hiddenShell.Figure);
% (a window tracked as a shown one is (FlagTrack), kept hidden, its file in
% the test folder)
trackedShell = fcn_CarMesh3D_windowShell('fcn_CarMesh3D_viewOrientation', FlagVisible=false, Vehicle='Tracked test', ...
    FlagTrack=true, OpenWindowsFolder=testFolder);
trackedFile = getappdata(trackedShell.Figure, 'CarMesh3D_openWindowFile');
assert(isfile(trackedFile) && contains(fileread(trackedFile), 'Vehicle: Tracked test'), 'The window''s file is written');
trackedShell.SetVehicle('Renamed test');
assert(contains(fileread(trackedFile), 'Vehicle: Renamed test'), 'A new vehicle is written into the file');
trackedShell.Exit();
assert(~isfile(trackedFile), 'The rail''s close removes the file');
forcedShell = fcn_CarMesh3D_windowShell('fcn_CarMesh3D_viewOrientation', FlagVisible=false, FlagTrack=true, OpenWindowsFolder=testFolder);
forcedFile = getappdata(forcedShell.Figure, 'CarMesh3D_openWindowFile');
assert(isfile(forcedFile));
close(forcedShell.Figure, 'force');
assert(~isfile(forcedFile), 'close force removes the file');
deletedShell = fcn_CarMesh3D_windowShell('fcn_CarMesh3D_viewOrientation', FlagVisible=false, FlagTrack=true, OpenWindowsFolder=testFolder);
deletedFile = getappdata(deletedShell.Figure, 'CarMesh3D_openWindowFile');
delete(deletedShell.Figure);
assert(~isfile(deletedFile), 'delete removes the file');
assert(isempty(fcn_CarMesh3D_trackOpenWindows('list', Folder=testFolder)));

%% FAST mode cases
figNum = 80001;
fprintf(1,'Figure %.0f: FAST mode: list 50 files\n', figNum);
for ith_file = 1:50
    fcn_CarMesh3D_trackOpenWindows('open', Window='fcn_CarMesh3D_viewLabels', Folder=testFolder, FigNum=-1);
end
tic;
openNow = fcn_CarMesh3D_trackOpenWindows('list', Folder=testFolder, FigNum=-1);
elapsed = toc;
fprintf(1,'    50 files listed in %.2f s\n', elapsed);
assert(numel(openNow) == 50 && elapsed < 5);
for ith_file = 1:numel(openNow)
    fcn_CarMesh3D_trackOpenWindows('close', File=openNow(ith_file).File, FigNum=-1);
end

%% BUG cases
% (none yet)

%% Fail conditions
if 1==0
    fcn_CarMesh3D_trackOpenWindows('remove');                   % (not an action)
    fcn_CarMesh3D_trackOpenWindows('close');                    % (no File=)
    fcn_CarMesh3D_trackOpenWindows('open', Vehicle='A');        % (no Window=)
end
try
    fcn_CarMesh3D_trackOpenWindows('remove');
    error('test:noError', 'A wrong action was taken');
catch caughtError
    assert(contains(caughtError.message, 'action must be one of'), caughtError.message);
end

fprintf(1,'All tests of fcn_CarMesh3D_trackOpenWindows passed\n');
