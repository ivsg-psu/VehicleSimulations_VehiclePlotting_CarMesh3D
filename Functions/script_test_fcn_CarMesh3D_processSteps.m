% script_test_fcn_CarMesh3D_processSteps.m
% Tests fcn_CarMesh3D_processSteps
% The tables of the process as data (steps and gates, the review's keys,
% transitions, repairs): fast checks of the tables themselves, with no
% window and no vehicle.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processSteps
%   % * First write (drafted with Claude)
%   % * The lead's rulings RL1 to RL10 (drafted with Claude): version
%   %   % 2026-12-27b; gate 4's states; gate 6's needs; no NaN in
%   %   % JournalLines; TR12 and TR14 the only rows with 'error'; TR03's
%   %   % alternatives are those of the three saves; TR11 the only row
%   %   % with 'libraryUnchanged'; TR17's lists; FlagDetectable
%   % * The rulings RL18 to RL32 and the reviewer's conditions (drafted
%   %   % with Claude): version 2026-12-27c; held in no list of states;
%   %   % every step's action asks for exactly its step's gates; the
%   %   % change lists and state changes of every row typed out here;
%   %   % every repair row has a way out, by a small reading of the
%   %   % table written here; the review's keys against
%   %   % fcn_CarMesh3D_reviewChecks; the case catalogue's rows with two
%   %   % stated lists of differences
%   % * The rulings RL40 to RL54 (drafted with Claude): version
%   %   % 2026-12-27d; the catalogue has caught up, so the two lists of
%   %   % differences are empty; tables.Words, every word used and every
%   %   % entry in use; FlagNeedsStepGates, in the lists and in the
%   %   % reading; ON08 names no item; 'importInputsExist'
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processSteps
%   % * Version 2026-12-28a: row TR01's lists (ruling RL72)
%   % * Version 2026-12-28b (drafted with Claude): row TR19 (ruling
%   %   % RL77): its lists, its variant, its place in every typed-out
%   %   % list; FT03 mirrors it; the three rows of 'saveFaceFlips' are
%   %   % allowed under the same conditions; not yet in the case catalogue
%   % * Version 2026-12-28c (drafted with Claude): Steps.BuildInputs
%   %   % (ruling RL66); row TR08's lists and the name Stage1RestedOn
%   %   % (RL83); rows TR20 to TR23, the repeats that change nothing
%   %   % (RL79), in every typed-out list; the repairs' own change lists
%   %   % and journal lines (RL81), typed out; Repairs.RefusedReason, and
%   %   % ON01's repair refused by the small reading (RL67)
%   % * Version 2026-12-28d (drafted with Claude): row TR24 (ruling
%   %   % RL86) in every typed-out list; FT02 mirrors it
%   % * The case catalogue now has cases for rows TR19 to TR24: the list
%   %   % of rows not yet in it is empty again (drafted with Claude)

% TO-DO:
%
% (none)

%% Set up the workspace
close all;

%% DEMO case: the tables, with their counts printed
figNum = 10001;
titleString = sprintf('DEMO case: the tables, with their counts printed');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% FigNum: given, so a count of each table is printed (nothing is plotted)
tables = fcn_CarMesh3D_processSteps(FigNum=figNum);

% One row of the transitions, found by its ID: the build
buildRow = tables.Transitions(strcmp({tables.Transitions.ID}, 'TR08'));

% Check variable types and sizes
assert(isstruct(tables) && isscalar(tables));
assert(isequal(fieldnames(tables)', {'Steps', 'Gates', 'Transitions', 'Repairs', 'ReviewKeys', 'Words', 'Version'}));
assert(isstruct(tables.Words) && isscalar(tables.Words));
assert(isstruct(tables.Steps) && isequal(size(tables.Steps), [1 8]));
assert(isstruct(tables.Gates) && isequal(size(tables.Gates), [1 6]));
assert(isstruct(tables.Transitions) && isequal(size(tables.Transitions), [1 30]));
assert(isstruct(tables.Repairs) && isequal(size(tables.Repairs), [1 9]));
assert(iscellstr(tables.ReviewKeys) && isequal(size(tables.ReviewKeys), [1 7]));
assert(ischar(tables.Version) && isrow(tables.Version));
assert(isscalar(buildRow));

% Check variable values: a build needs gates 1 and 2 passed, in a working
% copy; makes step 3 done and gate 3 implied; keeps every edit and answer
% file
assert(strcmp(tables.Version, '2026-12-28d'));
assert(strcmp(buildRow.ActionKey, 'build') && isscalar(buildRow.When) && isequal(buildRow.When.GatesPassed, [1 2]));
assert(isequal(buildRow.When.Flags, {'isWorkingCopy'}));
assert(isequal(buildRow.MustChange, {'Mesh', 'Derived', 'Journal'}));
assert(isequal(buildRow.MayChange, {'BuildRecord', 'Stage1RestedOn'}));   % (ruling RL83)
assert(isequal(buildRow.MustNotChange, {'Labels', 'Flips', 'Lamps', 'Answers'}));
assert(strcmp(buildRow.StateChanges(1).Kind, 'step') && buildRow.StateChanges(1).Number == 3 && strcmp(buildRow.StateChanges(1).To, 'done'));
assert(strcmp(buildRow.StateChanges(2).Kind, 'gate') && buildRow.StateChanges(2).Number == 3 && strcmp(buildRow.StateChanges(2).To, 'implied'));

% Nothing is plotted
assert(isempty(findobj('Number',figNum)));

%% TEST case: the steps: step 0, then the 7 of the ladder, in order
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: the steps\n', figNum);
tables = fcn_CarMesh3D_processSteps;
steps = tables.Steps;
stepWords = {'cannotStart', 'notDone', 'done', 'outOfDate'};   % (design file, section 6.3)
gateWords = {'notChecked', 'passed', 'failed', 'stale', 'implied'};   % (held is an overlay, not a state word: RL18)
outOfDateNames = {'Covers', 'BuildInputs', 'ReviewAnswers', 'LampUnits'};
watchedFiles = {'Labels', 'Flips', 'Script', 'Parameters', 'RawMesh', 'Mesh'};   % (as fcn_CarMesh3D_recordFingerprints names them)
assert(isequal(fieldnames(steps)', {'Number', 'Key', 'Name', 'FileIs', 'Files', 'BuildInputs', 'FlagOnLadder', 'Gate', 'OpenWhenGates', 'OutOfDateBy', 'States', 'Decided', 'Note'}));
assert(isequal([steps.Number], 0:7));
assert(isequal({steps.Name}, {'Import the model', 'Choose a vehicle', 'Turn faces outward', 'Build the mesh', 'Name each lamp', ...
    'Wire the lamps', 'Review all gates', 'Save to the library'}));
assert(isequal({steps.Key}, {'importModel', 'chooseVehicle', 'turnFaces', 'buildMesh', 'nameLamps', 'wireLamps', 'reviewGates', 'saveToLibrary'}));
assert(isequal([steps.FlagOnLadder], [false true(1, 7)]) && nnz([steps.FlagOnLadder]) == 7);
assert(isequal([steps.Gate], [0 1 2 3 4 5 6 0]));
for ithStep = 1:numel(steps)
    thisStep = steps(ithStep);
    where = sprintf('step %d', thisStep.Number);
    assert(isnumeric(thisStep.Number) && isscalar(thisStep.Number), '%s: Number', where);
    assert(fcn_INTERNAL_isText(thisStep.Key) && fcn_INTERNAL_isText(thisStep.Name) && fcn_INTERNAL_isText(thisStep.FileIs), '%s: text', where);
    assert(~isempty(thisStep.Key) && ~isempty(thisStep.Name) && ~isempty(thisStep.FileIs), '%s: an empty text', where);
    assert(fcn_INTERNAL_isNameList(thisStep.Files) && all(ismember(thisStep.Files, watchedFiles)), '%s: Files', where);
    assert(islogical(thisStep.FlagOnLadder) && isscalar(thisStep.FlagOnLadder), '%s: FlagOnLadder', where);
    assert(isnumeric(thisStep.Gate) && isscalar(thisStep.Gate), '%s: Gate', where);
    assert(fcn_INTERNAL_isNumberList(thisStep.OpenWhenGates), '%s: OpenWhenGates', where);
    assert(fcn_INTERNAL_isNameList(thisStep.OutOfDateBy) && all(ismember(thisStep.OutOfDateBy, outOfDateNames)), '%s: OutOfDateBy', where);
    assert(isequal(thisStep.States, stepWords), '%s: States', where);
    assert(fcn_INTERNAL_isText(thisStep.Decided) && fcn_INTERNAL_isText(thisStep.Note), '%s: Decided, Note', where);
    % (rule R5: a step of the ladder is open when every gate before it is
    % passed or implied; saving to the library needs all six)
    if thisStep.Number >= 1
        assert(isequal(thisStep.OpenWhenGates, 1:thisStep.Number - 1), '%s: OpenWhenGates is not "every gate before it"', where);
    end
end
% (the import step: before the ladder, no gate, marked as decided by D037)
assert(isempty(steps(1).OpenWhenGates) && steps(1).Gate == 0);
assert(contains(steps(1).Decided, 'D037') && contains(steps(1).Decided, 'not yet in the design file''s tables'));
assert(all(cellfun(@isempty, {steps(2:end).Decided})));
% (ruling RL29: with no built mesh, "you are here" is step 0)
assert(contains(steps(1).Note, 'RL29') && contains(steps(1).Note, 'a step that cannot start is never open'));
% (ruling RL48: step 2 cannot start while the script is known not to replay flips)
assert(contains(steps(3).Note, 'RL48') && contains(steps(3).Note, 'cannot start while the script is known not to replay flips') && contains(steps(3).Note, 'ON10'));
% (rule R8: step 2 is out of date by the covers, the review by its answers)
assert(isequal(steps(3).OutOfDateBy, {'Covers'}) && isequal(steps(7).OutOfDateBy, {'ReviewAnswers'}));
% (rulings RL2, RL22: the lamp units disagreeing is step 5 out of date; ON07 was withdrawn)
assert(isequal(steps(6).OutOfDateBy, {'LampUnits'}) && contains(steps(6).Note, 'ON07 was withdrawn on 2026-12-27 (RL22)'));
% (ruling RL31: which watched file belongs to which step; every watched file has a step)
assert(isequal({steps.Files}, {{}, {'Labels'}, {'Flips'}, {'Script', 'Parameters', 'RawMesh', 'Mesh'}, {'Labels'}, {}, {}, {}}) ...
    || isequal(cellfun(@(list) strjoin(list, ','), {steps.Files}, 'UniformOutput', false), ...
    {'', 'Labels', 'Flips', 'Script,Parameters,RawMesh,Mesh', 'Labels', '', '', ''}));
assert(isempty(setdiff(watchedFiles, [steps.Files])));
% (ruling RL66: the build's inputs are the five the build record holds,
% on step 3 and on no other step; they are watched files, and the built
% mesh, which the build makes, is not among them. The list is compared
% with the build record's own, read from fcn_CarMesh3D_recordBuildInputs'
% file as text: this test reads no vehicle)
buildInputs = {'Labels', 'Flips', 'Script', 'Parameters', 'RawMesh'};
for ithStep = 1:numel(steps)
    assert(fcn_INTERNAL_isNameList(steps(ithStep).BuildInputs), 'step %d: BuildInputs', steps(ithStep).Number);
    assert(isequal(steps(ithStep).BuildInputs, buildInputs) == strcmp(steps(ithStep).Key, 'buildMesh'), 'step %d: BuildInputs', steps(ithStep).Number);
    assert(isempty(steps(ithStep).BuildInputs) == ~strcmp(steps(ithStep).Key, 'buildMesh'), 'step %d: BuildInputs on a step that is not the build', steps(ithStep).Number);
end
assert(all(ismember(buildInputs, watchedFiles)) && ~any(strcmp(buildInputs, 'Mesh')));
recordText = fileread(which('fcn_CarMesh3D_recordBuildInputs'));
assert(contains(recordText, 'inputKinds = {''Labels'', ''Flips'', ''Script'', ''Parameters'', ''RawMesh''};'), ...
    'The build record''s own list of inputs (inputKinds in fcn_CarMesh3D_recordBuildInputs) is not the tables'' BuildInputs.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: the gates: 6, in order, each with its step and what it rests on
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: the gates\n', figNum);
gates = tables.Gates;
assert(isequal(fieldnames(gates)', {'Number', 'Key', 'Step', 'Question', 'Check', 'Assessment', 'RestsOn', 'ImpliedNeeds', ...
    'WorkedOutGates', 'WorkedOutSteps', 'FixIfNo', 'FixStep', 'States', 'Note'}));
assert(isequal([gates.Number], 1:6) && isequal([gates.Step], 1:6));
assert(isequal({gates.Question}, {'Are lamps and glass labeled?', 'Do all faces point out?', 'Does the mesh match specs?', ...
    'Does every lamp have a kind?', 'Is every lamp wired?', 'Do you sign it off?'}));
assert(isequal({gates.Check}, {'automatic', 'automatic', 'implied', 'implied', 'implied', 'implied'}));
% (the answers file's keys of gates 1 and 2, as facts.Gate.Key of fcn_CarMesh3D_processGather)
assert(isequal({gates.Key}, {'lampsAndGlass', 'faceDirections', '', '', '', ''}));
for ithGate = 1:numel(gates)
    thisGate = gates(ithGate);
    where = sprintf('gate %d', thisGate.Number);
    assert(isnumeric(thisGate.Number) && isscalar(thisGate.Number) && isnumeric(thisGate.Step) && isscalar(thisGate.Step), '%s: Number, Step', where);
    assert(fcn_INTERNAL_isText(thisGate.Key), '%s: Key', where);
    assert(fcn_INTERNAL_isText(thisGate.Question) && ~isempty(thisGate.Question), '%s: Question', where);
    assert(any(strcmp(thisGate.Check, {'automatic', 'implied'})), '%s: Check', where);
    assert(fcn_INTERNAL_isText(thisGate.Assessment), '%s: Assessment', where);
    assert(fcn_INTERNAL_isNameList(thisGate.RestsOn) && all(ismember(thisGate.RestsOn, {'Covers', 'Flips', 'Names'})), '%s: RestsOn', where);
    assert(fcn_INTERNAL_isNameList(thisGate.ImpliedNeeds) && all(ismember(thisGate.ImpliedNeeds, {'stepDone', 'reviewApproved', 'approvalRestsOnCurrent'})), '%s: ImpliedNeeds', where);
    assert(fcn_INTERNAL_isNumberList(thisGate.WorkedOutGates) && fcn_INTERNAL_isNumberList(thisGate.WorkedOutSteps), '%s: WorkedOut', where);
    assert(all(ismember(thisGate.WorkedOutGates, [gates.Number])) && all(ismember(thisGate.WorkedOutSteps, [steps.Number])), '%s: WorkedOut names', where);
    assert(fcn_INTERNAL_isText(thisGate.FixIfNo) && ~isempty(thisGate.FixIfNo), '%s: FixIfNo', where);
    assert(isnumeric(thisGate.FixStep) && isscalar(thisGate.FixStep) && any(thisGate.FixStep == [steps.Number]), '%s: FixStep', where);
    assert(fcn_INTERNAL_isNameList(thisGate.States) && all(ismember(thisGate.States, gateWords)), '%s: States', where);
    assert(fcn_INTERNAL_isText(thisGate.Note), '%s: Note', where);
    % (the gate's step names it as its gate)
    assert(steps([steps.Number] == thisGate.Step).Gate == thisGate.Number, '%s: its step does not name it', where);
    % (an automatic gate has an assessment, named by its key, and is never
    % implied; an implied gate has neither and needs its step done: R3.
    % Held is in no list of states: RL18. Gate 4 has no 'stale': RL2)
    if strcmp(thisGate.Check, 'automatic')
        assert(strcmp(thisGate.Assessment, ['fcn_CarMesh3D_assess_' thisGate.Key]) && ~isempty(thisGate.Key) && isempty(thisGate.ImpliedNeeds), '%s: automatic', where);
        assert(isequal(thisGate.States, {'notChecked', 'passed', 'failed', 'stale'}), '%s: States', where);
    else
        assert(isempty(thisGate.Assessment) && isempty(thisGate.Key) && any(strcmp(thisGate.ImpliedNeeds, 'stepDone')), '%s: implied', where);
        assert(isequal(thisGate.States, {'notChecked', 'implied'}), '%s: States', where);
    end
end
% (rule R9: gate 1 rests on the covers; gate 2 on the flips and the
% covers; gate 4 on the names)
assert(isequal(gates(1).RestsOn, {'Covers'}));
assert(isequal(gates(2).RestsOn, {'Flips', 'Covers'}));
assert(isequal(gates(4).RestsOn, {'Names'}));
assert(isempty(gates(3).RestsOn) && isempty(gates(5).RestsOn) && isempty(gates(6).RestsOn));
% (rule R4: gate 2 is worked out only when gate 1 is passed and step 2 is done)
assert(isequal(gates(2).WorkedOutGates, 1) && isequal(gates(2).WorkedOutSteps, 2));
% (rule R3: gate 6 also needs the review approved; ruling RL3: and the
% approval still resting on today's fingerprints. No other gate does.)
assert(isequal(gates(6).ImpliedNeeds, {'stepDone', 'reviewApproved', 'approvalRestsOnCurrent'}));
assert(isequal(gates(3).ImpliedNeeds, {'stepDone'}) && isequal(gates(4).ImpliedNeeds, {'stepDone'}) && isequal(gates(5).ImpliedNeeds, {'stepDone'}));
assert(isempty(findobj('Number',figNum)));

%% TEST case: the review's keys are those fcn_CarMesh3D_reviewChecks lists (ruling RL27)
figNum = 20010;
fprintf(1,'Figure %.0f: TEST case: the review''s keys\n', figNum);
assert(isequal(tables.ReviewKeys, {'overall', 'labels', 'patchyLabels', 'normals', 'headlights', 'brakeLights', 'realism'}));
% (TurnedOff={}: every assessment, whatever this computer's preference
% says; FigNum=-1: nothing printed. The function under test does not call
% it: this test does.)
checkList = fcn_CarMesh3D_reviewChecks(TurnedOff={}, FigNum=-1);
assert(isequal(tables.ReviewKeys, reshape(cellstr(checkList.Key), 1, [])), 'ReviewKeys is not the list of fcn_CarMesh3D_reviewChecks.');
% (no review key is a gate's key: an answers file's key is a gate's, a review question's, or unknown: ERR04)
assert(isempty(intersect(tables.ReviewKeys, {gates.Key})) && numel(unique(tables.ReviewKeys)) == numel(tables.ReviewKeys));
assert(isempty(findobj('Number',figNum)));

%% TEST case: the transitions: every field, its type and its allowed values
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: the transitions'' fields\n', figNum);
transitions = tables.Transitions;
assert(isequal(fieldnames(transitions)', {'ID', 'Table', 'Action', 'ActionKey', 'ActionKeys', 'Variant', 'FlagWrites', 'When', 'AllowedWhenText', ...
    'Classes', 'Steps', 'MustChange', 'MustNotChange', 'MayChange', 'StateChanges', 'GatesKeep', 'JournalLines', 'MustChangeText', 'MustNotChangeText', ...
    'RefusedWhen', 'RefusedGate', 'Why', 'Mirrors', 'Source', 'Decided', 'Note'}));
actionKeys = {'makeWorkingCopy', 'saveLabelEdits', 'answerGate', 'saveFaceFlips', 'build', 'saveLampFunctions', 'approveReview', ...
    'commit', 'discard', 'repair', 'setAside', 'resume', 'importModel', 'saveReviewAnswers', 'anyWrite'};
variants = {'', 'coversChanged', 'nothingChanged', 'coversSame', 'yesCheckPasses', 'yesCheckFails', 'no', 'flipsSameCoversChanged', 'recordsRefreshed'};
whenFlags = {'inLibrary', 'isWorkingCopy', 'noWorkingCopy', 'workingCopyWithChanges', 'meshExists', 'noMesh', 'importInputsExist', 'findingPresent', 'libraryUnchanged'};
changeNames = {'Labels', 'Flips', 'Lamps', 'Mesh', 'Answers', 'BuildRecord', 'Journal', 'Derived', 'RawMesh', 'StartRecord', 'RestedOn', ...
    'Stage1RestedOn', 'WorkingCopy', 'Library', 'SetAsideFolder', 'SetAsideFiles', 'Everything'};
refusedKeys = {'targetGateHeld', 'gateNotPassed', 'libraryWriteNotCommit', 'classError', 'writerRefusesData'};
gateNumbers = [gates.Number];
stepNumbers = [steps.Number];
for ithRow = 1:numel(transitions)
    thisRow = transitions(ithRow);
    where = thisRow.ID;
    flagForbidden = strcmp(thisRow.Table, 'forbidden');
    assert(any(strcmp(thisRow.Table, {'transition', 'forbidden'})), '%s: Table', where);
    assert(fcn_INTERNAL_isText(thisRow.Action) && ~isempty(thisRow.Action), '%s: Action', where);
    assert(any(strcmp(thisRow.ActionKey, actionKeys)), '%s: ActionKey', where);
    % (every key the row covers; the first is its ActionKey; one key but for TR03)
    assert(fcn_INTERNAL_isNameList(thisRow.ActionKeys) && ~isempty(thisRow.ActionKeys) && all(ismember(thisRow.ActionKeys, actionKeys)), '%s: ActionKeys', where);
    assert(strcmp(thisRow.ActionKeys{1}, thisRow.ActionKey) && numel(unique(thisRow.ActionKeys)) == numel(thisRow.ActionKeys), '%s: ActionKeys and ActionKey', where);
    assert(isscalar(thisRow.ActionKeys) == ~strcmp(where, 'TR03'), '%s: the number of its action keys', where);
    assert(any(strcmp(thisRow.Variant, variants)), '%s: Variant', where);
    assert(islogical(thisRow.FlagWrites) && isscalar(thisRow.FlagWrites), '%s: FlagWrites', where);
    assert(fcn_INTERNAL_isText(thisRow.AllowedWhenText) && ~isempty(thisRow.AllowedWhenText), '%s: AllowedWhenText', where);
    assert(fcn_INTERNAL_isNameList(thisRow.Classes) && all(ismember(thisRow.Classes, {'nominal', 'offNominal', 'error'})), '%s: Classes', where);
    assert(fcn_INTERNAL_isNumberList(thisRow.Steps) && all(ismember(thisRow.Steps, stepNumbers)), '%s: Steps', where);
    lists = {thisRow.MustChange, thisRow.MustNotChange, thisRow.MayChange};
    for ithList = 1:numel(lists)
        assert(fcn_INTERNAL_isNameList(lists{ithList}) && all(ismember(lists{ithList}, changeNames)), '%s: a change list', where);
        assert(numel(unique(lists{ithList})) == numel(lists{ithList}), '%s: a name twice in one list', where);
    end
    allNames = [lists{:}];
    assert(numel(unique(allNames)) == numel(allNames), '%s: a name in two of the lists', where);
    assert(fcn_INTERNAL_isNumberList(thisRow.GatesKeep) && all(ismember(thisRow.GatesKeep, gateNumbers)), '%s: GatesKeep', where);
    % (ruling RL6: every row says 1 or 0)
    assert(isnumeric(thisRow.JournalLines) && isscalar(thisRow.JournalLines) && ~isnan(thisRow.JournalLines) && any(thisRow.JournalLines == [0 1]), '%s: JournalLines', where);
    assert(fcn_INTERNAL_isText(thisRow.MustChangeText) && fcn_INTERNAL_isText(thisRow.MustNotChangeText), '%s: the two texts', where);
    assert(fcn_INTERNAL_isText(thisRow.RefusedWhen) && fcn_INTERNAL_isText(thisRow.Why), '%s: RefusedWhen, Why', where);
    assert(fcn_INTERNAL_isNumberList(thisRow.RefusedGate) && all(ismember(thisRow.RefusedGate, gateNumbers)), '%s: RefusedGate', where);
    assert(fcn_INTERNAL_isNameList(thisRow.Mirrors) && all(ismember(thisRow.Mirrors, {transitions.ID})), '%s: Mirrors', where);
    assert(fcn_INTERNAL_isText(thisRow.Source) && fcn_INTERNAL_isText(thisRow.Decided) && fcn_INTERNAL_isText(thisRow.Note), '%s: Source, Decided, Note', where);

    % The journal and the two lists agree
    assert(isequal(thisRow.JournalLines, 1) == any(strcmp(thisRow.MustChange, 'Journal')), '%s: JournalLines and MustChange', where);
    if isequal(thisRow.JournalLines, 0)
        % (kept by name, or within 'Everything', or the working copy that held it is gone)
        assert(any(ismember({'Journal', 'Everything'}, thisRow.MustNotChange)) || any(strcmp(thisRow.MustChange, 'WorkingCopy')), '%s: JournalLines and MustNotChange', where);
    end
    % (an action that writes nothing changes nothing)
    if ~thisRow.FlagWrites
        assert(isempty(thisRow.MustChange) && isempty(thisRow.MayChange) && isequal(thisRow.JournalLines, 0), '%s: writes nothing, yet something must change', where);
    end

    % "Allowed when": a structure array of alternatives
    when = thisRow.When;
    assert(isstruct(when) && size(when, 1) == 1, '%s: When', where);
    assert(isequal(fieldnames(when)', {'Mode', 'ActionKey', 'Step', 'FlagAlways', 'GatesPassed', 'GatesPassedOrImplied', 'FlagTargetGateNotHeld', ...
        'FlagTargetStepDone', 'FlagTargetGateAutomatic', 'StepsDone', 'Flags'}), '%s: When''s fields', where);
    for ithWhen = 1:numel(when)
        oneWhen = when(ithWhen);
        assert(any(strcmp(oneWhen.Mode, {'', 'markCovers', 'nameLamps'})), '%s: When.Mode', where);
        assert(fcn_INTERNAL_isNumberList(oneWhen.Step) && numel(oneWhen.Step) <= 1 && all(ismember(oneWhen.Step, stepNumbers)), '%s: When.Step', where);
        % (an alternative's key is '' or one of its row's keys; a row with
        % several alternatives gives each its step)
        assert(isempty(oneWhen.ActionKey) || any(strcmp(oneWhen.ActionKey, thisRow.ActionKeys)), '%s: When.ActionKey', where);
        assert(isempty(oneWhen.Mode) || ~isempty(oneWhen.Step), '%s: a mode with no step', where);
        assert((numel(when) > 1) == ~isempty(oneWhen.Step), '%s: When.Step and the number of alternatives', where);
        assert(all(ismember(oneWhen.Step, thisRow.Steps)), '%s: When.Step is not among the row''s steps', where);
        flagList = {oneWhen.FlagAlways, oneWhen.FlagTargetGateNotHeld, oneWhen.FlagTargetStepDone, oneWhen.FlagTargetGateAutomatic};
        assert(all(cellfun(@(flag) islogical(flag) && isscalar(flag), flagList)), '%s: a flag of When', where);
        % (every gate and step named exists)
        assert(fcn_INTERNAL_isNumberList(oneWhen.GatesPassed) && all(ismember(oneWhen.GatesPassed, gateNumbers)), '%s: When.GatesPassed', where);
        assert(fcn_INTERNAL_isNumberList(oneWhen.GatesPassedOrImplied) && all(ismember(oneWhen.GatesPassedOrImplied, gateNumbers)), '%s: When.GatesPassedOrImplied', where);
        assert(isempty(intersect(oneWhen.GatesPassed, oneWhen.GatesPassedOrImplied)), '%s: a gate in both gate lists', where);
        assert(fcn_INTERNAL_isNumberList(oneWhen.StepsDone) && all(ismember(oneWhen.StepsDone, stepNumbers)), '%s: When.StepsDone', where);
        assert(fcn_INTERNAL_isNameList(oneWhen.Flags) && all(ismember(oneWhen.Flags, whenFlags)) && numel(unique(oneWhen.Flags)) == numel(oneWhen.Flags), '%s: When.Flags', where);
        % (ruling RL19: no row says "always"; every alternative asks for a flag)
        assert(~oneWhen.FlagAlways && ~isempty(oneWhen.Flags), '%s: an alternative that says "always" or asks for no flag', where);
        % (a gate that is asked to be 'passed' has a check; a gate with no check is asked "passed or implied")
        assert(all(strcmp({gates(oneWhen.GatesPassed).Check}, 'automatic')), '%s: GatesPassed names a gate with no check', where);
        % (the three conditions on the target gate come together: RL26)
        assert(oneWhen.FlagTargetGateNotHeld == oneWhen.FlagTargetStepDone && oneWhen.FlagTargetStepDone == oneWhen.FlagTargetGateAutomatic, '%s: the target gate''s flags', where);
        assert(oneWhen.FlagTargetGateAutomatic == strcmp(thisRow.ActionKey, 'answerGate'), '%s: FlagTargetGateAutomatic', where);
    end
    % (alternatives are told apart by their action keys and modes; a row
    % with several keys marks every alternative with one)
    if numel(when) > 1
        keyAndMode = strcat({when.ActionKey}, ':', {when.Mode});
        assert(numel(unique(keyAndMode)) == numel(when) && ~any(strcmp(keyAndMode, ':')), '%s: alternatives that cannot be told apart', where);
    end
    if numel(thisRow.ActionKeys) > 1
        assert(isempty(setxor(unique({when.ActionKey}), thisRow.ActionKeys)), '%s: its alternatives do not cover its action keys', where);
    else
        assert(all(cellfun(@isempty, {when.ActionKey})), '%s: an alternative with a key in a row of one key', where);
    end

    % The state changes: every gate and step named exists; every word is one of 6.3's
    changes = thisRow.StateChanges;
    assert(isstruct(changes) && size(changes, 1) == 1 && isequal(fieldnames(changes)', {'Kind', 'Number', 'From', 'To', 'If', 'FlagHeld'}), '%s: StateChanges', where);
    for ithChange = 1:numel(changes)
        oneChange = changes(ithChange);
        assert(isnumeric(oneChange.Number) && isscalar(oneChange.Number), '%s: a change''s Number', where);
        assert(fcn_INTERNAL_isNameList(oneChange.From), '%s: a change''s From', where);
        assert(islogical(oneChange.FlagHeld) && isscalar(oneChange.FlagHeld), '%s: a change''s FlagHeld', where);
        if strcmp(oneChange.Kind, 'gate')
            % (0: the gate the action is about; -1: every gate below it)
            assert(any(oneChange.Number == [gateNumbers, 0, -1]), '%s: a change names gate %d', where, oneChange.Number);
            assert(all(ismember(oneChange.From, gateWords)) && any(strcmp(oneChange.To, [gateWords, {''}])), '%s: a gate change''s words', where);
        else
            assert(strcmp(oneChange.Kind, 'step'), '%s: a change''s Kind', where);
            assert(any(oneChange.Number == stepNumbers), '%s: a change names step %d', where, oneChange.Number);
            assert(all(ismember(oneChange.From, stepWords)) && any(strcmp(oneChange.To, [stepWords, {''}])), '%s: a step change''s words', where);
            assert(~oneChange.FlagHeld, '%s: a step cannot be held', where);
            % (the reviewer's condition 9: a step goes out of date from done, or stays out of date)
            if strcmp(oneChange.To, 'outOfDate')
                assert(isequal(oneChange.From, {'done', 'outOfDate'}), '%s: step %d to outOfDate from any state', where, oneChange.Number);
            end
        end
        assert(any(strcmp(oneChange.If, [{''}, tables.Words.StateChangeIf])), '%s: a change''s If', where);
    end
    % (a gate the row keeps is not a gate it changes)
    changedGates = [changes(strcmp({changes.Kind}, 'gate')).Number];
    assert(isempty(intersect(thisRow.GatesKeep, changedGates)), '%s: a gate both kept and changed', where);

    % The two kinds of row
    if flagForbidden
        assert(isempty(when) && isempty(thisRow.Classes) && ~thisRow.FlagWrites, '%s: forbidden, yet allowed somewhere', where);
        assert(isequal(thisRow.MustNotChange, {'Everything'}) && isempty(changes), '%s: forbidden, yet something may change', where);
        assert(any(strcmp(thisRow.RefusedWhen, refusedKeys)) && ~isempty(thisRow.Why), '%s: RefusedWhen, Why', where);
        assert(strcmp(thisRow.RefusedWhen, 'gateNotPassed') == ~isempty(thisRow.RefusedGate), '%s: RefusedGate', where);
    else
        assert(~isempty(when) && ~isempty(thisRow.Classes), '%s: a transition with no "allowed when"', where);
        assert(isempty(thisRow.RefusedWhen) && isempty(thisRow.RefusedGate) && isempty(thisRow.Why) && isempty(thisRow.Mirrors), '%s: a transition with a refusal', where);
        assert(~strcmp(thisRow.ActionKey, 'anyWrite'), '%s: anyWrite is for forbidden rows', where);
    end
end
assert(isempty(findobj('Number',figNum)));

%% TEST case: every row of 6.9 and 6.8 once, and the same rows as the case catalogue
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: the rows, against the case catalogue\n', figNum);
repairs = tables.Repairs;
wantedTransitions = [arrayfun(@(n) sprintf('TR%02d', n), 1:24, 'UniformOutput', false), ...
    arrayfun(@(n) sprintf('FT%02d', n), 1:6, 'UniformOutput', false)];
wantedRepairs = arrayfun(@(n) sprintf('ON%02d', n), [1 2 4 5 6 8 9 10 11], 'UniformOutput', false);   % (ON03 and ON07 were withdrawn)
assert(isequal({transitions.ID}, wantedTransitions));
assert(isequal({repairs.Code}, wantedRepairs));
assert(isequal({transitions.Table}, [repmat({'transition'}, 1, 24), repmat({'forbidden'}, 1, 6)]));
% (the case catalogue's rows: its TR, FT and ON rows must be these rows,
% but for the two lists below, which say exactly how the catalogue
% differs. Each must be exactly right. Both were empty from 2026-12-27
% (version d): the catalogue has rows TR18 and ON11 and no ON07. Since
% version 2026-12-28b the first holds TR19 (ruling RL77), until the
% catalogue has cases for it; since version 2026-12-28c also TR20 to
% TR23, the repeats that change nothing (ruling RL79). Empty again once
% the catalogue had cases for TR19 to TR24.)
rowsNotYetInCatalogue = cell(1, 0);     % here, and not in the catalogue
rowsOnlyInCatalogue = cell(1, 0);     % in the catalogue, and not here
[~, catalogueRows] = fcn_CarMesh3D_processCases(FigNum=-1);
catalogueIDs = {catalogueRows.ID};
catalogueIDs = catalogueIDs(~startsWith(catalogueIDs, 'ERR'));   % (the five kinds of error are not rows of a table here)
hereIDs = [{transitions.ID}, {repairs.Code}];
onlyHere = setdiff(hereIDs, catalogueIDs);
onlyCatalogue = setdiff(catalogueIDs, hereIDs);
assert(fcn_INTERNAL_sameNames(onlyHere, sort(rowsNotYetInCatalogue)), 'Rows here and not in the case catalogue: %s (the test''s list says: %s)', ...
    strjoin(onlyHere, ', '), strjoin(rowsNotYetInCatalogue, ', '));
assert(fcn_INTERNAL_sameNames(onlyCatalogue, sort(rowsOnlyInCatalogue)), 'Rows of the case catalogue that are not here: %s (the test''s list says: %s)', ...
    strjoin(onlyCatalogue, ', '), strjoin(rowsOnlyInCatalogue, ', '));
% (the catalogue's kind of table agrees, row by row)
for ithRow = 1:numel(catalogueRows)
    thisID = catalogueRows(ithRow).ID;
    match = strcmp({transitions.ID}, thisID);
    if any(match)
        assert(strcmp(transitions(match).Table, catalogueRows(ithRow).Table), '%s: the catalogue says %s', thisID, catalogueRows(ithRow).Table);
    elseif ~startsWith(thisID, 'ERR') && ~any(strcmp(rowsOnlyInCatalogue, thisID))
        assert(strcmp(catalogueRows(ithRow).Table, 'repair') && any(strcmp({repairs.Code}, thisID)), '%s: not a repair here', thisID);
    end
end
% (every row added by a decision or ruling says so; no other row does)
flagDecided = ~cellfun(@isempty, {transitions.Decided});
assert(isequal({transitions(flagDecided).ID}, {'TR17', 'TR18', 'TR19', 'TR20', 'TR21', 'TR22', 'TR23', 'TR24'}));
assert(strcmp(fcn_INTERNAL_rowOf(transitions, 'TR24').Decided, 'decided 2026-12-28, RL86; not yet in the design file''s table'));
for quietID = {'TR21', 'TR22', 'TR23'}
    assert(strcmp(fcn_INTERNAL_rowOf(transitions, quietID{1}).Decided, 'decided 2026-12-28, RL79; not yet in the design file''s table'));
end
assert(contains(fcn_INTERNAL_rowOf(transitions, 'TR20').Decided, 'decided 2026-12-28') && contains(fcn_INTERNAL_rowOf(transitions, 'TR20').Decided, 'not yet in the design file''s table'));
assert(strcmp(fcn_INTERNAL_rowOf(transitions, 'TR19').Decided, 'decided 2026-12-28, RL77; not yet in the design file''s table'));
assert(contains(fcn_INTERNAL_rowOf(transitions, 'TR17').Decided, 'D037') && contains(fcn_INTERNAL_rowOf(transitions, 'TR17').Decided, 'not yet in the design file''s tables'));
assert(strcmp(fcn_INTERNAL_rowOf(transitions, 'TR18').Decided, 'decided 2026-12-27, RL27; not yet in the design file''s table'));
assert(isempty(findobj('Number',figNum)));

%% TEST case: the transitions' "allowed when", row by row
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: the transitions'' conditions\n', figNum);
% (the action keys, in the order of the rows)
assert(isequal({transitions.ActionKey}, {'makeWorkingCopy', 'saveLabelEdits', 'saveLabelEdits', 'answerGate', 'answerGate', 'answerGate', ...
    'saveFaceFlips', 'build', 'saveLampFunctions', 'approveReview', 'commit', 'discard', 'repair', 'setAside', 'resume', 'saveLabelEdits', ...
    'importModel', 'saveReviewAnswers', 'saveFaceFlips', 'build', 'answerGate', 'saveReviewAnswers', 'approveReview', 'build', ...
    'answerGate', 'build', 'saveFaceFlips', 'anyWrite', 'anyWrite', 'anyWrite'}));
% (rows that share an action key are told apart by their variants)
transitionRows = transitions(strcmp({transitions.Table}, 'transition'));
pairs = strcat({transitionRows.ActionKey}, ':', {transitionRows.Variant});
assert(numel(unique(pairs)) == numel(pairs), 'Two transition rows have the same action key and variant.');

% RULING RL18 (assertion a): every step's action, and every alternative
% that belongs to a step, asks for EXACTLY the gates of that step's
% OpenWhenGates: the union of its two gate lists, not only its largest
numChecked = 0;
for ithRow = 1:numel(transitionRows)
    oneRow = transitionRows(ithRow);
    for ithWhen = 1:numel(oneRow.When)
        oneWhen = oneRow.When(ithWhen);
        if ~isempty(oneWhen.Step)
            itsStep = oneWhen.Step;
        elseif isscalar(oneRow.Steps)
            itsStep = oneRow.Steps;
        else
            % (no step of its own: the working copy's rows, the repair, and the gate answers)
            assert(isempty(oneRow.Steps) && isempty(oneWhen.GatesPassed) && isempty(oneWhen.GatesPassedOrImplied), '%s: gates asked for, and no step', oneRow.ID);
            continue
        end
        asked = union(oneWhen.GatesPassed, oneWhen.GatesPassedOrImplied);
        openWhen = steps([steps.Number] == itsStep).OpenWhenGates;
        assert(isequal(sort(asked(:)), sort(openWhen(:))), '%s (step %d): it asks for gates [%s], its step is open on [%s]', ...
            oneRow.ID, itsStep, num2str(asked(:)'), num2str(openWhen(:)'));
        numChecked = numChecked + 1;
    end
end
assert(numChecked == 20);   % (TR02 2, TR03 4, TR07 to TR11 5, TR16 2, TR17, TR18, TR19, TR20, TR22, TR23, TR24)
% (by name, the lists the ruling gives)
assert(isequal(fcn_INTERNAL_rowOf(transitions, 'TR07').When.GatesPassed, 1) && isempty(fcn_INTERNAL_rowOf(transitions, 'TR07').When.GatesPassedOrImplied));
assert(isequal(fcn_INTERNAL_rowOf(transitions, 'TR08').When.GatesPassed, [1 2]) && isempty(fcn_INTERNAL_rowOf(transitions, 'TR08').When.GatesPassedOrImplied));
assert(isequal(fcn_INTERNAL_rowOf(transitions, 'TR09').When.GatesPassedOrImplied, 1:4));
assert(isequal(fcn_INTERNAL_rowOf(transitions, 'TR10').When.GatesPassedOrImplied, 1:5) && isequal(fcn_INTERNAL_rowOf(transitions, 'TR10').When.StepsDone, 6));
assert(isequal(fcn_INTERNAL_rowOf(transitions, 'TR18').When.GatesPassedOrImplied, 1:5) && isempty(fcn_INTERNAL_rowOf(transitions, 'TR18').When.StepsDone));
assert(isequal(fcn_INTERNAL_rowOf(transitions, 'TR11').When.GatesPassedOrImplied, 1:6));
% (the forbidden sides: the gates that can refuse a build are 1 and 2; a flips save, 1)
assert(isequal(fcn_INTERNAL_rowOf(transitions, 'FT02').RefusedGate, [1 2]) && isequal(fcn_INTERNAL_rowOf(transitions, 'FT02').Mirrors, {'TR08', 'TR20', 'TR24'}));
% TR24 (ruling RL86): allowed exactly when TR08 is
refreshRow = fcn_INTERNAL_rowOf(transitions, 'TR24');
buildTwin = fcn_INTERNAL_rowOf(transitions, 'TR08');
assert(strcmp(refreshRow.ActionKey, 'build') && strcmp(refreshRow.Variant, 'recordsRefreshed') && refreshRow.FlagWrites && refreshRow.JournalLines == 1);
assert(isequal(refreshRow.When, buildTwin.When) && isequal(refreshRow.Steps, buildTwin.Steps) && isequal(refreshRow.Classes, buildTwin.Classes));
assert(contains(refreshRow.Note, 'RL86') && contains(refreshRow.Source, 'RL86'));
assert(contains(fileread(which('fcn_CarMesh3D_processSteps')), 'HOW THE BUILD ACTION FINDS ROW TR24'));
assert(isequal(fcn_INTERNAL_rowOf(transitions, 'FT03').RefusedGate, 1) && isequal(fcn_INTERNAL_rowOf(transitions, 'FT03').Mirrors, {'TR07', 'TR19'}));
assert(isequal(fcn_INTERNAL_rowOf(transitions, 'FT02').RefusedGate, fcn_INTERNAL_rowOf(transitions, 'TR08').When.GatesPassed));
assert(isequal(fcn_INTERNAL_rowOf(transitions, 'FT03').RefusedGate, fcn_INTERNAL_rowOf(transitions, 'TR07').When.GatesPassed));
% TR19 (ruling RL77): the same flips saved again after the covers changed
% since the flips' record. It is allowed exactly when TR07 is (the same
% conditions), so it is refused when TR07 is; it is told from TR07 and
% from TR03 by its variant; and the header says how an action finds it
recordRow = fcn_INTERNAL_rowOf(transitions, 'TR19');
assert(strcmp(recordRow.ActionKey, 'saveFaceFlips') && strcmp(recordRow.Variant, 'flipsSameCoversChanged') && recordRow.FlagWrites);
assert(strcmp(recordRow.Action, 'save face flips, the flips the same and the covers changed since the flips'' record'));
assert(isequal(recordRow.When, fcn_INTERNAL_rowOf(transitions, 'TR07').When) && isequal(recordRow.Steps, 2));
assert(isequal(recordRow.Classes, fcn_INTERNAL_rowOf(transitions, 'TR07').Classes) && isequal(recordRow.GatesKeep, 1));
assert(contains(recordRow.Note, 'RL77') && contains(recordRow.Source, 'RL77'));
flipsRows = transitions(strcmp({transitions.Table}, 'transition') & strcmp({transitions.ActionKey}, 'saveFaceFlips'));
assert(isequal({flipsRows.ID}, {'TR07', 'TR19'}) && isequal({flipsRows.Variant}, {'', 'flipsSameCoversChanged'}));
assert(contains(fcn_INTERNAL_rowOf(transitions, 'TR03').Note, 'TR19'));
headerOfFunction = fileread(which('fcn_CarMesh3D_processSteps'));
assert(contains(headerOfFunction, 'HOW AN ACTION FINDS ITS ROW FOR ''saveFaceFlips''') && contains(headerOfFunction, 'the flips given EQUAL the saved flips'));
% THE REPEATS THAT CHANGE NOTHING (ruling RL79): every save, answer and
% build has a row with the Variant 'nothingChanged': TR03 for the three
% saves of edit files, and one row per key for the rest. Each is allowed
% exactly when its row with a change is (the same conditions, steps and
% classes), writes nothing and no journal line, and names no state change
quietRows = transitions(strcmp({transitions.Variant}, 'nothingChanged'));
assert(isequal({quietRows.ID}, {'TR03', 'TR20', 'TR21', 'TR22', 'TR23'}));
assert(isequal([quietRows.ActionKeys], {'saveLabelEdits', 'saveFaceFlips', 'saveLampFunctions', 'build', 'answerGate', 'saveReviewAnswers', 'approveReview'}));
assert(~any([quietRows.FlagWrites]) && all([quietRows.JournalLines] == 0) && all(cellfun(@isempty, {quietRows.StateChanges})));
twins = {'TR20', 'TR08'; 'TR21', 'TR04'; 'TR22', 'TR18'; 'TR23', 'TR10'};
for ithTwin = 1:size(twins, 1)
    quietRow = fcn_INTERNAL_rowOf(transitions, twins{ithTwin, 1});
    changeRow = fcn_INTERNAL_rowOf(transitions, twins{ithTwin, 2});
    assert(strcmp(quietRow.ActionKey, changeRow.ActionKey) && isequal(quietRow.When, changeRow.When) && isequal(quietRow.Steps, changeRow.Steps) ...
        && isequal(quietRow.Classes, changeRow.Classes), '%s is not allowed exactly when %s is.', twins{ithTwin, :});
    assert(contains(quietRow.Source, 'RL79') && ~isempty(quietRow.Note), '%s: Source, Note', quietRow.ID);
end
assert(isequal(fcn_INTERNAL_rowOf(transitions, 'TR04').When, fcn_INTERNAL_rowOf(transitions, 'TR05').When) ...
    && isequal(fcn_INTERNAL_rowOf(transitions, 'TR04').When, fcn_INTERNAL_rowOf(transitions, 'TR06').When));
% (nothing at all may change, but for the build: its script may rewrite
% derived files with what they held, so that row names what must stay)
for quietID = {'TR03', 'TR21', 'TR22', 'TR23'}
    assert(isequal(fcn_INTERNAL_rowOf(transitions, quietID{1}).MustNotChange, {'Everything'}), '%s: MustNotChange', quietID{1});
end
quietBuild = fcn_INTERNAL_rowOf(transitions, 'TR20');
assert(isequal(quietBuild.MustNotChange, {'Mesh', 'Labels', 'Flips', 'Lamps', 'Answers', 'Library', 'Journal'}) && isequal(quietBuild.GatesKeep, [1 2]));
% (every key that saves, answers or builds has such a row; the header says how an action finds it)
for oneKey = {'saveLabelEdits', 'saveFaceFlips', 'saveLampFunctions', 'build', 'answerGate', 'saveReviewAnswers', 'approveReview'}
    assert(nnz(arrayfun(@(oneRow) any(strcmp(oneRow.ActionKeys, oneKey{1})), quietRows)) == 1, 'The action %s has not exactly one row for a repeat that changes nothing.', oneKey{1});
end
assert(contains(headerOfFunction, 'A REPEAT THAT CHANGES NOTHING (ruling RL79)') && contains(headerOfFunction, 'HOW THE BUILD ACTION FINDS ROW TR20') ...
    && contains(headerOfFunction, 'info.ScriptLines'));
assert(isequal({transitions(25:30).RefusedWhen}, {'targetGateHeld', 'gateNotPassed', 'gateNotPassed', 'libraryWriteNotCommit', 'classError', 'writerRefusesData'}));
for ithRow = 25:30
    if ~strcmp(transitions(ithRow).ActionKey, 'anyWrite')
        assert(any(strcmp({transitionRows.ActionKey}, transitions(ithRow).ActionKey)), '%s: no transition has its action key', transitions(ithRow).ID);
    end
end

% RULING RL19: every row but TR01 asks for a working copy, in every
% alternative; TR01 is judged on the library folder
for ithRow = 1:numel(transitionRows)
    oneRow = transitionRows(ithRow);
    flagAsksCopy = arrayfun(@(oneWhen) any(strcmp(oneWhen.Flags, 'isWorkingCopy')), oneRow.When);
    assert(all(flagAsksCopy) == ~strcmp(oneRow.ID, 'TR01') && (all(flagAsksCopy) || ~any(flagAsksCopy)), '%s: isWorkingCopy', oneRow.ID);
end
assert(isequal(fcn_INTERNAL_rowOf(transitions, 'TR01').When.Flags, {'inLibrary', 'noWorkingCopy'}));
% (the flags of each row, typed out: the union over its alternatives)
wantedFlags = {
    'TR01', {'inLibrary', 'noWorkingCopy'}
    'TR02', {'isWorkingCopy', 'meshExists'}
    'TR03', {'isWorkingCopy', 'meshExists'}
    'TR04', {'isWorkingCopy'}
    'TR05', {'isWorkingCopy'}
    'TR06', {'isWorkingCopy'}
    'TR07', {'isWorkingCopy'}
    'TR08', {'isWorkingCopy'}
    'TR09', {'isWorkingCopy'}
    'TR10', {'isWorkingCopy'}
    'TR11', {'isWorkingCopy', 'libraryUnchanged'}
    'TR12', {'isWorkingCopy'}
    'TR13', {'findingPresent', 'isWorkingCopy'}
    'TR14', {'isWorkingCopy', 'workingCopyWithChanges'}
    'TR15', {'isWorkingCopy', 'workingCopyWithChanges'}
    'TR16', {'isWorkingCopy', 'meshExists'}
    'TR17', {'isWorkingCopy', 'noMesh', 'importInputsExist'}
    'TR18', {'isWorkingCopy'}
    'TR19', {'isWorkingCopy'}
    'TR20', {'isWorkingCopy'}
    'TR21', {'isWorkingCopy'}
    'TR22', {'isWorkingCopy'}
    'TR23', {'isWorkingCopy'}
    'TR24', {'isWorkingCopy'}
    };
assert(isequal(wantedFlags(:, 1)', {transitionRows.ID}));
for ithRow = 1:size(wantedFlags, 1)
    oneRow = fcn_INTERNAL_rowOf(transitions, wantedFlags{ithRow, 1});
    assert(isequal(unique([oneRow.When.Flags]), sort(wantedFlags{ithRow, 2})), '%s: its flags', oneRow.ID);
end

% TR02 and TR16: two modes; "mark covers" whenever a mesh exists, "name
% lamps" when gates 1 to 3 are passed or implied (D015, D025)
for labelRow = [fcn_INTERNAL_rowOf(transitions, 'TR02'), fcn_INTERNAL_rowOf(transitions, 'TR16')]
    assert(isequal({labelRow.When.Mode}, {'markCovers', 'nameLamps'}) && isequal([labelRow.When.Step], [1 4]));
    assert(isequal(labelRow.When(1).Flags, {'isWorkingCopy', 'meshExists'}) && isempty(labelRow.When(1).GatesPassedOrImplied));
    assert(isequal(labelRow.When(2).GatesPassedOrImplied, 1:3) && isequal(labelRow.When(2).Flags, {'isWorkingCopy'}));
end
assert(isequal(fcn_INTERNAL_rowOf(transitions, 'TR16').When, fcn_INTERNAL_rowOf(transitions, 'TR02').When));
assert(isequal(fcn_INTERNAL_rowOf(transitions, 'TR16').GatesKeep, [1 2]) && contains(fcn_INTERNAL_rowOf(transitions, 'TR16').Note, 'gate 4 has a check'));
% TR03 (ruling RL5): a save with nothing changed is allowed exactly when
% the same save with a change would be. Its alternatives are those of
% TR02 and TR16, of TR07 and of TR09, each marked with its key and step
nothingRow = fcn_INTERNAL_rowOf(transitions, 'TR03');
assert(isequal(nothingRow.ActionKeys, {'saveLabelEdits', 'saveFaceFlips', 'saveLampFunctions'}) && isequal(nothingRow.Steps, [1 2 4 5]));
assert(isequal({nothingRow.When.ActionKey}, {'saveLabelEdits', 'saveLabelEdits', 'saveFaceFlips', 'saveLampFunctions'}));
assert(isequal([nothingRow.When.Step], [1 4 2 5]));
wantedWhen = [fcn_INTERNAL_rowOf(transitions, 'TR02').When, fcn_INTERNAL_rowOf(transitions, 'TR07').When, fcn_INTERNAL_rowOf(transitions, 'TR09').When];
gotWhen = rmfield(nothingRow.When, {'ActionKey', 'Step'});   % (the two marks apart, the conditions are the same)
assert(isequal(gotWhen, rmfield(wantedWhen, {'ActionKey', 'Step'})), 'TR03''s conditions are not those of TR02, TR07 and TR09.');
for oneKey = nothingRow.ActionKeys
    assert(contains(nothingRow.Note, oneKey{1}), 'TR03''s Note does not name %s.', oneKey{1});
end
% TR04 to TR06: the gate has an automatic check (RL26), is not held, and its step is done
for answerRow = [fcn_INTERNAL_rowOf(transitions, 'TR04'), fcn_INTERNAL_rowOf(transitions, 'TR05'), fcn_INTERNAL_rowOf(transitions, 'TR06')]
    assert(isscalar(answerRow.When) && answerRow.When.FlagTargetGateNotHeld && answerRow.When.FlagTargetStepDone && answerRow.When.FlagTargetGateAutomatic);
    assert(isempty(answerRow.Steps));
end
assert(isequal(fcn_INTERNAL_rowOf(transitions, 'FT01').Mirrors, {'TR04', 'TR05', 'TR06', 'TR21'}));
% TR11 (rulings RL7, RL24): the library is known not to have changed; no
% other row asks that, and the stopgap is gone from its Note
flagLibrary = arrayfun(@(oneRow) any(arrayfun(@(oneWhen) any(strcmp(oneWhen.Flags, 'libraryUnchanged')), oneRow.When)), transitions);
assert(isequal({transitions(flagLibrary).ID}, {'TR11'}));
assert(~contains(fcn_INTERNAL_rowOf(transitions, 'TR11').Note, 'stopgap') && contains(fcn_INTERNAL_rowOf(transitions, 'TR11').Note, 'ON11'));
% The classes. TR12 and TR14 are the only actions on a folder classed
% error (RL4); every other transition, the repair too (RL25), runs in a
% nominal and in an off-nominal folder
for ithRow = 1:numel(transitionRows)
    oneRow = transitionRows(ithRow);
    if any(strcmp(oneRow.ID, {'TR12', 'TR14'}))
        assert(isequal(oneRow.Classes, {'nominal', 'offNominal', 'error'}), '%s: Classes', oneRow.ID);
    else
        assert(isequal(oneRow.Classes, {'nominal', 'offNominal'}), '%s: Classes', oneRow.ID);
    end
end
assert(contains(fcn_INTERNAL_rowOf(transitions, 'TR13').Note, 'ON02') && contains(fcn_INTERNAL_rowOf(transitions, 'TR13').Note, 'hands it the finding'));
% The steps each row works on
assert(isequal({transitionRows.Steps}, {zeros(1,0), [1 4], [1 2 4 5], zeros(1,0), zeros(1,0), zeros(1,0), 2, 3, 5, 6, 7, zeros(1,0), zeros(1,0), ...
    zeros(1,0), zeros(1,0), [1 4], 0, 6, 2, 3, zeros(1,0), 6, 6, 3}));
% What writes
assert(isequal({transitions(~[transitions.FlagWrites]).ID}, {'TR03', 'TR15', 'TR20', 'TR21', 'TR22', 'TR23', 'FT01', 'FT02', 'FT03', 'FT04', 'FT05', 'FT06'}));
% The gates a row keeps (TR07 and TR19: gate 1's answer; TR08 and TR20: a build never moves gate 2, D027; TR16: D025, D026)
assert(isequal({transitions.GatesKeep}, [{zeros(1,0), zeros(1,0), zeros(1,0), zeros(1,0), zeros(1,0), zeros(1,0), 1, [1 2]}, repmat({zeros(1,0)}, 1, 7), {[1 2]}, ...
    repmat({zeros(1,0)}, 1, 2), {1}, {[1 2]}, repmat({zeros(1,0)}, 1, 3), {[1 2]}, repmat({zeros(1,0)}, 1, 6)]));
assert(isempty(findobj('Number',figNum)));

%% TEST case: what every row must change, must not change, may change, and its state changes (assertion b)
figNum = 20011;
fprintf(1,'Figure %.0f: TEST case: the change lists of every row, typed out\n', figNum);
% These lists are typed here from the design file's table 6.9 and the
% rulings (RL1, RL2, RL6, RL18, RL27, RL30, the reviewer's condition 9),
% not worked out from the function. A state change is
% {Kind, Number, From, To, If, FlagHeld}; From {} is "from any state".
wasDone = {'done', 'outOfDate'};
refused = {{}, {'Everything'}, {}, {}};
wantedChanges = {
    'TR01', {'WorkingCopy', 'StartRecord', 'Journal'}, {'Library'}, {'BuildRecord', 'RestedOn'}, {}
    'TR02', {'Labels', 'Journal'}, {'Flips', 'Answers', 'Mesh'}, {}, ...
    {'gate', 1, {'passed', 'failed'}, 'stale', '', false; 'gate', 2, {}, 'stale', 'answered', false; ...
    'step', 2, wasDone, 'outOfDate', '', false; 'step', 3, wasDone, 'outOfDate', '', false; 'step', 4, {}, '', '', false}
    'TR03', {}, {'Everything'}, {}, {}
    'TR04', {'Answers', 'Journal'}, {'Labels', 'Flips', 'Lamps'}, {}, {'gate', 0, {}, 'passed', '', false; 'gate', -1, {}, '', '', false}
    'TR05', {'Answers', 'Journal'}, {'Labels', 'Flips', 'Lamps'}, {}, {'gate', 0, {}, 'failed', '', false}
    'TR06', {'Answers', 'Journal'}, {'Labels', 'Flips', 'Lamps'}, {}, {'gate', 0, {}, 'failed', '', false; 'gate', -1, {}, '', '', true}
    'TR07', {'Flips', 'RestedOn', 'Journal'}, {'Labels', 'Answers'}, {}, ...
    {'step', 2, {}, 'done', '', false; 'gate', 2, {}, 'stale', 'answered', false; 'step', 3, wasDone, 'outOfDate', '', false}
    'TR08', {'Mesh', 'Derived', 'Journal'}, {'Labels', 'Flips', 'Lamps', 'Answers'}, {'BuildRecord', 'Stage1RestedOn'}, ...
    {'step', 3, {}, 'done', '', false; 'gate', 3, {}, 'implied', '', false}
    'TR09', {'Lamps', 'Journal'}, {'Mesh', 'Labels'}, {}, {'step', 5, {}, '', '', false; 'gate', 5, {}, '', '', false}
    'TR10', {'Answers', 'Journal'}, {'Labels', 'Flips', 'Lamps'}, {}, {'gate', 6, {}, 'implied', '', false}
    'TR11', {'Library', 'WorkingCopy', 'StartRecord', 'Journal'}, {'Labels', 'Flips', 'Lamps', 'Answers'}, {}, {'step', 7, {}, 'done', '', false}
    'TR12', {'WorkingCopy'}, {'Library'}, {}, {}
    'TR13', {'Journal'}, {'Library'}, {}, {}
    'TR14', {'SetAsideFolder', 'WorkingCopy', 'StartRecord', 'Journal'}, {'SetAsideFiles'}, {}, {}
    'TR15', {}, {'Everything'}, {}, {}
    'TR16', {'Labels', 'Journal'}, {'Flips', 'Mesh', 'Answers'}, {}, {'step', 3, wasDone, 'outOfDate', '', false; 'step', 4, {}, '', '', false}
    'TR17', {'RawMesh', 'Derived', 'Mesh', 'BuildRecord', 'Journal'}, {'Library', 'Labels', 'Flips', 'Lamps', 'Answers'}, {}, {'step', 0, {}, 'done', '', false}
    'TR18', {'Answers', 'Journal'}, {'Labels', 'Flips', 'Lamps', 'Mesh', 'Library'}, {}, ...
    {'step', 6, {'notDone', 'outOfDate'}, 'done', '', false; 'gate', 6, {}, '', '', false}
    'TR19', {'RestedOn', 'Journal'}, {'Flips', 'Labels', 'Answers', 'Library'}, {}, {'step', 2, {}, 'done', '', false}
    'TR20', {}, {'Mesh', 'Labels', 'Flips', 'Lamps', 'Answers', 'Library', 'Journal'}, {}, {}
    'TR21', {}, {'Everything'}, {}, {}
    'TR22', {}, {'Everything'}, {}, {}
    'TR23', {}, {'Everything'}, {}, {}
    'TR24', {'BuildRecord', 'Journal'}, {'Mesh', 'Labels', 'Flips', 'Lamps', 'Answers'}, {'Stage1RestedOn', 'Derived'}, ...
    {'step', 3, {}, 'done', '', false; 'gate', 3, {}, 'implied', '', false}
    'FT01', refused{:}
    'FT02', refused{:}
    'FT03', refused{:}
    'FT04', refused{:}
    'FT05', refused{:}
    'FT06', refused{:}
    };
assert(isequal(wantedChanges(:, 1)', {transitions.ID}), 'The typed-out list does not hold every row once, in order.');
for ithRow = 1:numel(transitions)
    thisRow = transitions(ithRow);
    where = thisRow.ID;
    assert(fcn_INTERNAL_sameNames(thisRow.MustChange, wantedChanges{ithRow, 2}), '%s: MustChange is {%s}', where, strjoin(thisRow.MustChange, ', '));
    assert(fcn_INTERNAL_sameNames(thisRow.MustNotChange, wantedChanges{ithRow, 3}), '%s: MustNotChange is {%s}', where, strjoin(thisRow.MustNotChange, ', '));
    assert(fcn_INTERNAL_sameNames(thisRow.MayChange, wantedChanges{ithRow, 4}), '%s: MayChange is {%s}', where, strjoin(thisRow.MayChange, ', '));
    wanted = wantedChanges{ithRow, 5};
    got = thisRow.StateChanges;
    assert(numel(got) == size(wanted, 1), '%s: %d state changes, %d wanted', where, numel(got), size(wanted, 1));
    for ithChange = 1:numel(got)
        assert(strcmp(got(ithChange).Kind, wanted{ithChange, 1}) && got(ithChange).Number == wanted{ithChange, 2} ...
            && fcn_INTERNAL_sameNames(got(ithChange).From, wanted{ithChange, 3}) && strcmp(got(ithChange).To, wanted{ithChange, 4}) ...
            && strcmp(got(ithChange).If, wanted{ithChange, 5}) && got(ithChange).FlagHeld == wanted{ithChange, 6}, '%s: its state change %d', where, ithChange);
    end
end
% The journal lines (rulings RL6, RL30): one for every row that writes,
% but for TR12 (the copy is gone); TR14 writes its line in the fresh copy
assert(isequal([transitions.JournalLines], [1 1 0 1 1 1 1 1 1 1 1 0 1 1 0 1 1 1 1, 0 0 0 0, 1, 0 0 0 0 0 0]));
% (the names the rulings added, and the rows that hold them)
holds = @(name) {transitions(arrayfun(@(oneRow) any(strcmp([oneRow.MustChange, oneRow.MustNotChange, oneRow.MayChange], name)), transitions)).ID};
assert(isequal(holds('RawMesh'), {'TR17'}));
assert(isequal(holds('RestedOn'), {'TR01', 'TR07', 'TR19'}));
assert(isequal(holds('StartRecord'), {'TR01', 'TR11', 'TR14'}));
assert(isequal({transitions(~cellfun(@isempty, {transitions.MayChange})).ID}, {'TR01', 'TR08', 'TR24'}) && contains(fcn_INTERNAL_rowOf(transitions, 'TR01').Note, ...
    'written only when the folder has none and a built mesh exists (D020)'));
% (ruling RL83: a build may write the build record and the stage-1 cache's
% rested-on record; it must change the built mesh. The import, TR17, still
% must write the build record: nothing was ruled for it)
assert(isequal(holds('Stage1RestedOn'), {'TR08', 'TR24'}) && isequal(holds('BuildRecord'), {'TR01', 'TR08', 'TR17', 'TR24'}));
assert(any(strcmp(fcn_INTERNAL_rowOf(transitions, 'TR08').MustChange, 'Mesh')) && contains(fcn_INTERNAL_rowOf(transitions, 'TR08').Note, 'RL83') ...
    && contains(fcn_INTERNAL_rowOf(transitions, 'TR08').Note, 'changes the mesh and not the record'));
% (held is an overlay: only TR06 sets it, on the gates below the one answered; no row uses the condition kept for gate 4: RL2)
for ithRow = 1:numel(transitions)
    changes = transitions(ithRow).StateChanges;
    assert(any([changes.FlagHeld]) == strcmp(transitions(ithRow).ID, 'TR06'), '%s: FlagHeld', transitions(ithRow).ID);
    assert(~any(strcmp({changes.Kind}, 'gate') & [changes.Number] == 4), '%s: a state change of gate 4', transitions(ithRow).ID);
    assert(~any(strcmp({changes.If}, 'answeredAndNamesChanged')), '%s: answeredAndNamesChanged', transitions(ithRow).ID);
end
assert(isempty(findobj('Number',figNum)));

%% TEST case: the repairs: every field, its type and its values
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: the repairs\n', figNum);
assert(isequal(fieldnames(repairs)', {'Code', 'EvidenceClass', 'Finding', 'NextTo', 'NextKind', 'NextNumber', 'NextWord', 'Repair', 'RepairKey', 'ClearedBy', ...
    'FlagNeedsRepair', 'FlagNeedsStepGates', 'FlagAsks', 'Steps', 'StepsFrom', 'FoundBy', 'FlagDetectable', 'Facts', 'Transition', ...
    'MustChange', 'MayChange', 'MustNotChange', 'JournalLines', 'RefusedReason', 'From', 'Note'}));
for ithRepair = 1:numel(repairs)
    thisRepair = repairs(ithRepair);
    where = thisRepair.Code;
    assert(any(strcmp(thisRepair.EvidenceClass, {'S', 'C', 'E'})), '%s: EvidenceClass', where);
    assert(fcn_INTERNAL_isText(thisRepair.Finding) && ~isempty(thisRepair.Finding), '%s: Finding', where);
    assert(fcn_INTERNAL_isText(thisRepair.NextTo) && ~isempty(thisRepair.NextTo), '%s: NextTo', where);
    assert(fcn_INTERNAL_isText(thisRepair.Repair) && ~isempty(thisRepair.Repair), '%s: Repair', where);
    assert(fcn_INTERNAL_isText(thisRepair.RepairKey) && fcn_INTERNAL_isText(thisRepair.ClearedBy), '%s: RepairKey, ClearedBy', where);
    % (the action that clears it is an action of the table, and not the repair itself)
    assert(isempty(thisRepair.ClearedBy) || (any(strcmp(thisRepair.ClearedBy, {transitionRows.ActionKey})) && ~strcmp(thisRepair.ClearedBy, 'repair')), '%s: ClearedBy', where);
    assert(islogical(thisRepair.FlagNeedsRepair) && isscalar(thisRepair.FlagNeedsRepair), '%s: FlagNeedsRepair', where);
    assert(islogical(thisRepair.FlagAsks) && isscalar(thisRepair.FlagAsks), '%s: FlagAsks', where);
    % (a repair that needs its step's gates is a repair, and names the steps whose gates it needs)
    assert(islogical(thisRepair.FlagNeedsStepGates) && isscalar(thisRepair.FlagNeedsStepGates), '%s: FlagNeedsStepGates', where);
    assert(~thisRepair.FlagNeedsStepGates || (~isempty(thisRepair.RepairKey) && ~isempty(thisRepair.Steps) && strcmp(thisRepair.StepsFrom, 'fixed')), ...
        '%s: needs its step''s gates, and has no repair or no fixed steps', where);
    assert(fcn_INTERNAL_isNumberList(thisRepair.Steps) && all(ismember(thisRepair.Steps, stepNumbers)), '%s: Steps', where);
    assert(any(strcmp(thisRepair.StepsFrom, {'fixed', 'file', 'gate'})), '%s: StepsFrom', where);
    assert(any(strcmp(thisRepair.FoundBy, {'classify', 'health'})), '%s: FoundBy', where);
    assert(islogical(thisRepair.FlagDetectable) && isscalar(thisRepair.FlagDetectable), '%s: FlagDetectable', where);
    assert(fcn_INTERNAL_isNameList(thisRepair.Facts), '%s: Facts', where);
    assert(strcmp(thisRepair.Transition, 'TR13'), '%s: Transition', where);
    assert(fcn_INTERNAL_isText(thisRepair.From) && fcn_INTERNAL_isText(thisRepair.Note), '%s: From, Note', where);
    % (the state it is next to: a gate or a step that exists, and a word of 6.3)
    assert(fcn_INTERNAL_isNumberList(thisRepair.NextNumber) && numel(thisRepair.NextNumber) <= 1, '%s: NextNumber', where);
    switch thisRepair.NextKind
        case ''
            assert(isempty(thisRepair.NextNumber) && isempty(thisRepair.NextWord), '%s: no item, yet a number or a word', where);
        case 'gate'
            assert(any(thisRepair.NextNumber == [gateNumbers, 0]) && any(strcmp(thisRepair.NextWord, gateWords)), '%s: its gate', where);
        case 'step'
            assert(any(thisRepair.NextNumber == stepNumbers) && any(strcmp(thisRepair.NextWord, stepWords)), '%s: its step', where);
        otherwise
            error('%s: NextKind is %s', where, thisRepair.NextKind);
    end
    % (a row needs a repair exactly when it names one; a repair that asks is a repair)
    assert(thisRepair.FlagNeedsRepair == ~isempty(thisRepair.RepairKey), '%s: FlagNeedsRepair and RepairKey', where);
    assert(~thisRepair.FlagAsks || thisRepair.FlagNeedsRepair, '%s: asks, yet needs no repair', where);
    % (every finding has a way out by name: an action that clears it, or its own repair)
    assert(~isempty(thisRepair.ClearedBy) || ~isempty(thisRepair.RepairKey), '%s: no ClearedBy and no RepairKey', where);
    % (ruling RL81: what the repair writes, with the names the transitions
    % use; no name twice; the journal and the lists agree, as for a
    % transition; a repair with no key writes nothing)
    lists = {thisRepair.MustChange, thisRepair.MayChange, thisRepair.MustNotChange};
    for ithList = 1:numel(lists)
        assert(fcn_INTERNAL_isNameList(lists{ithList}) && all(ismember(lists{ithList}, changeNames)), '%s: a change list', where);
    end
    allNames = [lists{:}];
    assert(numel(unique(allNames)) == numel(allNames), '%s: a name in two of the lists, or twice in one', where);
    assert(isnumeric(thisRepair.JournalLines) && isscalar(thisRepair.JournalLines) && any(thisRepair.JournalLines == [0 1]), '%s: JournalLines', where);
    assert(isequal(thisRepair.JournalLines, 1) == any(strcmp(thisRepair.MustChange, 'Journal')), '%s: JournalLines and MustChange', where);
    assert(~any(strcmp([thisRepair.MayChange, thisRepair.MustNotChange], 'Journal')), '%s: the journal outside MustChange', where);
    assert(~any(strcmp(allNames, 'Library')), '%s: the library is row TR13''s to keep, not repeated here', where);
    assert(~isempty(thisRepair.RepairKey) || isempty(allNames), '%s: no repair, yet it writes', where);
    % (ruling RL67: why a repair cannot run yet; such a repair writes nothing)
    assert(fcn_INTERNAL_isText(thisRepair.RefusedReason), '%s: RefusedReason', where);
    assert(isempty(thisRepair.RefusedReason) || (~isempty(thisRepair.RepairKey) && isempty(allNames) && thisRepair.JournalLines == 0), '%s: refused, yet it writes', where);
end
% (what each repair writes, typed out here from the rulings and from the
% header table of fcn_CarMesh3D_actionRepair, not worked out from the
% function: {Code, MustChange, MayChange, MustNotChange, JournalLines}.
% The refused repairs have empty lists: ON01 until P7, ON04 (no repair),
% ON09 and ON10 (the repair action does not make them))
wantedWrites = {
    'ON01', {}, {}, {}, 0
    'ON02', {'Journal'}, {}, {'Labels', 'Flips', 'Lamps', 'Mesh', 'Answers'}, 1
    'ON04', {}, {}, {}, 0
    'ON05', {'Labels', 'Journal'}, {}, {'Flips', 'Mesh', 'Answers'}, 1
    'ON06', {'Flips', 'Journal'}, {'RestedOn'}, {'Labels', 'Answers'}, 1
    'ON08', {'SetAsideFolder', 'WorkingCopy', 'StartRecord', 'Journal'}, {'BuildRecord', 'RestedOn'}, {'SetAsideFiles'}, 1
    'ON09', {}, {}, {}, 0
    'ON10', {}, {}, {}, 0
    'ON11', {'StartRecord', 'Journal'}, {}, {'Labels', 'Flips', 'Lamps', 'Mesh', 'Answers'}, 1
    };
assert(isequal(wantedWrites(:, 1)', {repairs.Code}));
for ithRepair = 1:numel(repairs)
    thisRepair = repairs(ithRepair);
    assert(fcn_INTERNAL_sameNames(thisRepair.MustChange, wantedWrites{ithRepair, 2}), '%s: MustChange is {%s}', thisRepair.Code, strjoin(thisRepair.MustChange, ', '));
    assert(fcn_INTERNAL_sameNames(thisRepair.MayChange, wantedWrites{ithRepair, 3}), '%s: MayChange is {%s}', thisRepair.Code, strjoin(thisRepair.MayChange, ', '));
    assert(fcn_INTERNAL_sameNames(thisRepair.MustNotChange, wantedWrites{ithRepair, 4}), '%s: MustNotChange is {%s}', thisRepair.Code, strjoin(thisRepair.MustNotChange, ', '));
    assert(thisRepair.JournalLines == wantedWrites{ithRepair, 5}, '%s: JournalLines', thisRepair.Code);
end
% (ON08's repair is the set-aside, row TR14, and the fresh copy it makes
% may write what row TR01 may write)
assert(fcn_INTERNAL_sameNames(fcn_INTERNAL_repairOf(repairs, 'ON08').MustChange, fcn_INTERNAL_rowOf(transitions, 'TR14').MustChange) ...
    && fcn_INTERNAL_sameNames(fcn_INTERNAL_repairOf(repairs, 'ON08').MustNotChange, fcn_INTERNAL_rowOf(transitions, 'TR14').MustNotChange) ...
    && fcn_INTERNAL_sameNames(fcn_INTERNAL_repairOf(repairs, 'ON08').MayChange, fcn_INTERNAL_rowOf(transitions, 'TR01').MayChange));
% (row TR13 keeps the library for every repair, and says where a repair's own lists are)
assert(isequal(fcn_INTERNAL_rowOf(transitions, 'TR13').MustNotChange, {'Library'}) && contains(fcn_INTERNAL_rowOf(transitions, 'TR13').Note, 'RL81') ...
    && contains(fcn_INTERNAL_rowOf(transitions, 'TR13').Note, 'end checks a repair against those lists'));
% (ruling RL67: only ON01's repair cannot run yet, and the row says why in the ruling's words)
assert(isequal({repairs(~cellfun(@isempty, {repairs.RefusedReason})).Code}, {'ON01'}));
assert(strcmp(fcn_INTERNAL_repairOf(repairs, 'ON01').RefusedReason, 'making the stage-1 cache alone is not built yet (P7)') ...
    && contains(fcn_INTERNAL_repairOf(repairs, 'ON01').Note, 'RL67'));
% (the values, typed out from the design file's table 6.8 and the rulings RL21 to RL24)
assert(isequal({repairs.EvidenceClass}, {'S', 'C', 'C', 'C', 'C', 'E', 'E', 'S', 'C'}));
assert(isequal({repairs.RepairKey}, {'rebuildStage1', 'journalNote', '', 'removeEdit', 'dropFlips', 'setAsideAndRecopy', 'buildAgain', 'regenerateScript', 'writeStartRecord'}));
assert(isequal({repairs.ClearedBy}, {'', '', 'answerGate', 'saveLabelEdits', 'saveFaceFlips', '', 'build', '', ''}));
assert(isequal([repairs.FlagNeedsRepair], [true true false true true true true true true]));
assert(isequal([repairs.FlagAsks], [false false false true true true true true true]));
% (RL51: the repairs that change a step's own file: remove an edit, drop unmatched flips)
assert(isequal({repairs([repairs.FlagNeedsStepGates]).Code}, {'ON05', 'ON06'}));
assert(isequal({repairs([repairs.FlagNeedsStepGates]).RepairKey}, {'removeEdit', 'dropFlips'}));
% (the item each row is next to, typed out. RL49: ON08 names none: it changes no step's word)
assert(isequal({repairs.NextKind}, {'', '', 'gate', '', 'step', '', '', 'step', ''}));
assert(isequal({repairs.NextWord}, {'', '', 'stale', '', 'outOfDate', '', '', 'cannotStart', ''}));
assert(isequal(cellfun(@(number) num2str(number), {repairs.NextNumber}, 'UniformOutput', false), {'', '', '0', '', '2', '', '', '2', ''}));
assert(isequal(cellfun(@(list) num2str(list), {repairs.Steps}, 'UniformOutput', false), {'', '', '', '1  4', '2', '7', '3', '2', '7'}));
assert(isequal({repairs.StepsFrom}, {'fixed', 'file', 'gate', 'fixed', 'fixed', 'file', 'file', 'fixed', 'fixed'}));
assert(numel(unique({repairs.RepairKey})) == numel(repairs));
% (D022: only ON02 is found by the folder-health check; RL8: only ON09 has no fact that shows it, until P4)
assert(isequal({repairs(strcmp({repairs.FoundBy}, 'health')).Code}, {'ON02'}));
assert(isequal({repairs(~[repairs.FlagDetectable]).Code}, {'ON09'}) && contains(fcn_INTERNAL_repairOf(repairs, 'ON09').Note, 'P4'));
% (RL22, RL23: ON01 is only a cache that is missing or cannot be read, and its repair makes it again, asking nothing)
cacheRepair = fcn_INTERNAL_repairOf(repairs, 'ON01');
assert(strcmp(cacheRepair.Finding, 'the stage-1 cache is missing, cannot be read, or holds no usable mesh, while the built mesh is present'));
assert(strcmp(cacheRepair.Repair, 'make the stage-1 cache again (a derived file; no gate is needed; no state changes)') && isempty(cacheRepair.Steps));
% (RL7: ON08 is an off-nominal finding with a repair; its E is the kind of evidence, not a class of folder)
libraryRepair = fcn_INTERNAL_repairOf(repairs, 'ON08');
assert(strcmp(libraryRepair.FoundBy, 'classify') && contains(libraryRepair.Note, 'not a class of folder') && contains(libraryRepair.Note, 'kind of evidence'));
assert(strcmp(libraryRepair.NextTo, 'the state the fingerprints give; a commit is refused') && isempty(libraryRepair.NextKind) ...
    && isempty(libraryRepair.NextNumber) && isempty(libraryRepair.NextWord) && contains(libraryRepair.Note, 'RL49'));
% (RL24: a working copy with no start record)
startRepair = fcn_INTERNAL_repairOf(repairs, 'ON11');
assert(strcmp(startRepair.Finding, 'this working copy''s record of what it started from is missing, cannot be read, or does not cover every file a commit carries'));
assert(strcmp(startRepair.NextTo, 'the state the fingerprints give; a commit is refused'));
assert(strcmp(startRepair.Repair, 'ask the person whether the library has changed since this copy was made; on No, write the start record from the library as it is now'));
assert(isequal(startRepair.Facts, {'RestedOn.Start', 'Kind'}) && contains(startRepair.Note, 'RL24') && contains(startRepair.Note, 'minor user queries'));
% (the states the rows name)
assert(strcmp(fcn_INTERNAL_repairOf(repairs, 'ON04').NextKind, 'gate') && fcn_INTERNAL_repairOf(repairs, 'ON04').NextNumber == 0 && strcmp(fcn_INTERNAL_repairOf(repairs, 'ON04').NextWord, 'stale'));
assert(fcn_INTERNAL_repairOf(repairs, 'ON06').NextNumber == 2 && strcmp(fcn_INTERNAL_repairOf(repairs, 'ON06').NextWord, 'outOfDate'));
assert(fcn_INTERNAL_repairOf(repairs, 'ON10').NextNumber == 2 && strcmp(fcn_INTERNAL_repairOf(repairs, 'ON10').NextWord, 'cannotStart'));
% (every repair the case catalogue has a case for, but those of the rows it still holds alone, is a repair here)
catalogueCases = fcn_CarMesh3D_processCases(FigNum=-1);
repairActions = strrep({catalogueCases(strcmp({catalogueCases.Row}, 'TR13')).Action}, 'repair:', '');
assert(isempty(setdiff(setdiff(repairActions, rowsOnlyInCatalogue), {repairs([repairs.FlagNeedsRepair]).Code})));
assert(isempty(findobj('Number',figNum)));

%% TEST case: every repair row has a way out, by a small reading of the table (assertion c)
figNum = 20012;
fprintf(1,'Figure %.0f: TEST case: a way out of every finding\n', figNum);
% The reading is fcn_INTERNAL_allowed, at the end of this script: the
% header's rule RR5, written again here in a few lines, so that the
% table is read by two hands. The state: a working copy with every gate
% passed or implied and none held, every step done, every flag true, and
% ONE finding.
for ithRepair = 1:numel(repairs)
    thisRepair = repairs(ithRepair);
    state = fcn_INTERNAL_goodState(tables);
    % (the steps the finding touches: its own; for 'gate', gate 1's; for 'file', also the flips' step)
    findingSteps = thisRepair.Steps;
    if strcmp(thisRepair.StepsFrom, 'gate')
        findingSteps = [findingSteps, gates(1).Step]; %#ok<AGROW>
    elseif strcmp(thisRepair.StepsFrom, 'file')
        findingSteps = [findingSteps, steps(cellfun(@(files) any(strcmp(files, 'Flips')), {steps.Files})).Number]; %#ok<AGROW>
    end
    if strcmp(thisRepair.FoundBy, 'classify')
        state.Class = 'offNominal';
        state.Findings = struct('Code', thisRepair.Code, 'Steps', findingSteps);
    else
        % (a health notice, ON02, is never among the state's findings:
        % the folder stays nominal, and the caller hands the notice in)
        state.Notices = {thisRepair.Code};
    end
    flagByAction = ~isempty(thisRepair.ClearedBy) && fcn_INTERNAL_allowed(tables, state, thisRepair.ClearedBy, 'markCovers', 1);
    flagByRepair = ~isempty(thisRepair.RepairKey) && fcn_INTERNAL_allowed(tables, state, 'repair', '', 0, thisRepair.Code);
    % (RL51: a repair that changes a step's own file needs that step's
    % gates. With the first gate of its step's list not passed, it is
    % refused; the other repairs do not care)
    stale = state;
    stale.Gates(1).State = 'stale';
    for ithGate = 2:6
        stale.Gates(ithGate).FlagHeld = true;
    end
    needsGate = thisRepair.FlagNeedsStepGates && any(arrayfun(@(number) ~isempty(steps([steps.Number] == number).OpenWhenGates), thisRepair.Steps));
    % (ruling RL67: a repair that cannot run yet is refused by the table,
    % whatever the gates. ON01 is the one finding with no way out until
    % plan step P7: its repair is refused and no action clears it; it
    % touches no step, so it locks nothing)
    flagCannotRun = ~isempty(thisRepair.RefusedReason);
    if ~isempty(thisRepair.RepairKey)
        assert(fcn_INTERNAL_allowed(tables, stale, 'repair', '', 0, thisRepair.Code) == (~needsGate && ~flagCannotRun), '%s: its repair with gate 1 stale', thisRepair.Code);
    end
    if flagCannotRun
        assert(strcmp(thisRepair.Code, 'ON01') && ~flagByRepair && isempty(thisRepair.ClearedBy) && isempty(thisRepair.Steps) && strcmp(thisRepair.StepsFrom, 'fixed'), ...
            '%s: a repair that cannot run, on a finding that is not ON01 or that locks a step', thisRepair.Code);
        continue
    end
    assert(flagByAction || flagByRepair, '%s: neither its ClearedBy action nor the repair is allowed in a state that has only this finding.', thisRepair.Code);
    % (where the row names both, both are allowed: ruling RL21)
    assert(isempty(thisRepair.ClearedBy) || flagByAction, '%s: its own ClearedBy action (%s) is locked.', thisRepair.Code, thisRepair.ClearedBy);
    assert(isempty(thisRepair.RepairKey) || flagByRepair, '%s: the repair action is locked.', thisRepair.Code);
end
% The same reading, on the cases the rulings were made for:
good = fcn_INTERNAL_goodState(tables);
% (in the good state every action of a working copy is allowed, but TR01's and the import's)
assert(fcn_INTERNAL_allowed(tables, good, 'build', '', 0) && fcn_INTERNAL_allowed(tables, good, 'commit', '', 0) ...
    && fcn_INTERNAL_allowed(tables, good, 'saveLabelEdits', 'nameLamps', 0) && fcn_INTERNAL_allowed(tables, good, 'answerGate', '', 2));
% (RL18: gate 1 stale, gate 2 passed underneath and held: no build)
state = good;
state.Gates(1).State = 'stale';
for ithGate = 2:6
    state.Gates(ithGate).FlagHeld = true;
end
assert(~fcn_INTERNAL_allowed(tables, state, 'build', '', 0) && ~fcn_INTERNAL_allowed(tables, state, 'saveFaceFlips', '', 0));
assert(~fcn_INTERNAL_allowed(tables, state, 'answerGate', '', 2) && fcn_INTERNAL_allowed(tables, state, 'answerGate', '', 1));
assert(fcn_INTERNAL_allowed(tables, state, 'saveLabelEdits', 'markCovers', 0) && ~fcn_INTERNAL_allowed(tables, state, 'saveLabelEdits', 'nameLamps', 0));
% (RL19: on the library folder nothing that writes in a working copy is allowed; a flag not known is refused)
state = good;
state.Flags.isWorkingCopy = false;
state.Flags.inLibrary = true;
assert(~fcn_INTERNAL_allowed(tables, state, 'saveLabelEdits', 'markCovers', 0) && ~fcn_INTERNAL_allowed(tables, state, 'build', '', 0) ...
    && ~fcn_INTERNAL_allowed(tables, state, 'discard', '', 0));
state.Flags.noWorkingCopy = true;
assert(fcn_INTERNAL_allowed(tables, state, 'makeWorkingCopy', '', 0));
state.Flags.noWorkingCopy = [];
assert(~fcn_INTERNAL_allowed(tables, state, 'makeWorkingCopy', '', 0));
state = good;
state.Flags.libraryUnchanged = [];
assert(~fcn_INTERNAL_allowed(tables, state, 'commit', '', 0) && fcn_INTERNAL_allowed(tables, state, 'build', '', 0));
% (RL20: a label save with no mode named is refused)
assert(~fcn_INTERNAL_allowed(tables, good, 'saveLabelEdits', '', 0));
% (RL26: a gate with no check cannot be answered)
assert(~fcn_INTERNAL_allowed(tables, good, 'answerGate', '', 3) && ~fcn_INTERNAL_allowed(tables, good, 'answerGate', '', 6));
% (RL21: a finding locks the other actions on its step: with the script's
% finding ON10 on step 2, a flips save is refused and the repair allowed)
state = good;
state.Class = 'offNominal';
state.Findings = struct('Code', 'ON10', 'Steps', 2);
assert(~fcn_INTERNAL_allowed(tables, state, 'saveFaceFlips', '', 0) && fcn_INTERNAL_allowed(tables, state, 'repair', '', 0, 'ON10') ...
    && fcn_INTERNAL_allowed(tables, state, 'build', '', 0));
% (RL48: step 2 cannot start: its save is refused, also with no finding; the script's repair still runs)
state.StepStates{state.StepNumbers == 2} = 'cannotStart';
assert(~fcn_INTERNAL_allowed(tables, state, 'saveFaceFlips', '', 0) && fcn_INTERNAL_allowed(tables, state, 'repair', '', 0, 'ON10'));
state.Findings = state.Findings([]);
state.Class = 'nominal';
assert(~fcn_INTERNAL_allowed(tables, state, 'saveFaceFlips', '', 0) && fcn_INTERNAL_allowed(tables, state, 'build', '', 0));
% (RL45: an action on an item with no state is refused, the answering of a gate included)
state = good;
state.Gates(2).State = '';
assert(~fcn_INTERNAL_allowed(tables, state, 'answerGate', '', 2) && fcn_INTERNAL_allowed(tables, state, 'answerGate', '', 1) ...
    && ~fcn_INTERNAL_allowed(tables, state, 'build', '', 0));
state = good;
state.StepStates{state.StepNumbers == 5} = '';
assert(~fcn_INTERNAL_allowed(tables, state, 'saveLampFunctions', '', 0) && fcn_INTERNAL_allowed(tables, state, 'build', '', 0));
% (RL44: a repair runs only for a finding the state holds; a notice handed in counts only for a health row)
state = good;
state.Notices = {'ON11', 'ON02'};
assert(~fcn_INTERNAL_allowed(tables, state, 'repair', '', 0, 'ON11') && fcn_INTERNAL_allowed(tables, state, 'repair', '', 0, 'ON02'));
assert(~fcn_INTERNAL_allowed(tables, good, 'repair', '', 0, 'ON02') && ~fcn_INTERNAL_allowed(tables, good, 'repair', '', 0, 'ON04'));
% (RL53: the import needs no mesh, and its inputs)
state = good;
state.Flags.noMesh = true;
state.Flags.meshExists = false;
assert(fcn_INTERNAL_allowed(tables, state, 'importModel', '', 0));
state.Flags.importInputsExist = false;
assert(~fcn_INTERNAL_allowed(tables, state, 'importModel', '', 0));
state.Flags.importInputsExist = true;
state.StepStates{state.StepNumbers == 0} = 'cannotStart';
assert(~fcn_INTERNAL_allowed(tables, state, 'importModel', '', 0));
% (RL4: on a folder classed error only discard and set aside remain)
state = good;
state.Class = 'error';
errorKeys = unique([transitionRows.ActionKeys]);
flagAllowed = cellfun(@(key) fcn_INTERNAL_allowed(tables, state, key, 'markCovers', 1), errorKeys);
assert(isequal(errorKeys(flagAllowed), {'discard', 'setAside'}));
assert(isempty(findobj('Number',figNum)));

%% TEST case: the words: every word used in the tables is in its list, and every entry is used (ruling RL54)
figNum = 20013;
fprintf(1,'Figure %.0f: TEST case: tables.Words\n', figNum);
words = tables.Words;
assert(isequal(fieldnames(words)', {'StepStates', 'GateStates', 'Flags', 'ActionKeys', 'RefusedWhen', 'StepsFrom', 'Classes', 'StateChangeIf'}));
% (the lists, typed out)
assert(isequal(words.StepStates, {'cannotStart', 'notDone', 'done', 'outOfDate'}));
assert(isequal(words.GateStates, {'notChecked', 'passed', 'failed', 'stale', 'implied'}));
assert(isequal(words.Flags, {'inLibrary', 'isWorkingCopy', 'noWorkingCopy', 'workingCopyWithChanges', 'meshExists', 'noMesh', 'importInputsExist', ...
    'findingPresent', 'libraryUnchanged'}));
assert(isequal(words.ActionKeys, {'makeWorkingCopy', 'saveLabelEdits', 'answerGate', 'saveFaceFlips', 'build', 'saveLampFunctions', 'approveReview', ...
    'commit', 'discard', 'repair', 'setAside', 'resume', 'importModel', 'saveReviewAnswers', 'anyWrite'}));
assert(isequal(words.RefusedWhen, {'targetGateHeld', 'gateNotPassed', 'libraryWriteNotCommit', 'classError', 'writerRefusesData'}));
assert(isequal(words.StepsFrom, {'fixed', 'file', 'gate'}));
assert(isequal(words.Classes, {'nominal', 'offNominal', 'error'}));
assert(isequal(words.StateChangeIf, {'answered'}));
% (what the tables use, gathered from every place a word of each kind stands)
used = struct('StepStates', {[steps.States]}, 'GateStates', {[gates.States]}, 'Flags', {cell(1, 0)}, 'ActionKeys', {[{transitions.ActionKey}, [transitions.ActionKeys], {repairs.ClearedBy}]}, ...
    'RefusedWhen', {{transitions.RefusedWhen}}, 'StepsFrom', {{repairs.StepsFrom}}, 'Classes', {[transitions.Classes]}, 'StateChangeIf', {cell(1, 0)});
for ithRow = 1:numel(transitions)
    when = transitions(ithRow).When;
    used.Flags = [used.Flags, when.Flags];
    used.ActionKeys = [used.ActionKeys, {when.ActionKey}];
    changes = transitions(ithRow).StateChanges;
    used.StateChangeIf = [used.StateChangeIf, {changes.If}];
    for ithChange = 1:numel(changes)
        if strcmp(changes(ithChange).Kind, 'gate')
            used.GateStates = [used.GateStates, changes(ithChange).From, {changes(ithChange).To}];
        else
            used.StepStates = [used.StepStates, changes(ithChange).From, {changes(ithChange).To}];
        end
    end
end
used.GateStates = [used.GateStates, {repairs(strcmp({repairs.NextKind}, 'gate')).NextWord}];
used.StepStates = [used.StepStates, {repairs(strcmp({repairs.NextKind}, 'step')).NextWord}];
listNames = fieldnames(words)';
for ithList = 1:numel(listNames)
    name = listNames{ithList};
    list = words.(name);
    usedWords = used.(name);
    usedWords = unique(usedWords(~cellfun(@isempty, usedWords)));   % ('' is "none" or "always", never a word)
    assert(fcn_INTERNAL_isNameList(list) && numel(unique(list)) == numel(list) && ~any(cellfun(@isempty, list)), 'Words.%s: not a list of different names', name);
    notListed = setdiff(usedWords, list);
    notUsed = setdiff(list, usedWords);
    assert(isempty(notListed), 'Words.%s does not hold a word the tables use: %s', name, strjoin(notListed, ', '));
    assert(isempty(notUsed), 'Words.%s holds a word the tables do not use: %s', name, strjoin(notUsed, ', '));
end
assert(isempty(findobj('Number',figNum)));

%% TEST case: a second call gives the same tables
figNum = 20007;
fprintf(1,'Figure %.0f: TEST case: the same tables twice\n', figNum);
tablesAgain = fcn_CarMesh3D_processSteps;
assert(isequal(tablesAgain, tables));   % (isequal is enough: no value in the tables is NaN)
assert(isempty(findobj('Number',figNum)));

%% TEST case: the function is pure data: no file read, no clock, no stored state, no window, no other CarMesh3D function
figNum = 20008;
fprintf(1,'Figure %.0f: TEST case: the function''s own text\n', figNum);
% (this test reads the function's file as text and searches it; the
% function itself reads nothing)
sourceFile = which('fcn_CarMesh3D_processSteps');
assert(~isempty(sourceFile));
sourceLines = regexp(fileread(sourceFile), '\r?\n', 'split');
codeLines = regexprep(sourceLines, '%.*$', '');   % (comments taken out: the header names files and functions)
codeText = strjoin(codeLines, newline);
assert(numel(codeText) > 5000, 'The code text was not read.');
% (MATLAB's regexp has no \b: \< and \> mark the ends of a word)
forbiddenCalls = ['\<(load|matfile|fopen|fread|fgetl|fgets|fscanf|textscan|fileread|readlines|readtable|readcell|readmatrix|readstruct|' ...
    'importdata|imread|dir|ls|what|exist|isfile|isfolder|which|pwd|cd|' ...
    'save|fwrite|writetable|writelines|copyfile|movefile|delete|mkdir|' ...
    'getpref|setpref|ispref|datetime|now|clock|date|tic|toc|cputime|rand|randn|randi|' ...
    'figure|uifigure|axes|plot|waitbar|msgbox|questdlg|uialert|eval|evalin|evalc|assignin|feval|str2func)\>\s*\('];
% (quoted text taken out as well: the tables' words, such as "out of date
% (TR16 says ...)", are data and call nothing; nothing in the function
% runs text as code, which the list above also checks: eval, feval,
% str2func)
withoutQuotes = regexprep(codeText, '''[^''\n]*''', '''''');
assert(numel(withoutQuotes) > 3000, 'The code text without quotes was not made.');
foundCalls = regexp(withoutQuotes, forbiddenCalls, 'match');
assert(isempty(foundCalls), 'The function calls: %s', strjoin(unique(foundCalls), ', '));
foundWords = regexp(withoutQuotes, '\<(persistent|global)\>', 'match');
assert(isempty(foundWords), 'The function keeps state: %s', strjoin(unique(foundWords), ', '));
% (no other CarMesh3D function is called: the names it holds are text, inside quotes)
foundFunctions = regexp(withoutQuotes, '\<fcn_CarMesh3D_\w+', 'match');
assert(isempty(setdiff(foundFunctions, {'fcn_CarMesh3D_processSteps'})), 'The function names other functions in its code: %s', strjoin(unique(foundFunctions), ', '));
% (and the search does find a call when there is one)
assert(~isempty(regexp('x = load(fileName);', forbiddenCalls, 'once')) && ~isempty(regexp('t = datetime ( ''now'' );', forbiddenCalls, 'once')));
assert(isempty(regexp('row.FlagWrites = false; download = 1;', forbiddenCalls, 'once')));
% (five EDIT HERE blocks: the steps and gates, the review's keys, the transitions, the repairs, the words)
assert(numel(regexp(strjoin(sourceLines, newline), 'EDIT HERE \(\d of 5\)', 'match')) == 5);
% (the header states the rules of reading the other functions are written from)
headerText = strjoin(sourceLines, newline);
wantedInHeader = {'A HELD GATE NEVER SATISFIES GatesPassed OR', 'NO MODE NAMED IS REFUSED', 'IS NOT KNOWN', 'never locks the action named in its own ClearedBy', ...
    'A step that cannot start is never open', 'an answer whose', '''isWorkingCopy''', '''libraryUnchanged''', 'HELD IS NOT A STATE WORD', ...
    'A finding''s NextWord never replaces ''cannotStart''', 'AN ACTION ON A STEP WHOSE STATE IS ''cannotStart'' IS REFUSED', ...
    'AN ACTION ON AN ITEM WITH NO STATE IS REFUSED', 'FlagOpen IS THE LADDER ALONE', 'present only for a row with FoundBy ''health''', ...
    'only when the state holds it', 'has no state (an answer with no fingerprint', '''importInputsExist''', 'FlagNeedsStepGates true, the repair is', ...
    'the row must have no RefusedReason'};
for ithText = 1:numel(wantedInHeader)
    assert(contains(headerText, wantedInHeader{ithText}), 'The header does not say: %s', wantedInHeader{ithText});
end
assert(isempty(findobj('Number',figNum)));

%% TEST case: no state word outside the design file's section 6.3, anywhere in the tables; held in no list
figNum = 20009;
fprintf(1,'Figure %.0f: TEST case: the state words\n', figNum);
usedStepWords = [steps.States];
usedGateWords = [gates.States];
for ithRow = 1:numel(transitions)
    changes = transitions(ithRow).StateChanges;
    for ithChange = 1:numel(changes)
        words = [changes(ithChange).From, {changes(ithChange).To}];
        words = words(~cellfun(@isempty, words));
        if strcmp(changes(ithChange).Kind, 'gate')
            usedGateWords = [usedGateWords, words]; %#ok<AGROW>
        else
            usedStepWords = [usedStepWords, words]; %#ok<AGROW>
        end
    end
end
for ithRepair = 1:numel(repairs)
    if strcmp(repairs(ithRepair).NextKind, 'gate')
        usedGateWords{end+1} = repairs(ithRepair).NextWord; %#ok<SAGROW>
    elseif strcmp(repairs(ithRepair).NextKind, 'step')
        usedStepWords{end+1} = repairs(ithRepair).NextWord; %#ok<SAGROW>
    end
end
assert(isempty(setdiff(usedStepWords, stepWords)), 'Step words not in 6.3: %s', strjoin(setdiff(usedStepWords, stepWords), ', '));
assert(isempty(setdiff(usedGateWords, gateWords)), 'Gate words not in 6.3: %s', strjoin(setdiff(usedGateWords, gateWords), ', '));
assert(~any(strcmp([usedStepWords, usedGateWords], 'held')), 'held is in a list of states (ruling RL18: it is an overlay).');
% (and every word of 6.3 is in use somewhere)
assert(isempty(setdiff(stepWords, usedStepWords)) && isempty(setdiff(gateWords, usedGateWords)));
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
fastTables = fcn_CarMesh3D_processSteps(FigNum=[]);
assert(isequal(fastTables, tables));
assert(isempty(findobj('Number',figNum)));

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
fastTables = fcn_CarMesh3D_processSteps(FigNum=-1);
assert(isequal(fastTables, tables));
assert(isempty(findobj('Number',figNum)));

%% BUG cases
% (none)

%% Fail conditions
if 1==0
    %% FigNum is not a number
    fcn_CarMesh3D_processSteps(FigNum='one');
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

%% fcn_INTERNAL_rowOf
function row = fcn_INTERNAL_rowOf(transitions, id)
% The one row of the transitions table with this ID
row = transitions(strcmp({transitions.ID}, id));
assert(isscalar(row), 'The row %s is not in the table exactly once.', id);
end % Ends fcn_INTERNAL_rowOf

%% fcn_INTERNAL_repairOf
function repair = fcn_INTERNAL_repairOf(repairs, code)
% The one row of the repair table with this code
repair = repairs(strcmp({repairs.Code}, code));
assert(isscalar(repair), 'The repair %s is not in the table exactly once.', code);
end % Ends fcn_INTERNAL_repairOf

%% fcn_INTERNAL_isText
function flagIs = fcn_INTERNAL_isText(value)
% True for text as the tables hold it: a char row, or the empty char ''
flagIs = ischar(value) && (isempty(value) || isrow(value));
end % Ends fcn_INTERNAL_isText

%% fcn_INTERNAL_isNameList
function flagIs = fcn_INTERNAL_isNameList(value)
% True for a list of names as the tables hold it: a 1 by N cell array of
% char (1 by 0 when empty)
flagIs = iscellstr(value) && size(value, 1) == 1 && ismatrix(value);
end % Ends fcn_INTERNAL_isNameList

%% fcn_INTERNAL_isNumberList
function flagIs = fcn_INTERNAL_isNumberList(value)
% True for a list of numbers as the tables hold it: a 1 by N double
% (1 by 0 when empty)
flagIs = isa(value, 'double') && size(value, 1) == 1 && ismatrix(value);
end % Ends fcn_INTERNAL_isNumberList

%% fcn_INTERNAL_sameNames
function flagSame = fcn_INTERNAL_sameNames(got, wanted)
% True when two lists of names hold the same names, in the same order
% (an empty list of any shape equals an empty list)
flagSame = (isempty(got) && isempty(wanted)) || isequal(reshape(got, 1, []), reshape(wanted, 1, []));
end % Ends fcn_INTERNAL_sameNames

%% fcn_INTERNAL_goodState
function state = fcn_INTERNAL_goodState(tables)
% A made-up state for the reading below: a working copy, nominal, every
% gate passed (or implied, where it has no check) and none held, every
% step done, every flag of the table true, no finding
state = struct();
state.Class = 'nominal';
state.Findings = struct('Code', {}, 'Steps', {});
state.Notices = cell(1, 0);   % (the codes of the health check's notices the caller hands in)
for ithGate = 1:numel(tables.Gates)
    state.Gates(ithGate).State = 'implied';
    if strcmp(tables.Gates(ithGate).Check, 'automatic')
        state.Gates(ithGate).State = 'passed';
    end
    state.Gates(ithGate).FlagHeld = false;
end
state.StepNumbers = [tables.Steps.Number];
state.StepStates = repmat({'done'}, 1, numel(tables.Steps));
state.Flags = struct('inLibrary', false, 'isWorkingCopy', true, 'noWorkingCopy', false, 'workingCopyWithChanges', true, ...
    'meshExists', true, 'noMesh', false, 'importInputsExist', true, 'findingPresent', [], 'libraryUnchanged', true);
% (findingPresent is not a fact of the folder: the reading works it out for the finding handed to a repair)
end % Ends fcn_INTERNAL_goodState

%% fcn_INTERNAL_allowed
function flagAllowed = fcn_INTERNAL_allowed(tables, state, actionKey, mode, targetGate, repairCode)
% A small reading of the transitions table, by the header's rule RR5: is
% the action allowed in this state? mode: '' or a label save's mode.
% targetGate: the gate an answer is about (0 for none). repairCode: for
% the action 'repair', the code of the finding handed to it.
flagAllowed = false;
if nargin < 6
    repairCode = '';
end
gateStates = {state.Gates.State};
gateHeld = [state.Gates.FlagHeld];
flagGateGood = ismember(gateStates, {'passed', 'implied'}) & ~gateHeld;   % (a held gate satisfies nothing: RR1)
% The repair is judged for the one finding handed to it (RR5 c)
state.Flags.findingPresent = false;
flagRepairHolds = true;
if strcmp(actionKey, 'repair')
    repairRow = tables.Repairs(strcmp({tables.Repairs.Code}, repairCode));
    % (no row, no repair of its own, or a repair that cannot run yet: RL67)
    if isempty(repairRow) || isempty(repairRow.RepairKey) || ~isempty(repairRow.RefusedReason)
        return
    end
    % (present: the state holds it; or a notice handed in, for a row found by the health check only)
    state.Flags.findingPresent = any(strcmp({state.Findings.Code}, repairCode)) ...
        || (strcmp(repairRow.FoundBy, 'health') && any(strcmp(state.Notices, repairCode)));
    % (a repair that changes a step's own file needs that step's gates)
    if repairRow.FlagNeedsStepGates
        for ithStep = 1:numel(repairRow.Steps)
            flagRepairHolds = flagRepairHolds && all(flagGateGood(tables.Steps([tables.Steps.Number] == repairRow.Steps(ithStep)).OpenWhenGates));
        end
    end
end
rows = tables.Transitions(strcmp({tables.Transitions.Table}, 'transition'));
for ithRow = 1:numel(rows)
    row = rows(ithRow);
    % a. the row covers the action; b. the folder's class is one of the row's
    if ~any(strcmp(row.ActionKeys, actionKey)) || ~any(strcmp(row.Classes, state.Class))
        continue
    end
    % d. the alternatives for this key; a row with modes needs the mode
    alternatives = row.When(cellfun(@(key) isempty(key) || strcmp(key, actionKey), {row.When.ActionKey}));
    if any(~cellfun(@isempty, {row.When.Mode}))
        if isempty(mode)
            continue
        end
        alternatives = alternatives(strcmp({alternatives.Mode}, mode));
    end
    for ithWhen = 1:numel(alternatives)
        when = alternatives(ithWhen);
        % The steps the action is on
        if ~isempty(when.Step)
            actionSteps = when.Step;
        elseif strcmp(actionKey, 'answerGate')
            actionSteps = tables.Gates(targetGate).Step;
        else
            actionSteps = row.Steps;
        end
        % c. the class rule: a finding that needs a repair locks the
        % actions on its steps, but its own ClearedBy action and the repair
        flagLocked = false;
        for ithFinding = 1:numel(state.Findings)
            repair = tables.Repairs(strcmp({tables.Repairs.Code}, state.Findings(ithFinding).Code));
            if repair.FlagNeedsRepair && ~strcmp(actionKey, 'repair') && ~strcmp(actionKey, repair.ClearedBy) ...
                    && any(ismember(actionSteps, state.Findings(ithFinding).Steps))
                flagLocked = true;
            end
        end
        % An action on a step that cannot start, or that has no state, is refused
        itsStepStates = state.StepStates(ismember(state.StepNumbers, actionSteps));
        flagLocked = flagLocked || any(strcmp(itsStepStates, 'cannotStart')) || any(cellfun(@isempty, itsStepStates));
        % The conditions: a held gate satisfies neither gate list (RR1)
        flagHolds = ~flagLocked && flagRepairHolds ...
            && all(strcmp(gateStates(when.GatesPassed), 'passed') & ~gateHeld(when.GatesPassed)) ...
            && all(ismember(gateStates(when.GatesPassedOrImplied), {'passed', 'implied'}) & ~gateHeld(when.GatesPassedOrImplied)) ...
            && all(strcmp(state.StepStates(ismember(state.StepNumbers, when.StepsDone)), 'done'));
        if when.FlagTargetGateNotHeld || when.FlagTargetStepDone || when.FlagTargetGateAutomatic
            flagHolds = flagHolds && targetGate >= 1 && ~gateHeld(targetGate) && ~isempty(gateStates{targetGate}) ...
                && strcmp(state.StepStates{state.StepNumbers == tables.Gates(targetGate).Step}, 'done') ...
                && strcmp(tables.Gates(targetGate).Check, 'automatic');
        end
        % e. every flag is read from the state; a flag not known is refused
        for ithFlag = 1:numel(when.Flags)
            flagKnown = isfield(state.Flags, when.Flags{ithFlag}) && ~isempty(state.Flags.(when.Flags{ithFlag}));
            flagHolds = flagHolds && flagKnown && state.Flags.(when.Flags{ithFlag});
        end
        flagAllowed = flagAllowed || flagHolds;
    end
end
end % Ends fcn_INTERNAL_allowed
