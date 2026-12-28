% script_test_fcn_CarMesh3D_recordFolderFingerprint.m
% Tests fcn_CarMesh3D_recordFolderFingerprint
% One fingerprint of every file of a vehicle's folder that a commit
% carries, by what the files hold (layer 1 of the process design, ruling
% RL34).
% Everything that is changed is in TWO demo copies of the Fit in a new
% folder under tempdir (first\<ID> and second\<ID>). The real vehicle's
% folder is only copied from. A file is "removed" by moving it (movefile)
% to a folder beside the copies, inside the test folder, and put back by
% copying it from the other copy: nothing is deleted. The test folder is
% left there and its path is printed. One DEMO case only LISTS the
% vehicle folders under Data (read only), to print the largest file a
% commit carries.
%
% No code of today works out such a fingerprint, so there is nothing of
% the main window's to compare with: the cases test the rule written in
% the function's header, and that the function agrees with
% fcn_CarMesh3D_recordFolderCompare (same fingerprint exactly when that
% function says "the same").

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_recordFolderFingerprint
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
testRoot = [tempname '_CarMesh3D_recordFolderFingerprint'];
mkdir(testRoot);
fprintf(1, 'The test folders are under: %s\n', testRoot);
fprintf(1, 'Making two demo copies of the Fit (a few seconds)...\n');
firstFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=fullfile(testRoot, 'first'), FigNum=-1);
secondFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=fullfile(testRoot, 'second'), FigNum=-1);
firstFolder = firstFiles.Folder;
secondFolder = secondFiles.Folder;
realFolder = firstFiles.SourceFolder;
canonicalRoot = lower(char(java.io.File(testRoot).getCanonicalPath()));
assert(startsWith(lower(firstFolder), canonicalRoot) && startsWith(lower(secondFolder), canonicalRoot));
assert(~strcmpi(firstFolder, realFolder) && ~strcmpi(secondFolder, realFolder) && ~strcmpi(firstFolder, secondFolder));
setAsideFolder = fullfile(testRoot, 'setAside');
mkdir(setAsideFolder);

% The files this test changes, by their names inside a vehicle's folder
labelsName = sprintf('labelEdits_%s.mat', vehicleID);
flipsName = sprintf('faceFlips_%s.mat', vehicleID);
scriptName = sprintf('script_CarMesh3D_vehicle_%s.m', vehicleID);
outlineName = sprintf('vehicleOutline_%s.mat', vehicleID);
lampsName = sprintf('lampFunctions_%s.csv', vehicleID);
journalName = sprintf('meshHistory_%s.csv', vehicleID);
startName = sprintf('workingCopyStart_%s.mat', vehicleID);
reviewName = fullfile('checks', sprintf('review_%s.mat', vehicleID));
for name = {labelsName, flipsName, scriptName, outlineName, lampsName, journalName, reviewName, fullfile('cache', 'stage1_mesh.mat')}
    assert(isfile(fullfile(firstFolder, name{1})) && isfile(fullfile(secondFolder, name{1})), 'The Fit''s copy has no %s', name{1});
end

%% DEMO case: one fingerprint of everything a commit carries
figNum = 10001;
titleString = sprintf('DEMO case: one fingerprint of everything a commit carries');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% For automatic testing only: every file of the test folder, before
before = fcn_INTERNAL_snapshot(testRoot);

% folder: the vehicle's folder (here a demo copy of the Fit)
[folderFingerprint, info] = fcn_CarMesh3D_recordFolderFingerprint(firstFolder);

% For automatic testing only: every file of the test folder, after
after = fcn_INTERNAL_snapshot(testRoot);

% Check variable types and sizes
infoNames = {'Files', 'FileFingerprints', 'FilesOnDisk', 'NumBytes', 'FlagWatched', 'WatchedField', 'Watched', 'Unreadable', ...
    'Skipped', 'SkippedOnDisk', 'SkipRules', 'FlagComplete', 'FlagListOnly', 'Folder', 'ID'};
assert(isstruct(folderFingerprint) && isscalar(folderFingerprint) && isequal(fieldnames(folderFingerprint)', {'Fingerprint', 'NumFiles'}));
assert(isstruct(info) && isscalar(info) && isequal(fieldnames(info)', infoNames));
assert(ischar(folderFingerprint.Fingerprint) && isequal(size(folderFingerprint.Fingerprint), [1 64]) && isempty(regexp(folderFingerprint.Fingerprint, '[^0-9a-f]', 'once')));
numFiles = folderFingerprint.NumFiles;
for name = {'Files', 'FileFingerprints', 'FilesOnDisk', 'WatchedField'}
    assert(iscellstr(info.(name{1})) && isequal(size(info.(name{1})), [1 numFiles]), '%s is not a 1 x N list', name{1}); %#ok<ISCLSTR>
end
assert(isequal(size(info.NumBytes), [1 numFiles]) && islogical(info.FlagWatched) && isequal(size(info.FlagWatched), [1 numFiles]));
assert(iscell(info.Unreadable) && isequal(size(info.Unreadable), [1 0]) && iscellstr(info.Skipped) && size(info.Skipped, 1) == 1); %#ok<ISCLSTR>
assert(islogical(info.FlagComplete) && info.FlagComplete && ~info.FlagListOnly);

% Check variable values
assert(numFiles > 6 && strcmp(info.ID, vehicleID) && strcmpi(info.Folder, firstFolder));
% (the names: sorted, small letters, forward slashes, the same files as
% the folder spells them)
assert(issorted(info.Files) && isequal(info.Files, lower(info.Files)) && ~any(contains(info.Files, '\')));
assert(isequal(info.Files, lower(strrep(info.FilesOnDisk, '\', '/'))));
assert(all(isfile(fullfile(firstFolder, info.FilesOnDisk))));
assert(any(strcmp(info.Files, lower(strrep(reviewName, '\', '/')))));   % (a file in a subfolder)
% (every file of the folder is carried or left out)
allNames = fcn_INTERNAL_listRelative(firstFolder);
assert(isequal(sort([info.FilesOnDisk, info.SkippedOnDisk]), sort(allNames)));
assert(ismember(journalName, info.SkippedOnDisk) && ismember(fullfile('cache', 'stage1_mesh.mat'), info.SkippedOnDisk));
assert(isequal(info.Skipped, lower(strrep(info.SkippedOnDisk, '\', '/'))) && issorted(info.Skipped));
assert(isequal(info.SkipRules, {'inFolder', 'cache'; 'nameStarts', 'meshHistory_'; 'named', 'buildLog.txt'; 'atTop', startName; 'inFolder', 'removedAtCommit'}));
% (the six watched files are taken by their value fingerprint, the rest
% by the fingerprint of their bytes)
watchedFingerprints = fcn_CarMesh3D_recordFingerprints(firstFolder);
assert(nnz(info.FlagWatched) == nnz(~structfun(@isempty, watchedFingerprints)) && nnz(info.FlagWatched) >= 5);
for ithFile = 1:numFiles
    if info.FlagWatched(ithFile)
        assert(strcmp(info.FileFingerprints{ithFile}, watchedFingerprints.(info.WatchedField{ithFile})));
    else
        assert(isempty(info.WatchedField{ithFile}));
        assert(strcmp(info.FileFingerprints{ithFile}, fcn_CarMesh3D_fingerprint(fcn_INTERNAL_readBytes(fullfile(firstFolder, info.FilesOnDisk{ithFile})))));
    end
end
assert(strcmp(info.WatchedField{strcmp(info.Files, lower(labelsName))}, 'Labels') && strcmp(info.WatchedField{strcmp(info.Files, lower(scriptName))}, 'Script'));
assert(info.Watched.FlagRead && isequal(info.Watched.Fingerprints, watchedFingerprints) && isempty(info.Watched.Reason));
% (the folder's fingerprint is the fingerprint of the sorted pairs, as the
% header says)
assert(strcmp(folderFingerprint.Fingerprint, fcn_CarMesh3D_fingerprint('folder', numFiles, [info.Files(:), info.FileFingerprints(:)])));
% (the function wrote, changed and removed no file)
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));
fprintf(1, '  The Fit''s demo copy: %d files carried (%d watched), %d left out; fingerprint %s\n', numFiles, nnz(info.FlagWatched), numel(info.Skipped), folderFingerprint.Fingerprint);

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% DEMO case: how long it takes, on the Fit's demo copy (printed)
figNum = 10002;
titleString = sprintf('DEMO case: how long it takes, on the Fit''s demo copy');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

numRepeats = 5;
secondsEach = zeros(1, numRepeats);
for ithRepeat = 1:numRepeats
    startTime = tic;
    % folder: the vehicle's folder
    timedFingerprint = fcn_CarMesh3D_recordFolderFingerprint(firstFolder);
    secondsEach(ithRepeat) = toc(startTime);
    % (the same folder gives the same fingerprint every time)
    assert(isequal(timedFingerprint, folderFingerprint));
end
startTime = tic;
% FlagListOnly: true lists the folder and reads only the six watched files
[~, listInfo] = fcn_CarMesh3D_recordFolderFingerprint(firstFolder, FlagListOnly=true);
secondsList = toc(startTime);
fprintf(1, '  TIME on the Fit''s demo copy (%d files, %.1f MB carried): %.3f s the first call, %.3f s the median of %d; listing only: %.3f s\n', ...
    numFiles, sum(info.NumBytes) / 1e6, secondsEach(1), median(secondsEach), numRepeats, secondsList);

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% DEMO case: the largest file a commit carries, in every vehicle folder under Data (listed only; printed)
figNum = 10003;
titleString = sprintf('DEMO case: the largest file a commit carries, under Data');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% For automatic testing only: the repo's vehicle folders, which are only
% listed (FlagListOnly reads only each folder's six watched files)
repoRoot = fileparts(fileparts(which('fcn_CarMesh3D_recordFolderFingerprint')));
scriptListing = dir(fullfile(repoRoot, 'Data', '**', 'script_CarMesh3D_vehicle_*.m'));
largestBytes = 0;
largestName = '';
largestByBytes = 0;
largestByBytesName = '';
numFolders = 0;
for ithScript = 1:numel(scriptListing)
    [~, folderID] = fileparts(scriptListing(ithScript).folder);
    if ~strcmp(scriptListing(ithScript).name, sprintf('script_CarMesh3D_vehicle_%s.m', folderID))
        continue;   % (the template)
    end
    numFolders = numFolders + 1;
    % FlagListOnly: true, so that no file but the six watched is read
    [~, oneInfo] = fcn_CarMesh3D_recordFolderFingerprint(scriptListing(ithScript).folder, FlagListOnly=true, FigNum=-1);
    if isempty(oneInfo.NumBytes)
        continue;
    end
    [oneLargest, place] = max(oneInfo.NumBytes);
    if oneLargest > largestBytes
        largestBytes = oneLargest;
        largestName = sprintf('%s/%s', folderID, oneInfo.Files{place});
    end
    byBytes = oneInfo.NumBytes;
    byBytes(oneInfo.FlagWatched) = 0;
    [oneLargest, place] = max(byBytes);
    if oneLargest > largestByBytes
        largestByBytes = oneLargest;
        largestByBytesName = sprintf('%s/%s', folderID, oneInfo.Files{place});
    end
end
fprintf(1, '  %d vehicle folders under Data. LARGEST CARRIED FILE: %.2f MB (%s). LARGEST READ WHOLE (not one of the six watched): %.2f MB (%s)\n', ...
    numFolders, largestBytes / 1e6, largestName, largestByBytes / 1e6, largestByBytesName);
assert(numFolders > 0);

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: two identical copies give the same fingerprint; the same folder twice gives the same
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: two identical copies\n', figNum);
[secondFingerprint, secondInfo] = fcn_CarMesh3D_recordFolderFingerprint(secondFolder);
assert(isequal(secondFingerprint, folderFingerprint));
assert(isequal(secondInfo.Files, info.Files) && isequal(secondInfo.FileFingerprints, info.FileFingerprints) && secondInfo.FlagComplete);
[againFingerprint, againInfo] = fcn_CarMesh3D_recordFolderFingerprint(firstFolder);
assert(isequal(againFingerprint, folderFingerprint) && isequal(againInfo, info));
% (a folder given with a slash at its end is the same folder)
assert(isequal(fcn_CarMesh3D_recordFolderFingerprint([firstFolder filesep]), folderFingerprint));
fcn_INTERNAL_assertAgreesWithCompare(firstFolder, secondFolder);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a watched file saved again with the same values does not change it
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: a watched file saved again with the same values\n', figNum);
bytesBefore = fcn_INTERNAL_readBytes(fullfile(firstFolder, labelsName));
fcn_INTERNAL_saveAgain(fullfile(firstFolder, labelsName));
assert(~isequal(fcn_INTERNAL_readBytes(fullfile(firstFolder, labelsName)), bytesBefore), 'The file saved again has the same bytes: the case shows nothing');
assert(isequal(fcn_CarMesh3D_recordFolderFingerprint(firstFolder), folderFingerprint));
% (the flips saved again by another person, and the script with the other
% kind of line endings: the same too)
loaded = load(fullfile(firstFolder, flipsName));
loaded.faceFlips.Who = 'someoneElse';
loaded.faceFlips.SavedOn = '2031-01-01 00:00:00';
fcn_INTERNAL_saveStructure(fullfile(firstFolder, flipsName), loaded);
scriptText = fileread(fullfile(firstFolder, scriptName));
if contains(scriptText, sprintf('\r\n'))
    otherEndings = strrep(scriptText, sprintf('\r\n'), newline);
else
    otherEndings = strrep(scriptText, newline, sprintf('\r\n'));
end
fcn_INTERNAL_writeBytes(fullfile(firstFolder, scriptName), unicode2native(otherEndings, 'UTF-8'));
assert(isequal(fcn_CarMesh3D_recordFolderFingerprint(firstFolder), folderFingerprint));
fcn_INTERNAL_assertAgreesWithCompare(firstFolder, secondFolder);
% (a watched file with a changed VALUE changes it)
loaded = load(fullfile(firstFolder, labelsName));
loaded.oneMoreValue = 7;
fcn_INTERNAL_saveStructure(fullfile(firstFolder, labelsName), loaded);
changedValue = fcn_CarMesh3D_recordFolderFingerprint(firstFolder);
assert(~strcmp(changedValue.Fingerprint, folderFingerprint.Fingerprint) && changedValue.NumFiles == numFiles);
fcn_INTERNAL_assertAgreesWithCompare(firstFolder, secondFolder);
% (THE LIMIT: a .mat file that is not watched, saved again with the same
% values, DOES change it: it is taken by its bytes)
fcn_INTERNAL_putBack(secondFolder, firstFolder, {labelsName, flipsName, scriptName});
assert(isequal(fcn_CarMesh3D_recordFolderFingerprint(firstFolder), folderFingerprint));
fcn_INTERNAL_saveAgain(fullfile(firstFolder, outlineName));
resavedOther = fcn_CarMesh3D_recordFolderFingerprint(firstFolder);
assert(~strcmp(resavedOther.Fingerprint, folderFingerprint.Fingerprint));
fprintf(1, '  A .mat file that is NOT watched (%s) saved again with the same values changes the folder''s fingerprint (it is taken by its bytes).\n', outlineName);
fcn_INTERNAL_putBack(secondFolder, firstFolder, {outlineName});
assert(isequal(fcn_CarMesh3D_recordFolderFingerprint(firstFolder), folderFingerprint));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a changed lamp-functions file (not one of the six) changes it
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: a changed file that is not watched\n', figNum);
lampBytes = fcn_INTERNAL_readBytes(fullfile(firstFolder, lampsName));
otherLampBytes = lampBytes;
otherLampBytes(end) = otherLampBytes(end) + 1;   % (one byte, the same length)
fcn_INTERNAL_writeBytes(fullfile(firstFolder, lampsName), otherLampBytes);
[changedLamps, changedLampsInfo] = fcn_CarMesh3D_recordFolderFingerprint(firstFolder);
assert(~strcmp(changedLamps.Fingerprint, folderFingerprint.Fingerprint) && changedLamps.NumFiles == numFiles && changedLampsInfo.FlagComplete);
% (only that file's own fingerprint differs)
flagDiffers = ~strcmp(changedLampsInfo.FileFingerprints, info.FileFingerprints);
assert(isequal(changedLampsInfo.Files(flagDiffers), {lower(lampsName)}));
fcn_INTERNAL_assertAgreesWithCompare(firstFolder, secondFolder);
% (a file in a subfolder, one byte longer)
fcn_INTERNAL_putBack(secondFolder, firstFolder, {lampsName});
fcn_INTERNAL_writeBytes(fullfile(firstFolder, reviewName), [fcn_INTERNAL_readBytes(fullfile(firstFolder, reviewName)); uint8(0)]);
changedReview = fcn_CarMesh3D_recordFolderFingerprint(firstFolder);
assert(~strcmp(changedReview.Fingerprint, folderFingerprint.Fingerprint) && ~strcmp(changedReview.Fingerprint, changedLamps.Fingerprint));
fcn_INTERNAL_putBack(secondFolder, firstFolder, {reviewName});
assert(isequal(fcn_CarMesh3D_recordFolderFingerprint(firstFolder), folderFingerprint));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: an added file and a removed file change it
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: an added and a removed file\n', figNum);
% (added, in a new subfolder)
mkdir(fullfile(firstFolder, 'newFolder'));
fcn_INTERNAL_writeBytes(fullfile(firstFolder, 'newFolder', 'AddedNote.txt'), uint8('added by the test'));
[added, addedInfo] = fcn_CarMesh3D_recordFolderFingerprint(firstFolder);
assert(~strcmp(added.Fingerprint, folderFingerprint.Fingerprint) && added.NumFiles == numFiles + 1);
assert(ismember('newfolder/addednote.txt', addedInfo.Files) && ismember(fullfile('newFolder', 'AddedNote.txt'), addedInfo.FilesOnDisk));
fcn_INTERNAL_assertAgreesWithCompare(firstFolder, secondFolder);
% (an EMPTY file added is a file too: it has no bytes, and it counts)
movefile(fullfile(firstFolder, 'newFolder'), fullfile(setAsideFolder, 'newFolder'));
fcn_INTERNAL_writeBytes(fullfile(firstFolder, 'emptyNote.txt'), uint8([]));
[addedEmpty, addedEmptyInfo] = fcn_CarMesh3D_recordFolderFingerprint(firstFolder);
assert(addedEmptyInfo.FlagComplete && addedEmpty.NumFiles == numFiles + 1 && ~strcmp(addedEmpty.Fingerprint, folderFingerprint.Fingerprint) ...
    && ~strcmp(addedEmpty.Fingerprint, added.Fingerprint));
movefile(fullfile(firstFolder, 'emptyNote.txt'), fullfile(setAsideFolder, 'emptyNote.txt'));
% (the same file under another name is another folder)
movefile(fullfile(firstFolder, lampsName), fullfile(firstFolder, 'renamedLamps.csv'));
renamed = fcn_CarMesh3D_recordFolderFingerprint(firstFolder);
assert(~strcmp(renamed.Fingerprint, folderFingerprint.Fingerprint) && renamed.NumFiles == numFiles);
% (removed: moved to the folder beside the copies; nothing is deleted)
movefile(fullfile(firstFolder, 'renamedLamps.csv'), fullfile(setAsideFolder, lampsName));
removed = fcn_CarMesh3D_recordFolderFingerprint(firstFolder);
assert(~strcmp(removed.Fingerprint, folderFingerprint.Fingerprint) && removed.NumFiles == numFiles - 1 && ~strcmp(removed.Fingerprint, renamed.Fingerprint));
fcn_INTERNAL_assertAgreesWithCompare(firstFolder, secondFolder);
% (a watched file removed)
movefile(fullfile(firstFolder, flipsName), fullfile(setAsideFolder, flipsName));
[removedWatched, removedWatchedInfo] = fcn_CarMesh3D_recordFolderFingerprint(firstFolder);
assert(removedWatchedInfo.FlagComplete && removedWatched.NumFiles == numFiles - 2 && ~strcmp(removedWatched.Fingerprint, removed.Fingerprint));
% (put back: the first fingerprint again)
movefile(fullfile(setAsideFolder, flipsName), fullfile(firstFolder, flipsName));
movefile(fullfile(setAsideFolder, lampsName), fullfile(firstFolder, lampsName));
assert(isequal(fcn_CarMesh3D_recordFolderFingerprint(firstFolder), folderFingerprint));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the files a commit leaves out do not change it
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: the files left out\n', figNum);
% (the journal gets a line; a file is added to the cache, and one deeper
% in it; a build log, here and in a subfolder; the start record)
journalBytes = fcn_INTERNAL_readBytes(fullfile(firstFolder, journalName));
fcn_INTERNAL_writeBytes(fullfile(firstFolder, journalName), [journalBytes; uint8(sprintf('"2031-01-01 00:00:00","test","tested","one more line"\r\n'))']);
fcn_INTERNAL_writeBytes(fullfile(firstFolder, 'cache', 'addedCache.mat'), uint8('not really a cache'));
mkdir(fullfile(firstFolder, 'cache', 'deeper'));
fcn_INTERNAL_writeBytes(fullfile(firstFolder, 'cache', 'deeper', 'addedCache.txt'), uint8('in the cache, deeper'));
fcn_INTERNAL_writeBytes(fullfile(firstFolder, 'buildLog.txt'), uint8('a build log'));
fcn_INTERNAL_writeBytes(fullfile(firstFolder, 'checks', 'buildLog.txt'), uint8('a build log in a subfolder'));
fcn_INTERNAL_writeBytes(fullfile(firstFolder, startName), uint8('stands in for the start record'));
% (and a file a commit moved aside, in removedAtCommit: ruling RL59)
mkdir(fullfile(firstFolder, 'removedAtCommit', '20311231_235959'));
fcn_INTERNAL_writeBytes(fullfile(firstFolder, 'removedAtCommit', '20311231_235959', 'oldFile.txt'), uint8('moved aside at a commit'));
leftOutNames = {journalName, fullfile('cache', 'addedCache.mat'), fullfile('cache', 'deeper', 'addedCache.txt'), 'buildLog.txt', ...
    fullfile('checks', 'buildLog.txt'), startName, fullfile('removedAtCommit', '20311231_235959', 'oldFile.txt')};
[leftOut, leftOutInfo] = fcn_CarMesh3D_recordFolderFingerprint(firstFolder);
assert(isequal(leftOut, folderFingerprint) && isequal(leftOutInfo.Files, info.Files) && leftOutInfo.FlagComplete);
assert(all(ismember(leftOutNames, leftOutInfo.SkippedOnDisk)) && all(ismember(lower(strrep(leftOutNames, '\', '/')), leftOutInfo.Skipped)));
fcn_INTERNAL_assertAgreesWithCompare(firstFolder, secondFolder);
% (a file left out that cannot be read does not matter: the journal locked)
[lockedFingerprint, lockedInfo] = fcn_INTERNAL_callWhileLocked(fullfile(firstFolder, journalName), firstFolder);
assert(isequal(lockedFingerprint, folderFingerprint) && lockedInfo.FlagComplete);
% (NOT left out: a file of the start record's name in a SUBFOLDER)
fcn_INTERNAL_writeBytes(fullfile(firstFolder, 'checks', startName), uint8('not the start record'));
notLeftOut = fcn_CarMesh3D_recordFolderFingerprint(firstFolder);
assert(~strcmp(notLeftOut.Fingerprint, folderFingerprint.Fingerprint) && notLeftOut.NumFiles == numFiles + 1);
movefile(fullfile(firstFolder, 'checks', startName), fullfile(setAsideFolder, ['inChecks_' startName]));
assert(isequal(fcn_CarMesh3D_recordFolderFingerprint(firstFolder), folderFingerprint));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a file that cannot be read: FlagComplete false, and no fingerprint
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: a file that cannot be read\n', figNum);
% (a file taken by its bytes, held locked by Java while the function is
% called: it opens, and its bytes cannot be read. The lock is taken and
% let go inside the local function below.)
[lockedFingerprint, lockedInfo] = fcn_INTERNAL_callWhileLocked(fullfile(firstFolder, lampsName), firstFolder);
assert(ischar(lockedFingerprint.Fingerprint) && isempty(lockedFingerprint.Fingerprint) && lockedFingerprint.NumFiles == numFiles);
assert(~lockedInfo.FlagComplete && isequal(lockedInfo.Unreadable, {lower(lampsName)}));
assert(isempty(lockedInfo.FileFingerprints{strcmp(lockedInfo.Files, lower(lampsName))}));
% (the other files' fingerprints are still given)
flagOther = ~strcmp(lockedInfo.Files, lower(lampsName));
assert(isequal(lockedInfo.FileFingerprints(flagOther), info.FileFingerprints(flagOther)));
% (a watched file locked: the same)
[lockedFingerprint, lockedInfo] = fcn_INTERNAL_callWhileLocked(fullfile(firstFolder, labelsName), firstFolder);
assert(isempty(lockedFingerprint.Fingerprint) && ~lockedInfo.FlagComplete && isequal(lockedInfo.Unreadable, {lower(labelsName)}));
assert(isequal(lockedInfo.Watched.Unreadable, {'Labels'}));
% (a watched file of no bytes: it has no value, so the folder has no
% fingerprint. Two such folders both give '', which is NOT "the same".)
fcn_INTERNAL_writeBytes(fullfile(firstFolder, labelsName), uint8([]));
[emptyWatched, emptyWatchedInfo] = fcn_CarMesh3D_recordFolderFingerprint(firstFolder);
assert(isempty(emptyWatched.Fingerprint) && ~emptyWatchedInfo.FlagComplete && isequal(emptyWatchedInfo.Unreadable, {lower(labelsName)}));
fcn_INTERNAL_putBack(secondFolder, firstFolder, {labelsName});
% (let go and put back: the first fingerprint again)
[backFingerprint, backInfo] = fcn_CarMesh3D_recordFolderFingerprint(firstFolder);
assert(isequal(backFingerprint, folderFingerprint) && backInfo.FlagComplete && isempty(backInfo.Unreadable));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: listing only
figNum = 20007;
fprintf(1,'Figure %.0f: TEST case: FlagListOnly\n', figNum);
[listFingerprint, listInfo] = fcn_CarMesh3D_recordFolderFingerprint(firstFolder, FlagListOnly=true);
assert(isempty(listFingerprint.Fingerprint) && listFingerprint.NumFiles == numFiles && ~listInfo.FlagComplete && listInfo.FlagListOnly);
assert(isequal(listInfo.Files, backInfo.Files) && isequal(listInfo.FilesOnDisk, backInfo.FilesOnDisk) && isequal(listInfo.NumBytes, backInfo.NumBytes));
assert(isequal(listInfo.FlagWatched, backInfo.FlagWatched) && isequal(listInfo.WatchedField, backInfo.WatchedField) && isequal(listInfo.Skipped, backInfo.Skipped));
assert(all(cellfun(@isempty, listInfo.FileFingerprints)) && isempty(listInfo.Unreadable));
assert(isequal(listInfo.Watched, backInfo.Watched));   % (the six watched files' fingerprints are passed on)
% (a file taken by bytes that cannot be read does not stop a listing, and
% is not found out by it)
[~, lockedListInfo] = fcn_INTERNAL_callWhileLocked(fullfile(firstFolder, lampsName), firstFolder, true);
assert(isequal(lockedListInfo.Files, listInfo.Files) && isempty(lockedListInfo.Unreadable));
% (an empty folder: a fingerprint of no file, the same for two empty
% folders, and not the Fit's)
emptyFolder = fullfile(testRoot, 'empty', vehicleID);
otherEmptyFolder = fullfile(testRoot, 'otherEmpty', vehicleID);
mkdir(emptyFolder);
mkdir(otherEmptyFolder);
[emptyFingerprint, emptyInfo] = fcn_CarMesh3D_recordFolderFingerprint(emptyFolder);
assert(emptyFingerprint.NumFiles == 0 && emptyInfo.FlagComplete && isequal(size(emptyFingerprint.Fingerprint), [1 64]) && isequal(size(emptyInfo.Files), [1 0]));
assert(isequal(fcn_CarMesh3D_recordFolderFingerprint(otherEmptyFolder), emptyFingerprint) && ~strcmp(emptyFingerprint.Fingerprint, folderFingerprint.Fingerprint));
emptyListing = dir(emptyFolder);
assert(all([emptyListing.isdir]) && numel(emptyListing) == 2);   % (no file and no folder was made)
% (FlagListOnly must be true or false)
errorID = '';
try
    fcn_CarMesh3D_recordFolderFingerprint(firstFolder, FlagListOnly='yes');
catch optionError
    errorID = optionError.identifier;
end
assert(strcmp(errorID, 'CarMesh3D:badInput'));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the function writes no file
figNum = 20008;
fprintf(1,'Figure %.0f: TEST case: no file is written\n', figNum);
before = fcn_INTERNAL_snapshot(testRoot);
[lastFingerprint, lastInfo] = fcn_CarMesh3D_recordFolderFingerprint(firstFolder);
fcn_CarMesh3D_recordFolderFingerprint(secondFolder);
fcn_CarMesh3D_recordFolderFingerprint(firstFolder, FlagListOnly=true);
fcn_CarMesh3D_recordFolderFingerprint(emptyFolder);
after = fcn_INTERNAL_snapshot(testRoot);
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));
assert(isequal(lastFingerprint, folderFingerprint));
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
[fastFingerprint, fastInfo] = fcn_CarMesh3D_recordFolderFingerprint(firstFolder, FigNum=[]);
assert(isequal(fastFingerprint, lastFingerprint) && isequal(fastInfo, lastInfo));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
[fastFingerprint, fastInfo] = fcn_CarMesh3D_recordFolderFingerprint(firstFolder, FigNum=-1);
assert(isequal(fastFingerprint, lastFingerprint) && isequal(fastInfo, lastInfo));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Fast mode still checks the folder - NO FIGURE, FAST MODE
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode, a folder that is missing or empty is an error\n',figNum);
badFolders = {'', filesep, '2031_NoSuch_Vehicle_Anywhere', fullfile(testRoot, 'noSuchFolder', vehicleID), 7};
badCalls = {@(folder) fcn_CarMesh3D_recordFolderFingerprint(folder), @(folder) fcn_CarMesh3D_recordFolderFingerprint(folder, FigNum=-1), ...
    @(folder) fcn_CarMesh3D_recordFolderFingerprint(folder, FlagListOnly=true, FigNum=-1)};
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
    fcn_CarMesh3D_recordFolderFingerprint('Z:\noSuchFolder\2009_Honda_Fit_Sport');

    %% FlagListOnly is not true or false
    fcn_CarMesh3D_recordFolderFingerprint(tempdir, FlagListOnly='yes');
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

%% fcn_INTERNAL_assertAgreesWithCompare
function fcn_INTERNAL_assertAgreesWithCompare(folderA, folderB)
% The two folders have the same fingerprint exactly when
% fcn_CarMesh3D_recordFolderCompare says they are the same (both complete)
fingerprintA = fcn_CarMesh3D_recordFolderFingerprint(folderA);
fingerprintB = fcn_CarMesh3D_recordFolderFingerprint(folderB);
comparison = fcn_CarMesh3D_recordFolderCompare(folderA, folderB);
assert(~isempty(fingerprintA.Fingerprint) && ~isempty(fingerprintB.Fingerprint));
assert(strcmp(fingerprintA.Fingerprint, fingerprintB.Fingerprint) == comparison.FlagSame, ...
    'The fingerprints are the same: %d; fcn_CarMesh3D_recordFolderCompare says the same: %d', ...
    strcmp(fingerprintA.Fingerprint, fingerprintB.Fingerprint), comparison.FlagSame);
end % Ends fcn_INTERNAL_assertAgreesWithCompare

%% fcn_INTERNAL_checkInTest
function fcn_INTERNAL_checkInTest(fileName)
% Stops unless the file is in this test's folder under tempdir
assert(contains(fileName, '_CarMesh3D_recordFolderFingerprint') && startsWith(lower(fileName), lower(regexprep(tempdir, '[\\/]+$', ''))), ...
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
function [folderFingerprint, info] = fcn_INTERNAL_callWhileLocked(fileName, folder, flagListOnly)
% Calls the function while one file is held locked (Java's lock on the
% whole file, which on Windows stops every other read of its bytes). The
% lock is let go whatever happens. Nothing is written to the file: it is
% only held.
if nargin < 3
    flagListOnly = false;
end
fcn_INTERNAL_checkInTest(fileName);
heldFile = java.io.RandomAccessFile(fileName, 'rw');
heldChannel = heldFile.getChannel();
heldLock = heldChannel.lock();
letGo = onCleanup(@() fcn_INTERNAL_letGo(heldLock, heldChannel, heldFile));
[folderFingerprint, info] = fcn_CarMesh3D_recordFolderFingerprint(folder, FlagListOnly=flagListOnly);
end % Ends fcn_INTERNAL_callWhileLocked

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
