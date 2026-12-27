% script_test_fcn_CarMesh3D_recordFaceFlips.m
% Tests fcn_CarMesh3D_recordFaceFlips
% The reader and writer of a vehicle's face flips (layer 1 of the process
% design). The key test is equivalence with today's code: the same file
% serves the face-direction window, the build and this function.
% Everything is done on a demo copy of the Fit in a new folder under
% tempdir, never on a real vehicle's folder; the folder is left there and
% its path is printed.
%
% What "today's code" is here: the window's own reader and writer are
% inside fcn_CarMesh3D_fixFaceDirections and cannot be called without
% opening it. So today's READER is fcn_CarMesh3D_applyFaceFlips given the
% file's name (the build's reader; no window), together with a direct
% load of the file; and today's WRITER is the window's one line,
% save(flipsFile, 'faceFlips'), written out here with the structure the
% window makes. The file the demo copy starts with was written by the
% window itself.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_recordFaceFlips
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
testRoot = [tempname '_CarMesh3D_recordFaceFlips'];
mkdir(testRoot);
fprintf(1, 'The test folders are under: %s\n', testRoot);
demoFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=testRoot, FigNum=-1);
demoFolder = demoFiles.Folder;
realFolder = demoFiles.SourceFolder;
% (the copy is inside the test folder, and is not the vehicle's own folder)
assert(startsWith(lower(demoFolder), lower(char(java.io.File(testRoot).getCanonicalPath()))) && ~strcmpi(demoFolder, realFolder));
flipsFile = fullfile(demoFolder, sprintf('faceFlips_%s.mat', vehicleID));
flipsName = fullfile(vehicleID, sprintf('faceFlips_%s.mat', vehicleID));        % (names inside testRoot)
journalName = fullfile(vehicleID, sprintf('meshHistory_%s.csv', vehicleID));
assert(isfile(flipsFile), 'The Fit has no face flips file: this test needs one.');
fprintf(1, 'Reading every file of the real vehicle''s folder, to show at the end that none changed (a few seconds)...\n');
realBefore = fcn_INTERNAL_snapshot(realFolder);
% (the mesh today's reader turns faces of: the Fit's built mesh)
loaded = load(demoFiles.MeshFile, 'vehicleMesh');
fitMesh = loaded.vehicleMesh;

%% DEMO case: read a vehicle's face flips
figNum = 10001;
titleString = sprintf('DEMO case: read a vehicle''s face flips');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% folder: the vehicle's folder (here a demo copy of the Fit)
[flips, info] = fcn_CarMesh3D_recordFaceFlips(demoFolder);

% Check variable types and sizes
assert(isstruct(flips) && isscalar(flips));
assert(all(isfield(flips, {'Points', 'Normals', 'NumFaces', 'Who', 'SavedOn'})));
assert(size(flips.Points, 2) == 3 && isequal(size(flips.Points), size(flips.Normals)));
assert(isstruct(info) && isscalar(info));
assert(isequal(fieldnames(info)', {'Exists', 'Readable', 'NumSaved', 'Fingerprint', 'FlagWritten', 'Refused', 'FlagJournalWritten'}));
assert(ischar(info.Fingerprint) && numel(info.Fingerprint) == 64);

% Check variable values
assert(info.Exists && info.Readable && ~info.FlagWritten && ~info.FlagJournalWritten && isempty(info.Refused));
assert(info.NumSaved == size(flips.Points, 1));
fprintf(1, '  the Fit: %d face flips, saved by "%s" on %s\n', info.NumSaved, flips.Who, flips.SavedOn);

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: (a) the new reader returns what today's reader returns
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: the new reader against today''s reader\n', figNum);
originalFlips = flips;
% (the file's content read directly)
loaded = load(flipsFile, 'faceFlips');
assert(isequal(flips, loaded.faceFlips));
% (today's reader, given the file: the same count, and the same faces
% turned as with the flips the new reader returned)
[meshToday, infoToday] = fcn_CarMesh3D_applyFaceFlips(fitMesh, flipsFile, FigNum=-1);
[meshFromNew, infoFromNew] = fcn_CarMesh3D_applyFaceFlips(fitMesh, flips, FigNum=-1);
assert(infoToday.NumSaved == info.NumSaved);
assert(isequal(infoToday, infoFromNew) && isequaln(meshToday, meshFromNew));
% (the fingerprint is the one fcn_CarMesh3D_recordFingerprints gives)
fingerprints = fcn_CarMesh3D_recordFingerprints(demoFolder, FlagFresh=true);
assert(strcmp(info.Fingerprint, fingerprints.Flips));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: (b, c) the new writer; today's reader reads its file; only the file and the journal change
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: the new writer against today''s reader\n', figNum);
% (changed flips: two faces of the mesh added, by their centers, each to
% point against its normal now, so today's reader has faces to turn)
centers = (fitMesh.Vertices(fitMesh.Faces(:,1),:) + fitMesh.Vertices(fitMesh.Faces(:,2),:) + fitMesh.Vertices(fitMesh.Faces(:,3),:))/3;
normals = cross(fitMesh.Vertices(fitMesh.Faces(:,2),:) - fitMesh.Vertices(fitMesh.Faces(:,1),:), ...
    fitMesh.Vertices(fitMesh.Faces(:,3),:) - fitMesh.Vertices(fitMesh.Faces(:,1),:), 2);
addedFaces = [1; size(fitMesh.Faces, 1)];
newFlips = struct('Points', [originalFlips.Points; centers(addedFaces,:)], ...
    'Normals', [originalFlips.Normals; -normals(addedFaces,:)], 'NumFaces', size(fitMesh.Faces, 1));

journalBefore = fcn_CarMesh3D_recordJournal(demoFolder);
before = fcn_INTERNAL_snapshot(testRoot);
[writtenFlips, writeInfo] = fcn_CarMesh3D_recordFaceFlips(demoFolder, Flips=newFlips, Who='TST');
after = fcn_INTERNAL_snapshot(testRoot);
% (FlagWritten: the file was saved AND, read back, holds the flips given)
assert(writeInfo.FlagWritten && writeInfo.FlagJournalWritten && isempty(writeInfo.Refused), 'not written: %s', writeInfo.Refused);
% (c) write then read returns the same data
assert(isequal(writtenFlips.Points, newFlips.Points) && isequal(writtenFlips.Normals, newFlips.Normals) ...
    && isequal(writtenFlips.NumFaces, newFlips.NumFaces) && strcmp(writtenFlips.Who, 'TST'));
assert(~isempty(regexp(writtenFlips.SavedOn, '^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$', 'once')));
[readBack, readInfo] = fcn_CarMesh3D_recordFaceFlips(demoFolder);
assert(isequal(readBack, writtenFlips));
assert(readInfo.NumSaved == size(newFlips.Points, 1) && strcmp(readInfo.Fingerprint, writeInfo.Fingerprint));
assert(~strcmp(writeInfo.Fingerprint, info.Fingerprint));
% (only the flips file and the journal changed, in the whole test folder)
changed = fcn_INTERNAL_changedFiles(before, after);
assert(isequal(changed, sort({flipsName, journalName})), 'changed: %s', strjoin(changed, ', '));
% (the file is in today's format: the one variable, a structure with the
% window's five fields in the window's order)
fileVariables = whos('-file', flipsFile);
assert(isscalar(fileVariables) && strcmp(fileVariables.name, 'faceFlips') && strcmp(fileVariables.class, 'struct'));
loaded = load(flipsFile, 'faceFlips');
assert(isequal(fieldnames(loaded.faceFlips)', {'Points', 'Normals', 'NumFaces', 'Who', 'SavedOn'}));
% (one journal line: who, the action, the file, the fingerprint before and after)
journalAfter = fcn_CarMesh3D_recordJournal(demoFolder);
assert(height(journalAfter) == height(journalBefore) + 1);
assert(isequal(journalAfter(1:end-1, :), journalBefore));
assert(journalAfter.Who(end) == "TST" && journalAfter.Action(end) == "face flips saved");
assert(journalAfter.Details(end) == string(sprintf('faceFlips_%s.mat: %s -> %s', vehicleID, info.Fingerprint, writeInfo.Fingerprint)));
% (b) today's reader reads the new writer's file ...
[meshNewWriter, infoNewWriter] = fcn_CarMesh3D_applyFaceFlips(fitMesh, flipsFile, FigNum=-1);
assert(infoNewWriter.NumSaved == size(newFlips.Points, 1));
assert(infoNewWriter.NumMatched >= 2 && infoNewWriter.NumTurned >= 1);   % (the added flips found their faces)
% ... exactly as it reads the same flips written by today's writer (the
% window's line, with the structure the window makes, in a second folder)
twinFolder = fullfile(testRoot, 'twin', vehicleID);
mkdir(twinFolder);
twinFile = fullfile(twinFolder, sprintf('faceFlips_%s.mat', vehicleID));
faceFlips = struct('Points', newFlips.Points, 'Normals', newFlips.Normals, 'NumFaces', newFlips.NumFaces, 'Who', 'SBB', ...
    'SavedOn', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
save(twinFile, 'faceFlips');   % (today's writer)
[meshTodayWriter, infoTodayWriter] = fcn_CarMesh3D_applyFaceFlips(fitMesh, twinFile, FigNum=-1);
assert(isequal(infoNewWriter, infoTodayWriter) && isequaln(meshNewWriter, meshTodayWriter));
% (b) ... and the new reader reads today's writer's file identically, with
% the same fingerprint (who saved and when do not count)
[twinFlips, twinInfo] = fcn_CarMesh3D_recordFaceFlips(twinFolder);
assert(isequal(twinFlips, faceFlips) && twinInfo.Readable && twinInfo.NumSaved == size(newFlips.Points, 1));
assert(strcmp(twinInfo.Fingerprint, writeInfo.Fingerprint));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a write that changes nothing is skipped (who and when do not count)
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: the same flips again: nothing is written\n', figNum);
before = fcn_INTERNAL_snapshot(testRoot);
[sameFlips, sameInfo] = fcn_CarMesh3D_recordFaceFlips(demoFolder, Flips=newFlips, Who='somebody else');
after = fcn_INTERNAL_snapshot(testRoot);
assert(~sameInfo.FlagWritten && isempty(sameInfo.Refused) && isequal(sameFlips, readBack));
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));   % (no file at all, the journal included)
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: flips that break the file's rule are refused, and nothing is written
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: refused flips\n', figNum);
noNumFaces = rmfield(newFlips, 'NumFaces');
twoColumns = newFlips;
twoColumns.Points = twoColumns.Points(:, 1:2);
oneNormalShort = newFlips;
oneNormalShort.Normals = oneNormalShort.Normals(1:end-1, :);
extraField = newFlips;
extraField.Color = [1 0 0];
badNumFaces = newFlips;
badNumFaces.NumFaces = 'many';
notANumber = newFlips;
notANumber.Normals(1, 2) = NaN;
refusedList = {'not a structure', noNumFaces, twoColumns, oneNormalShort, extraField, badNumFaces, notANumber};
refusedWords = {'one structure', 'one structure', 'N-by-3', 'N-by-3', 'Color', 'NumFaces', 'finite'};
before = fcn_INTERNAL_snapshot(testRoot);
for ithRefused = 1:numel(refusedList)
    [keptFlips, refusedInfo] = fcn_CarMesh3D_recordFaceFlips(demoFolder, Flips=refusedList{ithRefused}, Who='TST');
    assert(~refusedInfo.FlagWritten && contains(refusedInfo.Refused, refusedWords{ithRefused}), ...
        'Refused case %d: "%s"', ithRefused, refusedInfo.Refused);
    assert(isequal(keptFlips, readBack));   % (the file's flips, as they were)
end
after = fcn_INTERNAL_snapshot(testRoot);
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a journal that cannot be written: the flips are saved, and the flag says the line is missing
figNum = 20007;
fprintf(1,'Figure %.0f: TEST case: a journal that cannot be written\n', figNum);
% (a folder that has, where its journal file would be, a FOLDER of that
% name: MATLAB cannot write the file, with no other program needed)
lockedFolder = fullfile(testRoot, 'locked', vehicleID);
mkdir(fullfile(lockedFolder, sprintf('meshHistory_%s.csv', vehicleID)));
lastwarn('');
warningState = warning('off', 'CarMesh3D:journalNotWritten');
cleanupWarning = onCleanup(@() warning(warningState));
[lockedFlips, lockedInfo] = fcn_CarMesh3D_recordFaceFlips(lockedFolder, Flips=newFlips, Who='TST');
[~, warningID] = lastwarn;
% (no error; the warning comes only from the failed write of the journal)
assert(strcmp(warningID, 'CarMesh3D:journalNotWritten'));
assert(lockedInfo.FlagWritten && ~lockedInfo.FlagJournalWritten && isempty(lockedInfo.Refused));
assert(isequal(lockedFlips.Points, newFlips.Points) && isfile(fullfile(lockedFolder, sprintf('faceFlips_%s.mat', vehicleID))));
% (the same flips again: skipped, as nothing changed, so the line is not
% added by trying again; the caller has the flag of the first call)
lastwarn('');
[~, againInfo] = fcn_CarMesh3D_recordFaceFlips(lockedFolder, Flips=newFlips, Who='TST');
[~, warningID] = lastwarn;
assert(~againInfo.FlagWritten && ~againInfo.FlagJournalWritten && isempty(warningID));
clear cleanupWarning   % (the warning is put back on)
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

% NOT TESTED: a read-back that differs from the flips given (the save
% "worked" and the file holds something else). The function checks for it
% (FlagWritten false, Refused "the save failed", journal line "face flips
% save failed"), but no way was found to make MATLAB's save write other
% values than it was given without another program changing the file
% between the save and the read. The read-back's passing side is tested
% above: every FlagWritten true in this script went through it.

%% TEST case: (d) a missing file, and a first write into a folder with no journal
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: a missing file\n', figNum);
emptyFolder = fullfile(testRoot, 'empty', vehicleID);
mkdir(emptyFolder);
[noFlips, noInfo] = fcn_CarMesh3D_recordFaceFlips(emptyFolder);
assert(isstruct(noFlips) && isequal(size(noFlips.Points), [0 3]) && isequal(size(noFlips.Normals), [0 3]) ...
    && isempty(noFlips.NumFaces) && isempty(noFlips.Who) && isempty(noFlips.SavedOn));
assert(~noInfo.Exists && ~noInfo.Readable && noInfo.NumSaved == 0 && isempty(noInfo.Fingerprint) ...
    && ~noInfo.FlagWritten && isempty(noInfo.Refused));
emptyListing = dir(emptyFolder);
assert(all([emptyListing.isdir]));   % (reading made no file)
% (today's reader, for a file that does not exist: no flips either)
[~, infoToday] = fcn_CarMesh3D_applyFaceFlips(fitMesh, fullfile(emptyFolder, sprintf('faceFlips_%s.mat', vehicleID)), FigNum=-1);
assert(infoToday.NumSaved == noInfo.NumSaved);
% (the first write, of a list of no flips, as the window may save: the
% file and a new journal, both inside the folder given. Who is taken from
% the flips when the option is not given)
zeroFlips = struct('Points', zeros(0,3), 'Normals', zeros(0,3), 'NumFaces', 12, 'Who', 'ABC', 'SavedOn', '');
before = fcn_INTERNAL_snapshot(testRoot);
[firstFlips, firstInfo] = fcn_CarMesh3D_recordFaceFlips(emptyFolder, Flips=zeroFlips);
after = fcn_INTERNAL_snapshot(testRoot);
assert(firstInfo.FlagWritten && firstInfo.NumSaved == 0 && firstInfo.Exists && firstInfo.Readable);
assert(strcmp(firstFlips.Who, 'ABC') && isequal(firstFlips.NumFaces, 12) && ~isempty(firstFlips.SavedOn));
changed = fcn_INTERNAL_changedFiles(before, after);
assert(isequal(changed, sort({fullfile('empty', flipsName), fullfile('empty', journalName)})), 'changed: %s', strjoin(changed, ', '));
firstJournal = fcn_CarMesh3D_recordJournal(emptyFolder);
assert(height(firstJournal) == 1 && firstJournal.Who(1) == "ABC" && contains(firstJournal.Details(1), "(none) -> " + string(firstInfo.Fingerprint)));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: (d) a file that cannot be read
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: a file that cannot be read\n', figNum);
junkFolder = fullfile(testRoot, 'junk', vehicleID);
mkdir(junkFolder);
junkBytes = uint8([0 1 2 255 254 77 13 10 5]);
fileID = fopen(fullfile(junkFolder, sprintf('faceFlips_%s.mat', vehicleID)), 'w');
fwrite(fileID, junkBytes);
fclose(fileID);
[junkFlips, junkInfo] = fcn_CarMesh3D_recordFaceFlips(junkFolder);
assert(isequal(junkFlips, noFlips));
assert(junkInfo.Exists && ~junkInfo.Readable && junkInfo.NumSaved == 0);
assert(strcmp(junkInfo.Fingerprint, fcn_CarMesh3D_fingerprint(junkBytes(:))));   % (its bytes: a change still shows)
% (it is not written over)
before = fcn_INTERNAL_snapshot(testRoot);
[~, junkWrite] = fcn_CarMesh3D_recordFaceFlips(junkFolder, Flips=newFlips, Who='TST');
after = fcn_INTERNAL_snapshot(testRoot);
assert(~junkWrite.FlagWritten && contains(junkWrite.Refused, 'cannot be read'));
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));
% (a MAT file that loads but holds no flips structure: not readable as flips)
otherFolder = fullfile(testRoot, 'other', vehicleID);
mkdir(otherFolder);
faceFlips = 'not a structure';
save(fullfile(otherFolder, sprintf('faceFlips_%s.mat', vehicleID)), 'faceFlips');
[otherFlips, otherInfo] = fcn_CarMesh3D_recordFaceFlips(otherFolder);
assert(isequal(otherFlips, noFlips) && otherInfo.Exists && ~otherInfo.Readable && otherInfo.NumSaved == 0);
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
[fastFlips, fastInfo] = fcn_CarMesh3D_recordFaceFlips(demoFolder, FigNum=[]);
assert(isequal(fastFlips, readBack) && isequal(fastInfo, readInfo));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
[fastFlips, fastInfo] = fcn_CarMesh3D_recordFaceFlips(demoFolder, FigNum=-1);
assert(isequal(fastFlips, readBack) && isequal(fastInfo, readInfo));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Fast mode still checks the folder - NO FIGURE, FAST MODE
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode, a folder that is missing or empty is an error, and nothing is made\n',figNum);
% (a folder name with no path would be looked for, and written to, under
% MATLAB's current folder: nothing may appear there)
hereBefore = dir(pwd);
badFolders = {'', filesep, '2031_NoSuch_Vehicle_Anywhere', fullfile(testRoot, 'noSuchFolder', vehicleID)};
badCalls = {@(folder) fcn_CarMesh3D_recordFaceFlips(folder, FigNum=-1), ...
    @(folder) fcn_CarMesh3D_recordFaceFlips(folder, Flips=newFlips, Who='TST', FigNum=-1)};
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
    fcn_CarMesh3D_recordFaceFlips('Z:\noSuchFolder\2009_Honda_Fit_Sport');

    %% Who is not text
    fcn_CarMesh3D_recordFaceFlips(demoFolder, Who=7);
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
