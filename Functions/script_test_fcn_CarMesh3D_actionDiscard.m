% script_test_fcn_CarMesh3D_actionDiscard.m
% Tests fcn_CarMesh3D_actionDiscard: the action "discard the working
% copy" (row TR12 of the transitions table; ruling RL59 of the process
% design's section 11.9).
%
% EVERYTHING IS DONE IN A NEW FOLDER UNDER tempdir, on demo copies of
% 2009_Honda_Fit_Sport: a demo copy stands in as the LIBRARY's copy, in
% <test folder>\Library\<ID>, and the working copy is made beside it by
% fcn_CarMesh3D_actionMakeWorkingCopy, in <test folder>\Working\<ID>. No
% folder inside the repo is ever handed to an action: every folder is
% checked against tempdir first.
%
% THE ONE FOLDER THIS TEST SENDS TO THE RECYCLE BIN is the working copy
% it made itself, under tempdir, through the action (and so through
% fcn_CarMesh3D_recordFolder, 'recycle'). Nothing else is removed.
%
% A full gather takes about 15 seconds, and this script makes about six
% of them: expect about two minutes. The rest of the test folder is left
% where it is. Its path is printed.
%
% NOT RUN HERE, only read: the Recycle Bin refusing the folder (it is
% then left where it is, and info.Refused says so).

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_actionDiscard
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
testRoot = [tempname '_CarMesh3D_actionDiscard'];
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

%% TEST case: a dry run says what would happen and writes nothing
% (before the DEMO case, which needs the working copy)
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: a dry run (one full gather, about 15 s)\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionDiscard, workingFolder, libraryFolder, 'FlagDryRun', true);
assert(~info.FlagDone && info.FlagDryRun && info.FlagAllowed && isempty(info.Refused) && isempty(info.Broken));
assert(info.DryRun.FlagAllowed && numel(info.DryRun.Steps) >= 1 && isstruct(info.DryRun.Folder), strjoin(info.DryRun.Steps, ' | '));
assert(isequal(state, info.StateBefore) && strcmp(state.Kind, 'working'));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore) && isfolder(workingFolder), 'A dry run changed a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: the library's copy cannot be discarded
% (refused: it is no working copy. A refused action writes nothing and
% returns the state before.)
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: the library folder is refused (one full gather, about 15 s)\n', figNum);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionDiscard, libraryFolder, libraryFolder, 'Who', 'TESTER');
assert(~info.FlagDone && ~info.FlagAllowed && contains(info.Refused, 'FT04') && isempty(info.Broken), 'Not refused as expected: %s', info.Refused);
assert(isequal(state, info.StateBefore) && strcmp(state.Kind, 'library'));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore) && isfolder(libraryFolder), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% DEMO case: discard the working copy
figNum = 10001;
titleString = sprintf('DEMO case: discard the working copy');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
fprintf(1,'Discarding the working copy (two full gathers, about 30 s)...\n');
outsideBefore = fcn_INTERNAL_outside(fcn_INTERNAL_bytes(testRoot), ['Working' filesep vehicleID filesep]);

% For automatic testing only: the two folders are under tempdir
fcn_INTERNAL_mustBeTemp(tempRoot, workingFolder, libraryFolder);

% workingFolder: the vehicle's working copy: it goes to the Recycle Bin
% libraryFolder: the vehicle's folder in the library (here a demo copy):
% it is only read
% Who: who does it
[state, info] = fcn_CarMesh3D_actionDiscard(workingFolder, libraryFolder, Who='TESTER');

% Check variable types and sizes
assert(isstruct(state) && isscalar(state) && isstruct(info) && isscalar(info));
assert(all(isfield(info, {'FlagDone', 'Refused', 'Broken', 'NotChecked', 'FilesWritten', 'JournalLinesAdded', 'StateBefore', 'Seconds', ...
    'FlagDryRun', 'LibraryFolder', 'WorkingFolder', 'Steps', 'Recycle', 'DryRun'})));
fprintf(1, '%s\n', info.Steps{:});
fprintf(1, 'Broken promises (%d): %s\n', numel(info.Broken), strjoin(info.Broken, ' | '));

% Check variable values: done; the working copy is gone; the state is the library folder's
assert(info.FlagAllowed && isempty(info.Refused), 'Refused: %s', info.Refused);
assert(info.FlagDone && isempty(info.Broken), 'A promise of row TR12 is broken: %s', strjoin(info.Broken, ' | '));
assert(strcmp(info.RowID, 'TR12') && info.JournalLinesAdded == 0 && strcmpi(info.FolderAfter, libraryFolder));
assert(~isfolder(workingFolder), 'The working copy is still there.');
assert(strcmp(info.StateBefore.Kind, 'working') && strcmp(state.Kind, 'library') && isequal(state.Flags.noWorkingCopy, true));

% Nothing is plotted
assert(isempty(findobj('Number',figNum)));

%% TEST case: only the working copy went; the library is byte for byte as it was
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: what is left\n', figNum);
assert(isequal(fcn_INTERNAL_bytes(libraryFolder), libraryBytes), 'The library folder changed.');
assert(isequal(fcn_INTERNAL_bytes(testRoot), outsideBefore), 'Something else than the working copy was removed or changed.');
assert(isfolder(fullfile(testRoot, 'Working')), 'The folder that holds the working copies was removed.');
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
% (the library folder again, now with no working copy anywhere: still refused)
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty figNum (one full gather, about 15 s)\n',figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionDiscard, libraryFolder, libraryFolder, 'FigNum', []);
assert(~info.FlagDone && ~info.FlagAllowed && ~isempty(info.Refused) && strcmp(state.Kind, 'library'));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore) && isfolder(libraryFolder), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% Basic fast mode - NO FIGURE, FAST MODE
% (the same as a dry run: refused, and it says so)
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1 (one full gather, about 15 s)\n',figNum);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionDiscard, libraryFolder, libraryFolder, 'FlagDryRun', true, 'FigNum', -1);
assert(~info.FlagDone && ~info.FlagAllowed && info.FlagDryRun && ~info.DryRun.FlagAllowed && ~isempty(info.Refused) && strcmp(state.Kind, 'library'));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore) && isfolder(libraryFolder), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% BUG cases
% (none)

%% Nothing is left open
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore && numel(timerfindall) == numTimersBefore);

%% Fail conditions
if 1==0
    %% A working folder that does not exist
    fcn_CarMesh3D_actionDiscard(fullfile(tempdir, 'noSuchFolder_CarMesh3D', vehicleID), libraryFolder);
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

%% fcn_INTERNAL_outside
function listing = fcn_INTERNAL_outside(listing, prefix)
% The lines of a listing whose file is not under the folder named
listing = listing(~startsWith(listing, prefix));
end % Ends fcn_INTERNAL_outside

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
