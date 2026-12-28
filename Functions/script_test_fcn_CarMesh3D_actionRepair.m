% script_test_fcn_CarMesh3D_actionRepair.m
% Tests fcn_CarMesh3D_actionRepair: the action "a repair" (row TR13 and the
% repair table).
%
% EVERYTHING IS DONE IN A NEW FOLDER UNDER tempdir, on one demo copy of
% 2009_Honda_Fit_Sport: it stands in as the LIBRARY's copy, and the working
% copy is made beside it. Each finding is brought about in the working copy
% (ON08: in the demo library), repaired, and seen to be gone. Every folder
% handed to an action is checked against tempdir first.
%
% THE PROMISES: where a repair's writer adds a journal line that the repair's
% row does not account for, the sentence is noted and the case goes on; the
% LAST section asserts that there is none.
%
% Expect about eight minutes. The test folder is left where it is. Its path
% is printed.

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_actionRepair
%   % * First write (drafted with Claude)
%   % * After a review (drafted with Claude): two flips on one face; ON02
%   %   % repairs the notice handed in; ON01 refused by allowed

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
testRoot = [tempname '_CarMesh3D_actionRepair'];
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
fprintf(1,'Making the working copy...\n');
[~, copyInfo] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionMakeWorkingCopy, libraryFolder, workingFolder, 'Who', 'TESTER', 'FigNum', -1);
assert(isempty(copyInfo.Refused), 'The working copy could not be made: %s', copyInfo.Refused);
libraryBytes = fcn_INTERNAL_bytes(libraryFolder);
unaccounted = cell(1, 0);    % (the broken promises noted, asserted at the end)

%% TEST case: a repair with no finding is refused
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: nothing to repair\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionRepair, workingFolder, libraryFolder, 'ON06', 'Who', 'TESTER');
assert(~info.FlagDone && ~info.FlagAllowed && contains(info.Refused, 'not present') && isempty(info.Broken), 'Not refused: %s', info.Refused);
assert(isequal(state, info.StateBefore));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% For automatic testing only: gates 1 and 2 answered Yes
fprintf(1,'Answering gates 1 and 2...\n');
for gateNumber = 1:2
    [state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionAnswerGate, workingFolder, libraryFolder, gateNumber, 'Yes', 'Who', 'TESTER');
    assert(info.FlagDone && strcmp(state.Gates(gateNumber).State, 'passed'), 'Gate %d: %s %s %s', gateNumber, state.Gates(gateNumber).State, ...
        info.Refused, strjoin(info.Broken, ' | '));
end

%% TEST case: ON05, a label edit with no picking filter is removed
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: ON05\n', figNum);
% For automatic testing only: an edit that picks no face, put into the file
% directly (the writer refuses it), and the mesh recorded as built with it
editsFile = fullfile(workingFolder, ['labelEdits_' vehicleID '.mat']);
goodEdits = fcn_CarMesh3D_recordLabelEdits(workingFolder);
labelEditsAfterSimplify = [goodEdits(:); {struct('Name', 'test: no picking filter', 'Unhide', true)}];
fcn_INTERNAL_mustBeTemp(tempRoot, editsFile);
save(editsFile, 'labelEditsAfterSimplify');
fcn_CarMesh3D_recordBuildInputs(workingFolder, Inputs=fcn_CarMesh3D_recordFingerprints(workingFolder));
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionRepair, workingFolder, libraryFolder, 'removeEdit', 'Who', 'TESTER');
assert(isempty(info.Refused), 'ON05 refused: %s (%s)', info.Refused, info.Reason);
assert(info.Records.NumRemoved == 1 && info.Records.FlagJournalWritten);
assert(isequal(fcn_CarMesh3D_recordLabelEdits(workingFolder), goodEdits(:)) || isequal(fcn_CarMesh3D_recordLabelEdits(workingFolder), goodEdits));
assert(~fcn_INTERNAL_has(state, 'ON05'), 'ON05 is still there.');
unaccounted = fcn_INTERNAL_note(unaccounted, info);
assert(isequal(fcn_INTERNAL_bytes(libraryFolder), libraryBytes), 'The library folder changed.');
assert(isempty(findobj('Number',figNum)));

%% DEMO case: repair ON06, drop the saved flips that match no face
figNum = 10001;
titleString = sprintf('DEMO case: a repair');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% For automatic testing only: a second flip on one face (the first one given
% twice), and a flip far from every face, saved as the face window would save
% them, with their record
goodFlips = fcn_CarMesh3D_recordFaceFlips(workingFolder);
badFlips = struct('Points', [goodFlips.Points; goodFlips.Points(1, :); 100 100 100], ...
    'Normals', [goodFlips.Normals; goodFlips.Normals(1, :); 0 0 1], 'NumFaces', goodFlips.NumFaces);
oldRecord = fcn_CarMesh3D_recordRestedOn(workingFolder, 'flips');
[~, flipsInfo] = fcn_CarMesh3D_recordFaceFlips(workingFolder, Flips=badFlips, Who='TESTER');
assert(~isempty(oldRecord), 'The working copy has no rested-on record of its flips.');
prints = oldRecord.Fingerprints;
prints.Flips = flipsInfo.Fingerprint;
fcn_CarMesh3D_recordRestedOn(workingFolder, 'flips', Fingerprints=prints, Who='TESTER');
fcn_INTERNAL_mustBeTemp(tempRoot, workingFolder, libraryFolder);

% workingFolder: the vehicle's working copy, which is repaired
% libraryFolder: the vehicle's folder in the library (here a demo copy):
% it is only read
% 'ON06': the finding's code (the repair's key, 'dropFlips', also works)
% Who: who does it
[state, info] = fcn_CarMesh3D_actionRepair(workingFolder, libraryFolder, 'ON06', Who='TESTER');

% Check variable types and sizes
assert(isstruct(state) && isscalar(state) && isstruct(info) && isscalar(info));
fprintf(1, '%s\n', info.Steps{:});
fprintf(1, 'Row %s. Broken promises (%d): %s\n', info.RowID, numel(info.Broken), strjoin(info.Broken, ' | '));

% Check variable values: the far flip is gone and the record follows
assert(isempty(info.Refused), 'ON06 refused: %s (%s)', info.Refused, info.Reason);
assert(info.Records.NumRemoved >= 1 && info.Records.FlagJournalWritten);
newFlips = fcn_CarMesh3D_recordFaceFlips(workingFolder);
assert(~any(all(newFlips.Points == 100, 2)));
% (both flips on the one face are kept: only the far one is dropped)
assert(info.Records.NumRemoved == 1 && size(newFlips.Points, 1) == size(goodFlips.Points, 1) + 1);
prints = fcn_CarMesh3D_recordFingerprints(workingFolder);
record = fcn_CarMesh3D_recordRestedOn(workingFolder, 'flips');
assert(strcmp(record.Fingerprints.Flips, prints.Flips) && strcmp(record.Fingerprints.Covers, oldRecord.Fingerprints.Covers));
assert(~fcn_INTERNAL_has(state, 'ON06'), 'ON06 is still there.');
unaccounted = fcn_INTERNAL_note(unaccounted, info);
assert(isequal(fcn_INTERNAL_bytes(libraryFolder), libraryBytes), 'The library folder changed.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: ON02, a file changed outside gets its journal line
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: ON02\n', figNum);
% For automatic testing only: the flips file changed with no journal line
flipsFile = fullfile(workingFolder, ['faceFlips_' vehicleID '.mat']);
loaded = load(flipsFile, 'faceFlips');
faceFlips = loaded.faceFlips;
faceFlips.Points = faceFlips.Points(1:end-1, :);
faceFlips.Normals = faceFlips.Normals(1:end-1, :);
fcn_INTERNAL_mustBeTemp(tempRoot, flipsFile);
save(flipsFile, 'faceFlips');
notices = fcn_CarMesh3D_processHealth(workingFolder);
assert(numel(notices) == 1, 'The health check gave %d notices.', numel(notices));
bytesBefore = fcn_INTERNAL_bytes(workingFolder);

everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionRepair, workingFolder, libraryFolder, 'ON02', 'Notices', notices, 'FlagDryRun', true);
assert(info.FlagDryRun && info.DryRun.FlagAllowed && ~isempty(info.DryRun.Steps), 'Dry run: %s', info.Reason);
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A dry run changed a file.');

[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionRepair, workingFolder, libraryFolder, 'ON02', 'Notices', notices, 'Who', 'TESTER');
assert(info.FlagDone && isempty(info.Refused) && isempty(info.Broken) && info.JournalLinesAdded == 1, 'ON02: %s %s', info.Refused, strjoin(info.Broken, ' | '));
assert(isempty(fcn_CarMesh3D_processHealth(workingFolder)), 'ON02 is still there.');
bytesAfter = fcn_INTERNAL_bytes(workingFolder);
assert(numel(setdiff(bytesAfter, bytesBefore)) == 1, 'ON02 wrote more than the journal.');
assert(isequal(fcn_INTERNAL_bytes(libraryFolder), libraryBytes), 'The library folder changed.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: ON02 repairs the notice handed in, not the first one there is
figNum = 20008;
fprintf(1,'Figure %.0f: TEST case: ON02 with two files changed\n', figNum);
% For automatic testing only: the label edits and the flips both changed with
% no journal line
editsNow = fcn_CarMesh3D_recordLabelEdits(workingFolder);
labelEditsAfterSimplify = [editsNow(:); editsNow(end)];
fcn_INTERNAL_mustBeTemp(tempRoot, editsFile, flipsFile);
save(editsFile, 'labelEditsAfterSimplify');
loaded = load(flipsFile, 'faceFlips');
faceFlips = loaded.faceFlips;
faceFlips.Points = faceFlips.Points(1:end-1, :);
faceFlips.Normals = faceFlips.Normals(1:end-1, :);
save(flipsFile, 'faceFlips');
twoNotices = fcn_CarMesh3D_processHealth(workingFolder);
assert(numel(twoNotices) == 2, 'The health check gave %d notices.', numel(twoNotices));
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionRepair, workingFolder, libraryFolder, 'ON02', 'Notices', twoNotices(2), 'Who', 'TESTER');
assert(info.FlagDone && isempty(info.Refused) && isempty(info.Broken), 'ON02: %s %s', info.Refused, strjoin(info.Broken, ' | '));
leftNotices = fcn_CarMesh3D_processHealth(workingFolder);
assert(numel(leftNotices) == 1 && strcmp(leftNotices.File, twoNotices(1).File), 'The wrong notice was repaired.');
% (the same notice handed in again: its file no longer differs)
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionRepair, workingFolder, libraryFolder, 'ON02', 'Notices', twoNotices(2), 'Who', 'TESTER');
assert(~info.FlagDone && contains(info.Refused, 'Nothing to repair') && isempty(info.Broken), 'Not as expected: %s %s', info.Refused, info.Reason);
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused repair changed a file.');
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionRepair, workingFolder, libraryFolder, 'ON02', 'Notices', leftNotices, 'Who', 'TESTER');
assert(info.FlagDone && isempty(fcn_CarMesh3D_processHealth(workingFolder)), 'ON02: %s %s', info.Refused, strjoin(info.Broken, ' | '));
assert(isempty(findobj('Number',figNum)));

%% TEST case: ON11, the start record written again
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: ON11\n', figNum);
% For automatic testing only: the start record moved aside
startName = ['workingCopyStart_' vehicleID '.mat'];
fcn_INTERNAL_mustBeTemp(tempRoot, fullfile(workingFolder, startName));
movefile(fullfile(workingFolder, startName), fullfile(stashFolder, startName));
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionRepair, workingFolder, libraryFolder, 'ON11', 'Who', 'TESTER');
assert(isempty(info.Refused), 'ON11 refused: %s (%s)', info.Refused, info.Reason);
assert(isfile(fullfile(workingFolder, startName)) && info.Records.FlagJournalWritten);
assert(~fcn_INTERNAL_has(state, 'ON11'), 'ON11 is still there.');
unaccounted = fcn_INTERNAL_note(unaccounted, info);
assert(isequal(fcn_INTERNAL_bytes(libraryFolder), libraryBytes), 'The library folder changed.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: ON01 is refused until P7
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: ON01\n', figNum);
% For automatic testing only: the stage-1 cache moved aside, and put back
cacheFile = fullfile(workingFolder, 'cache', 'stage1_mesh.mat');
fcn_INTERNAL_mustBeTemp(tempRoot, cacheFile);
movefile(cacheFile, fullfile(stashFolder, 'stage1_mesh.mat'));
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionRepair, workingFolder, libraryFolder, 'rebuildStage1', 'Who', 'TESTER');
assert(~info.FlagDone && ~info.FlagAllowed && contains(info.Refused, 'not built yet (P7)') && isempty(info.Broken), ...
    'Not as expected: %s %s', info.Refused, info.Reason);
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused repair changed a file.');
movefile(fullfile(stashFolder, 'stage1_mesh.mat'), cacheFile);
assert(isempty(findobj('Number',figNum)));

%% TEST case: ON08, the library changed: set aside and made again
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: ON08\n', figNum);
% For automatic testing only: the demo library's flips saved anew
libraryFlips = fcn_CarMesh3D_recordFaceFlips(libraryFolder);
fcn_INTERNAL_mustBeTemp(tempRoot, libraryFolder);
fcn_CarMesh3D_recordFaceFlips(libraryFolder, Flips=struct('Points', libraryFlips.Points(1:end-1, :), ...
    'Normals', libraryFlips.Normals(1:end-1, :), 'NumFaces', libraryFlips.NumFaces), Who='TESTER');
libraryBytes = fcn_INTERNAL_bytes(libraryFolder);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionRepair, workingFolder, libraryFolder, 'ON08', 'Who', 'TESTER');
assert(isempty(info.Refused), 'ON08 refused: %s (%s)', info.Refused, info.Reason);
assert(~isempty(info.Records.SetAsideAction) && isfolder(info.Records.SetAsideAction.SetAsideFolder));
assert(~fcn_INTERNAL_has(state, 'ON08'), 'ON08 is still there.');
unaccounted = fcn_INTERNAL_note(unaccounted, info);
assert(isequal(fcn_INTERNAL_bytes(libraryFolder), libraryBytes), 'The library folder changed.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: ON10 is refused: nothing writes a script
figNum = 20007;
fprintf(1,'Figure %.0f: TEST case: ON10\n', figNum);
% For automatic testing only: the working copy's script no longer replays
scriptFile = fullfile(workingFolder, ['script_CarMesh3D_vehicle_' vehicleID '.m']);
fcn_INTERNAL_mustBeTemp(tempRoot, scriptFile);
scriptText = strrep(fileread(scriptFile), 'fcn_CarMesh3D_applyFaceFlips(', 'fcn_CarMesh3D_noReplay(');
fileID = fopen(scriptFile, 'w');
fwrite(fileID, scriptText);
fclose(fileID);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionRepair, workingFolder, libraryFolder, 'ON10', 'Who', 'TESTER');
assert(~info.FlagDone && contains(info.Refused, 'script') && isempty(info.Broken), 'Not as expected: %s %s', info.Refused, info.Reason);
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused repair changed a file.');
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
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionRepair, libraryFolder, libraryFolder, 'ON06', 'FigNum', []);
assert(~info.FlagDone && ~info.FlagAllowed && ~isempty(info.Refused));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionRepair, libraryFolder, libraryFolder, 'noSuchRepair', 'FlagDryRun', true, 'FigNum', -1);
assert(~info.FlagDone && ~info.FlagAllowed && info.FlagDryRun && ~info.DryRun.FlagAllowed && ~isempty(info.Refused) && isempty(info.Code));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% BUG cases
% (none)

%% Nothing is left open
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore && numel(timerfindall) == numTimersBefore);

%% THE PROMISES: no repair left a broken promise
assert(isempty(unaccounted), 'BROKEN PROMISES (all other cases passed): %s', strjoin(unaccounted, ' | '));

%% Fail conditions
if 1==0
    %% A working folder that does not exist
    fcn_CarMesh3D_actionRepair(fullfile(tempdir, 'noSuchFolder_CarMesh3D', vehicleID), libraryFolder, 'ON06');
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

%% fcn_INTERNAL_has
function flagHas = fcn_INTERNAL_has(state, code)
% True when the state holds the finding of this code
flagHas = ~isempty(state.Findings) && any(strcmp({state.Findings.Code}, code));
end % Ends fcn_INTERNAL_has

%% fcn_INTERNAL_note
function unaccounted = fcn_INTERNAL_note(unaccounted, info)
% A journal line the row does not account for is noted for the last
% section; any other broken promise stops the test here
for ith_line = 1:numel(info.Broken)
    sentence = info.Broken{ith_line};
    assert(contains(sentence, 'does not account for'), 'A promise is broken (%s): %s', info.Code, sentence);
    fprintf(1, '  NOTED (%s): %s\n', info.Code, sentence);
    unaccounted{end+1} = sprintf('%s: %s', info.Code, sentence); %#ok<AGROW>
end
end % Ends fcn_INTERNAL_note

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
