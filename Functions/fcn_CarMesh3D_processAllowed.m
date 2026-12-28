function [flagAllowed, reason] = fcn_CarMesh3D_processAllowed(state, actionKey, options)
% fcn_CarMesh3D_processAllowed
% Says whether an action is allowed in a given state of the process, and
% why. It is read from the transitions table
% (Documents/Documentation_CarMesh3D_processStructure.md, section 6.9;
% the table as data is in fcn_CarMesh3D_processSteps, whose header gives
% the rules of reading RR1 to RR7 that this function follows). An action
% that is not a row of the table is refused (theme TH5 of the design
% file). NOTHING IS LEFT FOR THE CALLER TO CHECK (ruling RL19): what the
% state does not show is refused, with the reason.
%
% WHETHER AN ACTION MAY RUN IS THIS FUNCTION'S ANSWER, AND ONLY ITS
% ANSWER (ruling RL50, RR6). state.Steps(n).FlagOpen is the ladder alone:
% it never says whether an action may run. A window draws the ladder from
% FlagOpen and enables a button only from this function.
%
% This function is PURE, as fcn_CarMesh3D_processDecide and
% fcn_CarMesh3D_processClassify are (constraint AC4; ruling RL43): it
% reads no file and no folder, no time, no preference, no setting of the
% environment and no stored value, opens no window, and calls no other
% function of this repo. The same state, action and tables always give
% the same answer. For that reason it leaves out the lines of the IVSG
% template that read the debug settings.
%
% THE TABLES ARE AN INPUT (ruling CG4 of section 11.9): whoever calls
% this function hands them over as Tables=. Without them it stops with
% the error CarMesh3D:noTables. A WORD OF THE TABLES THAT IS NOT IN
% tables.Words, or a condition (a field of When) this function has no
% rule for, stops it with the error CarMesh3D:badTable: nothing is
% ignored (ruling RL54). A state made with tables of another Version is
% refused (state.TablesVersion).
%
% HOW THE TABLE IS READ (RR5 of the tables' header)
%   a. The rows: every row of tables.Transitions whose Table is
%      'transition' and whose ActionKeys hold the action's key. None: the
%      action is refused.
%   b. The folder's class (state.Class) must be among the row's Classes.
%   c. THE CLASS RULE (section 6.8, fail closed; ruling RL21): a finding
%      of the state locks the actions on the steps it touches, but only
%      when its row of the repair table has FlagNeedsRepair true, and
%      never the action named in its own ClearedBy, nor the action
%      'repair'. The steps an action is on: the alternative's Step when
%      it has one, else the row's Steps, else (a row about a gate, such
%      as answering it) the step of the Target gate.
%      AN ACTION ON A STEP THAT CANNOT START IS REFUSED (ruling RL48), and
%      so is an action on a step or a gate that has NO STATE (a fact its
%      rule needs is not known: rulings RL28, RL45; RR7), the answering
%      of a gate with no state included. (The repair action is judged by
%      its finding, below, not by these.)
%   d. Of the row's alternatives (When), those whose ActionKey is '' or
%      the action's key are taken. If one of them has a Mode, the caller
%      must name a mode, and only the alternative with that Mode is
%      used: no mode named is refused (ruling RL20). The row allows the
%      action when ALL conditions of one alternative taken hold:
%        - every gate of GatesPassed is 'passed' and not held; every
%          gate of GatesPassedOrImplied is 'passed' or 'implied' and not
%          held (RR1: a held gate never satisfies either, whatever its
%          own state underneath; a FlagHeld that is not a plain false
%          reads as held); every step of StepsDone is 'done';
%        - FlagTargetGateNotHeld: the Target gate is not held;
%          FlagTargetStepDone: the Target gate's step is 'done';
%          FlagTargetGateAutomatic: the Target gate's Check is
%          'automatic' (ruling RL26);
%        - every word of Flags is true (e, below).
%   e. A flag word is read from state.Flags.<word>: true, false, or
%      "not known" (the field is missing, empty, or not one logical
%      value). NOT KNOWN IS REFUSED, and the reason names the flag.
%      The one flag that is not a fact of the folder is 'findingPresent',
%      for the repair action. It is true when the finding named by Target
%      (its code, as text) is a row of the repair table with a RepairKey,
%      and is PRESENT: among state.Findings; or among the Notices handed
%      in, and then ONLY for a row whose FoundBy is 'health' (ruling
%      RL44: a caller cannot make any other finding present by naming
%      it). A REPAIR THAT CANNOT RUN YET IS REFUSED HERE, by the table
%      (ruling RL67): when that row has a RefusedReason, the repair is
%      refused and the reason gives those words (ON01: "making the
%      stage-1 cache alone is not built yet (P7)"). When that row has
%      FlagNeedsStepGates true (the repair changes
%      a step's own file), the repair also needs the gates of each step
%      of the row's Steps, as that step's own save does: every gate of
%      its OpenWhenGates passed or implied and not held (ruling RL51).
%   f. Allowed by one row is allowed. Otherwise refused, and the
%      'forbidden' row with the action's key (or 'anyWrite', for an
%      action that writes) whose RefusedWhen fits gives the reason:
%      'classError' (the class is error), 'targetGateHeld',
%      'gateNotPassed' (one of the row's RefusedGate is not 'passed', or
%      is held), 'libraryWriteNotCommit' (the folder is the library's
%      copy, and the action writes and is one for a working copy).
%      'writerRefusesData' is not something a state shows: the L1 writer
%      refuses such data itself. When no forbidden row fits, the reason
%      says which condition did not hold. A commit held by
%      'libraryUnchanged' names a finding as the way on only when the
%      state holds it (ON08, ON11; ruling RL47); when it holds neither
%      and the flag is not known, the reason says that the library was
%      not given or could not be compared.
%
% NO OVERRIDE. The contract lists an input FlagOverride. Decision D015
% (Q154 A) says there is no exception to the ladder's rule, so the input
% is kept and changes nothing: with FlagOverride true the answer is the
% same, and the reason ends with "No override exists (D015)."
%
% FORMAT:
%
%       [flagAllowed, reason] = fcn_CarMesh3D_processAllowed(state, actionKey, Tables=tables, ...
%           (Target=target), (Mode=mode), (Notices=findings), (FlagOverride=false), (FigNum=figNum))
%
% INPUTS:
%
%      state: the state of a folder, as fcn_CarMesh3D_processDecide
%      returns it (with its fields Kind, Flags and TablesVersion).
%
%      actionKey: the action's key, as in the transitions table's
%      ActionKeys: 'makeWorkingCopy', 'saveLabelEdits', 'answerGate',
%      'saveFaceFlips', 'build', 'saveLampFunctions', 'approveReview',
%      'commit', 'discard', 'repair', 'setAside', 'resume',
%      'importModel', 'saveReviewAnswers'.
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Tables: the tables of the process, as fcn_CarMesh3D_processSteps
%      returns them. NEEDED: without it the function stops with the error
%      CarMesh3D:noTables.
%
%      Target: what the action is about, where the table's conditions
%      need it: for 'answerGate' the number of the gate; for 'repair' the
%      code of the finding, as text ('ON06'). [] (default) for none: an
%      action whose row asks about it is then refused.
%
%      Mode: for 'saveLabelEdits': 'markCovers' (the painter as step 1's
%      editor) or 'nameLamps' (as step 4's). It must be named for a row
%      that has modes. '' (default): none.
%
%      Notices: the notices of the folder-health check, handed in by the
%      caller for a repair (ON02, which is never among a state's
%      findings: D022, rulings RL25, RL44). A structure array with the
%      field Code. A code whose repair row is not found by the health
%      check is not made present by being listed here. [] (default): none.
%
%      FlagOverride: kept for the contract; changes nothing (see above).
%
%      FigNum: if given (and not -1), the answer is printed. Nothing is
%      plotted. -1 prints nothing (fast mode: the inputs' classes are not
%      checked).
%
% OUTPUTS:
%
%      flagAllowed: true when the action is allowed in this state.
%
%      reason: a sentence saying why, never empty: the row that allows
%      it, or the row and the condition that refuse it.
%
% DEPENDENCIES:
%
%      (none)
%
% EXAMPLES:
%
%       tables = fcn_CarMesh3D_processSteps;
%       [flagAllowed, reason] = fcn_CarMesh3D_processAllowed(state, 'build', Tables=tables);
%       [flagAllowed, reason] = fcn_CarMesh3D_processAllowed(state, 'answerGate', Tables=tables, Target=2);
%
%       See the script: script_test_fcn_CarMesh3D_processAllowed.m
%       for a full test suite.
%
% This function was written on 2026_12_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processAllowed
%   % * First write (drafted with Claude): section 6.9 of the process
%   %   % design, read from the transitions table; rulings CG4, RL4, RL5,
%   %   % RL7; no override (D015)
%   % * After the rulings RL18 to RL39 (drafted with Claude): the flags
%   %   % are read from state.Flags and "not known" is refused; a row
%   %   % with modes needs the mode; what a finding locks; the input
%   %   % Notices; row FT04 from the folder's kind
%   % * After the rulings RL40 to RL54 (drafted with Claude): a notice
%   %   % counts only for a row found by the health check; an action on
%   %   % an item that cannot start or has no state is refused; a repair
%   %   % that changes a step's file needs that step's gates; the tables'
%   %   % words and version are checked; the lines that read the debug
%   %   % settings are gone (the function is held to the purity words)
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processAllowed
%   % * Ruling RL67 (drafted with Claude): a repair whose row of the
%   %   % repair table has a RefusedReason is refused, with those words
%   %   % (ON01 until plan step P7)

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processAllowed
%   % * (none)

arguments
    state
    actionKey
    options.Tables = []           % The tables of fcn_CarMesh3D_processSteps; needed
    options.Target = []           % The gate (a number) or the finding (its code) the action is about
    options.Mode = ''             % 'markCovers' or 'nameLamps', for saveLabelEdits
    options.Notices = []          % The health check's notices, handed in for a repair
    options.FlagOverride = false  % Kept for the contract; changes nothing (D015)
    options.FigNum = []           % Prints the answer if given; -1 for fast mode
end

%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if the FigNum option is given
% a value of -1, which is not a valid figure number.
% (The template's lines that read the debug settings from the environment
% are left out on purpose: this function reads nothing, ruling RL43.)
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
    error('CarMesh3D:noTables', ['fcn_CarMesh3D_processAllowed needs the tables of the process: ' ...
        'call it with Tables=fcn_CarMesh3D_processSteps. It does not fetch them itself.']);
end
tables = options.Tables;
% (the fields read below, and the state's, in every mode: an older form
% of either would give a wrong answer without a word)
if ~(isstruct(tables) && isscalar(tables) && all(isfield(tables, {'Steps', 'Gates', 'Transitions', 'Repairs', 'Words', 'Version'})) ...
        && all(isfield(tables.Repairs, {'ClearedBy', 'FlagNeedsRepair', 'RepairKey', 'FoundBy', 'FlagNeedsStepGates'})) ...
        && isstruct(tables.Words) && all(isfield(tables.Words, {'Flags', 'ActionKeys', 'RefusedWhen', 'Classes'})))
    error('CarMesh3D:badInput', ['Tables must be the structure fcn_CarMesh3D_processSteps returns (fields Steps, Gates, Transitions, ' ...
        'Repairs with ClearedBy, FlagNeedsRepair, RepairKey, FoundBy and FlagNeedsStepGates, Words, Version).']);
end
if ~(isstruct(state) && isscalar(state) && all(isfield(state, {'Class', 'Findings', 'Steps', 'Gates', 'Import', 'Kind', 'Flags', 'TablesVersion'})))
    error('CarMesh3D:badInput', ['The state must be the structure fcn_CarMesh3D_processDecide returns (fields Class, Findings, Steps, Gates, ' ...
        'Import, Kind, Flags, TablesVersion).']);
end

if 0==flag_max_speed && flag_check_inputs
    if ~((ischar(actionKey) && isrow(actionKey)) || (isstring(actionKey) && isscalar(actionKey)))
        error('CarMesh3D:badInput', 'The action must be one name, as text.');
    end
    if ~(isempty(options.Target) || ischar(options.Target) || (isstring(options.Target) && isscalar(options.Target)) ...
            || (isnumeric(options.Target) && isscalar(options.Target)))
        error('CarMesh3D:badInput', 'Target must be empty, one number (a gate) or one text (a finding''s code).');
    end
    if ~(ischar(options.Mode) || (isstring(options.Mode) && isscalar(options.Mode)))
        error('CarMesh3D:badInput', 'Mode must be text.');
    end
    if ~(isempty(options.Notices) || (isstruct(options.Notices) && isfield(options.Notices, 'Code')))
        error('CarMesh3D:badInput', 'Notices must be empty or findings: a structure array with the field Code.');
    end
    if ~(isscalar(options.FlagOverride) && (islogical(options.FlagOverride) || isnumeric(options.FlagOverride)))
        error('CarMesh3D:badInput', 'FlagOverride must be true or false.');
    end
    if ~(isempty(options.FigNum) || (isnumeric(options.FigNum) && isscalar(options.FigNum)))
        error('CarMesh3D:badInput', 'FigNum must be empty or one number.');
    end
end

% Does the user want the answer printed? (nothing is plotted)
flag_do_plots = 0;
if 0==flag_max_speed && ~isempty(options.FigNum)
    flag_do_plots = 1;
end

%% Main code

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% EDIT HERE: what the table's words are tied to.
%   RepairKey: the action that no finding locks (the class rule, RR5 c)
%   AnyWriteKey: the key of a forbidden row that is for every action that
%       writes
%   FindingFlag: the flag word that is read from the findings and the
%       notices, not from state.Flags
%   NoticeFoundBy: the FoundBy of the repair rows whose finding may be
%       handed in as a notice (ruling RL44)
%   LibraryFlag: the flag word whose refusal may name a finding as the
%       way on; LibraryChangedCode when it is false (the library
%       changed), LibraryNotKnownCode when it is not known
%   LibraryKind: the kind of folder that is the library's copy (row FT04)
%   WorkingFlag: the flag a row asks when its action is for a working
%       copy (row FT04)
%   WhenFields: the conditions of an alternative this function has a rule
%       for; any other field of When stops it (ruling RL54)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
names = struct();
names.RepairKey = 'repair';
names.AnyWriteKey = 'anyWrite';
names.FindingFlag = 'findingPresent';
names.NoticeFoundBy = 'health';
names.LibraryFlag = 'libraryUnchanged';
names.LibraryChangedCode = 'ON08';
names.LibraryNotKnownCode = 'ON11';
names.LibraryKind = 'library';
names.WorkingFlag = 'isWorkingCopy';
names.WhenFields = {'Mode', 'ActionKey', 'Step', 'FlagAlways', 'GatesPassed', 'GatesPassedOrImplied', 'FlagTargetGateNotHeld', ...
    'FlagTargetStepDone', 'FlagTargetGateAutomatic', 'StepsDone', 'Flags'};
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% END OF EDIT HERE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% The words of the tables are checked first (ruling RL54)
fcn_INTERNAL_checkTables(tables, names);

actionKey = char(actionKey);
askedMode = char(options.Mode);
target = options.Target;
if isstring(target)
    target = char(target);
end
folderClass = char(state.Class);
if ~any(strcmp(folderClass, tables.Words.Classes))
    error('CarMesh3D:badInput', 'The state''s class is "%s", which is not one of: %s.', folderClass, strjoin(tables.Words.Classes, ', '));
end

% The findings of the state. In a folder that is not classed error, every
% one must be a row of the repair table: a finding this function cannot
% look up is an error, never "locks nothing"
stateCodes = cell(1, 0);
if ~isempty(state.Findings)
    stateCodes = reshape({state.Findings.Code}, 1, []);
end
repairCodes = {tables.Repairs.Code};
if ~isempty(stateCodes) && ~strcmp(folderClass, 'error') && ~all(ismember(stateCodes, repairCodes))
    error('CarMesh3D:badInput', 'The state holds a finding that is not a row of the repair table given: %s.', ...
        strjoin(setdiff(stateCodes, repairCodes), ', '));
end
% The notices handed in: only those of a repair row found by the health
% check count (ruling RL44)
noticeCodes = cell(1, 0);
if ~isempty(options.Notices)
    handedCodes = reshape({options.Notices.Code}, 1, []);
    for ithCode = 1:numel(handedCodes)
        repairRow = tables.Repairs(strcmp(repairCodes, char(handedCodes{ithCode})));
        if ~isempty(repairRow) && strcmp(repairRow(1).FoundBy, names.NoticeFoundBy)
            noticeCodes{end+1} = char(handedCodes{ithCode}); %#ok<AGROW>
        end
    end
end
presentCodes = [stateCodes, noticeCodes];

allRows = tables.Transitions;
flagTransition = strcmp({allRows.Table}, 'transition');
% (the rows whose keys hold the action's key; the tables' words were
% checked above, so the keys are text or lists of text)
flagMine = false(1, numel(allRows));
flagHasKeys = isfield(allRows, 'ActionKeys');
for ithRow = 1:numel(allRows)
    if flagHasKeys && ~isempty(allRows(ithRow).ActionKeys)
        flagMine(ithRow) = any(strcmp(allRows(ithRow).ActionKeys, actionKey));
    else
        flagMine(ithRow) = strcmp(allRows(ithRow).ActionKey, actionKey);
    end
end
flagTransition = reshape(flagTransition, 1, []);
myRows = allRows(flagTransition & flagMine);

flagAllowed = false;
reason = '';
unmetTexts = cell(1, 0);     % (why each alternative that was tried did not hold)
if ~strcmp(fcn_INTERNAL_text(state.TablesVersion), fcn_INTERNAL_text(tables.Version))
    % (the state was made with other tables: its words may not mean what these tables mean)
    reason = sprintf(['Refused: the state was made with the tables of version "%s", and these are version "%s". ' ...
        'Work the state out again with these tables.'], fcn_INTERNAL_text(state.TablesVersion), fcn_INTERNAL_text(tables.Version));
elseif isempty(myRows)
    reason = sprintf(['Refused: no row of the transitions table has the action "%s". An action that is not in the table is ' ...
        'never allowed.'], actionKey);
else
    for ithRow = 1:numel(myRows)
        thisRow = myRows(ithRow);
        % (b: the class of the folder)
        if ~any(strcmp(fcn_INTERNAL_names(thisRow.Classes), folderClass))
            unmetTexts{end+1} = sprintf('%s does not run in a folder classed %s', thisRow.ID, folderClass); %#ok<AGROW>
            continue;
        end
        % (d: the alternatives that are for this action, and for the mode named)
        alternatives = thisRow.When;
        if isfield(alternatives, 'ActionKey')
            alternatives = alternatives(arrayfun(@(oneWhen) isempty(oneWhen.ActionKey) || strcmp(oneWhen.ActionKey, actionKey), alternatives));
        end
        if isempty(alternatives)
            unmetTexts{end+1} = sprintf('%s has no alternative for the action "%s"', thisRow.ID, actionKey); %#ok<AGROW>
            continue;
        end
        flagHasModes = any(arrayfun(@(oneWhen) ~isempty(oneWhen.Mode), alternatives));
        if flagHasModes && isempty(askedMode)
            modeNames = unique({alternatives.Mode}, 'stable');
            unmetTexts{end+1} = sprintf('%s: no mode was named (Mode=): the action "%s" needs one of: %s', thisRow.ID, actionKey, ...
                strjoin(modeNames(~cellfun(@isempty, modeNames)), ', ')); %#ok<AGROW>
            continue;
        end
        if flagHasModes
            alternatives = alternatives(arrayfun(@(oneWhen) strcmp(oneWhen.Mode, askedMode), alternatives));
            if isempty(alternatives)
                unmetTexts{end+1} = sprintf('%s has no alternative for the mode "%s"', thisRow.ID, askedMode); %#ok<AGROW>
                continue;
            end
        end
        for ithWhen = 1:numel(alternatives)
            unmet = fcn_INTERNAL_unmet(alternatives(ithWhen), thisRow, state, tables, actionKey, target, presentCodes, stateCodes, names);
            if isempty(unmet)
                flagAllowed = true;
                reason = sprintf('Allowed by row %s (%s): %s.', thisRow.ID, thisRow.Action, thisRow.AllowedWhenText);
                break;
            end
            unmetTexts{end+1} = sprintf('%s: %s', thisRow.ID, strjoin(unmet, '; ')); %#ok<AGROW>
        end
        if flagAllowed
            break;
        end
    end

    if ~flagAllowed
        % (f: the forbidden row that fits gives the reason)
        flagWrites = any(arrayfun(@(oneRow) isequal(oneRow.FlagWrites, true), myRows));
        forbiddenRows = allRows(~flagTransition);
        firstFit = '';
        classFit = '';
        for ithRow = 1:numel(forbiddenRows)
            thisRow = forbiddenRows(ithRow);
            flagForThis = any(strcmp(fcn_INTERNAL_rowKeys(thisRow), actionKey)) || (flagWrites && strcmp(thisRow.ActionKey, names.AnyWriteKey));
            if ~flagForThis
                continue;
            end
            fitText = fcn_INTERNAL_fits(thisRow, state, tables, target, names, myRows);
            if isempty(fitText)
                continue;
            end
            refusedBy = sprintf('Refused by row %s (%s): %s. Why: %s.', thisRow.ID, thisRow.Action, fitText, thisRow.Why);
            if strcmp(thisRow.RefusedWhen, 'classError') && isempty(classFit)
                classFit = refusedBy;
            elseif isempty(firstFit)
                firstFit = refusedBy;
            end
        end
        % (the class comes before every other reason; with no forbidden
        % row that fits, the conditions that did not hold are the reason)
        if ~isempty(classFit)
            reason = classFit;
        elseif ~isempty(firstFit)
            reason = firstFit;
        else
            if numel(unmetTexts) > 1
                unmetTexts = unique(unmetTexts, 'stable');
            end
            reason = sprintf('Refused: %s.', strjoin(unmetTexts, '. '));
        end
    end
end

% No override of the ladder's rule (D015): the answer stays as it is
if isequal(logical(options.FlagOverride), true)
    reason = sprintf('%s No override exists (D015).', reason);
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
    % (no plot: the answer, as text)
    fprintf(1, 'Action "%s": allowed %d. %s\n', actionKey, flagAllowed, reason);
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
function fcn_INTERNAL_checkTables(tables, names)
% Stops on a word of the transitions table that is not in the tables' own
% lists of words, and on a condition this function has no rule for
% (ruling RL54): nothing in a row is ever ignored.
%
% The SAME checks are made in two ways. First all at once: every word of
% every row is gathered into one list per kind of word and each list is
% compared with the tables' list in one pass (this function is called at
% every question, 24 times for one state: measured 2026-12-28, the row by
% row way took 2.6 of the 3.2 ms of a call). Only when that finds
% something is the table walked row by row, to say which row and which
% word. Every word of every row is looked at on every call, either way.
rows = tables.Transitions;
numRows = numel(rows);
flagFine = true;
% (the kind of row)
tableWords = {rows.Table};
flagFine = flagFine && all(strcmp(tableWords, 'transition') | strcmp(tableWords, 'forbidden'));
% (the action keys, the classes, the reasons to refuse, the flags; and
% the names of the conditions, which are the same list for every row made
% the same way, so each different list is checked once)
allKeys = {rows.ActionKey};
allClasses = cell(1, 0);
allFlags = cell(1, 0);
refusedWords = {rows.RefusedWhen};
checkedFields = {};
flagHasKeys = isfield(rows, 'ActionKeys');
% (Gathered in one step when every row is made the same way, which the
% tables of fcn_CarMesh3D_processSteps are: lists of names as rows of
% cells, and the same conditions in every When. If that one step cannot
% be made, the words are gathered row by row instead, below.)
flagGathered = false;
try
    if flagHasKeys
        allKeys = [allKeys, rows.ActionKeys];
    end
    allClasses = [rows.Classes];
    allWhen = [rows.When];
    allFlags = [allWhen.Flags];
    if iscell(allKeys) && (iscell(allClasses) || isempty(allClasses)) && (iscell(allFlags) || isempty(allFlags)) ...
            && size(allKeys, 1) <= 1 && size(allClasses, 1) <= 1 && size(allFlags, 1) <= 1
        flagFine = flagFine && fcn_INTERNAL_allIn(fieldnames(allWhen), names.WhenFields);
        flagGathered = true;
    end
catch
    % (rows made in different ways: gathered row by row)
end
if ~flagGathered
    allKeys = {rows.ActionKey};
    allClasses = cell(1, 0);
    allFlags = cell(1, 0);
end
for ithRow = 1:numRows * double(~flagGathered)
    if flagHasKeys && ~isempty(rows(ithRow).ActionKeys)
        theseKeys = rows(ithRow).ActionKeys;
        if ischar(theseKeys)
            allKeys{end+1} = theseKeys; %#ok<AGROW>
        elseif iscell(theseKeys)
            allKeys = [allKeys, reshape(theseKeys, 1, [])]; %#ok<AGROW>
        else
            flagFine = false;
        end
    end
    theseClasses = rows(ithRow).Classes;
    if iscell(theseClasses)
        allClasses = [allClasses, reshape(theseClasses, 1, [])]; %#ok<AGROW>
    elseif ~isempty(theseClasses)
        allClasses{end+1} = theseClasses; %#ok<AGROW>
    end
    theseWhen = rows(ithRow).When;
    if ~isempty(theseWhen)
        theseFields = fieldnames(theseWhen);
        if ~isequal(theseFields, checkedFields)
            flagFine = flagFine && fcn_INTERNAL_allIn(theseFields, names.WhenFields);
            checkedFields = theseFields;
        end
        for ithWhen = 1:numel(theseWhen)
            theseFlags = theseWhen(ithWhen).Flags;
            if iscell(theseFlags)
                allFlags = [allFlags, reshape(theseFlags, 1, [])]; %#ok<AGROW>
            elseif ~isempty(theseFlags)
                allFlags{end+1} = theseFlags; %#ok<AGROW>
            end
        end
    end
end
flagFine = flagFine && fcn_INTERNAL_allIn(allKeys, tables.Words.ActionKeys) && fcn_INTERNAL_allIn(allClasses, tables.Words.Classes) ...
    && fcn_INTERNAL_allIn(allFlags, tables.Words.Flags) && fcn_INTERNAL_allIn(refusedWords(~cellfun('isempty', refusedWords)), tables.Words.RefusedWhen);
if flagFine
    return;
end
% Something is not in its list: row by row, to name it
for ithRow = 1:numRows
    thisRow = rows(ithRow);
    if ~any(strcmp(thisRow.Table, {'transition', 'forbidden'}))
        error('CarMesh3D:badTable', 'The row %s has Table "%s"; it must be transition or forbidden.', thisRow.ID, thisRow.Table);
    end
    unknownKeys = setdiff(fcn_INTERNAL_rowKeys(thisRow), tables.Words.ActionKeys);
    if ~isempty(unknownKeys)
        error('CarMesh3D:badTable', 'The row %s has the action key "%s", which is not a word of tables.Words.ActionKeys.', thisRow.ID, unknownKeys{1});
    end
    unknownClasses = setdiff(fcn_INTERNAL_names(thisRow.Classes), tables.Words.Classes);
    if ~isempty(unknownClasses)
        error('CarMesh3D:badTable', 'The row %s has the class "%s", which is not a word of tables.Words.Classes.', thisRow.ID, unknownClasses{1});
    end
    if ~isempty(thisRow.RefusedWhen) && ~any(strcmp(thisRow.RefusedWhen, tables.Words.RefusedWhen))
        error('CarMesh3D:badTable', 'The row %s has RefusedWhen "%s", which is not a word of tables.Words.RefusedWhen.', thisRow.ID, thisRow.RefusedWhen);
    end
    if ~isempty(thisRow.When)
        unknownFields = setdiff(fieldnames(thisRow.When)', names.WhenFields);
        if ~isempty(unknownFields)
            error('CarMesh3D:badTable', ['The row %s has the condition "%s" in its When; fcn_CarMesh3D_processAllowed has no rule for it, ' ...
                'and never ignores a condition.'], thisRow.ID, unknownFields{1});
        end
    end
    for ithWhen = 1:numel(thisRow.When)
        unknownFlags = setdiff(fcn_INTERNAL_names(thisRow.When(ithWhen).Flags), tables.Words.Flags);
        if ~isempty(unknownFlags)
            error('CarMesh3D:badTable', 'The row %s asks for the flag "%s", which is not a word of tables.Words.Flags.', thisRow.ID, unknownFlags{1});
        end
    end
end
% (the two ways must agree: if the first found something and the second
% names nothing, the table is refused all the same)
error('CarMesh3D:badTable', 'A word of the transitions table is not in tables.Words (its action keys, classes, flags, reasons or conditions).');
end % Ends fcn_INTERNAL_checkTables

%% fcn_INTERNAL_allIn
function flagAllIn = fcn_INTERNAL_allIn(words, list)
% True when every one of the words (a cell array of text) is in the list
% (a cell array of text). Anything in words that is not text is "not in".
% (One strcmp per entry of the short list: much faster here than setdiff
% or ismember, which sort.)
flagIn = false(size(words));
for ithEntry = 1:numel(list)
    flagIn = flagIn | strcmp(words, list{ithEntry});
end
flagAllIn = all(flagIn(:));
end % Ends fcn_INTERNAL_allIn

%% fcn_INTERNAL_unmet
function unmet = fcn_INTERNAL_unmet(oneWhen, row, state, tables, actionKey, target, presentCodes, stateCodes, names)
% The conditions of one alternative of a row's "allowed when" that do not
% hold in this state, in words ({} when the alternative holds). What the
% state does not show (a flag that is not known, a gate or step with no
% state) does not hold.
unmet = cell(1, 0);
flagRepair = strcmp(actionKey, names.RepairKey);
flagAboutTarget = isequal(oneWhen.FlagTargetGateNotHeld, true) || isequal(oneWhen.FlagTargetStepDone, true) ...
    || isequal(fcn_INTERNAL_field(oneWhen, 'FlagTargetGateAutomatic', false), true);

% The gate the action is about, when the alternative asks about one
targetGate = [];
if isnumeric(target) && isscalar(target)
    targetGate = fcn_INTERNAL_gate(state, tables, target);
end
if flagAboutTarget && isempty(targetGate)
    unmet{end+1} = 'the gate the action is about was not given (Target=), or is not a gate of the table';
end

% The steps the action is on (RR5 c)
actionSteps = zeros(1, 0);
if ~flagRepair
    actionSteps = reshape(oneWhen.Step, 1, []);
    if isempty(actionSteps)
        actionSteps = reshape(row.Steps, 1, []);
    end
    if isempty(actionSteps) && ~isempty(targetGate)
        actionSteps = targetGate.Step;
    end
end

% An action on a step that cannot start, or on a step or gate with no
% state, is refused (rulings RL45, RL48; RR7)
for oneStep = actionSteps
    [stepWord, stepName, stepReason] = fcn_INTERNAL_step(state, tables, oneStep);
    if strcmp(stepWord, 'cannotStart')
        unmet{end+1} = sprintf('step %d "%s" cannot start (%s)', oneStep, stepName, stepReason); %#ok<AGROW>
    elseif isempty(stepWord)
        unmet{end+1} = sprintf('step %d "%s" has no state: its state is not known (%s)', oneStep, stepName, stepReason); %#ok<AGROW>
    end
end
if flagAboutTarget && ~isempty(targetGate) && isempty(targetGate.State)
    unmet{end+1} = sprintf('gate %d has no state: its state is not known (%s)', targetGate.Number, char(targetGate.Reason));
end

% The class rule (RR5 c): a finding whose row needs a repair locks the
% actions on the steps it touches, but for its own ClearedBy action and
% the repair action
if ~flagRepair
    for ithFinding = 1:numel(state.Findings)
        thisFinding = state.Findings(ithFinding);
        repairRow = tables.Repairs(strcmp({tables.Repairs.Code}, thisFinding.Code));
        if isempty(repairRow) || ~isequal(repairRow(1).FlagNeedsRepair, true) || strcmp(char(repairRow(1).ClearedBy), actionKey)
            continue;   % (a finding of a folder classed error is no row; such a folder is refused by its class)
        end
        touched = intersect(actionSteps, reshape(thisFinding.Steps, 1, []));
        if ~isempty(touched)
            unmet{end+1} = sprintf('step %s needs attention first: finding %s (%s); its repair: %s', ...
                strjoin(arrayfun(@(n) sprintf('%d', n), touched, 'UniformOutput', false), ', '), thisFinding.Code, thisFinding.Text, thisFinding.Repair); %#ok<AGROW>
        end
    end
end

% The gates (RR1: a held gate never satisfies either list)
for needGate = reshape(oneWhen.GatesPassed, 1, [])
    thisGate = fcn_INTERNAL_gate(state, tables, needGate);
    if isempty(thisGate) || ~strcmp(thisGate.State, 'passed') || thisGate.FlagHeld
        unmet{end+1} = sprintf('gate %d %sis not passed%s', needGate, fcn_INTERNAL_quoted(thisGate), fcn_INTERNAL_stateNote(thisGate)); %#ok<AGROW>
    end
end
for needGate = reshape(oneWhen.GatesPassedOrImplied, 1, [])
    thisGate = fcn_INTERNAL_gate(state, tables, needGate);
    if isempty(thisGate) || ~any(strcmp(thisGate.State, {'passed', 'implied'})) || thisGate.FlagHeld
        unmet{end+1} = sprintf('gate %d %sis not passed or implied%s', needGate, fcn_INTERNAL_quoted(thisGate), fcn_INTERNAL_stateNote(thisGate)); %#ok<AGROW>
    end
end
if ~isempty(targetGate)
    if isequal(oneWhen.FlagTargetGateNotHeld, true) && targetGate.FlagHeld
        unmet{end+1} = sprintf('gate %d is held by gate %d', targetGate.Number, targetGate.HeldBy);
    end
    if isequal(fcn_INTERNAL_field(oneWhen, 'FlagTargetGateAutomatic', false), true) && ~strcmp(targetGate.Check, 'automatic')
        unmet{end+1} = sprintf('gate %d has no check of its own, so it cannot be answered: it follows its step', targetGate.Number);
    end
    if isequal(oneWhen.FlagTargetStepDone, true)
        [stepWord, stepName] = fcn_INTERNAL_step(state, tables, targetGate.Step);
        if ~strcmp(stepWord, 'done')
            unmet{end+1} = sprintf('the gate''s step "%s" is not done (%s)', stepName, fcn_INTERNAL_wordOrNone(stepWord));
        end
    end
end

% The steps
for needStep = reshape(oneWhen.StepsDone, 1, [])
    [stepWord, stepName] = fcn_INTERNAL_step(state, tables, needStep);
    if ~strcmp(stepWord, 'done')
        unmet{end+1} = sprintf('step %d "%s" is not done (%s)', needStep, stepName, fcn_INTERNAL_wordOrNone(stepWord)); %#ok<AGROW>
    end
end

% The flag words (RR5 e): from state.Flags; not known is refused
flagNames = fcn_INTERNAL_names(oneWhen.Flags);
for ithFlag = 1:numel(flagNames)
    thisFlag = flagNames{ithFlag};
    if strcmp(thisFlag, names.FindingFlag)
        unmet = [unmet, fcn_INTERNAL_findingUnmet(state, tables, target, presentCodes)]; %#ok<AGROW>
        continue;
    end
    value = fcn_INTERNAL_field(state.Flags, thisFlag, []);
    flagKnown = islogical(value) && isscalar(value);
    wayOn = '';
    if strcmp(thisFlag, names.LibraryFlag) && ~(flagKnown && value)
        % (a finding is named as the way on only when the state holds it: RL47)
        wayCode = names.LibraryNotKnownCode;
        if flagKnown
            wayCode = names.LibraryChangedCode;
        end
        wayIndex = find(strcmp(stateCodes, wayCode), 1);
        if ~isempty(wayIndex)
            wayOn = sprintf(' (finding %s: %s; the way on: %s)', wayCode, state.Findings(wayIndex).Text, state.Findings(wayIndex).Repair);
        elseif ~flagKnown
            wayOn = ' (the library''s folder was not given, or could not be compared with what this copy started from)';
        end
    end
    if ~flagKnown
        unmet{end+1} = sprintf('the flag "%s" is not known%s', thisFlag, wayOn); %#ok<AGROW>
    elseif ~value
        unmet{end+1} = sprintf('the flag "%s" is false%s', thisFlag, wayOn); %#ok<AGROW>
    end
end
end % Ends fcn_INTERNAL_unmet

%% fcn_INTERNAL_findingUnmet
function unmet = fcn_INTERNAL_findingUnmet(state, tables, target, presentCodes)
% For the repair action (TR13): what does not hold of "the finding handed
% in is present and can be repaired now" ({} when it holds). The finding
% is named by Target; it must be present (among the state's findings, or
% a notice of the health check: the caller of this function has already
% dropped every other notice), be a row of the repair table with a
% RepairKey and no RefusedReason (ruling RL67), and, when its row has
% FlagNeedsStepGates true, each step of the row's Steps must have its
% gates as for its own save (ruling RL51)
unmet = cell(1, 0);
if ~(ischar(target) && ~isempty(target))
    unmet{end+1} = 'the finding to repair was not named (Target= its code)';
    return;
end
repairRow = tables.Repairs(strcmp({tables.Repairs.Code}, target));
if isempty(repairRow)
    unmet{end+1} = sprintf('the finding %s is not a row of the repair table', target);
    return;
end
repairRow = repairRow(1);
if ~any(strcmp(presentCodes, target))
    unmet{end+1} = sprintf(['the finding %s is not present: it is not among the state''s findings (a notice handed in counts only for a ' ...
        'finding of the folder-health check)'], target);
    return;
end
if isempty(repairRow.RepairKey)
    unmet{end+1} = sprintf('the finding %s has no repair of its own (%s)', target, repairRow.Repair);
end
% (a repair that cannot run yet: the table's own words are the reason;
% ruling RL67. Tables of an older form have no such field: nothing is
% refused by it then)
refusedReason = fcn_INTERNAL_text(fcn_INTERNAL_field(repairRow, 'RefusedReason', ''));
if ~isempty(refusedReason)
    unmet{end+1} = sprintf('the repair of %s cannot run: %s', target, refusedReason);
end
if isequal(repairRow.FlagNeedsStepGates, true)
    stepRows = tables.Steps;
    for oneStep = reshape(repairRow.Steps, 1, [])
        stepRow = stepRows([stepRows.Number] == oneStep);
        if isempty(stepRow)
            error('CarMesh3D:badTable', 'The repair row %s names step %d, which is not in the steps table.', repairRow.Code, oneStep);
        end
        for needGate = reshape(stepRow(1).OpenWhenGates, 1, [])
            thisGate = fcn_INTERNAL_gate(state, tables, needGate);
            if isempty(thisGate) || ~any(strcmp(thisGate.State, {'passed', 'implied'})) || thisGate.FlagHeld
                unmet{end+1} = sprintf(['this repair changes the file of step %d "%s", so it needs that step''s gates: gate %d %sis not passed ' ...
                    'or implied%s'], oneStep, stepRow(1).Name, needGate, fcn_INTERNAL_quoted(thisGate), fcn_INTERNAL_stateNote(thisGate)); %#ok<AGROW>
            end
        end
    end
end
end % Ends fcn_INTERNAL_findingUnmet

%% fcn_INTERNAL_fits
function fitText = fcn_INTERNAL_fits(row, state, tables, target, names, myRows)
% Does a forbidden row's reason fit this state? '' when it does not (or
% when a state cannot show it: data the writer refuses); else the reason
% in words.
fitText = '';
switch row.RefusedWhen
    case 'classError'
        if strcmp(char(state.Class), 'error')
            codes = cell(1, 0);
            if ~isempty(state.Findings)
                codes = unique(reshape({state.Findings.Code}, 1, []), 'stable');
            end
            fitText = sprintf('this folder is classed error (%s)', strjoin(codes, ', '));
        end
    case 'targetGateHeld'
        if isnumeric(target) && isscalar(target)
            thisGate = fcn_INTERNAL_gate(state, tables, target);
            if ~isempty(thisGate) && thisGate.FlagHeld
                heldByGate = fcn_INTERNAL_gate(state, tables, thisGate.HeldBy);
                fitText = sprintf('gate %d is held by gate %d %s', thisGate.Number, thisGate.HeldBy, strtrim(fcn_INTERNAL_quoted(heldByGate)));
            end
        end
    case 'gateNotPassed'
        % (the first of the row's gates that is not passed, or is held)
        for needGate = reshape(row.RefusedGate, 1, [])
            thisGate = fcn_INTERNAL_gate(state, tables, needGate);
            if isempty(thisGate) || ~strcmp(thisGate.State, 'passed') || thisGate.FlagHeld
                fitText = sprintf('it opens once gate %d %sis answered Yes%s', needGate, fcn_INTERNAL_quoted(thisGate), fcn_INTERNAL_stateNote(thisGate));
                break;
            end
        end
    case 'libraryWriteNotCommit'
        % (only for an action that is meant for a working copy: one of
        % its rows asks for the working-copy flag. Making a working copy
        % is judged on the library's folder and writes nothing there)
        flagForWorkingCopy = false;
        if strcmp(char(state.Kind), names.LibraryKind)
            flagForWorkingCopy = any(arrayfun(@(oneRow) any(arrayfun(@(oneWhen) any(strcmp(fcn_INTERNAL_names(oneWhen.Flags), names.WorkingFlag)), oneRow.When)), myRows));
        end
        if flagForWorkingCopy
            fitText = 'this folder is the library''s copy, and nothing is written there but by a commit from a working copy';
        end
    otherwise
        % ('writerRefusesData': not something a state shows. Any other
        % word was already refused by the check of the tables' words)
end
end % Ends fcn_INTERNAL_fits

%% fcn_INTERNAL_rowKeys
function keys = fcn_INTERNAL_rowKeys(row)
% The action keys a row covers: its ActionKeys; a table without that
% field gives the one ActionKey
if isfield(row, 'ActionKeys') && ~isempty(row.ActionKeys)
    keys = fcn_INTERNAL_names(row.ActionKeys);
else
    keys = {row.ActionKey};
end
end % Ends fcn_INTERNAL_rowKeys

%% fcn_INTERNAL_gate
function oneGate = fcn_INTERNAL_gate(state, tables, gateNumber)
% One gate of the state by its number, with its Number, Step and Check
% added from the table; [] when the table or the state has no such gate.
% A FlagHeld that is not a plain logical false reads as held.
oneGate = [];
gateIndex = find([tables.Gates.Number] == gateNumber, 1);
if isempty(gateIndex) || gateIndex > numel(state.Gates)
    return;
end
oneGate = state.Gates(gateIndex);
oneGate.Number = tables.Gates(gateIndex).Number;
oneGate.Step = tables.Gates(gateIndex).Step;
oneGate.Check = char(tables.Gates(gateIndex).Check);
oneGate.State = char(oneGate.State);
oneGate.FlagHeld = ~(islogical(oneGate.FlagHeld) && isscalar(oneGate.FlagHeld) && ~oneGate.FlagHeld);
end % Ends fcn_INTERNAL_gate

%% fcn_INTERNAL_step
function [stepWord, stepName, stepReason] = fcn_INTERNAL_step(state, tables, stepNumber)
% One step's state word, name and reason by its number: the steps of the
% ladder are state.Steps, in the table's order; a step before the ladder
% (step 0) is state.Import. '' when there is no such step.
stepWord = '';
stepName = '';
stepReason = 'the state holds no such step';
stepRows = tables.Steps;
flagLadder = [stepRows.FlagOnLadder];
if ~(islogical(flagLadder) && numel(flagLadder) == numel(stepRows))
    % (flags that are not each one true or false: read one by one)
    flagLadder = arrayfun(@(oneRow) isequal(oneRow.FlagOnLadder, true), stepRows);
end
ladderNumbers = [stepRows(flagLadder).Number];
stepIndex = find(ladderNumbers == stepNumber, 1);
oneStep = [];
if ~isempty(stepIndex) && stepIndex <= numel(state.Steps)
    oneStep = state.Steps(stepIndex);
elseif any([stepRows(~flagLadder).Number] == stepNumber) && isstruct(state.Import) && isscalar(state.Import)
    oneStep = state.Import;
end
if ~isempty(oneStep)
    stepWord = char(oneStep.State);
    stepName = char(oneStep.Name);
    stepReason = strtrim(char(oneStep.Reason));
end
end % Ends fcn_INTERNAL_step

%% fcn_INTERNAL_quoted
function textOut = fcn_INTERNAL_quoted(oneGate)
% A gate's question in quotes with a space after it, for a sentence; ''
% when there is no such gate
if isempty(oneGate) || isempty(oneGate.Question)
    textOut = '';
else
    textOut = sprintf('("%s") ', char(oneGate.Question));
end
end % Ends fcn_INTERNAL_quoted

%% fcn_INTERNAL_stateNote
function textOut = fcn_INTERNAL_stateNote(oneGate)
% What a gate's state is, for the end of a sentence
if isempty(oneGate)
    textOut = ' (no such gate)';
elseif oneGate.FlagHeld
    textOut = sprintf(' (it is held by gate %d)', oneGate.HeldBy);
else
    textOut = sprintf(' (%s)', fcn_INTERNAL_wordOrNone(oneGate.State));
end
end % Ends fcn_INTERNAL_stateNote

%% fcn_INTERNAL_wordOrNone
function textOut = fcn_INTERNAL_wordOrNone(word)
% "it is <word>", or, for an item with no state, that its state is not
% known (a fact its rule needs is not known)
if isempty(word)
    textOut = 'its state is not known';
else
    textOut = sprintf('it is %s', word);
end
end % Ends fcn_INTERNAL_wordOrNone

%% fcn_INTERNAL_field
function value = fcn_INTERNAL_field(oneStructure, name, valueIfNone)
% A field's value, or the value given when the structure has no such
% field. (Used for a flag of the state, where "no field" is "not known",
% and for a condition of When that older tables do not have.)
if isstruct(oneStructure) && isscalar(oneStructure) && isfield(oneStructure, name)
    value = oneStructure.(name);
else
    value = valueIfNone;
end
end % Ends fcn_INTERNAL_field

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
