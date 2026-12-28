% script_test_fcn_CarMesh3D_processNet1.m
% Tests fcn_CarMesh3D_processClassify, fcn_CarMesh3D_processDecide and
% fcn_CarMesh3D_processAllowed together: "net 1, every combination of
% facts" of the design file
% Documents/Documentation_CarMesh3D_processStructure.md (section 11.2).
%
% The three functions take plain facts and read no file, so this test
% makes the facts by hand (no folder, no vehicle, no window) and asks,
% for each combination: is the state the one the RULES give? The rules
% are written out here a second time, by a second author who has not
% read the three functions (theme TH7, constraint AC11): one helper per
% rule, each following the rule's own words in the design file's section
% 6.4 (R1 to R9), the lead's rulings of section 11.9 (RL2, RL3, RL4,
% RL18 to RL29) and the rules of reading RR1 to RR5 in the header of
% fcn_CarMesh3D_processSteps. They are meant to be literal, not clever.
% When this test and the functions disagree, that is a finding for the
% lead and the supervisor: the expectation here is not changed to match
% the code. An expectation is changed only where a ruling settles the
% point, and the helper's comment then names the ruling.
%
% WHAT IS COVERED, COUNTED (constraint AC10: stated, never implied).
% Twenty-five facts are varied. The value named first is the nominal one.
%   1, 2  Gate 1 and gate 2, each 13 values of (check, answer, the
%         answer's fingerprint is the check's now):
%           check passes or fails x answer Yes or No x match or not  (8)
%           check passes, fails or not run, with no answer           (3)
%           check not run, answer Yes or No                          (2)
%   3     Flips, 6: saved with a current record and the covers the same;
%         the same with the covers changed; none saved; saved with no
%         record of what they rested on; saved with a record left by
%         older flips (CG30); saved, and five match no face (ON06)
%   4     Build record, 7: equal to the inputs now; none; differing in
%         the labels, the flips, the script, the parameters, the raw mesh
%   5     Step 4, 2: every lamp face has a kind; or not
%   6     Lamp functions, 3: the file is there and its units are the
%         labels'; no file; the file names a unit the labels do not give
%   7     Review, 3: seven questions answered and matching; none
%         answered; answered and not matching
%   8     Approval, 3: approved and resting on today's fingerprints; not
%         approved; approved and resting on older ones
%   9     The kind of folder, 4: a working copy; the library's copy;
%         'other' (the evidence conflicts: RL33); a set-aside copy
%   10    The stage-1 cache, 2: readable; missing (ON01: the covers are
%         then not known)
%   11    The library changed under the working copy, 2: no; yes (ON08)
%   12    The start record, 2: there; not there (ON11)
%   13    A built mesh exists, 2: yes; no
%   14    Files not committed, 2: some; none (step 7)
%   15    Damage, 4: none; the answers file cannot be read; the
%         parameters file is missing; an answer under a key that is no
%         gate's and no review question's (ERR04)
%   16    Gate 1's answer has its fingerprint, 2: yes; no (ON04)
%   17 to 24  The eight flags of facts.Flags (inLibrary, isWorkingCopy,
%         noWorkingCopy, workingCopyWithChanges, meshExists, noMesh,
%         libraryUnchanged, importInputsExist), each 3: as the other
%         facts give it; known with the other value; not known
%   25    The script and saved flips, 3: it replays them; it is known
%         not to (ON10, step 2 cannot start: RL48); not known
% The full product of all of them is about 1.1e12 combinations: far too
% many. So the net has five parts:
%   PART A, THE FULL PRODUCT of the gate and step facts, in a working
%       copy: the first 11 values of facts 1 and 2 (all but "check not
%       run, with an answer"), the first 3 values of facts 3 and 4, the
%       first 2 of fact 6, and all of facts 5, 7 and 8:
%       11*11*3*3*2*2*3*3 = 39,204 combinations, facts 9 to 25 nominal.
%   PART A2, THE SAME FULL PRODUCT IN THE LIBRARY'S COPY: every
%       combination of part A with fact 9 "library": 39,204 more.
%   PART B, EVERY TWO FACTS CROSSED, THE REST NOMINAL: for every two of
%       the twenty-three facts, every pair of their values (all values,
%       the ones part A leaves out included): 4,409 combinations.
%   PART C, A PAIRWISE COVER WITH THE FACTS MIXED: a list in which every
%       pair of values of every two facts occurs at least once, the
%       other facts taking whatever the cover gives them (a greedy
%       cover; the test counts the pairs and asserts that none is
%       missing, and prints the number of combinations).
%   PART D, ONE COMBINATION BY HAND: a working copy with a script and
%       parameters and no mesh, nothing else saved (step 0, the import).
% NOT COVERED: three or more of facts 9 to 23 away from nominal
% together, and the values part A leaves out in threes, except as part C
% happens to mix them; the review and the approval in the library's
% copy, but for pairs; findings ON05, ON09 and ON10. A set-aside folder
% is among the kinds, with its files' Exists and Readable emptied and
% the other facts left as the combination gives them (a real gather
% reads nothing there): it must have no state, and allow only what the
% table gives it. The health check's notice ON02 is never a finding of
% the state (D022): it comes in only as the notice handed to a repair.
%
% WHAT IS COMPARED, for a combination:
%   ALWAYS (the rules that hold whatever the facts): classify gives one
%       of the three classes; the same facts give the same class,
%       findings and state twice (TH2); every state word is one of
%       section 6.3's, 'held' never among them (RL18), or empty (RL28);
%       a held gate never counts as passed and NumPassed stops at the
%       first gate that is neither passed nor implied (R7); every gate
%       below such a gate is held, and none above it (R7); no step is
%       open after a gate that is not passed or implied (R5, D015), nor
%       when it cannot start (RL29) or has no state (RL28); the state
%       carries the folder's kind and the facts' flags (RL19); with no
%       built mesh every step cannot start, none is open and you are at
%       step 0 (RL29); with class 'error' no step or gate has a state
%       and only discard and set aside may be allowed (RL4); a set-aside
%       folder has no state (CG17); a folder of kind 'other' allows
%       nothing (RL33); and, for a list of twenty-two actions (every
%       ActionKey; saveLabelEdits in its two modes and with none;
%       answerGate for gates 1, 2, 3 and 6; repair with no finding
%       handed in, with ON01, with ON11, and with ON02 and its notice),
%       what allowed returns against the transitions table read as its
%       rule RR5 says, by a helper here, from the state decide returned.
%       (The form of the repair's call is the lead's word to the case
%       builder, not the contract's: Target=<the finding's code>, and
%       Notices=<the notices> for ON02.)
%   ON TEN COMBINATIONS: facts of depth 'quick' are refused by classify
%       and by decide with the error CarMesh3D:factsNotFull (RL16,
%       RL28), and facts with FlagSteady false with
%       CarMesh3D:factsNotSteady (RL46); and facts with one required
%       field taken out (five fields, one at a time) are an error
%       folder with no state that allows only discard and set aside
%       (RL45).
%   SINCE THE RULINGS RL44 TO RL54: FlagOpen is the ladder alone (RL50):
%       a step is open exactly when every gate before it is passed or
%       implied and not held and the step can start, whatever finding
%       the folder has and whether or not the step has a state; an
%       action on a step that cannot start or has no state, and the
%       answering of a gate with no state, are refused (RL45, RL48); a
%       repair is judged by its finding's row (RL44, RL51), and the net
%       also asks about the repair of ON06; with no mesh, step 0 is not
%       done and open when the import's inputs exist and cannot start
%       when they do not (RL53); the state's Next says "every step is
%       done" only when all seven are (RL45); step 7 is compared
%       everywhere (RL49). The class is not fixed, and not compared,
%       where one of the eight flags is set against the other facts.
%   THE CLASS AND THE FINDINGS, where section 6.8 and the rulings fix
%       them: 'error' for the three damages; 'offNominal' with ON01 (no
%       stage-1 cache: RL23), ON04, ON06, ON08, ON11 (RL24); 'nominal'
%       for the rest with a mesh (lamp units that disagree too: RL22).
%       Not fixed, and not compared: a folder of kind 'other'; no mesh
%       together with other files (but part D).
%   THE WHOLE STATE (every gate's State and FlagHeld, every step's State
%       and FlagOpen, YouAreHere, NumPassed), when the class and the
%       findings are as expected, the class is not 'error', and the
%       eight flags are as the other facts give them. The test prints
%       how many combinations were compared in full.
%
% ONE STATE IS EXPECTED EVERYWHERE since the rulings RL55 to RL57: the
% readings A1 to A5, A8 and A9 of the earlier runs are settled (RL40 to
% RL42, RL36, RL52, RL55, RL57, D020, and for A5 the words of RL29, RL48
% and RL53: a step "cannot start" only with no built mesh, or step 2
% when the script is known not to replay flips, or the import without
% its inputs; else a step that is not done is "notDone"). What follows
% is kept as the record of what A5 and A7 were; only A7 still applies
% (nothing is compared for you-are-here when nothing is left to do):
%   A5  A step that is not done, with a mesh: 'notDone', or
%       'cannotStart' and then not open (section 6.3 does not say what
%       each step's "input" is).
%   A7  YouAreHere when every step is done and every gate passed: not
%       compared (R6 names nothing then). Its form is not in the
%       contract: the test reads a structure with Kind and Number, or
%       text that says "step N" or "gate N" or holds the step's name or
%       the gate's question.
% HOW THE FACTS ARE KEPT ONES GATHER COULD GIVE: with no stage-1 cache
% neither gate's check has run (RL36) and the lamp units are not known,
% so step 5 has no state when a lamp file is there; with no build record
% there is no label-edits file (with one, the review's match would be
% "not known": RL37); "the library changed" is another fingerprint of
% the library's whole folder than the start record's (RL34); a folder of
% kind 'other' is one whose evidence conflicts (RL33).
% SETTLED SINCE THE FIRST RUN, and no longer accepted both ways: a held
% gate keeps its own word (RL18); gate 2 not worked out is 'notChecked',
% or 'stale' for an answer that differs from a check that ran (RR4); a
% gate that is worked out and whose check did not run has no state, with
% an answer or without (RL36, RL28); a folder of kind 'other' allows
% nothing (RL33); step
% 6 with no review question answered is not done (RL27); step 4 is done
% when every lamp face has a kind (today's rule, RL12).
%
% The test does not stop at the first mismatch: it counts them by kind,
% prints the first five of each kind with the facts that made them, and
% fails at the end with the counts.
%
% HOW LONG IT TAKES: a quarter of an hour or more, over the design's
% hope of two (the time of the last run is in the lead's records). Each combination calls classify twice, decide twice (theme TH2)
% and allowed twenty-two times; nothing is skipped or remembered between
% combinations to make it faster. The time is printed.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processNet1
%   % * First write (drafted with Claude, as the case builder: written
%   %   % from the design file and the headers of
%   %   % fcn_CarMesh3D_processSteps and fcn_CarMesh3D_processGather,
%   %   % without reading the three functions it tests)
%   % * After the lead's rulings RL18 to RL32 (drafted with Claude): the
%   %   % kind of folder and the seven flags are facts the net varies
%   %   % (RL19); findings ON04, ON06 and ON11 and the error ERR04;
%   %   % lamp units that disagree are nominal (RL22); no readable
%   %   % stage-1 cache leaves the covers not known (RL23, RL28); no
%   %   % mesh is step 0 (RL29); a held gate keeps its word (RL18); the
%   %   % table is read by its rule RR5 (modes RL20, gates without a
%   %   % check RL26, findings and ClearedBy RL21, flags not known
%   %   % RL19); facts of depth 'quick' are refused (RL16, RL28)
%   % * After the rulings RL33 to RL43 (drafted with Claude): one state
%   %   % is expected everywhere (RL40: not known stays not known down
%   %   % the ladder; RL41: an answer with no fingerprint is stale, and
%   %   % gate 1 with no mesh is not checked; RL42: flips with no record
%   %   % are done; D020: a mesh with no build record is done); the kinds
%   %   % 'other' (RL33) and set-aside; the repair asked about with a
%   %   % finding and with a notice handed in
%   % * After the rulings RL44 to RL57 (drafted with Claude): FlagOpen
%   %   % is the ladder alone (RL50); actions on items with no state or
%   %   % that cannot start are refused (RL45, RL48); the script fact and
%   %   % ON10; step 0 (RL53, RL56); gate 2 below an unknown gate 1 by
%   %   % RL55; an unanswered gate 1 with no check run has no state
%   %   % (RL57); one word for every step; the library's copy crossed
%   %   % with all of part A
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processNet1
%   % * Ruling RL67 (drafted with Claude, as the builder of the tables,
%   %   % not the net's author; one expectation changed because the
%   %   % ruling settles it): the repair of ON01 is refused until P7,
%   %   % also where the state holds the finding

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processNet1
%   % * Close each of A1 to A8 above as the lead rules on it, so that
%   %   % one word is expected where two are accepted today

%% Set up the workspace
close all;

net1Lists = fcn_INTERNAL_lists();
net1Functions = {'fcn_CarMesh3D_processSteps', 'fcn_CarMesh3D_processClassify', 'fcn_CarMesh3D_processDecide', 'fcn_CarMesh3D_processAllowed'};
net1Missing = net1Functions(cellfun(@(name) exist(name, 'file') ~= 2, net1Functions));   % (exist reads no file's contents)

%% DEMO case: one made-up folder's facts, through classify, decide and allowed
figNum = 10001;
titleString = sprintf('DEMO case: one made-up folder''s facts, through classify, decide and allowed');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The facts of a working copy with everything done and every gate passed,
% made by hand (for automatic testing only: a person would get them from
% fcn_CarMesh3D_processGather)
facts = fcn_INTERNAL_nominalFacts();

if isempty(net1Missing)
    % The tables of the process: the steps and gates, the allowed
    % transitions, the repairs
    tables = fcn_CarMesh3D_processSteps();

    % facts: the facts of one folder. Tables: the tables, handed in
    [folderClass, findings] = fcn_CarMesh3D_processClassify(facts, Tables=tables);

    % folderClass, findings: what classify said of the same facts
    state = fcn_CarMesh3D_processDecide(facts, folderClass, findings, Tables=tables);

    % state: the state from decide. 'build': the action asked about
    [flagAllowed, reason] = fcn_CarMesh3D_processAllowed(state, 'build', Tables=tables);

    % Check variable types (the values are judged in the net, below, so
    % that one run shows every mismatch and not only the first)
    assert(ischar(folderClass) && isstruct(state) && isscalar(state));
    assert(isscalar(flagAllowed) && (islogical(flagAllowed) || isnumeric(flagAllowed)));
    assert(ischar(reason) || isstring(reason));
    fprintf(1, 'The nominal facts: class %s, %d finding(s), build allowed: %d\n', folderClass, numel(findings), flagAllowed);
else
    fprintf(1, 'DEMO not run: missing %s. (This script fails for that, below, after its self-checks.)\n', strjoin(net1Missing, ', '));
end

% Nothing is plotted
assert(isempty(findobj('Number',figNum)));

%% TEST case: self-check of the rule helpers on combinations worked by hand
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: self-check of the rule helpers, by hand\n', figNum);
P = 'passed'; F = 'failed'; S = 'stale'; I = 'implied'; N = 'notChecked'; X = '';
D = 'done'; O = 'outOfDate'; U = 'notDone'; C = 'cannotStart';
no = false; yes = true;
nothingClosed = false(1, 7);   % (no finding closes a step in these)

% HW1. Everything nominal: both checks pass with a matching Yes (R1:
% passed, passed); every step's file is saved and current (done), but
% files are not committed (step 7 not done); gates 3 to 5 implied by
% their steps (R3); gate 6 implied: reviewed, approved, the approval
% resting on today's fingerprints (R3, RL3). Nothing is held (R7), 6 of
% 6 passed, every step open (R5). You are here: step 7, the first step
% that is open and not done (R6).
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists), net1Lists, nothingClosed);
assert(isscalar(hand));
fcn_INTERNAL_checkHand(hand(1), {P,P,I,I,I,I}, [no no no no no no], {D,D,D,D,D,D,U}, [yes yes yes yes yes yes yes], 6, 'step', 7);

% HW2. Gate 1 has no answer (its check passes): R1 not met; R2: no
% answer, so notChecked. Every gate below is held (R7), 0 passed, only
% step 1 is open (R5). You are here: gate 1 (step 1 is done; gate 1 is
% the first gate not passed). Gate 2 is not worked out (R4: gate 1 is
% not passed): notChecked (RR4), held, its own word kept (RL18).
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Gate1', 9), net1Lists, nothingClosed);
assert(isscalar(hand));
fcn_INTERNAL_checkHand(hand(1), {N,N,I,I,I,I}, [no yes yes yes yes yes], {D,D,D,D,D,D,U}, [yes no no no no no no], 0, 'gate', 1);

% HW3. Gate 1: Yes, matching, and its check fails: R2, failed ("the
% check fails and an answer other than stale exists"). The rest as HW2.
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Gate1', 5), net1Lists, nothingClosed);
fcn_INTERNAL_checkHand(hand(1), {F,N,I,I,I,I}, [no yes yes yes yes yes], {D,D,D,D,D,D,U}, [yes no no no no no no], 0, 'gate', 1);

% HW4. Gate 1: Yes, its check passes, but the answer's fingerprint is
% not the check's now: R1 not met; R2: stale. And gate 2 with a Yes that
% does not match its check, not worked out: stale (RR4's exception).
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Gate1', 2, 'Gate2', 2), net1Lists, nothingClosed);
fcn_INTERNAL_checkHand(hand(1), {S,S,I,I,I,I}, [no yes yes yes yes yes], {D,D,D,D,D,D,U}, [yes no no no no no no], 0, 'gate', 1);

% HW5. Gate 1: No, matching, its check passes: R2, failed ("the answer
% is No"). And a No that does not match is stale (6.3: failed to stale).
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Gate1', 3), net1Lists, nothingClosed);
fcn_INTERNAL_checkHand(hand(1), {F,N,I,I,I,I}, [no yes yes yes yes yes], {D,D,D,D,D,D,U}, [yes no no no no no no], 0, 'gate', 1);
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Gate1', 4), net1Lists, nothingClosed);
assert(strcmp(hand(1).Own{1}, S));

% HW6. Gate 1 passed, no flips saved: step 2 not done. Gate 2 (its
% facts say Yes, matching, check passes) is not worked out (R4: step 2
% is not done): notChecked (RR4). Gates 3 to 6 held, 1 passed, steps 1
% and 2 open, you are here: step 2 (open, not done).
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Flips', 3), net1Lists, nothingClosed);
assert(isscalar(hand));
fcn_INTERNAL_checkHand(hand(1), {P,N,I,I,I,I}, [no no yes yes yes yes], {D,U,D,D,D,D,U}, [yes yes no no no no no], 1, 'step', 2);

% HW7. The build record differs from the labels now: step 3 out of date
% (6.3). Gate 3 is then not implied (R3): notChecked; gates 4 to 6 held
% (R7); 2 passed; steps 1 to 3 open (R5); you are here: step 3 (open,
% not done; it comes before gate 3).
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Build', 3), net1Lists, nothingClosed);
assert(isscalar(hand));
fcn_INTERNAL_checkHand(hand(1), {P,P,N,I,I,I}, [no no no yes yes yes], {D,D,O,D,D,D,U}, [yes yes yes no no no no], 2, 'step', 3);

% HW8. Approved, but the approval rests on older fingerprints: gate 6 is
% not implied (RL3): notChecked, and not held (gates 1 to 5 are passed
% or implied). 5 passed; step 7 is not open (R5: it needs all six); you
% are here: gate 6 (every step above is done or not open).
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Approval', 3), net1Lists, nothingClosed);
fcn_INTERNAL_checkHand(hand(1), {P,P,I,I,I,N}, [no no no no no no], {D,D,D,D,D,D,U}, [yes yes yes yes yes yes no], 5, 'gate', 6);

% HW9. Flips saved, and the covers are not the ones they were saved
% against: step 2 out of date (R8). Gate 2 is not worked out (R4):
% notChecked (RR4). You are here: step 2.
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Flips', 2), net1Lists, nothingClosed);
assert(isscalar(hand));
fcn_INTERNAL_checkHand(hand(1), {P,N,I,I,I,I}, [no no yes yes yes yes], {D,O,D,D,D,D,U}, [yes yes no no no no no], 1, 'step', 2);

% HW10. No lamp-functions file: step 5 not done (6.3; the survey of
% section 6.8). Gate 5 notChecked (R3), gate 6 held (R7), 4 passed,
% steps 1 to 5 open, you are here: step 5. The same with a lamp file
% whose units are not the labels': step 5 out of date, and open (RL22).
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Lamps', 2), net1Lists, nothingClosed);
fcn_INTERNAL_checkHand(hand(1), {P,P,I,I,N,I}, [no no no no no yes], {D,D,D,D,U,D,U}, [yes yes yes yes yes no no], 4, 'step', 5);
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Lamps', 3), net1Lists, nothingClosed);
fcn_INTERNAL_checkHand(hand(1), {P,P,I,I,N,I}, [no no no no no yes], {D,D,D,D,O,D,U}, [yes yes yes yes yes no no], 4, 'step', 5);

% HW11. The review's answers no longer match: step 6 out of date (R8).
% Gate 6 notChecked (R3), 5 passed, step 7 not open, you are here:
% step 6 (open, not done). With no review question answered: step 6 not
% done (RL27), the rest the same.
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Review', 3), net1Lists, nothingClosed);
fcn_INTERNAL_checkHand(hand(1), {P,P,I,I,I,N}, [no no no no no no], {D,D,D,D,D,O,U}, [yes yes yes yes yes yes no], 5, 'step', 6);
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Review', 2), net1Lists, nothingClosed);
fcn_INTERNAL_checkHand(hand(1), {P,P,I,I,I,N}, [no no no no no no], {D,D,D,D,D,U,U}, [yes yes yes yes yes yes no], 5, 'step', 6);

% HW12. Gate 2 answered No (matching, check passes) with gate 1 passed
% and step 2 done: worked out (R4), failed (R2). Gates 3 to 6 held, 1
% passed, steps 1 and 2 open, you are here: gate 2 (steps 1 and 2 done).
% And with nothing left to commit as well: step 7 is done, not open.
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Gate2', 3, 'Changed', 2), net1Lists, nothingClosed);
assert(isscalar(hand));
fcn_INTERNAL_checkHand(hand(1), {P,F,I,I,I,I}, [no no yes yes yes yes], {D,D,D,D,D,D,D}, [yes yes no no no no no], 1, 'gate', 2);

% HW13. No readable stage-1 cache: the covers are not known (CG26,
% RL23). Gate 1, whose answer rests on the covers, has no state (RL28);
% so has step 2 (R8 reads the covers); every gate below gate 1 is held
% (R7); 0 passed; step 1 is open, step 2 is not (no state); you are
% here: gate 1. Gate 2 has no state either (RL40: gate 1's is not
% known). Step 5 has no state: the lamp units are not known then; nor
% has its gate 5 (RL40: not known stays not known down the ladder).
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Stage1', 2), net1Lists, nothingClosed);
assert(isscalar(hand));
fcn_INTERNAL_checkHand(hand(1), {X,X,I,I,X,I}, [no yes yes yes yes yes], {D,X,D,D,X,D,U}, [yes no no no no no no], 0, 'gate', 1);
% The same with flips that have no record of what they rest on: step 2
% is done without reading the covers (RL42). And with gate 1's answer
% carrying no fingerprint: gate 1 is stale whatever its check did
% (RL41), which is known not passed; step 2 has no state, so gate 2 has
% none (RL40).
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Stage1', 2, 'Flips', 4), net1Lists, nothingClosed);
fcn_INTERNAL_checkHand(hand(1), {X,X,I,I,X,I}, [no yes yes yes yes yes], {D,D,D,D,X,D,U}, [yes no no no no no no], 0, 'gate', 1);
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Stage1', 2, 'Gate1AnswerFp', 2), net1Lists, nothingClosed);
fcn_INTERNAL_checkHand(hand(1), {S,X,I,I,X,I}, [no yes yes yes yes yes], {D,X,D,D,X,D,U}, [yes no no no no no no], 0, 'gate', 1);

% HW14. No built mesh, a script and parameters, nothing else (part D):
% every step cannot start and none is open; you are here: step 0, the
% import (RL29). With no mesh there is nothing to check, which is known:
% gate 1 is notChecked (RL41), and gate 2, not worked out below a gate 1
% known not to have passed, is notChecked too (RR4, RL40). 0 passed.
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_noMeshCombo(net1Lists), net1Lists, nothingClosed);
assert(isscalar(hand));
fcn_INTERNAL_checkHand(hand(1), {N,N,N,N,N,N}, [no yes yes yes yes yes], {C,C,C,C,C,C,C}, [no no no no no no no], 0, 'step', 0);

% HW15. Five saved flips match no face (ON06, next to "Turn faces
% outward: out of date"): step 2 out of date; gate 2 not worked out. And
% a step that a finding closes is not open: here step 7, closed.
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Flips', 6), net1Lists, nothingClosed);
fcn_INTERNAL_checkHand(hand(1), {P,N,I,I,I,I}, [no no yes yes yes yes], {D,O,D,D,D,D,U}, [yes yes no no no no no], 1, 'step', 2);
% (RL50: FlagOpen is the ladder alone, so no finding closes a step. In
% the library's copy, with everything passed: nothing is uncommitted
% there, which is known (the flag workingCopyWithChanges is known false
% outside a working copy): step 7 is done, every step is open by the
% ladder, and you-are-here names nothing.)
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Kind', 2), net1Lists, nothingClosed);
fcn_INTERNAL_checkHand(hand(1), {P,P,I,I,I,I}, [no no no no no no], {D,D,D,D,D,D,D}, [yes yes yes yes yes yes yes], 6, 'none', 0);
% (RL48: the script is known not to replay flips: step 2 cannot start
% and is not open; gate 2, not worked out below a gate 1 that passed, is
% notChecked; you are here: gate 2. With the script's facts not known:
% step 2 has no state, it is open by the ladder, and gate 2 has none.)
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Script', 2), net1Lists, nothingClosed);
fcn_INTERNAL_checkHand(hand(1), {P,N,I,I,I,I}, [no no yes yes yes yes], {D,C,D,D,D,D,U}, [yes no no no no no no], 1, 'gate', 2);
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Script', 3), net1Lists, nothingClosed);
fcn_INTERNAL_checkHand(hand(1), {P,X,I,I,I,I}, [no no yes yes yes yes], {D,X,D,D,D,D,U}, [yes yes no no no no no], 1, 'step', 2);
fcn_INTERNAL_checkHandClass(net1Lists, {'Script', 2}, 'offNominal', {'ON10'});
fcn_INTERNAL_checkHandClass(net1Lists, {'FlagInLibrary', 2}, '', {});
% (A2, the one place with two readings: gate 1 unanswered, its check not
% run: notChecked, then gate 2 notChecked below a gate 1 known not to
% have passed; or no state, then gate 2 has none: RL40)
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Gate1', 11), net1Lists, nothingClosed);
assert(isscalar(hand) && isequal(hand(1).Own(1:2), {X, X}));   % (RL57: no state; then gate 2, step 2 being done: no state, RL55)
% (RL55: the same with no flips saved: step 2 is known not done, so gate
% 2 is known not to be worked out: notChecked; and with an answer that
% differs from its check: stale, RR4's exception)
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Gate1', 11, 'Flips', 3), net1Lists, nothingClosed);
assert(isscalar(hand) && isequal(hand(1).Own(1:2), {X, N}));
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Gate1', 11, 'Flips', 3, 'Gate2', 2), net1Lists, nothingClosed);
assert(isscalar(hand) && isequal(hand(1).Own(1:2), {X, S}));
% (RL52: gate 2 answered, its check not run, not worked out: no state)
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Gate1', 2, 'Gate2', 12), net1Lists, nothingClosed);
assert(isscalar(hand) && isequal(hand(1).Own(1:2), {S, X}));

% Also by hand: a mesh with no build record: step 3 done (D020); a check
% that did not run with a Yes leaves gate 1 with no state (RL36, RL28),
% and gate 2 below it with none (RL40); with everything done and
% committed you-are-here names nothing (A7)
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Build', 2), net1Lists, nothingClosed);
assert(isscalar(hand) && strcmp(hand(1).Steps{3}, D) && strcmp(hand(1).Own{3}, I));
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Gate1', 12), net1Lists, nothingClosed);
assert(isscalar(hand) && isempty(hand(1).Own{1}) && isempty(hand(1).Own{2}) && hand(1).NumPassed == 0 && isequal(hand(1).Held, [no yes yes yes yes yes]));
hand = fcn_INTERNAL_expectedStates(fcn_INTERNAL_combo(net1Lists, 'Changed', 2), net1Lists, nothingClosed);
assert(isscalar(hand) && strcmp(hand(1).HereKind, 'none') && hand(1).NumPassed == 6 && hand(1).Open(7) && strcmp(hand(1).Steps{7}, D));

% The expected class and findings (section 6.8 and the rulings), by hand
fcn_INTERNAL_checkHandClass(net1Lists, {}, 'nominal', {});
fcn_INTERNAL_checkHandClass(net1Lists, {'Lamps', 3}, 'nominal', {});                             % (RL22: no ON07)
fcn_INTERNAL_checkHandClass(net1Lists, {'LibraryChanged', 2}, 'offNominal', {'ON08'});
fcn_INTERNAL_checkHandClass(net1Lists, {'StartRecord', 2}, 'offNominal', {'ON11'});               % (RL24)
fcn_INTERNAL_checkHandClass(net1Lists, {'LibraryChanged', 2, 'StartRecord', 2}, 'offNominal', {'ON11'});
fcn_INTERNAL_checkHandClass(net1Lists, {'Stage1', 2}, 'offNominal', {'ON01'});                    % (RL23)
fcn_INTERNAL_checkHandClass(net1Lists, {'Gate1AnswerFp', 2}, 'offNominal', {'ON04'});
fcn_INTERNAL_checkHandClass(net1Lists, {'Flips', 6}, 'offNominal', {'ON06'});
fcn_INTERNAL_checkHandClass(net1Lists, {'Kind', 2}, 'nominal', {});                               % (a library copy has no start record to miss)
fcn_INTERNAL_checkHandClass(net1Lists, {'Kind', 3}, '', {});
fcn_INTERNAL_checkHandClass(net1Lists, {'Damage', 2}, 'error', {});
fcn_INTERNAL_checkHandClass(net1Lists, {'Damage', 3}, 'error', {});
fcn_INTERNAL_checkHandClass(net1Lists, {'Damage', 4}, 'error', {});                               % (ERR04, RL27)
fcn_INTERNAL_checkHandClass(net1Lists, {'Mesh', 2}, '', {});
assert(strcmp(fcn_INTERNAL_expectedClass(fcn_INTERNAL_noMeshCombo(net1Lists), net1Lists), 'nominal'));

% The facts made by hand: every field of the nominal facts is there in a
% varied one, and what was varied is what changed
variedFacts = fcn_INTERNAL_makeFacts(fcn_INTERNAL_combo(net1Lists, 'Gate1', 6, 'Flips', 3, 'Build', 3), net1Lists, facts);
assert(isequal(fieldnames(variedFacts), fieldnames(facts)));
assert(~variedFacts.Gate(1).Pass && strcmp(variedFacts.Gate(1).Answer, 'Yes') && ~strcmp(variedFacts.Gate(1).AnswerFingerprint, variedFacts.Gate(1).Fingerprint));
assert(~variedFacts.Files.Exists.FaceFlips && variedFacts.FaceFlips.NumSaved == 0 && isempty(variedFacts.Fingerprints.Flips));
assert(~strcmp(variedFacts.BuildRecord.Labels, variedFacts.Fingerprints.Labels) && strcmp(variedFacts.BuildRecord.Script, variedFacts.Fingerprints.Script));
assert(isequal(fcn_INTERNAL_makeFacts(fcn_INTERNAL_combo(net1Lists), net1Lists, facts), facts));
% (the flags: a working copy; the library's copy; a flag not known)
assert(facts.Flags.isWorkingCopy && facts.Flags.isWorkingCopyKnown && ~facts.Flags.inLibrary && facts.Flags.libraryUnchanged && facts.Flags.libraryUnchangedKnown);
variedFacts = fcn_INTERNAL_makeFacts(fcn_INTERNAL_combo(net1Lists, 'Kind', 2), net1Lists, facts);
assert(strcmp(variedFacts.Kind, 'library') && variedFacts.Flags.inLibrary && ~variedFacts.Flags.isWorkingCopy && variedFacts.Flags.noWorkingCopy ...
    && ~variedFacts.Flags.libraryUnchangedKnown && isempty(variedFacts.RestedOn.Start));
variedFacts = fcn_INTERNAL_makeFacts(fcn_INTERNAL_combo(net1Lists, 'FlagIsWorkingCopy', 3, 'FlagNoMesh', 2), net1Lists, facts);
assert(~variedFacts.Flags.isWorkingCopyKnown && ~variedFacts.Flags.isWorkingCopy && variedFacts.Flags.noMesh && variedFacts.Flags.noMeshKnown);
assert(isequal(fieldnames(variedFacts), fieldnames(facts)) && isequal(fieldnames(variedFacts.Flags), fieldnames(facts.Flags)));
fprintf(1, 'Self-check of the rule helpers: 15 combinations worked by hand, the class and findings of 15, and the facts of 5: all as written\n');
assert(isempty(findobj('Number',figNum)));

%% TEST case: the combinations, counted; every pair of values is in the cover
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: the combinations, counted\n', figNum);
[net1Rows, net1Part] = fcn_INTERNAL_allRows(net1Lists);
numOfPart = [nnz(net1Part == 1), nnz(net1Part == 2), nnz(net1Part == 3), nnz(net1Part == 4), nnz(net1Part == 5)];
fprintf(1, ['Net 1: %d combinations: part A (full product, working copy) %d, part A2 (the library''s copy) %d, part B (every two facts crossed, the rest nominal) %d, ' ...
    'part C (pairwise cover, mixed) %d, part D (by hand) %d\n'], size(net1Rows, 1), numOfPart(1), numOfPart(2), numOfPart(3), numOfPart(4), numOfPart(5));
assert(numOfPart(1) == 39204 && numOfPart(1) == prod(net1Lists.FullSizes));
assert(numOfPart(2) == 39204 && numOfPart(2) == prod(net1Lists.FullSizes));
assert(numOfPart(3) == 4409 && numOfPart(3) == (sum(net1Lists.Sizes)^2 - sum(net1Lists.Sizes.^2)) / 2);
assert(numOfPart(5) == 1);
assert(isequal(size(unique(net1Rows(net1Part <= 2, :), 'rows'), 1), numOfPart(1) + numOfPart(2)), 'Parts A and A2 hold a combination twice.');
assert(all(net1Rows >= 1, 'all') && all(net1Rows <= net1Lists.Sizes, 'all'));
% (parts B and C, each by itself: no pair of values of two facts is missing)
for ithPart = 3:4
    numMissing = fcn_INTERNAL_countMissingPairs(net1Rows(net1Part == ithPart, :), net1Lists.Sizes);
    assert(numMissing == 0, 'Part %d misses %d pair(s) of values.', ithPart, numMissing);
end
numPairs = (sum(net1Lists.Sizes)^2 - sum(net1Lists.Sizes.^2)) / 2;
fprintf(1, 'Pairs of values of two facts: %d, all in part B and all in part C\n', numPairs);
assert(isempty(findobj('Number',figNum)));

%% TEST case: self-check of the helper that reads the transitions table
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: self-check of the transitions-table reader\n', figNum);
assert(exist('fcn_CarMesh3D_processSteps', 'file') == 2, 'Net 1 cannot run: the function fcn_CarMesh3D_processSteps does not exist.');
tables = fcn_CarMesh3D_processSteps();
net1Actions = fcn_INTERNAL_actions(tables);
% (every ActionKey of the table's transition rows is asked about)
transitionRows = tables.Transitions(strcmp({tables.Transitions.Table}, 'transition'));
tableKeys = unique([transitionRows.ActionKeys]);
assert(isempty(setdiff(tableKeys, {net1Actions.Key})), 'The table has an ActionKey the net does not ask about: %s', strjoin(setdiff(tableKeys, {net1Actions.Key}), ', '));
% By hand, from section 6.9 and the rulings. In a working copy with
% everything passed (HW1): both painter modes, gates 1 and 2 answered,
% a flips save, the build, a lamp save, the review's answers, the
% approval, the commit (the library has not changed), discard, set aside
% and resume are allowed. Refused: a second working copy; a label save
% with no mode named (RL20); an answer to gate 3 or gate 6, which have
% no check (RL26); a repair with no finding handed in; the import (a
% mesh exists).
nominalCombo = fcn_INTERNAL_combo(net1Lists);
allPassed = fcn_INTERNAL_expectedStates(nominalCombo, net1Lists, nothingClosed);
handAllowed = fcn_INTERNAL_tableAnswers(tables, net1Actions, 'nominal', fcn_INTERNAL_actualFromCandidate(allPassed(1)), {}, nominalCombo, net1Lists);
wanted = {'makeWorkingCopy', 0; 'saveLabelEdits:markCovers', 1; 'saveLabelEdits:nameLamps', 1; 'saveLabelEdits:(no mode)', 0; 'answerGate:1', 1; 'answerGate:2', 1; ...
    'answerGate:3', 0; 'answerGate:6', 0; 'saveFaceFlips', 1; 'build', 1; 'saveLampFunctions', 1; 'saveReviewAnswers', 1; 'approveReview', 1; 'commit', 1; ...
    'discard', 1; 'repair', 0; 'repair:ON01', 0; 'repair:ON11', 0; 'repair:ON02 (its notice handed in)', 1; 'setAside', 1; 'resume', 1; 'importModel', 0};
fcn_INTERNAL_checkHandAllowed(net1Actions, handAllowed, wanted, 'a working copy, everything passed');
% (RL25: a repair with the notice of ON02 handed in is allowed in a
% nominal folder; a repair of a finding the state does not hold is not)
% With gate 1 stale (HW4): gate 1 may be answered (not held, step 1
% done); gate 2 may not (held: FT01); no flips save and no build (FT03,
% FT02); no lamp save, review answer, approval or commit (R5); the
% painter opens to mark covers (a mesh exists) and not to name lamps.
staleCombo = fcn_INTERNAL_combo(net1Lists, 'Gate1', 2);
gateOneStale = fcn_INTERNAL_expectedStates(staleCombo, net1Lists, nothingClosed);
handAllowed = fcn_INTERNAL_tableAnswers(tables, net1Actions, 'nominal', fcn_INTERNAL_actualFromCandidate(gateOneStale(1)), {}, staleCombo, net1Lists);
wanted = {'saveLabelEdits:markCovers', 1; 'saveLabelEdits:nameLamps', 0; 'answerGate:1', 1; 'answerGate:2', 0; 'saveFaceFlips', 0; 'build', 0; ...
    'saveLampFunctions', 0; 'saveReviewAnswers', 0; 'approveReview', 0; 'commit', 0; 'discard', 1};
fcn_INTERNAL_checkHandAllowed(net1Actions, handAllowed, wanted, 'gate 1 stale');
% RL18, RR1: gate 1 stale and gate 2 passed underneath, held: no build.
heldState = fcn_INTERNAL_actualFromCandidate(gateOneStale(1));
heldState.GateWord{2} = 'passed';
handAllowed = fcn_INTERNAL_tableAnswers(tables, net1Actions, 'nominal', heldState, {}, staleCombo, net1Lists);
fcn_INTERNAL_checkHandAllowed(net1Actions, handAllowed, {'build', 0; 'saveLampFunctions', 0; 'commit', 0}, 'gate 2 passed underneath and held');
% In the library's copy (RL19): only a working copy may be made; the
% same with a flag not known: nothing.
libraryCombo = fcn_INTERNAL_combo(net1Lists, 'Kind', 2);
handAllowed = fcn_INTERNAL_tableAnswers(tables, net1Actions, 'nominal', fcn_INTERNAL_actualFromCandidate(allPassed(1)), {}, libraryCombo, net1Lists);
assert(isequal({net1Actions(handAllowed).Label}, {'makeWorkingCopy'}), 'Self-check of the table reader, the library''s copy: allowed are %s.', strjoin({net1Actions(handAllowed).Label}, ', '));
libraryCombo = fcn_INTERNAL_combo(net1Lists, 'Kind', 2, 'FlagNoWorkingCopy', 3);
handAllowed = fcn_INTERNAL_tableAnswers(tables, net1Actions, 'nominal', fcn_INTERNAL_actualFromCandidate(allPassed(1)), {}, libraryCombo, net1Lists);
assert(~any(handAllowed), 'Self-check of the table reader: allowed with noWorkingCopy not known: %s.', strjoin({net1Actions(handAllowed).Label}, ', '));
% RL24: a working copy with no start record (ON11): no commit, since
% "library unchanged" is not known; the saves are allowed.
noStartCombo = fcn_INTERNAL_combo(net1Lists, 'StartRecord', 2);
handAllowed = fcn_INTERNAL_tableAnswers(tables, net1Actions, 'offNominal', fcn_INTERNAL_actualFromCandidate(allPassed(1)), {'ON11'}, noStartCombo, net1Lists);
fcn_INTERNAL_checkHandAllowed(net1Actions, handAllowed, {'commit', 0; 'saveFaceFlips', 1; 'build', 1; 'saveLampFunctions', 1; 'saveLabelEdits:markCovers', 1; 'discard', 1; ...
    'repair:ON11', 1; 'repair:ON01', 0; 'repair', 0}, 'no start record');
% RL21: flips that match no face (ON06) do not lock the flips save that
% clears the finding.
missingCombo = fcn_INTERNAL_combo(net1Lists, 'Flips', 6);
flipsMissing = fcn_INTERNAL_expectedStates(missingCombo, net1Lists, nothingClosed);
handAllowed = fcn_INTERNAL_tableAnswers(tables, net1Actions, 'offNominal', fcn_INTERNAL_actualFromCandidate(flipsMissing(1)), {'ON06'}, missingCombo, net1Lists);
fcn_INTERNAL_checkHandAllowed(net1Actions, handAllowed, {'saveFaceFlips', 1; 'build', 0; 'repair:ON06', 1; 'repair:ON01', 0}, 'flips that match no face');
% (RL51: the same repair with gate 1 stale is refused: it changes step
% 2's own file, and step 2 needs gate 1)
handAllowed = fcn_INTERNAL_tableAnswers(tables, net1Actions, 'offNominal', fcn_INTERNAL_actualFromCandidate(gateOneStale(1)), {'ON06'}, missingCombo, net1Lists);
fcn_INTERNAL_checkHandAllowed(net1Actions, handAllowed, {'repair:ON06', 0; 'saveFaceFlips', 0}, 'flips that match no face, gate 1 stale');
% With class 'error' and no states: discard is allowed (TR12, RL4) and
% nothing that needs a gate is. With no mesh: the import is allowed.
errorCombo = fcn_INTERNAL_combo(net1Lists, 'Damage', 2);
handAllowed = fcn_INTERNAL_tableAnswers(tables, net1Actions, 'error', fcn_INTERNAL_noStates(), {}, errorCombo, net1Lists);
wanted = {'saveLabelEdits:markCovers', 0; 'answerGate:1', 0; 'saveFaceFlips', 0; 'build', 0; 'commit', 0; 'discard', 1; 'importModel', 0};
fcn_INTERNAL_checkHandAllowed(net1Actions, handAllowed, wanted, 'class error');
noMeshState = fcn_INTERNAL_expectedStates(fcn_INTERNAL_noMeshCombo(net1Lists), net1Lists, nothingClosed);
handAllowed = fcn_INTERNAL_tableAnswers(tables, net1Actions, 'nominal', fcn_INTERNAL_actualFromCandidate(noMeshState(1)), {}, fcn_INTERNAL_noMeshCombo(net1Lists), net1Lists);
fcn_INTERNAL_checkHandAllowed(net1Actions, handAllowed, {'importModel', 1; 'saveLabelEdits:markCovers', 0; 'build', 0; 'answerGate:1', 0; 'discard', 1}, 'no mesh');
fprintf(1, 'Self-check of the transitions-table reader: 9 states by hand, %d actions: as written\n', numel(net1Actions));
assert(isempty(findobj('Number',figNum)));

%% TEST case: the three functions exist
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: the three functions exist\n', figNum);
if ~isempty(net1Missing)
    error('CarMesh3D:net1MissingFunction', ['Net 1 cannot run: the function(s) %s do(es) not exist yet in the Functions folder. ' ...
        'The self-checks above ran; the net itself (the %d combinations) did not.'], strjoin(net1Missing, ', '), size(net1Rows, 1));
end
assert(isempty(findobj('Number',figNum)));

%% TEST case: net 1, every combination
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: net 1, every combination (about 12 minutes: %d combinations, 26 calls of the three functions each; progress every 4000)\n', figNum, size(net1Rows, 1));
tally = fcn_INTERNAL_newTally();
stats = fcn_INTERNAL_newStats();
numRows = size(net1Rows, 1);
quickRows = round(linspace(1, numRows, 10));   % (the ten combinations also tried at depth 'quick')
netTimer = tic;
for ithRow = 1:numRows
    numBefore = fcn_INTERNAL_tallyTotal(tally);
    [tally, stats, outcome] = fcn_INTERNAL_runOne(net1Rows(ithRow, :), net1Lists, facts, tables, net1Actions, tally, stats, any(quickRows == ithRow));
    if net1Part(ithRow) == 5
        % (part D, the one combination by hand, said in full)
        fprintf(1, 'Part D, a script and parameters and no mesh: %d mismatch(es). The functions gave: %s\n', fcn_INTERNAL_tallyTotal(tally) - numBefore, outcome);
    end
    if mod(ithRow, 4000) == 0
        fprintf(1, '  %6d of %d combinations, %4.0f s, %d mismatch(es) so far\n', ithRow, numRows, toc(netTimer), fcn_INTERNAL_tallyTotal(tally));
    end
end
fprintf(1, 'Net 1: %d combinations in %.0f s\n', numRows, toc(netTimer));
fcn_INTERNAL_printStats(stats);
numMismatches = fcn_INTERNAL_printTally(tally);
assert(numMismatches == 0, 'Net 1: %d mismatch(es) of %d kind(s) over %d combinations; the kinds, counts and first examples are printed above.', ...
    numMismatches, tally.Count.Count, numRows);
fprintf(1, 'Net 1: no mismatch\n');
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
% (none here: the contract's signatures of the three functions, as the
% net calls them, have no FigNum; each function's own test script covers
% its fast mode)

%% BUG cases
% (none)

%% Fail conditions
if 1==0
    %% The facts are not a structure
    fcn_CarMesh3D_processClassify('not facts', Tables=fcn_CarMesh3D_processSteps());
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

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% THE RULES, written out a second time: one helper per rule
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_ruleR1R2
function words = fcn_INTERNAL_ruleR1R2(check, answer, flagMatch, flagNoFingerprint, flagMesh)
% RULES R1 AND R2: the own state of a gate that has an assessment (gates
% 1 and 2) and is worked out, from its check ('passes', 'fails',
% 'notRun'), its saved answer ('', 'Yes', 'No') and whether the answer's
% fingerprint is the check's fingerprint now. Returns the words the rules
% allow, the literal reading first; one word except where the design does
% not fix it (A2). '' is "no state".
%   R1: "A gate with an assessment is passed only when the automatic
%   check passes and the saved answer is Yes and the answer's fingerprint
%   equals the check's fingerprint now."
%   R2: "The same gate is failed when the answer is No, or the check
%   fails and an answer other than stale exists; stale when the answer's
%   fingerprint differs; else notChecked."
% Read with section 6.3's diagram (failed goes to stale when what the
% answer rested on changed) and row TR02 ("gate 1 passed or failed to
% stale"): an answer whose fingerprint differs is stale, Yes or No.
%   RULING RL28: "an item whose rule reads a fact that is not known gets
%   no state". A check that did not run is such a fact (RL36).
%   RULING RL41: "An answer that carries no fingerprint can never be
%   matched with any check, so it is stale whatever the check did. ...
%   With no mesh at all there is nothing to check, which is known, not
%   unknown: the gate is notChecked."
if ~isempty(answer) && flagNoFingerprint
    words = {'stale'};                            % RL41 (finding ON04)
elseif ~flagMesh
    words = {'notChecked'};                       % RL41
elseif strcmp(check, 'notRun')
    % RULINGS RL36, RL28 AND RL52 (RR7): "A gate that has an answer
    % while its check did not run has no state."
    % RULING RL57: "An unanswered gate 1 whose check did not run: one
    % reading: no state (RL36). notChecked is for a gate that is waiting
    % to be worked out, which gate 1 never is."
    words = {''};
elseif strcmp(check, 'passes') && strcmp(answer, 'Yes') && flagMatch
    words = {'passed'};                           % R1
elseif isempty(answer)
    words = {'notChecked'};                       % R2, "else": no answer
elseif ~flagMatch
    words = {'stale'};                            % R2: the answer's fingerprint differs
elseif strcmp(answer, 'No')
    words = {'failed'};                           % R2: the answer is No
elseif strcmp(check, 'fails')
    words = {'failed'};                           % R2: the check fails and an answer exists
else
    words = {'notChecked'};                       % (not reached: Yes, matching, passing is R1)
end
end % Ends fcn_INTERNAL_ruleR1R2

%% fcn_INTERNAL_ruleR4
function words = fcn_INTERNAL_ruleR4(gateOneWord, stepTwoWord, gateTwo, wordsByR1R2)
% RULE R4, WITH THE RULE OF READING RR4: "Gate 2 is worked out only when
% gate 1 is passed and step 2 is done. When gate 2 is not worked out it
% is notChecked, except that an answer whose fingerprint differs from a
% check that ran is stale." When it is worked out, its word is R1's and
% R2's.
%   RULING RL40: "Whether gate 2 is worked out depends on gate 1 having
%   passed. When gate 1's state is not known, that is not known either,
%   and gate 2 has no state. notChecked is for a gate 1 that is known
%   not to have passed. Not known stays not known down the ladder; it
%   never turns into a word." (The same for a step 2 with no state.)
%   RULING RL55, which narrows RL40: "gate 2 has no state only when
%   step 2 is done AND gate 1's state is not known; when step 2 is known
%   not done it is notChecked (or stale by RR4's exception)". The same
%   reason the other way round: with gate 1 passed and step 2's state
%   not known, whether gate 2 is worked out is not known: no state. With
%   gate 1 known not to have passed, gate 2 is known not to be worked
%   out, whatever step 2 is.
flagOneKnown = ~isempty(gateOneWord);
flagTwoKnown = ~isempty(stepTwoWord);
flagOnePassed = strcmp(gateOneWord, 'passed');
flagTwoDone = strcmp(stepTwoWord, 'done');
if (~flagOneKnown && (flagTwoDone || ~flagTwoKnown)) || (~flagTwoKnown && flagOnePassed)
    words = {''};                                 % RL55 (RL40)
elseif flagOnePassed && flagTwoDone
    words = wordsByR1R2;
elseif strcmp(gateTwo.Check, 'notRun')
    % RULING RL52: "A gate that has an answer while its check did not
    % run ... has no state: whether the answer is stale cannot be told
    % without the check's fingerprint. An unanswered gate that is waiting
    % stays notChecked."
    if isempty(gateTwo.Answer)
        words = {'notChecked'};
    else
        words = {''};
    end
elseif ~isempty(gateTwo.Answer) && ~gateTwo.FlagMatch
    words = {'stale'};
else
    words = {'notChecked'};
end
end % Ends fcn_INTERNAL_ruleR4

%% fcn_INTERNAL_ruleR3
function word = fcn_INTERNAL_ruleR3(stepWord)
% RULE R3, for gates 3, 4 and 5: "A gate with no assessment is implied
% when its step is done." Otherwise it is notChecked (section 6.3:
% implied goes back to notChecked when its step is no longer done).
% RULING RL2: gate 4 stays implied by step 4 being done; it has no
% answer, so nothing of it can go stale.
% RULING RL40: "Not known stays not known down the ladder; it never
% turns into a word": a step with no state leaves its gate with none.
if isempty(stepWord)
    word = '';
elseif strcmp(stepWord, 'done')
    word = 'implied';
else
    word = 'notChecked';
end
end % Ends fcn_INTERNAL_ruleR3

%% fcn_INTERNAL_ruleRL3
function word = fcn_INTERNAL_ruleRL3(stepSixWord, approval)
% RULE R3 FOR GATE 6, WITH RULING RL3: "gate 6 also needs the review
% approved" (R3), and "it also asks that the approval still rests on
% today's fingerprints" (RL3). approval is 'current' (approved, resting
% on today's fingerprints), 'none' or 'notCurrent'.
if strcmp(stepSixWord, 'done') && strcmp(approval, 'current')
    word = 'implied';
else
    word = 'notChecked';
end
end % Ends fcn_INTERNAL_ruleRL3

%% fcn_INTERNAL_ruleR7
function [flagHeld, numPassed] = fcn_INTERNAL_ruleR7(ownWords)
% RULE R7: "Every gate below a gate that is not passed or implied is
% held, and the count 'n of 6 checks passed' stops there." A gate with
% no state (RL28) is not passed. RULING RL18: a held gate keeps its own
% word underneath; held is the flag.
flagHeld = false(1, 6);
numPassed = 0;
flagStopped = false;
for ithGate = 1:6
    if flagStopped
        flagHeld(ithGate) = true;
    elseif any(strcmp(ownWords{ithGate}, {'passed', 'implied'}))
        numPassed = numPassed + 1;
    else
        flagStopped = true;   % this gate is not held itself; every gate below it is
    end
end
end % Ends fcn_INTERNAL_ruleR7

%% fcn_INTERNAL_ruleR5
function flagOpen = fcn_INTERNAL_ruleR5(ownWords, flagHeld, stepWords)
% RULE R5 (one rule, with no exception: D015): "a step is open only when
% every gate before it is passed or implied." Step 1 has no gate before
% it; "saving to the library needs all six gates" (step 7). A held gate
% is not passed (R7, RL18).
%   RULING RL50 (RR6): "FlagOpen is the ladder alone, exactly R5 with
%   RR1 and RR3: every gate before the step passed or implied and not
%   held, and the step able to start." So no finding closes a step, and
%   a step with no state is open when its gates are passed: whether an
%   action may run is allowed's answer alone.
%   RULING RL29 (RR3): "A step that cannot start is never open."
flagGood = ismember(ownWords, {'passed', 'implied'}) & ~flagHeld;
flagOpen = false(1, 7);
for ithStep = 1:7
    flagOpen(ithStep) = all(flagGood(1:ithStep - 1)) && ~strcmp(stepWords{ithStep}, 'cannotStart');
end
end % Ends fcn_INTERNAL_ruleR5

%% fcn_INTERNAL_ruleR6
function [hereKind, hereNumber] = fcn_INTERNAL_ruleR6(stepWords, flagOpen, ownWords, flagHeld, flagMesh)
% RULE R6: "You are here is the first step that is open and not done, or
% the first gate that is not passed, whichever comes first going down."
% Going down: step 1, gate 1, step 2, gate 2, ... step 6, gate 6, step 7.
% "Not passed" is read as "not passed or implied", as R5 and R7 say it.
% When nothing is left, it names nothing ('none': A7).
% RULING RL29: "With no built mesh, you are here is step 0, the import."
hereKind = 'none';
hereNumber = 0;
if ~flagMesh
    hereKind = 'step';
    return
end
for ithRung = 1:7
    if flagOpen(ithRung) && ~strcmp(stepWords{ithRung}, 'done')
        hereKind = 'step';
        hereNumber = ithRung;
        return
    end
    if ithRung <= 6 && (flagHeld(ithRung) || ~any(strcmp(ownWords{ithRung}, {'passed', 'implied'})))
        hereKind = 'gate';
        hereNumber = ithRung;
        return
    end
end
end % Ends fcn_INTERNAL_ruleR6

%% fcn_INTERNAL_ruleR8
function words = fcn_INTERNAL_ruleR8(flips, flagCoversKnown)
% RULE R8, for step 2 (with section 6.3 and rulings CG18, CG26, CG30):
% "Step 2 is outOfDate when the covers' fingerprint (R9) differs from the
% one the flips were saved against." Its file is the face flips (6.2):
% none saved, not done. Saved, and five match no face: outOfDate (the
% repair table's row ON06: next to "Turn faces outward: out of date").
% Saved, and the covers not known now (no readable stage-1 cache): no
% state (RULINGS RL23, RL28). Saved, with a current record of the covers
% they rested on: done when the two are the same, outOfDate when they
% differ. Saved, with no such record, or a record left by older flips
% (CG30: "no record"): the design does not say (A1): done, outOfDate, or
% no state.
%   RULING RL42: with saved flips and no record of what they were saved
%   against: "Done, without reading the covers: with no record there is
%   nothing to compare them with (CG18). The covers being unknown then
%   changes nothing for step 2."
if strcmp(flips, 'none')
    words = {'notDone'};
elseif any(strcmp(flips, {'savedNoRecord', 'savedRecordOld'}))
    words = {'done'};                             % RL42
elseif ~flagCoversKnown
    words = {''};
elseif strcmp(flips, 'savedSomeMissing')
    words = {'outOfDate'};
elseif strcmp(flips, 'savedCoversSame')
    words = {'done'};
else
    words = {'outOfDate'};
end
end % Ends fcn_INTERNAL_ruleR8

%% fcn_INTERNAL_ruleStepThree
function words = fcn_INTERNAL_ruleStepThree(build)
% SECTIONS 6.2 AND 6.3, for step 3, with a mesh: its file is "the built
% mesh and its input record"; it is done when that is saved, and
% outOfDate when "an input's fingerprint changed". A record equal to the
% inputs now: done. A record that differs in any input: outOfDate. No
% record: the design does not say (A4; decision D020 has the record
% written when a working copy is made, and builds no file-time
% fallback): not done by 6.2's words, or done.
if strcmp(build, 'equal')
    words = {'done'};
elseif strcmp(build, 'noRecord')
    % (the lead, on the third pass, with decision D020: a mesh with no
    % build record is taken as built from the inputs as they are: done)
    words = {'done'};
else
    words = {'outOfDate'};
end
end % Ends fcn_INTERNAL_ruleStepThree

%% fcn_INTERNAL_ruleSection63
function word = fcn_INTERNAL_ruleSection63(ithStep, combo, lists)
% SECTIONS 6.2 AND 6.3, for steps 1, 4, 5, 6 and 7, with a mesh: a step
% is done when "its file is saved", and outOfDate when what it rests on
% changed.
%   Step 1, "the mesh exists".
%   Step 4: done when every lamp face has a kind (today's rule, kept:
%       RULING RL12). Nothing makes it outOfDate (row TR16).
%   Step 5, "lamp functions"; outOfDate when the file names a unit the
%       labels do not give, or misses one: a nominal state (RULING RL22).
%   Step 6: done when one review question or more is answered (RULING
%       RL27); RULE R8: "the review is outOfDate only by its answers'
%       fingerprints".
%   Step 7, "nothing uncommitted".
word = 'notDone';
switch ithStep
    case 1
        word = 'done';
    case 4
        if strcmp(lists.Step4{combo(5)}, 'done')
            word = 'done';
        end
    case 5
        if strcmp(lists.Lamps{combo(6)}, 'noFile')
            word = 'notDone';
        elseif combo(10) == 2
            % (no stage-1 cache: the lamp units are read against a
            % labeled mesh that did not fall back, so they are not known
            % here, and the step has no state: RULING RL28)
            word = '';
        elseif strcmp(lists.Lamps{combo(6)}, 'fileAgrees')
            word = 'done';
        else
            word = 'outOfDate';
        end
    case 6
        if strcmp(lists.Review{combo(7)}, 'match')
            word = 'done';
        elseif strcmp(lists.Review{combo(7)}, 'differ')
            word = 'outOfDate';
        end
    case 7
        % ("nothing uncommitted" is the flag workingCopyWithChanges, known
        % false: in a working copy with no file changed, and outside a
        % working copy, where the flag is known false by its definition.
        % Not known: no state (RULING RL28). RULING RL49: step 7 follows
        % its fingerprints, whatever finding the folder has)
        [flagValues, flagKnown] = fcn_INTERNAL_flagValues(combo, lists);
        if ~flagKnown(4)
            word = '';
        elseif ~flagValues(4)
            word = 'done';
        end
end
end % Ends fcn_INTERNAL_ruleSection63

%% fcn_INTERNAL_expectedClass
function [className, codes] = fcn_INTERNAL_expectedClass(combo, lists)
% SECTION 6.8, WITH THE RULINGS: the class and the findings the design
% fixes for a combination; class '' where it does not.
% Error: "a file that exists and cannot be read as its kind"; "the
% parameters file missing while a mesh or edits exist"; an answers file
% with a key that is neither a gate's nor a review question's (ERR04,
% RULING RL27).
% Off-nominal, a row of the repair table:
%   ON01  the stage-1 cache is missing while the built mesh is present
%         (RULING RL22: only missing or unreadable; RL23)
%   ON04  a gate's answer has no fingerprint
%   ON06  saved flips that match no face (seen only with a stage-1 mesh
%         to match them on)
%   ON08  the library changed after the working copy was made, which the
%         start record shows (D023)
%   ON11  a working copy with no start record (RULING RL24)
% Nominal: the rest, with a mesh: lamp units that disagree too (RULING
% RL22: ON07 is withdrawn); and a vehicle with a script, parameters and
% nothing else (the survey: "not built yet; nominal").
% Not fixed: a folder that is neither a working copy nor the library's;
% no mesh together with other saved files.
codes = cell(1, 0);
kind = lists.Kind{combo(9)};
flagMesh = combo(13) == 1;
flagEdits = ~strcmp(lists.Flips{combo(3)}, 'none');
damage = lists.Damage{combo(15)};
% (a flag set against the other facts makes facts no folder can give:
% no class is fixed for them, and by RULING RL45 a folder that fits no
% reading is an error)
if strcmp(kind, 'other') || strcmp(kind, 'setAside') || any(combo(17:24) ~= 1)
    className = '';
    return
end
if strcmp(damage, 'answersUnreadable') || strcmp(damage, 'unknownAnswerKey')
    className = 'error';
    return
end
if strcmp(damage, 'parametersMissing')
    if flagMesh || flagEdits
        className = 'error';
    else
        className = '';
    end
    return
end
if ~flagMesh
    if isequal(combo, fcn_INTERNAL_noMeshCombo(lists))
        className = 'nominal';
    else
        className = '';
    end
    return
end
if combo(10) == 2
    codes{end+1} = 'ON01';
end
if combo(16) == 2 && ~isempty(lists.Gate(combo(1)).Answer)
    codes{end+1} = 'ON04';
end
if strcmp(lists.Flips{combo(3)}, 'savedSomeMissing') && combo(10) == 1
    codes{end+1} = 'ON06';
end
% (ON10, RULING RL48: the script is known not to replay flips, and is not
% from a body style: "whether or not flips are saved")
if strcmp(lists.Script{combo(25)}, 'doesNotReplay')
    codes{end+1} = 'ON10';
end
if strcmp(kind, 'working')
    if combo(12) == 2
        codes{end+1} = 'ON11';
    elseif combo(11) == 2
        codes{end+1} = 'ON08';
    end
end
if isempty(codes)
    className = 'nominal';
else
    className = 'offNominal';
end
end % Ends fcn_INTERNAL_expectedClass

%% fcn_INTERNAL_touchedSteps
function steps = fcn_INTERNAL_touchedSteps(code, tables)
% The steps a finding touches (the header of fcn_CarMesh3D_processSteps,
% RR5 c): its row's Steps, and by StepsFrom also the steps of the file
% or gate its evidence names. In this net: ON08's evidence names the
% labels (the library's label edits are the file that changed), and
% ON04's names gate 1.
row = tables.Repairs(strcmp({tables.Repairs.Code}, code));
steps = zeros(1, 0);
if isempty(row)
    return
end
steps = row.Steps;
if strcmp(row.StepsFrom, 'file') && strcmp(code, 'ON08')
    for ithStep = 1:numel(tables.Steps)
        if any(strcmp(tables.Steps(ithStep).Files, 'Labels'))
            steps(end+1) = tables.Steps(ithStep).Number; %#ok<AGROW>
        end
    end
elseif strcmp(row.StepsFrom, 'gate') && strcmp(code, 'ON04')
    steps(end+1) = tables.Gates(1).Step;
end
steps = unique(steps);
end % Ends fcn_INTERNAL_touchedSteps

%% fcn_INTERNAL_closedSteps
function flagClosed = fcn_INTERNAL_closedSteps(codes, tables)
% RULING RL21, as the lead put it to the case builder: "A finding closes
% a step only when its row has FlagNeedsRepair true and the step's own
% action is not the finding's ClearedBy." The step's own action: the
% save or the build that is the step (step 6: the save of the review's
% answers; step 7: the commit).
ownAction = {'saveLabelEdits', 'saveFaceFlips', 'build', 'saveLabelEdits', 'saveLampFunctions', 'saveReviewAnswers', 'commit'};
flagClosed = false(1, 7);
for ithCode = 1:numel(codes)
    row = tables.Repairs(strcmp({tables.Repairs.Code}, codes{ithCode}));
    if isempty(row) || ~row.FlagNeedsRepair
        continue
    end
    touched = fcn_INTERNAL_touchedSteps(codes{ithCode}, tables);
    touched = touched(touched >= 1 & touched <= 7);
    for ithStep = touched
        if ~strcmp(ownAction{ithStep}, row.ClearedBy)
            flagClosed(ithStep) = true;
        end
    end
end
end % Ends fcn_INTERNAL_closedSteps

%% fcn_INTERNAL_expectedStates
function candidates = fcn_INTERNAL_expectedStates(combo, lists, ~)
% The state the rules give a combination: one candidate, or two in the
% one place where the rulings allow two readings (A2: an unanswered gate
% 1 whose check did not run); each is a whole state, worked out by the
% rule helpers above and nothing else. (The third input is not used
% since ruling RL50: no finding closes a step.)
gateOne = lists.Gate(combo(1));
gateTwo = lists.Gate(combo(2));
flagMesh = combo(13) == 1;
flagCoversKnown = combo(10) == 1 && flagMesh;
% (ON04: an answer with no fingerprint does not match its check)
if combo(16) == 2
    gateOne.FlagMatch = false;
end
emptyOne = struct('Own', {cell(1, 6)}, 'Held', false(1, 6), 'Steps', {cell(1, 7)}, 'Open', false(1, 7), 'NumPassed', 0, ...
    'HereKind', '', 'HereNumber', 0, 'Choices', {cell(1, 0)});
candidates = emptyOne(1, []);
if flagMesh && ~flagCoversKnown
    % RULINGS RL23 AND RL36: with no readable stage-1 cache neither
    % check could be given the mesh it is about: neither has run
    gateOne.Check = 'notRun';
    gateTwo.Check = 'notRun';
end
wordsGateOne = fcn_INTERNAL_ruleR1R2(gateOne.Check, gateOne.Answer, gateOne.FlagMatch, combo(16) == 2, flagMesh);
wordsGateTwoByR1R2 = fcn_INTERNAL_ruleR1R2(gateTwo.Check, gateTwo.Answer, gateTwo.FlagMatch, false, flagMesh);
if flagMesh
    wordsStepTwo = fcn_INTERNAL_ruleR8(lists.Flips{combo(3)}, flagCoversKnown);
    % RULING RL48: "When the script is known not to replay flips, step 2
    % cannot start"; and with the script's facts not known, step 2 has no
    % state (RL28)
    if strcmp(lists.Script{combo(25)}, 'doesNotReplay')
        wordsStepTwo = {'cannotStart'};
    elseif strcmp(lists.Script{combo(25)}, 'notKnown')
        wordsStepTwo = {''};
    end
    wordsStepThree = fcn_INTERNAL_ruleStepThree(lists.Build{combo(4)});
    stepWords = cell(1, 7);
    for ithStep = [1 4 5 6 7]
        stepWords{ithStep} = fcn_INTERNAL_ruleSection63(ithStep, combo, lists);
    end
else
    % RULING RL29: "With no built mesh ... steps 1 to 7 cannot start"
    wordsStepTwo = {'cannotStart'};
    wordsStepThree = {'cannotStart'};
    stepWords = repmat({'cannotStart'}, 1, 7);
end
for ithOne = 1:numel(wordsGateOne)
    for ithTwo = 1:numel(wordsStepTwo)
        for ithThree = 1:numel(wordsStepThree)
            wordsGateTwo = fcn_INTERNAL_ruleR4(wordsGateOne{ithOne}, wordsStepTwo{ithTwo}, gateTwo, wordsGateTwoByR1R2);
            for ithGateTwo = 1:numel(wordsGateTwo)
                one = emptyOne;
                one.Steps = stepWords;
                one.Steps{2} = wordsStepTwo{ithTwo};
                one.Steps{3} = wordsStepThree{ithThree};
                one.Own{1} = wordsGateOne{ithOne};
                one.Own{2} = wordsGateTwo{ithGateTwo};
                one.Own{3} = fcn_INTERNAL_ruleR3(one.Steps{3});
                one.Own{4} = fcn_INTERNAL_ruleR3(one.Steps{4});
                one.Own{5} = fcn_INTERNAL_ruleR3(one.Steps{5});
                one.Own{6} = fcn_INTERNAL_ruleRL3(one.Steps{6}, lists.Approval{combo(8)});
                [one.Held, one.NumPassed] = fcn_INTERNAL_ruleR7(one.Own);
                one.Open = fcn_INTERNAL_ruleR5(one.Own, one.Held, one.Steps);
                [one.HereKind, one.HereNumber] = fcn_INTERNAL_ruleR6(one.Steps, one.Open, one.Own, one.Held, flagMesh);
                % (which reading this candidate is, for the counts)
                if numel(wordsGateOne) > 1
                    one.Choices{end+1} = ['A2 gate 1, check not run, no answer: ' fcn_INTERNAL_wordOrNone(one.Own{1})];
                end
                if numel(wordsStepTwo) > 1
                    one.Choices{end+1} = ['A1 step 2, flips with no current record: ' fcn_INTERNAL_wordOrNone(one.Steps{2})];
                end
                if numel(wordsStepThree) > 1
                    one.Choices{end+1} = ['A4 step 3, a mesh and no build record: ' one.Steps{3}];
                end
                if numel(wordsGateTwo) > 1
                    one.Choices{end+1} = ['gate 2: ' fcn_INTERNAL_wordOrNone(one.Own{2})];
                end
                candidates(end+1) = one; %#ok<AGROW>
            end
        end
    end
end
end % Ends fcn_INTERNAL_expectedStates

%% fcn_INTERNAL_wordOrNone
function text = fcn_INTERNAL_wordOrNone(word)
% A state word, or "no state" for the empty one
if isempty(word)
    text = 'no state';
else
    text = word;
end
end % Ends fcn_INTERNAL_wordOrNone

%% fcn_INTERNAL_compare
function differences = fcn_INTERNAL_compare(candidate, actual, flagSkipStepSeven)
% What differs between one expected state and the state decide gave: a
% list of {kind, text}, the kind naming the rule. A held gate keeps its
% own word (RL18). A step that is not done may be 'notDone', or
% 'cannotStart' and then not open (A5).
differences = cell(0, 2);
gateRules = {'R1/R2: gate 1''s State', 'R1/R2/R4 (RR4): gate 2''s State', 'R3: gate 3''s State', 'R3 with RL2: gate 4''s State', ...
    'R3: gate 5''s State', 'R3 with RL3: gate 6''s State'};
stepRules = {'6.3: step 1''s State', 'R8: step 2''s State', '6.3 (build record): step 3''s State', '6.3 (RL12): step 4''s State', ...
    '6.3 (RL22): step 5''s State', 'R8 (RL27): step 6''s State', '6.3: step 7''s State'};
for ithGate = 1:6
    if actual.GateHeld(ithGate) ~= candidate.Held(ithGate)
        differences(end+1, :) = {'R7: a gate''s FlagHeld', sprintf('gate %d FlagHeld: expected %d, got %d', ithGate, candidate.Held(ithGate), actual.GateHeld(ithGate))}; %#ok<AGROW>
    end
    flagWordFits = strcmp(actual.GateWord{ithGate}, candidate.Own{ithGate});
    if ~flagWordFits
        differences(end+1, :) = {gateRules{ithGate}, sprintf('gate %d State: expected %s, got %s', ithGate, fcn_INTERNAL_wordOrNone(candidate.Own{ithGate}), ...
            fcn_INTERNAL_wordOrNone(actual.GateWord{ithGate}))}; %#ok<AGROW>
    end
end
for ithStep = 1:7
    if ithStep == 7 && flagSkipStepSeven
        continue
    end
    wanted = candidate.Steps{ithStep};
    wantedOpen = candidate.Open(ithStep);
    % (one word is expected: 'cannotStart' only where a ruling says so:
    % every step with no built mesh (RL29), step 2 when the script is
    % known not to replay flips (RL48); else a step that is not done is
    % 'notDone')
    flagWordFits = strcmp(actual.StepWord{ithStep}, wanted);
    if ~flagWordFits
        differences(end+1, :) = {stepRules{ithStep}, sprintf('step %d State: expected %s, got %s', ithStep, fcn_INTERNAL_wordOrNone(wanted), ...
            fcn_INTERNAL_wordOrNone(actual.StepWord{ithStep}))}; %#ok<AGROW>
    end
    if actual.StepOpen(ithStep) ~= wantedOpen
        differences(end+1, :) = {'R5 with RL21, RL28, RL29: a step''s FlagOpen', sprintf('step %d FlagOpen: expected %d, got %d', ithStep, wantedOpen, actual.StepOpen(ithStep))}; %#ok<AGROW>
    end
end
if ~isequal(actual.NumPassed, candidate.NumPassed)
    differences(end+1, :) = {'R7: NumPassed', sprintf('NumPassed: expected %d, got %s', candidate.NumPassed, mat2str(actual.NumPassed))};
end
flagHereFixed = ~strcmp(candidate.HereKind, 'none') && ~(flagSkipStepSeven && strcmp(candidate.HereKind, 'step') && candidate.HereNumber == 7);
if flagHereFixed
    if ~strcmp(actual.HereKind, candidate.HereKind) || ~isequal(actual.HereNumber, candidate.HereNumber)
        differences(end+1, :) = {'R6 (RL29): YouAreHere', sprintf('YouAreHere: expected %s %d, got %s %s (as given: %s)', candidate.HereKind, candidate.HereNumber, ...
            actual.HereKind, mat2str(actual.HereNumber), actual.HereText)};
    end
end
end % Ends fcn_INTERNAL_compare

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% THE TRANSITIONS TABLE, read by its rule RR5
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_actions
function actions = fcn_INTERNAL_actions(tables)
% The fixed list of actions the net asks about: every ActionKey, with
% saveLabelEdits in its two modes and with no mode (RL20), and answerGate
% for the two gates that have a check and two that have none (RL26). For
% each, the transition rows that speak of it (found once, for speed).
list = {
    'makeWorkingCopy',   [], ''
    'saveLabelEdits',    [], 'markCovers'
    'saveLabelEdits',    [], 'nameLamps'
    'saveLabelEdits',    [], ''
    'answerGate',        1,  ''
    'answerGate',        2,  ''
    'answerGate',        3,  ''
    'answerGate',        6,  ''
    'saveFaceFlips',     [], ''
    'build',             [], ''
    'saveLampFunctions', [], ''
    'saveReviewAnswers', [], ''
    'approveReview',     [], ''
    'commit',            [], ''
    'discard',           [], ''
    'repair',            [], ''
    'repair',            'ON01', ''
    'repair',            'ON11', ''
    'repair',            'ON06', ''
    'repair',            'ON02', ''
    'setAside',          [], ''
    'resume',            [], ''
    'importModel',       [], ''
    };
% (a repair is asked about with no finding handed in; with finding ON01
% and with ON11 handed in; and with ON02, which is never a finding of
% the state: its notice of the health check is handed in with it: RL25)
actions = struct('Key', list(:, 1)', 'Target', list(:, 2)', 'Mode', list(:, 3)', 'Label', '', 'Rows', [], 'FlagNotice', false);
transitions = tables.Transitions;
for ithAction = 1:numel(actions)
    key = actions(ithAction).Key;
    label = key;
    if ischar(actions(ithAction).Target)
        label = [key ':' actions(ithAction).Target];
        if strcmp(actions(ithAction).Target, 'ON02')
            actions(ithAction).FlagNotice = true;
            label = [label ' (its notice handed in)']; %#ok<AGROW>
        end
    elseif ~isempty(actions(ithAction).Target)
        label = sprintf('%s:%d', key, actions(ithAction).Target);
    elseif ~isempty(actions(ithAction).Mode)
        label = [key ':' actions(ithAction).Mode];
    elseif strcmp(key, 'saveLabelEdits')
        label = [key ':(no mode)'];
    end
    actions(ithAction).Label = label;
    rowsOfAction = zeros(1, 0);
    for ithRow = 1:numel(transitions)
        row = transitions(ithRow);
        % (RR5 a: the rows with Table 'transition' whose ActionKeys hold the key)
        if strcmp(row.Table, 'transition') && any(strcmp(row.ActionKeys, key))
            rowsOfAction(end+1) = ithRow; %#ok<AGROW>
        end
    end
    actions(ithAction).Rows = rowsOfAction;
end
end % Ends fcn_INTERNAL_actions

%% fcn_INTERNAL_tableAnswers
function [answers, flagReadable] = fcn_INTERNAL_tableAnswers(tables, actions, className, actual, findingCodes, combo, lists)
% For each action of the list: is it allowed, by the transitions table
% read as the header of fcn_CarMesh3D_processSteps says (RR5, a to f)?
% The flags are the facts' own (fcn_INTERNAL_flagValues); the findings
% are the codes classify gave. flagReadable is false for an action whose
% rows name a flag word this net does not know.
answers = false(1, numel(actions));
flagReadable = true(1, numel(actions));
transitions = tables.Transitions;
flags = fcn_INTERNAL_flagsForTable(combo, lists);
% (RR1, RL18: a held gate never satisfies "passed" or "passed or implied")
gateIs = struct();
gateIs.Passed = strcmp(actual.GateWord, 'passed') & ~actual.GateHeld;
gateIs.PassedOrImplied = (strcmp(actual.GateWord, 'passed') | strcmp(actual.GateWord, 'implied')) & ~actual.GateHeld;
% (RR5 c: the steps each finding locks, and the action it never locks)
lockSteps = cell(1, numel(findingCodes));
lockClearedBy = cell(1, numel(findingCodes));
for ithCode = 1:numel(findingCodes)
    repairRow = tables.Repairs(strcmp({tables.Repairs.Code}, findingCodes{ithCode}));
    lockSteps{ithCode} = zeros(1, 0);
    lockClearedBy{ithCode} = '';
    if ~isempty(repairRow) && repairRow.FlagNeedsRepair
        lockSteps{ithCode} = fcn_INTERNAL_touchedSteps(findingCodes{ithCode}, tables);
        lockClearedBy{ithCode} = repairRow.ClearedBy;
    end
end
for ithAction = 1:numel(actions)
    action = actions(ithAction);
    % ('findingPresent': "the finding the caller hands the repair is
    % among the state's findings, or is a notice of the health check
    % handed in with it (ON02)")
    % RR5 c, THE REPAIR ACTION: "judged for the one finding the caller
    % hands it, by that finding's row of Repairs": the finding is present
    % only when the state holds it, a notice counting only for a row
    % with FoundBy 'health' (RL44); the row must have a RepairKey; and
    % with FlagNeedsStepGates, every step in the row's Steps must be
    % open for its own save: every gate of its OpenWhenGates passed or
    % implied and not held (RL51).
    flags.findingPresent = false;
    flagRepairRefused = false;
    if strcmp(action.Key, 'repair')
        flagRepairRefused = true;
        if ischar(action.Target)
            repairRow = tables.Repairs(strcmp({tables.Repairs.Code}, action.Target));
            if isscalar(repairRow)
                flags.findingPresent = any(strcmp(findingCodes, action.Target)) || (action.FlagNotice && strcmp(repairRow.FoundBy, 'health'));
                flagGatesOk = true;
                if repairRow.FlagNeedsStepGates
                    for ithStep = repairRow.Steps
                        flagGatesOk = flagGatesOk && all(gateIs.PassedOrImplied(tables.Steps([tables.Steps.Number] == ithStep).OpenWhenGates));
                    end
                end
                % RULING RL67 (2026-12-28): "the stage-1 cache cannot be
                % made alone before P7 ... ON01 is a finding with no
                % repair that can run: the repair row stays, allowed
                % refuses it". Stated here by the finding's code, not
                % read from the tables.
                flagNotBuiltYet = strcmp(action.Target, 'ON01');
                flagRepairRefused = ~(flags.findingPresent && ~isempty(repairRow.RepairKey) && flagGatesOk && ~flagNotBuiltYet);
            end
        end
    end
    if flagRepairRefused
        continue
    end
    for ithRow = action.Rows
        row = transitions(ithRow);
        % RR5 b: the folder's class must be in the row's Classes
        if ~any(strcmp(row.Classes, className))
            continue
        end
        % RR5 d: the alternatives whose ActionKey is '' or the action's
        flagTaken = false(1, numel(row.When));
        for ithAlternative = 1:numel(row.When)
            flagTaken(ithAlternative) = isempty(row.When(ithAlternative).ActionKey) || strcmp(row.When(ithAlternative).ActionKey, action.Key);
        end
        taken = row.When(flagTaken);
        % RR5 d, RL20: if any has a Mode, the caller must name one, and
        % only the alternative with that Mode is used
        if ~isempty(taken) && any(~cellfun(@isempty, {taken.Mode}))
            if isempty(action.Mode)
                continue
            end
            taken = taken(strcmp({taken.Mode}, action.Mode));
        end
        for ithAlternative = 1:numel(taken)
            alternative = taken(ithAlternative);
            [flagHolds, flagKnown] = fcn_INTERNAL_alternativeHolds(alternative, action, actual, gateIs, flags, tables);
            if ~flagKnown
                flagReadable(ithAction) = false;
            end
            if ~flagHolds
                continue
            end
            % RR5 c, RL21: a finding locks the actions on the steps it
            % touches, never its own ClearedBy action, nor 'repair'
            stepsOfAction = row.Steps;
            if strcmp(action.Key, 'answerGate')
                stepsOfAction = tables.Gates(action.Target).Step;
            elseif ~isempty(alternative.Step)
                stepsOfAction = alternative.Step;
            end
            flagLocked = false;
            % RR5 c (RL48, RR7): "An action on a step whose state is
            % 'cannotStart' is refused, as is one on a step or gate with
            % no state", the answering of a gate with no state included
            ladderSteps = stepsOfAction(stepsOfAction >= 1 & stepsOfAction <= 7);
            if any(strcmp(actual.StepWord(ladderSteps), 'cannotStart')) || any(cellfun(@isempty, actual.StepWord(ladderSteps)))
                flagLocked = true;
            end
            if strcmp(action.Key, 'answerGate') && isempty(actual.GateWord{action.Target})
                flagLocked = true;
            end
            if ~strcmp(action.Key, 'repair')
                for ithCode = 1:numel(findingCodes)
                    if ~strcmp(lockClearedBy{ithCode}, action.Key) && any(ismember(stepsOfAction, lockSteps{ithCode}))
                        flagLocked = true;
                    end
                end
            end
            if ~flagLocked
                answers(ithAction) = true;   % RR5 f: allowed by one row is allowed
            end
        end
    end
end
end % Ends fcn_INTERNAL_tableAnswers

%% fcn_INTERNAL_alternativeHolds
function [flagHolds, flagKnown] = fcn_INTERNAL_alternativeHolds(alternative, action, actual, gateIs, flags, tables)
% One alternative of a row's "allowed when": ALL its conditions hold.
% What is not named asks nothing. gateIs says which gates are passed, and
% which are passed or implied; a held gate is neither (RR1), and a gate
% or step with no state satisfies nothing (RL28). A flag that is not
% known (empty) is refused (RR5 e, RL19).
flagKnown = true;
flagHolds = true;
if alternative.FlagAlways
    return
end
if ~all(gateIs.Passed(alternative.GatesPassed)) || ~all(gateIs.PassedOrImplied(alternative.GatesPassedOrImplied))
    flagHolds = false;
end
if alternative.FlagTargetGateNotHeld && (isempty(action.Target) || actual.GateHeld(action.Target))
    flagHolds = false;
end
if alternative.FlagTargetStepDone && (isempty(action.Target) || ~strcmp(actual.StepWord{tables.Gates(action.Target).Step}, 'done'))
    flagHolds = false;
end
% (RL26: only a gate with an automatic check can be answered)
if alternative.FlagTargetGateAutomatic && (isempty(action.Target) || ~strcmp(tables.Gates(action.Target).Check, 'automatic'))
    flagHolds = false;
end
if ~all(strcmp(actual.StepWord(alternative.StepsDone), 'done'))
    flagHolds = false;
end
for ithFlag = 1:numel(alternative.Flags)
    name = alternative.Flags{ithFlag};
    if ~isfield(flags, name)
        flagKnown = false;
        flagHolds = false;
    elseif isempty(flags.(name)) || ~flags.(name)
        flagHolds = false;
    end
end
end % Ends fcn_INTERNAL_alternativeHolds

%% fcn_INTERNAL_flagValues
function [values, known] = fcn_INTERNAL_flagValues(combo, lists)
% The seven flags of facts.Flags for a combination, in the order of
% lists.FlagWords: each flag's value and whether it is known. First as
% the other facts give them (the header of fcn_CarMesh3D_processGather,
% "Flags"), then as facts 17 to 23 change them: 2, known with the other
% value (a flag that was not known: known true); 3, not known.
kind = lists.Kind{combo(9)};
flagWorking = strcmp(kind, 'working');
flagLibrary = strcmp(kind, 'library');
flagMesh = combo(13) == 1;
% (importInputsExist, RULING RL53: the script and the parameters file
% are both there and readable; here only the parameters file can be
% missing)
flagInputs = ~strcmp(lists.Damage{combo(15)}, 'parametersMissing');
%         inLibrary    isWorkingCopy  noWorkingCopy  withChanges                  meshExists  noMesh     libraryUnchanged  importInputsExist
values = [flagLibrary, flagWorking,   flagLibrary,   flagWorking && combo(14) == 1, flagMesh,   ~flagMesh, false,            flagInputs];
known  = [true,        true,          ~strcmp(kind, 'other'), true,               true,       true,      false,            true];
% (a set-aside folder: "inLibrary and isWorkingCopy are known (both
% false); the other six are not known")
if strcmp(kind, 'setAside')
    values = false(1, 8);
    known = [true, true, false, false, false, false, false, false];
end
% (libraryUnchanged, RULING RL24: true only when the comparison with the
% start record was made and found no change; false when it found one;
% not known with no start record, and outside a working copy)
if flagWorking && combo(12) == 1
    known(7) = true;
    values(7) = combo(11) == 1;
end
for ithFlag = 1:8
    switch combo(16 + ithFlag)
        case 2
            if known(ithFlag)
                values(ithFlag) = ~values(ithFlag);
            else
                known(ithFlag) = true;
                values(ithFlag) = true;
            end
        case 3
            known(ithFlag) = false;
            values(ithFlag) = false;
    end
end
end % Ends fcn_INTERNAL_flagValues

%% fcn_INTERNAL_flagsForTable
function flags = fcn_INTERNAL_flagsForTable(combo, lists)
% The flag words of the transitions table (RR5 e), for a combination:
% true, false, or empty for "not known". 'findingPresent' is false: the
% net hands the repair no finding.
[values, known] = fcn_INTERNAL_flagValues(combo, lists);
flags = struct();
for ithFlag = 1:numel(lists.FlagWords)
    if known(ithFlag)
        flags.(lists.FlagWords{ithFlag}) = values(ithFlag);
    else
        flags.(lists.FlagWords{ithFlag}) = [];
    end
end
flags.findingPresent = false;
end % Ends fcn_INTERNAL_flagsForTable

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% THE FACTS, made by hand
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_lists
function lists = fcn_INTERNAL_lists()
% The twenty-three facts the net varies and their values, the nominal
% value first (see the header). A combination is a row of indices.
lists = struct();
lists.Names = {'Gate1', 'Gate2', 'Flips', 'Build', 'Step4', 'Lamps', 'Review', 'Approval', 'Kind', 'Stage1', 'LibraryChanged', 'StartRecord', 'Mesh', 'Changed', ...
    'Damage', 'Gate1AnswerFp', 'FlagInLibrary', 'FlagIsWorkingCopy', 'FlagNoWorkingCopy', 'FlagWorkingCopyWithChanges', 'FlagMeshExists', 'FlagNoMesh', 'FlagLibraryUnchanged', ...
    'FlagImportInputsExist', 'Script'};
lists.Script = {'replays', 'doesNotReplay', 'notKnown'};
checks  = {'passes', 'passes', 'passes', 'passes', 'fails', 'fails', 'fails', 'fails', 'passes', 'fails', 'notRun', 'notRun', 'notRun'};
answers = {'Yes',    'Yes',    'No',     'No',     'Yes',   'Yes',   'No',    'No',    '',       '',      '',       'Yes',    'No'};
matches = {true,     false,    true,     false,    true,    false,   true,    false,   false,    false,   false,    false,    false};
lists.Gate = struct('Check', checks, 'Answer', answers, 'FlagMatch', matches);
lists.Flips = {'savedCoversSame', 'savedCoversChanged', 'none', 'savedNoRecord', 'savedRecordOld', 'savedSomeMissing'};
lists.Build = {'equal', 'noRecord', 'differsLabels', 'differsFlips', 'differsScript', 'differsParameters', 'differsRawMesh'};
lists.Step4 = {'done', 'notDone'};
lists.Lamps = {'fileAgrees', 'noFile', 'fileDisagrees'};
lists.Review = {'match', 'none', 'differ'};
lists.Approval = {'current', 'none', 'notCurrent'};
lists.Kind = {'working', 'library', 'other', 'setAside'};
lists.Damage = {'none', 'answersUnreadable', 'parametersMissing', 'unknownAnswerKey'};
lists.FlagWords = {'inLibrary', 'isWorkingCopy', 'noWorkingCopy', 'workingCopyWithChanges', 'meshExists', 'noMesh', 'libraryUnchanged', 'importInputsExist'};
lists.FlagValues = {'asFacts', 'other', 'notKnown'};
%            G1 G2 Fl Bu S4 La Re Ap Ki St Li SR Me Ch Da Fp  the eight flags  Sc
lists.Sizes = [13 13 6  7  2  3  3  3  4  2  2  2  2  2  4  2  3 3 3 3 3 3 3 3  3];
lists.FullSizes = [11 11 3 3 2 2 3 3];   % (part A: the first values of the first eight facts)
end % Ends fcn_INTERNAL_lists

%% fcn_INTERNAL_combo
function combo = fcn_INTERNAL_combo(lists, varargin)
% The nominal combination (every fact at its first value), with the facts
% named in Name, index pairs set to another value
combo = ones(1, numel(lists.Sizes));
for ithPair = 1:2:numel(varargin)
    ithFact = find(strcmp(lists.Names, varargin{ithPair}));
    assert(isscalar(ithFact), 'No fact named %s.', varargin{ithPair});
    combo(ithFact) = varargin{ithPair + 1};
end
end % Ends fcn_INTERNAL_combo

%% fcn_INTERNAL_noMeshCombo
function combo = fcn_INTERNAL_noMeshCombo(lists)
% Part D: a working copy of a vehicle with a script and parameters and no
% mesh, nothing else saved, nothing to commit; it has a start record
combo = fcn_INTERNAL_combo(lists, 'Gate1', 11, 'Gate2', 11, 'Flips', 3, 'Build', 2, 'Step4', 2, 'Lamps', 2, 'Review', 2, 'Approval', 2, ...
    'Stage1', 2, 'Mesh', 2, 'Changed', 2);
end % Ends fcn_INTERNAL_noMeshCombo

%% fcn_INTERNAL_allRows
function [rows, part] = fcn_INTERNAL_allRows(lists)
% Every combination of the net, one per row, and the part (1 to 5, for A,
% A2, B, C, D of the header) each belongs to
sizes = lists.Sizes;
numFacts = numel(sizes);
% Part A: the full product of the first values of the first eight facts
numFull = prod(lists.FullSizes);
subscripts = cell(1, numel(lists.FullSizes));
[subscripts{:}] = ind2sub(lists.FullSizes, (1:numFull)');
rowsA = ones(numFull, numFacts);
rowsA(:, 1:numel(lists.FullSizes)) = [subscripts{:}];
% Part A2: the library's copy, the same full product as part A
librarySizes = lists.FullSizes;
numLibrary = prod(librarySizes);
subscripts = cell(1, numel(librarySizes));
[subscripts{:}] = ind2sub(librarySizes, (1:numLibrary)');
rowsA2 = ones(numLibrary, numFacts);
rowsA2(:, 1:numel(librarySizes)) = [subscripts{:}];
rowsA2(:, strcmp(lists.Names, 'Kind')) = 2;
% Part B: every two facts crossed, the rest nominal
blocks = cell(numFacts, numFacts);
for ithFact = 1:numFacts - 1
    for jthFact = ithFact + 1:numFacts
        [valuesI, valuesJ] = ndgrid(1:sizes(ithFact), 1:sizes(jthFact));
        block = ones(numel(valuesI), numFacts);
        block(:, ithFact) = valuesI(:);
        block(:, jthFact) = valuesJ(:);
        blocks{ithFact, jthFact} = block;
    end
end
rowsB = vertcat(blocks{:});
% Part C: a pairwise cover with the facts mixed
rowsC = fcn_INTERNAL_pairwiseRows(sizes);
% Part D: by hand
rowsD = fcn_INTERNAL_noMeshCombo(lists);
rows = [rowsA; rowsA2; rowsB; rowsC; rowsD];
part = [ones(size(rowsA, 1), 1); 2 * ones(size(rowsA2, 1), 1); 3 * ones(size(rowsB, 1), 1); 4 * ones(size(rowsC, 1), 1); 5 * ones(size(rowsD, 1), 1)];
end % Ends fcn_INTERNAL_allRows

%% fcn_INTERNAL_pairwiseRows
function rows = fcn_INTERNAL_pairwiseRows(sizes)
% A list of combinations in which every pair of values of every two
% facts occurs at least once. Greedy, and the same list on every run (no
% random number): each new row starts from the first pair not yet
% covered, and every other fact takes the value that covers the most
% pairs not yet covered with the facts already set (the lowest value on
% a tie).
numFacts = numel(sizes);
uncovered = cell(numFacts, numFacts);
numLeft = 0;
for ithFact = 1:numFacts - 1
    for jthFact = ithFact + 1:numFacts
        uncovered{ithFact, jthFact} = true(sizes(ithFact), sizes(jthFact));
        numLeft = numLeft + sizes(ithFact) * sizes(jthFact);
    end
end
rows = zeros(0, numFacts);
while numLeft > 0
    row = zeros(1, numFacts);
    % (the first pair not yet covered)
    flagSeeded = false;
    for ithFact = 1:numFacts - 1
        for jthFact = ithFact + 1:numFacts
            [valueI, valueJ] = find(uncovered{ithFact, jthFact}, 1);
            if ~isempty(valueI)
                row(ithFact) = valueI;
                row(jthFact) = valueJ;
                flagSeeded = true;
                break
            end
        end
        if flagSeeded
            break
        end
    end
    % (every other fact: the value that covers the most)
    for ithFact = find(row == 0)
        bestValue = 1;
        bestGain = -1;
        factsSet = find(row > 0);
        for value = 1:sizes(ithFact)
            gain = 0;
            for jthFact = factsSet
                if jthFact < ithFact
                    gain = gain + uncovered{jthFact, ithFact}(row(jthFact), value);
                else
                    gain = gain + uncovered{ithFact, jthFact}(value, row(jthFact));
                end
            end
            if gain > bestGain
                bestGain = gain;
                bestValue = value;
            end
        end
        row(ithFact) = bestValue;
    end
    % (mark what this row covers)
    for ithFact = 1:numFacts - 1
        for jthFact = ithFact + 1:numFacts
            if uncovered{ithFact, jthFact}(row(ithFact), row(jthFact))
                uncovered{ithFact, jthFact}(row(ithFact), row(jthFact)) = false;
                numLeft = numLeft - 1;
            end
        end
    end
    rows(end+1, :) = row; %#ok<AGROW>
end
end % Ends fcn_INTERNAL_pairwiseRows

%% fcn_INTERNAL_countMissingPairs
function numMissing = fcn_INTERNAL_countMissingPairs(rows, sizes)
% How many pairs of values of two facts occur in no row (counted
% directly, not by the function that made the rows)
numMissing = 0;
numFacts = numel(sizes);
for ithFact = 1:numFacts - 1
    for jthFact = ithFact + 1:numFacts
        seen = false(sizes(ithFact), sizes(jthFact));
        seen(sub2ind(size(seen), rows(:, ithFact), rows(:, jthFact))) = true;
        numMissing = numMissing + nnz(~seen);
    end
end
end % Ends fcn_INTERNAL_countMissingPairs

%% fcn_INTERNAL_nominalFacts
function facts = fcn_INTERNAL_nominalFacts()
% One complete facts structure, made by hand: every field the header of
% fcn_CarMesh3D_processGather lists, in its order, with the values a
% healthy working copy would give at depth 'full' when everything is
% done and every gate is passed. No folder exists behind it: the
% fingerprints are made-up text, and the folder's name is only a name.
vehicleID = '2026_Net1_MadeUp_Vehicle';
fileNames = {'Script', 'Parameters', 'RawMesh', 'LabelEdits', 'FaceFlips', 'LampFunctions', 'LampSources', 'Mesh', 'Levels', 'Outline', 'Journal', 'Answers', 'BuildRecord', 'Stage1'};
checkedWords = {'opens', 'variables', 'variables', 'variables', 'content', 'header', 'header', 'variables', 'variables', 'variables', 'header', 'variables', 'variables', 'variables'};
watched = {'Labels', 'Flips', 'Script', 'Parameters', 'RawMesh', 'Mesh'};
facts = struct();
facts.Kind = 'working';
facts.KindFrom = 'made up: the folder holds a start record';
facts.ID = vehicleID;
facts.Folder = fullfile('N:', 'net1_no_such_folder', 'Working', vehicleID);
facts.SetAsideTime = '';
facts.Depth = 'full';
facts.FlagSteady = true;
facts.Files = struct();
for ithFile = 1:numel(fileNames)
    facts.Files.Exists.(fileNames{ithFile}) = true;
    facts.Files.Readable.(fileNames{ithFile}) = true;
    facts.Files.Checked.(fileNames{ithFile}) = checkedWords{ithFile};
end
facts.Files.MeshForms.Raw = struct('FlagAsked', true, 'FlagMesh', true, 'Base', 'raw', 'FlagFallback', false, 'Reason', '', 'BuildRecord', '');
facts.Files.MeshForms.Stage1 = struct('FlagAsked', true, 'FlagMesh', true, 'Base', 'stage1', 'FlagFallback', false, 'Reason', '', 'BuildRecord', '');
facts.Files.MeshForms.Built = struct('FlagAsked', true, 'FlagMesh', true, 'Base', 'built', 'FlagFallback', false, 'Reason', '', 'BuildRecord', '');
facts.Files.MeshForms.Labeled = struct('FlagAsked', true, 'FlagMesh', true, 'Base', 'stage1', 'FlagFallback', false, 'Reason', '', 'BuildRecord', '');
facts.Files.MeshForms.Display = struct('FlagAsked', true, 'FlagMesh', true, 'Base', 'built', 'FlagFallback', false, 'Reason', '', 'BuildRecord', 'labelsSame');
facts.Fingerprints = struct();
for ithWatched = 1:numel(watched)
    facts.Fingerprints.(watched{ithWatched}) = ['fp' watched{ithWatched} 'Now'];
end
facts.FingerprintsUnreadable = cell(1, 0);
facts.FlagFingerprintsKnown = true;
facts.BuildRecord = struct('Labels', facts.Fingerprints.Labels, 'Flips', facts.Fingerprints.Flips, 'Script', facts.Fingerprints.Script, ...
    'Parameters', facts.Fingerprints.Parameters, 'RawMesh', facts.Fingerprints.RawMesh, 'BuiltAt', '2026-12-27 12:00:00');
facts.BuildRecordExists = true;
facts.FlagBuildRecordKnown = true;
facts.ScriptReplaysFlips = true;
facts.ScriptFromBodyStyle = false;
facts.FlagScriptFactsKnown = true;
facts.Script = struct('FlagRead', true, 'FlagHoldsFlipCall', true, 'FlagFromBodyStyle', false, 'FlagFromBodyStyleKnown', true, 'Fingerprint', facts.Fingerprints.Script);
facts.RawMeshNote = '';
facts.RawMeshExpectedKnown = true;
facts.LabelEdits = struct('Exists', true, 'Readable', true, 'FlagKnown', true, 'NumEdits', 3, 'NumEmptyFilter', 0);
facts.LabelFingerprintsKnown = true;
facts.LabelFingerprints = struct('Covers', 'fpCoversNow', 'Names', 'fpNamesNow');
facts.FaceFlips = struct('Exists', true, 'Readable', true, 'FlagNumSavedKnown', true, 'NumSaved', 20, 'NumMissing', 0, 'CoversFingerprint', 'fpCoversNow', ...
    'FlagRecordIsCurrent', true, 'FlagRecordIsCurrentKnown', true);
facts.RestedOn = struct();
facts.RestedOn.Flips = struct('Kind', 'flips', 'Fingerprints', struct('Covers', 'fpCoversNow', 'Flips', facts.Fingerprints.Flips), ...
    'When', '2026-12-27 12:00:00', 'Who', 'NET1');
startFingerprints = facts.Fingerprints;
startFingerprints.Folder = 'fpLibraryFolderAtStart';   % (the one fingerprint of every file a commit carries: ruling RL34)
facts.RestedOn.Start = struct('Kind', 'start', 'Fingerprints', startFingerprints, 'When', '2026-12-27 11:00:00', 'Who', 'NET1');
facts.RestedOn.FlipsExists = true;
facts.RestedOn.FlipsReadable = true;
facts.RestedOn.StartExists = true;
facts.RestedOn.StartReadable = true;
facts.RestedOn.FlagFlipsKnown = true;
facts.RestedOn.FlagStartKnown = true;
facts.Answers = struct('Exists', true, 'Readable', true, 'FlagKnown', true);
gateKeys = {'lampsAndGlass', 'faceDirections'};
gateNotes = {'', 'made up: the memo is emptied before the check'};
for ithGate = 1:2
    facts.Gate(ithGate) = struct('Key', gateKeys{ithGate}, 'Ran', true, 'Pass', true, 'CheckText', 'made up: the check passes', ...
        'Fingerprint', sprintf('fpCheck%dNow', ithGate), 'Answer', 'Yes', 'AnswerFingerprint', sprintf('fpCheck%dNow', ithGate), ...
        'Who', 'NET1', 'When', '2026-12-27 12:00:00', 'FlagSkipped', false, 'Problem', '', 'Note', gateNotes{ithGate});
end
facts.Lamps = struct('FlagCountsKnown', true, 'NumLampFaces', 40, 'NumWithoutKind', 0, 'FlagEveryLampHasKind', true, 'CountsMeshForm', 'built', ...
    'FlagUnitsKnown', true, 'UnitsFromLabels', {{'HeadlampLeft', 'HeadlampRight'}}, 'UnitsInFile', {{'HeadlampLeft', 'HeadlampRight'}});
facts.Review = struct('FlagApproved', true, 'NumReviewAnswered', 7, 'FlagAnswersMatch', true, 'FlagAnswersMatchKnown', true, 'NotKnownChecks', {cell(1, 0)}, ...
    'MeshForm', 'display', 'FlagSkipped', false, 'FlagRestedOnMatches', true, 'FlagRestedOnKnown', true);
facts.AnswerKeys = sort([gateKeys, fcn_INTERNAL_reviewKeys()]);
facts.Commit = struct('FlagChangedFilesKnown', true, 'ChangedFiles', {{['faceFlips_' vehicleID '.mat']}}, 'OnlyInLibrary', {cell(1, 0)}, ...
    'Unreadable', {cell(1, 0)}, 'FlagLibraryChangedKnown', true, 'FlagLibraryChanged', false);
facts.Library = struct();
facts.Library.FlagGiven = true;
facts.Library.FlagSameAsFolder = false;
facts.Library.Folder = fullfile('N:', 'net1_no_such_folder', 'Data', 'Samples', vehicleID);
facts.Library.Fingerprints = facts.Fingerprints;
facts.Library.FingerprintsUnreadable = cell(1, 0);
for ithWatched = 1:numel(watched)
    facts.Library.DiffersFromFolder.(watched{ithWatched}) = false;
    facts.Library.ComparedWithStart.(watched{ithWatched}) = true;
    facts.Library.ChangedSinceStart.(watched{ithWatched}) = false;
end
facts.Library.FlagKnown = true;
facts.Library.NotInStart = cell(1, 0);
facts.Library.FolderFingerprintAtStart = 'fpLibraryFolderAtStart';
facts.Library.FolderFingerprint = 'fpLibraryFolderAtStart';
facts.Library.FlagFolderFingerprintKnown = true;
facts.Library = orderfields(facts.Library, {'FlagGiven', 'FlagSameAsFolder', 'Folder', 'Fingerprints', 'FingerprintsUnreadable', 'DiffersFromFolder', 'FlagKnown', ...
    'ComparedWithStart', 'ChangedSinceStart', 'NotInStart', 'FolderFingerprintAtStart', 'FolderFingerprint', 'FlagFolderFingerprintKnown'});
facts.WorkingCopy = struct('FlagGiven', false, 'Folder', '', 'FlagExists', false, 'FlagParentExists', false, 'FlagKnown', false);
% (the flags, each with its twin: here as a working copy with a mesh,
% files not committed, and a library that has not changed)
flagWords = {'inLibrary', 'isWorkingCopy', 'noWorkingCopy', 'workingCopyWithChanges', 'meshExists', 'noMesh', 'libraryUnchanged', 'importInputsExist'};
flagValues = [false, true, false, true, true, false, true, true];
facts.Flags = struct();
for ithFlag = 1:numel(flagWords)
    facts.Flags.(flagWords{ithFlag}) = flagValues(ithFlag);
    facts.Flags.([flagWords{ithFlag} 'Known']) = true;
end
facts.NotKnown = cell(0, 2);
end % Ends fcn_INTERNAL_nominalFacts

%% fcn_INTERNAL_reviewKeys
function keys = fcn_INTERNAL_reviewKeys()
% The keys of the review's own questions (the header of
% fcn_CarMesh3D_processSteps, tables.ReviewKeys); the two gates' keys are
% not among them
keys = {'overall', 'labels', 'patchyLabels', 'normals', 'headlights', 'brakeLights', 'realism'};
end % Ends fcn_INTERNAL_reviewKeys

%% fcn_INTERNAL_makeFacts
function facts = fcn_INTERNAL_makeFacts(combo, lists, facts)
% The facts of one combination: the nominal facts (given), with each of
% the varied facts set to the combination's value. Each block changes
% every field of the facts that the header of fcn_CarMesh3D_processGather
% ties to that fact, so that the facts stay ones gather could give (but
% for the seven flags when facts 17 to 23 set them against the rest).
gateKeys = {'lampsAndGlass', 'faceDirections'};
answerKeys = cell(1, 0);
notKnown = cell(0, 2);
kind = lists.Kind{combo(9)};
flagWorking = strcmp(kind, 'working');

% Facts 1, 2 and 16: each gate's check, answer, and the answer's fingerprint
for ithGate = 1:2
    value = lists.Gate(combo(ithGate));
    fingerprintNow = sprintf('fpCheck%dNow', ithGate);
    switch value.Check
        case 'fails'
            facts.Gate(ithGate).Pass = false;
            facts.Gate(ithGate).CheckText = 'made up: the check fails';
        case 'notRun'
            fingerprintNow = '';
            facts.Gate(ithGate).Ran = false;
            facts.Gate(ithGate).Pass = false;
            facts.Gate(ithGate).CheckText = '';
            facts.Gate(ithGate).Fingerprint = '';
            % (at depth 'full' a check that did not run was asked for and
            % stopped: FlagSkipped is for the depth 'quick' only)
            facts.Gate(ithGate).Problem = 'made up: the check stopped with an error';
            notKnown(end+1, :) = {sprintf('Gate(%d).Ran', ithGate), 'made up: the check stopped with an error'}; %#ok<AGROW>
    end
    if isempty(value.Answer)
        facts.Gate(ithGate).Answer = '';
        facts.Gate(ithGate).AnswerFingerprint = '';
        facts.Gate(ithGate).Who = '';
        facts.Gate(ithGate).When = '';
    else
        facts.Gate(ithGate).Answer = value.Answer;
        if ithGate == 1 && combo(16) == 2
            facts.Gate(ithGate).AnswerFingerprint = '';   % (ON04: an answer with no fingerprint)
        elseif value.FlagMatch
            facts.Gate(ithGate).AnswerFingerprint = fingerprintNow;
        else
            facts.Gate(ithGate).AnswerFingerprint = sprintf('fpCheck%dOlder', ithGate);
        end
        answerKeys{end+1} = gateKeys{ithGate}; %#ok<AGROW>
    end
end

% Fact 5: step 4 (every lamp face has a kind, or five have none)
if strcmp(lists.Step4{combo(5)}, 'notDone')
    facts.Lamps.NumWithoutKind = 5;
    facts.Lamps.FlagEveryLampHasKind = false;
end

% Fact 3: the flips, and the record of the covers they were saved against
switch lists.Flips{combo(3)}
    case 'savedCoversChanged'
        facts.FaceFlips.CoversFingerprint = 'fpCoversOlder';
        facts.RestedOn.Flips.Fingerprints.Covers = 'fpCoversOlder';
    case 'none'
        facts.Files.Exists.FaceFlips = false;
        facts.Files.Readable.FaceFlips = false;
        facts.Fingerprints.Flips = '';
        facts.FaceFlips = struct('Exists', false, 'Readable', false, 'FlagNumSavedKnown', true, 'NumSaved', 0, 'NumMissing', 0, 'CoversFingerprint', '', ...
            'FlagRecordIsCurrent', false, 'FlagRecordIsCurrentKnown', true);
        facts.RestedOn.Flips = [];
        facts.RestedOn.FlipsExists = false;
        facts.RestedOn.FlipsReadable = false;
    case 'savedNoRecord'
        facts.FaceFlips.CoversFingerprint = '';
        facts.FaceFlips.FlagRecordIsCurrent = false;
        facts.RestedOn.Flips = [];
        facts.RestedOn.FlipsExists = false;
        facts.RestedOn.FlipsReadable = false;
    case 'savedRecordOld'
        facts.FaceFlips.FlagRecordIsCurrent = false;
        facts.RestedOn.Flips.Fingerprints.Flips = 'fpFlipsOlder';
    case 'savedSomeMissing'
        facts.FaceFlips.NumSaved = 25;
        facts.FaceFlips.NumMissing = 5;
end

% Fact 4: the build record, against the inputs' fingerprints as they are now
build = lists.Build{combo(4)};
if strcmp(build, 'noRecord')
    facts.BuildRecord = [];
    facts.BuildRecordExists = false;
    facts.Files.Exists.BuildRecord = false;
    facts.Files.Readable.BuildRecord = false;
    facts.Files.MeshForms.Display.BuildRecord = 'none';
    % (and no label-edits file: with no build record and an edits file,
    % gather cannot say whether the review's answers match (ruling RL37),
    % which is another fact than the one varied here)
    facts.Files.Exists.LabelEdits = false;
    facts.Files.Readable.LabelEdits = false;
    facts.Fingerprints.Labels = '';
    facts.LabelEdits = struct('Exists', false, 'Readable', false, 'FlagKnown', true, 'NumEdits', 0, 'NumEmptyFilter', 0);
else
    facts.BuildRecord.Flips = facts.Fingerprints.Flips;
    if startsWith(build, 'differs')
        facts.BuildRecord.(build(8:end)) = ['fp' build(8:end) 'AtTheBuild'];
    end
end

% Fact 6: the lamp functions and their units
switch lists.Lamps{combo(6)}
    case 'noFile'
        facts.Files.Exists.LampFunctions = false;
        facts.Files.Readable.LampFunctions = false;
        facts.Lamps.UnitsInFile = cell(1, 0);
    case 'fileDisagrees'
        facts.Lamps.UnitsInFile = {'HeadlampLeft', 'LampTheLabelsDoNotGive'};
end

% Facts 7 and 8: the review's answers, and the approval
switch lists.Review{combo(7)}
    case 'match'
        answerKeys = [answerKeys, fcn_INTERNAL_reviewKeys()];
    case 'none'
        facts.Review.NumReviewAnswered = 0;
        facts.Review.FlagAnswersMatch = false;   % ("at least one such answer could be compared": none here)
    case 'differ'
        answerKeys = [answerKeys, fcn_INTERNAL_reviewKeys()];
        facts.Review.FlagAnswersMatch = false;
end
switch lists.Approval{combo(8)}
    case 'none'
        facts.Review.FlagApproved = false;
        facts.Review.FlagRestedOnMatches = false;
        facts.Review.FlagRestedOnKnown = false;
        notKnown(end+1, :) = {'Review.FlagRestedOnKnown', 'made up: no decision is saved'};
    case 'notCurrent'
        facts.Review.FlagRestedOnMatches = false;
end
if isempty(answerKeys) && strcmp(lists.Approval{combo(8)}, 'none')
    facts.Files.Exists.Answers = false;
    facts.Files.Readable.Answers = false;
    facts.Answers.Exists = false;
    facts.Answers.Readable = false;
end

% Fact 10: no stage-1 cache. The labeled mesh is then the built mesh, and
% the covers and names are not known (ruling CG26)
if combo(10) == 2
    facts.LabelFingerprintsKnown = false;
    facts.LabelFingerprints = struct('Covers', '', 'Names', '');
    facts.Files.Exists.Stage1 = false;
    facts.Files.Readable.Stage1 = false;
    facts.Files.MeshForms.Stage1 = struct('FlagAsked', true, 'FlagMesh', true, 'Base', 'built', 'FlagFallback', true, 'Reason', 'made up: no stage-1 cache', 'BuildRecord', '');
    facts.Files.MeshForms.Labeled = struct('FlagAsked', true, 'FlagMesh', true, 'Base', 'built', 'FlagFallback', true, 'Reason', 'made up: no stage-1 cache', 'BuildRecord', '');
    facts.FaceFlips.NumMissing = NaN;
    notKnown(end+1, :) = {'LabelFingerprintsKnown', 'made up: no stage-1 cache'};
    notKnown(end+1, :) = {'FaceFlips.NumMissing', 'made up: no stage-1 cache'};
    % (ruling RL36: a check that could not be given the mesh it is about
    % has not run; the lamp units are read only against a labeled mesh
    % that did not fall back)
    for ithGate = 1:2
        if facts.Gate(ithGate).Ran
            notKnown(end+1, :) = {sprintf('Gate(%d).Ran', ithGate), 'made up: the mesh fell back'}; %#ok<AGROW>
        end
        facts.Gate(ithGate).Ran = false;
        facts.Gate(ithGate).Pass = false;
        facts.Gate(ithGate).CheckText = '';
        facts.Gate(ithGate).Fingerprint = '';
        facts.Gate(ithGate).Problem = 'made up: the mesh fell back (no stage-1 cache)';
    end
    facts.Lamps.FlagUnitsKnown = false;
    facts.Lamps.UnitsFromLabels = cell(1, 0);
    facts.Lamps.UnitsInFile = cell(1, 0);
    notKnown(end+1, :) = {'Lamps.FlagUnitsKnown', 'made up: the mesh fell back'};
end

% Facts 9, 11, 12 and 14: the kind of folder, the library and the start
% record, the files not committed
switch kind
    case 'working'
        if combo(11) == 2
            facts.Library.Fingerprints.Labels = 'fpLabelsLibraryNewer';
            facts.Library.DiffersFromFolder.Labels = true;
        end
        if combo(12) == 2
            % (a working copy with no start record: told by its parent's name)
            facts.KindFrom = 'made up: the folder''s parent is named Working';
            facts.RestedOn.Start = [];
            facts.RestedOn.StartExists = false;
            facts.RestedOn.StartReadable = false;
            facts.Library.FolderFingerprintAtStart = '';
            facts.Library.FolderFingerprint = '';
            facts.Library.FlagFolderFingerprintKnown = false;
            facts.Library.FlagKnown = false;
            watched = fieldnames(facts.Library.ComparedWithStart);
            for ithWatched = 1:numel(watched)
                facts.Library.ComparedWithStart.(watched{ithWatched}) = false;
            end
            facts.Library.NotInStart = watched';
            facts.Commit.FlagLibraryChangedKnown = false;
            notKnown(end+1, :) = {'Commit.FlagLibraryChangedKnown', 'made up: no start record'};
        elseif combo(11) == 2
            % (ruling RL34: the library's one fingerprint of every file a
            % commit carries is not the start record's)
            facts.Library.ChangedSinceStart.Labels = true;
            facts.Library.FolderFingerprint = 'fpLibraryFolderNewer';
            facts.Commit.FlagLibraryChanged = true;
        end
        if combo(14) == 2
            facts.Commit.ChangedFiles = cell(1, 0);
        end
    otherwise
        % (the library's copy, or another folder: no start record, no
        % library to compare with, nothing "not committed")
        facts.Kind = kind;
        facts.RestedOn.Start = [];
        facts.RestedOn.StartExists = false;
        facts.RestedOn.StartReadable = false;
        watched = fieldnames(facts.Library.ComparedWithStart);
        facts.Library.FlagGiven = false;
        facts.Library.Folder = '';
        facts.Library.FlagKnown = false;
        for ithWatched = 1:numel(watched)
            facts.Library.Fingerprints.(watched{ithWatched}) = '';
            facts.Library.ComparedWithStart.(watched{ithWatched}) = false;
        end
        facts.Library.NotInStart = watched';
        facts.Library.FolderFingerprintAtStart = '';
        facts.Library.FolderFingerprint = '';
        facts.Library.FlagFolderFingerprintKnown = false;
        facts.Commit = struct('FlagChangedFilesKnown', false, 'ChangedFiles', {cell(1, 0)}, 'OnlyInLibrary', {cell(1, 0)}, ...
            'Unreadable', {cell(1, 0)}, 'FlagLibraryChangedKnown', false, 'FlagLibraryChanged', false);
        notKnown(end+1, :) = {'Commit.FlagChangedFilesKnown', 'made up: not a working copy'};
        notKnown(end+1, :) = {'Commit.FlagLibraryChangedKnown', 'made up: no start record'};
        if strcmp(kind, 'library')
            facts.KindFrom = 'made up: WorkingFolder is given, another folder';
            facts.Folder = fullfile('N:', 'net1_no_such_folder', 'Data', 'Samples', facts.ID);
            facts.WorkingCopy = struct('FlagGiven', true, 'Folder', fullfile('N:', 'net1_no_such_folder', 'Working', facts.ID), 'FlagExists', false, ...
                'FlagParentExists', true, 'FlagKnown', true);
        elseif strcmp(kind, 'other')
            % (ruling RL33: the evidence about the kind conflicts)
            facts.KindFrom = 'made up: a start record in a folder the caller calls the library';
            facts.Folder = fullfile('N:', 'net1_no_such_folder', 'Elsewhere', facts.ID);
        else
            % (a set-aside copy, ruling CG17: its kind, ID and time are
            % read from the folder's name, and no file inside is looked
            % at. Here only the files' Exists and Readable are emptied;
            % the other facts stay as the combination gives them, which
            % a real gather would not give: the state must not follow
            % them)
            facts.KindFrom = 'made up: the folder''s name has the form <ID>_setAside_<time>';
            facts.SetAsideTime = '2026-12-27_120000';
            facts.Folder = fullfile('N:', 'net1_no_such_folder', 'Working', [facts.ID '_setAside_' facts.SetAsideTime]);
            fileNames = fieldnames(facts.Files.Exists);
            for ithFile = 1:numel(fileNames)
                facts.Files.Exists.(fileNames{ithFile}) = false;
                facts.Files.Readable.(fileNames{ithFile}) = false;
            end
        end
end

% Fact 15: damage
switch lists.Damage{combo(15)}
    case 'answersUnreadable'
        facts.Files.Exists.Answers = true;
        facts.Files.Readable.Answers = false;
        facts.Answers = struct('Exists', true, 'Readable', false, 'FlagKnown', false);
        notKnown(end+1, :) = {'Answers.FlagKnown', 'made up: the answers file cannot be read'};
    case 'parametersMissing'
        facts.Files.Exists.Parameters = false;
        facts.Files.Readable.Parameters = false;
        facts.Fingerprints.Parameters = '';
    case 'unknownAnswerKey'
        answerKeys{end+1} = 'net1NeitherGateNorQuestion';
        facts.Files.Exists.Answers = true;
        facts.Files.Readable.Answers = true;
        facts.Answers = struct('Exists', true, 'Readable', true, 'FlagKnown', true);
end
facts.AnswerKeys = sort(answerKeys);

% Fact 25: what the script does with saved flips (ruling RL48)
switch lists.Script{combo(25)}
    case 'doesNotReplay'
        facts.ScriptReplaysFlips = false;
        facts.Script.FlagHoldsFlipCall = false;
    case 'notKnown'
        facts.ScriptReplaysFlips = false;
        facts.FlagScriptFactsKnown = false;
        facts.Script.FlagFromBodyStyleKnown = false;
        notKnown(end+1, :) = {'FlagScriptFactsKnown', 'made up: the script''s rule for the body style could not be read'};
end

% Fact 13: no mesh at all (no raw mesh, no stage-1 cache, no built mesh)
if combo(13) == 2
    meshFiles = {'RawMesh', 'Mesh', 'Stage1', 'Levels', 'Outline'};
    for ithFile = 1:numel(meshFiles)
        facts.Files.Exists.(meshFiles{ithFile}) = false;
        facts.Files.Readable.(meshFiles{ithFile}) = false;
    end
    forms = {'Raw', 'Stage1', 'Built', 'Labeled', 'Display'};
    for ithForm = 1:numel(forms)
        facts.Files.MeshForms.(forms{ithForm}) = struct('FlagAsked', true, 'FlagMesh', false, 'Base', '', 'FlagFallback', false, 'Reason', 'made up: no mesh', 'BuildRecord', '');
    end
    facts.Fingerprints.RawMesh = '';
    facts.Fingerprints.Mesh = '';
    facts.RawMeshExpectedKnown = false;
    for ithGate = 1:2
        facts.Gate(ithGate).Ran = false;
        facts.Gate(ithGate).Pass = false;
        facts.Gate(ithGate).CheckText = '';
        facts.Gate(ithGate).Fingerprint = '';
    end
    facts.LabelFingerprintsKnown = false;
    facts.LabelFingerprints = struct('Covers', '', 'Names', '');
    facts.FaceFlips.NumMissing = NaN;
    facts.Lamps.FlagCountsKnown = false;
    facts.Lamps.NumLampFaces = NaN;
    facts.Lamps.NumWithoutKind = NaN;
    facts.Lamps.FlagEveryLampHasKind = false;
    facts.Lamps.CountsMeshForm = '';
    facts.Lamps.FlagUnitsKnown = false;
    facts.Lamps.UnitsFromLabels = cell(1, 0);
    facts.Lamps.UnitsInFile = cell(1, 0);
    facts.Review.FlagAnswersMatch = false;
    facts.Review.FlagAnswersMatchKnown = false;
    facts.Review.MeshForm = '';
    for ithGate = 1:2
        if ~facts.Gate(ithGate).Ran
            facts.Gate(ithGate).Problem = 'made up: no mesh';
        end
    end
    notKnown(end+1, :) = {'LabelFingerprintsKnown', 'made up: no mesh'};
    notKnown(end+1, :) = {'Lamps.FlagCountsKnown', 'made up: no mesh'};
    notKnown(end+1, :) = {'Lamps.FlagUnitsKnown', 'made up: no mesh'};
    notKnown(end+1, :) = {'Review.FlagAnswersMatchKnown', 'made up: no mesh'};
end

% Facts 17 to 23, with 9 and 11 to 14: the seven flags and their twins
[values, known] = fcn_INTERNAL_flagValues(combo, lists);
for ithFlag = 1:numel(lists.FlagWords)
    facts.Flags.(lists.FlagWords{ithFlag}) = values(ithFlag);
    facts.Flags.([lists.FlagWords{ithFlag} 'Known']) = known(ithFlag);
    if ~known(ithFlag)
        notKnown(end+1, :) = {['Flags.' lists.FlagWords{ithFlag} 'Known'], 'made up: not known'}; %#ok<AGROW>
    end
end
if ~flagWorking && isempty(notKnown)
    notKnown = cell(0, 2);
end
facts.NotKnown = notKnown;
end % Ends fcn_INTERNAL_makeFacts

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% READING WHAT THE FUNCTIONS GAVE, AND THE NET'S OWN BOOKKEEPING
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_readState
function actual = fcn_INTERNAL_readState(state, tables)
% The parts of decide's state that the net compares, in a fixed shape.
% Problem says why the state could not be read ('' when it could).
% FlagNoStates: no step and no gate has a state (as for class 'error').
actual = fcn_INTERNAL_noStates();
if ~isstruct(state) || ~isscalar(state) || ~all(isfield(state, {'Class', 'Steps', 'Gates', 'YouAreHere', 'NumPassed'}))
    actual.Problem = 'the state is not one structure with Class, Steps, Gates, YouAreHere and NumPassed';
    return
end
actual.NumPassed = state.NumPassed;
[actual.HereKind, actual.HereNumber, actual.HereText] = fcn_INTERNAL_readHere(state.YouAreHere, tables);
gates = state.Gates;
steps = state.Steps;
flagGatesEmpty = isempty(gates) || (isstruct(gates) && isfield(gates, 'State') && all(cellfun(@isempty, {gates.State})));
flagStepsEmpty = isempty(steps) || (isstruct(steps) && isfield(steps, 'State') && all(cellfun(@isempty, {steps.State})));
if flagGatesEmpty && flagStepsEmpty
    return   % (FlagNoStates stays true)
end
actual.FlagNoStates = false;
if ~isstruct(gates) || numel(gates) ~= 6 || ~all(isfield(gates, {'State', 'FlagHeld'}))
    actual.Problem = 'Gates is not 1 by 6 with State and FlagHeld';
    return
end
if ~isstruct(steps) || ~all(isfield(steps, {'Name', 'State', 'FlagOpen'}))
    actual.Problem = 'Steps has no Name, State and FlagOpen';
    return
end
for ithGate = 1:6
    actual.GateWord{ithGate} = char(gates(ithGate).State);
    actual.GateHeld(ithGate) = isequal(gates(ithGate).FlagHeld, true) || isequal(gates(ithGate).FlagHeld, 1);
end
% (the ladder's steps 1 to 7, found by their names; the contract says 1
% by 7, the tables hold step 0 too)
stateNames = {steps.Name};
% (step 0, the import, where the state holds it)
whereZero = find(strcmp(stateNames, tables.Steps([tables.Steps.Number] == 0).Name), 1);
if ~isempty(whereZero)
    actual.StepZeroWord = char(steps(whereZero).State);
    actual.StepZeroOpen = isequal(steps(whereZero).FlagOpen, true) || isequal(steps(whereZero).FlagOpen, 1);
    actual.FlagStepZero = true;
end
for ithStep = 1:7
    ladderName = tables.Steps([tables.Steps.Number] == ithStep).Name;
    where = find(strcmp(stateNames, ladderName), 1);
    if isempty(where)
        if numel(steps) == 7
            where = ithStep;
        elseif numel(steps) == 8
            where = ithStep + 1;
        else
            actual.Problem = sprintf('Steps has no entry named "%s", and is not 1 by 7 or 1 by 8', ladderName);
            return
        end
    end
    actual.StepWord{ithStep} = char(steps(where).State);
    actual.StepOpen(ithStep) = isequal(steps(where).FlagOpen, true) || isequal(steps(where).FlagOpen, 1);
end
end % Ends fcn_INTERNAL_readState

%% fcn_INTERNAL_noStates
function actual = fcn_INTERNAL_noStates()
% The shape fcn_INTERNAL_readState fills, with no step or gate state
actual = struct('Problem', '', 'FlagNoStates', true, 'GateWord', {{'', '', '', '', '', ''}}, 'GateHeld', false(1, 6), ...
    'StepWord', {{'', '', '', '', '', '', ''}}, 'StepOpen', false(1, 7), 'NumPassed', 0, 'HereKind', 'none', 'HereNumber', 0, 'HereText', '', ...
    'FlagStepZero', false, 'StepZeroWord', '', 'StepZeroOpen', false);
end % Ends fcn_INTERNAL_noStates

%% fcn_INTERNAL_actualFromCandidate
function actual = fcn_INTERNAL_actualFromCandidate(candidate)
% An expected state in the shape of a state that was read (for the
% self-check of the table reader)
actual = fcn_INTERNAL_noStates();
actual.FlagNoStates = false;
actual.GateWord = candidate.Own;
actual.GateHeld = candidate.Held;
actual.StepWord = candidate.Steps;
actual.StepOpen = candidate.Open;
actual.NumPassed = candidate.NumPassed;
actual.HereKind = candidate.HereKind;
actual.HereNumber = candidate.HereNumber;
end % Ends fcn_INTERNAL_actualFromCandidate

%% fcn_INTERNAL_readHere
function [hereKind, hereNumber, hereText] = fcn_INTERNAL_readHere(youAreHere, tables)
% YouAreHere as 'step' or 'gate' and a number; 'none' when it names
% nothing; 'unreadable' when it is in a form this net does not know (A7:
% the contract does not give its form). Read: a structure with Kind and
% Number; or text that says "step N" or "gate N", or holds a step's name
% or a gate's question.
hereKind = 'unreadable';
hereNumber = NaN;
hereText = '';
if isempty(youAreHere)
    hereKind = 'none';
    hereNumber = 0;
    return
end
if isstruct(youAreHere) && isscalar(youAreHere) && all(isfield(youAreHere, {'Kind', 'Number'}))
    hereText = sprintf('%s %s', char(youAreHere.Kind), mat2str(youAreHere.Number));
    if isempty(youAreHere.Kind) || isempty(youAreHere.Number) || any(strcmpi(youAreHere.Kind, {'none', ''}))
        hereKind = 'none';
        hereNumber = 0;
    elseif any(strcmpi(youAreHere.Kind, {'step', 'gate'})) && isnumeric(youAreHere.Number) && isscalar(youAreHere.Number)
        hereKind = lower(char(youAreHere.Kind));
        hereNumber = youAreHere.Number;
    end
    return
end
if ischar(youAreHere) || (isstring(youAreHere) && isscalar(youAreHere))
    hereText = char(youAreHere);
    found = regexp(lower(hereText), '(step|gate)\D{0,3}(\d)', 'tokens', 'once');
    if ~isempty(found)
        hereKind = found{1};
        hereNumber = str2double(found{2});
        return
    end
    for ithStep = 1:numel(tables.Steps)
        if contains(hereText, tables.Steps(ithStep).Name)
            hereKind = 'step';
            hereNumber = tables.Steps(ithStep).Number;
            return
        end
    end
    for ithGate = 1:numel(tables.Gates)
        if contains(hereText, tables.Gates(ithGate).Question)
            hereKind = 'gate';
            hereNumber = tables.Gates(ithGate).Number;
            return
        end
    end
    if any(strcmpi(strtrim(hereText), {'none', 'nothing', 'done'}))
        hereKind = 'none';
        hereNumber = 0;
    end
end
end % Ends fcn_INTERNAL_readHere

%% fcn_INTERNAL_runOne
function [tally, stats, outcome] = fcn_INTERNAL_runOne(combo, lists, nominalFacts, tables, actions, tally, stats, flagTryQuick)
% One combination: the facts are made, the three functions are called,
% and what they give is held against the rules. Every difference is
% counted in tally; nothing stops the run. An error inside one of the
% three functions is counted as a mismatch of its own kind, with its
% message, so that it is seen and the other combinations still run.
% outcome: what the functions gave, in a line.
outcome = 'classify gave no class';
facts = fcn_INTERNAL_makeFacts(combo, lists, nominalFacts);
gateWords = {'notChecked', 'passed', 'failed', 'stale', 'implied', ''};
stepWords = {'cannotStart', 'notDone', 'done', 'outOfDate', ''};

% classify, twice (TH2)
try
    [className, findings] = fcn_CarMesh3D_processClassify(facts, Tables=tables);
    [classAgain, findingsAgain] = fcn_CarMesh3D_processClassify(facts, Tables=tables);
catch functionError
    tally = fcn_INTERNAL_note(tally, 'ERROR inside fcn_CarMesh3D_processClassify', combo, lists, functionError.message);
    outcome = ['ERROR inside fcn_CarMesh3D_processClassify: ' functionError.message];
    return
end
% AC10: exactly one class, one of the three
if ~(ischar(className) && isrow(className) && any(strcmp(className, {'nominal', 'offNominal', 'error'})))
    tally = fcn_INTERNAL_note(tally, 'AC10: the class is not one of nominal, offNominal, error', combo, lists, sprintf('class: %s', fcn_INTERNAL_show(className)));
    return
end
stats.Class.(className) = stats.Class.(className) + 1;
if ~isequaln(className, classAgain) || ~isequaln(findings, findingsAgain)
    tally = fcn_INTERNAL_note(tally, 'TH2: classify gives another class or other findings the second time', combo, lists, sprintf('%s then %s', className, fcn_INTERNAL_show(classAgain)));
end
findingCodes = cell(1, 0);
if isstruct(findings) && ~isempty(findings) && isfield(findings, 'Code')
    findingCodes = unique({findings.Code});
end
% AC10: a folder that is not nominal says why; a nominal one has no finding
if strcmp(className, 'nominal') ~= isempty(findingCodes)
    tally = fcn_INTERNAL_note(tally, 'AC10/TH6: nominal with findings, or not nominal with none', combo, lists, sprintf('class %s, findings: %s', className, strjoin(findingCodes, ', ')));
end

% RL16, RL28: facts of depth 'quick' are refused, by classify and by decide
flagSetAside = strcmp(facts.Kind, 'setAside');
if flagTryQuick && ~flagSetAside
    stats.NumQuickTried = stats.NumQuickTried + 1;
    quickFacts = facts;
    quickFacts.Depth = 'quick';
    quickWhat = {'classify', 'decide'};
    for ithWhat = 1:2
        refusedWith = '(no error)';
        try
            if ithWhat == 1
                fcn_CarMesh3D_processClassify(quickFacts, Tables=tables);
            else
                fcn_CarMesh3D_processDecide(quickFacts, className, findings, Tables=tables);
            end
        catch quickError
            refusedWith = quickError.identifier;
        end
        if ~strcmp(refusedWith, 'CarMesh3D:factsNotFull')
            tally = fcn_INTERNAL_note(tally, ['RL16/RL28: facts of depth quick are not refused with CarMesh3D:factsNotFull by ' quickWhat{ithWhat}], combo, lists, ...
                sprintf('the error''s identifier: %s', refusedWith));
        end
    end
    % RL46: facts gathered while a file changed (FlagSteady false) are
    % refused too, with the error CarMesh3D:factsNotSteady
    unsteadyFacts = facts;
    unsteadyFacts.FlagSteady = false;
    for ithWhat = 1:2
        refusedWith = '(no error)';
        try
            if ithWhat == 1
                fcn_CarMesh3D_processClassify(unsteadyFacts, Tables=tables);
            else
                fcn_CarMesh3D_processDecide(unsteadyFacts, className, findings, Tables=tables);
            end
        catch steadyError
            refusedWith = steadyError.identifier;
        end
        if ~strcmp(refusedWith, 'CarMesh3D:factsNotSteady')
            tally = fcn_INTERNAL_note(tally, ['RL46: facts with FlagSteady false are not refused with CarMesh3D:factsNotSteady by ' quickWhat{ithWhat}], combo, lists, ...
                sprintf('the error''s identifier: %s', refusedWith));
        end
    end
    % RL45: "Every field and twin that classify and decide read is
    % required: a missing one is an error folder (ERR00)". One field is
    % taken out of the complete facts, five ways: the class must be
    % 'error', no step or gate may have a state, and nothing may be
    % allowed but what an error folder allows (discard, set aside: RL4)
    removed = {'Flags.isWorkingCopyKnown', 'Gate', 'FaceFlips.FlagRecordIsCurrentKnown', 'Review.FlagAnswersMatchKnown', 'Kind'};
    for ithRemoved = 1:numel(removed)
        lessFacts = facts;
        parts = strsplit(removed{ithRemoved}, '.');
        if isscalar(parts)
            lessFacts = rmfield(lessFacts, parts{1});
        else
            lessFacts.(parts{1}) = rmfield(lessFacts.(parts{1}), parts{2});
        end
        kindOfMiss = ['RL45: facts without ' removed{ithRemoved} ' are not an error folder that allows only discard and set aside'];
        try
            [lessClass, lessFindings] = fcn_CarMesh3D_processClassify(lessFacts, Tables=tables);
            lessState = fcn_CarMesh3D_processDecide(lessFacts, lessClass, lessFindings, Tables=tables);
            lessActual = fcn_INTERNAL_readState(lessState, tables);
            lessAllowed = cell(1, 0);
            for ithAction = 1:numel(actions)
                if isempty(actions(ithAction).Target) && isempty(actions(ithAction).Mode) ...
                        && fcn_CarMesh3D_processAllowed(lessState, actions(ithAction).Key, Tables=tables) && ~any(strcmp(actions(ithAction).Key, {'discard', 'setAside'}))
                    lessAllowed{end+1} = actions(ithAction).Key; %#ok<AGROW>
                end
            end
            if ~strcmp(lessClass, 'error') || ~lessActual.FlagNoStates || ~isempty(lessAllowed)
                tally = fcn_INTERNAL_note(tally, kindOfMiss, combo, lists, sprintf('class %s; a step or gate has a state: %d; allowed: %s', ...
                    fcn_INTERNAL_show(lessClass), ~lessActual.FlagNoStates, strjoin(lessAllowed, ', ')));
            end
        catch lessError
            tally = fcn_INTERNAL_note(tally, kindOfMiss, combo, lists, ['an error instead of a class: ' lessError.message]);
        end
    end
end

% decide, twice (TH2)
try
    state = fcn_CarMesh3D_processDecide(facts, className, findings, Tables=tables);
    stateAgain = fcn_CarMesh3D_processDecide(facts, className, findings, Tables=tables);
catch functionError
    tally = fcn_INTERNAL_note(tally, 'ERROR inside fcn_CarMesh3D_processDecide (RL28: it never throws for a fact that is not known)', combo, lists, ...
        sprintf('class %s [%s]: %s', className, strjoin(findingCodes, ','), functionError.message));
    outcome = sprintf('class %s; ERROR inside fcn_CarMesh3D_processDecide: %s', className, functionError.message);
    return
end
if ~isequaln(state, stateAgain)
    tally = fcn_INTERNAL_note(tally, 'TH2: decide gives another state the second time', combo, lists, sprintf('class %s', className));
end
actual = fcn_INTERNAL_readState(state, tables);
if ~isempty(actual.Problem)
    tally = fcn_INTERNAL_note(tally, ['The state cannot be read: ' actual.Problem], combo, lists, sprintf('class %s', className));
    return
end
shown = fcn_INTERNAL_showActual(className, findingCodes, actual);
outcome = shown;
if ~isequal(state.Class, className)
    tally = fcn_INTERNAL_note(tally, 'The state''s Class is not the class it was given', combo, lists, sprintf('given %s, state.Class %s', className, fcn_INTERNAL_show(state.Class)));
end

% RL19: the state carries the folder's kind and the facts' flags
[flagValues, flagKnown] = fcn_INTERNAL_flagValues(combo, lists);
if ~all(isfield(state, {'Kind', 'Flags'})) || ~isstruct(state.Flags)
    tally = fcn_INTERNAL_note(tally, 'RL19: the state has no Kind or no Flags', combo, lists, shown);
else
    if ~isequal(state.Kind, facts.Kind)
        tally = fcn_INTERNAL_note(tally, 'RL19: the state''s Kind is not the facts''', combo, lists, sprintf('facts %s, state %s', facts.Kind, fcn_INTERNAL_show(state.Kind)));
    end
    for ithFlag = 1:numel(lists.FlagWords)
        word = lists.FlagWords{ithFlag};
        if isfield(state.Flags, word)
            got = state.Flags.(word);
        else
            got = [];
        end
        if flagKnown(ithFlag)
            flagFits = isscalar(got) && (islogical(got) || isnumeric(got)) && logical(got) == flagValues(ithFlag);
        else
            flagFits = isempty(got);
        end
        if ~flagFits
            tally = fcn_INTERNAL_note(tally, ['RL19/RR5 e: state.Flags does not carry the facts'' flag ' word], combo, lists, ...
                sprintf('facts: value %d, known %d; state.Flags.%s: %s', flagValues(ithFlag), flagKnown(ithFlag), word, fcn_INTERNAL_show(got)));
        end
    end
end

% The rules that hold whatever the facts
if strcmp(className, 'error')
    % RL4, section 6.8: no step or gate has a state; you are nowhere
    if ~actual.FlagNoStates
        tally = fcn_INTERNAL_note(tally, 'RL4/6.8: class error, yet a step or gate has a state', combo, lists, shown);
    end
    if ~strcmp(actual.HereKind, 'none')
        tally = fcn_INTERNAL_note(tally, '11.2: class error, yet YouAreHere names something', combo, lists, shown);
    end
elseif flagSetAside
    % CG17: a set-aside folder gets no process state
    if ~actual.FlagNoStates || ~strcmp(actual.HereKind, 'none')
        tally = fcn_INTERNAL_note(tally, 'CG17: a set-aside folder, yet a step or gate has a state, or YouAreHere names something', combo, lists, shown);
    end
else
    if actual.FlagNoStates
        tally = fcn_INTERNAL_note(tally, '6.8: class not error, yet no step or gate has a state', combo, lists, shown);
        return
    end
    % a state word is one of section 6.3's, or empty (RL28); held is not a word (RL18)
    if ~all(ismember(actual.GateWord, gateWords)) || ~all(ismember(actual.StepWord, stepWords))
        tally = fcn_INTERNAL_note(tally, '6.3 with RL18: a State that is not one of the state words (held is not one)', combo, lists, shown);
    end
    % R7: a held gate never counts as passed; NumPassed stops at the
    % first gate that is neither passed nor implied; every gate below it
    % is held, and none above
    flagGood = (strcmp(actual.GateWord, 'passed') | strcmp(actual.GateWord, 'implied')) & ~actual.GateHeld;
    firstNotGood = find(~flagGood, 1);
    if isempty(firstNotGood)
        firstNotGood = 7;
    end
    if ~isequal(actual.NumPassed, firstNotGood - 1)
        tally = fcn_INTERNAL_note(tally, 'R7 (every combination): NumPassed is not the count up to the first gate neither passed nor implied', combo, lists, shown);
    end
    wantedHeld = (1:6) > firstNotGood;
    if ~isequal(actual.GateHeld, wantedHeld)
        tally = fcn_INTERNAL_note(tally, 'R7 (every combination): a gate below a gate not passed is not held, or a gate above it is', combo, lists, shown);
    end
    % R5 with no exception (D015), as RL50 (RR6) puts it: FlagOpen is the
    % ladder alone: every gate before the step passed or implied and not
    % held, and the step able to start (RL29)
    ladderOpen = ((0:6) <= firstNotGood - 1) & ~strcmp(actual.StepWord, 'cannotStart');
    if any(actual.StepOpen & ~ladderOpen)
        tally = fcn_INTERNAL_note(tally, 'R5, RL29 (every combination): a step is open after a gate that is not passed, or while it cannot start', combo, lists, shown);
    end
    if any(~actual.StepOpen & ladderOpen)
        tally = fcn_INTERNAL_note(tally, 'RL50/RR6 (every combination): a step whose earlier gates are all passed, and that can start, is not open', combo, lists, shown);
    end
    if strcmp(actual.HereKind, 'unreadable')
        tally = fcn_INTERNAL_note(tally, 'R6: YouAreHere is in a form the net cannot read', combo, lists, sprintf('%s; as given: %s', shown, actual.HereText));
    end
    % RL29: with no built mesh (and the two mesh flags as the facts give
    % them): every step cannot start, none is open, you are at step 0
    if combo(13) == 2 && combo(21) == 1 && combo(22) == 1
        if ~all(strcmp(actual.StepWord, 'cannotStart')) || any(actual.StepOpen) || ~(strcmp(actual.HereKind, 'step') && isequal(actual.HereNumber, 0))
            tally = fcn_INTERNAL_note(tally, 'RL29 (every combination with no mesh): steps 1 to 7 cannot start, none open, you are at step 0', combo, lists, shown);
        end
    end
    % RL53: with no built mesh, the import (step 0) is not done and open
    % when its inputs exist, and cannot start when they are known not to
    % (the three flags as the facts give them; where the state holds step 0)
    if actual.FlagStepZero && combo(13) == 2 && all(combo([21 22]) == 1)
        [flagValues, flagKnown] = fcn_INTERNAL_flagValues(combo, lists);
        if ~flagKnown(8)
            flagFits = isempty(actual.StepZeroWord);   % RL56: the flag not known: step 0 has no state
        elseif flagValues(8)
            flagFits = strcmp(actual.StepZeroWord, 'notDone') && actual.StepZeroOpen;
        else
            flagFits = strcmp(actual.StepZeroWord, 'cannotStart') && ~actual.StepZeroOpen;
        end
        if ~flagFits
            tally = fcn_INTERNAL_note(tally, 'RL53 (every combination with no mesh): step 0 is notDone and open when the import''s inputs exist, cannotStart when they do not', combo, lists, ...
                sprintf('%s; step 0: %s, open %d; inputs exist %d', shown, fcn_INTERNAL_wordOrNone(actual.StepZeroWord), actual.StepZeroOpen, flagValues(8)));
        end
    end
    % RL45: "every step is done" only when all seven are done
    if isfield(state, 'Next') && (ischar(state.Next) || isstring(state.Next)) && contains(lower(char(state.Next)), 'every step is done') ...
            && ~all(strcmp(actual.StepWord, 'done'))
        tally = fcn_INTERNAL_note(tally, 'RL45 (every combination): Next says every step is done while a step is not', combo, lists, shown);
    end
    stats.CannotStart = stats.CannotStart + nnz(strcmp(actual.StepWord, 'cannotStart'));
    stats.NoState = stats.NoState + nnz(cellfun(@isempty, actual.StepWord)) + nnz(cellfun(@isempty, actual.GateWord));
end

% allowed, for the fixed list of actions, against the table read by RR5
[tableAnswers, flagReadable] = fcn_INTERNAL_tableAnswers(tables, actions, className, actual, findingCodes, combo, lists);
for ithAction = 1:numel(actions)
    action = actions(ithAction);
    try
        if action.FlagNotice
            % (the form of the call is the lead's word to the case builder:
            % the finding's code as Target, the health check's notices as
            % Notices; the notice is made up, in the shape of a finding)
            notices = struct('Code', action.Target, 'Text', 'made up: a file changed outside', 'Evidence', 'made up', 'Repair', 'journalNote', ...
                'FlagAsks', false, 'Steps', 2);
            flagAllowed = fcn_CarMesh3D_processAllowed(state, action.Key, Target=action.Target, Notices=notices, Tables=tables);
        elseif ~isempty(action.Target)
            flagAllowed = fcn_CarMesh3D_processAllowed(state, action.Key, Target=action.Target, Tables=tables);
        elseif ~isempty(action.Mode)
            flagAllowed = fcn_CarMesh3D_processAllowed(state, action.Key, Mode=action.Mode, Tables=tables);
        else
            flagAllowed = fcn_CarMesh3D_processAllowed(state, action.Key, Tables=tables);
        end
    catch functionError
        tally = fcn_INTERNAL_note(tally, ['ERROR inside fcn_CarMesh3D_processAllowed for ' action.Label], combo, lists, sprintf('%s: %s', shown, functionError.message));
        continue
    end
    stats.NumAllowedCalls = stats.NumAllowedCalls + 1;
    flagAllowed = isequal(flagAllowed, true) || isequal(flagAllowed, 1);
    % RL4: with class error only discard and set aside may be allowed
    if strcmp(className, 'error') && flagAllowed && ~any(strcmp(action.Key, {'discard', 'setAside'}))
        tally = fcn_INTERNAL_note(tally, ['RL4/AC9: class error, yet allowed: ' action.Label], combo, lists, shown);
    end
    % RL33: a folder of kind 'other' allows nothing (the flags as the facts give them)
    if strcmp(facts.Kind, 'other') && all(combo(17:24) == 1) && flagAllowed
        tally = fcn_INTERNAL_note(tally, ['RL33: kind other, yet allowed: ' action.Label], combo, lists, shown);
    end
    if ~flagReadable(ithAction)
        tally = fcn_INTERNAL_note(tally, ['The table names a flag the net does not know, for ' action.Label], combo, lists, shown);
        continue
    end
    stats.NumAllowedCompared = stats.NumAllowedCompared + 1;
    if flagAllowed ~= tableAnswers(ithAction)
        tally = fcn_INTERNAL_note(tally, ['6.9, the table read by RR5: allowed differs for ' action.Label], combo, lists, ...
            sprintf('%s; the table: %d, allowed returned: %d', shown, tableAnswers(ithAction), flagAllowed));
    end
end

% The class and the findings, where section 6.8 and the rulings fix them
[expectedClass, expectedCodes] = fcn_INTERNAL_expectedClass(combo, lists);
if isempty(expectedClass)
    stats.NumClassNotFixed = stats.NumClassNotFixed + 1;
    return
end
if ~strcmp(className, expectedClass)
    tally = fcn_INTERNAL_note(tally, sprintf('6.8: the class, expected %s', expectedClass), combo, lists, shown);
    stats.NumNotComparedForClass = stats.NumNotComparedForClass + 1;
    return
end
if strcmp(className, 'error')
    stats.NumInvariantsOnly = stats.NumInvariantsOnly + 1;
    return
end
if ~isempty(setxor(findingCodes, expectedCodes))
    tally = fcn_INTERNAL_note(tally, '6.8: the findings are not the ones the facts hold', combo, lists, sprintf('%s; expected [%s]', shown, strjoin(expectedCodes, ',')));
    stats.NumNotComparedForClass = stats.NumNotComparedForClass + 1;
    return
end

% The whole state, where the rules give it: the seven flags as the other
% facts give them
if any(combo(17:24) ~= 1)
    stats.NumInvariantsOnly = stats.NumInvariantsOnly + 1;
    return
end
flagSkipStepSeven = false;   % (step 7 is compared everywhere since ruling RL49: ON08 changes no step's word)
candidates = fcn_INTERNAL_expectedStates(combo, lists, []);
best = [];
bestDifferences = cell(0, 2);
for ithCandidate = 1:numel(candidates)
    differences = fcn_INTERNAL_compare(candidates(ithCandidate), actual, flagSkipStepSeven);
    if isempty(best) || size(differences, 1) < size(bestDifferences, 1)
        best = ithCandidate;
        bestDifferences = differences;
    end
    if isempty(differences)
        break
    end
end
stats.NumComparedInFull = stats.NumComparedInFull + 1;
if strcmp(candidates(best).HereKind, 'none')
    stats.NumHereNotFixed = stats.NumHereNotFixed + 1;
end
if isempty(bestDifferences)
    for ithChoice = 1:numel(candidates(best).Choices)
        stats = fcn_INTERNAL_countChoice(stats, candidates(best).Choices{ithChoice});
    end
else
    stats.NumWithDifferences = stats.NumWithDifferences + 1;
    for ithDifference = 1:size(bestDifferences, 1)
        tally = fcn_INTERNAL_note(tally, bestDifferences{ithDifference, 1}, combo, lists, ...
            sprintf('%s; %s', shown, bestDifferences{ithDifference, 2}));
    end
end
end % Ends fcn_INTERNAL_runOne

%% fcn_INTERNAL_newTally
function tally = fcn_INTERNAL_newTally()
% The mismatches: a count per kind, and the first five examples of each
tally = struct();
tally.Count = containers.Map('KeyType', 'char', 'ValueType', 'double');
tally.Examples = containers.Map('KeyType', 'char', 'ValueType', 'any');
tally.Order = cell(1, 0);
end % Ends fcn_INTERNAL_newTally

%% fcn_INTERNAL_note
function tally = fcn_INTERNAL_note(tally, kind, combo, lists, detail)
% One mismatch of a kind: counted; kept as an example, with the facts
% that made it, while the kind has fewer than five
if ~isKey(tally.Count, kind)
    tally.Count(kind) = 0;
    tally.Examples(kind) = cell(1, 0);
    tally.Order{end+1} = kind;
end
tally.Count(kind) = tally.Count(kind) + 1;
if tally.Count(kind) <= 5
    examples = tally.Examples(kind);
    examples{end+1} = sprintf('FACTS: %s\n        GOT: %s', fcn_INTERNAL_describe(combo, lists), detail);
    tally.Examples(kind) = examples;
end
end % Ends fcn_INTERNAL_note

%% fcn_INTERNAL_tallyTotal
function total = fcn_INTERNAL_tallyTotal(tally)
% The number of mismatches so far, of every kind
total = 0;
if tally.Count.Count > 0
    total = sum(cell2mat(values(tally.Count)));
end
end % Ends fcn_INTERNAL_tallyTotal

%% fcn_INTERNAL_printTally
function total = fcn_INTERNAL_printTally(tally)
% Prints each kind of mismatch with its count and its first five
% examples, and returns the total
total = fcn_INTERNAL_tallyTotal(tally);
fprintf(1, 'MISMATCHES: %d, of %d kind(s)\n', total, numel(tally.Order));
for ithKind = 1:numel(tally.Order)
    kind = tally.Order{ithKind};
    fprintf(1, '  %7d  %s\n', tally.Count(kind), kind);
end
for ithKind = 1:numel(tally.Order)
    kind = tally.Order{ithKind};
    examples = tally.Examples(kind);
    fprintf(1, '\nKIND: %s (%d in all; the first %d)\n', kind, tally.Count(kind), numel(examples));
    for ithExample = 1:numel(examples)
        fprintf(1, '  %d. %s\n', ithExample, examples{ithExample});
    end
end
end % Ends fcn_INTERNAL_printTally

%% fcn_INTERNAL_newStats
function stats = fcn_INTERNAL_newStats()
% The counts the net prints besides the mismatches (what was compared)
stats = struct();
stats.Class = struct('nominal', 0, 'offNominal', 0, 'error', 0);
stats.NumComparedInFull = 0;
stats.NumWithDifferences = 0;
stats.NumInvariantsOnly = 0;
stats.NumClassNotFixed = 0;
stats.NumNotComparedForClass = 0;
stats.NumHereNotFixed = 0;
stats.NumAllowedCalls = 0;
stats.NumAllowedCompared = 0;
stats.NumQuickTried = 0;
stats.CannotStart = 0;
stats.NoState = 0;
stats.Choices = containers.Map('KeyType', 'char', 'ValueType', 'double');
end % Ends fcn_INTERNAL_newStats

%% fcn_INTERNAL_countChoice
function stats = fcn_INTERNAL_countChoice(stats, choice)
% One more combination that matched under this reading of the rules
if ~isKey(stats.Choices, choice)
    stats.Choices(choice) = 0;
end
stats.Choices(choice) = stats.Choices(choice) + 1;
end % Ends fcn_INTERNAL_countChoice

%% fcn_INTERNAL_printStats
function fcn_INTERNAL_printStats(stats)
% Prints what was compared, and which reading the functions gave where
% the design allows more than one
fprintf(1, 'Classes returned: nominal %d, offNominal %d, error %d\n', stats.Class.nominal, stats.Class.offNominal, stats.Class.error);
fprintf(1, 'The whole state compared with the rules: %d combination(s), of which %d differ\n', stats.NumComparedInFull, stats.NumWithDifferences);
fprintf(1, 'Only the rules for every combination (class error as expected, or one of the seven flags set against the other facts): %d\n', stats.NumInvariantsOnly);
fprintf(1, 'Only the rules for every combination (the design does not fix the class: kind other, or no mesh beside other files): %d\n', stats.NumClassNotFixed);
fprintf(1, 'State not compared because the class or a finding was not the expected one: %d\n', stats.NumNotComparedForClass);
fprintf(1, 'YouAreHere not compared (nothing left to do: A7): %d\n', stats.NumHereNotFixed);
fprintf(1, 'Calls of allowed: %d, compared with the table: %d\n', stats.NumAllowedCalls, stats.NumAllowedCompared);
fprintf(1, 'Combinations also tried at depth quick: %d\n', stats.NumQuickTried);
fprintf(1, 'Steps with State cannotStart: %d; steps and gates with no state: %d\n', stats.CannotStart, stats.NoState);
choices = keys(stats.Choices);
fprintf(1, 'Where the design allows more than one reading, the reading that matched (combinations that matched in full):\n');
for ithChoice = 1:numel(choices)
    fprintf(1, '  %7d  %s\n', stats.Choices(choices{ithChoice}), choices{ithChoice});
end
end % Ends fcn_INTERNAL_printStats

%% fcn_INTERNAL_describe
function text = fcn_INTERNAL_describe(combo, lists)
% A combination in words, for a mismatch's example: the first eight
% facts always, the others only where they are not nominal
gateOne = lists.Gate(combo(1));
gateTwo = lists.Gate(combo(2));
text = sprintf(['gate 1: check %s, answer ''%s'', fingerprint matches %d; gate 2: check %s, answer ''%s'', fingerprint matches %d; flips %s; build record %s; ' ...
    'step 4 %s; lamps %s; review %s; approval %s; kind %s'], ...
    gateOne.Check, gateOne.Answer, gateOne.FlagMatch, gateTwo.Check, gateTwo.Answer, gateTwo.FlagMatch, lists.Flips{combo(3)}, lists.Build{combo(4)}, ...
    lists.Step4{combo(5)}, lists.Lamps{combo(6)}, lists.Review{combo(7)}, lists.Approval{combo(8)}, lists.Kind{combo(9)});
others = {'no stage-1 cache', 'library changed', 'no start record', 'no mesh', 'nothing uncommitted'};
for ithOther = 1:5
    if combo(9 + ithOther) == 2
        text = [text '; ' others{ithOther}]; %#ok<AGROW>
    end
end
if combo(15) ~= 1
    text = [text '; damage ' lists.Damage{combo(15)}];
end
if combo(16) == 2
    text = [text '; gate 1''s answer has no fingerprint'];
end
for ithFlag = 1:8
    if combo(16 + ithFlag) ~= 1
        text = sprintf('%s; flag %s: %s', text, lists.FlagWords{ithFlag}, lists.FlagValues{combo(16 + ithFlag)});
    end
end
if combo(25) ~= 1
    text = [text '; script ' lists.Script{combo(25)}];
end
if all(combo(10:25) == 1)
    text = [text '; the rest nominal'];
end
end % Ends fcn_INTERNAL_describe

%% fcn_INTERNAL_showActual
function text = fcn_INTERNAL_showActual(className, findingCodes, actual)
% What the functions gave, in a line (a gate with FlagHeld has a star; an
% item with no state shows as -)
gateText = actual.GateWord;
stepText = actual.StepWord;
gateText(cellfun(@isempty, gateText)) = {'-'};
stepText(cellfun(@isempty, stepText)) = {'-'};
for ithGate = 1:6
    if actual.GateHeld(ithGate)
        gateText{ithGate} = [gateText{ithGate} '*'];
    end
end
text = sprintf('class %s [%s]; gates (* FlagHeld): %s; steps: %s; open: %s; NumPassed %s; here: %s %s', className, strjoin(findingCodes, ','), ...
    strjoin(gateText, ' '), strjoin(stepText, ' '), mat2str(double(actual.StepOpen)), mat2str(actual.NumPassed), actual.HereKind, mat2str(actual.HereNumber));
end % Ends fcn_INTERNAL_showActual

%% fcn_INTERNAL_show
function text = fcn_INTERNAL_show(value)
% Any value as short text, for a message
if ischar(value)
    text = ['''' value ''''];
elseif isstring(value) && isscalar(value)
    text = ['"' char(value) '"'];
elseif (islogical(value) || isnumeric(value)) && numel(value) <= 4
    text = mat2str(value);
else
    text = sprintf('(a %s, %s)', class(value), mat2str(size(value)));
end
end % Ends fcn_INTERNAL_show

%% fcn_INTERNAL_checkHand
function fcn_INTERNAL_checkHand(candidate, own, held, steps, open, numPassed, hereKind, hereNumber)
% Asserts that one expected state is the one worked out by hand
assert(isequal(candidate.Own, own), 'Self-check: the gates'' own words are %s.', strjoin(candidate.Own, ' '));
assert(isequal(candidate.Held, held), 'Self-check: held is %s.', mat2str(candidate.Held));
assert(isequal(candidate.Steps, steps), 'Self-check: the steps'' words are %s.', strjoin(candidate.Steps, ' '));
assert(isequal(candidate.Open, open), 'Self-check: open is %s.', mat2str(candidate.Open));
assert(candidate.NumPassed == numPassed, 'Self-check: NumPassed is %d.', candidate.NumPassed);
assert(strcmp(candidate.HereKind, hereKind) && candidate.HereNumber == hereNumber, 'Self-check: you are here: %s %d.', candidate.HereKind, candidate.HereNumber);
end % Ends fcn_INTERNAL_checkHand

%% fcn_INTERNAL_checkHandClass
function fcn_INTERNAL_checkHandClass(lists, pairs, className, codes)
% Asserts that the expected class and findings of a combination (the
% nominal one with the Name, index pairs given) are the ones worked out
% by hand
[gotClass, gotCodes] = fcn_INTERNAL_expectedClass(fcn_INTERNAL_combo(lists, pairs{:}), lists);
assert(strcmp(gotClass, className) && isempty(setxor(gotCodes, codes)), 'Self-check of the class: %s [%s].', gotClass, strjoin(gotCodes, ','));
end % Ends fcn_INTERNAL_checkHandClass

%% fcn_INTERNAL_checkHandAllowed
function fcn_INTERNAL_checkHandAllowed(actions, answers, wanted, where)
% Asserts that the table reader's answers are the ones worked out by
% hand: wanted is a list of {action label, 0 or 1}
for ithWanted = 1:size(wanted, 1)
    ithAction = find(strcmp({actions.Label}, wanted{ithWanted, 1}));
    assert(isscalar(ithAction), 'Self-check: no action labelled %s.', wanted{ithWanted, 1});
    assert(answers(ithAction) == logical(wanted{ithWanted, 2}), 'Self-check of the table reader, %s: %s reads as allowed = %d.', where, wanted{ithWanted, 1}, answers(ithAction));
end
end % Ends fcn_INTERNAL_checkHandAllowed
