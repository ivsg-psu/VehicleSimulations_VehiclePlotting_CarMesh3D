% script_test_fcn_CarMesh3D_processCases.m
% Tests fcn_CarMesh3D_processCases
% The catalogue of process test cases: fast checks of the list itself,
% with no window and no vehicle. (The cases are made by pressing the
% windows in script_test_fcn_CarMesh3D_processCasePress.)

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processCases
%   % * First write (drafted with Claude)
%   % * After the supervisor's review: the exact number of cases and a
%   %   % least number per row; the state before the action; the journal;
%   %   % a refused action keeps every file; tags on what was seen
%   % * After the second review: the allowed tags are DF01 to DF23; a
%   %   % repair that replaces the working copy states no journal count;
%   %   % the commit case and two repair cases are checked by name
%   % * Row TR16 (drafted with Claude): 36 rows; TR02 needs four cases
%   %   % and TR16 two; TR16 is a writing row

% TO-DO:
%
% (none)

%% Set up the workspace
close all;

%% DEMO case: the catalogue, with its coverage count printed
figNum = 10001;
titleString = sprintf('DEMO case: the catalogue, with its coverage count printed');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% FigNum: given, so the coverage count is printed (nothing is plotted)
[cases, rows] = fcn_CarMesh3D_processCases(FigNum=figNum);

% One case, found by its name
oneCase = cases(strcmp({cases.ID}, 'TC-TR04-a'));

% Check variable types and sizes
assert(isstruct(cases) && iscolumn(cases) && numel(cases) == 74);
assert(isstruct(rows) && numel(rows) == 36);   % (35 until 2026-12-27, when row TR16 was added)
assert(isscalar(oneCase));

% Check variable values: gate 1 answered Yes on a fresh working copy
assert(strcmp(oneCase.Row, 'TR04') && strcmp(oneCase.Action, 'gate1Yes') && isempty(oneCase.Start));
assert(isequal(oneCase.ExpectedBefore.Gates, {'stale', 'held', 'held', 'held', 'held', 'held'}));
assert(isequal(oneCase.Expected.Gates, {'passed', 'stale', 'held', 'held', 'held', 'held'}));
assert(isequal(oneCase.Expected.Steps, {'done', 'done', 'done', 'done', 'done', 'done', 'notDone'}));
assert(oneCase.Expected.JournalLines == 1 && any(strcmp(oneCase.Expected.FilesChange, 'Journal')));

% Nothing is plotted
assert(isempty(findobj('Number',figNum)));

%% TEST case: the rows are the design file's, each once
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: the rows\n', figNum);
[cases, rows] = fcn_CarMesh3D_processCases;
wantedRows = [arrayfun(@(n) sprintf('TR%02d', n), 1:16, 'UniformOutput', false), ...
    arrayfun(@(n) sprintf('FT%02d', n), 1:6, 'UniformOutput', false), ...
    arrayfun(@(n) sprintf('ON%02d', n), [1 2 4 5 6 7 8 9 10], 'UniformOutput', false), ...
    arrayfun(@(n) sprintf('ERR%02d', n), 1:5, 'UniformOutput', false)];
assert(isequal({rows.ID}, wantedRows));
assert(all(isfield(rows, {'ID', 'Table', 'Description'})));
assert(all(ismember({rows.Table}, {'transition', 'forbidden', 'repair', 'error'})));
assert(all(cellfun(@(text) ischar(text) && ~isempty(text) && ~contains(text, newline), {rows.Description})));
assert(isempty(findobj('Number',figNum)));

%% TEST case: IDs are unique; every row has its least number of cases; every case's row is a row
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: IDs and rows\n', figNum);
caseIDs = {cases.ID};
caseRows = {cases.Row};
assert(numel(unique(caseIDs)) == numel(caseIDs), 'A case ID is used twice.');
casesWithNoRow = caseIDs(~ismember(caseRows, {rows.ID}));
assert(isempty(casesWithNoRow), 'Cases whose row is not a row: %s', strjoin(casesWithNoRow, ', '));
% (the least number of cases of a row: one, and more where the row has an
% allowed and a refused side, several files, or one case per repair)
leastCases = {'TR02', 4; 'TR16', 2; 'TR03', 2; 'TR04', 2; 'TR06', 2; 'TR07', 2; 'TR09', 2; 'TR10', 2; 'TR11', 3; 'TR13', 7; ...
    'FT01', 2; 'ON01', 2; 'ERR03', 6; 'ERR05', 4};
for ithRow = 1:numel(rows)
    least = 1;
    match = find(strcmp(leastCases(:,1), rows(ithRow).ID), 1);
    if ~isempty(match)
        least = leastCases{match, 2};
    end
    assert(nnz(strcmp(caseRows, rows(ithRow).ID)) >= least, 'The row %s has fewer than %d case(s).', rows(ithRow).ID, least);
end
% (the ID names its row: TC-<row>-<letter>)
for ithCase = 1:numel(cases)
    assert(~isempty(regexp(cases(ithCase).ID, ['^TC-' cases(ithCase).Row '-[a-z]$'], 'once')), ...
        'The case ID %s is not TC-<row>-<letter> for its row %s.', cases(ithCase).ID, cases(ithCase).Row);
end
assert(isempty(findobj('Number',figNum)));

%% TEST case: every field is present and of the right type
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: fields and types\n', figNum);
caseFields = {'ID', 'Row', 'Title', 'Start', 'ExpectedBefore', 'Action', 'Expected', 'Source', 'FlagPressable', 'SeenToday', 'SeenTags', 'SeenNote'};
beforeFields = {'Gates', 'Steps', 'Class', 'Finding'};
expectedFields = {'FlagRefused', 'Gates', 'Steps', 'Class', 'Finding', 'FindingFile', 'FilesChange', 'FilesKeep', 'LibraryChange', ...
    'LibraryKeep', 'JournalLines', 'NumSetAside', 'FlagSetAsideUnchanged', 'FlagApprovalRestedOn', 'KeptInVersions'};
gateWords = {'', 'notChecked', 'passed', 'failed', 'stale', 'implied', 'held'};   % (design file, section 6.3)
stepWords = {'', 'cannotStart', 'notDone', 'done', 'outOfDate'};
fileKeys = {'Labels', 'Flips', 'Lamps', 'Mesh', 'Answers', 'BuildRecord', 'Journal'};
findingFiles = {'', 'Answers', 'Flips', 'Labels', 'Lamps', 'Mesh', 'Parameters', 'RawMesh', 'Stage1'};
assert(all(isfield(cases, caseFields)));
for ithCase = 1:numel(cases)
    thisCase = cases(ithCase);
    where = thisCase.ID;
    assert(ischar(thisCase.Title) && ~isempty(thisCase.Title), '%s: Title', where);
    assert(iscellstr(thisCase.Start) && (isempty(thisCase.Start) || isrow(thisCase.Start)), '%s: Start', where);
    assert(ischar(thisCase.Action) && ~isempty(thisCase.Action), '%s: Action', where);
    assert(ischar(thisCase.Source) && ~isempty(thisCase.Source), '%s: Source', where);
    assert(islogical(thisCase.FlagPressable) && isscalar(thisCase.FlagPressable), '%s: FlagPressable', where);
    assert(ischar(thisCase.SeenNote) && iscellstr(thisCase.SeenTags), '%s: SeenNote, SeenTags', where);
    % The two states: before and after the action
    states = {thisCase.ExpectedBefore, thisCase.Expected};
    assert(isstruct(states{1}) && isscalar(states{1}) && all(isfield(states{1}, beforeFields)), '%s: ExpectedBefore', where);
    assert(isstruct(states{2}) && isscalar(states{2}) && all(isfield(states{2}, expectedFields)), '%s: Expected', where);
    for ithState = 1:2
        state = states{ithState};
        assert(any(strcmp(state.Class, {'nominal', 'offNominal', 'error'})), '%s: Class', where);
        if strcmp(state.Class, 'error')
            % (a folder classed error: no step and no gate has a state)
            assert(isequal(state.Gates, 'none') && isequal(state.Steps, 'none'), '%s: an error state with step or gate states', where);
        else
            assert(iscellstr(state.Gates) && isequal(size(state.Gates), [1 6]) && all(ismember(state.Gates, gateWords)), '%s: Gates', where);
            assert(iscellstr(state.Steps) && isequal(size(state.Steps), [1 7]) && all(ismember(state.Steps, stepWords)), '%s: Steps', where);
            % (rule R7 in every state: below a gate that is known not to be
            % passed or implied, every gate that is stated is held)
            firstNotPassed = find(ismember(state.Gates, {'notChecked', 'failed', 'stale', 'held'}), 1);
            if ~isempty(firstNotPassed)
                below = state.Gates(firstNotPassed + 1:end);
                assert(all(ismember(below, {'held', ''})), '%s: a gate below a gate that is not passed is not held (R7)', where);
            end
        end
        % (an off-nominal state names its repair row, and only it does)
        assert(ischar(state.Finding) && strcmp(state.Class, 'offNominal') == ~isempty(state.Finding), '%s: Finding and Class', where);
        if ~isempty(state.Finding)
            assert(any(strcmp(state.Finding, {rows.ID})), '%s: Finding is not a row', where);
        end
    end
    expected = thisCase.Expected;
    assert(islogical(expected.FlagRefused) && isscalar(expected.FlagRefused), '%s: FlagRefused', where);
    assert(islogical(expected.FlagSetAsideUnchanged) && islogical(expected.FlagApprovalRestedOn), '%s: flags', where);
    assert(any(strcmp(expected.FindingFile, findingFiles)), '%s: FindingFile', where);
    lists = {expected.FilesChange, expected.FilesKeep, expected.LibraryChange, expected.LibraryKeep};
    for ithList = 1:numel(lists)
        assert(iscell(lists{ithList}) && all(ismember(lists{ithList}, fileKeys)), '%s: a file list', where);
    end
    assert(isempty(intersect(expected.FilesChange, expected.FilesKeep)), '%s: a file both changed and kept', where);
    assert(isempty(intersect(expected.LibraryChange, expected.LibraryKeep)), '%s: a library file both changed and kept', where);
    assert(iscell(expected.KeptInVersions) && all(ismember(expected.KeptInVersions, [fileKeys, {'Script'}])), '%s: KeptInVersions', where);
    % (the journal: one line, unchanged, or not fixed; the file lists agree with it)
    assert(isscalar(expected.JournalLines) && (isnan(expected.JournalLines) || any(expected.JournalLines == [0 1])), '%s: JournalLines', where);
    assert(isequal(expected.JournalLines, 1) == any(strcmp(expected.FilesChange, 'Journal')), '%s: JournalLines and FilesChange', where);
    assert(isequal(expected.JournalLines, 0) == any(strcmp(expected.FilesKeep, 'Journal')), '%s: JournalLines and FilesKeep', where);
    assert(isscalar(expected.NumSetAside) && (isnan(expected.NumSetAside) || expected.NumSetAside >= 0), '%s: NumSetAside', where);
    % (a refused action writes nothing: every file kept, in both copies, the journal too)
    if expected.FlagRefused
        assert(isempty(setdiff(fileKeys, expected.FilesKeep)) && isempty(setdiff(fileKeys, expected.LibraryKeep)) ...
            && isempty(expected.FilesChange) && isempty(expected.LibraryChange), '%s: refused, yet a file may change', where);
        % (and it leaves the state as it was)
        assert(isequal(expected.Gates, thisCase.ExpectedBefore.Gates) && isequal(expected.Steps, thisCase.ExpectedBefore.Steps), ...
            '%s: refused, yet the state changes', where);
    end
    % (an error names the file that is wrong)
    if strcmp(expected.Class, 'error')
        assert(~isempty(expected.FindingFile), '%s: an error with no file named', where);
    end
    % (the expectation is never read from a window)
    assert(~contains(lower(thisCase.Source), 'window showed') && ~contains(lower(thisCase.Source), 'seen'), '%s: Source', where);
end
assert(isempty(findobj('Number',figNum)));

%% TEST case: the rows that write expect a journal line; the rows that write nothing expect none
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: the journal\n', figNum);
writingRows = {'TR02', 'TR16', 'TR04', 'TR05', 'TR06', 'TR07', 'TR08', 'TR09', 'TR10', 'TR11', 'TR13'};
for ithRow = 1:numel(writingRows)
    ofRow = cases(strcmp({cases.Row}, writingRows{ithRow}));
    % (but for a case whose working copy is replaced by a new one, which
    % has no line count to compare with: it states the set-aside folder)
    allowed = ofRow(arrayfun(@(oneOf) ~oneOf.Expected.FlagRefused && isnan(oneOf.Expected.NumSetAside), ofRow));
    assert(~isempty(allowed) && all(arrayfun(@(oneOf) isequal(oneOf.Expected.JournalLines, 1), allowed)), ...
        'The row %s has an allowed case that does not expect exactly one journal line.', writingRows{ithRow});
end
quietRows = {'TR03', 'TR15', 'FT01', 'FT02', 'FT03', 'FT04', 'FT05', 'FT06'};
for ithRow = 1:numel(quietRows)
    ofRow = cases(strcmp({cases.Row}, quietRows{ithRow}));
    assert(all(arrayfun(@(oneOf) isequal(oneOf.Expected.JournalLines, 0), ofRow)), ...
        'The row %s has a case that does not expect the journal unchanged.', quietRows{ithRow});
end
% (every repair case: the finding gone, one journal line)
repairCases = cases(strcmp({cases.Row}, 'TR13'));
for ithCase = 1:numel(repairCases)
    assert(strcmp(repairCases(ithCase).ExpectedBefore.Class, 'offNominal') && strcmp(repairCases(ithCase).Expected.Class, 'nominal'));
    assert(startsWith(repairCases(ithCase).Action, 'repair:') && strcmp(repairCases(ithCase).Action(8:end), repairCases(ithCase).ExpectedBefore.Finding));
end
% (a repair never runs on the library copy: 6.8, rule 2)
assert(all(arrayfun(@(oneOf) isempty(oneOf.Expected.LibraryChange), repairCases)));
% (by name: the commit makes the library's journal change too, and keeps
% the lamp functions in both copies; the script's repair leaves gate 2
% stale; the library-changed folder is next to "nothing to commit")
commitCase = cases(strcmp({cases.ID}, 'TC-TR11-a'));
assert(any(strcmp(commitCase.Expected.LibraryChange, 'Journal')) && any(strcmp(commitCase.Expected.LibraryKeep, 'Lamps')) ...
    && any(strcmp(commitCase.Expected.FilesKeep, 'Lamps')));
scriptRepair = cases(strcmp({cases.ID}, 'TC-TR13-g'));
assert(isequal(scriptRepair.Expected.Gates, {'passed', 'stale', 'held', 'held', 'held', 'held'}));
libraryRepair = cases(strcmp({cases.ID}, 'TC-TR13-e'));
assert(isempty(setdiff(fileKeys, libraryRepair.Expected.LibraryKeep)) && isnan(libraryRepair.Expected.JournalLines));
libraryChanged = cases(strcmp({cases.ID}, 'TC-ON08-a'));
assert(strcmp(libraryChanged.Expected.Steps{7}, 'done') && isequal(libraryRepair.ExpectedBefore.Steps, libraryChanged.Expected.Steps));
repairFindings = arrayfun(@(oneOf) oneOf.ExpectedBefore.Finding, repairCases, 'UniformOutput', false);
assert(isequal(sort(repairFindings(:))', {'ON02', 'ON05', 'ON06', 'ON07', 'ON08', 'ON09', 'ON10'}));
assert(isempty(findobj('Number',figNum)));

%% TEST case: every token is one the header lists
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: tokens\n', figNum);
pressTokens = ['^(open|gate[12](Yes|No)|flips:\d+:\d+|flipsHalf|flipsNone|paint:[A-Za-z]+:\d+|paintNone|paintFix1:[A-Za-z]+:\d+|paintFix1None|' ...
    'build|lampsToggle|approve|commit|discard|reopen|reopenSetAside|tryStep:[1-7]|damage:garbage:(Labels|Flips|Lamps|Mesh|Answers|Stage1)|' ...
    'damage:remove:(Stage1|Parameters|RawMesh)|damage:emptyFilter|damage:lampRename|damage:answerNoFingerprint|' ...
    'damage:flipsNoMatch|damage:unknownGate|damage:missingVariable:(Flips|Labels|Answers)|damage:wrongFields:Flips|putBack)$'];
newOnlyTokens = '^(writeLibrary:[A-Za-z]+|saveLabels:emptyFilter|outsideEdit:[A-Za-z]+|repair:ON\d\d|damage:libraryChanged|damage:partBuilt|damage:scriptNoFlips)$';
for ithCase = 1:numel(cases)
    tokens = [cases(ithCase).Start, {cases(ithCase).Action}];
    flagPress = ~cellfun(@isempty, regexp(tokens, pressTokens, 'once'));
    flagNewOnly = ~cellfun(@isempty, regexp(tokens, newOnlyTokens, 'once'));
    assert(all(flagPress | flagNewOnly), '%s: a token the header does not list', cases(ithCase).ID);
    % (a case is pressable exactly when today's windows can press every one of its tokens)
    assert(cases(ithCase).FlagPressable == all(flagPress), '%s: FlagPressable does not match its tokens', cases(ithCase).ID);
    % (putBack needs a damage before it)
    if any(strcmp(tokens, 'putBack'))
        assert(any(startsWith(tokens(1:find(strcmp(tokens, 'putBack'), 1) - 1), 'damage:')), '%s: putBack with no damage before it', cases(ithCase).ID);
    end
end
assert(nnz([cases.FlagPressable]) == 61);
% (at most three pressable cases hold a build token, which takes minutes)
numBuilds = nnz(arrayfun(@(oneOf) oneOf.FlagPressable && any(strcmp([oneOf.Start, {oneOf.Action}], 'build')), cases));
assert(numBuilds <= 3, '%d pressable cases need a build (at most 3).', numBuilds);
assert(isempty(findobj('Number',figNum)));

%% TEST case: what was seen today: its values, and a tag on every difference
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: seen today\n', figNum);
seenValues = {'agrees', 'differs', 'startNotAsExpected', 'unstable', 'not run'};
% (the allowed tags: the lines DF01 to DF23 of the design file's section
% 6.10, a work item, a finding of the design file, or NEW: for a
% behaviour that is intended and not built)
tagPattern = '^(DF(0[1-9]|1\d|2[0-3])|W\d\d\d|F\d+|NEW:[A-Za-z]+)$';
for ithCase = 1:numel(cases)
    thisCase = cases(ithCase);
    assert(any(strcmp(thisCase.SeenToday, seenValues)), '%s: SeenToday', thisCase.ID);
    if any(strcmp(thisCase.SeenToday, {'differs', 'startNotAsExpected', 'unstable'}))
        assert(~isempty(thisCase.SeenTags), '%s: %s, with no tag', thisCase.ID, thisCase.SeenToday);
        assert(all(~cellfun(@isempty, regexp(thisCase.SeenTags, tagPattern, 'once'))), '%s: a tag that is not DF01 to DF23, W..., F.. or NEW:...', thisCase.ID);
        assert(~isempty(strtrim(thisCase.SeenNote)), '%s: %s, with no note', thisCase.ID, thisCase.SeenToday);
    else
        assert(isempty(thisCase.SeenTags), '%s: %s, with tags', thisCase.ID, thisCase.SeenToday);
    end
    % (a case is 'not run' exactly when it cannot be pressed)
    assert(strcmp(thisCase.SeenToday, 'not run') == ~thisCase.FlagPressable, '%s: pressable and not run, or not pressable and run', thisCase.ID);
end
assert(isempty(findobj('Number',figNum)));

%% TEST case: the coverage count
figNum = 20007;
fprintf(1,'Figure %.0f: TEST case: the coverage count\n', figNum);
fprintf(1, 'Coverage: %d rows, %d cases, %d pressable\n', numel(rows), numel(cases), nnz([cases.FlagPressable]));
for ithValue = 1:numel(seenValues)
    fprintf(1, '  seen today, %-20s %d\n', seenValues{ithValue}, nnz(strcmp({cases.SeenToday}, seenValues{ithValue})));
end
allTags = [cases.SeenTags];
uniqueTags = unique(allTags);
for ithTag = 1:numel(uniqueTags)
    fprintf(1, '  tag %-14s %d case(s)\n', uniqueTags{ithTag}, nnz(arrayfun(@(oneOf) any(strcmp(oneOf.SeenTags, uniqueTags{ithTag})), cases)));
end
rowsNotPressable = {};
for ithRow = 1:numel(rows)
    ofRow = cases(strcmp(caseRows, rows(ithRow).ID));
    fprintf(1, '  %-6s %d case(s), %d pressable\n', rows(ithRow).ID, numel(ofRow), nnz([ofRow.FlagPressable]));
    if ~any([ofRow.FlagPressable])
        rowsNotPressable{end+1} = rows(ithRow).ID; %#ok<SAGROW>
    end
end
fprintf(1, 'Rows with no pressable case (%d): %s\n', numel(rowsNotPressable), strjoin(rowsNotPressable, ', '));
% (the rows with nothing to press in today's windows)
assert(isequal(sort(rowsNotPressable), sort({'FT04', 'FT06', 'ON02', 'ON08', 'ON09', 'ON10', 'TR13'})));
assert(isempty(findobj('Number',figNum)));

%% TEST case: the same list twice
figNum = 20008;
fprintf(1,'Figure %.0f: TEST case: the same list twice\n', figNum);
[casesAgain, rowsAgain] = fcn_CarMesh3D_processCases;
assert(isequaln(casesAgain, cases) && isequal(rowsAgain, rows));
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
fastCases = fcn_CarMesh3D_processCases(FigNum=[]);
assert(isequaln(fastCases, cases));
assert(isempty(findobj('Number',figNum)));

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
fastCases = fcn_CarMesh3D_processCases(FigNum=-1);
assert(isequaln(fastCases, cases));
assert(isempty(findobj('Number',figNum)));

%% BUG cases
% (none)

%% Fail conditions
if 1==0
    %% FigNum is not a number
    fcn_CarMesh3D_processCases(FigNum='one');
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
