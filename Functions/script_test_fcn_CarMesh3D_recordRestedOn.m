% script_test_fcn_CarMesh3D_recordRestedOn.m
% Tests fcn_CarMesh3D_recordRestedOn
% The reader and writer of the two small records of what something rested
% on when it was saved: checks\flipsRestedOn_<ID>.mat (what the face flips
% were saved against) and workingCopyStart_<ID>.mat (what a working copy
% started from); layer 1 of the process design. Everything is done on a
% demo copy of the Fit in a new folder under tempdir, never on a real
% vehicle's folder; the folder is left there and its path is printed.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_recordRestedOn
%   % * First write (drafted with Claude)
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_recordRestedOn
%   % * The 'stage1' kind (ruling RL69; drafted with Claude)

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
testRoot = [tempname '_CarMesh3D_recordRestedOn'];
mkdir(testRoot);
fprintf(1, 'The test folders are under: %s\n', testRoot);
demoFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=testRoot, FigNum=-1);
demoFolder = demoFiles.Folder;
realFolder = demoFiles.SourceFolder;
% (the copy is inside the test folder, and is not the vehicle's own folder)
assert(startsWith(lower(demoFolder), lower(char(java.io.File(testRoot).getCanonicalPath()))) && ~strcmpi(demoFolder, realFolder));
flipsShort = fullfile('checks', sprintf('flipsRestedOn_%s.mat', vehicleID));
startShort = sprintf('workingCopyStart_%s.mat', vehicleID);
flipsFile = fullfile(demoFolder, flipsShort);
startFile = fullfile(demoFolder, startShort);
flipsName = fullfile(vehicleID, flipsShort);   % (names inside testRoot)
startName = fullfile(vehicleID, startShort);
journalName = fullfile(vehicleID, sprintf('meshHistory_%s.csv', vehicleID));
fprintf(1, 'Reading every file of the real vehicle''s folder, to show at the end that none changed (a few seconds)...\n');
realBefore = fcn_INTERNAL_snapshot(realFolder);
infoFields = {'Exists', 'Readable', 'FlagWritten', 'Refused', 'FlagJournalWritten', 'File'};
% (the tests start from a folder with neither record. If the vehicle's
% folder has one, and so the copy, it is moved to a folder beside the
% copy, inside the test folder: nothing is deleted.)
setAsideFolder = fullfile(testRoot, 'setAside');
mkdir(setAsideFolder);
if isfile(flipsFile)
    movefile(flipsFile, fullfile(setAsideFolder, sprintf('flipsRestedOn_%s.mat', vehicleID)));
end
if isfile(startFile)
    movefile(startFile, fullfile(setAsideFolder, startShort));
end
assert(~isfile(flipsFile) && ~isfile(startFile));
fprintf(1, 'Records of the vehicle''s own that were set aside: %d\n', numel(dir(fullfile(setAsideFolder, '*.mat'))));

%% DEMO case: read a record that is not there yet
figNum = 10001;
titleString = sprintf('DEMO case: read a record that is not there yet');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% For automatic testing only: every file of the test folder, before
before = fcn_INTERNAL_snapshot(testRoot);

% folder: the vehicle's folder (here a demo copy of the Fit)
% kind: which record: 'flips' (what the face flips were saved against) or
% 'start' (what a working copy started from)
[record, info] = fcn_CarMesh3D_recordRestedOn(demoFolder, 'flips');

% Check variable types, sizes and values: no file, so no record
assert(isempty(record) && isnumeric(record));
assert(isstruct(info) && isscalar(info) && isequal(fieldnames(info)', infoFields));
assert(~info.Exists && ~info.Readable && ~info.FlagWritten && ~info.FlagJournalWritten && isempty(info.Refused));
assert(ischar(info.File) && endsWith(info.File, flipsShort) && ~isempty(regexp(info.File, '^([A-Za-z]:[\\/]|[\\/])', 'once')));
[startRecord, startInfo] = fcn_CarMesh3D_recordRestedOn(demoFolder, 'start');
assert(isempty(startRecord) && isnumeric(startRecord) && ~startInfo.Exists && ~startInfo.Readable && endsWith(startInfo.File, startShort));
% (reading made no file and no folder)
assert(isempty(fcn_INTERNAL_changedFiles(before, fcn_INTERNAL_snapshot(testRoot))));

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% DEMO case: record what the face flips were saved against
figNum = 10002;
titleString = sprintf('DEMO case: record what the face flips were saved against');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% For automatic testing only: the folder's fingerprints, the journal and
% every file of the test folder, before
fprintf(1, 'The fingerprints of the folder (the first call reads the meshes: a few seconds)...\n');
folderFingerprints = fcn_CarMesh3D_recordFingerprints(demoFolder);
journalBefore = fcn_CarMesh3D_recordJournal(demoFolder);
before = fcn_INTERNAL_snapshot(testRoot);

% Fingerprints: what the flips rested on, one fingerprint (text) per
% field; the field names are the caller's (here the labels' fingerprint
% stands in for the "covers" fingerprint)
% Who: who saved them
restedOn = struct('Covers', folderFingerprints.Labels, 'RawMesh', folderFingerprints.RawMesh);
[flipsRecord, flipsInfo] = fcn_CarMesh3D_recordRestedOn(demoFolder, 'flips', Fingerprints=restedOn, Who='TST');

% Check variable types and sizes
after = fcn_INTERNAL_snapshot(testRoot);
assert(isstruct(flipsRecord) && isscalar(flipsRecord) && isequal(fieldnames(flipsRecord)', {'Kind', 'Fingerprints', 'When', 'Who'}));
assert(isstruct(flipsInfo) && isequal(fieldnames(flipsInfo)', infoFields));
assert(~isempty(regexp(flipsRecord.When, '^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$', 'once')));

% Check variable values
assert(strcmp(flipsRecord.Kind, 'flips') && strcmp(flipsRecord.Who, 'TST'));
assert(isequal(flipsRecord.Fingerprints, restedOn) && isequal(fieldnames(flipsRecord.Fingerprints), fieldnames(restedOn)));
assert(flipsInfo.Exists && flipsInfo.Readable && flipsInfo.FlagWritten && flipsInfo.FlagJournalWritten && isempty(flipsInfo.Refused));
% (only the record and the journal changed, in the whole test folder; the
% other kind's file was not made)
changed = fcn_INTERNAL_changedFiles(before, after);
assert(isequal(changed, sort({flipsName, journalName})), 'changed: %s', strjoin(changed, ', '));
assert(~isfile(startFile));
% (the file holds the one variable, a structure)
fileVariables = whos('-file', flipsFile);
assert(isscalar(fileVariables) && strcmp(fileVariables.name, 'restedOn') && strcmp(fileVariables.class, 'struct'));
% (one journal line, by the same person)
journalAfter = fcn_CarMesh3D_recordJournal(demoFolder);
assert(height(journalAfter) == height(journalBefore) + 1 && isequal(journalAfter(1:end-1, :), journalBefore));
assert(journalAfter.Action(end) == "flips rested-on recorded" && journalAfter.Who(end) == "TST" ...
    && startsWith(journalAfter.Details(end), string(flipsShort) + ": (none) -> "));
% (the flips' own fingerprint did not change: the record is beside the
% flips, not inside them)
fingerprintsAfter = fcn_CarMesh3D_recordFingerprints(demoFolder);
assert(~isempty(folderFingerprints.Flips) && strcmp(fingerprintsAfter.Flips, folderFingerprints.Flips));
assert(isequal(fingerprintsAfter, folderFingerprints));   % (nor any other watched file's)

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: write then read back, for each kind; the two kinds do not touch each other's file
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: write and read back, both kinds\n', figNum);
[readBack, readInfo] = fcn_CarMesh3D_recordRestedOn(demoFolder, 'flips');
assert(isequal(readBack, flipsRecord));
assert(readInfo.Exists && readInfo.Readable && ~readInfo.FlagWritten && ~readInfo.FlagJournalWritten && isempty(readInfo.Refused));
% (the other kind: the library's fingerprints, as a working copy would
% record them; one of them empty, for a file that is missing)
startFingerprints = folderFingerprints;
startFingerprints.Mesh = '';
before = fcn_INTERNAL_snapshot(testRoot);
[startRecord, startInfo] = fcn_CarMesh3D_recordRestedOn(demoFolder, 'start', Fingerprints=startFingerprints);
after = fcn_INTERNAL_snapshot(testRoot);
assert(startInfo.FlagWritten && startInfo.FlagJournalWritten && startInfo.Exists && startInfo.Readable);
assert(strcmp(startRecord.Kind, 'start') && isequal(startRecord.Fingerprints, startFingerprints));
assert(ischar(startRecord.Fingerprints.Mesh) && isempty(startRecord.Fingerprints.Mesh));
assert(~isempty(startRecord.Who));   % (the computer's user name when none is given)
changed = fcn_INTERNAL_changedFiles(before, after);
assert(isequal(changed, sort({startName, journalName})), 'changed: %s', strjoin(changed, ', '));   % (the flips' record untouched)
journalNow = fcn_CarMesh3D_recordJournal(demoFolder);
assert(journalNow.Action(end) == "working copy start recorded");
% (each kind reads its own)
assert(isequal(fcn_CarMesh3D_recordRestedOn(demoFolder, 'start'), startRecord));
assert(isequal(fcn_CarMesh3D_recordRestedOn(demoFolder, 'flips'), flipsRecord));
% (the kind as a string works as text does)
assert(isequal(fcn_CarMesh3D_recordRestedOn(demoFolder, "start"), startRecord));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the same fingerprints again write nothing; changed fingerprints write, with one journal line
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: the same again; a change\n', figNum);
before = fcn_INTERNAL_snapshot(testRoot);
% (by another person, with the fields in another order: still the same
% fingerprints, so nothing is written and When and Who stay)
[sameRecord, sameInfo] = fcn_CarMesh3D_recordRestedOn(demoFolder, 'flips', ...
    Fingerprints=struct('RawMesh', restedOn.RawMesh, 'Covers', restedOn.Covers), Who='OTHER');
after = fcn_INTERNAL_snapshot(testRoot);
assert(isequal(sameRecord, flipsRecord));
assert(~sameInfo.FlagWritten && ~sameInfo.FlagJournalWritten && isempty(sameInfo.Refused) && sameInfo.Exists && sameInfo.Readable);
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));   % (no file at all: the record's bytes and the journal as they were)
% (the covers change: written, one journal line)
journalBefore = fcn_CarMesh3D_recordJournal(demoFolder);
changedRestedOn = restedOn;
changedRestedOn.Covers = repmat('cd', 1, 32);
[newRecord, newInfo] = fcn_CarMesh3D_recordRestedOn(demoFolder, 'flips', Fingerprints=changedRestedOn, Who='OTHER');
after2 = fcn_INTERNAL_snapshot(testRoot);
assert(newInfo.FlagWritten && newInfo.FlagJournalWritten);
assert(isequal(newRecord.Fingerprints, changedRestedOn) && strcmp(newRecord.Who, 'OTHER'));
changed = fcn_INTERNAL_changedFiles(after, after2);
assert(isequal(changed, sort({flipsName, journalName})), 'changed: %s', strjoin(changed, ', '));
journalAfter = fcn_CarMesh3D_recordJournal(demoFolder);
assert(height(journalAfter) == height(journalBefore) + 1 && isequal(journalAfter(1:end-1, :), journalBefore));
assert(journalAfter.Action(end) == "flips rested-on recorded" && journalAfter.Who(end) == "OTHER");
assert(~contains(journalAfter.Details(end), "(none)"));   % (a fingerprint before, and one after)
% (a field more is a change too)
moreRestedOn = changedRestedOn;
moreRestedOn.Extra = '';
[moreRecord, moreInfo] = fcn_CarMesh3D_recordRestedOn(demoFolder, 'flips', Fingerprints=moreRestedOn, Who='OTHER');
assert(moreInfo.FlagWritten && isequal(moreRecord.Fingerprints, moreRestedOn));
% (an empty text of another shape is the same empty text: nothing written)
moreAgain = moreRestedOn;
moreAgain.Extra = char(zeros(1, 0));
[~, againInfo] = fcn_CarMesh3D_recordRestedOn(demoFolder, 'flips', Fingerprints=moreAgain);
assert(~againInfo.FlagWritten && isempty(againInfo.Refused));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: fingerprints that are not a structure of text are refused, and nothing is written
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: refusals\n', figNum);
numberForText = restedOn;
numberForText.Covers = 7;
columnForRow = restedOn;
columnForRow.Covers = ('abc')';
stringForChar = restedOn;
stringForChar.Covers = "abc";
badFingerprints = {'not a structure', numberForText, [restedOn, restedOn], columnForRow, stringForChar, {restedOn}, 5};
kinds = {'flips', 'start'};
before = fcn_INTERNAL_snapshot(testRoot);
for ithBad = 1:numel(badFingerprints)
    for ithKind = 1:numel(kinds)
        recordNow = fcn_CarMesh3D_recordRestedOn(demoFolder, kinds{ithKind});
        [refusedRecord, refusedInfo] = fcn_CarMesh3D_recordRestedOn(demoFolder, kinds{ithKind}, Fingerprints=badFingerprints{ithBad});
        assert(~refusedInfo.FlagWritten && ~refusedInfo.FlagJournalWritten && ischar(refusedInfo.Refused) && ~isempty(refusedInfo.Refused), ...
            'Bad fingerprints %d were not refused', ithBad);
        assert(isequal(refusedRecord, recordNow));   % (the record as the file holds it)
        % (in fast mode too: this is the writer's own rule)
        [~, refusedInfo] = fcn_CarMesh3D_recordRestedOn(demoFolder, kinds{ithKind}, Fingerprints=badFingerprints{ithBad}, FigNum=-1);
        assert(~refusedInfo.FlagWritten && ~isempty(refusedInfo.Refused));
    end
end
after = fcn_INTERNAL_snapshot(testRoot);
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a file that cannot be read gives no record, and is not written over
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: a file that cannot be read\n', figNum);
junkFolder = fullfile(testRoot, 'junk', vehicleID);
mkdir(fullfile(junkFolder, 'checks'));
junkFile = fullfile(junkFolder, flipsShort);
fileID = fopen(junkFile, 'w');
fwrite(fileID, uint8([0 1 2 255 254 77 13 10 5]));
fclose(fileID);
[junkRecord, junkInfo] = fcn_CarMesh3D_recordRestedOn(junkFolder, 'flips');
assert(isempty(junkRecord) && isnumeric(junkRecord) && junkInfo.Exists && ~junkInfo.Readable);
before = fcn_INTERNAL_snapshot(testRoot);
[junkRecord, junkInfo] = fcn_CarMesh3D_recordRestedOn(junkFolder, 'flips', Fingerprints=restedOn);
after = fcn_INTERNAL_snapshot(testRoot);
assert(isempty(junkRecord) && ~junkInfo.FlagWritten && ~junkInfo.FlagJournalWritten && ~isempty(junkInfo.Refused) && junkInfo.Exists && ~junkInfo.Readable);
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));   % (the junk file as it was, and no journal made)
% (a MAT file with something else in it: the same)
otherFile = fullfile(junkFolder, startShort);
somethingElse = 1;
save(otherFile, 'somethingElse');
before = fcn_INTERNAL_snapshot(testRoot);
[otherRecord, otherInfo] = fcn_CarMesh3D_recordRestedOn(junkFolder, 'start', Fingerprints=restedOn);
after = fcn_INTERNAL_snapshot(testRoot);
assert(isempty(otherRecord) && otherInfo.Exists && ~otherInfo.Readable && ~otherInfo.FlagWritten && ~isempty(otherInfo.Refused));
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));
% (a record of the OTHER kind under this kind's name is not this kind's
% record: not readable, not written over)
wrongFolder = fullfile(testRoot, 'wrong', vehicleID);
mkdir(wrongFolder);
restedOnSaved = struct('Kind', 'flips', 'Fingerprints', restedOn, 'When', '2026-12-27 00:00:00', 'Who', 'TST');
fcn_INTERNAL_saveRecord(fullfile(wrongFolder, startShort), restedOnSaved);
[wrongRecord, wrongInfo] = fcn_CarMesh3D_recordRestedOn(wrongFolder, 'start', Fingerprints=restedOn);
assert(isempty(wrongRecord) && wrongInfo.Exists && ~wrongInfo.Readable && ~wrongInfo.FlagWritten && ~isempty(wrongInfo.Refused));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a first write into a folder with no checks folder and no journal
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: a first write into an empty folder\n', figNum);
emptyFolder = fullfile(testRoot, 'empty', vehicleID);
mkdir(emptyFolder);
before = fcn_INTERNAL_snapshot(testRoot);
[firstRecord, firstInfo] = fcn_CarMesh3D_recordRestedOn(emptyFolder, 'flips', Fingerprints=struct('Covers', ''));
after = fcn_INTERNAL_snapshot(testRoot);
assert(firstInfo.FlagWritten && firstInfo.FlagJournalWritten && isequal(firstRecord.Fingerprints, struct('Covers', '')));
changed = fcn_INTERNAL_changedFiles(before, after);
assert(isequal(changed, sort({fullfile('empty', flipsName), fullfile('empty', journalName)})), 'changed: %s', strjoin(changed, ', '));
% (a structure with no field at all is a record too: it rested on nothing)
[noneRecord, noneInfo] = fcn_CarMesh3D_recordRestedOn(emptyFolder, 'start', Fingerprints=struct());
assert(noneInfo.FlagWritten && isstruct(noneRecord.Fingerprints) && isempty(fieldnames(noneRecord.Fingerprints)));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a journal that cannot be written: the record is saved, and the flag says the line is missing
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: a journal that cannot be written\n', figNum);
% (a folder that has, where its journal file would be, a FOLDER of that
% name: MATLAB cannot write the file, with no other program needed)
lockedFolder = fullfile(testRoot, 'locked', vehicleID);
mkdir(fullfile(lockedFolder, sprintf('meshHistory_%s.csv', vehicleID)));
lastwarn('');
% (the warning's state is read, and its put-back made, BEFORE it is
% switched off: a failure in between cannot leave it off)
warningState = warning('query', 'CarMesh3D:journalNotWritten');
cleanupWarning = onCleanup(@() warning(warningState));
warning('off', 'CarMesh3D:journalNotWritten');
[lockedRecord, lockedInfo] = fcn_CarMesh3D_recordRestedOn(lockedFolder, 'flips', Fingerprints=restedOn);
[~, warningID] = lastwarn;
assert(strcmp(warningID, 'CarMesh3D:journalNotWritten'));
assert(lockedInfo.FlagWritten && ~lockedInfo.FlagJournalWritten && lockedInfo.Exists && lockedInfo.Readable);
assert(isstruct(lockedRecord) && isequal(lockedRecord.Fingerprints, restedOn));
clear cleanupWarning   % (the warning is put back on)
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a Who that is not one row of text is an error before anything is written
figNum = 20008;
fprintf(1,'Figure %.0f: TEST case: a bad Who\n', figNum);
whoFolder = fullfile(testRoot, 'who', vehicleID);
mkdir(whoFolder);
badWhos = {['ab'; 'cd'], 7, {'TST'}, ["a", "b"], ('ab')'};
before = fcn_INTERNAL_snapshot(testRoot);
for ithWho = 1:numel(badWhos)
    badCalls = {@() fcn_CarMesh3D_recordRestedOn(whoFolder, 'flips', Fingerprints=restedOn, Who=badWhos{ithWho}), ...
        @() fcn_CarMesh3D_recordRestedOn(whoFolder, 'flips', Fingerprints=restedOn, Who=badWhos{ithWho}, FigNum=-1), ...
        @() fcn_CarMesh3D_recordRestedOn(whoFolder, 'start', Who=badWhos{ithWho}, FigNum=-1)};
    for ithCall = 1:numel(badCalls)
        errorID = '';
        try
            badCalls{ithCall}();
        catch whoError
            errorID = whoError.identifier;
        end
        assert(strcmp(errorID, 'CarMesh3D:badInput'), 'Bad Who %d, call %d: no error, or another: "%s"', ithWho, ithCall, errorID);
    end
end
% (no record, no checks folder and no journal were made)
assert(isempty(fcn_INTERNAL_changedFiles(before, fcn_INTERNAL_snapshot(testRoot))));
whoListing = dir(whoFolder);
assert(all([whoListing.isdir]) && numel(whoListing) == 2);
% (so a good Who afterwards still writes the record AND its journal line)
[whoRecord, whoInfo] = fcn_CarMesh3D_recordRestedOn(whoFolder, 'flips', Fingerprints=restedOn, Who="TST");
assert(whoInfo.FlagWritten && whoInfo.FlagJournalWritten && strcmp(whoRecord.Who, 'TST'));
whoJournal = fcn_CarMesh3D_recordJournal(whoFolder);
assert(height(whoJournal) == 1 && whoJournal.Who(1) == "TST");
% (an empty Who is the computer's user name)
[emptyWhoRecord, emptyWhoInfo] = fcn_CarMesh3D_recordRestedOn(whoFolder, 'start', Fingerprints=restedOn, Who='');
assert(emptyWhoInfo.FlagWritten && ~isempty(emptyWhoRecord.Who));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a save that does not take is not counted as written
figNum = 20009;
fprintf(1,'Figure %.0f: TEST case: the save is read back\n', figNum);
% (a folder that has, where the record's file would be, a FOLDER of that
% name: MATLAB cannot save the file there, with no other program needed)
blockedFolder = fullfile(testRoot, 'blocked', vehicleID);
mkdir(fullfile(blockedFolder, flipsShort));
before = fcn_INTERNAL_snapshot(testRoot);
[blockedRecord, blockedInfo] = fcn_CarMesh3D_recordRestedOn(blockedFolder, 'flips', Fingerprints=restedOn, Who='TST');
assert(isempty(blockedRecord) && ~blockedInfo.FlagWritten && ~blockedInfo.FlagJournalWritten && ~isempty(blockedInfo.Refused));
assert(~blockedInfo.Exists && ~blockedInfo.Readable);
% (no file was made, and no journal line: nothing was saved)
assert(isempty(fcn_INTERNAL_changedFiles(before, fcn_INTERNAL_snapshot(testRoot))));
assert(~isfile(fullfile(blockedFolder, sprintf('meshHistory_%s.csv', vehicleID))));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a kind that is not known is an error, and nothing is written
figNum = 20007;
fprintf(1,'Figure %.0f: TEST case: an unknown kind\n', figNum);
badKinds = {'answers', '', 'Flips', 7, {'flips'}};
before = fcn_INTERNAL_snapshot(testRoot);
for ithKind = 1:numel(badKinds)
    badCalls = {@() fcn_CarMesh3D_recordRestedOn(demoFolder, badKinds{ithKind}), ...
        @() fcn_CarMesh3D_recordRestedOn(demoFolder, badKinds{ithKind}, Fingerprints=restedOn), ...
        @() fcn_CarMesh3D_recordRestedOn(demoFolder, badKinds{ithKind}, Fingerprints=restedOn, FigNum=-1)};
    for ithCall = 1:numel(badCalls)
        errorID = '';
        try
            badCalls{ithCall}();
        catch kindError
            errorID = kindError.identifier;
        end
        assert(strcmp(errorID, 'CarMesh3D:badInput'), 'Bad kind %d, call %d: no error, or another: "%s"', ithKind, ithCall, errorID);
    end
end
assert(isempty(fcn_INTERNAL_changedFiles(before, fcn_INTERNAL_snapshot(testRoot))));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the 'stage1' kind: what the stage-1 cache was made from
figNum = 20010;
fprintf(1,'Figure %.0f: TEST case: the stage1 record\n', figNum);
stageFolder = fullfile(testRoot, 'stage', vehicleID);
mkdir(stageFolder);
stageShort = fullfile('checks', sprintf('stage1RestedOn_%s.mat', vehicleID));
madeFrom = struct('Flips', repmat('a', 1, 64), 'RawMesh', repmat('b', 1, 64), 'Script', repmat('c', 1, 64), 'Parameters', repmat('d', 1, 64));
[noRecord, noInfo] = fcn_CarMesh3D_recordRestedOn(stageFolder, 'stage1');
assert(isempty(noRecord) && ~noInfo.Exists && endsWith(noInfo.File, stageShort));
[stageRecord, stageInfo] = fcn_CarMesh3D_recordRestedOn(stageFolder, 'stage1', Fingerprints=madeFrom, Who='TST');
assert(stageInfo.FlagWritten && stageInfo.FlagJournalWritten && strcmp(stageRecord.Kind, 'stage1') && isequal(stageRecord.Fingerprints, madeFrom));
assert(isfile(fullfile(stageFolder, stageShort)));
assert(isequal(fcn_CarMesh3D_recordRestedOn(stageFolder, 'stage1'), stageRecord));
stageJournal = fcn_CarMesh3D_recordJournal(stageFolder);
assert(height(stageJournal) == 1 && stageJournal.Action(end) == "stage-1 cache rested-on recorded" ...
    && startsWith(stageJournal.Details(end), string(stageShort) + ": (none) -> "));
% (the same again writes nothing; the other kinds are not touched)
before = fcn_INTERNAL_snapshot(testRoot);
[~, againStage] = fcn_CarMesh3D_recordRestedOn(stageFolder, 'stage1', Fingerprints=madeFrom);
assert(~againStage.FlagWritten && isempty(againStage.Refused));
assert(isempty(fcn_INTERNAL_changedFiles(before, fcn_INTERNAL_snapshot(testRoot))));
assert(isempty(fcn_CarMesh3D_recordRestedOn(stageFolder, 'flips')) && isempty(fcn_CarMesh3D_recordRestedOn(stageFolder, 'start')));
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
[fastRecord, fastInfo] = fcn_CarMesh3D_recordRestedOn(demoFolder, 'flips', FigNum=[]);
assert(isequal(fastRecord, moreRecord) && fastInfo.Exists && fastInfo.Readable && ~fastInfo.FlagWritten);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
[fastRecord2, fastInfo2] = fcn_CarMesh3D_recordRestedOn(demoFolder, 'flips', FigNum=-1);
assert(isequal(fastRecord2, fastRecord) && isequal(fastInfo2, fastInfo));
assert(isequal(fcn_CarMesh3D_recordRestedOn(demoFolder, 'start', FigNum=-1), startRecord));
% (a write in fast mode: written, and read back the same)
fastRestedOn = struct('Covers', repmat('ef', 1, 32));
[fastWritten, fastWriteInfo] = fcn_CarMesh3D_recordRestedOn(demoFolder, 'flips', Fingerprints=fastRestedOn, Who='TST', FigNum=-1);
assert(fastWriteInfo.FlagWritten && fastWriteInfo.FlagJournalWritten && isequal(fastWritten.Fingerprints, fastRestedOn));
assert(isequal(fcn_CarMesh3D_recordRestedOn(demoFolder, 'flips'), fastWritten));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Fast mode still checks the folder - NO FIGURE, FAST MODE
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode, a folder that is missing or empty is an error, and nothing is made\n',figNum);
% (a folder name with no path would be looked for under MATLAB's current
% folder, and a checks folder made there: nothing may appear there)
hereBefore = dir(pwd);
badFolders = {'', filesep, '2031_NoSuch_Vehicle_Anywhere', fullfile(testRoot, 'noSuchFolder', vehicleID)};
badCalls = {@(folder) fcn_CarMesh3D_recordRestedOn(folder, 'flips'), ...
    @(folder) fcn_CarMesh3D_recordRestedOn(folder, 'flips', FigNum=-1), ...
    @(folder) fcn_CarMesh3D_recordRestedOn(folder, 'flips', Fingerprints=restedOn, FigNum=-1), ...
    @(folder) fcn_CarMesh3D_recordRestedOn(folder, 'start', Fingerprints=restedOn, FigNum=-1)};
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
% (nothing new there that this function could have made: a folder named
% as the vehicle or "checks", or one of its files. Other new names are
% not counted: another person may be saving code in this folder while the
% test runs.)
hereAfter = dir(pwd);
newNames = setdiff({hereAfter.name}, {hereBefore.name});
madeHere = regexp(newNames, '^(checks$|2031_NoSuch|flipsRestedOn_|workingCopyStart_|meshHistory_)', 'once');
assert(all(cellfun(@isempty, madeHere)), 'Made in the current folder: %s', strjoin(newNames, ', '));
assert(~isfolder(fullfile(testRoot, 'noSuchFolder')));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Nothing left behind, and the real vehicle untouched
fprintf(1, 'Reading every file of the real vehicle''s folder again (a few seconds)...\n');
realAfter = fcn_INTERNAL_snapshot(realFolder);
assert(isempty(fcn_INTERNAL_changedFiles(realBefore, realAfter)), 'A file of the real vehicle changed.');
% (in the demo copy, only the two records and the journal are not as the
% vehicle's own: every other file is as it was copied)
changed = fcn_INTERNAL_changedFiles(realBefore, fcn_INTERNAL_snapshot(demoFolder));
assert(isequal(changed, sort({flipsShort, startShort, sprintf('meshHistory_%s.csv', vehicleID)})), 'changed in the copy: %s', strjoin(changed, ', '));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);
assert(numel(timerfindall) == numTimersBefore);
assert(isequal(path, pathBefore));
fprintf(1, 'Left in place (not removed): %s\n', testRoot);

%% BUG cases
% (none)

%% Fail conditions
if 1==0
    %% The folder does not exist
    fcn_CarMesh3D_recordRestedOn('Z:\noSuchFolder\2009_Honda_Fit_Sport', 'flips');

    %% A kind that is not known
    fcn_CarMesh3D_recordRestedOn(demoFolder, 'answers');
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

%% fcn_INTERNAL_saveRecord
function fcn_INTERNAL_saveRecord(fileName, restedOn) %#ok<INUSD>
% Saves a record under the variable name the file uses (restedOn), for
% the test of a record that is under the wrong kind's name
save(fileName, 'restedOn');
end % Ends fcn_INTERNAL_saveRecord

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
