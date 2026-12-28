function [folderClass, findings] = fcn_CarMesh3D_processClassify(facts, options)
% fcn_CarMesh3D_processClassify
% Says which of the three classes a vehicle folder is in, from the FACTS
% gathered about it, and lists what was found:
%   'nominal'     the facts are ones the allowed steps of the process can
%                 produce ("stale", "out of date" and "held" are nominal);
%   'offNominal'  something is off, and a row of the repair table covers
%                 it: each finding names its row and the repair;
%   'error'       anything else. There is no fourth class and no
%                 "unknown": what is not recognized is an error, with the
%                 facts that did not fit given as the evidence.
% (Documents/Documentation_CarMesh3D_processStructure.md, section 6.8.)
%
% This function is PURE (constraint AC4 of that design file): it reads no
% file and no folder, no time, no preference and no stored value, opens no
% window, draws no random number, and calls no other function of this
% repo. The same facts and tables always give the same class and
% findings. For that reason it also leaves out the lines that read the
% debug settings of the IVSG template (they read the environment, which
% the layer check, fcn_CarMesh3D_checkLayers, does not allow here).
%
% THE TABLES ARE AN INPUT (ruling CG4 of section 11.9). The repair table
% lives in fcn_CarMesh3D_processSteps; whoever calls this function hands
% it over as Tables=. Without it the function stops with the error
% CarMesh3D:noTables, in fast mode too.
%
% WHAT IS LOOKED FOR
%   The off-nominal findings: every row of tables.Repairs whose FoundBy is
%   'classify' and whose FlagDetectable is true. The row gives the words,
%   the repair, whether it asks and the steps it touches; this function
%   holds only the test on the facts for each code (ON01, ON04, ON05,
%   ON06, ON08, ON10, ON11: the list is the EDIT HERE block in the code).
%   If a test finds something and the table given has NO row of that code
%   at all, the finding is not dropped: it is "neither nominal nor a
%   listed finding", so it becomes an error (code ERR00). (A row that is
%   there and says FlagDetectable false, or FoundBy 'health', is not
%   reported here.) A row of the table that this function has no test for
%   stops it with the error CarMesh3D:badTable.
%       ON01  the built mesh is there and readable, and the stage-1 cache
%             is missing, cannot be read, or the stage-1 form was asked
%             for and fell back (Files.MeshForms.Stage1; rulings RL23,
%             RL47). A cache that is only out of date is no finding
%       ON04  a gate's saved answer has no fingerprint
%       ON05  a label edit with an empty picking filter
%       ON06  saved flips that match no face (FaceFlips.NumMissing)
%       ON08  the library changed since this working copy was made (only
%             when Commit.FlagLibraryChangedKnown). The steps it touches:
%             the row's, and the steps whose Files (tables.Steps) hold a
%             file that changed (ruling RL31)
%       ON10  the script is known not to replay saved flips, whether or
%             not flips are saved (ruling RL48). Not for a script that
%             builds from a body style: that is an open question for the
%             repo owner (Q178)
%       ON11  a working copy (Kind 'working') whose record of what it
%             started from is missing, cannot be read, or holds no
%             fingerprint of the whole folder (rulings RL24, RL47)
%   The lamp units disagreeing is no finding (ruling RL22: ON07 is
%   withdrawn): it is the nominal state "step 5 out of date".
%   The errors (the five kinds listed under the repair table in section
%   6.8; the case catalogue names them ERR01 to ERR05), and ERR00:
%       ERR00 not one of the five: the facts do not have the form
%             fcn_CarMesh3D_processGather gives (EVERY field and every
%             twin "...Known" that classify or decide reads is required:
%             no default reads "known", ruling RL45); the kind of folder
%             is not a known word, or contradicts the flags; an entry of
%             the gates' facts is for no gate of the table; a built mesh
%             with no script; edits or answers with no built mesh; or a
%             finding with no row in the table given (see above)
%       ERR01 the parameters file is missing while a mesh or edits exist
%       ERR02 the raw mesh is missing for a vehicle whose script imports
%             one (only on known facts, ruling RL39: RawMeshExpectedKnown
%             and FlagScriptFactsKnown are true, and a mesh was made)
%       ERR03 a file exists and cannot be read as its kind; or the built
%             or raw mesh's file is readable and gave no mesh when it was
%             asked for (Files.MeshForms, ruling CG29)
%       ERR04 an answers file names a gate that is not in the steps list:
%             a key of facts.AnswerKeys that is neither a gate's Key
%             (tables.Gates) nor a question of the review
%             (tables.ReviewKeys); rulings RL15, RL27
%       ERR05 a flips, label-edits or answers file whose variable is
%             missing or has the wrong fields
%
% FACTS OF DEPTH 'quick' ARE REFUSED (rulings RL16, RL28): the function
% stops with the error CarMesh3D:factsNotFull, as decide does. A quick
% look loads no mesh, so several findings could not be seen. FACTS THAT
% WERE NOT STEADY while they were gathered (FlagSteady false) are refused
% too, with the error CarMesh3D:factsNotSteady (ruling RL46). A word of
% the repair table that is not in tables.Words stops the function with
% CarMesh3D:badTable (ruling RL54). (A set-aside
% copy has no state at any depth, and facts that are not in gather's form
% at all are an error of class, ERR00, not of depth.)
%
% WHAT IS NOT JUDGED, because a fact is missing:
%   - A fact whose twin ("...Known") is false is never guessed (ruling
%     RL38): ON04 and ERR04 (Answers.FlagKnown), ON05 (the count is NaN),
%     ON06 (NumMissing is NaN), ON08 (Commit.FlagLibraryChangedKnown),
%     ON10 and ERR02 (FlagScriptFactsKnown, RawMeshExpectedKnown) and
%     ON11 (RestedOn.FlagStartKnown) are then not reported.
%   - ERR03 and ERR05 cannot be told apart for the flips, the label edits
%     and the answers: the facts say only "exists and not readable". Such
%     a file is reported as ERR05, every other file as ERR03.
%   - ON09 (an interrupted save or build): no fact shows it; its row says
%     FlagDetectable false.
%   - ON02 is found by the folder-health check, never here (D022).
%
% A SET-ASIDE COPY (facts.Kind is 'setAside', ruling CG17) has no process
% state: it is classed 'nominal' with no finding, and nothing else of its
% facts is looked at.
%
% FORMAT:
%
%       [class, findings] = fcn_CarMesh3D_processClassify(facts, Tables=tables, (FigNum=figNum))
%
% INPUTS:
%
%      facts: the facts about one folder, as fcn_CarMesh3D_processGather
%      returns them (its header lists every field).
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Tables: the tables of the process, as fcn_CarMesh3D_processSteps
%      returns them. NEEDED: without it the function stops with the error
%      CarMesh3D:noTables.
%
%      FigNum: if given (and not -1), the class and the findings are
%      printed. Nothing is plotted. -1 prints nothing (fast mode: the
%      inputs' classes are not checked).
%
% OUTPUTS:
%
%      class: 'nominal', 'offNominal' or 'error'.
%
%      findings: a 1 by N structure array (1 by 0 when nothing was found),
%      errors first, each with the fields:
%           Code: 'ON01' ... (a row of the repair table) or 'ERR00' to
%               'ERR05'
%           Text: what is seen, in the table's words
%           Evidence: the facts that show it, as text
%           Repair: the repair, in the table's words ('' for an error)
%           FlagAsks: true if the repair asks the person first
%           Steps: the steps the finding touches (1 by N numbers; 1 by 0
%               for none): the row's Steps, and for StepsFrom 'gate' the
%               step of the gate named, for 'file' the steps whose Files
%               (tables.Steps) hold the files named
%
% DEPENDENCIES:
%
%      (none: constraint AC4)
%
% EXAMPLES:
%
%       tables = fcn_CarMesh3D_processSteps;
%       [class, findings] = fcn_CarMesh3D_processClassify(facts, Tables=tables);
%
%       See the script: script_test_fcn_CarMesh3D_processClassify.m
%       for a full test suite.
%
% This function was written on 2026_12_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processClassify
%   % * First write (drafted with Claude): section 6.8 of the process
%   %   % design, with the rulings CG4, CG17, CG28, CG29, RL7, RL8, RL15
%   % * After the rulings RL18 to RL32 (drafted with Claude): ON07
%   %   % withdrawn, ON01 only a missing or unreadable cache, ON11 new;
%   %   % ERR04 from the answer keys, the gates' keys and the review's
%   %   % keys; the steps of a changed file from tables.Steps.Files; facts
%   %   % of depth 'quick' refused

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processClassify
%   % * ERR03 and ERR05 told apart, once the facts say why a file cannot
%   %   % be read

arguments
    facts
    options.Tables = []   % The tables of fcn_CarMesh3D_processSteps; needed
    options.FigNum = []   % Prints the class and findings if given; -1 for fast mode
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
    error('CarMesh3D:noTables', ['fcn_CarMesh3D_processClassify needs the tables of the process: ' ...
        'call it with Tables=fcn_CarMesh3D_processSteps. It does not fetch them itself.']);
end
tables = options.Tables;
% (the fields read below, in every mode: tables of an older form would
% give a wrong class without a word)
neededTables = {'Steps', 'Gates', 'Transitions', 'Repairs', 'ReviewKeys', 'Words', 'Version'};
if ~(isstruct(tables) && isscalar(tables) && all(isfield(tables, neededTables)) && isfield(tables.Gates, 'Key') && isfield(tables.Steps, 'Files') ...
        && isstruct(tables.Words) && all(isfield(tables.Words, {'StepStates', 'GateStates', 'Flags', 'StepsFrom'})))
    error('CarMesh3D:badInput', ['Tables must be the structure fcn_CarMesh3D_processSteps returns (fields Steps with Files, Gates with Key, ' ...
        'Transitions, Repairs, ReviewKeys, Words, Version).']);
end
% (a word of the repair table that is not in the tables' own lists of
% words stops the function: ruling RL54)
fcn_INTERNAL_checkRepairWords(tables);

if 0==flag_max_speed && flag_check_inputs
    if ~(isempty(options.FigNum) || (isnumeric(options.FigNum) && isscalar(options.FigNum)))
        error('CarMesh3D:badInput', 'FigNum must be empty or one number.');
    end
end

% Does the user want the result printed? (nothing is plotted)
flag_do_plots = 0;
if 0==flag_max_speed && ~isempty(options.FigNum)
    flag_do_plots = 1;
end

%% Main code

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% EDIT HERE (1 of 3): the kinds of error (design file, section 6.8, the
% list under the repair table; the codes are the case catalogue's). ERR00
% is everything else that is neither nominal nor a row of the repair
% table.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
errorTexts = struct( ...
    'ERR00', 'the folder''s facts are neither nominal nor a row of the repair table', ...
    'ERR01', 'the parameters file is missing while a mesh or edits exist', ...
    'ERR02', 'the raw mesh is missing for a vehicle whose script imports one', ...
    'ERR03', 'a file exists and cannot be read as its kind', ...
    'ERR04', 'an answers file names a gate that is not in the steps list', ...
    'ERR05', ['a flips, label-edits or answers file that is there and cannot be read as its kind ' ...
    '(its variable may be missing or have the wrong fields: the facts do not say which)']);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% EDIT HERE (2 of 3): the names used to read the facts.
%   fileNames: the files of facts.Files.Exists and .Readable
%   variableFiles: the three files for which "cannot be read" is reported
%       as ERR05 (their variable is missing or has the wrong fields)
%   editFiles: the files a person's work is saved in (for ERR01, ERR00)
%   kindWords: the kinds of folder
%   workingKind: the kind of folder that is a working copy (for ON11)
%   notFactFlags: see its line
% (Which watched file belongs to which step is in the tables:
% tables.Steps.Files, ruling RL31.)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
fileNames = {'Script', 'Parameters', 'RawMesh', 'LabelEdits', 'FaceFlips', 'LampFunctions', 'LampSources', ...
    'Mesh', 'Levels', 'Outline', 'Journal', 'Answers', 'BuildRecord', 'Stage1'};
variableFiles = {'LabelEdits', 'FaceFlips', 'Answers'};
editFiles = {'LabelEdits', 'FaceFlips', 'LampFunctions', 'Answers'};
kindWords = {'library', 'working', 'setAside', 'other'};
workingKind = 'working';
notFactFlags = {'findingPresent'};   % (the flag word of the tables that is not a fact of the folder)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% EDIT HERE (3 of 3): the codes of the repair table this function has a
% test for (each test is a case of fcn_INTERNAL_seen). A row of the table
% found by 'classify' and detectable, with a code that is not here, stops
% the function: the table and the code must be changed together.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
testedCodes = {'ON01', 'ON04', 'ON05', 'ON06', 'ON08', 'ON10', 'ON11'};
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% END OF EDIT HERE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

emptyFinding = struct('Code', '', 'Text', '', 'Evidence', '', 'Repair', '', 'FlagAsks', false, 'Steps', zeros(1, 0));
errorFindings = emptyFinding(1, []);
repairFindings = emptyFinding(1, []);

% The rows of the repair table that are this function's to find
repairRows = tables.Repairs;
flagMine = strcmp({repairRows.FoundBy}, 'classify');
if isfield(repairRows, 'FlagDetectable')
    flagMine = flagMine & arrayfun(@(oneRow) isequal(oneRow.FlagDetectable, true), repairRows);
end
myRows = repairRows(flagMine);
notTested = setdiff({myRows.Code}, testedCodes);
if ~isempty(notTested)
    error('CarMesh3D:badTable', ['The repair table has a row for classify that fcn_CarMesh3D_processClassify has no test for: %s. ' ...
        'Add the test (EDIT HERE 3 of 3), or mark the row FlagDetectable false.'], strjoin(notTested, ', '));
end

% 1. Do the facts have the form gather gives? If not, nothing else can be
% judged: an error, with the missing fields as the evidence.
% (Every field and every twin "...Known" that classify and decide read is
% required: no default reads "known". Ruling RL45.)
flagWords = fcn_INTERNAL_names(tables.Words.Flags);
for ithNot = 1:numel(notFactFlags)
    flagWords = flagWords(~strcmp(flagWords, notFactFlags{ithNot}));
end
kindText = '';
if isstruct(facts) && isscalar(facts) && isfield(facts, 'Kind')
    kindText = fcn_INTERNAL_text(facts.Kind);
end
missingFields = cell(1, 0);
if ~strcmp(kindText, 'setAside')
    missingFields = fcn_INTERNAL_missingFields(facts, fileNames, flagWords);
end
if ~isempty(missingFields)
    errorFindings(end+1) = fcn_INTERNAL_errorFinding(emptyFinding, 'ERR00', errorTexts, ...
        sprintf('the facts do not have the form expected; missing: %s', strjoin(missingFields, ', ')));
elseif ~any(strcmp(kindText, kindWords))
    errorFindings(end+1) = fcn_INTERNAL_errorFinding(emptyFinding, 'ERR00', errorTexts, ...
        sprintf('the kind of folder is "%s", which is not one of: %s', kindText, strjoin(kindWords, ', ')));
elseif strcmp(kindText, 'setAside')
    % (a set-aside copy has no process state: nothing else is looked at)
elseif ~strcmp(fcn_INTERNAL_text(facts.Depth), 'full')
    % The whole set of facts, or no class at all (rulings RL16, RL28)
    error('CarMesh3D:factsNotFull', ['A folder is classed only from facts gathered at depth ''full'' (these say depth ''%s''): ' ...
        'a quick look loads no mesh, so several findings could not be seen.'], fcn_INTERNAL_text(facts.Depth));
elseif ~isequal(facts.FlagSteady, true)
    % A file changed while the facts were gathered: gather again (RL46)
    error('CarMesh3D:factsNotSteady', ['A folder is classed only from facts that were steady while they were gathered (FlagSteady is not true): ' ...
        'a file changed meanwhile, so the facts may mix two states of the folder. Gather again.']);
else
    isThere = facts.Files.Exists;
    canRead = facts.Files.Readable;
    flagMesh = isequal(isThere.Mesh, true);
    thereEdits = editFiles(cellfun(@(name) isequal(isThere.(name), true), editFiles));

    % 2. The errors
    % ERR00: facts that contradict each other: the kind of folder against
    % the flags made from it; an entry of the gates' facts for no gate of
    % the table; a built mesh with no script to have built it
    kindFlags = {'inLibrary', 'library'; 'isWorkingCopy', workingKind};
    for ithFlag = 1:size(kindFlags, 1)
        thisFlag = kindFlags{ithFlag, 1};
        if isfield(facts.Flags, thisFlag) && isequal(facts.Flags.([thisFlag 'Known']), true) ...
                && ~isequal(isequal(facts.Flags.(thisFlag), true), strcmp(kindText, kindFlags{ithFlag, 2}))
            errorFindings(end+1) = fcn_INTERNAL_errorFinding(emptyFinding, 'ERR00', errorTexts, ...
                sprintf('Kind is ''%s'' and Flags.%s is %d: the two contradict each other', kindText, thisFlag, isequal(facts.Flags.(thisFlag), true))); %#ok<AGROW>
        end
    end
    gateNumbers = fcn_INTERNAL_gateNumbers(facts, tables);
    if any(gateNumbers == 0) || numel(unique(gateNumbers)) < numel(gateNumbers)
        errorFindings(end+1) = fcn_INTERNAL_errorFinding(emptyFinding, 'ERR00', errorTexts, ...
            'an entry of Gate has a Key that is no gate''s Key in the table, or two entries have the same Key');
    end
    if flagMesh && ~isequal(isThere.Script, true)
        errorFindings(end+1) = fcn_INTERNAL_errorFinding(emptyFinding, 'ERR00', errorTexts, ...
            'Files.Exists.Mesh is true and Files.Exists.Script is false: a built mesh with no script to have built it');
    end
    % ERR01: the parameters file missing while a mesh or edits exist
    if ~isequal(isThere.Parameters, true) && (flagMesh || ~isempty(thereEdits))
        errorFindings(end+1) = fcn_INTERNAL_errorFinding(emptyFinding, 'ERR01', errorTexts, ...
            sprintf('Files.Exists.Parameters is false; exist: %s', strjoin([repmat({'Mesh'}, 1, double(flagMesh)), thereEdits], ', ')));
    end
    % ERR02: the raw mesh missing for a vehicle whose script imports one.
    % Raised only on a known fact (rulings CG28, RL39): gather must say
    % that the raw mesh is expected in the folder (RawMeshExpectedKnown;
    % a large raw mesh, or the built-in sample's, is kept elsewhere by
    % design), the script's facts must be known, and a mesh must already
    % have been made from it
    flagMade = flagMesh || isequal(isThere.Stage1, true);
    if isequal(facts.RawMeshExpectedKnown, true) && isequal(facts.FlagScriptFactsKnown, true) && ~isequal(facts.ScriptFromBodyStyle, true) ...
            && isequal(isThere.Script, true) && ~isequal(isThere.RawMesh, true) && flagMade
        errorFindings(end+1) = fcn_INTERNAL_errorFinding(emptyFinding, 'ERR02', errorTexts, ...
            'Files.Exists.RawMesh is false; RawMeshExpectedKnown is true; ScriptFromBodyStyle is false; a mesh made from it exists');
    end
    % ERR03 and ERR05: a file that exists and cannot be read as its kind.
    % (An unreadable stage-1 cache beside a built mesh is row ON01.)
    for ithFile = 1:numel(fileNames)
        thisName = fileNames{ithFile};
        if ~isequal(isThere.(thisName), true) || isequal(canRead.(thisName), true)
            continue;
        end
        if strcmp(thisName, 'Stage1') && flagMesh
            continue;
        end
        thisCode = 'ERR03';
        if any(strcmp(thisName, variableFiles))
            thisCode = 'ERR05';
        end
        errorFindings(end+1) = fcn_INTERNAL_errorFinding(emptyFinding, thisCode, errorTexts, ...
            sprintf('Files.Exists.%s is true and Files.Readable.%s is false', thisName, thisName)); %#ok<AGROW>
    end
    % ERR03 again: a mesh file that reads as its kind by its list of
    % variables, and gave no mesh when it was asked for (ruling CG29)
    formOfFile = {'Mesh', 'Built'; 'RawMesh', 'Raw'};
    for ithForm = 1:size(formOfFile, 1)
        thisName = formOfFile{ithForm, 1};
        asked = fcn_INTERNAL_meshForm(facts, formOfFile{ithForm, 2});
        if isequal(isThere.(thisName), true) && isequal(canRead.(thisName), true) && asked.FlagAsked && ~asked.FlagMesh
            errorFindings(end+1) = fcn_INTERNAL_errorFinding(emptyFinding, 'ERR03', errorTexts, ...
                sprintf('Files.Readable.%s is true, and Files.MeshForms.%s gave no mesh: %s', thisName, formOfFile{ithForm, 2}, asked.Reason)); %#ok<AGROW>
        end
    end
    % ERR04: an answer for a gate that is not in the steps list: a key of
    % the answers file that is neither a gate's nor a question of the
    % review (rulings RL15, RL27)
    gateKeys = {tables.Gates.Key};
    gateKeys = gateKeys(~cellfun(@isempty, gateKeys));
    knownKeys = [reshape(gateKeys, 1, []), fcn_INTERNAL_names(tables.ReviewKeys)];
    unknownKeys = setdiff(fcn_INTERNAL_names(facts.AnswerKeys), knownKeys);
    if ~isempty(unknownKeys) && isequal(facts.Answers.FlagKnown, true)
        errorFindings(end+1) = fcn_INTERNAL_errorFinding(emptyFinding, 'ERR04', errorTexts, ...
            sprintf('AnswerKeys holds: %s; the gates'' keys: %s; the review''s keys: %s', strjoin(reshape(unknownKeys, 1, []), ', '), ...
            fcn_INTERNAL_list(gateKeys), fcn_INTERNAL_list(fcn_INTERNAL_names(tables.ReviewKeys))));
    end
    % ERR00: edits or answers with no built mesh. No allowed step saves
    % one before a mesh exists, and no row of the repair table covers it.
    % (With no parameters file either, ERR01 already says it.)
    if ~flagMesh && ~isempty(thereEdits) && isequal(isThere.Parameters, true)
        errorFindings(end+1) = fcn_INTERNAL_errorFinding(emptyFinding, 'ERR00', errorTexts, ...
            sprintf('Files.Exists.Mesh is false, and these exist: %s', strjoin(thereEdits, ', ')));
    end

    % 3. The rows of the repair table
    for ithCode = 1:numel(testedCodes)
        thisCode = testedCodes{ithCode};
        [flagSeen, evidence, moreSteps] = fcn_INTERNAL_seen(thisCode, facts, tables, workingKind);
        if ~flagSeen
            continue;
        end
        thisRow = myRows(strcmp({myRows.Code}, thisCode));
        if isempty(thisRow) && any(strcmp({repairRows.Code}, thisCode))
            % (the table has the row, and says it is not for classify to
            % report: found by another check, or not detectable yet)
            continue;
        end
        if isempty(thisRow)
            % (seen, and the table given has no row for it: fail closed)
            errorFindings(end+1) = fcn_INTERNAL_errorFinding(emptyFinding, 'ERR00', errorTexts, ...
                sprintf('%s, and the repair table given has no row %s for classify', evidence, thisCode)); %#ok<AGROW>
            continue;
        end
        thisRow = thisRow(1);
        oneFinding = emptyFinding;
        oneFinding.Code = thisRow.Code;
        oneFinding.Text = thisRow.Finding;
        oneFinding.Evidence = evidence;
        oneFinding.Repair = thisRow.Repair;
        oneFinding.FlagAsks = isequal(thisRow.FlagAsks, true);
        touched = reshape(thisRow.Steps, 1, []);
        if ~strcmp(thisRow.StepsFrom, 'fixed')
            touched = [touched, moreSteps]; %#ok<AGROW>
        end
        oneFinding.Steps = unique(touched);
        if isempty(oneFinding.Steps)
            oneFinding.Steps = zeros(1, 0);
        end
        repairFindings(end+1) = oneFinding; %#ok<AGROW>
    end
end

% 4. The class: exactly one
findings = [errorFindings, repairFindings];
if ~isempty(errorFindings)
    folderClass = 'error';
elseif ~isempty(repairFindings)
    folderClass = 'offNominal';
else
    folderClass = 'nominal';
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
    % (no plot: the class and the findings, as text)
    fprintf(1, 'Class of the folder: %s, %d finding(s)\n', folderClass, numel(findings));
    for ithFinding = 1:numel(findings)
        fprintf(1, '  %s  %s\n         evidence: %s\n', findings(ithFinding).Code, findings(ithFinding).Text, findings(ithFinding).Evidence);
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

%% fcn_INTERNAL_seen
function [flagSeen, evidence, moreSteps] = fcn_INTERNAL_seen(code, facts, tables, workingKind)
% The test on the facts for one code of the repair table: is it seen, the
% facts that show it (as text), and the steps the evidence names (used
% when the row's StepsFrom is 'gate' or 'file'). A fact that is not known
% is never guessed: the finding is then not seen.
flagSeen = false;
evidence = '';
moreSteps = zeros(1, 0);
isThere = facts.Files.Exists;
canRead = facts.Files.Readable;
switch code
    case 'ON01'
        % The stage-1 cache missing or unreadable beside a built mesh that
        % can be read; and every case in which the stage-1 form was asked
        % for and fell back beside such a mesh (ruling RL47). A cache that
        % is only out of date is no finding: the layer-2 function makes it
        % again (rulings RL22, D021).
        if isequal(isThere.Mesh, true) && isequal(canRead.Mesh, true)
            asked = facts.Files.MeshForms.Stage1;
            if ~isequal(isThere.Stage1, true)
                flagSeen = true;
                evidence = 'Files.Exists.Mesh is true and Files.Exists.Stage1 is false';
            elseif ~isequal(canRead.Stage1, true)
                flagSeen = true;
                evidence = 'Files.Exists.Stage1 is true and Files.Readable.Stage1 is false';
            elseif isequal(asked.FlagAsked, true) && (~isequal(asked.FlagFallback, false) || ~strcmp(fcn_INTERNAL_text(asked.Base), 'stage1'))
                flagSeen = true;
                evidence = sprintf('Files.MeshForms.Stage1 was asked for and fell back (Base ''%s'', FlagFallback %d): %s', ...
                    fcn_INTERNAL_text(asked.Base), ~isequal(asked.FlagFallback, false), fcn_INTERNAL_text(asked.Reason));
            end
        end
    case 'ON04'
        % A gate's answer with no fingerprint
        gateNumbers = fcn_INTERNAL_gateNumbers(facts, tables);
        parts = cell(1, 0);
        for ithGate = 1:numel(facts.Gate)
            if isequal(facts.Answers.FlagKnown, true) && ~isempty(fcn_INTERNAL_text(facts.Gate(ithGate).Answer)) && isempty(fcn_INTERNAL_text(facts.Gate(ithGate).AnswerFingerprint))
                flagSeen = true;
                parts{end+1} = sprintf('Gate(%d).Answer is "%s" and its AnswerFingerprint is empty', ithGate, fcn_INTERNAL_text(facts.Gate(ithGate).Answer)); %#ok<AGROW>
                thisGate = tables.Gates([tables.Gates.Number] == gateNumbers(ithGate));
                if ~isempty(thisGate)
                    moreSteps(end+1) = thisGate(1).Step; %#ok<AGROW>
                end
            end
        end
        evidence = strjoin(parts, '; ');
    case 'ON05'
        numEmpty = facts.LabelEdits.NumEmptyFilter;
        if isnumeric(numEmpty) && isscalar(numEmpty) && numEmpty > 0
            flagSeen = true;
            evidence = sprintf('LabelEdits.NumEmptyFilter is %d', numEmpty);
        end
    case 'ON06'
        numMissing = facts.FaceFlips.NumMissing;
        if isnumeric(numMissing) && isscalar(numMissing) && numMissing > 0   % (NaN: not worked out, so not seen)
            flagSeen = true;
            evidence = sprintf('FaceFlips.NumMissing is %d', numMissing);
        end
    case 'ON08'
        if isequal(facts.Commit.FlagLibraryChangedKnown, true) && isequal(facts.Commit.FlagLibraryChanged, true)
            flagSeen = true;
            changedNames = cell(1, 0);
            if isstruct(facts.Library.ChangedSinceStart)
                watched = fieldnames(facts.Library.ChangedSinceStart);
                for ithName = 1:numel(watched)
                    if isequal(facts.Library.ChangedSinceStart.(watched{ithName}), true)
                        changedNames{end+1} = watched{ithName}; %#ok<AGROW>
                        % (the steps this file belongs to: tables.Steps.Files, ruling RL31)
                        flagHolds = arrayfun(@(oneStep) any(strcmp(fcn_INTERNAL_names(oneStep.Files), watched{ithName})), tables.Steps);
                        moreSteps = [moreSteps, tables.Steps(flagHolds).Number]; %#ok<AGROW>
                    end
                end
            end
            evidence = sprintf('Commit.FlagLibraryChanged is true; Library.ChangedSinceStart: %s', fcn_INTERNAL_list(changedNames));
        end
    case 'ON10'
        % The script is known not to replay saved flips, whether or not
        % flips are saved (ruling RL48). A script that builds from a body
        % style is not judged here: an open question for the repo owner
        % (Q178), so no finding
        if isequal(facts.FlagScriptFactsKnown, true) && ~isequal(facts.ScriptReplaysFlips, true) && ~isequal(facts.ScriptFromBodyStyle, true)
            flagSeen = true;
            evidence = sprintf('ScriptReplaysFlips is false, ScriptFromBodyStyle is false (Files.Exists.FaceFlips is %d)', isequal(isThere.FaceFlips, true));
        end
    case 'ON11'
        % A working copy whose record of what it started from is missing,
        % cannot be read, or does not hold the fingerprint of the whole
        % folder (rulings RL24, RL47)
        if strcmp(fcn_INTERNAL_text(facts.Kind), workingKind)
            if ~isequal(facts.RestedOn.FlagStartKnown, true)
                flagSeen = true;
                evidence = sprintf('Kind is ''%s''; RestedOn.FlagStartKnown is false (StartExists %d): the start record cannot be read', ...
                    workingKind, isequal(facts.RestedOn.StartExists, true));
            elseif isempty(facts.RestedOn.Start)
                flagSeen = true;
                evidence = sprintf('Kind is ''%s'' and RestedOn.Start is empty', workingKind);
            elseif isempty(fcn_INTERNAL_text(facts.Library.FolderFingerprintAtStart))
                flagSeen = true;
                evidence = sprintf('Kind is ''%s''; the start record holds no fingerprint of the whole folder (Library.FolderFingerprintAtStart is empty)', workingKind);
            end
        end
    otherwise
        error('CarMesh3D:badTable', 'fcn_CarMesh3D_processClassify has no test for the code %s.', code);
end
end % Ends fcn_INTERNAL_seen

%% fcn_INTERNAL_checkRepairWords
function fcn_INTERNAL_checkRepairWords(tables)
% Stops on a word of the repair table that is not in the tables' own lists
% of words (ruling RL54): StepsFrom; the kind of item a row is next to;
% and its NextWord, which must be a state word of that kind of item or ''
repairRows = tables.Repairs;
for ithRow = 1:numel(repairRows)
    thisRow = repairRows(ithRow);
    if ~any(strcmp(thisRow.StepsFrom, tables.Words.StepsFrom))
        error('CarMesh3D:badTable', 'The repair row %s has StepsFrom "%s", which is not a word of tables.Words.StepsFrom.', thisRow.Code, thisRow.StepsFrom);
    end
    if ~any(strcmp(thisRow.FoundBy, {'classify', 'health'}))
        error('CarMesh3D:badTable', 'The repair row %s has FoundBy "%s"; fcn_CarMesh3D_processClassify knows classify and health.', thisRow.Code, thisRow.FoundBy);
    end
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
end % Ends fcn_INTERNAL_checkRepairWords

%% fcn_INTERNAL_gateNumbers
function gateNumbers = fcn_INTERNAL_gateNumbers(facts, tables)
% The number of the gate each entry of facts.Gate is about: the gate of
% the table whose Key is the entry's Key. 0 when no gate has that Key: an
% entry is never taken by its place in the list.
gateRows = tables.Gates;
gateKeys = {gateRows.Key};
gateNumbers = zeros(1, numel(facts.Gate));
for ithGate = 1:numel(facts.Gate)
    thisKey = fcn_INTERNAL_text(facts.Gate(ithGate).Key);
    match = find(strcmp(gateKeys, thisKey) & ~cellfun(@isempty, gateKeys), 1);
    if ~isempty(thisKey) && ~isempty(match)
        gateNumbers(ithGate) = gateRows(match).Number;
    end
end
end % Ends fcn_INTERNAL_gateNumbers

%% fcn_INTERNAL_missingFields
function missingFields = fcn_INTERNAL_missingFields(facts, fileNames, flagWords)
% The fields that classify and decide read and that the facts do not
% have, as names ({} when the facts have the form
% fcn_CarMesh3D_processGather gives). EVERY field and every twin
% ("...Known") that either function reads is here, so that no default
% ever reads "known" (ruling RL45): a missing one makes the folder an
% error (ERR00). The flags are those of the tables' own list of words.
missingFields = cell(1, 0);
if ~(isstruct(facts) && isscalar(facts))
    missingFields = {'(the facts are not one structure)'};
    return;
end
needed = {'Kind', 'ID', 'SetAsideTime', 'Depth', 'FlagSteady', 'Files.Exists', 'Files.Readable', ...
    'Files.MeshForms.Raw.FlagAsked', 'Files.MeshForms.Raw.FlagMesh', 'Files.MeshForms.Raw.Reason', ...
    'Files.MeshForms.Built.FlagAsked', 'Files.MeshForms.Built.FlagMesh', 'Files.MeshForms.Built.Reason', ...
    'Files.MeshForms.Stage1.FlagAsked', 'Files.MeshForms.Stage1.FlagFallback', 'Files.MeshForms.Stage1.Base', 'Files.MeshForms.Stage1.Reason', ...
    'Fingerprints', 'FlagFingerprintsKnown', 'BuildRecord', 'FlagBuildRecordKnown', ...
    'ScriptReplaysFlips', 'ScriptFromBodyStyle', 'FlagScriptFactsKnown', 'RawMeshExpectedKnown', ...
    'LabelEdits.FlagKnown', 'LabelEdits.NumEmptyFilter', 'LabelFingerprintsKnown', 'LabelFingerprints.Covers', ...
    'FaceFlips.NumMissing', 'FaceFlips.CoversFingerprint', 'FaceFlips.FlagRecordIsCurrent', 'FaceFlips.FlagRecordIsCurrentKnown', ...
    'RestedOn.Start', 'RestedOn.StartExists', 'RestedOn.FlagStartKnown', 'Answers.FlagKnown', 'Gate', ...
    'Lamps.FlagCountsKnown', 'Lamps.NumLampFaces', 'Lamps.NumWithoutKind', 'Lamps.FlagEveryLampHasKind', ...
    'Lamps.FlagUnitsKnown', 'Lamps.UnitsFromLabels', 'Lamps.UnitsInFile', ...
    'Review.FlagApproved', 'Review.NumReviewAnswered', 'Review.FlagAnswersMatch', 'Review.FlagAnswersMatchKnown', ...
    'Review.FlagRestedOnMatches', 'Review.FlagRestedOnKnown', 'AnswerKeys', ...
    'Commit.ChangedFiles', 'Commit.OnlyInLibrary', 'Commit.FlagLibraryChanged', 'Commit.FlagLibraryChangedKnown', ...
    'Library.FlagGiven', 'Library.ChangedSinceStart', 'Library.FolderFingerprintAtStart', 'Flags'};
for ithFile = 1:numel(fileNames)
    needed{end+1} = ['Files.Exists.' fileNames{ithFile}]; %#ok<AGROW>
    needed{end+1} = ['Files.Readable.' fileNames{ithFile}]; %#ok<AGROW>
end
for ithFlag = 1:numel(flagWords)
    needed{end+1} = ['Flags.' flagWords{ithFlag}]; %#ok<AGROW>
    needed{end+1} = ['Flags.' flagWords{ithFlag} 'Known']; %#ok<AGROW>
end
% Each name is looked up: every structure on the way must be one
% structure that has the next name. (The names of one structure follow
% each other in the list, so the structure they are in is found once and
% kept for the next name: this list is walked at every call, and splitting
% every name anew took most of a call's time, measured 2026-12-28.)
lastParent = char(0);
parentValue = [];
flagParent = false;
for ithNeeded = 1:numel(needed)
    thisPath = needed{ithNeeded};
    dots = find(thisPath == '.');
    if isempty(dots)
        parentName = '';
        leafName = thisPath;
    else
        parentName = thisPath(1:dots(end) - 1);
        leafName = thisPath(dots(end) + 1:end);
    end
    if ~strcmp(parentName, lastParent)
        % (the structure this name is in: walked down from the facts)
        parentValue = facts;
        flagParent = true;
        if ~isempty(parentName)
            startAt = 1;
            for cutAt = [find(parentName == '.'), numel(parentName) + 1]
                partName = parentName(startAt:cutAt - 1);
                startAt = cutAt + 1;
                if isstruct(parentValue) && isscalar(parentValue) && isfield(parentValue, partName)
                    parentValue = parentValue.(partName);
                else
                    flagParent = false;
                    break;
                end
            end
        end
        lastParent = parentName;
    end
    if ~(flagParent && isstruct(parentValue) && isscalar(parentValue) && isfield(parentValue, leafName))
        missingFields{end+1} = thisPath; %#ok<AGROW>
    end
end
gateFields = {'Key', 'Ran', 'Pass', 'CheckText', 'Fingerprint', 'Answer', 'AnswerFingerprint', 'Who', 'When', 'FlagSkipped', 'Problem'};
if isfield(facts, 'Gate')
    for ithField = 1:numel(gateFields)
        if ~(isstruct(facts.Gate) && isfield(facts.Gate, gateFields{ithField}))
            missingFields{end+1} = ['Gate.' gateFields{ithField}]; %#ok<AGROW>
        end
    end
end
end % Ends fcn_INTERNAL_missingFields

%% fcn_INTERNAL_meshForm
function asked = fcn_INTERNAL_meshForm(facts, formName)
% What facts.Files.MeshForms says of one form of the mesh, with every
% field there ("not asked" when the facts do not hold it)
asked = struct('FlagAsked', false, 'FlagMesh', false, 'FlagFallback', false, 'Reason', '');
if isfield(facts.Files, 'MeshForms') && isstruct(facts.Files.MeshForms) && isfield(facts.Files.MeshForms, formName)
    given = facts.Files.MeshForms.(formName);
    flagNames = {'FlagAsked', 'FlagMesh', 'FlagFallback'};
    for ithName = 1:numel(flagNames)
        if isstruct(given) && isscalar(given) && isfield(given, flagNames{ithName})
            asked.(flagNames{ithName}) = isequal(given.(flagNames{ithName}), true);
        end
    end
    if isstruct(given) && isscalar(given) && isfield(given, 'Reason')
        asked.Reason = fcn_INTERNAL_text(given.Reason);
    end
end
end % Ends fcn_INTERNAL_meshForm

%% fcn_INTERNAL_errorFinding
function oneFinding = fcn_INTERNAL_errorFinding(emptyFinding, code, errorTexts, evidence)
% One finding of the class error: its code, the words of its kind and the
% facts that show it. An error has no repair and touches no single step.
oneFinding = emptyFinding;
oneFinding.Code = code;
oneFinding.Text = errorTexts.(code);
oneFinding.Evidence = evidence;
end % Ends fcn_INTERNAL_errorFinding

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
