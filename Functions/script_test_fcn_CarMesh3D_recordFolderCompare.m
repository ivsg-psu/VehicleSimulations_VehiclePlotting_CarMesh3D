% script_test_fcn_CarMesh3D_recordFolderCompare.m
% Tests fcn_CarMesh3D_recordFolderCompare
% Which files of a vehicle folder (a working copy) differ from the
% library's copy, by what the files hold (layer 1 of the process design,
% ruling RL13 and contract point CG27).
% Everything is done on TWO demo copies of the Fit in a new folder under
% tempdir: one stands in as the working copy (work\<ID>) and one as the
% library (library\<ID>). The real vehicle's folder is only copied from.
% A file is "removed" by moving it (movefile) to a folder beside the
% copies, inside the test folder, and put back by copying it from the
% other copy: nothing is deleted. The test folder is left there and its
% path is printed.
%
% "As the main window does today": the main window's own functions
% (fcn_INTERNAL_changedFiles and fcn_INTERNAL_sameFile, local functions
% of fcn_CarMesh3D_main) cannot be called from outside, so their lines
% are RESTATED here, in fcn_INTERNAL_mainChangedFiles and
% fcn_INTERNAL_mainSameFile below (copied on 2026-12-27). The comparison
% is therefore with a copy: it does not notice a later change of main.
% Where this function differs from main on purpose (a watched .mat file
% saved again with the same values; the start record; files only the
% library has), the test asserts this function's answer and PRINTS the
% main window's.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_recordFolderCompare
%   % * First write (drafted with Claude)

% TO-DO:
%
% (none)

%% Set up the workspace
close all;

% For automatic testing only: two demo copies of the Fit in a new folder
% under tempdir, and what must be the same at the end
vehicleID = '2009_Honda_Fit_Sport';
pathBefore = path;
cleanupPath = onCleanup(@() path(pathBefore));
numFiguresBefore = numel(findall(groot, 'Type', 'figure'));
numTimersBefore = numel(timerfindall);
testRoot = [tempname '_CarMesh3D_recordFolderCompare'];
mkdir(testRoot);
fprintf(1, 'The test folders are under: %s\n', testRoot);
fprintf(1, 'Making two demo copies of the Fit (a few seconds)...\n');
workFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=fullfile(testRoot, 'work'), FigNum=-1);
libraryFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=fullfile(testRoot, 'library'), FigNum=-1);
workFolder = workFiles.Folder;
libraryFolder = libraryFiles.Folder;
realFolder = workFiles.SourceFolder;
% (both copies are inside the test folder, and neither is the vehicle's own folder)
canonicalRoot = lower(char(java.io.File(testRoot).getCanonicalPath()));
assert(startsWith(lower(workFolder), canonicalRoot) && startsWith(lower(libraryFolder), canonicalRoot));
assert(~strcmpi(workFolder, realFolder) && ~strcmpi(libraryFolder, realFolder) && ~strcmpi(workFolder, libraryFolder));
% (where a "removed" file is moved to: beside the copies, in the test folder)
setAsideFolder = fullfile(testRoot, 'setAside');
mkdir(setAsideFolder);

% The files this test changes, by their names inside a vehicle's folder
labelsName = sprintf('labelEdits_%s.mat', vehicleID);
flipsName = sprintf('faceFlips_%s.mat', vehicleID);
scriptName = sprintf('script_CarMesh3D_vehicle_%s.m', vehicleID);
parametersName = sprintf('vehicleParameters_%s.mat', vehicleID);
outlineName = sprintf('vehicleOutline_%s.mat', vehicleID);
lampsName = sprintf('lampFunctions_%s.csv', vehicleID);
journalName = sprintf('meshHistory_%s.csv', vehicleID);
startName = sprintf('workingCopyStart_%s.mat', vehicleID);
reviewName = fullfile('checks', sprintf('review_%s.mat', vehicleID));
for name = {labelsName, flipsName, scriptName, parametersName, outlineName, lampsName, journalName, reviewName, fullfile('cache', 'stage1_mesh.mat')}
    assert(isfile(fullfile(workFolder, name{1})) && isfile(fullfile(libraryFolder, name{1})), 'The Fit''s copy has no %s', name{1});
end

%% DEMO case: which files of a working copy differ from the library's?
figNum = 10001;
titleString = sprintf('DEMO case: which files of a working copy differ from the library''s?');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% For automatic testing only: every file of the test folder, before
before = fcn_INTERNAL_snapshot(testRoot);

% folder: the working copy's folder (here a demo copy of the Fit)
% libraryFolder: the library's folder of the same vehicle (here a second
% demo copy)
[comparison, info] = fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder);

% For automatic testing only: every file of the test folder, after
after = fcn_INTERNAL_snapshot(testRoot);

% Check variable types and sizes
comparisonNames = {'Changed', 'OnlyInFolder', 'OnlyInLibrary', 'Skipped', 'NumCompared', 'FlagSame'};
infoNames = {'Folder', 'LibraryFolder', 'ID', 'ByFingerprint', 'Unreadable', 'FlagByFingerprint', 'ByFingerprintReason', ...
    'SkippedInFolder', 'SkippedInLibrary', 'SkipRules', 'ChunkBytes'};
assert(isstruct(comparison) && isscalar(comparison) && isequal(fieldnames(comparison)', comparisonNames));
assert(isstruct(info) && isscalar(info) && isequal(fieldnames(info)', infoNames));
for name = {'Changed', 'OnlyInFolder', 'OnlyInLibrary', 'Skipped'}
    assert(iscellstr(comparison.(name{1})) && size(comparison.(name{1}), 1) == 1, '%s is not a 1 x N list of names', name{1}); %#ok<ISCLSTR>
end
assert(isnumeric(comparison.NumCompared) && isscalar(comparison.NumCompared) && islogical(comparison.FlagSame) && isscalar(comparison.FlagSame));
assert(iscellstr(info.ByFingerprint) && iscellstr(info.Unreadable) && iscellstr(info.SkippedInFolder) && iscellstr(info.SkippedInLibrary)); %#ok<ISCLSTR>

% Check variable values: two fresh copies of one vehicle are the same
assert(comparison.FlagSame && isempty(comparison.Changed) && isempty(comparison.OnlyInFolder) && isempty(comparison.OnlyInLibrary));
assert(isequal(size(comparison.Changed), [1 0]) && isequal(size(comparison.OnlyInFolder), [1 0]) && isequal(size(comparison.OnlyInLibrary), [1 0]));
% (the cache and the journal are left out, and said to be)
assert(ismember(journalName, comparison.Skipped) && ismember(fullfile('cache', 'stage1_mesh.mat'), comparison.Skipped));
assert(isequal(info.SkippedInFolder, info.SkippedInLibrary) && isequal(comparison.Skipped, info.SkippedInFolder));
assert(issorted(comparison.Skipped));
% (every file that is not left out was compared, the six watched ones by
% fingerprint)
allWorkFiles = fcn_INTERNAL_listRelative(workFolder);
assert(comparison.NumCompared == numel(allWorkFiles) - numel(info.SkippedInFolder) && comparison.NumCompared > 6);
watchedNames = sort({labelsName, flipsName, scriptName, parametersName, sprintf('rawMesh_%s.mat', vehicleID), sprintf('vehicleMesh_%s.mat', vehicleID)});
assert(isequal(info.ByFingerprint, watchedNames(isfile(fullfile(workFolder, watchedNames)))));
assert(numel(info.ByFingerprint) >= 5);
assert(isempty(info.Unreadable));
assert(islogical(info.FlagByFingerprint) && info.FlagByFingerprint && ischar(info.ByFingerprintReason) && isempty(info.ByFingerprintReason));
assert(info.ChunkBytes == 4 * 1024 * 1024);
assert(strcmp(info.ID, vehicleID) && strcmpi(info.Folder, workFolder) && strcmpi(info.LibraryFolder, libraryFolder));
% (the rules of what is left out)
assert(isequal(info.SkipRules, {'inFolder', 'cache'; 'nameStarts', 'meshHistory_'; 'named', 'buildLog.txt'; 'atTop', startName; 'inFolder', 'removedAtCommit'}));
% (the same as the main window's rule, restated)
assert(isempty(fcn_INTERNAL_mainChangedFiles(workFolder, libraryFolder)));
% (the function wrote, changed and removed no file, in either folder)
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));
fprintf(1, '  Two fresh copies: %d files compared (%d by fingerprint), %d left out, FlagSame %d\n', ...
    comparison.NumCompared, numel(info.ByFingerprint), numel(comparison.Skipped), comparison.FlagSame);

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a watched .mat file saved again with the same values is NOT changed
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: a watched file saved again with the same values\n', figNum);
% (the label edits, loaded and saved again: the values are the same, the
% bytes are not, since a .mat file keeps the time it was saved inside it)
fcn_INTERNAL_saveAgain(fullfile(workFolder, labelsName));
assert(~fcn_INTERNAL_mainSameFile(fullfile(workFolder, labelsName), fullfile(libraryFolder, labelsName)), ...
    'The file saved again has the same bytes: the case shows nothing');
resaved = fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder);
assert(resaved.FlagSame && isempty(resaved.Changed));
% THE KNOWN, WANTED DIFFERENCE from the main window: it compares bytes
mainList = fcn_INTERNAL_mainChangedFiles(workFolder, libraryFolder);
assert(isequal(mainList, {labelsName}));
fprintf(1, ['  A watched .mat file (%s) saved again with the same values:\n' ...
    '    this function: Changed = {%s}, FlagSame %d (compared by what the file holds)\n' ...
    '    the main window''s rule (restated; it compares bytes): changed = {%s}\n' ...
    '    This difference is known and wanted (ruling RL13).\n'], labelsName, strjoin(resaved.Changed, ', '), resaved.FlagSame, strjoin(mainList, ', '));
% (the face flips saved again by another person: the same flips, so the
% same; who saved them and when is not part of what they are)
loaded = load(fullfile(workFolder, flipsName));
loaded.faceFlips.Who = 'someoneElse';
loaded.faceFlips.SavedOn = '2031-01-01 00:00:00';
fcn_INTERNAL_saveStructure(fullfile(workFolder, flipsName), loaded);
resaved = fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder);
assert(resaved.FlagSame);
% (the script with the other kind of line endings: the same text)
scriptText = fileread(fullfile(workFolder, scriptName));
if contains(scriptText, sprintf('\r\n'))
    otherEndings = strrep(scriptText, sprintf('\r\n'), newline);
else
    otherEndings = strrep(scriptText, newline, sprintf('\r\n'));
end
assert(~strcmp(otherEndings, scriptText));
fcn_INTERNAL_writeBytes(fullfile(workFolder, scriptName), unicode2native(otherEndings, 'UTF-8'));
resaved = fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder);
assert(resaved.FlagSame);
mainList = fcn_INTERNAL_mainChangedFiles(workFolder, libraryFolder);
fprintf(1, '  With the flips saved again by another person and the script''s line endings changed too: this function FlagSame %d; the main window''s rule: {%s}\n', ...
    resaved.FlagSame, strjoin(mainList, ', '));
assert(isequal(sort(mainList), sort({labelsName, flipsName, scriptName})));
% (THE LIMIT: only the six watched files are compared by value. Another
% .mat file saved again with the same values counts as changed, here as
% in the main window)
fcn_INTERNAL_saveAgain(fullfile(workFolder, outlineName));
resaved = fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder);
assert(isequal(resaved.Changed, {outlineName}) && ~resaved.FlagSame);
fprintf(1, '  A .mat file that is NOT watched (%s) saved again with the same values: Changed = {%s} (compared by bytes, as in the main window)\n', ...
    outlineName, strjoin(resaved.Changed, ', '));
% (put back: the copies are the same again, bytes and all)
fcn_INTERNAL_putBack(libraryFolder, workFolder, {labelsName, flipsName, scriptName, outlineName});
assert(isempty(fcn_INTERNAL_mainChangedFiles(workFolder, libraryFolder)));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a changed value is changed
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: a changed value\n', figNum);
% (a watched .mat file with one more value in it)
loaded = load(fullfile(workFolder, parametersName));
loaded.oneMoreValue = 7;
fcn_INTERNAL_saveStructure(fullfile(workFolder, parametersName), loaded);
changedOne = fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder);
assert(isequal(changedOne.Changed, {parametersName}) && ~changedOne.FlagSame && isempty(changedOne.OnlyInFolder) && isempty(changedOne.OnlyInLibrary));
fcn_INTERNAL_assertSameAsMain(changedOne, workFolder, libraryFolder);
% (the flips with one flip's point moved, or one flip added when there is none)
loaded = load(fullfile(workFolder, flipsName));
if isempty(loaded.faceFlips.Points)
    loaded.faceFlips.Points = [1 2 3];
    loaded.faceFlips.Normals = [0 0 1];
else
    loaded.faceFlips.Points(1, 1) = loaded.faceFlips.Points(1, 1) + 0.5;
end
fcn_INTERNAL_saveStructure(fullfile(workFolder, flipsName), loaded);
% (the script with one more line)
fcn_INTERNAL_writeBytes(fullfile(workFolder, scriptName), unicode2native([scriptText newline '% one more line'], 'UTF-8'));
% (a file that is not watched: one byte changed, the same length; and
% another made longer)
lampBytes = fcn_INTERNAL_readBytes(fullfile(workFolder, lampsName));
lampBytes(end) = lampBytes(end) + 1;
fcn_INTERNAL_writeBytes(fullfile(workFolder, lampsName), lampBytes);
reviewBytes = fcn_INTERNAL_readBytes(fullfile(workFolder, reviewName));
fcn_INTERNAL_writeBytes(fullfile(workFolder, reviewName), [reviewBytes; uint8(0)]);
changedMore = fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder);
assert(isequal(changedMore.Changed, sort({parametersName, flipsName, scriptName, lampsName, reviewName})));   % (reviewName is the file in a subfolder)
assert(issorted(changedMore.Changed) && ~changedMore.FlagSame && changedMore.NumCompared == comparison.NumCompared);
fcn_INTERNAL_assertSameAsMain(changedMore, workFolder, libraryFolder);
% (the other way round, the library compared with the working copy: the
% same files are changed)
turnedRound = fcn_CarMesh3D_recordFolderCompare(libraryFolder, workFolder);
assert(isequal(turnedRound.Changed, changedMore.Changed));
fcn_INTERNAL_putBack(libraryFolder, workFolder, {parametersName, flipsName, scriptName, lampsName, reviewName});
assert(isempty(fcn_INTERNAL_mainChangedFiles(workFolder, libraryFolder)));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: an added file and a removed file
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: an added and a removed file\n', figNum);
% (added to the working copy: one file in the folder, one in a subfolder
% that is there, one in a new subfolder two levels down)
addedNames = {'addedNote.txt', fullfile('checks', 'addedCheck.txt'), fullfile('newFolder', 'deeper', 'addedDeep.txt')};
mkdir(fullfile(workFolder, 'newFolder', 'deeper'));
for name = addedNames
    fcn_INTERNAL_writeBytes(fullfile(workFolder, name{1}), uint8('added by the test'));
end
% (removed from the working copy: moved to the folder beside the copies;
% nothing is deleted)
movefile(fullfile(workFolder, lampsName), fullfile(setAsideFolder, lampsName));
addedRemoved = fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder);
assert(isequal(addedRemoved.OnlyInFolder, sort(addedNames)) && isequal(addedRemoved.OnlyInLibrary, {lampsName}));
assert(isempty(addedRemoved.Changed) && ~addedRemoved.FlagSame && addedRemoved.NumCompared == comparison.NumCompared - 1);
% (the main window lists the added files, and does NOT notice the removed one)
mainList = fcn_INTERNAL_mainChangedFiles(workFolder, libraryFolder);
assert(isequal(sort(mainList), sort(addedNames)));
fprintf(1, '  A file removed from the working copy (%s): this function OnlyInLibrary = {%s}; the main window''s rule does not list it: {%s}\n', ...
    lampsName, strjoin(addedRemoved.OnlyInLibrary, ', '), strjoin(mainList, ', '));
% (the other way round: what was only here is only there)
turnedRound = fcn_CarMesh3D_recordFolderCompare(libraryFolder, workFolder);
assert(isequal(turnedRound.OnlyInLibrary, addedRemoved.OnlyInFolder) && isequal(turnedRound.OnlyInFolder, addedRemoved.OnlyInLibrary));
% (removed and changed are told apart)
fcn_INTERNAL_writeBytes(fullfile(workFolder, 'addedNote.txt'), uint8('added by the test'));
fcn_INTERNAL_writeBytes(fullfile(libraryFolder, 'addedNote.txt'), uint8('ADDED by the test'));
bothKinds = fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder);
assert(isequal(bothKinds.Changed, {'addedNote.txt'}) && isequal(bothKinds.OnlyInFolder, sort(addedNames(2:3))) && isequal(bothKinds.OnlyInLibrary, {lampsName}));
% (put back, and the added files moved aside)
movefile(fullfile(setAsideFolder, lampsName), fullfile(workFolder, lampsName));
movefile(fullfile(workFolder, 'addedNote.txt'), fullfile(setAsideFolder, 'addedNote_work.txt'));
movefile(fullfile(libraryFolder, 'addedNote.txt'), fullfile(setAsideFolder, 'addedNote_library.txt'));
movefile(fullfile(workFolder, 'checks', 'addedCheck.txt'), fullfile(setAsideFolder, 'addedCheck.txt'));
movefile(fullfile(workFolder, 'newFolder'), fullfile(setAsideFolder, 'newFolder'));
backAgain = fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder);
assert(isequal(backAgain, comparison));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: what is left out: the cache, the journal, the build log, the start record
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: the files left out\n', figNum);
% (each of these is changed or added in the working copy only)
journalBytes = fcn_INTERNAL_readBytes(fullfile(workFolder, journalName));
fcn_INTERNAL_writeBytes(fullfile(workFolder, journalName), [journalBytes; uint8(sprintf('"2031-01-01 00:00:00","test","tested","a line the library does not have"\r\n'))']);
fcn_INTERNAL_writeBytes(fullfile(workFolder, 'cache', 'addedCache.mat'), uint8('not really a cache'));
mkdir(fullfile(workFolder, 'cache', 'deeper'));
fcn_INTERNAL_writeBytes(fullfile(workFolder, 'cache', 'deeper', 'addedCache.txt'), uint8('in the cache, deeper'));
fcn_INTERNAL_writeBytes(fullfile(workFolder, 'buildLog.txt'), uint8('a build log'));
fcn_INTERNAL_writeBytes(fullfile(workFolder, 'checks', 'buildLog.txt'), uint8('a build log in a subfolder'));
fcn_INTERNAL_writeBytes(fullfile(workFolder, 'checks', 'meshHistory_other.csv'), uint8('a journal by name, in a subfolder'));
fcn_INTERNAL_writeBytes(fullfile(workFolder, startName), uint8('stands in for the start record'));
leftOutNames = sort({journalName, fullfile('cache', 'addedCache.mat'), fullfile('cache', 'deeper', 'addedCache.txt'), 'buildLog.txt', ...
    fullfile('checks', 'buildLog.txt'), fullfile('checks', 'meshHistory_other.csv'), startName});
leftOut = fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder);
assert(leftOut.FlagSame && isempty(leftOut.Changed) && isempty(leftOut.OnlyInFolder) && isempty(leftOut.OnlyInLibrary));
assert(all(ismember(leftOutNames, leftOut.Skipped)) && leftOut.NumCompared == comparison.NumCompared);
[~, leftOutInfo] = fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder);
assert(all(ismember(leftOutNames, leftOutInfo.SkippedInFolder)));
assert(isequal(sort(setdiff(leftOutInfo.SkippedInFolder, leftOutInfo.SkippedInLibrary)), setdiff(leftOutNames, {journalName})));
% (THE START RECORD, contract point CG27: the main window's rule lists it
% as a changed file, and a commit would copy it into the library; this
% function leaves it out. Nothing else differs.)
mainList = fcn_INTERNAL_mainChangedFiles(workFolder, libraryFolder);
assert(isequal(mainList, {startName}));
fprintf(1, '  The start record in an untouched working copy: this function FlagSame %d; the main window''s rule: changed = {%s}\n', leftOut.FlagSame, strjoin(mainList, ', '));
% (the same in the LIBRARY folder is left out too, when the folders are
% given the other way round)
turnedRound = fcn_CarMesh3D_recordFolderCompare(libraryFolder, workFolder);
assert(turnedRound.FlagSame && all(ismember(leftOutNames, turnedRound.Skipped)));
% (NOT left out: a file of the start record's name in a SUBFOLDER, a
% folder named cache deeper down, and names that only look alike)
notLeftOut = sort({fullfile('checks', startName), fullfile('checks', 'cache', 'kept.txt'), 'cacheNotes.txt', 'myBuildLog.txt', 'old_meshHistory_.csv'});
mkdir(fullfile(workFolder, 'checks', 'cache'));
for name = notLeftOut
    fcn_INTERNAL_writeBytes(fullfile(workFolder, name{1}), uint8('not left out'));
end
kept = fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder);
assert(isequal(kept.OnlyInFolder, notLeftOut) && ~kept.FlagSame && isempty(intersect(notLeftOut, kept.Skipped)));
% (moved aside again)
mkdir(fullfile(setAsideFolder, 'notLeftOut'));
movefile(fullfile(workFolder, 'checks', startName), fullfile(setAsideFolder, 'notLeftOut', startName));
movefile(fullfile(workFolder, 'checks', 'cache'), fullfile(setAsideFolder, 'notLeftOut', 'cache'));
movefile(fullfile(workFolder, 'cacheNotes.txt'), fullfile(setAsideFolder, 'notLeftOut', 'cacheNotes.txt'));
movefile(fullfile(workFolder, 'myBuildLog.txt'), fullfile(setAsideFolder, 'notLeftOut', 'myBuildLog.txt'));
movefile(fullfile(workFolder, 'old_meshHistory_.csv'), fullfile(setAsideFolder, 'notLeftOut', 'old_meshHistory_.csv'));
assert(fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder).FlagSame);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the six watched files are the ones fcn_CarMesh3D_recordFingerprints watches
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: the watched files'' names\n', figNum);
% (the names are written in both functions. Each watched file of the
% working copy is written over with junk in turn: exactly its field of
% the fingerprints changes, and exactly that file is Changed.)
watchedFields = {'Labels', 'Flips', 'Script', 'Parameters', 'RawMesh', 'Mesh'};
watchedOfField = {labelsName, flipsName, scriptName, parametersName, sprintf('rawMesh_%s.mat', vehicleID), sprintf('vehicleMesh_%s.mat', vehicleID)};
libraryFingerprints = fcn_CarMesh3D_recordFingerprints(libraryFolder);
assert(isequal(fieldnames(libraryFingerprints)', watchedFields));
numTried = 0;
for ithField = 1:numel(watchedFields)
    oneName = watchedOfField{ithField};
    if ~isfile(fullfile(workFolder, oneName))
        fprintf(1, '   (the Fit''s copy has no %s: not tried)\n', oneName);
        continue;
    end
    numTried = numTried + 1;
    fcn_INTERNAL_writeBytes(fullfile(workFolder, oneName), uint8([1 2 3 4 5 6 7]));
    workFingerprints = fcn_CarMesh3D_recordFingerprints(workFolder);
    for ithOther = 1:numel(watchedFields)
        assert(strcmp(workFingerprints.(watchedFields{ithOther}), libraryFingerprints.(watchedFields{ithOther})) == (ithOther ~= ithField), ...
            'Junk in %s: the fingerprint %s is not as expected', oneName, watchedFields{ithOther});
    end
    [junked, junkedInfo] = fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder);
    assert(isequal(junked.Changed, {oneName}) && ismember(oneName, junkedInfo.ByFingerprint));
    fcn_INTERNAL_putBack(libraryFolder, workFolder, {oneName});
end
assert(numTried >= 5);
assert(fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder).FlagSame);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a file that cannot be read counts as changed, and is named
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: a file that cannot be read\n', figNum);
% (a file that is not watched, the same in both copies, held locked by
% Java in the working copy while the function is called: it opens, and
% its bytes cannot be read. The lock is taken and let go inside the local
% function below.)
[lockedComparison, lockedInfo] = fcn_INTERNAL_callWhileLocked(fullfile(workFolder, lampsName), workFolder, libraryFolder);
assert(isequal(lockedComparison.Changed, {lampsName}) && isequal(lockedInfo.Unreadable, {lampsName}) && ~lockedComparison.FlagSame);
% (let go again: the same)
[againComparison, againInfo] = fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder);
assert(againComparison.FlagSame && isempty(againInfo.Unreadable));
% (the same with the locked file in the LIBRARY folder)
[lockedComparison, lockedInfo] = fcn_INTERNAL_callWhileLocked(fullfile(libraryFolder, lampsName), workFolder, libraryFolder);
assert(isequal(lockedComparison.Changed, {lampsName}) && isequal(lockedInfo.Unreadable, {lampsName}) && ~lockedComparison.FlagSame);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a WATCHED file that cannot be read is changed and named, never "the same" (RL38)
figNum = 20009;
fprintf(1,'Figure %.0f: TEST case: a watched file that cannot be read\n', figNum);
% (a watched file, the same in both copies, locked in the working copy:
% it has no fingerprint, so it is Changed, named in Unreadable, and not
% among the files compared by fingerprint)
[lockedComparison, lockedInfo] = fcn_INTERNAL_callWhileLocked(fullfile(workFolder, labelsName), workFolder, libraryFolder);
assert(isequal(lockedComparison.Changed, {labelsName}) && isequal(lockedInfo.Unreadable, {labelsName}) && ~lockedComparison.FlagSame);
assert(~ismember(labelsName, lockedInfo.ByFingerprint) && numel(lockedInfo.ByFingerprint) == numel(info.ByFingerprint) - 1);
assert(lockedInfo.FlagByFingerprint && lockedComparison.NumCompared == comparison.NumCompared);
% (locked in the library folder: the same)
[lockedComparison, lockedInfo] = fcn_INTERNAL_callWhileLocked(fullfile(libraryFolder, labelsName), workFolder, libraryFolder);
assert(isequal(lockedComparison.Changed, {labelsName}) && isequal(lockedInfo.Unreadable, {labelsName}));
% (TWO UNREADABLE FILES ARE NOT "THE SAME": the label edits made a file
% of no bytes in BOTH copies. Neither has a fingerprint; the two empty
% fingerprints must not compare as equal.)
mkdir(fullfile(setAsideFolder, 'kept'));
copyfile(fullfile(libraryFolder, labelsName), fullfile(setAsideFolder, 'kept', labelsName));
fcn_INTERNAL_writeBytes(fullfile(workFolder, labelsName), uint8([]));
fcn_INTERNAL_writeBytes(fullfile(libraryFolder, labelsName), uint8([]));
[bothEmpty, bothEmptyInfo] = fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder);
assert(isequal(bothEmpty.Changed, {labelsName}) && isequal(bothEmptyInfo.Unreadable, {labelsName}) && ~bothEmpty.FlagSame);
% (the main window's rule, restated, calls two files of no bytes the
% same: it lists only the stand-in for the start record, left in the
% working copy by an earlier case)
mainList = fcn_INTERNAL_mainChangedFiles(workFolder, libraryFolder);
assert(isequal(mainList, {startName}));
fprintf(1, '  A watched file of no bytes in both folders: this function Changed = {%s}, Unreadable = {%s}; the main window''s rule (restated) does not list it\n', ...
    strjoin(bothEmpty.Changed, ', '), strjoin(bothEmptyInfo.Unreadable, ', '));
% (put back in both)
fcn_INTERNAL_putBack(fullfile(setAsideFolder, 'kept'), workFolder, {labelsName});
fcn_INTERNAL_putBack(fullfile(setAsideFolder, 'kept'), libraryFolder, {labelsName});
assert(fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder).FlagSame);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: when the watched files cannot be fingerprinted at all, this is said
figNum = 20010;
fprintf(1,'Figure %.0f: TEST case: fingerprinting not possible\n', figNum);
% (fcn_CarMesh3D_recordFingerprints stops for nothing a folder can hold,
% so here a stand-in of the same name, which always stops, is what MATLAB
% finds for the length of one call: inside the local function below,
% which puts things back whatever happens. The stand-in's file is in
% the test folder.)
[shadowComparison, shadowInfo] = fcn_INTERNAL_callWithoutFingerprints(testRoot, workFolder, libraryFolder);
assert(isequal(path, pathBefore));
assert(~shadowInfo.FlagByFingerprint && contains(shadowInfo.ByFingerprintReason, 'could not be fingerprinted') ...
    && contains(shadowInfo.ByFingerprintReason, 'stand-in'));
% (the watched files were compared by bytes: none by fingerprint; two
% identical copies are still the same)
assert(isempty(shadowInfo.ByFingerprint) && shadowComparison.FlagSame && shadowComparison.NumCompared == comparison.NumCompared);
% (and then a watched .mat file saved again with the same values counts
% as changed, as in the main window: toward "changed", never "the same")
fcn_INTERNAL_saveAgain(fullfile(workFolder, labelsName));
[shadowComparison, shadowInfo] = fcn_INTERNAL_callWithoutFingerprints(testRoot, workFolder, libraryFolder);
assert(isequal(shadowComparison.Changed, {labelsName}) && ~shadowInfo.FlagByFingerprint);
% (with the real function back: the same again, and said to be by fingerprint)
[realComparison, realInfo] = fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder);
assert(realComparison.FlagSame && realInfo.FlagByFingerprint && isempty(realInfo.ByFingerprintReason) && ismember(labelsName, realInfo.ByFingerprint));
fcn_INTERNAL_putBack(libraryFolder, workFolder, {labelsName});
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: large files are compared a piece at a time
figNum = 20011;
fprintf(1,'Figure %.0f: TEST case: files larger than one piece\n', figNum);
% (a file of 9 MB, more than two pieces of 4 MB, the same in both copies)
bigName = 'bigFileOfTheTest.bin';
bigBytes = uint8(mod((1:9e6)' * 7 + floor((1:9e6)' / 251), 256));
fcn_INTERNAL_writeBytes(fullfile(workFolder, bigName), bigBytes);
fcn_INTERNAL_writeBytes(fullfile(libraryFolder, bigName), bigBytes);
assert(numel(bigBytes) > 2 * info.ChunkBytes);
bigSame = fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder);
assert(bigSame.FlagSame && bigSame.NumCompared == comparison.NumCompared + 1);
% (one byte other in the FIRST piece, in a MIDDLE piece, and the very
% LAST byte: each is seen)
for changedPlace = [1, info.ChunkBytes + 5, numel(bigBytes)]
    otherBytes = bigBytes;
    otherBytes(changedPlace) = bitxor(otherBytes(changedPlace), uint8(1));
    fcn_INTERNAL_writeBytes(fullfile(workFolder, bigName), otherBytes);
    bigChanged = fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder);
    assert(isequal(bigChanged.Changed, {bigName}), 'A byte changed at place %d was not seen', changedPlace);
    % (the main window's rule, restated, lists it too, with the stand-in
    % for the start record left by an earlier case)
    assert(isequal(sort(fcn_INTERNAL_mainChangedFiles(workFolder, libraryFolder)), sort({bigName, startName})));
end
% (exactly one piece long, and one byte more: the edges of a piece)
for edgeLength = [info.ChunkBytes, info.ChunkBytes + 1]
    fcn_INTERNAL_writeBytes(fullfile(workFolder, bigName), bigBytes(1:edgeLength));
    fcn_INTERNAL_writeBytes(fullfile(libraryFolder, bigName), bigBytes(1:edgeLength));
    assert(fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder).FlagSame);
    otherBytes = bigBytes(1:edgeLength);
    otherBytes(end) = bitxor(otherBytes(end), uint8(1));
    fcn_INTERNAL_writeBytes(fullfile(workFolder, bigName), otherBytes);
    assert(isequal(fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder).Changed, {bigName}));
end
% (the large file locked in the working copy: changed, and named)
fcn_INTERNAL_writeBytes(fullfile(workFolder, bigName), bigBytes);
fcn_INTERNAL_writeBytes(fullfile(libraryFolder, bigName), bigBytes);
[lockedComparison, lockedInfo] = fcn_INTERNAL_callWhileLocked(fullfile(workFolder, bigName), workFolder, libraryFolder);
assert(isequal(lockedComparison.Changed, {bigName}) && isequal(lockedInfo.Unreadable, {bigName}));
% (moved aside from both)
movefile(fullfile(workFolder, bigName), fullfile(setAsideFolder, 'bigFile_work.bin'));
movefile(fullfile(libraryFolder, bigName), fullfile(setAsideFolder, 'bigFile_library.bin'));
assert(fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder).FlagSame);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the two folders
figNum = 20007;
fprintf(1,'Figure %.0f: TEST case: the two folders\n', figNum);
% (a folder compared with itself is the same)
selfComparison = fcn_CarMesh3D_recordFolderCompare(workFolder, workFolder);
assert(selfComparison.FlagSame && selfComparison.NumCompared == comparison.NumCompared);
% (an empty library folder: every file is only in the working copy)
emptyLibrary = fullfile(testRoot, 'emptyLibrary', vehicleID);
mkdir(emptyLibrary);
againstEmpty = fcn_CarMesh3D_recordFolderCompare(workFolder, emptyLibrary);
assert(againstEmpty.NumCompared == 0 && isempty(againstEmpty.Changed) && isempty(againstEmpty.OnlyInLibrary) && ~againstEmpty.FlagSame);
assert(numel(againstEmpty.OnlyInFolder) == againComparison.NumCompared && issorted(againstEmpty.OnlyInFolder));
% (the main window's rule, restated, lists the same files and one more:
% the stand-in for the start record, left in the working copy by the
% case before this one, which this function leaves out)
mainList = fcn_INTERNAL_mainChangedFiles(workFolder, emptyLibrary);
assert(isfile(fullfile(workFolder, startName)));
assert(isequal(sort(mainList(:)'), sort([againstEmpty.OnlyInFolder, {startName}])));
emptyListing = dir(emptyLibrary);
assert(all([emptyListing.isdir]) && numel(emptyListing) == 2);   % (no file and no folder was made in it)
% (two empty folders are the same)
otherEmpty = fullfile(testRoot, 'otherEmpty', vehicleID);
mkdir(otherEmpty);
twoEmpty = fcn_CarMesh3D_recordFolderCompare(emptyLibrary, otherEmpty);
assert(twoEmpty.FlagSame && twoEmpty.NumCompared == 0 && isequal(size(twoEmpty.Skipped), [1 0]));
% (folders of two different names are two different vehicles: refused,
% in fast mode too)
otherVehicle = fullfile(testRoot, 'otherEmpty', '2031_Other_Vehicle');
mkdir(otherVehicle);
for figNumGiven = {[], -1}
    errorID = '';
    try
        fcn_CarMesh3D_recordFolderCompare(workFolder, otherVehicle, FigNum=figNumGiven{1});
    catch nameError
        errorID = nameError.identifier;
    end
    assert(strcmp(errorID, 'CarMesh3D:badInput'), 'Two different names: no error, or another: "%s"', errorID);
end
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the function writes no file in either folder
figNum = 20008;
fprintf(1,'Figure %.0f: TEST case: no file is written\n', figNum);
% (with a change of each kind in place)
fcn_INTERNAL_saveAgain(fullfile(workFolder, labelsName));
fcn_INTERNAL_writeBytes(fullfile(workFolder, 'addedAtTheEnd.txt'), uint8('added'));
before = fcn_INTERNAL_snapshot(testRoot);
[lastComparison, lastInfo] = fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder);
fcn_CarMesh3D_recordFolderCompare(libraryFolder, workFolder);
fcn_CarMesh3D_recordFolderCompare(workFolder, emptyLibrary);
after = fcn_INTERNAL_snapshot(testRoot);
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));
assert(isequal(lastComparison.OnlyInFolder, {'addedAtTheEnd.txt'}) && isempty(lastComparison.Changed));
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
[fastComparison, fastInfo] = fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder, FigNum=[]);
assert(isequal(fastComparison, lastComparison) && isequal(fastInfo, lastInfo));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
[fastComparison, fastInfo] = fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder, FigNum=-1);
assert(isequal(fastComparison, lastComparison) && isequal(fastInfo, lastInfo));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Fast mode still checks the folders - NO FIGURE, FAST MODE
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode, a folder that is missing or empty is an error\n',figNum);
badFolders = {'', filesep, '2031_NoSuch_Vehicle_Anywhere', fullfile(testRoot, 'noSuchFolder', vehicleID), 7};
badCalls = {@(folder) fcn_CarMesh3D_recordFolderCompare(folder, libraryFolder), @(folder) fcn_CarMesh3D_recordFolderCompare(folder, libraryFolder, FigNum=-1), ...
    @(folder) fcn_CarMesh3D_recordFolderCompare(workFolder, folder), @(folder) fcn_CarMesh3D_recordFolderCompare(workFolder, folder, FigNum=-1)};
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

%% Nothing left behind
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);
assert(numel(timerfindall) == numTimersBefore);
assert(isequal(path, pathBefore));
fprintf(1, 'Left in place (not removed): %s\n', testRoot);

%% BUG cases
% (none)

%% Fail conditions
if 1==0
    %% The folder does not exist
    fcn_CarMesh3D_recordFolderCompare('Z:\noSuchFolder\2009_Honda_Fit_Sport', 'Z:\noSuchLibrary\2009_Honda_Fit_Sport');

    %% The two folders are of different vehicles
    fcn_CarMesh3D_recordFolderCompare(fullfile(tempdir, 'a', '2009_Honda_Fit_Sport'), fullfile(tempdir, 'b', '2012_Honda_Civic_Si'));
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

%% fcn_INTERNAL_mainChangedFiles
function files = fcn_INTERNAL_mainChangedFiles(workFolder, vehicleFolder)
% The lines of fcn_CarMesh3D_main's local function
% fcn_INTERNAL_changedFiles, RESTATED (copied 2026-12-27; main's function
% cannot be called from here), with fcn_INTERNAL_sameFile below:
% the working copy's files (not its cache) that are new or differ from the
% vehicle's, as paths relative to the folder. The change log and the
% build log do not count.
files = {};
if ~isfolder(workFolder)
    return;
end
listing = dir(fullfile(workFolder, '**', '*'));
listing = listing(~[listing.isdir]);
for ith_file = 1:numel(listing)
    fullName = fullfile(listing(ith_file).folder, listing(ith_file).name);
    relative = fullName(numel(workFolder) + 2:end);
    if startsWith(relative, ['cache' filesep]) || startsWith(listing(ith_file).name, 'meshHistory_') ...
            || strcmp(listing(ith_file).name, 'buildLog.txt')
        continue;
    end
    other = fullfile(vehicleFolder, relative);
    if ~isfile(other) || ~fcn_INTERNAL_mainSameFile(fullName, other)
        files{end+1} = relative; %#ok<AGROW>
    end
end
end % Ends fcn_INTERNAL_mainChangedFiles

%% fcn_INTERNAL_mainSameFile
function flagSame = fcn_INTERNAL_mainSameFile(fileA, fileB)
% The lines of fcn_CarMesh3D_main's local function fcn_INTERNAL_sameFile,
% RESTATED (copied 2026-12-27): the same length, then the same bytes
infoA = dir(fileA);
infoB = dir(fileB);
flagSame = false;
if infoA.bytes ~= infoB.bytes
    return;
end
fidA = fopen(fileA, 'r');
bytesA = fread(fidA, Inf, '*uint8');
fclose(fidA);
fidB = fopen(fileB, 'r');
bytesB = fread(fidB, Inf, '*uint8');
fclose(fidB);
flagSame = isequal(bytesA, bytesB);
end % Ends fcn_INTERNAL_mainSameFile

%% fcn_INTERNAL_assertSameAsMain
function fcn_INTERNAL_assertSameAsMain(comparison, workFolder, vehicleFolder)
% The main window's list (restated) is this function's Changed and
% OnlyInFolder together. Only for cases where the two rules are meant to
% agree: no watched file saved again with the same values, no start
% record.
mainList = fcn_INTERNAL_mainChangedFiles(workFolder, vehicleFolder);
assert(isequal(sort(mainList(:)'), sort([comparison.Changed, comparison.OnlyInFolder])), 'The list differs from the main window''s');
end % Ends fcn_INTERNAL_assertSameAsMain

%% fcn_INTERNAL_checkInTest
function fcn_INTERNAL_checkInTest(fileName)
% Stops unless the file is in this test's folder under tempdir
assert(contains(fileName, '_CarMesh3D_recordFolderCompare') && startsWith(lower(fileName), lower(regexprep(tempdir, '[\\/]+$', ''))), ...
    'Not a file of the test folder: %s', fileName);
end % Ends fcn_INTERNAL_checkInTest

%% fcn_INTERNAL_saveAgain
function fcn_INTERNAL_saveAgain(fileName)
% Loads a .mat file of the test folder and saves the same variables
% again: the same values, in a file written now
fcn_INTERNAL_saveStructure(fileName, load(fileName));
end % Ends fcn_INTERNAL_saveAgain

%% fcn_INTERNAL_saveStructure
function fcn_INTERNAL_saveStructure(fileName, loaded) %#ok<INUSD>
% Saves the fields of a structure as the variables of a .mat file of the
% test folder
fcn_INTERNAL_checkInTest(fileName);
save(fileName, '-struct', 'loaded');
end % Ends fcn_INTERNAL_saveStructure

%% fcn_INTERNAL_readBytes
function bytes = fcn_INTERNAL_readBytes(fileName)
% A file's bytes, as a column
fileID = fopen(fileName, 'r');
bytes = fread(fileID, Inf, '*uint8');
fclose(fileID);
end % Ends fcn_INTERNAL_readBytes

%% fcn_INTERNAL_writeBytes
function fcn_INTERNAL_writeBytes(fileName, bytes)
% Writes a file over with the bytes given (only ever a file of the test
% folder under tempdir)
fcn_INTERNAL_checkInTest(fileName);
fileID = fopen(fileName, 'w');
fwrite(fileID, bytes);
fclose(fileID);
end % Ends fcn_INTERNAL_writeBytes

%% fcn_INTERNAL_putBack
function fcn_INTERNAL_putBack(fromFolder, toFolder, names)
% Copies files of one demo copy over those of the other, so that the two
% hold the same bytes again (both folders are in the test folder)
for ith_name = 1:numel(names)
    target = fullfile(toFolder, names{ith_name});
    fcn_INTERNAL_checkInTest(target);
    [flagCopied, message] = copyfile(fullfile(fromFolder, names{ith_name}), target, 'f');
    assert(flagCopied, 'Could not put %s back: %s', names{ith_name}, message);
end
end % Ends fcn_INTERNAL_putBack

%% fcn_INTERNAL_callWhileLocked
function [comparison, info] = fcn_INTERNAL_callWhileLocked(fileName, folder, libraryFolder)
% Calls the function while one file is held locked (Java's lock on the
% whole file, which on Windows stops every other read of its bytes). The
% lock is let go whatever happens. Nothing is written to the file: it is
% only held.
fcn_INTERNAL_checkInTest(fileName);
heldFile = java.io.RandomAccessFile(fileName, 'rw');
heldChannel = heldFile.getChannel();
heldLock = heldChannel.lock();
letGo = onCleanup(@() fcn_INTERNAL_letGo(heldLock, heldChannel, heldFile));
[comparison, info] = fcn_CarMesh3D_recordFolderCompare(folder, libraryFolder);
end % Ends fcn_INTERNAL_callWhileLocked

%% fcn_INTERNAL_callWithoutFingerprints
function [comparison, info] = fcn_INTERNAL_callWithoutFingerprints(testRoot, folder, libraryFolder)
% Calls the function while fcn_CarMesh3D_recordFingerprints cannot be
% used: a stand-in of that name, which always stops with an error, is
% written into a folder of the test folder, and that folder is made
% MATLAB's current folder for the one call (the stand-in's file stays in
% the test folder, where nothing finds it afterwards).
standInFolder = fullfile(testRoot, 'standIn');
fcn_INTERNAL_checkInTest(fullfile(standInFolder, 'x'));
if ~isfolder(standInFolder)
    mkdir(standInFolder);
    fcn_INTERNAL_writeBytes(fullfile(standInFolder, 'fcn_CarMesh3D_recordFingerprints.m'), uint8(sprintf([ ...
        'function [fingerprints, info] = fcn_CarMesh3D_recordFingerprints(varargin) %%#ok<STOUT,INUSD>\n' ...
        '%% A stand-in made by script_test_fcn_CarMesh3D_recordFolderCompare: it always stops.\n' ...
        'error(''CarMesh3D:testStandIn'', ''This is the test''''s stand-in: it always stops.'');\n' ...
        'end\n'])));
end
% (MATLAB looks in its current folder before its path, and a test run
% with "run" has the repo's Functions folder as its current folder; so
% the stand-in's folder is made the CURRENT folder for the one call, and
% the folder is put back whatever happens. The path is not changed.)
realFile = which('fcn_CarMesh3D_recordFingerprints');
oldFolder = cd(standInFolder);
goBack = onCleanup(@() fcn_INTERNAL_goBack(oldFolder));
assert(startsWith(lower(which('fcn_CarMesh3D_recordFingerprints')), lower(standInFolder)), 'The stand-in is not the one MATLAB finds');
[comparison, info] = fcn_CarMesh3D_recordFolderCompare(folder, libraryFolder);
clear goBack
assert(strcmpi(pwd, oldFolder) && strcmpi(which('fcn_CarMesh3D_recordFingerprints'), realFile), 'The real function is not back');
end % Ends fcn_INTERNAL_callWithoutFingerprints

%% fcn_INTERNAL_goBack
function fcn_INTERNAL_goBack(oldFolder)
% Makes the folder the current one again, and has MATLAB forget the
% stand-in
cd(oldFolder);
clear fcn_CarMesh3D_recordFingerprints
end % Ends fcn_INTERNAL_goBack

%% fcn_INTERNAL_letGo
function fcn_INTERNAL_letGo(heldLock, heldChannel, heldFile)
% Lets a Java file lock go, and closes its file
heldLock.release();
heldChannel.close();
heldFile.close();
end % Ends fcn_INTERNAL_letGo

%% fcn_INTERNAL_listRelative
function names = fcn_INTERNAL_listRelative(folder)
% Every file under a folder, by its name inside the folder
listing = dir(fullfile(folder, '**', '*'));
listing = listing(~[listing.isdir]);
names = cell(1, numel(listing));
for ith_file = 1:numel(listing)
    fullName = fullfile(listing(ith_file).folder, listing(ith_file).name);
    names{ith_file} = fullName(numel(folder) + 2:end);
end
end % Ends fcn_INTERNAL_listRelative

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
