function [state, info] = fcn_CarMesh3D_actionImport(workingFolder, libraryFolder, options)
% fcn_CarMesh3D_actionImport
% The action "import the model" (row TR17 of the transitions table,
% Documents/Documentation_CarMesh3D_processStructure.md, section 6.9;
% decision D037 and rulings RL1, RL6, RL29, RL53 and RL58 of its section
% 11.9): a new vehicle's first mesh is made from its script and its
% parameters, in a working copy. It is step 0, before the ladder, and needs
% no gate, no labels and no flips. It is an action of layer 4: it checks
% first that it is allowed, writes only its records and its journal line,
% through layer 1 (fcn_CarMesh3D_recordBuildInputs and recordJournal), and
% checks its row's promises at the end. It opens no window and asks the
% person nothing.
%
% WHO MAKES THE MESH FILES: the Runner, a function handle (as the build
% action takes one: ruling RL60). It is given the working copy's folder and
% the vehicle's script, and it writes what the row asks: the raw mesh, the
% stage-1 cache and the built mesh.
%
% THE DEFAULT RUNNER IS NOT BUILT YET. Neither row TR17 nor ruling RL1 says
% how the first mesh is made (the whole script, or a part of it; what
% becomes of the raw mesh of a vehicle that has none). Until that is ruled,
% the default Runner makes nothing, and the action says so in info.Refused.
%
% WHAT IT WRITES, after a Runner that finished and left a built mesh:
%   1. The build record (the fingerprints of what the mesh was made from).
%   2. ONE journal line of the action's own.
% A Runner that did not finish, or left no built mesh, gets neither. When a
% Runner says it did not finish and yet left a built mesh, info.Refused says
% that a mesh was left with no record.
%
% FORMAT:
%
%       [state, info] = fcn_CarMesh3D_actionImport(workingFolder, libraryFolder, (Runner=runner), (Who=name), (FlagDryRun=false), (FigNum=figNum))
%
% INPUTS:
%
%      workingFolder: the vehicle's working copy (made from the vehicle's
%      folder, which holds the script and the parameters and no mesh).
%
%      libraryFolder: the vehicle's folder in the library (only read).
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Runner: a function handle, called as
%          [flagFinished, failText] = runner(workingFolder, scriptFile)
%      flagFinished true when the mesh files were made; failText says why
%      when not. Default: the one that is not built yet (see above).
%
%      Who: who does it; handed to layer 1. Default: the computer's user
%      name.
%
%      FlagDryRun: true to ask only: nothing is written and the Runner is
%      not called; info.DryRun says what would happen. Default false.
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
%           Records: ScriptFile, FlagRunnerFinished, FlagBuildRecordWritten
%               and FlagJournalWritten (this action's own line)
%           DryRun: for a dry run: FlagAllowed, Reason and Steps
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_actionBegin, fcn_CarMesh3D_actionEnd,
%      fcn_CarMesh3D_recordScript, fcn_CarMesh3D_recordFingerprints,
%      fcn_CarMesh3D_recordBuildInputs, fcn_CarMesh3D_recordJournal
%
% EXAMPLES:
%
%       [state, info] = fcn_CarMesh3D_actionImport(workingFolder, libraryFolder, Runner=@myRunner, Who='SBB');
%
%       See the script: script_test_fcn_CarMesh3D_actionImport.m
%       for a full test suite.
%
% This function was written on 2026_12_28 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_actionImport
%   % * First write (drafted with Claude): layer 4 of the process design,
%   %   % row TR17 (decision D037)
%   % * After a review (drafted with Claude): a mesh left by a Runner that
%   %   % did not finish is named in info.Refused

% TO-DO:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_actionImport
%   % * The default Runner, once it is ruled how the first mesh is made

arguments
    workingFolder
    libraryFolder
    options.Runner = []          % Makes the mesh files; [] for the default (not built yet)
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
% The two folders, Who and Runner are checked in every mode: this action
% writes.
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
runner = options.Runner;
if isempty(runner)
    runner = @fcn_INTERNAL_runnerNotBuilt;
elseif ~(isa(runner, 'function_handle') && isscalar(runner))
    error('CarMesh3D:badInput', 'Runner must be a function handle (or empty).');
end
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
% its own journal line (not the writers' words: ruling RL70)
actionKey = 'importModel';
journalAction = 'import the model';
% End of EDIT HERE

% BEGIN: the facts, the state, and whether it is allowed (on the working copy)
context = fcn_CarMesh3D_actionBegin(char(workingFolder), actionKey, LibraryFolder=char(libraryFolder), FigNum=-1);
folder = context.Folder;
info = struct();
info.FlagDryRun = flagDryRun;
info.LibraryFolder = context.LibraryFolder;
info.WorkingFolder = folder;
info.Steps = cell(1, 0);
info.Records = struct('ScriptFile', '', 'FlagRunnerFinished', false, 'FlagBuildRecordWritten', false, 'FlagJournalWritten', false);
info.DryRun = [];
info.Refused = '';
info.FilesWritten = cell(1, 0);
info.FolderAfter = folder;
info.JournalFolder = folder;
info.JournalAction = journalAction;

if flagDryRun
    info.DryRun = struct('FlagAllowed', context.FlagAllowed, 'Reason', context.Reason, 'Steps', {cell(1, 0)});
    if context.FlagAllowed
        info.DryRun.Steps = {sprintf('run the vehicle''s script in %s to make its first mesh', folder), ...
            'write the build record', 'add one journal line'};
    end
elseif context.FlagAllowed
    info.RowID = 'TR17';
    % (an error stops the action part-way; end is still called: RL80)
    try
        % 1. The mesh files, by the Runner
        [~, scriptInfo] = fcn_CarMesh3D_recordScript(folder, FigNum=-1);
        info.Records.ScriptFile = scriptInfo.File;
        [flagFinished, failText] = runner(folder, scriptInfo.File);
        info.Records.FlagRunnerFinished = isequal(logical(flagFinished), true);
        if ~info.Records.FlagRunnerFinished
            info.Refused = sprintf('The import did not run, or did not finish: %s', char(failText));
            % (the row asked for no mesh before, so one there now was left
            % by this Runner)
            if isfile(fullfile(folder, sprintf('vehicleMesh_%s.mat', context.Before.Folder.ID)))
                info.Refused = sprintf(['%s A built mesh was left in the working copy with no build record and no journal line ' ...
                    'of this action.'], info.Refused);
            end
        else
            prints = fcn_CarMesh3D_recordFingerprints(folder, FigNum=-1);
            if isempty(prints.Mesh)
                info.Refused = 'The import ran and left no built mesh that can be read, so no record was written.';
            else
                info.Steps{end+1} = 'made the first mesh';

                % 2. The build record: what the mesh was made from
                [~, buildInfo] = fcn_CarMesh3D_recordBuildInputs(folder, Inputs=prints, FigNum=-1);
                info.Records.FlagBuildRecordWritten = logical(buildInfo.FlagWritten);
                if buildInfo.FlagWritten
                    info.Steps{end+1} = 'wrote the build record';
                    info.FilesWritten{end+1} = fullfile(folder, 'checks', sprintf('buildInputs_%s.mat', context.Before.Folder.ID));
                end

                % 3. This action's one journal line
                [~, journalInfo] = fcn_CarMesh3D_recordJournal(folder, Action=journalAction, ...
                    File=sprintf('vehicleMesh_%s.mat', context.Before.Folder.ID), Before='', After=prints.Mesh, Who=who, FigNum=-1);
                info.Records.FlagJournalWritten = logical(journalInfo.FlagWritten);
                if journalInfo.FlagWritten
                    info.Steps{end+1} = 'added this action''s journal line';
                end
            end
        end
    catch writeError
        info.Refused = sprintf('Importing the model stopped with an error: %s', writeError.message);
    end
end

% END: the state after, and the row's promises
[state, info] = fcn_CarMesh3D_actionEnd(context, info, FigNum=-1);

%% Any debugging?
% (nothing is drawn: the result, as text)
if flag_do_plots
    fprintf(1, 'Import the model in %s: done %d, dry run %d. %s\n', folder, info.FlagDone, info.FlagDryRun, info.Refused);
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

%% fcn_INTERNAL_runnerNotBuilt
function [flagFinished, failText] = fcn_INTERNAL_runnerNotBuilt(~, ~)
% The default Runner: it runs nothing (see the header)
flagFinished = false;
failText = ['making a vehicle''s first mesh is not built yet: it has not been settled what of the vehicle''s script is run. ' ...
    'Nothing was written.'];
end % Ends fcn_INTERNAL_runnerNotBuilt
