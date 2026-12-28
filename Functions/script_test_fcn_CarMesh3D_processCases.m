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
%   % * After the decisions of the afternoon (drafted with Claude): row
%   %   % TR17 with two cases that cannot be pressed (37 rows, 77 cases);
%   %   % TR11 needs four cases (ruling RL7); the tag DF24; by name: a
%   %   % trim paint leaves step 2 done (ruling RL9)
%   % * After the lead's rulings RL18 to RL32 (drafted with Claude): 38
%   %   % rows (ON07 out; ON11, TR18 in), 84 cases; the parts Notice and
%   %   % FilesExist and the word 'notKnown'; a repair may start from a
%   %   % nominal folder with a notice (RL25); the tag DF25; the rulings
%   %   % by name
%   % * After the rulings RL44 to RL54 (drafted with Claude): 85 cases;
%   %   % ON08 changes no word (RL49); TC-TR17-c (RL53)
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processCases
%   % * Plan step P4 (drafted with Claude): 44 rows and 92 cases with rows
%   %   % TR19 to TR24; seven tokens for the new actions; the repair of
%   %   % ON01 is expected refused (ruling RL67), so a repair case that is
%   %   % refused keeps its finding; the new rows by name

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
assert(isstruct(cases) && iscolumn(cases) && numel(cases) == 92);   % (74, then 77 with TC-TR11-d and row TR17, then 84 with the rulings RL18 to RL32, then TC-TR17-c, then 7 for rows TR19 to TR24)
assert(isstruct(rows) && numel(rows) == 44);   % (35, then TR16, TR17; then ON07 withdrawn, ON11 and TR18 added; then TR19 to TR24)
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
wantedRows = [arrayfun(@(n) sprintf('TR%02d', n), 1:24, 'UniformOutput', false), ...
    arrayfun(@(n) sprintf('FT%02d', n), 1:6, 'UniformOutput', false), ...
    arrayfun(@(n) sprintf('ON%02d', n), [1 2 4 5 6 8 9 10 11], 'UniformOutput', false), ...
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
leastCases = {'TR02', 4; 'TR16', 2; 'TR03', 2; 'TR04', 2; 'TR06', 2; 'TR07', 2; 'TR09', 5; 'TR10', 2; 'TR11', 4; 'TR13', 8; 'TR17', 3; 'TR18', 2; 'TR19', 2; ...
    'FT01', 2; 'ON01', 3; 'ON11', 3; 'ERR03', 6; 'ERR05', 4};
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
beforeFields = {'Gates', 'Steps', 'Class', 'Finding', 'Notice'};
expectedFields = {'FlagRefused', 'Gates', 'Steps', 'Class', 'Finding', 'Notice', 'FindingFile', 'FilesExist', 'FilesChange', 'FilesKeep', 'LibraryChange', ...
    'LibraryKeep', 'JournalLines', 'NumSetAside', 'FlagSetAsideUnchanged', 'FlagApprovalRestedOn', 'KeptInVersions'};
% (design file, section 6.3; 'notKnown': no state, ruling RL28)
gateWords = {'', 'notChecked', 'passed', 'failed', 'stale', 'implied', 'held', 'notKnown'};
stepWords = {'', 'cannotStart', 'notDone', 'done', 'outOfDate', 'notKnown'};
existKeys = {'StartRecord', 'RestedOn', 'BuildRecord', 'Stage1'};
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
            firstNotPassed = find(ismember(state.Gates, {'notChecked', 'failed', 'stale', 'held', 'notKnown'}), 1);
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
        % (a notice of the health check is ON02 or nothing, and never makes a class: D022, RL25)
        assert(any(strcmp(state.Notice, {'', 'ON02'})) && ~strcmp(state.Finding, 'ON02'), '%s: Notice', where);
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
    assert(iscell(expected.FilesExist) && all(ismember(expected.FilesExist, existKeys)), '%s: FilesExist', where);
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
writingRows = {'TR02', 'TR16', 'TR04', 'TR05', 'TR06', 'TR07', 'TR08', 'TR09', 'TR10', 'TR11', 'TR13', 'TR17', 'TR18', 'TR19', 'TR24'};
for ithRow = 1:numel(writingRows)
    ofRow = cases(strcmp({cases.Row}, writingRows{ithRow}));
    % (but for a case whose working copy is replaced by a new one, which
    % has no line count to compare with: it states the set-aside folder;
    % and but for a case whose action is a damage or its put-back, which
    % is made by other means and is not the row's action: TC-TR09-c, -d)
    allowed = ofRow(arrayfun(@(oneOf) ~oneOf.Expected.FlagRefused && isnan(oneOf.Expected.NumSetAside) ...
        && ~startsWith(oneOf.Action, 'damage:') && ~strcmp(oneOf.Action, 'putBack'), ofRow));
    assert(~isempty(allowed) && all(arrayfun(@(oneOf) isequal(oneOf.Expected.JournalLines, 1), allowed)), ...
        'The row %s has an allowed case that does not expect exactly one journal line.', writingRows{ithRow});
end
% (the repeats that change nothing, rulings RL79 and RL84: TR21, TR22 and
% TR23 write nothing at all; TR20, the build, is not here: the vehicle's
% own script may add a line, so its journal is not fixed)
quietRows = {'TR03', 'TR15', 'TR21', 'TR22', 'TR23', 'FT01', 'FT02', 'FT03', 'FT04', 'FT05', 'FT06'};
for ithRow = 1:numel(quietRows)
    ofRow = cases(strcmp({cases.Row}, quietRows{ithRow}));
    assert(all(arrayfun(@(oneOf) isequal(oneOf.Expected.JournalLines, 0), ofRow)), ...
        'The row %s has a case that does not expect the journal unchanged.', quietRows{ithRow});
end
% (every repair case: the finding gone, one journal line; but for a repair
% that is refused, which leaves the finding and the class as they were:
% the repair of ON01 until plan step P7, ruling RL67)
repairCases = cases(strcmp({cases.Row}, 'TR13'));
repairFindings = cell(1, numel(repairCases));
refusedRepairs = cell(1, 0);
for ithCase = 1:numel(repairCases)
    before = repairCases(ithCase).ExpectedBefore;
    % (what is repaired: the state's finding, in an off-nominal folder; or
    % the health check's notice, in a nominal one: ruling RL25)
    assert(strcmp(before.Class, 'offNominal') ~= ~isempty(before.Notice), '%s: a repair of a finding and of a notice, or of neither', repairCases(ithCase).ID);
    repairFindings{ithCase} = [before.Finding, before.Notice];
    if repairCases(ithCase).Expected.FlagRefused
        refusedRepairs{end+1} = repairFindings{ithCase}; %#ok<SAGROW>
        assert(strcmp(repairCases(ithCase).Expected.Class, before.Class) && strcmp(repairCases(ithCase).Expected.Finding, before.Finding), ...
            '%s: a refused repair that changes the class or the finding', repairCases(ithCase).ID);
    else
        assert(strcmp(repairCases(ithCase).Expected.Class, 'nominal') && isempty(repairCases(ithCase).Expected.Notice));
    end
    assert(startsWith(repairCases(ithCase).Action, 'repair:') && strcmp(repairCases(ithCase).Action(8:end), repairFindings{ithCase}));
end
assert(isequal(refusedRepairs, {'ON01'}), 'The repairs expected refused: %s (only that of ON01 is, until plan step P7)', strjoin(refusedRepairs, ', '));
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
% (ruling RL49: ON08 changes no word: the state after the damage is the
% state before it, step 7 not done; a commit there is refused though all
% six gates are passed or implied)
assert(strcmp(libraryChanged.Expected.Steps{7}, 'notDone') && isequal(libraryRepair.ExpectedBefore.Steps, libraryChanged.Expected.Steps));
assert(isequal(libraryChanged.Expected.Gates, libraryChanged.ExpectedBefore.Gates) && isequal(libraryChanged.Expected.Steps, libraryChanged.ExpectedBefore.Steps));
libraryCommitCase = cases(strcmp({cases.ID}, 'TC-TR11-d'));
assert(all(ismember(libraryCommitCase.ExpectedBefore.Gates, {'passed', 'implied'})) && strcmp(libraryCommitCase.ExpectedBefore.Steps{7}, 'notDone'));
% (ruling RL53: the import is refused when its inputs are missing)
noInputs = cases(strcmp({cases.ID}, 'TC-TR17-c'));
assert(noInputs.Expected.FlagRefused && strcmp(noInputs.Action, 'import') && any(strcmp(noInputs.Start, 'damage:remove:Parameters')));
assert(isequal(sort(repairFindings(:))', {'ON01', 'ON02', 'ON05', 'ON06', 'ON08', 'ON09', 'ON10', 'ON11'}));
assert(isempty(findobj('Number',figNum)));

%% TEST case: the decisions of 2026-12-27 afternoon, by name (rulings RL1, RL7, RL9)
figNum = 20009;
fprintf(1,'Figure %.0f: TEST case: the rulings RL1, RL7 and RL9, by name\n', figNum);
% (RL9, rule R8 as revised: a body face painted as trim leaves the covers
% the same, so step 2 stays done and step 3 goes out of date; gates 1 and
% 2 keep their states)
trimStale = cases(strcmp({cases.ID}, 'TC-TR16-a'));
assert(isequal(trimStale.Expected.Steps(1:3), {'done', 'done', 'outOfDate'}));
assert(isequal(trimStale.Expected.Gates, trimStale.ExpectedBefore.Gates));
trimPassed = cases(strcmp({cases.ID}, 'TC-TR16-b'));
assert(isequal(trimPassed.Expected.Steps(1:3), {'done', 'done', 'outOfDate'}));
assert(isequal(trimPassed.Expected.Gates, {'passed', 'stale', 'held', 'held', 'held', 'held'}));
assert(isequal(trimPassed.Expected.Gates, trimPassed.ExpectedBefore.Gates));
% (and a body face painted as glass changes the covers: step 2 out of date, gate 1 stale)
glassCases = cases(ismember({cases.ID}, {'TC-TR02-b', 'TC-TR02-d', 'TC-TR02-f'}));
assert(numel(glassCases) == 3);
for ithCase = 1:numel(glassCases)
    assert(strcmp(glassCases(ithCase).Expected.Steps{2}, 'outOfDate') && strcmp(glassCases(ithCase).Expected.Gates{1}, 'stale'));
end
% (what today's window showed for the trim paint is kept, under its tag)
assert(any(strcmp(trimStale.SeenTags, 'DF24')));
% (RL7: a commit is refused when the library changed under the working copy)
libraryCommit = cases(strcmp({cases.ID}, 'TC-TR11-d'));
assert(libraryCommit.Expected.FlagRefused && strcmp(libraryCommit.Action, 'commit') && strcmp(libraryCommit.ExpectedBefore.Finding, 'ON08') ...
    && any(strcmp(libraryCommit.Start, 'damage:libraryChanged')) && any(strcmp(libraryCommit.Start, 'approve')));
% (RL1, D037: the import is allowed with no mesh, and makes the mesh and
% its build record with one journal line, in the working copy only; it is
% refused when a mesh exists; neither case can be pressed today)
importCases = cases(strcmp({cases.Row}, 'TR17'));
importAllowed = importCases(strcmp({importCases.ID}, 'TC-TR17-a'));
importRefused = importCases(strcmp({importCases.ID}, 'TC-TR17-b'));
assert(~importAllowed.Expected.FlagRefused && isequal(importAllowed.Start, {'noMeshVehicle'}) && strcmp(importAllowed.Action, 'import'));
assert(all(ismember({'Mesh', 'BuildRecord', 'Journal'}, importAllowed.Expected.FilesChange)) && isempty(importAllowed.Expected.LibraryChange) ...
    && isempty(setdiff(fileKeys, importAllowed.Expected.LibraryKeep)));
assert(strcmp(importAllowed.Expected.Steps{1}, 'done') && strcmp(importAllowed.Expected.Steps{3}, 'done') && strcmp(importAllowed.Expected.Gates{1}, 'notChecked'));
assert(importRefused.Expected.FlagRefused && strcmp(importRefused.Action, 'import') && strcmp(importRefused.ExpectedBefore.Steps{1}, 'done'));
assert(~any([importCases.FlagPressable]) && all(strcmp({importCases.SeenToday}, 'not run')) && all(contains({importCases.SeenNote}, 'no such step exists')));
assert(isempty(findobj('Number',figNum)));

%% TEST case: the rulings RL18 to RL32, by name
figNum = 20010;
fprintf(1,'Figure %.0f: TEST case: the rulings RL22 to RL30, by name\n', figNum);
byID = @(id) cases(strcmp({cases.ID}, id));
% (RL22: no case and no row of ON07 is left; lamp units that disagree are
% a nominal state with step 5 out of date, and the step's own save is
% allowed there and puts it right)
assert(~any(strcmp({rows.ID}, 'ON07')) && ~any(contains({cases.ID}, 'ON07')) && isempty(byID('TC-TR13-d')));
assert(~any(arrayfun(@(oneOf) strcmp(oneOf.ExpectedBefore.Finding, 'ON07') || strcmp(oneOf.Expected.Finding, 'ON07'), cases)));
lampsOutCase = byID('TC-TR09-c');
assert(strcmp(lampsOutCase.Expected.Class, 'nominal') && strcmp(lampsOutCase.Expected.Steps{5}, 'outOfDate') && isequal(lampsOutCase.Expected.Gates(5:6), {'notChecked', 'held'}));
rewireCase = byID('TC-TR09-e');
assert(~rewireCase.Expected.FlagRefused && strcmp(rewireCase.ExpectedBefore.Class, 'nominal') && strcmp(rewireCase.ExpectedBefore.Steps{5}, 'outOfDate') ...
    && strcmp(rewireCase.Expected.Steps{5}, 'done') && any(strcmp(rewireCase.Expected.FilesChange, 'Lamps')));
% (RL25, D022: ON02 is a notice; the class stays nominal; its repair starts from a nominal folder)
outsideCase = byID('TC-ON02-a');
assert(strcmp(outsideCase.Expected.Class, 'nominal') && strcmp(outsideCase.Expected.Notice, 'ON02') && isempty(outsideCase.Expected.Finding));
noticeRepair = byID('TC-TR13-b');
assert(strcmp(noticeRepair.ExpectedBefore.Class, 'nominal') && strcmp(noticeRepair.ExpectedBefore.Notice, 'ON02') && ~noticeRepair.Expected.FlagRefused);
% (RL23, RL28: no readable stage-1 cache: gates 1 and 2 and step 2 have
% no state, every gate below is held; the repair makes the cache again)
for cacheID = {'TC-ON01-a', 'TC-ON01-c'}
    cacheCase = byID(cacheID{1});
    assert(isequal(cacheCase.Expected.Gates, {'notKnown', 'held', 'held', 'held', 'held', 'held'}) && strcmp(cacheCase.Expected.Steps{2}, 'notKnown') ...
        && strcmp(cacheCase.Expected.Finding, 'ON01'));
end
% (ruling RL67: until plan step P7 that repair is refused, and nothing changes)
cacheRepair = byID('TC-TR13-i');
assert(strcmp(cacheRepair.Action, 'repair:ON01') && cacheRepair.Expected.FlagRefused && strcmp(cacheRepair.Expected.Finding, 'ON01') ...
    && isempty(cacheRepair.Expected.FilesExist) && isempty(cacheRepair.Expected.KeptInVersions) && contains(cacheRepair.Source, 'RL67'));
assert(isequal(cacheRepair.Expected.Gates, cacheRepair.ExpectedBefore.Gates) && strcmp(cacheRepair.Expected.Gates{1}, 'notKnown'));
% (RL24: no start record is finding ON11: a commit is refused, a save is
% allowed, and the repair writes the record)
assert(strcmp(byID('TC-ON11-a').Expected.Finding, 'ON11') && isequal(byID('TC-ON11-a').Expected.Gates, byID('TC-ON11-a').ExpectedBefore.Gates));
assert(byID('TC-ON11-b').Expected.FlagRefused && strcmp(byID('TC-ON11-b').Action, 'commit') && all(ismember(byID('TC-ON11-b').ExpectedBefore.Gates, {'passed', 'implied'})));
assert(~byID('TC-ON11-c').Expected.FlagRefused && strcmp(byID('TC-ON11-c').Expected.Finding, 'ON11') && any(strcmp(byID('TC-ON11-c').Expected.FilesChange, 'Flips')));
assert(isequal(byID('TC-TR13-h').Expected.FilesExist, {'StartRecord'}) && strcmp(byID('TC-TR13-h').Action, 'repair:ON11'));
% (RL27: row TR18, an allowed and a refused side)
assert(~byID('TC-TR18-a').Expected.FlagRefused && any(strcmp(byID('TC-TR18-a').Expected.FilesChange, 'Answers')) && byID('TC-TR18-b').Expected.FlagRefused);
% (RL30, D020, D023, CG18: a fresh working copy holds its three records
% and one journal line: at TR01, after a commit, after a set-aside)
for freshID = {'TC-TR01-a', 'TC-TR11-a', 'TC-TR14-a'}
    freshCase = byID(freshID{1});
    assert(isempty(setdiff({'StartRecord', 'RestedOn', 'BuildRecord'}, freshCase.Expected.FilesExist)) && freshCase.Expected.JournalLines == 1, '%s', freshID{1});
end
assert(isempty(findobj('Number',figNum)));

%% TEST case: rows TR19 to TR24, by name (rulings RL77, RL79, RL84, RL86)
figNum = 20011;
fprintf(1,'Figure %.0f: TEST case: rows TR19 to TR24, by name\n', figNum);
byID = @(id) cases(strcmp({cases.ID}, id));
editAndAnswerFiles = {'Labels', 'Flips', 'Lamps', 'Mesh', 'Answers'};
% (TR19: the same flips saved on changed covers: the flips file keeps its
% bytes, the rested-on record is there, one journal line, step 2 done
% again; refused while gate 1 is not passed)
sameFlips = byID('TC-TR19-a');
assert(~sameFlips.Expected.FlagRefused && strcmp(sameFlips.Action, 'flipsAgain') && strcmp(sameFlips.ExpectedBefore.Steps{2}, 'outOfDate') ...
    && strcmp(sameFlips.ExpectedBefore.Gates{1}, 'passed') && strcmp(sameFlips.Expected.Steps{2}, 'done'));
assert(any(strcmp(sameFlips.Expected.FilesKeep, 'Flips')) && isequal(sameFlips.Expected.FilesChange, {'Journal'}) ...
    && any(strcmp(sameFlips.Expected.FilesExist, 'RestedOn')) && sameFlips.Expected.JournalLines == 1);
assert(byID('TC-TR19-b').Expected.FlagRefused && strcmp(byID('TC-TR19-b').ExpectedBefore.Gates{1}, 'stale'));
% (TR20 to TR23: a repeat that changes nothing is not refused, keeps every
% edit and answer file and the state; TR21 to TR23 keep the journal too)
for repeatID = {'TC-TR20-a', 'TC-TR21-a', 'TC-TR22-a', 'TC-TR23-a'}
    repeatCase = byID(repeatID{1});
    assert(~repeatCase.Expected.FlagRefused && isempty(repeatCase.Expected.FilesChange) && isempty(setdiff([editAndAnswerFiles, {'BuildRecord'}], repeatCase.Expected.FilesKeep)) ...
        && isempty(setdiff(fileKeys, repeatCase.Expected.LibraryKeep)), '%s', repeatID{1});
    assert(isequal(repeatCase.Expected.Gates, repeatCase.ExpectedBefore.Gates) && isequal(repeatCase.Expected.Steps, repeatCase.ExpectedBefore.Steps), '%s: the state changes', repeatID{1});
end
assert(isnan(byID('TC-TR20-a').Expected.JournalLines));
% (TR24: the mesh as it was, the build record written, one journal line,
% step 3 done and gate 3 implied)
sameMesh = byID('TC-TR24-a');
assert(~sameMesh.Expected.FlagRefused && any(strcmp(sameMesh.Expected.FilesKeep, 'Mesh')) && any(strcmp(sameMesh.Expected.FilesChange, 'BuildRecord')) ...
    && sameMesh.Expected.JournalLines == 1 && strcmp(sameMesh.ExpectedBefore.Steps{3}, 'outOfDate') && strcmp(sameMesh.Expected.Steps{3}, 'done') ...
    && strcmp(sameMesh.Expected.Gates{3}, 'implied') && isequal(sameMesh.Expected.Gates(1:2), sameMesh.ExpectedBefore.Gates(1:2)));
% (none of the six rows can be pressed in today's windows)
newRowCases = cases(ismember({cases.Row}, {'TR19', 'TR20', 'TR21', 'TR22', 'TR23', 'TR24'}));
assert(numel(newRowCases) == 7 && ~any([newRowCases.FlagPressable]));
assert(isempty(findobj('Number',figNum)));

%% TEST case: every token is one the header lists
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: tokens\n', figNum);
pressTokens = ['^(open|gate[12](Yes|No)|flips:\d+:\d+|flipsHalf|flipsNone|paint:[A-Za-z]+:\d+|paintNone|paintFix1:[A-Za-z]+:\d+|paintFix1None|' ...
    'build|lampsToggle|approve|commit|discard|reopen|reopenSetAside|tryStep:[1-7]|damage:garbage:(Labels|Flips|Lamps|Mesh|Answers|Stage1)|' ...
    'damage:remove:(Stage1|Parameters|RawMesh)|damage:emptyFilter|damage:lampRename|damage:answerNoFingerprint|' ...
    'damage:flipsNoMatch|damage:unknownGate|damage:missingVariable:(Flips|Labels|Answers)|damage:wrongFields:Flips|putBack)$'];
newOnlyTokens = ['^(writeLibrary:[A-Za-z]+|saveLabels:emptyFilter|outsideEdit:[A-Za-z]+|repair:ON\d\d|damage:libraryChanged|damage:partBuilt|damage:scriptNoFlips|noMeshVehicle|import|lampsRewire|reviewAnswer|damage:noStartRecord|' ...
    'flipsAgain|flipsReorder|buildSame|buildSameMesh|gate[12]YesAgain|reviewAnswerAgain|approveAgain)$'];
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
    % (noMeshVehicle says which vehicle a case starts from: only first)
    assert(~any(strcmp(tokens(2:end), 'noMeshVehicle')), '%s: noMeshVehicle is not the first token', cases(ithCase).ID);
end
assert(nnz([cases.FlagPressable]) == 61);   % (unchanged by the cases added for the rulings: none of them can be pressed; the two of ON07 are now two of TR09)
% (at most three pressable cases hold a build token, which takes minutes)
numBuilds = nnz(arrayfun(@(oneOf) oneOf.FlagPressable && any(strcmp([oneOf.Start, {oneOf.Action}], 'build')), cases));
assert(numBuilds <= 3, '%d pressable cases need a build (at most 3).', numBuilds);
assert(isempty(findobj('Number',figNum)));

%% TEST case: what was seen today: its values, and a tag on every difference
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: seen today\n', figNum);
seenValues = {'agrees', 'differs', 'startNotAsExpected', 'unstable', 'not run'};
% (the allowed tags: the lines DF01 to DF23 of the design file's section
% 6.10, and DF24 and DF25, which the case builder added on 2026-12-27
% for the lead to enter there; a work item, a finding of the design
% file, or NEW: for a behaviour that is intended and not built)
tagPattern = '^(DF(0[1-9]|1\d|2[0-5])|W\d\d\d|F\d+|NEW:[A-Za-z]+)$';
for ithCase = 1:numel(cases)
    thisCase = cases(ithCase);
    assert(any(strcmp(thisCase.SeenToday, seenValues)), '%s: SeenToday', thisCase.ID);
    if any(strcmp(thisCase.SeenToday, {'differs', 'startNotAsExpected', 'unstable'}))
        assert(~isempty(thisCase.SeenTags), '%s: %s, with no tag', thisCase.ID, thisCase.SeenToday);
        assert(all(~cellfun(@isempty, regexp(thisCase.SeenTags, tagPattern, 'once'))), '%s: a tag that is not DF01 to DF25, W..., F.. or NEW:...', thisCase.ID);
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
assert(isequal(sort(rowsNotPressable), sort({'FT04', 'FT06', 'ON02', 'ON08', 'ON09', 'ON10', 'ON11', 'TR13', 'TR17', 'TR18', 'TR19', 'TR20', 'TR21', 'TR22', 'TR23', 'TR24'})));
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
