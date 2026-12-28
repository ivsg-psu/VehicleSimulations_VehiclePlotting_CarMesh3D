function [state, info] = fcn_CarMesh3D_actionAnswerGate(workingFolder, libraryFolder, gate, answer, options)
% fcn_CarMesh3D_actionAnswerGate
% The action "answer a gate" (rows TR04, TR05, TR06 of the transitions
% table, Documents/Documentation_CarMesh3D_processStructure.md, section
% 6.9, and the forbidden row FT01): a person's Yes or No to the question of
% one gate is saved, with the fingerprint of what the gate's check saw. It
% is an action of layer 4: it checks first that it is allowed, writes only
% through layer 1 (fcn_CarMesh3D_recordAnswers), and checks its row's
% promises at the end. It opens no window and asks the person nothing: the
% question is the window's.
%
% WHETHER IT IS ALLOWED is asked on the working copy's state: the gate has
% an automatic check, is not held by a gate above it (else refused by row
% FT01), and its step is done.
%
% WHICH ROW'S PROMISES ARE CHECKED: TR06 for No; for Yes, TR04 when the
% gate's check passes and TR05 when it fails.
%
% WHAT THE ANSWER RESTS ON is the fingerprint of the gate's check as
% fcn_CarMesh3D_actionBegin gathered it (context.Facts.Gate): the action
% reads no file for it. A gate whose check did not run, or gave no
% fingerprint, is not answered (an answer with none would be out of date at
% once).
%
% THE JOURNAL: the row's one line is the writer's own line ("answered
% <key>: Yes"); the action adds no second one.
%
% AN ANSWER THAT CHANGES NOTHING (the same answer, on the same
% fingerprint, by the same person) is not written by layer 1. That is not a
% refusal (ruling RL79): info.Refused is '', FlagDone true,
% info.Records.Writer.FlagWritten false, and end checks row TR21 (nothing at
% all may have changed).
%
% FORMAT:
%
%       [state, info] = fcn_CarMesh3D_actionAnswerGate(workingFolder, libraryFolder, gate, answer, (Who=name), (FlagDryRun=false), (FigNum=figNum))
%
% INPUTS:
%
%      workingFolder: the vehicle's working copy.
%
%      libraryFolder: the vehicle's folder in the library (it is only
%      read).
%
%      gate: the number of the gate answered (1 or 2 have a check).
%
%      answer: 'Yes' or 'No'.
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
%           Gate, Key, Answer: the gate's number, its key ('' when it has
%               none) and the answer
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
%       [state, info] = fcn_CarMesh3D_actionAnswerGate(workingFolder, libraryFolder, 1, 'Yes', Who='SBB');
%
%       See the script: script_test_fcn_CarMesh3D_actionAnswerGate.m
%       for a full test suite.
%
% This function was written on 2026_12_28 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_actionAnswerGate
%   % * First write (drafted with Claude): layer 4 of the process design,
%   %   % rows TR04, TR05, TR06 and FT01
%   % * A repeat that writes nothing is done, not refused (ruling RL79)
%   % * Such a repeat is checked against its own row, TR21

% TO-DO:
%
% (none)

arguments
    workingFolder
    libraryFolder
    gate
    answer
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
if ~(isnumeric(gate) && isscalar(gate))
    error('CarMesh3D:badInput', 'gate must be one number.');
end
if ~((ischar(answer) && (isrow(answer) || isempty(answer))) || (isstring(answer) && isscalar(answer) && ~ismissing(answer)))
    error('CarMesh3D:badInput', 'answer must be text: Yes or No.');
end
answer = char(answer);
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

% EDIT HERE: this action's key in the transitions table, its rows, and the
% words of the writer's journal line
actionKey = 'answerGate';
rowYesPasses = 'TR04';
rowYesFails = 'TR05';
rowNo = 'TR06';
journalFormat = 'answered %s: %s';
% End of EDIT HERE

% (Yes and No as the writer spells them; anything else is left for it to refuse)
if strcmpi(answer, 'Yes')
    answer = 'Yes';
elseif strcmpi(answer, 'No')
    answer = 'No';
end

% BEGIN: the facts, the state, and whether it is allowed
context = fcn_CarMesh3D_actionBegin(char(workingFolder), actionKey, Target=gate, LibraryFolder=char(libraryFolder), FigNum=-1);
workingFolder = context.Folder;
libraryFolder = context.LibraryFolder;
info = struct();
info.FlagDryRun = flagDryRun;
info.LibraryFolder = libraryFolder;
info.WorkingFolder = workingFolder;
info.Steps = cell(1, 0);
info.Gate = gate;
info.Key = '';
info.Answer = answer;
info.Records = struct('Writer', []);
info.DryRun = [];
info.Refused = '';
info.FilesWritten = cell(1, 0);
info.FolderAfter = workingFolder;
info.JournalFolder = workingFolder;
gateIndex = find([context.Tables.Gates.Number] == gate, 1);
if ~isempty(gateIndex)
    info.Key = context.Tables.Gates(gateIndex).Key;
end

if flagDryRun
    info.DryRun = struct('FlagAllowed', context.FlagAllowed, 'Reason', context.Reason, 'Steps', {cell(1, 0)});
    if context.FlagAllowed
        info.DryRun.Steps = {sprintf('save the answer %s to gate %d, with the fingerprint of its check', answer, gate)};
    end
elseif context.FlagAllowed
    % (the gate's check, as begin gathered it)
    gateFact = context.Facts.Gate(strcmp({context.Facts.Gate.Key}, info.Key));
    if ~(isscalar(gateFact) && isequal(gateFact.Ran, true) && ~isempty(gateFact.Fingerprint))
        info.Refused = sprintf(['Stopped before anything was written: the check of gate %d did not run or gave no fingerprint, ' ...
            'so there is nothing the answer could rest on.'], gate);
    else
        if strcmp(answer, 'No')
            info.RowID = rowNo;
        elseif isequal(gateFact.Pass, true)
            info.RowID = rowYesPasses;
        else
            info.RowID = rowYesFails;
        end
        info.JournalAction = sprintf(journalFormat, info.Key, answer);

        % WRITE, through layer 1 only
        try
            [~, ~, answerInfo] = fcn_CarMesh3D_recordAnswers(workingFolder, Key=info.Key, Answer=answer, ...
                Fingerprint=gateFact.Fingerprint, Who=who, FigNum=-1);
            info.Records.Writer = answerInfo;
            if ~isempty(answerInfo.Refused)
                info.Refused = sprintf('The answer was not saved: %s', answerInfo.Refused);
            elseif ~answerInfo.FlagWritten
                % (not a refusal, RL79: end checks this action's row for a
                % repeat, nothing changed)
                info.RowID = context.Rows(find(strcmp({context.Rows.Variant}, 'nothingChanged'), 1)).ID;
                info.Steps{end+1} = 'this answer is saved already, on the same data, by the same person: nothing written';
            else
                info.Steps{end+1} = sprintf('saved the answer %s to gate %d (%s)', answer, gate, info.Key);
                info.FilesWritten{end+1} = fullfile(workingFolder, 'checks', sprintf('review_%s.mat', context.Before.Folder.ID));
            end
        catch writeError
            info.Refused = sprintf('fcn_CarMesh3D_recordAnswers stopped with an error: %s', writeError.message);
        end
    end
end

% END: the state after, and the row's promises
[state, info] = fcn_CarMesh3D_actionEnd(context, info, FigNum=-1);

%% Any debugging?
% (nothing is drawn: the result, as text)
if flag_do_plots
    fprintf(1, 'Answer gate %d with %s in %s: done %d, dry run %d. %s\n', gate, answer, workingFolder, info.FlagDone, info.FlagDryRun, info.Refused);
    for ith_line = 1:numel(info.Broken)
        fprintf(1, '  BROKEN: %s\n', info.Broken{ith_line});
    end
end

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function
