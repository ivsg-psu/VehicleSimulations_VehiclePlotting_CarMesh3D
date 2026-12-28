function [state, info] = fcn_CarMesh3D_actionApproveReview(workingFolder, libraryFolder, options)
% fcn_CarMesh3D_actionApproveReview
% The action "approve the review" (row TR10 of the transitions table,
% Documents/Documentation_CarMesh3D_processStructure.md, section 6.9;
% rulings RL3 and RL27): the person's approval is saved with the answers it
% rested on. It is an action of layer 4: it checks first that it is
% allowed, writes only through layer 1 (fcn_CarMesh3D_recordAnswers), and
% checks its row's promises at the end. It opens no window and asks the
% person nothing.
%
% WHETHER IT IS ALLOWED is asked on the working copy's state: gates 1 to 5
% passed or implied, and step 6 done (a review question is answered, and
% the answers still match the mesh).
%
% ALSO REFUSED, stricter than row TR10 (nothing is written): an answer in
% the file is a problem (the window's own words: "Approve only if every
% answer is Yes (or not a problem) and none is stale"). This is stricter
% than the row, and OPEN FOR THE REPO OWNER: can a vehicle be approved with
% a known problem? (Ruling RL80.) A stale answer needs no check here: step 6
% is then not done. The file's Status column is not read for it: no action
% sets it to stale.
%
% WHAT THE APPROVAL RESTS ON is the table of answers as the file holds it,
% read through fcn_CarMesh3D_recordAnswers (the facts of the folder hold no
% table). That they are current is what "allowed" has just established.
%
% THE JOURNAL: the row's one line is the writer's own line ("reviewed:
% approved"); the action adds no second one. The same approval given again
% by the same person is not written. That is not a refusal (ruling RL79):
% info.Refused is '', FlagDone true, info.Records.Writer.FlagWritten false,
% and end checks row TR23 (nothing at all may have changed).
%
% NOT DONE HERE: the readable report review_<ID>.md of the Model Reviewer.
%
% FORMAT:
%
%       [state, info] = fcn_CarMesh3D_actionApproveReview(workingFolder, libraryFolder, (Comment=text), (Who=name), (FlagDryRun=false), (FigNum=figNum))
%
% INPUTS:
%
%      workingFolder: the vehicle's working copy.
%
%      libraryFolder: the vehicle's folder in the library (it is only
%      read).
%
%      The folders are given by position; neither has a default (ruling
%      RL73).
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Comment: the reviewer's comment on the approval. Default ''.
%
%      Who: who approves; handed to layer 1. Default: the computer's user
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
%           Records: Writer (what fcn_CarMesh3D_recordAnswers reported, or
%               []); Writer.FlagWritten false means nothing was written
%           DryRun: for a dry run: FlagAllowed, Reason, Steps
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_actionBegin, fcn_CarMesh3D_actionEnd,
%      fcn_CarMesh3D_recordAnswers
%
% EXAMPLES:
%
%       [state, info] = fcn_CarMesh3D_actionApproveReview(workingFolder, libraryFolder, Who='SBB');
%
%       See the script: script_test_fcn_CarMesh3D_actionApproveReview.m
%       for a full test suite.
%
% This function was written on 2026_12_28 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_actionApproveReview
%   % * First write (drafted with Claude): layer 4 of the process design,
%   %   % row TR10, rulings RL3 and RL27
%   % * A repeat that writes nothing is done, not refused (ruling RL79);
%   %   % the refusal for a Status of stale is removed (ruling RL80)
%   % * A repeat that writes nothing is checked against its own row, TR23

% TO-DO:
%
% (none)

arguments
    workingFolder
    libraryFolder
    options.Comment = ''         % The reviewer's comment on the approval
    options.Who = ''             % Who approves; '' for the computer's user name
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
for name = {options.Comment, options.Who}
    if ~((ischar(name{1}) && (isrow(name{1}) || isempty(name{1}))) || (isstring(name{1}) && isscalar(name{1}) && ~ismissing(name{1})))
        error('CarMesh3D:badInput', 'Comment and Who must each be one row of text (or a string scalar, or empty).');
    end
end
comment = char(options.Comment);
who = char(options.Who);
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

% EDIT HERE: this action's key in the transitions table, and the words of
% the writer's journal line
actionKey = 'approveReview';
journalAction = 'reviewed: approved';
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
        info.DryRun.Steps = {'save the approval, with the answers it rests on'};
    end
elseif context.FlagAllowed
    try
        restedOn = fcn_CarMesh3D_recordAnswers(workingFolder, FigNum=-1);
        % (a table without these columns is left for the writer to refuse)
        if all(ismember({'Key', 'Status', 'Problem'}, restedOn.Properties.VariableNames))
            flagProblem = restedOn.Status == "answered" & restedOn.Problem;
            if any(flagProblem)
                info.Refused = sprintf('Not approved: these answers are a problem: %s. Nothing was written.', ...
                    char(strjoin(restedOn.Key(flagProblem), ', ')));
            end
        end

        % WRITE, through layer 1 only
        if isempty(info.Refused)
            [~, ~, decideInfo] = fcn_CarMesh3D_recordAnswers(workingFolder, Decision='Approve', RestedOn=restedOn, ...
                Comment=comment, Who=who, FigNum=-1);
            info.Records.Writer = decideInfo;
            if ~isempty(decideInfo.Refused)
                info.Refused = sprintf('The approval was not saved: %s', decideInfo.Refused);
            elseif ~decideInfo.FlagWritten
                % (not a refusal, RL79: end checks this action's row for a
                % repeat, nothing changed)
                info.RowID = context.Rows(find(strcmp({context.Rows.Variant}, 'nothingChanged'), 1)).ID;
                info.Steps{end+1} = 'this approval is saved already, on the same answers, by the same person: nothing written';
            else
                info.Steps{end+1} = 'saved the approval, with the answers it rests on';
                info.FilesWritten{end+1} = fullfile(workingFolder, 'checks', sprintf('review_%s.mat', context.Before.Folder.ID));
            end
        end
    catch writeError
        info.Refused = sprintf('fcn_CarMesh3D_recordAnswers stopped with an error: %s', writeError.message);
    end
end

% END: the state after, and the row's promises
[state, info] = fcn_CarMesh3D_actionEnd(context, info, FigNum=-1);

%% Any debugging?
% (nothing is drawn: the result, as text)
if flag_do_plots
    fprintf(1, 'Approve the review in %s: done %d, dry run %d. %s\n', workingFolder, info.FlagDone, info.FlagDryRun, info.Refused);
    for ith_line = 1:numel(info.Broken)
        fprintf(1, '  BROKEN: %s\n', info.Broken{ith_line});
    end
end

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function
