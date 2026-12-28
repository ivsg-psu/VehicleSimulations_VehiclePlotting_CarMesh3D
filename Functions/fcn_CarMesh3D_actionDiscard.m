function [state, info] = fcn_CarMesh3D_actionDiscard(workingFolder, libraryFolder, options)
% fcn_CarMesh3D_actionDiscard
% The action "discard the working copy" (row TR12 of the transitions
% table, Documents/Documentation_CarMesh3D_processStructure.md, section
% 6.9; rulings RL4, RL19, RL58 and RL59 of its section 11.9): the working
% copy goes to the Recycle Bin, with every change in it that was not
% committed, and the library's copy is then the vehicle. It is an action
% of layer 4: it checks first that it is allowed, writes only through
% layer 1 (fcn_CarMesh3D_recordFolder, 'recycle'), and checks its row's
% promises at the end. It opens no window and asks the person nothing:
% the question "are you sure?" is the window's (section 7).
%
% WHETHER IT IS ALLOWED is asked on the working copy's state: always, for
% a working copy (the flag isWorkingCopy), also one classed error
% (ruling RL4). A library folder, or a folder whose kind cannot be told,
% is refused.
%
% THE LIBRARY'S COPY IS NOT TOUCHED: fcn_CarMesh3D_actionEnd compares its
% whole-folder fingerprint before and after (the row's MustNotChange). No
% journal line is written (ruling RL6: the copy that would hold it is
% gone), and none may appear in the library's journal.
%
% NO FRESH WORKING COPY IS MADE: the row says the library's copy is then
% the vehicle. A caller that wants a fresh one calls
% fcn_CarMesh3D_actionMakeWorkingCopy afterwards.
%
% WHERE THIS DIFFERS FROM TODAY'S WINDOW (fcn_CarMesh3D_main, discardWork
% and fcn_INTERNAL_remove), each on purpose:
%   1. CODE NEVER REMOVES A FOLDER FOR GOOD (ruling RL59). Today, when
%      the Recycle Bin cannot take the folder (or the computer is not a
%      Windows one), the window removes it for good. Here the folder is
%      then LEFT WHERE IT IS, info.Refused says so, and the state
%      returned is the working copy's, still there.
%   2. Today the window makes a fresh working copy at once. Here none is
%      made (see above).
%   3. Today any folder the window holds as its working copy is removed.
%      Here the folder must be known to be a working copy, by the
%      evidence fcn_CarMesh3D_processGather reads.
%
% FORMAT:
%
%       [state, info] = fcn_CarMesh3D_actionDiscard(workingFolder, libraryFolder, (Who=name), (FlagDryRun=false), (FigNum=figNum))
%
% INPUTS:
%
%      workingFolder: the vehicle's working copy.
%
%      libraryFolder: the vehicle's folder in the library (it is only
%      read: its state is the state returned, and its fingerprint shows
%      that it did not change).
%
%      Both folders are given by position; neither has a default (ruling
%      RL73: no default folder is safer).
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
%      state: the state of the LIBRARY folder, now the vehicle. When the
%      action was refused, was a dry run, or the Recycle Bin refused: the
%      state of the working copy (before; or, when the bin refused, as it
%      still is).
%
%      info: as fcn_CarMesh3D_actionEnd completes it (FlagDone, Refused,
%      Broken, NotChecked, FilesWritten, JournalLinesAdded, StateBefore,
%      Seconds, FlagDryRun, FlagAllowed, Reason, RowID, FolderAfter,
%      JournalFolder, ...), and:
%           LibraryFolder, WorkingFolder: the two folders, canonical
%           Steps: what was done, in order, as sentences
%           Recycle: what fcn_CarMesh3D_recordFolder reported
%           DryRun: for a dry run: FlagAllowed, Reason, Steps and Folder
%               (fcn_CarMesh3D_recordFolder's own dry-run listing)
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_actionBegin, fcn_CarMesh3D_actionEnd,
%      fcn_CarMesh3D_recordFolder
%
% EXAMPLES:
%
%       [state, info] = fcn_CarMesh3D_actionDiscard(workingFolder, libraryFolder, Who='SBB');
%
%       See the script: script_test_fcn_CarMesh3D_actionDiscard.m
%       for a full test suite.
%
% This function was written on 2026_12_28 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_actionDiscard
%   % * First write (drafted with Claude): layer 4 of the process design,
%   %   % row TR12, rulings RL4, RL19, RL58 and RL59 of its section 11.9

% TO-DO:
%
% (none)

arguments
    workingFolder
    libraryFolder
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
% The two folders and Who are checked in every mode: this action removes
% a folder (to the Recycle Bin).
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
    end
end
flagDryRun = isscalar(options.FlagDryRun) && logical(options.FlagDryRun);

% Does the user want the result printed? (nothing is plotted)
flag_do_plots = 0;
if 0==flag_max_speed && ~isempty(options.FigNum)
    flag_do_plots = 1;
end

%% Main code starts here

% EDIT HERE: this action's key in the transitions table
actionKey = 'discard';
% End of EDIT HERE

% BEGIN: the facts, the state, and whether it is allowed (on the working copy)
context = fcn_CarMesh3D_actionBegin(char(workingFolder), actionKey, LibraryFolder=char(libraryFolder), FigNum=-1);
workingFolder = context.Folder;
libraryFolder = context.LibraryFolder;
info = struct();
info.FlagDryRun = flagDryRun;
info.LibraryFolder = libraryFolder;
info.WorkingFolder = workingFolder;
info.Steps = cell(1, 0);
info.Recycle = [];
info.DryRun = [];
info.Refused = '';
info.FilesWritten = cell(1, 0);
info.FolderAfter = workingFolder;
% (no journal line is written anywhere: the journal that is left to
% count is the library's)
info.JournalFolder = libraryFolder;

if flagDryRun
    info.DryRun = struct('FlagAllowed', context.FlagAllowed, 'Reason', context.Reason, 'Steps', {cell(1, 0)}, 'Folder', []);
    if context.FlagAllowed
        info.DryRun.Steps = {sprintf('send %s to the Recycle Bin (if the bin refuses, the folder stays where it is)', workingFolder)};
        [info.DryRun.Folder, problem] = fcn_INTERNAL_recordFolder('recycle', workingFolder, 'Who', who, 'FlagDryRun', true);
        if ~isempty(problem)
            info.DryRun.Steps{end+1} = sprintf('(the recycle''s own dry run could not be made: %s)', problem);
        end
    end
elseif context.FlagAllowed
    if isempty(libraryFolder)
        % (allowed asks only for a working copy; without the library's
        % copy there would be no vehicle left to return the state of)
        info.Refused = 'Stopped before anything was changed: the library''s copy of this vehicle is not known, so there would be no folder left to stand for the vehicle.';
    else
        [info.Recycle, problem] = fcn_INTERNAL_recordFolder('recycle', workingFolder, 'Who', who);
        if ~isempty(problem)
            info.Refused = sprintf('The working copy was not discarded, and is left where it is (code never removes a folder for good): %s', problem);
        else
            info.Steps{end+1} = sprintf('sent %s to the Recycle Bin', workingFolder);
            info.FolderAfter = libraryFolder;
        end
    end
end

% END: the state after, and the row's promises
[state, info] = fcn_CarMesh3D_actionEnd(context, info, FigNum=-1);

%% Any debugging?
% (nothing is drawn: the result, as text)
if flag_do_plots
    fprintf(1, 'Discard %s: done %d, dry run %d. %s\n', workingFolder, info.FlagDone, info.FlagDryRun, info.Refused);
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

%% fcn_INTERNAL_recordFolder
function [folderInfo, problem] = fcn_INTERNAL_recordFolder(operation, folder, varargin)
% One call of layer 1's folder writer, with its answer read the same way
% every time: problem is '' when the operation was done (or, for a dry
% run, listed), else why not, as a sentence. An error in the writer is a
% problem here, not a stop: the action must still say what state things
% were left in. (The same helper is in each of the four folder actions.)
folderInfo = [];
problem = '';
try
    [~, folderInfo] = fcn_CarMesh3D_recordFolder(operation, folder, varargin{:}, 'FigNum', -1);
catch folderError
    problem = sprintf('fcn_CarMesh3D_recordFolder (%s) stopped with an error: %s', operation, folderError.message);
    return;
end
flagDryRun = isstruct(folderInfo) && isfield(folderInfo, 'FlagDryRun') && isequal(logical(folderInfo.FlagDryRun), true);
if ~(isstruct(folderInfo) && isscalar(folderInfo) && isfield(folderInfo, 'FlagDone'))
    problem = sprintf('fcn_CarMesh3D_recordFolder (%s) did not say whether it was done.', operation);
elseif flagDryRun
    problem = '';
elseif ~isequal(logical(folderInfo.FlagDone), true)
    refused = '';
    if isfield(folderInfo, 'Refused')
        refused = char(folderInfo.Refused);
    end
    problem = sprintf('fcn_CarMesh3D_recordFolder (%s) did not do it. %s', operation, refused);
elseif isfield(folderInfo, 'FlagVerified') && ~isequal(logical(folderInfo.FlagVerified), true)
    problem = sprintf('fcn_CarMesh3D_recordFolder (%s) says it was done, but could not verify the result.', operation);
end
end % Ends fcn_INTERNAL_recordFolder
