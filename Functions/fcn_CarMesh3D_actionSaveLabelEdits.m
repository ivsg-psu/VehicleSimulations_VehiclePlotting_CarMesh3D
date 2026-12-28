function [state, info] = fcn_CarMesh3D_actionSaveLabelEdits(workingFolder, libraryFolder, edits, options)
% fcn_CarMesh3D_actionSaveLabelEdits
% The action "save the label edits" (rows TR02, TR16 and TR03 of the
% transitions table, Documents/Documentation_CarMesh3D_processStructure.md,
% section 6.9; rulings RL5, RL20, RL58, RL65 and RL70 of its section 11.9):
% the label edits a person made are saved in the working copy. It is an
% action of layer 4: it checks first that it is allowed, writes only through
% layer 1 (fcn_CarMesh3D_recordLabelEdits and fcn_CarMesh3D_recordJournal),
% and checks its row's promises at the end. It opens no window and asks the
% person nothing.
%
% WHETHER IT IS ALLOWED depends on the mode of the painter, which must be
% named (ruling RL20): 'markCovers' (step 1) or 'nameLamps' (step 4). With
% no mode named, fcn_CarMesh3D_processAllowed refuses.
%
% WHICH ROW is checked is chosen by what happened:
%   TR03: nothing changed (the file already holds these edits): no file is
%         written and no journal line.
%   TR16: the edits changed and the covers' fingerprint did not (rule R9).
%   TR02: the edits changed and the covers' fingerprint changed, or could
%         not be worked out (info.Records.CoversWhy says why). TR02 and
%         TR16 list the same files that must and must not change.
% When the action stops (the writer refuses the edits, or "no edits" is
% asked), it is checked against TR03: nothing at all may have changed.
%
% WHAT IT WRITES: the edits file (the writer adds its own journal line),
% then ONE journal line of its own (ruling RL70).
%
% REMOVING EVERY LABEL EDIT (ruling RL65): given no edits, the file is moved
% aside inside the working copy (the writer's FlagSetAside), not deleted,
% and the row is TR02 or TR16 as for any change. A file that cannot be read
% is refused. With no edits file (or one with no edits) there is nothing to
% remove, and "no edits" is a save with nothing changed (TR03).
%
% FORMAT:
%
%       [state, info] = fcn_CarMesh3D_actionSaveLabelEdits(workingFolder, libraryFolder, edits, (Mode=mode), (Who=name), (FlagDryRun=false), (FigNum=figNum))
%
% INPUTS:
%
%      workingFolder: the vehicle's working copy.
%
%      libraryFolder: the vehicle's folder in the library (only read).
%
%      edits: all the label edits the file is to hold, a cell array with
%      one structure per edit (the edits of fcn_CarMesh3D_editLabels). {}
%      or [] means "no edits" (see above).
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Mode: 'markCovers' or 'nameLamps'. Default '' (refused: RL20).
%
%      Who: who does it; handed to layer 1. Default: the computer's user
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
%      state: the state of the working copy after the action; before it,
%      when the action was refused or was a dry run.
%
%      info: as fcn_CarMesh3D_actionEnd completes it, and:
%           LibraryFolder, WorkingFolder: the two folders, canonical
%           Steps: what was done, in order, as sentences
%           Records: Writer (what fcn_CarMesh3D_recordLabelEdits reported,
%               or []), CoversBefore, CoversAfter, CoversWhy and
%               FlagJournalWritten (this action's own line)
%           DryRun: for a dry run: FlagAllowed, Reason and Steps
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_actionBegin, fcn_CarMesh3D_actionEnd,
%      fcn_CarMesh3D_recordLabelEdits, fcn_CarMesh3D_recordJournal,
%      fcn_CarMesh3D_meshForm, fcn_CarMesh3D_meshLabelFingerprints
%
% EXAMPLES:
%
%       [state, info] = fcn_CarMesh3D_actionSaveLabelEdits(workingFolder, libraryFolder, edits, Mode='markCovers', Who='SBB');
%
%       See the script: script_test_fcn_CarMesh3D_actionSaveLabelEdits.m
%       for a full test suite.
%
% This function was written on 2026_12_28 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_actionSaveLabelEdits
%   % * First write (drafted with Claude): layer 4 of the process design,
%   %   % rows TR02, TR16 and TR03
%   % * Removing every label edit moves the file aside (ruling RL65)
%   % * An error from a writer is reported in info.Refused and end is still
%   %   % called (ruling RL80); the covers before the save are begin's facts

% TO-DO:
%
% (none)

arguments
    workingFolder
    libraryFolder
    edits
    options.Mode = ''            % 'markCovers' or 'nameLamps' (ruling RL20)
    options.Who = ''             % Who does it; '' for the computer's user name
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
% The two folders and Who are checked in every mode: this action writes.
for name = {workingFolder, libraryFolder}
    if ~((ischar(name{1}) && isrow(name{1})) || (isstring(name{1}) && isscalar(name{1}))) || strlength(string(name{1})) == 0
        error('CarMesh3D:badInput', 'workingFolder and libraryFolder must each be the name of a folder (text).');
    end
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
        % (the edits are checked by the writer's own rules, which refuse
        % and say why)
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
% its own journal line (not the writer's words: ruling RL70)
actionKey = 'saveLabelEdits';
journalAction = 'save label edits';
% End of EDIT HERE

% BEGIN: the facts, the state, and whether it is allowed (on the working copy)
context = fcn_CarMesh3D_actionBegin(char(workingFolder), actionKey, LibraryFolder=char(libraryFolder), Mode=char(options.Mode), FigNum=-1);
folder = context.Folder;
info = struct();
info.FlagDryRun = flagDryRun;
info.LibraryFolder = context.LibraryFolder;
info.WorkingFolder = folder;
info.Steps = cell(1, 0);
info.Records = struct('Writer', [], 'CoversBefore', '', 'CoversAfter', '', 'CoversWhy', '', 'FlagJournalWritten', false);
info.DryRun = [];
info.Refused = '';
info.FilesWritten = cell(1, 0);
info.FolderAfter = folder;
info.JournalFolder = folder;
info.JournalAction = journalAction;

flagNoEdits = (iscell(edits) || isnumeric(edits)) && isempty(edits);

if flagDryRun
    info.DryRun = struct('FlagAllowed', context.FlagAllowed, 'Reason', context.Reason, 'Steps', {cell(1, 0)});
    if context.FlagAllowed
        if flagNoEdits
            info.DryRun.Steps = {'no edits given: the label edits file, if it has edits, is moved aside and one journal line added'};
        else
            info.DryRun.Steps = {sprintf('save %d label edit(s) in %s, if they differ from the saved ones', numel(edits), folder), ...
                'add one journal line, when the file was written'};
        end
    end
elseif context.FlagAllowed
    [~, savedInfo] = fcn_CarMesh3D_recordLabelEdits(folder, FigNum=-1);
    info.RowID = 'TR03';   % (until a file is written: nothing may change)
    if flagNoEdits && ~(savedInfo.Exists && (~savedInfo.Readable || savedInfo.NumEdits > 0))
        info.Steps{end+1} = 'no edits given and none saved: nothing changed, nothing written';
    else
        % (the covers before the save: the facts begin gathered, when they
        % are known, so that no mesh is loaded for them)
        whyBefore = '';
        if context.Facts.LabelFingerprintsKnown
            coversBefore = char(context.Facts.LabelFingerprints.Covers);
        else
            [coversBefore, whyBefore] = fcn_INTERNAL_covers(folder);
        end
        % (an error from a writer stops the action part-way; end is still
        % called: ruling RL80)
        try
            % WRITE, through layer 1 only (no edits: the file is moved aside, RL65)
            if flagNoEdits
                [~, writerInfo] = fcn_CarMesh3D_recordLabelEdits(folder, FlagSetAside=true, Who=who, FigNum=-1);
            else
                [~, writerInfo] = fcn_CarMesh3D_recordLabelEdits(folder, Edits=edits, Who=who, FigNum=-1);
            end
            info.Records.Writer = writerInfo;
            if ~isempty(writerInfo.Refused)
                info.Refused = writerInfo.Refused;
            elseif ~writerInfo.FlagWritten
                info.Steps{end+1} = 'the saved edits are these already: nothing changed, nothing written';
            else
                info.RowID = 'TR02';   % (written: TR16 below, if the covers are the same)
                if flagNoEdits
                    info.Steps{end+1} = sprintf('moved the label edits file aside to %s', writerInfo.SetAsideFile);
                    info.FilesWritten{end+1} = writerInfo.SetAsideFile;
                else
                    info.Steps{end+1} = 'saved the label edits';
                    info.FilesWritten{end+1} = fullfile(folder, sprintf('labelEdits_%s.mat', context.Before.Folder.ID));
                end
                [coversAfter, whyAfter] = fcn_INTERNAL_covers(folder);
                info.Records.CoversBefore = coversBefore;
                info.Records.CoversAfter = coversAfter;
                if isempty(coversBefore) || isempty(coversAfter)
                    info.Records.CoversWhy = strtrim([whyBefore ' ' whyAfter]);
                elseif strcmp(coversBefore, coversAfter)
                    info.RowID = 'TR16';
                end

                % This action's one journal line
                [~, journalInfo] = fcn_CarMesh3D_recordJournal(folder, Action=journalAction, ...
                    File=sprintf('labelEdits_%s.mat', context.Before.Folder.ID), ...
                    Before=savedInfo.Fingerprint, After=writerInfo.Fingerprint, Who=who, FigNum=-1);
                info.Records.FlagJournalWritten = logical(journalInfo.FlagWritten);
                if journalInfo.FlagWritten
                    info.Steps{end+1} = 'added this action''s journal line';
                end
            end
        catch writeError
            info.Refused = sprintf('Saving the label edits stopped with an error: %s', writeError.message);
        end
    end
end

% END: the state after, and the row's promises
[state, info] = fcn_CarMesh3D_actionEnd(context, info, FigNum=-1);

%% Any debugging?
% (nothing is drawn: the result, as text)
if flag_do_plots
    fprintf(1, 'Save label edits in %s: done %d, dry run %d, row %s. %s\n', folder, info.FlagDone, info.FlagDryRun, info.RowID, info.Refused);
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

%% fcn_INTERNAL_covers
function [coversFingerprint, whyNot] = fcn_INTERNAL_covers(folder)
% The covers' fingerprint of a folder's labels (rule R9), ONLY when it is
% known: the 'labeled' form was made from the stage-1 cache with nothing
% left out (ruling CG26). '' and the reason otherwise. (As in
% fcn_CarMesh3D_actionMakeWorkingCopy.)
coversFingerprint = '';
whyNot = '';
try
    [labeledMesh, source] = fcn_CarMesh3D_meshForm(folder, 'labeled', FigNum=-1);
    if isempty(labeledMesh) || ~strcmp(source.Base, 'stage1') || ~isequal(logical(source.FlagFallback), false)
        whyNot = strtrim(['the labeled mesh was not made from the stage-1 cache with nothing left out. ' char(source.Reason)]);
    else
        labelFingerprints = fcn_CarMesh3D_meshLabelFingerprints(labeledMesh, FigNum=-1);
        coversFingerprint = char(labelFingerprints.Covers);
    end
catch coversError
    whyNot = sprintf('the covers could not be worked out: %s', coversError.message);
end
end % Ends fcn_INTERNAL_covers
