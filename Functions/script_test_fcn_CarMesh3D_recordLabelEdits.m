% script_test_fcn_CarMesh3D_recordLabelEdits.m
% Tests fcn_CarMesh3D_recordLabelEdits
% The reader and writer of a vehicle's label edits (layer 1 of the process
% design). The key test is equivalence with today's code: the same file
% serves the painter, the build and this function. Everything is done on
% a demo copy of the Fit in a new folder under tempdir, never on a real
% vehicle's folder; the folder is left there and its path is printed.
%
% What "today's code" is here: the painter's own reader and writer are
% inside its window (fcn_CarMesh3D_paintLabels, saveEdits and loadEdits)
% and cannot be called without opening it. So today's READER is
% fcn_CarMesh3D_meshWithLabelEdits (it loads the file and applies the
% edits, with no window), together with a direct load of the file; and
% today's WRITER is the painter's one line, save(editsFile,
% 'labelEditsAfterSimplify'), written out here. The file the demo copy
% starts with was written by the painter itself.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_recordLabelEdits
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
testRoot = [tempname '_CarMesh3D_recordLabelEdits'];
mkdir(testRoot);
fprintf(1, 'The test folders are under: %s\n', testRoot);
demoFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=testRoot, FigNum=-1);
demoFolder = demoFiles.Folder;
realFolder = demoFiles.SourceFolder;
% (the copy is inside the test folder, and is not the vehicle's own folder)
assert(startsWith(lower(demoFolder), lower(char(java.io.File(testRoot).getCanonicalPath()))) && ~strcmpi(demoFolder, realFolder));
editsFile = fullfile(demoFolder, sprintf('labelEdits_%s.mat', vehicleID));
journalFile = fullfile(demoFolder, sprintf('meshHistory_%s.csv', vehicleID));
editsName = fullfile(vehicleID, sprintf('labelEdits_%s.mat', vehicleID));       % (names inside testRoot)
journalName = fullfile(vehicleID, sprintf('meshHistory_%s.csv', vehicleID));
assert(isfile(editsFile), 'The Fit has no label edits file: this test needs one.');
fprintf(1, 'Reading every file of the real vehicle''s folder, to show at the end that none changed (a few seconds)...\n');
realBefore = fcn_INTERNAL_snapshot(realFolder);
% (today's reader, set to return the stage-1 mesh with the saved edits
% and nothing else done to it)
todayReader = @(folder) fcn_CarMesh3D_meshWithLabelEdits(folder, FlagAlways=true, FlagOrientFaces=false, ...
    FlagFaceFlips=false, FlagLampFunctions=false, FigNum=-1);

%% DEMO case: read a vehicle's label edits
figNum = 10001;
titleString = sprintf('DEMO case: read a vehicle''s label edits');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% folder: the vehicle's folder (here a demo copy of the Fit)
[edits, info] = fcn_CarMesh3D_recordLabelEdits(demoFolder);

% Check variable types and sizes
assert(iscell(edits));
assert(isstruct(info) && isscalar(info));
assert(isequal(fieldnames(info)', {'Exists', 'Readable', 'NumEdits', 'NumEmptyFilter', 'Fingerprint', 'FlagWritten', 'Refused', 'FlagJournalWritten', 'SetAsideFile'}));
assert(ischar(info.Fingerprint) && numel(info.Fingerprint) == 64);

% Check variable values
assert(info.Exists && info.Readable && ~info.FlagWritten && ~info.FlagJournalWritten && isempty(info.Refused));
assert(info.NumEdits == numel(edits) && info.NumEdits > 0);
assert(info.NumEmptyFilter == 0);
fprintf(1, '  the Fit: %d label edits\n', info.NumEdits);

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: (a) the new reader returns what today's reader returns
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: the new reader against today''s reader\n', figNum);
originalEdits = edits;
% (the file's content read directly)
loaded = load(editsFile, 'labelEditsAfterSimplify');
assert(isequal(edits, loaded.labelEditsAfterSimplify));
% (today's reader: the same number of edits)
fprintf(1, 'Today''s reader on the Fit (a few seconds)...\n');
[meshOriginal, infoToday] = todayReader(demoFolder);
assert(infoToday.NumEdits == info.NumEdits);
assert(strcmp(infoToday.Source, 'stage-1 mesh with the saved edits'));
% (and the same mesh: the new reader's edits, applied as today's reader
% applies them, give the mesh today's reader gives)
stage1 = load(fullfile(demoFolder, 'cache', 'stage1_mesh.mat'), 'cacheOutputs');
meshFromNew = fcn_CarMesh3D_editLabels(stage1.cacheOutputs.vehicleMesh, Edits=edits, FigNum=-1);
meshFromNew = fcn_CarMesh3D_findLampCovers(meshFromNew, FigNum=-1);
if ~isfield(meshFromNew, 'FaceAlpha') || numel(meshFromNew.FaceAlpha) ~= size(meshFromNew.Faces,1)
    meshFromNew.FaceAlpha = ones(size(meshFromNew.Faces,1),1);
end
assert(isequaln(meshFromNew, meshOriginal));
% (the fingerprint is the one fcn_CarMesh3D_recordFingerprints gives)
fingerprints = fcn_CarMesh3D_recordFingerprints(demoFolder, FlagFresh=true);
assert(strcmp(info.Fingerprint, fingerprints.Labels));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: (b, c) the new writer; today's reader reads its file; only the file and the journal change
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: the new writer against today''s reader\n', figNum);
% (changed edits: the last edit loses half its points if it has some,
% and is given a name of the test's own)
newEdits = originalEdits;
lastEdit = newEdits{end};
if isfield(lastEdit, 'Points') && size(lastEdit.Points, 1) > 1
    lastEdit.Points = lastEdit.Points(1:floor(size(lastEdit.Points, 1)/2), :);
end
lastEdit.Name = 'a name the person wrote';
newEdits{end} = lastEdit;
assert(~isequal(newEdits, originalEdits));

journalBefore = fcn_CarMesh3D_recordJournal(demoFolder);
before = fcn_INTERNAL_snapshot(testRoot);
[writtenEdits, writeInfo] = fcn_CarMesh3D_recordLabelEdits(demoFolder, Edits=newEdits, Who='TST');
after = fcn_INTERNAL_snapshot(testRoot);
assert(writeInfo.FlagWritten && writeInfo.FlagJournalWritten && isempty(writeInfo.Refused), 'not written: %s', writeInfo.Refused);
% (c) write then read returns the same data, the name included (W009)
assert(isequal(writtenEdits, newEdits));
[readBack, readInfo] = fcn_CarMesh3D_recordLabelEdits(demoFolder);
assert(isequal(readBack, newEdits) && strcmp(readBack{end}.Name, 'a name the person wrote'));
assert(readInfo.NumEdits == numel(newEdits) && strcmp(readInfo.Fingerprint, writeInfo.Fingerprint));
assert(~strcmp(writeInfo.Fingerprint, info.Fingerprint));
% (only the edits file and the journal changed, in the whole test folder)
changed = fcn_INTERNAL_changedFiles(before, after);
assert(isequal(changed, sort({editsName, journalName})), 'changed: %s', strjoin(changed, ', '));
% (the file is in today's format: the one variable, a cell array)
fileVariables = whos('-file', editsFile);
assert(isscalar(fileVariables) && strcmp(fileVariables.name, 'labelEditsAfterSimplify') && strcmp(fileVariables.class, 'cell'));
% (one journal line: who, the action, the file, the fingerprint before and after)
journalAfter = fcn_CarMesh3D_recordJournal(demoFolder);
assert(height(journalAfter) == height(journalBefore) + 1);
assert(isequal(journalAfter(1:end-1, :), journalBefore));
assert(journalAfter.Who(end) == "TST" && journalAfter.Action(end) == "label edits saved");
assert(journalAfter.Details(end) == string(sprintf('labelEdits_%s.mat: %s -> %s', vehicleID, info.Fingerprint, writeInfo.Fingerprint)));
% (b) today's reader reads the new writer's file ...
[meshNewWriter, infoNewWriter] = todayReader(demoFolder);
assert(infoNewWriter.NumEdits == numel(newEdits));
loaded = load(editsFile, 'labelEditsAfterSimplify');
assert(isequal(loaded.labelEditsAfterSimplify, newEdits));
% ... exactly as it reads the same edits written by today's writer (the
% painter's line), in the same demo copy: the new writer's file is
% replaced by today's writer's, which holds the same edits, so the cases
% after this one find the folder as the new writer left it but for the
% file's bytes
bytesNewWriter = fcn_INTERNAL_fileBytes(editsFile);
labelEditsAfterSimplify = newEdits;
save(editsFile, 'labelEditsAfterSimplify');   % (today's writer)
assert(~isequal(fcn_INTERNAL_fileBytes(editsFile), bytesNewWriter));   % (another file: a MAT file holds the time it was saved)
[meshTodayWriter, infoTodayWriter] = todayReader(demoFolder);
assert(infoTodayWriter.NumEdits == infoNewWriter.NumEdits);
assert(isequaln(meshNewWriter, meshTodayWriter));
% (b) ... and the new reader reads today's writer's file identically, with
% the same fingerprint (the values are the same, the files are not)
[twinEdits, twinInfo] = fcn_CarMesh3D_recordLabelEdits(demoFolder);
assert(isequal(twinEdits, newEdits) && twinInfo.Readable && strcmp(twinInfo.Fingerprint, writeInfo.Fingerprint));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a write that changes nothing is skipped
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: the same edits again: nothing is written\n', figNum);
before = fcn_INTERNAL_snapshot(testRoot);
[sameEdits, sameInfo] = fcn_CarMesh3D_recordLabelEdits(demoFolder, Edits=newEdits, Who='TST');
after = fcn_INTERNAL_snapshot(testRoot);
assert(~sameInfo.FlagWritten && isempty(sameInfo.Refused) && isequal(sameEdits, newEdits));
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));   % (no file at all, the journal included)
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: edits that break the file's rule are refused, and nothing is written
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: refused edits\n', figNum);
% (W027: the last edit with no picking filter left; such an edit would be
% applied to every face)
emptyFilterEdits = newEdits;
filterFields = {'Points', 'FaceIndices', 'Region', 'Material', 'Group', 'CurrentPart'};
for ithField = 1:numel(filterFields)
    if isfield(emptyFilterEdits{end}, filterFields{ithField})
        emptyFilterEdits{end}.(filterFields{ithField}) = [];
    end
end
refusedList = {emptyFilterEdits, {}, 'not a cell array', [newEdits(:)', {'not a structure'}]};
refusedWords = {'no picking filter', 'empty list', 'cell array', 'not a structure'};
before = fcn_INTERNAL_snapshot(testRoot);
for ithRefused = 1:numel(refusedList)
    [keptEdits, refusedInfo] = fcn_CarMesh3D_recordLabelEdits(demoFolder, Edits=refusedList{ithRefused}, Who='TST');
    assert(~refusedInfo.FlagWritten && contains(refusedInfo.Refused, refusedWords{ithRefused}), ...
        'Refused case %d: "%s"', ithRefused, refusedInfo.Refused);
    assert(isequal(keptEdits, newEdits) && refusedInfo.NumEdits == numel(newEdits));   % (the file's edits, as they were)
end
after = fcn_INTERNAL_snapshot(testRoot);
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));
% (the reader counts an empty filter in a file written by today's writer,
% which does not refuse it; in a small folder of its own)
twinFolder = fullfile(testRoot, 'twin', vehicleID);
mkdir(twinFolder);
labelEditsAfterSimplify = emptyFilterEdits;
save(fullfile(twinFolder, sprintf('labelEdits_%s.mat', vehicleID)), 'labelEditsAfterSimplify');   % (today's writer)
[twinEdits, twinInfo] = fcn_CarMesh3D_recordLabelEdits(twinFolder);
assert(isequal(twinEdits, emptyFilterEdits) && twinInfo.NumEmptyFilter == 1 && twinInfo.NumEdits == numel(newEdits));

%% TEST case: a journal that cannot be written: the edits are saved, and the flag says the line is missing
figNum = 20007;
fprintf(1,'Figure %.0f: TEST case: a journal that cannot be written\n', figNum);
% (a folder that has, where its journal file would be, a FOLDER of that
% name: MATLAB cannot write the file, with no other program needed)
lockedFolder = fullfile(testRoot, 'locked', vehicleID);
mkdir(fullfile(lockedFolder, sprintf('meshHistory_%s.csv', vehicleID)));
lastwarn('');
warningState = warning('off', 'CarMesh3D:journalNotWritten');
cleanupWarning = onCleanup(@() warning(warningState));
[lockedEdits, lockedInfo] = fcn_CarMesh3D_recordLabelEdits(lockedFolder, Edits=originalEdits, Who='TST');
[~, warningID] = lastwarn;
% (no error; the warning comes only from the failed write of the journal)
assert(strcmp(warningID, 'CarMesh3D:journalNotWritten'));
assert(lockedInfo.FlagWritten && ~lockedInfo.FlagJournalWritten && isempty(lockedInfo.Refused));
assert(isequal(lockedEdits, originalEdits) && isfile(fullfile(lockedFolder, sprintf('labelEdits_%s.mat', vehicleID))));
% (the same edits again: skipped, as nothing changed, so the line is not
% added by trying again; the caller has the flag of the first call)
lastwarn('');
[~, againInfo] = fcn_CarMesh3D_recordLabelEdits(lockedFolder, Edits=originalEdits, Who='TST');
[~, warningID] = lastwarn;
assert(~againInfo.FlagWritten && ~againInfo.FlagJournalWritten && isempty(warningID));
clear cleanupWarning   % (the warning is put back on)
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: (d) a missing file, and a first write into a folder with no journal
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: a missing file\n', figNum);
emptyFolder = fullfile(testRoot, 'empty', vehicleID);
mkdir(emptyFolder);
[noEdits, noInfo] = fcn_CarMesh3D_recordLabelEdits(emptyFolder);
assert(iscell(noEdits) && isempty(noEdits));
assert(~noInfo.Exists && ~noInfo.Readable && noInfo.NumEdits == 0 && noInfo.NumEmptyFilter == 0 ...
    && isempty(noInfo.Fingerprint) && ~noInfo.FlagWritten && isempty(noInfo.Refused));
emptyListing = dir(emptyFolder);
assert(all([emptyListing.isdir]));   % (reading made no file)
% (the first write: the file and a new journal, both inside the folder
% given, though the real vehicle of this name has a journal of its own)
before = fcn_INTERNAL_snapshot(testRoot);
[firstEdits, firstInfo] = fcn_CarMesh3D_recordLabelEdits(emptyFolder, Edits=originalEdits, Who='TST');
after = fcn_INTERNAL_snapshot(testRoot);
assert(firstInfo.FlagWritten && isequal(firstEdits, originalEdits) && strcmp(firstInfo.Fingerprint, info.Fingerprint));
changed = fcn_INTERNAL_changedFiles(before, after);
assert(isequal(changed, sort({fullfile('empty', editsName), fullfile('empty', journalName)})), 'changed: %s', strjoin(changed, ', '));
firstJournal = fcn_CarMesh3D_recordJournal(emptyFolder);
assert(height(firstJournal) == 1 && contains(firstJournal.Details(1), "(none) -> " + string(info.Fingerprint)));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: (d) a file that cannot be read
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: a file that cannot be read\n', figNum);
junkFolder = fullfile(testRoot, 'junk', vehicleID);
mkdir(junkFolder);
junkBytes = uint8([0 1 2 255 254 77 13 10 5]);
fileID = fopen(fullfile(junkFolder, sprintf('labelEdits_%s.mat', vehicleID)), 'w');
fwrite(fileID, junkBytes);
fclose(fileID);
[junkEdits, junkInfo] = fcn_CarMesh3D_recordLabelEdits(junkFolder);
assert(iscell(junkEdits) && isempty(junkEdits));
assert(junkInfo.Exists && ~junkInfo.Readable && junkInfo.NumEdits == 0);
assert(strcmp(junkInfo.Fingerprint, fcn_CarMesh3D_fingerprint(junkBytes(:))));   % (its bytes: a change still shows)
% (it is not written over)
before = fcn_INTERNAL_snapshot(testRoot);
[~, junkWrite] = fcn_CarMesh3D_recordLabelEdits(junkFolder, Edits=originalEdits, Who='TST');
after = fcn_INTERNAL_snapshot(testRoot);
assert(~junkWrite.FlagWritten && contains(junkWrite.Refused, 'cannot be read'));
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));
% (a MAT file that loads but holds no edits: readable, with none)
otherFolder = fullfile(testRoot, 'other', vehicleID);
mkdir(otherFolder);
somethingElse = 1;
save(fullfile(otherFolder, sprintf('labelEdits_%s.mat', vehicleID)), 'somethingElse');
[otherEdits, otherInfo] = fcn_CarMesh3D_recordLabelEdits(otherFolder);
assert(isempty(otherEdits) && otherInfo.Exists && otherInfo.Readable && otherInfo.NumEdits == 0);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: FlagSetAside moves the file aside, never over an earlier one (RL65)
figNum = 20008;
fprintf(1,'Figure %.0f: TEST case: the file moved aside, twice\n', figNum);
asideFolderTest = fullfile(testRoot, 'aside', vehicleID);
mkdir(asideFolderTest);
asideEditsFile = fullfile(asideFolderTest, sprintf('labelEdits_%s.mat', vehicleID));
[~, ~] = fcn_CarMesh3D_recordLabelEdits(asideFolderTest, Edits=originalEdits, Who='TST');
firstBytes = fcn_INTERNAL_fileBytes(asideEditsFile);
journalStart = fcn_CarMesh3D_recordJournal(asideFolderTest);
[noEditsNow, firstAside] = fcn_CarMesh3D_recordLabelEdits(asideFolderTest, FlagSetAside=true, Who='TST');
assert(isempty(noEditsNow) && firstAside.FlagWritten && firstAside.FlagJournalWritten && isempty(firstAside.Refused));
assert(~firstAside.Exists && firstAside.NumEdits == 0 && isempty(firstAside.Fingerprint));
assert(~isfile(asideEditsFile) && isfile(firstAside.SetAsideFile) && isequal(fcn_INTERNAL_fileBytes(firstAside.SetAsideFile), firstBytes));
assert(contains(firstAside.SetAsideFile, [filesep 'removedAtCommit' filesep]));
% (a second one, with other edits: both are kept)
[~, ~] = fcn_CarMesh3D_recordLabelEdits(asideFolderTest, Edits=newEdits, Who='TST');
secondBytes = fcn_INTERNAL_fileBytes(asideEditsFile);
[~, secondAside] = fcn_CarMesh3D_recordLabelEdits(asideFolderTest, FlagSetAside=true, Who='TST');
assert(secondAside.FlagWritten && ~strcmpi(secondAside.SetAsideFile, firstAside.SetAsideFile));
assert(isequal(fcn_INTERNAL_fileBytes(firstAside.SetAsideFile), firstBytes) && isequal(fcn_INTERNAL_fileBytes(secondAside.SetAsideFile), secondBytes));
% (one journal line per set-aside and per save)
journalEnd = fcn_CarMesh3D_recordJournal(asideFolderTest);
assert(height(journalEnd) == height(journalStart) + 3 && nnz(journalEnd.Action == "label edits set aside") == 2);
assert(contains(journalEnd.Details(end), '-> (none)'));
% (the folder's listing does not show the files moved aside)
[~, listInfo] = fcn_CarMesh3D_recordFolderFingerprint(asideFolderTest);
assert(~any(contains(listInfo.Files, 'labeledits_')) && nnz(startsWith(listInfo.Skipped, 'removedatcommit/')) == 2);
% (no file: nothing is done; Edits with it: refused)
before = fcn_INTERNAL_snapshot(testRoot);
[~, noneAside] = fcn_CarMesh3D_recordLabelEdits(asideFolderTest, FlagSetAside=true, Who='TST');
assert(~noneAside.Exists && ~noneAside.FlagWritten && isempty(noneAside.Refused) && isempty(noneAside.SetAsideFile));
[~, bothAside] = fcn_CarMesh3D_recordLabelEdits(demoFolder, Edits=originalEdits, FlagSetAside=true, Who='TST');
assert(~bothAside.FlagWritten && contains(bothAside.Refused, 'cannot both be given'));
assert(isempty(fcn_INTERNAL_changedFiles(before, fcn_INTERNAL_snapshot(testRoot))));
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
[fastEdits, fastInfo] = fcn_CarMesh3D_recordLabelEdits(demoFolder, FigNum=[]);
assert(isequal(fastEdits, readBack) && isequal(fastInfo, readInfo));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
[fastEdits, fastInfo] = fcn_CarMesh3D_recordLabelEdits(demoFolder, FigNum=-1);
assert(isequal(fastEdits, readBack) && isequal(fastInfo, readInfo));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Fast mode still checks the folder - NO FIGURE, FAST MODE
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode, a folder that is missing or empty is an error, and nothing is made\n',figNum);
% (a folder name with no path would be looked for, and written to, under
% MATLAB's current folder: nothing may appear there)
hereBefore = dir(pwd);
badFolders = {'', filesep, '2031_NoSuch_Vehicle_Anywhere', fullfile(testRoot, 'noSuchFolder', vehicleID)};
badCalls = {@(folder) fcn_CarMesh3D_recordLabelEdits(folder, FigNum=-1), ...
    @(folder) fcn_CarMesh3D_recordLabelEdits(folder, Edits=originalEdits, Who='TST', FigNum=-1)};
for ithFolder = 1:numel(badFolders)
    for ithCall = 1:numel(badCalls)
        errorID = '';
        try
            badCalls{ithCall}(badFolders{ithFolder});
        catch folderError
            errorID = folderError.identifier;
        end
        assert(strcmp(errorID, 'CarMesh3D:noFolder'), 'Folder "%s", call %d: no error, or another: "%s"', badFolders{ithFolder}, ithCall, errorID);
    end
end
% (nothing new there that these functions could have made: a folder named
% as the vehicle or "checks", or one of the vehicle's files. Other new
% names are not counted: another person may be saving code in this
% folder while the test runs.)
hereAfter = dir(pwd);
newNames = setdiff({hereAfter.name}, {hereBefore.name});
madeHere = regexp(newNames, '^(checks$|2031_NoSuch|labelEdits_|faceFlips_|meshHistory_|review_|buildInputs_)', 'once');
assert(all(cellfun(@isempty, madeHere)), 'Made in the current folder: %s', strjoin(newNames, ', '));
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
    fcn_CarMesh3D_recordLabelEdits('Z:\noSuchFolder\2009_Honda_Fit_Sport');

    %% Who is not text
    fcn_CarMesh3D_recordLabelEdits(demoFolder, Who=7);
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

%% fcn_INTERNAL_fileBytes
function bytes = fcn_INTERNAL_fileBytes(fileName)
% A file's bytes
fileID = fopen(fileName, 'r');
bytes = fread(fileID, Inf, '*uint8');
fclose(fileID);
end % Ends fcn_INTERNAL_fileBytes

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
