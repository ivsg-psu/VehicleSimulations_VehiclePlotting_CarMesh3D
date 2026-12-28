% script_test_fcn_CarMesh3D_actionApproveReview.m
% Tests fcn_CarMesh3D_actionApproveReview: the action "approve the review"
% (row TR10 of the transitions table).
%
% EVERYTHING IS DONE IN A NEW FOLDER UNDER tempdir, on demo copies of
% 2009_Honda_Fit_Sport: a demo copy stands in as the LIBRARY's copy, and
% the working copy is made beside it by
% fcn_CarMesh3D_actionMakeWorkingCopy. No folder inside the repo is ever
% handed to an action: every folder is checked against tempdir first. Gates
% 1 and 2 are answered with fcn_CarMesh3D_actionAnswerGate to reach the
% state in which the row allows the approval; the review's own answers are
% those the Fit's file holds.
%
% CASES: refused while gate 1 is out of date (TR10); the library folder
% (FT04); a dry run; a review answer that is a problem (the action's own,
% stricter, refusal); the allowed approval (TR10); the same approval again
% (the writer writes nothing).
%
% The same approval again is done, not refused, and writes nothing (ruling
% RL79). A stale answer is caught by "allowed" (step 6), not by the action
% (ruling RL80).
%
% NOT TESTED: a refusal by the writer (no file it would refuse passes
% "allowed").
%
% A full gather takes about 15 seconds: expect about five minutes. The test
% folder is left where it is. Its path is printed.

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_actionApproveReview
%   % * First write (drafted with Claude)
%   % * The repeat that writes nothing is checked against row TR23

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
testRoot = [tempname '_CarMesh3D_actionApproveReview'];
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

%% TEST case: refused while gate 1 is out of date, and on the library folder
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: two refusals (about 30 s)\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionApproveReview, workingFolder, libraryFolder, 'Who', 'TESTER');
assert(~info.FlagDone && ~info.FlagAllowed && contains(info.Refused, 'TR10') && contains(info.Refused, 'gate 1') && isempty(info.Broken), 'Not refused as expected: %s', info.Refused);
assert(isequal(state, info.StateBefore));
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionApproveReview, libraryFolder, libraryFolder, 'Who', 'TESTER');
assert(~info.FlagDone && ~info.FlagAllowed && contains(info.Refused, 'FT04') && isempty(info.Broken), 'Not refused as expected: %s', info.Refused);
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% For automatic testing only: gates 1 and 2 answered Yes
fprintf(1,'Answering gates 1 and 2 (about 60 s)...\n');
for ith_gate = 1:2
    [~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionAnswerGate, workingFolder, libraryFolder, ith_gate, 'Yes', 'Who', 'TESTER');
    assert(info.FlagDone, 'Gate %d: %s %s', ith_gate, info.Refused, strjoin(info.Broken, ' | '));
end

%% TEST case: a dry run writes nothing
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: a dry run (about 15 s)\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionApproveReview, workingFolder, libraryFolder, 'FlagDryRun', true);
assert(~info.FlagDone && info.FlagDryRun && info.FlagAllowed && isempty(info.Refused) && numel(info.DryRun.Steps) == 1, 'Dry run: %s', info.Refused);
assert(isequal(state, info.StateBefore));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A dry run changed a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: an answer that is a problem refuses the approval
% For automatic testing only: one review answer is made No, on the same
% fingerprint, through layer 1, and made Yes again afterwards
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: a problem answer (about 30 s)\n', figNum);
tables = fcn_CarMesh3D_processSteps(FigNum=-1);
answers = fcn_CarMesh3D_recordAnswers(workingFolder, FigNum=-1);
row = find(ismember(answers.Key, string(tables.ReviewKeys)) & answers.Answer == "Yes" & strlength(answers.Fingerprint) > 0, 1);
assert(~isempty(row), 'The Fit''s review file holds no Yes answer.');
reviewKey = char(answers.Key(row));
fingerprint = char(answers.Fingerprint(row));
fcn_CarMesh3D_recordAnswers(workingFolder, Key=reviewKey, Answer='No', Fingerprint=fingerprint, Who='TESTER', FigNum=-1);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionApproveReview, workingFolder, libraryFolder, 'Who', 'TESTER');
assert(info.FlagAllowed && ~info.FlagDone && contains(info.Refused, 'problem') && isempty(info.Broken), '%s | %s', info.Refused, strjoin(info.Broken, ' | '));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused approval changed a file.');
fcn_CarMesh3D_recordAnswers(workingFolder, Key=reviewKey, Answer='Yes', Fingerprint=fingerprint, Who='TESTER', FigNum=-1);
assert(isempty(findobj('Number',figNum)));

%% DEMO case: approve the review
figNum = 10001;
titleString = sprintf('DEMO case: approve the review');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
fprintf(1,'Approving (two full gathers, about 30 s)...\n');
journalBefore = fcn_CarMesh3D_recordJournal(workingFolder, FigNum=-1);

% For automatic testing only: the two folders are under tempdir
fcn_INTERNAL_mustBeTemp(tempRoot, workingFolder, libraryFolder);

% workingFolder: the vehicle's working copy, where the approval is saved
% libraryFolder: the vehicle's folder in the library (here a demo copy)
% Comment: the reviewer's comment
% Who: who approves
[state, info] = fcn_CarMesh3D_actionApproveReview(workingFolder, libraryFolder, Comment='Looks right.', Who='TESTER');

% Check variable types and sizes
assert(isstruct(state) && isscalar(state) && isstruct(info) && isscalar(info));
fprintf(1, '%s\n', info.Steps{:});

% Check variable values: row TR10
assert(info.FlagDone && isempty(info.Broken), 'Refused "%s"; broken: %s', info.Refused, strjoin(info.Broken, ' | '));
assert(strcmp(info.RowID, 'TR10') && info.JournalLinesAdded == 1);
assert(strcmp(state.Gates(6).State, 'implied') && ~state.Gates(6).FlagHeld, state.Gates(6).Reason);
[answers, summary] = fcn_CarMesh3D_recordAnswers(workingFolder, FigNum=-1);
assert(strcmp(summary.Decision, 'Approve') && strcmp(summary.Who, 'TESTER') && strcmp(summary.Comment, 'Looks right.'));
assert(isequaln(summary.RestedOn, answers));
journal = fcn_CarMesh3D_recordJournal(workingFolder, FigNum=-1);
assert(height(journal) == height(journalBefore) + 1 && strcmp(char(journal.Action(end)), 'reviewed: approved'));
assert(isequal(fcn_INTERNAL_bytes(libraryFolder), libraryBytes), 'The library folder changed.');

% Nothing is plotted
assert(isempty(findobj('Number',figNum)));

%% TEST case: the same approval again writes nothing
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: again (about 30 s)\n', figNum);
everythingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionApproveReview, workingFolder, libraryFolder, 'Comment', 'Looks right.', 'Who', 'TESTER');
assert(info.FlagDone && isempty(info.Refused) && isempty(info.Broken) && strcmp(info.RowID, 'TR23') && info.JournalLinesAdded == 0 ...
    && ~info.Records.Writer.FlagWritten, '%s | %s', info.Refused, strjoin(info.Broken, ' | '));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A repeated approval changed a file.');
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
[~, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionApproveReview, libraryFolder, libraryFolder, 'FlagDryRun', true, 'FigNum', -1);
assert(~info.FlagDone && ~info.FlagAllowed && info.FlagDryRun && ~isempty(info.Refused));
assert(isequal(fcn_INTERNAL_bytes(testRoot), everythingBefore), 'A refused action changed a file.');
assert(isempty(findobj('Number',figNum)));

%% BUG cases
% (none)

%% Nothing is left open
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore && numel(timerfindall) == numTimersBefore);

%% Fail conditions
if 1==0
    %% A working folder that does not exist
    fcn_CarMesh3D_actionApproveReview(fullfile(tempdir, 'noSuchFolder_CarMesh3D', vehicleID), libraryFolder);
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
