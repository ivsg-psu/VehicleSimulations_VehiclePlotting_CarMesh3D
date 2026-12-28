function [state, info] = fcn_CarMesh3D_actionSetAside(workingFolder, libraryFolder, options)
% fcn_CarMesh3D_actionSetAside
% The action "set a working copy aside" (row TR14 of the transitions
% table, Documents/Documentation_CarMesh3D_processStructure.md, section
% 6.9; rulings RL4, RL30, RL58 and RL61 of its section 11.9): the working
% copy is renamed, with every file inside it left as it is, and a fresh
% working copy is made from the library's copy. It is how unfinished work
% is kept out of the way without being thrown away, and the repair of
% "the library changed after this copy was made" (finding ON08). It is an
% action of layer 4: it checks first that it is allowed, writes only
% through layer 1, and checks its row's promises at the end. It opens no
% window and asks the person nothing.
%
% WHETHER IT IS ALLOWED is asked on the working copy's state: a working
% copy with changes exists (the flags isWorkingCopy and
% workingCopyWithChanges). A folder classed error may be set aside too
% (ruling RL4: no file inside it changes).
%
% WHAT IT DOES, in this order:
%   1. Renames the working copy to <ID>_setAside_<time>, beside it
%      (fcn_CarMesh3D_recordFolder, 'rename'). No file inside changes.
%      THE NAME IS A NAME, NOT A DECISION: the time in it is read from
%      the clock so that two set-aside copies get two names; no state is
%      ever worked out from it. Its form is the one
%      fcn_CarMesh3D_processGather knows a set-aside folder by
%      (<ID>_setAside_<anything>), with the time written as today's
%      window writes it, yyyy_MM_dd_HHmmss, so that old and new set-aside
%      folders sort together.
%   2. Makes a fresh working copy BY CALLING
%      fcn_CarMesh3D_actionMakeWorkingCopy (ruling RL61: not by code of
%      its own). That action's journal line, in the fresh copy, is the
%      one line row TR14 asks for (ruling RL30); nothing is written in
%      the set-aside folder.
% The fresh copy's start record must hold the library's whole-folder
% fingerprint as it was at the start: this is checked here, since
% fcn_CarMesh3D_actionEnd would take any new start record as "changed".
% If step 2 is refused or stops (the library's copy is classed error, a
% file of it cannot be read), the working copy IS set aside and there is
% no fresh one: info.Refused says exactly that, and the state returned is
% the library folder's.
%
% WHERE THIS DIFFERS FROM TODAY'S WINDOW (fcn_CarMesh3D_main, at opening:
% fcn_INTERNAL_setAside, then fcn_INTERNAL_makeWorkingCopy):
%   1. Today it is offered only when the window opens. Here it can be
%      asked at any time, when the row allows it.
%   2. The fresh copy differs as fcn_CarMesh3D_actionMakeWorkingCopy's
%      header says (no journal copied; the start record and the other
%      records written; a journal line).
%   3. Today a failed rename is an error. Here it is info.Refused, and
%      nothing was changed.
%
% FORMAT:
%
%       [state, info] = fcn_CarMesh3D_actionSetAside(workingFolder, libraryFolder, (Who=name), (FlagDryRun=false), (FigNum=figNum))
%
% INPUTS:
%
%      workingFolder: the vehicle's working copy.
%
%      libraryFolder: the vehicle's folder in the library (the fresh copy
%      is made from it).
%
%      Both folders are given by position; neither has a default (ruling
%      RL73: no default folder is safer).
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Who: who does it, for the records and the journal. Default: the
%      computer's user name.
%
%      FlagDryRun: true to ask only: nothing is written, and info.DryRun
%      says what would happen. Default false.
%
%      FigNum: if given (and not -1), the result is printed. Nothing is
%      plotted. -1 prints nothing (fast mode).
%
% OUTPUTS:
%
%      state: the state of the FRESH working copy. When the action was
%      refused, or was a dry run: the state before (the working copy's).
%      When the copy was set aside and no fresh one could be made: the
%      library folder's state.
%
%      info: as fcn_CarMesh3D_actionEnd completes it (FlagDone, Refused,
%      Broken, NotChecked, FilesWritten, JournalLinesAdded, StateBefore,
%      Seconds, FlagDryRun, FlagAllowed, Reason, RowID, FolderAfter,
%      JournalFolder, ...), and:
%           LibraryFolder, WorkingFolder: the two folders, canonical
%           SetAsideFolder: where the old working copy went ('' when it
%               was not set aside)
%           Steps: what was done, in order, as sentences
%           Rename: what fcn_CarMesh3D_recordFolder reported
%           MakeWorkingCopy: the info of the fresh copy's making
%           DryRun: for a dry run: FlagAllowed, Reason, Steps and Folder
%               (fcn_CarMesh3D_recordFolder's own dry-run listing)
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_actionBegin, fcn_CarMesh3D_actionEnd,
%      fcn_CarMesh3D_actionMakeWorkingCopy, fcn_CarMesh3D_recordFolder,
%      fcn_CarMesh3D_recordRestedOn
%
% EXAMPLES:
%
%       [state, info] = fcn_CarMesh3D_actionSetAside(workingFolder, libraryFolder, Who='SBB');
%       fprintf(1, 'The old copy is at %s\n', info.SetAsideFolder);
%
%       See the script: script_test_fcn_CarMesh3D_actionSetAside.m
%       for a full test suite.
%
% This function was written on 2026_12_28 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_actionSetAside
%   % * First write (drafted with Claude): layer 4 of the process design,
%   %   % row TR14, rulings RL4, RL30, RL58 and RL61 of its section 11.9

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
    end
end
flagDryRun = isscalar(options.FlagDryRun) && logical(options.FlagDryRun);

% Does the user want the result printed? (nothing is plotted)
flag_do_plots = 0;
if 0==flag_max_speed && ~isempty(options.FigNum)
    flag_do_plots = 1;
end

%% Main code starts here

% EDIT HERE: this action's key in the transitions table, and the form of
% a set-aside folder's name: the working copy's folder, this word, and
% the time in this format (the word is the one
% fcn_CarMesh3D_processGather knows a set-aside folder by; the time's
% format is today's window's)
actionKey = 'setAside';
setAsideWord = '_setAside_';
setAsideTimeFormat = 'yyyy_MM_dd_HHmmss';
% End of EDIT HERE

% BEGIN: the facts, the state, and whether it is allowed (on the working copy)
context = fcn_CarMesh3D_actionBegin(char(workingFolder), actionKey, LibraryFolder=char(libraryFolder), FigNum=-1);
workingFolder = context.Folder;
libraryFolder = context.LibraryFolder;
info = struct();
info.FlagDryRun = flagDryRun;
info.LibraryFolder = libraryFolder;
info.WorkingFolder = workingFolder;
info.SetAsideFolder = '';
info.Steps = cell(1, 0);
info.Rename = [];
info.MakeWorkingCopy = [];
info.DryRun = [];
info.Refused = '';
info.FilesWritten = cell(1, 0);
info.FolderAfter = workingFolder;
info.JournalFolder = workingFolder;
info.JournalAction = '';   % (the fresh copy's line, once one is made: RL30)
info.Broken = cell(1, 0);

% The set-aside folder's name (a name, from the clock; not a decision)
setAsideFolder = [workingFolder setAsideWord char(datetime('now', 'Format', setAsideTimeFormat))];

if flagDryRun
    info.DryRun = struct('FlagAllowed', context.FlagAllowed, 'Reason', context.Reason, 'Steps', {cell(1, 0)}, 'Folder', []);
    if context.FlagAllowed
        info.DryRun.Steps = {sprintf('rename %s to %s (the time in the name is the time of the real run)', workingFolder, setAsideFolder), ...
            sprintf('make a fresh working copy of %s at %s (fcn_CarMesh3D_actionMakeWorkingCopy)', libraryFolder, workingFolder)};
        [info.DryRun.Folder, problem] = fcn_INTERNAL_recordFolder('rename', workingFolder, 'Target', setAsideFolder, 'Who', who, 'FlagDryRun', true);
        if ~isempty(problem)
            info.DryRun.Steps{end+1} = sprintf('(the rename''s own dry run could not be made: %s)', problem);
        end
    end
elseif context.FlagAllowed
    % 1. The rename: no file inside changes
    [info.Rename, problem] = fcn_INTERNAL_recordFolder('rename', workingFolder, 'Target', setAsideFolder, 'Who', who);
    if ~isempty(problem)
        info.Refused = sprintf('The working copy was not set aside, and is where it was: %s', problem);
    else
        info.SetAsideFolder = setAsideFolder;
        info.Steps{end+1} = sprintf('renamed %s to %s', workingFolder, setAsideFolder);
        % (the journal that must gain the row's line is the FRESH copy's: it starts with no line)
        info.JournalLinesBefore = 0;

        % 2. A fresh working copy, by the one action that makes them (RL61)
        [~, info.MakeWorkingCopy] = fcn_CarMesh3D_actionMakeWorkingCopy(libraryFolder, workingFolder, Who=who, FigNum=-1);
        info.FilesWritten = [info.FilesWritten, info.MakeWorkingCopy.FilesWritten];
        info.JournalAction = info.MakeWorkingCopy.JournalAction;
        if info.MakeWorkingCopy.FlagDone
            info.Steps{end+1} = sprintf('made a fresh working copy at %s', workingFolder);
        else
            if isempty(info.MakeWorkingCopy.Refused)
                info.Steps{end+1} = sprintf('made a fresh working copy at %s, with broken promises (see info.Broken)', workingFolder);
            else
                info.Refused = sprintf('The working copy was set aside to %s, and a fresh working copy was not made (or not finished): %s', ...
                    setAsideFolder, info.MakeWorkingCopy.Refused);
            end
            info.Broken = [info.Broken, strcat({'While making the fresh working copy: '}, reshape(cellstr(info.MakeWorkingCopy.Broken), 1, []))];
        end
        % (the folder that now stands for the vehicle: the fresh copy
        % when one is there, else the library's copy)
        info.FolderAfter = char(info.MakeWorkingCopy.FolderAfter);
        % (the fresh copy must start from the library as it is: a new
        % start record alone does not show that)
        if isempty(info.Refused)
            freshStart = [];
            if info.MakeWorkingCopy.Records.FlagStartWritten
                freshStart = fcn_CarMesh3D_recordRestedOn(workingFolder, 'start', FigNum=-1);
            end
            if ~(isstruct(freshStart) && isfield(freshStart.Fingerprints, 'Folder') ...
                    && strcmp(freshStart.Fingerprints.Folder, context.Before.Library.FolderFingerprint))
                info.Broken{end+1} = 'Row TR14 promises a fresh working copy with its start record: the fresh copy has no start record of the library''s copy as it is.';
            end
        end
    end
end

% END: the state after, and the row's promises
[state, info] = fcn_CarMesh3D_actionEnd(context, info, FigNum=-1);

%% Any debugging?
% (nothing is drawn: the result, as text)
if flag_do_plots
    fprintf(1, 'Set aside %s: done %d, dry run %d, now at "%s". %s\n', workingFolder, info.FlagDone, info.FlagDryRun, info.SetAsideFolder, info.Refused);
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
