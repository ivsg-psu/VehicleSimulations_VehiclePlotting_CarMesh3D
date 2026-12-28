function [state, info] = fcn_CarMesh3D_actionCommit(workingFolder, libraryFolder, options)
% fcn_CarMesh3D_actionCommit
% The action "save to the library" (commit: row TR11 of the transitions
% table, Documents/Documentation_CarMesh3D_processStructure.md, section
% 6.9; decision D014; rulings RL7, RL24, RL34, RL58, RL61, RL62 and RL68
% of its section 11.9): the library's copy of a vehicle is made equal to
% its working copy, and a fresh working copy is made from the library as
% committed. It is the ONE action that writes to the library (row FT04).
% It is an action of layer 4: it checks first that it is allowed, writes
% only through the writers of layer 1, leaves a journal line, and checks
% its row's promises at the end. It opens no window and asks the person
% nothing: the question "commit these files?" is the window's.
%
% WHETHER IT IS ALLOWED is asked on the working copy's state:
%   - all six gates are passed or implied (decision D014, Q150 A);
%   - the folder is a working copy;
%   - the library is KNOWN not to have changed since the working copy
%     was made: the copy's start record holds the library's whole-folder
%     fingerprint, and it equals the library's now. Changed, or not
%     known, is refused (rulings RL7, RL24, RL34): a commit never writes
%     older files over newer ones.
%
% WHAT IT DOES, in this order:
%   1. The journal (ruling RL62): the working copy's journal lines are
%      carried into the LIBRARY's journal FIRST. The journal is outside the
%      folder's fingerprint, so the library does not read as changed. If
%      they cannot be carried (a journal cannot be read or written),
%      info.Broken says so and the action STOPS with nothing else touched
%      (ruling RL71): the library's files and the working copy are as they
%      were, and the same commit can be tried again.
%   2. The sync (fcn_CarMesh3D_recordFolder, 'sync', with cache\ carried
%      too): the library's files a commit carries are made equal to the
%      working copy's. A file removed in the working copy is moved aside
%      inside the library by layer 1, never removed. The start record
%      never goes to the library (decision D023: layer 1's list).
%   3. The check: the library's whole-folder fingerprint must now equal
%      the working copy's as it was at the start. If it does not, the
%      action STOPS: the working copy is left as it is, so that nothing
%      is lost, and info.Broken says so. When it does, the commit's own
%      journal line is added in the library.
%   4. The working copy goes to the Recycle Bin
%      (fcn_CarMesh3D_recordFolder, 'recycle'). If the bin refuses, the
%      folder is left where it is, and the action stops and says so.
%   5. A fresh working copy is made BY CALLING
%      fcn_CarMesh3D_actionMakeWorkingCopy (ruling RL61), so that its
%      start record is the library as committed.
% IF ANY STEP AFTER THE SYNC FAILS, THE LIBRARY IS ALREADY COMMITTED.
% Nothing is undone: info.Refused and info.Broken say exactly what state
% things were left in, and info.Steps lists what was done.
%
% THE STAGE-1 CACHE TRAVELS WITH THE COMMIT (ruling RL68). A stage-1
% cache cannot be made again alone before the pipeline moves out of the
% vehicles' scripts (ruling RL67), so it must not be left behind: the
% sync carries cache\ to the library, and a new working copy takes it
% from there.
%
% WHERE THIS DIFFERS FROM TODAY'S WINDOW (fcn_CarMesh3D_main,
% commitWork), each on purpose:
%   1. THE COMMIT DOES NOT BUILD FIRST. Today, with the build out of
%      date, the window builds and then commits. Here a build that is
%      out of date leaves gate 3 not implied, and the commit is refused
%      (row TR11, decision D014): the person builds, then commits.
%   2. THE GATES. Today any changed file can be committed, with no gate
%      passed and no approval. Here all six gates must be passed or
%      implied.
%   3. THE LIBRARY MUST BE KNOWN UNCHANGED since the copy was made (see
%      above). Today nothing is compared, and newer library files can be
%      written over.
%   4. cache\ IS CARRIED (ruling RL68). Today's window does not copy
%      cache\ at a commit, so the library keeps the stage-1 cache of an
%      older build, which no longer matches the committed flips and
%      labels (design file, DF16) and which nothing can make again.
%   5. A file removed in the working copy is taken out of the library's
%      listing too (moved aside by layer 1). Today only changed and new
%      files are copied; a removed file stays in the library.
%   6. The start record is never copied to the library. Today's window
%      would copy it (contract point CG27).
%   7. The watched files are compared by what they hold, the others by
%      their bytes (layer 1). Today every file is compared by bytes.
%   8. The journal's line: 'committed', with the library's whole-folder
%      fingerprint before and after. Today's line lists the file names.
%   9. Today a failed copy of one file stops the window with an error,
%      part-way. Here it is reported, and the working copy is kept.
%
% FORMAT:
%
%       [state, info] = fcn_CarMesh3D_actionCommit(workingFolder, libraryFolder, (Who=name), (FlagDryRun=false), (FigNum=figNum))
%
% INPUTS:
%
%      workingFolder: the vehicle's working copy.
%
%      libraryFolder: the vehicle's folder in the library.
%
%      Both folders are given by position; neither has a default (ruling
%      RL73: no default folder is safer).
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Who: who does it, for the journal and the records. Default: the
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
%      When it stopped part-way: the state of the folder that then stands
%      for the vehicle (info.FolderAfter).
%
%      info: as fcn_CarMesh3D_actionEnd completes it (FlagDone, Refused,
%      Broken, NotChecked, FilesWritten, JournalLinesAdded, StateBefore,
%      Seconds, FlagDryRun, FlagAllowed, Reason, RowID, FolderAfter,
%      JournalFolder, ...), and:
%           LibraryFolder, WorkingFolder: the two folders, canonical
%           Steps: what was done, in order, as sentences
%           FlagLibraryCommitted: true once the sync was made (from then
%               on nothing is undone)
%           FlagLibraryEqualsWorkingCopy: true when the check of step 3
%               held
%           LibraryFingerprintBefore, LibraryFingerprintAfter: the
%               library's whole-folder fingerprint before and after
%           FlagJournalWritten: the commit's own line was added
%           FlagJournalCarried: true when the working copy's journal lines
%               are all in the library's journal (step 1)
%           JournalLinesNotCarried: how many lines of the working copy's
%               journal were not carried (0 when carried)
%           CarriedLines: the lines carried, as a table
%           Sync, Recycle: what fcn_CarMesh3D_recordFolder reported
%           MakeWorkingCopy: the info of the fresh copy's making
%           DryRun: for a dry run: FlagAllowed, Reason, Steps and Folder
%               (fcn_CarMesh3D_recordFolder's own dry-run listing of the
%               sync)
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_actionBegin, fcn_CarMesh3D_actionEnd,
%      fcn_CarMesh3D_actionMakeWorkingCopy, fcn_CarMesh3D_recordFolder,
%      fcn_CarMesh3D_recordFolderFingerprint, fcn_CarMesh3D_recordJournal,
%      fcn_CarMesh3D_recordRestedOn
%
% EXAMPLES:
%
%       [state, info] = fcn_CarMesh3D_actionCommit(workingFolder, libraryFolder, Who='SBB');
%       if ~info.FlagDone, disp(info.Refused); disp(info.Broken'); end
%
%       See the script: script_test_fcn_CarMesh3D_actionCommit.m
%       for a full test suite.
%
% This function was written on 2026_12_28 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_actionCommit
%   % * First write (drafted with Claude): layer 4 of the process design,
%   %   % row TR11, decision D014, rulings RL7, RL24, RL34, RL58, RL61,
%   %   % RL62 (its journal line) and RL68
%   % * Ruling RL62 built: the working copy's journal lines are carried
%   %   % to the library (ruling RL71)
%   % * A journal that cannot be carried stops the action before the
%   %   % working copy is recycled (ruling RL71)
%   % * The journal is carried BEFORE the sync, so that a failed carry
%   %   % leaves everything else untouched and the commit can be retried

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
% The two folders and Who are checked in every mode: this action writes
% to the library.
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

% EDIT HERE: this action's key in the transitions table, what the sync
% carries besides the files of a commit (ruling RL68), and the journal's
% words
actionKey = 'commit';
carryToo = {'cache'};
journalAction = 'committed';
% End of EDIT HERE

% BEGIN: the facts, the state, and whether it is allowed (on the working copy)
context = fcn_CarMesh3D_actionBegin(char(workingFolder), actionKey, LibraryFolder=char(libraryFolder), FigNum=-1);
workingFolder = context.Folder;
libraryFolder = context.LibraryFolder;
workingBefore = context.Before.Working;
libraryBefore = context.Before.Library;
info = struct();
info.FlagDryRun = flagDryRun;
info.LibraryFolder = libraryFolder;
info.WorkingFolder = workingFolder;
info.Steps = cell(1, 0);
info.FlagLibraryCommitted = false;
info.FlagLibraryEqualsWorkingCopy = false;
info.LibraryFingerprintBefore = libraryBefore.FolderFingerprint;
info.LibraryFingerprintAfter = '';
info.FlagJournalWritten = false;
info.FlagJournalCarried = false;
info.JournalLinesNotCarried = 0;
info.Sync = [];
info.Recycle = [];
info.MakeWorkingCopy = [];
info.DryRun = [];
info.Refused = '';
info.Broken = cell(1, 0);
info.FilesWritten = cell(1, 0);
info.FolderAfter = workingFolder;
% (the commit's one journal line is the library's: ruling RL62; the lines
% carried there are handed to actionEnd, which allows them)
info.JournalFolder = libraryFolder;
info.JournalAction = journalAction;
info.CarriedLines = [];

if flagDryRun
    info.DryRun = struct('FlagAllowed', context.FlagAllowed, 'Reason', context.Reason, 'Steps', {cell(1, 0)}, 'Folder', []);
    if context.FlagAllowed
        info.DryRun.Steps = {'carry the working copy''s journal lines into the library''s journal', ...
            sprintf('make the files of %s equal to those of %s (the files a commit carries, and cache\\)', libraryFolder, workingFolder), ...
            'check that the library''s whole-folder fingerprint equals the working copy''s', ...
            'add the commit''s journal line in the library', ...
            sprintf('send %s to the Recycle Bin', workingFolder), ...
            sprintf('make a fresh working copy of %s at %s (fcn_CarMesh3D_actionMakeWorkingCopy)', libraryFolder, workingFolder)};
        [info.DryRun.Folder, problem] = fcn_INTERNAL_recordFolder('sync', workingFolder, 'Target', libraryFolder, 'CarryToo', carryToo, 'Who', who, 'FlagDryRun', true);
        if ~isempty(problem)
            info.DryRun.Steps{end+1} = sprintf('(the sync''s own dry run could not be made: %s)', problem);
        end
    end
elseif context.FlagAllowed
    % (the check of step 3 needs the working copy's whole-folder
    % fingerprint; without it nothing is written)
    if ~(workingBefore.Exists && workingBefore.FlagComplete)
        info.Refused = sprintf(['Stopped before anything was written: the working copy''s whole-folder fingerprint is not complete ' ...
            '(could not be read: %s), so the library could not be shown equal to it afterwards.'], strjoin(workingBefore.Unreadable, ', '));
    end

    % 1. The journal: the working copy's lines carried to the library
    % (RL62), before anything else is written. A failed carry stops the
    % action with everything else untouched (RL71)
    if isempty(info.Refused)
        [~, carryInfo] = fcn_CarMesh3D_recordJournal(libraryFolder, CarryFrom=workingFolder, FigNum=-1);
        info.CarriedLines = carryInfo.CarriedLines;
        % (carried: both journals read, and every line of the working
        % copy's is now in the library's)
        flagCarried = carryInfo.Readable && carryInfo.SourceReadable;
        if flagCarried
            workingLines = fcn_CarMesh3D_recordJournal(workingFolder, FigNum=-1);
            libraryLines = fcn_CarMesh3D_recordJournal(libraryFolder, FigNum=-1);
            flagCarried = all(ismember(workingLines, libraryLines));
        end
        info.FlagJournalCarried = flagCarried;
        if ~flagCarried
            info.JournalLinesNotCarried = workingBefore.JournalLines;
            if isnan(info.JournalLinesNotCarried)
                info.JournalLinesNotCarried = 0;
            end
            info.Broken{end+1} = ['Ruling RL62 promises that the working copy''s journal is carried to the library: it could not be ' ...
                '(a journal cannot be read or written).'];
            info.Refused = sprintf(['Stopped: the working copy''s journal could not be carried into the library''s journal. The library ' ...
                'was not committed, and the working copy was kept, at %s. Try the commit again when both journals can be read and written.'], ...
                workingFolder);
        end
    end

    % 2. The sync: the library's carried files made equal to the working copy's
    if isempty(info.Refused)
        [info.Sync, problem] = fcn_INTERNAL_recordFolder('sync', workingFolder, 'Target', libraryFolder, 'CarryToo', carryToo, 'Who', who);
        info.FilesWritten = [info.FilesWritten, fcn_INTERNAL_names(info.Sync, 'FilesCopied')];
        if ~isempty(problem)
            info.Refused = sprintf(['The sync to the library was not made, or not finished: %s The working copy is left as it is. ' ...
                'The library may hold some of the working copy''s files: compare the two before trying again.'], problem);
        else
            info.FlagLibraryCommitted = true;
            info.Steps{end+1} = sprintf('made the files of %s equal to those of %s (cache\\ too)', libraryFolder, workingFolder);
        end
    end

    % 3. The check: the library equals the working copy
    if isempty(info.Refused)
        [libraryNow, libraryNowInfo] = fcn_CarMesh3D_recordFolderFingerprint(libraryFolder, FigNum=-1);
        info.LibraryFingerprintAfter = char(libraryNow.Fingerprint);
        info.FlagLibraryEqualsWorkingCopy = logical(libraryNowInfo.FlagComplete) && ~isempty(info.LibraryFingerprintAfter) ...
            && strcmp(info.LibraryFingerprintAfter, workingBefore.FolderFingerprint);
        if info.FlagLibraryEqualsWorkingCopy
            info.Steps{end+1} = 'checked: the library''s whole-folder fingerprint equals the working copy''s';
        else
            info.Broken{end+1} = ['Row TR11 promises that the library copy equals the working copy: after the sync the library''s whole-folder ' ...
                'fingerprint is not the working copy''s (or could not be worked out).'];
            info.Refused = ['The library was written to, and does not equal the working copy. The working copy is left as it is, so that ' ...
                'nothing is lost; no journal line was added and no fresh working copy was made.'];
        end
    end

    % (the commit's own journal line, in the library)
    if isempty(info.Refused)
        [~, journalInfo] = fcn_CarMesh3D_recordJournal(libraryFolder, Action=journalAction, ...
            File=sprintf('from the working copy, %d file(s)', numel(workingBefore.Files)), ...
            Before=info.LibraryFingerprintBefore, After=info.LibraryFingerprintAfter, Who=who, FigNum=-1);
        info.FlagJournalWritten = logical(journalInfo.FlagWritten);
        if journalInfo.FlagWritten
            info.Steps{end+1} = 'added the commit''s journal line in the library';
        end
    end

    % 4. The committed working copy, to the Recycle Bin
    if isempty(info.Refused)
        [info.Recycle, problem] = fcn_INTERNAL_recordFolder('recycle', workingFolder, 'Who', who);
        if ~isempty(problem)
            info.Refused = sprintf(['The library IS committed. The old working copy could not be sent to the Recycle Bin and is left where it is, ' ...
                'so no fresh working copy was made: its start record is still the library as it was BEFORE the commit (a next commit from it ' ...
                'will be refused: finding ON08). %s'], problem);
        else
            info.Steps{end+1} = sprintf('sent the committed working copy %s to the Recycle Bin', workingFolder);
            % (from here on the working copy is a new folder: its
            % library is what is left if no fresh one can be made)
            info.FolderAfter = libraryFolder;
        end
    end

    % 5. A fresh working copy, by the one action that makes them (RL61)
    if isempty(info.Refused)
        [~, info.MakeWorkingCopy] = fcn_CarMesh3D_actionMakeWorkingCopy(libraryFolder, workingFolder, Who=who, FigNum=-1);
        info.FilesWritten = [info.FilesWritten, info.MakeWorkingCopy.FilesWritten];
        info.FolderAfter = char(info.MakeWorkingCopy.FolderAfter);
        if info.MakeWorkingCopy.FlagDone
            info.Steps{end+1} = sprintf('made a fresh working copy at %s', workingFolder);
        else
            if isempty(info.MakeWorkingCopy.Refused)
                info.Steps{end+1} = sprintf('made a fresh working copy at %s, with broken promises (see info.Broken)', workingFolder);
            else
                info.Refused = sprintf('The library IS committed and the old working copy is in the Recycle Bin. A fresh working copy was not made (or not finished): %s', ...
                    info.MakeWorkingCopy.Refused);
            end
            info.Broken = [info.Broken, strcat({'While making the fresh working copy: '}, reshape(cellstr(info.MakeWorkingCopy.Broken), 1, []))];
        end
        % (the fresh copy must start from the library as committed)
        freshStart = [];
        if isstruct(info.MakeWorkingCopy) && isfield(info.MakeWorkingCopy, 'Records') && info.MakeWorkingCopy.Records.FlagStartWritten
            freshStart = fcn_CarMesh3D_recordRestedOn(workingFolder, 'start', FigNum=-1);
        end
        if ~(isstruct(freshStart) && isfield(freshStart.Fingerprints, 'Folder') && strcmp(freshStart.Fingerprints.Folder, info.LibraryFingerprintAfter))
            info.Broken{end+1} = 'Row TR11 promises a fresh working copy whose start record is the library as committed: the fresh copy has no such start record.';
        end
    end
end

% END: the state after, and the row's promises
[state, info] = fcn_CarMesh3D_actionEnd(context, info, FigNum=-1);

%% Any debugging?
% (nothing is drawn: the result, as text)
if flag_do_plots
    fprintf(1, 'Commit %s to %s: done %d, dry run %d, library committed %d. %s\n', workingFolder, libraryFolder, info.FlagDone, info.FlagDryRun, ...
        info.FlagLibraryCommitted, info.Refused);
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

%% fcn_INTERNAL_names
function names = fcn_INTERNAL_names(folderInfo, fieldName)
% A list of file names from the folder writer's answer, as a 1 x N cell
% array (1 x 0 when it has none)
names = cell(1, 0);
if isstruct(folderInfo) && isfield(folderInfo, fieldName) && ~isempty(folderInfo.(fieldName))
    names = reshape(cellstr(folderInfo.(fieldName)), 1, []);
end
end % Ends fcn_INTERNAL_names
