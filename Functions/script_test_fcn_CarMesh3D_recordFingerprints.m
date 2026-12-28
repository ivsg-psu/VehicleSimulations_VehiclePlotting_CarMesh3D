% script_test_fcn_CarMesh3D_recordFingerprints.m
% Tests fcn_CarMesh3D_recordFingerprints
% One fingerprint per watched file of a vehicle's folder (layer 1 of the
% process design). Everything is done on a demo copy of the Fit in a new
% folder under tempdir, never on a real vehicle's folder; the folder is
% left there and its path is printed.
%
% What "today's code" is here: the main window's own fingerprint code
% (fcn_INTERNAL_buildInputs and fcn_INTERNAL_fileFingerprint, inside
% fcn_CarMesh3D_main) cannot be called from outside the main window, and
% this test opens no window. So main's values themselves are NOT compared
% here. What is compared: the function's values against the same rule
% written out a second time in this script (fcn_INTERNAL_expected, with
% fcn_CarMesh3D_fingerprint, which main's code also uses). That is a
% restatement of main's rule, not an independent check: it shows the
% function follows the rule as this script's author read it, and would
% not catch a misreading of main made in both places. The properties the
% rule promises are tested on their own: a copy, or the same values saved
% again, give the same fingerprint, and a changed value gives another.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_recordFingerprints
%   % * First write (drafted with Claude)
%   % * The memo's cases rewritten for a function that keeps nothing
%   %   % (drafted with Claude; decision D019): case 20008 now asserts
%   %   % that a large file changed with the same size and time IS seen
%   % * Cases 20009 and 20010 (drafted with Claude; ruling RL38): the
%   %   % second output, and a watched file that is locked or holds no
%   %   % byte: no fingerprint, named in info.Unreadable, nothing stops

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
testRoot = [tempname '_CarMesh3D_recordFingerprints'];
mkdir(testRoot);
fprintf(1, 'The test folders are under: %s\n', testRoot);
demoFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=testRoot, FigNum=-1);
demoFolder = demoFiles.Folder;
realFolder = demoFiles.SourceFolder;
% (the copy is inside the test folder, and is not the vehicle's own folder)
assert(startsWith(lower(demoFolder), lower(char(java.io.File(testRoot).getCanonicalPath()))) && ~strcmpi(demoFolder, realFolder));
fprintf(1, 'Reading every file of the real vehicle''s folder, to show at the end that none changed (a few seconds)...\n');
realBefore = fcn_INTERNAL_snapshot(realFolder);
fieldNames = {'Labels', 'Flips', 'Script', 'Parameters', 'RawMesh', 'Mesh'};
editsFile = fullfile(demoFolder, sprintf('labelEdits_%s.mat', vehicleID));
flipsFile = fullfile(demoFolder, sprintf('faceFlips_%s.mat', vehicleID));
scriptFile = fullfile(demoFolder, sprintf('script_CarMesh3D_vehicle_%s.m', vehicleID));
parametersFile = fullfile(demoFolder, sprintf('vehicleParameters_%s.mat', vehicleID));
rawFile = fullfile(demoFolder, sprintf('rawMesh_%s.mat', vehicleID));
meshFile = fullfile(demoFolder, sprintf('vehicleMesh_%s.mat', vehicleID));
watched = {editsFile, flipsFile, scriptFile, parametersFile, rawFile, meshFile};
for ithFile = 1:numel(watched)
    assert(isfile(watched{ithFile}), 'The Fit has no %s: this test needs every watched file.', watched{ithFile});
end

%% DEMO case: the fingerprints of a vehicle's folder
figNum = 10001;
titleString = sprintf('DEMO case: the fingerprints of a vehicle''s folder');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% folder: the vehicle's folder (here a demo copy of the Fit)
fprintf(1, 'The first call reads the meshes (a few seconds)...\n');
fingerprints = fcn_CarMesh3D_recordFingerprints(demoFolder);

% Check variable types and sizes
assert(isstruct(fingerprints) && isscalar(fingerprints));
assert(isequal(fieldnames(fingerprints)', fieldNames));
for ithField = 1:numel(fieldNames)
    value = fingerprints.(fieldNames{ithField});
    assert(ischar(value) && isequal(size(value), [1 64]) && all(ismember(value, '0123456789abcdef')));
    fprintf(1, '  %-10s %s\n', fieldNames{ithField}, value);
end

% Check variable values: six different files, six different fingerprints
assert(numel(unique(struct2cell(fingerprints))) == 6);

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% DEMO case: FlagFresh is still accepted, and changes nothing
figNum = 10002;
titleString = sprintf('DEMO case: FlagFresh is still accepted, and changes nothing');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% FlagFresh: does nothing since 2026-12-27 (every call reads every file);
% a call written before then still works
freshFingerprints = fcn_CarMesh3D_recordFingerprints(demoFolder, FlagFresh=true);

% Check variable values: the same result (constraint AC5)
assert(isequal(freshFingerprints, fingerprints));

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the same values as main's rule, written out a second time in this script
% (a restatement of the rule, not an independent check: see the header)
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: the values, against the rule restated in this script\n', figNum);
kinds = {'data', 'flips', 'text', 'data', 'data', 'data'};
for ithField = 1:numel(fieldNames)
    expected = fcn_INTERNAL_expected(watched{ithField}, kinds{ithField});
    assert(strcmp(fingerprints.(fieldNames{ithField}), expected), 'The fingerprint of %s differs.', fieldNames{ithField});
end
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a copy has the same fingerprints (the real folder and its demo copy)
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: a copy has the same fingerprints\n', figNum);
% (the real vehicle's folder is only read)
realFingerprints = fcn_CarMesh3D_recordFingerprints(realFolder);
assert(isequal(realFingerprints, fingerprints));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the same values saved again give the same fingerprint; the function writes nothing
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: saved again, the same fingerprint\n', figNum);
bytesBefore = fcn_INTERNAL_fileBytes(editsFile);
loaded = load(editsFile);
save(editsFile, '-struct', 'loaded');
assert(~isequal(fcn_INTERNAL_fileBytes(editsFile), bytesBefore));   % (another file: a MAT file holds the time it was saved)
before = fcn_INTERNAL_snapshot(testRoot);
again = fcn_CarMesh3D_recordFingerprints(demoFolder);
after = fcn_INTERNAL_snapshot(testRoot);
assert(isequal(again, fingerprints));
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));   % (reading wrote no file)
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a changed value changes that file's fingerprint and no other
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: a change shows, in its own field only\n', figNum);
% (the flips: who saved them and when do not count ...)
loaded = load(flipsFile, 'faceFlips');
faceFlips = loaded.faceFlips;
faceFlips.Who = 'somebody else';
faceFlips.SavedOn = '2001-01-01 00:00:00';
save(flipsFile, 'faceFlips');
again = fcn_CarMesh3D_recordFingerprints(demoFolder);
assert(isequal(again, fingerprints));
% (... but one more flip does)
faceFlips.Points(end+1, :) = [9 9 9];
faceFlips.Normals(end+1, :) = [0 0 1];
save(flipsFile, 'faceFlips');
changedFlips = fcn_CarMesh3D_recordFingerprints(demoFolder);
assert(~strcmp(changedFlips.Flips, fingerprints.Flips));
assert(isequal(rmfield(changedFlips, 'Flips'), rmfield(fingerprints, 'Flips')));
% (the script: Windows or Unix line endings are the same text ...)
scriptText = strrep(fileread(scriptFile), char(13), '');
fcn_INTERNAL_writeText(scriptFile, strrep(scriptText, newline, [char(13) newline]));
windowsEndings = fcn_CarMesh3D_recordFingerprints(demoFolder);
fcn_INTERNAL_writeText(scriptFile, scriptText);
unixEndings = fcn_CarMesh3D_recordFingerprints(demoFolder);
assert(strcmp(windowsEndings.Script, fingerprints.Script) && strcmp(unixEndings.Script, fingerprints.Script));
% (... but one more line is not)
fcn_INTERNAL_writeText(scriptFile, [scriptText newline '% a line added by the test' newline]);
changedScript = fcn_CarMesh3D_recordFingerprints(demoFolder);
assert(~strcmp(changedScript.Script, fingerprints.Script));
assert(isequal(rmfield(changedScript, 'Script'), rmfield(changedFlips, 'Script')));
% (the raw mesh: one more variable in its file)
loaded = load(rawFile);
loaded.addedByTheTest = 1;
save(rawFile, '-struct', 'loaded');
changedRaw = fcn_CarMesh3D_recordFingerprints(demoFolder);
assert(~strcmp(changedRaw.RawMesh, fingerprints.RawMesh));
assert(isequal(rmfield(changedRaw, 'RawMesh'), rmfield(changedScript, 'RawMesh')));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a large file changed with the same size and time is noticed (no memo)
figNum = 20008;
fprintf(1,'Figure %.0f: TEST case: a large file, same size and time, other values\n', figNum);
% (a raw mesh file of over 1 MB, made here: until 2026-12-27 such a file's
% fingerprint was kept in memory while the file's time and size stayed
% the same, and this case showed the change being missed; decision D019
% removed the memo, and the case now shows the change being seen)
bigFolder = fullfile(testRoot, 'big', vehicleID);
mkdir(bigFolder);
bigFile = fullfile(bigFolder, sprintf('rawMesh_%s.mat', vehicleID));
bigValues = rand(200000, 1);
save(bigFile, 'bigValues', '-v7', '-nocompression');
bigListing = dir(bigFile);
assert(bigListing.bytes > 1e6);
bigTime = java.io.File(bigFile).lastModified();
firstBig = fcn_CarMesh3D_recordFingerprints(bigFolder);
% (an ordinary change: the file's size, or its time, changes with it, and
% the new fingerprint shows with no FlagFresh)
bigValues = [bigValues; 1];
save(bigFile, 'bigValues', '-v7', '-nocompression');
changedBig = fcn_CarMesh3D_recordFingerprints(bigFolder);
assert(~strcmp(changedBig.RawMesh, firstBig.RawMesh));
% (the hard case, made on purpose: other values in a file of the same
% size, with the file's time set back to the same time. Every call reads
% the file, so the very next call gives the true fingerprint, with or
% without FlagFresh.)
bigValues = rand(200000, 1);
save(bigFile, 'bigValues', '-v7', '-nocompression');
java.io.File(bigFile).setLastModified(bigTime);
sameListing = dir(bigFile);
assert(sameListing.bytes == bigListing.bytes && sameListing.datenum == bigListing.datenum);
keptBig = fcn_CarMesh3D_recordFingerprints(bigFolder);
freshBig = fcn_CarMesh3D_recordFingerprints(bigFolder, FlagFresh=true);
afterBig = fcn_CarMesh3D_recordFingerprints(bigFolder);
assert(~strcmp(keptBig.RawMesh, firstBig.RawMesh));    % (the change is seen at once: nothing was kept)
assert(~strcmp(keptBig.RawMesh, changedBig.RawMesh));
assert(strcmp(freshBig.RawMesh, keptBig.RawMesh));     % (FlagFresh changes nothing)
assert(strcmp(afterBig.RawMesh, keptBig.RawMesh));
assert(strcmp(freshBig.RawMesh, fcn_INTERNAL_expected(bigFile, 'data')));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: nothing is kept between calls (the function cleared from memory, the same result)
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: with the function cleared from memory, the same result\n', figNum);
withMemo = fcn_CarMesh3D_recordFingerprints(demoFolder);
clear fcn_CarMesh3D_recordFingerprints   % (this would empty anything the function kept in memory)
withoutMemo = fcn_CarMesh3D_recordFingerprints(demoFolder);
fresh = fcn_CarMesh3D_recordFingerprints(demoFolder, FlagFresh=true);
assert(isequal(withMemo, changedRaw) && isequal(withoutMemo, withMemo) && isequal(fresh, withMemo));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: (d) missing files give empty text
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: missing files\n', figNum);
emptyFolder = fullfile(testRoot, 'empty', vehicleID);
mkdir(emptyFolder);
none = fcn_CarMesh3D_recordFingerprints(emptyFolder);
assert(isequal(fieldnames(none)', fieldNames));
for ithField = 1:numel(fieldNames)
    assert(ischar(none.(fieldNames{ithField})) && isempty(none.(fieldNames{ithField})));
end
% (a folder given with a slash at its end is the same folder)
withSlash = fcn_CarMesh3D_recordFingerprints([demoFolder filesep]);
assert(isequal(withSlash, withMemo));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: (d) files that cannot be read give the fingerprint of their bytes
figNum = 20007;
fprintf(1,'Figure %.0f: TEST case: files that cannot be read\n', figNum);
junkFolder = fullfile(testRoot, 'junk', vehicleID);
mkdir(junkFolder);
junkBytes = uint8([0 1 2 255 254 77 13 10 5]);
junkNames = {'labelEdits_%s.mat', 'faceFlips_%s.mat', 'vehicleParameters_%s.mat', 'rawMesh_%s.mat', 'vehicleMesh_%s.mat'};
for ithName = 1:numel(junkNames)
    fileID = fopen(fullfile(junkFolder, sprintf(junkNames{ithName}, vehicleID)), 'w');
    fwrite(fileID, junkBytes);
    fclose(fileID);
end
junk = fcn_CarMesh3D_recordFingerprints(junkFolder);
bytesFingerprint = fcn_CarMesh3D_fingerprint(junkBytes(:));
assert(strcmp(junk.Labels, bytesFingerprint) && strcmp(junk.Flips, bytesFingerprint) && strcmp(junk.Parameters, bytesFingerprint) ...
    && strcmp(junk.RawMesh, bytesFingerprint) && strcmp(junk.Mesh, bytesFingerprint));
assert(isempty(junk.Script));   % (no script there)
% (junk can still be READ: its bytes are there. The second output says
% so: the five are there and readable, the script is not there, and
% nothing is "unreadable")
[junkAgain, junkInfo] = fcn_CarMesh3D_recordFingerprints(junkFolder);
assert(isequal(junkAgain, junk));
assert(isequal(struct2cell(junkInfo.Exists)', {true, true, false, true, true, true}) && isequal(junkInfo.Readable, junkInfo.Exists));
assert(isequal(size(junkInfo.Unreadable), [1 0]) && iscell(junkInfo.Unreadable));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the second output, info (which files are there, which could be read)
figNum = 20009;
fprintf(1,'Figure %.0f: TEST case: the second output\n', figNum);
[nowFingerprints, nowInfo] = fcn_CarMesh3D_recordFingerprints(demoFolder);
assert(isequal(nowFingerprints, withMemo));   % (the first output is the same with one output or two)
assert(isstruct(nowInfo) && isscalar(nowInfo) && isequal(fieldnames(nowInfo)', {'Exists', 'Readable', 'Unreadable', 'Names'}));
assert(isequal(fieldnames(nowInfo.Exists)', fieldNames) && isequal(fieldnames(nowInfo.Readable)', fieldNames) && isequal(fieldnames(nowInfo.Names)', fieldNames));
assert(all(structfun(@(value) islogical(value) && isscalar(value) && value, nowInfo.Exists)));
assert(all(structfun(@(value) islogical(value) && isscalar(value) && value, nowInfo.Readable)));
assert(iscell(nowInfo.Unreadable) && isequal(size(nowInfo.Unreadable), [1 0]));
% (the names are the watched files' names inside the folder)
for ithField = 1:numel(fieldNames)
    assert(strcmp(fullfile(demoFolder, nowInfo.Names.(fieldNames{ithField})), watched{ithField}));
end
% (an empty folder: nothing is there, nothing is readable, and nothing is
% "unreadable": a missing file is not an unreadable one)
[~, noneInfo] = fcn_CarMesh3D_recordFingerprints(emptyFolder);
assert(~any(structfun(@(value) value, noneInfo.Exists)) && ~any(structfun(@(value) value, noneInfo.Readable)) && isempty(noneInfo.Unreadable));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a watched file that is there and cannot be read has no fingerprint, and stops nothing (RL38)
figNum = 20010;
fprintf(1,'Figure %.0f: TEST case: a watched file that cannot be read\n', figNum);
% (each watched file in turn is held locked by Java while the function is
% called: the file is there, it opens, and its bytes cannot be read. The
% lock is taken and let go inside the local function below. Until
% 2026-12-27 such a file got the fingerprint of no bytes.)
for ithField = 1:numel(fieldNames)
    [lockedFingerprints, lockedInfo] = fcn_INTERNAL_callWhileLocked(watched{ithField}, demoFolder);
    assert(ischar(lockedFingerprints.(fieldNames{ithField})) && isempty(lockedFingerprints.(fieldNames{ithField})), 'Locked %s: it has a fingerprint', fieldNames{ithField});
    assert(isequal(lockedInfo.Unreadable, fieldNames(ithField)));
    assert(lockedInfo.Exists.(fieldNames{ithField}) && ~lockedInfo.Readable.(fieldNames{ithField}));
    % (the other five are not affected)
    assert(isequal(rmfield(lockedFingerprints, fieldNames{ithField}), rmfield(withMemo, fieldNames{ithField})));
    assert(all(structfun(@(value) value, rmfield(lockedInfo.Readable, fieldNames{ithField}))) && all(structfun(@(value) value, lockedInfo.Exists)));
    % (not the fingerprint of nothing, of either shape)
    assert(~any(strcmp(lockedFingerprints.(fieldNames{ithField}), {fcn_CarMesh3D_fingerprint(zeros(0, 1, 'uint8')), fcn_CarMesh3D_fingerprint('')})));
end
% (let go again: everything reads as before)
[againFingerprints, againInfo] = fcn_CarMesh3D_recordFingerprints(demoFolder);
assert(isequal(againFingerprints, withMemo) && isequal(againInfo, nowInfo));
% (a call that asks for ONE output on a folder with a locked file works too)
oneOutput = fcn_INTERNAL_callWhileLocked(meshFile, demoFolder);
assert(isempty(oneOutput.Mesh) && isequal(rmfield(oneOutput, 'Mesh'), rmfield(withMemo, 'Mesh')));
% (files of no bytes at all, in a folder of their own: there, not
% readable, no fingerprint; two at once are both named, in order)
zeroFolder = fullfile(testRoot, 'zero', vehicleID);
mkdir(zeroFolder);
zeroNames = {'labelEdits_%s.mat', 'script_CarMesh3D_vehicle_%s.m'};
for ithName = 1:numel(zeroNames)
    fileID = fopen(fullfile(zeroFolder, sprintf(zeroNames{ithName}, vehicleID)), 'w');
    fclose(fileID);
end
copyfile(parametersFile, fullfile(zeroFolder, sprintf('vehicleParameters_%s.mat', vehicleID)));
[zeroFingerprints, zeroInfo] = fcn_CarMesh3D_recordFingerprints(zeroFolder);
assert(isempty(zeroFingerprints.Labels) && isempty(zeroFingerprints.Script) && ischar(zeroFingerprints.Labels));
assert(isequal(zeroInfo.Unreadable, {'Labels', 'Script'}));
assert(zeroInfo.Exists.Labels && ~zeroInfo.Readable.Labels && zeroInfo.Exists.Script && ~zeroInfo.Readable.Script);
assert(strcmp(zeroFingerprints.Parameters, withMemo.Parameters) && zeroInfo.Readable.Parameters);   % (the file beside them is not affected)
assert(~zeroInfo.Exists.Mesh && ~zeroInfo.Readable.Mesh && isempty(zeroFingerprints.Mesh));
% (fast mode: the same)
[fastZero, fastZeroInfo] = fcn_CarMesh3D_recordFingerprints(zeroFolder, FigNum=-1);
assert(isequal(fastZero, zeroFingerprints) && isequal(fastZeroInfo, zeroInfo));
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
fastFingerprints = fcn_CarMesh3D_recordFingerprints(demoFolder, FigNum=[]);
assert(isequal(fastFingerprints, withMemo));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
fastFingerprints = fcn_CarMesh3D_recordFingerprints(demoFolder, FigNum=-1);
assert(isequal(fastFingerprints, withMemo));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Fast mode still checks the folder - NO FIGURE, FAST MODE
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode, a folder that is missing or empty is an error, and nothing is made\n',figNum);
% (a folder name with no path would be looked for under MATLAB's current
% folder: nothing may appear there)
hereBefore = dir(pwd);
badFolders = {'', filesep, '2031_NoSuch_Vehicle_Anywhere', fullfile(testRoot, 'noSuchFolder', vehicleID)};
badCalls = {@(folder) fcn_CarMesh3D_recordFingerprints(folder, FigNum=-1), ...
    @(folder) fcn_CarMesh3D_recordFingerprints(folder, FlagFresh=true, FigNum=-1)};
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
    fcn_CarMesh3D_recordFingerprints('Z:\noSuchFolder\2009_Honda_Fit_Sport');

    %% FlagFresh is not true or false
    fcn_CarMesh3D_recordFingerprints(demoFolder, FlagFresh='yes');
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

%% fcn_INTERNAL_expected
function fingerprint = fcn_INTERNAL_expected(fileName, kind)
% The fingerprint a readable file must have by the rule fcn_CarMesh3D_main
% states, written out a second time (a restatement, not an independent
% source): a script by its text with the carriage
% returns taken out; a MAT file by each variable's name and the bytes of
% its values, in the order of the sorted names; the flips without who
% saved them and when
if strcmp(kind, 'text')
    text = fileread(fileName);
    text(text == char(13)) = [];
    fingerprint = fcn_CarMesh3D_fingerprint(text);
    return;
end
contents = load(fileName);
if strcmp(kind, 'flips')
    faceFlips = contents.faceFlips;
    if isfield(faceFlips, 'Who')
        faceFlips = rmfield(faceFlips, 'Who');
    end
    if isfield(faceFlips, 'SavedOn')
        faceFlips = rmfield(faceFlips, 'SavedOn');
    end
    contents.faceFlips = faceFlips;
end
names = sort(fieldnames(contents));
parts = {};
for ithName = 1:numel(names)
    parts{end+1} = names{ithName}; %#ok<AGROW>
    parts{end+1} = getByteStreamFromArray(contents.(names{ithName})); %#ok<AGROW>
end
fingerprint = fcn_CarMesh3D_fingerprint(parts);
end % Ends fcn_INTERNAL_expected

%% fcn_INTERNAL_callWhileLocked
function [fingerprints, info] = fcn_INTERNAL_callWhileLocked(fileName, folder)
% Calls the function on the folder while one file is held locked (Java's
% lock on the whole file, which on Windows stops every other read of its
% bytes). The lock is let go whatever happens. Nothing is written to the
% file: it is only held. Only ever a file of the test folder.
assert(contains(fileName, '_CarMesh3D_recordFingerprints') && startsWith(lower(fileName), lower(regexprep(tempdir, '[\\/]+$', ''))), ...
    'Not a file of the test folder: %s', fileName);
heldFile = java.io.RandomAccessFile(fileName, 'rw');
heldChannel = heldFile.getChannel();
heldLock = heldChannel.lock();
letGo = onCleanup(@() fcn_INTERNAL_letGo(heldLock, heldChannel, heldFile));
if nargout < 2
    fingerprints = fcn_CarMesh3D_recordFingerprints(folder);
else
    [fingerprints, info] = fcn_CarMesh3D_recordFingerprints(folder);
end
end % Ends fcn_INTERNAL_callWhileLocked

%% fcn_INTERNAL_letGo
function fcn_INTERNAL_letGo(heldLock, heldChannel, heldFile)
% Lets a Java file lock go, and closes its file
heldLock.release();
heldChannel.close();
heldFile.close();
end % Ends fcn_INTERNAL_letGo

%% fcn_INTERNAL_fileBytes
function bytes = fcn_INTERNAL_fileBytes(fileName)
% A file's bytes
fileID = fopen(fileName, 'r');
bytes = fread(fileID, Inf, '*uint8');
fclose(fileID);
end % Ends fcn_INTERNAL_fileBytes

%% fcn_INTERNAL_writeText
function fcn_INTERNAL_writeText(fileName, text)
% Writes text to a file exactly as given (no change of line endings)
fileID = fopen(fileName, 'w', 'n', 'UTF-8');
fwrite(fileID, unicode2native(text, 'UTF-8'));
fclose(fileID);
end % Ends fcn_INTERNAL_writeText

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
