% script_test_fcn_CarMesh3D_processHealth.m
% Tests fcn_CarMesh3D_processHealth
% The folder-health check of a vehicle's folder (layer 3 of the process
% design, decision D022): a notice, ON02, for each watched edit file that
% was changed with no line in the journal. The tests show: no notice when
% the journal agrees with the files; none after a save through the
% layer-1 writer (which writes its journal line); one, for that file
% only, after the same file is changed behind the journal's back; none
% for a folder with no journal; nothing is written; and nothing of the
% journal but the two fingerprints is in any output. Everything is done
% on demo copies of the Fit in a new folder under tempdir, never on a
% real vehicle's folder; the folder is left there and its path is
% printed.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processHealth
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
testRoot = [tempname '_CarMesh3D_processHealth'];
mkdir(testRoot);
fprintf(1, 'The test folders are under: %s\n', testRoot);
fprintf(1, 'Making two demo copies of the vehicle (a few seconds)...\n');
demoFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=testRoot, FigNum=-1);
demoFolder = demoFiles.Folder;
realFolder = demoFiles.SourceFolder;
secondFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=fullfile(testRoot, 'noJournal'), FigNum=-1);
secondFolder = secondFiles.Folder;
% (the copies are inside the test folder, and are not the vehicle's own folder)
canonicalRoot = lower(char(java.io.File(testRoot).getCanonicalPath()));
assert(startsWith(lower(demoFolder), canonicalRoot) && ~strcmpi(demoFolder, realFolder));
assert(startsWith(lower(secondFolder), canonicalRoot) && ~strcmpi(secondFolder, realFolder) && ~strcmpi(secondFolder, demoFolder));
fprintf(1, 'Reading every file of the real vehicle''s folder, to show at the end that none changed (a few seconds)...\n');
realBefore = fcn_INTERNAL_snapshot(realFolder);
asideFolder = fullfile(testRoot, 'movedAside');   % (files moved out of a copy go here: nothing is deleted)
mkdir(asideFolder);
labelsName = sprintf('labelEdits_%s.mat', vehicleID);
flipsName = sprintf('faceFlips_%s.mat', vehicleID);
journalName = sprintf('meshHistory_%s.csv', vehicleID);
noticeFields = {'Code', 'Text', 'Evidence', 'Repair', 'FlagAsks', 'Steps', 'File', 'FingerprintNow', 'FingerprintInJournal'};
infoFields = {'FlagJournalExists', 'FlagJournalReadable', 'NumLines', 'FilesChecked', 'FilesNotComparable'};
tables = fcn_CarMesh3D_processSteps;
repairRow = tables.Repairs(strcmp({tables.Repairs.Code}, 'ON02'));

%% DEMO case: the notices of a vehicle's folder
figNum = 10001;
titleString = sprintf('DEMO case: the notices of a vehicle''s folder');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% folder: the vehicle's folder (here a demo copy of the Fit)
[notices, info] = fcn_CarMesh3D_processHealth(demoFolder);

% Check variable types and sizes
assert(isstruct(notices) && isrow(notices) || isequal(size(notices), [1 0]));
assert(isequal(fieldnames(notices)', noticeFields));
assert(isstruct(info) && isscalar(info) && isequal(fieldnames(info)', infoFields));
assert(islogical(info.FlagJournalExists) && islogical(info.FlagJournalReadable) && isnumeric(info.NumLines) && iscellstr(info.FilesChecked));
assert(iscellstr(info.FilesNotComparable) && size(info.FilesNotComparable, 2) == 2);

% Check variable values: the copy has a journal, written by today's
% windows: none of its lines carries a fingerprint for an edit file
% (worked out here by itself). So neither file can be compared: no
% notice, and both are named, with the reason.
journalAtStart = fcn_CarMesh3D_recordJournal(demoFolder);
fingerprintsAtStart = fcn_CarMesh3D_recordFingerprints(demoFolder);
assert(info.FlagJournalExists && info.FlagJournalReadable && info.NumLines == height(journalAtStart) && info.NumLines > 0);
assert(~fcn_INTERNAL_lastAfter(journalAtStart, labelsName) && ~fcn_INTERNAL_lastAfter(journalAtStart, flipsName), ...
    'The Fit''s journal now has a line with a fingerprint: this test expects none.');
assert(any(journalAtStart.Action == "label edits saved"));   % (lines of the old form are there)
assert(isequal(size(notices), [1 0]), 'A file that cannot be compared gave a notice: %s', strjoin({notices.File}, ', '));
assert(isequal(size(info.FilesChecked), [1 0]));
assert(isequal(info.FilesNotComparable(:, 1)', {labelsName, flipsName}));
assert(all(contains(info.FilesNotComparable(:, 2), 'no line with a fingerprint')));
fprintf(1, 'A fresh copy of the Fit: %d journal line(s), %d notice(s), %d file(s) not comparable\n', info.NumLines, numel(notices), size(info.FilesNotComparable, 1));

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a line with a fingerprint makes a file comparable; a later line of the old form does not hide it
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: a journal that agrees with the files\n', figNum);
% (for automatic testing only: one line per file, written by the
% journal's own layer-1 writer with the file and its fingerprint now.
% This is the line the repair of ON02 adds. The old-form lines of the
% Fit's journal come before it.)
namesAndKinds = {labelsName, 'Labels'; flipsName, 'Flips'};
for ithFile = 1:size(namesAndKinds, 1)
    [~, lineInfo] = fcn_CarMesh3D_recordJournal(demoFolder, Action='noted by the test: this file was not in the journal', ...
        File=namesAndKinds{ithFile, 1}, Before='', After=fingerprintsAtStart.(namesAndKinds{ithFile, 2}), Who='theTest');
    assert(lineInfo.FlagWritten);
end
[agreeNotices, agreeInfo] = fcn_CarMesh3D_processHealth(demoFolder);
assert(isequal(size(agreeNotices), [1 0]) && isequal(fieldnames(agreeNotices)', noticeFields));
assert(agreeInfo.NumLines == info.NumLines + 2 && isequal(agreeInfo.FilesChecked, {labelsName, flipsName}));
assert(isequal(size(agreeInfo.FilesNotComparable), [0 2]));
% (a line of the old form after it, with no fingerprint: the line with
% the fingerprint is still the one used, and the journal still agrees)
[~, lineInfo] = fcn_CarMesh3D_recordJournal(demoFolder, Action='label edits saved', Who='theTest');
assert(lineInfo.FlagWritten);
[oldFormNotices, oldFormInfo] = fcn_CarMesh3D_processHealth(demoFolder);
assert(isempty(oldFormNotices) && oldFormInfo.NumLines == agreeInfo.NumLines + 1);
assert(isequal(oldFormInfo.FilesChecked, {labelsName, flipsName}) && isempty(oldFormInfo.FilesNotComparable));
% (an old-form line, then a line with a fingerprint that is NOT the
% file's: the fingerprinted one is used, so the flips give a notice;
% a line with the right fingerprint after it clears it)
otherFingerprint = repmat('ab', 1, 32);
[~, lineInfo] = fcn_CarMesh3D_recordJournal(demoFolder, Action='noted by the test: another content', File=flipsName, ...
    Before=fingerprintsAtStart.Flips, After=otherFingerprint, Who='theTest');
assert(lineInfo.FlagWritten);
flipsNotices = fcn_CarMesh3D_processHealth(demoFolder);
assert(isscalar(flipsNotices) && strcmp(flipsNotices.File, flipsName) && strcmp(flipsNotices.FingerprintInJournal, otherFingerprint) ...
    && strcmp(flipsNotices.FingerprintNow, fingerprintsAtStart.Flips) && isequal(flipsNotices.Steps, 2));
fcn_INTERNAL_checkNotice(flipsNotices, repairRow, tables);
[~, lineInfo] = fcn_CarMesh3D_recordJournal(demoFolder, Action='noted by the test: back again', File=flipsName, ...
    Before=otherFingerprint, After=fingerprintsAtStart.Flips, Who='theTest');
assert(lineInfo.FlagWritten);
[backNotices, agreeInfo] = fcn_CarMesh3D_processHealth(demoFolder);
assert(isempty(backNotices));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: label edits saved through the layer-1 writer give no notice
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: a save through fcn_CarMesh3D_recordLabelEdits\n', figNum);
editsAtStart = fcn_CarMesh3D_recordLabelEdits(demoFolder);
assert(numel(editsAtStart) >= 3, 'The Fit has too few label edits for this test.');
% (the last edit is left out: a real change, saved by the writer, which
% adds its journal line)
[~, writeInfo] = fcn_CarMesh3D_recordLabelEdits(demoFolder, Edits=editsAtStart(1:end-1), Who='theTest');
assert(writeInfo.FlagWritten && writeInfo.FlagJournalWritten && ~strcmp(writeInfo.Fingerprint, fingerprintsAtStart.Labels));
[writerNotices, writerInfo] = fcn_CarMesh3D_processHealth(demoFolder);
assert(isempty(writerNotices), 'A save through the writer gave a notice: %s', strjoin({writerNotices.File}, ', '));
assert(writerInfo.NumLines == agreeInfo.NumLines + 1);
fingerprintByWriter = writeInfo.Fingerprint;
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the same file changed behind the journal's back gives ON02, for that file only
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: a file changed with no journal line\n', figNum);
% (load, change, save directly in the demo copy: no writer, no line)
editsFile = fullfile(demoFolder, labelsName);
saved = load(editsFile, 'labelEditsAfterSimplify');
labelEditsAfterSimplify = saved.labelEditsAfterSimplify(1:end-1);
save(editsFile, 'labelEditsAfterSimplify');
fingerprintsOutside = fcn_CarMesh3D_recordFingerprints(demoFolder);
assert(~strcmp(fingerprintsOutside.Labels, fingerprintByWriter) && strcmp(fingerprintsOutside.Flips, fingerprintsAtStart.Flips));
before = fcn_INTERNAL_snapshot(testRoot);
[outsideNotices, outsideInfo] = fcn_CarMesh3D_processHealth(demoFolder);
after = fcn_INTERNAL_snapshot(testRoot);
% (the function wrote nothing, anywhere in the test folder)
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));
assert(isscalar(outsideNotices), '%d notices; one was expected', numel(outsideNotices));
fcn_INTERNAL_checkNotice(outsideNotices, repairRow, tables);
assert(strcmp(outsideNotices.Code, 'ON02') && strcmp(outsideNotices.File, labelsName));
assert(strcmp(outsideNotices.FingerprintNow, fingerprintsOutside.Labels));
assert(strcmp(outsideNotices.FingerprintInJournal, fingerprintByWriter));
% (the label edits belong to steps 1 and 4 in the steps table)
assert(isequal(outsideNotices.Steps, [1 4]));
assert(outsideInfo.NumLines == writerInfo.NumLines);
% (the same folder gives the same notices again)
[againNotices, againInfo] = fcn_CarMesh3D_processHealth(demoFolder);
assert(isequal(againNotices, outsideNotices) && isequal(againInfo, outsideInfo));

% Nothing of the journal is in any output but the two fingerprints: no
% time, no name, no action, no whole Details, and no "before" fingerprint
printed = evalc('fcn_CarMesh3D_processHealth(demoFolder, FigNum=20003);');
assert(contains(printed, 'ON02') && contains(printed, labelsName));
allOutput = [jsonencode(outsideNotices), jsonencode(outsideInfo), printed];
journalNow = fcn_CarMesh3D_recordJournal(demoFolder);
allowedText = {outsideNotices.FingerprintNow, outsideNotices.FingerprintInJournal};
for ithLine = 1:height(journalNow)
    for column = {'Time', 'Who', 'Action', 'Details'}
        oneValue = char(journalNow.(column{1})(ithLine));
        if numel(oneValue) >= 3
            assert(~contains(allOutput, oneValue), 'The journal''s %s of line %d is in the output: %s', column{1}, ithLine, oneValue);
        end
    end
    % (every fingerprint of the line, 64 letters and digits, but the two allowed)
    lineFingerprints = regexp(char(journalNow.Details(ithLine)), '[0-9a-f]{64}', 'match');
    lineFingerprints = setdiff(lineFingerprints, allowedText);
    for ithFingerprint = 1:numel(lineFingerprints)
        assert(~contains(allOutput, lineFingerprints{ithFingerprint}), 'A fingerprint of journal line %d is in the output.', ithLine);
    end
end
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a watched file that is gone gives a notice; a journal line that says so clears it
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: a file moved away with no journal line\n', figNum);
movefile(editsFile, fullfile(asideFolder, labelsName));
goneNotices = fcn_CarMesh3D_processHealth(demoFolder);
assert(isscalar(goneNotices) && strcmp(goneNotices.File, labelsName));
assert(isempty(goneNotices.FingerprintNow) && ischar(goneNotices.FingerprintNow) && strcmp(goneNotices.FingerprintInJournal, fingerprintByWriter));
fcn_INTERNAL_checkNotice(goneNotices, repairRow, tables);
% (a line that says "no file" after: the journal agrees again)
[~, lineInfo] = fcn_CarMesh3D_recordJournal(demoFolder, Action='noted by the test: this file is gone', File=labelsName, ...
    Before=fingerprintByWriter, After='', Who='theTest');
assert(lineInfo.FlagWritten);
assert(isempty(fcn_CarMesh3D_processHealth(demoFolder)));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a folder with no journal gives no notice, whatever its files hold
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: no journal\n', figNum);
% (the second copy's journal is moved out of it, inside the test folder)
if isfile(fullfile(secondFolder, journalName))
    movefile(fullfile(secondFolder, journalName), fullfile(asideFolder, journalName));
end
[noJournalNotices, noJournalInfo] = fcn_CarMesh3D_processHealth(secondFolder);
assert(isequal(size(noJournalNotices), [1 0]) && isequal(fieldnames(noJournalNotices)', noticeFields));
assert(~noJournalInfo.FlagJournalExists && ~noJournalInfo.FlagJournalReadable && noJournalInfo.NumLines == 0);
assert(isequal(size(noJournalInfo.FilesChecked), [1 0]) && iscell(noJournalInfo.FilesChecked));
% (the edit files are there all the same)
secondFingerprints = fcn_CarMesh3D_recordFingerprints(secondFolder);
assert(~isempty(secondFingerprints.Labels) && ~isempty(secondFingerprints.Flips));
% (a folder with no file at all: none either)
emptyFolder = fullfile(testRoot, 'empty', vehicleID);
mkdir(emptyFolder);
[emptyNotices, emptyInfo] = fcn_CarMesh3D_processHealth(emptyFolder);
assert(isempty(emptyNotices) && ~emptyInfo.FlagJournalExists);
emptyListing = dir(emptyFolder);
assert(all([emptyListing.isdir]));   % (the check made no file there)
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

assert(isequal(size(noJournalInfo.FilesNotComparable), [0 2]) && isequal(size(emptyInfo.FilesNotComparable), [0 2]));

%% TEST case: a journal that starts now: the file with a line is compared, the other cannot be
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: a journal that starts now\n', figNum);
% (the label edits are saved by the writer: the journal starts with that
% line. The flips have no line with a fingerprint: they cannot be
% compared, which is no notice. Then the labels are changed with no
% line: a notice for the labels, and still none for the flips.)
secondEdits = fcn_CarMesh3D_recordLabelEdits(secondFolder);
[~, secondWrite] = fcn_CarMesh3D_recordLabelEdits(secondFolder, Edits=secondEdits(1:end-1), Who='theTest');
assert(secondWrite.FlagWritten && secondWrite.FlagJournalWritten);
[quietNotices, quietInfo] = fcn_CarMesh3D_processHealth(secondFolder);
assert(quietInfo.FlagJournalExists && quietInfo.FlagJournalReadable && quietInfo.NumLines == 1);
assert(isempty(quietNotices) && isequal(quietInfo.FilesChecked, {labelsName}) && isequal(quietInfo.FilesNotComparable(:, 1)', {flipsName}));
saved = load(fullfile(secondFolder, labelsName), 'labelEditsAfterSimplify');
labelEditsAfterSimplify = saved.labelEditsAfterSimplify(1:end-1);
save(fullfile(secondFolder, labelsName), 'labelEditsAfterSimplify');
[startNotices, startInfo] = fcn_CarMesh3D_processHealth(secondFolder);
assert(isscalar(startNotices) && strcmp(startNotices.File, labelsName) && strcmp(startNotices.FingerprintInJournal, secondWrite.Fingerprint));
assert(isequal(startNotices.Steps, [1 4]) && isequal(startInfo.FilesNotComparable(:, 1)', {flipsName}));
fcn_INTERNAL_checkNotice(startNotices, repairRow, tables);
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
[fastNotices, fastInfo] = fcn_CarMesh3D_processHealth(secondFolder, FigNum=[]);
assert(isequal(fastNotices, startNotices) && isequal(fastInfo, startInfo));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
[fastNotices, fastInfo] = fcn_CarMesh3D_processHealth(secondFolder, FigNum=-1);
assert(isequal(fastNotices, startNotices) && isequal(fastInfo, startInfo));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Fast mode still checks the folder - NO FIGURE, FAST MODE
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode, a folder that is missing is an error\n',figNum);
badFolders = {'', fullfile(testRoot, 'noSuchFolder', vehicleID)};
for ithFolder = 1:numel(badFolders)
    errorID = '';
    try
        fcn_CarMesh3D_processHealth(badFolders{ithFolder}, FigNum=-1);
    catch folderError
        errorID = folderError.identifier;
    end
    assert(strcmp(errorID, 'CarMesh3D:noFolder'), 'Folder "%s": no error, or another: "%s"', badFolders{ithFolder}, errorID);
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
    fcn_CarMesh3D_processHealth('Z:\noSuchFolder\2009_Honda_Fit_Sport');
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

%% fcn_INTERNAL_checkNotice
function fcn_INTERNAL_checkNotice(notice, repairRow, tables)
% One notice: its classes, the table's words, and evidence that names the
% file and the fingerprints it gives and nothing longer
assert(ischar(notice.Code) && ischar(notice.Text) && ischar(notice.Evidence) && ischar(notice.Repair) && ischar(notice.File));
assert(islogical(notice.FlagAsks) && isscalar(notice.FlagAsks) && isnumeric(notice.Steps) && isrow(notice.Steps));
assert(ischar(notice.FingerprintNow) && ischar(notice.FingerprintInJournal));
assert(strcmp(notice.Code, repairRow.Code) && strcmp(notice.Text, repairRow.Finding) && strcmp(notice.Repair, repairRow.Repair));
assert(notice.FlagAsks == repairRow.FlagAsks);
assert(all(ismember(notice.Steps, [tables.Steps.Number])) && ~isempty(notice.Steps));
assert(~strcmp(notice.FingerprintNow, notice.FingerprintInJournal));
assert(contains(notice.Evidence, notice.File));
if ~isempty(notice.FingerprintNow)
    assert(contains(notice.Evidence, notice.FingerprintNow));
end
if ~isempty(notice.FingerprintInJournal)
    assert(contains(notice.Evidence, notice.FingerprintInJournal));
end
end % Ends fcn_INTERNAL_checkNotice

%% fcn_INTERNAL_lastAfter
function [flagHasLine, lastAfter] = fcn_INTERNAL_lastAfter(journal, shortName)
% The "after" of the journal's last line for one file, read here by
% itself: the lines whose Details start with the file's name and a colon
% and end with an arrow and one word
flagHasLine = false;
lastAfter = '';
details = journal.Details;
flagForFile = startsWith(details, string(shortName) + ": ") & contains(details, " -> ");
if any(flagForFile)
    flagHasLine = true;
    lastLine = char(details(find(flagForFile, 1, 'last')));
    lastAfter = strtrim(lastLine(strfind(lastLine, ' -> ') + 4:end));
    if strcmp(lastAfter, '(none)')
        lastAfter = '';
    end
end
end % Ends fcn_INTERNAL_lastAfter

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
