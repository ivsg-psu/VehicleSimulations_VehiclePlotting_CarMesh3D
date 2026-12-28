function [reviewFacts, info] = fcn_CarMesh3D_meshReviewFingerprints(vehicleMesh, checks, options)
% fcn_CarMesh3D_meshReviewFingerprints
% For each check of the review (the Model Reviewer's questions: overall,
% labels, patchy labels, normals, headlights, brake lights, realism),
% works out the check's fingerprint NOW from a mesh: the fingerprint of
% the data that question would show. And, given a review's saved answers,
% says for each answered question whether the fingerprint saved with the
% answer is the one now, that is, whether the answer still rests on what
% the person saw.
%
% This is a layer-2 function ("mesh products") of the process design
% (Documents/Documentation_CarMesh3D_processStructure.md, section 11.9,
% ruling RL14). It is given a mesh and reads no file, reads no
% preference, opens no window and writes nothing. It returns fingerprints
% and true/false only: no state word ("stale", "current"). Those belong
% to the layer above.
%
% HOW A CHECK GIVES ITS FINGERPRINT. Each check is one of the review's
% assessment functions (fcn_CarMesh3D_assess_...), called in its
% fingerprint mode (Mode='fingerprint'), which draws nothing. It is handed
% the mesh in the structure the assessment functions take in place of a
% folder (the fields ID, Files, Mesh, as fcn_CarMesh3D_reviewInput makes
% it, and as fcn_CarMesh3D_processGather already hands the two gates'
% assessments their mesh), so the assessment loads nothing itself.
%
% THE LIST OF CHECKS IS AN INPUT. This function does not find the list:
% the caller passes the table fcn_CarMesh3D_reviewChecks returns. To get
% it with NO preference read, the caller gives that function TurnedOff as
% an empty cell array:
%       checks = fcn_CarMesh3D_reviewChecks(TurnedOff={}, FigNum=-1);
% (With TurnedOff left out, fcn_CarMesh3D_reviewChecks reads the MATLAB
% preference CarMesh3D/ReviewChecksOff. Given {} it does not, and it then
% only asks each assessment to describe itself, which reads nothing.)
% A check that is turned off in the list is fingerprinted all the same:
% whether a check is on does not change what its answer rested on.
%
% WHICH CHECKS ARE RUN: ONLY THOSE KNOWN TO NEED THE MESH ALONE (the EDIT
% HERE block in the code). Each was read on 2026-12-27; in fingerprint
% mode each reads no file and no preference, opens no window and writes
% nothing, and its fingerprint is made of these fields of the mesh:
%       overall       Vertices, Faces, FaceColors, FaceAlpha
%       labels        Vertices, Faces, LabelFacePart, LabelFaceLamp
%       patchyLabels  Vertices, Faces, LabelFacePart, LabelFaceLamp
%       normals       Vertices, Faces
%       headlights    Vertices, Faces, LabelFaceLamp, FaceColors
%       brakeLights   Vertices, Faces, LabelFaceLamp, FaceColors
% A check is run only when its key is on that list AND its function is
% the repo's own function of that key (fcn_CarMesh3D_assess_<key>, not a
% stand-in of the same key).
%
% A CHECK THAT IS NOT RUN IS NEVER LEFT OUT QUIETLY: it is returned in
% reviewFacts.NotKnown with its key and the reason, and
% reviewFacts.FlagAllKnown is false. Today that is one check:
%       realism       its fingerprint is made from this mesh AND the mesh
%                     of another vehicle (the approved exemplar of the
%                     vehicle's body style). To find it, the check reads
%                     the list of body styles (Data\bodyStyles.csv) and
%                     other vehicles' folders, and it needs the vehicle's
%                     body style, which a mesh does not hold.
% Any other check (a new assessment added to the list, or a function
% handed in for a test) is "not known" until it has been read and added
% to the EDIT HERE list. A listed check whose call stops with an error is
% "not known" too, with the error's message as the reason.
%
% WHERE THE RULE COMES FROM, AND WHERE THIS DIFFERS. With Answers given,
% this is the main window's own function, fcn_INTERNAL_reviewMatches in
% fcn_CarMesh3D_main (which stays there until the main window is switched
% over, plan step P5). As there: only the rows whose Status is "answered"
% and whose Assessment is a check of the list are judged (the two gates'
% own answers in the same file are judged by their gates, not here); each
% is asked for the fingerprint of its question (Key); and the answers
% match when every one judged has its saved fingerprint AND at least one
% was judged. The differences, each on purpose:
%   1. THE MESH IS GIVEN. The main window hands each check the working
%      copy's FOLDER, and the check loads the mesh itself
%      (fcn_CarMesh3D_reviewInput, through
%      fcn_CarMesh3D_meshWithLabelEdits, which chooses between the built
%      mesh and the stage-1 mesh with the edits by file times, and then
%      turns faces, applies the flips and attaches the lamp functions).
%      So the fingerprints here are those of the main window only when
%      the mesh given is the mesh that loader would make: the caller
%      chooses the form (fcn_CarMesh3D_meshForm's 'display' form is the
%      one described as "the mesh the viewers show"). This function
%      cannot check that.
%   2. THE LIST IS GIVEN, with no preference read (see above). The main
%      window calls fcn_CarMesh3D_reviewChecks with its default, which
%      reads the preference; that changes only which checks are "on",
%      which neither function uses.
%   3. REALISM IS NOT RUN (see above): the main window runs it. With a
%      saved answer to realism the match is "not known"
%      (FlagAnswersMatchKnown false), unless another answer is known not
%      to match, which settles it as "does not match" (ruling RL37).
%   3b. NO ANSWERED ROW: the main window says "does not match"; here it
%      is "not known" (nothing was judged), with NumAnswered 0 saying
%      why.
%   4. NOTHING IS KEPT between calls. The main window keeps its result
%      per review file, file time and mesh time; this function reads no
%      time and keeps nothing.
%   5. EVERY ANSWER IS JUDGED. The main window stops at the first answer
%      that does not match; here each answered row gets its own
%      FlagMatches.
%   6. AN ERROR is not "does not match". In the main window any error (a
%      check that stops, an answers table without a needed column) gives
%      "does not match". Here a check that stops is "not known", and an
%      answers table without its columns is an error
%      (CarMesh3D:badInput).
%
% FORMAT:
%
%       [reviewFacts, info] = fcn_CarMesh3D_meshReviewFingerprints(vehicleMesh, checks, (Answers=answersTable), (FigNum=figNum))
%
% INPUTS:
%
%      vehicleMesh: a mesh structure, with Vertices and Faces. The checks
%      also use, when the mesh has them: FaceColors, FaceAlpha,
%      LabelFacePart, LabelFaceLamp.
%
%      checks: the list of the review's checks, the table
%      fcn_CarMesh3D_reviewChecks returns (see above for how to get it
%      with no preference read). Used: its columns Key (the check's key)
%      and Function (the assessment's function handle), and, when it has
%      it, Questions (each check's questions, for their keys; a check
%      with none listed has one question, of the check's own key).
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Answers: a review's saved answers, the table
%      fcn_CarMesh3D_recordAnswers returns (its columns Assessment, Key,
%      Status and Fingerprint are used). [] (default): no answers are
%      judged.
%
%      FigNum: not used (no plot); -1 for fast mode (the mesh, the list
%      and the answers are not checked for their kind).
%
% OUTPUTS:
%
%      reviewFacts: a structure:
%           Checks: a 1 x N structure array, one entry per question of
%               the list (and one more for an answered question of a
%               listed check that the list does not name), in the list's
%               order:
%                   Assessment: the check's key
%                   Key: the question's key (today the same)
%                   FlagKnown: true when the fingerprint was worked out
%                   Fingerprint: the fingerprint now, a 1 x 64 char
%                       array; '' when not known
%                   Reason: why it is not known; '' when it is
%           NotKnown: an M x 2 cell array of text, one row per entry of
%               Checks that is not known: its question's key, and the
%               reason (0 x 2 when every check is known)
%           FlagAllKnown: true when every entry of Checks is known
%           FlagAnswersGiven: true when Answers was given
%           Answers: a 1 x K structure array, one entry per answered row
%               that was judged (see above), in the table's order:
%                   Assessment, Key: the row's
%                   SavedFingerprint: the fingerprint saved with the
%                       answer
%                   FingerprintNow: the question's fingerprint now; ''
%                       when not known
%                   FlagKnown: true when the fingerprint now is known
%                   FlagMatches: true when it is known and equals the
%                       saved one
%               (1 x 0 when no answers were given or none was judged)
%           NumAnswered: K, the answered rows judged
%           NumCompared: how many of them could be compared (FlagKnown)
%           NumMatching: how many of them match
%           FlagAnswersMatch, FlagAnswersMatchKnown: whether the answers
%               as a whole still match, and whether that is known
%               (ruling RL37). ALWAYS read the two together:
%                 a. one answered row is KNOWN not to match: Match false,
%                    Known true, whatever else is not known (one answer
%                    that does not match settles the whole);
%                 b. no answered row was judged (NumAnswered is 0, or no
%                    answers were given): Match false, Known false
%                    (nothing was judged; the main window says "does not
%                    match" here);
%                 c. every answered row could be compared and all match:
%                    Match true, Known true;
%                 d. otherwise (no known mismatch, and an answered row
%                    that could not be compared): Match false, Known
%                    false. Match means nothing by itself then.
%
%      info: a structure:
%           NumChecks: how many entries Checks has
%           NumKnown: how many of them are known
%           MeshOnlyChecks: the keys of the checks this function runs
%               (the EDIT HERE list), a 1 x N cell array
%
% DEPENDENCIES:
%
%      the assessment functions handed in through checks (today
%      fcn_CarMesh3D_assess_overall, _labels, _patchyLabels, _normals,
%      _headlights, _brakeLights), and what they call
%      (fcn_CarMesh3D_reviewInput, fcn_CarMesh3D_fingerprint)
%
% EXAMPLES:
%
%       checks = fcn_CarMesh3D_reviewChecks(TurnedOff={}, FigNum=-1);
%       displayMesh = fcn_CarMesh3D_meshForm(folder, 'display');
%       answers = fcn_CarMesh3D_recordAnswers(folder);
%       reviewFacts = fcn_CarMesh3D_meshReviewFingerprints(displayMesh, checks, Answers=answers);
%
%       See the script: script_test_fcn_CarMesh3D_meshReviewFingerprints.m
%       for a full test suite.
%
% This function was written on 2026_12_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_meshReviewFingerprints
%   % * First write (drafted with Claude): layer 2 of the process design,
%   %   % ruling RL14 of its section 11.9. The rule for the answers is
%   %   % that of fcn_CarMesh3D_main's fcn_INTERNAL_reviewMatches, which
%   %   % stays in main until the main window is switched over (plan step
%   %   % P5), with the differences listed in the header
%   % * After review (drafted with Claude; ruling RL37): one answer known
%   %   % not to match settles the whole match as known "does not match";
%   %   % an answer that cannot be compared, with no known mismatch, makes
%   %   % the match "not known" (FlagAnswersMatch false then); no answered
%   %   % row is "not known" too

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_meshReviewFingerprints
%   % * The realism check is "not known": the lead to rule on it (design
%   %   % file, section 11.9, ruling RL14)
%   % * Which form of the mesh the caller gives, so that the fingerprints
%   %   % are those the Model Reviewer saved (see difference 1 in the
%   %   % header)
%   % * fcn_CarMesh3D_main to call this function in place of its own copy
%   %   % (plan step P5)

arguments
    vehicleMesh
    checks
    options.Answers = []        % A review's saved answers (a table); [] for none
    options.FigNum = []         % Not used; -1 for fast mode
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
flagAnswersGiven = ~(isnumeric(options.Answers) && isempty(options.Answers));
if 0==flag_max_speed
    if flag_check_inputs
        % The mesh must be one structure with its vertices and faces
        if ~(isstruct(vehicleMesh) && isscalar(vehicleMesh) && isfield(vehicleMesh, 'Vertices') && isfield(vehicleMesh, 'Faces'))
            error('CarMesh3D:badInput', 'vehicleMesh must be a mesh: one structure with Vertices and Faces.');
        end
        % The list of checks must be the table fcn_CarMesh3D_reviewChecks
        % makes: a key and a function handle per check
        if ~(istable(checks) && all(ismember({'Key', 'Function'}, checks.Properties.VariableNames)) && iscell(checks.Function) ...
                && all(cellfun(@(oneFunction) isa(oneFunction, 'function_handle'), checks.Function)))
            error('CarMesh3D:badInput', 'checks must be the table fcn_CarMesh3D_reviewChecks returns: its columns Key and Function are used.');
        end
        % The answers must be the table fcn_CarMesh3D_recordAnswers
        % returns
        if flagAnswersGiven && ~(istable(options.Answers) && all(ismember({'Assessment', 'Key', 'Status', 'Fingerprint'}, options.Answers.Properties.VariableNames)))
            error('CarMesh3D:badInput', 'Answers must be the table fcn_CarMesh3D_recordAnswers returns: its columns Assessment, Key, Status and Fingerprint are used.');
        end
    end
end

%% Main code starts here

% EDIT HERE: the checks that give their fingerprint from the mesh ALONE.
% One row per check: its key (the assessment function's name after
% fcn_CarMesh3D_assess_). A check is put on this list only after its
% function has been READ and found, in its fingerprint mode, to read no
% file and no preference, to open no window and to write nothing, when
% it is handed the mesh in a structure (see the header for what each
% fingerprint is made of).
meshOnlyChecks = {'overall', 'labels', 'patchyLabels', 'normals', 'headlights', 'brakeLights'};
% The checks known NOT to: the key, and the reason given in NotKnown
notMeshOnlyChecks = { ...
    'realism', ['its fingerprint is made from this mesh and the mesh of another vehicle (its body style''s approved exemplar): ' ...
    'the check reads the list of body styles and other vehicles'' folders, and needs the vehicle''s body style, which a mesh does not hold']};
% The reason for a check that is on neither list, and for a function
% that is not the repo's own function of its key
reasonNotRead = 'this check is not on the list of checks that were read and found to need the mesh alone (fcn_CarMesh3D_meshReviewFingerprints, EDIT HERE)';
reasonNotOwn = 'the function handed in for this check is not the repo''s own function of this key, so it was not run';
% The start of the assessment functions' names
assessPrefix = 'fcn_CarMesh3D_assess_';
% End of EDIT HERE

% The mesh, in the structure the assessment functions take in place of a
% folder (Files is left with no field, so that nothing looks for a file)
given = struct('ID', '', 'Name', '', 'Files', struct(), 'Mesh', vehicleMesh, 'MeshSource', '', 'BodyStyle', '');

% Every question of the list, in order, each with its fingerprint now
checkKeys = cellstr(string(checks.Key(:)))';
oneCheck = struct('Assessment', '', 'Key', '', 'FlagKnown', false, 'Fingerprint', '', 'Reason', '');
checkFacts = repmat(oneCheck, 1, 0);
for ith_check = 1:numel(checkKeys)
    questionKeys = fcn_INTERNAL_questionKeys(checks, ith_check, checkKeys{ith_check});
    for ith_question = 1:numel(questionKeys)
        checkFacts(end+1) = fcn_INTERNAL_oneFingerprint(oneCheck, given, checks.Function{ith_check}, checkKeys{ith_check}, ...
            questionKeys{ith_question}, meshOnlyChecks, notMeshOnlyChecks, reasonNotRead, reasonNotOwn, assessPrefix); %#ok<AGROW>
    end
end

% The saved answers, judged one by one (the rows the main window judges:
% answered, and of a check of the list)
oneAnswer = struct('Assessment', '', 'Key', '', 'SavedFingerprint', '', 'FingerprintNow', '', 'FlagKnown', false, 'FlagMatches', false);
answerFacts = repmat(oneAnswer, 1, 0);
if flagAnswersGiven
    answers = options.Answers;
    for ith_row = 1:height(answers)
        assessmentKey = char(string(answers.Assessment(ith_row)));
        questionKey = char(string(answers.Key(ith_row)));
        checkRow = find(strcmp(checkKeys, assessmentKey), 1);
        if ~strcmp(char(string(answers.Status(ith_row))), 'answered') || isempty(checkRow)
            continue;
        end
        % (the question's fingerprint now: from the list, or, for a
        % question the list does not name, asked of its check now)
        place = find(strcmp({checkFacts.Assessment}, assessmentKey) & strcmp({checkFacts.Key}, questionKey), 1);
        if isempty(place)
            checkFacts(end+1) = fcn_INTERNAL_oneFingerprint(oneCheck, given, checks.Function{checkRow}, assessmentKey, ...
                questionKey, meshOnlyChecks, notMeshOnlyChecks, reasonNotRead, reasonNotOwn, assessPrefix); %#ok<AGROW>
            place = numel(checkFacts);
        end
        judged = oneAnswer;
        judged.Assessment = assessmentKey;
        judged.Key = questionKey;
        judged.SavedFingerprint = char(string(answers.Fingerprint(ith_row)));
        judged.FingerprintNow = checkFacts(place).Fingerprint;
        judged.FlagKnown = checkFacts(place).FlagKnown;
        judged.FlagMatches = judged.FlagKnown && strcmp(judged.FingerprintNow, judged.SavedFingerprint);
        answerFacts(end+1) = judged; %#ok<AGROW>
    end
end

flagKnown = [checkFacts.FlagKnown];
notKnown = cell(0, 2);
for ith_check = find(~flagKnown)
    notKnown(end+1, :) = {checkFacts(ith_check).Key, checkFacts(ith_check).Reason}; %#ok<AGROW>
end

reviewFacts = struct();
reviewFacts.Checks = checkFacts;
reviewFacts.NotKnown = notKnown;
reviewFacts.FlagAllKnown = all(flagKnown);
reviewFacts.FlagAnswersGiven = flagAnswersGiven;
reviewFacts.Answers = answerFacts;
reviewFacts.NumAnswered = numel(answerFacts);
reviewFacts.NumCompared = nnz([answerFacts.FlagKnown]);
reviewFacts.NumMatching = nnz([answerFacts.FlagMatches]);
% The match over all the answers (ruling RL37), in this order:
%   1. one answered row that is KNOWN not to match settles it: the
%      answers do not match, and that is known, whatever else is not;
%   2. no answered row at all: nothing was judged, so nothing is known;
%   3. every answered row known, and all matching: they match, known;
%   4. otherwise (no known mismatch, and an answered row that could not
%      be compared): not known. FlagAnswersMatch is then false, and
%      means nothing by itself.
flagKnownMismatch = reviewFacts.NumCompared > reviewFacts.NumMatching;
if flagKnownMismatch
    reviewFacts.FlagAnswersMatch = false;
    reviewFacts.FlagAnswersMatchKnown = true;
elseif reviewFacts.NumAnswered == 0
    reviewFacts.FlagAnswersMatch = false;
    reviewFacts.FlagAnswersMatchKnown = false;
elseif reviewFacts.NumCompared == reviewFacts.NumAnswered
    reviewFacts.FlagAnswersMatch = true;
    reviewFacts.FlagAnswersMatchKnown = true;
else
    reviewFacts.FlagAnswersMatch = false;
    reviewFacts.FlagAnswersMatchKnown = false;
end

info = struct();
info.NumChecks = numel(checkFacts);
info.NumKnown = nnz(flagKnown);
info.MeshOnlyChecks = meshOnlyChecks;

%% Any debugging?
% (nothing is plotted: FigNum is used only for fast mode)
if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function

%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   ______                _   _
%  |  ____|              | | (_)
%  | |__ _   _ _ __   ___| |_ _  ___  _ __  ___
%  |  __| | | | '_ \ / __| __| |/ _ \| '_ \/ __|
%  | |  | |_| | | | | (__| |_| | (_) | | | \__ \
%  |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Functions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_questionKeys
function questionKeys = fcn_INTERNAL_questionKeys(checks, checkRow, checkKey)
% The keys of one check's questions, from the list's column Questions
% (what the check said when asked to describe itself). A list without
% that column, or a check with no question listed, has one question, of
% the check's own key.
questionKeys = {checkKey};
if ~ismember('Questions', checks.Properties.VariableNames) || ~iscell(checks.Questions)
    return;
end
questions = checks.Questions{checkRow};
if isstruct(questions) && ~isempty(questions) && isfield(questions, 'Key')
    listed = cell(1, numel(questions));
    for ith_question = 1:numel(questions)
        listed{ith_question} = char(string(questions(ith_question).Key));
    end
    questionKeys = unique(listed, 'stable');
end
end % Ends fcn_INTERNAL_questionKeys

%% fcn_INTERNAL_oneFingerprint
function checkFact = fcn_INTERNAL_oneFingerprint(checkFact, given, checkFunction, checkKey, questionKey, ...
    meshOnlyChecks, notMeshOnlyChecks, reasonNotRead, reasonNotOwn, assessPrefix)
% One question's fingerprint now, or why it is not known. The check is
% run only when its key is on the list of checks that need the mesh
% alone and its function is the repo's own function of that key. A check
% that stops with an error is "not known", with the error's message.
checkFact.Assessment = checkKey;
checkFact.Key = questionKey;
knownNot = find(strcmp(notMeshOnlyChecks(:, 1), checkKey), 1);
if ~isempty(knownNot)
    checkFact.Reason = notMeshOnlyChecks{knownNot, 2};
    return;
end
if ~any(strcmp(meshOnlyChecks, checkKey))
    checkFact.Reason = reasonNotRead;
    return;
end
if ~(isa(checkFunction, 'function_handle') && strcmp(func2str(checkFunction), [assessPrefix checkKey]))
    checkFact.Reason = reasonNotOwn;
    return;
end
try
    result = checkFunction(given, 'Mode', 'fingerprint', 'Key', questionKey, 'FigNum', -1);
    fingerprint = char(string(result.Fingerprint));
    if isempty(fingerprint)
        checkFact.Reason = 'the check gave no fingerprint';
        return;
    end
    checkFact.Fingerprint = fingerprint;
    checkFact.FlagKnown = true;
catch checkError
    checkFact.Reason = sprintf('the check could not run: %s', checkError.message);
end
end % Ends fcn_INTERNAL_oneFingerprint
