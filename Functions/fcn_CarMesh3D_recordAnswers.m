function [answers, summary, info] = fcn_CarMesh3D_recordAnswers(folder, options)
% fcn_CarMesh3D_recordAnswers
% Reads a vehicle folder's review answers, checks\review_<ID>.mat, and
% writes one answer or the review's decision when given one. The answers
% are what a person judged (each gate of the main window, each question
% of the Model Reviewer, fcn_CarMesh3D_reviewVehicle), each kept with the
% fingerprint of the data the person saw, so an answer is known to be out
% of date once that data changes.
%
% This is the one reader and the one writer of that file in layer 1 ("the
% vehicle record") of the process design
% (Documents/Documentation_CarMesh3D_processStructure.md, sections 4.2 and
% 11.9). It opens no window, reads no preference, and writes only inside
% the folder given. The file's format is today's (the Model Reviewer's):
%   vvAnswers: a table, one row per question (Assessment, Key, Title,
%       Question, Answer, Problem, Comment, Who, When, Fingerprint,
%       Status, Note, Seconds, Score)
%   vvSummary: [] until a decision is made, then a structure (Decision,
%       Comment, Who, When, Counts, RestedOn)
%   reviewTable: the same answers in the older format the library browser
%       reads
%   reviewTableOld: answers from the older reviewer, when there were any
% So the Model Reviewer, the main window and this function can use the
% same file. Whatever else the file holds is kept as it is.
%
% Two kinds of write, one per call:
%   An answer (Key, Answer, Fingerprint, Who): the row of vvAnswers with
%       that Key takes the answer, its fingerprint, who and when, and
%       Status "answered". With several rows of that Key, the row whose
%       Assessment is also the Key is used, else the first. With none, a
%       row is added (its Assessment is the Key, as the gates' rows are).
%       Only the answers Yes and No are written (the gates' answers);
%       Problem is set true for No.
%   A decision (Decision, RestedOn, Comment, Who): vvSummary becomes the
%       decision ('Approve' or 'Reject'), with what it rested on and the
%       comment.
%
% The writer's rules (the contract, section 11.9):
%   1. It refuses what breaks the file's rule, and says why in
%      info.Refused: a Key with no Answer; an Answer that is not Yes or
%      No; a Decision that is not Approve or Reject; a Decision with no
%      RestedOn; a RestedOn that is not a table of answers; an answer
%      and a decision in one call; a Comment with an answer (the Comment
%      is the decision's); a file whose table lacks a needed column.
%   2. It skips a write that changes nothing: the same answer on the same
%      fingerprint by the same person, or the same decision with the
%      same comment, resting on the same answers, by the same person.
%      The same answer given again is not written again, so its When
%      stays the time it was first given: When is not renewed.
%   3. When it writes, it adds one line to the journal
%      (fcn_CarMesh3D_recordJournal).
%   4. A file that is there but cannot be read is not written over.
%
% What this function does NOT do, which the Model Reviewer does today:
%   It cannot tell whether an answer is out of date (that needs the
%       checks of a higher layer). So a decision must be given what it
%       rested on (RestedOn), with the rows that are out of date marked
%       "stale" by the caller: with no RestedOn the decision is refused,
%       since it could otherwise rest on stale answers, or on none.
%   It does not make reviewTable again from the questions of a run: it
%       changes only the row of the question answered, if reviewTable has
%       one, or the summary's row for a decision. (With no reviewTable in
%       the file, it makes the whole table.)
%   It does not write the review's report (the .md file).
%
% FORMAT:
%
%       [answers, summary, info] = fcn_CarMesh3D_recordAnswers(folder, ...
%           (Key=key), (Answer=answer), (Fingerprint=fingerprint), (Who=name), ...
%           (Decision=decision), (RestedOn=restedOn), (Comment=comment), (FigNum=figNum))
%
% INPUTS:
%
%      folder: a vehicle's folder: its own, a working copy or a demo copy.
%      The folder's name is the vehicle's ID. The folder must exist: a
%      missing or empty folder name is an error in every mode, fast mode
%      too (error CarMesh3D:noFolder). This function never makes the
%      vehicle's folder (it makes the checks folder inside it when that
%      is missing).
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Key: the key of the question answered ('lampsAndGlass'). Given: an
%      answer is written. '' (default): no answer is written.
%
%      Answer: the answer, 'Yes' or 'No'.
%
%      Fingerprint: the fingerprint of the data the person saw (from the
%      question's check). Default ''.
%
%      Who: who answered or decided. Default: the computer's user name.
%      A caller in a window must pass Who: today's windows write the
%      initials set in Shared GUI settings, not the Windows user name.
%
%      Decision: 'Approve' or 'Reject'. Given: the decision is written.
%      '' (default): none is written.
%
%      RestedOn: the answers the decision rested on, a table with the
%      columns of vvAnswers. It must be given with a Decision.
%
%      Comment: the reviewer's comment on the decision (text), saved in
%      the summary's Comment as the Model Reviewer saves it. Default ''.
%
%      FigNum: not used (no plot); -1 for fast mode (the text options
%      are not checked; the folder and the writer's rules are checked in
%      every mode).
%
% OUTPUTS:
%
%      answers: the table vvAnswers as the file holds it now (after the
%      write, if one was made). With no file, a file that cannot be read,
%      or a file with no vvAnswers: a table with the fourteen columns and
%      no rows.
%
%      summary: vvSummary as the file holds it now; [] when there is none.
%
%      info: a structure:
%           Exists: true when the file is there
%           Readable: true when it loads, and its vvAnswers (if it has
%               one) is a table (false also when there is no file)
%           FlagApproved: true when the decision is Approve (as the main
%               window reads it today: the decision alone, not what it
%               rested on)
%           FlagWritten: true when this call wrote the file
%           Refused: why what was given was not written ('' when it was
%               written, when nothing needed writing, or when nothing
%               was given)
%           FlagJournalWritten: true when this call added its line to the
%               journal. False with FlagWritten true means the file was
%               saved and the journal could not be written (it is open
%               in another program, or cannot be read): a warning was
%               given by fcn_CarMesh3D_recordJournal, and the caller may
%               add the line later. Giving the same answer or decision
%               again does not add it: that write is skipped.
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_fingerprint, fcn_CarMesh3D_recordJournal
%
% EXAMPLES:
%
%       [answers, summary, info] = fcn_CarMesh3D_recordAnswers(demoFiles.Folder);
%
%       See the script: script_test_fcn_CarMesh3D_recordAnswers.m
%       for a full test suite.
%
% This function was written on 2026_12_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_recordAnswers
%   % * First write (drafted with Claude): layer 1 of the process design,
%   %   % the contract of its section 11.9. The reading and writing are
%   %   % those of fcn_CarMesh3D_reviewVehicle (its saveAnswers, decide,
%   %   % fcn_INTERNAL_oldFormat and fcn_INTERNAL_countsText) and of
%   %   % fcn_CarMesh3D_main (fcn_INTERNAL_approved), which keep their own
%   %   % until those windows are switched over (plan step P5)

% TO-DO:
%
% (none)

arguments
    folder
    options.Key = ''            % The question answered; '' for no answer
    options.Answer = ''         % The answer
    options.Fingerprint = ''    % The fingerprint of the data the person saw
    options.Who = ''            % Who; '' for the computer's user name
    options.Decision = ''       % 'Approve' or 'Reject'; '' for no decision
    options.RestedOn = []       % The answers the decision rested on (needed with a Decision)
    options.Comment = ''        % The reviewer's comment on the decision
    options.FigNum = []       % Not used; -1 for fast mode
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
% The folder is checked in every mode, fast mode too: with a missing or
% empty folder name a write would make a checks folder, and the file, in
% MATLAB's current folder.
[folder, vehicleID] = fcn_INTERNAL_folderAndID(folder);

if 0==flag_max_speed
    if flag_check_inputs
        % Check the text options
        for name = {'Key', 'Answer', 'Fingerprint', 'Who', 'Decision', 'Comment'}
            value = options.(name{1});
            if ~(ischar(value) || (isstring(value) && isscalar(value)))
                error('CarMesh3D:badInput', '%s must be text.', name{1});
            end
        end
        % (what is written is checked by the writer's own rules below,
        % which refuse and say why; they hold in fast mode too)
    end
end

%% Main code starts here

checksFolder = fullfile(folder, 'checks');
shortName = fullfile('checks', sprintf('review_%s.mat', vehicleID));
reviewFile = fullfile(folder, shortName);

% Read the file as it is: everything it holds, so a write keeps the rest
[contents, flagExists, flagReadable] = fcn_INTERNAL_readReview(reviewFile);
[answers, summary] = fcn_INTERNAL_answersOf(contents);
flagWritten = false;
flagJournalWritten = false;
refused = '';

key = char(options.Key);
decision = char(options.Decision);
comment = char(options.Comment);
who = char(options.Who);
if isempty(who)
    who = fcn_INTERNAL_userName();
end
timeNow = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));

if ~isempty(key) || ~isempty(decision)
    % What would be written: the new table or the new summary, and the
    % line for the journal. flagChange is false when nothing would change.
    % changedRow is the row of the table that was answered (0 for a
    % decision).
    flagChange = false;
    changedRow = 0;
    if flagExists && ~flagReadable
        refused = 'The review file is there but cannot be read: it is not written over. Look at the file first.';
    elseif ~isempty(key) && ~isempty(decision)
        refused = 'Give an answer (Key) or a decision (Decision) in one call, not both.';
    elseif ~isempty(key) && ~isempty(comment)
        refused = 'A Comment goes with a decision, not with an answer: nothing was written.';
    elseif ~isempty(key)
        [answers, flagChange, refused, action, before, after, changedRow] = fcn_INTERNAL_setAnswer(answers, key, ...
            char(options.Answer), char(options.Fingerprint), who, timeNow);
    else
        [summary, flagChange, refused, action, before, after] = fcn_INTERNAL_setDecision(summary, decision, ...
            options.RestedOn, comment, who, timeNow);
    end
    if isempty(refused) && flagChange
        % (a file from the older reviewer has only reviewTable: its
        % answers are kept apart, as the Model Reviewer keeps them)
        if ~isfield(contents, 'vvAnswers') && isfield(contents, 'reviewTable')
            if ~isfield(contents, 'reviewTableOld')
                contents.reviewTableOld = contents.reviewTable;
            end
            contents = rmfield(contents, 'reviewTable');
        end
        contents.vvAnswers = answers;
        contents.vvSummary = summary;
        % (the older format beside it, for the library browser, when the
        % table has the columns that format is made from)
        if all(ismember({'Assessment', 'Key', 'Question', 'Status', 'Problem', 'Comment', 'Who', 'When'}, answers.Properties.VariableNames))
            contents = fcn_INTERNAL_updateOldFormat(contents, answers, summary, changedRow);
        end
        if ~isfolder(checksFolder)
            mkdir(checksFolder);
        end
        save(reviewFile, '-struct', 'contents');
        flagWritten = true;
        % (a journal that cannot be written is a warning there, and a
        % flag here: the file is saved all the same)
        [~, journalInfo] = fcn_CarMesh3D_recordJournal(folder, Action=action, File=shortName, Before=before, After=after, Who=who, FigNum=-1);
        flagJournalWritten = journalInfo.FlagWritten;
    end
    % (read back: what is returned is what the file holds, also after a
    % refusal, which changed nothing)
    [contents, flagExists, flagReadable] = fcn_INTERNAL_readReview(reviewFile);
    [answers, summary] = fcn_INTERNAL_answersOf(contents);
end

% Approved? (as fcn_CarMesh3D_main reads it today: the decision alone)
flagApproved = isstruct(summary) && isscalar(summary) && isfield(summary, 'Decision') && strcmpi(summary.Decision, 'Approve');
info = struct('Exists', flagExists, 'Readable', flagReadable, 'FlagApproved', flagApproved, ...
    'FlagWritten', flagWritten, 'Refused', refused, 'FlagJournalWritten', flagJournalWritten);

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

%% fcn_INTERNAL_folderAndID
function [folder, vehicleID] = fcn_INTERNAL_folderAndID(folder)
% The folder with no slash at its end, and the vehicle's ID, which is the
% folder's name. An error when the folder is not text, is empty, does not
% exist, or has no name (a drive's root): this function never makes the
% vehicle's folder, and never writes into MATLAB's current folder by
% mistake.
if ~(ischar(folder) || (isstring(folder) && isscalar(folder)))
    error('CarMesh3D:noFolder', 'folder must be the name of a vehicle''s folder (text).');
end
folder = regexprep(char(folder), '[\\/]+$', '');
[~, folderName, folderExtension] = fileparts(folder);
vehicleID = [folderName folderExtension];
if isempty(folder) || isempty(vehicleID) || ~isfolder(folder)
    error('CarMesh3D:noFolder', 'folder must be a vehicle''s folder that exists: "%s" is not one.', folder);
end
end % Ends fcn_INTERNAL_folderAndID

%% fcn_INTERNAL_readReview
function [contents, flagExists, flagReadable] = fcn_INTERNAL_readReview(reviewFile)
% Everything the review file holds, as a structure with one field per
% variable (no fields when there is no file or it cannot be read),
% whether the file is there, and whether it could be read: it loads, and
% its vvAnswers, if it has one, is a table
contents = struct();
flagReadable = false;
flagExists = isfile(reviewFile);
if ~flagExists
    return;
end
try
    loaded = load(reviewFile);
    if ~isfield(loaded, 'vvAnswers') || istable(loaded.vvAnswers)
        flagReadable = true;
        contents = loaded;
    end
catch
    % (not a MAT file, or damaged: not readable)
end
end % Ends fcn_INTERNAL_readReview

%% fcn_INTERNAL_answersOf
function [answers, summary] = fcn_INTERNAL_answersOf(contents)
% The answers table and the summary out of the file's contents: a table
% with the fourteen columns and no rows, and [], when the file has none
answers = table(strings(0,1), strings(0,1), strings(0,1), strings(0,1), strings(0,1), false(0,1), strings(0,1), ...
    strings(0,1), strings(0,1), strings(0,1), strings(0,1), strings(0,1), NaN(0,1), NaN(0,1), ...
    'VariableNames', {'Assessment', 'Key', 'Title', 'Question', 'Answer', 'Problem', 'Comment', 'Who', 'When', ...
    'Fingerprint', 'Status', 'Note', 'Seconds', 'Score'});
summary = [];
if isfield(contents, 'vvAnswers')
    answers = contents.vvAnswers;
end
if isfield(contents, 'vvSummary')
    summary = contents.vvSummary;
end
end % Ends fcn_INTERNAL_answersOf

%% fcn_INTERNAL_setAnswer
function [answers, flagChange, refused, action, before, after, row] = fcn_INTERNAL_setAnswer(answers, key, answerText, fingerprint, who, timeNow)
% The answers table with one question answered, and the row that took
% the answer. flagChange is false when the table already holds this
% answer on this fingerprint by this person. For the journal: the action
% in words, and the fingerprint the answer rested on before and now.
flagChange = false;
refused = '';
row = 0;
action = '';
before = '';
after = fingerprint;
if isempty(answerText)
    refused = sprintf('No answer was given for %s.', key);
    return;
end
% (only Yes and No: a row also says whether its answer is a problem, and
% which answers of a question are problems is known to the question's own
% function, in a higher layer. For Yes and No it is known here: every
% Yes/No question counts No as the problem. Other answers, such as
% Accept/Reject or Higher/Equal/Lower, are not written by this function.)
if strcmpi(answerText, 'Yes')
    answerText = 'Yes';
elseif strcmpi(answerText, 'No')
    answerText = 'No';
else
    refused = sprintf(['The answer must be Yes or No, not %s: for other answers this function cannot tell ' ...
        'whether the answer is a problem.'], answerText);
    return;
end
action = sprintf('answered %s: %s', key, answerText);
neededColumns = {'Key', 'Answer', 'Problem', 'Who', 'When', 'Fingerprint', 'Status'};
missingColumns = setdiff(neededColumns, answers.Properties.VariableNames);
if ~isempty(missingColumns)
    refused = sprintf('The answers table in the file has no column %s.', strjoin(missingColumns, ', '));
    return;
end

% The row: the one whose Assessment is the key too, else the first of
% that Key, else a new row
row = [];   % (a number from here on)
if ismember('Assessment', answers.Properties.VariableNames)
    row = find(string(answers.Key) == string(key) & string(answers.Assessment) == string(key), 1);
end
if isempty(row)
    row = find(string(answers.Key) == string(key), 1);
end
if isempty(row)
    answers = [answers; fcn_INTERNAL_blankRow(answers)];
    row = height(answers);
    answers.Key(row) = string(key);
    if ismember('Assessment', answers.Properties.VariableNames)
        answers.Assessment(row) = string(key);
    end
else
    before = char(answers.Fingerprint(row));
    flagSame = string(answers.Answer(row)) == string(answerText) && string(answers.Fingerprint(row)) == string(fingerprint) ...
        && string(answers.Who(row)) == string(who) && string(answers.Status(row)) == "answered";
    if flagSame
        return;   % (nothing changes)
    end
end
answers.Answer(row) = string(answerText);
answers.Problem(row) = strcmpi(answerText, 'No');
answers.Who(row) = string(who);
answers.When(row) = string(timeNow);
answers.Fingerprint(row) = string(fingerprint);
answers.Status(row) = "answered";
flagChange = true;
end % Ends fcn_INTERNAL_setAnswer

%% fcn_INTERNAL_blankRow
function row = fcn_INTERNAL_blankRow(answers)
% One empty row with the table's own columns: "" for text, false for
% true/false, NaN for numbers
names = answers.Properties.VariableNames;
values = cell(1, numel(names));
for ith_name = 1:numel(names)
    column = answers.(names{ith_name});
    if isstring(column)
        values{ith_name} = "";
    elseif islogical(column)
        values{ith_name} = false;
    elseif isnumeric(column)
        values{ith_name} = cast(NaN, 'like', column);
    elseif iscell(column)
        values{ith_name} = {''};
    else
        error('CarMesh3D:answersColumn', 'The answers table has a column of a kind that cannot be given an empty row: %s.', names{ith_name});
    end
end
row = table(values{:}, 'VariableNames', names);
end % Ends fcn_INTERNAL_blankRow

%% fcn_INTERNAL_setDecision
function [summary, flagChange, refused, action, before, after] = fcn_INTERNAL_setDecision(summary, decision, restedOn, comment, who, timeNow)
% The summary with the decision made. flagChange is false when the
% summary already holds this decision and comment, resting on the same
% answers, by this person. For the journal: the action in words (as the Model
% Reviewer writes it), and a fingerprint of what the decision rested on
% before and now.
flagChange = false;
refused = '';
action = '';
before = '';
after = '';
if strcmpi(decision, 'Approve')
    decision = 'Approve';
    action = 'reviewed: approved';
elseif strcmpi(decision, 'Reject')
    decision = 'Reject';
    action = 'reviewed: rejected';
else
    refused = sprintf('The decision must be Approve or Reject, not %s.', decision);
    return;
end
if isnumeric(restedOn) && isempty(restedOn)
    % (no default: the answers as saved may be out of date, or none)
    refused = ['A decision must be given what it rested on (RestedOn: the answers, with the ones out of date ' ...
        'marked stale). Nothing was written.'];
    return;
end
if ~(istable(restedOn) && all(ismember({'Status', 'Problem'}, restedOn.Properties.VariableNames)))
    refused = 'RestedOn must be a table of answers (with Status and Problem).';
    return;
end
after = fcn_INTERNAL_restedOnFingerprint(restedOn);
flagOld = isstruct(summary) && isscalar(summary) && isfield(summary, 'Decision');
if flagOld
    if isfield(summary, 'RestedOn') && istable(summary.RestedOn)
        before = fcn_INTERNAL_restedOnFingerprint(summary.RestedOn);
    end
    if strcmpi(summary.Decision, decision) && isfield(summary, 'RestedOn') && isequaln(summary.RestedOn, restedOn) ...
            && isfield(summary, 'Who') && strcmp(char(summary.Who), who) ...
            && isfield(summary, 'Comment') && strcmp(char(summary.Comment), comment)
        return;   % (nothing changes)
    end
end
summary = struct('Decision', decision, 'Comment', comment, 'Who', who, 'When', timeNow, ...
    'Counts', fcn_INTERNAL_countsText(restedOn), 'RestedOn', restedOn);
flagChange = true;
end % Ends fcn_INTERNAL_setDecision

%% fcn_INTERNAL_restedOnFingerprint
function fingerprint = fcn_INTERNAL_restedOnFingerprint(restedOn)
% One fingerprint of the answers a decision rested on: each column's name
% and its values as text
names = restedOn.Properties.VariableNames;
parts = cell(1, 2*numel(names));
for ith_name = 1:numel(names)
    parts{2*ith_name - 1} = names{ith_name};
    columnText = string(restedOn.(names{ith_name}));
    columnText(ismissing(columnText)) = "(none)";   % (a NaN, or a missing text)
    parts{2*ith_name} = columnText;
end
fingerprint = fcn_CarMesh3D_fingerprint(parts);
end % Ends fcn_INTERNAL_restedOnFingerprint

%% fcn_INTERNAL_updateOldFormat
function contents = fcn_INTERNAL_updateOldFormat(contents, answers, summary, changedRow)
% The file's reviewTable (the older format) brought up to date with the
% one thing that changed: the row of the answered question (changedRow),
% or the summary's row (changedRow 0). A question that has no row in
% reviewTable is not given one: the Model Reviewer puts there only the
% questions of its last run, and that choice is left as it is. With no
% reviewTable in the file, or one with other columns, the whole table is
% made.
fullTable = fcn_INTERNAL_oldFormat(answers, summary);   % (one row per answer, then the summary's row)
flagUsable = isfield(contents, 'reviewTable') && istable(contents.reviewTable) ...
    && isequal(contents.reviewTable.Properties.VariableNames, fullTable.Properties.VariableNames);
if ~flagUsable
    contents.reviewTable = fullTable;
    return;
end
if changedRow > 0
    newRow = fullTable(changedRow, :);
else
    newRow = fullTable(end, :);
end
match = find(string(contents.reviewTable.Check) == newRow.Check & string(contents.reviewTable.Item) == newRow.Item, 1);
if ~isempty(match)
    contents.reviewTable(match, :) = newRow;
elseif changedRow == 0
    contents.reviewTable = [contents.reviewTable; newRow];
end
end % Ends fcn_INTERNAL_updateOldFormat

%% fcn_INTERNAL_oldFormat
function reviewTable = fcn_INTERNAL_oldFormat(answers, summary)
% The answers in the older reviewer's format, which the library browser
% reads: Status approved (an answer that is not a problem), rejected (a
% problem answer), skipped, error or '' (not answered). This is
% fcn_CarMesh3D_reviewVehicle's function of the same name.
numRows = height(answers);
status = strings(numRows, 1);
status(answers.Status == "answered" & ~answers.Problem) = "approved";
status(answers.Status == "answered" & answers.Problem) = "rejected";
status(answers.Status == "skipped" | answers.Status == "turned off") = "skipped";
status(answers.Status == "error") = "error";
% (times as the library browser reads them: to the minute)
times = answers.When;
times(strlength(times) > 16) = extractBefore(times(strlength(times) > 16), 17);
reviewTable = table(answers.Assessment, answers.Key, answers.Question, status, strings(numRows, 1), ...
    strings(numRows, 1), answers.Comment, answers.Who, times, ...
    'VariableNames', {'Check', 'Item', 'Question', 'Status', 'Severity', 'Cause', 'Comment', 'Reviewer', 'Time'});
summaryStatus = "";
summaryRow = {"", "", ""};
if ~isempty(summary) && ~isempty(summary.Decision)
    summaryStatus = "approved";
    if strcmpi(summary.Decision, 'Reject')
        summaryStatus = "rejected";
    end
    summaryRow = {string(summary.Comment), string(summary.Who), string(extractBefore(string(summary.When), 17))};
end
reviewTable = [reviewTable; table("summary", "summary", "Approve this mesh?", summaryStatus, "", "", ...
    summaryRow{:}, 'VariableNames', reviewTable.Properties.VariableNames)];
end % Ends fcn_INTERNAL_oldFormat

%% fcn_INTERNAL_countsText
function textOut = fcn_INTERNAL_countsText(answers)
% How many answered (and how many of those are problems), unanswered,
% stale, skipped, errors. This is fcn_CarMesh3D_reviewVehicle's function
% of the same name.
status = answers.Status;
numAnswered = sum(status == "answered");
numProblems = sum(status == "answered" & answers.Problem);
numOpen = sum(status == "" | status == "stale" | status == "not asked");
numStale = sum(status == "stale");
numSkipped = sum(status == "skipped" | status == "turned off");
numErrors = sum(status == "error");
numNotAsked = sum(status == "not asked");
textOut = sprintf('%d answered (%d a problem), %d not answered', numAnswered, numProblems, numOpen);
if numStale > 0 || numNotAsked > 0
    parts = {};
    if numStale > 0
        parts{end+1} = sprintf('%d stale', numStale);
    end
    if numNotAsked > 0
        parts{end+1} = sprintf('%d not asked after the first No', numNotAsked);
    end
    textOut = sprintf('%s (%s)', textOut, strjoin(parts, ', '));
end
textOut = sprintf('%s, %d skipped, %d error(s)', textOut, numSkipped, numErrors);
end % Ends fcn_INTERNAL_countsText

%% fcn_INTERNAL_userName
function name = fcn_INTERNAL_userName()
% The computer's user name (as fcn_CarMesh3D_recordJournal finds it)
name = getenv('USERNAME');
if isempty(name)
    name = getenv('USER');
end
if isempty(name)
    name = 'unknown';
end
end % Ends fcn_INTERNAL_userName
