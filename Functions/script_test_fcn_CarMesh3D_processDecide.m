% script_test_fcn_CarMesh3D_processDecide.m
% Tests fcn_CarMesh3D_processDecide
% The state of the process (steps, gates, "you are here") from made-up
% facts: rules R1 to R9 of the process design and the rulings RL18 to
% RL39, each where it fires and where it does not. No vehicle, no file
% and no window is needed, since the function reads nothing. The tables
% are fetched here, in the test, and handed to the function.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processDecide
%   % * First write (drafted with Claude)
%   % * After the rulings RL18 to RL39 (drafted with Claude): the kind and
%   %   % the flags in the state; facts that are not known give no state,
%   %   % with no option and no error; step 0; steps 4, 6 and 7; findings
%   %   % that do not lock the step whose action clears them
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processDecide
%   % * Ruling RL66 (drafted with Claude): the build's inputs are the
%   %   % tables' Steps.BuildInputs; Steps.Files no longer decides them;
%   %   % tables with no BuildInputs are refused
%   % * The made-up facts gain Stage1Cache, as gather's now have it
%   %   % (drafted with Claude; provisional, open question Q180)

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processDecide
%   % * (none)

%% Set up the workspace
close all;

%% DEMO case: the state of a working copy with every step done and every gate passed
figNum = 10001;
titleString = sprintf('DEMO case: the state of a working copy with every step done and every gate passed');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% For automatic testing only: made-up facts of a healthy working copy,
% in the form fcn_CarMesh3D_processGather returns them at depth 'full'
facts = fcn_INTERNAL_nominalFacts();

% tables: the steps, transitions and repairs of the process. Neither
% function below fetches them itself: the caller hands them over
tables = fcn_CarMesh3D_processSteps;

% The class of the folder and what was found, from the same facts
[folderClass, findings] = fcn_CarMesh3D_processClassify(facts, Tables=tables);

% facts: the facts about one folder
% folderClass, findings: what classify said of them
% Tables: the tables above
% FigNum: given, so the state is printed (nothing is plotted)
state = fcn_CarMesh3D_processDecide(facts, folderClass, findings, Tables=tables, FigNum=figNum);

% Check variable types and sizes
assert(isstruct(state) && isscalar(state));
assert(isequal(fieldnames(state)', {'Class', 'Findings', 'Steps', 'Gates', 'YouAreHere', 'Next', 'NumPassed', 'Import', 'NotKnown', 'Kind', 'Flags', 'TablesVersion'}));
assert(strcmp(state.TablesVersion, tables.Version));
assert(isequal(size(state.Steps), [1 7]) && isequal(fieldnames(state.Steps)', {'Name', 'State', 'Reason', 'Evidence', 'FlagOpen'}));
assert(isequal(size(state.Gates), [1 6]) && isequal(fieldnames(state.Gates)', {'Question', 'State', 'FlagHeld', 'HeldBy', 'Reason', 'Evidence'}));
assert(isscalar(state.Import) && isequal(fieldnames(state.Import)', {'Name', 'State', 'Reason', 'Evidence', 'FlagOpen'}));
assert(isequal(fieldnames(state.YouAreHere)', {'Kind', 'Number'}) && ischar(state.Next) && isscalar(state.NumPassed));
assert(iscell(state.NotKnown) && isequal(size(state.NotKnown), [1 0]));
assert(ischar(state.Kind) && isstruct(state.Flags) && isscalar(state.Flags));

% Check variable values: every step done but the commit (one file is not
% committed), every gate passed or implied, and the commit is next
assert(strcmp(state.Class, 'nominal') && isempty(state.Findings));
assert(isequal({state.Steps.Name}, {tables.Steps(2:8).Name}) && isequal({state.Gates.Question}, {tables.Gates.Question}));
assert(isequal({state.Steps.State}, {'done', 'done', 'done', 'done', 'done', 'done', 'notDone'}));
assert(isequal({state.Gates.State}, {'passed', 'passed', 'implied', 'implied', 'implied', 'implied'}));
assert(all([state.Steps.FlagOpen]) && ~any([state.Gates.FlagHeld]) && isequal([state.Gates.HeldBy], zeros(1, 6)));
assert(state.NumPassed == 6);
assert(strcmp(state.YouAreHere.Kind, 'step') && state.YouAreHere.Number == 7 && strcmp(state.Next, 'next: save to the library'));
assert(strcmp(state.Import.State, 'done') && strcmp(state.Import.Name, 'Import the model'));
% (the sentences are today's window's)
assert(strcmp(state.Steps(2).Reason, 'Face flips saved.') && strcmp(state.Steps(5).Reason, 'Lamp functions saved, for every lamp.'));
assert(strcmp(state.Steps(4).Reason, '40 lamp faces, every one with a kind.') && strcmp(state.Steps(7).Reason, '1 file(s) not committed.'));
assert(strcmp(state.Steps(3).Reason, 'Built.') && strcmp(state.Steps(6).Reason, 'Reviewed.'));
assert(strcmp(state.Gates(1).Reason, 'Lamps and glass are told apart; you answered Yes.'));
assert(strcmp(state.Gates(3).Reason, 'Implied: "Build the mesh" is done. This gate''s own check is still to be built.'));
for ithStep = 1:7
    assert(~isempty(state.Steps(ithStep).Reason) && ischar(state.Steps(ithStep).Evidence) && islogical(state.Steps(ithStep).FlagOpen));
end
% (the kind of folder and the flags the transitions table reads: RL19)
assert(strcmp(state.Kind, 'working'));
assert(isequal(sort(fieldnames(state.Flags))', sort(setdiff(tables.Words.Flags, {'findingPresent'}))));
assert(isequal(state.Flags, struct('inLibrary', false, 'noWorkingCopy', false, 'isWorkingCopy', true, 'meshExists', true, ...
    'libraryUnchanged', true, 'workingCopyWithChanges', true, 'noMesh', false, 'importInputsExist', true)));
assert(strcmp(state.Steps(1).Reason, 'The vehicle is chosen: 2026_Test_Made_Up.'));

% Nothing is plotted
assert(isempty(findobj('Number',figNum)));

%% TEST case: rules R1 and R2: a gate with a check is passed, failed, stale or not checked
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: R1, R2\n', figNum);
tables = fcn_CarMesh3D_processSteps;
nominal = fcn_INTERNAL_nominalFacts();
for ithGate = 1:2
    % R1 fires: the check passes, the answer is Yes, the fingerprints agree
    state = fcn_INTERNAL_decide(nominal, tables);
    assert(strcmp(state.Gates(ithGate).State, 'passed'));
    % R1 does not fire, R2 "failed": the check fails with an answer given
    facts = nominal; facts.Gate(ithGate).Pass = false;
    state = fcn_INTERNAL_decide(facts, tables);
    assert(strcmp(state.Gates(ithGate).State, 'failed') && contains(state.Gates(ithGate).Reason, 'Automatic check not passed'));
    % R2 "failed": the answer is No, though the check passes
    facts = nominal; facts.Gate(ithGate).Answer = 'No';
    state = fcn_INTERNAL_decide(facts, tables);
    assert(strcmp(state.Gates(ithGate).State, 'failed') && contains(state.Gates(ithGate).Reason, 'you answered No'));
    % R2 "stale": the answer's fingerprint is not the check's now
    facts = nominal; facts.Gate(ithGate).Fingerprint = 'changed';
    state = fcn_INTERNAL_decide(facts, tables);
    assert(strcmp(state.Gates(ithGate).State, 'stale') && contains(state.Gates(ithGate).Reason, 'your answer is out of date'));
    assert(contains(state.Gates(ithGate).Evidence, 'changed'));
    % (stale comes before failed: a stale No is stale, as today)
    facts.Gate(ithGate).Answer = 'No';
    state = fcn_INTERNAL_decide(facts, tables);
    assert(strcmp(state.Gates(ithGate).State, 'stale'));
    % R2 "notChecked": no answer, whether the check passes or fails
    facts = nominal; facts.Gate(ithGate).Answer = ''; facts.Gate(ithGate).AnswerFingerprint = '';
    state = fcn_INTERNAL_decide(facts, tables);
    assert(strcmp(state.Gates(ithGate).State, 'notChecked') && contains(state.Gates(ithGate).Reason, 'not answered yet'));
    facts.Gate(ithGate).Pass = false;
    state = fcn_INTERNAL_decide(facts, tables);
    assert(strcmp(state.Gates(ithGate).State, 'notChecked'));
end
% (what gate 1's answer rests on is the covers; gate 2's, the flips and the covers: R9)
facts = nominal; facts.Gate(1).Fingerprint = 'changed'; facts.Gate(2).Fingerprint = 'changed';
state = fcn_INTERNAL_decide(facts, tables);
assert(contains(state.Gates(1).Reason, 'the covers') && ~contains(state.Gates(1).Reason, 'face flips'));
assert(contains(state.Gates(2).Reason, 'the face flips or the covers'));
assert(isempty(findobj('Number',figNum)));

%% TEST case: rule R3 (with rulings RL2, RL3, RL27): a gate with no check is implied by its step
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: R3, and step 6 by the review''s answers\n', figNum);
% Fires: steps 3 to 6 done, the review approved, the approval rests on today's answers
state = fcn_INTERNAL_decide(nominal, tables);
assert(isequal({state.Gates(3:6).State}, {'implied', 'implied', 'implied', 'implied'}));
% Does not fire: step 5 is not done (no lamp functions saved)
facts = nominal; facts.Files.Exists.LampFunctions = false; facts.Files.Readable.LampFunctions = false;
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Steps(5).State, 'notDone') && strcmp(state.Gates(5).State, 'notChecked'));
assert(contains(state.Gates(5).Reason, 'still to be built') && isequal({state.Gates(3:4).State}, {'implied', 'implied'}));
% Does not fire: step 3 is out of date (an input changed since the build)
facts = nominal; facts.Fingerprints.Script = 'S2';
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Steps(3).State, 'outOfDate') && strcmp(state.Gates(3).State, 'notChecked'));
assert(strcmp(state.Steps(3).Reason, 'Changed since the last build: the script. Build again.'));
% Step 6 (ruling RL27): done when one question of the review or more is
% answered. The answers file being there is not enough: the two gates'
% own answers are in it
facts = nominal; facts.Review.NumReviewAnswered = 0;
state = fcn_INTERNAL_decide(facts, tables);
assert(facts.Files.Exists.Answers && strcmp(state.Steps(6).State, 'notDone') && strcmp(state.Steps(6).Reason, 'Not reviewed yet.'));
assert(strcmp(state.Gates(6).State, 'notChecked') && isequal(state.YouAreHere, struct('Kind', 'step', 'Number', 6)));
facts = nominal; facts.Review.NumReviewAnswered = 1;
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Steps(6).State, 'done') && strcmp(state.Gates(6).State, 'implied'));
% (answered, and the answers no longer match: out of date)
facts = nominal; facts.Review.FlagAnswersMatch = false;
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Steps(6).State, 'outOfDate') && strcmp(state.Steps(6).Reason, 'The mesh changed after the review.') && strcmp(state.Gates(6).State, 'notChecked'));
% Gate 6 also needs the review approved
facts = nominal; facts.Review.FlagApproved = false;
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Steps(6).State, 'done') && strcmp(state.Gates(6).State, 'notChecked'));
assert(strcmp(state.Gates(6).Reason, 'Reviewed, not approved: approve it in the V&V Summary.') && state.NumPassed == 5);
% Ruling RL3: and the approval must still rest on today's answers
facts = nominal; facts.Review.FlagRestedOnMatches = false;
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Gates(6).State, 'notChecked') && contains(state.Gates(6).Reason, 'answers changed since the approval'));
facts = nominal; facts.Review.FlagRestedOnKnown = false; facts.Review.FlagRestedOnMatches = false;
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Gates(6).State, 'notChecked') && contains(state.Gates(6).Reason, 'does not record'));
% Ruling RL2: gate 4 has no answer, so a change of names leaves it implied
facts = nominal; facts.LabelFingerprints.Names = 'N2';
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Gates(4).State, 'implied'));
assert(isempty(findobj('Number',figNum)));

%% TEST case: rule R4 (RR4): gate 2 is worked out only when gate 1 is passed and step 2 is done
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: R4\n', figNum);
% Fires: gate 1 failed. Gate 2's own check passes and its answer is Yes,
% and still it is not worked out
facts = nominal; facts.Gate(1).Answer = 'No';
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Gates(1).State, 'failed') && strcmp(state.Gates(2).State, 'notChecked'));
assert(contains(state.Gates(2).Reason, 'Checked once "Are lamps and glass labeled?" is answered Yes.'));
% Fires: step 2 is not done (no flips saved)
facts = fcn_INTERNAL_noFlips(nominal);
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Steps(2).State, 'notDone') && strcmp(state.Steps(2).Reason, 'No face flips saved yet (none may be needed).'));
assert(strcmp(state.Gates(1).State, 'passed') && strcmp(state.Gates(2).State, 'notChecked'));
assert(strcmp(state.Gates(2).Reason, 'Checked once "Turn faces outward" is saved (Save and return).'));
% Does not fire: gate 1 passed and step 2 done
state = fcn_INTERNAL_decide(nominal, tables);
assert(strcmp(state.Gates(2).State, 'passed'));
% (RR4: an answer whose fingerprint differs from a check that ran is stale even while the gate is not worked out)
facts = nominal; facts.Gate(1).Answer = 'No'; facts.Gate(2).Fingerprint = 'changed';
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Gates(2).State, 'stale'));
% (ruling RL52: a gate that has an answer while its check did not run has
% NO state, worked out or not: whether the answer is stale cannot be told)
facts = nominal; facts.Gate(1).Answer = 'No'; facts.Gate(2).Ran = false; facts.Gate(2).Pass = false; facts.Gate(2).Fingerprint = ''; facts.Gate(2).Problem = 'made up';
state = fcn_INTERNAL_decide(facts, tables);
assert(isempty(state.Gates(2).State) && isequal(state.NotKnown, {'Gate(2).Ran'}) && contains(state.Gates(2).Reason, 'made up'));
% (an UNANSWERED gate that is waiting stays notChecked, whatever its check did)
facts.Gate(2).Answer = ''; facts.Gate(2).AnswerFingerprint = '';
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Gates(2).State, 'notChecked') && isempty(state.NotKnown));
% (ruling RL41: an answer with no fingerprint is stale on its own, whatever the check did)
facts.Gate(2).Answer = 'Yes';
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Gates(2).State, 'stale'));
% (ruling RL40: gate 1's own state not known, so whether gate 2 is worked out is not known either)
facts = fcn_INTERNAL_notRun(nominal, 1);
state = fcn_INTERNAL_decide(facts, tables);
assert(isempty(state.Gates(1).State) && isempty(state.Gates(2).State));
assert(isempty(findobj('Number',figNum)));

%% TEST case: rule R5 (D015, RR3): a step is open only when every gate before it is passed or implied
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: R5, the ladder''s lock\n', figNum);
% Does not fire: everything passed, so every step is open; going back is always possible
state = fcn_INTERNAL_decide(nominal, tables);
assert(isequal([state.Steps.FlagOpen], true(1, 7)));
% Gate 1 stale: every later step locks, "Turn faces outward" too (no exception for a step done before)
facts = nominal; facts.Gate(1).Fingerprint = 'changed';
state = fcn_INTERNAL_decide(facts, tables);
assert(isequal([state.Steps.FlagOpen], [true false false false false false false]));
assert(isequal({state.Steps(2:6).State}, {'done', 'done', 'done', 'done', 'done'}));   % (done before, and locked all the same)
assert(startsWith(state.Steps(2).Reason, 'Opens once "Are lamps and glass labeled?" is answered Yes.'));
% Gate 2 failed: steps 1 and 2 stay open, 3 to 7 lock
facts = nominal; facts.Gate(2).Answer = 'No';
state = fcn_INTERNAL_decide(facts, tables);
assert(isequal([state.Steps.FlagOpen], [true true false false false false false]));
assert(startsWith(state.Steps(3).Reason, 'Opens once "Do all faces point out?" is answered Yes.'));
% Gate 3 not implied (the build is out of date): steps 1 to 3 open, 4 to 7 lock
facts = nominal; facts.Fingerprints.Labels = 'L2';
state = fcn_INTERNAL_decide(facts, tables);
assert(isequal([state.Steps.FlagOpen], [true true true false false false false]));
% Gate 5 not implied: steps 6 and 7 lock. Gate 6 not implied: only the commit locks (Q150 A: all six gates)
facts = nominal; facts.Files.Exists.LampFunctions = false; facts.Files.Readable.LampFunctions = false;
state = fcn_INTERNAL_decide(facts, tables);
assert(isequal([state.Steps.FlagOpen], [true true true true true false false]));
facts = nominal; facts.Review.FlagApproved = false;
state = fcn_INTERNAL_decide(facts, tables);
assert(isequal([state.Steps.FlagOpen], [true true true true true true false]));
% RR3: a step that cannot start is never open, whatever the gates say
facts = nominal; facts.ScriptReplaysFlips = false;   % (finding ON10: "Turn faces outward: cannot start")
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Gates(1).State, 'passed') && strcmp(state.Steps(2).State, 'cannotStart') && ~state.Steps(2).FlagOpen);
assert(isempty(findobj('Number',figNum)));

%% TEST case: rule R6 and ruling RL29: "you are here", and step 0 with no built mesh
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: R6, you are here; step 0\n', figNum);
% A gate: stale, so "check" it
facts = nominal; facts.Gate(1).Fingerprint = 'changed';
state = fcn_INTERNAL_decide(facts, tables);
assert(isequal(state.YouAreHere, struct('Kind', 'gate', 'Number', 1)) && strcmp(state.Next, 'next: check "Are lamps and glass labeled?"'));
% A gate: failed, so its fix is next
facts = nominal; facts.Gate(2).Answer = 'No';
state = fcn_INTERNAL_decide(facts, tables);
assert(isequal(state.YouAreHere, struct('Kind', 'gate', 'Number', 2)) && strcmp(state.Next, 'next: turn faces outward'));
% A step: open and out of date
facts = nominal; facts.Fingerprints.Labels = 'L2';
state = fcn_INTERNAL_decide(facts, tables);
assert(isequal(state.YouAreHere, struct('Kind', 'step', 'Number', 3)) && strcmp(state.Next, 'next: build the mesh'));
% A step: open and not done, before its gate
state = fcn_INTERNAL_decide(fcn_INTERNAL_noFlips(nominal), tables);
assert(isequal(state.YouAreHere, struct('Kind', 'step', 'Number', 2)));
% A gate whose step is done and which is not implied: the sign-off
facts = nominal; facts.Review.FlagApproved = false;
state = fcn_INTERNAL_decide(facts, tables);
% (a gate with no check of its own is not "checked": the text says what holds it)
assert(isequal(state.YouAreHere, struct('Kind', 'gate', 'Number', 6)));
assert(strcmp(state.Next, 'next: "Do you sign it off?": Reviewed, not approved: approve it in the V&V Summary.'));
% Nowhere: every step done, nothing to commit
facts = nominal; facts.Commit.ChangedFiles = cell(1, 0);
state = fcn_INTERNAL_decide(facts, tables);
assert(isequal(state.YouAreHere, struct('Kind', '', 'Number', 0)) && strcmp(state.Next, 'every step is done') && strcmp(state.Steps(7).Reason, 'Nothing to commit.'));
assert(strcmp(state.Steps(7).State, 'done'));
% RL29: with no built mesh, "you are here" is step 0, the import, which is
% open and not done; steps 1 to 7 cannot start and are not open; no fact is "not known"
facts = fcn_INTERNAL_newVehicleFacts();
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Class, 'nominal'));
assert(isequal(state.YouAreHere, struct('Kind', 'step', 'Number', 0)) && strcmp(state.Next, 'next: import the model'));
assert(strcmp(state.Import.State, 'notDone') && state.Import.FlagOpen && state.NumPassed == 0);
assert(isequal({state.Steps.State}, repmat({'cannotStart'}, 1, 7)) && ~any([state.Steps.FlagOpen]));
assert(isequal({state.Gates.State}, repmat({'notChecked'}, 1, 6)) && isempty(state.NotKnown));
assert(isequal(state.Flags.noMesh, true) && isequal(state.Flags.meshExists, false));
% RL53: with no script (or no parameters) the import itself cannot start, and is not open
facts = fcn_INTERNAL_newVehicleFacts(); facts.Files.Exists.Script = false; facts.Files.Readable.Script = false;
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Import.State, 'cannotStart') && ~state.Import.FlagOpen && contains(state.Import.Reason, 'script'));
assert(~contains(state.Next, 'every step is done') && isequal(state.Flags.importInputsExist, false));
% (does not fire: with a mesh the import is done, and the ladder starts)
state = fcn_INTERNAL_decide(nominal, tables);
assert(strcmp(state.Import.State, 'done') && strcmp(state.Steps(1).State, 'done') && state.YouAreHere.Number ~= 0);
assert(isempty(findobj('Number',figNum)));

%% TEST case: rule R7 (RL18): every gate below one that is not passed is held, and the count stops there
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: R7, held gates\n', figNum);
% Does not fire
state = fcn_INTERNAL_decide(nominal, tables);
assert(~any([state.Gates.FlagHeld]) && state.NumPassed == 6);
% Gate 2 failed: gates 3 to 6 are held by it, keep their own state (held is no state word), and the count is 1
facts = nominal; facts.Gate(2).Answer = 'No';
state = fcn_INTERNAL_decide(facts, tables);
assert(isequal([state.Gates.FlagHeld], [false false true true true true]) && isequal([state.Gates.HeldBy], [0 0 2 2 2 2]));
assert(isequal({state.Gates.State}, {'passed', 'failed', 'implied', 'implied', 'implied', 'implied'}));
assert(state.NumPassed == 1 && startsWith(state.Gates(3).Reason, 'Not checked: held until "Do all faces point out?" is answered Yes.'));
% Gate 1 stale: everything below is held by gate 1, and the count is 0
facts = nominal; facts.Gate(1).Fingerprint = 'changed';
state = fcn_INTERNAL_decide(facts, tables);
assert(isequal([state.Gates.FlagHeld], [false true true true true true]) && isequal([state.Gates.HeldBy], [0 1 1 1 1 1]) && state.NumPassed == 0);
assert(~any(strcmp({state.Gates.State}, 'held')));
% Gate 4 not implied (step 4 by today's rule: a light face without a kind), while gates 5 and 6 are: the count stops at 3
facts = nominal; facts.Lamps.NumWithoutKind = 2;
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Steps(4).State, 'notDone') && strcmp(state.Steps(4).Reason, '40 lamp faces with a kind; 2 light faces without one.'));
assert(isequal({state.Gates(4:6).State}, {'notChecked', 'implied', 'implied'}) && isequal([state.Gates.HeldBy], [0 0 0 0 4 4]) && state.NumPassed == 3);
assert(isempty(findobj('Number',figNum)));

%% TEST case: rule R8: out of date by fingerprints, never by a file time
figNum = 20007;
fprintf(1,'Figure %.0f: TEST case: R8\n', figNum);
% Step 2 fires: the covers are not the ones the flips were saved against
facts = nominal; facts.FaceFlips.CoversFingerprint = 'C0';
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Steps(2).State, 'outOfDate') && contains(state.Steps(2).Reason, 'The labels changed after the face flips were saved'));
assert(contains(state.Steps(2).Evidence, 'C0') && contains(state.Steps(2).Evidence, 'C1'));
% Does not fire: the same covers
state = fcn_INTERNAL_decide(nominal, tables);
assert(strcmp(state.Steps(2).State, 'done'));
% Does not fire: no record of what the flips were saved against (every
% folder today), or a record of other flips (ruling CG30): taken as saved
% against the labels as they are (ruling CG18)
facts = nominal; facts.FaceFlips.CoversFingerprint = ''; facts.FaceFlips.FlagRecordIsCurrent = false;
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Steps(2).State, 'done'));
facts = nominal; facts.FaceFlips.CoversFingerprint = 'C0'; facts.FaceFlips.FlagRecordIsCurrent = false;
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Steps(2).State, 'done'));
% The build: each input by its fingerprint; a mesh with no build record is done (D020: no file-time rule)
for oneInput = {'Labels', 'the labels'; 'Flips', 'the face flips'; 'Script', 'the script'; 'Parameters', 'the parameters'; 'RawMesh', 'the raw mesh'}'
    facts = nominal; facts.Fingerprints.(oneInput{1}) = 'other';
    state = fcn_INTERNAL_decide(facts, tables);
    assert(strcmp(state.Steps(3).State, 'outOfDate') && strcmp(state.Steps(3).Reason, sprintf('Changed since the last build: %s. Build again.', oneInput{2})));
end
facts = nominal; facts.Fingerprints.Mesh = 'other';   % (the mesh is the build's output, not an input)
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Steps(3).State, 'done') && strcmp(state.Steps(3).Reason, 'Built.'));
facts = nominal; facts.BuildRecord = []; facts.BuildRecordExists = false; facts.Fingerprints.Labels = 'other';
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Steps(3).State, 'done') && contains(state.Steps(3).Reason, 'no record'));
% (a fact that looks like a file time changes nothing: no rule reads one)
facts = nominal; facts.FileTimes = struct('Labels', 739000.5, 'Flips', 738000.5); facts.Files.Newest = 'Labels';
assert(isequal(fcn_INTERNAL_decide(facts, tables), fcn_INTERNAL_decide(nominal, tables)));
assert(isempty(findobj('Number',figNum)));

%% TEST case: rule R9: a change of covers makes gates 1 and 2 stale; a change of names only does not
figNum = 20008;
fprintf(1,'Figure %.0f: TEST case: R9, covers and names\n', figNum);
% The covers changed (row TR02): as gather then gives the facts, the label
% file, both label fingerprints and both checks' fingerprints are new
facts = nominal; facts.Fingerprints.Labels = 'L2'; facts.LabelFingerprints = struct('Covers', 'C2', 'Names', 'N2');
facts.Gate(1).Fingerprint = 'G1b'; facts.Gate(2).Fingerprint = 'G2b';
state = fcn_INTERNAL_decide(facts, tables);
assert(isequal({state.Gates(1:2).State}, {'stale', 'stale'}));
assert(isequal({state.Steps(1:3).State}, {'done', 'outOfDate', 'outOfDate'}));
assert(isequal([state.Steps.FlagOpen], [true false false false false false false]) && state.NumPassed == 0);
% The names changed and the covers did not (row TR16): gates 1 and 2 keep
% their answers, step 2 stays done, the build is out of date
facts = nominal; facts.Fingerprints.Labels = 'L2'; facts.LabelFingerprints.Names = 'N2';
state = fcn_INTERNAL_decide(facts, tables);
assert(isequal({state.Gates(1:2).State}, {'passed', 'passed'}));
assert(isequal({state.Steps(1:4).State}, {'done', 'done', 'outOfDate', 'done'}) && strcmp(state.Gates(4).State, 'implied'));
% The flips changed (row TR07): step 2 done, gate 2 stale, the build out of date, gate 1 kept
facts = nominal; facts.Fingerprints.Flips = 'F2'; facts.Gate(2).Fingerprint = 'G2b'; facts.RestedOn.Flips.Fingerprints.Flips = 'F2';
state = fcn_INTERNAL_decide(facts, tables);
assert(isequal({state.Gates(1:2).State}, {'passed', 'stale'}) && isequal({state.Steps(2:3).State}, {'done', 'outOfDate'}));
assert(isempty(findobj('Number',figNum)));

%% TEST case: ruling RL22: the lamp units disagreeing is the nominal state "step 5 out of date"
figNum = 20009;
fprintf(1,'Figure %.0f: TEST case: the lamp units\n', figNum);
facts = nominal; facts.Lamps.UnitsInFile = {'headlampLeft', 'fogLamp'};
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Class, 'nominal') && isempty(state.Findings));
assert(strcmp(state.Steps(5).State, 'outOfDate') && state.Steps(5).FlagOpen && strcmp(state.Gates(5).State, 'notChecked'));
assert(strcmp(state.Steps(5).Reason, ['The lamps changed: new lamp(s) with no functions: headlampRight; lamp(s) no longer in the labels: fogLamp. ' ...
    'Wire the lamps again and save.']));
assert(isequal(state.YouAreHere, struct('Kind', 'step', 'Number', 5)) && state.NumPassed == 4);
% (does not fire: the same units, in another order)
facts = nominal; facts.Lamps.UnitsInFile = fliplr(facts.Lamps.UnitsInFile);
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Steps(5).State, 'done'));
assert(isempty(findobj('Number',figNum)));

%% TEST case: an off-nominal folder: the state of the nearest nominal folder, "needs attention", and what a finding locks (RL21)
figNum = 20010;
fprintf(1,'Figure %.0f: TEST case: off-nominal folders\n', figNum);
nominalState = fcn_INTERNAL_decide(nominal, tables);
% ON06, flips that match no face: next to "Turn faces outward: out of
% date". The ladder has step 2 open (FlagOpen is the ladder alone: RL50)
facts = nominal; facts.FaceFlips.NumMissing = 3;
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Class, 'offNominal') && isequal({state.Findings.Code}, {'ON06'}));
assert(strcmp(state.Steps(2).State, 'outOfDate') && startsWith(state.Steps(2).Reason, 'Needs attention (ON06): ') && state.Steps(2).FlagOpen);
assert(strcmp(state.Gates(2).State, 'notChecked') && state.Steps(1).FlagOpen && contains(state.Next, 'needs attention first: ON06'));
% (ruling RL56: with the script's facts not known, step 2 might be unable
% to start, so it has NO state, and the finding's word does not stand in
% for it. ON06 is still reported)
facts = nominal; facts.FaceFlips.NumMissing = 3; facts.FlagScriptFactsKnown = false;
state = fcn_INTERNAL_decide(facts, tables);
assert(isequal({state.Findings.Code}, {'ON06'}) && isempty(state.Steps(2).State) && isequal(state.NotKnown, {'ScriptReplaysFlips'}));
assert(contains(state.Steps(2).Reason, 'Needs attention (ON06)') && contains(state.Steps(2).Reason, 'Not known') && isempty(state.Gates(2).State));
% (the same for the import with no mesh: no word stands in for "may not be able to start")
facts = fcn_INTERNAL_newVehicleFacts(); facts.Flags.importInputsExistKnown = false;
[folderClass, findings] = fcn_CarMesh3D_processClassify(facts, Tables=tables);
state = fcn_CarMesh3D_processDecide(facts, folderClass, findings, Tables=tables);
assert(isempty(state.Import.State));
% ON05, an edit with an empty filter: steps 1 and 4 need attention, and stay open: saving label edits clears it
facts = nominal; facts.LabelEdits.NumEmptyFilter = 1;
state = fcn_INTERNAL_decide(facts, tables);
assert(isequal({state.Findings.Code}, {'ON05'}) && isequal([state.Steps.FlagOpen], true(1, 7)));
assert(contains(state.Steps(1).Reason, 'Needs attention (ON05)') && contains(state.Steps(4).Reason, 'Needs attention (ON05)') && ~contains(state.Steps(2).Reason, 'ON05'));
% ON10, a script that does not replay flips: next to "Turn faces outward: cannot start"; no ordinary action clears it
facts = nominal; facts.ScriptReplaysFlips = false;
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Steps(2).State, 'cannotStart') && ~state.Steps(2).FlagOpen && contains(state.Steps(2).Reason, 'ON10'));
% ON08, the library changed under the copy (ruling RL49): it changes no
% step's word: step 7 follows its fingerprints. The steps it touches say
% so in their Reason; FlagOpen is the ladder alone (RL50), so nothing
% closes: that the commit is refused is allowed's answer
facts = nominal; facts.Commit.FlagLibraryChanged = true; facts.Library.ChangedSinceStart.Flips = true;
state = fcn_INTERNAL_decide(facts, tables);
assert(isequal([state.Steps.FlagOpen], true(1, 7)) && contains(state.Steps(7).Reason, 'Needs attention (ON08)') && contains(state.Steps(2).Reason, 'ON08'));
assert(strcmp(state.Steps(7).State, 'notDone') && isequal(state.Flags.libraryUnchanged, false));
assert(isequal({state.Steps.State}, {nominalState.Steps.State}) && contains(state.Next, 'needs attention first: ON08'));
% ON11 (RL24), a working copy with no start record: the same states; "library unchanged" is not known
facts = nominal; facts.RestedOn.Start = []; facts.RestedOn.StartExists = false;
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Class, 'offNominal') && isequal({state.Findings.Code}, {'ON11'}));
assert(isequal([state.Steps.FlagOpen], true(1, 7)) && isempty(state.Flags.libraryUnchanged) && contains(state.Steps(7).Reason, 'Needs attention (ON11)'));
assert(isequal(state.Gates, nominalState.Gates) && isequal(state.Steps(1:6), nominalState.Steps(1:6)));
% ON04, an answer with no fingerprint: that gate stale; "none needed", so nothing locks
facts = nominal; facts.Gate(1).AnswerFingerprint = '';
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Gates(1).State, 'stale') && state.Steps(1).FlagOpen && contains(state.Steps(1).Reason, 'Needs attention (ON04)'));
assert(contains(state.Gates(1).Reason, 'no fingerprint') && ~contains(state.Next, 'needs attention first'));
% ON01, no stage-1 cache. It touches no step: with the covers still known
% (made up), every step and gate is as in the nominal folder
facts = nominal; facts.Files.Exists.Stage1 = false; facts.Files.Readable.Stage1 = false;
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Class, 'offNominal') && isequal(state.Steps, nominalState.Steps) && isequal(state.Gates, nominalState.Gates));
% (as gather gives it, ruling RL23: with no cache the covers are not
% known and neither check ran: gates 1 and 2 have no state, and nothing errors)
facts.LabelFingerprintsKnown = false; facts.LabelFingerprints = struct('Covers', '', 'Names', '');
for ithGate = 1:2
    facts.Gate(ithGate).Ran = false; facts.Gate(ithGate).Pass = false; facts.Gate(ithGate).Fingerprint = '';
    facts.Gate(ithGate).Problem = 'the mesh it is about could not be made: no stage-1 cache';
end
state = fcn_INTERNAL_decide(facts, tables);
assert(isequal({state.Findings.Code}, {'ON01'}) && isempty(state.Gates(1).State) && isempty(state.Gates(2).State));
assert(isequal(state.NotKnown, {'LabelFingerprints.Covers'}) && contains(state.Gates(1).Reason, 'Not known') && state.NumPassed == 0);
assert(isempty(state.Steps(2).State) && isequal([state.Steps.FlagOpen], [true false false false false false false]));
assert(isequal(state.YouAreHere, struct('Kind', 'gate', 'Number', 1)));
assert(isempty(findobj('Number',figNum)));

%% TEST case: a folder classed error, and a set-aside copy, have no state; the kind and the flags are carried all the same
figNum = 20011;
fprintf(1,'Figure %.0f: TEST case: no state for an error folder or a set-aside copy\n', figNum);
facts = nominal; facts.Files.Readable.Mesh = false;
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Class, 'error') && isequal({state.Findings.Code}, {'ERR03'}));
assert(all(cellfun(@isempty, {state.Steps.State})) && all(cellfun(@isempty, {state.Gates.State})) && isempty(state.Import.State));
assert(~any([state.Steps.FlagOpen]) && ~state.Import.FlagOpen && ~any([state.Gates.FlagHeld]) && state.NumPassed == 0);
assert(isequal(state.YouAreHere, struct('Kind', '', 'Number', 0)) && contains(state.Next, 'discard'));
assert(all(cellfun(@(reason) contains(reason, 'classed error (ERR03)'), [{state.Steps.Reason}, {state.Gates.Reason}, {state.Import.Reason}])));
assert(isequal({state.Steps.Name}, {tables.Steps(2:8).Name}));
assert(strcmp(state.Kind, 'working') && isequal(state.Flags.isWorkingCopy, true) && isequal(state.Flags.workingCopyWithChanges, true));
% A set-aside copy (ruling CG17), at any depth
facts = nominal; facts.Kind = 'setAside'; facts.SetAsideTime = '2026-12-27_1601'; facts.Depth = 'quick';
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Class, 'nominal') && all(cellfun(@isempty, {state.Steps.State})) && all(cellfun(@isempty, {state.Gates.State})));
assert(~any([state.Steps.FlagOpen]) && contains(state.Steps(1).Reason, 'set aside 2026-12-27_1601'));
assert(strcmp(state.Kind, 'setAside') && isequal(state.Flags.isWorkingCopy, false) && isempty(state.Flags.meshExists));
assert(isempty(findobj('Number',figNum)));

%% TEST case: rulings RL16 and RL28: quick facts are refused; a fact that is not known gives no state, with no option and no error
figNum = 20012;
fprintf(1,'Figure %.0f: TEST case: facts that are not known\n', figNum);
[nominalClass, nominalFindings] = fcn_CarMesh3D_processClassify(nominal, Tables=tables);
% Facts gathered at depth 'quick', or that do not say their depth: refused
facts = nominal; facts.Depth = 'quick';
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processDecide(facts, nominalClass, nominalFindings, Tables=tables)), 'CarMesh3D:factsNotFull'));
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processDecide(facts, nominalClass, nominalFindings, Tables=tables, FigNum=-1)), 'CarMesh3D:factsNotFull'));
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processDecide(rmfield(nominal, 'Depth'), nominalClass, nominalFindings, Tables=tables)), 'CarMesh3D:factsNotFull'));
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processClassify(facts, Tables=tables)), 'CarMesh3D:factsNotFull'));
% (the option of the first write is gone: no such input)
assert(~isempty(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processDecide(nominal, nominalClass, nominalFindings, Tables=tables, AllowNotKnown=true))));
% One fact not known at a time. Each line: the change; the fact named in
% state.NotKnown; the steps and the gates that then have no state.
% Everything above them keeps the state it has with the fact known.
unknownCases = { ...
    @(f) fcn_INTERNAL_set(f, {'Lamps', 'FlagCountsKnown'}, false),          'Lamps.FlagEveryLampHasKind', 4, 4
    @(f) fcn_INTERNAL_set(f, {'Lamps', 'FlagUnitsKnown'}, false),           'Lamps.UnitsFromLabels',    5, 5
    @(f) fcn_INTERNAL_set(f, {'Review', 'FlagAnswersMatchKnown'}, false),   'Review.FlagAnswersMatch',  6, 6
    @(f) fcn_INTERNAL_set(f, {'Review', 'NumReviewAnswered'}, NaN),         'Review.NumReviewAnswered', 6, 6
    @(f) fcn_INTERNAL_set(f, {'Commit', 'FlagChangedFilesKnown'}, false),   'Flags.workingCopyWithChanges', 7, zeros(1, 0)
    @(f) setfield(f, 'LabelFingerprintsKnown', false),                      'LabelFingerprints.Covers', 2, [1 2]
    @(f) fcn_INTERNAL_set(f, {'FaceFlips', 'FlagRecordIsCurrentKnown'}, false), 'FaceFlips.FlagRecordIsCurrent', 2, 2
    @(f) setfield(f, 'FlagBuildRecordKnown', false),                        'BuildRecord',              3, 3
    @(f) setfield(f, 'FlagFingerprintsKnown', false),                       'Fingerprints',             3, 3
    @(f) setfield(f, 'FlagScriptFactsKnown', false),                        'ScriptReplaysFlips',       2, 2
    @(f) fcn_INTERNAL_notRun(f, 2),                                         'Gate(2).Ran',              zeros(1, 0), 2
    @(f) fcn_INTERNAL_notRun(f, 1),                                         'Gate(1).Ran',              zeros(1, 0), [1 2]
    @(f) fcn_INTERNAL_set(f, {'Answers', 'FlagKnown'}, false),              'Answers',                  zeros(1, 0), [1 2 6]};
for ithCase = 1:size(unknownCases, 1)
    facts = fcn_INTERNAL_syncFacts(unknownCases{ithCase, 1}(nominal));
    [folderClass, findings] = fcn_CarMesh3D_processClassify(facts, Tables=tables);
    % (no error, no guess: no state for the items whose rule reads the fact, and the fact is listed)
    state = fcn_CarMesh3D_processDecide(facts, folderClass, findings, Tables=tables);
    noStateSteps = unknownCases{ithCase, 3};
    noStateGates = unknownCases{ithCase, 4};
    assert(~isempty(state.NotKnown) && isequal(size(state.NotKnown, 1), 1) && all(contains(state.NotKnown, unknownCases{ithCase, 2})), ...
        'Case %d: NotKnown is: %s', ithCase, strjoin(state.NotKnown, '; '));
    assert(isequal(find(cellfun(@isempty, {state.Steps.State})), noStateSteps), 'Case %d: the steps with no state', ithCase);
    for ithStep = noStateSteps
        assert(contains(state.Steps(ithStep).Reason, 'Not known') && contains(state.Steps(ithStep).Reason, unknownCases{ithCase, 2}), ...
            'Case %d: the step''s reason', ithCase);
        % (FlagOpen is the ladder alone, RL50: a step with no state is open when the gates before it are passed)
        assert(state.Steps(ithStep).FlagOpen == all(ismember({state.Gates(1:ithStep - 1).State}, {'passed', 'implied'})), 'Case %d: open', ithCase);
    end
    % (RL45: with a step that has no state, "next" never says that every step is done)
    assert(~contains(state.Next, 'every step is done') && startsWith(state.Next, 'next: '), 'Case %d: next is "%s"', ithCase, state.Next);
    flagNoStateGate = cellfun(@isempty, {state.Gates.State});
    assert(all(flagNoStateGate(noStateGates)), 'Case %d: the gates with no state', ithCase);
    for ithGate = find(flagNoStateGate)
        assert(contains(state.Gates(ithGate).Reason, 'Not known'), 'Case %d: gate %d''s reason', ithCase, ithGate);
    end
    % (nothing below an item with no state counts as passed, or is open on it: fail closed)
    if ~isempty(noStateGates)
        firstGate = noStateGates(1);
        assert(state.NumPassed == firstGate - 1 && all([state.Gates(firstGate + 1:end).FlagHeld]), 'Case %d: held', ithCase);
        assert(~any([state.Steps(firstGate + 1:end).FlagOpen]), 'Case %d: open', ithCase);
    end
    % (the items above keep their state)
    firstItem = min([noStateSteps, noStateGates]);
    assert(isequal(state.Steps(1:firstItem - 1), nominalState.Steps(1:firstItem - 1)) && isequal(state.Gates(1:firstItem - 1), nominalState.Gates(1:firstItem - 1)), 'Case %d: above', ithCase);
    % (and every word is still one of the design file's, or empty)
    assert(all(ismember({state.Steps.State}, {'', 'cannotStart', 'notDone', 'done', 'outOfDate'})) && all(ismember({state.Gates.State}, {'', 'notChecked', 'passed', 'failed', 'stale', 'implied'})));
end
% A rule that does not read the fact gives its state as usual:
% the import's inputs, while the mesh exists (the import is done without reading them)
facts = nominal; facts.Flags.importInputsExistKnown = false;
state = fcn_CarMesh3D_processDecide(facts, nominalClass, nominalFindings, Tables=tables);
assert(isempty(state.NotKnown) && strcmp(state.Import.State, 'done') && isempty(state.Flags.importInputsExist));
% (and with no mesh they are read: no state for the import, and nothing is next but that)
facts = fcn_INTERNAL_newVehicleFacts(); facts.Flags.importInputsExistKnown = false;
[folderClass, findings] = fcn_CarMesh3D_processClassify(facts, Tables=tables);
state = fcn_CarMesh3D_processDecide(facts, folderClass, findings, Tables=tables);
assert(isequal(state.NotKnown, {'Flags.importInputsExist'}) && isempty(state.Import.State) && ~contains(state.Next, 'every step is done'));
% the lamp units, while there is no lamp-functions file to compare with
facts = nominal; facts.Lamps.FlagUnitsKnown = false; facts.Files.Exists.LampFunctions = false; facts.Files.Readable.LampFunctions = false;
state = fcn_INTERNAL_decide(facts, tables);
assert(isempty(state.NotKnown) && strcmp(state.Steps(5).State, 'notDone'));
% the covers, for step 2, while the flips have no record of what they were saved against (the gates still read them)
facts = nominal; facts.LabelFingerprintsKnown = false; facts.FaceFlips.CoversFingerprint = ''; facts.FaceFlips.FlagRecordIsCurrent = false;
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Steps(2).State, 'done') && isequal(state.NotKnown, {'LabelFingerprints.Covers'}) && isempty(state.Gates(1).State));
% the match of the review's answers, while no question is answered, or while another cause already settles it
facts = nominal; facts.Review.FlagAnswersMatchKnown = false; facts.Review.NumReviewAnswered = 0;
state = fcn_INTERNAL_decide(facts, tables);
assert(isempty(state.NotKnown) && strcmp(state.Steps(6).State, 'notDone'));
changedTables = tables; changedTables.Steps(7).OutOfDateBy = {'BuildInputs', 'ReviewAnswers'};
facts = nominal; facts.Review.FlagAnswersMatchKnown = false; facts.Fingerprints.Script = 'S2';
state = fcn_INTERNAL_decide(facts, changedTables);
assert(isempty(state.NotKnown) && strcmp(state.Steps(6).State, 'outOfDate'));
% everything, with no built mesh: nothing is read, so nothing is "not known"
state = fcn_INTERNAL_decide(fcn_INTERNAL_newVehicleFacts(), tables);
assert(isempty(state.NotKnown));
% Two facts not known at once: both are listed
facts = nominal; facts.Lamps.FlagCountsKnown = false; facts.Commit.FlagChangedFilesKnown = false;
state = fcn_INTERNAL_decide(facts, tables);
assert(isequal(state.NotKnown, {'Lamps.FlagEveryLampHasKind', 'Flags.workingCopyWithChanges'}));
assert(isempty(state.Steps(4).State) && isempty(state.Steps(7).State) && isempty(state.Flags.workingCopyWithChanges));
assert(isempty(findobj('Number',figNum)));

%% TEST case: the kind of folder and the flags (ruling RL19), true, false or not known
figNum = 20013;
fprintf(1,'Figure %.0f: TEST case: state.Kind and state.Flags\n', figNum);
% The library's own folder
state = fcn_INTERNAL_decide(fcn_INTERNAL_libraryFacts(), tables);
assert(strcmp(state.Kind, 'library') && strcmp(state.Class, 'nominal'));
assert(isequal(state.Flags.inLibrary, true) && isequal(state.Flags.isWorkingCopy, false) && isequal(state.Flags.noWorkingCopy, true));
assert(isequal(state.Flags.workingCopyWithChanges, false) && isempty(state.Flags.libraryUnchanged));
assert(strcmp(state.Steps(7).State, 'done') && isempty(state.NotKnown));   % (nothing to commit: it is the library's copy)
% Each flag not known in the facts is empty in the state; known, it is the fact
flagWords = fieldnames(nominalState.Flags)';
for oneWord = flagWords
    facts = nominal;
    facts.Flags.([oneWord{1} 'Known']) = false;
    state = fcn_CarMesh3D_processDecide(facts, nominalClass, nominalFindings, Tables=tables);
    assert(isempty(state.Flags.(oneWord{1})), 'The flag %s is not empty.', oneWord{1});
    assert(isequal(rmfield(state.Flags, oneWord{1}), rmfield(nominalState.Flags, oneWord{1})));
    facts = nominal;
    facts.Flags.(oneWord{1}) = ~nominal.Flags.(oneWord{1});
    state = fcn_CarMesh3D_processDecide(facts, nominalClass, nominalFindings, Tables=tables);
    assert(isequal(state.Flags.(oneWord{1}), ~nominal.Flags.(oneWord{1})));
end
% (a flag whose value is not one logical true or false is not known)
facts = nominal; facts.Flags.isWorkingCopy = 1;
state = fcn_CarMesh3D_processDecide(facts, nominalClass, nominalFindings, Tables=tables);
assert(isempty(state.Flags.isWorkingCopy));
facts = nominal; facts.Flags.isWorkingCopy = 'yes';
state = fcn_CarMesh3D_processDecide(facts, nominalClass, nominalFindings, Tables=tables);
assert(isempty(state.Flags.isWorkingCopy));
% (facts with no Flags at all: classify classes them error; decide, given
% them as nominal all the same, stops: no default reads "known". RL45)
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processDecide(rmfield(nominal, 'Flags'), nominalClass, nominalFindings, Tables=tables)), 'CarMesh3D:badInput'));
facts = nominal; facts.Lamps = rmfield(facts.Lamps, 'FlagCountsKnown');
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processDecide(facts, nominalClass, nominalFindings, Tables=tables)), 'CarMesh3D:badInput'));
% (the flag words are the tables' own list, Words.Flags: a new word there
% is a new field, not known until the facts hold it; a word used in a row
% and not in the list stops the function: RL54)
changedTables = tables; changedTables.Transitions(8).When.Flags = [tables.Transitions(8).When.Flags, {'sunnyDay'}];
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processDecide(nominal, nominalClass, nominalFindings, Tables=changedTables)), 'CarMesh3D:badTable'));
changedTables.Words.Flags = [tables.Words.Flags, {'sunnyDay'}];
state = fcn_CarMesh3D_processDecide(nominal, nominalClass, nominalFindings, Tables=changedTables);
assert(isfield(state.Flags, 'sunnyDay') && isempty(state.Flags.sunnyDay) && ~isfield(state.Flags, 'findingPresent'));
facts = nominal; facts.Flags.sunnyDay = true; facts.Flags.sunnyDayKnown = true;
state = fcn_CarMesh3D_processDecide(facts, nominalClass, nominalFindings, Tables=changedTables);
assert(isequal(state.Flags.sunnyDay, true));
assert(isempty(findobj('Number',figNum)));

%% TEST case: pure: the same inputs twice give the same state; the tables and a known class are needed
figNum = 20014;
fprintf(1,'Figure %.0f: TEST case: the same state twice; the tables are needed\n', figNum);
facts = nominal; facts.Gate(2).Answer = 'No'; facts.LabelEdits.NumEmptyFilter = 1;
[folderClass, findings] = fcn_CarMesh3D_processClassify(facts, Tables=tables);
stateOne = fcn_CarMesh3D_processDecide(facts, folderClass, findings, Tables=tables);
stateTwo = fcn_CarMesh3D_processDecide(facts, folderClass, findings, Tables=tables);
stateThree = fcn_CarMesh3D_processDecide(facts, folderClass, findings, Tables=fcn_CarMesh3D_processSteps);
assert(isequal(stateOne, stateTwo) && isequal(stateOne, stateThree));
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processDecide(facts, folderClass, findings)), 'CarMesh3D:noTables'));
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processDecide(facts, folderClass, findings, FigNum=-1)), 'CarMesh3D:noTables'));
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processDecide(facts, 'unknown', findings, Tables=tables)), 'CarMesh3D:badInput'));
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processDecide(facts, 'unknown', findings, Tables=tables, FigNum=-1)), 'CarMesh3D:badInput'));
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processDecide(facts, folderClass, findings, Tables=rmfield(tables, 'Transitions'))), 'CarMesh3D:badInput'));
% (the findings must be the class's own: a nominal folder has none; an
% off-nominal one has some, each a row of the repair table)
assert(strcmp(folderClass, 'offNominal'));
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processDecide(facts, 'nominal', findings, Tables=tables)), 'CarMesh3D:badInput'));
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processDecide(facts, 'offNominal', [], Tables=tables)), 'CarMesh3D:badInput'));
strangeFindings = findings; strangeFindings(1).Code = 'ON77';
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processDecide(facts, 'offNominal', strangeFindings, Tables=tables)), 'CarMesh3D:badInput'));
% (facts that were not steady while they were gathered are refused, as quick facts are: RL46)
facts = nominal; facts.FlagSteady = false;
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processDecide(facts, 'nominal', [], Tables=tables)), 'CarMesh3D:factsNotSteady'));
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processDecide(facts, 'nominal', [], Tables=tables, FigNum=-1)), 'CarMesh3D:factsNotSteady'));
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processClassify(facts, Tables=tables)), 'CarMesh3D:factsNotSteady'));
facts.Kind = 'setAside';   % (a set-aside copy has no state: nothing of it is read)
assert(isempty(fcn_INTERNAL_errorOf(@() fcn_INTERNAL_decide(facts, tables))));
assert(isempty(findobj('Number',figNum)));

%% TEST case: table-driven: a changed value of the tables changes the state, with no change of code
figNum = 20015;
fprintf(1,'Figure %.0f: TEST case: a changed table\n', figNum);
% Gate 2 taken out of step 3's OpenWhenGates: with gate 2 failed, "Build the mesh" opens
facts = nominal; facts.Gate(2).Answer = 'No';
state = fcn_INTERNAL_decide(facts, tables);
assert(~state.Steps(3).FlagOpen);
changedTables = tables; changedTables.Steps(4).OpenWhenGates = 1;
state = fcn_INTERNAL_decide(facts, changedTables);
assert(state.Steps(3).FlagOpen && ~state.Steps(4).FlagOpen);
% 'BuildInputs' taken out of step 3's OutOfDateBy: a changed label file no longer puts the build out of date
facts = nominal; facts.Fingerprints.Labels = 'L2';
changedTables = tables; changedTables.Steps(4).OutOfDateBy = cell(1, 0);
state = fcn_INTERNAL_decide(facts, changedTables);
assert(strcmp(state.Steps(3).State, 'done') && strcmp(state.Gates(3).State, 'implied'));
% 'Covers' given to step 3 as well: a change of covers puts it out of date by that alone
facts = nominal; facts.FaceFlips.CoversFingerprint = 'C0';
changedTables = tables; changedTables.Steps(4).OutOfDateBy = {'Covers'};
state = fcn_INTERNAL_decide(facts, changedTables);
assert(strcmp(state.Steps(3).State, 'outOfDate'));
% 'approvalRestsOnCurrent' taken out of gate 6's needs: implied though the answers changed since the approval
facts = nominal; facts.Review.FlagRestedOnMatches = false;
changedTables = tables; changedTables.Gates(6).ImpliedNeeds = {'stepDone', 'reviewApproved'};
state = fcn_INTERNAL_decide(facts, changedTables);
assert(strcmp(state.Gates(6).State, 'implied'));
% Gate 2 no longer waits for gate 1 (R4's values): worked out though gate 1 failed, and held by it
facts = nominal; facts.Gate(1).Answer = 'No';
changedTables = tables; changedTables.Gates(2).WorkedOutGates = zeros(1, 0);
state = fcn_INTERNAL_decide(facts, changedTables);
assert(strcmp(state.Gates(2).State, 'passed') && state.Gates(2).FlagHeld && state.Gates(2).HeldBy == 1);
% What a gate's answer rests on is the table's: with gate 1 resting on nothing of the labels, it has a state though the covers are not known
facts = nominal; facts.LabelFingerprintsKnown = false; facts.FaceFlips.CoversFingerprint = ''; facts.FaceFlips.FlagRecordIsCurrent = false;
changedTables = tables; changedTables.Gates(1).RestsOn = cell(1, 0);
state = fcn_INTERNAL_decide(facts, changedTables);
assert(strcmp(state.Gates(1).State, 'passed') && isempty(state.Gates(2).State));
% The names, the questions and the fix are the table's
changedTables = tables; changedTables.Steps(4).Name = 'Make the mesh'; changedTables.Gates(2).Question = 'Are the faces right?'; changedTables.Gates(2).FixIfNo = 'Mend the faces';
facts = nominal; facts.Gate(2).Answer = 'No';
state = fcn_INTERNAL_decide(facts, changedTables);
assert(strcmp(state.Steps(3).Name, 'Make the mesh') && strcmp(state.Gates(2).Question, 'Are the faces right?') && strcmp(state.Next, 'next: mend the faces'));
assert(startsWith(state.Steps(3).Reason, 'Opens once "Are the faces right?" is answered Yes.'));
% The state a repair row names is the table's
facts = nominal; facts.FaceFlips.NumMissing = 3;
indexON06 = strcmp({tables.Repairs.Code}, 'ON06');
changedTables = tables; changedTables.Repairs(indexON06).NextWord = 'notDone';
state = fcn_INTERNAL_decide(facts, changedTables);
assert(strcmp(state.Steps(2).State, 'notDone'));
% (a row with no word asks nothing of the step: RL49. And no row's word
% replaces cannotStart: with the script not replaying flips as well, step 2 stays cannotStart)
changedTables = tables; changedTables.Repairs(indexON06).NextWord = ''; changedTables.Repairs(indexON06).NextKind = ''; changedTables.Repairs(indexON06).NextNumber = zeros(1, 0);
state = fcn_INTERNAL_decide(facts, changedTables);
assert(strcmp(state.Steps(2).State, 'done') && contains(state.Steps(2).Reason, 'Needs attention (ON06)'));
facts.ScriptReplaysFlips = false;
state = fcn_INTERNAL_decide(facts, tables);
assert(isequal({state.Findings.Code}, {'ON06', 'ON10'}) && strcmp(state.Steps(2).State, 'cannotStart'));
% (a finding never closes a step: FlagOpen is the ladder alone, RL50, whatever the repair table says)
facts = nominal; facts.FaceFlips.NumMissing = 3;
changedTables = tables; changedTables.Repairs(indexON06).ClearedBy = '';
state = fcn_INTERNAL_decide(facts, changedTables);
assert(state.Steps(2).FlagOpen && state.Steps(1).FlagOpen);
% The build's inputs are the tables' (Steps.BuildInputs of step 3, ruling
% RL66): with the labels taken out of that list, a changed label file
% does not put the build out of date
facts = nominal; facts.Fingerprints.Labels = 'L2';
state = fcn_INTERNAL_decide(facts, tables);
assert(strcmp(state.Steps(3).State, 'outOfDate'));
assert(isequal(tables.Steps(4).BuildInputs, {'Labels', 'Flips', 'Script', 'Parameters', 'RawMesh'}));
changedTables = tables; changedTables.Steps(4).BuildInputs = {'Flips', 'Script', 'Parameters', 'RawMesh'};
state = fcn_INTERNAL_decide(facts, changedTables);
assert(strcmp(state.Steps(3).State, 'done'));
% (Steps.Files keeps its own meaning, which file is which step's, and no
% longer decides the build's inputs: with the labels in no step's Files,
% the build is still out of date)
changedTables = tables; changedTables.Steps(2).Files = cell(1, 0); changedTables.Steps(5).Files = cell(1, 0);
state = fcn_INTERNAL_decide(facts, changedTables);
assert(strcmp(state.Steps(3).State, 'outOfDate'));
% (tables with no BuildInputs are of an older form: refused)
olderTables = tables; olderTables.Steps = rmfield(olderTables.Steps, 'BuildInputs');
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_INTERNAL_decide(nominal, olderTables)), 'CarMesh3D:badInput'));
% A held gate in a step's OpenWhenGates does not open it (RR1): step 4
% opening on gate 3 alone stays closed while gate 3, implied, is held by gate 2
facts = nominal; facts.Gate(2).Answer = 'No';
changedTables = tables; changedTables.Steps(5).OpenWhenGates = 3;
state = fcn_INTERNAL_decide(facts, changedTables);
assert(strcmp(state.Gates(3).State, 'implied') && state.Gates(3).FlagHeld && ~state.Steps(4).FlagOpen);
% (a repair row's word must be a state word of its item, or '')
changedTables = tables; changedTables.Repairs(indexON06).NextWord = 'finished';
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_INTERNAL_decide(nominal, changedTables)), 'CarMesh3D:badTable'));
% A word the function has no rule for stops it: the table and the code change together
changedTables = tables; changedTables.Steps(4).OutOfDateBy = {'PhaseOfTheMoon'};
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_INTERNAL_decide(nominal, changedTables)), 'CarMesh3D:badTable'));
changedTables = tables; changedTables.Steps(4).Key = 'somethingNew';
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_INTERNAL_decide(nominal, changedTables)), 'CarMesh3D:badTable'));
changedTables = tables; changedTables.Gates(5).ImpliedNeeds = {'stepDone', 'fullMoon'};
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_INTERNAL_decide(nominal, changedTables)), 'CarMesh3D:badTable'));
changedTables = tables; changedTables.Gates(5).Check = 'byHand';
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_INTERNAL_decide(nominal, changedTables)), 'CarMesh3D:badTable'));
assert(isempty(findobj('Number',figNum)));

%% TEST case: every state word is one of the design file's section 6.3, over every combination of ten changes
figNum = 20016;
fprintf(1,'Figure %.0f: TEST case: the state words\n', figNum);
stepWords = {'cannotStart', 'notDone', 'done', 'outOfDate'};
gateWords = {'notChecked', 'passed', 'failed', 'stale', 'implied'};
changes = { ...
    @(f) fcn_INTERNAL_setGate(f, 1, 'Answer', 'No'), ...
    @(f) fcn_INTERNAL_setGate(f, 2, 'Fingerprint', 'changed'), ...
    @(f) fcn_INTERNAL_set(f, {'Fingerprints', 'Labels'}, 'L2'), ...
    @(f) fcn_INTERNAL_set(f, {'FaceFlips', 'CoversFingerprint'}, 'C0'), ...
    @(f) fcn_INTERNAL_set(f, {'Lamps', 'NumWithoutKind'}, 1), ...
    @(f) fcn_INTERNAL_set(f, {'Lamps', 'UnitsInFile'}, {'headlampLeft'}), ...
    @(f) fcn_INTERNAL_set(f, {'Review', 'FlagApproved'}, false), ...
    @(f) fcn_INTERNAL_set(f, {'FaceFlips', 'NumMissing'}, 2), ...
    @(f) fcn_INTERNAL_set(f, {'Commit', 'ChangedFiles'}, cell(1, 0)), ...
    @(f) fcn_INTERNAL_set(f, {'Review', 'NumReviewAnswered'}, 0)};
seenStepWords = cell(1, 0);
seenGateWords = cell(1, 0);
numNextChecked = 0;
numSaidDone = 0;
for ithCombination = 0:2^numel(changes) - 1
    facts = nominal;
    for ithChange = find(bitget(ithCombination, 1:numel(changes)) == 1)
        facts = changes{ithChange}(facts);
    end
    facts = fcn_INTERNAL_syncFacts(facts);
    [folderClass, findings] = fcn_CarMesh3D_processClassify(facts, Tables=tables, FigNum=-1);
    state = fcn_CarMesh3D_processDecide(facts, folderClass, findings, Tables=tables, FigNum=-1);
    assert(~strcmp(folderClass, 'error'), 'Combination %d is an error.', ithCombination);
    assert(all(ismember({state.Steps.State}, stepWords)) && any(strcmp(state.Import.State, stepWords)), 'Combination %d: a step word', ithCombination);
    assert(all(ismember({state.Gates.State}, gateWords)), 'Combination %d: a gate word', ithCombination);
    seenStepWords = union(seenStepWords, {state.Steps.State});
    seenGateWords = union(seenGateWords, {state.Gates.State});
    % (R7 and R5 hold in every one of them)
    flagGood = ismember({state.Gates.State}, {'passed', 'implied'});
    firstNotGood = find(~flagGood, 1);
    if isempty(firstNotGood), firstNotGood = 7; end
    assert(state.NumPassed == firstNotGood - 1 && isequal([state.Gates.FlagHeld], (1:6) > firstNotGood), 'Combination %d: R7', ithCombination);
    assert(~any([state.Steps(firstNotGood + 1:end).FlagOpen]), 'Combination %d: R5, a step open below a gate not passed', ithCombination);
    assert(~any([state.Steps(strcmp({state.Steps.State}, 'cannotStart')).FlagOpen]), 'Combination %d: RR3', ithCombination);
    assert(all(~cellfun(@isempty, {state.Steps.Reason})) && all(~cellfun(@isempty, {state.Gates.Reason})), 'Combination %d: an empty reason', ithCombination);
    assert(isempty(state.NotKnown), 'Combination %d: something is not known', ithCombination);
    % (RL45: "every step is done" ONLY when all seven steps are done; and
    % then it is said unless a gate is still to be settled)
    flagAllDone = all(strcmp({state.Steps.State}, 'done'));
    assert(~startsWith(state.Next, 'every step is done') || flagAllDone, 'Combination %d: next is "%s"', ithCombination, state.Next);
    assert(startsWith(state.Next, 'every step is done') == (flagAllDone && state.NumPassed == 6), 'Combination %d: next is "%s"', ithCombination, state.Next);
    numNextChecked = numNextChecked + 1;
    numSaidDone = numSaidDone + startsWith(state.Next, 'every step is done');
end
assert(numNextChecked == 1024 && numSaidDone >= 1 && numSaidDone < 100);
% (and over the states of the other tests of this script that have a step
% with no state, a step that cannot start, or an error: never "done" there)
otherFacts = {fcn_INTERNAL_newVehicleFacts(), fcn_INTERNAL_libraryFacts(), fcn_INTERNAL_notRun(nominal, 1), fcn_INTERNAL_set(nominal, {'Files', 'Readable', 'Mesh'}, false), ...
    fcn_INTERNAL_set(nominal, {'Commit', 'FlagChangedFilesKnown'}, false), fcn_INTERNAL_set(fcn_INTERNAL_set(nominal, {'Commit', 'ChangedFiles'}, cell(1, 0)), {'RestedOn', 'Start'}, [])};
for ithFacts = 1:numel(otherFacts)
    state = fcn_INTERNAL_decide(otherFacts{ithFacts}, tables);
    assert(~startsWith(state.Next, 'every step is done') || all(strcmp({state.Steps.State}, 'done')), 'State %d: next is "%s"', ithFacts, state.Next);
    assert(~isempty(state.Next));
end
assert(isempty(setdiff(gateWords, seenGateWords)) && isempty(setdiff({'notDone', 'done', 'outOfDate'}, seenStepWords)));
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
facts = nominal; facts.Gate(2).Answer = 'No';
[folderClass, findings] = fcn_CarMesh3D_processClassify(facts, Tables=tables);
wantedState = fcn_CarMesh3D_processDecide(facts, folderClass, findings, Tables=tables);
fastState = fcn_CarMesh3D_processDecide(facts, folderClass, findings, Tables=tables, FigNum=[]);
assert(isequal(fastState, wantedState));
assert(isempty(findobj('Number',figNum)));

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
fastState = fcn_CarMesh3D_processDecide(facts, folderClass, findings, Tables=tables, FigNum=-1);
assert(isequal(fastState, wantedState));
assert(isempty(findobj('Number',figNum)));

%% BUG cases
% (none)

%% Fail conditions
if 1==0
    %% No tables: the function does not fetch them itself
    fcn_CarMesh3D_processDecide(fcn_INTERNAL_nominalFacts(), 'nominal', []);

    %% Facts gathered at depth 'quick'
    quickFacts = fcn_INTERNAL_nominalFacts();
    quickFacts.Depth = 'quick';
    fcn_CarMesh3D_processDecide(quickFacts, 'nominal', [], Tables=fcn_CarMesh3D_processSteps);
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

%% fcn_INTERNAL_decide
function state = fcn_INTERNAL_decide(facts, tables)
% The state for made-up facts: the derived facts brought in step (as
% gather derives them), then classify, then decide, with the same tables
facts = fcn_INTERNAL_syncFacts(facts);
[folderClass, findings] = fcn_CarMesh3D_processClassify(facts, Tables=tables);
state = fcn_CarMesh3D_processDecide(facts, folderClass, findings, Tables=tables);
end % Ends fcn_INTERNAL_decide

%% fcn_INTERNAL_errorOf
function identifier = fcn_INTERNAL_errorOf(call)
% The identifier of the error a call stops with; '' when it does not stop
identifier = '';
try
    call();
catch callError
    identifier = callError.identifier;
    if isempty(identifier)
        identifier = 'an error with no identifier';
    end
end
end % Ends fcn_INTERNAL_errorOf

%% fcn_INTERNAL_set
function facts = fcn_INTERNAL_set(facts, path, value)
% Sets one nested field of the facts (for a list of changes)
facts = setfield(facts, path{:}, value);
end % Ends fcn_INTERNAL_set

%% fcn_INTERNAL_setGate
function facts = fcn_INTERNAL_setGate(facts, gateIndex, name, value)
% Sets one field of one entry of facts.Gate
facts.Gate(gateIndex).(name) = value;
end % Ends fcn_INTERNAL_setGate

%% fcn_INTERNAL_notRun
function facts = fcn_INTERNAL_notRun(facts, gateIndex)
% One gate's check as not run on the mesh it is about (ruling RL36): there
% is no result, and Problem says why
facts.Gate(gateIndex).Ran = false;
facts.Gate(gateIndex).Pass = false;
facts.Gate(gateIndex).Fingerprint = '';
facts.Gate(gateIndex).CheckText = '';
facts.Gate(gateIndex).Problem = 'the mesh it is about fell back to the built mesh';
end % Ends fcn_INTERNAL_notRun

%% fcn_INTERNAL_noFlips
function facts = fcn_INTERNAL_noFlips(facts)
% The same facts with no face flips saved (and none in the last build)
facts.Files.Exists.FaceFlips = false;
facts.Files.Readable.FaceFlips = false;
facts.Fingerprints.Flips = '';
facts.BuildRecord.Flips = '';
facts.FaceFlips = struct('Exists', false, 'Readable', false, 'FlagNumSavedKnown', true, 'NumSaved', 0, 'NumMissing', 0, ...
    'CoversFingerprint', '', 'FlagRecordIsCurrent', false, 'FlagRecordIsCurrentKnown', true);
end % Ends fcn_INTERNAL_noFlips

%% fcn_INTERNAL_newVehicleFacts
function facts = fcn_INTERNAL_newVehicleFacts()
% Made-up facts of a new vehicle's working copy: a script and parameters,
% and nothing made yet (no mesh, no edits, no answers)
facts = fcn_INTERNAL_nominalFacts();
fileNames = fieldnames(facts.Files.Exists);
for ithFile = 1:numel(fileNames)
    flagThere = any(strcmp(fileNames{ithFile}, {'Script', 'Parameters'}));
    facts.Files.Exists.(fileNames{ithFile}) = flagThere;
    facts.Files.Readable.(fileNames{ithFile}) = flagThere;
end
formNames = fieldnames(facts.Files.MeshForms);
for ithForm = 1:numel(formNames)
    facts.Files.MeshForms.(formNames{ithForm}) = struct('FlagAsked', true, 'FlagMesh', false, 'Base', '', 'FlagFallback', false, 'Reason', 'no file', 'BuildRecord', '');
end
facts.Fingerprints = struct('Labels', '', 'Flips', '', 'Script', 'S1', 'Parameters', 'P1', 'RawMesh', '', 'Mesh', '');
facts.BuildRecord = [];
facts.BuildRecordExists = false;
facts.RawMeshExpectedKnown = false;
facts.LabelEdits = struct('Exists', false, 'Readable', false, 'FlagKnown', true, 'NumEdits', 0, 'NumEmptyFilter', 0);
facts.LabelFingerprintsKnown = false;
facts.LabelFingerprints = struct('Covers', '', 'Names', '');
facts.FaceFlips = struct('Exists', false, 'Readable', false, 'FlagNumSavedKnown', true, 'NumSaved', 0, 'NumMissing', 0, ...
    'CoversFingerprint', '', 'FlagRecordIsCurrent', false, 'FlagRecordIsCurrentKnown', true);
facts.RestedOn.Flips = [];   % (the start record stays: the copy was made with one)
facts.RestedOn.FlipsExists = false;
facts.RestedOn.FlipsReadable = false;
facts.Answers = struct('Exists', false, 'Readable', false, 'FlagKnown', true);
for ithGate = 1:2
    facts.Gate(ithGate).Ran = false;
    facts.Gate(ithGate).Pass = false;
    facts.Gate(ithGate).CheckText = '';
    facts.Gate(ithGate).Fingerprint = '';
    facts.Gate(ithGate).Answer = '';
    facts.Gate(ithGate).AnswerFingerprint = '';
    facts.Gate(ithGate).Who = '';
    facts.Gate(ithGate).When = '';
    facts.Gate(ithGate).Problem = 'there is no mesh';
end
facts.Lamps = struct('FlagCountsKnown', false, 'NumLampFaces', NaN, 'NumWithoutKind', NaN, 'FlagEveryLampHasKind', false, 'CountsMeshForm', '', ...
    'FlagUnitsKnown', false, 'UnitsFromLabels', {cell(1, 0)}, 'UnitsInFile', {cell(1, 0)});
facts.Review = struct('FlagApproved', false, 'NumReviewAnswered', 0, 'FlagAnswersMatch', false, 'FlagAnswersMatchKnown', true, ...
    'NotKnownChecks', {cell(1, 0)}, 'MeshForm', '', 'FlagSkipped', false, 'FlagRestedOnMatches', false, 'FlagRestedOnKnown', false);
facts.AnswerKeys = cell(1, 0);
facts.Commit.ChangedFiles = cell(1, 0);
facts = fcn_INTERNAL_syncFacts(facts);
end % Ends fcn_INTERNAL_newVehicleFacts

%% fcn_INTERNAL_libraryFacts
function facts = fcn_INTERNAL_libraryFacts()
% Made-up facts of the same vehicle's LIBRARY folder, gathered with the
% place of its working copy given (none is there): no start record, no
% comparison with a library
facts = fcn_INTERNAL_nominalFacts();
facts.Kind = 'library';
facts.Folder = 'C:\made\up\Data\2026_Test_Made_Up';
facts.RestedOn.Start = [];
facts.RestedOn.StartExists = false;
facts.RestedOn.StartReadable = false;
noChange = struct('Labels', false, 'Flips', false, 'Script', false, 'Parameters', false, 'RawMesh', false, 'Mesh', false);
facts.Library = struct('FlagGiven', false, 'FlagSameAsFolder', false, 'Folder', '', ...
    'Fingerprints', struct('Labels', '', 'Flips', '', 'Script', '', 'Parameters', '', 'RawMesh', '', 'Mesh', ''), ...
    'DiffersFromFolder', noChange, 'FlagKnown', false, 'ComparedWithStart', noChange, 'ChangedSinceStart', noChange, 'NotInStart', {cell(1, 0)}, ...
    'FingerprintsUnreadable', {cell(1, 0)}, 'FolderFingerprintAtStart', '', 'FolderFingerprint', '', 'FlagFolderFingerprintKnown', false);
facts.Commit = struct('ChangedFiles', {cell(1, 0)}, 'FlagChangedFilesKnown', false, 'OnlyInLibrary', {cell(1, 0)}, ...
    'Unreadable', {cell(1, 0)}, 'FlagLibraryChanged', false, 'FlagLibraryChangedKnown', false);
facts.WorkingCopy = struct('FlagGiven', true, 'Folder', 'C:\made\up\Working\2026_Test_Made_Up', 'FlagKnown', true, 'FlagExists', false, 'FlagParentExists', true);
facts = fcn_INTERNAL_syncFacts(facts);
end % Ends fcn_INTERNAL_libraryFacts

%% fcn_INTERNAL_syncFacts
function facts = fcn_INTERNAL_syncFacts(facts)
% Works out again the facts that gather derives from other facts, as the
% header of fcn_CarMesh3D_processGather says each is derived, so that a
% test can change one plain fact and keep the made-up facts in step:
% Lamps.FlagEveryLampHasKind, and facts.Flags with its twins ...Known.
% (A test of a flag that is "not known" sets the flag after this.)
lamps = facts.Lamps;
facts.Lamps.FlagEveryLampHasKind = isequal(lamps.FlagCountsKnown, true) && lamps.NumLampFaces > 0 && lamps.NumWithoutKind == 0;
flagWorking = strcmp(facts.Kind, 'working');
flagLibrary = strcmp(facts.Kind, 'library');
flagSetAside = strcmp(facts.Kind, 'setAside');
flags = struct();
flags.inLibrary = flagLibrary;
flags.inLibraryKnown = true;
flags.isWorkingCopy = flagWorking;
flags.isWorkingCopyKnown = true;
flags.noWorkingCopy = flagLibrary && facts.WorkingCopy.FlagKnown && ~facts.WorkingCopy.FlagExists;
flags.noWorkingCopyKnown = ~flagSetAside && (facts.WorkingCopy.FlagKnown || flagWorking);
flags.workingCopyWithChanges = flagWorking && facts.Commit.FlagChangedFilesKnown && ~isempty(facts.Commit.ChangedFiles);
flags.workingCopyWithChangesKnown = ~flagSetAside && (facts.Commit.FlagChangedFilesKnown || ~flagWorking);
flags.meshExists = facts.Files.Exists.Mesh && facts.Files.Readable.Mesh;
flags.meshExistsKnown = ~flagSetAside;
flags.noMesh = ~facts.Files.Exists.Mesh;
flags.noMeshKnown = ~flagSetAside;
flagCompared = ~flagSetAside && ~isempty(facts.RestedOn.Start) && facts.Library.FlagGiven && facts.Commit.FlagLibraryChangedKnown;
flags.libraryUnchanged = flagCompared && ~facts.Commit.FlagLibraryChanged;
flags.libraryUnchangedKnown = flagCompared;
flags.importInputsExist = facts.Files.Exists.Script && facts.Files.Exists.Parameters;
flags.importInputsExistKnown = ~flagSetAside;
facts.Flags = flags;
end % Ends fcn_INTERNAL_syncFacts

%% fcn_INTERNAL_nominalFacts
function facts = fcn_INTERNAL_nominalFacts()
% Made-up facts of a healthy working copy with every step done and every
% gate answered Yes, in the form fcn_CarMesh3D_processGather returns them
% at depth 'full' (its header lists the fields). Every fact is known.
% Nothing here is read from a file: the fingerprints are short made-up
% words. (The same helper is in the three test scripts of classify,
% decide and allowed: a test script cannot share a local function.)
fileNames = {'Script', 'Parameters', 'RawMesh', 'LabelEdits', 'FaceFlips', 'LampFunctions', 'LampSources', ...
    'Mesh', 'Levels', 'Outline', 'Journal', 'Answers', 'BuildRecord', 'Stage1'};
facts = struct();
facts.Kind = 'working';
facts.KindFrom = 'made up for a test';
facts.ID = '2026_Test_Made_Up';
facts.Folder = 'C:\made\up\Working\2026_Test_Made_Up';
facts.SetAsideTime = '';
facts.Depth = 'full';
facts.FlagSteady = true;
for ithFile = 1:numel(fileNames)
    facts.Files.Exists.(fileNames{ithFile}) = true;
    facts.Files.Readable.(fileNames{ithFile}) = true;
    facts.Files.Checked.(fileNames{ithFile}) = 'variables';
end
facts.Files.MeshForms.Raw = struct('FlagAsked', true, 'FlagMesh', true, 'Base', 'raw', 'FlagFallback', false, 'Reason', '');
facts.Files.MeshForms.Stage1 = struct('FlagAsked', true, 'FlagMesh', true, 'Base', 'stage1', 'FlagFallback', false, 'Reason', '');
facts.Files.MeshForms.Built = struct('FlagAsked', true, 'FlagMesh', true, 'Base', 'built', 'FlagFallback', false, 'Reason', '');
facts.Files.MeshForms.Labeled = struct('FlagAsked', true, 'FlagMesh', true, 'Base', 'stage1', 'FlagFallback', false, 'Reason', '');
facts.Files.MeshForms.Display = struct('FlagAsked', true, 'FlagMesh', true, 'Base', 'built', 'FlagFallback', false, 'Reason', '');
formNames = fieldnames(facts.Files.MeshForms);
for ithForm = 1:numel(formNames)
    facts.Files.MeshForms.(formNames{ithForm}).BuildRecord = '';
end
facts.Files.MeshForms.Display.BuildRecord = 'labelsSame';
% (the stage-1 cache was made from what the folder holds now; not part of the state. Provisional, Q180)
facts.Stage1Cache = struct('FlagKnown', true, 'FlagInputsDiffer', false, 'InputsThatDiffer', {cell(1, 0)});
facts.Fingerprints = struct('Labels', 'L1', 'Flips', 'F1', 'Script', 'S1', 'Parameters', 'P1', 'RawMesh', 'R1', 'Mesh', 'M1');
facts.FingerprintsUnreadable = cell(1, 0);
facts.FlagFingerprintsKnown = true;
facts.BuildRecord = struct('Labels', 'L1', 'Flips', 'F1', 'Script', 'S1', 'Parameters', 'P1', 'RawMesh', 'R1');
facts.BuildRecordExists = true;
facts.FlagBuildRecordKnown = true;
facts.ScriptReplaysFlips = true;
facts.ScriptFromBodyStyle = false;
facts.FlagScriptFactsKnown = true;
facts.Script = struct('FlagRead', true, 'FlagHoldsFlipCall', true, 'FlagFromBodyStyle', false, 'FlagFromBodyStyleKnown', true, 'Fingerprint', 'S1');
facts.RawMeshNote = '';
facts.RawMeshExpectedKnown = true;
facts.LabelEdits = struct('Exists', true, 'Readable', true, 'FlagKnown', true, 'NumEdits', 3, 'NumEmptyFilter', 0);
facts.LabelFingerprintsKnown = true;
facts.LabelFingerprints = struct('Covers', 'C1', 'Names', 'N1');
facts.FaceFlips = struct('Exists', true, 'Readable', true, 'FlagNumSavedKnown', true, 'NumSaved', 5, 'NumMissing', 0, ...
    'CoversFingerprint', 'C1', 'FlagRecordIsCurrent', true, 'FlagRecordIsCurrentKnown', true);
facts.RestedOn = struct('Flips', struct('Kind', 'flips', 'Fingerprints', struct('Covers', 'C1', 'Flips', 'F1'), 'When', '2026-12-27 09:00:00', 'Who', 'TESTER'), ...
    'Start', struct('Kind', 'start', 'Fingerprints', struct('Labels', 'L0', 'Flips', 'F0', 'Folder', 'FF1'), 'When', '2026-12-27 08:00:00', 'Who', 'TESTER'), ...
    'FlipsExists', true, 'FlipsReadable', true, 'StartExists', true, 'StartReadable', true, 'FlagFlipsKnown', true, 'FlagStartKnown', true);
facts.Answers = struct('Exists', true, 'Readable', true, 'FlagKnown', true);
facts.Gate = struct('Key', {'lampsAndGlass', 'faceDirections'}, 'Ran', true, 'Pass', true, ...
    'CheckText', {'Lamps and glass are told apart', '1.9% of the told faces point in'}, 'Fingerprint', {'G1', 'G2'}, ...
    'Answer', 'Yes', 'AnswerFingerprint', {'G1', 'G2'}, 'Who', 'TESTER', 'When', '2026-12-27 10:00', 'FlagSkipped', false, 'Problem', '', 'Note', '');
facts.Lamps = struct('FlagCountsKnown', true, 'NumLampFaces', 40, 'NumWithoutKind', 0, 'FlagEveryLampHasKind', true, 'CountsMeshForm', 'built', ...
    'FlagUnitsKnown', true, 'UnitsFromLabels', {{'headlampLeft', 'headlampRight'}}, 'UnitsInFile', {{'headlampLeft', 'headlampRight'}});
facts.Review = struct('FlagApproved', true, 'NumReviewAnswered', 6, 'FlagAnswersMatch', true, 'FlagAnswersMatchKnown', true, ...
    'NotKnownChecks', {cell(1, 0)}, 'MeshForm', 'display', 'FlagSkipped', false, 'FlagRestedOnMatches', true, 'FlagRestedOnKnown', true);
facts.Review.QuestionFingerprints = struct('Assessment', cell(1, 0), 'Key', cell(1, 0), 'FlagKnown', cell(1, 0), ...
    'Fingerprint', cell(1, 0), 'Reason', cell(1, 0));
facts.AnswerKeys = {'brakeLights', 'faceDirections', 'headlights', 'labels', 'lampsAndGlass', 'normals', 'overall', 'patchyLabels'};
facts.Commit = struct('ChangedFiles', {{'labelEdits_2026_Test_Made_Up.mat'}}, 'FlagChangedFilesKnown', true, 'OnlyInLibrary', {cell(1, 0)}, ...
    'Unreadable', {cell(1, 0)}, 'FlagLibraryChanged', false, 'FlagLibraryChangedKnown', true);
noChange = struct('Labels', false, 'Flips', false, 'Script', false, 'Parameters', false, 'RawMesh', false, 'Mesh', false);
allCompared = struct('Labels', true, 'Flips', true, 'Script', true, 'Parameters', true, 'RawMesh', true, 'Mesh', true);
facts.Library = struct('FlagGiven', true, 'FlagSameAsFolder', false, 'Folder', 'C:\made\up\Data\2026_Test_Made_Up', ...
    'Fingerprints', struct('Labels', 'L0', 'Flips', 'F0', 'Script', 'S1', 'Parameters', 'P1', 'RawMesh', 'R1', 'Mesh', 'M0'), ...
    'DiffersFromFolder', noChange, 'FlagKnown', true, 'ComparedWithStart', allCompared, 'ChangedSinceStart', noChange, 'NotInStart', {cell(1, 0)}, ...
    'FingerprintsUnreadable', {cell(1, 0)}, 'FolderFingerprintAtStart', 'FF1', 'FolderFingerprint', 'FF1', 'FlagFolderFingerprintKnown', true);
facts.WorkingCopy = struct('FlagGiven', false, 'Folder', '', 'FlagKnown', false, 'FlagExists', false, 'FlagParentExists', false);
facts.NotKnown = cell(0, 2);
facts = fcn_INTERNAL_syncFacts(facts);
end % Ends fcn_INTERNAL_nominalFacts
