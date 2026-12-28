function tables = fcn_CarMesh3D_processSteps(options)
% fcn_CarMesh3D_processSteps
% The one home of the tables of the process, as data: the steps and gates
% of the ladder, the review's question keys, the allowed transitions (and
% the forbidden attempts), and the repair table. They are the tables of
% the design file Documents/Documentation_CarMesh3D_processStructure.md,
% sections 6.2 (steps), 6.9 (transitions TR01 to TR16, forbidden FT01 to
% FT06) and 6.8 (repairs), read with Sean's decisions of 2026-12-27
% (D014, D015, D020 to D027, D037) and the lead's rulings RL1 to RL32 of
% its section 11.9. Where a decision or a ruling is newer than the design
% file's table, it is followed and the entry's Note says so.
%
% The function is pure data: it reads no file, opens no window, uses no
% clock and keeps nothing between calls. Two calls give the same result.
% The functions that use the tables (fcn_CarMesh3D_processDecide,
% fcn_CarMesh3D_processAllowed, fcn_CarMesh3D_processClassify) do not call
% this function: whoever calls them hands them the tables (Tables=), so a
% test can hand them a changed table (design file 11.9, ruling CG4).
%
% Rows that a decision or a ruling added, and that the design file's own
% tables do not have yet, say so in their field Decided: step 0 and row
% TR17 (D037), row TR18 (RL27), row TR19 (RL77), row TR20 (a build that
% changes nothing, ruled with RL83), rows TR21 to TR23 (RL79), row TR24
% (RL86).
%
% FORMAT:
%
%       tables = fcn_CarMesh3D_processSteps((FigNum=figNum))
%
% INPUTS:
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      FigNum: if given (and not -1), a count of each table is printed.
%      Nothing is plotted. -1 prints nothing.
%
% OUTPUTS:
%
%      tables: a structure with the fields Steps, Gates, Transitions,
%      Repairs (structure arrays, each 1 by N), ReviewKeys (a list of
%      names), Words (a structure of lists of names) and Version (text).
%      In every table: text is char, a list of
%      names is a 1 by N cell array of char (1 by 0 when empty), a list
%      of numbers is a 1 by N double (1 by 0 when empty), a flag is a
%      scalar logical. Every field is always present. There are no
%      function handles.
%
%      THE STATE WORDS (design file, section 6.3), used exactly:
%           a step:  'cannotStart', 'notDone', 'done', 'outOfDate'
%           a gate:  'notChecked', 'passed', 'failed', 'stale', 'implied'
%      HELD IS NOT A STATE WORD (ruling RL18). It is an overlay on a
%      gate, carried as the flag state.Gates(n).FlagHeld: a gate is held
%      when any gate above it is not 'passed' or 'implied' (rule R7). A
%      held gate keeps its own state word underneath. No list of states
%      in these tables holds 'held'.
%
% ----------------------------------------------------------------------
%      THE RULES OF READING. They bind every function that reads the
%      tables; nothing is left for a caller to check.
%
%      RR1 (RL18). A HELD GATE NEVER SATISFIES GatesPassed OR
%      GatesPassedOrImplied, whatever its own state underneath. So a
%      gate "is passed" for a condition only when its state is 'passed'
%      and it is not held; "passed or implied" likewise.
%
%      RR2 (RL18; R5, D015). Every step's action asks for exactly the
%      gates of that step's OpenWhenGates: every gate before it.
%
%      RR3 (RL29). A step that cannot start is never open. With no built
%      mesh, "you are here" is step 0 (the import); steps 1 to 7 are
%      'cannotStart' and not open. The import itself cannot start while
%      its inputs, the script and the parameters, do not exist (RL53).
%      Step 2 cannot start while the script is known not to replay
%      flips (RL48). A finding's NextWord never replaces 'cannotStart'
%      (RL49).
%
%      RR6 (RL50). state.Steps(n).FlagOpen IS THE LADDER ALONE: every
%      gate of the step's OpenWhenGates 'passed' or 'implied' and not
%      held (RR1), and the step able to start (RR3). It never says
%      whether an action may run: that is allowed's answer, and only
%      allowed's (RR5). A window draws the ladder from FlagOpen and
%      enables a button from allowed.
%
%      RR7 (RL28, RL40, RL45, RL52). NOT KNOWN STAYS NOT KNOWN. An item
%      (a step or a gate) whose rule reads a fact that is not known has
%      no state (empty), and that never turns into a word further down
%      the ladder. A gate that has an answer while its check did not
%      run has no state (an answer with no fingerprint is 'stale' on
%      its own: RL41). AN ACTION ON AN ITEM WITH NO STATE IS REFUSED,
%      the answering of a gate with no state included; so is an action
%      whose condition reads such an item.
%
%      RR4 (R4, and the reviewer's condition 9). Gate 2 is worked out
%      only when gate 1 is 'passed' and step 2 is 'done'. When gate 2 is
%      not worked out it is 'notChecked', except that an answer whose
%      fingerprint differs from a check that ran is 'stale'.
%
%      RR5 (RL19). HOW "ALLOWED" IS READ, for
%      fcn_CarMesh3D_processAllowed(state, action, ...):
%        a. Take the rows with Table 'transition' whose ActionKeys hold
%           the action's key. None: refused (no such action).
%        b. The folder's class (state.Class) must be in the row's
%           Classes. A folder classed error allows only TR12 and TR14.
%        c. THE CLASS RULE (6.8 "fail closed"; RL21). A finding of the
%           state locks the actions on the steps it touches, but only
%           when its row of Repairs has FlagNeedsRepair true, and it
%           never locks the action named in its own ClearedBy, nor the
%           action 'repair'. An action is "on" a step when the step is
%           in the row's Steps (for 'answerGate': the target gate's
%           step; where the alternative used has a Step: that step
%           only). The steps a finding touches: its Steps, and by
%           StepsFrom also the steps of the file or gate its evidence
%           names (see Repairs).
%           AN ACTION ON A STEP WHOSE STATE IS 'cannotStart' IS REFUSED
%           (RL48), as is one on a step or gate with no state (RR7).
%           THE REPAIR ACTION (TR13) is judged for the one finding the
%           caller hands it, by that finding's row of Repairs:
%           - 'findingPresent' is true only when the state holds that
%             finding; a notice handed in by the caller counts as
%             present only for a row with FoundBy 'health' (RL44);
%           - the row must have a RepairKey;
%           - the row must have no RefusedReason: a repair that cannot
%             run yet is refused, and the row's RefusedReason is the
%             reason given (RL67: ON01, until plan step P7);
%           - when the row has FlagNeedsStepGates true, the repair is
%             allowed only when every step in the row's Steps would be
%             open for its own save: every gate of that step's
%             OpenWhenGates 'passed' or 'implied' and not held (RL51).
%        d. Of the row's alternatives (When), take those whose ActionKey
%           is '' or the action's key. If any alternative of the row has
%           a Mode, the caller must name a mode, and only the
%           alternative with that Mode is used: NO MODE NAMED IS REFUSED
%           (RL20). The action is allowed by the row when ALL conditions
%           of one alternative taken hold.
%        e. Every word of When.Flags is read from state.Flags, a
%           structure with one field per word below. A FLAG WHOSE VALUE
%           IS NOT KNOWN (the field is missing or empty) IS REFUSED,
%           with the reason naming the flag. allowed never answers "the
%           caller must check". The same holds for a gate or step whose
%           state is not known (RL28).
%        f. Allowed by one row is allowed. Otherwise refused; the
%           'forbidden' row with the same ActionKey (or 'anyWrite')
%           whose RefusedWhen fits gives the reason. A commit refused
%           only by 'libraryUnchanged' has no forbidden row: its reason
%           is finding ON08 (the library changed) or ON11 (not known: no
%           usable start record). allowed names a finding as the way on
%           only when the state holds it (RL47).
%        g. The state carries the Version of the tables it was made
%           with; allowed refuses a state made with another version. A
%           reader stops on a table word that is not in tables.Words
%           (RL54).
%
%      THE FLAG WORDS of When.Flags, and what each means as a fact (for
%      the builder of the state; state.Flags.<word> is true, false, or
%      empty for "not known"):
%           'inLibrary'        the folder judged is the vehicle's library
%                              copy (state.Kind is 'library')
%           'isWorkingCopy'    the folder judged is a working copy
%                              (state.Kind is 'working')
%           'noWorkingCopy'    the vehicle has no working copy. Known
%                              only when gather was given the vehicle's
%                              other folder
%           'workingCopyWithChanges'  the folder is a working copy and
%                              one file or more differs from the
%                              library's (a commit would have something
%                              to copy)
%           'meshExists'       the built mesh exists and can be read
%           'noMesh'           no built mesh exists
%           'importInputsExist'  the import's inputs, the vehicle's
%                              script and its parameters file, exist
%                              (TR17; RL53)
%           'findingPresent'   the finding the caller hands the repair
%                              is among the state's findings; or its row
%                              has FoundBy 'health' and the caller hands
%                              in its notice (ON02 only: RL44)
%           'libraryUnchanged' the comparison of the library's
%                              fingerprints now with the working copy's
%                              start record WAS MADE and found no
%                              watched file changed. No start record, or
%                              no library folder given: not known, so
%                              refused (RL24)
%
% ----------------------------------------------------------------------
%      tables.Version: text, the date of the tables and a letter:
%      '2026-12-28d' (row TR24, ruling RL86). '2026-12-27d' (b: rulings RL1 to RL10; c: rulings RL18 to RL32;
%      d: rulings RL40 to RL54). '2026-12-28a': row TR01 by ruling RL72
%      (the flips' rested-on record may change; it need not).
%      '2026-12-28b': row TR19 by ruling RL77 (the same flips saved
%      again on changed covers). '2026-12-28c': Steps.BuildInputs (RL66);
%      row TR08's lists and the name 'Stage1RestedOn' (RL83); rows TR20
%      to TR23, the repeats that change nothing (RL79); the repairs' own
%      MustChange, MayChange, MustNotChange and JournalLines (RL81) and
%      RefusedReason (RL67)
%
% ----------------------------------------------------------------------
%      tables.Words: the lists of words a reader of the tables checks a
%      word against, so that no reader keeps a list of its own (RL54).
%      Each is a list of names. Every word used anywhere in the tables
%      is in its list, and every entry is used (a test checks both):
%           StepStates:    'cannotStart', 'notDone', 'done', 'outOfDate'
%           GateStates:    'notChecked', 'passed', 'failed', 'stale',
%                          'implied'
%           Flags:         the nine flag words of When.Flags: 'inLibrary',
%                          'isWorkingCopy', 'noWorkingCopy',
%                          'workingCopyWithChanges', 'meshExists',
%                          'noMesh', 'importInputsExist',
%                          'findingPresent', 'libraryUnchanged'
%           ActionKeys:    the fifteen action keys, 'anyWrite' included
%                          (listed at Transitions.ActionKey)
%           RefusedWhen:   'targetGateHeld', 'gateNotPassed',
%                          'libraryWriteNotCommit', 'classError',
%                          'writerRefusesData'
%           StepsFrom:     'fixed', 'file', 'gate'
%           Classes:       'nominal', 'offNominal', 'error'
%           StateChangeIf: 'answered' (the one condition in use; ''
%                          means "always" and is not in the list)
%
% ----------------------------------------------------------------------
%      tables.ReviewKeys: the keys of the review's questions (step 6), a
%      list of names, in the order asked: {'overall', 'labels',
%      'patchyLabels', 'normals', 'headlights', 'brakeLights',
%      'realism'}. They are the keys fcn_CarMesh3D_reviewChecks returns;
%      a test compares the two. Step 6 is 'done' when one review question
%      or more is answered; a key in the answers file that is neither a
%      gate's Key nor one of these is error ERR04 (ruling RL27).
%
% ----------------------------------------------------------------------
%      tables.Steps: 1 by 8, in order: step 0 (the import, before the
%      ladder), then the ladder's steps 1 to 7. Fields:
%
%           Number: 0 to 7
%
%           Key: a short name for code: 'importModel', 'chooseVehicle',
%           'turnFaces', 'buildMesh', 'nameLamps', 'wireLamps',
%           'reviewGates', 'saveToLibrary'
%
%           Name: the step as the window says it ('Build the mesh')
%
%           FileIs: what "its file is saved" means for this step, in
%           words (6.2, the column "Its file is")
%
%           Files: the watched files that belong to the step, by the
%           names fcn_CarMesh3D_recordFingerprints gives them (from
%           'Labels', 'Flips', 'Script', 'Parameters', 'RawMesh',
%           'Mesh'): steps 1 and 4 {'Labels'}; step 2 {'Flips'}; step 3
%           {'Script', 'Parameters', 'RawMesh', 'Mesh'}; the others
%           none. This is the one list of "which file is which step's"
%           (RL31): finding ON08 and a repair row's StepsFrom 'file' use
%           it. It is NOT the list of the build's inputs: that is
%           BuildInputs
%
%           BuildInputs: for step 3, the five inputs of the build, by
%           the names the build record
%           (fcn_CarMesh3D_recordBuildInputs) and
%           fcn_CarMesh3D_recordFingerprints give them: {'Labels',
%           'Flips', 'Script', 'Parameters', 'RawMesh'} (ruling RL66).
%           Empty for every other step. fcn_CarMesh3D_processDecide
%           reads it for 'BuildInputs' of OutOfDateBy: step 3 is out of
%           date when one of these differs from the build record's
%
%           FlagOnLadder: true for steps 1 to 7; false for step 0
%
%           Gate: the number of the gate that belongs to this step; 0
%           when it has none (steps 0 and 7)
%
%           OpenWhenGates: the gates that must each be 'passed' or
%           'implied', and not held, for the step to be open (rule R5:
%           every gate before it; step 7 needs all six; steps 0 and 1
%           need none). A step that cannot start is never open (RR3)
%
%           OutOfDateBy: what makes a done step 'outOfDate', as names:
%                'Covers'        the covers' fingerprint differs from the
%                                one the flips were saved against (R8)
%                'BuildInputs'   an input's fingerprint differs from the
%                                build record's (6.2, 6.3, TR08)
%                'ReviewAnswers' the review's answers' fingerprints (R8)
%                'LampUnits'     the lamp functions name a unit the labels
%                                do not give, or miss one (RL22)
%           Empty where the design file names nothing
%
%           States: the state words this step may have
%
%           Decided: '' for a row of the design file's table; else the
%           decision or ruling that added it and "not yet in the design
%           file's table(s)"
%
%           Note: '' or what the design file leaves unclear for this step
%
%      Example entry, tables.Steps(4):
%           Number 3, Key 'buildMesh', Name 'Build the mesh',
%           FileIs 'the built mesh and its input record',
%           Files {'Script','Parameters','RawMesh','Mesh'},
%           BuildInputs {'Labels','Flips','Script','Parameters','RawMesh'},
%           FlagOnLadder true, Gate 3, OpenWhenGates [1 2],
%           OutOfDateBy {'BuildInputs'},
%           States {'cannotStart','notDone','done','outOfDate'},
%           Decided '', Note ''
%
% ----------------------------------------------------------------------
%      tables.Gates: 1 by 6, in order, gates 1 to 6. Fields:
%
%           Number: 1 to 6
%
%           Key: the gate's key in the answers file: 'lampsAndGlass'
%           (gate 1), 'faceDirections' (gate 2); '' for gates 3 to 6,
%           which have no answer of their own
%
%           Step: the step the gate belongs to (the same number)
%
%           Question: the question the gate asks
%
%           Check: 'automatic' (the gate has an assessment with an
%           automatic check, and a saved answer: rules R1, R2) or
%           'implied' (no check is built: rule R3). Only an automatic
%           gate can be answered (RL26)
%
%           Assessment: the name of the assessment function, as text; ''
%           for an implied gate
%
%           RestsOn: what the gate's answer rests on (rule R9), as names:
%           'Covers' (the covers' fingerprint), 'Flips' (the saved face
%           flips), 'Names' (the names' fingerprint). Gate 1 {'Covers'};
%           gate 2 {'Flips','Covers'}; gate 4 {'Names'}; else empty
%
%           ImpliedNeeds: for an implied gate, what must hold for it to
%           be 'implied' (rule R3), as names: 'stepDone' (its step is
%           'done'), 'reviewApproved' (gate 6 only: the review is
%           approved), 'approvalRestsOnCurrent' (gate 6 only: the
%           fingerprints the approval rested on are today's; ruling
%           RL3). Empty for an automatic gate
%
%           WorkedOutGates, WorkedOutSteps: the gate is worked out only
%           when these gates are 'passed' and these steps are 'done'
%           (rule R4: gate 2 needs gate 1 and step 2; see RR4 for what
%           it is when not worked out). Empty for the rest
%
%           FixIfNo: what the window offers when the answer is No
%
%           FixStep: the step that fix opens; 0 for gate 6 ("back to that
%           gate")
%
%           States: the state words this gate may have. An automatic
%           gate: 'notChecked', 'passed', 'failed', 'stale'. An implied
%           gate (gate 4 too): 'notChecked', 'implied'. Held is not
%           among them: it is the overlay FlagHeld (RL18)
%
%           Note: '' or what the design file leaves unclear
%
%      Example entry, tables.Gates(2):
%           Number 2, Key 'faceDirections', Step 2,
%           Question 'Do all faces point out?', Check 'automatic',
%           Assessment 'fcn_CarMesh3D_assess_faceDirections',
%           RestsOn {'Flips','Covers'}, ImpliedNeeds {},
%           WorkedOutGates 1, WorkedOutSteps 2,
%           FixIfNo 'Turn faces outward', FixStep 2,
%           States {'notChecked','passed','failed','stale'}, Note ''
%
% ----------------------------------------------------------------------
%      tables.Transitions: 1 by 30: TR01 to TR24, then FT01 to FT06.
%      Fields:
%
%           ID: 'TR01' to 'TR24', 'FT01' to 'FT06'
%
%           Table: 'transition' (an allowed action) or 'forbidden' (an
%           attempt that must be refused and must write nothing)
%
%           Action: the action in the design file's words
%
%           ActionKey: the action's name for code. Several rows may share
%           one (they are told apart by Variant). The keys:
%                'makeWorkingCopy' (TR01)    'saveLabelEdits' (TR02, TR03, TR16)
%                'answerGate' (TR04 to TR06, TR21, FT01)
%                'saveFaceFlips' (TR07, TR19, FT03; and TR03)
%                'build' (TR08, TR20, TR24, FT02)
%                'saveLampFunctions' (TR09; and TR03)
%                'approveReview' (TR10, TR23)
%                'commit' (TR11)             'discard' (TR12)
%                'repair' (TR13)             'setAside' (TR14)
%                'resume' (TR15)             'importModel' (TR17)
%                'saveReviewAnswers' (TR18, TR22)
%                'anyWrite' (FT04 to FT06: any action that writes)
%
%           ActionKeys: every action key the row covers, a list of
%           names. For all rows but TR03 it holds the one ActionKey.
%           TR03 (a save with nothing changed) covers three:
%           {'saveLabelEdits', 'saveFaceFlips', 'saveLampFunctions'};
%           its ActionKey is the first. To find the rows of an action,
%           look in ActionKeys
%
%           Variant: '' or what tells this row from the others of its
%           ActionKey. It is an outcome, known only once the action is
%           worked out, so it never decides whether the action is
%           allowed: 'coversChanged' (TR02), 'nothingChanged' (TR03,
%           TR20, TR21, TR22, TR23), 'coversSame' (TR16),
%           'yesCheckPasses' (TR04), 'yesCheckFails' (TR05), 'no' (TR06),
%           'flipsSameCoversChanged' (TR19), 'recordsRefreshed' (TR24)
%
%           HOW THE BUILD ACTION FINDS ROW TR24 (RL86): the Runner returned
%           without error, a built mesh is readable, the mesh's fingerprint
%           is what it was before the build, and the build record is missing
%           or does not match the five inputs (Steps.BuildInputs of step 3).
%           The action then writes the build record, the stage-1 cache's
%           rested-on record and its one journal line, as for TR08
%
%           A REPEAT THAT CHANGES NOTHING (ruling RL79) is not a
%           refusal, and every save, answer and build has a row for it,
%           with the Variant 'nothingChanged': TR03 for the three saves
%           of edit files (saveLabelEdits, saveFaceFlips,
%           saveLampFunctions), TR20 for 'build', TR21 for 'answerGate',
%           TR22 for 'saveReviewAnswers', TR23 for 'approveReview'. Each
%           is allowed exactly when the same action with a change would
%           be (the same When), has FlagWrites false and JournalLines 0,
%           and names no state change. TR03, TR21, TR22 and TR23 promise
%           that nothing at all changes ('Everything'). An action finds
%           the row by its own ActionKey and the Variant
%           'nothingChanged', and hands its ID to
%           fcn_CarMesh3D_actionEnd (info.RowID) when what it was given
%           equals what is saved, so that its writer wrote nothing:
%             TR21  the answer given is the gate's saved answer, resting
%                   on the same fingerprint;
%             TR22  every review answer given is the saved one, resting
%                   on the same fingerprints;
%             TR23  the review is already approved, resting on the same
%                   fingerprints.
%
%           HOW THE BUILD ACTION FINDS ROW TR20 (a build that changes
%           nothing). It is known only AFTER the Runner (the vehicle's
%           script) returns: the built mesh's fingerprint is what it was
%           before the Runner, and the five inputs' fingerprints
%           (Steps.BuildInputs of step 3) are those the build record
%           already holds. Then nothing is written by the action: no
%           build record, no rested-on record, no journal line of its
%           own. The row promises that the built mesh, the labels, the
%           flips, the lamp functions, the answers and the library's
%           copy do not change. A line the vehicle's script itself wrote
%           in the journal is handed to end as info.ScriptLines. (The
%           mesh as it was, with inputs that differ from the record's,
%           is NOT this row: the build did not build, and the action
%           says so.)
%
%           HOW AN ACTION FINDS ITS ROW FOR 'saveFaceFlips' (RL77). The
%           three rows are allowed under the same conditions, so the
%           action first asks whether the save is allowed, and then
%           takes the row by what it was given and what the facts say:
%             1. the flips given differ from the saved flips: TR07
%                (Variant '');
%             2. the flips given EQUAL the saved flips, the covers are
%                known (facts.LabelFingerprintsKnown), the flips have a
%                rested-on record that holds covers
%                (facts.FaceFlips.CoversFingerprint is not empty), and
%                those covers DIFFER from the covers of now
%                (facts.LabelFingerprints.Covers): TR19 (Variant
%                'flipsSameCoversChanged'). It writes only the record,
%                with the covers of now, and one journal line;
%             3. otherwise (the same flips, and the covers the same, or
%                not known, or no record to compare with): TR03
%                (Variant 'nothingChanged'): nothing is written.
%           The row is found by its ActionKey and Variant, never by its
%           place in the table
%
%           FlagWrites: true if the action writes to the folder
%
%           When: "allowed when", as data: a 1 by N structure array of
%           alternatives (1 by 0 for a forbidden row), read by RR5.
%           Fields of each:
%                Mode: '' or the mode the alternative is for. For
%                'saveLabelEdits': 'markCovers' (the painter as step 1's
%                editor) or 'nameLamps' (as step 4's). A row that has an
%                alternative with a Mode is refused when the caller
%                names no mode (RL20)
%                ActionKey: '' (the alternative is for every key of the
%                row), or the one key of ActionKeys it is for (TR03
%                only). An alternative with a key is used only for that
%                action
%                Step: the step the alternative belongs to, where the
%                row has several alternatives (1 or 4 for the two modes;
%                in TR03 also 2 for the flips and 5 for the lamp
%                functions); else empty
%                FlagAlways: true if nothing is asked. No row sets it
%                since ruling RL19 (discard asks for a working copy)
%                GatesPassed: gates that must each be 'passed' and not
%                held (RR1)
%                GatesPassedOrImplied: gates that must each be 'passed'
%                or 'implied', and not held (RR1)
%                FlagTargetGateNotHeld: true if the gate the action is
%                about (given by the caller) must not be held
%                FlagTargetStepDone: true if that gate's step must be
%                'done'
%                FlagTargetGateAutomatic: true if that gate's Check must
%                be 'automatic' (RL26: a gate with no check cannot be
%                answered). True on TR04, TR05, TR06
%                StepsDone: steps that must each be 'done'
%                Flags: flag words that must each be true, read from
%                state.Flags (RR5 e; the words and their meanings are
%                listed there)
%
%           AllowedWhenText: the "allowed when", in words; for a
%           forbidden row, the attempt
%
%           Classes: the classes of folder (6.8) in which the row may
%           run: from 'nominal', 'offNominal', 'error'. Empty for a
%           forbidden row. Only TR12 (discard) and TR14 (set aside) have
%           'error' (ruling RL4). The class rule is RR5 c
%
%           Steps: the steps the action works on (for the class rule).
%           For 'answerGate' it is empty: the step is the target gate's.
%           For 'saveLabelEdits' it is [1 4]: the step is the mode's.
%           For TR03 it is [1 2 4 5]: the step is the alternative's
%
%           MustChange, MustNotChange, MayChange: what the action must
%           change, must not change, and may change (it is written only
%           under a condition its Note gives), as names:
%                files of the working copy: 'Labels', 'Flips', 'Lamps',
%                'Mesh', 'Answers', 'BuildRecord', 'Journal' (the seven
%                of fcn_CarMesh3D_processCases), 'Derived' (the files a
%                build makes besides the mesh, the stage-1 cache among
%                them), 'RawMesh' (the raw mesh an import makes),
%                'StartRecord' (the record of what the working copy
%                started from: D023), 'RestedOn' (the record of what the
%                flips were saved against: CG18, CG30), 'Stage1RestedOn'
%                (the record of what the stage-1 cache was made from,
%                checks\stage1RestedOn_<ID>.mat, written by a build
%                through fcn_CarMesh3D_recordRestedOn, kind 'stage1':
%                rulings RL69, RL83)
%                'WorkingCopy'    the working copy as a whole (made, made
%                                 fresh, or gone)
%                'Library'        any file of the library copy
%                'SetAsideFolder' a set-aside folder is made (a rename)
%                'SetAsideFiles'  every file inside the set-aside folder
%                'Everything'     every file of both copies
%           'Journal' is in MustChange when JournalLines is 1. When it
%           is 0, 'Journal' is in MustNotChange, unless 'Everything' is
%           there or 'WorkingCopy' is in MustChange (TR12: the copy's
%           journal goes with the copy). No name is in two of the lists
%
%           StateChanges: what the action must do to the states, a 1 by N
%           structure array (1 by 0 when the row names none). Fields:
%                Kind: 'gate' or 'step'
%                Number: its number. For a gate also: 0, the gate the
%                action is about; -1, every gate below that gate
%                From: the states it applies from; empty means from any
%                To: the state word it must reach; '' means "the state
%                the rules of decide give" (the row names the item and
%                no word)
%                If: '' (always), or a word of Words.StateChangeIf:
%                'answered' (only if the gate had an answer). (The word
%                'answeredAndNamesChanged' is gone from the tables until
%                gate 4 has a check: ruling RL2)
%                FlagHeld: true if the gates named must be held after
%                the action (the overlay: state.Gates(n).FlagHeld is
%                true; their own state stays underneath). TR06 only.
%                False says nothing about the overlay
%
%           GatesKeep: gates whose state and answer must not change
%
%           JournalLines: 1 when exactly one journal line must be
%           written (in the working copy; for TR11 and TR14 see their
%           Notes); 0 when none is written. Every row has 1 or 0
%
%           MustChangeText, MustNotChangeText: the design file's two
%           columns, in words
%
%           RefusedWhen: for a forbidden row, the reason as a key:
%           'targetGateHeld' (FT01), 'gateNotPassed' (FT02, FT03),
%           'libraryWriteNotCommit' (FT04), 'classError' (FT05),
%           'writerRefusesData' (FT06). '' for a transition row
%
%           RefusedGate: for 'gateNotPassed', the list of gates any one
%           of which refuses the action when it is not 'passed' or is
%           held (FT02: [1 2]; FT03: 1); else empty
%
%           Why: for a forbidden row, the design file's "Why refused"
%
%           Mirrors: for a forbidden row, the transition rows it is the
%           refused side of
%
%           Source: the questions, decisions and rulings the row rests on
%
%           Decided: as in Steps
%
%           Note: '' or what is unclear, or where a decision or ruling is
%           newer than the design file's row
%
%      Example entry, tables.Transitions(8):
%           ID 'TR08', Table 'transition', Action 'build',
%           ActionKey 'build', ActionKeys {'build'}, Variant '',
%           FlagWrites true,
%           When: one alternative, GatesPassed [1 2], Flags
%           {'isWorkingCopy'}, everything else empty or false,
%           AllowedWhenText 'gates 1 and 2 passed, in a working copy',
%           Classes {'nominal','offNominal'}, Steps 3,
%           MustChange {'Mesh','Derived','Journal'},
%           MustNotChange {'Labels','Flips','Lamps','Answers'},
%           MayChange {'BuildRecord','Stage1RestedOn'},
%           StateChanges: (step 3, from any, to 'done'), (gate 3, from
%           any, to 'implied'), each with If '' and FlagHeld false,
%           GatesKeep [1 2], JournalLines 1, RefusedWhen '',
%           RefusedGate [], Why '', Mirrors {}, Source 'R5; ...',
%           Decided ''
%
% ----------------------------------------------------------------------
%      tables.Repairs: 1 by 9: ON01, ON02, ON04, ON05, ON06, ON08, ON09,
%      ON10, ON11 (ON03 and ON07 were withdrawn). Fields:
%
%           Code: 'ON01' ...
%
%           EvidenceClass: the letter the design file's table gives the
%           row: 'S' (seen in the survey of the real folders), 'C' (not
%           seen; a transition case can make it), 'E' (still a guess).
%           It is NOT the class of a folder
%
%           Finding: what is seen, in the design file's words
%
%           NextTo: the nominal state the folder is next to, in words
%
%           NextKind, NextNumber, NextWord: the same as data, where the
%           row names one item's state: Kind 'gate' or 'step' ('' where
%           the row names none), its number (0: the gate the evidence
%           names; empty where the row names no item), and the state
%           word. A finding's NextWord never replaces 'cannotStart'
%           (RL49). ON08 names no item: it changes no step's word
%
%           Repair: the repair, in words
%
%           RepairKey: the name of the repair for the action 'repair'
%           (TR13), '' when the finding has no repair of its own:
%           'rebuildStage1' (ON01), 'journalNote' (ON02), '' (ON04),
%           'removeEdit' (ON05), 'dropFlips' (ON06), 'setAsideAndRecopy'
%           (ON08), 'buildAgain' (ON09), 'regenerateScript' (ON10),
%           'writeStartRecord' (ON11)
%
%           ClearedBy: the ActionKey of the ordinary action that clears
%           the finding, or '' when only its repair (through TR13) does:
%           'answerGate' (ON04), 'saveLabelEdits' (ON05),
%           'saveFaceFlips' (ON06), 'build' (ON09); '' for ON01, ON02,
%           ON08, ON10, ON11. A finding never locks its own ClearedBy
%           action, nor the action 'repair' (RR5 c)
%
%           FlagNeedsRepair: false where the row says "none needed"
%           (ON04). A finding whose row has it false locks nothing
%           (RR5 c)
%
%           FlagNeedsStepGates: true if the repair changes a step's own
%           file, and so needs the gates of that step as the step's own
%           save does (RL51; rule at RR5 c): ON05 (removeEdit) and ON06
%           (dropFlips). False for the rest: repairs of derived files
%           and of records need no gate
%
%           FlagAsks: true if the repair asks the person first
%
%           Steps: the steps the finding touches. The design file's
%           table has no such column: these are read from each row's
%           words (ruling RL8 lets the reading stand)
%
%           StepsFrom: 'fixed' (Steps holds them all), 'file' (also the
%           steps whose Files, in tables.Steps, hold the file the
%           evidence names), 'gate' (the step of the gate the evidence
%           names)
%
%           FoundBy: 'classify', or 'health' (ON02: found by the separate
%           folder-health check, never by gather, classify or decide, so
%           it is never among a state's findings and locks nothing; its
%           notice is handed to the repair by the caller: D022, RL25)
%
%           FlagDetectable: true if some fact can show the finding
%           today; false for ON09 (no fact shows an interrupted save or
%           build until the actions of P4 leave a marker, so classify
%           does not report it before then: ruling RL8)
%
%           Facts: the fields of the facts (design file 11.9) that can
%           show the finding, as text. A pointer for the reader, not a
%           rule
%
%           Transition: the row of the transitions table a repair is:
%           'TR13'
%
%           MustChange, MayChange, MustNotChange, JournalLines: what
%           THIS repair must change, may change and must not change,
%           and how many journal lines of its own it writes (ruling
%           RL81), with the names and the meanings the transitions use
%           (see Transitions; 'Journal' is in MustChange when
%           JournalLines is 1). fcn_CarMesh3D_actionEnd checks a repair
%           against these lists of its Repairs row, and against row
%           TR13's MustNotChange {'Library'}, which holds for every
%           repair and is not repeated here. No name is in two of a
%           row's lists. A repair that is refused (ON01 until P7; ON04,
%           which has no repair; ON09 and ON10, which the repair action
%           does not make) has empty lists and JournalLines 0:
%                ON02  MustChange {'Journal'}; MustNotChange {'Labels',
%                      'Flips', 'Lamps', 'Mesh', 'Answers'}: its one
%                      line is the journal note itself
%                ON05  MustChange {'Labels', 'Journal'}; MustNotChange
%                      {'Flips', 'Mesh', 'Answers'}
%                ON06  MustChange {'Flips', 'Journal'}; MayChange
%                      {'RestedOn'} (the flips' rested-on record is
%                      carried to the new flips only when it was a
%                      record of the flips as they were; the row's own
%                      words do not call for it); MustNotChange
%                      {'Labels', 'Answers'}
%                ON08  as row TR14: MustChange {'SetAsideFolder',
%                      'WorkingCopy', 'StartRecord', 'Journal'};
%                      MayChange {'BuildRecord', 'RestedOn'} (what
%                      making the fresh copy may write: row TR01);
%                      MustNotChange {'SetAsideFiles'}
%                ON11  MustChange {'StartRecord', 'Journal'};
%                      MustNotChange {'Labels', 'Flips', 'Lamps',
%                      'Mesh', 'Answers'}
%
%           RefusedReason: '' for a repair that may run; else why it
%           cannot run yet, in words. fcn_CarMesh3D_processAllowed
%           refuses the repair of such a row and gives these words as
%           the reason (RR5 c). ON01 only: 'making the stage-1 cache
%           alone is not built yet (P7)' (ruling RL67)
%
%           From: the design file's column "From"
%
%           Note: '' or what is unclear
%
%      Example entry, tables.Repairs(5):
%           Code 'ON06', EvidenceClass 'C',
%           Finding 'saved flips that match no face of the mesh ...',
%           NextTo 'Turn faces outward: out of date',
%           NextKind 'step', NextNumber 2, NextWord 'outOfDate',
%           Repair 'show the unmatched flips; drop them or redo the step',
%           RepairKey 'dropFlips', ClearedBy 'saveFaceFlips',
%           FlagNeedsRepair true, FlagNeedsStepGates true,
%           FlagAsks true, Steps 2,
%           StepsFrom 'fixed', FoundBy 'classify', FlagDetectable true,
%           Facts {'FaceFlips.NumMissing'}, Transition 'TR13',
%           MustChange {'Flips','Journal'}, MayChange {'RestedOn'},
%           MustNotChange {'Labels','Answers'}, JournalLines 1,
%           RefusedReason '', From 'W023, B001', Note ''
%
% DEPENDENCIES:
%
%      (none)
%
% EXAMPLES:
%
%       tables = fcn_CarMesh3D_processSteps;
%       buildRow = tables.Transitions(strcmp({tables.Transitions.ID}, 'TR08'));
%
%       See the script: script_test_fcn_CarMesh3D_processSteps.m
%       for a full test suite.
%
% This function was written on 2026_12_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processSteps
%   % * First write (drafted with Claude): the steps and gates of the
%   %   % design file's section 6.2, the transitions of 6.9 and the
%   %   % repair table of 6.8, as data; step 0 and row TR17 from D037
%   % * Version 2026-12-27b (drafted with Claude): the lead's rulings
%   %   % RL1 to RL10 of the design file's section 11.9. TR17 filled in;
%   %   % gate 4 has no 'stale'; gate 6 needs 'approvalRestsOnCurrent';
%   %   % TR12 and TR14 run on an error folder; TR03 covers the three
%   %   % saves (new fields ActionKeys, When.ActionKey); every row says
%   %   % its journal lines; TR11 needs 'libraryUnchanged'; new repair
%   %   % field FlagDetectable; name 'RawMesh'
%   % * Version 2026-12-27c (drafted with Claude): the rulings RL18 to
%   %   % RL32 and the reviewer's conditions. Held is an overlay, in no
%   %   % list of states (StateChanges.FlagHeld); every step's action
%   %   % asks for exactly its step's gates; every row that writes asks
%   %   % for a working copy ('isWorkingCopy'); the rules of reading are
%   %   % in the header (RR1 to RR5); repairs gain RepairKey and
%   %   % ClearedBy; ON07 withdrawn, ON11 added, ON01 has a repair; TR13
%   %   % runs in a nominal folder too; When.FlagTargetGateAutomatic;
%   %   % tables.ReviewKeys, Gates.Key and row TR18; Steps.Files;
%   %   % MayChange and the names 'RestedOn'; TR14 writes a journal line
%   % * Version 2026-12-27d (drafted with Claude): the rulings RL40 to
%   %   % RL54. ON08 names no item's state; repairs gain
%   %   % FlagNeedsStepGates; ON01 and ON11 widened (RL47); TR17 asks
%   %   % for 'importInputsExist'; tables.Words; rules RR6 and RR7
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processSteps
%   % * Version 2026-12-28a (drafted with Claude): ruling RL72: row TR01
%   %   % lists 'RestedOn' under MayChange, not MustChange
%   % * Version 2026-12-28b (drafted with Claude): ruling RL77: new row
%   %   % TR19, a save of the same flips after the covers changed since
%   %   % the flips' record (it writes only the rested-on record); FT03
%   %   % mirrors it; TR03's Note says it does not cover that case; the
%   %   % header says how an action finds its row for 'saveFaceFlips'
%   % * Version 2026-12-28c (drafted with Claude): ruling RL66: new
%   %   % field Steps.BuildInputs, the five inputs of the build. Ruling
%   %   % RL83: row TR08 has BuildRecord and the new name Stage1RestedOn
%   %   % under MayChange. Ruling RL79: a row for every repeat that
%   %   % changes nothing: TR20 (build), TR21 (answerGate), TR22
%   %   % (saveReviewAnswers), TR23 (approveReview). Ruling RL81: every
%   %   % repair row has its own MustChange, MayChange, MustNotChange and
%   %   % JournalLines. Ruling RL67: new field Repairs.RefusedReason, set
%   %   % for ON01
%   % * Version 2026-12-28d (drafted with Claude): ruling RL86: new row
%   %   % TR24, a build that leaves the mesh as it was and brings the
%   %   % records up to date; FT02 mirrors it

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processSteps
%   % * Empty each Note as the design file settles the point it names
%   % * Empty Decided of step 0 and of rows TR17 to TR24 once the
%   %   % design file's tables 6.2 and 6.9 have them
%   % * Put gate 4's "to stale" back into TR16 and TR02 when gate 4 has
%   %   % a check (ruling RL2)

arguments
    options.FigNum = []   % Prints a count of each table if given; -1 prints nothing
end

%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if the FigNum option is given
% a value of -1, which is not a valid figure number.
flag_max_speed = 0; % The default. This runs code with all error checking
if isequal(options.FigNum,-1)
    flag_do_debug = 0; % Flag to print the debugging lines
    flag_check_inputs = 0; % Flag to perform input checking
    flag_max_speed = 1;
else
    % Check to see if we are externally setting debug mode to be "on"
    flag_do_debug = 0; % Flag to print the debugging lines
    flag_check_inputs = 1; % Flag to perform input checking
    MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS = getenv("MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS");
    MATLABFLAG_CARMESH3D_FLAG_DO_DEBUG = getenv("MATLABFLAG_CARMESH3D_FLAG_DO_DEBUG");
    if ~isempty(MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS) && ~isempty(MATLABFLAG_CARMESH3D_FLAG_DO_DEBUG)
        flag_do_debug = str2double(MATLABFLAG_CARMESH3D_FLAG_DO_DEBUG);
        flag_check_inputs  = str2double(MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS);
    end
end

if flag_do_debug
    debugStack = dbstack;
    fprintf(1,'STARTING function: %s, in file: %s\n',debugStack(1).name,debugStack(1).file);
end

if 0==flag_max_speed && flag_check_inputs
    if ~(isempty(options.FigNum) || (isnumeric(options.FigNum) && isscalar(options.FigNum)))
        error('CarMesh3D:badInput', 'FigNum must be empty or one number.');
    end
end

% Does the user want the counts printed? (nothing is plotted)
flag_do_plots = 0;
if 0==flag_max_speed && ~isempty(options.FigNum)
    flag_do_plots = 1;
end

%% Main code

none = zeros(1, 0);      % an empty list of numbers
noNames = cell(1, 0);    % an empty list of names
decidedD037 = 'decided 2026-12-27, D037; not yet in the design file''s tables';
decidedRL27 = 'decided 2026-12-27, RL27; not yet in the design file''s table';
decidedRL77 = 'decided 2026-12-28, RL77; not yet in the design file''s table';
decidedRL79 = 'decided 2026-12-28, RL79; not yet in the design file''s table';
decidedRL83 = 'decided 2026-12-28, with RL83 (a build that changes nothing); not yet in the design file''s table';
decidedRL86 = 'decided 2026-12-28, RL86; not yet in the design file''s table';
stepWords = {'cannotStart', 'notDone', 'done', 'outOfDate'};
checkedGateWords = {'notChecked', 'passed', 'failed', 'stale'};
impliedGateWords = {'notChecked', 'implied'};

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% EDIT HERE (1 of 5): the steps and the gates (design file, section 6.2;
% rules R3, R4, R5, R8, R9 of 6.4; step 0 from decision D037).
%
% One line per step:
%   {Number, Key, Name, FileIs, Files, Gate, OpenWhenGates, OutOfDateBy, Decided, Note}
%
% buildInputs: the five inputs of the build, by the names the build
% record holds them under (ruling RL66); buildInputsKey: the Key of the
% step they belong to. Every other step's BuildInputs is empty.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
buildInputs = {'Labels', 'Flips', 'Script', 'Parameters', 'RawMesh'};
buildInputsKey = 'buildMesh';
stepList = {
    0, 'importModel',   'Import the model',   'the first mesh exists',               noNames, 0, none, noNames,           decidedD037, ...
    ['D037: an import step before the ladder makes a new vehicle''s first mesh, and needs no labels, no flips and no gate. Ruling RL1 ' ...
    '(design file 11.9): it works in a working copy, never in the library. Ruling RL29: with no built mesh, "you are here" is step 0; ' ...
    'steps 1 to 7 are cannotStart and not open; a step that cannot start is never open. Nothing says what makes step 0 out of date.']
    1, 'chooseVehicle', 'Choose a vehicle',   'the mesh exists',                     {'Labels'}, 1, none, noNames,           '', ...
    'Files: the label edits belong to step 1 (marking covers) and to step 4 (naming), ruling RL31.'
    2, 'turnFaces',     'Turn faces outward', 'face flips',                          {'Flips'}, 2, 1,    {'Covers'},        '', ...
    ['Ruling RL48: step 2 cannot start while the script is known not to replay flips, and its save is then refused; finding ON10 with its ' ...
    'repair (regenerate the script) is how it becomes startable. Vehicles built from a body style are not settled (Q178).']
    3, 'buildMesh',     'Build the mesh',     'the built mesh and its input record', {'Script', 'Parameters', 'RawMesh', 'Mesh'}, 3, 1:2,  {'BuildInputs'},   '', ''
    4, 'nameLamps',     'Name each lamp',     'label edits',                         {'Labels'}, 4, 1:3,  noNames,           '', ...
    'The design file names nothing that makes step 4 out of date (TR16 says only "step 4''s own state").'
    5, 'wireLamps',     'Wire the lamps',     'lamp functions',                      noNames, 5, 1:4,  {'LampUnits'},     '', ...
    ['Section 6.4 has no rule for step 5. Ruling RL22: the lamp units disagreeing (the lamp functions name a unit the labels no longer give, ' ...
    'or miss one) is the nominal state "step 5 out of date", with the units named in its reason; the repair row ON07 was withdrawn on 2026-12-27 (RL22). ' ...
    'Ruling RL2: this is also how a change of names shows, while gate 4 has no check. The lamp-functions file is not a watched file, so Files is empty.']
    6, 'reviewGates',   'Review all gates',   'review answers',                      noNames, 6, 1:5,  {'ReviewAnswers'}, '', ...
    'Ruling RL27: step 6 is done when one review question or more (a key of ReviewKeys) is answered; gate answers live in the same file and do not count.'
    7, 'saveToLibrary', 'Save to the library', 'nothing uncommitted',                noNames, 0, 1:6,  noNames,           '', ''
    };

% One line per gate:
%   {Number, Key, Question, Check, Assessment, RestsOn, ImpliedNeeds, WorkedOutGates, WorkedOutSteps, FixIfNo, FixStep, States, Note}
gateList = {
    1, 'lampsAndGlass',  'Are lamps and glass labeled?', 'automatic', 'fcn_CarMesh3D_assess_lampsAndGlass', {'Covers'},          noNames,                        none, none, 'Mark lamps and glass', 1, checkedGateWords, ''
    2, 'faceDirections', 'Do all faces point out?',      'automatic', 'fcn_CarMesh3D_assess_faceDirections', {'Flips', 'Covers'}, noNames,                        1,    2,    'Turn faces outward',   2, checkedGateWords, ...
    'When gate 2 is not worked out (R4) it is notChecked, except that an answer whose fingerprint differs from a check that ran is stale (the reviewer''s condition 9).'
    3, '',               'Does the mesh match specs?',   'implied',   '',                                    noNames,             {'stepDone'},                   none, none, 'Build again',          3, impliedGateWords, ''
    4, '',               'Does every lamp have a kind?', 'implied',   '',                                    {'Names'},           {'stepDone'},                   none, none, 'Name each lamp',       4, impliedGateWords, ...
    ['Ruling RL2 (design file 11.9): gate 4 stays implied by step 4 being done (R3). It has no answer, so nothing of it can go stale; ' ...
    'RestsOn (rule R9: the names) is kept for the day gate 4 has a check, and row TR16''s "gate 4 to stale" applies only then.']
    5, '',               'Is every lamp wired?',         'implied',   '',                                    noNames,             {'stepDone'},                   none, none, 'Wire the lamps',       5, impliedGateWords, ''
    6, '',               'Do you sign it off?',          'implied',   '',                                    noNames,             {'stepDone', 'reviewApproved', 'approvalRestsOnCurrent'}, none, none, 'back to that gate',    0, impliedGateWords, ...
    ['Rule R3 asks that step 6 is done and the review approved. Ruling RL3 (design file 11.9) adds that the approval still rests on today''s ' ...
    'fingerprints (row TR10 records them; section 6.10, DF05); rule R3''s own words are behind.']
    };

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% EDIT HERE (2 of 5): the keys of the review's questions, in the order
% asked (ruling RL27). They are the keys of the assessments that
% fcn_CarMesh3D_reviewChecks lists (each function's name after
% fcn_CarMesh3D_assess_); the test script compares the two lists, so a
% question added there must be added here.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
reviewKeys = {'overall', 'labels', 'patchyLabels', 'normals', 'headlights', 'brakeLights', 'realism'};

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% EDIT HERE (3 of 5): the transitions (design file, section 6.9, the
% columns "Intended: allowed when", "Must change", "Must not change";
% the column "Today" is not kept: it describes code that will change).
%
% One call per row: the ID, the action's words, its key, then Name,
% value pairs for every field that is not the default. The defaults: no
% variant; it writes; one alternative that asks nothing is NOT assumed
% (When must be given); classes nominal and off-nominal; no steps; empty
% lists; one action key (ActionKeys holds it). JournalLines has no
% default: every row gives 1 or 0.
%
% An alternative of When is made by fcn_INTERNAL_when from Name, value
% pairs; a state change by fcn_INTERNAL_change(kind, number, from, to,
% ifText, (flagHeld)).
%
% Two rules the rows keep, and the test checks (rulings RL18, RL19):
% every step's action asks for exactly the gates of its step's
% OpenWhenGates; every row that writes in the working copy, and discard,
% set aside and resume, ask for the flag 'isWorkingCopy'.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
editFiles = {'Labels', 'Flips', 'Lamps'};
wasDone = {'done', 'outOfDate'};   % (a step that goes out of date was done, or already out of date)
inCopy = {'isWorkingCopy'};
labelModes = [fcn_INTERNAL_when('Mode', 'markCovers', 'Step', 1, 'Flags', {'isWorkingCopy', 'meshExists'}), ...
    fcn_INTERNAL_when('Mode', 'nameLamps', 'Step', 4, 'GatesPassedOrImplied', 1:3, 'Flags', inCopy)];
labelModesText = ['in a working copy; judged by what changed, not by which window saved it. The painter opens in step 1''s mode ("mark covers") ' ...
    'whenever a mesh exists, also after gate 1 has passed, and in step 4''s mode ("name lamps") only when gates 1 to 3 are passed or implied. ' ...
    'The mode must be named (RL20)'];
answerWhen = fcn_INTERNAL_when('FlagTargetGateNotHeld', true, 'FlagTargetStepDone', true, 'FlagTargetGateAutomatic', true, 'Flags', inCopy);
answerText = 'in a working copy: the gate has an automatic check (RL26), is not held, and its step is done';
flipsWhen = fcn_INTERNAL_when('GatesPassed', 1, 'Flags', inCopy);
lampsWhen = fcn_INTERNAL_when('GatesPassedOrImplied', 1:4, 'Flags', inCopy);
% (a save with nothing changed, ruling RL5: every alternative of the
% three saves, each marked with the save it is for and its step)
nothingLabels = labelModes;
[nothingLabels.ActionKey] = deal('saveLabelEdits');
nothingFlips = flipsWhen;
nothingFlips.ActionKey = 'saveFaceFlips';
nothingFlips.Step = 2;
nothingLamps = lampsWhen;
nothingLamps.ActionKey = 'saveLampFunctions';
nothingLamps.Step = 5;
nothingWhen = [nothingLabels, nothingFlips, nothingLamps];

rowList = fcn_INTERNAL_transition('TR01', 'make a working copy', 'makeWorkingCopy', ...
    'When', fcn_INTERNAL_when('Flags', {'inLibrary', 'noWorkingCopy'}), ...
    'AllowedWhenText', 'the vehicle is in the library and has no working copy', ...
    'MustChange', {'WorkingCopy', 'StartRecord'}, 'MayChange', {'BuildRecord', 'RestedOn'}, 'MustNotChange', {'Library'}, 'JournalLines', 1, ...
    'MustChangeText', 'a working copy whose facts equal the library''s; one journal line, in the working copy (RL6)', 'MustNotChangeText', 'the library copy', ...
    'Source', 'D020 (Q160 A); D023 (Q153 A); rulings CG18, RL4, RL6, RL30', ...
    'Note', ['Newer than the design file''s row. D023: a start record of the library''s fingerprints is written in the working copy. Rulings CG18 ' ...
    'and RL30: the flips'' rested-on record is written in the same step. MayChange holds BuildRecord: written only when the folder has none and a ' ...
    'built mesh exists (D020); and RestedOn: written only when flips exist, have no record, and the covers are known (RL61, RL72). Ruling RL6: ' ...
    'one journal line of the action''s own, in the working copy. Ruling RL4: no working copy is made from a folder classed error. ' ...
    'This row is judged on the library folder, so it does not ask for isWorkingCopy.']);
rowList(end+1) = fcn_INTERNAL_transition('TR02', 'save label edits that change the covers (R9)', 'saveLabelEdits', ...
    'Variant', 'coversChanged', 'When', labelModes, 'AllowedWhenText', [labelModesText '. A cover change saved in either mode is this row'], ...
    'Steps', [1 4], 'MustChange', {'Labels'}, 'MustNotChange', {'Flips', 'Answers', 'Mesh'}, 'JournalLines', 1, ...
    'StateChanges', [fcn_INTERNAL_change('gate', 1, {'passed', 'failed'}, 'stale', ''), fcn_INTERNAL_change('gate', 2, noNames, 'stale', 'answered'), ...
    fcn_INTERNAL_change('step', 2, wasDone, 'outOfDate', ''), fcn_INTERNAL_change('step', 3, wasDone, 'outOfDate', ''), ...
    fcn_INTERNAL_change('step', 4, noNames, '', '')], ...
    'MustChangeText', ['gate 1 passed or failed to stale; gate 2 to stale if answered (D027); steps 2 and 3 to outOfDate; the names change too, ' ...
    'so TR16''s changes as well; one journal line'], ...
    'MustNotChangeText', 'the flips, the answers'' files, the built mesh', ...
    'Source', 'Q164 A, D025; D027; D015; rulings RL2, RL19, RL20', ...
    'Note', ['The last state change is TR16''s ("TR16''s changes as well"). TR16''s "gate 4 to stale" is left out here as there (ruling RL2): ' ...
    'it returns when gate 4 has a check. Steps 2 and 3 go out of date from done (or stay out of date); a step not done stays so.']);
rowList(end+1) = fcn_INTERNAL_transition('TR03', 'save label edits, nothing changed', 'saveLabelEdits', ...
    'ActionKeys', {'saveLabelEdits', 'saveFaceFlips', 'saveLampFunctions'}, ...
    'Variant', 'nothingChanged', 'FlagWrites', false, 'When', nothingWhen, ...
    'AllowedWhenText', 'exactly when the same save with a change would be allowed (ruling RL5); the design file''s row says "step 1 done"', ...
    'Steps', [1 2 4 5], 'MustNotChange', {'Everything'}, 'JournalLines', 0, ...
    'MustChangeText', 'nothing: no file is written', 'MustNotChangeText', 'every fingerprint, the journal', ...
    'Source', 'D003; R5; ruling RL5', ...
    'Note', ['Ruling RL5 (design file 11.9), newer than the row''s "step 1 done": a save with nothing changed is allowed exactly when the same save ' ...
    'with a change would be. The row covers three action keys (ActionKeys): saveLabelEdits, saveFaceFlips and saveLampFunctions. Its alternatives are ' ...
    'those of TR02 and TR16, of TR07 and of TR09, each marked with the key it is for (When.ActionKey) and its step (When.Step). ' ...
    'Ruling RL79: the other repeats that change nothing have rows of their own, with the same Variant: a build (TR20), a gate answer (TR21), ' ...
    'the review''s answers (TR22) and the approval (TR23). ' ...
    'This row does not cover a save of the same flips when the covers differ from the covers in the flips'' rested-on record: that is row TR19 (ruling RL77).']);
rowList(end+1) = fcn_INTERNAL_transition('TR04', 'answer a gate Yes, its check passing', 'answerGate', ...
    'Variant', 'yesCheckPasses', 'When', answerWhen, 'AllowedWhenText', answerText, ...
    'MustChange', {'Answers'}, 'MustNotChange', editFiles, 'JournalLines', 1, ...
    'StateChanges', [fcn_INTERNAL_change('gate', 0, noNames, 'passed', ''), fcn_INTERNAL_change('gate', -1, noNames, '', '')], ...
    'MustChangeText', 'that gate to passed; gates below are no longer held by it; one journal line', 'MustNotChangeText', 'every edit file', ...
    'Source', 'R1; D011; rulings RL19, RL26', 'Note', 'Ruling RL26: only a gate with an automatic check (gates 1 and 2) can be answered.');
rowList(end+1) = fcn_INTERNAL_transition('TR05', 'answer a gate Yes, its check failing', 'answerGate', ...
    'Variant', 'yesCheckFails', 'When', answerWhen, 'AllowedWhenText', ['as TR04: ' answerText], ...
    'MustChange', {'Answers'}, 'MustNotChange', editFiles, 'JournalLines', 1, ...
    'StateChanges', fcn_INTERNAL_change('gate', 0, noNames, 'failed', ''), ...
    'MustChangeText', 'that gate to failed (R2)', 'MustNotChangeText', 'as TR04', ...
    'Source', 'R2; rulings RL6, RL19, RL26', 'Note', 'The row names no journal line; the one line is constraint AC9''s (ruling RL6).');
rowList(end+1) = fcn_INTERNAL_transition('TR06', 'answer a gate No', 'answerGate', ...
    'Variant', 'no', 'When', answerWhen, 'AllowedWhenText', ['as TR04: ' answerText], ...
    'MustChange', {'Answers'}, 'MustNotChange', editFiles, 'JournalLines', 1, ...
    'StateChanges', [fcn_INTERNAL_change('gate', 0, noNames, 'failed', ''), fcn_INTERNAL_change('gate', -1, noNames, '', '', true)], ...
    'MustChangeText', 'that gate to failed; every gate below to held (R7)', 'MustNotChangeText', 'as TR04', ...
    'Source', 'R2; R7; rulings RL6, RL18, RL19, RL26', ...
    'Note', ['Ruling RL18: held is an overlay, so the gates below keep their own state (To is empty) and get FlagHeld. ' ...
    'The row names no journal line; the one line is constraint AC9''s (ruling RL6).']);
rowList(end+1) = fcn_INTERNAL_transition('TR07', 'save face flips, changed', 'saveFaceFlips', ...
    'When', flipsWhen, 'AllowedWhenText', 'in a working copy; gate 1 passed (Q154 A: no exception for a step done before)', ...
    'Steps', 2, 'MustChange', {'Flips', 'RestedOn'}, 'MustNotChange', {'Labels', 'Answers'}, 'JournalLines', 1, 'GatesKeep', 1, ...
    'StateChanges', [fcn_INTERNAL_change('step', 2, noNames, 'done', ''), fcn_INTERNAL_change('gate', 2, noNames, 'stale', 'answered'), ...
    fcn_INTERNAL_change('step', 3, wasDone, 'outOfDate', '')], ...
    'MustChangeText', 'step 2 to done; gate 2 to stale if answered; step 3 to outOfDate; one journal line', ...
    'MustNotChangeText', 'the label edits, gate 1''s answer', ...
    'Source', 'Q154 A, D015; rulings CG18, CG30, RL19, RL30', ...
    'Note', ['Rulings CG18, CG30 and RL30, newer than the row: the action also records what the flips were saved against (the covers'' fingerprint ' ...
    'and the flips'' own) in checks\: the name RestedOn.']);
rowList(end+1) = fcn_INTERNAL_transition('TR08', 'build', 'build', ...
    'When', fcn_INTERNAL_when('GatesPassed', 1:2, 'Flags', inCopy), 'AllowedWhenText', 'gates 1 and 2 passed, in a working copy', ...
    'Steps', 3, 'MustChange', {'Mesh', 'Derived'}, 'MayChange', {'BuildRecord', 'Stage1RestedOn'}, ...
    'MustNotChange', {'Labels', 'Flips', 'Lamps', 'Answers'}, 'JournalLines', 1, ...
    'GatesKeep', [1 2], ...
    'StateChanges', [fcn_INTERNAL_change('step', 3, noNames, 'done', ''), fcn_INTERNAL_change('gate', 3, noNames, 'implied', '')], ...
    'MustChangeText', 'step 3 to done; the inputs'' fingerprints recorded (checks\buildInputs); gate 3 to implied; derived files rewritten', ...
    'MustNotChangeText', 'every edit and answer file', ...
    'Source', 'R5; D015; D027; rulings RL6, RL18, RL19, RL69, RL83', ...
    'Note', ['Ruling RL18, newer than the row''s "gate 2 passed": the build asks for every gate before step 3, gates 1 and 2 (with gate 1 stale, ' ...
    'gate 2 is held and a build is refused: D015). D027: a build never moves gate 2 (GatesKeep). ' ...
    'The row names no journal line; the one line is constraint AC9''s (ruling RL6). ' ...
    'Ruling RL83, newer than the row: MayChange holds BuildRecord (a rebuild from the same inputs, after the code changed, changes the mesh ' ...
    'and not the record) and Stage1RestedOn (rulings RL69, RL83: the build also records what the stage-1 cache was made from, in ' ...
    'checks\stage1RestedOn; it is the same when those inputs are). A build that changes nothing is row TR20.']);
rowList(end+1) = fcn_INTERNAL_transition('TR09', 'save lamp functions', 'saveLampFunctions', ...
    'When', lampsWhen, ...
    'AllowedWhenText', 'in a working copy; gates 1 to 4 passed or implied: a gate not passed locks every later step (Q151 A, Q154 A)', ...
    'Steps', 5, 'MustChange', {'Lamps'}, 'MustNotChange', {'Mesh', 'Labels'}, 'JournalLines', 1, ...
    'StateChanges', [fcn_INTERNAL_change('step', 5, noNames, '', ''), fcn_INTERNAL_change('gate', 5, noNames, '', '')], ...
    'MustChangeText', 'step 5''s state; gate 5 by R3', 'MustNotChangeText', 'the mesh, the labels', ...
    'Source', 'Q151 A, Q154 A; D014, D015; rulings RL6, RL19', 'Note', 'The row names no journal line; the one line is constraint AC9''s (ruling RL6).');
rowList(end+1) = fcn_INTERNAL_transition('TR10', 'approve the review', 'approveReview', ...
    'When', fcn_INTERNAL_when('GatesPassedOrImplied', 1:5, 'StepsDone', 6, 'Flags', inCopy), ...
    'AllowedWhenText', 'in a working copy; gates 1 to 5 passed or implied; step 6 done (a review question is answered: RL27)', ...
    'Steps', 6, 'MustChange', {'Answers'}, 'MustNotChange', editFiles, 'JournalLines', 1, ...
    'StateChanges', fcn_INTERNAL_change('gate', 6, noNames, 'implied', ''), ...
    'MustChangeText', 'gate 6 to implied; the approval records the fingerprints it rested on', 'MustNotChangeText', 'every edit file', ...
    'Source', 'Q151 A; D014; rulings RL6, RL19, RL27', ...
    'Note', ['The fingerprints the approval rested on are saved inside the answers file, so they have no name of their own in MustChange. ' ...
    'Ruling RL27, newer than the row: step 6 must be done. The row names no journal line; the one line is constraint AC9''s (ruling RL6).']);
rowList(end+1) = fcn_INTERNAL_transition('TR11', 'save to the library (commit)', 'commit', ...
    'When', fcn_INTERNAL_when('GatesPassedOrImplied', 1:6, 'Flags', {'isWorkingCopy', 'libraryUnchanged'}), ...
    'AllowedWhenText', ['in a working copy; all six gates passed or implied (Q150 A); and the library is known not to have changed since the ' ...
    'working copy was made (rulings RL7, RL24)'], ...
    'Steps', 7, 'MustChange', {'Library', 'WorkingCopy', 'StartRecord'}, 'MustNotChange', {'Labels', 'Flips', 'Lamps', 'Answers'}, 'JournalLines', 1, ...
    'StateChanges', fcn_INTERNAL_change('step', 7, noNames, 'done', ''), ...
    'MustChangeText', 'the library copy equals the working copy; "nothing to commit"; a fresh working copy, with its start record renewed (RL30)', ...
    'MustNotChangeText', 'the working copy''s edits and answers', ...
    'Source', 'Q150 A; D014; D023, D024; rulings RL6, RL7, RL19, RL24, RL30', ...
    'Note', ['The row names no journal line; the one line is constraint AC9''s (ruling RL6; the case catalogue expects it, TC-TR11-a). D023: the start ' ...
    'record never goes to the library; ruling RL30: the fresh working copy''s start record is renewed (the name StartRecord). Rulings RL7 and RL24, ' ...
    'newer than the row: a commit is refused when the library changed after the working copy was made (the way on is the repair of ON08), and also ' ...
    'when that is not known: the flag libraryUnchanged is true only when the comparison was made and found no change (a copy with no start record ' ...
    'is finding ON11).']);
rowList(end+1) = fcn_INTERNAL_transition('TR12', 'discard the working copy', 'discard', ...
    'When', fcn_INTERNAL_when('Flags', inCopy), 'AllowedWhenText', 'always, for a working copy (RL19)', ...
    'Classes', {'nominal', 'offNominal', 'error'}, 'MustChange', {'WorkingCopy'}, 'MustNotChange', {'Library'}, 'JournalLines', 0, ...
    'MustChangeText', 'the working copy is gone; the library copy is the vehicle', 'MustNotChangeText', 'the library copy', ...
    'Source', 'section 6.8 (an error folder still allows Discard); rulings RL4, RL6, RL19', ...
    'Note', ['Ruling RL19, newer than the row''s "always": always, for a working copy. Ruling RL6: no journal line (the copy that would hold it ' ...
    'is gone; so ''Journal'' is in neither list).']);
rowList(end+1) = fcn_INTERNAL_transition('TR13', 'a repair (one row per repair of 6.8)', 'repair', ...
    'When', fcn_INTERNAL_when('Flags', {'isWorkingCopy', 'findingPresent'}), 'AllowedWhenText', 'in a working copy; its finding is present', ...
    'MustNotChange', {'Library'}, 'JournalLines', 1, ...
    'MustChangeText', 'the finding is gone; one journal line', 'MustNotChangeText', 'what its row says it keeps', ...
    'Source', 'section 6.8, the rules every repair keeps (1 to 6); Q148 A; rulings RL19, RL21, RL25', ...
    'Note', ['Ruling RL25: allowed in a nominal folder too. The caller hands it the finding, which may also be a notice of the health check (ON02, ' ...
    'which never makes a folder off-nominal: D022); its own condition, "the finding is present", guards it. No finding locks the repair action (RL21). ' ...
    'The finding handed in must have a RepairKey. MustNotChange holds only the library copy (6.8, repair rule 2); what else a repair keeps is in ' ...
    'its row of the repair table, in words. For the repair of ON08 the working copy is set aside and made again, as TR14. ' ...
    'Ruling RL81: what each repair writes is in ITS row of the repair table (Repairs.MustChange, MayChange, MustNotChange, JournalLines), ' ...
    'and end checks a repair against those lists and against this row''s MustNotChange; this row''s own MustChange and JournalLines say ' ...
    'only that a repair that runs writes one journal line. Ruling RL67: a repair whose row has a RefusedReason is refused by allowed.']);
rowList(end+1) = fcn_INTERNAL_transition('TR14', 'set a working copy aside', 'setAside', ...
    'When', fcn_INTERNAL_when('Flags', {'isWorkingCopy', 'workingCopyWithChanges'}), 'AllowedWhenText', 'a working copy with changes exists', ...
    'Classes', {'nominal', 'offNominal', 'error'}, ...
    'MustChange', {'SetAsideFolder', 'WorkingCopy', 'StartRecord'}, 'MustNotChange', {'SetAsideFiles'}, 'JournalLines', 1, ...
    'MustChangeText', 'the folder renamed; a fresh working copy, with its start record and one journal line (RL30)', 'MustNotChangeText', 'every file inside it', ...
    'Source', 'rulings RL4, RL19, RL30', ...
    'Note', ['Ruling RL4: a folder classed error may be set aside (no file inside it changes). Ruling RL30 (it corrects RL6): the one journal line ' ...
    'is written in the fresh working copy (AC9), never in the set-aside folder, and the fresh copy''s start record is renewed.']);
rowList(end+1) = fcn_INTERNAL_transition('TR15', 'resume a working copy', 'resume', ...
    'FlagWrites', false, 'When', fcn_INTERNAL_when('Flags', {'isWorkingCopy', 'workingCopyWithChanges'}), 'AllowedWhenText', 'a working copy with changes exists', ...
    'MustNotChange', {'Everything'}, 'JournalLines', 0, ...
    'MustChangeText', 'nothing', 'MustNotChangeText', 'everything', ...
    'Source', 'rulings RL4, RL19', 'Note', 'It writes nothing, yet error is not among its classes: ruling RL4 leaves an error folder only the report, discard (TR12) and set aside (TR14).');
rowList(end+1) = fcn_INTERNAL_transition('TR16', ...
    ['save label edits that leave the covers the same (R9): a lamp renamed, a glass face made a lamp or back, glass painted over a face that is ' ...
    'already a light, a body face made trim, a colour, a note'], 'saveLabelEdits', ...
    'Variant', 'coversSame', 'When', labelModes, ...
    'AllowedWhenText', ['as TR02 for which mode may open: ' labelModesText '. A change that leaves the covers the same, saved in either mode, is this row'], ...
    'Steps', [1 4], 'MustChange', {'Labels'}, 'MustNotChange', {'Flips', 'Mesh', 'Answers'}, 'JournalLines', 1, 'GatesKeep', [1 2], ...
    'StateChanges', [fcn_INTERNAL_change('step', 3, wasDone, 'outOfDate', ''), fcn_INTERNAL_change('step', 4, noNames, '', '')], ...
    'MustChangeText', 'step 3 to outOfDate; step 4''s own state; gate 4 to stale if it was answered and the names changed; one journal line', ...
    'MustNotChangeText', 'gate 1 and gate 2 and their answers, the flips, the built mesh', ...
    'Source', 'Q164 A, Q165 A; D025, D026; rulings RL2, RL9, RL19, RL20', ...
    'Note', ['Ruling RL2 (design file 11.9): the row''s "gate 4 to stale" is not among the state changes, since gate 4 is implied and has no answer; ' ...
    'it returns when gate 4 has a check. Until then a change of names shows as step 5 out of date (the lamp units). Step 2 is not among the ' ...
    'changes: by rule R8 it is out of date only when the covers'' fingerprint differs, and here it does not (ruling RL9).']);
rowList(end+1) = fcn_INTERNAL_transition('TR17', 'import the model', 'importModel', ...
    'When', fcn_INTERNAL_when('Flags', {'isWorkingCopy', 'noMesh', 'importInputsExist'}), ...
    'AllowedWhenText', ['in a working copy made from the vehicle''s folder (RL1); no built mesh exists; the script and the parameters exist (RL53); ' ...
    'no gate, no labels and no flips are needed (D037)'], ...
    'Steps', 0, 'MustChange', {'RawMesh', 'Derived', 'Mesh', 'BuildRecord'}, 'MustNotChange', {'Library', 'Labels', 'Flips', 'Lamps', 'Answers'}, ...
    'JournalLines', 1, 'StateChanges', fcn_INTERNAL_change('step', 0, noNames, 'done', ''), ...
    'MustChangeText', 'the raw mesh, the stage-1 cache, the built mesh, the build record; one journal line, in the working copy', ...
    'MustNotChangeText', 'the library copy; the label edits, the flips, the lamp functions, the answers', ...
    'Source', 'D037 (Q173 A); section 6.10, DF07; rulings RL1, RL6, RL19, RL29', 'Decided', decidedD037, ...
    'Note', ['D037: an import step before the ladder makes a new vehicle''s first mesh and needs no labels, no flips and no gate. Ruling RL1 ' ...
    '(design file 11.9): it works in a working copy, never in the library; the working copy is made from the vehicle''s folder, which holds the ' ...
    'script and the parameters and no mesh; the vehicle reaches the library by TR11. ''Derived'' here is the stage-1 cache. ' ...
    'Ruling RL53: with no script or no parameters the import cannot start, so the row asks for the flag importInputsExist.']);
rowList(end+1) = fcn_INTERNAL_transition('TR18', 'save the review''s answers', 'saveReviewAnswers', ...
    'When', fcn_INTERNAL_when('GatesPassedOrImplied', 1:5, 'Flags', inCopy), ...
    'AllowedWhenText', 'in a working copy; gates 1 to 5 passed or implied, like any step (RL27)', ...
    'Steps', 6, 'MustChange', {'Answers'}, 'MustNotChange', {'Labels', 'Flips', 'Lamps', 'Mesh', 'Library'}, 'JournalLines', 1, ...
    'StateChanges', [fcn_INTERNAL_change('step', 6, {'notDone', 'outOfDate'}, 'done', ''), fcn_INTERNAL_change('gate', 6, noNames, '', '')], ...
    'MustChangeText', 'step 6 to done; gate 6 as the rules give it; one journal line', ...
    'MustNotChangeText', 'the label edits, the flips, the lamp functions, the built mesh, the library copy', ...
    'Source', 'ruling RL27', 'Decided', decidedRL27, ...
    'Note', ['Ruling RL27 (design file 11.9): the review''s own answers (the keys of ReviewKeys) are saved by this row; step 6 is done when one ' ...
    'review question or more is answered. The case catalogue has no row TR18 yet.']);
% (TR19 is a save of the face flips, like TR07 above; it stands here so
% that the rows stay in the order of their IDs, as TR16 does)
rowList(end+1) = fcn_INTERNAL_transition('TR19', 'save face flips, the flips the same and the covers changed since the flips'' record', 'saveFaceFlips', ...
    'Variant', 'flipsSameCoversChanged', 'When', flipsWhen, ...
    'AllowedWhenText', 'as TR07: in a working copy; gate 1 passed', ...
    'Steps', 2, 'MustChange', {'RestedOn'}, 'MustNotChange', {'Flips', 'Labels', 'Answers', 'Library'}, 'JournalLines', 1, 'GatesKeep', 1, ...
    'StateChanges', fcn_INTERNAL_change('step', 2, noNames, 'done', ''), ...
    'MustChangeText', 'the flips'' rested-on record, written with the covers of now; step 2 to done; one journal line', ...
    'MustNotChangeText', 'the flips, the label edits, the answers'' files, the library copy', ...
    'Source', 'ruling RL77; rulings CG18, CG30, RL19, RL30', 'Decided', decidedRL77, ...
    'Note', ['Ruling RL77 (design file 11.9): after a label save that changed the covers (TR02) and gate 1 answered again, flips that are still ' ...
    'right could not be confirmed: their rested-on record held the old covers, so step 2 stayed out of date and gate 2 could not be answered, ' ...
    'and saving the same flips wrote nothing (TR03). This row is that save: the flips given equal the saved flips, the covers are known, and ' ...
    'they differ from the covers in the flips'' rested-on record. It writes only the record (the name RestedOn), with the covers of now, and ' ...
    'the one journal line. For the person: "I looked at the faces again on the new covers, and the flips still hold". It is allowed exactly ' ...
    'when TR07 is, and refused when TR07 is (FT03 mirrors both). The row names no change of gate 2 or of step 3: they follow the rules of decide.']);
% (TR20 to TR23: the repeats that change nothing, one row per action key,
% each allowed exactly when the row of the same action with a change is:
% ruling RL79. TR03 is the same for the three saves of edit files.)
rowList(end+1) = fcn_INTERNAL_transition('TR20', 'build, nothing changed', 'build', ...
    'Variant', 'nothingChanged', 'FlagWrites', false, 'When', fcn_INTERNAL_when('GatesPassed', 1:2, 'Flags', inCopy), ...
    'AllowedWhenText', 'as TR08: gates 1 and 2 passed, in a working copy', ...
    'Steps', 3, 'MustNotChange', {'Mesh', 'Labels', 'Flips', 'Lamps', 'Answers', 'Library'}, 'JournalLines', 0, 'GatesKeep', [1 2], ...
    'MustChangeText', 'nothing: the action writes no record and no journal line', ...
    'MustNotChangeText', 'the built mesh, the label edits, the flips, the lamp functions, the answers, the library copy', ...
    'Source', 'rulings RL79, RL83; D003', 'Decided', decidedRL83, ...
    'Note', ['A build from the same inputs that gives the same mesh (the vehicle''s script says "nothing changed"). It is known only after ' ...
    'the script returns: the built mesh''s fingerprint is what it was, and the five inputs'' fingerprints (Steps.BuildInputs) are those the build ' ...
    'record holds. The action then writes nothing; no state changes. It is allowed exactly when TR08 is, and refused when TR08 is (FT02 mirrors ' ...
    'both). ''Everything'' is not promised: the script may rewrite derived files with what they held, and may add a line of its own to the ' ...
    'journal, which the action hands to end as info.ScriptLines. Lamps is in MustNotChange as in TR08.']);
rowList(end+1) = fcn_INTERNAL_transition('TR21', 'answer a gate, nothing changed', 'answerGate', ...
    'Variant', 'nothingChanged', 'FlagWrites', false, 'When', answerWhen, 'AllowedWhenText', ['as TR04: ' answerText], ...
    'MustNotChange', {'Everything'}, 'JournalLines', 0, ...
    'MustChangeText', 'nothing: no file is written', 'MustNotChangeText', 'every fingerprint, the journal', ...
    'Source', 'ruling RL79; rulings RL19, RL26', 'Decided', decidedRL79, ...
    'Note', ['Ruling RL79 (design file 11.9): a repeat that changes nothing is not a refusal. The answer given is the gate''s saved answer, ' ...
    'resting on the same fingerprint: nothing is written, no journal line, and no state changes. Allowed exactly when TR04 to TR06 are.']);
rowList(end+1) = fcn_INTERNAL_transition('TR22', 'save the review''s answers, nothing changed', 'saveReviewAnswers', ...
    'Variant', 'nothingChanged', 'FlagWrites', false, 'When', fcn_INTERNAL_when('GatesPassedOrImplied', 1:5, 'Flags', inCopy), ...
    'AllowedWhenText', 'as TR18: in a working copy; gates 1 to 5 passed or implied', ...
    'Steps', 6, 'MustNotChange', {'Everything'}, 'JournalLines', 0, ...
    'MustChangeText', 'nothing: no file is written', 'MustNotChangeText', 'every fingerprint, the journal', ...
    'Source', 'ruling RL79; ruling RL27', 'Decided', decidedRL79, ...
    'Note', ['Ruling RL79 (design file 11.9): every review answer given is the saved one, resting on the same fingerprints: nothing is ' ...
    'written, no journal line, and no state changes. Allowed exactly when TR18 is.']);
rowList(end+1) = fcn_INTERNAL_transition('TR23', 'approve the review, nothing changed', 'approveReview', ...
    'Variant', 'nothingChanged', 'FlagWrites', false, 'When', fcn_INTERNAL_when('GatesPassedOrImplied', 1:5, 'StepsDone', 6, 'Flags', inCopy), ...
    'AllowedWhenText', 'as TR10: in a working copy; gates 1 to 5 passed or implied; step 6 done', ...
    'Steps', 6, 'MustNotChange', {'Everything'}, 'JournalLines', 0, ...
    'MustChangeText', 'nothing: no file is written', 'MustNotChangeText', 'every fingerprint, the journal', ...
    'Source', 'ruling RL79; rulings RL19, RL27', 'Decided', decidedRL79, ...
    'Note', ['Ruling RL79 (design file 11.9): the review is already approved, resting on the same fingerprints: nothing is written, no ' ...
    'journal line, and no state changes. Allowed exactly when TR10 is.']);
% (TR24 is a build, like TR08 above: the mesh comes out as it was, and the
% records are behind it)
rowList(end+1) = fcn_INTERNAL_transition('TR24', 'build, the mesh unchanged and the records brought up to date', 'build', ...
    'Variant', 'recordsRefreshed', 'When', fcn_INTERNAL_when('GatesPassed', 1:2, 'Flags', inCopy), ...
    'AllowedWhenText', 'as TR08: gates 1 and 2 passed, in a working copy', ...
    'Steps', 3, 'MustChange', {'BuildRecord'}, 'MayChange', {'Stage1RestedOn', 'Derived'}, ...
    'MustNotChange', {'Mesh', 'Labels', 'Flips', 'Lamps', 'Answers'}, 'JournalLines', 1, 'GatesKeep', [1 2], ...
    'StateChanges', [fcn_INTERNAL_change('step', 3, noNames, 'done', ''), fcn_INTERNAL_change('gate', 3, noNames, 'implied', '')], ...
    'MustChangeText', 'step 3 to done; the inputs'' fingerprints recorded (checks\buildInputs); gate 3 to implied; one journal line', ...
    'MustNotChangeText', 'the built mesh and every edit and answer file', ...
    'Source', 'ruling RL86; rulings RL69, RL83', 'Decided', decidedRL86, ...
    'Note', ['Ruling RL86: the inputs changed and the build gives the mesh it gave before (the same flips in another order, say). ' ...
    'TR08 promises a changed mesh and TR20 writes nothing, so without this row every later build was refused. It is known only after the ' ...
    'script returns: see Variant ''recordsRefreshed''. It is allowed exactly when TR08 is, and refused when TR08 is (FT02 mirrors it).']);

% The forbidden attempts: each must be refused and must leave every
% fingerprint unchanged.
rowList(end+1) = fcn_INTERNAL_transition('FT01', 'answer a gate that is held', 'answerGate', ...
    'RefusedWhen', 'targetGateHeld', 'Mirrors', {'TR04', 'TR05', 'TR06', 'TR21'}, ...
    'Why', 'D011: a gate not passed holds everything below', 'Source', 'D011; R7; ruling RL26', ...
    'Note', ['Ruling RL26: answering a gate that has no check (gates 3 to 6) is refused as well; that condition is on the rows this one mirrors ' ...
    '(When.FlagTargetGateAutomatic), and has no forbidden row of its own.']);
rowList(end+1) = fcn_INTERNAL_transition('FT02', 'build while gate 2 is not passed', 'build', ...
    'RefusedWhen', 'gateNotPassed', 'RefusedGate', [1 2], 'Mirrors', {'TR08', 'TR20', 'TR24'}, 'Why', 'R5', 'Source', 'R5; ruling RL18', ...
    'Note', ['Ruling RL18: the gates that can refuse a build are gates 1 and 2 (gate 2 is held while gate 1 is not passed). ' ...
    'Rows TR20 (a build that changes nothing) and TR24 (the mesh unchanged, the records brought up to date) are refused when TR08 is, ' ...
    'so this row mirrors all three.']);
rowList(end+1) = fcn_INTERNAL_transition('FT03', 'save flips while gate 1 is not passed (no override: Q154 A)', 'saveFaceFlips', ...
    'RefusedWhen', 'gateNotPassed', 'RefusedGate', 1, 'Mirrors', {'TR07', 'TR19'}, 'Why', 'R5', 'Source', 'R5; Q154 A, D015; ruling RL77', ...
    'Note', 'Ruling RL77: row TR19 (the same flips saved again on changed covers) is refused when TR07 is, so this row mirrors both.');
rowList(end+1) = fcn_INTERNAL_transition('FT04', 'any write to the library copy other than TR11', 'anyWrite', ...
    'RefusedWhen', 'libraryWriteNotCommit', 'Mirrors', {'TR11'}, ...
    'Why', 'the working copy exists so the library is never half-edited', 'Source', 'ruling RL19', ...
    'Note', ['Ruling RL1: the import (TR17) works in a working copy, so this row keeps no second exception. Ruling RL19: every row that writes ' ...
    'asks for the flag isWorkingCopy, which is how the table refuses a save on the library folder.']);
rowList(end+1) = fcn_INTERNAL_transition('FT05', 'any writing action on a folder classed error', 'anyWrite', ...
    'RefusedWhen', 'classError', 'Why', '6.8, fail closed', 'Source', 'section 6.8; constraint AC9', ...
    'Note', ['Ruling RL4 (design file 11.9): on a folder classed error the report, discard (TR12) and set aside (TR14, which changes no file inside ' ...
    'the folder) remain; nothing else, and no working copy is made from it. Those two rows are the only ones with error among their classes.']);
rowList(end+1) = fcn_INTERNAL_transition('FT06', 'an action whose data its L1 writer refuses (an edit with an empty filter: W027)', 'anyWrite', ...
    'RefusedWhen', 'writerRefusesData', 'Why', '4.2', 'Source', 'section 4.2; W027', 'Note', '');

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% EDIT HERE (4 of 5): the repair table (design file, section 6.8, with
% the rulings RL21 to RL24: ON07 withdrawn, ON11 added).
%
% One line per row:
%   {Code, EvidenceClass, Finding, NextTo, {NextKind, NextNumber, NextWord},
%    Repair, RepairKey, ClearedBy, FlagNeedsRepair, FlagAsks, Steps,
%    StepsFrom, FoundBy, Facts, From, Note}
%
% The table has no column "steps it touches": Steps and StepsFrom are
% read from each row's words, and each Note says how.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% The findings that no fact shows yet (FlagDetectable is false for them;
% ruling RL8): ON09, until the actions of P4 leave a marker.
notDetectable = {'ON09'};
% The repairs that change a step's own file, and so need that step's
% gates as its own save does (FlagNeedsStepGates is true for them;
% ruling RL51): remove an edit (ON05), drop unmatched flips (ON06).
needsStepGates = {'ON05', 'ON06'};
% What each repair writes (ruling RL81), with the names the transitions
% use. One line per repair that runs:
%   {Code, MustChange, MayChange, MustNotChange, JournalLines}
% A repair that is not here has empty lists and writes no journal line:
% ON01 (refused until P7), ON04 (no repair), ON09 and ON10 (the repair
% action does not make them). 'Journal' is put into MustChange from
% JournalLines, as for a transition. Row TR13's MustNotChange, the
% library's copy, holds for every repair and is not repeated.
%   ON02: the journal note is the one line; no file changes.
%   ON05: the label edits (or, when no edit is left, the file moved aside).
%   ON06: the flips; the flips' rested-on record only when it was a record
%         of the flips as they were (MayChange: the row's words do not
%         call for it; the repair action carries it forward).
%   ON08: as row TR14, with what making the fresh copy may write (TR01).
%   ON11: the start record.
repairWrites = {
    'ON02', noNames,                                         noNames,                     {'Labels', 'Flips', 'Lamps', 'Mesh', 'Answers'}, 1
    'ON05', {'Labels'},                                      noNames,                     {'Flips', 'Mesh', 'Answers'},                    1
    'ON06', {'Flips'},                                       {'RestedOn'},                {'Labels', 'Answers'},                           1
    'ON08', {'SetAsideFolder', 'WorkingCopy', 'StartRecord'}, {'BuildRecord', 'RestedOn'}, {'SetAsideFiles'},                               1
    'ON11', {'StartRecord'},                                 noNames,                     {'Labels', 'Flips', 'Lamps', 'Mesh', 'Answers'}, 1
    };
% The repairs that cannot run yet, with the reason allowed gives (ruling
% RL67): {Code, RefusedReason}
repairRefused = {
    'ON01', 'making the stage-1 cache alone is not built yet (P7)'
    };
noItem = {'', none, ''};
repairList = {
    'ON01', 'S', 'the stage-1 cache is missing, cannot be read, or holds no usable mesh, while the built mesh is present', ...
    'the same state, the editors using the built mesh', noItem, ...
    'make the stage-1 cache again (a derived file; no gate is needed; no state changes)', 'rebuildStage1', '', true, false, none, 'fixed', 'classify', ...
    {'Exists.Stage1', 'Readable.Stage1', 'Exists.Mesh'}, 'survey (3); main falls back today', ...
    ['Ruling RL23, newer than the row''s "none needed": with no readable stage-1 cache the covers are not known, so the repair is its own action ' ...
    'through TR13: make the cache again. It needs no gate and asks nothing. Ruling RL47: the finding covers every case in which the stage-1 form ' ...
    'was asked for and fell back beside a built mesh. Ruling RL22 (it reverses RL8''s half): a stale cache is no finding; ' ...
    'it is a derived file, never read when stale (D021). Steps: none; it touches no step''s files. ' ...
    'Ruling RL67: the cache cannot be made alone before plan step P7, so until then the repair row stays and allowed refuses it ' ...
    '(RefusedReason); this reverses nothing in RL23.']
    'ON02', 'C', 'an edit file''s fingerprint changed and the journal has no line for it', ...
    'the state the fingerprints give', noItem, ...
    'add a journal line "changed outside, seen at ..."', 'journalNote', '', true, false, none, 'file', 'health', ...
    noNames, 'F6, W025', ...
    ['Found by the separate folder-health check, which may read the journal and reports it as a notice; never by gather, classify or decide (D022, Q162 A). ' ...
    'So it is never among a state''s findings and locks nothing; the caller hands the notice to the repair (RL25). No field of the facts shows it. ' ...
    'Steps: the step whose file changed.']
    'ON04', 'C', 'a gate''s answer has no fingerprint', ...
    'that gate "stale"', {'gate', 0, 'stale'}, ...
    'none needed: check the gate again', '', 'answerGate', false, false, none, 'gate', 'classify', ...
    {'Gate.Answer', 'Gate.AnswerFingerprint'}, 'Q116', 'Steps: the step of the gate whose answer it is. It needs no repair, so it locks nothing (RL21).'
    'ON05', 'C', 'a label edit whose picking filter is empty, which would pick every face', ...
    'the state without that edit', noItem, ...
    'show the edit; the person removes or redoes it', 'removeEdit', 'saveLabelEdits', true, true, [1 4], 'fixed', 'classify', ...
    {'LabelEdits.NumEmptyFilter'}, 'W027', 'Steps: the two steps whose editor saves label edits (step 1''s "Mark lamps and glass", step 4''s "Name each lamp").'
    'ON06', 'C', 'saved flips that match no face of the mesh (NumMissing from fcn_CarMesh3D_applyFaceFlips)', ...
    'Turn faces outward: out of date', {'step', 2, 'outOfDate'}, ...
    'show the unmatched flips; drop them or redo the step', 'dropFlips', 'saveFaceFlips', true, true, 2, 'fixed', 'classify', ...
    {'FaceFlips.NumMissing'}, 'W023, B001', ''
    'ON08', 'E', 'the library copy changed after the working copy was made', ...
    'the state the fingerprints give; a commit is refused', noItem, ...
    'set the working copy aside and make a new one', 'setAsideAndRecopy', '', true, true, 7, 'file', 'classify', ...
    {'Library.FlagKnown', 'Library.ChangedSinceStart', 'Commit.FlagLibraryChanged'}, 'cannot be seen today (6.10, DF06); settled D023, D024 (Q153 A)', ...
    ['Ruling RL49, newer than the row''s "nothing to commit on the library''s copy": the finding changes no step''s word; step 7 follows its ' ...
    'fingerprints, and the finding locks the commit. ' ...
    'Ruling RL7 (design file 11.9): this is an off-nominal finding with a repair, not a class of folder; the E is the kind of evidence (still a guess). ' ...
    'D023, D024: a start record written with the working copy is compared with the library''s fingerprints in every state report, file by file, so the finding ' ...
    'is seen at every step. A commit is refused while it stands (TR11, the flag libraryUnchanged). Steps: step 7, and the steps whose files ' ...
    '(tables.Steps.Files) changed in the library.']
    'ON09', 'E', 'files of an interrupted save or build ("may be part built", main 1359)', ...
    'the state the whole files give', noItem, ...
    'build again; a leftover file goes on the delete_ready.txt route, never deleted by code', 'buildAgain', 'build', true, true, 3, 'file', 'classify', ...
    noNames, 'main writes no marker today', ...
    ['Ruling RL8: no fact shows an interrupted save or build until the actions of P4 leave a marker (main writes none today), so FlagDetectable ' ...
    'is false and classify does not report it before then. Steps: the build, and the step of an interrupted save''s file.']
    'ON10', 'S', 'the vehicle''s script does not replay saved flips (an older copy of the template), and a flips file exists or step 2 is asked for', ...
    'Turn faces outward: cannot start', {'step', 2, 'cannotStart'}, ...
    'regenerate the script from the template, keeping its settings', 'regenerateScript', '', true, true, 2, 'fixed', 'classify', ...
    {'ScriptReplaysFlips', 'Exists.FaceFlips'}, 'F5: 6 scripts; one has a working copy', ...
    '"or step 2 is asked for" is not a fact of the folder: classify can see only the flips-file half of the finding.'
    'ON11', 'C', 'this working copy''s record of what it started from is missing, cannot be read, or does not cover every file a commit carries', ...
    'the state the fingerprints give; a commit is refused', noItem, ...
    'ask the person whether the library has changed since this copy was made; on No, write the start record from the library as it is now', ...
    'writeStartRecord', '', true, true, 7, 'fixed', 'classify', ...
    {'RestedOn.Start', 'Kind'}, 'ruling RL24 (2026-12-27); not in the design file''s repair table yet', ...
    ['Ruling RL24 (design file 11.9; it reverses RL7''s stopgap, which failed open): a working copy from before the start record existed (D023) ' ...
    'is this finding, and a commit is refused until its repair. Ruling RL47: so is a start record that cannot be read or lacks the whole-folder ' ...
    'fingerprint. It is the third class as Sean described it on 2026-12-25: "off-nominal but ' ...
    'correctable situations... clearly correctable via minor user queries or adding simple assumptions". The letter C is given as to the other ' ...
    'findings not seen in the survey. What the repair does on Yes is not said by the ruling.']
    };
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% EDIT HERE (5 of 5): the words of the tables, the lists a reader checks
% a word against (ruling RL54). A word added to a table above is added
% here; the test script fails on a word that is used and not listed, and
% on one that is listed and not used.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
words = struct();
words.StepStates = stepWords;
words.GateStates = {'notChecked', 'passed', 'failed', 'stale', 'implied'};
words.Flags = {'inLibrary', 'isWorkingCopy', 'noWorkingCopy', 'workingCopyWithChanges', 'meshExists', 'noMesh', 'importInputsExist', ...
    'findingPresent', 'libraryUnchanged'};
words.ActionKeys = {'makeWorkingCopy', 'saveLabelEdits', 'answerGate', 'saveFaceFlips', 'build', 'saveLampFunctions', 'approveReview', ...
    'commit', 'discard', 'repair', 'setAside', 'resume', 'importModel', 'saveReviewAnswers', 'anyWrite'};
words.RefusedWhen = {'targetGateHeld', 'gateNotPassed', 'libraryWriteNotCommit', 'classError', 'writerRefusesData'};
words.StepsFrom = {'fixed', 'file', 'gate'};
words.Classes = {'nominal', 'offNominal', 'error'};
words.StateChangeIf = {'answered'};
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% END OF EDIT HERE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% The steps as a structure array. (struct() would spread a cell array
% over several entries, so each field is set by itself.)
numSteps = size(stepList, 1);
steps = repmat(struct('Number', 0, 'Key', '', 'Name', '', 'FileIs', '', 'Files', [], 'BuildInputs', [], 'FlagOnLadder', false, 'Gate', 0, ...
    'OpenWhenGates', none, 'OutOfDateBy', [], 'States', [], 'Decided', '', 'Note', ''), 1, numSteps);
for ithStep = 1:numSteps
    steps(ithStep).Number = stepList{ithStep, 1};
    steps(ithStep).Key = stepList{ithStep, 2};
    steps(ithStep).Name = stepList{ithStep, 3};
    steps(ithStep).FileIs = stepList{ithStep, 4};
    steps(ithStep).Files = stepList{ithStep, 5};
    steps(ithStep).BuildInputs = noNames;
    if strcmp(stepList{ithStep, 2}, buildInputsKey)
        steps(ithStep).BuildInputs = buildInputs;
    end
    steps(ithStep).FlagOnLadder = stepList{ithStep, 1} >= 1;
    steps(ithStep).Gate = stepList{ithStep, 6};
    steps(ithStep).OpenWhenGates = stepList{ithStep, 7};
    steps(ithStep).OutOfDateBy = stepList{ithStep, 8};
    steps(ithStep).States = stepWords;
    steps(ithStep).Decided = stepList{ithStep, 9};
    steps(ithStep).Note = stepList{ithStep, 10};
end

% The gates
numGates = size(gateList, 1);
gates = repmat(struct('Number', 0, 'Key', '', 'Step', 0, 'Question', '', 'Check', '', 'Assessment', '', 'RestsOn', [], 'ImpliedNeeds', [], ...
    'WorkedOutGates', none, 'WorkedOutSteps', none, 'FixIfNo', '', 'FixStep', 0, 'States', [], 'Note', ''), 1, numGates);
for ithGate = 1:numGates
    gates(ithGate).Number = gateList{ithGate, 1};
    gates(ithGate).Key = gateList{ithGate, 2};
    gates(ithGate).Step = gateList{ithGate, 1};   % (a gate belongs to the step of its number)
    gates(ithGate).Question = gateList{ithGate, 3};
    gates(ithGate).Check = gateList{ithGate, 4};
    gates(ithGate).Assessment = gateList{ithGate, 5};
    gates(ithGate).RestsOn = gateList{ithGate, 6};
    gates(ithGate).ImpliedNeeds = gateList{ithGate, 7};
    gates(ithGate).WorkedOutGates = gateList{ithGate, 8};
    gates(ithGate).WorkedOutSteps = gateList{ithGate, 9};
    gates(ithGate).FixIfNo = gateList{ithGate, 10};
    gates(ithGate).FixStep = gateList{ithGate, 11};
    gates(ithGate).States = gateList{ithGate, 12};
    gates(ithGate).Note = gateList{ithGate, 13};
end

% The repairs
numRepairs = size(repairList, 1);
repairs = repmat(struct('Code', '', 'EvidenceClass', '', 'Finding', '', 'NextTo', '', 'NextKind', '', 'NextNumber', none, 'NextWord', '', ...
    'Repair', '', 'RepairKey', '', 'ClearedBy', '', 'FlagNeedsRepair', false, 'FlagNeedsStepGates', false, 'FlagAsks', false, 'Steps', none, 'StepsFrom', '', ...
    'FoundBy', '', 'FlagDetectable', true, 'Facts', [], 'Transition', 'TR13', 'MustChange', [], 'MayChange', [], 'MustNotChange', [], ...
    'JournalLines', 0, 'RefusedReason', '', 'From', '', 'Note', ''), 1, numRepairs);
for ithRepair = 1:numRepairs
    repairs(ithRepair).Code = repairList{ithRepair, 1};
    repairs(ithRepair).EvidenceClass = repairList{ithRepair, 2};
    repairs(ithRepair).Finding = repairList{ithRepair, 3};
    repairs(ithRepair).NextTo = repairList{ithRepair, 4};
    nextItem = repairList{ithRepair, 5};
    repairs(ithRepair).NextKind = nextItem{1};
    repairs(ithRepair).NextNumber = nextItem{2};
    repairs(ithRepair).NextWord = nextItem{3};
    repairs(ithRepair).Repair = repairList{ithRepair, 6};
    repairs(ithRepair).RepairKey = repairList{ithRepair, 7};
    repairs(ithRepair).ClearedBy = repairList{ithRepair, 8};
    repairs(ithRepair).FlagNeedsRepair = repairList{ithRepair, 9};
    repairs(ithRepair).FlagNeedsStepGates = any(strcmp(needsStepGates, repairList{ithRepair, 1}));
    repairs(ithRepair).FlagAsks = repairList{ithRepair, 10};
    repairs(ithRepair).Steps = repairList{ithRepair, 11};
    repairs(ithRepair).StepsFrom = repairList{ithRepair, 12};
    repairs(ithRepair).FoundBy = repairList{ithRepair, 13};
    repairs(ithRepair).FlagDetectable = ~any(strcmp(notDetectable, repairList{ithRepair, 1}));
    repairs(ithRepair).Facts = repairList{ithRepair, 14};
    % (what the repair writes; empty lists and no journal line for a
    % repair that is not in the list: ruling RL81)
    repairs(ithRepair).MustChange = noNames;
    repairs(ithRepair).MayChange = noNames;
    repairs(ithRepair).MustNotChange = noNames;
    writesPlace = find(strcmp(repairWrites(:, 1), repairList{ithRepair, 1}), 1);
    if ~isempty(writesPlace)
        repairs(ithRepair).MustChange = repairWrites{writesPlace, 2};
        repairs(ithRepair).MayChange = repairWrites{writesPlace, 3};
        repairs(ithRepair).MustNotChange = repairWrites{writesPlace, 4};
        repairs(ithRepair).JournalLines = repairWrites{writesPlace, 5};
        if isequal(repairs(ithRepair).JournalLines, 1)
            repairs(ithRepair).MustChange{end+1} = 'Journal';
        end
    end
    % (why it cannot run yet; '' when it can: ruling RL67)
    refusedPlace = find(strcmp(repairRefused(:, 1), repairList{ithRepair, 1}), 1);
    if ~isempty(refusedPlace)
        repairs(ithRepair).RefusedReason = repairRefused{refusedPlace, 2};
    end
    repairs(ithRepair).From = repairList{ithRepair, 15};
    repairs(ithRepair).Note = repairList{ithRepair, 16};
end

% (struct() would spread the list of keys over several entries, so it is
% set by itself)
tables = struct('Steps', steps, 'Gates', gates, 'Transitions', rowList, 'Repairs', repairs, 'ReviewKeys', [], 'Words', [], 'Version', '2026-12-28d');
tables.ReviewKeys = reviewKeys;
tables.Words = words;

%% Plot the results (for debugging)?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____       _
%  |  __ \     | |
%  | |  | | ___| |__  _   _  __ _
%  | |  | |/ _ \ '_ \| | | |/ _` |
%  | |__| |  __/ |_) | |_| | (_| |
%  |_____/ \___|_.__/ \__,_|\__, |
%                            __/ |
%                           |___/
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if flag_do_plots
    % (no plot: the counts, as text)
    tableOfRow = {rowList.Table};
    fprintf(1, 'Process tables, version %s: %d steps, %d gates, %d transitions and %d forbidden attempts, %d repairs, %d review keys\n', ...
        tables.Version, numSteps, numGates, nnz(strcmp(tableOfRow, 'transition')), nnz(strcmp(tableOfRow, 'forbidden')), numRepairs, numel(reviewKeys));
    for ithStep = 1:numSteps
        fprintf(1, '  step %d  %-20s gate %d\n', steps(ithStep).Number, steps(ithStep).Name, steps(ithStep).Gate);
    end
    numNotes = nnz(~cellfun(@isempty, [{steps.Note}, {gates.Note}, {rowList.Note}, {repairs.Note}]));
    fprintf(1, '  entries with a Note: %d\n', numNotes);
end

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',debugStack(1).name,debugStack(1).file);
end

end % Ends main function

%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   ______                _   _
%  |  ____|              | | (_)
%  | |__ _   _ _ __   ___| |_ _  ___  _ __  ___
%  |  __| | | | '_ \ / __| __| |/ _ \| '_ \/ __|
%  | |  | |_| | | | | (__| |_| | (_) | | | \__ \
%  |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Functions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_when
function when = fcn_INTERNAL_when(varargin)
% One alternative of a row's "allowed when", from Name, value pairs. What
% is not named asks nothing.
when = struct();
when.Mode = '';
when.ActionKey = '';
when.Step = zeros(1, 0);
when.FlagAlways = false;
when.GatesPassed = zeros(1, 0);
when.GatesPassedOrImplied = zeros(1, 0);
when.FlagTargetGateNotHeld = false;
when.FlagTargetStepDone = false;
when.FlagTargetGateAutomatic = false;
when.StepsDone = zeros(1, 0);
when.Flags = cell(1, 0);
for ithPair = 1:2:numel(varargin)
    if ~isfield(when, varargin{ithPair})
        error('CarMesh3D:badTable', 'An "allowed when" has no part named %s.', varargin{ithPair});
    end
    when.(varargin{ithPair}) = varargin{ithPair + 1};
end
end % Ends fcn_INTERNAL_when

%% fcn_INTERNAL_change
function change = fcn_INTERNAL_change(kind, number, from, to, ifText, flagHeld)
% One state change a row asks for: a gate or a step, the states it
% applies from (empty: any), the word it must reach ('': the state the
% rules give), its condition ('': always), and whether the gates named
% must be held afterwards (the overlay; false when not given)
if nargin < 6
    flagHeld = false;
end
change = struct();
change.Kind = kind;
change.Number = number;
change.From = from;
change.To = to;
change.If = ifText;
change.FlagHeld = flagHeld;
end % Ends fcn_INTERNAL_change

%% fcn_INTERNAL_transition
function row = fcn_INTERNAL_transition(id, action, actionKey, varargin)
% One row of the transitions table, from its ID, its words, its key and
% Name, value pairs. An ID that starts with FT is a forbidden attempt: it
% has no alternative under which it is allowed, no class, writes nothing
% and must leave everything unchanged. 'Journal' is put into MustChange
% or MustNotChange from JournalLines, so that the two cannot disagree.
% Every transition row must give JournalLines (1 or 0).
flagForbidden = strncmp(id, 'FT', 2);
emptyWhen = fcn_INTERNAL_when();
emptyChange = fcn_INTERNAL_change('', 0, cell(1, 0), '', '');
row = struct();
row.ID = id;
row.Table = 'transition';
row.Action = action;
row.ActionKey = actionKey;
row.ActionKeys = {actionKey};
row.Variant = '';
row.FlagWrites = true;
row.When = emptyWhen(1, []);
row.AllowedWhenText = '';
row.Classes = {'nominal', 'offNominal'};
row.Steps = zeros(1, 0);
row.MustChange = cell(1, 0);
row.MustNotChange = cell(1, 0);
row.MayChange = cell(1, 0);
row.StateChanges = emptyChange(1, []);
row.GatesKeep = zeros(1, 0);
row.JournalLines = NaN;
row.MustChangeText = '';
row.MustNotChangeText = '';
row.RefusedWhen = '';
row.RefusedGate = zeros(1, 0);
row.Why = '';
row.Mirrors = cell(1, 0);
row.Source = '';
row.Decided = '';
row.Note = '';
if flagForbidden
    row.Table = 'forbidden';
    row.FlagWrites = false;
    row.AllowedWhenText = action;
    row.Classes = cell(1, 0);
    row.MustNotChange = {'Everything'};
    row.JournalLines = 0;
    row.MustChangeText = 'nothing: the attempt is refused';
    row.MustNotChangeText = 'every fingerprint';
end
for ithPair = 1:2:numel(varargin)
    if ~isfield(row, varargin{ithPair})
        error('CarMesh3D:badTable', 'A transition row has no part named %s.', varargin{ithPair});
    end
    row.(varargin{ithPair}) = varargin{ithPair + 1};
end
if ~flagForbidden && isempty(row.When)
    error('CarMesh3D:badTable', 'The row %s does not say when it is allowed.', id);
end
if isnan(row.JournalLines)
    error('CarMesh3D:badTable', 'The row %s does not say whether it writes a journal line.', id);
end
% The journal, in the two lists. It is not named among what must not
% change where 'Everything' already holds it, nor where the working copy
% itself is gone (TR12: its journal goes with it).
if isequal(row.JournalLines, 1)
    row.MustChange{end+1} = 'Journal';
elseif ~any(strcmp(row.MustNotChange, 'Everything')) && ~any(strcmp(row.MustChange, 'WorkingCopy'))
    row.MustNotChange{end+1} = 'Journal';
end
end % Ends fcn_INTERNAL_transition
