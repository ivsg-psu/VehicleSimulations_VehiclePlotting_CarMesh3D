function [cases, rows] = fcn_CarMesh3D_processCases(options)
% fcn_CarMesh3D_processCases
% The catalogue of process test cases: one list, in one place, of what
% each allowed transition, each forbidden attempt, each repair and each
% kind of damaged folder must give. It is the "net 2" of the design file
% Documents/Documentation_CarMesh3D_processStructure.md (section 11.2).
%
% Every expected result here is read from that design file: the
% transitions table (6.9, the column "Intended"), the repair table and the
% error list (6.8), and the rules R1 to R8 (6.4). None is copied from what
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
%                why). The text 'none' in place of the cell: no gate has
%                a state (a folder classed error)
%
%                Steps: 1x7 cell, likewise for each step ('cannotStart',
%                'notDone', 'done', 'outOfDate'), or 'none'
%
%                Class: 'nominal', 'offNominal' or 'error' (section 6.8)
%
%                Finding: for 'offNominal', the repair table's row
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
%                Gates, Steps, Class, Finding: as in ExpectedBefore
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

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processCases
%   % * Add a "first build" row and case once the design file says how a
%   %   % new vehicle starts (its section 6.10, DF07)
%   % * State gate 6 where it is left '' today, once P3 reads the
%   %   % fingerprints an approval rested on (see the note at the states)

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
% FT), of its repair table (6.8: ON; ON03 was withdrawn there), or one of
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
    'ON07', 'repair',     'lamp functions name a unit the labels no longer give, or miss one'
    'ON08', 'repair',     'the library copy changed after the working copy was made'
    'ON09', 'repair',     'files of an interrupted save or build'
    'ON10', 'repair',     'the vehicle''s script does not replay saved flips'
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
%   Step 2 is done while its flips file is saved and the labels have not
%   changed since (with no record of what the flips were saved against,
%   nothing shows a change, so a saved file is "done": 6.3); it is out of
%   date after a label save. Step 3 is done by the one fallback while
%   there is no build record (section 6.8, the survey: nominal) and no
%   input has changed in the working copy; out of date after a label or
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
%   on still match (TR10; section 6.10, DF05). Whether the library Fit's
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
labelsFresh   = {{S,H,H,H,H,H},       {D,O,O,D,D,'',U}};  % a label save with gate 1 stale (before or after)
labelsKept    = {{P,'',H,H,H,H},      {D,O,O,D,D,'',U}};  % a label save that leaves gate 1 passed
libraryNewer  = {{'','','','','',''}, {'','','','','','',D}};    % ON08: "nothing to commit" on the library's copy; the rest is not fixed by the Start
errorState    = {'none', 'none', 'error', ''};            % a folder classed error: no step or gate has a state (6.8)

toGateTwo = {'gate1Yes', 'gate2Yes'};
toBuild = {'gate1Yes', 'flips:1:20', 'gate2Yes'};
caseList = cell(0, 8);

% --- TR01: make a working copy
caseList(end+1,:) = {'TC-TR01-a', 'opening the main window makes a working copy equal to the library''s', ...
    {}, noState, 'open', ...
    fcn_INTERNAL_expect(fresh, 'LibraryKeep', allFiles), ...
    'TR01; R2 (gate 1''s saved answer rests on other fingerprints); R7', true};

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
    fcn_INTERNAL_expect(labelsFresh, 'FilesChange', {'Labels'}, 'FilesKeep', allButLabels, 'LibraryKeep', allFiles, 'JournalLines', 1), ...
    'TR16; D015 (the first step''s editor is always allowed); R8; R9 (trim is not a cover: gate 1 is not touched and stays stale)', true};
caseList(end+1,:) = {'TC-TR02-b', 'Mark lamps and glass: a body face painted as glass, gate 1 failed: it goes stale', ...
    {'gate1No'}, gateOneNo, 'paintFix1:glass:500', ...
    fcn_INTERNAL_expect(labelsFresh, 'FilesChange', {'Labels'}, 'FilesKeep', allButLabels, 'LibraryKeep', allFiles, 'JournalLines', 1), ...
    'TR02 (gate 1 passed or failed to stale); R2; R8', true};
caseList(end+1,:) = {'TC-TR16-b', 'Mark lamps and glass after gate 1 passed (going back): a body face painted as trim, gate 1 stays passed', ...
    {'gate1Yes'}, gateOneYes, 'paintFix1:trim:300', ...
    fcn_INTERNAL_expect(labelsKept, 'FilesChange', {'Labels'}, 'FilesKeep', allButLabels, 'LibraryKeep', allFiles, 'JournalLines', 1), ...
    'TR16; D015 (going back to an earlier step is always possible); R1 and R9 (the covers, which gate 1''s answer rests on, did not change); R8', true};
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
    'LibraryChange', {'Flips', 'Mesh', 'Answers', 'BuildRecord', 'Journal'}, 'LibraryKeep', {'Labels', 'Lamps'}, 'JournalLines', 1), ...
    'TR11 (Q150 A): one journal line; the fresh working copy''s facts equal the library''s', true};
caseList(end+1,:) = {'TC-TR11-b', 'Save to the library asked for while gate 1 is failed', ...
    {'gate1No'}, gateOneNo, 'commit', ...
    fcn_INTERNAL_expect(gateOneNo, 'FlagRefused', true, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'TR11 (allowed when all six gates are passed or implied: Q150 A); R5', true};
caseList(end+1,:) = {'TC-TR11-c', 'Save to the library asked for while gate 2 is stale and the build is out of date: no build may start', ...
    {'gate1Yes', 'flips:1:20'}, flipsSaved, 'commit', ...
    fcn_INTERNAL_expect(flipsSaved, 'FlagRefused', true, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0), ...
    'TR11 (Q150 A); TR08 and FT02 (a build needs gate 2 passed); R5', true};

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
    {'gate1Yes', 'outsideEdit:Flips'}, {flipsSaved{1}, flipsSaved{2}, 'offNominal', 'ON02'}, 'repair:ON02', ...
    fcn_INTERNAL_expect(flipsSaved, 'FilesKeep', {'Labels', 'Flips', 'Lamps', 'Mesh', 'Answers', 'BuildRecord'}, 'LibraryKeep', allFiles, 'JournalLines', 1), ...
    'TR13; ON02 (does not ask: nothing a person made is touched); section 6.8, repair rules 1 and 5', false};
caseList(end+1,:) = {'TC-TR13-c', 'the repair of a label edit with an empty filter: the edit removed', ...
    {'paintFix1:trim:300', 'damage:emptyFilter'}, {fresh{1}, {D,D,D,D,D,'',U}, 'offNominal', 'ON05'}, 'repair:ON05', ...
    fcn_INTERNAL_expect({fresh{1}, {D,D,D,D,D,'',U}}, 'FilesChange', {'Labels'}, 'FilesKeep', allButLabels, 'LibraryKeep', allFiles, 'JournalLines', 1, ...
    'KeptInVersions', {'Labels'}), ...
    'TR13; ON05 (asks; next to: the state without that edit); section 6.8, repair rules 1, 3 and 5', false};
caseList(end+1,:) = {'TC-TR13-d', 'the repair of lamp functions that name a lamp the labels do not give: wired again and saved', ...
    [toGateTwo, {'damage:lampRename'}], {{P,P,I,I,N,H}, {D,D,D,D,O,D,U}, 'offNominal', 'ON07'}, 'repair:ON07', ...
    fcn_INTERNAL_expect(bothGates, 'FilesChange', {'Lamps'}, 'FilesKeep', {'Labels', 'Flips', 'Mesh', 'Answers', 'BuildRecord'}, ...
    'LibraryKeep', allFiles, 'JournalLines', 1, 'KeptInVersions', {'Lamps'}), ...
    'TR13; ON07 (asks); section 6.8, repair rules 1, 3 and 5; TR09', false};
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
    fcn_INTERNAL_expect(fresh, 'FilesChange', {'Flips', 'Answers'}, 'LibraryKeep', allFiles, 'NumSetAside', 1, 'FlagSetAsideUnchanged', true), ...
    'TR14 (the folder renamed, every file inside it unchanged; a fresh working copy: TR01)', true};
caseList(end+1,:) = {'TC-TR15-a', 'closed and opened again: the changed working copy is resumed', ...
    {'gate1Yes', 'flips:1:10'}, flipsSaved, 'reopen', ...
    fcn_INTERNAL_expect(flipsSaved, 'FilesKeep', allFiles, 'LibraryKeep', allFiles, 'JournalLines', 0, 'NumSetAside', 0), ...
    'TR15 (must change: nothing)', true};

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
caseList(end+1,:) = {'TC-ON01-a', 'the stage-1 cache taken away: the same state, the editors using the built mesh', ...
    toGateTwo, bothGates, 'damage:remove:Stage1', ...
    fcn_INTERNAL_expect(bothGates, 'Class', 'offNominal', 'Finding', 'ON01', 'FindingFile', 'Stage1'), ...
    'ON01 (next to: the same state)', true};
caseList(end+1,:) = {'TC-ON01-b', 'the stage-1 cache put back', ...
    [toGateTwo, {'damage:remove:Stage1'}], {bothGates{1}, bothGates{2}, 'offNominal', 'ON01'}, 'putBack', ...
    fcn_INTERNAL_expect(bothGates), ...
    'section 6.8 (nominal); R8 (no rule uses a file time)', true};
caseList(end+1,:) = {'TC-ON01-c', 'the stage-1 cache unreadable: the same state, the editors using the built mesh', ...
    toGateTwo, bothGates, 'damage:garbage:Stage1', ...
    fcn_INTERNAL_expect(bothGates, 'Class', 'offNominal', 'Finding', 'ON01', 'FindingFile', 'Stage1'), ...
    'ON01 (missing or unreadable; next to: the same state)', true};

% --- ON02: a file changed by other means
caseList(end+1,:) = {'TC-ON02-a', 'the flips file changed by other means, with no journal line', ...
    {'gate1Yes'}, gateOneYes, 'outsideEdit:Flips', ...
    fcn_INTERNAL_expect(flipsSaved, 'Class', 'offNominal', 'Finding', 'ON02', 'FindingFile', 'Flips'), ...
    'ON02; section 6.9, last paragraph (the state follows the fingerprints as in TR07)', false};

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
    {'paintFix1:trim:300'}, labelsFresh, 'damage:emptyFilter', ...
    fcn_INTERNAL_expect({fresh{1}, {D,D,D,D,D,'',U}}, 'Class', 'offNominal', 'Finding', 'ON05', 'FindingFile', 'Labels'), ...
    'ON05 (next to: the state without that edit); R7', true};
caseList(end+1,:) = {'TC-ON05-b', 'the label edits put back', ...
    {'paintFix1:trim:300', 'damage:emptyFilter'}, {fresh{1}, {D,D,D,D,D,'',U}, 'offNominal', 'ON05'}, 'putBack', ...
    fcn_INTERNAL_expect(labelsFresh), ...
    'section 6.8 (nominal); TR02; R8', true};

% --- ON06: flips that match no face
caseList(end+1,:) = {'TC-ON06-a', 'five saved flips that match no face of the mesh', ...
    {'gate1Yes'}, gateOneYes, 'damage:flipsNoMatch', ...
    fcn_INTERNAL_expect({{P,'',H,H,H,H}, {D,O,O,D,D,'',U}}, 'Class', 'offNominal', 'Finding', 'ON06', 'FindingFile', 'Flips'), ...
    'ON06 (next to: Turn faces outward out of date); R4 (gate 2 is not worked out); R7; R8 (step 3: the flips changed)', true};

% --- ON07: the lamp file and the labels disagree
caseList(end+1,:) = {'TC-ON07-a', 'the lamp file names a lamp the labels do not give', ...
    toGateTwo, bothGates, 'damage:lampRename', ...
    fcn_INTERNAL_expect({{P,P,I,I,N,H}, {D,D,D,D,O,D,U}}, 'Class', 'offNominal', 'Finding', 'ON07', 'FindingFile', 'Lamps'), ...
    'ON07 (next to: Wire the lamps out of date); R3 (gate 5 is implied only while step 5 is done); R7', true};
caseList(end+1,:) = {'TC-ON07-b', 'the lamp file put back', ...
    [toGateTwo, {'damage:lampRename'}], {{P,P,I,I,N,H}, {D,D,D,D,O,D,U}, 'offNominal', 'ON07'}, 'putBack', ...
    fcn_INTERNAL_expect(bothGates), ...
    'section 6.8 (nominal); R3; R8', true};

% --- ON08 to ON10: nothing to press in today's windows.
% (ON08: the repair table puts the folder next to "nothing to commit" on
% the library's copy. So step 7 is done; the gates and the other steps
% are those of the library copy as it was changed, which the Start does
% not fix (the token does not say what was changed there): they are ''.)
caseList(end+1,:) = {'TC-ON08-a', 'the library copy changed after the working copy was made', ...
    {'gate1Yes', 'flips:1:10'}, flipsSaved, 'damage:libraryChanged', ...
    fcn_INTERNAL_expect(libraryNewer, 'Class', 'offNominal', 'Finding', 'ON08'), ...
    'ON08 (next to: "nothing to commit" on the library''s copy)', false};
% (ON09: the state is the one the whole files give, which the Start fixes)
caseList(end+1,:) = {'TC-ON09-a', 'the files of an interrupted build', ...
    toBuild, flipsChecked, 'damage:partBuilt', ...
    fcn_INTERNAL_expect(flipsChecked, 'Class', 'offNominal', 'Finding', 'ON09'), ...
    'ON09 (next to: the state the whole files give)', false};
caseList(end+1,:) = {'TC-ON10-a', 'the script does not replay saved flips, and a flips file exists', ...
    {'gate1Yes'}, gateOneYes, 'damage:scriptNoFlips', ...
    fcn_INTERNAL_expect({{P,'',H,H,H,H}, {D,'cannotStart','',D,D,'',U}}, 'Class', 'offNominal', 'Finding', 'ON10'), ...
    'ON10 (next to: Turn faces outward cannot start); R4; R7 (step 3: the rules do not say whether a build is out of date when step 2 cannot start)', false};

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
    'TC-TR01-a', 'differs', {'W002'}, notHeld
    'TC-TR16-a', 'differs', {'W002'}, [notHeld '. The edit, the states of gate 1 and steps 2 and 3, and one journal line were as expected']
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
    'TC-TR14-a', 'differs', {'W002'}, [notHeld '. One set-aside folder, its 54 files unchanged, as expected']
    'TC-TR15-a', 'differs', {'W002'}, [notHeld '. Nothing was written, as expected']
    'TC-FT01-a', 'differs', {'DF15', 'W002'}, 'DF15: gate 2''s question opened and its Yes was saved while gate 1 was stale. Also W002'
    'TC-FT01-b', 'differs', {'DF15', 'W002'}, 'DF15: gate 2''s question opened and its Yes was saved while gate 1 was failed. Also W002'
    'TC-FT02-a', 'differs', {'W002'}, [notHeld '. The build was refused and nothing was written, as expected']
    'TC-FT02-b', 'differs', {'W002'}, [notHeld '. The build was refused and nothing was written, as expected']
    'TC-FT03-a', 'differs', {'W002'}, [notHeld '. Turn Faces Outward did not open and nothing was written, as expected']
    'TC-FT03-b', 'differs', {'W002'}, [notHeld '. Turn Faces Outward did not open and nothing was written, as expected']
    'TC-FT05-a', 'differs', {'DF10'}, ['DF10: ' notSaid '. The gate''s question did not open and nothing was written, as expected']
    'TC-ON01-a', 'differs', {'DF16'}, 'DF16: with the cache gone, gate 2 read stale'
    'TC-ON01-b', 'startNotAsExpected', {'DF16'}, 'DF16: gate 2 was stale before the put-back (the cache was gone); after it, the expected state'
    'TC-ON01-c', 'differs', {'DF22'}, 'DF22: with the stage-1 cache unreadable, reading the window''s marks stopped with the error "Unable to read file ... cache\stage1_mesh.mat" (fcn_CarMesh3D_faceDirectionsMesh line 80)'
    'TC-ON04-a', 'differs', {'W002'}, [notHeld '. Gate 1 read stale, as expected']
    'TC-ON05-a', 'differs', {'W027', 'DF08', 'W002'}, 'W027: every lamp vanished from the labels (step 5 out of date, steps 2 and 3 out of date); DF08: gate 1 read failed with a stale answer; nothing named the edit. Also W002'
    'TC-ON05-b', 'startNotAsExpected', {'W027', 'DF08', 'W002'}, 'W027, DF08: the state before the put-back was the damaged one (gate 1 failed, steps 2, 3 and 5 out of date); after it, the expected state but for W002'
    'TC-ON06-a', 'differs', {'DF19', 'W002'}, 'DF19: unmatched flips not said: with 5 flips that match no face, step 2 still read "Face flips saved". Also W002'
    'TC-ON07-a', 'differs', {'W002'}, 'gate 6 read passed (implied) below gate 5, which was not checked; step 5 out of date naming both lamps, as expected'
    'TC-ON07-b', 'differs', {'W002'}, 'before the put-back gate 6 read passed (implied) below gate 5; after it, the expected state'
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
% A state as a structure, from {gates, steps} or {gates, steps, class,
% finding}; the class is 'nominal' when it is not given
state = struct('Gates', stateList(1), 'Steps', stateList(2), 'Class', 'nominal', 'Finding', '');
if numel(stateList) > 2
    state.Class = stateList{3};
    state.Finding = stateList{4};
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
    'Class', state.Class, 'Finding', state.Finding, 'FindingFile', '', ...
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
