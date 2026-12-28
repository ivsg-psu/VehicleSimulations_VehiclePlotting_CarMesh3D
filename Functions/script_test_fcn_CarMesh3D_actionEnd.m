% script_test_fcn_CarMesh3D_actionEnd.m
% Tests fcn_CarMesh3D_actionEnd: the second shared part of every action
% of layer 4 (the state after, and the check of the promises of the
% action's row of the transitions table).
%
% EVERYTHING IS DONE IN A NEW FOLDER UNDER tempdir, on demo copies of
% 2009_Honda_Fit_Sport: one demo copy stands in as the LIBRARY's copy, in
% <test folder>\Library\<ID>, and the working copy is made beside it by
% fcn_CarMesh3D_actionMakeWorkingCopy, in <test folder>\Working\<ID>. No
% folder inside the repo is ever handed to an action: every folder is
% checked against tempdir first.
%
% The promises are broken ON PURPOSE here, by changing files of the test's
% own copies by hand between begin and end; the test checks that each is
% reported in info.Broken and that nothing is "repaired".
%
% A full gather takes about 15 seconds, and this script makes about six
% of them: expect about two minutes. The test folder is left where it is:
% nothing is deleted by code. Its path is printed.

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_actionEnd
%   % * First write (drafted with Claude)
%   % * Ruling RL83 (drafted with Claude): the name Stage1RestedOn's file;
%   %   % a case for info.ScriptLines: allowed for a build's row, as lines
%   %   % and as a count, and a broken promise for any other row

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
testRoot = [tempname '_CarMesh3D_actionEnd'];
mkdir(fullfile(testRoot, 'Library'));
mkdir(fullfile(testRoot, 'Working'));
testRoot = char(java.io.File(testRoot).getCanonicalPath());
fprintf(1, 'The test folder is: %s (it is left there: nothing is deleted by code)\n', testRoot);
demoFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=fullfile(testRoot, 'Library'), FigNum=-1);
libraryFolder = demoFiles.Folder;
workingFolder = fullfile(testRoot, 'Working', vehicleID);
% (NEVER a path inside the repo: every folder handed on starts with tempdir)
fcn_INTERNAL_mustBeTemp(tempRoot, libraryFolder, workingFolder);
assert(~strcmpi(libraryFolder, demoFiles.SourceFolder));
fprintf(1,'Making the working copy (two full gathers, about 35 s)...\n');
[~, copyInfo] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionMakeWorkingCopy, libraryFolder, workingFolder, 'Who', 'TESTER', 'FigNum', -1);
assert(isempty(copyInfo.Refused), 'The working copy could not be made: %s', copyInfo.Refused);
tables = fcn_CarMesh3D_processSteps;

%% DEMO case: an action that was refused ends with the state before, and nothing gathered
figNum = 10001;
titleString = sprintf('DEMO case: an action that was refused ends with the state before');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
fprintf(1,'Asking for a commit of the fresh copy (one full gather, about 15 s)...\n');
listingBefore = fcn_INTERNAL_bytes(testRoot);

% context: what fcn_CarMesh3D_actionBegin returned. Here a commit of a
% fresh copy of the Fit, which is refused: its gates are out of date
context = fcn_CarMesh3D_actionBegin(workingFolder, 'commit', LibraryFolder=libraryFolder);

% info: the action's own account so far; [] for none
[state, info] = fcn_CarMesh3D_actionEnd(context, []);

% Check variable types and sizes
assert(isstruct(state) && isscalar(state) && isstruct(info) && isscalar(info));
assert(all(isfield(info, {'FlagDone', 'Refused', 'Broken', 'NotChecked', 'FilesWritten', 'JournalLinesAdded', 'StateBefore', 'Seconds', ...
    'FlagDryRun', 'FlagAllowed', 'Reason', 'RowID', 'FolderAfter', 'JournalFolder', 'JournalLinesBefore', 'SetAsideFolder', 'ClassAfter'})));
assert(islogical(info.FlagDone) && ischar(info.Refused) && iscell(info.Broken) && iscell(info.NotChecked) && iscell(info.FilesWritten));

% Check variable values: refused, the state before, allowed's reason, nothing broken
assert(~context.FlagAllowed);
assert(~info.FlagDone && ~info.FlagAllowed && strcmp(info.Refused, context.Reason) && isempty(info.Broken));
assert(isequal(state, context.State) && isequal(info.StateBefore, context.State) && info.Seconds > 0);
fprintf(1, 'Refused: %s\n', info.Refused);

% It wrote nothing
assert(isequal(fcn_INTERNAL_bytes(testRoot), listingBefore), 'fcn_CarMesh3D_actionEnd changed a file.');

% Nothing is plotted
assert(isempty(findobj('Number',figNum)));

%% TEST case: a dry run ends with the state before
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: a dry run (one full gather, about 15 s)\n', figNum);
discardContext = fcn_CarMesh3D_actionBegin(workingFolder, 'discard', LibraryFolder=libraryFolder);
assert(discardContext.FlagAllowed, discardContext.Reason);
[state, info] = fcn_CarMesh3D_actionEnd(discardContext, struct('FlagDryRun', true, 'MyOwnField', 7));
assert(~info.FlagDone && info.FlagDryRun && info.FlagAllowed && isempty(info.Refused) && isempty(info.Broken) && info.MyOwnField == 7);
assert(isequal(state, discardContext.State));
assert(isequal(fcn_INTERNAL_bytes(testRoot), listingBefore), 'fcn_CarMesh3D_actionEnd changed a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: the names of the EDIT HERE block are the files layer 1 writes
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: the file names\n', figNum);
carried = discardContext.Before.Working.Files;
existing = fcn_CarMesh3D_recordFiles(workingFolder);
smallID = lower(vehicleID);
assert(existing.Exists.LampFunctions == ismember(['lampfunctions_' smallID '.csv'], carried));
assert(existing.Exists.Answers == ismember(['checks/review_' smallID '.mat'], carried));
assert(existing.Exists.BuildRecord && ismember(['checks/buildinputs_' smallID '.mat'], carried));
[~, restedInfo] = fcn_CarMesh3D_recordRestedOn(workingFolder, 'flips');
assert(restedInfo.Exists == ismember(['checks/flipsrestedon_' smallID '.mat'], carried));
% (the stage-1 cache's rested-on record, ruling RL83: the file name of the
% EDIT HERE block is the one fcn_CarMesh3D_recordRestedOn gives the kind
% 'stage1', read from that function's own list as text)
[~, stageInfo] = fcn_CarMesh3D_recordRestedOn(workingFolder, 'stage1');
assert(stageInfo.Exists == ismember(['checks/stage1restedon_' smallID '.mat'], carried));
assert(contains(fileread(which('fcn_CarMesh3D_recordRestedOn')), '''stage1'', ''checks/stage1RestedOn_%s.mat'''));
assert(~isempty(regexp(fileread(which('fcn_CarMesh3D_actionEnd')), '''Stage1RestedOn'',\s+''file'',\s+''checks/stage1restedon_%s\.mat''', 'once')));
assert(existing.Exists.LampFunctions && existing.Exists.Answers, 'The Fit is expected to have lamp functions and review answers: the cases below change them.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: promises broken on purpose are reported (row TR12: the library must not change)
% (the "action" here does nothing. The test changes the LIBRARY copy by
% hand between begin and end: a new file, and a journal line. Row TR12
% promises: the library does not change; the working copy is gone; no
% journal line.)
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: the library changed by hand (one full gather, about 15 s)\n', figNum);
fileID = fopen(fullfile(libraryFolder, 'addedByTheTest.txt'), 'w');
fprintf(fileID, 'a file the test added to its own library copy\n');
fclose(fileID);
fcn_CarMesh3D_recordJournal(libraryFolder, Action='a line the test added', Who='TESTER');
listingBefore = fcn_INTERNAL_bytes(testRoot);
[state, info] = fcn_CarMesh3D_actionEnd(discardContext, struct('JournalFolder', libraryFolder));
fprintf(1, '%s\n', info.Broken{:});
assert(~info.FlagDone && isempty(info.Refused) && strcmp(info.RowID, 'TR12'));
assert(numel(info.Broken) == 3, 'Three promises were broken on purpose; reported: %d', numel(info.Broken));
assert(nnz(contains(info.Broken, 'the library''s copy') & contains(info.Broken, 'it changed')) == 1);
assert(nnz(contains(info.Broken, 'the working copy as a whole') & contains(info.Broken, 'it is as it was')) == 1);
assert(nnz(contains(info.Broken, 'does not account for') & contains(info.Broken, 'a line the test added')) == 1);
assert(info.JournalLinesAdded == 1);
% (the state after is still worked out: the working copy's, which now has finding ON08: the library changed)
assert(isstruct(state) && strcmp(state.Kind, 'working') && any(strcmp({state.Findings.Code}, 'ON08')));
% (nothing was "repaired": every file is as the test left it)
assert(isequal(fcn_INTERNAL_bytes(testRoot), listingBefore), 'fcn_CarMesh3D_actionEnd changed a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: a line the vehicle's script wrote is allowed for a build's row only (info.ScriptLines)
% (the journal line the test added to the library copy above stands in
% for the line a vehicle's script writes during a build: an Action of its
% own and no file name in its Details. The context is the discard's,
% handed over with the build's row TR08 in place of its own. Handed in as
% info.ScriptLines, the line is accounted for; handed in for row TR12, a
% discard, it is not, and the action is told so.)
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: the script''s journal lines (three full gathers, about 45 s)\n', figNum);
libraryJournal = fcn_CarMesh3D_recordJournal(libraryFolder, FigNum=-1);
scriptLine = libraryJournal(end, :);
assert(scriptLine.Action == "a line the test added");
buildContext = discardContext;
buildContext.Rows = tables.Transitions(strcmp({tables.Transitions.ID}, 'TR08'));
assert(isscalar(buildContext.Rows) && strcmp(buildContext.Rows.ActionKey, 'build'));
listingBefore = fcn_INTERNAL_bytes(testRoot);
% Fires: the line itself is handed in, for a build's row: no line is unaccounted for
[~, info] = fcn_CarMesh3D_actionEnd(buildContext, struct('JournalFolder', libraryFolder, 'ScriptLines', scriptLine), FigNum=-1);
assert(strcmp(info.RowID, 'TR08') && info.JournalLinesAdded == 1);
assert(~any(contains(info.Broken, 'does not account for')) && ~any(contains(info.Broken, 'ScriptLines')), '%s\n', info.Broken{:});
% (the script's line is not the action's own: row TR08 still wants its one line)
assert(nnz(contains(info.Broken, 'gained 0 line(s) of the action''s own') & contains(info.Broken, 'exactly 1')) == 1);
% Fires: the same as a count
[~, info] = fcn_CarMesh3D_actionEnd(buildContext, struct('JournalFolder', libraryFolder, 'ScriptLines', 1), FigNum=-1);
assert(~any(contains(info.Broken, 'does not account for')) && ~any(contains(info.Broken, 'ScriptLines')), '%s\n', info.Broken{:});
% Does not fire: no script line handed in (the line is unaccounted for);
% and handed in for a row that runs no script (TR12, discard): named, and
% the line is still unaccounted for
[~, info] = fcn_CarMesh3D_actionEnd(discardContext, struct('JournalFolder', libraryFolder, 'ScriptLines', scriptLine), FigNum=-1);
assert(strcmp(info.RowID, 'TR12') && ~info.FlagDone);
assert(nnz(contains(info.Broken, 'info.ScriptLines') & contains(info.Broken, 'runs no script') & contains(info.Broken, 'build or importModel')) == 1);
assert(nnz(contains(info.Broken, 'does not account for') & contains(info.Broken, 'a line the test added')) == 1);
assert(isequal(fcn_INTERNAL_bytes(testRoot), listingBefore), 'fcn_CarMesh3D_actionEnd changed a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: promises broken on purpose are reported (row TR11: the lamp functions must not change)
% (the context is the discard's, handed over with the commit's row TR11
% in place of its own, so that a row with watched files and a journal
% line is checked without a commit. The test changes the WORKING copy's
% lamp-functions file by hand. Row TR11 promises: Labels, Flips, Lamps
% and Answers do not change; the library, the working copy and the start
% record change; one journal line.)
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: the lamp functions changed by hand (two full gathers, about 30 s)\n', figNum);
fakeContext = fcn_CarMesh3D_actionBegin(workingFolder, 'discard', LibraryFolder=libraryFolder);
fakeContext.Rows = tables.Transitions(strcmp({tables.Transitions.ID}, 'TR11'));
fileID = fopen(fullfile(workingFolder, sprintf('lampFunctions_%s.csv', vehicleID)), 'a');
fprintf(fileID, '\n');
fclose(fileID);
listingBefore = fcn_INTERNAL_bytes(testRoot);
[~, info] = fcn_CarMesh3D_actionEnd(fakeContext, struct('JournalFolder', libraryFolder));
fprintf(1, '%s\n', info.Broken{:});
assert(~info.FlagDone && strcmp(info.RowID, 'TR11'));
assert(nnz(contains(info.Broken, 'Lamps') & contains(info.Broken, 'it changed')) == 1);
assert(~any(contains(info.Broken, 'Labels')) && ~any(contains(info.Broken, 'Flips')) && ~any(contains(info.Broken, 'Answers')));
assert(nnz(contains(info.Broken, 'the library''s copy') & contains(info.Broken, 'it is as it was')) == 1);
assert(nnz(contains(info.Broken, 'start record') & contains(info.Broken, 'it is as it was')) == 2);   % (WorkingCopy and StartRecord)
assert(nnz(contains(info.Broken, 'gained 0 line(s)') & contains(info.Broken, 'exactly 1')) == 1);
assert(numel(info.Broken) == 5);
% (an action that says it stopped part-way: only what must not change is checked)
[~, info] = fcn_CarMesh3D_actionEnd(fakeContext, struct('JournalFolder', libraryFolder, 'Refused', 'stopped part-way, says the test'), FigNum=-1);
assert(~info.FlagDone && strcmp(info.Refused, 'stopped part-way, says the test') && isscalar(info.Broken) && contains(info.Broken{1}, 'Lamps'));
assert(isequal(fcn_INTERNAL_bytes(testRoot), listingBefore), 'fcn_CarMesh3D_actionEnd changed a file.');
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
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty figNum\n',figNum);
[state, info] = fcn_CarMesh3D_actionEnd(context, [], FigNum=[]);
assert(isequal(state, context.State) && ~info.FlagDone && strcmp(info.Refused, context.Reason));
assert(isempty(findobj('Number',figNum)));

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
[state, info] = fcn_CarMesh3D_actionEnd(context, [], FigNum=-1);
assert(isequal(state, context.State) && ~info.FlagDone && strcmp(info.Refused, context.Reason));
assert(isempty(findobj('Number',figNum)));

%% BUG cases
% (none)

%% Nothing is left open
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore && numel(timerfindall) == numTimersBefore);

%% Fail conditions
if 1==0
    %% A context that is not fcn_CarMesh3D_actionBegin's
    fcn_CarMesh3D_actionEnd(struct('Folder', libraryFolder), []);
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
function listing = fcn_INTERNAL_bytes(folder, flagTimes)
% Every file under a folder as lines of text in a fixed order: its name
% inside the folder, its length and a hash of its bytes, and (unless
% flagTimes is false) its time of last change. The same lines before and
% after mean that nothing in it was written, added or removed.
if nargin < 2
    flagTimes = true;
end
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
    line = sprintf('%s|%d|%s', fullName(numel(folder) + 2:end), numel(bytes), sprintf('%02x', typecast(digest.digest(), 'uint8')));
    if flagTimes
        line = sprintf('%s|%.6f', line, entries(ith_entry).datenum);
    end
    listing{ith_entry} = line;
end
listing = sort(listing);
end % Ends fcn_INTERNAL_bytes
