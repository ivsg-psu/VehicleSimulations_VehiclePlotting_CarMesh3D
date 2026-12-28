% script_test_fcn_CarMesh3D_recordFolder.m
% Tests fcn_CarMesh3D_recordFolder
% The one function that copies, renames or recycles a vehicle's whole
% folder (layer 1 of the process design, rulings RL59 and RL68).
% EVERYTHING this test operates on is under a new folder in tempdir made
% here: a demo copy of the Fit stands in as the library, and every other
% folder is made from it by the function under test. Every call of the
% function goes through fcn_INTERNAL_call below, which STOPS the test
% unless the folder and the Target given start with tempdir's canonical
% path (or the call is one that must be refused before the disk is
% touched). The real vehicle's folder is only copied from by
% fcn_CarMesh3D_makeDemoCopy. The ONLY folders sent to the Recycle Bin
% (or tried to be) are two small ones this test makes itself. The one
% call with a path outside tempdir is a made-up network path, which must
% be refused by its text. The test folder is left there and its path is
% printed.
%
% No code of today can be compared with: the main window copies and
% removes folders inside its own nested functions.

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_recordFolder
%   % * First write (drafted with Claude)
%   % * After a review (drafted with Claude): a folder of vehicles refused,
%   %   % a locked file for 'recycle' and for 'sync', a network path

% TO-DO:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_recordFolder
%   % * Not tested: a 'copy' or a move aside that fails part-way; a folder
%   %   % that cannot be made; a drive with no Recycle Bin folder; a file
%   %   % over the bin's limit and a bin set to remove at once (the
%   %   % function cannot see either); whether the recycled files are
%   %   % really in the Recycle Bin (the bin is not looked into); a
%   %   % junction or link inside a folder

%% Set up the workspace
close all;

% For automatic testing only: a demo copy of the Fit as the library, in a
% new folder under tempdir, and what must be the same at the end
vehicleID = '2009_Honda_Fit_Sport';
pathBefore = path;
cleanupPath = onCleanup(@() path(pathBefore));
numFiguresBefore = numel(findall(groot, 'Type', 'figure'));
numTimersBefore = numel(timerfindall);
recycleBefore = recycle;
canonicalTemp = lower(regexprep(char(java.io.File(tempdir).getCanonicalPath()), '[\\/]+$', ''));
testRoot = char(java.io.File([tempname '_CarMesh3D_recordFolder']).getCanonicalPath());
assert(startsWith(lower(testRoot), [canonicalTemp filesep]), 'The test folder is not under tempdir: STOP.');
mkdir(testRoot);
fprintf(1, 'The test folders are under: %s\n', testRoot);
libraryFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=fullfile(testRoot, 'library'), FigNum=-1);
libraryFolder = libraryFiles.Folder;
realFolder = libraryFiles.SourceFolder;
assert(startsWith(lower(libraryFolder), [canonicalTemp filesep]) && ~strcmpi(libraryFolder, realFolder), 'The demo copy is not under tempdir: STOP.');
setAsideFolder = fullfile(testRoot, 'setAside');
mkdir(setAsideFolder);
mkdir(fullfile(testRoot, 'work'));
mkdir(fullfile(testRoot, 'work2', vehicleID));   % (an empty folder to copy into)
mkdir(fullfile(testRoot, 'work3'));
workFolder = fullfile(testRoot, 'work', vehicleID);
work2Folder = fullfile(testRoot, 'work2', vehicleID);
work3Folder = fullfile(testRoot, 'work3', vehicleID);

labelsName = sprintf('labelEdits_%s.mat', vehicleID);
outlineName = sprintf('vehicleOutline_%s.mat', vehicleID);
lampsName = sprintf('lampFunctions_%s.csv', vehicleID);
journalName = sprintf('meshHistory_%s.csv', vehicleID);
cacheName = fullfile('cache', 'stage1_mesh.mat');
for name = {labelsName, outlineName, lampsName, journalName, cacheName}
    assert(isfile(fullfile(libraryFolder, name{1})), 'The Fit''s copy has no %s', name{1});
end
infoNames = {'Operation', 'Folder', 'Target', 'FlagDone', 'Refused', 'FilesCopied', 'FilesMovedAside', 'NumBytes', 'FlagVerified', ...
    'FlagDryRun', 'AsideFolder', 'Fingerprint', 'Planned'};
[libraryFingerprint, libraryInfo] = fcn_CarMesh3D_recordFolderFingerprint(libraryFolder);

%% DEMO case: copy a vehicle's folder to a new folder
figNum = 10001;
titleString = sprintf('DEMO case: copy a vehicle''s folder to a new folder');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% For automatic testing only: every file of the library copy, before
before = fcn_INTERNAL_snapshot(libraryFolder);
assert(startsWith(lower(workFolder), [canonicalTemp filesep]) && startsWith(lower(libraryFolder), [canonicalTemp filesep]), 'Not under tempdir: STOP.');

% operation: 'copy'. folder: the vehicle's folder (here the library's
% stand-in). Target: the new folder, of the same name, which must not
% hold anything
[result, info] = fcn_CarMesh3D_recordFolder('copy', libraryFolder, Target=workFolder);

% Check variable types and sizes
assert(islogical(result) && isscalar(result));
assert(isstruct(info) && isscalar(info) && isequal(fieldnames(info)', infoNames));
assert(iscellstr(info.FilesCopied) && size(info.FilesCopied, 1) == 1 && iscell(info.FilesMovedAside) && isequal(size(info.FilesMovedAside), [1 0])); %#ok<ISCLSTR>

% Check variable values: done, verified, and the copy has the source's
% folder fingerprint
assert(result && info.FlagDone && info.FlagVerified && ~info.FlagDryRun && isempty(info.Refused));
assert(strcmp(info.Operation, 'copy') && strcmpi(info.Folder, libraryFolder) && strcmpi(info.Target, workFolder));
workFingerprint = fcn_CarMesh3D_recordFolderFingerprint(workFolder);
assert(isequal(workFingerprint, libraryFingerprint) && strcmp(info.Fingerprint, libraryFingerprint.Fingerprint));
assert(isequal(sort(info.FilesCopied), sort(libraryInfo.FilesOnDisk)) && info.NumBytes == sum(libraryInfo.NumBytes));
assert(fcn_CarMesh3D_recordFolderCompare(workFolder, libraryFolder).FlagSame);
% (what the shared list leaves out was not copied: no cache, no journal)
assert(~isfolder(fullfile(workFolder, 'cache')) && ~isfile(fullfile(workFolder, journalName)));
assert(numel(fcn_INTERNAL_listRelative(workFolder)) == libraryFingerprint.NumFiles);
% (the source was not changed)
assert(isempty(fcn_INTERNAL_changedFiles(before, fcn_INTERNAL_snapshot(libraryFolder))));
fprintf(1, '  Copied %d files, %.1f MB; verified by the folder fingerprint.\n', numel(info.FilesCopied), info.NumBytes / 1e6);

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: copy into an empty folder, with the cache carried too; refused into a folder that holds files
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: copy, its options and its refusals\n', figNum);
% (a dry run first: it says what it would do, and writes nothing)
before = fcn_INTERNAL_snapshot(testRoot);
[dryResult, dryInfo] = fcn_INTERNAL_call(canonicalTemp, 'copy', libraryFolder, 'Target', work2Folder, 'CarryToo', {'cache'}, 'FlagDryRun', true);
assert(dryResult && ~dryInfo.FlagDone && ~dryInfo.FlagVerified && dryInfo.FlagDryRun && isempty(dryInfo.Refused) && ~isempty(dryInfo.Planned));
assert(numel(dryInfo.FilesCopied) > libraryFingerprint.NumFiles && ismember(cacheName, dryInfo.FilesCopied) && dryInfo.NumBytes > sum(libraryInfo.NumBytes));
assert(isempty(fcn_INTERNAL_changedFiles(before, fcn_INTERNAL_snapshot(testRoot))) && numel(dir(work2Folder)) == 2);
% (the real copy, into the empty folder that is there, with CarryToo)
[result2, info2] = fcn_INTERNAL_call(canonicalTemp, 'copy', libraryFolder, 'Target', work2Folder, 'CarryToo', {'cache'});
assert(result2 && info2.FlagDone && info2.FlagVerified && isequal(info2.FilesCopied, dryInfo.FilesCopied) && info2.NumBytes == dryInfo.NumBytes);
assert(isequal(fcn_CarMesh3D_recordFolderFingerprint(work2Folder), libraryFingerprint));
% (the cache is there, byte for byte; the journal still is not)
libraryCache = fcn_INTERNAL_listRelative(fullfile(libraryFolder, 'cache'));
assert(isequal(sort(fcn_INTERNAL_listRelative(fullfile(work2Folder, 'cache'))), sort(libraryCache)) && ~isempty(libraryCache));
for name = libraryCache
    assert(isequal(fcn_INTERNAL_readBytes(fullfile(work2Folder, 'cache', name{1})), fcn_INTERNAL_readBytes(fullfile(libraryFolder, 'cache', name{1}))));
end
assert(~isfile(fullfile(work2Folder, journalName)));
% REFUSALS, each writing nothing (every file of the test folder before
% and after):
before = fcn_INTERNAL_snapshot(testRoot);
% (into a folder that holds files: never merged)
[refusedResult, refusedInfo] = fcn_INTERNAL_call(canonicalTemp, 'copy', libraryFolder, 'Target', workFolder);
assert(~refusedResult && ~refusedInfo.FlagDone && contains(refusedInfo.Refused, 'holds') && isempty(refusedInfo.FilesCopied) && refusedInfo.NumBytes == 0);
% (the same in a dry run: it says it would be refused)
[refusedResult, refusedInfo] = fcn_INTERNAL_call(canonicalTemp, 'copy', libraryFolder, 'Target', workFolder, 'FlagDryRun', true);
assert(~refusedResult && contains(refusedInfo.Refused, 'holds'));
% (a Target whose parent is not there)
[refusedResult, refusedInfo] = fcn_INTERNAL_call(canonicalTemp, 'copy', libraryFolder, 'Target', fullfile(testRoot, 'noParent', vehicleID));
assert(~refusedResult && contains(refusedInfo.Refused, 'parent') && ~isfolder(fullfile(testRoot, 'noParent')));
assert(isempty(fcn_INTERNAL_changedFiles(before, fcn_INTERNAL_snapshot(testRoot))));
% (a Target that is a file)
fcn_INTERNAL_writeBytes(fullfile(testRoot, 'work3', vehicleID), uint8('a file of the folder''s name'));
before = fcn_INTERNAL_snapshot(testRoot);
[refusedResult, refusedInfo] = fcn_INTERNAL_call(canonicalTemp, 'copy', libraryFolder, 'Target', work3Folder);
assert(~refusedResult && contains(refusedInfo.Refused, 'a file'));
assert(isempty(fcn_INTERNAL_changedFiles(before, fcn_INTERNAL_snapshot(testRoot))));
movefile(work3Folder, fullfile(setAsideFolder, 'aFileOfTheFoldersName'));
% (a source with a file that cannot be read: refused, nothing copied)
before = fcn_INTERNAL_snapshot(testRoot);
[refusedResult, refusedInfo] = fcn_INTERNAL_callWhileLocked(canonicalTemp, fullfile(libraryFolder, lampsName), 'copy', libraryFolder, 'Target', work3Folder);
assert(~refusedResult && contains(refusedInfo.Refused, 'cannot be read') && ~isfolder(work3Folder));
assert(isempty(fcn_INTERNAL_changedFiles(before, fcn_INTERNAL_snapshot(testRoot))));
% (CarryToo must name a left-out folder that can be carried)
for badName = {'checks', 'removedAtCommit', 'noSuchFolder'}
    fcn_INTERNAL_assertError(canonicalTemp, 'CarMesh3D:badInput', 'copy', libraryFolder, 'Target', work3Folder, 'CarryToo', badName);
end
assert(~isfolder(work3Folder));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: sync after a changed, an added and a removed file (a commit)
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: sync\n', figNum);
% (in the working copy: the lamp functions changed, a file added in a new
% subfolder, the outline removed, moved beside the copies; and the label
% edits saved again with the same values, which is not a change)
lampBytes = fcn_INTERNAL_readBytes(fullfile(workFolder, lampsName));
fcn_INTERNAL_writeBytes(fullfile(workFolder, lampsName), [lampBytes; uint8(sprintf('"added","by the test"\r\n'))']);
mkdir(fullfile(workFolder, 'newFolder'));
addedName = fullfile('newFolder', 'added.txt');
fcn_INTERNAL_writeBytes(fullfile(workFolder, addedName), uint8('added by the test'));
movefile(fullfile(workFolder, outlineName), fullfile(setAsideFolder, outlineName));
loaded = load(fullfile(workFolder, labelsName));
fcn_INTERNAL_saveStructure(fullfile(workFolder, labelsName), loaded);
outlineBytes = fcn_INTERNAL_readBytes(fullfile(libraryFolder, outlineName));
libraryLabelBytes = fcn_INTERNAL_readBytes(fullfile(libraryFolder, labelsName));
assert(~isequal(libraryLabelBytes, fcn_INTERNAL_readBytes(fullfile(workFolder, labelsName))));
% (the library's left-out files, which must not be touched)
[~, libraryList] = fcn_CarMesh3D_recordFolderFingerprint(libraryFolder, FlagListOnly=true);
skippedBefore = fcn_INTERNAL_snapshotOf(libraryFolder, libraryList.SkippedOnDisk);
% (a dry run: what it would do, and nothing written)
before = fcn_INTERNAL_snapshot(testRoot);
[dryResult, dryInfo] = fcn_INTERNAL_call(canonicalTemp, 'sync', workFolder, 'Target', libraryFolder, 'FlagDryRun', true);
assert(dryResult && ~dryInfo.FlagDone && isequal(sort(dryInfo.FilesCopied), sort({lampsName, addedName})) && isequal(dryInfo.FilesMovedAside, {outlineName}));
assert(isempty(dryInfo.AsideFolder) && isempty(fcn_INTERNAL_changedFiles(before, fcn_INTERNAL_snapshot(testRoot))));
% (the real one)
workBefore = fcn_INTERNAL_snapshot(workFolder);
[syncResult, syncInfo] = fcn_INTERNAL_call(canonicalTemp, 'sync', workFolder, 'Target', libraryFolder);
assert(syncResult && syncInfo.FlagDone && syncInfo.FlagVerified && isempty(syncInfo.Refused));
assert(isequal(sort(syncInfo.FilesCopied), sort({lampsName, addedName})) && isequal(syncInfo.FilesMovedAside, {outlineName}));
assert(syncInfo.NumBytes == numel(lampBytes) + numel(sprintf('"added","by the test"\r\n')) + numel('added by the test'));
% (the two folders now have the same, complete folder fingerprint)
[newLibraryFingerprint, newLibraryInfo] = fcn_CarMesh3D_recordFolderFingerprint(libraryFolder);
[newWorkFingerprint, newWorkInfo] = fcn_CarMesh3D_recordFolderFingerprint(workFolder);
assert(newLibraryInfo.FlagComplete && newWorkInfo.FlagComplete && isequal(newLibraryFingerprint, newWorkFingerprint));
assert(strcmp(syncInfo.Fingerprint, newLibraryFingerprint.Fingerprint) && ~strcmp(syncInfo.Fingerprint, libraryFingerprint.Fingerprint));
assert(isequal(fcn_INTERNAL_readBytes(fullfile(libraryFolder, lampsName)), fcn_INTERNAL_readBytes(fullfile(workFolder, lampsName))));
assert(isequal(fcn_INTERNAL_readBytes(fullfile(libraryFolder, addedName)), uint8('added by the test')'));
% (THE REMOVED FILE IS NOT DELETED: it is moved aside inside the library,
% still on disk with its bytes, under removedAtCommit\<time>\, and the
% folder fingerprint no longer counts it)
assert(~isfile(fullfile(libraryFolder, outlineName)));
assert(startsWith(lower(syncInfo.AsideFolder), lower(fullfile(libraryFolder, 'removedAtCommit'))) && isfolder(syncInfo.AsideFolder));
assert(isequal(fcn_INTERNAL_readBytes(fullfile(syncInfo.AsideFolder, outlineName)), outlineBytes));
assert(newLibraryFingerprint.NumFiles == libraryFingerprint.NumFiles && ~ismember(lower(outlineName), newLibraryInfo.Files));   % (one added, one moved aside)
assert(any(endsWith(newLibraryInfo.SkippedOnDisk, outlineName) & startsWith(newLibraryInfo.SkippedOnDisk, ['removedAtCommit' filesep])));
% (a watched file with the same values was not copied: the library keeps its own bytes)
assert(isequal(fcn_INTERNAL_readBytes(fullfile(libraryFolder, labelsName)), libraryLabelBytes) && ~ismember(labelsName, syncInfo.FilesCopied));
% (the library's left-out files were not touched; the working copy was not changed)
assert(isequal(fcn_INTERNAL_snapshotOf(libraryFolder, libraryList.SkippedOnDisk), skippedBefore));
assert(isempty(fcn_INTERNAL_changedFiles(workBefore, fcn_INTERNAL_snapshot(workFolder))));
assert(~isfolder(fullfile(libraryFolder, 'cache', 'removedAtCommit')) && ~isfolder(fullfile(workFolder, 'removedAtCommit')));
% (again, with nothing left to do: done, nothing copied, nothing written)
before = fcn_INTERNAL_snapshot(testRoot);
[againResult, againInfo] = fcn_INTERNAL_call(canonicalTemp, 'sync', workFolder, 'Target', libraryFolder);
assert(againResult && againInfo.FlagDone && againInfo.FlagVerified && isempty(againInfo.FilesCopied) && isempty(againInfo.FilesMovedAside) && isempty(againInfo.AsideFolder));
assert(isempty(fcn_INTERNAL_changedFiles(before, fcn_INTERNAL_snapshot(testRoot))));
% (REFUSED, nothing written: a file that cannot be read in the working copy)
fcn_INTERNAL_writeBytes(fullfile(workFolder, addedName), uint8('changed again by the test'));
before = fcn_INTERNAL_snapshot(testRoot);
[refusedResult, refusedInfo] = fcn_INTERNAL_callWhileLocked(canonicalTemp, fullfile(workFolder, lampsName), 'sync', workFolder, 'Target', libraryFolder);
assert(~refusedResult && ~refusedInfo.FlagDone && contains(refusedInfo.Refused, 'cannot be read') && isempty(refusedInfo.FilesCopied));
assert(isempty(fcn_INTERNAL_changedFiles(before, fcn_INTERNAL_snapshot(testRoot))));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: sync with the cache carried too (RL68)
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: sync with CarryToo\n', figNum);
% (in the second working copy, which has the cache: the stage-1 cache
% changed, a cache file added; in the library's cache a file the working
% copy does not have)
cacheBytes = fcn_INTERNAL_readBytes(fullfile(work2Folder, cacheName));
fcn_INTERNAL_writeBytes(fullfile(work2Folder, cacheName), [cacheBytes; uint8(7)]);
newCacheName = fullfile('cache', 'newInCache.txt');
oldCacheName = fullfile('cache', 'onlyInLibrary.txt');
fcn_INTERNAL_writeBytes(fullfile(work2Folder, newCacheName), uint8('new in the cache'));
fcn_INTERNAL_writeBytes(fullfile(libraryFolder, oldCacheName), uint8('only in the library''s cache'));
% (without CarryToo the cache is not part of a sync: a dry run shows it)
[~, withoutInfo] = fcn_INTERNAL_call(canonicalTemp, 'sync', work2Folder, 'Target', libraryFolder, 'FlagDryRun', true);
assert(~any(startsWith([withoutInfo.FilesCopied, withoutInfo.FilesMovedAside], ['cache' filesep])));
% (with it: the changed and the new cache file are copied, the library's
% own is moved aside, not deleted; verified by bytes)
journalBefore = fcn_INTERNAL_readBytes(fullfile(libraryFolder, journalName));
[carryResult, carryInfo] = fcn_INTERNAL_call(canonicalTemp, 'sync', work2Folder, 'Target', libraryFolder, 'CarryToo', {'cache'});
assert(carryResult && carryInfo.FlagDone && carryInfo.FlagVerified);
assert(all(ismember({cacheName, newCacheName}, carryInfo.FilesCopied)) && ismember(oldCacheName, carryInfo.FilesMovedAside));
assert(isequal(sort(fcn_INTERNAL_listRelative(fullfile(libraryFolder, 'cache'))), sort(fcn_INTERNAL_listRelative(fullfile(work2Folder, 'cache')))));
assert(isequal(fcn_INTERNAL_readBytes(fullfile(libraryFolder, cacheName)), [cacheBytes; uint8(7)]));
assert(~isfile(fullfile(libraryFolder, oldCacheName)) && isequal(fcn_INTERNAL_readBytes(fullfile(carryInfo.AsideFolder, oldCacheName)), uint8('only in the library''s cache')'));
% (the second working copy is the older one: its sync also put the
% outline back and moved the added file aside; the two are now the same)
assert(isfile(fullfile(libraryFolder, outlineName)) && ismember(addedName, carryInfo.FilesMovedAside) && isfile(fullfile(carryInfo.AsideFolder, addedName)));
assert(isequal(fcn_CarMesh3D_recordFolderFingerprint(libraryFolder), fcn_CarMesh3D_recordFolderFingerprint(work2Folder)));
assert(~strcmpi(carryInfo.AsideFolder, syncInfo.AsideFolder) && isfile(fullfile(syncInfo.AsideFolder, outlineName)));   % (the earlier aside folder is still there)
assert(isequal(fcn_INTERNAL_readBytes(fullfile(libraryFolder, journalName)), journalBefore));   % (the journal is never touched)
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: rename, and its refusals
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: rename\n', figNum);
asideName = fullfile(testRoot, 'work2', [vehicleID '_setAside_20311231_235959']);
namesBefore = sort(fcn_INTERNAL_listRelative(work2Folder));
snapshotBefore = fcn_INTERNAL_snapshot(work2Folder);
% (a dry run: nothing is renamed)
[dryResult, dryInfo] = fcn_INTERNAL_call(canonicalTemp, 'rename', work2Folder, 'Target', asideName, 'FlagDryRun', true);
assert(dryResult && ~dryInfo.FlagDone && isfolder(work2Folder) && ~isfolder(asideName) && contains(dryInfo.Planned, 'Rename'));
% (the real one: the folder is under its new name, with every file as it was)
[renameResult, renameInfo] = fcn_INTERNAL_call(canonicalTemp, 'rename', work2Folder, 'Target', asideName);
assert(renameResult && renameInfo.FlagDone && renameInfo.FlagVerified && ~isfolder(work2Folder) && isfolder(asideName));
assert(isequal(sort(fcn_INTERNAL_listRelative(asideName)), namesBefore) && isempty(fcn_INTERNAL_changedFiles(snapshotBefore, fcn_INTERNAL_snapshot(asideName))));
assert(isempty(renameInfo.FilesCopied) && renameInfo.NumBytes == 0);
% REFUSALS, each writing nothing
before = fcn_INTERNAL_snapshot(testRoot);
% (a Target that exists)
mkdir(fullfile(testRoot, 'work', [vehicleID '_taken']));
[refusedResult, refusedInfo] = fcn_INTERNAL_call(canonicalTemp, 'rename', workFolder, 'Target', fullfile(testRoot, 'work', [vehicleID '_taken']));
assert(~refusedResult && contains(refusedInfo.Refused, 'exists') && isfolder(workFolder));
% (errors: another parent folder; a name that does not begin with the
% folder's; the same name; no Target)
fcn_INTERNAL_assertError(canonicalTemp, 'CarMesh3D:badInput', 'rename', workFolder, 'Target', fullfile(testRoot, 'work3', [vehicleID '_aside']));
fcn_INTERNAL_assertError(canonicalTemp, 'CarMesh3D:badInput', 'rename', workFolder, 'Target', fullfile(testRoot, 'work', 'anotherName'));
fcn_INTERNAL_assertError(canonicalTemp, 'CarMesh3D:badInput', 'rename', workFolder, 'Target', workFolder);
fcn_INTERNAL_assertError(canonicalTemp, 'CarMesh3D:badInput', 'rename', workFolder);
assert(isempty(fcn_INTERNAL_changedFiles(before, fcn_INTERNAL_snapshot(testRoot))) && isfolder(workFolder));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: recycle a folder this test made
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: recycle\n', figNum);
% (THE ONLY FOLDER SENT TO THE RECYCLE BIN: a small one made here, under
% the test folder, with three small files, one in a subfolder)
binFolder = fullfile(testRoot, 'toTheBin', '2031_Test_ToTheBin');
assert(startsWith(lower(binFolder), [lower(testRoot) filesep]) && startsWith(lower(binFolder), [canonicalTemp filesep]) && ~isfolder(binFolder), 'Not a new folder of this test: STOP.');
mkdir(fullfile(binFolder, 'sub', 'deeper'));
fcn_INTERNAL_writeBytes(fullfile(binFolder, 'one.txt'), uint8('one'));
fcn_INTERNAL_writeBytes(fullfile(binFolder, 'sub', 'two.txt'), uint8('two2'));
fcn_INTERNAL_writeBytes(fullfile(binFolder, 'sub', 'deeper', 'three.txt'), uint8('three'));
% (one watched file, so that it is taken for a vehicle's folder)
binScript = 'script_CarMesh3D_vehicle_2031_Test_ToTheBin.m';
fcn_INTERNAL_writeBytes(fullfile(binFolder, binScript), uint8('% x'));
% (a dry run: it lists the files, and the folder is still there)
before = fcn_INTERNAL_snapshot(testRoot);
[dryResult, dryInfo] = fcn_INTERNAL_call(canonicalTemp, 'recycle', binFolder, 'FlagDryRun', true);
assert(dryResult && ~dryInfo.FlagDone && numel(dryInfo.FilesMovedAside) == 4 && dryInfo.NumBytes == 15 && isempty(dryInfo.Target));
assert(isempty(fcn_INTERNAL_changedFiles(before, fcn_INTERNAL_snapshot(testRoot))) && isfolder(binFolder));
% (a Target is not taken)
fcn_INTERNAL_assertError(canonicalTemp, 'CarMesh3D:badInput', 'recycle', binFolder, 'Target', fullfile(testRoot, 'toTheBin', 'other'));
assert(isfolder(binFolder));
% (the real one: the folder is gone, and MATLAB's recycle state is what it was)
[binResult, binInfo] = fcn_INTERNAL_call(canonicalTemp, 'recycle', binFolder);
assert(binResult && binInfo.FlagDone && binInfo.FlagVerified && isempty(binInfo.Refused), 'Recycle was refused: %s', binInfo.Refused);
assert(~isfolder(binFolder) && isfolder(fullfile(testRoot, 'toTheBin')));
assert(numel(binInfo.FilesMovedAside) == 4 && binInfo.NumBytes == 15);
assert(strcmp(recycle, recycleBefore));
% (nothing else of the test folder changed)
after = fcn_INTERNAL_snapshot(testRoot);
assert(isequal(fcn_INTERNAL_changedFiles(before, after), sort({fullfile('toTheBin', '2031_Test_ToTheBin', 'one.txt'), ...
    fullfile('toTheBin', '2031_Test_ToTheBin', binScript), ...
    fullfile('toTheBin', '2031_Test_ToTheBin', 'sub', 'two.txt'), fullfile('toTheBin', '2031_Test_ToTheBin', 'sub', 'deeper', 'three.txt')})));
fprintf(1, '  Recycled a folder of 4 files made by this test; MATLAB''s recycle state before and after: %s, %s\n', recycleBefore, recycle);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the guards against a wrong path
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: the guards\n', figNum);
before = fcn_INTERNAL_snapshot(testRoot);
driveRoot = [testRoot(1:2) filesep];                 % (such as C:\ : only ever written, never read)
shortPath = [driveRoot 'zzNoSuchTopFolderOfAG2b'];    % (two parts: refused by its text, the disk is not asked)
% (an operation that is not one of the four)
fcn_INTERNAL_assertError(canonicalTemp, 'CarMesh3D:badInput', 'remove', workFolder);
fcn_INTERNAL_assertError(canonicalTemp, 'CarMesh3D:badInput', 7, workFolder);
% (a drive's root, and a path of fewer than three parts, as the folder
% and as the Target, for every operation they can be given to)
for operationName = {'copy', 'sync', 'rename', 'recycle'}
    fcn_INTERNAL_assertErrorUnchecked('CarMesh3D:badInput', operationName{1}, driveRoot, 'Target', workFolder);
    fcn_INTERNAL_assertErrorUnchecked('CarMesh3D:badInput', operationName{1}, shortPath, 'Target', workFolder);
end
for operationName = {'copy', 'sync', 'rename'}
    fcn_INTERNAL_assertErrorUnchecked('CarMesh3D:badInput', operationName{1}, workFolder, 'Target', driveRoot);
    fcn_INTERNAL_assertErrorUnchecked('CarMesh3D:badInput', operationName{1}, workFolder, 'Target', shortPath);
end
fcn_INTERNAL_assertErrorUnchecked('CarMesh3D:badInput', 'recycle', driveRoot);
fcn_INTERNAL_assertErrorUnchecked('CarMesh3D:badInput', 'recycle', shortPath);
% (one folder inside the other, either way round)
insideFolder = fullfile(workFolder, 'checks', vehicleID);
fcn_INTERNAL_assertError(canonicalTemp, 'CarMesh3D:badInput', 'copy', workFolder, 'Target', insideFolder);
fcn_INTERNAL_assertError(canonicalTemp, 'CarMesh3D:badInput', 'copy', workFolder, 'Target', workFolder);
fcn_INTERNAL_assertError(canonicalTemp, 'CarMesh3D:badInput', 'sync', workFolder, 'Target', workFolder);
% (two folders of different names, two different vehicles)
otherVehicle = fullfile(testRoot, 'work3', '2031_Other_Vehicle');
mkdir(otherVehicle);
before = fcn_INTERNAL_snapshot(testRoot);
fcn_INTERNAL_assertError(canonicalTemp, 'CarMesh3D:badInput', 'copy', workFolder, 'Target', fullfile(testRoot, 'work3', '2031_New_Vehicle'));
fcn_INTERNAL_assertError(canonicalTemp, 'CarMesh3D:badInput', 'sync', workFolder, 'Target', otherVehicle);
% (a folder that is not there; a Target that is not there, for sync; no
% Target where one is needed; options of the wrong kind)
for operationName = {'copy', 'sync', 'rename', 'recycle'}
    fcn_INTERNAL_assertError(canonicalTemp, 'CarMesh3D:noFolder', operationName{1}, fullfile(testRoot, 'noSuchFolder', vehicleID), 'FigNum', -1);
end
fcn_INTERNAL_assertError(canonicalTemp, 'CarMesh3D:noFolder', 'sync', workFolder, 'Target', fullfile(testRoot, 'work3', vehicleID));
fcn_INTERNAL_assertError(canonicalTemp, 'CarMesh3D:badInput', 'copy', workFolder);
fcn_INTERNAL_assertError(canonicalTemp, 'CarMesh3D:badInput', 'sync', workFolder);
fcn_INTERNAL_assertError(canonicalTemp, 'CarMesh3D:badInput', 'copy', workFolder, 'Target', work3Folder, 'FlagDryRun', 'yes');
fcn_INTERNAL_assertError(canonicalTemp, 'CarMesh3D:badInput', 'copy', workFolder, 'Target', work3Folder, 'CarryToo', 7);
fcn_INTERNAL_assertError(canonicalTemp, 'CarMesh3D:badInput', 'rename', workFolder, 'Target', [workFolder '_x'], 'CarryToo', {'cache'});
% (none of these wrote anything)
assert(isempty(fcn_INTERNAL_changedFiles(before, fcn_INTERNAL_snapshot(testRoot))));
assert(~isfolder(fullfile(testRoot, 'noSuchFolder')) && ~isfolder(work3Folder) && ~isfolder([workFolder '_x']));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a folder of vehicles is not taken for a vehicle's folder
figNum = 20007;
fprintf(1,'Figure %.0f: TEST case: a stand-in Data folder is refused\n', figNum);
% (a stand-in "Data" folder holding two vehicle folders)
dataFolder = fullfile(testRoot, 'standIn', 'Data');
for name = {'2031_A_Car', '2031_B_Car'}
    mkdir(fullfile(dataFolder, name{1}));
    fcn_INTERNAL_writeBytes(fullfile(dataFolder, name{1}, ['script_CarMesh3D_vehicle_' name{1} '.m']), uint8('% x'));
end
mkdir(fullfile(testRoot, 'standInCopy'));
before = fcn_INTERNAL_snapshot(testRoot);
fcn_INTERNAL_assertError(canonicalTemp, 'CarMesh3D:badInput', 'recycle', dataFolder);
fcn_INTERNAL_assertError(canonicalTemp, 'CarMesh3D:badInput', 'recycle', dataFolder, 'FlagDryRun', true);
fcn_INTERNAL_assertError(canonicalTemp, 'CarMesh3D:badInput', 'rename', dataFolder, 'Target', [dataFolder '_aside']);
fcn_INTERNAL_assertError(canonicalTemp, 'CarMesh3D:badInput', 'copy', dataFolder, 'Target', fullfile(testRoot, 'standInCopy', 'Data'));
assert(isempty(fcn_INTERNAL_changedFiles(before, fcn_INTERNAL_snapshot(testRoot))));
assert(isfolder(fullfile(dataFolder, '2031_A_Car')) && isfolder(fullfile(dataFolder, '2031_B_Car')));
assert(~isfolder([dataFolder '_aside']) && ~isfolder(fullfile(testRoot, 'standInCopy', 'Data')));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: recycle with one file held locked
figNum = 20008;
fprintf(1,'Figure %.0f: TEST case: recycle, a file locked\n', figNum);
lockedFolder = fullfile(testRoot, 'toTheBin', '2031_Test_Locked');
mkdir(lockedFolder);
lockedNames = {'a_first.txt', 'm_locked.txt', 'script_CarMesh3D_vehicle_2031_Test_Locked.m'};
for name = lockedNames
    fcn_INTERNAL_writeBytes(fullfile(lockedFolder, name{1}), uint8(name{1}));
end
stateBefore = recycle;
[lockedResult, lockedInfo] = fcn_INTERNAL_callWhileLocked(canonicalTemp, fullfile(lockedFolder, 'm_locked.txt'), 'recycle', lockedFolder);
assert(~lockedResult && ~lockedInfo.FlagDone && ~lockedInfo.FlagVerified && contains(lockedInfo.Refused, 'm_locked.txt'));
assert(strcmp(recycle, stateBefore));
% (the files said to be sent are gone, every other one is still there)
assert(isfolder(lockedFolder) && ~ismember('m_locked.txt', lockedInfo.FilesMovedAside));
assert(isequal(sort([lockedInfo.FilesMovedAside, fcn_INTERNAL_listRelative(lockedFolder)]), sort(lockedNames)));
assert(lockedInfo.NumBytes == sum(cellfun(@numel, lockedInfo.FilesMovedAside)));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: sync that fails part-way, then completes
figNum = 20009;
fprintf(1,'Figure %.0f: TEST case: sync, a file of Target that cannot be written\n', figNum);
partLibrary = fullfile(testRoot, 'partLibrary', vehicleID);
partWork = fullfile(testRoot, 'partWork', vehicleID);
mkdir(fileparts(partLibrary));
mkdir(fileparts(partWork));
assert(fcn_INTERNAL_call(canonicalTemp, 'copy', libraryFolder, 'Target', partLibrary));
assert(fcn_INTERNAL_call(canonicalTemp, 'copy', libraryFolder, 'Target', partWork));
% (two changed files, copied in this order, and one removed file)
for name = {'a_first.txt', 'b_locked.txt'}
    fcn_INTERNAL_writeBytes(fullfile(partLibrary, name{1}), uint8('old'));
    fcn_INTERNAL_writeBytes(fullfile(partWork, name{1}), uint8(['new ' name{1}]));
end
movefile(fullfile(partWork, outlineName), fullfile(setAsideFolder, ['part_' outlineName]));
% (a shared lock: the file can be read, so it is compared, and cannot be
% written)
[partResult, partInfo] = fcn_INTERNAL_callWhileReadOnlyLocked(canonicalTemp, fullfile(partLibrary, 'b_locked.txt'), 'sync', partWork, 'Target', partLibrary);
assert(~partResult && ~partInfo.FlagDone && contains(partInfo.Refused, 'could not be copied'), 'Refused: %s', partInfo.Refused);
assert(isequal(partInfo.FilesCopied, {'a_first.txt'}) && partInfo.NumBytes == numel('new a_first.txt'));
assert(isequal(partInfo.FilesMovedAside, {outlineName}) && isfile(fullfile(partInfo.AsideFolder, outlineName)) && ~isfile(fullfile(partLibrary, outlineName)));
% (unlocked and run again: it completes)
[againResult, againInfo] = fcn_INTERNAL_call(canonicalTemp, 'sync', partWork, 'Target', partLibrary);
assert(againResult && againInfo.FlagDone && againInfo.FlagVerified && isequal(againInfo.FilesCopied, {'b_locked.txt'}));
assert(againInfo.NumBytes == numel('new b_locked.txt'));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: recycle of a network path is refused by its text
figNum = 20010;
fprintf(1,'Figure %.0f: TEST case: recycle, a network path\n', figNum);
before = fcn_INTERNAL_snapshot(testRoot);
% (a made-up server: called directly, since it is not under tempdir)
[netResult, netInfo] = fcn_CarMesh3D_recordFolder('recycle', '\\noSuchServer_CarMesh3D\share\a\b\c');
assert(~netResult && ~netInfo.FlagDone && contains(netInfo.Refused, 'UNC') && isempty(netInfo.FilesMovedAside));
assert(isequal(fieldnames(netInfo)', infoNames) && strcmp(recycle, recycleBefore));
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
[normalResult, normalInfo] = fcn_INTERNAL_call(canonicalTemp, 'copy', libraryFolder, 'Target', work3Folder, 'FlagDryRun', true, 'FigNum', []);
assert(normalResult && numel(normalInfo.FilesCopied) == fcn_CarMesh3D_recordFolderFingerprint(libraryFolder).NumFiles);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
[fastResult, fastInfo] = fcn_INTERNAL_call(canonicalTemp, 'copy', libraryFolder, 'Target', work3Folder, 'FlagDryRun', true, 'FigNum', -1);
assert(isequal(fastResult, normalResult) && isequal(fastInfo, normalInfo));
% (fast mode makes every check too: a copy into a folder that holds files is refused)
[fastResult, fastInfo] = fcn_INTERNAL_call(canonicalTemp, 'copy', libraryFolder, 'Target', workFolder, 'FigNum', -1);
assert(~fastResult && contains(fastInfo.Refused, 'holds'));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Nothing left behind
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);
assert(numel(timerfindall) == numTimersBefore);
assert(isequal(path, pathBefore));
assert(strcmp(recycle, recycleBefore));
fprintf(1, 'Left in place (not removed): %s\n', testRoot);

%% BUG cases
% (none)

%% Fail conditions
if 1==0
    %% An operation that is not one of the four
    fcn_CarMesh3D_recordFolder('remove', fullfile(tempdir, 'a', '2009_Honda_Fit_Sport'));

    %% A drive's root
    fcn_CarMesh3D_recordFolder('recycle', 'Z:\');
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

%% fcn_INTERNAL_assertInTemp
function fcn_INTERNAL_assertInTemp(canonicalTemp, folder, varargin)
% STOPS the test unless the folder, and the Target among the options,
% are text that starts with tempdir's canonical path
assert(ischar(folder) && startsWith(lower(folder), [canonicalTemp filesep]), 'The folder is not under tempdir: the test STOPS. (%s)', char(string(folder)));
place = find(strcmp(varargin(1:2:end), 'Target'), 1);
if ~isempty(place)
    target = varargin{2*place};
    assert(ischar(target) && startsWith(lower(target), [canonicalTemp filesep]), 'The Target is not under tempdir: the test STOPS. (%s)', char(string(target)));
end
end % Ends fcn_INTERNAL_assertInTemp

%% fcn_INTERNAL_call
function [result, info] = fcn_INTERNAL_call(canonicalTemp, operation, folder, varargin)
% Calls the function under test, after checking that the folder and the
% Target are under tempdir
fcn_INTERNAL_assertInTemp(canonicalTemp, folder, varargin{:});
[result, info] = fcn_CarMesh3D_recordFolder(operation, folder, varargin{:});
end % Ends fcn_INTERNAL_call

%% fcn_INTERNAL_assertError
function fcn_INTERNAL_assertError(canonicalTemp, expectedID, operation, folder, varargin)
% The call stops with the error expected (the folders checked to be under
% tempdir first)
fcn_INTERNAL_assertInTemp(canonicalTemp, folder, varargin{:});
fcn_INTERNAL_assertErrorUnchecked(expectedID, operation, folder, varargin{:});
end % Ends fcn_INTERNAL_assertError

%% fcn_INTERNAL_assertErrorUnchecked
function fcn_INTERNAL_assertErrorUnchecked(expectedID, operation, folder, varargin)
% The call stops with the error expected. NOT checked to be under
% tempdir: used only for a drive's root and a made-up short path, which
% the function must refuse by their text before it asks the disk
% anything.
errorID = '(no error)';
try
    fcn_CarMesh3D_recordFolder(operation, folder, varargin{:});
catch callError
    errorID = callError.identifier;
end
assert(strcmp(errorID, expectedID), 'Expected the error %s, got: %s', expectedID, errorID);
end % Ends fcn_INTERNAL_assertErrorUnchecked

%% fcn_INTERNAL_callWhileLocked
function [result, info] = fcn_INTERNAL_callWhileLocked(canonicalTemp, lockedFile, operation, folder, varargin)
% Calls the function while one file is held locked (Java's lock on the
% whole file, which on Windows stops every other read of its bytes). The
% lock is let go whatever happens. Nothing is written to the file.
assert(startsWith(lower(lockedFile), [canonicalTemp filesep]), 'Not a file under tempdir: STOP.');
heldFile = java.io.RandomAccessFile(lockedFile, 'rw');
heldChannel = heldFile.getChannel();
heldLock = heldChannel.lock();
letGo = onCleanup(@() fcn_INTERNAL_letGo(heldLock, heldChannel, heldFile));
[result, info] = fcn_INTERNAL_call(canonicalTemp, operation, folder, varargin{:});
end % Ends fcn_INTERNAL_callWhileLocked

%% fcn_INTERNAL_callWhileReadOnlyLocked
function [result, info] = fcn_INTERNAL_callWhileReadOnlyLocked(canonicalTemp, lockedFile, operation, folder, varargin)
% As fcn_INTERNAL_callWhileLocked, with a SHARED lock: on Windows others
% may still read the file, and cannot write it
assert(startsWith(lower(lockedFile), [canonicalTemp filesep]), 'Not a file under tempdir: STOP.');
heldFile = java.io.RandomAccessFile(lockedFile, 'r');
heldChannel = heldFile.getChannel();
heldLock = heldChannel.lock(0, intmax('int64'), true);
letGo = onCleanup(@() fcn_INTERNAL_letGo(heldLock, heldChannel, heldFile));
[result, info] = fcn_INTERNAL_call(canonicalTemp, operation, folder, varargin{:});
end % Ends fcn_INTERNAL_callWhileReadOnlyLocked

%% fcn_INTERNAL_letGo
function fcn_INTERNAL_letGo(heldLock, heldChannel, heldFile)
% Lets a Java file lock go, and closes its file
heldLock.release();
heldChannel.close();
heldFile.close();
end % Ends fcn_INTERNAL_letGo

%% fcn_INTERNAL_checkInTest
function fcn_INTERNAL_checkInTest(fileName)
% Stops unless the file is in this test's folder under tempdir
assert(contains(fileName, '_CarMesh3D_recordFolder') && startsWith(lower(fileName), lower(regexprep(char(java.io.File(tempdir).getCanonicalPath()), '[\\/]+$', ''))), ...
    'Not a file of the test folder: %s', fileName);
end % Ends fcn_INTERNAL_checkInTest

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

%% fcn_INTERNAL_snapshotOf
function fingerprints = fcn_INTERNAL_snapshotOf(folder, names)
% The fingerprint of the bytes of each file named (paths inside the folder)
fingerprints = cell(1, numel(names));
for ith_name = 1:numel(names)
    fingerprints{ith_name} = fcn_CarMesh3D_fingerprint(fcn_INTERNAL_readBytes(fullfile(folder, names{ith_name})));
end
end % Ends fcn_INTERNAL_snapshotOf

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
