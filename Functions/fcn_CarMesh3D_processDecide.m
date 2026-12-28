function state = fcn_CarMesh3D_processDecide(facts, folderClass, findings, options)
% fcn_CarMesh3D_processDecide
% Works out the STATE of the process for one vehicle folder from the FACTS
% gathered about it: for each step whether it is done, out of date, not
% done or cannot start, and whether the ladder has it open; for each gate
% whether it is passed, failed, stale, implied or not checked, and whether
% it is held; where the person is ("you are here") and what comes next.
% Every rule of the process is in this one function
% (Documents/Documentation_CarMesh3D_processStructure.md, sections 6.3 to
% 6.5 and 6.8: rules R1 to R9, with the rulings RL2, RL3, RL16 and RL18 to
% RL54 of section 11.9, and the rules of reading RR1 to RR7 in the header
% of fcn_CarMesh3D_processSteps).
%
% This function is PURE (constraint AC4 of that design file): it reads no
% file and no folder, no time, no preference and no stored value, opens no
% window, draws no random number, and calls no other function of this
% repo. The same inputs always give the same state. For that reason it
% also leaves out the lines that read the debug settings of the IVSG
% template (they read the environment, which the layer check,
% fcn_CarMesh3D_checkLayers, does not allow here).
%
% THE TABLES ARE AN INPUT (ruling CG4). The steps, the gates, the
% transitions and the repair table live in fcn_CarMesh3D_processSteps;
% whoever calls this function hands them over as Tables=. Without them
% the function stops with the error CarMesh3D:noTables. The code holds
% the rules; the table holds their values: which gates open a step
% (OpenWhenGates), what makes a step out of date (OutOfDateBy), what an
% implied gate needs (ImpliedNeeds), when a gate is worked out
% (WorkedOutGates, WorkedOutSteps), what a gate's answer rests on
% (RestsOn), what a repair row puts a step or gate next to (NextKind,
% NextNumber, NextWord), the watched files of each step (Files), and the
% flag words the transitions read (When.Flags). A changed value changes
% the state with no change here. A WORD OF THE TABLES THAT IS NOT IN
% tables.Words, OR THAT THIS FUNCTION HAS NO RULE FOR, STOPS IT with the
% error CarMesh3D:badTable (ruling RL54); nothing is ignored.
%
% THE RULES, as built
%   A step (by its Key in the table). With no built mesh, every step of
%   the ladder is cannotStart (ruling RL29), and none of the rules below
%   is read:
%     importModel (step 0)  done when the built mesh exists. With no mesh:
%         cannotStart when the script or the parameters do not exist
%         (Flags.importInputsExist is false, ruling RL53); else notDone.
%     chooseVehicle   done (the mesh exists).
%     turnFaces       cannotStart when the script is known not to replay
%         saved flips and does not build from a body style (ruling RL48;
%         finding ON10's repair regenerates it); else notDone with no
%         flips file; else done. (A script from a body style is not
%         judged: an open question for the repo owner, Q178.)
%     buildMesh       done. (A mesh with no record of its build is done,
%         and the reason says there is no record: decision D020, there is
%         no rule on file times.)
%     nameLamps       done when every lamp face has a kind
%         (Lamps.FlagEveryLampHasKind, today's rule); else notDone.
%     wireLamps       notDone with no lamp-functions file; else done.
%     reviewGates     done when one question of the review or more is
%         answered (Review.NumReviewAnswered, ruling RL27); else notDone.
%     saveToLibrary   done when no file differs from the library's
%         (Flags.workingCopyWithChanges is false); else notDone.
%   A done step is outOfDate when one of the causes its row names holds
%   (rule R8: by fingerprints, never by a file time):
%     'Covers'        the covers' fingerprint is not the one the flips
%                     were saved against. With no record of that (or a
%                     record of other flips, ruling CG30) the flips are
%                     taken as saved against the labels as they are, and
%                     the covers are not read (rulings CG18, RL42)
%     'BuildInputs'   an input's fingerprint is not the build record's.
%                     The inputs: the five the tables give for the
%                     build's step (tables.Steps.BuildInputs: labels,
%                     flips, script, parameters, raw mesh; ruling RL66),
%                     each compared when the record holds it
%     'ReviewAnswers' the review's answers no longer match
%     'LampUnits'     the lamp functions name a unit the labels do not
%                     give, or miss one (ruling RL22: a nominal state;
%                     the Reason names the units)
%   A gate with an automatic check (rules R1, R2, R4; RR4 and RR7), read
%   from the entry of facts.Gate whose Key is the gate's:
%     notChecked  with no built mesh (nothing to check: ruling RL41)
%     stale       it has an answer with no fingerprint (RL41); or an
%                 answer whose fingerprint is not that of a check that ran
%     (no state)  the gate or step it waits for (R4) has no state (RL40);
%                 or it has an answer and its check did not run (RL52);
%                 or it is worked out and its check did not run (RL36)
%     notChecked  when the gates and steps it waits for are not passed
%                 and done; or there is no answer
%     passed      the check passes and the answer is Yes
%     failed      the answer is No, or the check fails and there is an
%                 answer
%   A gate with no check (rule R3, rulings RL2, RL3): implied when
%   everything its row asks holds ('stepDone', 'reviewApproved',
%   'approvalRestsOnCurrent'); else notChecked.
%   Held (R7, ruling RL18): a gate is held when a gate above it is not
%   passed or implied. Held is not a state word: the gate keeps its own
%   word in State, and FlagHeld and HeldBy say the rest. NumPassed counts
%   the gates passed or implied from the top and stops at the first that
%   is neither.
%   You are here (R6, RL29): going down from step 0, the first step that
%   is open and not done, or the first gate that is not passed or
%   implied, whichever comes first. With no built mesh that is step 0.
%   Next (ruling RL45): "every step is done" ONLY when all the steps of
%   the ladder are 'done'. Otherwise it names what "you are here" points
%   at; and when that is a gate whose own step is not done (so the gate
%   cannot be answered yet), or when nothing is pointed at, it names the
%   first step that is not done, with its reason.
%
% FlagOpen IS THE LADDER ALONE (ruling RL50, RR6): every gate of the
% step's OpenWhenGates is passed or implied and not held, and the step is
% not cannotStart. A step with no state can be open by the ladder; a
% finding does not close a step. FlagOpen NEVER SAYS WHETHER AN ACTION
% MAY RUN: that is the answer of fcn_CarMesh3D_processAllowed, and only
% its answer. A window draws the ladder from FlagOpen and enables a
% button only from allowed.
%
% THE CLASS OF THE FOLDER (section 6.8)
%   'nominal'     the state, as above. A nominal folder has no findings:
%       with findings the function stops (CarMesh3D:badInput).
%   'offNominal'  the state of the nearest nominal folder: a finding's
%       row of the repair table may name the step or gate it is next to
%       and the word (NextWord), which is put in place of the word the
%       rules give; never where the row has no word, and never in place
%       of cannotStart (ruling RL49). Every step a finding touches says
%       "Needs attention" at the start of its Reason. Every finding must
%       be a row of the repair table, or the function stops.
%   'error'       no state: every State is '', nothing is open, and each
%       Reason says why.
%   A set-aside copy (facts.Kind is 'setAside', ruling CG17) has no state
%   either: every State is ''.
%
% FACTS THAT ARE NOT KNOWN (rulings RL16, RL28, RL40, RL45, RL46; RR7)
%   Facts gathered at depth 'quick' are refused (error
%   CarMesh3D:factsNotFull), and so are facts that were not steady while
%   they were gathered (FlagSteady false: CarMesh3D:factsNotSteady). With
%   'full' facts, a fact can still be "not known" (its twin "...Known" is
%   false). A step or gate whose rule READS such a fact gets State ''
%   (empty), its Reason says which fact, and state.NotKnown lists the
%   facts. A rule that does not read the fact gives its state as usual.
%   An item that needs the state of an item with no state has no state
%   either: not known stays not known down the ladder. NO DEFAULT EVER
%   READS "KNOWN": a fact or twin this function reads and the facts do
%   not hold stops it (CarMesh3D:badInput); classify classes such facts
%   error (ERR00) before they come here.
%
% WHAT THE STATE CARRIES FOR fcn_CarMesh3D_processAllowed (rulings RL19,
% RL54): state.Kind (the kind of folder); state.Flags, one field per flag
% word of the transitions table (When.Flags; 'findingPresent' is not a
% fact of the folder and is not among them), each true, false, or [] for
% "not known", taken from facts.Flags and its twins ending in Known; and
% state.TablesVersion, the Version of the tables it was made with. They
% are filled for every class of folder, a folder classed error too.
%
% FORMAT:
%
%       state = fcn_CarMesh3D_processDecide(facts, class, findings, Tables=tables, (FigNum=figNum))
%
% INPUTS:
%
%      facts: the facts about one folder, as fcn_CarMesh3D_processGather
%      returns them at depth 'full' (its header lists every field).
%
%      class, findings: the class of the folder and what was found, as
%      fcn_CarMesh3D_processClassify returns them for the same facts.
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Tables: the tables of the process, as fcn_CarMesh3D_processSteps
%      returns them. NEEDED: without it the function stops with the error
%      CarMesh3D:noTables.
%
%      FigNum: if given (and not -1), the state is printed. Nothing is
%      plotted. -1 prints nothing (fast mode: the inputs' classes are not
%      checked).
%
% OUTPUTS:
%
%      state: one structure, every field always there:
%           Class: the class given
%           Findings: the findings given
%           Steps: 1 by 7, the steps of the ladder in the table's order
%               (steps 1 to 7), each with:
%                   Name: the step as the window says it
%                   State: 'cannotStart', 'notDone', 'done', 'outOfDate';
%                       '' when there is no state or it is not known
%                   Reason: a plain sentence, for the window
%                   Evidence: what the state rests on, as text
%                   FlagOpen: true when the ladder has the step open
%                       (see above: it is not "the action may run")
%           Gates: 1 by 6, each with:
%                   Question: the question the gate asks
%                   State: its own state: 'notChecked', 'passed',
%                       'failed', 'stale', 'implied'; '' as for a step
%                   FlagHeld: true when a gate above is not passed or
%                       implied
%                   HeldBy: the number of the first such gate; 0 when not
%                       held
%                   Reason, Evidence: as for a step
%           YouAreHere: a structure with Kind ('step', 'gate', or '' when
%               nowhere) and Number (0 for step 0, and when nowhere)
%           Next: what to do next, as the window says it ('next: build
%               the mesh', 'next: check "Do all faces point out?"',
%               'every step is done')
%           NumPassed: the count of "n of 6 checks passed"
%           Import: step 0, "Import the model" (decision D037), with the
%               same fields as a step
%           NotKnown: the facts a rule needed and that are not known (a
%               1 by N cell array of text; 1 by 0 when none)
%           Kind: the kind of folder ('library', 'working', 'setAside',
%               'other'; '' when the facts do not say)
%           Flags: a structure with one field per flag word of the
%               transitions table, each true, false or []
%           TablesVersion: tables.Version
%
% DEPENDENCIES:
%
%      (none: constraint AC4)
%
% EXAMPLES:
%
%       tables = fcn_CarMesh3D_processSteps;
%       [class, findings] = fcn_CarMesh3D_processClassify(facts, Tables=tables);
%       state = fcn_CarMesh3D_processDecide(facts, class, findings, Tables=tables);
%
%       See the script: script_test_fcn_CarMesh3D_processDecide.m
%       for a full test suite.
%
% This function was written on 2026_12_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processDecide
%   % * First write (drafted with Claude): rules R1 to R9 of the process
%   %   % design, with the rulings CG4, CG17, CG18, RL2, RL3, RL16; step 0
%   %   % (D037) as state.Import
%   % * After the rulings RL18 to RL39 (drafted with Claude): state.Kind
%   %   % and state.Flags; a fact that is not known gives no state, with
%   %   % no option and no error; with no mesh every step of the ladder
%   %   % cannot start; steps 4, 6 and 7 by their new facts
%   % * After the rulings RL40 to RL54 (drafted with Claude): FlagOpen is
%   %   % the ladder alone; Next; a gate with an answer and no check run
%   %   % has no state; no default reads "known"; facts that were not
%   %   % steady are refused; step 2 and the import can be cannotStart; a
%   %   % finding's word never replaces cannotStart; the tables' words are
%   %   % checked; state.TablesVersion
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processDecide
%   % * Ruling RL66 (drafted with Claude): the build's inputs are read
%   %   % from tables.Steps.BuildInputs of the build's step, not worked
%   %   % out from Steps.Files of the steps up to the build

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processDecide
%   % * The sentences are today's window's where it has one; the others
%   %   % are to be read by Sean when the window is switched over (P5)
%   % * Vehicles built from a body style and step 2 (Q178)

arguments
    facts
    folderClass
    findings
    options.Tables = []   % The tables of fcn_CarMesh3D_processSteps; needed
    options.FigNum = []   % Prints the state if given; -1 for fast mode
end

%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if the FigNum option is given
% a value of -1, which is not a valid figure number.
% (The template's lines that read the debug settings from the environment
% are left out on purpose: this function reads nothing, constraint AC4.)
flag_max_speed = 0; % The default. This runs code with all error checking
flag_do_debug = 0; % Flag to print the debugging lines
flag_check_inputs = 1; % Flag to perform input checking
if isequal(options.FigNum,-1)
    flag_check_inputs = 0;
    flag_max_speed = 1;
end

if flag_do_debug
    debugStack = dbstack; %#ok<UNRCH>
    fprintf(1,'STARTING function: %s, in file: %s\n',debugStack(1).name,debugStack(1).file);
end

% The tables are needed in every mode (ruling CG4)
if isempty(options.Tables)
    error('CarMesh3D:noTables', ['fcn_CarMesh3D_processDecide needs the tables of the process: ' ...
        'call it with Tables=fcn_CarMesh3D_processSteps. It does not fetch them itself.']);
end
tables = options.Tables;
% (the fields read below, in every mode: tables of an older form would
% give a wrong state without a word)
if ~(isstruct(tables) && isscalar(tables) && all(isfield(tables, {'Steps', 'Gates', 'Transitions', 'Repairs', 'Words', 'Version'})) ...
        && isfield(tables.Gates, 'Key') && all(isfield(tables.Steps, {'Files', 'BuildInputs'})) && isfield(tables.Repairs, 'FlagNeedsRepair') ...
        && isstruct(tables.Words) && all(isfield(tables.Words, {'StepStates', 'GateStates', 'Flags', 'Classes'})))
    error('CarMesh3D:badInput', ['Tables must be the structure fcn_CarMesh3D_processSteps returns (fields Steps with Files and BuildInputs, Gates with Key, ' ...
        'Transitions, Repairs with FlagNeedsRepair, Words, Version).']);
end
folderClass = char(folderClass);
% (the class is checked in every mode: a state for a class that does not
% exist would be a guess)
if ~any(strcmp(folderClass, tables.Words.Classes))
    error('CarMesh3D:badInput', 'The class must be one of: %s.', strjoin(tables.Words.Classes, ', '));
end
% (the findings must be the class's own: a nominal folder has none, and
% every finding of an off-nominal folder is a row of the repair table)
if isempty(findings)
    findingCodes = cell(1, 0);
elseif isstruct(findings) && all(isfield(findings, {'Code', 'Text', 'Steps'}))
    findingCodes = reshape({findings.Code}, 1, []);
else
    error('CarMesh3D:badInput', 'The findings must be those fcn_CarMesh3D_processClassify returns (fields Code, Text, Steps).');
end
if strcmp(folderClass, 'nominal') && ~isempty(findingCodes)
    error('CarMesh3D:badInput', 'A folder classed nominal has no findings; these were given: %s.', strjoin(findingCodes, ', '));
end
if strcmp(folderClass, 'offNominal') && (isempty(findingCodes) || ~all(ismember(findingCodes, {tables.Repairs.Code})))
    error('CarMesh3D:badInput', 'A folder classed offNominal has findings, each a row of the repair table given; these were given: %s.', ...
        strjoin(findingCodes, ', '));
end

if 0==flag_max_speed && flag_check_inputs
    if ~(isstruct(facts) && isscalar(facts))
        error('CarMesh3D:badInput', 'The facts must be one structure, as fcn_CarMesh3D_processGather returns.');
    end
    if ~(isempty(options.FigNum) || (isnumeric(options.FigNum) && isscalar(options.FigNum)))
        error('CarMesh3D:badInput', 'FigNum must be empty or one number.');
    end
end

% Does the user want the state printed? (nothing is plotted)
flag_do_plots = 0;
if 0==flag_max_speed && ~isempty(options.FigNum)
    flag_do_plots = 1;
end

%% Main code

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% EDIT HERE: the words used in the sentences, and three lists of names.
%   words.Inputs: the build's inputs, as the window names them (today's
%       main window, "Changed since the last build: the labels."). Only
%       the words: which files are inputs is the tables'
%       (Steps.BuildInputs of the build's step, ruling RL66)
%   words.Rests: what a gate's answer rests on (the table's RestsOn), for
%       "your answer is out of date: ... changed since"
%   words.RestsOnLabels: the names of RestsOn that are fingerprints of
%       the labels (known only when facts.LabelFingerprintsKnown)
%   words.BuildKey: the Key of the step whose record the build's inputs
%       are compared with
%   notStateFlags: the flag words of the transitions table that are not
%       facts of the folder, so not fields of state.Flags
%   workingKind: the kind of folder in which a copy can be discarded or
%       set aside (for the sentence of an error folder)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
words = struct();
words.Inputs = struct('Labels', 'the labels', 'Flips', 'the face flips', 'Script', 'the script', ...
    'Parameters', 'the parameters', 'RawMesh', 'the raw mesh');
words.Rests = struct('Covers', 'the covers (which faces are glass or lamp)', 'Flips', 'the face flips', 'Names', 'the names');
words.RestsOnLabels = {'Covers', 'Names'};
words.BuildKey = 'buildMesh';
notStateFlags = {'findingPresent'};
workingKind = 'working';
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% END OF EDIT HERE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

stepRows = tables.Steps;
gateRows = tables.Gates;
numStepRows = numel(stepRows);
numGates = numel(gateRows);
stepNumbers = [stepRows.Number];
gateNumbers = [gateRows.Number];
flagLadder = [stepRows.FlagOnLadder];
if ~(islogical(flagLadder) && numel(flagLadder) == numStepRows)
    % (flags that are not each one true or false: read one by one)
    flagLadder = arrayfun(@(oneRow) isequal(oneRow.FlagOnLadder, true), stepRows);
end

% The words of the tables this function reads are checked first (RL54)
fcn_INTERNAL_checkTables(tables);

% Every item, with no state yet
stepWords = repmat({''}, 1, numStepRows);
stepReasons = repmat({''}, 1, numStepRows);
stepEvidence = repmat({''}, 1, numStepRows);
flagStepOpen = false(1, numStepRows);
gateWords = repmat({''}, 1, numGates);
gateReasons = repmat({''}, 1, numGates);
gateEvidence = repmat({''}, 1, numGates);
flagHeld = false(1, numGates);
heldBy = zeros(1, numGates);
youAreHere = struct('Kind', '', 'Number', 0);
numPassed = 0;
notKnown = cell(1, 0);

% The kind of folder and the flags the transitions table reads (RL19):
% carried for every class of folder
folderKind = '';
factFlags = [];
if isstruct(facts) && isscalar(facts)
    if isfield(facts, 'Kind')
        folderKind = fcn_INTERNAL_text(facts.Kind);
    end
    if isfield(facts, 'Flags')
        factFlags = facts.Flags;
    end
end
stateFlags = struct();
flagWords = fcn_INTERNAL_names(tables.Words.Flags);
for ithNot = 1:numel(notStateFlags)
    flagWords = flagWords(~strcmp(flagWords, notStateFlags{ithNot}));
end
for ithFlag = 1:numel(flagWords)
    if ~isvarname(flagWords{ithFlag})
        error('CarMesh3D:badTable', 'The flag word "%s" of tables.Words.Flags cannot be the name of a field.', flagWords{ithFlag});
    end
    stateFlags.(flagWords{ithFlag}) = fcn_INTERNAL_knownFlag(factFlags, flagWords{ithFlag});
end

if strcmp(folderClass, 'error')
    % No state for a folder classed error (section 6.8)
    noStateText = sprintf('No state: this folder is classed error (%s).', fcn_INTERNAL_list(unique(findingCodes, 'stable')));
    nextText = 'nothing here: this folder is classed error (see the findings)';
    if strcmp(folderKind, workingKind)
        noStateText = [noStateText ' Nothing can be done in it but discard the working copy or set it aside.'];
        nextText = 'nothing here: discard the working copy or set it aside (see the findings)';
    end
    stepReasons(:) = {noStateText};
    gateReasons(:) = {noStateText};
elseif strcmp(folderKind, 'setAside')
    % No state for a set-aside copy (ruling CG17)
    setAsideTime = fcn_INTERNAL_text(fcn_INTERNAL_need(facts, 'SetAsideTime'));
    noStateText = strtrim(sprintf('No state: this copy was set aside %s', setAsideTime));
    noStateText = [noStateText '. A set-aside copy is kept as it was and is not worked on.'];
    stepReasons(:) = {noStateText};
    gateReasons(:) = {noStateText};
    nextText = 'nothing here: this copy was set aside';
else
    % The whole set of facts, gathered while nothing changed, or no state
    % at all (rulings RL16, RL46)
    factsDepth = '';
    if isstruct(facts) && isscalar(facts) && isfield(facts, 'Depth')
        factsDepth = fcn_INTERNAL_text(facts.Depth);
    end
    if ~strcmp(factsDepth, 'full')
        error('CarMesh3D:factsNotFull', ['The state is worked out only from facts gathered at depth ''full'' (these say depth ''%s''): ' ...
            'a quick look loads no mesh, so it has no gate checks, covers or names.'], factsDepth);
    end
    if ~isequal(fcn_INTERNAL_need(facts, 'FlagSteady'), true)
        error('CarMesh3D:factsNotSteady', ['The state is worked out only from facts that were steady while they were gathered (FlagSteady is not true): ' ...
            'a file changed meanwhile, so the facts may mix two states of the folder. Gather again.']);
    end
    flagMesh = isequal(facts.Files.Exists.Mesh, true);

    % What the findings say: the word each puts a step or a gate next to,
    % and the steps each touches
    [stepNext, gateNext, attention] = fcn_INTERNAL_readFindings(findings, tables);

    % 1. The steps
    for ithStep = 1:numStepRows
        thisRow = stepRows(ithStep);
        [stepWords{ithStep}, stepReasons{ithStep}, stepEvidence{ithStep}, missingFacts, flagStartNotKnown] = fcn_INTERNAL_stepState(thisRow, facts, words, tables);
        % (a finding's row names the state this step is next to; never in
        % place of cannotStart: ruling RL49; and never in place of "no
        % state" when what is not known is whether the step can start at
        % all, since its state could be cannotStart: ruling RL56)
        match = find(stepNext.Numbers == thisRow.Number, 1);
        if ~isempty(match) && ~strcmp(stepWords{ithStep}, 'cannotStart') && ~flagStartNotKnown
            stepWords{ithStep} = stepNext.Words{match};
            stepEvidence{ithStep} = strtrim(sprintf('%s the state named by finding %s.', stepEvidence{ithStep}, stepNext.Codes{match}));
            if ~isempty(missingFacts)
                stepReasons{ithStep} = sprintf('The state is the one finding %s names.', stepNext.Codes{match});
            end
            missingFacts = cell(1, 0);
        end
        notKnown = [notKnown, missingFacts]; %#ok<AGROW>
    end

    % 2. The gates, from the top: each gate's own state
    factGates = fcn_INTERNAL_gateNumbers(facts, tables);
    for ithGate = 1:numGates
        thisRow = gateRows(ithGate);
        stepIndex = find(stepNumbers == thisRow.Step, 1);
        if isempty(stepIndex)
            error('CarMesh3D:badTable', 'Gate %d belongs to step %d, which is not in the steps table.', thisRow.Number, thisRow.Step);
        end
        missingFacts = cell(1, 0);
        switch thisRow.Check
            case 'automatic'
                % (rule R4: worked out only when the gates it names are
                % passed and the steps it names are done)
                flagWorkedOut = true;
                flagWaitKnown = true;
                waitText = '';
                for needGate = reshape(thisRow.WorkedOutGates, 1, [])
                    needIndex = find(gateNumbers == needGate, 1);
                    if isempty(needIndex)
                        error('CarMesh3D:badTable', 'Gate %d waits for gate %d, which is not in the gates table.', thisRow.Number, needGate);
                    end
                    if isempty(gateWords{needIndex})
                        flagWaitKnown = false;
                    elseif ~strcmp(gateWords{needIndex}, 'passed') && flagWorkedOut
                        flagWorkedOut = false;
                        waitText = sprintf('Checked once %s.', fcn_INTERNAL_gateHolds(gateRows(needIndex)));
                    end
                end
                for needStep = reshape(thisRow.WorkedOutSteps, 1, [])
                    needIndex = find(stepNumbers == needStep, 1);
                    if isempty(needIndex)
                        error('CarMesh3D:badTable', 'Gate %d waits for step %d, which is not in the steps table.', thisRow.Number, needStep);
                    end
                    if isempty(stepWords{needIndex})
                        flagWaitKnown = false;
                    elseif ~strcmp(stepWords{needIndex}, 'done') && flagWorkedOut
                        flagWorkedOut = false;
                        waitText = sprintf('Checked once "%s" is saved (Save and return).', stepRows(needIndex).Name);
                    end
                end
                factIndex = find(factGates == thisRow.Number, 1);
                if ~flagMesh
                    % (nothing to check yet, which is known: RL41)
                    gateWords{ithGate} = 'notChecked';
                    gateReasons{ithGate} = 'No mesh yet.';
                    gateEvidence{ithGate} = 'Files.Exists.Mesh 0.';
                elseif isempty(factIndex)
                    missingFacts = {sprintf('Gate (no entry has the key "%s" of gate %d)', thisRow.Key, thisRow.Number)};
                    gateReasons{ithGate} = sprintf('Not known: the facts hold no check for this gate (%s).', missingFacts{1});
                else
                    [gateWords{ithGate}, gateReasons{ithGate}, gateEvidence{ithGate}, missingFacts] = ...
                        fcn_INTERNAL_checkedGate(thisRow, facts, factIndex, flagWorkedOut, flagWaitKnown, waitText, words);
                end
            case 'implied'
                [gateWords{ithGate}, gateReasons{ithGate}, gateEvidence{ithGate}, missingFacts] = ...
                    fcn_INTERNAL_impliedGate(thisRow, stepRows(stepIndex), stepWords{stepIndex}, facts);
            otherwise
                error('CarMesh3D:badTable', 'Gate %d has the check "%s"; fcn_CarMesh3D_processDecide knows automatic and implied.', thisRow.Number, thisRow.Check);
        end
        % (a finding's row names the state this gate is next to)
        match = find(gateNext.Numbers == thisRow.Number, 1);
        if ~isempty(match)
            gateWords{ithGate} = gateNext.Words{match};
            gateEvidence{ithGate} = strtrim(sprintf('%s the state named by finding %s.', gateEvidence{ithGate}, gateNext.Codes{match}));
            if ~isempty(missingFacts)
                gateReasons{ithGate} = sprintf('The state is the one finding %s names.', gateNext.Codes{match});
            end
            missingFacts = cell(1, 0);
        end
        notKnown = [notKnown, missingFacts]; %#ok<AGROW>
    end

    % The facts that a rule read and that are not known: listed, never
    % guessed (ruling RL28)
    if numel(notKnown) > 1
        notKnown = unique(notKnown, 'stable');
    end
    if isempty(notKnown)
        notKnown = cell(1, 0);
    end

    % 3. Held (rule R7) and the count, which stops at the first gate that
    % is not passed or implied
    flagGood = strcmp(gateWords, 'passed') | strcmp(gateWords, 'implied');
    for ithGate = 1:numGates
        blocker = find(~flagGood(1:ithGate - 1), 1);
        if ~isempty(blocker)
            flagHeld(ithGate) = true;
            heldBy(ithGate) = gateRows(blocker).Number;
            gateReasons{ithGate} = sprintf('Not checked: held until %s. (Itself: %s)', fcn_INTERNAL_gateHolds(gateRows(blocker)), gateReasons{ithGate});
        end
    end
    firstNotGood = find(~flagGood, 1);
    if isempty(firstNotGood)
        numPassed = numGates;
    else
        numPassed = firstNotGood - 1;
    end

    % 4. Open: the ladder alone (rule R5 with no exception: D015; RR1,
    % RR3, RR6, ruling RL50). And the findings' marks, in the Reason only
    for ithStep = 1:numStepRows
        thisRow = stepRows(ithStep);
        flagGatesGood = true;
        lockText = '';
        for needGate = reshape(thisRow.OpenWhenGates, 1, [])
            needIndex = find(gateNumbers == needGate, 1);
            if isempty(needIndex)
                error('CarMesh3D:badTable', 'Step %d opens on gate %d, which is not in the gates table.', thisRow.Number, needGate);
            end
            if (~flagGood(needIndex) || flagHeld(needIndex)) && flagGatesGood
                flagGatesGood = false;
                lockText = sprintf('Opens once %s. ', fcn_INTERNAL_gateHolds(gateRows(needIndex)));
            end
        end
        attentionText = '';
        for ithTouch = 1:numel(attention.Codes)
            if any(attention.Steps{ithTouch} == thisRow.Number)
                attentionText = sprintf('%sNeeds attention (%s): %s. ', attentionText, attention.Codes{ithTouch}, attention.Texts{ithTouch});
            end
        end
        flagCannotStart = strcmp(stepWords{ithStep}, 'cannotStart');
        flagStepOpen(ithStep) = flagGatesGood && ~flagCannotStart;
        if flagCannotStart
            lockText = '';   % (the reason already says why it cannot start)
        end
        stepReasons{ithStep} = [attentionText, lockText, stepReasons{ithStep}];
    end

    % 5. You are here (rule R6, ruling RL29), and what is next (RL45)
    hereStep = 0;
    hereGate = 0;
    for ithStep = 1:numStepRows
        thisRow = stepRows(ithStep);
        if flagStepOpen(ithStep) && ~strcmp(stepWords{ithStep}, 'done')
            youAreHere = struct('Kind', 'step', 'Number', thisRow.Number);
            hereStep = ithStep;
            break;
        end
        gateIndex = find(gateNumbers == thisRow.Gate, 1);
        if ~isempty(gateIndex) && ~flagGood(gateIndex)
            youAreHere = struct('Kind', 'gate', 'Number', gateRows(gateIndex).Number);
            hereGate = gateIndex;
            hereStep = ithStep;
            break;
        end
    end
    ladderIndexes = find(flagLadder);
    firstNotDone = ladderIndexes(find(~strcmp(stepWords(flagLadder), 'done'), 1));
    if hereGate > 0 && strcmp(stepWords{hereStep}, 'done')
        % (a gate whose step is done: the gate itself is what is next)
        if strcmp(gateWords{hereGate}, 'failed') && ~isempty(gateRows(hereGate).FixIfNo)
            nextText = sprintf('next: %s', lower(gateRows(hereGate).FixIfNo));
        elseif strcmp(gateRows(hereGate).Check, 'automatic') && ~isempty(gateWords{hereGate})
            nextText = sprintf('next: check "%s"', gateRows(hereGate).Question);
        else
            nextText = sprintf('next: "%s": %s', gateRows(hereGate).Question, gateReasons{hereGate});
        end
    elseif hereStep > 0 && hereGate == 0 && ~isempty(stepWords{hereStep})
        nextText = sprintf('next: %s', lower(stepRows(hereStep).Name));
    elseif hereStep > 0
        % (the gate's own step is not done, or the step has no state: the
        % step is named, with its reason)
        nextText = sprintf('next: %s (%s)', lower(stepRows(hereStep).Name), strtrim(stepReasons{hereStep}));
    elseif isempty(firstNotDone)
        nextText = 'every step is done';
    else
        % (nothing is pointed at, and a step is not done: it is named)
        nextText = sprintf('next: %s (%s)', lower(stepRows(firstNotDone).Name), strtrim(stepReasons{firstNotDone}));
    end
    if any(attention.FlagNeedsRepair)
        nextText = sprintf('%s; needs attention first: %s', nextText, strjoin(unique(attention.Codes(attention.FlagNeedsRepair), 'stable'), ', '));
    end
end

% The state, put together
allSteps = struct('Name', {stepRows.Name}, 'State', stepWords, 'Reason', stepReasons, 'Evidence', stepEvidence, 'FlagOpen', num2cell(flagStepOpen));
allSteps = reshape(allSteps, 1, []);
state = struct();
state.Class = folderClass;
state.Findings = findings;
state.Steps = allSteps(flagLadder);
state.Gates = reshape(struct('Question', {gateRows.Question}, 'State', gateWords, 'FlagHeld', num2cell(flagHeld), 'HeldBy', num2cell(heldBy), ...
    'Reason', gateReasons, 'Evidence', gateEvidence), 1, []);
state.YouAreHere = youAreHere;
state.Next = nextText;
state.NumPassed = numPassed;
% (step 0, the import: decision D037)
importSteps = allSteps(~flagLadder);
if isempty(importSteps)
    state.Import = struct('Name', '', 'State', '', 'Reason', 'The steps table has no step before the ladder.', 'Evidence', '', 'FlagOpen', false);
else
    state.Import = importSteps(1);
end
state.NotKnown = notKnown;
state.Kind = folderKind;
state.Flags = stateFlags;
state.TablesVersion = fcn_INTERNAL_text(tables.Version);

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
    % (no plot: the state, as text)
    fprintf(1, 'Class %s (%s); %d of %d checks passed; %s\n', state.Class, state.Kind, state.NumPassed, numGates, state.Next);
    fprintf(1, '  step 0  %-20s %-12s open %d  %s\n', state.Import.Name, state.Import.State, state.Import.FlagOpen, state.Import.Reason);
    ladderRows = stepRows(flagLadder);
    for ithStep = 1:numel(state.Steps)
        fprintf(1, '  step %d  %-20s %-12s open %d  %s\n', ladderRows(ithStep).Number, state.Steps(ithStep).Name, state.Steps(ithStep).State, ...
            state.Steps(ithStep).FlagOpen, state.Steps(ithStep).Reason);
        gateIndex = find(gateNumbers == ladderRows(ithStep).Gate, 1);
        if ~isempty(gateIndex)
            fprintf(1, '    gate  %-30s %-10s held %d  %s\n', state.Gates(gateIndex).Question, state.Gates(gateIndex).State, ...
                state.Gates(gateIndex).FlagHeld, state.Gates(gateIndex).Reason);
        end
    end
    if ~isempty(state.NotKnown)
        fprintf(1, '  not known: %s\n', strjoin(state.NotKnown, '; '));
    end
end

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',debugStack(1).name,debugStack(1).file); %#ok<UNRCH>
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

%% fcn_INTERNAL_checkTables
function fcn_INTERNAL_checkTables(tables)
% Stops on a word of the tables that is not in the tables' own lists of
% words (ruling RL54): the flag words of the transitions; and what a
% repair row puts an item next to, which must be a state word of that
% kind of item, or ''
% (All the flag words of all the rows are gathered and compared with the
% tables' list in one pass; only when one is not in the list is the table
% walked row by row, to name it. Every word is looked at on every call.)
transitionRows = tables.Transitions;
allFlags = cell(1, 0);
flagFine = true;
for ithRow = 1:numel(transitionRows)
    theseWhen = transitionRows(ithRow).When;
    for ithWhen = 1:numel(theseWhen)
        theseFlags = theseWhen(ithWhen).Flags;
        if iscell(theseFlags)
            allFlags = [allFlags, reshape(theseFlags, 1, [])]; %#ok<AGROW>
        elseif ~isempty(theseFlags)
            allFlags{end+1} = theseFlags; %#ok<AGROW>
        end
    end
end
flagIn = false(size(allFlags));
listFlags = tables.Words.Flags;
for ithEntry = 1:numel(listFlags)
    flagIn = flagIn | strcmp(allFlags, listFlags{ithEntry});
end
if ~all(flagIn)
    flagFine = false;
end
if ~flagFine
    for ithRow = 1:numel(transitionRows)
        for ithWhen = 1:numel(transitionRows(ithRow).When)
            flagNames = fcn_INTERNAL_names(transitionRows(ithRow).When(ithWhen).Flags);
            unknownFlags = setdiff(flagNames, tables.Words.Flags);
            if ~isempty(unknownFlags)
                error('CarMesh3D:badTable', 'The row %s asks for the flag "%s", which is not a word of tables.Words.Flags.', ...
                    transitionRows(ithRow).ID, unknownFlags{1});
            end
        end
    end
    % (the two ways must agree: the table is refused all the same)
    error('CarMesh3D:badTable', 'A flag word of the transitions table is not in tables.Words.Flags.');
end
repairRows = tables.Repairs;
for ithRow = 1:numel(repairRows)
    thisRow = repairRows(ithRow);
    switch thisRow.NextKind
        case 'step'
            itemWords = tables.Words.StepStates;
        case 'gate'
            itemWords = tables.Words.GateStates;
        case ''
            itemWords = cell(1, 0);
        otherwise
            error('CarMesh3D:badTable', 'The repair row %s has NextKind "%s"; it must be step, gate or empty.', thisRow.Code, thisRow.NextKind);
    end
    if ~isempty(thisRow.NextWord) && ~any(strcmp(thisRow.NextWord, itemWords))
        error('CarMesh3D:badTable', 'The repair row %s has NextWord "%s", which is not a state word of its item.', thisRow.Code, thisRow.NextWord);
    end
end
end % Ends fcn_INTERNAL_checkTables

%% fcn_INTERNAL_stepState
function [word, reason, evidence, missingFacts, flagStartNotKnown] = fcn_INTERNAL_stepState(stepRow, facts, words, tables)
% One step's own state from the facts: the word, a sentence, the
% evidence, and the facts the rule needed that are not known (then the
% word is ''). First "is its file saved?" by the step's Key, then, for a
% done step, the causes its row names that make it out of date.
% flagStartNotKnown: true when the fact that is not known is the one that
% says whether the step can start at all (its state could be cannotStart).
missingFacts = cell(1, 0);
flagStartNotKnown = false;
evidence = '';
isThere = facts.Files.Exists;
flagMesh = isequal(isThere.Mesh, true);
if ~flagMesh && isequal(stepRow.FlagOnLadder, true)
    % With no built mesh no step of the ladder can start (ruling RL29)
    word = 'cannotStart';
    reason = 'No mesh yet: import the model first.';
    evidence = 'Files.Exists.Mesh 0.';
    return;
end
switch stepRow.Key
    case 'importModel'
        if flagMesh
            word = 'done';
            reason = 'The model is imported: the mesh exists.';
            evidence = 'Files.Exists.Mesh 1.';
        else
            % (its inputs, the script and the parameters: ruling RL53)
            flagInputs = fcn_INTERNAL_knownFlag(fcn_INTERNAL_need(facts, 'Flags'), 'importInputsExist');
            if isempty(flagInputs)
                word = '';
                flagStartNotKnown = true;
                missingFacts = {'Flags.importInputsExist'};
                reason = 'Not known: whether the vehicle''s script and parameters exist (Flags.importInputsExist).';
            elseif ~flagInputs
                word = 'cannotStart';
                reason = 'The vehicle''s script or its parameters file does not exist: there is nothing to import with.';
                evidence = 'Files.Exists.Mesh 0, Flags.importInputsExist 0.';
            else
                word = 'notDone';
                reason = 'No mesh yet: import the model.';
                evidence = 'Files.Exists.Mesh 0, Flags.importInputsExist 1.';
            end
        end
    case 'chooseVehicle'
        word = 'done';
        reason = sprintf('The vehicle is chosen: %s.', fcn_INTERNAL_text(fcn_INTERNAL_need(facts, 'ID')));
        evidence = sprintf('Files.Exists.Mesh %d.', flagMesh);
    case 'turnFaces'
        % (ruling RL48: a script known not to replay saved flips makes
        % the step impossible to start; one from a body style is not judged)
        if ~isequal(fcn_INTERNAL_need(facts, 'FlagScriptFactsKnown'), true)
            word = '';
            flagStartNotKnown = true;
            missingFacts = {'ScriptReplaysFlips'};
            reason = 'Not known: whether the vehicle''s script replays saved flips (ScriptReplaysFlips).';
        elseif ~isequal(fcn_INTERNAL_need(facts, 'ScriptReplaysFlips'), true) && ~isequal(fcn_INTERNAL_need(facts, 'ScriptFromBodyStyle'), true)
            word = 'cannotStart';
            reason = ['The vehicle''s script does not replay saved flips, so faces turned here would not reach the built mesh. ' ...
                'The script must be regenerated first (finding ON10).'];
            evidence = 'ScriptReplaysFlips 0, ScriptFromBodyStyle 0.';
        elseif ~isequal(isThere.FaceFlips, true)
            word = 'notDone';
            reason = 'No face flips saved yet (none may be needed).';
            evidence = 'Files.Exists.FaceFlips 0.';
        else
            word = 'done';
            reason = 'Face flips saved.';
            evidence = 'Files.Exists.FaceFlips 1.';
        end
    case 'buildMesh'
        word = 'done';
        reason = 'Built.';
        evidence = sprintf('Files.Exists.Mesh %d.', flagMesh);
    case 'nameLamps'
        % (today's rule: every lamp face has a kind)
        lamps = fcn_INTERNAL_need(facts, 'Lamps');
        if ~isequal(fcn_INTERNAL_need(lamps, 'FlagCountsKnown'), true)
            word = '';
            missingFacts = {'Lamps.FlagEveryLampHasKind'};
            reason = 'Not known: the lamp faces were not counted (Lamps.FlagEveryLampHasKind).';
        else
            numLamp = fcn_INTERNAL_need(lamps, 'NumLampFaces');
            numWithout = fcn_INTERNAL_need(lamps, 'NumWithoutKind');
            if isequal(fcn_INTERNAL_need(lamps, 'FlagEveryLampHasKind'), true)
                word = 'done';
                reason = sprintf('%d lamp faces, every one with a kind.', numLamp);
            elseif numLamp > 0 || numWithout > 0
                word = 'notDone';
                reason = sprintf('%d lamp faces with a kind; %d light faces without one.', numLamp, numWithout);
            else
                word = 'notDone';
                reason = 'Paint which lamp is which.';
            end
            evidence = sprintf('Lamps.NumLampFaces %d, Lamps.NumWithoutKind %d.', numLamp, numWithout);
        end
    case 'wireLamps'
        if ~isequal(isThere.LampFunctions, true)
            word = 'notDone';
            reason = 'No lamp functions saved yet.';
        else
            word = 'done';
            reason = 'Lamp functions saved.';
        end
        evidence = sprintf('Files.Exists.LampFunctions %d.', isequal(isThere.LampFunctions, true));
    case 'reviewGates'
        % (ruling RL27: one question of the review or more is answered;
        % the gates' own answers, in the same file, do not count)
        numAnswered = fcn_INTERNAL_need(fcn_INTERNAL_need(facts, 'Review'), 'NumReviewAnswered');
        if ~(isnumeric(numAnswered) && isscalar(numAnswered)) || isnan(numAnswered)
            word = '';
            missingFacts = {'Review.NumReviewAnswered'};
            reason = 'Not known: the review''s answers were not counted (Review.NumReviewAnswered).';
        elseif numAnswered >= 1
            word = 'done';
            reason = 'Reviewed.';
            evidence = sprintf('Review.NumReviewAnswered %d.', numAnswered);
        else
            word = 'notDone';
            reason = 'Not reviewed yet.';
            evidence = 'Review.NumReviewAnswered 0.';
        end
    case 'saveToLibrary'
        % (nothing uncommitted: the flag "a working copy with changes")
        flagChanges = fcn_INTERNAL_knownFlag(fcn_INTERNAL_need(facts, 'Flags'), 'workingCopyWithChanges');
        if isempty(flagChanges)
            word = '';
            missingFacts = {'Flags.workingCopyWithChanges'};
            reason = 'Not known: this folder was not compared with the library (Flags.workingCopyWithChanges).';
        elseif ~flagChanges
            word = 'done';
            reason = 'Nothing to commit.';
            evidence = 'Flags.workingCopyWithChanges is false.';
        else
            word = 'notDone';
            % (the files that differ or are only here, and the files only the library has)
            commitFacts = fcn_INTERNAL_need(facts, 'Commit');
            numChanged = numel(fcn_INTERNAL_names(fcn_INTERNAL_need(commitFacts, 'ChangedFiles'))) ...
                + numel(fcn_INTERNAL_names(fcn_INTERNAL_need(commitFacts, 'OnlyInLibrary')));
            if numChanged > 0
                reason = sprintf('%d file(s) not committed.', numChanged);
            else
                reason = 'Files not committed.';
            end
            evidence = 'Flags.workingCopyWithChanges is true.';
        end
    otherwise
        error('CarMesh3D:badTable', 'The steps table has a step with the key "%s"; fcn_CarMesh3D_processDecide has no rule for it.', stepRow.Key);
end

% A done step: is it out of date by one of the causes its row names?
if strcmp(word, 'done')
    causes = fcn_INTERNAL_names(stepRow.OutOfDateBy);
    flagOut = false;
    for ithCause = 1:numel(causes)
        [flagThisOut, flagThisKnown, outText, outEvidence, neededFact, currentText] = fcn_INTERNAL_outOfDate(causes{ithCause}, facts, words, tables);
        if ~flagThisKnown
            missingFacts{end+1} = neededFact; %#ok<AGROW>
        elseif flagThisOut && ~flagOut
            flagOut = true;
            word = 'outOfDate';
            reason = outText;
            evidence = outEvidence;
        elseif ~flagOut
            if ~isempty(currentText)
                reason = currentText;
            end
            evidence = strtrim([evidence ' ' outEvidence]);
        end
    end
    if flagOut
        missingFacts = cell(1, 0);   % (one cause that holds settles it)
    elseif ~isempty(missingFacts)
        word = '';
        reason = sprintf('Not known whether this step is out of date: not known: %s.', strjoin(missingFacts, '; '));
    end
end
end % Ends fcn_INTERNAL_stepState

%% fcn_INTERNAL_outOfDate
function [flagOut, flagKnown, outText, outEvidence, neededFact, currentText] = fcn_INTERNAL_outOfDate(cause, facts, words, tables)
% One cause of "out of date" (the names of the steps table's OutOfDateBy):
% does it hold; is that known; the sentence and the evidence when it
% holds; the fact that is missing when it is not known; and a sentence
% for the step when it is known not to hold ('' for none). Every cause is
% a comparison of what files hold, never of their times (rule R8). Every
% twin ("...Known") is read as it is: none has a default.
flagOut = false;
flagKnown = true;
outText = '';
outEvidence = '';
neededFact = '';
currentText = '';
switch cause
    case 'Covers'
        faceFlips = fcn_INTERNAL_need(facts, 'FaceFlips');
        savedAgainst = fcn_INTERNAL_text(fcn_INTERNAL_need(faceFlips, 'CoversFingerprint'));
        if ~isequal(fcn_INTERNAL_need(faceFlips, 'FlagRecordIsCurrentKnown'), true)
            % (the record is there and cannot be read: not "no record")
            flagKnown = false;
            neededFact = 'FaceFlips.FlagRecordIsCurrent';
        elseif ~isequal(fcn_INTERNAL_need(faceFlips, 'FlagRecordIsCurrent'), true) || isempty(savedAgainst)
            % (no record, or a record of other flips: the flips are taken
            % as saved against the labels as they are, and the covers are
            % not read; rulings CG18, CG30, RL42)
            outEvidence = 'No record of the covers the flips were saved against.';
        elseif ~isequal(fcn_INTERNAL_need(facts, 'LabelFingerprintsKnown'), true)
            flagKnown = false;
            neededFact = 'LabelFingerprints.Covers';
        else
            coversNow = fcn_INTERNAL_text(facts.LabelFingerprints.Covers);
            outEvidence = sprintf('Covers: the flips were saved against %s, the covers are %s.', savedAgainst, coversNow);
            if ~strcmp(savedAgainst, coversNow)
                flagOut = true;
                outText = 'The labels changed after the face flips were saved: the covers (which faces are glass or lamp) are not the same.';
            end
        end
    case 'BuildInputs'
        buildRecord = fcn_INTERNAL_need(facts, 'BuildRecord');
        if ~isequal(fcn_INTERNAL_need(facts, 'FlagBuildRecordKnown'), true)
            % (the record is there and cannot be read: not "no record")
            flagKnown = false;
            neededFact = 'BuildRecord';
        elseif isempty(buildRecord) || ~isstruct(buildRecord)
            outEvidence = 'No record of the build''s inputs.';
            currentText = 'Built. There is no record of what it was built from to compare with.';
        elseif ~isequal(fcn_INTERNAL_need(facts, 'FlagFingerprintsKnown'), true)
            % (a watched file is there and could not be fingerprinted)
            flagKnown = false;
            neededFact = 'Fingerprints';
        else
            % (the inputs: the five the tables give for the build's step,
            % Steps.BuildInputs, each compared when the record of the
            % build holds it: ruling RL66)
            stepRows = tables.Steps;
            buildRow = stepRows(strcmp({stepRows.Key}, words.BuildKey));
            if isempty(buildRow)
                error('CarMesh3D:badTable', 'The steps table has no step with the key "%s", whose record the build''s inputs are compared with.', words.BuildKey);
            end
            inputNames = unique(fcn_INTERNAL_names(buildRow(1).BuildInputs), 'stable');
            fingerprints = fcn_INTERNAL_need(facts, 'Fingerprints');
            changedWords = cell(1, 0);
            parts = cell(1, 0);
            numCompared = 0;
            for ithInput = 1:numel(inputNames)
                thisName = inputNames{ithInput};
                if ~isfield(buildRecord, thisName)
                    continue;   % (not an input of the build: the record does not hold it)
                end
                numCompared = numCompared + 1;
                current = fcn_INTERNAL_text(fcn_INTERNAL_need(fingerprints, thisName));
                if ~strcmp(fcn_INTERNAL_text(buildRecord(1).(thisName)), current)
                    if isfield(words.Inputs, thisName)
                        changedWords{end+1} = words.Inputs.(thisName); %#ok<AGROW>
                    else
                        changedWords{end+1} = thisName; %#ok<AGROW>
                    end
                    parts{end+1} = sprintf('%s: built from %s, is %s', thisName, fcn_INTERNAL_text(buildRecord(1).(thisName)), current); %#ok<AGROW>
                end
            end
            if isempty(changedWords)
                outEvidence = sprintf('Each of the %d input(s) the build record holds is as it was.', numCompared);
            else
                flagOut = true;
                outText = sprintf('Changed since the last build: %s. Build again.', strjoin(changedWords, ', '));
                outEvidence = [strjoin(parts, '; ') '.'];
            end
        end
    case 'ReviewAnswers'
        review = fcn_INTERNAL_need(facts, 'Review');
        if ~isequal(fcn_INTERNAL_need(review, 'FlagAnswersMatchKnown'), true)
            flagKnown = false;
            neededFact = 'Review.FlagAnswersMatch';
        elseif ~isequal(fcn_INTERNAL_need(review, 'FlagAnswersMatch'), true)
            flagOut = true;
            outText = 'The mesh changed after the review.';
            outEvidence = 'Review.FlagAnswersMatch is false.';
        else
            outEvidence = 'Review.FlagAnswersMatch is true.';
        end
    case 'LampUnits'
        lamps = fcn_INTERNAL_need(facts, 'Lamps');
        fromLabels = fcn_INTERNAL_need(lamps, 'UnitsFromLabels');
        inFile = fcn_INTERNAL_need(lamps, 'UnitsInFile');
        if ~isequal(fcn_INTERNAL_need(lamps, 'FlagUnitsKnown'), true) || ~iscellstr(fromLabels) || ~iscellstr(inFile) %#ok<ISCLSTR>
            % (not worked out, or lists that are not lists of names)
            flagKnown = false;
            neededFact = 'Lamps.UnitsFromLabels, Lamps.UnitsInFile';
        else
            newUnits = setdiff(fromLabels, inFile);
            goneUnits = setdiff(inFile, fromLabels);
            if isempty(newUnits) && isempty(goneUnits)
                currentText = 'Lamp functions saved, for every lamp.';
                outEvidence = sprintf('The file names the %d lamp unit(s) the labels give.', numel(fromLabels));
            else
                parts = cell(1, 0);
                if ~isempty(newUnits)
                    parts{end+1} = sprintf('new lamp(s) with no functions: %s', strjoin(reshape(newUnits, 1, []), ', '));
                end
                if ~isempty(goneUnits)
                    parts{end+1} = sprintf('lamp(s) no longer in the labels: %s', strjoin(reshape(goneUnits, 1, []), ', '));
                end
                flagOut = true;
                outText = sprintf('The lamps changed: %s. Wire the lamps again and save.', strjoin(parts, '; '));
                outEvidence = [strjoin(parts, '; ') '.'];
            end
        end
    otherwise
        error('CarMesh3D:badTable', 'The steps table names the cause "%s" in OutOfDateBy; fcn_CarMesh3D_processDecide has no rule for it.', cause);
end
end % Ends fcn_INTERNAL_outOfDate

%% fcn_INTERNAL_checkedGate
function [word, reason, evidence, missingFacts] = fcn_INTERNAL_checkedGate(gateRow, facts, factIndex, flagWorkedOut, flagWaitKnown, waitText, words)
% The own state of a gate that has an automatic check and a saved answer
% (rules R1, R2, R4; RR4 and RR7 of the tables), from its entry of
% facts.Gate
missingFacts = cell(1, 0);
gateFacts = facts.Gate(factIndex);
answer = fcn_INTERNAL_text(gateFacts.Answer);
answerFingerprint = fcn_INTERNAL_text(gateFacts.AnswerFingerprint);
checkFingerprint = fcn_INTERNAL_text(gateFacts.Fingerprint);
checkText = strtrim(fcn_INTERNAL_text(gateFacts.CheckText));
flagRan = isequal(gateFacts.Ran, true);
flagPass = flagRan && isequal(gateFacts.Pass, true);
flagAnswered = ~isempty(answer);
flagSkipped = isequal(gateFacts.FlagSkipped, true);
problem = fcn_INTERNAL_text(gateFacts.Problem);

evidence = sprintf('Check: ran %d, passed %d, fingerprint "%s". Answer: "%s", fingerprint "%s"', flagRan, flagPass, checkFingerprint, answer, answerFingerprint);
answeredBy = strtrim(sprintf('%s %s', fcn_INTERNAL_text(gateFacts.Who), fcn_INTERNAL_text(gateFacts.When)));
if flagAnswered && ~isempty(answeredBy)
    evidence = sprintf('%s, by %s', evidence, answeredBy);
end
evidence = [evidence '.'];

% (what the answer rests on, in words: rule R9, the table's RestsOn)
restNames = fcn_INTERNAL_names(gateRow.RestsOn);
restParts = cell(1, 0);
for ithRest = 1:numel(restNames)
    if isfield(words.Rests, restNames{ithRest})
        restParts{end+1} = words.Rests.(restNames{ithRest}); %#ok<AGROW>
    else
        restParts{end+1} = restNames{ithRest}; %#ok<AGROW>
    end
end
if isempty(restParts)
    restText = 'what it rested on';
else
    restText = strjoin(restParts, ' or ');
end
if flagSkipped
    whyNotRun = 'the automatic check was skipped';
elseif isempty(problem)
    whyNotRun = 'the automatic check did not run';
else
    whyNotRun = sprintf('the check could not run: %s', problem);
end

% The saved answers are there and could not be read: no state (RL38)
if ~isequal(fcn_INTERNAL_need(fcn_INTERNAL_need(facts, 'Answers'), 'FlagKnown'), true)
    word = '';
    missingFacts = {'Answers (Gate.Answer)'};
    reason = 'Not known: the saved answers could not be read (Answers.FlagKnown).';
    return;
end
% An answer that carries no fingerprint can be matched with no check: it
% is stale whatever the check did, a fact of the answer alone (RL41)
if flagAnswered && isempty(answerFingerprint)
    word = 'stale';
    reason = 'Your answer has no fingerprint to compare with (Check again).';
    return;
end
% The answer rests on a fingerprint of the labels, and those are not
% known (with no usable stage-1 cache: rulings CG26, RL23): no state
labelRests = intersect(restNames, words.RestsOnLabels, 'stable');
if ~isempty(labelRests) && ~isequal(fcn_INTERNAL_need(facts, 'LabelFingerprintsKnown'), true)
    word = '';
    missingFacts = strcat({'LabelFingerprints.'}, reshape(labelRests, 1, []));
    reason = sprintf('Not known: this gate''s answer rests on %s, which could not be worked out (%s).', restText, strjoin(missingFacts, ', '));
    return;
end
% It waits for a gate or step whose own state is not known: whether it is
% worked out is then not known either (RL40)
if ~flagWaitKnown && flagWorkedOut
    word = '';
    reason = 'Not known: this check waits for a step or gate whose own state is not known.';
    return;
end
% It has an answer, and its check did not run: whether the answer is
% stale cannot be told without the check's fingerprint (RL52)
if flagAnswered && ~flagRan
    word = '';
    missingFacts = {sprintf('Gate(%d).Ran', factIndex)};
    reason = sprintf('Not known: this gate has an answer, and %s, so whether the answer still holds cannot be told (%s).', whyNotRun, missingFacts{1});
    return;
end

human = 'not answered yet (Check)';
if flagAnswered && ~strcmp(answerFingerprint, checkFingerprint)
    word = 'stale';
    human = sprintf('your answer is out of date: %s changed since (Check again)', restText);
elseif ~flagWorkedOut
    % (waiting: not checked, answered or not)
    word = 'notChecked';
    reason = waitText;
    return;
elseif ~flagRan
    % (worked out, no answer, and the check did not run on the mesh it is
    % about: what it would say is not known; rulings RL28, RL36)
    word = '';
    missingFacts = {sprintf('Gate(%d).Ran', factIndex)};
    reason = sprintf('Not known: %s (%s).', whyNotRun, missingFacts{1});
    return;
elseif flagPass && strcmp(answer, 'Yes')
    word = 'passed';
    human = 'you answered Yes';
elseif strcmp(answer, 'No') || (~flagPass && flagAnswered)
    word = 'failed';
    human = sprintf('you answered %s', answer);
else
    word = 'notChecked';
    if flagAnswered
        human = sprintf('you answered %s', answer);
    end
end

% (what the check found, then the person's answer, as today's window)
if flagPass && isempty(checkText)
    reason = sprintf('Automatic check passed; %s.', human);
elseif flagPass
    reason = sprintf('%s; %s.', checkText, human);
elseif isempty(checkText)
    reason = sprintf('Automatic check not passed; %s.', human);
else
    reason = sprintf('Automatic check not passed: %s; %s.', checkText, human);
end
end % Ends fcn_INTERNAL_checkedGate

%% fcn_INTERNAL_impliedGate
function [word, reason, evidence, missingFacts] = fcn_INTERNAL_impliedGate(gateRow, stepRow, stepWord, facts)
% The own state of a gate whose check is not built (rule R3, rulings RL2
% and RL3): implied when everything its row asks holds, in the row's
% order; the first that does not hold gives the reason. A need that rests
% on a step whose state is not known, or on a fact that is not known,
% gives no state ('').
missingFacts = cell(1, 0);
needs = fcn_INTERNAL_names(gateRow.ImpliedNeeds);
word = 'implied';
reason = sprintf('Implied: "%s" is done. This gate''s own check is still to be built.', stepRow.Name);
evidence = sprintf('Needs: %s.', fcn_INTERNAL_list(needs));
for ithNeed = 1:numel(needs)
    switch needs{ithNeed}
        case 'stepDone'
            if isempty(stepWord)
                word = '';
                reason = sprintf('Not known: this gate follows "%s", whose own state is not known.', stepRow.Name);
            elseif ~strcmp(stepWord, 'done')
                word = 'notChecked';
                reason = sprintf('This check is still to be built: it passes once "%s" is done.', stepRow.Name);
            end
        case 'reviewApproved'
            if ~isequal(fcn_INTERNAL_need(fcn_INTERNAL_need(facts, 'Answers'), 'FlagKnown'), true)
                word = '';
                missingFacts = {'Answers (Review.FlagApproved)'};
                reason = 'Not known: the saved answers could not be read (Answers.FlagKnown).';
            elseif ~isequal(fcn_INTERNAL_need(fcn_INTERNAL_need(facts, 'Review'), 'FlagApproved'), true)
                word = 'notChecked';
                reason = 'Reviewed, not approved: approve it in the V&V Summary.';
            end
        case 'approvalRestsOnCurrent'
            review = fcn_INTERNAL_need(facts, 'Review');
            if ~isequal(fcn_INTERNAL_need(fcn_INTERNAL_need(facts, 'Answers'), 'FlagKnown'), true)
                word = '';
                missingFacts = {'Answers (Review.FlagRestedOnMatches)'};
                reason = 'Not known: the saved answers could not be read (Answers.FlagKnown).';
            elseif ~isequal(fcn_INTERNAL_need(review, 'FlagRestedOnKnown'), true)
                word = 'notChecked';
                reason = 'Approved, but the approval does not record the answers it rested on: approve it again.';
            elseif ~isequal(fcn_INTERNAL_need(review, 'FlagRestedOnMatches'), true)
                word = 'notChecked';
                reason = 'Approved, but the answers changed since the approval: approve it again.';
            end
        otherwise
            error('CarMesh3D:badTable', 'Gate %d needs "%s" to be implied; fcn_CarMesh3D_processDecide has no rule for it.', gateRow.Number, needs{ithNeed});
    end
    if ~strcmp(word, 'implied')
        evidence = sprintf('Needs: %s. Not met: %s.', fcn_INTERNAL_list(needs), needs{ithNeed});
        break;
    end
end
end % Ends fcn_INTERNAL_impliedGate

%% fcn_INTERNAL_readFindings
function [stepNext, gateNext, attention] = fcn_INTERNAL_readFindings(findings, tables)
% What the findings ask of the state, read from their rows of the repair
% table: the word a row puts a step or a gate next to (NextKind,
% NextNumber, NextWord; a row with no word asks nothing: ruling RL49);
% and, per finding, the steps it touches, its words, and whether its row
% needs a repair. A finding that is no row of the table stops the
% function: it is never taken as "asks nothing".
stepNext = struct('Numbers', zeros(1, 0), 'Words', {cell(1, 0)}, 'Codes', {cell(1, 0)});
gateNext = stepNext;
attention = struct('Codes', {cell(1, 0)}, 'Texts', {cell(1, 0)}, 'Steps', {cell(1, 0)}, 'FlagNeedsRepair', false(1, 0));
repairRows = tables.Repairs;
stepRows = tables.Steps;
for ithFinding = 1:numel(findings)
    thisFinding = findings(ithFinding);
    thisRow = repairRows(strcmp({repairRows.Code}, thisFinding.Code));
    if isempty(thisRow)
        error('CarMesh3D:badInput', 'The finding %s is not a row of the repair table given.', fcn_INTERNAL_text(thisFinding.Code));
    end
    thisRow = thisRow(1);
    touched = reshape(thisFinding.Steps, 1, []);
    attention.Codes{end+1} = thisFinding.Code;
    attention.Texts{end+1} = fcn_INTERNAL_text(thisFinding.Text);
    attention.Steps{end+1} = touched;
    attention.FlagNeedsRepair(end+1) = isequal(thisRow.FlagNeedsRepair, true);
    if isempty(thisRow.NextWord)
        continue;
    end
    numbers = reshape(thisRow.NextNumber, 1, []);
    switch thisRow.NextKind
        case 'step'
            if isempty(numbers) || isequal(numbers, 0)
                numbers = touched;
            end
            for oneNumber = numbers
                stepNext.Numbers(end+1) = oneNumber;
                stepNext.Words{end+1} = thisRow.NextWord;
                stepNext.Codes{end+1} = thisFinding.Code;
            end
        case 'gate'
            if isempty(numbers) || isequal(numbers, 0)
                % (the gate the evidence names: the gate of each step touched)
                numbers = zeros(1, 0);
                for oneStep = touched
                    thisStep = stepRows([stepRows.Number] == oneStep);
                    if ~isempty(thisStep) && thisStep(1).Gate > 0
                        numbers(end+1) = thisStep(1).Gate; %#ok<AGROW>
                    end
                end
            end
            for oneNumber = numbers
                gateNext.Numbers(end+1) = oneNumber;
                gateNext.Words{end+1} = thisRow.NextWord;
                gateNext.Codes{end+1} = thisFinding.Code;
            end
    end
end
end % Ends fcn_INTERNAL_readFindings

%% fcn_INTERNAL_gateHolds
function textOut = fcn_INTERNAL_gateHolds(gateRow)
% What must happen to a gate for the ladder to go on, for a sentence: a
% gate with a check is answered Yes; a gate with none cannot be answered,
% it holds once what it follows is in order
if strcmp(gateRow.Check, 'automatic')
    textOut = sprintf('"%s" is answered Yes', gateRow.Question);
else
    textOut = sprintf('the gate "%s" holds (it has no check of its own: it follows its step)', gateRow.Question);
end
end % Ends fcn_INTERNAL_gateHolds

%% fcn_INTERNAL_gateNumbers
function gateNumbers = fcn_INTERNAL_gateNumbers(facts, tables)
% The number of the gate each entry of facts.Gate is about: the gate of
% the table whose Key is the entry's Key. 0 when no gate has that Key: an
% entry is never taken by its place in the list. (The same rule as in
% fcn_CarMesh3D_processClassify, written twice because neither function
% may call another: constraint AC4.)
gateRows = tables.Gates;
gateKeys = {gateRows.Key};
gateFacts = fcn_INTERNAL_need(facts, 'Gate');
gateNumbers = zeros(1, numel(gateFacts));
for ithGate = 1:numel(gateFacts)
    thisKey = fcn_INTERNAL_text(gateFacts(ithGate).Key);
    match = find(strcmp(gateKeys, thisKey) & ~cellfun(@isempty, gateKeys), 1);
    if ~isempty(thisKey) && ~isempty(match)
        gateNumbers(ithGate) = gateRows(match).Number;
    end
end
end % Ends fcn_INTERNAL_gateNumbers

%% fcn_INTERNAL_knownFlag
function value = fcn_INTERNAL_knownFlag(factFlags, name)
% One flag of facts.Flags as true or false, or [] when it is not known:
% the structure has no such field, its twin "<name>Known" is missing or
% not true, or its value is not one logical true or false
value = [];
if isstruct(factFlags) && isscalar(factFlags) && isfield(factFlags, name) && isfield(factFlags, [name 'Known']) ...
        && isequal(factFlags.([name 'Known']), true) && islogical(factFlags.(name)) && isscalar(factFlags.(name))
    value = factFlags.(name);
end
end % Ends fcn_INTERNAL_knownFlag

%% fcn_INTERNAL_need
function value = fcn_INTERNAL_need(oneStructure, name)
% A field's value. A field that is not there stops the function: no
% default ever stands in for a fact or for its twin "...Known" (RL45)
if isstruct(oneStructure) && isscalar(oneStructure) && isfield(oneStructure, name)
    value = oneStructure.(name);
else
    error('CarMesh3D:badInput', ['The facts do not hold "%s", which a rule of fcn_CarMesh3D_processDecide reads. ' ...
        'fcn_CarMesh3D_processClassify classes such facts error (ERR00): decide is given the class it returns.'], name);
end
end % Ends fcn_INTERNAL_need

%% fcn_INTERNAL_text
function textOut = fcn_INTERNAL_text(value)
% A value as a row of characters: char as it is, one string as char,
% anything else as ''
if ischar(value)
    textOut = reshape(value, 1, []);
elseif isstring(value) && isscalar(value) && ~ismissing(value)
    textOut = char(value);
else
    textOut = '';
end
end % Ends fcn_INTERNAL_text

%% fcn_INTERNAL_names
function names = fcn_INTERNAL_names(value)
% A list of names as a 1 by N cell array of char (1 by 0 when empty or
% not a list of names)
if ischar(value) && ~isempty(value)
    names = {reshape(value, 1, [])};
elseif iscellstr(value) || isstring(value)
    names = reshape(cellstr(value), 1, []);
else
    names = cell(1, 0);
end
end % Ends fcn_INTERNAL_names

%% fcn_INTERNAL_list
function textOut = fcn_INTERNAL_list(names)
% Names joined by commas; "none" for an empty list
if isempty(names)
    textOut = 'none';
else
    textOut = strjoin(reshape(names, 1, []), ', ');
end
end % Ends fcn_INTERNAL_list
