% script_test_fcn_CarMesh3D_processEndToEnd.m
% The scripted end-to-end run of the process (plan step P4 of
% Documents/Documentation_CarMesh3D_processStructure.md; its section 7:
% "the whole end-to-end run can be scripted ... That script is the test of
% the process"). It tests no single function: it walks ONE vehicle up the
% whole ladder as a person would, and every write is made by an action of
% layer 4 (the fcn_CarMesh3D_action... functions), never by a writer of
% layer 1 and never by hand.
%
% EVERYTHING IS DONE IN A NEW FOLDER UNDER tempdir, on a demo copy of
% 2009_Honda_Fit_Sport: it stands in as the LIBRARY's copy, in
% <test folder>\Library\<ID>, and the working copy is made beside it by
% fcn_CarMesh3D_actionMakeWorkingCopy, in <test folder>\Working\<ID>. THE
% ONLY "LIBRARY" THIS TEST COMMITS INTO IS THAT DEMO COPY. Every folder
% handed to an action is checked against tempdir first.
%
% NEVER A REAL BUILD. The build action is handed a stand-in Runner (it
% moves one corner of the built mesh by 1 um), as
% script_test_fcn_CarMesh3D_actionBuild does: a real build from a folder
% outside the repo can write into the repo's own LargeData (that test's
% header says how).
%
% THE WALK, in four parts:
%   A. Up the ladder: make a working copy; mark covers (two body faces
%      painted as glass); gate 1; the flips; gate 2; build; name lamps (a
%      label save that leaves the covers the same); build again; wire the
%      lamps; the review's answers; an answer to a review question whose
%      fingerprint is not known (it must be refused: ruling RL78, open
%      point CG31); approve; save to the (temp) library.
%   B. Going back (decisions D014, D015): from the top, a label save that
%      changes the covers; then gate 1 again, THE SAME FLIPS saved again
%      (row TR19), gate 2, build, the review's answers, approve.
%   C. Discard that working copy; make a fresh one; change it; set it
%      aside.
%   D. The flips changed after a build (provisional, the lead's default A
%      for open question Q180): on the fresh copy, build; save CHANGED
%      flips (one saved flip left out); answer gate 2; build again. After
%      the flips save the stage-1 mesh is the one made before the flips
%      changed: it is still used, gates 1 and 2 are judged on it, each of
%      the three actions is allowed and runs, and the facts and the report
%      say that the stage-1 mesh is older than the flips. After the build
%      they say so no longer.
%
% AFTER EVERY ACTION the state is asked again with no window
% (fcn_CarMesh3D_processGather at depth 'full', then
% fcn_CarMesh3D_processClassify and fcn_CarMesh3D_processDecide), and
% these are checked:
%   1. the action reported nothing broken, and took the row expected;
%   2. the state the action returned is the state asked again;
%   3. the state changes its row of the transitions table names
%      (StateChanges, GatesKeep) hold;
%   4. every gate and step has the word this script expects, so that
%      exactly the gates and steps that should have moved did move. The
%      words expected are read from the rules (the header of
%      fcn_CarMesh3D_processDecide). A '?' stands where the rules do not
%      fix the word for this vehicle from the walk alone (a '?*': the word
%      is not fixed, and the gate must be held);
%   5. the library's files are as they were (but for the commit);
%   6. EVERY ACTION KEY OF THE TABLES (tables.Words.ActionKeys, 'anyWrite'
%      apart) is asked of fcn_CarMesh3D_processAllowed in that state, for
%      each of its variants (each gate for 'answerGate', each finding for
%      'repair', each mode of a label save: all read from the tables); and
%      each key that has a refused variant is TRIED AS A DRY RUN through
%      its action, with the first such variant, and must come back refused
%      with nothing written. A key that has no action function ('resume')
%      is named in the trace.
% A check that does not hold is collected in the list "surprises", so that
% the walk goes on and one run shows everything; the list is asserted empty
% at the END of this script.
%
% IF AN ACTION THAT SHOULD RUN IS REFUSED, the walk is not forced: the
% rest of that part is marked "BLOCKED by <the reason>" in the trace, and
% the script fails at its end with that reason.
%
% THE TRACE: one line per action (the action, its row, the seconds, the
% state before and after, what moved, what the row does not name, the
% forbidden keys), printed. The three reports of
% fcn_CarMesh3D_processReport (start, middle, end) are printed too. When
% the environment variable MATLABFLAG_CARMESH3D_ENDTOEND_TRACE names a
% file, the same lines are also written there; by default nothing is
% written outside tempdir.
%
% FOUND BY THE FIRST RUN (2026-12-28), AND SINCE CORRECTED IN THE CODE
% (ruling RL87): gate 2 did not go stale when the covers changed. Row TR02
% says "gate 2 to stale if answered" (decision D027) and Gates(2).RestsOn
% is {'Flips','Covers'}, but the fingerprint of gate 2's answer was made
% from the stage-1 mesh's faces alone (fcn_CarMesh3D_assess_faceDirections),
% so it was the same before and after a cover change: from the top, after
% B01 gate 2 read "not checked", and after gate 1 was answered again and
% the same flips were saved (row TR19) the OLD Yes stood again as passed,
% with nobody asked. The first run asserted that as it was, marked as
% known. Since ruling RL87 fcn_CarMesh3D_processGather gives gate 2 one
% fingerprint of the assessment's fingerprint AND the covers' fingerprint
% (and, since ruling RL89, the flips file's own, which moves nothing here:
% B03 saves the SAME flips, and layer 1 then writes no file),
% and PART B NOW ASSERTS WHAT ROW TR02 SAYS: after B01 gate 2 is stale
% under gate 1's hold; after B02 stale; after B03 (the same flips, row
% TR19) still stale, so the build is refused; B04 answers it again by row
% TR04 (the fingerprint saved with the old Yes is not the fingerprint of
% now, so the answer is written: it is no repeat, row TR21). NOT YET RUN
% with these expectations: the lead runs this script.
%
% TIME: a full gather takes about 15 s; an action makes two, the state
% asked again one, and each dry run one. The run of 2026-12-28 made 24
% actions and 182 dry runs in 3890 s (65 minutes); part D, added since, has
% four more actions and two reports (about 12 minutes more, an estimate).
% Set flagDryRunEveryState to false
% (below) to skip a dry run whose key, variant and reason of refusal were
% already tried in an earlier state: about half the time. The test folder
% is left where it is (discarded and committed working copies go to the
% Recycle Bin through the actions). Its path is printed.

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processEndToEnd
%   % * First write (drafted with Claude): plan step P4, the scripted
%   %   % end-to-end run
%   % * After its first run (drafted with Claude): part B holds gate 2 as
%   %   % the code gives it after a cover change, marked as known (see
%   %   % FOUND BY THIS RUN); the first run expected the row's reading and
%   %   % showed six differences, all from that one cause
%   % * Ruling RL87 (drafted with Claude): gate 2's fingerprint now rests
%   %   % on the covers too, so part B is put back to row TR02's reading:
%   %   % the "Known" marks for gate 2 are taken out; gate 2 is stale after
%   %   % B01, B02 and B03, the build is refused after B03, and B04 is row
%   %   % TR04. The header's FOUND BY THIS RUN is kept as history
%   % * Part D (drafted with Claude; provisional, the lead's default A
%   %   % for open question Q180): after a build, changed flips, gate 2
%   %   % and a build again; the stage-1 mesh older than the flips is used
%   %   % and reported, then no longer reported after the build
%   % * Ruling RL89 (drafted with Claude): gate 2's fingerprint is also
%   %   % of the flips file's own. Parts A to C read again against it: no
%   %   % expectation moves. In part D the changed flips are the saved
%   %   % ones but for the last; the search for a flip that turns a face
%   %   % is taken out (none would be found on a stage-1 mesh that holds
%   %   % the flips already)

% TO-DO:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processEndToEnd
%   % * State the words left '?' once the rules fix them (step 6 after a
%   %   % label save or a build; gate 6 on a copy fresh from the library)
%   % * A repair and the import are only tried as dry runs here: the Fit
%   %   % has no finding and has a mesh

%% Set up the workspace
close all;

% For automatic testing only: the settings of the run
flagDryRunEveryState = true;   % false: a dry run already tried with the same key, variant and reason is skipped
vehicleID = '2009_Honda_Fit_Sport';
runTimer = tic;
pathBefore = path;
numFiguresBefore = numel(findall(groot, 'Type', 'figure'));
numTimersBefore = numel(timerfindall);

% For automatic testing only: the test folders under tempdir
tempRoot = char(java.io.File(tempdir).getCanonicalPath());
testRoot = [tempname '_CarMesh3D_processEndToEnd'];
mkdir(fullfile(testRoot, 'Library'));
mkdir(fullfile(testRoot, 'Working'));
testRoot = char(java.io.File(testRoot).getCanonicalPath());
demoFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=fullfile(testRoot, 'Library'), FigNum=-1);
libraryFolder = char(java.io.File(demoFiles.Folder).getCanonicalPath());
workingFolder = fullfile(testRoot, 'Working', vehicleID);
% (NEVER a path inside the repo: every folder handed on starts with tempdir)
fcn_INTERNAL_mustBeTemp(tempRoot, libraryFolder, workingFolder);
assert(~strcmpi(libraryFolder, demoFiles.SourceFolder));

% For automatic testing only: what the walk carries from action to action
walk = struct();
walk.TempRoot = tempRoot;
walk.TestRoot = testRoot;
walk.VehicleID = vehicleID;
walk.LibraryFolder = libraryFolder;
walk.WorkingFolder = workingFolder;
walk.Tables = fcn_CarMesh3D_processSteps(FigNum=-1);
walk.TraceFile = getenv('MATLABFLAG_CARMESH3D_ENDTOEND_TRACE');
walk.FlagDryRunEveryState = flagDryRunEveryState;
walk.State = [];
walk.Facts = [];
walk.Surprises = cell(1, 0);
walk.Blocked = '';
walk.Highest = '(no action was done)';
walk.NumActions = 0;
walk.NumDryRuns = 0;
walk.NumDryRunsSkipped = 0;
walk.NumKnown = 0;
walk.NoAction = cell(1, 0);
walk.Tried = containers.Map('KeyType', 'char', 'ValueType', 'logical');
walk.Named = containers.Map('KeyType', 'char', 'ValueType', 'any');
walk.RootListing = cell(0, 1);
if ~isempty(walk.TraceFile)
    % (the trace file is started empty; each line is added as it is made)
    traceID = fopen(walk.TraceFile, 'w');
    assert(traceID > 0, 'The trace file cannot be written: %s', walk.TraceFile);
    fclose(traceID);
end
fcn_INTERNAL_trace(walk, sprintf('END-TO-END RUN of the process, tables version %s, vehicle %s', walk.Tables.Version, vehicleID));
fcn_INTERNAL_trace(walk, sprintf('The test folder is: %s (it is left there: nothing is deleted by code)', testRoot));
fcn_INTERNAL_trace(walk, 'A gate''s word with * is held. Each line: action | row | seconds | before | after | moved | forbidden keys.');

% The words of the states, for the lists below
P = 'passed'; S = 'stale'; N = 'notChecked'; I = 'implied';
D = 'done'; O = 'outOfDate'; U = 'notDone'; Q = '?';
held = @(word) [word '*'];
% (what a label save that changes the covers must lock: every later step,
% until its gate is answered again: D014, D015)
lockedAfterCovers = {'saveFaceFlips', 'build', 'saveLampFunctions', 'saveReviewAnswers', 'approveReview', 'commit', 'saveLabelEdits'};

% The state of the library's copy before anything is done, and its report
fprintf(1,'Asking the state of the library''s copy (one full gather, about 15 s), and its report (one more)...\n');
[walk.State, walk.Facts] = fcn_INTERNAL_ask(walk, 'library');
walk.RootListing = fcn_INTERNAL_listing(testRoot);
[gatesStart, stepsStart] = fcn_INTERNAL_words(walk.State);
fcn_INTERNAL_trace(walk, sprintf('START (the library''s copy) | G[%s] S[%s]', strjoin(gatesStart, ' '), strjoin(stepsStart, ' ')));
walk = fcn_INTERNAL_report(walk, 'library', 'REPORT AT THE START (the library''s copy)');

%% DEMO case: the first action of the walk: make a working copy
figNum = 10001;
titleString = sprintf('DEMO case: the first action of the walk: make a working copy');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
fprintf(1,'Making the working copy (two full gathers), asking the state again, and the dry runs (about 4 minutes)...\n');

% For automatic testing only: the two folders are under tempdir
fcn_INTERNAL_mustBeTemp(tempRoot, libraryFolder, workingFolder);
actionTimer = tic;

% libraryFolder: the vehicle's folder in the library (here a demo copy)
% workingFolder: where the working copy is made
% Who: who does it, for the records and the journal
[state, info] = fcn_CarMesh3D_actionMakeWorkingCopy(libraryFolder, workingFolder, Who='TESTER');

% Check variable types and sizes
assert(isstruct(state) && isscalar(state) && isstruct(info) && isscalar(info));

% Check variable values: row TR01, and everything the header lists
spec = fcn_INTERNAL_spec('A01', 'make a working copy', 'makeWorkingCopy', {'TR01'}, ...
    {S, '?*', held(I), held(I), held(I), '?*'}, {D, D, D, D, D, D, Q});
walk = fcn_INTERNAL_afterAction(walk, spec, state, info, toc(actionTimer));
assert(isempty(walk.Blocked), 'The working copy could not be made: %s', walk.Blocked);

% Nothing is plotted
assert(isempty(findobj('Number',figNum)));

%% TEST case: up the ladder, step by step and gate by gate, to the library
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: up the ladder (about 12 actions; about 35 minutes with every dry run)\n', figNum);

% Step 1, "Mark lamps and glass": two body faces painted as glass (TR02)
spec = fcn_INTERNAL_spec('A02', 'save label edits, mark covers: two body faces painted as glass', 'saveLabelEdits', {'TR02'}, ...
    {S, held(S), held(N), held(I), held(I), '?*'}, {D, O, O, D, D, Q, U});
spec.Call = @() fcn_INTERNAL_doLabels(walk, 'glass', 'markCovers', 'A02');
walk = fcn_INTERNAL_step(walk, spec);

% Gate 1
spec = fcn_INTERNAL_spec('A03', 'answer gate 1 Yes', 'answerGate', {'TR04'}, ...
    {P, S, held(N), held(I), held(I), held(N)}, {D, O, O, D, D, Q, U}, 'Target', 1);
spec.Call = @() fcn_INTERNAL_doGate(walk, 1);
walk = fcn_INTERNAL_step(walk, spec);

% Step 2, "Turn faces outward": the same faces turned, saved in the other order (TR07)
spec = fcn_INTERNAL_spec('A04', 'save face flips: the same faces, in the other order', 'saveFaceFlips', {'TR07'}, ...
    {P, S, held(N), held(I), held(I), held(N)}, {D, D, O, D, D, Q, U});
spec.Call = @() fcn_INTERNAL_doFlips(walk, 'reversed');
walk = fcn_INTERNAL_step(walk, spec);

% Gate 2
spec = fcn_INTERNAL_spec('A05', 'answer gate 2 Yes', 'answerGate', {'TR04'}, ...
    {P, P, N, held(I), held(I), held(N)}, {D, D, O, D, D, Q, U}, 'Target', 2);
spec.Call = @() fcn_INTERNAL_doGate(walk, 2);
walk = fcn_INTERNAL_step(walk, spec);

% Step 3, "Build the mesh" (a stand-in Runner; never the vehicle's script)
spec = fcn_INTERNAL_spec('A06', 'build (stand-in Runner)', 'build', {'TR08'}, ...
    {P, P, I, I, I, N}, {D, D, D, D, D, Q, U});
spec.Call = @() fcn_INTERNAL_doBuild(walk);
walk = fcn_INTERNAL_step(walk, spec);

% (the report in the middle of the walk)
if isempty(walk.Blocked)
    walk = fcn_INTERNAL_report(walk, 'working', 'REPORT IN THE MIDDLE (after the first build)');
end

% Step 4, "Name each lamp": a label save that leaves the covers the same
% (the last edit made again: the file changes, the labels do not) (TR16)
spec = fcn_INTERNAL_spec('A07', 'save label edits, name lamps: the covers the same', 'saveLabelEdits', {'TR16'}, ...
    {P, P, N, held(I), held(I), held(N)}, {D, D, O, D, D, Q, U});
spec.Call = @() fcn_INTERNAL_doLabels(walk, 'again', 'nameLamps', 'A07');
walk = fcn_INTERNAL_step(walk, spec);

% Step 3 again: the label save put the build out of date
spec = fcn_INTERNAL_spec('A08', 'build again (stand-in Runner)', 'build', {'TR08'}, ...
    {P, P, I, I, I, N}, {D, D, D, D, D, Q, U});
spec.Call = @() fcn_INTERNAL_doBuild(walk);
walk = fcn_INTERNAL_step(walk, spec);

% Step 5, "Wire the lamps": one value of the first lamp changed (TR09)
spec = fcn_INTERNAL_spec('A09', 'save lamp functions: one value changed', 'saveLampFunctions', {'TR09'}, ...
    {P, P, I, I, I, N}, {D, D, D, D, D, Q, U});
spec.Call = @() fcn_INTERNAL_doLamps(walk);
walk = fcn_INTERNAL_step(walk, spec);

% Step 6, "Review all gates": Yes to every question whose fingerprint is
% known, each with the fingerprint of now (TR18; TR22 when every one is
% saved already, on the same data, by the same person)
spec = fcn_INTERNAL_spec('A10', 'save the review''s answers: Yes to every question that is known', 'saveReviewAnswers', {'TR18'}, ...
    {P, P, I, I, I, N}, {D, D, D, D, D, D, U});
spec.Call = @() fcn_INTERNAL_doReview(walk, 'known');
walk = fcn_INTERNAL_step(walk, spec);

% (open point CG31, ruling RL78: a question whose fingerprint is not known
% cannot be answered through the action; nothing is written)
flagHasUnknown = false;
if isempty(walk.Blocked)
    questionsNow = walk.Facts.Review.QuestionFingerprints;
    flagHasUnknown = ~isempty(questionsNow) && any(~[questionsNow.FlagKnown]);
    if flagHasUnknown
        fcn_INTERNAL_trace(walk, sprintf('Review questions whose fingerprint is not known: %s', ...
            strjoin(cellfun(@(key, why) sprintf('%s (%s)', key, why), {questionsNow(~[questionsNow.FlagKnown]).Key}, ...
            {questionsNow(~[questionsNow.FlagKnown]).Reason}, 'UniformOutput', false), '; ')));
    else
        fcn_INTERNAL_trace(walk, 'NOTE: every review question''s fingerprint is known on this vehicle: the refused answer of CG31 is not tried.');
    end
end
if flagHasUnknown
    spec = fcn_INTERNAL_spec('A10a', 'save an answer to a review question whose fingerprint is not known: REFUSED', 'saveReviewAnswers', {}, ...
        {}, {}, 'FlagExpectRefused', true, 'RefusedText', 'not known');
    spec.Call = @() fcn_INTERNAL_doReview(walk, 'unknown');
    walk = fcn_INTERNAL_step(walk, spec);
end

% Gate 6: approve the review (TR10)
spec = fcn_INTERNAL_spec('A11', 'approve the review', 'approveReview', {'TR10'}, ...
    {P, P, I, I, I, I}, {D, D, D, D, D, D, U});
spec.Call = @() fcn_INTERNAL_doPlain(walk, @fcn_CarMesh3D_actionApproveReview, 'Comment', 'End-to-end run.');
walk = fcn_INTERNAL_step(walk, spec);

% Step 7, "Save to the library" (TR11): the top, "nothing to commit"
spec = fcn_INTERNAL_spec('A12', 'commit: save to the (temp) library', 'commit', {'TR11'}, ...
    {P, P, I, I, I, I}, {D, D, D, D, D, D, D}, 'RememberAs', 'top');
spec.Call = @() fcn_INTERNAL_doPlain(walk, @fcn_CarMesh3D_actionCommit);
walk = fcn_INTERNAL_step(walk, spec);
flagReachedTop = isempty(walk.Blocked) && isKey(walk.Named, 'top');
fcn_INTERNAL_trace(walk, sprintf('PART A ENDS. Reached the top ("nothing to commit"): %d. Highest action done: %s', flagReachedTop, walk.Highest));
assert(isempty(findobj('Number',figNum)));

%% TEST case: going back: a change saved at an earlier step locks every later step (D014, D015), and the climb back (TR19)
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: going back from the top, and up again (7 actions; about 20 minutes with every dry run)\n', figNum);

% From the top: two more body faces painted as glass (TR02). Gate 1 falls
% to stale, every gate below it is held, steps 2 and 3 are out of date,
% and every later step's action is refused.
%
% GATE 2 IS ASSERTED AS ROW TR02 SAYS (ruling RL87; see the header): its
% answer rests on the flips AND the covers, so the Yes given at A05, on
% the covers of then, is stale from B01 on: stale under gate 1's hold
% after B01, stale after B02 and after B03, and answered again at B04.
gateTwoNote = 'gate 2 is stale: its answer rested on the covers of before (row TR02, D027, ruling RL87)';
spec = fcn_INTERNAL_spec('B01', 'from the top: save label edits that change the covers', 'saveLabelEdits', {'TR02'}, ...
    {S, held(S), held(N), held(I), held(I), '?*'}, {D, O, O, D, D, Q, U}, 'MustBeForbidden', lockedAfterCovers, 'Note', gateTwoNote);
spec.Call = @() fcn_INTERNAL_doLabels(walk, 'glass', 'markCovers', 'B01');
walk = fcn_INTERNAL_step(walk, spec);

% Gate 1 answered again: step 2's save is open again, the rest stay locked
% (gate 2 is no longer held, and is still stale)
spec = fcn_INTERNAL_spec('B02', 'answer gate 1 Yes again', 'answerGate', {'TR04'}, ...
    {P, S, held(N), held(I), held(I), held(N)}, {D, O, O, D, D, Q, U}, 'Target', 1, ...
    'MustBeForbidden', setdiff(lockedAfterCovers, {'saveFaceFlips'}, 'stable'), 'MustBeAllowed', {'saveFaceFlips'}, 'Note', gateTwoNote);
spec.Call = @() fcn_INTERNAL_doGate(walk, 1);
walk = fcn_INTERNAL_step(walk, spec);

% Row TR19 (ruling RL77): the same flips saved again on the new covers.
% Step 2 is done again; gate 2 stays stale until it is asked again, so
% the build is still refused (row TR08 asks for gates 1 and 2 passed)
spec = fcn_INTERNAL_spec('B03', 'save face flips: THE SAME flips, after the covers changed', 'saveFaceFlips', {'TR19'}, ...
    {P, S, held(N), held(I), held(I), held(N)}, {D, D, O, D, D, Q, U}, 'MustBeForbidden', {'build'}, ...
    'Note', [gateTwoNote '. The same flips confirmed on the new covers do not bring the old Yes back: gate 2 must be asked again, and the build waits for it']);
spec.Call = @() fcn_INTERNAL_doFlips(walk, 'same');
walk = fcn_INTERNAL_step(walk, spec);

% Gate 2 answered again: row TR04, not the repeat TR21. The answer saved
% at A05 carries the fingerprint of the old covers; the fingerprint of
% now is another, so this Yes is written
spec = fcn_INTERNAL_spec('B04', 'answer gate 2 Yes again', 'answerGate', {'TR04'}, ...
    {P, P, N, held(I), held(I), held(N)}, {D, D, O, D, D, Q, U}, 'Target', 2, 'MustBeAllowed', {'build'});
spec.Call = @() fcn_INTERNAL_doGate(walk, 2);
walk = fcn_INTERNAL_step(walk, spec);

spec = fcn_INTERNAL_spec('B05', 'build (stand-in Runner)', 'build', {'TR08'}, ...
    {P, P, I, I, I, N}, {D, D, D, D, D, Q, U});
spec.Call = @() fcn_INTERNAL_doBuild(walk);
walk = fcn_INTERNAL_step(walk, spec);

spec = fcn_INTERNAL_spec('B06', 'save the review''s answers again', 'saveReviewAnswers', {'TR18'}, ...
    {P, P, I, I, I, N}, {D, D, D, D, D, D, U});
spec.Call = @() fcn_INTERNAL_doReview(walk, 'known');
walk = fcn_INTERNAL_step(walk, spec);

spec = fcn_INTERNAL_spec('B07', 'approve the review again', 'approveReview', {'TR10'}, ...
    {P, P, I, I, I, I}, {D, D, D, D, D, D, U});
spec.Call = @() fcn_INTERNAL_doPlain(walk, @fcn_CarMesh3D_actionApproveReview, 'Comment', 'End-to-end run, after going back.');
walk = fcn_INTERNAL_step(walk, spec);
blockedClimb = walk.Blocked;
fcn_INTERNAL_trace(walk, sprintf('PART B ENDS. Highest action done: %s', walk.Highest));
assert(isempty(findobj('Number',figNum)));

%% TEST case: discard, and set aside, each on a working copy of its own
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: discard, a fresh copy, a change, set aside (4 actions; about 15 minutes with every dry run)\n', figNum);
% (this part needs only a working copy and the library, so it runs also
% when the climb was blocked)
walk.Blocked = '';

% Discard the working copy with its changes: the library's copy is the vehicle
spec = fcn_INTERNAL_spec('C01', 'discard the working copy', 'discard', {'TR12'}, ...
    {}, {}, 'FolderAfter', 'library');
if flagReachedTop
    % (the library is as the commit left it; step 7 on a library folder is not fixed here)
    spec.Gates = {P, P, I, I, I, I};
    spec.Steps = {D, D, D, D, D, D, Q};
end
spec.Call = @() fcn_INTERNAL_doPlain(walk, @fcn_CarMesh3D_actionDiscard);
walk = fcn_INTERNAL_step(walk, spec);

% A fresh working copy: it reads as the copy the commit left
spec = fcn_INTERNAL_spec('C02', 'make a working copy again', 'makeWorkingCopy', {'TR01'}, {}, {});
if flagReachedTop
    spec.Gates = {P, P, I, I, I, I};
    spec.Steps = {D, D, D, D, D, D, D};
    spec.SameAs = 'top';
end
spec.Call = @() fcn_INTERNAL_doCopy(walk);
walk = fcn_INTERNAL_step(walk, spec);

% A change, so that there is something to set aside
spec = fcn_INTERNAL_spec('C03', 'save label edits, mark covers: the covers the same', 'saveLabelEdits', {'TR16'}, {}, {});
if flagReachedTop
    spec.Gates = {P, P, N, held(I), held(I), '?*'};
    spec.Steps = {D, D, O, D, D, Q, U};
end
spec.Call = @() fcn_INTERNAL_doLabels(walk, 'again', 'markCovers', 'C03');
walk = fcn_INTERNAL_step(walk, spec);

% Set aside: the copy renamed, and a fresh one in its place
spec = fcn_INTERNAL_spec('C04', 'set the working copy aside', 'setAside', {'TR14'}, {}, {});
if flagReachedTop
    spec.Gates = {P, P, I, I, I, I};
    spec.Steps = {D, D, D, D, D, D, D};
    spec.SameAs = 'top';
end
spec.Call = @() fcn_INTERNAL_doPlain(walk, @fcn_CarMesh3D_actionSetAside);
walk = fcn_INTERNAL_step(walk, spec);
blockedSides = walk.Blocked;
assert(isempty(findobj('Number',figNum)));

%% TEST case: the flips changed after a build: the stage-1 mesh of before is used and reported, and the ladder stays open (provisional, Q180)
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: after a build, changed flips, gate 2, build (4 actions and 2 reports; about 12 minutes with every dry run)\n', figNum);
% (PROVISIONAL: the lead's default A for open question Q180, until Sean
% answers. Only a build makes the stage-1 mesh again, and a build needs
% gates 1 and 2, which are judged on the stage-1 mesh. So a stage-1 mesh
% made before the flips changed is still used: were it set aside, gates 1
% and 2 would have no state after the flips save, and nothing but discard
% would be allowed. The facts and the report say that it is older than
% the flips, until the build.)
% (in these four, gate 6 is not stated: whether the review's answers and
% its approval still rest on the mesh after a build is not fixed by this
% walk. It must be held while gate 2 is not passed.)

% A build first, so that the record of what the stage-1 mesh was made
% from is surely there, and is of the folder as it is now
spec = fcn_INTERNAL_spec('D01', 'build (stand-in Runner), on the fresh working copy', 'build', {'TR08'}, {}, {});
if flagReachedTop
    spec.Gates = {P, P, I, I, I, Q};
    spec.Steps = {D, D, D, D, D, Q, U};
end
spec.Call = @() fcn_INTERNAL_doBuild(walk);
walk = fcn_INTERNAL_step(walk, spec);
walk = fcn_INTERNAL_stage1Check(walk, 'D01', false, false);

% CHANGED flips (row TR07): the last saved flip is left out. Step 2 done;
% gate 2, answered on the flips of before, to stale; step 3 out of date;
% gate 1 kept. Gate 2 goes stale by the flips file's own fingerprint,
% which is a part of gate 2's (ruling RL89), NOT by the faces: the stage-1
% mesh of the last real build already holds the flip that was left out,
% and applying flips never turns a face back, so no face of it moves. The
% build is refused until gate 2 is answered, and gate 2 CAN be answered:
% its check runs on the stage-1 mesh of before with the flips of now.
spec = fcn_INTERNAL_spec('D02', 'save face flips: CHANGED (one saved flip left out), after a build', 'saveFaceFlips', {'TR07'}, {}, {}, ...
    'MustBeForbidden', {'build'});
if flagReachedTop
    spec.Gates = {P, S, held(N), held(I), held(I), '?*'};
    spec.Steps = {D, D, O, D, D, Q, U};
end
spec.Call = @() fcn_INTERNAL_doFlips(walk, 'oneLess');
walk = fcn_INTERNAL_step(walk, spec);
walk = fcn_INTERNAL_stage1Check(walk, 'D02', true, true);

% Gate 2 answered on the changed flips (row TR04): the build is open. Its
% check sees the faces it saw before (the old flip is still turned in the
% stage-1 mesh), so it passes as it did at A05; the answer is written
% because gate 2's fingerprint is another (the flips file's part), so it
% is row TR04 and no repeat (TR21). What the person judges here is the
% stage-1 mesh of before: the report's line says so.
spec = fcn_INTERNAL_spec('D03', 'answer gate 2 Yes, on the changed flips', 'answerGate', {'TR04'}, {}, {}, 'Target', 2, 'MustBeAllowed', {'build'});
if flagReachedTop
    spec.Gates = {P, P, N, held(I), held(I), '?*'};
    spec.Steps = {D, D, O, D, D, Q, U};
end
spec.Call = @() fcn_INTERNAL_doGate(walk, 2);
walk = fcn_INTERNAL_step(walk, spec);
walk = fcn_INTERNAL_stage1Check(walk, 'D03', true, false);

% The build (row TR08): step 3 done, gate 3 implied, gates 1 and 2 kept;
% the record of what the stage-1 mesh was made from is written again, so
% nothing is reported any more. (The stand-in Runner does not make the
% stage-1 mesh again as a vehicle's script does: here only the record
% says so.)
spec = fcn_INTERNAL_spec('D04', 'build (stand-in Runner), after the changed flips', 'build', {'TR08'}, {}, {});
if flagReachedTop
    spec.Gates = {P, P, I, I, I, Q};
    spec.Steps = {D, D, D, D, D, Q, U};
end
spec.Call = @() fcn_INTERNAL_doBuild(walk);
walk = fcn_INTERNAL_step(walk, spec);
walk = fcn_INTERNAL_stage1Check(walk, 'D04', false, true);
blockedChain = walk.Blocked;
fcn_INTERNAL_trace(walk, sprintf('PART D ENDS. Highest action done: %s', walk.Highest));
assert(isempty(findobj('Number',figNum)));

%% TEST case: the report at the end, the counts, and nothing left open
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: the end of the run\n', figNum);
if isfolder(walk.WorkingFolder)
    walk = fcn_INTERNAL_report(walk, 'working', 'REPORT AT THE END (the working copy)');
else
    walk = fcn_INTERNAL_report(walk, 'library', 'REPORT AT THE END (the library''s copy: there is no working copy)');
end
fcn_INTERNAL_trace(walk, sprintf('COUNTS: %d actions, %d dry runs of forbidden actions (%d more skipped as tried before), %.0f s in all.', ...
    walk.NumActions, walk.NumDryRuns, walk.NumDryRunsSkipped, toc(runTimer)));
fcn_INTERNAL_trace(walk, sprintf('Action keys of the tables that have no action function, so no dry run: %s', strjoin(unique(walk.NoAction), ', ')));
fcn_INTERNAL_trace(walk, sprintf('BLOCKED, parts A and B: %s', fcn_INTERNAL_orNone(blockedClimb)));
fcn_INTERNAL_trace(walk, sprintf('BLOCKED, part C: %s', fcn_INTERNAL_orNone(blockedSides)));
fcn_INTERNAL_trace(walk, sprintf('BLOCKED, part D: %s', fcn_INTERNAL_orNone(blockedChain)));
fcn_INTERNAL_trace(walk, sprintf('KNOWN checks that do not hold, asserted as they are (see FOUND BY THE FIRST RUN in the header): %d', walk.NumKnown));
fcn_INTERNAL_trace(walk, sprintf('SURPRISES (%d):', numel(walk.Surprises)));
for ith_surprise = 1:numel(walk.Surprises)
    fcn_INTERNAL_trace(walk, sprintf('  %d. %s', ith_surprise, walk.Surprises{ith_surprise}));
end
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore && numel(timerfindall) == numTimersBefore);
assert(isequal(path, pathBefore), 'The MATLAB path changed.');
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
% (not run separately: this script tests no single function, and every
% dry run above is made with FigNum=-1)

%% Basic fast mode - NO FIGURE, FAST MODE
% (as above)

%% BUG cases
% (none)

%% The walk was not blocked, and every check held
% (last, so that every action of the walk ran first)
assert(isempty(blockedClimb), 'The walk up the ladder was blocked: %s', blockedClimb);
assert(isempty(blockedSides), 'Discard and set aside were blocked: %s', blockedSides);
assert(isempty(blockedChain), 'The chain after changed flips (part D) was blocked: %s', blockedChain);
assert(isempty(walk.Surprises), '%d check(s) did not hold. The first: %s', numel(walk.Surprises), fcn_INTERNAL_first(walk.Surprises));

%% Fail conditions
if 1==0
    %% An action given a folder that is not under tempdir
    fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionDiscard, demoFiles.SourceFolder, libraryFolder);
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

%% fcn_INTERNAL_spec
function spec = fcn_INTERNAL_spec(id, name, actionKey, rows, gates, steps, varargin)
% One action of the walk and what is expected of it: its label, its key in
% the tables, the row(s) it may take, the word expected for each gate and
% step afterwards ({} for "not stated"), then Name, value pairs:
%   Target             the gate an answer is about
%   FolderAfter        'working' (default) or 'library': the folder that
%                      stands for the vehicle afterwards
%   FlagExpectRefused  true: the action must stop with RefusedText in its
%                      reason, and write nothing
%   SameAs             the name of a remembered state it must equal
%   RememberAs         the name its state is remembered under
%   MustBeForbidden, MustBeAllowed   action keys that must, or must not,
%                      be among the forbidden keys of the state afterwards
%   Known              the starts of the sentences of checks that are
%                      KNOWN not to hold after this action (the code and
%                      the tables disagree): each must occur, is traced as
%                      "KNOWN", and is no surprise; one that does NOT
%                      occur is a surprise, so that this script is
%                      corrected when the code or the table is
%   Note               a line for the trace
spec = struct();
spec.ID = id;
spec.Name = name;
spec.ActionKey = actionKey;
spec.Rows = rows;
spec.Gates = gates;
spec.Steps = steps;
spec.Target = [];
spec.FolderAfter = 'working';
spec.FlagExpectRefused = false;
spec.RefusedText = '';
spec.SameAs = '';
spec.RememberAs = '';
spec.MustBeForbidden = cell(1, 0);
spec.MustBeAllowed = cell(1, 0);
spec.Known = cell(1, 0);   % (the starts of the sentences of checks KNOWN not to hold here: see FOUND BY THE FIRST RUN in the header)
spec.Note = '';            % (a line for the trace)
spec.Call = [];
for ith_pair = 1:2:numel(varargin)
    assert(isfield(spec, varargin{ith_pair}), 'An action of the walk has no part named %s.', varargin{ith_pair});
    spec.(varargin{ith_pair}) = varargin{ith_pair + 1};
end
end % Ends fcn_INTERNAL_spec

%% fcn_INTERNAL_step
function walk = fcn_INTERNAL_step(walk, spec)
% One action of the walk: it is called, and everything the header lists is
% checked. When the walk is blocked, the action is not tried: the trace
% says so. An error is a surprise, never a stop, so that one run shows
% everything.
label = sprintf('%s %s', spec.ID, spec.Name);
if ~isempty(walk.Blocked)
    fcn_INTERNAL_trace(walk, sprintf('%s | NOT TRIED: BLOCKED by: %s', label, walk.Blocked));
    return;
end
fprintf(1, '%s ...\n', label);
actionTimer = tic;
try
    [state, info, rows] = spec.Call();
catch callError
    walk.Surprises{end+1} = sprintf('%s: the action stopped with an error: %s', label, callError.message);
    walk.Blocked = sprintf('%s stopped with an error: %s', label, callError.message);
    fcn_INTERNAL_trace(walk, sprintf('%s | ERROR: %s', label, callError.message));
    return;
end
if ~isempty(rows)
    spec.Rows = rows;
end
try
    walk = fcn_INTERNAL_afterAction(walk, spec, state, info, toc(actionTimer));
catch checkError
    where = '';
    if ~isempty(checkError.stack)
        where = sprintf(' (%s line %d)', checkError.stack(1).name, checkError.stack(1).line);
    end
    walk.Surprises{end+1} = sprintf('%s: the checks after the action stopped with an error: %s%s', label, checkError.message, where);
    fcn_INTERNAL_trace(walk, sprintf('%s | THE CHECKS STOPPED: %s%s', label, checkError.message, where));
    % (the state is asked once more, so that the next action starts from
    % what the folder is)
    try
        [walk.State, walk.Facts] = fcn_INTERNAL_ask(walk, spec.FolderAfter);
        walk.RootListing = fcn_INTERNAL_listing(walk.TestRoot);
    catch askError
        walk.Blocked = sprintf('after %s the state could not be asked: %s', label, askError.message);
    end
end
end % Ends fcn_INTERNAL_step

%% fcn_INTERNAL_afterAction
function walk = fcn_INTERNAL_afterAction(walk, spec, stateSaid, info, seconds)
% Everything that is checked after one action (the header's list, 1 to 6),
% and the action's line of the trace
tables = walk.Tables;
label = sprintf('%s %s', spec.ID, spec.Name);
problems = cell(1, 0);
stateBefore = walk.State;
factsBefore = walk.Facts;
[gatesBefore, stepsBefore] = fcn_INTERNAL_words(stateBefore);
walk.NumActions = walk.NumActions + 1;

% 1. What the action reports
rowID = '';
if isfield(info, 'RowID')
    rowID = char(info.RowID);
end
if ~isempty(info.Broken)
    problems{end+1} = sprintf('broken promise(s): %s', strjoin(info.Broken, ' | '));
end
flagRan = false;
if spec.FlagExpectRefused
    if ~(isequal(info.FlagAllowed, true) && ~info.FlagDone && contains(info.Refused, spec.RefusedText))
        problems{end+1} = sprintf('expected allowed by the table and then refused with "%s"; allowed %d, done %d, refused "%s"', ...
            spec.RefusedText, info.FlagAllowed, info.FlagDone, info.Refused);
    end
elseif ~isempty(info.Refused) || ~info.FlagDone
    problems{end+1} = sprintf('not done: allowed %d, refused "%s"', info.FlagAllowed, info.Refused);
    if ~isempty(info.Refused)
        walk.Blocked = sprintf('%s was refused or did not finish: %s', label, info.Refused);
    end
else
    flagRan = true;
    walk.Highest = label;
    if ~any(strcmp(rowID, spec.Rows))
        problems{end+1} = sprintf('row %s, expected %s', rowID, strjoin(spec.Rows, ' or '));
    end
end

% 2. The state, asked again with no window
[stateNow, factsNow] = fcn_INTERNAL_ask(walk, spec.FolderAfter);
[gatesNow, stepsNow] = fcn_INTERNAL_words(stateNow);
[gatesSaid, stepsSaid] = fcn_INTERNAL_words(stateSaid);
if ~(isequal(gatesSaid, gatesNow) && isequal(stepsSaid, stepsNow))
    problems{end+1} = sprintf('the state the action returned, G[%s] S[%s], is not the state asked again', strjoin(gatesSaid, ' '), strjoin(stepsSaid, ' '));
end
if ~strcmp(stateNow.Class, 'nominal')
    codes = cell(1, 0);
    if ~isempty(stateNow.Findings)
        codes = {stateNow.Findings.Code};
    end
    problems{end+1} = sprintf('the folder is classed %s afterwards (%s)', stateNow.Class, strjoin(codes, ', '));
end

% 3. What the row names: its state changes and the gates it keeps
namedItems = cell(1, 0);
row = tables.Transitions(strcmp({tables.Transitions.ID}, rowID));
if flagRan && isscalar(row) && ~isempty(stateBefore) && strcmp(spec.FolderAfter, 'working') && strcmp(stateBefore.Kind, 'working')
    [rowProblems, namedItems] = fcn_INTERNAL_rowChanges(row, spec.Target, stateBefore, stateNow, factsBefore, factsNow, tables);
    problems = [problems, rowProblems];
end

% 4. Every gate and step has the word expected
expectedGates = spec.Gates;
expectedSteps = spec.Steps;
if spec.FlagExpectRefused
    % (a refused action leaves the state as it was)
    expectedGates = gatesBefore;
    expectedSteps = stepsBefore;
end
if ~isempty(expectedGates)
    for ith_gate = 1:numel(gatesNow)
        if ~fcn_INTERNAL_fits(expectedGates{ith_gate}, gatesNow{ith_gate})
            problems{end+1} = sprintf('gate %d reads %s, expected %s (%s)', ith_gate, gatesNow{ith_gate}, expectedGates{ith_gate}, stateNow.Gates(ith_gate).Reason); %#ok<AGROW>
        end
    end
    for ith_step = 1:numel(stepsNow)
        if ~fcn_INTERNAL_fits(expectedSteps{ith_step}, stepsNow{ith_step})
            problems{end+1} = sprintf('step %d reads %s, expected %s (%s)', ith_step, stepsNow{ith_step}, expectedSteps{ith_step}, stateNow.Steps(ith_step).Reason); %#ok<AGROW>
        end
    end
end
if ~isempty(spec.SameAs) && isKey(walk.Named, spec.SameAs)
    remembered = walk.Named(spec.SameAs);
    if ~(isequal(remembered{1}, gatesNow) && isequal(remembered{2}, stepsNow))
        problems{end+1} = sprintf('the state is not the state remembered as "%s": G[%s] S[%s]', spec.SameAs, strjoin(remembered{1}, ' '), strjoin(remembered{2}, ' '));
    end
end
if ~isempty(spec.RememberAs) && flagRan
    walk.Named(spec.RememberAs) = {gatesNow, stepsNow};
end

% What moved, and what of it the row does not name
movedText = cell(1, 0);
notNamed = cell(1, 0);
if numel(gatesBefore) == numel(gatesNow) && numel(stepsBefore) == numel(stepsNow)
    for ith_gate = 1:numel(gatesNow)
        if ~strcmp(gatesBefore{ith_gate}, gatesNow{ith_gate})
            movedText{end+1} = sprintf('G%d %s>%s', ith_gate, gatesBefore{ith_gate}, gatesNow{ith_gate}); %#ok<AGROW>
            if ~any(strcmp(namedItems, sprintf('G%d', ith_gate)))
                notNamed{end+1} = sprintf('G%d', ith_gate); %#ok<AGROW>
            end
        end
    end
    for ith_step = 1:numel(stepsNow)
        if ~strcmp(stepsBefore{ith_step}, stepsNow{ith_step})
            movedText{end+1} = sprintf('S%d %s>%s', ith_step, stepsBefore{ith_step}, stepsNow{ith_step}); %#ok<AGROW>
            if ~any(strcmp(namedItems, sprintf('S%d', ith_step)))
                notNamed{end+1} = sprintf('S%d', ith_step); %#ok<AGROW>
            end
        end
    end
end

% 5. The files: the library as it was (but for a commit); nothing at all
% changed by an action that was refused
listingAfter = fcn_INTERNAL_listing(walk.TestRoot);
libraryPrefix = ['Library' filesep];
if ~strcmp(rowID, 'TR11') || ~flagRan
    libraryBefore = walk.RootListing(startsWith(walk.RootListing, libraryPrefix));
    libraryAfter = listingAfter(startsWith(listingAfter, libraryPrefix));
    if ~isequal(libraryBefore, libraryAfter)
        changed = unique(extractBefore(setxor(libraryBefore, libraryAfter), '|'));
        problems{end+1} = sprintf('the library''s files changed: %s', strjoin(changed, ', '));
    end
end
if ~flagRan && ~isequal(walk.RootListing, listingAfter)
    changed = unique(extractBefore(setxor(walk.RootListing, listingAfter), '|'));
    problems{end+1} = sprintf('an action that did not run changed files: %s', strjoin(changed, ', '));
end

% 6. Every action the tables forbid in this state is refused as a dry run
walk.State = stateNow;
walk.Facts = factsNow;
[walk, forbiddenKeys, forbiddenText, dryProblems] = fcn_INTERNAL_forbidden(walk, stateNow);
problems = [problems, dryProblems];
listingEnd = fcn_INTERNAL_listing(walk.TestRoot);
if ~isequal(listingAfter, listingEnd)
    changed = unique(extractBefore(setxor(listingAfter, listingEnd), '|'));
    problems{end+1} = sprintf('a dry run changed files: %s', strjoin(changed, ', '));
end
walk.RootListing = listingEnd;
missingForbidden = setdiff(spec.MustBeForbidden, forbiddenKeys);
if ~isempty(missingForbidden)
    problems{end+1} = sprintf('not forbidden, though a later step must be locked (D014, D015): %s', strjoin(missingForbidden, ', '));
end
wronglyForbidden = intersect(spec.MustBeAllowed, forbiddenKeys);
if ~isempty(wronglyForbidden)
    problems{end+1} = sprintf('forbidden, though it must be allowed here: %s', strjoin(wronglyForbidden, ', '));
end

% The action's line of the trace
fcn_INTERNAL_trace(walk, sprintf('%s | row %s | %.0f s | before G[%s] S[%s] | after G[%s] S[%s] | moved: %s | moved and not named by the row: %s | forbidden: %s', ...
    label, fcn_INTERNAL_orNone(rowID), seconds, strjoin(gatesBefore, ' '), strjoin(stepsBefore, ' '), strjoin(gatesNow, ' '), strjoin(stepsNow, ' '), ...
    fcn_INTERNAL_orNone(strjoin(movedText, ', ')), fcn_INTERNAL_orNone(strjoin(notNamed, ', ')), forbiddenText));
if ~flagRan && ~isempty(info.Refused)
    fcn_INTERNAL_trace(walk, sprintf('      %s: refused: %s', spec.ID, info.Refused));
end
if ~isempty(spec.Note)
    fcn_INTERNAL_trace(walk, sprintf('      NOTE at %s: %s', spec.ID, spec.Note));
end
% (the checks known not to hold here: each must occur, and is no surprise)
for ith_known = 1:numel(spec.Known)
    flagIsKnown = startsWith(problems, spec.Known{ith_known});
    if any(flagIsKnown)
        knownProblems = problems(flagIsKnown);
        for ith_problem = 1:numel(knownProblems)
            fcn_INTERNAL_trace(walk, sprintf('      KNOWN at %s (asserted as it is, not as the row says): %s', spec.ID, knownProblems{ith_problem}));
        end
        walk.NumKnown = walk.NumKnown + nnz(flagIsKnown);
        problems = problems(~flagIsKnown);
    else
        problems{end+1} = sprintf(['a check known NOT to hold here now holds ("%s"): the code or the table was changed, ' ...
            'and this script''s expectations for part B are to be corrected'], spec.Known{ith_known}); %#ok<AGROW>
    end
end
for ith_problem = 1:numel(problems)
    fcn_INTERNAL_trace(walk, sprintf('      SURPRISE at %s: %s', spec.ID, problems{ith_problem}));
    walk.Surprises{end+1} = sprintf('%s: %s', label, problems{ith_problem});
end
end % Ends fcn_INTERNAL_afterAction

%% fcn_INTERNAL_rowChanges
function [problems, namedItems] = fcn_INTERNAL_rowChanges(row, target, stateBefore, stateAfter, factsBefore, factsAfter, tables)
% The state changes a row of the transitions table names, checked on the
% two states: each change's word (To) where its From and If hold, the
% overlay "held" where the row asks for it, and the gates the row keeps
% (their word, the overlay, and their saved answer). namedItems: the
% gates and steps the row names a change of ('G2', 'S3').
problems = cell(1, 0);
namedItems = cell(1, 0);
numGates = numel(tables.Gates);
for ith_change = 1:numel(row.StateChanges)
    change = row.StateChanges(ith_change);
    numbers = change.Number;
    if strcmp(change.Kind, 'gate')
        if isequal(change.Number, 0)
            numbers = target;
        elseif isequal(change.Number, -1)
            numbers = (target + 1):numGates;
        end
    end
    for number = reshape(numbers, 1, [])
        if strcmp(change.Kind, 'gate')
            wordBefore = stateBefore.Gates(number).State;
            wordAfter = stateAfter.Gates(number).State;
            flagHeldAfter = ~isequal(stateAfter.Gates(number).FlagHeld, false);
            item = sprintf('G%d', number);
        elseif number == 0
            wordBefore = stateBefore.Import.State;
            wordAfter = stateAfter.Import.State;
            flagHeldAfter = false;
            item = 'S0';
        else
            wordBefore = stateBefore.Steps(number).State;
            wordAfter = stateAfter.Steps(number).State;
            flagHeldAfter = false;
            item = sprintf('S%d', number);
        end
        namedItems{end+1} = item; %#ok<AGROW>
        if ~isempty(change.From) && ~any(strcmp(wordBefore, change.From))
            continue;
        end
        if strcmp(change.If, 'answered') && isempty(fcn_INTERNAL_answer(factsBefore, tables, number))
            continue;
        end
        if ~isempty(change.To) && ~strcmp(wordAfter, change.To)
            problems{end+1} = sprintf('row %s: %s must be %s, and reads %s', row.ID, item, change.To, fcn_INTERNAL_orNone(wordAfter)); %#ok<AGROW>
        end
        if change.FlagHeld && ~flagHeldAfter
            problems{end+1} = sprintf('row %s: %s must be held, and is not', row.ID, item); %#ok<AGROW>
        end
    end
end
for number = row.GatesKeep
    before = stateBefore.Gates(number);
    after = stateAfter.Gates(number);
    if ~(strcmp(before.State, after.State) && isequal(before.FlagHeld, after.FlagHeld))
        problems{end+1} = sprintf('row %s keeps gate %d, and it went from %s to %s', row.ID, number, fcn_INTERNAL_orNone(before.State), fcn_INTERNAL_orNone(after.State)); %#ok<AGROW>
    end
    if ~isequal(fcn_INTERNAL_answer(factsBefore, tables, number), fcn_INTERNAL_answer(factsAfter, tables, number))
        problems{end+1} = sprintf('row %s keeps gate %d, and its saved answer changed', row.ID, number); %#ok<AGROW>
    end
end
end % Ends fcn_INTERNAL_rowChanges

%% fcn_INTERNAL_answer
function answerText = fcn_INTERNAL_answer(facts, tables, gateNumber)
% A gate's saved answer with its fingerprint, as one text; '' when the
% gate has no answer (or no answer of its own: gates 3 to 6)
answerText = '';
gateKey = tables.Gates(gateNumber).Key;
if isempty(gateKey) || isempty(facts) || ~isfield(facts, 'Gate')
    return;
end
place = find(strcmp({facts.Gate.Key}, gateKey), 1);
if ~isempty(place) && ~isempty(char(facts.Gate(place).Answer))
    answerText = sprintf('%s | %s', char(facts.Gate(place).Answer), char(facts.Gate(place).AnswerFingerprint));
end
end % Ends fcn_INTERNAL_answer

%% fcn_INTERNAL_forbidden
function [walk, forbiddenKeys, forbiddenText, problems] = fcn_INTERNAL_forbidden(walk, state)
% Every action key of the tables, asked of fcn_CarMesh3D_processAllowed in
% this state for each of its variants; each key with a refused variant is
% tried as a dry run through its action (the first such variant), and
% must come back refused. forbiddenKeys: the keys with a refused variant.
tables = walk.Tables;
problems = cell(1, 0);
forbiddenKeys = cell(1, 0);
parts = cell(1, 0);
keys = setdiff(tables.Words.ActionKeys, {'anyWrite'}, 'stable');
for ith_key = 1:numel(keys)
    key = keys{ith_key};
    variants = fcn_INTERNAL_variants(tables, key);
    firstRefused = [];
    firstReason = '';
    numRefused = 0;
    for ith_variant = 1:numel(variants)
        try
            [flagAllowed, reason] = fcn_CarMesh3D_processAllowed(state, key, Tables=tables, ...
                Target=variants(ith_variant).Target, Mode=variants(ith_variant).Mode, FigNum=-1);
        catch allowedError
            % (allowed must answer for every key of the tables: an error is
            % a surprise, and the variant is not counted as refused)
            problems{end+1} = sprintf('fcn_CarMesh3D_processAllowed stopped with an error for %s %s: %s', key, variants(ith_variant).Text, allowedError.message); %#ok<AGROW>
            continue;
        end
        if ~flagAllowed
            numRefused = numRefused + 1;
            if isempty(firstRefused)
                firstRefused = variants(ith_variant);
                firstReason = reason;
            end
        end
    end
    if numRefused == 0
        continue;
    end
    forbiddenKeys{end+1} = key; %#ok<AGROW>
    part = key;
    if numel(variants) > 1
        part = sprintf('%s(%d of %d)', key, numRefused, numel(variants));
    end
    memoKey = sprintf('%s|%s|%s', key, firstRefused.Text, firstReason);
    if ~walk.FlagDryRunEveryState && isKey(walk.Tried, memoKey)
        walk.NumDryRunsSkipped = walk.NumDryRunsSkipped + 1;
        parts{end+1} = [part '=tried before']; %#ok<AGROW>
        continue;
    end
    try
        [dryState, dryInfo, flagHasAction] = fcn_INTERNAL_dryRun(walk, state, key, firstRefused);
    catch dryError
        problems{end+1} = sprintf('the dry run of %s %s stopped with an error: %s', key, firstRefused.Text, dryError.message); %#ok<AGROW>
        parts{end+1} = [part '=ERROR']; %#ok<AGROW>
        continue;
    end
    if ~flagHasAction
        walk.NoAction{end+1} = key;
        parts{end+1} = [part '=no action function']; %#ok<AGROW>
        continue;
    end
    walk.NumDryRuns = walk.NumDryRuns + 1;
    walk.Tried(memoKey) = true;
    flagRefused = isequal(dryInfo.FlagDryRun, true) && isequal(dryInfo.FlagAllowed, false) && ~dryInfo.FlagDone ...
        && ~isempty(dryInfo.Refused) && isempty(dryInfo.Broken);
    if flagRefused
        parts{end+1} = [part '=refused']; %#ok<AGROW>
    else
        parts{end+1} = [part '=NOT REFUSED']; %#ok<AGROW>
        problems{end+1} = sprintf(['the tables forbid %s %s here (%s), and its dry run came back: dry run %d, allowed %d, done %d, ' ...
            'refused "%s", broken "%s"'], key, firstRefused.Text, firstReason, dryInfo.FlagDryRun, dryInfo.FlagAllowed, dryInfo.FlagDone, ...
            dryInfo.Refused, strjoin(dryInfo.Broken, ' | ')); %#ok<AGROW>
    end
    % (a dry run on the working copy gives the working copy's state again;
    % on the library's copy the two are asked with different neighbours,
    % so they are not compared)
    if ~strcmp(key, 'makeWorkingCopy') && ~isempty(dryState) && strcmp(state.Kind, 'working')
        [gatesDry, stepsDry] = fcn_INTERNAL_words(dryState);
        [gatesNow, stepsNow] = fcn_INTERNAL_words(state);
        if ~(isequal(gatesDry, gatesNow) && isequal(stepsDry, stepsNow))
            problems{end+1} = sprintf('the dry run of %s returned another state: G[%s] S[%s]', key, strjoin(gatesDry, ' '), strjoin(stepsDry, ' ')); %#ok<AGROW>
        end
    end
end
forbiddenText = sprintf('%d key(s): %s', numel(forbiddenKeys), fcn_INTERNAL_orNone(strjoin(parts, ', ')));
end % Ends fcn_INTERNAL_forbidden

%% fcn_INTERNAL_variants
function variants = fcn_INTERNAL_variants(tables, key)
% The variants of one action key, read from the tables: each gate for
% 'answerGate', each finding of the repair table for 'repair', each mode
% the key's rows name (a label save); one variant with no target and no
% mode for the rest
oneVariant = struct('Target', [], 'Mode', '', 'Text', '');
switch key
    case 'answerGate'
        variants = repmat(oneVariant, 1, numel(tables.Gates));
        for ith_gate = 1:numel(tables.Gates)
            variants(ith_gate).Target = tables.Gates(ith_gate).Number;
            variants(ith_gate).Text = sprintf('gate %d', tables.Gates(ith_gate).Number);
        end
    case 'repair'
        variants = repmat(oneVariant, 1, numel(tables.Repairs));
        for ith_repair = 1:numel(tables.Repairs)
            variants(ith_repair).Target = tables.Repairs(ith_repair).Code;
            variants(ith_repair).Text = tables.Repairs(ith_repair).Code;
        end
    otherwise
        modes = cell(1, 0);
        for ith_row = 1:numel(tables.Transitions)
            row = tables.Transitions(ith_row);
            if strcmp(row.Table, 'transition') && any(strcmp(row.ActionKeys, key)) && ~isempty(row.When)
                rowModes = {row.When.Mode};
                modes = [modes, rowModes(~cellfun(@isempty, rowModes))]; %#ok<AGROW>
            end
        end
        modes = unique(modes, 'stable');
        if isempty(modes)
            variants = oneVariant;
        else
            variants = repmat(oneVariant, 1, numel(modes));
            for ith_mode = 1:numel(modes)
                variants(ith_mode).Mode = modes{ith_mode};
                variants(ith_mode).Text = sprintf('mode %s', modes{ith_mode});
            end
        end
end
end % Ends fcn_INTERNAL_variants

%% fcn_INTERNAL_dryRun
function [state, info, flagHasAction] = fcn_INTERNAL_dryRun(walk, stateJudged, key, variant)
% One action tried as a dry run on the folder that stands for the vehicle
% now: the working copy with the library beside it; or, when there is no
% working copy, the library's copy given twice, as the action tests do.
% Each action is handed what the folder holds now, so that only "is it
% allowed" decides. flagHasAction is false for a key no action function
% exists for.
state = [];
info = [];
flagHasAction = true;
tempRoot = walk.TempRoot;
folderOne = walk.WorkingFolder;
folderTwo = walk.LibraryFolder;
if ~strcmp(stateJudged.Kind, 'working')
    folderOne = walk.LibraryFolder;
end
runnerNever = @(folder) error('CarMesh3D:testRunner', 'The runner must not be called in a dry run (%s).', folder);
dry = {'FlagDryRun', true, 'FigNum', -1};
switch key
    case 'makeWorkingCopy'
        [state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionMakeWorkingCopy, walk.LibraryFolder, walk.WorkingFolder, dry{:});
    case 'saveLabelEdits'
        edits = fcn_CarMesh3D_recordLabelEdits(folderOne);
        [state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveLabelEdits, folderOne, folderTwo, edits, 'Mode', variant.Mode, dry{:});
    case 'answerGate'
        [state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionAnswerGate, folderOne, folderTwo, variant.Target, 'Yes', dry{:});
    case 'saveFaceFlips'
        saved = fcn_CarMesh3D_recordFaceFlips(folderOne);
        flips = struct('Points', saved.Points, 'Normals', saved.Normals, 'NumFaces', saved.NumFaces);
        [state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveFaceFlips, folderOne, folderTwo, flips, dry{:});
    case 'build'
        [state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionBuild, folderOne, folderTwo, 'Runner', runnerNever, dry{:});
    case 'saveLampFunctions'
        lampTable = fcn_CarMesh3D_lampFunctions(folderOne, FigNum=-1);
        [state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveLampFunctions, folderOne, folderTwo, lampTable, dry{:});
    case 'approveReview'
        [state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionApproveReview, folderOne, folderTwo, dry{:});
    case 'commit'
        [state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionCommit, folderOne, folderTwo, dry{:});
    case 'discard'
        [state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionDiscard, folderOne, folderTwo, dry{:});
    case 'repair'
        [state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionRepair, folderOne, folderTwo, variant.Target, dry{:});
    case 'setAside'
        [state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSetAside, folderOne, folderTwo, dry{:});
    case 'importModel'
        [state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionImport, folderOne, folderTwo, 'Runner', runnerNever, dry{:});
    case 'saveReviewAnswers'
        reviewAnswers = struct('Key', walk.Tables.ReviewKeys{1}, 'Answer', 'Yes', 'Fingerprint', repmat('0', 1, 64));
        [state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionSaveReviewAnswers, folderOne, folderTwo, reviewAnswers, dry{:});
    otherwise
        % (a key of the tables with no action function: 'resume')
        flagHasAction = false;
end
end % Ends fcn_INTERNAL_dryRun

%% fcn_INTERNAL_ask
function [state, facts] = fcn_INTERNAL_ask(walk, judged)
% The state of the vehicle, asked with no window: the facts at depth
% 'full', the class, the state. judged: 'working' (the working copy, with
% the library beside it) or 'library' (the library's copy, with the place
% of the working copy named)
tables = walk.Tables;
fcn_INTERNAL_mustBeTemp(walk.TempRoot, walk.WorkingFolder, walk.LibraryFolder);
if strcmp(judged, 'working')
    facts = fcn_CarMesh3D_processGather(walk.WorkingFolder, LibraryFolder=walk.LibraryFolder, Depth='full', FigNum=-1);
else
    facts = fcn_CarMesh3D_processGather(walk.LibraryFolder, WorkingFolder=walk.WorkingFolder, Depth='full', FigNum=-1);
end
[folderClass, findings] = fcn_CarMesh3D_processClassify(facts, Tables=tables, FigNum=-1);
state = fcn_CarMesh3D_processDecide(facts, folderClass, findings, Tables=tables, FigNum=-1);
end % Ends fcn_INTERNAL_ask

%% fcn_INTERNAL_words
function [gates, steps] = fcn_INTERNAL_words(state)
% The state as words: one per gate (with * when the gate is held) and one
% per step of the ladder; (none) for an item with no state
gates = cell(1, 0);
steps = cell(1, 0);
if isempty(state)
    return;
end
gates = cell(1, numel(state.Gates));
for ith_gate = 1:numel(state.Gates)
    word = state.Gates(ith_gate).State;
    if isempty(word)
        word = '(none)';
    end
    if ~isequal(state.Gates(ith_gate).FlagHeld, false)
        word = [word '*']; %#ok<AGROW>
    end
    gates{ith_gate} = word;
end
steps = cell(1, numel(state.Steps));
for ith_step = 1:numel(state.Steps)
    word = state.Steps(ith_step).State;
    if isempty(word)
        word = '(none)';
    end
    steps{ith_step} = word;
end
end % Ends fcn_INTERNAL_words

%% fcn_INTERNAL_fits
function flagFits = fcn_INTERNAL_fits(expected, actual)
% True when a word is the word expected. '?': the rules do not fix the
% word. '?*': the word is not fixed, and the gate must be held.
if strcmp(expected, '?')
    flagFits = true;
elseif strcmp(expected, '?*')
    flagFits = endsWith(actual, '*');
else
    flagFits = strcmp(expected, actual);
end
end % Ends fcn_INTERNAL_fits

%% fcn_INTERNAL_doCopy
function [state, info, rows] = fcn_INTERNAL_doCopy(walk)
% The action: make a working copy
rows = cell(1, 0);
[state, info] = fcn_INTERNAL_act(walk.TempRoot, @fcn_CarMesh3D_actionMakeWorkingCopy, walk.LibraryFolder, walk.WorkingFolder, 'Who', 'TESTER');
end % Ends fcn_INTERNAL_doCopy

%% fcn_INTERNAL_doPlain
function [state, info, rows] = fcn_INTERNAL_doPlain(walk, actionFunction, varargin)
% An action that takes the two folders and options only (approve, commit,
% discard, set aside)
rows = cell(1, 0);
[state, info] = fcn_INTERNAL_act(walk.TempRoot, actionFunction, walk.WorkingFolder, walk.LibraryFolder, varargin{:}, 'Who', 'TESTER');
end % Ends fcn_INTERNAL_doPlain

%% fcn_INTERNAL_doGate
function [state, info, rows] = fcn_INTERNAL_doGate(walk, gateNumber)
% The action: answer a gate Yes
rows = cell(1, 0);
[state, info] = fcn_INTERNAL_act(walk.TempRoot, @fcn_CarMesh3D_actionAnswerGate, walk.WorkingFolder, walk.LibraryFolder, gateNumber, 'Yes', 'Who', 'TESTER');
end % Ends fcn_INTERNAL_doGate

%% fcn_INTERNAL_doLabels
function [state, info, rows] = fcn_INTERNAL_doLabels(walk, kind, mode, tag)
% The action: save label edits. kind 'glass': the saved edits and one
% more, two plain body faces painted as glass, picked by their centres as
% the painter picks them (they become covers). kind 'again': the saved
% edits and the last of them once more (the file changes, the labels do
% not).
rows = cell(1, 0);
edits = fcn_CarMesh3D_recordLabelEdits(walk.WorkingFolder);
edits = edits(:);
if strcmp(kind, 'glass')
    labeledMesh = fcn_CarMesh3D_meshForm(walk.WorkingFolder, 'labeled', FigNum=-1);
    bodyIndex = find(strcmp(labeledMesh.LabelPartNames, 'body'), 1);
    bodyFaces = find(labeledMesh.LabelFacePart == bodyIndex & ~any(labeledMesh.LabelFaceAlsoParts, 2), 2);
    assert(numel(bodyFaces) == 2, 'The labeled mesh has no two plain body faces.');
    faceCentres = zeros(2, 3);
    for ith_face = 1:2
        faceCentres(ith_face, :) = mean(labeledMesh.Vertices(labeledMesh.Faces(bodyFaces(ith_face), :), :), 1);
    end
    oneEdit = struct('Part', 'glass', 'Name', sprintf('end-to-end run %s: two body faces painted as glass', tag), ...
        'Points', faceCentres, 'PointTolerance', 0.005);
    newEdits = [edits; {oneEdit}];
else
    assert(~isempty(edits), 'The working copy has no label edit to make again.');
    newEdits = [edits; edits(end)];
end
[state, info] = fcn_INTERNAL_act(walk.TempRoot, @fcn_CarMesh3D_actionSaveLabelEdits, walk.WorkingFolder, walk.LibraryFolder, newEdits, 'Mode', mode, 'Who', 'TESTER');
end % Ends fcn_INTERNAL_doLabels

%% fcn_INTERNAL_doFlips
function [state, info, rows] = fcn_INTERNAL_doFlips(walk, kind)
% The action: save face flips. kind 'reversed': the saved flips in the
% other order (the file changes; the same faces are turned). kind 'same':
% the saved flips as they are. kind 'oneLess': the saved flips but for
% the last one (the file changes; on a stage-1 mesh that already holds
% that flip no face turns back, and gate 2 goes stale all the same, by
% the flips file's own fingerprint: ruling RL89).
rows = cell(1, 0);
saved = fcn_CarMesh3D_recordFaceFlips(walk.WorkingFolder);
assert(size(saved.Points, 1) >= 2, 'This walk needs a vehicle that has two face flips or more.');
if strcmp(kind, 'reversed')
    flips = struct('Points', flipud(saved.Points), 'Normals', flipud(saved.Normals), 'NumFaces', saved.NumFaces);
elseif strcmp(kind, 'oneLess')
    flips = struct('Points', saved.Points(1:end-1, :), 'Normals', saved.Normals(1:end-1, :), 'NumFaces', saved.NumFaces);
else
    flips = struct('Points', saved.Points, 'Normals', saved.Normals, 'NumFaces', saved.NumFaces);
end
[state, info] = fcn_INTERNAL_act(walk.TempRoot, @fcn_CarMesh3D_actionSaveFaceFlips, walk.WorkingFolder, walk.LibraryFolder, flips, 'Who', 'TESTER');
end % Ends fcn_INTERNAL_doFlips

%% fcn_INTERNAL_doBuild
function [state, info, rows] = fcn_INTERNAL_doBuild(walk)
% The action: build, with a stand-in for the vehicle's script. NEVER the
% default Runner (see the header).
rows = cell(1, 0);
tempRoot = walk.TempRoot;
standIn = @(folder) fcn_INTERNAL_changeMesh(tempRoot, folder);
[state, info] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionBuild, walk.WorkingFolder, walk.LibraryFolder, 'Runner', standIn, 'Who', 'TESTER');
end % Ends fcn_INTERNAL_doBuild

%% fcn_INTERNAL_changeMesh
function fcn_INTERNAL_changeMesh(tempRoot, folder)
% The stand-in build: one corner of the built mesh moved by 1 um, and the
% mesh file saved again
fcn_INTERNAL_mustBeTemp(tempRoot, folder);
[~, vehicleID] = fileparts(folder);
meshFile = fullfile(folder, sprintf('vehicleMesh_%s.mat', vehicleID));
contents = load(meshFile);
contents.vehicleMesh.Vertices(1, 3) = contents.vehicleMesh.Vertices(1, 3) + 1e-6;
save(meshFile, '-struct', 'contents');
end % Ends fcn_INTERNAL_changeMesh

%% fcn_INTERNAL_doLamps
function [state, info, rows] = fcn_INTERNAL_doLamps(walk)
% The action: save lamp functions, one value of the first lamp changed
rows = cell(1, 0);
lampTable = fcn_CarMesh3D_lampFunctions(walk.WorkingFolder, FigNum=-1);
newValue = 0.5;
if lampTable.LowBeam(1) == 0.5
    newValue = 0.25;
end
lampTable.LowBeam(1) = newValue;
lampTable.Default{1} = 'edited';
lampTable.Source{1} = 'set by the end-to-end run';
[state, info] = fcn_INTERNAL_act(walk.TempRoot, @fcn_CarMesh3D_actionSaveLampFunctions, walk.WorkingFolder, walk.LibraryFolder, lampTable, 'Who', 'TESTER');
end % Ends fcn_INTERNAL_doLamps

%% fcn_INTERNAL_doReview
function [state, info, rows] = fcn_INTERNAL_doReview(walk, kind)
% The action: save the review's answers. kind 'known': Yes to every
% question whose fingerprint the facts know, each with that fingerprint
% (what a window would have shown: ruling RL78). The row is TR22 when
% every one of them is saved already, on the same fingerprint, by the
% same person; else TR18. kind 'unknown': Yes to the first question whose
% fingerprint is NOT known (the action must refuse it).
questions = walk.Facts.Review.QuestionFingerprints;
flagKnown = [questions.FlagKnown];
if strcmp(kind, 'unknown')
    rows = cell(1, 0);
    unknown = questions(find(~flagKnown, 1));
    reviewAnswers = struct('Key', unknown.Key, 'Answer', 'Yes', 'Fingerprint', repmat('0', 1, 64));
else
    assert(any(flagKnown), 'No question of the review has a fingerprint that is known.');
    reviewAnswers = struct('Key', {questions(flagKnown).Key}, 'Answer', 'Yes', 'Fingerprint', {questions(flagKnown).Fingerprint});
    saved = fcn_CarMesh3D_recordAnswers(walk.WorkingFolder, FigNum=-1);
    flagAllSaved = true;
    for ith_answer = 1:numel(reviewAnswers)
        flagAllSaved = flagAllSaved && any(string(saved.Key) == reviewAnswers(ith_answer).Key & string(saved.Answer) == "Yes" ...
            & string(saved.Fingerprint) == reviewAnswers(ith_answer).Fingerprint & string(saved.Who) == "TESTER");
    end
    rows = {'TR18'};
    if flagAllSaved
        rows = {'TR22'};
    end
end
[state, info] = fcn_INTERNAL_act(walk.TempRoot, @fcn_CarMesh3D_actionSaveReviewAnswers, walk.WorkingFolder, walk.LibraryFolder, reviewAnswers, 'Who', 'TESTER');
end % Ends fcn_INTERNAL_doReview

%% fcn_INTERNAL_report
function walk = fcn_INTERNAL_report(walk, judged, titleText)
% The report of fcn_CarMesh3D_processReport for the folder that stands
% for the vehicle, printed (and written in the trace file when one is
% named). A report that stops with an error, or is empty, is a surprise.
fcn_INTERNAL_mustBeTemp(walk.TempRoot, walk.WorkingFolder, walk.LibraryFolder);
try
    if strcmp(judged, 'working')
        reportText = fcn_CarMesh3D_processReport(walk.WorkingFolder, LibraryFolder=walk.LibraryFolder, FigNum=-1);
    else
        reportText = fcn_CarMesh3D_processReport(walk.LibraryFolder, WorkingFolder=walk.WorkingFolder, FigNum=-1);
    end
    assert(ischar(reportText) && ~isempty(reportText), 'The report is empty.');
    fcn_INTERNAL_trace(walk, sprintf('----- %s -----\n%s\n----- end of the report -----', titleText, reportText));
catch reportError
    walk.Surprises{end+1} = sprintf('%s: the report stopped with an error: %s', titleText, reportError.message);
    fcn_INTERNAL_trace(walk, sprintf('----- %s ----- THE REPORT STOPPED: %s', titleText, reportError.message));
end
end % Ends fcn_INTERNAL_report

%% fcn_INTERNAL_stage1Check
function walk = fcn_INTERNAL_stage1Check(walk, id, flagExpected, flagAskReport)
% Part D (provisional, Q180): do the facts of the state asked after the
% last action say that the stage-1 mesh was made before the flips changed
% (flagExpected), naming the flips and nothing else? With flagAskReport
% the report of fcn_CarMesh3D_processReport is asked too (one more full
% gather): its one line for this must be there exactly when expected. A
% check that does not hold is a surprise; nothing is checked while the
% walk is blocked.
if ~isempty(walk.Blocked)
    return;
end
lineStart = '    the stage-1 mesh was made before these inputs changed: ';
problems = cell(1, 0);
try
    stage1Cache = walk.Facts.Stage1Cache;
    if ~isequal(stage1Cache.FlagKnown, true)
        problems{end+1} = 'the facts do not say whether the stage-1 mesh was made from the inputs of now (Stage1Cache.FlagKnown)';
    elseif ~isequal(stage1Cache.FlagInputsDiffer, flagExpected)
        problems{end+1} = sprintf('the facts say "the stage-1 mesh was made from other inputs": %d, expected %d (%s)', ...
            stage1Cache.FlagInputsDiffer, flagExpected, strjoin(stage1Cache.InputsThatDiffer, ', '));
    elseif flagExpected && ~isequal(stage1Cache.InputsThatDiffer, {'Flips'})
        problems{end+1} = sprintf('the inputs named are "%s", expected Flips alone', strjoin(stage1Cache.InputsThatDiffer, ', '));
    end
    reportedText = 'not asked';
    if flagAskReport
        fcn_INTERNAL_mustBeTemp(walk.TempRoot, walk.WorkingFolder, walk.LibraryFolder);
        reportLines = strsplit(fcn_CarMesh3D_processReport(walk.WorkingFolder, LibraryFolder=walk.LibraryFolder, FigNum=-1), newline);
        flagReported = any(startsWith(reportLines, lineStart));
        reportedText = sprintf('%d', flagReported);
        if flagReported ~= flagExpected
            problems{end+1} = sprintf('the report has the line "the stage-1 mesh was made before these inputs changed": %d, expected %d', flagReported, flagExpected);
        elseif flagReported && ~any(startsWith(reportLines, [lineStart 'Flips.']))
            problems{end+1} = 'the report''s line does not name the flips alone';
        end
    end
    fcn_INTERNAL_trace(walk, sprintf('      STAGE-1 at %s: made before its inputs changed: facts %d (%s), expected %d; in the report: %s', id, ...
        isequal(stage1Cache.FlagInputsDiffer, true), fcn_INTERNAL_orNone(strjoin(stage1Cache.InputsThatDiffer, ', ')), flagExpected, reportedText));
catch checkError
    problems{end+1} = sprintf('the check stopped with an error: %s', checkError.message);
end
for ith_problem = 1:numel(problems)
    fcn_INTERNAL_trace(walk, sprintf('      SURPRISE at %s (stage-1 mesh): %s', id, problems{ith_problem}));
    walk.Surprises{end+1} = sprintf('%s, the stage-1 mesh: %s', id, problems{ith_problem});
end
end % Ends fcn_INTERNAL_stage1Check

%% fcn_INTERNAL_trace
function fcn_INTERNAL_trace(walk, lineText)
% One line of the trace: printed, and added to the trace file when the
% environment names one
fprintf(1, '%s\n', lineText);
if ~isempty(walk.TraceFile)
    traceID = fopen(walk.TraceFile, 'a', 'n', 'UTF-8');
    if traceID > 0
        fprintf(traceID, '%s\n', lineText);
        fclose(traceID);
    end
end
end % Ends fcn_INTERNAL_trace

%% fcn_INTERNAL_orNone
function textOut = fcn_INTERNAL_orNone(textIn)
% The text, or "none" for an empty one
textOut = textIn;
if isempty(textIn)
    textOut = 'none';
end
end % Ends fcn_INTERNAL_orNone

%% fcn_INTERNAL_first
function textOut = fcn_INTERNAL_first(list)
% The first text of a list, or '' for an empty list
textOut = '';
if ~isempty(list)
    textOut = list{1};
end
end % Ends fcn_INTERNAL_first

%% fcn_INTERNAL_listing
function listing = fcn_INTERNAL_listing(folder)
% Every file under a folder as lines of text in a fixed order: its name
% inside the folder, its length and its time of last change. The same
% lines before and after mean that no file was written, added or removed.
entries = dir(fullfile(folder, '**', '*'));
entries = entries(~[entries.isdir]);
listing = cell(numel(entries), 1);
for ith_entry = 1:numel(entries)
    fullName = fullfile(entries(ith_entry).folder, entries(ith_entry).name);
    listing{ith_entry} = sprintf('%s|%d|%.6f', fullName(numel(folder) + 2:end), entries(ith_entry).bytes, entries(ith_entry).datenum);
end
listing = sort(listing);
end % Ends fcn_INTERNAL_listing
