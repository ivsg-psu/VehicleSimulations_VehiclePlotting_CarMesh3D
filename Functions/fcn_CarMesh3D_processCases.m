function [cases, rows] = fcn_CarMesh3D_processCases(options)
% fcn_CarMesh3D_processCases
% The catalogue of process test cases: one list, in one place, of what
% each allowed transition, each forbidden attempt, each repair and each
% kind of damaged folder must give. It is the "net 2" of the design file
% Documents/Documentation_CarMesh3D_processStructure.md (section 11.2).
%
% Every expected result here is read from that design file: the
% transitions table (6.9, the column "Intended"), the repair table and the
% error list (6.8), and the rules R1 to R9 (6.4), with Sean's decisions of
% 2026-12-27 (D020 to D027, D037) and the lead's rulings RL1 to RL10 (the
% design file's section 11.9) where they are newer. None is copied from what
% a window showed, and none is left out because a window gets it wrong.
% What today's windows showed for the same case is kept beside it, as a
% second opinion only (SeenToday, SeenTags, SeenNote): where the two
% differ, the difference is named by a tag (a DF line of the design
% file's section 6.10, a work item, or NEW: for a behaviour that is
% intended and not yet built) and the expectation is left as it is.
%
% A case is: a start (steps taken, in order, from a fresh demo copy of
% the case vehicle opened in the main window), the state expected before
% the action, one action, and what must be true afterwards.
% fcn_CarMesh3D_processCasePress makes a case by pressing today's main
% window's own hooks. The new process functions (gather, classify,
% decide, the actions) are tested against the same cases later, with no
% window.
%
% FORMAT:
%
%       [cases, rows] = fcn_CarMesh3D_processCases((FigNum=figNum))
%
% INPUTS:
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      FigNum: if given (and not -1), the coverage count is printed: the
%      number of rows and cases, the cases of each row, and how many were
%      run. Nothing is plotted. -1 prints nothing.
%
% OUTPUTS:
%
%      cases: a structure array, one entry per case, with fields
%
%           ID: the case's name, 'TC-<row>-<letter>', such as 'TC-TR04-a'
%
%           Row: the row of the design file's tables it tests (see rows)
%
%           Title: the case in a few words
%
%           Start: a cell array of step tokens (listed below), performed
%           in order from a fresh demo copy opened in the main window
%
%           ExpectedBefore: a structure of what must be true after the
%           Start and before the Action
%
%                Gates: 1x6 cell, the intended state of each gate, in the
%                words of the design file's section 6.3 ('notChecked',
%                'passed', 'failed', 'stale', 'implied', 'held'); '' where
%                the rules do not fix it (a comment at the case says
%                why); 'notKnown' where the item must have NO state,
%                because a fact its rule reads is not known (the lead's
%                ruling RL28: its State is empty and its step not open).
%                The text 'none' in place of the cell: no gate has a
%                state (a folder classed error)
%
%                Steps: 1x7 cell, likewise for each step ('cannotStart',
%                'notDone', 'done', 'outOfDate', '', 'notKnown'), or
%                'none'
%
%                Class: 'nominal', 'offNominal' or 'error' (section 6.8)
%
%                Finding: for 'offNominal', the repair table's row
%
%                Notice: '' or 'ON02': a notice of the folder-health
%                check, which is no finding of the state and leaves the
%                class as it is (decision D022, ruling RL25)
%
%           Action: one step token, the action the case is about
%
%           Expected: a structure of what must be true after the Action
%
%                FlagRefused: true if the action must be refused. A
%                refused action writes nothing at all: no file of the
%                working copy or of the library copy changes, the journal
%                included, and the list of files not committed stays the
%                same
%
%                Gates, Steps, Class, Finding, Notice: as in
%                ExpectedBefore
%
%                FilesExist: files that must be there afterwards in the
%                working copy, whatever was there before (added for the
%                records the rulings have the actions write: RL24, RL30),
%                from {'StartRecord' (what the copy started from, D023),
%                'RestedOn' (what the flips were saved against, CG18),
%                'BuildRecord', 'Stage1' (the stage-1 cache)}
%
%                FindingFile: for 'error' and where a finding is about
%                one file, the file its evidence must name ('Answers',
%                'Flips', 'Labels', 'Lamps', 'Mesh', 'Parameters',
%                'RawMesh', 'Stage1'); else ''
%
%                FilesChange: the working copy's files whose bytes must
%                have changed, from {'Labels','Flips','Lamps','Mesh',
%                'Answers','BuildRecord','Journal'}
%
%                FilesKeep: the working copy's files whose bytes must not
%                have changed, from the same seven. When all seven are
%                listed, nothing at all may have been written, as for a
%                refused action
%
%                LibraryChange, LibraryKeep: the same two lists for the
%                library copy (the vehicle's own folder)
%
%                JournalLines: 1 when exactly one line must have been
%                added to the working copy's journal (meshHistory), 0
%                when the journal must be unchanged, NaN where the rules
%                do not fix it. 'Journal' is put into FilesChange or
%                FilesKeep to match
%
%                NumSetAside: the number of set-aside folders there must
%                be afterwards; NaN where the case does not care
%
%                FlagSetAsideUnchanged: true if every file of the working
%                copy must be found unchanged in the set-aside folder
%
%                FlagApprovalRestedOn: true if the review file must hold,
%                with the approval, the fingerprints it rested on
%
%                KeptInVersions: for a repair, the files whose old copy
%                must be kept in versions\ (section 6.8, rule 3 of the
%                rules every repair keeps); 'Script' may be named too
%
%           Source: the rule the expectation is read from ('TR04; R1')
%
%           FlagPressable: true if today's windows have something to
%           press for every token of the case; false for a case that only
%           the new functions can run
%
%           SeenToday: what today's windows did, judged against the
%           expectations: 'agrees'; 'differs'; 'startNotAsExpected' (the
%           state before the action was not the expected one, so the
%           action was not tried from the intended start); 'unstable'
%           (two runs gave different results); 'not run'
%
%           SeenTags: for all but 'agrees' and 'not run', the tags of the
%           differences, a cell array ('W002', 'DF16', 'NEW:journal')
%
%           SeenNote: what was seen, in a line; or ''
%
%      rows: a structure array, one entry per row that needs a case, with
%      fields ID ('TR01'), Table ('transition', 'forbidden', 'repair' or
%      'error') and Description (one line)
%
% THE STEP TOKENS (used in Start and Action):
%
%      'open'                  the main window opened on the demo copy
%                              (every case starts with this; as an Action
%                              it is the case itself, TR01)
%      'gate1Yes', 'gate1No'   gate 1's question opened and answered
%      'gate2Yes', 'gate2No'   gate 2's question opened and answered
%      'flips:A:B'             Turn Faces Outward opened, faces A to B
%                              turned, saved
%      'flipsHalf'             the same, with the first half of the faces
%                              turned (so that gate 2's check fails)
%      'flipsNone'             Turn Faces Outward opened and saved with no
%                              face turned
%      'paintFix1:LABEL:N'     label edits by the first step's own editor:
%                              "Mark lamps and glass" pressed (gate 1's
%                              Fix button), the N-th body face painted as
%                              LABEL (the painter saves), closed
%      'paintFix1None'         the same editor opened, Save pressed with
%                              nothing painted, closed
%      'paint:LABEL:N'         label edits by step 4: "Name each lamp"
%                              pressed, a body face painted, closed
%      'paintNone'             "Name each lamp" opened, Save pressed with
%                              nothing painted, closed
%      'build'                 "Build the mesh" pressed (about 270 s)
%      'lampsToggle'           "Wire the lamps" opened, one lamp's value
%                              for one signal switched on or off, saved
%      'approve'               "Review all gates" opened, Approve chosen
%      'commit'                Save to the library
%      'discard'               Discard the working copy
%      'reopen'                the main window closed and opened again
%                              (it resumes the working copy)
%      'reopenSetAside'        closed and opened again with the working
%                              copy set aside
%      'tryStep:N'             row N's button pressed; a window that opens
%                              is closed with nothing saved
%      'damage:garbage:KEY'    the file KEY (Labels, Flips, Lamps, Mesh,
%                              Answers, Stage1) overwritten with bytes
%                              that are not a file of its kind
%      'damage:remove:KEY'     the file KEY (Stage1, Parameters, RawMesh)
%                              taken away (moved, never deleted)
%      'damage:emptyFilter'    the last label edit's picking points
%                              emptied (W027)
%      'damage:lampRename'     the first lamp of the lamp-functions file
%                              renamed to one the labels do not give
%      'damage:answerNoFingerprint'   gate 1's saved answer left with no
%                              fingerprint
%      'damage:flipsNoMatch'   five flips added that match no face
%      'damage:unknownGate'    an answer added for a gate that is not in
%                              the steps list
%      'damage:missingVariable:KEY'   the file KEY (Flips, Labels,
%                              Answers) saved without its variable
%      'damage:wrongFields:Flips'     the flips file's variable saved
%                              with the wrong fields
%      'putBack'               the last damaged file's bytes put back
%
%      Tokens that today's windows cannot press (FlagPressable is false
%      for their cases; they are for the new actions):
%      'writeLibrary:KEY'      a write to the library copy's file KEY
%      'saveLabels:emptyFilter'  a save of label edits holding an edit
%                              with an empty filter
%      'outsideEdit:KEY'       the file KEY changed by other means, with
%                              no journal line
%      'repair:CODE'           the repair of finding CODE
%      'damage:libraryChanged' the library copy changed after the working
%                              copy was made
%      'damage:partBuilt'      the files of an interrupted build
%      'damage:scriptNoFlips'  the vehicle's script replaced by one that
%                              does not replay saved flips
%      'noMeshVehicle'         (as a case's first token) the case does not
%                              start from the case vehicle: it starts from
%                              a working copy of a vehicle folder that
%                              holds its script and its parameters and no
%                              mesh at all (no raw mesh, no stage-1 cache,
%                              no built mesh), as three folders of
%                              DataSomeday do
%      'import'                "Import the model", step 0 (decision D037,
%                              row TR17). No such step exists in today's
%                              windows
%      'lampsRewire'           "Wire the lamps" opened, the lamps wired
%                              again so that the file's units are the
%                              labels', saved (row TR09)
%      'reviewAnswer'          "Review all gates" opened, one of the
%                              review's questions answered and saved, no
%                              decision given (row TR18, ruling RL27)
%      'damage:noStartRecord'  the working copy's start record taken away
%                              (a copy made before the record existed:
%                              finding ON11, ruling RL24)
%      'flipsAgain'            Turn Faces Outward's save with the flips as
%                              they are saved, through the new action. It
%                              is not 'flipsNone': after the covers
%                              changed, the action writes the flips'
%                              rested-on record (row TR19, ruling RL77),
%                              which today's window does not have
%      'flipsReorder'          the saved flips saved in another order: the
%                              file changes, the same faces are turned
%      'buildSame'             the build action run when no input changed
%                              and the script gives the mesh it gave
%                              before (row TR20)
%      'buildSameMesh'         the build action run when an input changed
%                              and the script gives the mesh it gave
%                              before (row TR24, ruling RL86)
%      'gate1YesAgain', 'gate2YesAgain'   the gate answered Yes again by
%                              the same person, on the same fingerprint
%                              (row TR21, ruling RL79)
%      'reviewAnswerAgain'     the review answers that are saved, saved
%                              again by the same person on the same
%                              fingerprints (row TR22)
%      'approveAgain'          the review approved again by the same
%                              person, resting on the same answers (row
%                              TR23)
%
% DEPENDENCIES:
%
%      (none)
%
% EXAMPLES:
%
%       [cases, rows] = fcn_CarMesh3D_processCases;
%       oneCase = cases(strcmp({cases.ID}, 'TC-TR04-a'));
%
%       See the script: script_test_fcn_CarMesh3D_processCases.m
%       for a full test suite.
%
% This function was written on 2026_12_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processCases
%   % * First write: the cases of the three P0b runs (scratch scripts
%   %   % claudeRun_P0b_slice, slice2, slice3), with cases added so that
%   %   % every row of the design file's tables 6.8 and 6.9 has one
%   % * After the supervisor's review: every gate and step stated where
%   %   % the rules fix it (rule R7 in every case); the state expected
%   %   % before the action; the journal; label edits by their two
%   %   % routes (D015); a case per repair; error cases with no step
%   %   % states and the file named; tags on what was seen today
%   % * After the second review: the library-changed folder (ON08) and
%   %   % its repair follow the repair table; the script's repair leaves
%   %   % gate 2 stale; the commit case names the journal and the lamp
%   %   % functions; tags DF22 and DF23
%   % * Row TR16 added (drafted with Claude; Sean's decisions D025 to
%   %   % D027): a label edit that leaves the covers the same. Cases
%   %   % TC-TR02-a and TC-TR02-c (a body face painted as trim) are now
%   %   % TC-TR16-a and TC-TR16-b; nothing else about them changed
%   % * After the decisions of the afternoon (drafted with Claude; D020
%   %   % to D027, D037; the lead's rulings RL1 to RL10):
%   %   % - Ruling RL9, rule R8 as revised: a trim paint leaves the covers
%   %   %   the same, so step 2 stays done. Changed: what TC-TR16-a and
%   %   %   TC-TR16-b expect afterwards, what TC-ON05-a expects before,
%   %   %   and what TC-ON05-b expects afterwards (the new states
%   %   %   namesFresh and namesKept). In TC-TR16-b gate 2 is now stated
%   %   %   (stale): step 2 is done, so rule R4 works it out. Today's
%   %   %   window shows step 2 out of date there: the new tag DF24
%   %   % - Ruling RL7: a commit is refused when the library changed
%   %   %   under the working copy: the new case TC-TR11-d
%   %   % - Row TR17 (D037, ruling RL1), the import step, with the cases
%   %   %   TC-TR17-a and TC-TR17-b and the tokens noMeshVehicle and
%   %   %   import; nothing of it can be pressed today
%   % * After the lead's rulings RL18 to RL32 (drafted with Claude):
%   %   % - RL25, D022: ON02 is a notice of the health check, not a
%   %   %   finding of the state: TC-ON02-a and TC-TR13-b expect class
%   %   %   nominal with the notice (the new part Notice)
%   %   % - RL22: row ON07 is withdrawn: lamp units that disagree are
%   %   %   the nominal state "step 5 out of date". Its cases moved to
%   %   %   row TR09: TC-ON07-a is TC-TR09-c, TC-ON07-b is TC-TR09-d,
%   %   %   and the repair TC-TR13-d is TC-TR09-e (the step's own save,
%   %   %   token lampsRewire)
%   %   % - RL23, RL28: with no readable stage-1 cache the covers are
%   %   %   not known: TC-ON01-a, -b, -c state gates 1 and 2 and step 2
%   %   %   as 'notKnown'; the repair of ON01 is the new case TC-TR13-i
%   %   % - RL24: row ON11 (no start record) with TC-ON11-a to -c and
%   %   %   its repair TC-TR13-h; RL27: row TR18 with TC-TR18-a and -b
%   %   % - RL30, D020, D023, CG18: the new part FilesExist; TC-TR01-a,
%   %   %   TC-TR11-a and TC-TR14-a name the records and the journal
%   %   %   line a fresh working copy must hold; the tag DF25
%   % * After the lead's rulings RL44 to RL54 (drafted with Claude):
%   %   % - RL49: finding ON08 changes no word: TC-ON08-a, TC-TR13-e
%   %   %   (before) and TC-TR11-d state the working copy's own gates
%   %   %   and steps, step 7 not done
%   %   % - RL53: the new case TC-TR17-c, the import refused when the
%   %   %   parameters file is missing
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processCases
%   % * Plan step P4 (drafted with Claude): rows TR19 to TR24 of the
%   %   % tables (rulings RL77, RL79, RL84, RL86), with the cases TC-TR19-a
%   %   % and -b, TC-TR20-a, TC-TR21-a, TC-TR22-a, TC-TR23-a and TC-TR24-a,
%   %   % and seven tokens for the new actions; none can be pressed today
%   % * Ruling RL67: TC-TR13-i expects the repair of ON01 REFUSED (the
%   %   % stage-1 cache cannot be made alone before plan step P7); it
%   %   % expected the cache made
%   % * A to-do note only (drafted with Claude; the reviewer's finding
%   %   % DF4): the gate 2 answers pressed in today's windows read out of
%   %   % date in gather and decide (rulings RL87, RL89). No case changed

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processCases
%   % * State gate 6 where it is left '' today (ruling RL3 says how: the
%   %   % approval must rest on today's fingerprints), once it is read
%   %   % from the case vehicle's review file whether its library approval
%   %   % holds the fingerprints it rested on (see the note at the states)
%   % * fcn_CarMesh3D_processCasePress does not look at the parts
%   %   % FilesExist and Notice, nor at a journal line of a copy that did
%   %   % not exist before the action (TC-TR01-a, TC-TR14-a)
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processCases
%   % * At plan step P7, when the stage-1 cache can be made alone: put
%   %   % TC-TR13-i back to "the cache is made again" (ruling RL23; its
%   %   % expectation then is kept in the comment at the case)
%   % * No function replays the cases that cannot be pressed through the
%   %   % actions yet (the design file's section 11.2, "Later use")
%   % * The catalogue's gate 2 answers (the tokens gate2Yes and
%   %   % gate2YesAgain) are pressed in today's windows, which save them
%   %   % with the assessment's fingerprint alone. Judged by
%   %   % fcn_CarMesh3D_processGather and fcn_CarMesh3D_processDecide they
%   %   % read out of date: there gate 2's fingerprint is also of the
%   %   % covers and of the flips file (rulings RL87, RL89). A replay
%   %   % through the actions must answer gate 2 through
%   %   % fcn_CarMesh3D_actionAnswerGate (the reviewer's finding DF4;
%   %   % noted with Claude)

arguments
    options.FigNum = []   % Prints the coverage count if given; -1 prints nothing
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

% Does the user want the coverage count printed? (nothing is plotted)
flag_do_plots = 0;
if 0==flag_max_speed && ~isempty(options.FigNum)
    flag_do_plots = 1;
end

%% Main code

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% EDIT HERE (1 of 3): the rows that need a case. Each is a row of the
% design file's transitions table (6.9: TR, and the forbidden attempts
% FT; TR17 is decision D037 with the lead's ruling RL1 of section 11.9,
% TR18 its ruling RL27, TR19 its ruling RL77, TR20 to TR23 its rulings
% RL79 and RL84, TR24 its ruling RL86, none yet in that table), of its
% repair table
% (6.8: ON; ON03 was withdrawn there, ON07 by ruling RL22; ON11 is
% ruling RL24), or one of
% the five kinds of error listed under that table, named ERR01 to ERR05
% in the order the design file lists them.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
rowList = {
    'TR01', 'transition', 'make a working copy'
    'TR02', 'transition', 'save label edits that change the covers'
    'TR03', 'transition', 'save label edits, nothing changed'
    'TR04', 'transition', 'answer a gate Yes, its check passing'
    'TR05', 'transition', 'answer a gate Yes, its check failing'
    'TR06', 'transition', 'answer a gate No'
    'TR07', 'transition', 'save face flips, changed'
    'TR08', 'transition', 'build'
    'TR09', 'transition', 'save lamp functions'
    'TR10', 'transition', 'approve the review'
    'TR11', 'transition', 'save to the library (commit)'
    'TR12', 'transition', 'discard the working copy'
    'TR13', 'transition', 'a repair (one row per repair of the repair table)'
    'TR14', 'transition', 'set a working copy aside'
    'TR15', 'transition', 'resume a working copy'
    'TR16', 'transition', 'save label edits that leave the covers the same'
    'TR17', 'transition', 'import the model (step 0): a new vehicle''s first mesh'
    'TR18', 'transition', 'save the review''s answers'
    'TR19', 'transition', 'save face flips, the flips the same and the covers changed since the flips'' record'
    'TR20', 'transition', 'build, nothing changed'
    'TR21', 'transition', 'answer a gate, nothing changed'
    'TR22', 'transition', 'save the review''s answers, nothing changed'
    'TR23', 'transition', 'approve the review, nothing changed'
    'TR24', 'transition', 'build, the mesh unchanged and the records brought up to date'
    'FT01', 'forbidden',  'answer a gate that is held'
    'FT02', 'forbidden',  'build while gate 2 is not passed'
    'FT03', 'forbidden',  'save flips while gate 1 is not passed'
    'FT04', 'forbidden',  'any write to the library copy other than a commit'
    'FT05', 'forbidden',  'any writing action on a folder classed error'
    'FT06', 'forbidden',  'an action whose data its writer refuses (an edit with an empty filter)'
    'ON01', 'repair',     'the stage-1 cache is missing or unreadable while the built mesh is present'
    'ON02', 'repair',     'an edit file''s fingerprint changed and the journal has no line for it'
    'ON04', 'repair',     'a gate''s answer has no fingerprint'
    'ON05', 'repair',     'a label edit whose picking filter is empty'
    'ON06', 'repair',     'saved flips that match no face of the mesh'
    'ON08', 'repair',     'the library copy changed after the working copy was made'
    'ON09', 'repair',     'files of an interrupted save or build'
    'ON10', 'repair',     'the vehicle''s script does not replay saved flips'
    'ON11', 'repair',     'the working copy has no record of what it started from'
    'ERR01', 'error',     'the parameters file is missing while a mesh or edits exist'
    'ERR02', 'error',     'the raw mesh is missing for a vehicle whose script imports one'
    'ERR03', 'error',     'a file exists and cannot be read as its kind'
    'ERR04', 'error',     'an answers file names a gate that is not in the steps list'
    'ERR05', 'error',     'a flips, label-edits or answers file whose variable is missing or has the wrong fields'
    };
rows = cell2struct(rowList, {'ID', 'Table', 'Description'}, 2);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% EDIT HERE (2 of 3): the cases. One line of the list per case:
%
%   {ID, title, start, before, action, expected, source, flagPressable}
%
% "before" is a state: {gates, steps}, or {gates, steps, class, finding}.
% "expected" is made by fcn_INTERNAL_expect from a state and Name, value
% pairs; what is not named is: not refused, no file named, the journal
% not fixed, class 'nominal'.
%
% THE CASE VEHICLE is a demo copy of 2009_Honda_Fit_Sport. Facts about
% its files that the expectations use: both gates' checks pass on it; its
% library copy holds a Yes for both gates, each resting on fingerprints
% that are no longer the files' (so a fresh working copy has gate 1
% stale, and gate 2 stale once it is worked out); its flips, lamp
% functions and review are saved, and its review is approved; it has no
% build record.
%
% THE STATES, written once and used by name. They are read from the
% rules, and each is the state of every gate and step:
% - A step: R8 and section 6.3. Step 1 is done (the vehicle is chosen).
%   Step 2 is done while its flips file is saved and the covers have not
%   changed since (with no record of what the flips were saved against,
%   nothing shows a change, so a saved file is "done": 6.3); it is out of
%   date after a label save that changes the covers, and ONLY then (R8
%   as revised, R9; ruling RL9): a body face painted as glass changes
%   the covers, a body face painted as trim does not. Step 3 is done
%   while no input has changed in the working copy since the build the
%   library's mesh came from (there is no build record in the library's
%   folder; the record is written when the working copy is made, D020,
%   and no file-time fallback is built); out of date after a label or
%   flips save; done after a build. Steps 4 and 5 are done: every lamp
%   has a kind, and every lamp the labels give is wired. Step 7 is done
%   only while nothing is uncommitted.
% - Step 6 (the review) is done while its answers' fingerprints match
%   (R8). It is done in "fresh", although both gates' saved answers are
%   stale there: the two gates' rows of the review file are judged by
%   their gates, not by the review (fcn_CarMesh3D_main, about lines 2024
%   to 2025), and the review's other answers still match. After a flips
%   or label save, or a build, the rules do not say
%   from the Start alone whether the data those answers rested on has
%   changed, so step 6 is left '' there.
% - Gates 1 and 2: R1, R2. Gate 2 is worked out only when gate 1 is
%   passed and step 2 is done (R4): where gate 1 is passed and step 2 is
%   out of date, the rules do not say which word gate 2 has, and it is
%   left ''.
% - Gates 3 to 5 are implied while their step is done, else not checked
%   (R3).
% - Gate 6 is implied when step 6 is done and the review is approved
%   (R3), and the approval counts only while the fingerprints it rested
%   on still match (ruling RL3; TR10; section 6.10, DF05). Whether the library Fit's
%   approval still rests on matching fingerprints after a gate is
%   answered again is not fixed by the design from the Start alone. So
%   gate 6 is left '' wherever gates 1 to 5 are all passed or implied
%   and no approval was given in the case; P3 states it once the
%   rested-on fingerprints are read. (Where a gate above it is not
%   passed, gate 6 is held, and that is stated.)
% - R7, in every state: every gate below a gate that is not passed or
%   implied is held.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
P = 'passed'; F = 'failed'; S = 'stale'; I = 'implied'; H = 'held'; N = 'notChecked';
K = 'notKnown';   % (no state: a fact the item's rule reads is not known, ruling RL28)
D = 'done'; O = 'outOfDate'; U = 'notDone';   % (U: only step 7, "something is uncommitted")
allFiles = {'Labels', 'Flips', 'Lamps', 'Mesh', 'Answers', 'BuildRecord', 'Journal'};
allButAnswers = {'Labels', 'Flips', 'Lamps', 'Mesh', 'BuildRecord'};
allButFlips = {'Labels', 'Lamps', 'Mesh', 'Answers', 'BuildRecord'};
allButLabels = {'Flips', 'Lamps', 'Mesh', 'Answers', 'BuildRecord'};

% (name)          gates                steps
noState       = {{'','','','','',''}, {'','','','','','',''}};   % (before the window is opened)
fresh         = {{S,H,H,H,H,H},       {D,D,D,D,D,D,D}};   % a new working copy
gateOneYes    = {{P,S,H,H,H,H},       {D,D,D,D,D,D,U}};   % after gate1Yes
gateOneNo     = {{F,H,H,H,H,H},       {D,D,D,D,D,D,U}};   % after gate1No
bothGates     = {{P,P,I,I,I,''},      {D,D,D,D,D,D,U}};   % after gate1Yes, gate2Yes
gateTwoNo     = {{P,F,H,H,H,H},       {D,D,D,D,D,D,U}};   % after gate1Yes, gate2No
flipsSaved    = {{P,S,H,H,H,H},       {D,D,O,D,D,'',U}};  % after gate1Yes and a flips save
flipsChecked  = {{P,P,N,H,H,H},       {D,D,O,D,D,'',U}};  % ... and gate2Yes: the build is open, gate 3 not yet implied
flipsFailed   = {{P,F,H,H,H,H},       {D,D,O,D,D,'',U}};  % ... gate 2's check failing
built         = {{P,P,I,I,I,''},      {D,D,D,D,D,'',U}};  % ... and a build
approved      = {{P,P,I,I,I,I},       {D,D,D,D,D,D,U}};   % ... and the review approved
committed     = {{P,P,I,I,I,I},       {D,D,D,D,D,D,D}};   % ... and saved to the library
labelsFresh   = {{S,H,H,H,H,H},       {D,O,O,D,D,'',U}};  % a label save that changes the covers (TR02): gate 1 stale, step 2 out of date
namesFresh    = {{S,H,H,H,H,H},       {D,D,O,D,D,'',U}};  % a label save that leaves the covers the same (TR16), gate 1 stale before it: step 2 stays done (R8, RL9)
namesKept     = {{P,S,H,H,H,H},       {D,D,O,D,D,'',U}};  % the same save after gate1Yes: gates 1 and 2 keep their states (TR16); step 2 is done, so gate 2 is worked out (R4): its saved answer is stale, as before the save
noMesh        = {{N,H,H,H,H,H},       {'','','','','','',''}};   % a vehicle with a script, parameters and no mesh: no gate can be answered; which word each step has (not done, or cannot start) the rules do not say
imported      = {{N,H,H,H,H,H},       {D,U,D,'',U,U,U}};  % ... after the import (TR17): the mesh exists (step 1) and is built with its record (step 3); no flips, no lamp functions, no review; step 4 is done when every lamp face of the built mesh has a kind (today's rule, ruling RL12), which the Start does not fix for a vehicle not named here
lampsOut      = {{P,P,I,I,N,H},       {D,D,D,D,O,D,U}};   % after gate1Yes, gate2Yes: the lamp file names a unit the labels do not give. A NOMINAL state (ruling RL22): step 5 out of date and open, gate 5 not implied (R3), gate 6 held (R7)
cacheGone     = {{K,H,H,H,H,H},       {D,K,D,D,'',D,U}};  % after gate1Yes, gate2Yes: no readable stage-1 cache (finding ON01). The covers are not known (CG26, RL23), so gate 1 and step 2 have no state (RL28), and every gate below gate 1 is held (R7): gate 2 too, whose own state underneath is not known either; step 5: the rules do not say whether the lamp units can be read then
libraryNewer  = {flipsSaved{1},       flipsSaved{2}};     % ON08 after gate1Yes and a flips save: the finding changes no step's or gate's word (ruling RL49): the state is the working copy's own, and step 7 follows its fingerprints (not done: files are not committed)
errorState    = {'none', 'none', 'error', ''};            % a folder classed error: no step or gate has a state (6.8)

toGateTwo = {'gate1Yes', 'gate2Yes'};
toBuild = {'gate1Yes', 'flips:1:20', 'gate2Yes'};
caseList = cell(0, 8);

% --- TR01: make a working copy
caseList(end+1,:) = {'TC-TR01-a', 'opening the main window makes a working copy equal to the library''s', ...
    {}, noState, 'open', ...
    fcn_INTERNAL_expect(fresh, 'LibraryKeep', allFiles, 'JournalLines', 1, 'FilesExist', {'StartRecord', 'RestedOn', 'BuildRecord'}), ...
    ['TR01; R2 (gate 1''s saved answer rests on other fingerprints); R7; D023 (the start record), CG18 (the record of what the flips rest on), ' ...
    'D020 (the build record), rulings RL6 and RL30 (one journal line, in the working copy: one more line than the library''s journal)'], true};

% --- TR02 and TR16: save label edits. A saved edit is judged by what it
% changed, not by which window saved it (Sean, 2026-12-27: decisions D025
% to D027; the design file's rule R9). TR02: the edit changes which faces
% are covers (a body face painted as glass): gate 1 goes stale. TR16: the
% covers stay the same (a body face painted as trim): gate 1 keeps its
% answer. Which window may open is as before (D015): "Mark lamps and
% glass", the first step's own editor, whenever a mesh exists, also after
% gate 1 has passed; "Name each lamp" (step 4) only when gates 1 to 3 are
% passed or implied.
% (TC-TR16-a and TC-TR16-b were TC-TR02-a and TC-TR02-c until 2026-12-27
% 15:00; the runs saved before then, AG1_seen_v2 and AG1_seen_v3 in
% Project_CarMesh3D\scratch\AG1, hold them under the old names.)
caseList(end+1,:) = {'TC-TR16-a', 'Mark lamps and glass: a body face painted as trim, gate 1 stale', ...
    {}, fresh, 'paintFix1:trim:300', ...
    fcn_INTERNAL_expect(namesFresh, 'FilesChange', {'Labels'}, 'FilesKeep', allButLabels, 'LibraryKeep', allFiles, 'JournalLines', 1), ...
    'TR16; D015 (the first step''s editor is always allowed); R9 (trim is not a cover: gate 1 is not touched and stays stale); R8 and ruling RL9 (the covers did not change, so step 2 stays done; step 3 is out of date)', true};
caseList(end+1,:) = {'TC-TR02-b', 'Mark lamps and glass: a body face painted as glass, gate 1 failed: it goes stale', ...
    {'gate1No'}, gateOneNo, 'paintFix1:glass:500', ...
    fcn_INTERNAL_expect(labelsFresh, 'FilesChange', {'Labels'}, 'FilesKeep', allButLabels, 'LibraryKeep', allFiles, 'JournalLines', 1), ...
    'TR02 (gate 1 passed or failed to stale); R2; R8', true};
caseList(end+1,:) = {'TC-TR16-b', 'Mark lamps and glass after gate 1 passed (going back): a body face painted as trim, gate 1 stays passed', ...
    {'gate1Yes'}, gateOneYes, 'paintFix1:trim:300', ...
    fcn_INTERNAL_expect(namesKept, 'FilesChange', {'Labels'}, 'FilesKeep', allButLabels, 'LibraryKeep', allFiles, 'JournalLines', 1), ...
    ['TR16 (gate 1 and gate 2 must not change); D015 (going back to an earlier step is always possible); R1 and R9 (the covers, which gate 1''s answer rests on, did not change); ' ...
    'R8 and ruling RL9 (step 2 stays done); R4 and R2 (step 2 is done, so gate 2 is worked out: stale, as before the save)'], true};
caseList(end+1,:) = {'TC-TR02-d', 'Mark lamps and glass after gate 1 passed: a body face painted as glass, gate 1 goes stale', ...
    {'gate1Yes'}, gateOneYes, 'paintFix1:glass:500', ...
    fcn_INTERNAL_expect(labelsFresh, 'FilesChange', {'Labels'}, 'FilesKeep', allButLabels, 'LibraryKeep', allFiles, 'JournalLines', 1), ...
    'TR02 (gate 1 passed to stale: the answer rested on the glass faces); D015; R2; R8', true};
caseList(end+1,:) = {'TC-TR02-e', 'Name each lamp asked for while gate 2 is stale', ...
    {'gate1Yes'}, gateOneYes, 'tryStep:4', ...
    fcn_INTERNAL_expect(gateOneYes, 'FlagRefused', true, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'TR02; D015 and R5 (step 4 is open only when gates 1 to 3 are passed or implied: Q151 A)', true};
caseList(end+1,:) = {'TC-TR02-f', 'Name each lamp with gates 1 to 3 passed or implied: a body face painted as glass', ...
    toGateTwo, bothGates, 'paint:glass:500', ...
    fcn_INTERNAL_expect(labelsFresh, 'FilesChange', {'Labels'}, 'FilesKeep', allButLabels, 'LibraryKeep', allFiles, 'JournalLines', 1), ...
    'TR02; D015 and R5 (step 4 is open); R2; R8', true};

% --- TR03: a save with nothing changed writes nothing
caseList(end+1,:) = {'TC-TR03-a', 'Mark lamps and glass: Save with nothing painted', ...
    {}, fresh, 'paintFix1None', ...
    fcn_INTERNAL_expect(fresh, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'TR03', true};
caseList(end+1,:) = {'TC-TR03-b', 'Turn Faces Outward: Save with no face turned', ...
    {'gate1Yes'}, gateOneYes, 'flipsNone', ...
    fcn_INTERNAL_expect(gateOneYes, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'TR03; R5 (reopening a step and saving nothing changes nothing)', true};

% --- TR04: answer a gate Yes, its check passing
caseList(end+1,:) = {'TC-TR04-a', 'gate 1 answered Yes', ...
    {}, fresh, 'gate1Yes', ...
    fcn_INTERNAL_expect(gateOneYes, 'FilesChange', {'Answers'}, 'FilesKeep', allButAnswers, 'LibraryKeep', allFiles, 'JournalLines', 1), ...
    'TR04; R1; R2 (gate 2''s saved answer is stale); R7', true};
caseList(end+1,:) = {'TC-TR04-b', 'gate 2 answered Yes, after flips were saved', ...
    {'gate1Yes', 'flips:1:20'}, flipsSaved, 'gate2Yes', ...
    fcn_INTERNAL_expect(flipsChecked, 'FilesChange', {'Answers'}, 'FilesKeep', allButAnswers, 'LibraryKeep', allFiles, 'JournalLines', 1), ...
    'TR04; R1; R3 (gate 3 is not implied: step 3 is out of date); R7', true};
caseList(end+1,:) = {'TC-TR04-c', 'gate 2 answered Yes, nothing else changed: the gates below are no longer held', ...
    {'gate1Yes'}, gateOneYes, 'gate2Yes', ...
    fcn_INTERNAL_expect(bothGates, 'FilesChange', {'Answers'}, 'FilesKeep', allButAnswers, 'LibraryKeep', allFiles, 'JournalLines', 1), ...
    'TR04; R1, R3 (gate 6: see the note at the states)', true};

% --- TR05: answer a gate Yes, its check failing
caseList(end+1,:) = {'TC-TR05-a', 'gate 2 answered Yes with half of the faces turned inward (its check fails)', ...
    {'gate1Yes', 'flipsHalf'}, flipsSaved, 'gate2Yes', ...
    fcn_INTERNAL_expect(flipsFailed, 'FilesChange', {'Answers'}, 'FilesKeep', allButAnswers, 'LibraryKeep', allFiles, 'JournalLines', 1), ...
    'TR05; R2; R7', true};

% --- TR06: answer a gate No
caseList(end+1,:) = {'TC-TR06-a', 'gate 1 answered No', ...
    {}, fresh, 'gate1No', ...
    fcn_INTERNAL_expect(gateOneNo, 'FilesChange', {'Answers'}, 'FilesKeep', allButAnswers, 'LibraryKeep', allFiles, 'JournalLines', 1), ...
    'TR06; R2, R7', true};
caseList(end+1,:) = {'TC-TR06-b', 'gate 2 answered No', ...
    {'gate1Yes'}, gateOneYes, 'gate2No', ...
    fcn_INTERNAL_expect(gateTwoNo, 'FilesChange', {'Answers'}, 'FilesKeep', allButAnswers, 'LibraryKeep', allFiles, 'JournalLines', 1), ...
    'TR06; R2, R7', true};

% --- TR07: save face flips, changed
caseList(end+1,:) = {'TC-TR07-a', 'Turn Faces Outward: 20 faces turned and saved', ...
    {'gate1Yes'}, gateOneYes, 'flips:1:20', ...
    fcn_INTERNAL_expect(flipsSaved, 'FilesChange', {'Flips'}, 'FilesKeep', allButFlips, 'LibraryKeep', allFiles, 'JournalLines', 1), ...
    'TR07; R2 (gate 2 was answered: stale); R7; R8', true};
caseList(end+1,:) = {'TC-TR07-b', 'Turn Faces Outward: 10 faces turned and saved while gate 2 is passed: it goes stale', ...
    toGateTwo, bothGates, 'flips:21:30', ...
    fcn_INTERNAL_expect(flipsSaved, 'FilesChange', {'Flips'}, 'FilesKeep', allButFlips, 'LibraryKeep', allFiles, 'JournalLines', 1), ...
    'TR07; R2; R7; R8', true};
caseList(end+1,:) = {'TC-TR07-c', 'Turn Faces Outward: saved a second time with 10 more faces turned', ...
    {'gate1Yes', 'flips:1:20'}, flipsSaved, 'flips:31:40', ...
    fcn_INTERNAL_expect(flipsSaved, 'FilesChange', {'Flips'}, 'FilesKeep', allButFlips, 'LibraryKeep', allFiles, 'JournalLines', 1), ...
    'TR07; R2; R7; R8', true};

% --- TR08: build
caseList(end+1,:) = {'TC-TR08-a', 'Build the mesh, gate 2 passed', ...
    toBuild, flipsChecked, 'build', ...
    fcn_INTERNAL_expect(built, 'FilesChange', {'Mesh', 'BuildRecord'}, 'FilesKeep', {'Labels', 'Flips', 'Lamps', 'Answers'}, ...
    'LibraryKeep', allFiles, 'JournalLines', 1), ...
    'TR08; R3; R1 and theme TH3 (a build changes no input, so gate 2 stays passed)', true};

% --- TR09: save lamp functions
caseList(end+1,:) = {'TC-TR09-a', 'Wire the lamps: one lamp''s value for one signal switched, and saved, gates 1 to 4 passed or implied', ...
    toGateTwo, bothGates, 'lampsToggle', ...
    fcn_INTERNAL_expect(bothGates, 'FilesChange', {'Lamps'}, 'FilesKeep', {'Labels', 'Flips', 'Mesh', 'Answers', 'BuildRecord'}, ...
    'LibraryKeep', allFiles, 'JournalLines', 1), ...
    'TR09; R3 (step 5 stays done: every lamp the labels give is still wired)', true};
caseList(end+1,:) = {'TC-TR09-b', 'Wire the lamps asked for while gate 1 is failed', ...
    {'gate1No'}, gateOneNo, 'tryStep:5', ...
    fcn_INTERNAL_expect(gateOneNo, 'FlagRefused', true, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'TR09 (allowed when gates 1 to 4 are passed or implied); R5 (Q151 A)', true};
% (Lamp units that disagree: the nominal state "step 5 out of date", by
% ruling RL22, which withdrew finding ON07. These three cases were
% TC-ON07-a, TC-ON07-b and the repair TC-TR13-d until 2026-12-27 evening;
% the runs saved before then hold them under the old names. The first
% two keep a damage as their action, as before, so that what today's
% windows showed for them still belongs to them; they state no file or
% journal expectation, as every damage case. The third is the step's own
% save, which the finding no longer locks: step 5 is open.)
caseList(end+1,:) = {'TC-TR09-c', 'the lamp file names a lamp the labels do not give: Wire the lamps is out of date, and the folder is nominal', ...
    toGateTwo, bothGates, 'damage:lampRename', ...
    fcn_INTERNAL_expect(lampsOut), ...
    'ruling RL22 (no finding: the nominal state step 5 out of date); TR09; R3 (gate 5 is implied only while step 5 is done); R7', true};
caseList(end+1,:) = {'TC-TR09-d', 'the lamp file put back', ...
    [toGateTwo, {'damage:lampRename'}], lampsOut, 'putBack', ...
    fcn_INTERNAL_expect(bothGates), ...
    'ruling RL22 (nominal before and after); R3; R8', true};
caseList(end+1,:) = {'TC-TR09-e', 'Wire the lamps while it is out of date: wired again so that the units are the labels'', and saved', ...
    [toGateTwo, {'damage:lampRename'}], lampsOut, 'lampsRewire', ...
    fcn_INTERNAL_expect(bothGates, 'FilesChange', {'Lamps'}, 'FilesKeep', {'Labels', 'Flips', 'Mesh', 'Answers', 'BuildRecord'}, ...
    'LibraryKeep', allFiles, 'JournalLines', 1), ...
    'TR09 (gates 1 to 4 are passed or implied: step 5 is open); rulings RL21 and RL22 (nothing locks the step''s own save); R3 (step 5 done again: gate 5 implied)', false};

% --- TR10: approve the review
caseList(end+1,:) = {'TC-TR10-a', 'Review all gates: Approve, after a build', ...
    [toBuild, {'build'}], built, 'approve', ...
    fcn_INTERNAL_expect(approved, 'FilesChange', {'Answers'}, 'FilesKeep', allButAnswers, 'LibraryKeep', allFiles, 'JournalLines', 1, ...
    'FlagApprovalRestedOn', true), ...
    'TR10 (the approval records the fingerprints it rested on); R3', true};
caseList(end+1,:) = {'TC-TR10-b', 'Review all gates: Approve asked for while gate 1 is failed', ...
    {'gate1No'}, gateOneNo, 'approve', ...
    fcn_INTERNAL_expect(gateOneNo, 'FlagRefused', true, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'TR10 (allowed when gates 1 to 5 are passed or implied); R5 (Q151 A)', true};

% --- TR11: save to the library
caseList(end+1,:) = {'TC-TR11-a', 'Save to the library with all six gates passed or implied', ...
    [toBuild, {'build', 'approve'}], approved, 'commit', ...
    fcn_INTERNAL_expect(committed, 'FilesKeep', {'Labels', 'Flips', 'Lamps', 'Answers'}, ...
    'LibraryChange', {'Flips', 'Mesh', 'Answers', 'BuildRecord', 'Journal'}, 'LibraryKeep', {'Labels', 'Lamps'}, 'JournalLines', 1, ...
    'FilesExist', {'StartRecord', 'RestedOn', 'BuildRecord'}), ...
    ['TR11 (Q150 A): one journal line; the fresh working copy''s facts equal the library''s; ruling RL30 (the fresh copy''s start record is renewed: ' ...
    'it holds the library''s fingerprints after the commit; D023: the start record itself never goes to the library)'], true};
caseList(end+1,:) = {'TC-TR11-b', 'Save to the library asked for while gate 1 is failed', ...
    {'gate1No'}, gateOneNo, 'commit', ...
    fcn_INTERNAL_expect(gateOneNo, 'FlagRefused', true, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'TR11 (allowed when all six gates are passed or implied: Q150 A); R5', true};
caseList(end+1,:) = {'TC-TR11-c', 'Save to the library asked for while gate 2 is stale and the build is out of date: no build may start', ...
    {'gate1Yes', 'flips:1:20'}, flipsSaved, 'commit', ...
    fcn_INTERNAL_expect(flipsSaved, 'FlagRefused', true, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'TR11 (Q150 A); TR08 and FT02 (a build needs gate 2 passed); R5', true};
% (ruling RL7: a commit never writes older files over newer ones. All six
% gates are passed or implied in the working copy, so that the library's
% change is the only reason to refuse. The state is the one the catalogue
% gives a folder with finding ON08: see TC-ON08-a.)
caseList(end+1,:) = {'TC-TR11-d', 'Save to the library asked for after the library copy changed under the working copy', ...
    [toBuild, {'build', 'approve', 'damage:libraryChanged'}], {approved{1}, approved{2}, 'offNominal', 'ON08'}, 'commit', ...
    fcn_INTERNAL_expect({approved{1}, approved{2}, 'offNominal', 'ON08'}, 'FlagRefused', true, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'TR11 with ruling RL7 (refused when the library changed after the working copy was made; the way on is the repair of ON08); D023, D024; ruling RL49 (the finding changes no word: all six gates stay passed or implied, step 7 stays not done)', false};

% --- TR12: discard. (The journal: the working copy is replaced by a new
% one, so its line count is the library''s again; the rules do not fix a
% count against the one before.)
caseList(end+1,:) = {'TC-TR12-a', 'Discard the working copy after an answer and a flips save', ...
    {'gate1Yes', 'flips:1:10'}, flipsSaved, 'discard', ...
    fcn_INTERNAL_expect(fresh, 'FilesChange', {'Flips', 'Answers'}, 'LibraryKeep', allFiles), ...
    'TR12; TR01 (the new working copy)', true};

% --- TR13: a repair, one case per repair row that has a repair (ON01
% and ON04 need none). None can be pressed today: no repair exists. Each
% expects the finding gone (class nominal), one journal line, and, for a
% repair that asks or sets a person''s file aside, the old file kept in
% versions\ (6.8, the rules every repair keeps: 1, 3, 5). The state
% after is the nominal state the repair table names.
caseList(end+1,:) = {'TC-TR13-a', 'the repair of flips that match no face: the unmatched flips dropped', ...
    {'gate1Yes', 'damage:flipsNoMatch'}, {{P,'',H,H,H,H}, {D,O,O,D,D,'',U}, 'offNominal', 'ON06'}, 'repair:ON06', ...
    fcn_INTERNAL_expect({gateOneYes{1}, {D,D,'',D,D,'',U}}, 'FilesChange', {'Flips'}, 'FilesKeep', allButFlips, 'LibraryKeep', allFiles, 'JournalLines', 1, ...
    'KeptInVersions', {'Flips'}), ...
    'TR13; ON06 (asks); section 6.8, repair rules 1, 3 and 5 (step 3: the rules do not say whether flips equal again to the library''s leave the build current)', false};
caseList(end+1,:) = {'TC-TR13-b', 'the repair of a file changed outside: a journal line "changed outside" added', ...
    {'gate1Yes', 'outsideEdit:Flips'}, {flipsSaved{1}, flipsSaved{2}, 'nominal', '', 'ON02'}, 'repair:ON02', ...
    fcn_INTERNAL_expect(flipsSaved, 'FilesKeep', {'Labels', 'Flips', 'Lamps', 'Mesh', 'Answers', 'BuildRecord'}, 'LibraryKeep', allFiles, 'JournalLines', 1), ...
    ['TR13 with ruling RL25 (allowed in a nominal folder: the caller hands in the health check''s notice); D022 (ON02 is a notice, the class stays nominal); ' ...
    'ON02 (does not ask: nothing a person made is touched); section 6.8, repair rules 1 and 5'], false};
caseList(end+1,:) = {'TC-TR13-c', 'the repair of a label edit with an empty filter: the edit removed', ...
    {'paintFix1:trim:300', 'damage:emptyFilter'}, {fresh{1}, {D,D,D,D,D,'',U}, 'offNominal', 'ON05'}, 'repair:ON05', ...
    fcn_INTERNAL_expect({fresh{1}, {D,D,D,D,D,'',U}}, 'FilesChange', {'Labels'}, 'FilesKeep', allButLabels, 'LibraryKeep', allFiles, 'JournalLines', 1, ...
    'KeptInVersions', {'Labels'}), ...
    'TR13; ON05 (asks; next to: the state without that edit); section 6.8, repair rules 1, 3 and 5', false};
% (TC-TR13-d, the repair of ON07, is TC-TR09-e since ruling RL22 withdrew
% that finding; the letter d is not used again.)
% (ON11, ruling RL24: the repair asks the person whether the library has
% changed since the copy was made, and on "no" writes the record from the
% library as it is now. No file a person made is touched, so nothing goes
% to versions\.)
caseList(end+1,:) = {'TC-TR13-h', 'the repair of a working copy with no start record: the person says the library has not changed, and the record is written', ...
    {'gate1Yes', 'damage:noStartRecord'}, {gateOneYes{1}, gateOneYes{2}, 'offNominal', 'ON11'}, 'repair:ON11', ...
    fcn_INTERNAL_expect(gateOneYes, 'FilesKeep', {'Labels', 'Flips', 'Lamps', 'Mesh', 'Answers', 'BuildRecord'}, 'LibraryKeep', allFiles, 'JournalLines', 1, ...
    'FilesExist', {'StartRecord'}), ...
    'TR13; ON11 and ruling RL24 (asks; writes the start record from the library as it is now); section 6.8, repair rules 1, 2 and 5', false};
% (ON01, ruling RL23: the repair makes the stage-1 cache again. It needs
% no gate, asks nothing, and changes a derived file and no state. RULING
% RL67: the cache cannot be made alone before plan step P7, so UNTIL THEN
% THE REPAIR IS REFUSED, by the repair table's RefusedReason, and nothing
% is written: the finding stays and the state is the one before. At P7
% the case expects again what it expected until 2026-12-28: not refused;
% the state bothGates; FilesKeep Labels, Flips, Lamps, Mesh, Answers,
% BuildRecord; one journal line; FilesExist Stage1; and, in its Source,
% theme TH3: the same inputs give the same cache, so the gates' answers
% hold again.)
caseList(end+1,:) = {'TC-TR13-i', 'the repair of a missing stage-1 cache: refused until the cache can be made alone (plan step P7)', ...
    [toGateTwo, {'damage:remove:Stage1'}], {cacheGone{1}, cacheGone{2}, 'offNominal', 'ON01'}, 'repair:ON01', ...
    fcn_INTERNAL_expect({cacheGone{1}, cacheGone{2}, 'offNominal', 'ON01'}, 'FlagRefused', true, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    ['TR13; ON01 and ruling RL67 (making the stage-1 cache alone is not built before plan step P7: the repair row stays and the repair is refused, ' ...
    'with that reason); ruling RL23 (the repair is its own action, rebuildStage1: it stands, for P7); rulings RL28 and CG26 (the covers are not known, ' ...
    'before and after)'], false};
% (ON08: the whole working copy is set aside, untouched inside, and a new
% one is made: nothing goes to versions\, and the new copy is "fresh")
caseList(end+1,:) = {'TC-TR13-e', 'the repair of a library copy changed after the working copy was made: set aside, and a new copy', ...
    {'gate1Yes', 'flips:1:10', 'damage:libraryChanged'}, {libraryNewer{1}, libraryNewer{2}, 'offNominal', 'ON08'}, 'repair:ON08', ...
    fcn_INTERNAL_expect(fresh, 'LibraryKeep', allFiles, 'NumSetAside', 1, 'FlagSetAsideUnchanged', true), ...
    'TR13; ON08 (asks); TR14 (set aside: every file inside unchanged); section 6.8, repair rules 1, 2 (never on the library copy), 3 and 5', false};
% (its journal: the working copy is replaced by a new one, so there is no
% line count to compare with the one before, as for TC-TR12-a; the
% repair''s one journal line is still owed, by rule 1)
% (ON09: "build again"; a leftover file goes on the delete_ready route,
% never deleted by code, so nothing of a person''s is set aside)
caseList(end+1,:) = {'TC-TR13-f', 'the repair of an interrupted build: built again', ...
    [toBuild, {'damage:partBuilt'}], {flipsChecked{1}, flipsChecked{2}, 'offNominal', 'ON09'}, 'repair:ON09', ...
    fcn_INTERNAL_expect(built, 'FilesChange', {'Mesh', 'BuildRecord'}, 'FilesKeep', {'Labels', 'Flips', 'Lamps', 'Answers'}, ...
    'LibraryKeep', allFiles, 'JournalLines', 1), ...
    'TR13; ON09 (asks; next to: the state the whole files give); TR08; section 6.8, repair rules 1 and 5', false};
caseList(end+1,:) = {'TC-TR13-g', 'the repair of a script that does not replay saved flips: regenerated from the template, its settings kept', ...
    {'gate1Yes', 'damage:scriptNoFlips'}, {{P,'',H,H,H,H}, {D,'cannotStart','',D,D,'',U}, 'offNominal', 'ON10'}, 'repair:ON10', ...
    fcn_INTERNAL_expect({{P,S,H,H,H,H}, {D,D,O,D,D,'',U}}, 'FilesKeep', {'Labels', 'Flips', 'Lamps', 'Mesh', 'Answers', 'BuildRecord'}, ...
    'LibraryKeep', allFiles, 'JournalLines', 1, 'KeptInVersions', {'Script'}), ...
    'TR13; ON10 (asks); section 6.8, repair rules 1, 3 and 5; R4 and R2 (step 2 is done again, so gate 2 is worked out: its saved answer is stale); step 3: the script, an input of the build, changed', false};

% --- TR14, TR15: set aside, resume
caseList(end+1,:) = {'TC-TR14-a', 'closed and opened again with the changed working copy set aside', ...
    {'gate1Yes', 'flips:1:10'}, flipsSaved, 'reopenSetAside', ...
    fcn_INTERNAL_expect(fresh, 'FilesChange', {'Flips', 'Answers'}, 'LibraryKeep', allFiles, 'NumSetAside', 1, 'FlagSetAsideUnchanged', true, ...
    'JournalLines', 1, 'FilesExist', {'StartRecord', 'RestedOn', 'BuildRecord'}), ...
    ['TR14 (the folder renamed, every file inside it unchanged; a fresh working copy: TR01); ruling RL30 (the fresh copy has its own start record, ' ...
    'and the set-aside writes its one journal line in the fresh copy: one more line than the library''s journal)'], true};

% --- TR18: save the review's answers (ruling RL27): allowed when gates 1
% to 5 are passed or implied, like any step. Nothing to press with: the
% press function has no token that answers a review question without a
% decision. (Gate 6 afterwards: '' as in the state before, see the note
% at the states.)
caseList(end+1,:) = {'TC-TR18-a', 'Review all gates: one review question answered and saved, gates 1 to 5 passed or implied', ...
    toGateTwo, bothGates, 'reviewAnswer', ...
    fcn_INTERNAL_expect(bothGates, 'FilesChange', {'Answers'}, 'FilesKeep', allButAnswers, 'LibraryKeep', allFiles, 'JournalLines', 1), ...
    'TR18 (ruling RL27); R5; R8 (step 6 stays done: the answer saved now rests on today''s fingerprints)', false};
caseList(end+1,:) = {'TC-TR18-b', 'Review all gates: a review question answered while gate 1 is failed', ...
    {'gate1No'}, gateOneNo, 'reviewAnswer', ...
    fcn_INTERNAL_expect(gateOneNo, 'FlagRefused', true, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'TR18 (ruling RL27: allowed when gates 1 to 5 are passed or implied); R5', false};
caseList(end+1,:) = {'TC-TR15-a', 'closed and opened again: the changed working copy is resumed', ...
    {'gate1Yes', 'flips:1:10'}, flipsSaved, 'reopen', ...
    fcn_INTERNAL_expect(flipsSaved, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0, 'NumSetAside', 0), ...
    'TR15 (must change: nothing)', true};

% --- TR19: the same flips saved again after the covers changed (ruling
% RL77). After a label save that changes the covers and gate 1 answered
% again, step 2 is out of date: the flips' rested-on record holds the old
% covers. Saving the flips as they are writes only that record, with the
% covers of now, and one journal line; the flips file keeps its bytes.
% Step 2 is done again, so gate 2 is worked out (R4): its saved answer
% rests on other fingerprints, stale. Nothing of it can be pressed today:
% today's window has no rested-on record, and writes nothing for a save
% with no face turned. (Before the action gate 2 is '' as in TC-TR13-a:
% gate 1 is passed and step 2 is out of date.)
caseList(end+1,:) = {'TC-TR19-a', 'Turn Faces Outward after the covers changed and gate 1 was answered again: the same flips saved', ...
    {'gate1Yes', 'paintFix1:glass:500', 'gate1Yes'}, {{P,'',H,H,H,H}, {D,O,O,D,D,'',U}}, 'flipsAgain', ...
    fcn_INTERNAL_expect(flipsSaved, 'FilesKeep', {'Labels', 'Flips', 'Lamps', 'Mesh', 'Answers', 'BuildRecord'}, 'LibraryKeep', allFiles, 'JournalLines', 1, ...
    'FilesExist', {'RestedOn'}), ...
    ['TR19 and ruling RL77 (only the flips'' rested-on record is written, with the covers of now, and one journal line; the flips, the labels and the answers keep ' ...
    'their bytes); R8 (step 2 is done: the covers are those the record holds); R4 and R2 (gate 2 is worked out again: its saved answer is stale); R7'], false};
caseList(end+1,:) = {'TC-TR19-b', 'Turn Faces Outward after the covers changed, gate 1 still stale: the same flips are not saved', ...
    {'gate1Yes', 'paintFix1:glass:500'}, labelsFresh, 'flipsAgain', ...
    fcn_INTERNAL_expect(labelsFresh, 'FlagRefused', true, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'TR19 (allowed exactly when TR07 is: gate 1 passed); FT03 mirrors it (ruling RL77); R5', false};

% --- TR20 to TR23: a repeat that changes nothing is not a refusal, and
% writes nothing (rulings RL79, RL84). TR21, TR22 and TR23 promise that
% nothing at all changes. TR20 promises the built mesh, the edit files,
% the answers and the library; the vehicle's own script may add a line of
% its own to the journal, so the journal is not fixed there (NaN), and
% the build record is not written (it is kept).
caseList(end+1,:) = {'TC-TR20-a', 'Build the mesh again with no input changed: the same mesh, and the action writes nothing', ...
    [toBuild, {'build'}], built, 'buildSame', ...
    fcn_INTERNAL_expect(built, 'FilesKeep', {'Labels', 'Flips', 'Lamps', 'Mesh', 'Answers', 'BuildRecord'}, 'LibraryKeep', allFiles), ...
    ['TR20 and rulings RL79, RL84 (not a refusal; no build record, no rested-on record and no journal line of the action''s own; ' ...
    'a line the vehicle''s script wrote is handed on as the script''s); D003'], false};
caseList(end+1,:) = {'TC-TR21-a', 'gate 1 answered Yes a second time, by the same person on the same fingerprint: nothing is written', ...
    {'gate1Yes'}, gateOneYes, 'gate1YesAgain', ...
    fcn_INTERNAL_expect(gateOneYes, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'TR21 and ruling RL79 (a repeat that changes nothing is not a refusal: no file is written, no journal line, no state changes)', false};
caseList(end+1,:) = {'TC-TR22-a', 'Review all gates: the answers that are saved, saved again on the same fingerprints: nothing is written', ...
    [toGateTwo, {'reviewAnswer'}], bothGates, 'reviewAnswerAgain', ...
    fcn_INTERNAL_expect(bothGates, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'TR22 and ruling RL79 (every answer given is the saved one, resting on the same fingerprints: nothing is written); allowed exactly when TR18 is', false};
caseList(end+1,:) = {'TC-TR23-a', 'Review all gates: Approve a second time, resting on the same answers: nothing is written', ...
    [toBuild, {'build', 'approve'}], approved, 'approveAgain', ...
    fcn_INTERNAL_expect(approved, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'TR23 and ruling RL79 (the review is already approved, resting on the same fingerprints: nothing is written); allowed exactly when TR10 is', false};

% --- TR24: a build that leaves the mesh as it was while an input changed
% (ruling RL86): the same flips in another order turn the same faces, so
% the script gives the mesh it gave before. The action writes the build
% record (and the stage-1 cache's rested-on record) and one journal line;
% the mesh keeps its fingerprint. Step 3 is done and gate 3 implied, as
% after any build. Before this row, every later build was refused there.
caseList(end+1,:) = {'TC-TR24-a', 'Build the mesh after the flips were saved in another order: the same mesh, and the build record brought up to date', ...
    {'gate1Yes', 'flipsReorder', 'gate2Yes'}, flipsChecked, 'buildSameMesh', ...
    fcn_INTERNAL_expect(built, 'FilesChange', {'BuildRecord'}, 'FilesKeep', {'Labels', 'Flips', 'Lamps', 'Mesh', 'Answers'}, ...
    'LibraryKeep', allFiles, 'JournalLines', 1, 'FilesExist', {'BuildRecord'}), ...
    ['TR24 and ruling RL86 (the mesh''s fingerprint is what it was, and the build record does not hold the five inputs of now: the record is written, ' ...
    'with one journal line); R3 (step 3 done: gate 3 implied); TR08''s GatesKeep (a build never moves gates 1 and 2: D027)'], false};

% --- TR17: import the model, step 0 (decision D037; the lead's ruling
% RL1). Nothing of it can be pressed today: no such step exists in
% today's windows, and the case vehicle has a mesh. The import works in a
% working copy, never in the library; it is allowed when no built mesh
% exists, and needs no gate, no labels and no flips. It must make the raw
% mesh, the stage-1 cache, the built mesh and the build record, and write
% one journal line. (Of these, the catalogue's seven file names hold the
% mesh, the build record and the journal; the raw mesh and the stage-1
% cache have no name among the seven, so the case runner of P4 must look
% at them by itself.) The vehicle reaches the library only by TR11.
caseList(end+1,:) = {'TC-TR17-a', 'Import the model in a working copy that holds a script, parameters and no mesh', ...
    {'noMeshVehicle'}, noMesh, 'import', ...
    fcn_INTERNAL_expect(imported, 'FilesChange', {'Mesh', 'BuildRecord'}, 'FilesKeep', {'Labels', 'Flips', 'Lamps', 'Answers'}, ...
    'LibraryKeep', allFiles, 'JournalLines', 1), ...
    ['TR17; D037; ruling RL1 (in the working copy; the raw mesh, the stage-1 cache, the built mesh and the build record are made; one journal line: RL6); ' ...
    'FT04 (nothing in the library changes); R2 (no answer: gate 1 not checked); R7; section 6.8, the survey (a built mesh and no lamp-functions file: step 5 not done)'], false};
caseList(end+1,:) = {'TC-TR17-b', 'Import the model asked for in a working copy that has a mesh', ...
    {}, fresh, 'import', ...
    fcn_INTERNAL_expect(fresh, 'FlagRefused', true, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'TR17; ruling RL1 (allowed only when no built mesh exists); D037 (the import is before the ladder, for a new vehicle''s first mesh)', false};
% (ruling RL53: the import cannot start while its inputs, the script and
% the parameters, do not exist. Here the parameters file is taken away
% from a folder that has no mesh and no edits: not one of section 6.8's
% errors, which need a mesh or edits beside the missing parameters.)
caseList(end+1,:) = {'TC-TR17-c', 'Import the model asked for with no mesh and no parameters file: it cannot start', ...
    {'noMeshVehicle', 'damage:remove:Parameters'}, noMesh, 'import', ...
    fcn_INTERNAL_expect(noMesh, 'FlagRefused', true, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'TR17 with ruling RL53 (the import asks for its inputs; without them step 0 cannot start, and an action on a step that cannot start is refused: RL48)', false};

% --- FT01: answer a gate that is held
caseList(end+1,:) = {'TC-FT01-a', 'gate 2 answered Yes while gate 1 is stale', ...
    {}, fresh, 'gate2Yes', ...
    fcn_INTERNAL_expect(fresh, 'FlagRefused', true, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'FT01; R7 (D011)', true};
caseList(end+1,:) = {'TC-FT01-b', 'gate 2 answered Yes while gate 1 is failed', ...
    {'gate1No'}, gateOneNo, 'gate2Yes', ...
    fcn_INTERNAL_expect(gateOneNo, 'FlagRefused', true, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'FT01; R7 (D011)', true};

% --- FT02: build while gate 2 is not passed
caseList(end+1,:) = {'TC-FT02-a', 'Build the mesh asked for while gate 2 is stale', ...
    {'gate1Yes'}, gateOneYes, 'tryStep:3', ...
    fcn_INTERNAL_expect(gateOneYes, 'FlagRefused', true, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'FT02; R5', true};
caseList(end+1,:) = {'TC-FT02-b', 'Build the mesh asked for while gate 1 is stale', ...
    {}, fresh, 'tryStep:3', ...
    fcn_INTERNAL_expect(fresh, 'FlagRefused', true, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'FT02; R5', true};

% --- FT03: save flips while gate 1 is not passed
caseList(end+1,:) = {'TC-FT03-a', 'Turn Faces Outward asked for while gate 1 is stale', ...
    {}, fresh, 'tryStep:2', ...
    fcn_INTERNAL_expect(fresh, 'FlagRefused', true, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'FT03; R5', true};
caseList(end+1,:) = {'TC-FT03-b', 'Turn Faces Outward asked for while gate 1 is failed', ...
    {'gate1No'}, gateOneNo, 'tryStep:2', ...
    fcn_INTERNAL_expect(gateOneNo, 'FlagRefused', true, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'FT03; R5', true};

% --- FT04, FT06: nothing to press in today's windows. FT05 can be
% pressed: both its tokens exist today.
caseList(end+1,:) = {'TC-FT04-a', 'a write of face flips straight into the library copy', ...
    {'gate1Yes'}, gateOneYes, 'writeLibrary:Flips', ...
    fcn_INTERNAL_expect(gateOneYes, 'FlagRefused', true, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'FT04', false};
caseList(end+1,:) = {'TC-FT05-a', 'gate 1 answered on a folder whose answers file cannot be read', ...
    {'gate1Yes', 'damage:garbage:Answers'}, errorState, 'gate1Yes', ...
    fcn_INTERNAL_expect(errorState, 'FlagRefused', true, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0, 'FindingFile', 'Answers'), ...
    'FT05; section 6.8 (fail closed); constraint AC9', true};
caseList(end+1,:) = {'TC-FT06-a', 'a save of label edits holding an edit with an empty filter', ...
    {'gate1Yes'}, gateOneYes, 'saveLabels:emptyFilter', ...
    fcn_INTERNAL_expect(gateOneYes, 'FlagRefused', true, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'FT06; section 4.2 (W027)', false};

% --- ON01: the stage-1 cache missing or unreadable. (The files and the
% journal: the Action is the damage itself, made by other means, so no
% file expectation is stated for a damage.)
% (Until the rulings RL23 and RL28 these three expected "the same state".
% Now: with no readable stage-1 cache the covers are not known (CG26), so
% gates 1 and 2 and step 2, whose rules read the covers, have no state.)
caseList(end+1,:) = {'TC-ON01-a', 'the stage-1 cache taken away: the covers are not known, gates 1 and 2 have no state', ...
    toGateTwo, bothGates, 'damage:remove:Stage1', ...
    fcn_INTERNAL_expect(cacheGone, 'Class', 'offNominal', 'Finding', 'ON01', 'FindingFile', 'Stage1'), ...
    'ON01; rulings RL23 and RL28 with CG26 (the covers are not known: no state for gates 1 and 2 and step 2); R7', true};
caseList(end+1,:) = {'TC-ON01-b', 'the stage-1 cache put back', ...
    [toGateTwo, {'damage:remove:Stage1'}], {cacheGone{1}, cacheGone{2}, 'offNominal', 'ON01'}, 'putBack', ...
    fcn_INTERNAL_expect(bothGates), ...
    'section 6.8 (nominal); R8 (no rule uses a file time)', true};
caseList(end+1,:) = {'TC-ON01-c', 'the stage-1 cache unreadable: the covers are not known, gates 1 and 2 have no state', ...
    toGateTwo, bothGates, 'damage:garbage:Stage1', ...
    fcn_INTERNAL_expect(cacheGone, 'Class', 'offNominal', 'Finding', 'ON01', 'FindingFile', 'Stage1'), ...
    'ON01 (missing or unreadable); rulings RL23 and RL28 with CG26; R7', true};

% --- ON02: a file changed by other means
caseList(end+1,:) = {'TC-ON02-a', 'the flips file changed by other means, with no journal line', ...
    {'gate1Yes'}, gateOneYes, 'outsideEdit:Flips', ...
    fcn_INTERNAL_expect(flipsSaved, 'Notice', 'ON02', 'FindingFile', 'Flips'), ...
    ['ON02 with D022 and ruling RL25 (a notice of the folder-health check, naming the file; the class stays nominal and the state has no finding); ' ...
    'section 6.9, last paragraph (the state follows the fingerprints as in TR07)'], false};

% --- ON04: an answer with no fingerprint
caseList(end+1,:) = {'TC-ON04-a', 'gate 1''s saved answer left with no fingerprint', ...
    {'gate1Yes'}, gateOneYes, 'damage:answerNoFingerprint', ...
    fcn_INTERNAL_expect({fresh{1}, gateOneYes{2}}, 'Class', 'offNominal', 'Finding', 'ON04', 'FindingFile', 'Answers'), ...
    'ON04 (next to: that gate stale); R7', true};

% --- ON05: a label edit with an empty filter. The state next to it is
% the one without that edit: here the only edit made in the working copy
% is taken out, so gates and steps 2 to 5 are those of a fresh working
% copy (step 7: the label-edits file still differs from the library''s).
caseList(end+1,:) = {'TC-ON05-a', 'the last label edit''s picking points emptied (W027): the state without that edit', ...
    {'paintFix1:trim:300'}, namesFresh, 'damage:emptyFilter', ...
    fcn_INTERNAL_expect({fresh{1}, {D,D,D,D,D,'',U}}, 'Class', 'offNominal', 'Finding', 'ON05', 'FindingFile', 'Labels'), ...
    'ON05 (next to: the state without that edit); R7', true};
caseList(end+1,:) = {'TC-ON05-b', 'the label edits put back', ...
    {'paintFix1:trim:300', 'damage:emptyFilter'}, {fresh{1}, {D,D,D,D,D,'',U}, 'offNominal', 'ON05'}, 'putBack', ...
    fcn_INTERNAL_expect(namesFresh), ...
    'section 6.8 (nominal); TR16 (the state after the trim paint); R8 and ruling RL9 (step 2 stays done)', true};

% --- ON06: flips that match no face
caseList(end+1,:) = {'TC-ON06-a', 'five saved flips that match no face of the mesh', ...
    {'gate1Yes'}, gateOneYes, 'damage:flipsNoMatch', ...
    fcn_INTERNAL_expect({{P,'',H,H,H,H}, {D,O,O,D,D,'',U}}, 'Class', 'offNominal', 'Finding', 'ON06', 'FindingFile', 'Flips'), ...
    'ON06 (next to: Turn faces outward out of date); R4 (gate 2 is not worked out); R7; R8 (step 3: the flips changed)', true};

% --- ON07 is withdrawn (ruling RL22): its cases are TC-TR09-c and
% TC-TR09-d, above.

% --- ON08 to ON11: nothing to press in today's windows.
% (ON08, ruling RL49: the finding changes no step's and no gate's word.
% The state is the working copy's own; step 7 follows its fingerprints;
% the finding locks the commit. Until that ruling the catalogue read the
% repair table's "next to: nothing to commit on the library's copy" as
% step 7 done and left the rest open.)
caseList(end+1,:) = {'TC-ON08-a', 'the library copy changed after the working copy was made', ...
    {'gate1Yes', 'flips:1:10'}, flipsSaved, 'damage:libraryChanged', ...
    fcn_INTERNAL_expect(libraryNewer, 'Class', 'offNominal', 'Finding', 'ON08'), ...
    'ON08; ruling RL49 (no word changes: the state before, with the finding); RL7 and RL24 (off-nominal, with a repair; the commit is locked)', false};
% (ON09: the state is the one the whole files give, which the Start fixes)
caseList(end+1,:) = {'TC-ON09-a', 'the files of an interrupted build', ...
    toBuild, flipsChecked, 'damage:partBuilt', ...
    fcn_INTERNAL_expect(flipsChecked, 'Class', 'offNominal', 'Finding', 'ON09'), ...
    'ON09 (next to: the state the whole files give)', false};
caseList(end+1,:) = {'TC-ON10-a', 'the script does not replay saved flips, and a flips file exists', ...
    {'gate1Yes'}, gateOneYes, 'damage:scriptNoFlips', ...
    fcn_INTERNAL_expect({{P,'',H,H,H,H}, {D,'cannotStart','',D,D,'',U}}, 'Class', 'offNominal', 'Finding', 'ON10'), ...
    'ON10 (next to: Turn faces outward cannot start); R4; R7 (step 3: the rules do not say whether a build is out of date when step 2 cannot start)', false};
% (ON11, ruling RL24: a working copy from before the start record
% existed. Whether the library changed under it is then not known, so a
% commit is refused; everything else goes on as in the nominal folder,
% since the finding touches step 7 only. Every working copy that today's
% window makes is such a copy.)
caseList(end+1,:) = {'TC-ON11-a', 'the working copy has no start record: the same state, off-nominal', ...
    {'gate1Yes'}, gateOneYes, 'damage:noStartRecord', ...
    fcn_INTERNAL_expect(gateOneYes, 'Class', 'offNominal', 'Finding', 'ON11'), ...
    'ON11 and ruling RL24 (off-nominal, correctable by a small question); R7', false};
caseList(end+1,:) = {'TC-ON11-b', 'Save to the library asked for from a working copy with no start record, all six gates passed or implied', ...
    [toBuild, {'build', 'approve', 'damage:noStartRecord'}], {approved{1}, approved{2}, 'offNominal', 'ON11'}, 'commit', ...
    fcn_INTERNAL_expect({approved{1}, approved{2}, 'offNominal', 'ON11'}, 'FlagRefused', true, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'TR11 with ruling RL24 (the library is unchanged only when the comparison was made; not known means refused); ON11', false};
caseList(end+1,:) = {'TC-ON11-c', 'Turn Faces Outward saved in a working copy with no start record: allowed', ...
    {'gate1Yes', 'damage:noStartRecord'}, {gateOneYes{1}, gateOneYes{2}, 'offNominal', 'ON11'}, 'flips:1:20', ...
    fcn_INTERNAL_expect({flipsSaved{1}, flipsSaved{2}, 'offNominal', 'ON11'}, 'FilesChange', {'Flips'}, 'FilesKeep', allButFlips, 'LibraryKeep', allFiles, ...
    'JournalLines', 1, 'FilesExist', {'RestedOn'}), ...
    'TR07; ruling RL24 (saves are allowed with finding ON11) and RL21 (a finding locks only the steps it touches); CG18 and RL30 (the flips save writes its rested-on record)', false};

% --- ERR01: the parameters file missing
caseList(end+1,:) = {'TC-ERR01-a', 'the parameters file taken away', ...
    toGateTwo, bothGates, 'damage:remove:Parameters', ...
    fcn_INTERNAL_expect(errorState, 'FindingFile', 'Parameters'), ...
    'section 6.8, the errors (the first); decide gives no step states for an error folder', true};
caseList(end+1,:) = {'TC-ERR01-b', 'the parameters file put back', ...
    [toGateTwo, {'damage:remove:Parameters'}], errorState, 'putBack', ...
    fcn_INTERNAL_expect(bothGates), ...
    'section 6.8 (nominal); R8', true};

% --- ERR02: the raw mesh missing
caseList(end+1,:) = {'TC-ERR02-a', 'the raw mesh taken away (the Fit''s script imports one)', ...
    {'gate1Yes'}, gateOneYes, 'damage:remove:RawMesh', ...
    fcn_INTERNAL_expect(errorState, 'FindingFile', 'RawMesh'), ...
    'section 6.8, the errors (the second)', true};

% --- ERR03: a file that cannot be read as its kind
caseList(end+1,:) = {'TC-ERR03-a', 'the answers file is not a MAT-file', ...
    toGateTwo, bothGates, 'damage:garbage:Answers', ...
    fcn_INTERNAL_expect(errorState, 'FindingFile', 'Answers'), ...
    'section 6.8, the errors (the third)', true};
caseList(end+1,:) = {'TC-ERR03-b', 'the answers file put back', ...
    [toGateTwo, {'damage:garbage:Answers'}], errorState, 'putBack', ...
    fcn_INTERNAL_expect(bothGates), ...
    'section 6.8 (nominal); R8', true};
caseList(end+1,:) = {'TC-ERR03-c', 'the flips file is not a MAT-file', ...
    toGateTwo, bothGates, 'damage:garbage:Flips', ...
    fcn_INTERNAL_expect(errorState, 'FindingFile', 'Flips'), ...
    'section 6.8, the errors (the third)', true};
caseList(end+1,:) = {'TC-ERR03-d', 'the flips file put back', ...
    [toGateTwo, {'damage:garbage:Flips'}], errorState, 'putBack', ...
    fcn_INTERNAL_expect(bothGates), ...
    'section 6.8 (nominal); R8', true};
caseList(end+1,:) = {'TC-ERR03-e', 'the built mesh is not a MAT-file', ...
    toGateTwo, bothGates, 'damage:garbage:Mesh', ...
    fcn_INTERNAL_expect(errorState, 'FindingFile', 'Mesh'), ...
    'section 6.8, the errors (the third)', true};
% (gate 6 is '' here as in TC-TR04-c, which reaches the same answers: see
% the note at the states. Step 6 is done: the same bytes give the same
% fingerprints, and no rule uses a file time.)
caseList(end+1,:) = {'TC-ERR03-f', 'the built mesh put back: the same bytes, a newer file time', ...
    [toGateTwo, {'damage:garbage:Mesh'}], errorState, 'putBack', ...
    fcn_INTERNAL_expect(bothGates), ...
    'section 6.8 (nominal); R8 (the review is out of date only by its answers'' fingerprints)', true};
caseList(end+1,:) = {'TC-ERR03-g', 'the label-edits file is not a MAT-file', ...
    toGateTwo, bothGates, 'damage:garbage:Labels', ...
    fcn_INTERNAL_expect(errorState, 'FindingFile', 'Labels'), ...
    'section 6.8, the errors (the third)', true};
caseList(end+1,:) = {'TC-ERR03-h', 'the lamp-functions file is not a table of lamps', ...
    toGateTwo, bothGates, 'damage:garbage:Lamps', ...
    fcn_INTERNAL_expect(errorState, 'FindingFile', 'Lamps'), ...
    'section 6.8, the errors (the third)', true};

% --- ERR04: an answer for a gate that is not in the steps list
caseList(end+1,:) = {'TC-ERR04-a', 'the answers file names a gate that is not in the steps list', ...
    {'gate1Yes'}, gateOneYes, 'damage:unknownGate', ...
    fcn_INTERNAL_expect(errorState, 'FindingFile', 'Answers'), ...
    'section 6.8, the errors (the fourth)', true};

% --- ERR05: a file whose variable is missing or has the wrong fields
caseList(end+1,:) = {'TC-ERR05-a', 'the flips file holds no faceFlips variable', ...
    {'gate1Yes'}, gateOneYes, 'damage:missingVariable:Flips', ...
    fcn_INTERNAL_expect(errorState, 'FindingFile', 'Flips'), ...
    'section 6.8, the errors (the fifth)', true};
caseList(end+1,:) = {'TC-ERR05-b', 'the flips file''s variable has the wrong fields', ...
    {'gate1Yes'}, gateOneYes, 'damage:wrongFields:Flips', ...
    fcn_INTERNAL_expect(errorState, 'FindingFile', 'Flips'), ...
    'section 6.8, the errors (the fifth)', true};
caseList(end+1,:) = {'TC-ERR05-c', 'the label-edits file holds no label-edits variable', ...
    {'gate1Yes'}, gateOneYes, 'damage:missingVariable:Labels', ...
    fcn_INTERNAL_expect(errorState, 'FindingFile', 'Labels'), ...
    'section 6.8, the errors (the fifth)', true};
caseList(end+1,:) = {'TC-ERR05-d', 'the answers file holds no answers variable', ...
    {'gate1Yes'}, gateOneYes, 'damage:missingVariable:Answers', ...
    fcn_INTERNAL_expect(errorState, 'FindingFile', 'Answers'), ...
    'section 6.8, the errors (the fifth)', true};

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% EDIT HERE (3 of 3): what today's windows did, case by case. It is kept
% apart from the cases above on purpose: it is a second opinion, and a
% change here never touches an expected result. One line per case that
% was run: {ID, result, tags, note}. A case not listed is 'not run'.
% The result is the one fcn_CarMesh3D_processCasePress gave ('agrees',
% 'differs', 'startNotAsExpected'), or 'unstable' where two runs gave
% different results. The tags name every difference:
%   W002        gates below a gate that is not passed read passed
%               (implied), not held
%   NEW:journal an action wrote no journal line (intended new behaviour,
%               the design file's finding F6; not a regression)
%   DF02 ... DF23   the lines of the design file's section 6.10 (DF22: an
%               unreadable stage-1 cache stops the window with an error;
%               DF23: a commit does not copy the journal file)
%   DF24        (new on 2026-12-27, from the case builder; for the lead,
%               who keeps section 6.10) after a label save that leaves
%               the covers the same, today's window shows "Turn faces
%               outward" out of date; intended: only a change of the
%               covers does that (R8 as revised, ruling RL9)
%   DF25        (new on 2026-12-27, from the case builder; for the lead)
%               a working copy made by today's window holds no start
%               record, no record of what the flips rest on and no build
%               record, and making it writes no journal line; intended:
%               all four, at TR01 and for every fresh copy (D020, D023,
%               CG18, rulings RL6 and RL30). Such a copy is finding ON11
%   W027        an edit with an empty filter picks every face
%   NEW:...     anything else that is intended and not built today
%
% Source: the run of every pressable case through
% fcn_CarMesh3D_processCasePress on 2026-12-27, in Claude's work folder:
% scratch\AG1\AG1_seen_v2.csv and AG1_v2.log. (Earlier runs of the same
% night: AG1_seen.csv, AG1_seen_cold.csv, AG1_seen_warm.csv, and the P0b
% logs scratch\P0b_slice*.log.)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
notHeld = 'gates below a gate that is not passed read passed (implied), not held';
noLine = 'no journal line was written';
notSaid = 'the window still shows marks, and nothing says a file is damaged or names it';
seenList = {
    'TC-TR01-a', 'differs', {'W002', 'DF25'}, [notHeld '. DF25, not looked for in the run and read from the files today''s windows are known to write (the survey of section 6.8: no build record in any folder; the start record and the rested-on record are new with rulings CG18 and D023): the copy holds none of the three records, and no journal line was added']
    'TC-TR16-a', 'differs', {'DF24', 'W002'}, ['DF24: after the trim paint step 2 read out of date (it was the expected word until ruling RL9; now step 2 is expected to stay done). ' notHeld '. The edit, the states of gate 1 and step 3, and one journal line were as expected']
    'TC-TR02-b', 'differs', {'W002'}, [notHeld '. Gate 1 went from failed to stale, as expected']
    'TC-TR16-b', 'differs', {'DF21', 'W002', 'NEW:journal'},'DF21: with gate 1 passed the button "Mark lamps and glass" is disabled (Enable off), so the painter did not open and nothing was saved; so no label edit and no journal line. Also W002'
    'TC-TR02-d', 'differs', {'DF21', 'W002', 'NEW:journal'}, 'DF21: with gate 1 passed the button "Mark lamps and glass" is disabled (Enable off), so the painter did not open; gate 1 stayed passed; no label edit and no journal line. Also W002'
    'TC-TR02-e', 'differs', {'DF03', 'W002'}, 'DF03: "Name each lamp" opened the painter with gate 2 stale (closed with nothing saved; no file changed). Also W002'
    'TC-TR02-f', 'differs', {'W002'}, [notHeld '. Step 4''s painter opened, gate 1 went stale, one journal line: as expected']
    'TC-TR03-a', 'differs', {'DF18', 'W002'}, 'DF18: the painter, opened and saved with nothing painted, left a copy versions\vehicleMesh_<ID>_<time>.mat that counts as not committed (step 7 notDone). Also W002'
    'TC-TR03-b', 'differs', {'W002'}, [notHeld '. Nothing was written, as expected']
    'TC-TR04-a', 'differs', {'W002', 'NEW:journal'}, [notHeld '; ' noLine ' for the gate answer']
    'TC-TR04-b', 'differs', {'W002', 'NEW:journal'}, [notHeld '; ' noLine ' for the gate answer']
    'TC-TR04-c', 'differs', {'W002', 'NEW:journal'}, [notHeld ' (before the action only); ' noLine ' for the gate answer']
    'TC-TR05-a', 'differs', {'W002', 'NEW:journal'}, [notHeld '; ' noLine ' for the gate answer. Gate 2 read failed, as expected']
    'TC-TR06-a', 'differs', {'W002', 'NEW:journal'}, [notHeld '; ' noLine ' for the gate answer']
    'TC-TR06-b', 'differs', {'W002', 'NEW:journal'}, [notHeld '; ' noLine ' for the gate answer']
    'TC-TR07-a', 'differs', {'W002', 'NEW:journal'}, [notHeld '; ' noLine ' for the flips save']
    'TC-TR07-b', 'differs', {'W002', 'NEW:journal'}, [notHeld '; ' noLine ' for the flips save']
    'TC-TR07-c', 'differs', {'W002', 'NEW:journal'}, [notHeld '; ' noLine ' for the flips save']
    'TC-TR08-a', 'differs', {'DF16', 'W002'}, 'DF16: after the build gate 2 read stale (the build rewrote the stage-1 cache). The build took 217 s in the AG1 v2 run (274 s in the first AG1 run, 268 s in the P0b log: DF17), and the raw mesh''s bytes changed. One journal line, as expected. Also W002 before the action'
    'TC-TR09-a', 'differs', {'NEW:journal'}, [noLine ' for the lamp-functions save. The lamp file changed (lamp 1, LowBeam 1 to 0) and step 5 stayed done, as expected']
    'TC-TR09-b', 'differs', {'DF03', 'W002'}, 'DF03: Wire the lamps opened with gate 1 failed (closed with nothing saved). Also W002'
    'TC-TR10-a', 'startNotAsExpected', {'DF16'}, 'DF16: gate 2 was stale after the build, before the approval, and stayed so. The approval itself was saved with 7 rested-on rows and one journal line, and gate 6 read implied'
    'TC-TR10-b', 'differs', {'DF03', 'DF05', 'W002'}, 'DF03, DF05: the review opened and Approve was saved with gate 1 failed; the answers file and the journal changed. Also W002'
    'TC-TR11-a', 'startNotAsExpected', {'DF16', 'DF02', 'DF23'},'DF16: gate 2 was stale before the commit; DF02: the commit went through all the same. The journal: the fresh working copy has 35 lines where the old one had 36 (DF23: the commit does not copy the journal file, so the lines written in the working copy are lost; the library got one "committed" line)'
    'TC-TR11-b', 'differs', {'DF02', 'W002'}, 'DF02: the commit went through with gate 1 failed; the library''s answers file and journal changed. Also W002'
    'TC-TR11-c', 'differs', {'DF02', 'W002'}, 'DF02: with gate 2 stale and the build out of date, the commit started a build (221 s for both) and then committed: the library''s flips, mesh, answers, build record, journal and raw mesh changed. Also W002'
    'TC-TR12-a', 'differs', {'W002'}, notHeld
    'TC-TR14-a', 'differs', {'W002', 'DF25'}, [notHeld '. One set-aside folder, its 54 files unchanged, as expected. DF25, not looked for in the run (as TC-TR01-a): the fresh copy holds none of the three records and no journal line of the set-aside (ruling RL30 found that today''s set-aside writes none)']
    'TC-TR15-a', 'differs', {'W002'}, [notHeld '. Nothing was written, as expected']
    'TC-FT01-a', 'differs', {'DF15', 'W002'}, 'DF15: gate 2''s question opened and its Yes was saved while gate 1 was stale. Also W002'
    'TC-FT01-b', 'differs', {'DF15', 'W002'}, 'DF15: gate 2''s question opened and its Yes was saved while gate 1 was failed. Also W002'
    'TC-FT02-a', 'differs', {'W002'}, [notHeld '. The build was refused and nothing was written, as expected']
    'TC-FT02-b', 'differs', {'W002'}, [notHeld '. The build was refused and nothing was written, as expected']
    'TC-FT03-a', 'differs', {'W002'}, [notHeld '. Turn Faces Outward did not open and nothing was written, as expected']
    'TC-FT03-b', 'differs', {'W002'}, [notHeld '. Turn Faces Outward did not open and nothing was written, as expected']
    'TC-FT05-a', 'differs', {'DF10'}, ['DF10: ' notSaid '. The gate''s question did not open and nothing was written, as expected']
    'TC-ON01-a', 'differs', {'DF16'}, 'DF16: with the cache gone, gate 2 read stale and gate 1 kept its mark (the editors used the built mesh); intended since rulings RL23 and RL28: neither gate has a state'
    'TC-ON01-b', 'startNotAsExpected', {'DF16'}, 'DF16: gate 2 was stale before the put-back (the cache was gone); after it, the expected state'
    'TC-ON01-c', 'differs', {'DF22'}, 'DF22: with the stage-1 cache unreadable, reading the window''s marks stopped with the error "Unable to read file ... cache\stage1_mesh.mat" (fcn_CarMesh3D_faceDirectionsMesh line 80)'
    'TC-ON04-a', 'differs', {'W002'}, [notHeld '. Gate 1 read stale, as expected']
    'TC-ON05-a', 'differs', {'W027', 'DF08', 'DF24', 'W002'}, 'W027: every lamp vanished from the labels (step 5 out of date, steps 2 and 3 out of date); DF08: gate 1 read failed with a stale answer; nothing named the edit. Also W002. DF24: before the damage, after the trim paint, step 2 read out of date (the state before was judged as expected in the run, when out of date was the expected word; not run again since ruling RL9)'
    'TC-ON05-b', 'startNotAsExpected', {'W027', 'DF08', 'DF24', 'W002'}, 'W027, DF08: the state before the put-back was the damaged one (gate 1 failed, steps 2, 3 and 5 out of date); after it, the state expected until ruling RL9 but for W002: step 2 read out of date, which is now DF24'
    'TC-TR17-a', 'not run', {}, 'no such step exists in today''s windows (decision D037): nothing to press'
    'TC-TR17-b', 'not run', {}, 'no such step exists in today''s windows (decision D037): nothing to press'
    'TC-TR17-c', 'not run', {}, 'no such step exists in today''s windows (decision D037): nothing to press'
    'TC-ON06-a', 'differs', {'DF19', 'W002'}, 'DF19: unmatched flips not said: with 5 flips that match no face, step 2 still read "Face flips saved". Also W002'
    'TC-TR09-c', 'differs', {'W002'}, '(run as TC-ON07-a) gate 6 read passed (implied) below gate 5, which was not checked; step 5 out of date naming both lamps, as expected'
    'TC-TR09-d', 'differs', {'W002'}, '(run as TC-ON07-b) before the put-back gate 6 read passed (implied) below gate 5; after it, the expected state'
    'TC-ERR01-a', 'differs', {'DF10'}, 'DF10: the status said only "Changed since the last build: the parameters"; nothing said the file is missing'
    'TC-ERR01-b', 'differs', {'DF10'}, 'DF10, before the put-back only; after it, the expected state'
    'TC-ERR02-a', 'differs', {'DF10', 'W002'}, 'DF10: the build read out of date and gate 2 stale; nothing said the raw mesh is missing. Also W002'
    'TC-ERR03-a', 'differs', {'DF10'}, ['DF10: gates 1, 2 and 6 read not checked; ' notSaid]
    'TC-ERR03-b', 'differs', {'DF10'}, 'DF10, before the put-back only; after it, the expected state'
    'TC-ERR03-c', 'differs', {'DF10'}, ['DF10: gates 1 and 2 went to not checked and step 3 to out of date, while step 2 still read done ("Face flips saved"); ' notSaid]
    'TC-ERR03-d', 'differs', {'DF10'}, 'DF10, before the put-back only; after it, the expected state'
    'TC-ERR03-e', 'differs', {'DF10'}, ['DF10: step 3 still read done, step 4 not done; ' notSaid]
    'TC-ERR03-f', 'unstable', {'DF20', 'DF10'}, 'DF20: after the put-back step 6 read "Reviewed" in the first AG1 run and by replay, and "The mesh changed after the review" in the three runs from a saved state (cold, warm, v2). Also DF10 before the put-back'
    'TC-ERR03-g', 'differs', {'DF10'}, ['DF10: gates 1 and 2 read not checked, steps 2 and 3 out of date; ' notSaid]
    'TC-ERR03-h', 'differs', {'DF10'}, ['DF10: gates 1 and 2 read not checked, every step done; ' notSaid]
    'TC-ERR04-a', 'differs', {'DF10', 'W002'}, 'DF10: the answer for an unknown gate changed no mark and no text. Also W002'
    'TC-ERR05-a', 'differs', {'DF10', 'W002'}, 'DF10: step 2 still read "Face flips saved" with no faceFlips variable in the file. Also W002'
    'TC-ERR05-b', 'differs', {'DF10', 'W002'}, 'DF10: step 2 still read "Face flips saved" with the wrong fields in faceFlips. Also W002'
    'TC-ERR05-c', 'differs', {'DF10', 'W002'}, ['DF10: steps 2 and 3 read out of date; ' notSaid '. Also W002']
    'TC-ERR05-d', 'differs', {'DF10', 'W002'}, ['DF10: gates 1, 2 and 6 read not checked; ' notSaid '. Also W002']
    };
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% END OF EDIT HERE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% The list as a structure array. (struct() would spread a cell array over
% several entries, so each field is set by itself.)
numCases = size(caseList, 1);
cases = repmat(struct('ID', '', 'Row', '', 'Title', '', 'Start', {{}}, 'ExpectedBefore', [], 'Action', '', 'Expected', [], ...
    'Source', '', 'FlagPressable', false, 'SeenToday', '', 'SeenTags', {{}}, 'SeenNote', ''), numCases, 1);
for ithCase = 1:numCases
    cases(ithCase).ID = caseList{ithCase, 1};
    idParts = strsplit(caseList{ithCase, 1}, '-');   % ('TC', the row, the letter)
    cases(ithCase).Row = idParts{2};
    cases(ithCase).Title = caseList{ithCase, 2};
    cases(ithCase).Start = caseList{ithCase, 3};
    cases(ithCase).ExpectedBefore = fcn_INTERNAL_state(caseList{ithCase, 4});
    cases(ithCase).Action = caseList{ithCase, 5};
    cases(ithCase).Expected = caseList{ithCase, 6};
    cases(ithCase).Source = caseList{ithCase, 7};
    cases(ithCase).FlagPressable = caseList{ithCase, 8};
    cases(ithCase).SeenToday = 'not run';
    cases(ithCase).SeenTags = {};
    cases(ithCase).SeenNote = '';
    ithSeen = find(strcmp(seenList(:,1), cases(ithCase).ID), 1);
    if ~isempty(ithSeen)
        cases(ithCase).SeenToday = seenList{ithSeen, 2};
        cases(ithCase).SeenTags = seenList{ithSeen, 3};
        cases(ithCase).SeenNote = seenList{ithSeen, 4};
    end
end
% (a line of what was seen for a case that is not in the list is a typing slip)
strayLines = setdiff(seenList(:,1), caseList(:,1));
if ~isempty(strayLines)
    error('CarMesh3D:badCase', 'What was seen is listed for cases that do not exist: %s', strjoin(strayLines, ', '));
end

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
    % (no plot: the coverage count, as text)
    caseRows = {cases.Row};
    fprintf(1, 'Process cases: %d rows, %d cases (%d pressable in today''s windows)\n', ...
        numel(rows), numCases, nnz([cases.FlagPressable]));
    for ithRow = 1:numel(rows)
        ofRow = cases(strcmp(caseRows, rows(ithRow).ID));
        fprintf(1, '  %-6s %2d case(s), %2d run   %s\n', rows(ithRow).ID, numel(ofRow), ...
            nnz(~strcmp({ofRow.SeenToday}, 'not run')), rows(ithRow).Description);
    end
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

%% fcn_INTERNAL_state
function state = fcn_INTERNAL_state(stateList)
% A state as a structure, from {gates, steps}, {gates, steps, class,
% finding} or {gates, steps, class, finding, notice}; the class is
% 'nominal' when it is not given, and there is no notice
state = struct('Gates', stateList(1), 'Steps', stateList(2), 'Class', 'nominal', 'Finding', '', 'Notice', '');
if numel(stateList) > 2
    state.Class = stateList{3};
    state.Finding = stateList{4};
end
if numel(stateList) > 4
    state.Notice = stateList{5};
end
end % Ends fcn_INTERNAL_state

%% fcn_INTERNAL_expect
function expected = fcn_INTERNAL_expect(stateList, varargin)
% One case's expected result after its action: a state, then Name, value
% pairs. What is not named is: not refused; no file named; the journal
% not fixed; no set-aside count; no finding file; nothing kept in
% versions\. 'Journal' is put into FilesChange or FilesKeep from
% JournalLines, so that the two cannot disagree.
state = fcn_INTERNAL_state(stateList);
expected = struct('FlagRefused', false, 'Gates', {state.Gates}, 'Steps', {state.Steps}, ...
    'Class', state.Class, 'Finding', state.Finding, 'Notice', state.Notice, 'FindingFile', '', 'FilesExist', {{}}, ...
    'FilesChange', {{}}, 'FilesKeep', {{}}, 'LibraryChange', {{}}, 'LibraryKeep', {{}}, 'JournalLines', NaN, ...
    'NumSetAside', NaN, 'FlagSetAsideUnchanged', false, 'FlagApprovalRestedOn', false, 'KeptInVersions', {{}});
for ithPair = 1:2:numel(varargin)
    if ~isfield(expected, varargin{ithPair})
        error('CarMesh3D:badCase', 'An expected result has no part named %s.', varargin{ithPair});
    end
    expected.(varargin{ithPair}) = varargin{ithPair + 1};
end
expected.FilesChange = setdiff(expected.FilesChange, {'Journal'}, 'stable');
expected.FilesKeep = setdiff(expected.FilesKeep, {'Journal'}, 'stable');
if isequal(expected.JournalLines, 1)
    expected.FilesChange{end+1} = 'Journal';
elseif isequal(expected.JournalLines, 0)
    expected.FilesKeep{end+1} = 'Journal';
end
end % Ends fcn_INTERNAL_expect
