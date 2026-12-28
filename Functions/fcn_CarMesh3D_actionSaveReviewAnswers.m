function [state, info] = fcn_CarMesh3D_actionSaveReviewAnswers(workingFolder, libraryFolder, reviewAnswers, options)
% fcn_CarMesh3D_actionSaveReviewAnswers
% The action "save the review's answers" (row TR18 of the transitions
% table, Documents/Documentation_CarMesh3D_processStructure.md, section
% 6.9; ruling RL27): the answers a person gave to the review's questions
% are saved in the working copy. It is an action of layer 4: it checks
% first that it is allowed, writes only through layer 1
% (fcn_CarMesh3D_recordAnswers, fcn_CarMesh3D_recordJournal), and checks
% its row's promises at the end. It opens no window and asks the person
% nothing.
%
% WHETHER IT IS ALLOWED is asked on the working copy's state: gates 1 to 5
% passed or implied.
%
% CHECKED AS A WHOLE: every answer is looked at before the first is written.
% One that fails this check stops the whole save, with nothing written:
%   - its key is not a review question's (tables.ReviewKeys), so no gate is
%     answered by this door;
%   - its answer is not Yes or No (layer 1 writes no other answer);
%   - it has no fingerprint of what the person saw;
%   - its key is given twice;
%   - the fingerprint of its question now is not known (the facts have no
%     entry for it, or FlagKnown is false);
%   - its fingerprint differs from the fingerprint of its question now
%     (ruling RL78).
% It is not all-or-nothing beyond that: if layer 1 still refuses or stops
% part-way, the earlier answers STAY written, and info.Refused says how many
% were written and which was not (ruling RL80). (A review file that cannot be
% read, or lacks a column, is refused by layer 1 at the first answer.)
%
% WHAT AN ANSWER RESTS ON is the fingerprint handed in with it: what the
% person saw, from the question's own check. It is saved only when it equals
% the fingerprint of that question now, as begin's facts hold it
% (facts.Review.QuestionFingerprints, ruling RL78), so that an answer given
% on an older picture is not recorded as resting on today's data.
%
% THE JOURNAL: the action's one line ("review answers saved"); layer 1 adds
% a line of its own for each answer it writes (ruling RL70). Answers that
% change nothing are skipped by layer 1; when all are, nothing is written.
% That is not a refusal (ruling RL79): info.Refused is '', FlagDone true,
% info.Records.Writer.FlagWritten false, and end checks row TR22 (nothing at
% all may have changed).
%
% NOT SAVED: a comment or a score with an answer (layer 1 has no option for
% them).
%
% FORMAT:
%
%       [state, info] = fcn_CarMesh3D_actionSaveReviewAnswers(workingFolder, libraryFolder, reviewAnswers, (Who=name), (FlagDryRun=false), (FigNum=figNum))
%
% INPUTS:
%
%      workingFolder: the vehicle's working copy.
%
%      libraryFolder: the vehicle's folder in the library (it is only
%      read).
%
%      reviewAnswers: a structure array (or a table) with the fields Key,
%      Answer and Fingerprint, one element per question answered.
%      Fingerprint is that of what the person was shown.
%
%      The folders are given by position; neither has a default (ruling
%      RL73).
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Who: who answers; handed to layer 1. Default: the computer's user
%      name.
%
%      FlagDryRun: true to ask only: nothing is written, and info.DryRun
%      says what would happen. Default false.
%
%      FigNum: if given (and not -1), the result is printed. Nothing is
%      plotted. -1 prints nothing (fast mode).
%
% OUTPUTS:
%
%      state: the state of the working copy after the action; the state
%      before when it was refused by allowed or was a dry run.
%
%      info: as fcn_CarMesh3D_actionEnd completes it, and:
%           LibraryFolder, WorkingFolder: the two folders, canonical
%           Steps: what was done, in order, as sentences
%           NumWritten: how many answers were written
%           Records: Writer (what fcn_CarMesh3D_recordAnswers reported for
%               the last answer handed to it, or []); Writer.FlagWritten
%               false means nothing was written by the whole save
%           DryRun: for a dry run: FlagAllowed, Reason, Steps
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_actionBegin, fcn_CarMesh3D_actionEnd,
%      fcn_CarMesh3D_recordAnswers, fcn_CarMesh3D_recordJournal
%
% EXAMPLES:
%
%       reviewAnswers = struct('Key', 'overall', 'Answer', 'Yes', 'Fingerprint', fingerprintSeen);
%       [state, info] = fcn_CarMesh3D_actionSaveReviewAnswers(workingFolder, libraryFolder, reviewAnswers, Who='SBB');
%
%       See the script: script_test_fcn_CarMesh3D_actionSaveReviewAnswers.m
%       for a full test suite.
%
% This function was written on 2026_12_28 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_actionSaveReviewAnswers
%   % * First write (drafted with Claude): layer 4 of the process design,
%   %   % row TR18, ruling RL27
%   % * A repeat that writes nothing is done, not refused (ruling RL79);
%   %   % the header says what a part-way stop leaves (ruling RL80)
%   % * Each fingerprint handed in must equal the question's fingerprint
%   %   % now, from the facts (ruling RL78)
%   % * A repeat that writes nothing is checked against its own row, TR22

% TO-DO:
%
% (none)

arguments
    workingFolder
    libraryFolder
    reviewAnswers
    options.Who = ''             % Who answers; '' for the computer's user name
    options.FlagDryRun = false   % True: ask only, write nothing
    options.FigNum = []          % Prints the result if given; -1 for fast mode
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
% Checked in every mode: this action writes.
for name = {workingFolder, libraryFolder}
    if ~((ischar(name{1}) && isrow(name{1})) || (isstring(name{1}) && isscalar(name{1}))) || strlength(string(name{1})) == 0
        error('CarMesh3D:badInput', 'workingFolder and libraryFolder must each be the name of a folder (text).');
    end
end
if istable(reviewAnswers)
    reviewAnswers = table2struct(reviewAnswers);
end
if ~(isstruct(reviewAnswers) && all(isfield(reviewAnswers, {'Key', 'Answer', 'Fingerprint'})))
    error('CarMesh3D:badInput', 'reviewAnswers must be a structure array (or a table) with the fields Key, Answer and Fingerprint.');
end
keys = cell(1, numel(reviewAnswers));
answers = keys;
fingerprints = keys;
for ith_answer = 1:numel(reviewAnswers)
    given = {reviewAnswers(ith_answer).Key, reviewAnswers(ith_answer).Answer, reviewAnswers(ith_answer).Fingerprint};
    for ith_value = 1:3
        value = given{ith_value};
        if ~((ischar(value) && (isrow(value) || isempty(value))) || (isstring(value) && isscalar(value) && ~ismissing(value)))
            error('CarMesh3D:badInput', 'Key, Answer and Fingerprint of each answer must be text.');
        end
    end
    keys{ith_answer} = char(given{1});
    answers{ith_answer} = char(given{2});
    fingerprints{ith_answer} = char(given{3});
end
who = options.Who;
if ~((ischar(who) && (isrow(who) || isempty(who))) || (isstring(who) && isscalar(who) && ~ismissing(who)))
    error('CarMesh3D:badInput', 'Who must be one row of text (or a string scalar, or empty).');
end
who = char(who);
if 0==flag_max_speed
    if flag_check_inputs
        if ~(isscalar(options.FlagDryRun) && (islogical(options.FlagDryRun) || isnumeric(options.FlagDryRun)))
            error('CarMesh3D:badInput', 'FlagDryRun must be true or false.');
        end
    end
end
flagDryRun = isscalar(options.FlagDryRun) && logical(options.FlagDryRun);

% Does the user want the result printed? (nothing is plotted)
flag_do_plots = 0;
if 0==flag_max_speed && ~isempty(options.FigNum)
    flag_do_plots = 1;
end

%% Main code starts here

% EDIT HERE: this action's key in the transitions table, and the journal's
% words
actionKey = 'saveReviewAnswers';
journalAction = 'review answers saved';
% End of EDIT HERE

% BEGIN: the facts, the state, and whether it is allowed
context = fcn_CarMesh3D_actionBegin(char(workingFolder), actionKey, LibraryFolder=char(libraryFolder), FigNum=-1);
workingFolder = context.Folder;
libraryFolder = context.LibraryFolder;
info = struct();
info.FlagDryRun = flagDryRun;
info.LibraryFolder = libraryFolder;
info.WorkingFolder = workingFolder;
info.Steps = cell(1, 0);
info.NumWritten = 0;
info.Records = struct('Writer', []);
info.DryRun = [];
info.Refused = '';
info.FilesWritten = cell(1, 0);
info.FolderAfter = workingFolder;
info.JournalFolder = workingFolder;
info.JournalAction = journalAction;

if flagDryRun
    info.DryRun = struct('FlagAllowed', context.FlagAllowed, 'Reason', context.Reason, 'Steps', {cell(1, 0)});
    if context.FlagAllowed
        info.DryRun.Steps = {sprintf('save %d answer(s) of the review', numel(keys)), 'add one journal line'};
    end
elseif context.FlagAllowed
    % (every answer is looked at before the first write)
    info.Refused = fcn_INTERNAL_whyNot(keys, answers, fingerprints, context.Tables.ReviewKeys, context.Facts.Review.QuestionFingerprints);

    % WRITE, through layer 1 only
    try
        for ith_answer = 1:numel(keys) * double(isempty(info.Refused))
            [~, ~, answerInfo] = fcn_CarMesh3D_recordAnswers(workingFolder, Key=keys{ith_answer}, Answer=answers{ith_answer}, ...
                Fingerprint=fingerprints{ith_answer}, Who=who, FigNum=-1);
            info.Records.Writer = answerInfo;
            if ~isempty(answerInfo.Refused)
                info.Refused = sprintf('The answer to %s was not saved (%d answer(s) before it were): %s', ...
                    keys{ith_answer}, info.NumWritten, answerInfo.Refused);
                break;
            end
            if answerInfo.FlagWritten
                info.NumWritten = info.NumWritten + 1;
                info.Steps{end+1} = sprintf('saved the answer %s to %s', answers{ith_answer}, keys{ith_answer});
            end
        end
        if isempty(info.Refused) && info.NumWritten == 0
            % (not a refusal, RL79: end checks this action's row for a
            % repeat, nothing changed)
            info.RowID = context.Rows(find(strcmp({context.Rows.Variant}, 'nothingChanged'), 1)).ID;
            info.Steps{end+1} = 'every answer is saved already, on the same data, by the same person: nothing written';
        elseif isempty(info.Refused)
            [~, journalInfo] = fcn_CarMesh3D_recordJournal(workingFolder, Action=journalAction, ...
                File=fullfile('checks', sprintf('review_%s.mat', context.Before.Folder.ID)), ...
                Before='', After='', Who=who, FigNum=-1);
            if journalInfo.FlagWritten
                info.Steps{end+1} = 'added this action''s journal line';
            end
        end
    catch writeError
        info.Refused = sprintf('Saving the review''s answers stopped with an error after %d answer(s): %s', info.NumWritten, writeError.message);
    end
    % (what was written, also when the save stopped part-way)
    if info.NumWritten > 0
        info.Records.Writer.FlagWritten = true;
        info.FilesWritten{end+1} = fullfile(workingFolder, 'checks', sprintf('review_%s.mat', context.Before.Folder.ID));
    end
end

% END: the state after, and the row's promises
[state, info] = fcn_CarMesh3D_actionEnd(context, info, FigNum=-1);

%% Any debugging?
% (nothing is drawn: the result, as text)
if flag_do_plots
    fprintf(1, 'Save the review''s answers in %s: done %d, dry run %d. %s\n', workingFolder, info.FlagDone, info.FlagDryRun, info.Refused);
    for ith_line = 1:numel(info.Broken)
        fprintf(1, '  BROKEN: %s\n', info.Broken{ith_line});
    end
end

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

%% fcn_INTERNAL_whyNot
function whyNot = fcn_INTERNAL_whyNot(keys, answers, fingerprints, reviewKeys, questions)
% Why these answers cannot all be saved, as a sentence; '' when they can.
% questions: facts.Review.QuestionFingerprints (ruling RL78)
whyNot = '';
if isempty(keys)
    whyNot = 'No answer was given: nothing was written.';
    return;
end
if numel(unique(keys)) < numel(keys)
    whyNot = 'A question is answered twice in one save: nothing was written.';
    return;
end
for ith_answer = 1:numel(keys)
    if ~any(strcmp(keys{ith_answer}, reviewKeys))
        whyNot = sprintf('"%s" is not a question of the review: nothing was written.', keys{ith_answer});
    elseif ~any(strcmpi(answers{ith_answer}, {'Yes', 'No'}))
        whyNot = sprintf('The answer to %s must be Yes or No: nothing was written.', keys{ith_answer});
    elseif isempty(fingerprints{ith_answer})
        whyNot = sprintf('The answer to %s has no fingerprint of what was seen: nothing was written.', keys{ith_answer});
    else
        % (the question's fingerprint now; no entry is "not known")
        place = find(strcmp({questions.Key}, keys{ith_answer}), 1);
        if isempty(place) || ~isequal(questions(place).FlagKnown, true)
            why = 'the review''s checks were not run on it';
            if ~isempty(place)
                why = questions(place).Reason;
            end
            whyNot = sprintf('The answer to %s: the question''s fingerprint now is not known (%s): nothing was written.', keys{ith_answer}, why);
        elseif ~strcmp(fingerprints{ith_answer}, questions(place).Fingerprint)
            whyNot = sprintf(['The answer to %s: its fingerprint differs from the question''s fingerprint now, so it was given on an ' ...
                'older picture: nothing was written.'], keys{ith_answer});
        end
    end
    if ~isempty(whyNot)
        return;
    end
end
end % Ends fcn_INTERNAL_whyNot
