% script_test_fcn_CarMesh3D_recordBuildInputs.m
% Tests fcn_CarMesh3D_recordBuildInputs
% The reader and writer of a vehicle's record of its last build,
% checks\buildInputs_<ID>.mat (layer 1 of the process design). The key
% test is equivalence with today's code: the same file serves the main
% window and this function. Everything is done on a demo copy of the Fit
% in a new folder under tempdir, never on a real vehicle's folder; the
% folder is left there and its path is printed.
%
% What "today's code" is here: the record's reader and writer today are
% local functions of the main window (fcn_CarMesh3D_main:
% fcn_INTERNAL_changedInputs, lines 1913 to 1938, and
% fcn_INTERNAL_writeBuildInputs, lines 2011 to 2017; line numbers of
% 2026-12-27) and cannot be called without opening it. So their lines
% are written out here, on the file's content read directly.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_recordBuildInputs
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
testRoot = [tempname '_CarMesh3D_recordBuildInputs'];
mkdir(testRoot);
fprintf(1, 'The test folders are under: %s\n', testRoot);
demoFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=testRoot, FigNum=-1);
demoFolder = demoFiles.Folder;
realFolder = demoFiles.SourceFolder;
% (the copy is inside the test folder, and is not the vehicle's own folder)
assert(startsWith(lower(demoFolder), lower(char(java.io.File(testRoot).getCanonicalPath()))) && ~strcmpi(demoFolder, realFolder));
recordFile = fullfile(demoFolder, 'checks', sprintf('buildInputs_%s.mat', vehicleID));
recordName = fullfile(vehicleID, 'checks', sprintf('buildInputs_%s.mat', vehicleID));   % (names inside testRoot)
journalName = fullfile(vehicleID, sprintf('meshHistory_%s.csv', vehicleID));
fprintf(1, 'Reading every file of the real vehicle''s folder, to show at the end that none changed (a few seconds)...\n');
realBefore = fcn_INTERNAL_snapshot(realFolder);
inputKinds = {'Labels', 'Flips', 'Script', 'Parameters', 'RawMesh'};
flagHadRecord = isfile(recordFile);
fprintf(1, 'The Fit''s folder has a build record already: %d\n', flagHadRecord);

%% DEMO case: read a vehicle's record of its last build
figNum = 10001;
titleString = sprintf('DEMO case: read a vehicle''s record of its last build');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% folder: the vehicle's folder (here a demo copy of the Fit)
buildRecord = fcn_CarMesh3D_recordBuildInputs(demoFolder);

% Check variable types, sizes and values: (a) what today's reader returns
% (fcn_CarMesh3D_main, lines 1914 to 1923, written out in the function
% at the end of this script)
assert(isequal(buildRecord, fcn_INTERNAL_todayReader(recordFile)));
if flagHadRecord
    assert(isstruct(buildRecord) && isscalar(buildRecord));
else
    assert(isempty(buildRecord) && isnumeric(buildRecord));   % (no record: empty)
end

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% DEMO case: write the record of a build
figNum = 10002;
titleString = sprintf('DEMO case: write the record of a build');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% For automatic testing only: every file of the test folder, before
fprintf(1, 'The fingerprints of the folder (the first call reads the meshes: a few seconds)...\n');
fingerprints = fcn_CarMesh3D_recordFingerprints(demoFolder);
journalBefore = fcn_CarMesh3D_recordJournal(demoFolder);
before = fcn_INTERNAL_snapshot(testRoot);

% Inputs: the fingerprints of what the build read, as
% fcn_CarMesh3D_recordFingerprints returns them
[writtenRecord, writeInfo] = fcn_CarMesh3D_recordBuildInputs(demoFolder, Inputs=fingerprints);

% (info: whether the record was written, and its journal line)
assert(isstruct(writeInfo) && isequal(fieldnames(writeInfo)', {'FlagWritten', 'FlagJournalWritten'}));
assert(writeInfo.FlagWritten && writeInfo.FlagJournalWritten);

% Check variable types and sizes: today's format, the five inputs in
% today's order and the time; the built mesh's fingerprint is not kept
after = fcn_INTERNAL_snapshot(testRoot);
assert(isstruct(writtenRecord) && isscalar(writtenRecord));
assert(isequal(fieldnames(writtenRecord)', [inputKinds, {'BuiltAt'}]));
assert(~isempty(regexp(writtenRecord.BuiltAt, '^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$', 'once')));

% Check variable values
for ithKind = 1:numel(inputKinds)
    assert(strcmp(writtenRecord.(inputKinds{ithKind}), fingerprints.(inputKinds{ithKind})));
end
% (only the record and the journal changed, in the whole test folder)
changed = fcn_INTERNAL_changedFiles(before, after);
assert(isequal(changed, sort({recordName, journalName})), 'changed: %s', strjoin(changed, ', '));
% (the file is in today's format: the one variable, a structure)
fileVariables = whos('-file', recordFile);
assert(isscalar(fileVariables) && strcmp(fileVariables.name, 'buildInputs') && strcmp(fileVariables.class, 'struct'));
% (one journal line)
journalAfter = fcn_CarMesh3D_recordJournal(demoFolder);
assert(height(journalAfter) == height(journalBefore) + 1 && isequal(journalAfter(1:end-1, :), journalBefore));
assert(journalAfter.Action(end) == "build inputs recorded" ...
    && startsWith(journalAfter.Details(end), string(fullfile('checks', sprintf('buildInputs_%s.mat', vehicleID))) + ": "));

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: (b, c) today's reader reads the new writer's file, and finds the build current
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: the new writer against today''s reader\n', figNum);
% (c) write then read returns the same data
readBack = fcn_CarMesh3D_recordBuildInputs(demoFolder);
assert(isequal(readBack, writtenRecord));
% (b) today's reader returns the same record ...
recordToday = fcn_INTERNAL_todayReader(recordFile);
assert(isequal(recordToday, writtenRecord));
% ... and today's comparison (fcn_CarMesh3D_main, lines 1934 to 1938)
% finds no input changed since the build
assert(isempty(fcn_INTERNAL_todayChanged(recordToday, fingerprints, inputKinds)));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: (b) the new reader reads today's writer's file
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: today''s writer against the new reader\n', figNum);
% (today's writer, fcn_CarMesh3D_main lines 2011 to 2017, in a second
% folder: the five fingerprints, the time, the checks folder made, saved)
twinFolder = fullfile(testRoot, 'twin', vehicleID);
mkdir(twinFolder);
buildInputs = struct('Labels', fingerprints.Labels, 'Flips', fingerprints.Flips, 'Script', fingerprints.Script, ...
    'Parameters', fingerprints.Parameters, 'RawMesh', fingerprints.RawMesh);
buildInputs.BuiltAt = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));
checksFolder = fullfile(twinFolder, 'checks');
if ~isfolder(checksFolder)
    mkdir(checksFolder);
end
save(fullfile(checksFolder, sprintf('buildInputs_%s.mat', vehicleID)), 'buildInputs');   % (today's writer)
twinRecord = fcn_CarMesh3D_recordBuildInputs(twinFolder);
assert(isequal(twinRecord, buildInputs));
% (the two writers' records are the same but for the time)
assert(isequal(rmfield(twinRecord, 'BuiltAt'), rmfield(writtenRecord, 'BuiltAt')));
assert(isequal(fieldnames(twinRecord), fieldnames(writtenRecord)));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a write that changes nothing is skipped; a changed input is written, and today's comparison names it
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: the same inputs again; a changed input\n', figNum);
before = fcn_INTERNAL_snapshot(testRoot);
[sameRecord, sameInfo] = fcn_CarMesh3D_recordBuildInputs(demoFolder, Inputs=fingerprints);
after = fcn_INTERNAL_snapshot(testRoot);
assert(isequal(sameRecord, writtenRecord));   % (the time it was built stays too)
assert(~sameInfo.FlagWritten && ~sameInfo.FlagJournalWritten);
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));   % (no file at all, the journal included)
% (the labels change after the build: today's comparison, on the record
% as the new reader returns it, says so)
changedFingerprints = fingerprints;
changedFingerprints.Labels = repmat('cd', 1, 32);
assert(isequal(fcn_INTERNAL_todayChanged(fcn_CarMesh3D_recordBuildInputs(demoFolder), changedFingerprints, inputKinds), {'Labels'}));
% (a build with the changed labels: the record is written again)
before = fcn_INTERNAL_snapshot(testRoot);
newRecord = fcn_CarMesh3D_recordBuildInputs(demoFolder, Inputs=rmfield(changedFingerprints, 'Mesh'));
after = fcn_INTERNAL_snapshot(testRoot);
assert(strcmp(newRecord.Labels, changedFingerprints.Labels) && isequal(rmfield(newRecord, {'Labels', 'BuiltAt'}), rmfield(writtenRecord, {'Labels', 'BuiltAt'})));
changed = fcn_INTERNAL_changedFiles(before, after);
assert(isequal(changed, sort({recordName, journalName})), 'changed: %s', strjoin(changed, ', '));
assert(isempty(fcn_INTERNAL_todayChanged(fcn_INTERNAL_todayReader(recordFile), changedFingerprints, inputKinds)));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: inputs that are not five fingerprints are an error, and nothing is written
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: wrong inputs\n', figNum);
numberForText = fingerprints;
numberForText.Script = 7;
badInputs = {rmfield(fingerprints, 'RawMesh'), 'not a structure', numberForText};
before = fcn_INTERNAL_snapshot(testRoot);
for ithBad = 1:numel(badInputs)
    errorID = '';
    try
        fcn_CarMesh3D_recordBuildInputs(demoFolder, Inputs=badInputs{ithBad});
    catch badError
        errorID = badError.identifier;
    end
    assert(strcmp(errorID, 'CarMesh3D:badInput'), 'Wrong inputs %d gave no error (or another): "%s"', ithBad, errorID);
    % (in fast mode too: this is the writer's own rule)
    errorID = '';
    try
        fcn_CarMesh3D_recordBuildInputs(demoFolder, Inputs=badInputs{ithBad}, FigNum=-1);
    catch badError
        errorID = badError.identifier;
    end
    assert(strcmp(errorID, 'CarMesh3D:badInput'));
end
after = fcn_INTERNAL_snapshot(testRoot);
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a journal that cannot be written: the record is saved, and the flag says the line is missing
figNum = 20007;
fprintf(1,'Figure %.0f: TEST case: a journal that cannot be written\n', figNum);
% (a folder that has, where its journal file would be, a FOLDER of that
% name: MATLAB cannot write the file, with no other program needed)
lockedFolder = fullfile(testRoot, 'locked', vehicleID);
mkdir(fullfile(lockedFolder, sprintf('meshHistory_%s.csv', vehicleID)));
lastwarn('');
warningState = warning('off', 'CarMesh3D:journalNotWritten');
cleanupWarning = onCleanup(@() warning(warningState));
[lockedRecord, lockedInfo] = fcn_CarMesh3D_recordBuildInputs(lockedFolder, Inputs=fingerprints);
[~, warningID] = lastwarn;
% (no error; the warning comes only from the failed write of the journal)
assert(strcmp(warningID, 'CarMesh3D:journalNotWritten'));
assert(lockedInfo.FlagWritten && ~lockedInfo.FlagJournalWritten);
assert(isstruct(lockedRecord) && isequal(rmfield(lockedRecord, 'BuiltAt'), rmfield(writtenRecord, 'BuiltAt')));
% (the same inputs again: skipped, as nothing changed, so the line is not
% added by trying again; the caller has the flag of the first call)
lastwarn('');
[~, againInfo] = fcn_CarMesh3D_recordBuildInputs(lockedFolder, Inputs=fingerprints);
[~, warningID] = lastwarn;
assert(~againInfo.FlagWritten && ~againInfo.FlagJournalWritten && isempty(warningID));
clear cleanupWarning   % (the warning is put back on)
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: (d) a missing file, and a first write into a folder with no checks folder and no journal
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: a missing file\n', figNum);
emptyFolder = fullfile(testRoot, 'empty', vehicleID);
mkdir(emptyFolder);
noRecord = fcn_CarMesh3D_recordBuildInputs(emptyFolder);
assert(isempty(noRecord) && isnumeric(noRecord));
assert(isequal(noRecord, fcn_INTERNAL_todayReader(fullfile(emptyFolder, 'checks', sprintf('buildInputs_%s.mat', vehicleID)))));
emptyListing = dir(emptyFolder);
assert(all([emptyListing.isdir]) && ~isfolder(fullfile(emptyFolder, 'checks')));   % (reading made no file and no folder)
% (a folder with no watched file: five empty fingerprints, recorded)
emptyFingerprints = fcn_CarMesh3D_recordFingerprints(emptyFolder);
before = fcn_INTERNAL_snapshot(testRoot);
firstRecord = fcn_CarMesh3D_recordBuildInputs(emptyFolder, Inputs=emptyFingerprints);
after = fcn_INTERNAL_snapshot(testRoot);
assert(isstruct(firstRecord) && all(cellfun(@(kind) ischar(firstRecord.(kind)) && isempty(firstRecord.(kind)), inputKinds)));
changed = fcn_INTERNAL_changedFiles(before, after);
assert(isequal(changed, sort({fullfile('empty', recordName), fullfile('empty', journalName)})), 'changed: %s', strjoin(changed, ', '));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: (d) a file that cannot be read counts as no record
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: a file that cannot be read\n', figNum);
junkFolder = fullfile(testRoot, 'junk', vehicleID);
mkdir(fullfile(junkFolder, 'checks'));
junkFile = fullfile(junkFolder, 'checks', sprintf('buildInputs_%s.mat', vehicleID));
fileID = fopen(junkFile, 'w');
fwrite(fileID, uint8([0 1 2 255 254 77 13 10 5]));
fclose(fileID);
junkRecord = fcn_CarMesh3D_recordBuildInputs(junkFolder);
assert(isempty(junkRecord) && isnumeric(junkRecord));
assert(isequal(junkRecord, fcn_INTERNAL_todayReader(junkFile)));   % (as today's reader: an unreadable record counts as none)
% (a MAT file with no record in it: none either, as today)
otherFolder = fullfile(testRoot, 'other', vehicleID);
mkdir(fullfile(otherFolder, 'checks'));
otherFile = fullfile(otherFolder, 'checks', sprintf('buildInputs_%s.mat', vehicleID));
somethingElse = 1;
save(otherFile, 'somethingElse');
otherRecord = fcn_CarMesh3D_recordBuildInputs(otherFolder);
assert(isempty(otherRecord) && isequal(otherRecord, fcn_INTERNAL_todayReader(otherFile)));
% (the record is made by the build, not by a person: a new build's record
% replaces a file that cannot be read)
junkWritten = fcn_CarMesh3D_recordBuildInputs(junkFolder, Inputs=fingerprints);
assert(isstruct(junkWritten) && isequal(rmfield(junkWritten, 'BuiltAt'), rmfield(writtenRecord, 'BuiltAt')));
assert(isequal(fcn_INTERNAL_todayReader(junkFile), junkWritten));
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
fastRecord = fcn_CarMesh3D_recordBuildInputs(demoFolder, FigNum=[]);
assert(isequal(fastRecord, newRecord));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
fastRecord = fcn_CarMesh3D_recordBuildInputs(demoFolder, FigNum=-1);
assert(isequal(fastRecord, newRecord));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Fast mode still checks the folder - NO FIGURE, FAST MODE
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode, a folder that is missing or empty is an error, and nothing is made\n',figNum);
% (a folder name with no path would be looked for under MATLAB's current
% folder, and a checks folder made there: nothing may appear there)
hereBefore = dir(pwd);
badFolders = {'', filesep, '2031_NoSuch_Vehicle_Anywhere', fullfile(testRoot, 'noSuchFolder', vehicleID)};
badCalls = {@(folder) fcn_CarMesh3D_recordBuildInputs(folder, FigNum=-1), ...
    @(folder) fcn_CarMesh3D_recordBuildInputs(folder, Inputs=fingerprints, FigNum=-1)};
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
    fcn_CarMesh3D_recordBuildInputs('Z:\noSuchFolder\2009_Honda_Fit_Sport');

    %% Inputs with a fingerprint missing
    fcn_CarMesh3D_recordBuildInputs(demoFolder, Inputs=struct('Labels', ''));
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

%% fcn_INTERNAL_todayReader
function record = fcn_INTERNAL_todayReader(recordFile)
% Today's reader of the record: the lines of fcn_CarMesh3D_main,
% fcn_INTERNAL_changedInputs (1914 to 1923), as they are there
record = [];
if isfile(recordFile)
    try
        saved = load(recordFile, 'buildInputs');
        record = saved.buildInputs;
    catch
        record = [];   % (an unreadable record counts as none)
    end
end
end % Ends fcn_INTERNAL_todayReader

%% fcn_INTERNAL_todayChanged
function changedKinds = fcn_INTERNAL_todayChanged(record, nowInputs, kinds)
% Today's comparison of the record with the inputs as they are now: the
% loop of fcn_CarMesh3D_main, fcn_INTERNAL_changedInputs (1934 to 1938),
% returning the kinds that changed in place of their words
changedKinds = {};
for ith_kind = 1:numel(kinds)
    if ~isfield(record, kinds{ith_kind}) || ~strcmp(nowInputs.(kinds{ith_kind}), record.(kinds{ith_kind}))
        changedKinds{end+1} = kinds{ith_kind}; %#ok<AGROW>
    end
end
end % Ends fcn_INTERNAL_todayChanged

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
