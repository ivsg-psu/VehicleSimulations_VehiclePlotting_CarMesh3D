% script_test_fcn_CarMesh3D_recordFiles.m
% Tests fcn_CarMesh3D_recordFiles
% For each file of a vehicle's folder that the process knows: is it
% there, and can it be read as its kind, with nothing of its content
% returned (layer 1 of the process design, contract point CG2).
% Everything is done on a demo copy of the Fit in a new folder under
% tempdir, never on a real vehicle's folder. A file is "removed" by
% moving it (movefile) to a folder beside the copy, inside the test
% folder: nothing is deleted. The test folder is left there and its path
% is printed.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_recordFiles
%   % * First write (drafted with Claude)

% TO-DO:
%
% (none)

%% Set up the workspace
close all;

% For automatic testing only: a demo copy of the Fit in a new folder under
% tempdir, and what must be the same at the end
vehicleID = '2009_Honda_Fit_Sport';
pathBefore = path;
cleanupPath = onCleanup(@() path(pathBefore));
numFiguresBefore = numel(findall(groot, 'Type', 'figure'));
numTimersBefore = numel(timerfindall);
testRoot = [tempname '_CarMesh3D_recordFiles'];
mkdir(testRoot);
fprintf(1, 'The test folders are under: %s\n', testRoot);
demoFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=testRoot, FigNum=-1);
demoFolder = demoFiles.Folder;
realFolder = demoFiles.SourceFolder;
% (the copy is inside the test folder, and is not the vehicle's own folder)
assert(startsWith(lower(demoFolder), lower(char(java.io.File(testRoot).getCanonicalPath()))) && ~strcmpi(demoFolder, realFolder));
fprintf(1, 'Reading every file of the real vehicle''s folder, to show at the end that none changed (a few seconds)...\n');
realBefore = fcn_INTERNAL_snapshot(realFolder);
% (where a "removed" file is moved to: beside the copy, in the test folder)
setAsideFolder = fullfile(testRoot, 'setAside');
mkdir(setAsideFolder);

% The fields, in order, and each one's file inside the folder (written
% out here, not taken from the function, so a change of either shows)
fieldNames = {'Script', 'Parameters', 'RawMesh', 'LabelEdits', 'FaceFlips', 'LampFunctions', 'LampSources', ...
    'Mesh', 'Levels', 'Outline', 'Journal', 'Answers', 'BuildRecord', 'Stage1'};
shortNames = {sprintf('script_CarMesh3D_vehicle_%s.m', vehicleID), sprintf('vehicleParameters_%s.mat', vehicleID), ...
    sprintf('rawMesh_%s.mat', vehicleID), sprintf('labelEdits_%s.mat', vehicleID), sprintf('faceFlips_%s.mat', vehicleID), ...
    sprintf('lampFunctions_%s.csv', vehicleID), sprintf('lampFunctionsSources_%s.csv', vehicleID), ...
    sprintf('vehicleMesh_%s.mat', vehicleID), sprintf('vehicleLevels_%s.mat', vehicleID), sprintf('vehicleOutline_%s.mat', vehicleID), ...
    sprintf('meshHistory_%s.csv', vehicleID), fullfile('checks', sprintf('review_%s.mat', vehicleID)), ...
    fullfile('checks', sprintf('buildInputs_%s.mat', vehicleID)), fullfile('cache', 'stage1_mesh.mat')};
fileOf = cell2struct(cellfun(@(shortName) fullfile(demoFolder, shortName), shortNames, 'UniformOutput', false), fieldNames, 2);

%% DEMO case: which of a vehicle's files are there, and which can be read
figNum = 10001;
titleString = sprintf('DEMO case: which of a vehicle''s files are there, and which can be read');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% For automatic testing only: every file of the test folder, before
before = fcn_INTERNAL_snapshot(testRoot);

% folder: the vehicle's folder (here a demo copy of the Fit)
[files, info] = fcn_CarMesh3D_recordFiles(demoFolder);

% For automatic testing only: every file of the test folder, after
after = fcn_INTERNAL_snapshot(testRoot);

% Check variable types and sizes: two structures of true/false, with the
% fields in the contract's order
assert(isstruct(files) && isscalar(files) && isequal(fieldnames(files)', {'Exists', 'Readable', 'Checked'}));
% (Checked: how deep each file's test looks, one of four words, the
% fourteen fields in the same order)
assert(isstruct(files.Checked) && isscalar(files.Checked) && isequal(fieldnames(files.Checked)', fieldNames));
assert(all(structfun(@(word) ischar(word) && any(strcmp(word, {'content', 'variables', 'header', 'opens'})), files.Checked)));
assert(isequal(struct2cell(files.Checked)', {'opens', 'variables', 'variables', 'variables', 'content', 'header', 'opens', ...
    'variables', 'variables', 'variables', 'header', 'variables', 'variables', 'variables'}));
assert(isstruct(files.Exists) && isscalar(files.Exists) && isequal(fieldnames(files.Exists)', fieldNames));
assert(isstruct(files.Readable) && isscalar(files.Readable) && isequal(fieldnames(files.Readable)', fieldNames));
assert(all(structfun(@(value) islogical(value) && isscalar(value), files.Exists)));
assert(all(structfun(@(value) islogical(value) && isscalar(value), files.Readable)));
assert(isstruct(info) && isscalar(info) && isequal(fieldnames(info)', {'Folder', 'ID', 'NumExist', 'NumReadable'}));
assert(ischar(info.Folder) && ischar(info.ID) && isnumeric(info.NumExist) && isscalar(info.NumExist) && isnumeric(info.NumReadable) && isscalar(info.NumReadable));

% Check variable values: every file the Fit has is there and readable,
% and a file it does not have is neither
numThere = 0;
for ithField = 1:numel(fieldNames)
    flagThere = isfile(fileOf.(fieldNames{ithField}));
    numThere = numThere + flagThere;
    assert(files.Exists.(fieldNames{ithField}) == flagThere, 'Exists.%s is wrong', fieldNames{ithField});
    assert(files.Readable.(fieldNames{ithField}) == flagThere, 'Readable.%s is wrong', fieldNames{ithField});
end
% (the Fit is a finished vehicle: these it must have, so the test is not
% passed by a folder with nothing in it)
mustHave = {'Script', 'Parameters', 'RawMesh', 'LabelEdits', 'FaceFlips', 'LampFunctions', 'LampSources', 'Mesh', 'Levels', 'Outline', 'Journal', 'Answers', 'Stage1'};
for ithField = 1:numel(mustHave)
    assert(files.Exists.(mustHave{ithField}) && files.Readable.(mustHave{ithField}), 'The Fit''s %s is not there or not readable', mustHave{ithField});
end
fprintf(1, 'The Fit''s copy has a build record: %d\n', files.Exists.BuildRecord);
assert(info.NumExist == numThere && info.NumReadable == numThere);
assert(strcmp(info.ID, vehicleID));
% (the folder is a full path, of the folder given)
assert(~isempty(regexp(info.Folder, '^([A-Za-z]:[\\/]|[\\/])', 'once')) && isfolder(info.Folder) && endsWith(info.Folder, vehicleID));
% (the function wrote, changed and removed no file)
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a relative folder name gives the same flags as the full path
figNum = 20007;
fprintf(1,'Figure %.0f: TEST case: a relative folder name\n', figNum);
% (the copy's folder named from MATLAB's current folder: up to the
% drive's root, then down. Only when both are on one drive.)
hereFolder = pwd;
if numel(hereFolder) >= 3 && numel(demoFolder) >= 3 && hereFolder(2) == ':' && strcmpi(hereFolder(1:3), demoFolder(1:3))
    numUp = numel(strsplit(regexprep(hereFolder(4:end), '[\\/]+$', ''), {'\', '/'}));
    if isempty(regexprep(hereFolder(4:end), '[\\/]+$', ''))
        numUp = 0;
    end
    relativeFolder = [repmat(['..' filesep], 1, numUp) demoFolder(4:end)];
    assert(isfolder(relativeFolder) && isempty(regexp(relativeFolder, '^([A-Za-z]:|[\\/])', 'once')));
    [relativeFiles, relativeInfo] = fcn_CarMesh3D_recordFiles(relativeFolder);
    assert(isequal(relativeFiles, files));
    assert(relativeInfo.NumExist == info.NumExist && relativeInfo.NumReadable == info.NumReadable && strcmp(relativeInfo.ID, vehicleID));
    % (the folder is returned as a full path all the same)
    assert(~isempty(regexp(relativeInfo.Folder, '^[A-Za-z]:[\\/]', 'once')) && ~contains(relativeInfo.Folder, '..') && strcmpi(relativeInfo.Folder, info.Folder));
else
    fprintf(1, '   (not run: the current folder and the test folder are on different drives)\n');
end
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a removed file reads false / false, and no other answer changes
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: a removed file\n', figNum);
% (moved to the folder beside the copy; nothing is deleted)
movefile(fileOf.Mesh, fullfile(setAsideFolder, sprintf('vehicleMesh_%s.mat', vehicleID)));
[goneFiles, goneInfo] = fcn_CarMesh3D_recordFiles(demoFolder);
assert(~goneFiles.Exists.Mesh && ~goneFiles.Readable.Mesh);
assert(isequal(rmfield(goneFiles.Exists, 'Mesh'), rmfield(files.Exists, 'Mesh')));
assert(isequal(rmfield(goneFiles.Readable, 'Mesh'), rmfield(files.Readable, 'Mesh')));
assert(goneInfo.NumExist == info.NumExist - 1 && goneInfo.NumReadable == info.NumReadable - 1);
% (a file in a subfolder: the stage-1 cache)
movefile(fileOf.Stage1, fullfile(setAsideFolder, 'stage1_mesh.mat'));
goneFiles = fcn_CarMesh3D_recordFiles(demoFolder);
assert(~goneFiles.Exists.Stage1 && ~goneFiles.Readable.Stage1);
% (put back: the file is there and readable again)
movefile(fullfile(setAsideFolder, 'stage1_mesh.mat'), fileOf.Stage1);
movefile(fullfile(setAsideFolder, sprintf('vehicleMesh_%s.mat', vehicleID)), fileOf.Mesh);
[backFiles, backInfo] = fcn_CarMesh3D_recordFiles(demoFolder);
assert(isequal(backFiles, files) && isequal(backInfo, info));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a file written over with junk bytes reads true / false
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: junk bytes\n', figNum);
junkBytes = uint8([0 1 2 255 254 77 13 10 5]);
% (a .mat file that is not one)
fcn_INTERNAL_writeBytes(fileOf.FaceFlips, junkBytes);
junkFiles = fcn_CarMesh3D_recordFiles(demoFolder);
assert(junkFiles.Exists.FaceFlips && ~junkFiles.Readable.FaceFlips);
assert(isequal(rmfield(junkFiles.Readable, 'FaceFlips'), rmfield(files.Readable, 'FaceFlips')) && isequal(junkFiles.Exists, files.Exists));
% (a large .mat file that is not one: the raw mesh)
fcn_INTERNAL_writeBytes(fileOf.RawMesh, junkBytes);
junkFiles = fcn_CarMesh3D_recordFiles(demoFolder);
assert(junkFiles.Exists.RawMesh && ~junkFiles.Readable.RawMesh);
% (the lamp functions with no line of column names)
fcn_INTERNAL_writeBytes(fileOf.LampFunctions, junkBytes);
junkFiles = fcn_CarMesh3D_recordFiles(demoFolder);
assert(junkFiles.Exists.LampFunctions && ~junkFiles.Readable.LampFunctions);
% (the lamp functions with one needed column missing: Source)
fcn_INTERNAL_writeBytes(fileOf.LampFunctions, uint8(sprintf('Unit,Kind,LowBeam,Default\r\n"front-left headlamp","headlamp",1,"edited"\r\n')));
junkFiles = fcn_CarMesh3D_recordFiles(demoFolder);
assert(junkFiles.Exists.LampFunctions && ~junkFiles.Readable.LampFunctions);
% (and with the three needed columns, in any order, among others: readable)
fcn_INTERNAL_writeBytes(fileOf.LampFunctions, uint8(sprintf('"Source","Unit",Kind,Default\r\n"a","front-left headlamp","headlamp","edited"\r\n')));
junkFiles = fcn_CarMesh3D_recordFiles(demoFolder);
assert(junkFiles.Exists.LampFunctions && junkFiles.Readable.LampFunctions);
% (the script is text of any kind: junk bytes can still be read, so it
% stays readable. Whether it is a good script is not this function's
% question.)
assert(junkFiles.Exists.Script && junkFiles.Readable.Script);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a .mat file that loads but does not hold its variable
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: a .mat file without its variable\n', figNum);
somethingElse = 1;
% (the built mesh must hold vehicleMesh, a structure)
save(fileOf.Mesh, 'somethingElse');
otherFiles = fcn_CarMesh3D_recordFiles(demoFolder);
assert(otherFiles.Exists.Mesh && ~otherFiles.Readable.Mesh);
vehicleMesh = 7;   % (the name, but not a structure)
save(fileOf.Mesh, 'vehicleMesh');
otherFiles = fcn_CarMesh3D_recordFiles(demoFolder);
assert(otherFiles.Exists.Mesh && ~otherFiles.Readable.Mesh);
% (the label edits: readable with no edits in the file, as
% fcn_CarMesh3D_recordLabelEdits takes it; not readable when the edits
% are not a cell array)
save(fileOf.LabelEdits, 'somethingElse');
otherFiles = fcn_CarMesh3D_recordFiles(demoFolder);
assert(otherFiles.Exists.LabelEdits && otherFiles.Readable.LabelEdits);
[~, editsInfo] = fcn_CarMesh3D_recordLabelEdits(demoFolder);
assert(editsInfo.Readable == otherFiles.Readable.LabelEdits);   % (the same answer as the file's own reader)
labelEditsAfterSimplify = 5;
save(fileOf.LabelEdits, 'labelEditsAfterSimplify');
otherFiles = fcn_CarMesh3D_recordFiles(demoFolder);
assert(otherFiles.Exists.LabelEdits && ~otherFiles.Readable.LabelEdits);
[~, editsInfo] = fcn_CarMesh3D_recordLabelEdits(demoFolder);
assert(editsInfo.Readable == otherFiles.Readable.LabelEdits);
% (the face flips are tested as their own reader tests them: a structure
% with the wrong fields, as fcn_CarMesh3D_processCasePress writes for
% its case 'wrongFields', is there and not readable)
faceFlips = struct('NotPoints', 1, 'NotNormals', 2);
save(fileOf.FaceFlips, 'faceFlips');
otherFiles = fcn_CarMesh3D_recordFiles(demoFolder);
assert(otherFiles.Exists.FaceFlips && ~otherFiles.Readable.FaceFlips);
[~, flipsInfo] = fcn_CarMesh3D_recordFaceFlips(demoFolder);
assert(flipsInfo.Readable == otherFiles.Readable.FaceFlips);   % (the same answer as the file's own reader)
% (not one structure but two: not readable either)
faceFlips = struct('Points', {zeros(0,3), zeros(0,3)}, 'Normals', {zeros(0,3), zeros(0,3)});
save(fileOf.FaceFlips, 'faceFlips');
otherFiles = fcn_CarMesh3D_recordFiles(demoFolder);
[~, flipsInfo] = fcn_CarMesh3D_recordFaceFlips(demoFolder);
assert(otherFiles.Exists.FaceFlips && ~otherFiles.Readable.FaceFlips && ~flipsInfo.Readable);
% (with Points and Normals: readable)
faceFlips = struct('Points', zeros(0,3), 'Normals', zeros(0,3));
save(fileOf.FaceFlips, 'faceFlips');
otherFiles = fcn_CarMesh3D_recordFiles(demoFolder);
[~, flipsInfo] = fcn_CarMesh3D_recordFaceFlips(demoFolder);
assert(otherFiles.Exists.FaceFlips && otherFiles.Readable.FaceFlips && flipsInfo.Readable);
% (the parameters: any structure will do, a file with none will not)
save(fileOf.Parameters, 'somethingElse');
otherFiles = fcn_CarMesh3D_recordFiles(demoFolder);
assert(otherFiles.Exists.Parameters && ~otherFiles.Readable.Parameters);
% (an empty structure is not readable: fcn_CarMesh3D_loadVehicleSpec
% refuses it)
emptyParameters = struct('DistancesLength', {});
save(fileOf.Parameters, 'emptyParameters');
otherFiles = fcn_CarMesh3D_recordFiles(demoFolder);
assert(otherFiles.Exists.Parameters && ~otherFiles.Readable.Parameters);
anyName = struct('DistancesLength', 4);
save(fileOf.Parameters, 'anyName');
otherFiles = fcn_CarMesh3D_recordFiles(demoFolder);
assert(otherFiles.Exists.Parameters && otherFiles.Readable.Parameters);
% (a build record, made here: the Fit may have none)
if ~isfolder(fullfile(demoFolder, 'checks'))
    mkdir(fullfile(demoFolder, 'checks'));
end
buildInputs = struct('Labels', '', 'Flips', '', 'Script', '', 'Parameters', '', 'RawMesh', '', 'BuiltAt', '2026-12-27 00:00:00');
save(fileOf.BuildRecord, 'buildInputs');
otherFiles = fcn_CarMesh3D_recordFiles(demoFolder);
assert(otherFiles.Exists.BuildRecord && otherFiles.Readable.BuildRecord);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a damaged journal reads true / false, and nothing of the journal is in any output
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: the journal\n', figNum);
% (the whole journal: no output holds any text but the folder and the ID,
% so no line of the journal can be in them)
assert(otherFiles.Exists.Journal && otherFiles.Readable.Journal);
% (a journal with its header and a line that holds a marker: still
% readable, and the marker is nowhere in the outputs)
marker = 'JOURNALMARKER271828';
fcn_INTERNAL_writeBytes(fileOf.Journal, uint8(sprintf('"Time","Who","Action","Details"\r\n"2026-12-27 00:00:00","%s","%s","%s"\r\n', marker, marker, marker)));
[markedFiles, markedInfo] = fcn_CarMesh3D_recordFiles(demoFolder);
assert(markedFiles.Exists.Journal && markedFiles.Readable.Journal);
assert(~contains(jsonencode(markedFiles), marker) && ~contains(jsonencode(markedInfo), marker));
assert(all(structfun(@islogical, markedFiles.Exists)) && all(structfun(@islogical, markedFiles.Readable)));
assert(isequal(fieldnames(markedInfo)', {'Folder', 'ID', 'NumExist', 'NumReadable'}));
% (damaged: it does not start with the header line. It is there, it is
% not readable, and the marker is nowhere in the outputs)
fcn_INTERNAL_writeBytes(fileOf.Journal, uint8(sprintf('%s is not a journal\r\n"a","b","%s"\r\n', marker, marker)));
[damagedFiles, damagedInfo] = fcn_CarMesh3D_recordFiles(demoFolder);
assert(damagedFiles.Exists.Journal && ~damagedFiles.Readable.Journal);
assert(~contains(jsonencode(damagedFiles), marker) && ~contains(jsonencode(damagedInfo), marker));
assert(damagedInfo.NumReadable == markedInfo.NumReadable - 1 && damagedInfo.NumExist == markedInfo.NumExist);
% (the same answer as the journal's own reader gives)
[~, journalInfo] = fcn_CarMesh3D_recordJournal(demoFolder);
assert(journalInfo.Readable == damagedFiles.Readable.Journal);
% (junk bytes: the same)
fcn_INTERNAL_writeBytes(fileOf.Journal, junkBytes);
damagedFiles = fcn_CarMesh3D_recordFiles(demoFolder);
assert(damagedFiles.Exists.Journal && ~damagedFiles.Readable.Journal);
% (an empty file is a journal with no line yet, as its reader takes it)
fcn_INTERNAL_writeBytes(fileOf.Journal, uint8([]));
emptyJournalFiles = fcn_CarMesh3D_recordFiles(demoFolder);
[~, journalInfo] = fcn_CarMesh3D_recordJournal(demoFolder);
assert(emptyJournalFiles.Exists.Journal && emptyJournalFiles.Readable.Journal && journalInfo.Readable);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: an empty folder gives all false, and nothing is made in it
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: an empty folder\n', figNum);
emptyFolder = fullfile(testRoot, 'empty', vehicleID);
mkdir(emptyFolder);
[emptyFiles, emptyInfo] = fcn_CarMesh3D_recordFiles(emptyFolder);
assert(isequal(fieldnames(emptyFiles.Exists)', fieldNames) && isequal(fieldnames(emptyFiles.Readable)', fieldNames));
assert(~any(structfun(@(value) value, emptyFiles.Exists)) && ~any(structfun(@(value) value, emptyFiles.Readable)));
assert(emptyInfo.NumExist == 0 && emptyInfo.NumReadable == 0 && strcmp(emptyInfo.ID, vehicleID));
emptyListing = dir(emptyFolder);
assert(all([emptyListing.isdir]) && numel(emptyListing) == 2);   % (no file and no folder was made)
% (a folder where a file's name is taken by a FOLDER: not a file, so it
% is not there)
mkdir(fullfile(emptyFolder, sprintf('meshHistory_%s.csv', vehicleID)));
folderFiles = fcn_CarMesh3D_recordFiles(emptyFolder);
assert(~folderFiles.Exists.Journal && ~folderFiles.Readable.Journal);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the function writes no file, also on damaged files
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: no file is written\n', figNum);
before = fcn_INTERNAL_snapshot(testRoot);
[lastFiles, lastInfo] = fcn_CarMesh3D_recordFiles(demoFolder);
fcn_CarMesh3D_recordFiles(emptyFolder);
after = fcn_INTERNAL_snapshot(testRoot);
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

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
[fastFiles, fastInfo] = fcn_CarMesh3D_recordFiles(demoFolder, FigNum=[]);
assert(isequal(fastFiles, lastFiles) && isequal(fastInfo, lastInfo));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
[fastFiles, fastInfo] = fcn_CarMesh3D_recordFiles(demoFolder, FigNum=-1);
assert(isequal(fastFiles, lastFiles) && isequal(fastInfo, lastInfo));
[fastEmptyFiles, fastEmptyInfo] = fcn_CarMesh3D_recordFiles(fullfile(testRoot, 'empty', vehicleID), FigNum=-1);
assert(isequal(fastEmptyFiles, folderFiles) && isequal(fastEmptyInfo, emptyInfo));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Fast mode still checks the folder - NO FIGURE, FAST MODE
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode, a folder that is missing or empty is an error\n',figNum);
badFolders = {'', filesep, '2031_NoSuch_Vehicle_Anywhere', fullfile(testRoot, 'noSuchFolder', vehicleID), 7};
badCalls = {@(folder) fcn_CarMesh3D_recordFiles(folder), @(folder) fcn_CarMesh3D_recordFiles(folder, FigNum=-1)};
for ithFolder = 1:numel(badFolders)
    for ithCall = 1:numel(badCalls)
        errorID = '';
        try
            badCalls{ithCall}(badFolders{ithFolder});
        catch folderError
            errorID = folderError.identifier;
        end
        assert(strcmp(errorID, 'CarMesh3D:noFolder'), 'Bad folder %d, call %d: no error, or another: "%s"', ithFolder, ithCall, errorID);
    end
end
assert(~isfolder(fullfile(testRoot, 'noSuchFolder')));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Nothing left behind, and the real vehicle untouched
fprintf(1, 'Reading every file of the real vehicle''s folder again (a few seconds)...\n');
realAfter = fcn_INTERNAL_snapshot(realFolder);
assert(isempty(fcn_INTERNAL_changedFiles(realBefore, realAfter)), 'A file of the real vehicle changed.');
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);
assert(numel(timerfindall) == numTimersBefore);
assert(isequal(path, pathBefore));
fprintf(1, 'Left in place (not removed): %s\n', testRoot);

%% BUG cases
% (none)

%% Fail conditions
if 1==0
    %% The folder does not exist
    fcn_CarMesh3D_recordFiles('Z:\noSuchFolder\2009_Honda_Fit_Sport');

    %% The folder is not text
    fcn_CarMesh3D_recordFiles(7);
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

%% fcn_INTERNAL_writeBytes
function fcn_INTERNAL_writeBytes(fileName, bytes)
% Writes a file over with the bytes given (only ever a file of the test
% folder under tempdir)
assert(startsWith(lower(fileName), lower(tempdir)) || contains(fileName, '_CarMesh3D_recordFiles'), 'Not a file of the test folder: %s', fileName);
fileID = fopen(fileName, 'w');
fwrite(fileID, bytes);
fclose(fileID);
end % Ends fcn_INTERNAL_writeBytes

%% fcn_INTERNAL_snapshot
function snapshot = fcn_INTERNAL_snapshot(folder)
% Every file under a folder, each with the fingerprint of its bytes: a
% map from the file's name inside the folder to that fingerprint
snapshot = containers.Map('KeyType', 'char', 'ValueType', 'char');
listing = dir(fullfile(folder, '**', '*'));
listing = listing(~[listing.isdir]);
for ithFile = 1:numel(listing)
    fullName = fullfile(listing(ithFile).folder, listing(ithFile).name);
    fileID = fopen(fullName, 'r');
    bytes = fread(fileID, Inf, '*uint8');
    fclose(fileID);
    snapshot(fullName(numel(folder)+2:end)) = fcn_CarMesh3D_fingerprint(bytes);
end
end % Ends fcn_INTERNAL_snapshot

%% fcn_INTERNAL_changedFiles
function changed = fcn_INTERNAL_changedFiles(before, after)
% The files that were added, removed or changed between two snapshots
% (sorted names; {} when the two are the same)
names = union(before.keys, after.keys);
changed = {};
for ithName = 1:numel(names)
    name = names{ithName};
    if ~(isKey(before, name) && isKey(after, name) && strcmp(before(name), after(name)))
        changed{end+1} = name; %#ok<AGROW>
    end
end
changed = sort(changed);
end % Ends fcn_INTERNAL_changedFiles
