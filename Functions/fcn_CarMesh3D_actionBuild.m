function [state, info] = fcn_CarMesh3D_actionBuild(workingFolder, libraryFolder, options)
% fcn_CarMesh3D_actionBuild
% The action "build" (rows TR08, TR20 and TR24 of the transitions table and
% the forbidden attempt FT02, Documents/Documentation_CarMesh3D_processStructure.md,
% section 6.9; rulings RL58, RL60, RL66 and RL69 of its section 11.9). It is
% an action of layer 4: it checks first that it is allowed (FT02: gates 1
% and 2 must be passed), runs the build, writes its records only through
% layer 1, and checks its row's promises at the end. It opens no window and
% asks the person nothing.
%
% THE BUILD ITSELF is the vehicle's own script, as today (ruling RL60): the
% script writes the built mesh and the other files of a build. This action
% calls Runner(workingFolder) to run it, and writes no file of its own but
% the records below and its journal line.
%
% THE DEFAULT RUNNER runs the script as the main window does on Windows
% (fcn_CarMesh3D_main, fcn_INTERNAL_runBuild): in a second MATLAB with no
% window (not -noFigureWindows, under which the build's pictures cannot be
% made), its plot windows never shown: DefaultFigureVisible off, and the
% quiet stand-in for figure (Utilities\quietFigures) first on ITS path only.
% The quiet stand-in is looked for where fcn_CarMesh3D_main looks:
% Utilities\quietFigures, then Functions\quietFigures.
% This MATLAB's path is not changed. That MATLAB is given this MATLAB's own
% folders (those outside the MATLAB installation) by environment variables,
% and writes the build's log, buildLog.txt, in the working copy. It starts
% in tempdir itself, which is always there (a layer-4 action makes no
% folder). The
% action waits until the build ends, but no longer than MaxSeconds: then the
% process it started, with its children, is stopped (by that process's own
% number), no record is written and info.Refused says so. The same is done
% if the wait is interrupted. It runs on Windows only.
% A working folder whose path holds a percent sign is refused before anything
% starts: cmd would expand it in the log's path.
% NOTE: the script reads the download from the vehicle's folder in
% LargeData, and keeps a raw mesh over 5 MB there: such a script writes or
% removes a file outside the working copy, as it does under the window.
%
% WHAT IT WRITES, after the Runner returns, in this order:
%   1. The build record (fcn_CarMesh3D_recordBuildInputs): the fingerprints
%      of the labels, flips, script, parameters and raw mesh AFTER the
%      build, since the mesh now rests on them.
%   2. The stage-1 cache's rested-on record (kind 'stage1', ruling RL69):
%      the flips, raw mesh, script and parameters.
%   3. ONE journal line of the action's own (ruling RL70).
%
% WHEN NOTHING IS WRITTEN: the Runner stops with an error, or there is no
% built mesh, or the inputs changed during a build that left the mesh as it
% was while the record holds the inputs of now: info.Refused says why.
% THE MESH AS IT WAS, THE RECORD BEHIND (row TR24, ruling RL86): the Runner
% returned without error, the built mesh's fingerprint is what it was, and
% the build record is missing or does not hold the inputs: the three records
% above are written, as for a changed mesh.
% NOTHING CHANGED (row TR20): the Runner returned without error, the built
% mesh's fingerprint and the five inputs' fingerprints are what they were,
% and the build record already holds the inputs: the action writes no file,
% and it is reported done.
%
% The script's own journal line (Action 'built', Who 'script') is handed to
% fcn_CarMesh3D_actionEnd as info.ScriptLines: it is part of the script's
% own writing (ruling RL60).
%
% FORMAT:
%
%       [state, info] = fcn_CarMesh3D_actionBuild(workingFolder, libraryFolder, (Runner=runner), (Who=name), (FlagDryRun=false), (MaxSeconds=1800), (FigNum=figNum))
%
% INPUTS:
%
%      workingFolder: the vehicle's working copy.
%
%      libraryFolder: the vehicle's folder in the library (only read).
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Runner: a function handle, called as Runner(workingFolder), that
%      runs the build in that folder and stops with an error when it fails.
%      Default ([]): the vehicle's own script, in a second hidden MATLAB
%      (see above).
%
%      Who: who does it; handed to layer 1. Default: the computer's user
%      name.
%
%      FlagDryRun: true to ask only: nothing is written and nothing is run,
%      and info.DryRun says what would happen. Default false.
%
%      MaxSeconds: the longest the default Runner's build may take, in
%      seconds; then it is stopped. Default 1800. A Runner that was given
%      is not limited.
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
%           Records: MeshBefore and MeshAfter (the built mesh's
%               fingerprints), BuildSeconds (the time the Runner took),
%               FlagBuildRecordWritten, FlagStage1Written,
%               FlagJournalWritten (this action's own line) and Process (the
%               process the default Runner started, else [])
%           DryRun: for a dry run: FlagAllowed, Reason and Steps
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_actionBegin, fcn_CarMesh3D_actionEnd,
%      fcn_CarMesh3D_recordScript, fcn_CarMesh3D_recordFingerprints,
%      fcn_CarMesh3D_recordBuildInputs, fcn_CarMesh3D_recordRestedOn,
%      fcn_CarMesh3D_recordJournal
%
% EXAMPLES:
%
%       [state, info] = fcn_CarMesh3D_actionBuild(workingFolder, libraryFolder, Who='SBB');
%
%       See the script: script_test_fcn_CarMesh3D_actionBuild.m
%       for a full test suite.
%
% This function was written on 2026_12_28 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_actionBuild
%   % * First write (drafted with Claude): layer 4 of the process design,
%   %   % rows TR08 and FT02; rulings RL60, RL66 and RL69
%   % * After a review (drafted with Claude): row TR20 for "nothing
%   %   % changed"; the script's lines handed on as info.ScriptLines; the
%   %   % quiet stand-in looked for where the main window looks; MaxSeconds
%   %   % and the stopping of the started process; a percent sign refused
%   % * Row TR24 (ruling RL86; drafted with Claude): the mesh as it was
%   %   % with the record behind it is no longer refused
%   % * The second MATLAB starts in tempdir itself: no folder is made or
%   %   % removed here (layer check; drafted with Claude)

% TO-DO:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_actionBuild
%   % * The default runner on a computer that is not Windows

arguments
    workingFolder
    libraryFolder
    options.Runner = []          % Runs the build in the working folder; [] for the vehicle's script
    options.Who = ''             % Who does it; '' for the computer's user name
    options.FlagDryRun = false   % True: ask only, write nothing
    options.MaxSeconds = 1800    % The longest the default runner's build may take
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
% The two folders, Runner and Who are checked in every mode: this action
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
if ~(isa(runner, 'function_handle') || (isnumeric(runner) && isempty(runner)))
    error('CarMesh3D:badInput', 'Runner must be a function handle (or [] for the vehicle''s script).');
end
maxSeconds = options.MaxSeconds;
if ~(isnumeric(maxSeconds) && isscalar(maxSeconds) && maxSeconds > 0)
    error('CarMesh3D:badInput', 'MaxSeconds must be a positive number of seconds.');
end
% (where the default runner leaves the process it started)
started = containers.Map('KeyType', 'char', 'ValueType', 'any');
if isempty(runner)
    runner = @(folder) fcn_INTERNAL_runScript(folder, maxSeconds, started);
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

% EDIT HERE: this action's key in the transitions table, its row, and the
% words of its own journal line (not the writers' words: ruling RL70)
actionKey = 'build';
rowID = 'TR08';
journalAction = 'build';
% End of EDIT HERE

% BEGIN: the facts, the state, and whether it is allowed (on the working copy)
context = fcn_CarMesh3D_actionBegin(char(workingFolder), actionKey, LibraryFolder=char(libraryFolder), FigNum=-1);
folder = context.Folder;
info = struct();
info.FlagDryRun = flagDryRun;
info.LibraryFolder = context.LibraryFolder;
info.WorkingFolder = folder;
info.Steps = cell(1, 0);
info.Records = struct('MeshBefore', '', 'MeshAfter', '', 'BuildSeconds', NaN, ...
    'FlagBuildRecordWritten', false, 'FlagStage1Written', false, 'FlagJournalWritten', false, 'Process', []);
info.DryRun = [];
info.Refused = '';
info.FilesWritten = cell(1, 0);
info.FolderAfter = folder;
info.JournalFolder = folder;
info.JournalAction = journalAction;
info.RowID = rowID;

if flagDryRun
    info.DryRun = struct('FlagAllowed', context.FlagAllowed, 'Reason', context.Reason, 'Steps', {cell(1, 0)});
    if context.FlagAllowed
        info.DryRun.Steps = {sprintf('run the build of %s', folder), ...
            'write the build record and the stage-1 cache''s rested-on record, when the built mesh changed', ...
            'add one journal line, when anything was written'};
    end
elseif context.FlagAllowed && contains(folder, '%')
    info.Refused = sprintf(['Refused before anything was started: the working folder''s path holds a percent sign, which the command ' ...
        'that starts the build would change (%s).'], folder);
elseif context.FlagAllowed
    % (an error from the Runner or a writer stops the action part-way; end
    % is still called: ruling RL80)
    try
        [before, ~] = fcn_CarMesh3D_recordFingerprints(folder, FigNum=-1);
        info.Records.MeshBefore = before.Mesh;
        linesBefore = height(fcn_CarMesh3D_recordJournal(folder, FigNum=-1));

        % The build
        buildError = '';
        buildTimer = tic;
        try
            runner(folder);
        catch runError
            buildError = runError.message;
        end
        info.Records.BuildSeconds = toc(buildTimer);
        if isKey(started, 'Process')
            info.Records.Process = started('Process');
        end

        % (the line the script itself adds to the journal, whether or not
        % the build ran to its end)
        journal = fcn_CarMesh3D_recordJournal(folder, FigNum=-1);
        newLines = journal(linesBefore + 1:end, :);
        info.ScriptLines = newLines(newLines.Action == "built" & newLines.Who == "script", :);

        [after, ~] = fcn_CarMesh3D_recordFingerprints(folder, FigNum=-1);
        info.Records.MeshAfter = after.Mesh;

        if ~isempty(buildError)
            info.Refused = sprintf('The build stopped with an error, so no record was written: %s', buildError);
        elseif isempty(after.Mesh)
            info.Refused = 'The build ended with no built mesh in the working copy (or one that cannot be read), so no record was written.';
        else
            flagMeshChanged = ~strcmp(after.Mesh, before.Mesh);
            flagRecordHolds = ~flagMeshChanged && fcn_INTERNAL_recordHolds(fcn_CarMesh3D_recordBuildInputs(folder, FigNum=-1), after);
        end

        if isempty(info.Refused) && flagRecordHolds
            if fcn_INTERNAL_sameInputs(before, after)
                % (nothing changed: the row that writes nothing)
                info.RowID = context.Rows(find(strcmp({context.Rows.Variant}, 'nothingChanged'), 1)).ID;
                info.Steps{end+1} = 'the build changed nothing: nothing written';
            else
                info.Refused = ['The inputs changed during the build, which left the built mesh as it was, and the build record already ' ...
                    'holds the inputs of now. Nothing was written; build again.'];
            end
        elseif isempty(info.Refused)
            [~, mainNames] = fcn_CarMesh3D_recordFingerprints(folder, FigNum=-1);
            if flagMeshChanged
                info.Steps{end+1} = 'built the mesh';
                info.FilesWritten{end+1} = fullfile(folder, mainNames.Names.Mesh);
            else
                % (the mesh as it was, the records behind it: ruling RL86)
                info.RowID = context.Rows(find(strcmp({context.Rows.Variant}, 'recordsRefreshed'), 1)).ID;
                info.Steps{end+1} = 'the build left the mesh as it was: the records are brought up to date';
            end

            % 1. The build record
            [~, buildInfo] = fcn_CarMesh3D_recordBuildInputs(folder, Inputs=after, FigNum=-1);
            info.Records.FlagBuildRecordWritten = logical(buildInfo.FlagWritten);
            if buildInfo.FlagWritten
                info.Steps{end+1} = 'wrote the build record';
                info.FilesWritten{end+1} = fullfile(folder, 'checks', sprintf('buildInputs_%s.mat', context.Before.Folder.ID));
            end

            % 2. What the stage-1 cache was made from (ruling RL69)
            [~, restedInfo] = fcn_CarMesh3D_recordRestedOn(folder, 'stage1', Fingerprints=struct('Flips', after.Flips, ...
                'RawMesh', after.RawMesh, 'Script', after.Script, 'Parameters', after.Parameters), Who=who, FigNum=-1);
            info.Records.FlagStage1Written = logical(restedInfo.FlagWritten);
            if restedInfo.FlagWritten
                info.Steps{end+1} = 'wrote the stage-1 cache''s rested-on record';
                info.FilesWritten{end+1} = restedInfo.File;
            elseif ~isempty(restedInfo.Refused)
                info.Refused = sprintf('The mesh was built, but what the stage-1 cache was made from could not be recorded. %s', restedInfo.Refused);
            end

            % 3. This action's one journal line
            if isempty(info.Refused)
                [~, journalInfo] = fcn_CarMesh3D_recordJournal(folder, Action=journalAction, File=mainNames.Names.Mesh, ...
                    Before=before.Mesh, After=after.Mesh, Who=who, FigNum=-1);
                info.Records.FlagJournalWritten = logical(journalInfo.FlagWritten);
                if journalInfo.FlagWritten
                    info.Steps{end+1} = 'added this action''s journal line';
                end
            end
        end
    catch writeError
        info.Refused = sprintf('The build stopped with an error: %s', writeError.message);
    end
end

% END: the state after, and the row's promises
[state, info] = fcn_CarMesh3D_actionEnd(context, info, FigNum=-1);

%% Any debugging?
% (nothing is drawn: the result, as text)
if flag_do_plots
    fprintf(1, 'Build in %s: done %d, dry run %d, row %s. %s\n', folder, info.FlagDone, info.FlagDryRun, info.RowID, info.Refused);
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

%% fcn_INTERNAL_recordHolds
function flagHolds = fcn_INTERNAL_recordHolds(buildRecord, fingerprints)
% True when the build record holds exactly these five inputs
inputKinds = {'Labels', 'Flips', 'Script', 'Parameters', 'RawMesh'};
flagHolds = isstruct(buildRecord) && isscalar(buildRecord) && all(isfield(buildRecord, inputKinds));
for ith_kind = 1:numel(inputKinds)
    flagHolds = flagHolds && isequal(char(buildRecord.(inputKinds{ith_kind})), fingerprints.(inputKinds{ith_kind}));
end
end % Ends fcn_INTERNAL_recordHolds

%% fcn_INTERNAL_sameInputs
function flagSame = fcn_INTERNAL_sameInputs(before, after)
% True when the five inputs of a build have the fingerprints they had
inputKinds = {'Labels', 'Flips', 'Script', 'Parameters', 'RawMesh'};
flagSame = all(cellfun(@(name) isequal(before.(name), after.(name)), inputKinds));
end % Ends fcn_INTERNAL_sameInputs

%% fcn_INTERNAL_endProcess
function fcn_INTERNAL_endProcess(process)
% The process this action started, with its children, stopped if it has not
% ended (by its own number only, never by name)
if ~process.HasExited
    [~, ~] = system(sprintf('taskkill /T /F /PID %d', process.Id));
    process.WaitForExit(30000);
end
end % Ends fcn_INTERNAL_endProcess

%% fcn_INTERNAL_runScript
function fcn_INTERNAL_runScript(workingFolder, maxSeconds, started)
% The vehicle's script run in a second MATLAB with no window, as the main
% window does it on Windows (fcn_CarMesh3D_main, fcn_INTERNAL_runBuild).
% This file writes no file: the second MATLAB writes the build's files and,
% by its -logfile option, buildLog.txt. What it needs reaches it by
% environment variables, put back afterwards. The process is left in the
% map "started", and is stopped after maxSeconds.
if ~ispc
    error('CarMesh3D:noRunner', 'The default build runner is written for Windows only: give Runner=.');
end
[~, scriptInfo] = fcn_CarMesh3D_recordScript(workingFolder, FigNum=-1);
if ~scriptInfo.Exists
    error('CarMesh3D:noScript', 'The vehicle''s script is not there: %s', scriptInfo.File);
end
% (looked for where fcn_CarMesh3D_main looks, in the same order)
functionsFolder = fileparts(mfilename('fullpath'));
candidates = {fullfile(fileparts(functionsFolder), 'Utilities', 'quietFigures'), fullfile(functionsFolder, 'quietFigures')};
flagThere = cellfun(@(candidate) isfile(fullfile(candidate, 'figure.m')), candidates);
if ~any(flagThere)
    error('CarMesh3D:noQuietFigures', 'The quiet stand-in for figure is not there (%s): the build would show windows.', strjoin(candidates, ' or '));
end
quietFolder = candidates{find(flagThere, 1)};

% (this MATLAB's folders outside the MATLAB installation: the second one has
% its own toolboxes, and one environment variable is limited in length)
folders = strsplit(path, pathsep);
folders = folders(~startsWith(folders, matlabroot, 'IgnoreCase', true));
names = {'CARMESH3D_BUILD_PATH', 'CARMESH3D_BUILD_QUIET', 'CARMESH3D_BUILD_SCRIPT'};
values = {strjoin(folders, pathsep), quietFolder, scriptInfo.File};
oldValues = cellfun(@(name) getenv(name), names, 'UniformOutput', false);
cleanupVariables = onCleanup(@() cellfun(@(name, value) setenv(name, value), names, oldValues));
cellfun(@(name, value) setenv(name, value), names, values);

statement = ['addpath(getenv(''CARMESH3D_BUILD_PATH'')); set(groot,''DefaultFigureVisible'',''off''); ' ...
    'warning(''off'',''MATLAB:dispatcher:nameConflict''); addpath(getenv(''CARMESH3D_BUILD_QUIET''),''-begin''); ' ...
    'run(getenv(''CARMESH3D_BUILD_SCRIPT''));'];
logFile = fullfile(scriptInfo.Folder, 'buildLog.txt');
exe = fullfile(matlabroot, 'bin', 'win64', 'MATLAB.exe');
% (started through cmd, so that what the build prints has somewhere to go:
% with nowhere to write, the first warning ends the build)
% (it starts in tempdir itself: a layer-4 action makes no folder, and a
% relative write made from the start folder lands there, not in the repo or
% the caller's folder; "run" moves to the script's own folder while the script
% runs. The canonical name has no separator at its end, which before a closing
% quote would spoil the command line)
startFolder = char(java.io.File(tempdir).getCanonicalPath());
commandText = sprintf('/c ""%s" -nosplash -sd "%s" -batch "%s" -logfile "%s" > NUL 2>&1"', exe, startFolder, statement, logFile);
startInfo = System.Diagnostics.ProcessStartInfo('cmd.exe', commandText);
startInfo.UseShellExecute = false;
startInfo.CreateNoWindow = true;
process = System.Diagnostics.Process.Start(startInfo);
cleanupProcess = onCleanup(@() fcn_INTERNAL_endProcess(process));
started('Process') = process; %#ok<NASGU>
runClock = tic;
while ~process.HasExited
    if toc(runClock) > maxSeconds
        fcn_INTERNAL_endProcess(process);
        error('CarMesh3D:buildTimeOut', 'The build did not end within %.0f s: the MATLAB started for it was stopped.', maxSeconds);
    end
    pause(1);
end
process.WaitForExit(30000);
if process.ExitCode ~= 0
    failText = 'see buildLog.txt in the working copy';
    if isfile(logFile)
        lines = splitlines(fileread(logFile));
        row = find(startsWith(strtrim(lines), 'Error'), 1);
        if ~isempty(row)
            failText = strtrim(strjoin(lines(row:min(end, row + 1)), ' '));
        end
    end
    error('CarMesh3D:buildFailed', 'The build MATLAB ended with an error: %s', failText);
end
end % Ends fcn_INTERNAL_runScript
