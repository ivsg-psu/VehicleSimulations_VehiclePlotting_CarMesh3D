function [state, info] = fcn_CarMesh3D_actionSaveFaceFlips(workingFolder, libraryFolder, flips, options)
% fcn_CarMesh3D_actionSaveFaceFlips
% The action "save the face flips" (rows TR07, TR19 and TR03 of the
% transitions table, and the forbidden attempt FT03,
% Documents/Documentation_CarMesh3D_processStructure.md, section 6.9;
% rulings CG18, CG30, RL5, RL30, RL58 and RL70 of its section 11.9): the
% faces a person turned are saved in the working copy, with a record of what
% they were saved against. It is an action of layer 4: it checks first that
% it is allowed (FT03: gate 1 must be passed; no override), writes only
% through layer 1 (fcn_CarMesh3D_recordFaceFlips, recordRestedOn and
% recordJournal), and checks its row's promises at the end. It opens no
% window and asks the person nothing.
%
% WHAT IT WRITES, in this order:
%   1. The flips file (the writer adds its own journal line).
%   2. The flips' rested-on record: the covers' fingerprint and the flips'
%      own (the writer adds its own journal line).
%   3. ONE journal line of the action's own (ruling RL70).
% THE COVERS ARE WORKED OUT FIRST: when they are not known (no labeled mesh
% made from the stage-1 cache with nothing left out), the record row TR07
% promises could not be written, so the action stops before writing
% anything and says why.
%
% THE SAME FLIPS, THE COVERS CHANGED (the file already holds these flips,
% and their rested-on record holds covers that differ from the covers of
% now): row TR19 (ruling RL77): only the rested-on record is written, with
% the covers of now and the flips' own fingerprint, and the action's one
% journal line. The flips file is not rewritten. It says: "I looked at the
% faces again on the new covers, and the flips still hold".
%
% NOTHING CHANGED (the file already holds these flips, and the covers are
% the same as in the record, or are not known, or there is no record with
% covers): row TR03: no file is written, the rested-on record included, and
% no journal line.
%
% FORMAT:
%
%       [state, info] = fcn_CarMesh3D_actionSaveFaceFlips(workingFolder, libraryFolder, flips, (Who=name), (FlagDryRun=false), (FigNum=figNum))
%
% INPUTS:
%
%      workingFolder: the vehicle's working copy.
%
%      libraryFolder: the vehicle's folder in the library (only read).
%
%      flips: all the flips the file is to hold: a structure with Points,
%      Normals and NumFaces (see fcn_CarMesh3D_recordFaceFlips). [] is not
%      a list of no flips: it is refused. A list of no flips is 0 x 3
%      Points and Normals.
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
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
%           Records: Writer (what fcn_CarMesh3D_recordFaceFlips reported,
%               or []), Covers, CoversWhy, FlagRestedOnWritten and
%               FlagJournalWritten (this action's own line)
%           DryRun: for a dry run: FlagAllowed, Reason and Steps
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_actionBegin, fcn_CarMesh3D_actionEnd,
%      fcn_CarMesh3D_recordFaceFlips, fcn_CarMesh3D_recordRestedOn,
%      fcn_CarMesh3D_recordJournal, fcn_CarMesh3D_meshForm,
%      fcn_CarMesh3D_meshLabelFingerprints
%
% EXAMPLES:
%
%       [state, info] = fcn_CarMesh3D_actionSaveFaceFlips(workingFolder, libraryFolder, flips, Who='SBB');
%
%       See the script: script_test_fcn_CarMesh3D_actionSaveFaceFlips.m
%       for a full test suite.
%
% This function was written on 2026_12_28 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_actionSaveFaceFlips
%   % * First write (drafted with Claude): layer 4 of the process design,
%   %   % rows TR07, TR03 and FT03
%   % * An error from a writer is reported in info.Refused and end is still
%   %   % called (ruling RL80); the covers are begin's facts when known
%   % * Row TR19 (ruling RL77): the same flips on changed covers write the
%   %   % rested-on record

% TO-DO:
%
% (none)

arguments
    workingFolder
    libraryFolder
    flips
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
        % (the flips are checked by the writer's own rules, which refuse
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
% its own journal line (not the writers' words: ruling RL70)
actionKey = 'saveFaceFlips';
journalAction = 'save face flips';
% End of EDIT HERE

% BEGIN: the facts, the state, and whether it is allowed (on the working copy)
context = fcn_CarMesh3D_actionBegin(char(workingFolder), actionKey, LibraryFolder=char(libraryFolder), FigNum=-1);
folder = context.Folder;
info = struct();
info.FlagDryRun = flagDryRun;
info.LibraryFolder = context.LibraryFolder;
info.WorkingFolder = folder;
info.Steps = cell(1, 0);
info.Records = struct('Writer', [], 'Covers', '', 'CoversWhy', '', 'FlagRestedOnWritten', false, 'FlagJournalWritten', false);
info.DryRun = [];
info.Refused = '';
info.FilesWritten = cell(1, 0);
info.FolderAfter = folder;
info.JournalFolder = folder;
info.JournalAction = journalAction;

if flagDryRun
    info.DryRun = struct('FlagAllowed', context.FlagAllowed, 'Reason', context.Reason, 'Steps', {cell(1, 0)});
    if context.FlagAllowed
        info.DryRun.Steps = {sprintf('save the face flips in %s, if they differ from the saved ones', folder), ...
            'write the flips'' rested-on record, when the flips were written or the covers changed since it', ...
            'add one journal line, when anything was written'};
    end
elseif context.FlagAllowed
    info.RowID = 'TR03';   % (until a file is written: nothing may change)
    [~, savedInfo] = fcn_CarMesh3D_recordFaceFlips(folder, FigNum=-1);
    if isnumeric(flips) && isempty(flips)
        info.Refused = 'Stopped before anything was written: no flips were given (a list of no flips is 0-by-3 Points and Normals).';
    else
        % (the covers begin gathered, when they are known, so that no mesh
        % is loaded for them)
        if context.Facts.LabelFingerprintsKnown
            info.Records.Covers = char(context.Facts.LabelFingerprints.Covers);
        else
            [info.Records.Covers, info.Records.CoversWhy] = fcn_INTERNAL_covers(folder);
        end
        if isempty(info.Records.Covers)
            info.Refused = sprintf(['Stopped before anything was written: what the flips are saved against is not known, ' ...
                'so it could not be recorded: %s'], info.Records.CoversWhy);
        end
    end

    % 1. The flips
    % (an error from a writer stops the action part-way; end is still
    % called: ruling RL80)
    try
        if isempty(info.Refused)
            [~, writerInfo] = fcn_CarMesh3D_recordFaceFlips(folder, Flips=flips, Who=who, FigNum=-1);
            info.Records.Writer = writerInfo;
            if ~isempty(writerInfo.Refused)
                info.Refused = writerInfo.Refused;
                % (a save that failed its read-back did write: it has its line)
                if writerInfo.FlagJournalWritten
                    info.RowID = 'TR07';
                end
            else
                % (the same flips on changed covers, ruling RL77: the record
                % is renewed. Begin's facts hold the covers of its record.)
                flagCoversChanged = ~writerInfo.FlagWritten && context.Facts.LabelFingerprintsKnown ...
                    && ~isempty(context.Facts.FaceFlips.CoversFingerprint) ...
                    && ~strcmp(context.Facts.FaceFlips.CoversFingerprint, context.Facts.LabelFingerprints.Covers);
                flipsName = sprintf('faceFlips_%s.mat', context.Before.Folder.ID);
                if writerInfo.FlagWritten
                    info.RowID = 'TR07';
                    info.Steps{end+1} = 'saved the face flips';
                    info.FilesWritten{end+1} = fullfile(folder, flipsName);
                    flipsFingerprint = writerInfo.Fingerprint;
                    whatStands = 'The flips were saved';
                else
                    flipsFingerprint = savedInfo.Fingerprint;
                    whatStands = 'The flips are saved already';
                end

                if ~(writerInfo.FlagWritten || flagCoversChanged)
                    info.Steps{end+1} = 'the saved flips are these already: nothing changed, nothing written';
                else
                    % 2. What they were saved against (CG18, CG30, RL30)
                    [~, restedInfo] = fcn_CarMesh3D_recordRestedOn(folder, 'flips', ...
                        Fingerprints=struct('Covers', info.Records.Covers, 'Flips', flipsFingerprint), Who=who, FigNum=-1);
                    info.Records.FlagRestedOnWritten = logical(restedInfo.FlagWritten);
                    if restedInfo.FlagWritten
                        if ~writerInfo.FlagWritten
                            info.RowID = 'TR19';
                        end
                        info.Steps{end+1} = 'wrote the flips'' rested-on record';
                        info.FilesWritten{end+1} = restedInfo.File;
                    elseif ~isempty(restedInfo.Refused)
                        info.Refused = sprintf('%s, but what they were saved against could not be recorded. %s', whatStands, restedInfo.Refused);
                    end

                    % 3. This action's one journal line
                    if isempty(info.Refused)
                        [~, journalInfo] = fcn_CarMesh3D_recordJournal(folder, Action=journalAction, File=flipsName, ...
                            Before=savedInfo.Fingerprint, After=flipsFingerprint, Who=who, FigNum=-1);
                        info.Records.FlagJournalWritten = logical(journalInfo.FlagWritten);
                        if journalInfo.FlagWritten
                            info.Steps{end+1} = 'added this action''s journal line';
                        end
                    end
                end
            end
        end
    catch writeError
        info.Refused = sprintf('Saving the face flips stopped with an error: %s', writeError.message);
    end
end

% END: the state after, and the row's promises
[state, info] = fcn_CarMesh3D_actionEnd(context, info, FigNum=-1);

%% Any debugging?
% (nothing is drawn: the result, as text)
if flag_do_plots
    fprintf(1, 'Save face flips in %s: done %d, dry run %d, row %s. %s\n', folder, info.FlagDone, info.FlagDryRun, info.RowID, info.Refused);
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
