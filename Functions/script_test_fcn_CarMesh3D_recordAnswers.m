% script_test_fcn_CarMesh3D_recordAnswers.m
% Tests fcn_CarMesh3D_recordAnswers
% The reader and writer of a vehicle's review answers,
% checks\review_<ID>.mat (layer 1 of the process design). The key test is
% equivalence with today's code: the same file serves the Model Reviewer,
% the main window's gates and this function. Everything is done on a demo
% copy of the Fit in a new folder under tempdir, never on a real vehicle's
% folder; the folder is left there and its path is printed.
%
% What "today's code" is here: every reader and writer of this file today
% is a nested or local function of a window (fcn_CarMesh3D_reviewVehicle:
% saveAnswers, recordAnswer, decide; fcn_CarMesh3D_main: fcn_INTERNAL_approved,
% fcn_INTERNAL_gateOne, fcn_INTERNAL_gateFrom), and none can be called
% without opening its window. So today's READERS are their own lines,
% written out here (the line numbers are those of 2026-12-27), on the
% file's content read directly; and today's WRITER is the reviewer's
% lines, written out here. The file the demo copy starts with was written
% by the Model Reviewer itself. The journal's reader of today,
% fcn_CarMesh3D_meshHistory, is called as it is.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_recordAnswers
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
testRoot = [tempname '_CarMesh3D_recordAnswers'];
mkdir(testRoot);
fprintf(1, 'The test folders are under: %s\n', testRoot);
demoFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=testRoot, FigNum=-1);
demoFolder = demoFiles.Folder;
realFolder = demoFiles.SourceFolder;
% (the copy is inside the test folder, and is not the vehicle's own folder)
assert(startsWith(lower(demoFolder), lower(char(java.io.File(testRoot).getCanonicalPath()))) && ~strcmpi(demoFolder, realFolder));
reviewFile = fullfile(demoFolder, 'checks', sprintf('review_%s.mat', vehicleID));
reviewName = fullfile(vehicleID, 'checks', sprintf('review_%s.mat', vehicleID));   % (names inside testRoot)
journalName = fullfile(vehicleID, sprintf('meshHistory_%s.csv', vehicleID));
assert(isfile(reviewFile), 'The Fit has no review file: this test needs one.');
fprintf(1, 'Reading every file of the real vehicle''s folder, to show at the end that none changed (a few seconds)...\n');
realBefore = fcn_INTERNAL_snapshot(realFolder);
gateKey = 'lampsAndGlass';   % (the first gate of the main window)
columnNames = {'Assessment', 'Key', 'Title', 'Question', 'Answer', 'Problem', 'Comment', 'Who', 'When', ...
    'Fingerprint', 'Status', 'Note', 'Seconds', 'Score'};

%% DEMO case: read a vehicle's review answers
figNum = 10001;
titleString = sprintf('DEMO case: read a vehicle''s review answers');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% folder: the vehicle's folder (here a demo copy of the Fit)
[answers, summary, info] = fcn_CarMesh3D_recordAnswers(demoFolder);

% Check variable types and sizes
assert(istable(answers) && isequal(answers.Properties.VariableNames, columnNames));
assert(isstruct(summary) && isscalar(summary));
assert(isstruct(info) && isscalar(info));
assert(isequal(fieldnames(info)', {'Exists', 'Readable', 'FlagApproved', 'FlagWritten', 'Refused', 'FlagJournalWritten'}));

% Check variable values
assert(info.Exists && info.Readable && ~info.FlagWritten && ~info.FlagJournalWritten && isempty(info.Refused));
assert(height(answers) > 0 && any(answers.Key == gateKey));
fprintf(1, '  the Fit: %d questions, decision "%s", approved %d\n', height(answers), summary.Decision, info.FlagApproved);

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: (a) the new reader returns what today's readers return
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: the new reader against today''s readers\n', figNum);
originalAnswers = answers;
originalSummary = summary;
originalFile = load(reviewFile);
% (the file's content read directly; isequaln, since unanswered scores are NaN)
assert(isequaln(answers, originalFile.vvAnswers) && isequaln(summary, originalFile.vvSummary));
% (today's reader of the decision: fcn_CarMesh3D_main, fcn_INTERNAL_approved, lines 2079 to 2081)
saved = load(reviewFile, 'vvSummary');
flagApprovedToday = isfield(saved, 'vvSummary') && isstruct(saved.vvSummary) && isfield(saved.vvSummary, 'Decision') ...
    && strcmpi(saved.vvSummary.Decision, 'Approve');
assert(info.FlagApproved == flagApprovedToday);
% (today's reader of a gate's answer, fcn_CarMesh3D_main lines 2108 to
% 2112, looks a row up in that same table, which is shown equal above. It
% is run on the new writer's file in the next case. Here: the gate has an
% answer to start from, and the fingerprint it rested on is kept.)
rowToday = find(originalFile.vvAnswers.Key == string(gateKey) & strlength(originalFile.vvAnswers.Answer) > 0, 1);
assert(isscalar(rowToday), 'The Fit''s review file has no answer for the gate %s: this test needs one.', gateKey);
originalGateFingerprint = char(originalFile.vvAnswers.Fingerprint(rowToday));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: (b, c) the new writer writes an answer; today's readers read it; only the file and the journal change
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: the new writer (an answer) against today''s readers\n', figNum);
newFingerprint = repmat('ab', 1, 32);
journalBefore = fcn_CarMesh3D_recordJournal(demoFolder);
before = fcn_INTERNAL_snapshot(testRoot);
[writtenAnswers, writtenSummary, writeInfo] = fcn_CarMesh3D_recordAnswers(demoFolder, Key=gateKey, Answer='No', ...
    Fingerprint=newFingerprint, Who='TST');
after = fcn_INTERNAL_snapshot(testRoot);
assert(writeInfo.FlagWritten && writeInfo.FlagJournalWritten && isempty(writeInfo.Refused), 'not written: %s', writeInfo.Refused);
% (only the review file and the journal changed, in the whole test
% folder: not the report beside it, not the edits)
changed = fcn_INTERNAL_changedFiles(before, after);
assert(isequal(changed, sort({reviewName, journalName})), 'changed: %s', strjoin(changed, ', '));
% (c) write then read returns the same data
[readAnswers, readSummary, readInfo] = fcn_CarMesh3D_recordAnswers(demoFolder);
assert(isequaln(readAnswers, writtenAnswers) && isequaln(readSummary, writtenSummary));
% (the one row changed, in the columns an answer sets, and nothing else)
row = find(originalAnswers.Key == string(gateKey), 1);
assert(height(writtenAnswers) == height(originalAnswers));
otherRows = setdiff(1:height(originalAnswers), row);
assert(isequaln(writtenAnswers(otherRows, :), originalAnswers(otherRows, :)));
setColumns = {'Answer', 'Problem', 'Who', 'When', 'Fingerprint', 'Status'};
assert(isequaln(removevars(writtenAnswers(row, :), setColumns), removevars(originalAnswers(row, :), setColumns)));
assert(writtenAnswers.Answer(row) == "No" && writtenAnswers.Problem(row) && writtenAnswers.Who(row) == "TST" ...
    && writtenAnswers.Fingerprint(row) == string(newFingerprint) && writtenAnswers.Status(row) == "answered");
assert(~isempty(regexp(char(writtenAnswers.When(row)), '^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$', 'once')));
% (the summary was not touched; the file keeps every variable it had)
assert(isequaln(writtenSummary, originalSummary));
newFile = load(reviewFile);
assert(isequal(sort(fieldnames(newFile)), sort(fieldnames(originalFile))));
assert(isequaln(newFile.vvSummary, originalFile.vvSummary));
if isfield(originalFile, 'reviewTableOld')
    assert(isequaln(newFile.reviewTableOld, originalFile.reviewTableOld));
end
% (the older format beside it, which the library browser reads, holds
% only the questions of the Model Reviewer's last run. The gate's row is
% changed if it is there; no row is added)
fprintf(1, '  reviewTable: %d rows for %d answers; a row for %s: %d\n', height(originalFile.reviewTable), ...
    height(originalAnswers), gateKey, any(originalFile.reviewTable.Item == string(gateKey)));
assert(isequal(newFile.reviewTable.Properties.VariableNames, originalFile.reviewTable.Properties.VariableNames));
assert(height(newFile.reviewTable) == height(originalFile.reviewTable));
oldRow = find(originalFile.reviewTable.Item == string(gateKey), 1);
otherOldRows = setdiff(1:height(newFile.reviewTable), oldRow);
assert(isequaln(newFile.reviewTable(otherOldRows, :), originalFile.reviewTable(otherOldRows, :)));
if ~isempty(oldRow)
    assert(newFile.reviewTable.Status(oldRow) == "rejected" && newFile.reviewTable.Reviewer(oldRow) == "TST");
end
% (a question that has a row there: that row is brought up to date, and
% no other. Done in its own folder, on a copy of the original file.)
tableKey = char(originalFile.reviewTable.Item(1));
assert(~strcmp(tableKey, 'summary') && any(originalAnswers.Key == string(tableKey)));
rowFolder = fullfile(testRoot, 'tableRow', vehicleID);
mkdir(fullfile(rowFolder, 'checks'));
rowFile = fullfile(rowFolder, 'checks', sprintf('review_%s.mat', vehicleID));
copyfile(fullfile(realFolder, 'checks', sprintf('review_%s.mat', vehicleID)), rowFile);
[~, ~, rowInfo] = fcn_CarMesh3D_recordAnswers(rowFolder, Key=tableKey, Answer='No', Fingerprint=newFingerprint, Who='TST');
assert(rowInfo.FlagWritten);
rowNow = load(rowFile);
assert(height(rowNow.reviewTable) == height(originalFile.reviewTable));
assert(rowNow.reviewTable.Item(1) == string(tableKey) && rowNow.reviewTable.Status(1) == "rejected" && rowNow.reviewTable.Reviewer(1) == "TST");
assert(strlength(rowNow.reviewTable.Time(1)) == 16);   % (to the minute, as the library browser reads it)
assert(isequaln(rowNow.reviewTable(2:end, :), originalFile.reviewTable(2:end, :)));
assert(isequaln(removevars(rowNow.reviewTable(1, :), {'Status', 'Reviewer', 'Time'}), removevars(originalFile.reviewTable(1, :), {'Status', 'Reviewer', 'Time'})));
% (b) today's reader of a gate's answer reads the new writer's file
saved = load(reviewFile, 'vvAnswers');
rowToday = find(saved.vvAnswers.Key == string(gateKey) & strlength(saved.vvAnswers.Answer) > 0, 1);
assert(strcmp(char(saved.vvAnswers.Answer(rowToday)), 'No') && strcmp(char(saved.vvAnswers.Fingerprint(rowToday)), newFingerprint));
% (one journal line: who, the action, the file, the fingerprint the
% answer rested on before and now)
journalAfter = fcn_CarMesh3D_recordJournal(demoFolder);
assert(height(journalAfter) == height(journalBefore) + 1 && isequal(journalAfter(1:end-1, :), journalBefore));
assert(journalAfter.Who(end) == "TST" && journalAfter.Action(end) == "answered " + string(gateKey) + ": No");
assert(journalAfter.Details(end) == string(sprintf('%s: %s -> %s', fullfile('checks', sprintf('review_%s.mat', vehicleID)), ...
    originalGateFingerprint, newFingerprint)));
% (b) the same answer written by today's writer, in a second folder: the
% reviewer's lines (recordAnswer, 988 to 994; saveAnswers, 1136 to 1143),
% on a copy of the original file. The gate's problem answers are {'No'}
% (fcn_CarMesh3D_assess_lampsAndGlass, line 108).
twinFolder = fullfile(testRoot, 'twin', vehicleID);
mkdir(fullfile(twinFolder, 'checks'));
twinFile = fullfile(twinFolder, 'checks', sprintf('review_%s.mat', vehicleID));
vvAnswers = originalFile.vvAnswers;
vvAnswers.Answer(row) = string('No'); %#ok<STRQUOT>
vvAnswers.Problem(row) = any(strcmp({'No'}, 'No'));
vvAnswers.Who(row) = string('TST'); %#ok<STRQUOT>
vvAnswers.When(row) = writtenAnswers.When(row);   % (the same time, so the two files can be compared whole)
vvAnswers.Fingerprint(row) = string(newFingerprint);
vvAnswers.Status(row) = "answered";
vvSummary = originalFile.vvSummary;
reviewTable = originalFile.reviewTable; %#ok<NASGU>   (saved by name below; today the reviewer makes it again; not compared here)
names = {'vvAnswers', 'vvSummary', 'reviewTable'};
if isfield(originalFile, 'reviewTableOld')
    reviewTableOld = originalFile.reviewTableOld;
    names{end+1} = 'reviewTableOld';
end
save(twinFile, names{:});   % (today's writer)
% ... is read by the new reader identically, and is the table the new
% writer wrote
[twinAnswers, twinSummary, twinInfo] = fcn_CarMesh3D_recordAnswers(twinFolder);
assert(isequaln(twinAnswers, vvAnswers) && isequaln(twinSummary, vvSummary) && twinInfo.Readable);
assert(isequaln(twinAnswers, writtenAnswers));
assert(twinInfo.FlagApproved == readInfo.FlagApproved);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a write that changes nothing is skipped
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: the same answer again: nothing is written\n', figNum);
before = fcn_INTERNAL_snapshot(testRoot);
[sameAnswers, ~, sameInfo] = fcn_CarMesh3D_recordAnswers(demoFolder, Key=gateKey, Answer='No', Fingerprint=newFingerprint, Who='TST');
after = fcn_INTERNAL_snapshot(testRoot);
assert(~sameInfo.FlagWritten && isempty(sameInfo.Refused) && isequaln(sameAnswers, writtenAnswers));
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));   % (no file at all, the journal included)
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: (b, c) the new writer writes a decision; today's readers read it
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: the new writer (a decision) against today''s readers\n', figNum);
% (resting on the answers the Model Reviewer's own decision rested on)
before = fcn_INTERNAL_snapshot(testRoot);
[decidedAnswers, decidedSummary, decidedInfo] = fcn_CarMesh3D_recordAnswers(demoFolder, Decision='Reject', ...
    RestedOn=originalSummary.RestedOn, Who='TST');
after = fcn_INTERNAL_snapshot(testRoot);
assert(decidedInfo.FlagWritten && isempty(decidedInfo.Refused) && ~decidedInfo.FlagApproved);
changed = fcn_INTERNAL_changedFiles(before, after);
assert(isequal(changed, sort({reviewName, journalName})), 'changed: %s', strjoin(changed, ', '));
% (the summary has the fields the Model Reviewer writes, in its order;
% and its count of the answers is the one the Model Reviewer wrote for
% the same answers)
assert(isequal(fieldnames(decidedSummary), fieldnames(originalSummary)));
assert(strcmp(decidedSummary.Decision, 'Reject') && strcmp(decidedSummary.Who, 'TST') && isequaln(decidedSummary.RestedOn, originalSummary.RestedOn));
assert(strcmp(decidedSummary.Counts, originalSummary.Counts), 'Counts: "%s" against the reviewer''s "%s"', decidedSummary.Counts, originalSummary.Counts);
assert(isequaln(decidedAnswers, writtenAnswers));   % (the answers were not touched)
% (today's reader of the decision: fcn_CarMesh3D_main, lines 2079 to 2081)
saved = load(reviewFile, 'vvSummary');
flagApprovedToday = isfield(saved, 'vvSummary') && isstruct(saved.vvSummary) && isfield(saved.vvSummary, 'Decision') ...
    && strcmpi(saved.vvSummary.Decision, 'Approve');
assert(~flagApprovedToday && isequaln(saved.vvSummary, decidedSummary));
% (the older format's summary row)
newFile = load(reviewFile);
assert(newFile.reviewTable.Status(end) == "rejected" && newFile.reviewTable.Reviewer(end) == "TST" && newFile.reviewTable.Check(end) == "summary");
% (the journal line is the Model Reviewer's own action, so today's reader
% of the journal reads the review from it)
history = fcn_CarMesh3D_meshHistory(demoFolder, FigNum=-1);
assert(strcmp(history.Review.Status, 'rejected') && strcmp(history.Review.By, 'TST') && history.Review.Current);
% (the same decision again: nothing is written)
before = fcn_INTERNAL_snapshot(testRoot);
[~, ~, sameInfo] = fcn_CarMesh3D_recordAnswers(demoFolder, Decision='Reject', RestedOn=originalSummary.RestedOn, Who='TST');
after = fcn_INTERNAL_snapshot(testRoot);
assert(~sameInfo.FlagWritten && isempty(sameInfo.Refused) && isempty(fcn_INTERNAL_changedFiles(before, after)));
% (a decision with no RestedOn is refused: it could rest on answers that
% are out of date, or on none. Nothing is written.)
before = fcn_INTERNAL_snapshot(testRoot);
[~, noRestSummary, noRestInfo] = fcn_CarMesh3D_recordAnswers(demoFolder, Decision='Approve', Who='TST');
after = fcn_INTERNAL_snapshot(testRoot);
assert(~noRestInfo.FlagWritten && ~noRestInfo.FlagApproved && contains(noRestInfo.Refused, 'what it rested on'));
assert(isequaln(noRestSummary, decidedSummary) && isempty(fcn_INTERNAL_changedFiles(before, after)));
% (Approve, with what it rested on and the reviewer's comment: the
% comment is saved in the summary, as the Model Reviewer saves it, and in
% the older format's summary row)
[~, approvedSummary, approvedInfo] = fcn_CarMesh3D_recordAnswers(demoFolder, Decision='approve', RestedOn=writtenAnswers, ...
    Comment='the lamps were checked by eye', Who='TST');
assert(approvedInfo.FlagWritten && approvedInfo.FlagJournalWritten && approvedInfo.FlagApproved && strcmp(approvedSummary.Decision, 'Approve'));
assert(isequaln(approvedSummary.RestedOn, writtenAnswers) && strcmp(approvedSummary.Comment, 'the lamps were checked by eye'));
assert(isequal(fieldnames(approvedSummary), fieldnames(originalSummary)));
newFile = load(reviewFile);
assert(newFile.reviewTable.Status(end) == "approved" && newFile.reviewTable.Comment(end) == "the lamps were checked by eye");
history = fcn_CarMesh3D_meshHistory(demoFolder, FigNum=-1);
assert(strcmp(history.Review.Status, 'approved') && history.Review.Current);
% (the same decision with the same comment: skipped; with another comment: written)
[~, ~, sameInfo] = fcn_CarMesh3D_recordAnswers(demoFolder, Decision='Approve', RestedOn=writtenAnswers, ...
    Comment='the lamps were checked by eye', Who='TST');
assert(~sameInfo.FlagWritten && isempty(sameInfo.Refused));
[~, otherSummary, otherInfo] = fcn_CarMesh3D_recordAnswers(demoFolder, Decision='Approve', RestedOn=writtenAnswers, ...
    Comment='and the glass', Who='TST');
assert(otherInfo.FlagWritten && strcmp(otherSummary.Comment, 'and the glass'));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a gate answered AFTER an approval, and what today's fcn_CarMesh3D_meshHistory then says
figNum = 20008;
fprintf(1,'Figure %.0f: TEST case: a gate answered after an approval\n', figNum);
% (before: the review is approved, and nothing changed since)
historyBefore = fcn_CarMesh3D_meshHistory(demoFolder, FigNum=-1);
assert(strcmp(historyBefore.Review.Status, 'approved') && historyBefore.Review.Current);
assert(~contains(historyBefore.FinePrint, 'CHANGED SINCE'));
% (a gate is answered: one new journal line, "answered <key>: Yes")
[~, afterSummary, afterInfo] = fcn_CarMesh3D_recordAnswers(demoFolder, Key=gateKey, Answer='Yes', Fingerprint=newFingerprint, Who='TST');
assert(afterInfo.FlagWritten && afterInfo.FlagJournalWritten && afterInfo.FlagApproved);
assert(isequaln(afterSummary, otherSummary));   % (the approval itself is as it was)
historyAfter = fcn_CarMesh3D_meshHistory(demoFolder, FigNum=-1);
fprintf(1, '  fcn_CarMesh3D_meshHistory after the gate''s answer: Review.Status "%s", Review.Current %d, LastChange.Action "%s"\n', ...
    historyAfter.Review.Status, historyAfter.Review.Current, historyAfter.LastChange.Action);
fprintf(1, '  its fine print: %s\n', historyAfter.FinePrint);
% (what is seen, recorded as it is: today's fcn_CarMesh3D_meshHistory
% counts every journal line that is not a review and not a note as a
% change of the mesh (its lines 250 to 255). So the gate's answer makes
% it say the approved review is no longer current, "CHANGED SINCE", and
% makes the answer its "last change", though no file of the mesh changed.
% This is how a journal line written by this layer reads in today's
% viewers; fcn_CarMesh3D_meshHistory is not changed here.)
assert(strcmp(historyAfter.Review.Status, 'approved') && ~historyAfter.Review.Current);
assert(contains(historyAfter.FinePrint, 'CHANGED SINCE'));
assert(strcmp(historyAfter.LastChange.Action, ['answered ' gateKey ': Yes']) && strcmp(historyAfter.LastChange.Who, 'TST'));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a journal that cannot be written: the answer is saved, and the flag says the line is missing
figNum = 20009;
fprintf(1,'Figure %.0f: TEST case: a journal that cannot be written\n', figNum);
% (a folder that has, where its journal file would be, a FOLDER of that
% name: MATLAB cannot write the file, with no other program needed)
lockedFolder = fullfile(testRoot, 'locked', vehicleID);
mkdir(fullfile(lockedFolder, sprintf('meshHistory_%s.csv', vehicleID)));
lastwarn('');
warningState = warning('off', 'CarMesh3D:journalNotWritten');
cleanupWarning = onCleanup(@() warning(warningState));
[lockedAnswers, ~, lockedInfo] = fcn_CarMesh3D_recordAnswers(lockedFolder, Key=gateKey, Answer='Yes', Fingerprint=newFingerprint, Who='TST');
[~, warningID] = lastwarn;
% (no error; the warning comes only from the failed write of the journal)
assert(strcmp(warningID, 'CarMesh3D:journalNotWritten'));
assert(lockedInfo.FlagWritten && ~lockedInfo.FlagJournalWritten && isempty(lockedInfo.Refused));
assert(height(lockedAnswers) == 1 && lockedAnswers.Answer == "Yes" && isfile(fullfile(lockedFolder, 'checks', sprintf('review_%s.mat', vehicleID))));
% (the same answer again: skipped, as nothing changed, so the line is not
% added by trying again; the caller has the flag of the first call)
lastwarn('');
[~, ~, againInfo] = fcn_CarMesh3D_recordAnswers(lockedFolder, Key=gateKey, Answer='Yes', Fingerprint=newFingerprint, Who='TST');
[~, warningID] = lastwarn;
assert(~againInfo.FlagWritten && ~againInfo.FlagJournalWritten && isempty(warningID));
clear cleanupWarning   % (the warning is put back on)
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: what breaks the file's rule is refused, and nothing is written
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: refused writes\n', figNum);
[stateAnswers, stateSummary] = fcn_CarMesh3D_recordAnswers(demoFolder);
refusedCalls = { ...
    {'Key', gateKey}, ...                                            % (no answer)
    {'Key', gateKey, 'Answer', 'Maybe'}, ...                         % (not Yes or No)
    {'Decision', 'Perhaps'}, ...                                     % (not Approve or Reject)
    {'Key', gateKey, 'Answer', 'Yes', 'Decision', 'Approve'}, ...    % (an answer and a decision at once)
    {'Decision', 'Approve', 'RestedOn', 'not a table'}, ...          % (rested on nothing readable)
    {'Decision', 'Reject'}, ...                                      % (a decision with no RestedOn)
    {'Key', gateKey, 'Answer', 'No', 'Comment', 'a comment'}};       % (a comment goes with a decision)
refusedWords = {'No answer', 'Yes or No', 'Approve or Reject', 'not both', 'table of answers', 'what it rested on', 'Comment goes with a decision'};
before = fcn_INTERNAL_snapshot(testRoot);
for ithRefused = 1:numel(refusedCalls)
    callOptions = refusedCalls{ithRefused};
    [keptAnswers, keptSummary, refusedInfo] = fcn_CarMesh3D_recordAnswers(demoFolder, callOptions{:}, 'Who', 'TST');
    assert(~refusedInfo.FlagWritten && contains(refusedInfo.Refused, refusedWords{ithRefused}), ...
        'Refused case %d: "%s"', ithRefused, refusedInfo.Refused);
    assert(isequaln(keptAnswers, stateAnswers) && isequaln(keptSummary, stateSummary));   % (the file's, as they were)
end
after = fcn_INTERNAL_snapshot(testRoot);
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: (d) a missing file, and a first answer into a folder with no review file and no journal
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: a missing file\n', figNum);
emptyFolder = fullfile(testRoot, 'empty', vehicleID);
mkdir(emptyFolder);
[noAnswers, noSummary, noInfo] = fcn_CarMesh3D_recordAnswers(emptyFolder);
assert(istable(noAnswers) && height(noAnswers) == 0 && isequal(noAnswers.Properties.VariableNames, columnNames));
assert(isempty(noSummary) && isnumeric(noSummary));
assert(~noInfo.Exists && ~noInfo.Readable && ~noInfo.FlagApproved && ~noInfo.FlagWritten && isempty(noInfo.Refused));
emptyListing = dir(emptyFolder);
assert(all([emptyListing.isdir]) && ~isfolder(fullfile(emptyFolder, 'checks')));   % (reading made no file and no folder)
% (the first answer: the file in a new checks folder and a new journal,
% both inside the folder given; the new row is the gate's)
before = fcn_INTERNAL_snapshot(testRoot);
[firstAnswers, firstSummary, firstInfo] = fcn_CarMesh3D_recordAnswers(emptyFolder, Key=gateKey, Answer='Yes', Fingerprint=newFingerprint, Who='TST');
after = fcn_INTERNAL_snapshot(testRoot);
assert(firstInfo.FlagWritten && firstInfo.Exists && firstInfo.Readable && ~firstInfo.FlagApproved && isempty(firstSummary));
assert(height(firstAnswers) == 1 && isequal(firstAnswers.Properties.VariableNames, columnNames));
assert(firstAnswers.Key == string(gateKey) && firstAnswers.Assessment == string(gateKey) && firstAnswers.Answer == "Yes" ...
    && ~firstAnswers.Problem && firstAnswers.Status == "answered" && isnan(firstAnswers.Score));
changed = fcn_INTERNAL_changedFiles(before, after);
assert(isequal(changed, sort({fullfile('empty', reviewName), fullfile('empty', journalName)})), 'changed: %s', strjoin(changed, ', '));
firstFile = load(fullfile(emptyFolder, 'checks', sprintf('review_%s.mat', vehicleID)));
assert(isequal(sort(fieldnames(firstFile))', {'reviewTable', 'vvAnswers', 'vvSummary'}));
% (today's reader of a gate's answer reads it)
rowToday = find(firstFile.vvAnswers.Key == string(gateKey) & strlength(firstFile.vvAnswers.Answer) > 0, 1);
assert(isscalar(rowToday) && strcmp(char(firstFile.vvAnswers.Answer(rowToday)), 'Yes'));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: (d) a file that cannot be read; a file of the older reviewer
figNum = 20007;
fprintf(1,'Figure %.0f: TEST case: a file that cannot be read\n', figNum);
junkFolder = fullfile(testRoot, 'junk', vehicleID);
mkdir(fullfile(junkFolder, 'checks'));
fileID = fopen(fullfile(junkFolder, 'checks', sprintf('review_%s.mat', vehicleID)), 'w');
fwrite(fileID, uint8([0 1 2 255 254 77 13 10 5]));
fclose(fileID);
[junkAnswers, junkSummary, junkInfo] = fcn_CarMesh3D_recordAnswers(junkFolder);
assert(isequaln(junkAnswers, noAnswers) && isempty(junkSummary));
assert(junkInfo.Exists && ~junkInfo.Readable && ~junkInfo.FlagApproved);
% (it is not written over)
before = fcn_INTERNAL_snapshot(testRoot);
[~, ~, junkWrite] = fcn_CarMesh3D_recordAnswers(junkFolder, Key=gateKey, Answer='Yes', Who='TST');
after = fcn_INTERNAL_snapshot(testRoot);
assert(~junkWrite.FlagWritten && contains(junkWrite.Refused, 'cannot be read'));
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));
% (a file with only the older reviewer's table: readable, no answers; a
% first answer keeps that table apart, as the Model Reviewer does)
olderFolder = fullfile(testRoot, 'older', vehicleID);
mkdir(fullfile(olderFolder, 'checks'));
olderFile = fullfile(olderFolder, 'checks', sprintf('review_%s.mat', vehicleID));
reviewTable = originalFile.reviewTable;
save(olderFile, 'reviewTable');
[olderAnswers, olderSummary, olderInfo] = fcn_CarMesh3D_recordAnswers(olderFolder);
assert(height(olderAnswers) == 0 && isempty(olderSummary) && olderInfo.Exists && olderInfo.Readable);
[~, ~, olderWrite] = fcn_CarMesh3D_recordAnswers(olderFolder, Key=gateKey, Answer='Yes', Who='TST');
assert(olderWrite.FlagWritten);
olderNow = load(olderFile);
assert(isequaln(olderNow.reviewTableOld, originalFile.reviewTable) && height(olderNow.vvAnswers) == 1);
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
[slowAnswers, slowSummary, slowInfo] = fcn_CarMesh3D_recordAnswers(demoFolder);
[fastAnswers, fastSummary, fastInfo] = fcn_CarMesh3D_recordAnswers(demoFolder, FigNum=[]);
assert(isequaln(fastAnswers, slowAnswers) && isequaln(fastSummary, slowSummary) && isequal(fastInfo, slowInfo));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
[fastAnswers, fastSummary, fastInfo] = fcn_CarMesh3D_recordAnswers(demoFolder, FigNum=-1);
assert(isequaln(fastAnswers, slowAnswers) && isequaln(fastSummary, slowSummary) && isequal(fastInfo, slowInfo));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Fast mode still checks the folder - NO FIGURE, FAST MODE
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode, a folder that is missing or empty is an error, and nothing is made\n',figNum);
% (a folder name with no path would be looked for under MATLAB's current
% folder, and a checks folder made there: nothing may appear there)
hereBefore = dir(pwd);
badFolders = {'', filesep, '2031_NoSuch_Vehicle_Anywhere', fullfile(testRoot, 'noSuchFolder', vehicleID)};
badCalls = {@(folder) fcn_CarMesh3D_recordAnswers(folder, FigNum=-1), ...
    @(folder) fcn_CarMesh3D_recordAnswers(folder, Key=gateKey, Answer='Yes', Who='TST', FigNum=-1), ...
    @(folder) fcn_CarMesh3D_recordAnswers(folder, Decision='Approve', RestedOn=originalSummary.RestedOn, Who='TST', FigNum=-1)};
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
    fcn_CarMesh3D_recordAnswers('Z:\noSuchFolder\2009_Honda_Fit_Sport');

    %% Key is not text
    fcn_CarMesh3D_recordAnswers(demoFolder, Key=7, Answer='Yes');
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
