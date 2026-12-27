% script_test_fcn_CarMesh3D_processCasePress.m
% Tests fcn_CarMesh3D_processCasePress
% Makes a few quick cases of the process-case catalogue by pressing
% today's main window's own hooks, hidden, on a demo copy of the Fit in
% the temporary folder. None needs a build or the painter (a large
% window): the whole catalogue is run from Claude's work folder
% (scratch\AG1\claudeRun_AG1_v2.m), not from here.
%
% The main window is opened hidden. Run this script where no window may
% appear (matlab -batch), as the repo's other window tests are.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processCasePress
%   % * First write (drafted with Claude)
%   % * Added the case of a saved starting state (StateCache)
%   % * After the supervisor's review: the very lines of the differences
%   %   % of TC-TR06-a; a test folder inside the repo's vehicle folders
%   %   % is refused; a state folder cut short is made again beside it
%   % * After the second review: the group of every "differs"; an error
%   %   % in a Start token; any folder inside the repo refused; a row's
%   %   % button that does open a window (TC-TR09-b)

% TO-DO:
%
% (none)

%% Set up the workspace
close all;

% For automatic testing only: what must be the same afterwards (the
% build's preference, shared with the user's MATLAB; no window; no timer)
flagHadPreference = ispref('CarMesh3D', 'MainLastBuildSeconds');
oldPreference = [];
if flagHadPreference
    oldPreference = getpref('CarMesh3D', 'MainLastBuildSeconds');
end
testRoot = tempname;   % (every case of this script is made in here)
fprintf(1, 'Making the cases in %s (each takes about 15 to 40 s)...\n', testRoot);

%% DEMO case: gate 1 answered No, pressed in today's main window
figNum = 10001;
titleString = sprintf('DEMO case: gate 1 answered No, pressed in today''s main window');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The case, from the catalogue, by its name
cases = fcn_CarMesh3D_processCases;
caseEntry = cases(strcmp({cases.ID}, 'TC-TR06-a'));

% caseEntry: the case to make. TestRoot: the folder it is made in (left
% out: a new folder in the temporary folder). FigNum: given, so each step
% and the result are printed (nothing is plotted)
seen = fcn_CarMesh3D_processCasePress(caseEntry, TestRoot=testRoot, FigNum=figNum);

% Check variable types and sizes
seenFields = {'ID', 'Row', 'CaseRoot', 'LibraryFolder', 'WorkFolder', 'Before', 'After', 'ChangedWork', 'ChangedLibrary', ...
    'NewChanges', 'GoneChanges', 'FlagWentThrough', 'FlagRefused', 'FlagSaidDamaged', 'NumSetAside', 'Notes', 'StartNotDone', ...
    'Seconds', 'ActionSeconds', 'ErrorText', 'Differences', 'DifferenceTags', 'SeenToday', 'Group', 'SetAsideUnchanged', ...
    'SetAsideNote', 'ErrorWhen', 'NumFromCache', 'StatesSaved', 'Timing'};
snapshotFields = {'ActionMarks', 'GateMarks', 'ActionTexts', 'Steps', 'Gates', 'Changes', 'Work', 'Library', 'JournalLines', ...
    'Approval', 'FlagSaidDamaged', 'FlagMarksRead'};
hashFields = {'Labels', 'Flips', 'Lamps', 'Mesh', 'Answers', 'BuildRecord', 'Journal', 'Stage1', 'Parameters', 'RawMesh'};
assert(isstruct(seen) && isscalar(seen) && all(isfield(seen, seenFields)));
assert(all(isfield(seen.Before, snapshotFields)) && all(isfield(seen.After, snapshotFields)));
assert(all(isfield(seen.After.Work, hashFields)) && all(isfield(seen.After.Library, hashFields)));
assert(isequal(size(seen.After.GateMarks), [1 6]) && isequal(size(seen.After.ActionMarks), [1 7]));
assert(isequal(size(seen.After.Gates), [1 6]) && isequal(size(seen.After.Steps), [1 7]));
assert(iscell(seen.Notes) && numel(seen.Notes) == 2);   % (open, then the action)
assert(isscalar(seen.Seconds) && seen.Seconds > 0 && seen.ActionSeconds > 0);
assert(iscellstr(seen.Differences) && iscellstr(seen.DifferenceTags) && numel(seen.Differences) == numel(seen.DifferenceTags));

% Check variable values: the answer was saved, in the working copy only,
% and gate 1 reads failed
assert(isempty(seen.ErrorText), 'The case stopped: %s', seen.ErrorText);
assert(strcmp(seen.ID, 'TC-TR06-a') && strcmp(seen.Row, 'TR06'));
assert(seen.FlagWentThrough && ~seen.FlagRefused);
assert(strcmp(seen.After.Gates{1}, 'failed') && strcmp(seen.After.GateMarks{1}, 'failed'));
assert(isequal(seen.ChangedWork, {'Answers'}) && isempty(seen.ChangedLibrary));
assert(seen.After.JournalLines.Work == seen.Before.JournalLines.Work && seen.Before.JournalLines.Work > 0);
assert(startsWith(seen.CaseRoot, testRoot) && startsWith(seen.WorkFolder, seen.CaseRoot) && startsWith(seen.LibraryFolder, seen.CaseRoot));
assert(isfolder(seen.WorkFolder) && isfolder(seen.LibraryFolder));

% The differences from the expected results, line by line: today's
% window shows gates 3 to 6 passed where they are to be held (W002),
% before and after, and writes no journal line for the answer
wantedLines = {};
wantedTags = {};
moments = {'before the action', 'after the action'};
for ithMoment = 1:2
    for ithGate = 3:6
        wantedLines{end+1} = sprintf('%s, gate %d: expected held, seen implied (mark ''done'')', moments{ithMoment}, ithGate); %#ok<SAGROW>
        wantedTags{end+1} = 'W002'; %#ok<SAGROW>
    end
end
wantedLines{end+1} = 'journal: expected exactly one line added; none was written';
wantedTags{end+1} = 'NEW:journal';
assert(isequal(seen.Differences, wantedLines), 'TC-TR06-a: the differences are not the ones written here:\n%s', strjoin(seen.Differences, newline));
assert(isequal(seen.DifferenceTags, wantedTags));
assert(strcmp(seen.SeenToday, 'differs') && strcmp(seen.Group, 'onlyW002andJournal'));

% What was seen is what the catalogue says was seen today
assert(strcmp(seen.SeenToday, caseEntry.SeenToday), 'TC-TR06-a: seen %s, the catalogue says %s. %s', ...
    seen.SeenToday, caseEntry.SeenToday, strjoin(seen.Differences, '; '));
assert(isempty(setdiff(unique(seen.DifferenceTags), caseEntry.SeenTags)), 'TC-TR06-a: a tag the catalogue does not list');

% No window is left, none is visible, and no timer is left
assert(isempty(findall(groot, 'Type', 'figure')));
assert(isempty(timerfindall));

%% TEST case: a case with nothing to press is refused, before anything is made
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: not pressable\n', figNum);
notPressable = cases(strcmp({cases.ID}, 'TC-FT04-a'));
errorID = '';
try
    fcn_CarMesh3D_processCasePress(notPressable, TestRoot=testRoot);
catch pressError
    errorID = pressError.identifier;
end
assert(strcmp(errorID, 'CarMesh3D:notPressable'));
% (also in fast mode)
errorID = '';
try
    fcn_CarMesh3D_processCasePress(notPressable, TestRoot=testRoot, FigNum=-1);
catch pressError
    errorID = pressError.identifier;
end
assert(strcmp(errorID, 'CarMesh3D:notPressable'));
assert(isempty(dir(fullfile(testRoot, 'TC-FT04-a_*'))));
assert(isempty(findobj('Number',figNum)));

%% TEST case: a token that cannot be pressed stops the case, and every window is still closed
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: clean after an error\n', figNum);
badCase = caseEntry;
badCase.ID = 'TC-TR06-z';
badCase.Action = 'noSuchToken';
seenBad = fcn_CarMesh3D_processCasePress(badCase, TestRoot=testRoot);
assert(contains(seenBad.ErrorText, 'noSuchToken') && strcmp(seenBad.ErrorWhen, 'action'));
assert(strcmp(seenBad.SeenToday, 'differs') && strcmp(seenBad.Group, 'other') && any(contains(seenBad.Differences, 'stopped with an error')));
assert(all(isfield(seenBad.After, snapshotFields)) && seenBad.After.FlagMarksRead && seenBad.Before.FlagMarksRead);
assert(isempty(findall(groot, 'Type', 'figure')));
assert(isempty(timerfindall));
% An error in a Start token is a start that was not made: the case is
% 'startNotAsExpected', never a plain 'differs' of its Action
badStart = caseEntry;
badStart.ID = 'TC-TR06-y';
badStart.Start = {'noSuchToken'};
seenBadStart = fcn_CarMesh3D_processCasePress(badStart, TestRoot=testRoot);
assert(contains(seenBadStart.ErrorText, 'noSuchToken') && strcmp(seenBadStart.ErrorWhen, 'start'));
assert(isscalar(seenBadStart.StartNotDone) && contains(seenBadStart.StartNotDone{1}, 'noSuchToken'));
assert(strcmp(seenBadStart.SeenToday, 'startNotAsExpected') && strcmp(seenBadStart.Group, 'startNotAsExpected'));
assert(~seenBadStart.FlagWentThrough && isempty(seenBadStart.ChangedWork));   % (the Action was never tried)
assert(isempty(findall(groot, 'Type', 'figure')));
assert(isempty(timerfindall));

%% TEST case: a test folder that is the repo, or anywhere inside it, is refused, before anything is made
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: test folders\n', figNum);
repoRoot = fileparts(fileparts(which('fcn_CarMesh3D_processCasePress')));
badFolders = {fullfile(repoRoot, 'Working', 'zzNoSuchTestFolder'), fullfile(repoRoot, 'Data'), ...
    upper(fullfile(repoRoot, 'DataSomeday', 'zzNoSuchTestFolder')), fullfile(repoRoot, 'LargeData', 'a', 'b'), ...
    repoRoot, fullfile(repoRoot, 'Functions'), fullfile(repoRoot, 'Functions', 'zzNoSuchTestFolder'), ...
    fullfile(repoRoot, 'zzNoSuchTestFolder'), fullfile(repoRoot, 'Functions', '..', 'Documents')};
optionNames = {'TestRoot', 'StateCache'};
for ithFolder = 1:numel(badFolders)
    for ithOption = 1:2
        errorID = '';
        try
            fcn_CarMesh3D_processCasePress(caseEntry, optionNames{ithOption}, badFolders{ithFolder}, 'FigNum', -1);
        catch pressError
            errorID = pressError.identifier;
        end
        assert(strcmp(errorID, 'CarMesh3D:badTestFolder'), '%s=%s was not refused', optionNames{ithOption}, badFolders{ithFolder});
    end
end
% (nothing was made there)
assert(~isfolder(fullfile(repoRoot, 'Working', 'zzNoSuchTestFolder')) && ~isfolder(fullfile(repoRoot, 'DataSomeday', 'zzNoSuchTestFolder')) ...
    && ~isfolder(fullfile(repoRoot, 'LargeData', 'a')) && ~isfolder(fullfile(repoRoot, 'Functions', 'zzNoSuchTestFolder')) ...
    && ~isfolder(fullfile(repoRoot, 'zzNoSuchTestFolder')));
assert(isempty(dir(fullfile(repoRoot, 'TC-*'))) && isempty(dir(fullfile(repoRoot, 'Functions', 'TC-*'))));
assert(isempty(findobj('Number',figNum)));

%% TEST case: a row's button that opens a window today is seen to open it (TC-TR09-b)
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: a step that opens\n', figNum);
% (The refusals of TC-FT03-a and TC-FT02-a below would also be "seen" if
% pressing a row's button did nothing at all. Here the same token opens
% a window: Wire the lamps opens with gate 1 failed, where the intended
% rule refuses it: the design file's DF03.)
openingCase = cases(strcmp({cases.ID}, 'TC-TR09-b'));
seenOpening = fcn_CarMesh3D_processCasePress(openingCase, TestRoot=testRoot);
assert(isempty(seenOpening.ErrorText), 'The case stopped: %s', seenOpening.ErrorText);
assert(seenOpening.FlagWentThrough && ~seenOpening.FlagRefused);
assert(any(contains(seenOpening.Notes, 'action tryStep:5: window opened=1')));
assert(isempty(seenOpening.ChangedWork) && isempty(seenOpening.ChangedLibrary));
assert(any(strcmp(seenOpening.Differences, 'expected refused; the action went through')));
assert(strcmp(seenOpening.SeenToday, 'differs') && strcmp(seenOpening.Group, 'other'));
assert(strcmp(seenOpening.SeenToday, openingCase.SeenToday) && any(strcmp(openingCase.SeenTags, 'DF03')));
assert(isempty(findobj('Number',figNum)));
assert(isempty(findall(groot, 'Type', 'figure')) && isempty(timerfindall));

%% TEST case: a saved starting state (StateCache) gives the same result as pressing the Start
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: saved starting states\n', figNum);
cachedCase = cases(strcmp({cases.ID}, 'TC-FT02-a'));   % (Start: gate 1 answered Yes; Action: Build asked for)
% Cold: the Start is pressed and its state saved
firstCache = fullfile(testRoot, 'states');   % (test data, in the temporary folder)
seenFirst = fcn_CarMesh3D_processCasePress(cachedCase, TestRoot=testRoot, StateCache=firstCache);
assert(isempty(seenFirst.ErrorText), 'A case stopped: %s', seenFirst.ErrorText);
assert(seenFirst.NumFromCache == 0 && isscalar(seenFirst.StatesSaved));
assert(isfile(fullfile(seenFirst.StatesSaved{1}, 'complete.txt')) && startsWith(seenFirst.StatesSaved{1}, firstCache));
% A state folder that was cut short (it has no complete.txt) is not
% used, not written into and not removed: the state is made again in a
% new folder beside it. Here the cut-short folder is an empty one of the
% same name, in a second cache.
stateCache = fullfile(testRoot, 'statesCutShort');
[~, stateName] = fileparts(seenFirst.StatesSaved{1});
cutShortFolder = fullfile(stateCache, stateName);
mkdir(cutShortFolder);
seenCold = fcn_CarMesh3D_processCasePress(cachedCase, TestRoot=testRoot, StateCache=stateCache);
assert(isempty(seenCold.ErrorText), 'A case stopped: %s', seenCold.ErrorText);
assert(seenCold.NumFromCache == 0 && isscalar(seenCold.StatesSaved) && strcmp(seenCold.StatesSaved{1}, [cutShortFolder '_2']));
assert(isfolder(cutShortFolder) && numel(dir(cutShortFolder)) == 2);   % (still there, still empty: only . and ..)
% Warm: the state is copied in, and the Start is not pressed
seenWarm = fcn_CarMesh3D_processCasePress(cachedCase, TestRoot=testRoot, StateCache=stateCache);
assert(isempty(seenWarm.ErrorText), 'A case stopped: %s', seenWarm.ErrorText);
assert(seenWarm.NumFromCache == 1 && isempty(seenWarm.StatesSaved));
assert(any(contains(seenWarm.Notes, [cutShortFolder '_2'])));
% (the same marks, texts and lists, before and after the Action)
sameFields = {'ActionMarks', 'GateMarks', 'ActionTexts', 'Steps', 'Gates', 'Changes'};
others = {seenFirst, seenCold};
for ithOther = 1:2
    for ithField = 1:numel(sameFields)
        assert(isequal(others{ithOther}.Before.(sameFields{ithField}), seenWarm.Before.(sameFields{ithField})), 'before: %s differs', sameFields{ithField});
        assert(isequal(others{ithOther}.After.(sameFields{ithField}), seenWarm.After.(sameFields{ithField})), 'after: %s differs', sameFields{ithField});
    end
    assert(isequal(others{ithOther}.ChangedWork, seenWarm.ChangedWork) && isequal(others{ithOther}.ChangedLibrary, seenWarm.ChangedLibrary));
    assert(others{ithOther}.FlagRefused == seenWarm.FlagRefused && isequal(others{ithOther}.StartNotDone, seenWarm.StartNotDone));
    assert(strcmp(others{ithOther}.SeenToday, seenWarm.SeenToday) && isequal(others{ithOther}.Differences, seenWarm.Differences));
end
% (the copied files are the saved ones, byte for byte)
assert(isequal(seenCold.Before.Work, seenWarm.Before.Work) && isequal(seenCold.Before.Library, seenWarm.Before.Library));
% (and the result is what the catalogue says was seen today)
assert(strcmp(seenWarm.SeenToday, cachedCase.SeenToday), 'TC-FT02-a: seen %s, the catalogue says %s. %s', ...
    seenWarm.SeenToday, cachedCase.SeenToday, strjoin(seenWarm.Differences, '; '));
% (the build was refused, and the only differences are the gates not shown held)
assert(seenWarm.FlagRefused && strcmp(seenWarm.SeenToday, 'differs') && strcmp(seenWarm.Group, 'onlyW002') && strcmp(seenCold.Group, 'onlyW002'));
% (with no StateCache, nothing is saved or used)
assert(seen.NumFromCache == 0 && isempty(seen.StatesSaved));
assert(isempty(findobj('Number',figNum)));
assert(isempty(findall(groot, 'Type', 'figure')) && isempty(timerfindall));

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
% (TR01: opening the main window makes a working copy equal to the library's)
openCase = cases(strcmp({cases.ID}, 'TC-TR01-a'));
seenOpen = fcn_CarMesh3D_processCasePress(openCase, TestRoot=testRoot, FigNum=[]);
assert(isempty(seenOpen.ErrorText), 'The case stopped: %s', seenOpen.ErrorText);
assert(isempty(seenOpen.After.Changes) && strcmp(seenOpen.After.Steps{7}, 'done'));
assert(strcmp(seenOpen.Before.Work.Mesh, 'none') && strcmp(seenOpen.After.Work.Mesh, seenOpen.After.Library.Mesh));
assert(isempty(seenOpen.ChangedLibrary));
assert(strcmp(seenOpen.SeenToday, openCase.SeenToday), 'TC-TR01-a: seen %s, the catalogue says %s. %s', ...
    seenOpen.SeenToday, openCase.SeenToday, strjoin(seenOpen.Differences, '; '));
assert(strcmp(seenOpen.SeenToday, 'differs') && strcmp(seenOpen.Group, 'onlyW002') && numel(seenOpen.Differences) == 4);
assert(~seenOpen.Before.FlagMarksRead && seenOpen.After.FlagMarksRead);   % (no window before the action)
assert(isempty(findobj('Number',figNum)));
assert(isempty(findall(groot, 'Type', 'figure')) && isempty(timerfindall));

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
% (FT03: Turn Faces Outward does not open while gate 1 is not passed)
lockedCase = cases(strcmp({cases.ID}, 'TC-FT03-a'));
seenLocked = fcn_CarMesh3D_processCasePress(lockedCase, TestRoot=testRoot, FigNum=-1);
assert(isempty(seenLocked.ErrorText), 'The case stopped: %s', seenLocked.ErrorText);
assert(seenLocked.FlagRefused && isempty(seenLocked.ChangedWork) && isempty(seenLocked.ChangedLibrary));
assert(isequal(seenLocked.Before.GateMarks, seenLocked.After.GateMarks));
assert(seenLocked.After.JournalLines.Work == seenLocked.Before.JournalLines.Work);
assert(strcmp(seenLocked.SeenToday, lockedCase.SeenToday), 'TC-FT03-a: seen %s, the catalogue says %s. %s', ...
    seenLocked.SeenToday, lockedCase.SeenToday, strjoin(seenLocked.Differences, '; '));
assert(strcmp(seenLocked.SeenToday, 'differs') && strcmp(seenLocked.Group, 'onlyW002') && all(strcmp(seenLocked.DifferenceTags, 'W002')));
assert(any(contains(seenLocked.Notes, 'action tryStep:2: window opened=0')));
assert(isempty(findobj('Number',figNum)));
assert(isempty(findall(groot, 'Type', 'figure')) && isempty(timerfindall));

% After every case of this script: nothing visible, no timer, and the
% build's shared preference as it was
assert(isempty(findall(groot, 'Type', 'figure', 'Visible', 'on')));
assert(isempty(timerfindall));
assert(ispref('CarMesh3D', 'MainLastBuildSeconds') == flagHadPreference);
if flagHadPreference
    assert(isequal(getpref('CarMesh3D', 'MainLastBuildSeconds'), oldPreference));
end

%% BUG cases
% (none)

%% Fail conditions
if 1==0
    %% Not a case
    fcn_CarMesh3D_processCasePress(3);

    %% A case with nothing to press in today's windows
    fcn_CarMesh3D_processCasePress(cases(strcmp({cases.ID}, 'TC-FT04-a')));

    %% A test folder inside the repo's vehicle folders
    fcn_CarMesh3D_processCasePress(caseEntry, TestRoot=fullfile(repoRoot, 'Working'));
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

% (none)
