% script_test_fcn_CarMesh3D_actionSaveReviewAnswers.m
% Tests fcn_CarMesh3D_actionSaveReviewAnswers: the action "save the
% review's answers" (row TR18 of the transitions table).
%
% EVERYTHING IS DONE IN A NEW FOLDER UNDER tempdir, on demo copies of
% 2009_Honda_Fit_Sport: a demo copy stands in as the LIBRARY's copy, and
% the working copy is made beside it by
% fcn_CarMesh3D_actionMakeWorkingCopy. No folder inside the repo is ever
% handed to an action: every folder is checked against tempdir first. Gates
% 1 and 2 are answered with fcn_CarMesh3D_actionAnswerGate to reach the
% state in which the row allows the save.
%
% THE ANSWERS SAVED are a Yes to every question of the review whose
% fingerprint the facts know, each with that fingerprint (ruling RL78), as a
% window would hand in the fingerprint of what it showed.
%
% CASES: refused while gate 1 is out of date (TR18); the library folder
% (FT04); a dry run; a gate's key and no answers (the action's own refusal);
% one wrong fingerprint, or one question not known, refuses the whole save
% (RL78); the writer's refusal (a file with a column taken out, by the
% test); the allowed save (TR18); the same answers again.
%
% NOT TESTED: a save that stops after some answers were written.
%
% A full gather takes about 15 seconds: expect about five minutes. The test
% folder is left where it is. Its path is printed.

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_actionSaveReviewAnswers
%   % * First write (drafted with Claude)
%   % * Fingerprints taken from the facts; a wrong one is refused (RL78)
%   % * The repeat that writes nothing is checked against row TR22

% TO-DO:
%
% (none)

%% Set up the workspace
close all;

% For automatic testing only: the test folders under tempdir, the working
% copy, and what must be the same at the end
vehicleID = '2009_Honda_Fit_Sport';
numFiguresBefore = numel(findall(groot, 'Type', 'figure'));
numTimersBefore = numel(timerfindall);
tempRoot = char(java.io.File(tempdir).getCanonicalPath());
testRoot = [tempname '_CarMesh3D_actionSaveReviewAnswers'];
mkdir(fullfile(testRoot, 'Library'));
mkdir(fullfile(testRoot, 'Working'));
testRoot = char(java.io.File(testRoot).getCanonicalPath());
fprintf(1, 'The test folder is: %s (it is left there: nothing is deleted by code)\n', testRoot);
demoFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=fullfile(testRoot, 'Library'), FigNum=-1);
libraryFolder = demoFiles.Folder;
workingFolder = fullfile(testRoot, 'Working', vehicleID);
fcn_INTERNAL_mustBeTemp(tempRoot, libraryFolder, workingFolder);
assert(~strcmpi(libraryFolder, demoFiles.SourceFolder));
fprintf(1,'Making the working copy (two full gathers, about 35 s)...\n');
[~, copyInfo] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionMakeWorkingCopy, libraryFolder, workingFolder, 'Who', 'TESTER', 'FigNum', -1);
assert(isempty(copyInfo.Refused), 'The working copy could not be made: %s', copyInfo.Refused);
libraryBytes = fcn_INTERNAL_bytes(libraryFolder);

% (one answer per question of the review, resting on the fingerprint the
% facts give for it now: what a window would have shown)
fprintf(1,'Reading the questions'' fingerprints (one full gather)...\n');
context = fcn_CarMesh3D_actionBegin(workingFolder, 'saveReviewAnswers', LibraryFolder=libraryFolder, FigNum=-1);
questions = context.Facts.Review.QuestionFingerprints;
assert(numel(questions) >= 2, 'This test needs at least two questions of the review.');
% (only the questions whose fingerprint is known can be saved; on the Fit
% one is not, since its check also reads another vehicle's mesh)
flagKnown = [questions.FlagKnown];
unknownQuestions = questions(~flagKnown);
assert(~isempty(unknownQuestions) && sum(flagKnown) >= 2, 'This test needs a question not known and at least two known.');
reviewAnswers = struct('Key', {questions(flagKnown).Key}, 'Answer', 'Yes', 'Fingerprint', {questions(flagKnown).Fingerprint});
numAnswers = numel(reviewAnswers);

%% TEST case: refused while gate 1 is out of date, and on the library folder
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: two refusals (about 30 s)\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveReviewAnswers, workingFolder, libraryFolder, reviewAnswers, 'Who', 'TESTER');
assert(~info.FlagDone && ~info.FlagAllowed && contains(info.Refused, 'TR18') && contains(info.Refused, 'gate 1') && isempty(info.Broken), 'Not refused as expected: %s', info.Refused);
assert(isequal(state, info.StateBefore));
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveReviewAnswers, libraryFolder, libraryFolder, reviewAnswers, 'Who', 'TESTER');
assert(~info.FlagDone && ~info.FlagAllowed && contains(info.Refused, 'FT04') && isempty(info.Broken), 'Not refused as expected: %s', info.Refused);
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% For automatic testing only: gates 1 and 2 answered Yes
fprintf(1,'Answering gates 1 and 2 (about 60 s)...\n');
for ith_gate = 1:2
    [~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionAnswerGate, workingFolder, libraryFolder, ith_gate, 'Yes', 'Who', 'TESTER');
    assert(info.FlagDone, 'Gate %d: %s %s', ith_gate, info.Refused, strjoin(info.Broken, ' | '));
end

%% TEST case: a dry run writes nothing; a gate's key and an empty save are refused
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: a dry run and the action''s own refusals (about 75 s)\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveReviewAnswers, workingFolder, libraryFolder, reviewAnswers, 'FlagDryRun', true);
assert(~info.FlagDone && info.FlagDryRun && info.FlagAllowed && isempty(info.Refused) && numel(info.DryRun.Steps) == 2, 'Dry run: %s', info.Refused);
assert(isequal(state, info.StateBefore));
gateAnswer = [reviewAnswers(1); struct('Key', 'lampsAndGlass', 'Answer', 'No', 'Fingerprint', 'x')];
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveReviewAnswers, workingFolder, libraryFolder, gateAnswer, 'Who', 'TESTER');
assert(info.FlagAllowed && ~info.FlagDone && contains(info.Refused, 'not a question of the review') && info.NumWritten == 0 && isempty(info.Broken), '%s', info.Refused);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveReviewAnswers, workingFolder, libraryFolder, reviewAnswers([]), 'Who', 'TESTER');
assert(~info.FlagDone && contains(info.Refused, 'No answer') && isempty(info.Broken), '%s', info.Refused);
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action or a dry run changed a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: one wrong fingerprint refuses the whole save (RL78)
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: one wrong fingerprint (about 15 s)\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
wrongAnswers = reviewAnswers;
wrongAnswers(end).Fingerprint = repmat('0', 1, 64);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveReviewAnswers, workingFolder, libraryFolder, wrongAnswers, 'Who', 'TESTER');
assert(info.FlagAllowed && ~info.FlagDone && contains(info.Refused, wrongAnswers(end).Key) && contains(info.Refused, 'differs') ...
    && info.NumWritten == 0 && isempty(info.Broken), '%s | %s', info.Refused, strjoin(info.Broken, ' | '));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused save changed a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: a question whose fingerprint is not known refuses the whole save (RL78)
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: a question not known (about 15 s)\n', figNum);
unknownAnswers = [reviewAnswers(1); struct('Key', unknownQuestions(1).Key, 'Answer', 'Yes', 'Fingerprint', repmat('0', 1, 64))];
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveReviewAnswers, workingFolder, libraryFolder, unknownAnswers, 'Who', 'TESTER');
assert(info.FlagAllowed && ~info.FlagDone && contains(info.Refused, unknownQuestions(1).Key) && contains(info.Refused, 'not known') ...
    && info.NumWritten == 0 && isempty(info.Broken), '%s | %s', info.Refused, strjoin(info.Broken, ' | '));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused save changed a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: the writer's refusal writes nothing
% For automatic testing only: the column When is taken out of the working
% copy's review file, and put back afterwards
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: the writer''s refusal (about 30 s)\n', figNum);
reviewFile = fullfile(workingFolder, 'checks', sprintf('review_%s.mat', vehicleID));
fcn_INTERNAL_mustBeTemp(tempRoot, reviewFile);
contents = load(reviewFile);
original = contents;
contents.vvAnswers = removevars(contents.vvAnswers, 'When');
save(reviewFile, '-struct', 'contents');
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveReviewAnswers, workingFolder, libraryFolder, reviewAnswers, 'Who', 'TESTER');
assert(info.FlagAllowed && ~info.FlagDone && contains(info.Refused, 'column When') && info.NumWritten == 0 && isempty(info.Broken), '%s | %s', info.Refused, strjoin(info.Broken, ' | '));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused write changed a file.');
save(reviewFile, '-struct', 'original');
assert(isempty(findobj('Number',figNum)));

%% DEMO case: save the review's answers
figNum = 10001;
titleString = sprintf('DEMO case: save the review''s answers');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
fprintf(1,'Saving (two full gathers, about 30 s)...\n');
journalBefore = fcn_CarMesh3D_recordJournal(workingFolder, FigNum=-1);

% For automatic testing only: the two folders are under tempdir
fcn_INTERNAL_mustBeTemp(tempRoot, workingFolder, libraryFolder);

% workingFolder: the vehicle's working copy, where the answers are saved
% libraryFolder: the vehicle's folder in the library (here a demo copy)
% reviewAnswers: one element per question: Key, Answer, Fingerprint
% Who: who answers
[state, info] = fcn_CarMesh3D_actionSaveReviewAnswers(workingFolder, libraryFolder, reviewAnswers, Who='TESTER');

% Check variable types and sizes
assert(isstruct(state) && isscalar(state) && isstruct(info) && isscalar(info));
fprintf(1, '%s\n', info.Steps{:});

% Check variable values: row TR18
assert(info.FlagDone && isempty(info.Broken), 'Refused "%s"; broken: %s', info.Refused, strjoin(info.Broken, ' | '));
assert(strcmp(info.RowID, 'TR18') && info.NumWritten == numAnswers && info.JournalLinesAdded == numAnswers + 1);
assert(strcmp(state.Steps(6).State, 'done'), state.Steps(6).Reason);
answers = fcn_CarMesh3D_recordAnswers(workingFolder, FigNum=-1);
for ith_answer = 1:numAnswers
    assert(any(answers.Key == reviewAnswers(ith_answer).Key & answers.Answer == reviewAnswers(ith_answer).Answer ...
        & answers.Fingerprint == reviewAnswers(ith_answer).Fingerprint & answers.Who == "TESTER"));
end
journal = fcn_CarMesh3D_recordJournal(workingFolder, FigNum=-1);
assert(height(journal) == height(journalBefore) + numAnswers + 1 && strcmp(char(journal.Action(end)), 'review answers saved'));
assert(isequal(fcn_INTERNAL_bytes(libraryFolder), libraryBytes), 'The library folder changed.');

% Nothing is plotted
assert(isempty(findobj('Number',figNum)));

%% TEST case: the same answers again write nothing
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: again (about 30 s)\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveReviewAnswers, workingFolder, libraryFolder, reviewAnswers, 'Who', 'TESTER');
assert(info.FlagDone && isempty(info.Refused) && isempty(info.Broken) && strcmp(info.RowID, 'TR22') && info.JournalLinesAdded == 0 ...
    && info.NumWritten == 0 && ~info.Records.Writer.FlagWritten, '%s | %s', info.Refused, strjoin(info.Broken, ' | '));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A repeated save changed a file.');
assert(isempty(findobj('Number',figNum)));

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
% (not run separately: every run of this action reads the folder whole;
% the fast mode call below covers it)

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1 (about 15 s)\n',figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveReviewAnswers, libraryFolder, libraryFolder, reviewAnswers, 'FlagDryRun', true, 'FigNum', -1);
assert(~info.FlagDone && ~info.FlagAllowed && info.FlagDryRun && ~isempty(info.Refused));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% BUG cases
% (none)

%% Nothing is left open
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore && numel(timerfindall) == numTimersBefore);

%% Fail conditions
if 1==0
    %% Answers with no field Fingerprint
    fcn_CarMesh3D_actionSaveReviewAnswers(workingFolder, libraryFolder, struct('Key', 'overall', 'Answer', 'Yes'));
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

%% fcn_INTERNAL_mustBeTemp
function fcn_INTERNAL_mustBeTemp(tempRoot, varargin)
% Stops unless every folder given, made canonical, lies inside tempdir's
% canonical path: no test may hand an action a folder of the repo
for ith_folder = 1:numel(varargin)
    canonical = char(java.io.File(char(varargin{ith_folder})).getCanonicalPath());
    assert(startsWith(lower(canonical), [lower(tempRoot) filesep]), 'This folder is not under tempdir, so no action may be given it: %s', canonical);
end
end % Ends fcn_INTERNAL_mustBeTemp

%% fcn_INTERNAL_act
function varargout = fcn_INTERNAL_act(tempRoot, actionFunction, folderOne, folderTwo, varargin)
% Calls an action on two folders, and refuses any folder that is not
% under tempdir
fcn_INTERNAL_mustBeTemp(tempRoot, folderOne, folderTwo);
[varargout{1:nargout}] = actionFunction(folderOne, folderTwo, varargin{:});
end % Ends fcn_INTERNAL_act

%% fcn_INTERNAL_bytes
function listing = fcn_INTERNAL_bytes(folder)
% Every file under a folder as lines of text in a fixed order: its name
% inside the folder, its length, a hash of its bytes and its time of last
% change. The same lines before and after mean that nothing in it was
% written, added or removed.
entries = dir(fullfile(folder, '**', '*'));
entries = entries(~[entries.isdir]);
listing = cell(numel(entries), 1);
for ith_entry = 1:numel(entries)
    fullName = fullfile(entries(ith_entry).folder, entries(ith_entry).name);
    fileID = fopen(fullName, 'r');
    bytes = fread(fileID, Inf, '*uint8');
    fclose(fileID);
    digest = java.security.MessageDigest.getInstance('MD5');
    if ~isempty(bytes)
        digest.update(bytes);
    end
    listing{ith_entry} = sprintf('%s|%d|%s|%.6f', fullName(numel(folder) + 2:end), numel(bytes), ...
        sprintf('%02x', typecast(digest.digest(), 'uint8')), entries(ith_entry).datenum);
end
listing = sort(listing);
end % Ends fcn_INTERNAL_bytes
