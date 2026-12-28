function reportText = fcn_CarMesh3D_processReport(folderOrState, options)
% fcn_CarMesh3D_processReport
% The report of the process state of one vehicle folder, as text: what
% needs attention, every step and gate of the ladder with its state and
% its reason, where the person is and what comes next, and what is not
% known. It is section 6.6 of the process design
% (Documents/Documentation_CarMesh3D_processStructure.md), and the
% "recovery interface as text" of its section 6.8. With no output asked
% for, the text is printed in the command window.
%
% THE REPORT DECIDES NOTHING. Every state word, class, reason, "open",
% "held", "you are here" and "next" in it is printed as
% fcn_CarMesh3D_processDecide gives it; every finding as
% fcn_CarMesh3D_processClassify gives it; every notice as
% fcn_CarMesh3D_processHealth gives it. Where one of them does not give
% something, the report prints what there is and does not work it out
% (see WHAT THE REPORT CANNOT SHOW). No rule of the process is here: a
% rule belongs in decide.
%
% GIVEN A FOLDER, it calls, in this order, with the tables of
% fcn_CarMesh3D_processSteps handed to each as Tables= (ruling CG4):
%       fcn_CarMesh3D_processGather    (the facts, at depth 'full')
%       fcn_CarMesh3D_processClassify  (the class and the findings)
%       fcn_CarMesh3D_processDecide    (the state)
%       fcn_CarMesh3D_processHealth    (the notices; decision D022)
% and, for the "may run now" lines, fcn_CarMesh3D_processAllowed, which
% is given the state and the tables and reads no file.
% FACTS THAT WERE NOT STEADY (ruling RL46): when a watched file changed
% while the facts were gathered (facts.FlagSteady is false), classify
% and decide refuse them. The report gathers once more; if the facts are
% still not steady it says so plainly in its first line and prints the
% file view only, with no state.
% It reads files only through the first and the last of these. It writes
% nothing, opens no window, uses no file time, and keeps nothing between
% calls: the same folder gives the same text (with FlagEvidence, the
% seconds differ).
%
% GIVEN A STATE (the structure fcn_CarMesh3D_processDecide returns), it
% gives the same text from the state alone and reads no file. Two parts
% then differ from the folder's report, and say so: the first line (a
% state does not say which folder it is of), and the notices (the
% journal was not read).
%
% THE TEXT, in order:
%   1. One line: the folder (or that a state was given).
%   2. "Kind of folder" and "Class", as the state holds them.
%   3. "Needs attention": the FINDINGS (from classify: what the folder's
%      files show; they are part of the state), each with its text, its
%      evidence, its repair and the steps it touches; then the NOTICES
%      (from the folder-health check, which reads the journal; they are
%      not part of the state and change nothing in it), in the same form.
%      The two are kept apart, each line saying which it is. The block is
%      always there; a part with nothing in it says "none". After the
%      notices, one line says which files the health check could NOT
%      compare with the journal and why (and one line when the folder
%      has no journal, or one that cannot be read), so that "none" is
%      never read as "all is well". Last in this part, given a folder:
%      one line when gather's facts say the stage-1 mesh was made from
%      other inputs than the folder holds now (facts.Stage1Cache): the
%      stage-1 mesh was made before the named inputs changed; gates 1
%      and 2 are judged on it as it is; a build that runs writes the
%      record of what it was made from again. (Not "the next build makes
%      it again": a build that changes nothing, row TR20, and a build
%      refused because its inputs changed while it ran, write no record,
%      and the line then stays.)
%      Like a notice, it is not part of the state and changes nothing in
%      it; it is no notice of the health check and has no code and no
%      repair. (Provisional: the lead's default A for open question
%      Q180, until Sean answers.) A report given a state cannot print it:
%      a state does not hold that fact.
%   4. "The ladder": step 0 (the import), then steps 1 to 7, each
%      followed by its gate (gates 1 to 6): the state word; for a step
%      "open on the ladder" or "not open on the ladder" (decide's
%      FlagOpen, which is the ladder alone: RR6, ruling RL50); for a
%      held gate "held by gate n"; and on the next line the Reason,
%      exactly as decide gives it. A step or gate with no state says
%      "(no state)"; its Reason says why.
%      WHETHER AN ACTION MAY RUN IS NOT THE LADDER'S WORD. It is printed
%      apart, on lines that start "may run now:", one for each action
%      the table of transitions gives the step (and for the answering
%      of each gate), with the answer and the reason of
%      fcn_CarMesh3D_processAllowed, which alone says so. A window draws
%      the ladder from the first and enables a button from the second;
%      the report shows both. The same for each repair: "the repair may
%      run now:". These lines are printed only for a state that says it
%      was made with the tables at hand (state.TablesVersion).
%   5. "You are here", the next thing to do, and "n of 6 checks passed".
%   6. "Not known": state.NotKnown, the facts a rule needed and that are
%      not known (ruling RL28), so that a missing fact is never silent.
%   With FlagEvidence true, lines are ADDED and none is taken away: each
%   step's and gate's Evidence; the flags of the state; and, given a
%   folder, a last block "From the folder": the file view (below), what
%   gather could not work out and why, and the seconds gather spent on
%   each group of facts (design file 6.7, item 1: measure first).
%
% DEPTH 'quick' (ruling RL16). No state exists at that depth: decide and
% classify refuse facts gathered without the meshes. So the report is
% then ONLY the file view, under a first line that says so: which files
% are there and can be read, the fingerprints, the records and the saved
% answers, and what was not worked out. No state word is printed, and
% the folder-health check is not run.
%
% A SET-ASIDE COPY (the state's Kind is 'setAside', ruling CG17) has no
% process state: the report says so, with the reason decide gives, shows
% no ladder, and reads no file of the folder.
%
% WHAT THE REPORT CANNOT SHOW, because the functions below it do not
% give it (each is a point for the lead of the build, not worked around
% here):
%   - Which folder a state is of: the state has no ID and no folder.
%   - Which gate keeps a step from being open on the ladder ("locked by
%     gate n"): the state has FlagOpen and no such number. The step's
%     Reason says it in words; working the number out here would be a
%     rule of the process.
%   - "The exact call that would repair it" (section 6.8): the repairs
%     are actions of layer 4, which is not built. The repair is printed
%     in the repair table's words.
%   - Why a fact of state.NotKnown is not known: the state lists the
%     facts; the reason is in the Reason of each step or gate that needed
%     it, and (given a folder, with FlagEvidence) in gather's own list.
%   - "n file(s) not committed" on the first line, as in the sketch of
%     section 6.6: the state does not hold the list. It is in the file
%     view (facts.Commit).
%   - The seconds per fact: gather times groups of facts, not each fact.
%   - A quick state report from memos (section 6.7, items 4 to 8): no
%     memo is built, and 'quick' gives no state.
%
% FORMAT:
%
%       reportText = fcn_CarMesh3D_processReport(folderOrState, (LibraryFolder=libraryFolder), (WorkingFolder=workingFolder), ...
%           (Depth=depth), (FlagEvidence=flagEvidence), (FigNum=figNum))
%
% INPUTS:
%
%      folderOrState: a vehicle's folder (text): its own, a working copy
%      or a demo copy; or a state, the structure
%      fcn_CarMesh3D_processDecide returns.
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      LibraryFolder: given a working copy: the folder of the library's
%      copy of this vehicle. Handed to gather. '' (default): the library
%      is not looked at, and what needs it is "not known". Not used when
%      a state is given.
%
%      WorkingFolder: given the library's copy: where this vehicle's
%      working copy is or would be. Handed to gather. '' (default):
%      whether a working copy exists is "not known". Not used when a
%      state is given.
%
%      Depth: 'full' (default): the state. 'quick': the file view only
%      (see above). Not used when a state is given.
%
%      FlagEvidence: true to add the evidence (see above). Default false.
%
%      FigNum: not used (nothing is drawn); -1 for fast mode (the classes
%      of the inputs are not checked; the depth is checked in every
%      mode).
%
% OUTPUTS:
%
%      reportText: the report: one row of text, its lines joined by
%      newline characters (no newline after the last line). With no
%      output asked for, it is printed and nothing is returned.
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_processSteps, fcn_CarMesh3D_processGather,
%      fcn_CarMesh3D_processClassify, fcn_CarMesh3D_processDecide,
%      fcn_CarMesh3D_processAllowed, fcn_CarMesh3D_processHealth
%
% EXAMPLES:
%
%       fcn_CarMesh3D_processReport(demoFiles.Folder);
%       reportText = fcn_CarMesh3D_processReport(workFolder, LibraryFolder=vehicleFolder, FlagEvidence=true);
%       reportText = fcn_CarMesh3D_processReport(state);
%
%       See the script: script_test_fcn_CarMesh3D_processReport.m
%       for a full test suite.
%
% This function was written on 2026_12_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processReport
%   % * First write (drafted with Claude): the report of the process
%   %   % design's sections 6.6 and 6.8, with the rulings CG4, CG17, RL16,
%   %   % RL25, RL28 and RL29 of its section 11.9
%   % * The notices' part says which files could not be compared with
%   %   % the journal (drafted with Claude; the lead's ruling of the day)
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processReport
%   % * After the rulings RL40 to RL54 (drafted with Claude): a step is
%   %   % "open on the ladder" or not (RR6); "may run now" lines from
%   %   % fcn_CarMesh3D_processAllowed, for each step's actions, each
%   %   % gate's answering and each repair (RL50); facts that are not
%   %   % steady are gathered once more, then the file view only (RL46)
%   % * One line in the notices' part when the stage-1 mesh was made
%   %   % before some of its inputs changed (facts.Stage1Cache), and that
%   %   % fact in the file view (drafted with Claude; provisional, the
%   %   % lead's default A for open question Q180)
%   % * That line's ending says what is true on every path: a build that
%   %   % runs writes the record again (drafted with Claude; the
%   %   % reviewer's finding DF3)

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processReport
%   % * The exact call of each repair, once the actions exist (P4)
%   % * The first line for a state, once a state says which folder it is
%   %   % of (see WHAT THE REPORT CANNOT SHOW)
%   % * The wording is for Sean to read when the main window shows the
%   %   % same block (P5)
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processReport
%   % * The stage-1 line is provisional until Sean answers open question
%   %   % Q180

arguments
    folderOrState
    options.LibraryFolder = ''     % The library's copy of this vehicle; '' for none
    options.WorkingFolder = ''     % Where this vehicle's working copy is or would be; '' for none
    options.Depth = 'full'         % 'full' (the state) or 'quick' (the file view only)
    options.FlagEvidence = false   % true: the evidence is added
    options.FigNum = []            % Not used; -1 for fast mode
end

%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if the FigNum option is given
% a value of -1, which is not a valid figure number.
flag_max_speed = 0; % The default. This runs code with all error checking
if isequal(options.FigNum,-1)
    flag_do_debug = 0; % Flag to print on entry and exit, for debugging
    flag_check_inputs = 0; % Flag to perform input checking
    flag_max_speed = 1;
else
    % Check to see if we are externally setting debug mode to be "on"
    flag_do_debug = 0; % Flag to print on entry and exit, for debugging
    flag_check_inputs = 1; % Flag to perform input checking
    MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS = getenv("MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS");
    MATLABFLAG_CARMESH3D_FLAG_DO_DEBUG = getenv("MATLABFLAG_CARMESH3D_FLAG_DO_DEBUG");
    if ~isempty(MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS) && ~isempty(MATLABFLAG_CARMESH3D_FLAG_DO_DEBUG)
        flag_do_debug = str2double(MATLABFLAG_CARMESH3D_FLAG_DO_DEBUG);
        flag_check_inputs  = str2double(MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS);
    end
end

if flag_do_debug % If debugging is on, print on entry/exit to the function
    st = dbstack; %#ok<*UNRCH>
    fprintf(1,'STARTING function: %s, in file: %s\n',st(1).name,st(1).file);
end

%% check input arguments?

% EDIT HERE: the names of the depths
depthNames = {'full', 'quick'};
% End of EDIT HERE

flagGivenState = isstruct(folderOrState);
if 0==flag_max_speed
    if flag_check_inputs
        % Check the first input: a folder (text) or a state (a structure
        % with the steps and the gates)
        if flagGivenState
            if ~(isscalar(folderOrState) && all(isfield(folderOrState, {'Steps', 'Gates'})))
                error('CarMesh3D:badInput', 'A state must be the one structure fcn_CarMesh3D_processDecide returns (with Steps and Gates).');
            end
        elseif ~(ischar(folderOrState) || (isstring(folderOrState) && isscalar(folderOrState)))
            error('CarMesh3D:badInput', 'The first input must be a vehicle''s folder (text) or a state (a structure).');
        end
        % Check the text options
        for name = {'LibraryFolder', 'WorkingFolder', 'Depth'}
            value = options.(name{1});
            if ~(ischar(value) || (isstring(value) && isscalar(value)))
                error('CarMesh3D:badInput', '%s must be text.', name{1});
            end
        end
        % Check the FlagEvidence input
        if ~(isscalar(options.FlagEvidence) && (islogical(options.FlagEvidence) || isnumeric(options.FlagEvidence)))
            error('CarMesh3D:badInput', 'FlagEvidence must be true or false.');
        end
    end
end
% (checked in every mode: a depth that is not known has no report)
depth = char(options.Depth);
if ~any(strcmp(depth, depthNames))
    error('CarMesh3D:badInput', 'Depth must be one of: %s. It was: %s', strjoin(depthNames, ', '), depth);
end
flagEvidence = isequal(logical(options.FlagEvidence), true);

%% Main code starts here

% The tables: handed to classify and decide, and read here only for the
% order of the ladder (which gate follows which step)
tables = fcn_CarMesh3D_processSteps(FigNum=-1);

if flagGivenState
    % A state was given: the text comes from it alone; no file is read
    state = folderOrState;
    firstLine = 'Process report of a state that was given. (A state does not say which folder it is of. No file was read.)';
    noticeLines = {'    not looked for: this report was given a state, not a folder, so the journal was not read'};
    reportLines = fcn_INTERNAL_stateLines(state, tables, firstLine, noticeLines, flagEvidence);
else
    folder = char(folderOrState);
    if strcmp(depth, 'quick')
        % The file view only: no state exists at this depth (RL16)
        facts = fcn_CarMesh3D_processGather(folder, LibraryFolder=options.LibraryFolder, WorkingFolder=options.WorkingFolder, Depth='quick');
        reportLines = [{['No state is worked out at depth ''quick'': no mesh is loaded and no gate check is run, so no step or gate is given a ' ...
            'state. This is a view of the files only. Ask for Depth=''full'' for the state.']}, ...
            fcn_INTERNAL_fileViewLines(facts)];
    else
        % gather, classify, decide, in that order, then the health check
        [facts, seconds] = fcn_CarMesh3D_processGather(folder, LibraryFolder=options.LibraryFolder, WorkingFolder=options.WorkingFolder, Depth='full');
        % (facts gathered while a watched file changed are not of one
        % moment, and classify and decide refuse them: the folder is
        % gathered once more, ruling RL46)
        if ~isequal(fcn_INTERNAL_get(facts, 'FlagSteady', true), true)
            [facts, seconds] = fcn_CarMesh3D_processGather(folder, LibraryFolder=options.LibraryFolder, WorkingFolder=options.WorkingFolder, Depth='full');
        end
        if ~isequal(fcn_INTERNAL_get(facts, 'FlagSteady', true), true)
            % Still not steady: no state, said plainly, and the file view
            reportLines = [{['No state is worked out: a watched file of this folder changed while its facts were being gathered, twice in a row, so the ' ...
                'facts are not of one moment. This is a view of the files only. Ask again when nothing is being saved in the folder.']}, ...
                fcn_INTERNAL_fileViewLines(facts)];
        else
            [folderClass, findings] = fcn_CarMesh3D_processClassify(facts, Tables=tables);
            state = fcn_CarMesh3D_processDecide(facts, folderClass, findings, Tables=tables);
            firstLine = sprintf('Process report of the folder %s', fcn_INTERNAL_text(fcn_INTERNAL_get(facts, 'Folder', folder)));
            if strcmp(fcn_INTERNAL_text(fcn_INTERNAL_get(state, 'Kind', '')), 'setAside')
                % (nothing inside a set-aside copy is looked at: CG17)
                noticeLines = {'    not looked for: nothing inside a set-aside copy is read'};
            else
                [notices, healthInfo] = fcn_CarMesh3D_processHealth(folder, FigNum=-1);
                noticeLines = [fcn_INTERNAL_itemLines(notices, 'notice', state, tables, notices), fcn_INTERNAL_healthLines(healthInfo), ...
                    fcn_INTERNAL_stage1Lines(facts)];
            end
            reportLines = fcn_INTERNAL_stateLines(state, tables, firstLine, noticeLines, flagEvidence);
            if flagEvidence
                reportLines = [reportLines, {'', 'From the folder (read by gather; not part of the state)'}, fcn_INTERNAL_fileViewLines(facts), ...
                    {'Seconds gather spent on each group of facts:'}, fcn_INTERNAL_secondsLines(seconds)];
            end
        end
    end
end

reportText = strjoin(reportLines, newline);

%% Print the report?
% (nothing is drawn. With no output asked for, the text is printed.)
if nargout == 0
    fprintf(1, '%s\n', reportText);
    clear reportText
end

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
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

%% fcn_INTERNAL_stateLines
function reportLines = fcn_INTERNAL_stateLines(state, tables, firstLine, noticeLines, flagEvidence)
% The report of one state, as a list of lines. Everything but the first
% line and the notices' lines (both handed in) is read from the state;
% the tables give only the numbers of the steps and which gate follows
% which step. A field the state does not have is printed as "(the state
% does not say)": nothing is worked out in its place.
notSaid = '(the state does not say)';
noState = '(no state)';

reportLines = {firstLine};
kind = fcn_INTERNAL_text(fcn_INTERNAL_get(state, 'Kind', notSaid));
reportLines{end+1} = sprintf('Kind of folder: %s', fcn_INTERNAL_orWord(kind, notSaid));
reportLines{end+1} = sprintf('Class: %s', fcn_INTERNAL_orWord(fcn_INTERNAL_text(fcn_INTERNAL_get(state, 'Class', notSaid)), notSaid));

% Needs attention: the findings (part of the state), then the notices
reportLines{end+1} = '';
reportLines{end+1} = 'Needs attention';
reportLines{end+1} = '  Findings (from the folder''s files, by classify; they are part of the state):';
reportLines = [reportLines, fcn_INTERNAL_itemLines(fcn_INTERNAL_get(state, 'Findings', []), 'finding', state, tables, [])];
reportLines{end+1} = '  Notices (from the journal, by the folder-health check; they are not part of the state and change nothing in it):';
reportLines = [reportLines, noticeLines];
reportLines{end+1} = '';

% A set-aside copy has no state: the report says only that (CG17)
if strcmp(kind, 'setAside')
    reportLines{end+1} = 'This folder is a working copy that was set aside. It has no process state, and no ladder is shown.';
    importStep = fcn_INTERNAL_get(state, 'Import', []);
    if isstruct(importStep) && isscalar(importStep)
        reportLines{end+1} = sprintf('        %s', fcn_INTERNAL_orWord(fcn_INTERNAL_text(fcn_INTERNAL_get(importStep, 'Reason', '')), '(no reason given)'));
    end
    return;
end

% The ladder: step 0, then each step of the ladder followed by its gate
steps = fcn_INTERNAL_get(state, 'Steps', struct([]));
gates = fcn_INTERNAL_get(state, 'Gates', struct([]));
ladderRows = tables.Steps([tables.Steps.FlagOnLadder]);
flagGatePrinted = false(1, numel(gates));
stepNumbers = zeros(1, numel(steps));
reportLines{end+1} = 'The ladder';
importStep = fcn_INTERNAL_get(state, 'Import', []);
if isstruct(importStep) && isscalar(importStep)
    reportLines = [reportLines, fcn_INTERNAL_stepLines(importStep, 0, noState, flagEvidence, fcn_INTERNAL_mayRunLines(state, tables, 'step', 0, '        '))];
end
for ithStep = 1:numel(steps)
    % (the state's steps are those of the ladder, in the table's order)
    stepNumber = ithStep;
    gateNumber = 0;
    if ithStep <= numel(ladderRows)
        stepNumber = ladderRows(ithStep).Number;
        gateNumber = ladderRows(ithStep).Gate;
    end
    stepNumbers(ithStep) = stepNumber;
    reportLines = [reportLines, fcn_INTERNAL_stepLines(steps(ithStep), stepNumber, noState, flagEvidence, ...
        fcn_INTERNAL_mayRunLines(state, tables, 'step', stepNumber, '        '))]; %#ok<AGROW>
    if gateNumber >= 1 && gateNumber <= numel(gates)
        reportLines = [reportLines, fcn_INTERNAL_gateLines(gates(gateNumber), gateNumber, noState, flagEvidence, ...
            fcn_INTERNAL_mayRunLines(state, tables, 'gate', gateNumber, '          '))]; %#ok<AGROW>
        flagGatePrinted(gateNumber) = true;
    end
end
% (a gate the table gives no step: printed all the same, after the steps)
for ithGate = find(~flagGatePrinted)
    reportLines = [reportLines, fcn_INTERNAL_gateLines(gates(ithGate), ithGate, noState, flagEvidence, ...
        fcn_INTERNAL_mayRunLines(state, tables, 'gate', ithGate, '          '))]; %#ok<AGROW>
end

% You are here, the next thing to do, and the count
reportLines{end+1} = '';
here = fcn_INTERNAL_get(state, 'YouAreHere', []);
hereText = notSaid;
if isstruct(here) && isscalar(here)
    hereKind = fcn_INTERNAL_text(fcn_INTERNAL_get(here, 'Kind', ''));
    hereNumber = fcn_INTERNAL_get(here, 'Number', []);
    if isempty(hereKind)
        hereText = 'nowhere on the ladder';
    else
        % (the name of the step or gate it points at, when the state has it)
        hereName = '';
        if isnumeric(hereNumber) && isscalar(hereNumber)
            if strcmp(hereKind, 'step') && isequal(hereNumber, 0) && isstruct(importStep) && isscalar(importStep)
                hereName = fcn_INTERNAL_text(fcn_INTERNAL_get(importStep, 'Name', ''));
            elseif strcmp(hereKind, 'step') && any(stepNumbers == hereNumber)
                hereName = fcn_INTERNAL_text(fcn_INTERNAL_get(steps(find(stepNumbers == hereNumber, 1)), 'Name', ''));
            elseif strcmp(hereKind, 'gate') && hereNumber >= 1 && hereNumber <= numel(gates) && hereNumber == round(hereNumber)
                hereName = fcn_INTERNAL_text(fcn_INTERNAL_get(gates(hereNumber), 'Question', ''));
            end
        end
        hereText = sprintf('%s %s', hereKind, fcn_INTERNAL_valueText(hereNumber));
        if ~isempty(hereName)
            hereText = sprintf('%s (%s)', hereText, hereName);
        end
    end
end
reportLines{end+1} = sprintf('You are here: %s', hereText);
% (the next thing to do, in decide's own words: 'next: build the mesh')
reportLines{end+1} = fcn_INTERNAL_orWord(fcn_INTERNAL_text(fcn_INTERNAL_get(state, 'Next', '')), ['next: ' notSaid]);
reportLines{end+1} = sprintf('%s of %d checks passed', fcn_INTERNAL_valueText(fcn_INTERNAL_get(state, 'NumPassed', notSaid)), numel(gates));

% Not known: the facts a rule needed and that are not known (RL28)
reportLines{end+1} = '';
reportLines{end+1} = 'Not known (facts a rule needed and could not get; each step or gate above that needed one has no state, and its reason says so)';
if ~isfield(state, 'NotKnown')
    reportLines{end+1} = ['  ' notSaid];
else
    notKnown = state.NotKnown;
    if isempty(notKnown)
        reportLines{end+1} = '  nothing: every fact the rules read was known';
    elseif iscell(notKnown) && size(notKnown, 2) == 2 && size(notKnown, 1) >= 1 && ~isrow(notKnown)
        % (a list of names with a reason beside each)
        for ithRow = 1:size(notKnown, 1)
            reportLines{end+1} = sprintf('  %s: %s', fcn_INTERNAL_valueText(notKnown{ithRow, 1}), fcn_INTERNAL_valueText(notKnown{ithRow, 2})); %#ok<AGROW>
        end
    elseif iscell(notKnown)
        for ithRow = 1:numel(notKnown)
            reportLines{end+1} = sprintf('  %s', fcn_INTERNAL_valueText(notKnown{ithRow})); %#ok<AGROW>
        end
    else
        reportLines{end+1} = sprintf('  %s', fcn_INTERNAL_valueText(notKnown));
    end
end

% With the evidence: the flags the state carries for the transitions
if flagEvidence
    reportLines{end+1} = '';
    reportLines{end+1} = 'The flags of the state (what the table of transitions reads; "(none)" means not known)';
    flags = fcn_INTERNAL_get(state, 'Flags', []);
    if isstruct(flags) && isscalar(flags)
        flagNames = fieldnames(flags);
        for ithFlag = 1:numel(flagNames)
            reportLines{end+1} = sprintf('  %s: %s', flagNames{ithFlag}, fcn_INTERNAL_valueText(flags.(flagNames{ithFlag}))); %#ok<AGROW>
        end
    else
        reportLines{end+1} = ['  ' notSaid];
    end
end
end % Ends fcn_INTERNAL_stateLines

%% fcn_INTERNAL_stepLines
function stepLines = fcn_INTERNAL_stepLines(step, stepNumber, noState, flagEvidence, mayRunLines)
% One step: its number, name, state word, and whether the LADDER has it
% open (the state's FlagOpen, which is the ladder alone and never says
% whether an action may run: RR6, ruling RL50); then its Reason, as the
% state holds it; then, labelled apart, whether each of the step's own
% actions may run now, as fcn_CarMesh3D_processAllowed answers (handed
% in); with the evidence, its Evidence
openText = '(open on the ladder or not: the state does not say)';
flagOpen = fcn_INTERNAL_get(step, 'FlagOpen', []);
if isscalar(flagOpen) && (islogical(flagOpen) || isnumeric(flagOpen))
    if flagOpen
        openText = 'open on the ladder';
    else
        openText = 'not open on the ladder';
    end
end
stepLines = {sprintf('step %d  %-22s %-13s %s', stepNumber, fcn_INTERNAL_text(fcn_INTERNAL_get(step, 'Name', '')), ...
    fcn_INTERNAL_orWord(fcn_INTERNAL_text(fcn_INTERNAL_get(step, 'State', '')), noState), openText)};
stepLines{end+1} = sprintf('        %s', fcn_INTERNAL_orWord(fcn_INTERNAL_text(fcn_INTERNAL_get(step, 'Reason', '')), '(no reason given)'));
stepLines = [stepLines, mayRunLines];
if flagEvidence
    stepLines{end+1} = sprintf('        evidence: %s', fcn_INTERNAL_orWord(fcn_INTERNAL_text(fcn_INTERNAL_get(step, 'Evidence', '')), '(none given)'));
end
end % Ends fcn_INTERNAL_stepLines

%% fcn_INTERNAL_gateLines
function gateLines = fcn_INTERNAL_gateLines(gate, gateNumber, noState, flagEvidence, mayRunLines)
% One gate: its number, question, its own state word, and "held by gate
% n" where the state says it is held; then its Reason; then whether the
% gate may be answered now, as fcn_CarMesh3D_processAllowed answers
% (handed in); with the evidence, its Evidence
heldText = '';
flagHeld = fcn_INTERNAL_get(gate, 'FlagHeld', false);
if isscalar(flagHeld) && (islogical(flagHeld) || isnumeric(flagHeld)) && flagHeld
    heldText = sprintf('   held by gate %s', fcn_INTERNAL_valueText(fcn_INTERNAL_get(gate, 'HeldBy', '?')));
end
gateLines = {sprintf('  gate %d  %-30s %-11s%s', gateNumber, fcn_INTERNAL_text(fcn_INTERNAL_get(gate, 'Question', '')), ...
    fcn_INTERNAL_orWord(fcn_INTERNAL_text(fcn_INTERNAL_get(gate, 'State', '')), noState), heldText)};
gateLines{1} = regexprep(gateLines{1}, '\s+$', '');
gateLines{end+1} = sprintf('          %s', fcn_INTERNAL_orWord(fcn_INTERNAL_text(fcn_INTERNAL_get(gate, 'Reason', '')), '(no reason given)'));
gateLines = [gateLines, mayRunLines];
if flagEvidence
    gateLines{end+1} = sprintf('          evidence: %s', fcn_INTERNAL_orWord(fcn_INTERNAL_text(fcn_INTERNAL_get(gate, 'Evidence', '')), '(none given)'));
end
end % Ends fcn_INTERNAL_gateLines

%% fcn_INTERNAL_itemLines
function itemLines = fcn_INTERNAL_itemLines(items, itemWord, state, tables, notices)
% The findings, or the notices, one after the other: each with its code
% and text, its evidence, its repair (and whether the repair asks the
% person first) and the steps it touches. itemWord ('finding' or
% 'notice') starts each one, so the two kinds are told apart on every
% line that names one.
itemLines = {};
if ~isstruct(items) || isempty(items)
    itemLines = {'    none'};
    return;
end
for ithItem = 1:numel(items)
    item = items(ithItem);
    itemLines{end+1} = sprintf('    %s %s: %s', itemWord, fcn_INTERNAL_text(fcn_INTERNAL_get(item, 'Code', '(no code)')), ...
        fcn_INTERNAL_text(fcn_INTERNAL_get(item, 'Text', ''))); %#ok<AGROW>
    itemLines{end+1} = sprintf('        evidence: %s', fcn_INTERNAL_orWord(fcn_INTERNAL_text(fcn_INTERNAL_get(item, 'Evidence', '')), '(none given)')); %#ok<AGROW>
    repair = fcn_INTERNAL_text(fcn_INTERNAL_get(item, 'Repair', ''));
    if isempty(repair)
        itemLines{end+1} = '        repair: none is listed for it'; %#ok<AGROW>
    else
        asksText = '';
        flagAsks = fcn_INTERNAL_get(item, 'FlagAsks', []);
        if isscalar(flagAsks) && (islogical(flagAsks) || isnumeric(flagAsks))
            if flagAsks
                asksText = '   (it asks the person first)';
            else
                asksText = '   (it does not ask)';
            end
        end
        itemLines{end+1} = sprintf('        repair: %s%s', repair, asksText); %#ok<AGROW>
        % (whether that repair may run now is allowed's answer; a notice
        % is handed to it with the others, as the repair's caller would)
        if fcn_INTERNAL_sameTables(state, tables)
            [flagAllowed, reason] = fcn_CarMesh3D_processAllowed(state, 'repair', 'Tables', tables, ...
                'Target', fcn_INTERNAL_text(fcn_INTERNAL_get(item, 'Code', '')), 'Notices', notices, 'FigNum', -1);
            itemLines{end+1} = sprintf('        the repair may run now: %s. %s', fcn_INTERNAL_yesNo(flagAllowed), fcn_INTERNAL_text(reason)); %#ok<AGROW>
        end
    end
    steps = fcn_INTERNAL_get(item, 'Steps', []);
    if isnumeric(steps) && ~isempty(steps)
        itemLines{end+1} = sprintf('        touches step(s): %s', strjoin(arrayfun(@(number) sprintf('%g', number), reshape(steps, 1, []), 'UniformOutput', false), ', ')); %#ok<AGROW>
    end
end
end % Ends fcn_INTERNAL_itemLines

%% fcn_INTERNAL_mayRunLines
function mayRunLines = fcn_INTERNAL_mayRunLines(state, tables, itemKind, itemNumber, pad)
% Whether the actions of one step (or the answering of one gate) may run
% now: one line per action, each the answer and the reason of
% fcn_CarMesh3D_processAllowed, which alone says so (RR5, RR6; ruling
% RL50). Nothing is judged here: the table of transitions says which
% actions belong to the step (a row's Steps, or the Step and Mode of one
% of its alternatives) and which are about a gate (a row whose
% conditions name the target gate), and allowed gives the answer.
mayRunLines = {};
if ~fcn_INTERNAL_sameTables(state, tables)
    mayRunLines = {sprintf('%smay run now: not asked (the state does not say it was made with the tables of version %s)', pad, fcn_INTERNAL_text(tables.Version))};
    return;
end
% The actions, as pairs of key and mode, in the table's order
actions = cell(0, 2);
rows = tables.Transitions(strcmp({tables.Transitions.Table}, 'transition'));
for ithRow = 1:numel(rows)
    when = rows(ithRow).When;
    if strcmp(itemKind, 'gate')
        if any([when.FlagTargetGateNotHeld]) || any([when.FlagTargetStepDone]) || any([when.FlagTargetGateAutomatic])
            for ithKey = 1:numel(rows(ithRow).ActionKeys)
                actions(end+1, :) = {rows(ithRow).ActionKeys{ithKey}, ''}; %#ok<AGROW>
            end
        end
    elseif ~all(cellfun(@isempty, {when.Step}))
        % (a row whose alternatives each belong to a step)
        for ithWhen = 1:numel(when)
            if isequal(when(ithWhen).Step, itemNumber)
                keys = rows(ithRow).ActionKeys;
                if ~isempty(when(ithWhen).ActionKey)
                    keys = {when(ithWhen).ActionKey};
                end
                for ithKey = 1:numel(keys)
                    actions(end+1, :) = {keys{ithKey}, when(ithWhen).Mode}; %#ok<AGROW>
                end
            end
        end
    elseif any(rows(ithRow).Steps == itemNumber)
        for ithKey = 1:numel(rows(ithRow).ActionKeys)
            actions(end+1, :) = {rows(ithRow).ActionKeys{ithKey}, ''}; %#ok<AGROW>
        end
    end
end
if isempty(actions)
    return;   % (the table gives this step or gate no action)
end
% (each action once)
[~, firstAt] = unique(strcat(actions(:, 1), '|', actions(:, 2)), 'stable');
actions = actions(firstAt, :);
target = [];
if strcmp(itemKind, 'gate')
    target = itemNumber;
end
for ithAction = 1:size(actions, 1)
    [flagAllowed, reason] = fcn_CarMesh3D_processAllowed(state, actions{ithAction, 1}, 'Tables', tables, 'Target', target, ...
        'Mode', actions{ithAction, 2}, 'FigNum', -1);
    modeText = '';
    if ~isempty(actions{ithAction, 2})
        modeText = sprintf(' (%s)', actions{ithAction, 2});
    end
    mayRunLines{end+1} = sprintf('%smay run now: %s%s: %s. %s', pad, actions{ithAction, 1}, modeText, fcn_INTERNAL_yesNo(flagAllowed), fcn_INTERNAL_text(reason)); %#ok<AGROW>
end
end % Ends fcn_INTERNAL_mayRunLines

%% fcn_INTERNAL_sameTables
function flagSame = fcn_INTERNAL_sameTables(state, tables)
% True when the state says it was made with the tables at hand
% (state.TablesVersion). Only then is fcn_CarMesh3D_processAllowed
% asked: it refuses a state of another version of the tables.
flagSame = isstruct(state) && isscalar(state) && isfield(state, 'TablesVersion') && ischar(state.TablesVersion) ...
    && isfield(tables, 'Version') && strcmp(state.TablesVersion, tables.Version);
end % Ends fcn_INTERNAL_sameTables

%% fcn_INTERNAL_yesNo
function word = fcn_INTERNAL_yesNo(flag)
% yes or no, for an answer of fcn_CarMesh3D_processAllowed
if isequal(flag, true)
    word = 'yes';
else
    word = 'no';
end
end % Ends fcn_INTERNAL_yesNo

%% fcn_INTERNAL_healthLines
function healthLines = fcn_INTERNAL_healthLines(healthInfo)
% What the folder-health check could NOT compare, as it reports it, one
% line each, so that "no notice" is never read as "all is well": the
% files it could not compare with the journal, and a journal that is
% missing or cannot be read. Nothing is printed when all was compared.
healthLines = {};
if ~(isstruct(healthInfo) && isscalar(healthInfo))
    return;
end
flagExists = fcn_INTERNAL_get(healthInfo, 'FlagJournalExists', []);
flagReadable = fcn_INTERNAL_get(healthInfo, 'FlagJournalReadable', []);
if isscalar(flagExists) && islogical(flagExists) && ~flagExists
    healthLines{end+1} = '    nothing was compared: this folder has no journal';
elseif isscalar(flagReadable) && islogical(flagReadable) && ~flagReadable
    healthLines{end+1} = '    nothing was compared: this folder''s journal cannot be read';
end
notComparable = fcn_INTERNAL_get(healthInfo, 'FilesNotComparable', {});
if iscellstr(notComparable) && size(notComparable, 2) == 2 && ~isempty(notComparable) %#ok<ISCLSTR>
    parts = cell(1, size(notComparable, 1));
    for ithFile = 1:size(notComparable, 1)
        parts{ithFile} = sprintf('%s (%s)', notComparable{ithFile, 1}, notComparable{ithFile, 2});
    end
    healthLines{end+1} = sprintf('    %d file(s) could not be compared with the journal: %s', size(notComparable, 1), strjoin(parts, '; '));
end
end % Ends fcn_INTERNAL_healthLines

%% fcn_INTERNAL_stage1Lines
function stage1Lines = fcn_INTERNAL_stage1Lines(facts)
% One plain line for the notices' part when gather's facts say that the
% stage-1 mesh was made from other inputs than the folder holds now
% (facts.Stage1Cache; provisional, the lead's default A for open question
% Q180). Nothing is judged here and nothing in the state changes: the
% fact is printed, with which inputs. No line when the fact is false,
% not known, or not in the facts.
stage1Lines = {};
stage1Cache = fcn_INTERNAL_get(facts, 'Stage1Cache', []);
if isequal(fcn_INTERNAL_get(stage1Cache, 'FlagKnown', false), true) && isequal(fcn_INTERNAL_get(stage1Cache, 'FlagInputsDiffer', false), true)
    stage1Lines = {sprintf(['    the stage-1 mesh was made before these inputs changed: %s. Gates 1 and 2 are judged on it as it is; ' ...
        'a build that runs writes the record of what it was made from again.'],fcn_INTERNAL_valueText(fcn_INTERNAL_get(stage1Cache, 'InputsThatDiffer', {})))};
end
end % Ends fcn_INTERNAL_stage1Lines

%% fcn_INTERNAL_fileViewLines
function viewLines = fcn_INTERNAL_fileViewLines(facts)
% The file view: what gather read of the folder with no judgement on it.
% Which files are there and can be read, the fingerprints, the records
% and the saved answers, and what gather did not work out, each printed
% as the facts hold it. A group the facts do not have is left out.

% EDIT HERE: the groups of facts shown after the files and the
% fingerprints, in order (each is printed whole, as it is)
headNames = {'ID', 'Folder', 'Kind', 'KindFrom', 'SetAsideTime', 'Depth'};
recordNames = {'BuildRecord', 'RestedOn', 'Stage1Cache', 'LabelEdits', 'FaceFlips', 'AnswerKeys', 'Gate', 'Review', 'Commit', 'Library', 'WorkingCopy'};
% End of EDIT HERE

viewLines = {};
for ithName = 1:numel(headNames)
    if isfield(facts, headNames{ithName})
        viewLines = [viewLines, fcn_INTERNAL_dumpLines(headNames{ithName}, facts.(headNames{ithName}), 2, 0)]; %#ok<AGROW>
    end
end

% The files: is each there, and can it be read
files = fcn_INTERNAL_get(facts, 'Files', []);
if isstruct(files) && isscalar(files) && isfield(files, 'Exists') && isstruct(files.Exists)
    viewLines{end+1} = '  Files (is it there; can it be read as its kind):';
    fileNames = fieldnames(files.Exists);
    readable = fcn_INTERNAL_get(files, 'Readable', struct());
    for ithFile = 1:numel(fileNames)
        viewLines{end+1} = sprintf('    %-14s there: %-4s can be read: %s', fileNames{ithFile}, fcn_INTERNAL_valueText(files.Exists.(fileNames{ithFile})), ...
            fcn_INTERNAL_valueText(fcn_INTERNAL_get(readable, fileNames{ithFile}, '(not said)'))); %#ok<AGROW>
    end
    if isfield(files, 'MeshForms')
        viewLines = [viewLines, fcn_INTERNAL_dumpLines('MeshForms (what the mesh-forms function said when asked)', files.MeshForms, 2, 2)];
    end
end

% The fingerprints of what each watched file holds
if isfield(facts, 'Fingerprints')
    viewLines = [viewLines, fcn_INTERNAL_dumpLines('Fingerprints (of what each file holds; "(empty)" is no file)', facts.Fingerprints, 2, 1)];
end

% The records and the saved answers
viewLines{end+1} = '  Records and saved answers, as the facts hold them:';
for ithName = 1:numel(recordNames)
    if isfield(facts, recordNames{ithName})
        viewLines = [viewLines, fcn_INTERNAL_dumpLines(recordNames{ithName}, facts.(recordNames{ithName}), 4, 2)]; %#ok<AGROW>
    end
end

% What gather did not work out, and why
if isfield(facts, 'NotKnown')
    viewLines{end+1} = '  Not worked out by gather, and why:';
    notKnown = facts.NotKnown;
    if isempty(notKnown)
        viewLines{end+1} = '    nothing';
    elseif iscell(notKnown) && size(notKnown, 2) == 2
        for ithRow = 1:size(notKnown, 1)
            viewLines{end+1} = sprintf('    %s: %s', fcn_INTERNAL_valueText(notKnown{ithRow, 1}), fcn_INTERNAL_valueText(notKnown{ithRow, 2})); %#ok<AGROW>
        end
    else
        viewLines{end+1} = sprintf('    %s', fcn_INTERNAL_valueText(notKnown));
    end
end
end % Ends fcn_INTERNAL_fileViewLines

%% fcn_INTERNAL_secondsLines
function secondsLines = fcn_INTERNAL_secondsLines(seconds)
% The seconds gather spent on each group of facts, as it reports them
secondsLines = {};
if ~(isstruct(seconds) && isscalar(seconds))
    secondsLines = {'  (not given)'};
    return;
end
groupNames = fieldnames(seconds);
for ithGroup = 1:numel(groupNames)
    value = seconds.(groupNames{ithGroup});
    if isnumeric(value) && isscalar(value)
        secondsLines{end+1} = sprintf('  %-18s %8.3f s', groupNames{ithGroup}, value); %#ok<AGROW>
    else
        secondsLines{end+1} = sprintf('  %-18s %s', groupNames{ithGroup}, fcn_INTERNAL_valueText(value)); %#ok<AGROW>
    end
end
end % Ends fcn_INTERNAL_secondsLines

%% fcn_INTERNAL_dumpLines
function dumpLines = fcn_INTERNAL_dumpLines(name, value, indent, levelsLeft)
% One value, printed as it is, as lines: "name: value". A structure is
% printed field by field, on one line when it is small and has no
% structure inside, else one line per field, down to levelsLeft levels.
pad = repmat(' ', 1, indent);
if isstruct(value) && ~isempty(value) && levelsLeft > 0
    if ~isscalar(value)
        dumpLines = {};
        for ithEntry = 1:numel(value)
            dumpLines = [dumpLines, fcn_INTERNAL_dumpLines(sprintf('%s(%d)', name, ithEntry), value(ithEntry), indent, levelsLeft)]; %#ok<AGROW>
        end
        return;
    end
    fieldNames = fieldnames(value);
    flagHasStructure = any(cellfun(@(fieldName) isstruct(value.(fieldName)), fieldNames));
    if ~flagHasStructure
        parts = cellfun(@(fieldName) sprintf('%s %s', fieldName, fcn_INTERNAL_valueText(value.(fieldName))), fieldNames, 'UniformOutput', false);
        oneLine = sprintf('%s%s: %s', pad, name, strjoin(reshape(parts, 1, []), '; '));
        if numel(oneLine) <= 130
            dumpLines = {oneLine};
            return;
        end
    end
    dumpLines = {sprintf('%s%s:', pad, name)};
    for ithField = 1:numel(fieldNames)
        dumpLines = [dumpLines, fcn_INTERNAL_dumpLines(fieldNames{ithField}, value.(fieldNames{ithField}), indent + 2, levelsLeft - 1)]; %#ok<AGROW>
    end
else
    dumpLines = {sprintf('%s%s: %s', pad, name, fcn_INTERNAL_valueText(value))};
end
end % Ends fcn_INTERNAL_dumpLines

%% fcn_INTERNAL_valueText
function valueText = fcn_INTERNAL_valueText(value)
% One value as a short text, whatever its class: text as it is, true and
% false as yes and no, numbers as numbers, a list of names joined by
% commas, and "(none)" or "(empty)" for nothing
if ischar(value)
    valueText = fcn_INTERNAL_text(value);
    if isempty(valueText)
        valueText = '(empty)';
    end
elseif isstring(value) && isscalar(value)
    valueText = fcn_INTERNAL_valueText(char(value));
elseif isempty(value)
    valueText = '(none)';
elseif islogical(value) && isscalar(value)
    if value
        valueText = 'yes';
    else
        valueText = 'no';
    end
elseif (isnumeric(value) || islogical(value)) && isscalar(value)
    valueText = sprintf('%g', double(value));
elseif (isnumeric(value) || islogical(value)) && numel(value) <= 30
    valueText = mat2str(double(value));
elseif iscellstr(value)
    valueText = strjoin(reshape(value, 1, []), ', ');
elseif isstruct(value) && isscalar(value)
    valueText = sprintf('(a record with: %s)', strjoin(reshape(fieldnames(value), 1, []), ', '));
else
    valueText = sprintf('(%s, %s)', class(value), strjoin(arrayfun(@(count) sprintf('%d', count), size(value), 'UniformOutput', false), ' by '));
end
end % Ends fcn_INTERNAL_valueText

%% fcn_INTERNAL_text
function textOut = fcn_INTERNAL_text(value)
% Text as one row of characters with no line break; '' for anything that
% is not text
textOut = '';
if ischar(value) || (isstring(value) && isscalar(value))
    textOut = regexprep(reshape(char(value), 1, []), '[\r\n]+', ' ');
end
end % Ends fcn_INTERNAL_text

%% fcn_INTERNAL_get
function value = fcn_INTERNAL_get(structure, fieldName, defaultValue)
% A field of a structure, or the default when it is not there
value = defaultValue;
if isstruct(structure) && isscalar(structure) && isfield(structure, fieldName)
    value = structure.(fieldName);
end
end % Ends fcn_INTERNAL_get

%% fcn_INTERNAL_orWord
function textOut = fcn_INTERNAL_orWord(textIn, word)
% A text, or the word given when it is empty
textOut = textIn;
if isempty(textOut)
    textOut = word;
end
end % Ends fcn_INTERNAL_orWord
