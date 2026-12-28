function [state, info] = fcn_CarMesh3D_actionMakeWorkingCopy(libraryFolder, workingFolder, options)
% fcn_CarMesh3D_actionMakeWorkingCopy
% The action "make a working copy" (row TR01 of the transitions table,
% Documents/Documentation_CarMesh3D_processStructure.md, section 6.9;
% rulings RL58 and RL61 of its section 11.9): a vehicle's folder in the
% library is copied to a new working copy, in which all later work is
% done, so that the library's copy is never half-edited. It is an action
% of layer 4: it checks first that it is allowed, writes only through the
% writers of layer 1, leaves a journal line, and checks its row's
% promises at the end. It opens no window and asks the person nothing.
%
% WHETHER IT IS ALLOWED is asked on the LIBRARY folder's state (the flags
% inLibrary and noWorkingCopy): the vehicle is in the library and has no
% working copy. For "no working copy" to be a fact, the folder that will
% hold the working copy (workingFolder's parent, such as Working\) must
% be there: a place that cannot be found is "not known", which is
% refused. No working copy is made from a folder classed error (ruling
% RL4).
%
% WHAT IT WRITES, in this order, all in the NEW folder (ruling RL61):
%   1. The copy: every file a commit carries, and the stage-1 cache
%      (fcn_CarMesh3D_recordFolder, 'copy', with cache\ carried too:
%      ruling RL68, a cache cannot be made again alone, so it travels).
%      The journal and the build log are not copied (layer 1's one list
%      of what a commit leaves out).
%   2. A start record (decision D023; fcn_CarMesh3D_recordRestedOn, kind
%      'start'): the library's six watched fingerprints and, as the field
%      Folder, the library's whole-folder fingerprint
%      (fcn_CarMesh3D_recordFolderFingerprint; ruling RL34). That
%      fingerprint must be complete: if a file of the library cannot be
%      read, the action stops BEFORE anything is written and says so.
%   3. A build record, when the copy has none and a built mesh exists
%      (decision D020; fcn_CarMesh3D_recordBuildInputs with the copy's
%      own five inputs). It assumes the mesh that was copied was built
%      from the inputs that were copied.
%   4. A rested-on record for the flips, when a flips file exists and has
%      no such record (rulings CG18, CG30): the covers' fingerprint
%      (fcn_CarMesh3D_meshLabelFingerprints on the 'labeled' form of
%      fcn_CarMesh3D_meshForm) and the flips file's own. ONLY WHEN THE
%      COVERS ARE KNOWN: the labeled mesh was made from the stage-1 cache
%      with nothing left out (ruling CG26). When they are not, no record
%      is written and info.Records.RestedOnWhy says why.
%   5. ONE journal line of its own, in the copy
%      (fcn_CarMesh3D_recordJournal). The writers of steps 2 to 4 each add
%      a line of their own besides (their contract): no write is without a
%      line. Row TR01's one line is the action's own (ruling RL70).
% THE LIBRARY FOLDER IS NOT CHANGED: fcn_CarMesh3D_actionEnd compares its
% whole-folder fingerprint before and after (the row's MustNotChange).
%
% WHERE THIS DIFFERS FROM TODAY'S WINDOW (fcn_CarMesh3D_main,
% fcn_INTERNAL_makeWorkingCopy), each on purpose:
%   1. Today the whole folder is copied, the journal and the build log
%      included. Here the journal and the build log stay behind: the
%      copy's journal starts empty.
%   2. Today nothing is recorded. Here the start record, and where they
%      are missing the build record and the flips' rested-on record, are
%      written.
%   3. Today the folder that holds the working copies is made when
%      missing. Here it must be there (see above).
%   4. Today a failed copy is an error. Here it is info.Refused.
%   5. Today the window makes a working copy without asking whether one
%      is allowed. Here a folder classed error, or one that already has a
%      working copy, is refused.
%
% FORMAT:
%
%       [state, info] = fcn_CarMesh3D_actionMakeWorkingCopy(libraryFolder, workingFolder, (Who=name), (FlagDryRun=false), (FigNum=figNum))
%
% INPUTS:
%
%      libraryFolder: the vehicle's folder in the library. Its name is
%      the vehicle's ID.
%
%      workingFolder: where the working copy is made: a folder of the
%      same name that is not there yet, in a folder that is.
%
%      Both folders are given by position; neither has a default (ruling
%      RL73: no default folder is safer).
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Who: who does it, for the records and the journal. Default: the
%      computer's user name (layer 1's default). The build record's own
%      journal line always carries the computer's user name:
%      fcn_CarMesh3D_recordBuildInputs has no Who.
%
%      FlagDryRun: true to ask only: fcn_CarMesh3D_actionBegin runs,
%      nothing is written, and info.DryRun says what would happen.
%      Default false.
%
%      FigNum: if given (and not -1), the result is printed. Nothing is
%      plotted. -1 prints nothing (fast mode).
%
% OUTPUTS:
%
%      state: the state of the NEW working copy. When the action was
%      refused, or was a dry run: the state before (the library
%      folder's).
%
%      info: as fcn_CarMesh3D_actionEnd completes it (FlagDone, Refused,
%      Broken, NotChecked, FilesWritten, JournalLinesAdded, StateBefore,
%      Seconds, FlagDryRun, FlagAllowed, Reason, RowID, FolderAfter,
%      JournalFolder, ...), and:
%           LibraryFolder, WorkingFolder: the two folders, canonical
%           Steps: what was done, in order, as sentences
%           Copy: what fcn_CarMesh3D_recordFolder reported for the copy
%           Records: FlagStartWritten; FlagBuildRecordWritten and
%               BuildRecordWhy; FlagRestedOnWritten and RestedOnWhy;
%               FlagJournalWritten (this action's own line)
%           DryRun: for a dry run: FlagAllowed, Reason, Steps (what would
%               be done) and Folder (fcn_CarMesh3D_recordFolder's own
%               dry-run listing)
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_actionBegin, fcn_CarMesh3D_actionEnd,
%      fcn_CarMesh3D_recordFolder, fcn_CarMesh3D_recordRestedOn,
%      fcn_CarMesh3D_recordBuildInputs, fcn_CarMesh3D_recordFingerprints,
%      fcn_CarMesh3D_recordFiles, fcn_CarMesh3D_recordJournal,
%      fcn_CarMesh3D_meshForm, fcn_CarMesh3D_meshLabelFingerprints
%
% EXAMPLES:
%
%       [state, info] = fcn_CarMesh3D_actionMakeWorkingCopy(libraryFolder, workingFolder, Who='SBB');
%
%       See the script: script_test_fcn_CarMesh3D_actionMakeWorkingCopy.m
%       for a full test suite.
%
% This function was written on 2026_12_28 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_actionMakeWorkingCopy
%   % * First write (drafted with Claude): layer 4 of the process design,
%   %   % row TR01, rulings RL58, RL61 and RL68 of its section 11.9

% TO-DO:
%
% (none)

arguments
    libraryFolder
    workingFolder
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
for name = {libraryFolder, workingFolder}
    if ~((ischar(name{1}) && isrow(name{1})) || (isstring(name{1}) && isscalar(name{1}))) || strlength(string(name{1})) == 0
        error('CarMesh3D:badInput', 'libraryFolder and workingFolder must each be the name of a folder (text).');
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

% EDIT HERE: this action's key in the transitions table, what the copy
% carries besides the files of a commit, and the journal's words
actionKey = 'makeWorkingCopy';
carryToo = {'cache'};
journalAction = 'working copy made';
journalFile = 'from the library''s copy';
% End of EDIT HERE

% BEGIN: the facts, the state, and whether it is allowed (on the library folder)
context = fcn_CarMesh3D_actionBegin(char(libraryFolder), actionKey, WorkingFolder=char(workingFolder), FigNum=-1);
libraryFolder = context.LibraryFolder;
workingFolder = context.WorkingFolder;
info = struct();
info.FlagDryRun = flagDryRun;
info.LibraryFolder = libraryFolder;
info.WorkingFolder = workingFolder;
info.Steps = cell(1, 0);
info.Copy = [];
info.Records = struct('FlagStartWritten', false, 'FlagBuildRecordWritten', false, 'BuildRecordWhy', '', ...
    'FlagRestedOnWritten', false, 'RestedOnWhy', '', 'FlagJournalWritten', false);
info.DryRun = [];
info.Refused = '';
info.FilesWritten = cell(1, 0);
info.FolderAfter = libraryFolder;     % (until the copy is there)
info.JournalFolder = workingFolder;
info.JournalAction = journalAction;   % (the action's own line, for actionEnd)

libraryBefore = context.Before.Library;
if flagDryRun
    info.DryRun = struct('FlagAllowed', context.FlagAllowed, 'Reason', context.Reason, 'Steps', {cell(1, 0)}, 'Folder', []);
    if context.FlagAllowed
        info.DryRun.Steps = {sprintf('copy %s to %s (the files a commit carries, and cache\\)', libraryFolder, workingFolder), ...
            'write the start record in the copy', 'write a build record in the copy if it has none and a built mesh exists', ...
            'write the flips'' rested-on record in the copy if flips exist with none and the covers are known', ...
            'add one journal line in the copy'};
        [info.DryRun.Folder, problem] = fcn_INTERNAL_recordFolder('copy', libraryFolder, 'Target', workingFolder, 'CarryToo', carryToo, 'Who', who, 'FlagDryRun', true);
        if ~isempty(problem)
            info.DryRun.Steps{end+1} = sprintf('(the copy''s own dry run could not be made: %s)', problem);
        end
    end
elseif context.FlagAllowed
    % WRITE, through layer 1 only
    if ~(libraryBefore.Exists && libraryBefore.FlagComplete)
        % (nothing is written: a start record without the whole-folder
        % fingerprint could never show the library unchanged: RL34)
        info.Refused = sprintf(['Stopped before anything was written: the library folder''s whole-folder fingerprint is not complete ' ...
            '(could not be read: %s), so the start record could not say what this copy starts from.'], strjoin(libraryBefore.Unreadable, ', '));
    end

    % 1. The copy
    if isempty(info.Refused)
        [info.Copy, problem] = fcn_INTERNAL_recordFolder('copy', libraryFolder, 'Target', workingFolder, 'CarryToo', carryToo, 'Who', who);
        if ~isempty(problem)
            info.Refused = sprintf('The copy was not made (or not finished): %s Look at %s before trying again: nothing there is removed by code.', problem, workingFolder);
        else
            info.Steps{end+1} = sprintf('copied %s to %s', libraryFolder, workingFolder);
            info.FilesWritten = [info.FilesWritten, fcn_INTERNAL_names(info.Copy, 'FilesCopied')];
            info.FolderAfter = workingFolder;
        end
    end

    % 2. The start record: what the library held when the copy was made
    if isempty(info.Refused)
        startFingerprints = libraryBefore.Fingerprints;
        startFingerprints.Folder = libraryBefore.FolderFingerprint;
        [~, startInfo] = fcn_CarMesh3D_recordRestedOn(workingFolder, 'start', Fingerprints=startFingerprints, Who=who, FigNum=-1);
        info.Records.FlagStartWritten = logical(startInfo.FlagWritten);
        if startInfo.FlagWritten
            info.Steps{end+1} = 'wrote the start record';
            info.FilesWritten{end+1} = startInfo.File;
        else
            info.Refused = sprintf(['The copy was made at %s and is left there, but its start record could not be written, so the copy cannot be ' ...
                'committed as it is (finding ON11). %s'], workingFolder, startInfo.Refused);
        end
    end

    % 3. The build record, when the copy has none and a built mesh exists (D020)
    if isempty(info.Refused)
        copyFiles = fcn_CarMesh3D_recordFiles(workingFolder, FigNum=-1);
        copyFingerprints = fcn_CarMesh3D_recordFingerprints(workingFolder, FigNum=-1);
        if copyFiles.Exists.BuildRecord
            info.Records.BuildRecordWhy = 'the copy already has a build record (copied from the library): it is kept as it is';
        elseif ~(copyFiles.Exists.Mesh && ~isempty(copyFingerprints.Mesh))
            info.Records.BuildRecordWhy = 'there is no built mesh (or it could not be read), so there is no build to record';
        else
            [~, buildInfo] = fcn_CarMesh3D_recordBuildInputs(workingFolder, Inputs=copyFingerprints, FigNum=-1);
            info.Records.FlagBuildRecordWritten = logical(buildInfo.FlagWritten);
            if buildInfo.FlagWritten
                info.Steps{end+1} = 'wrote the build record from the copy''s own five inputs (D020)';
                info.FilesWritten{end+1} = fullfile(workingFolder, 'checks', sprintf('buildInputs_%s.mat', libraryBefore.ID));
            else
                info.Records.BuildRecordWhy = 'fcn_CarMesh3D_recordBuildInputs did not write it';
            end
        end

        % 4. What the flips were saved against, when flips exist with no record (CG18, CG30)
        [~, restedInfo] = fcn_CarMesh3D_recordRestedOn(workingFolder, 'flips', FigNum=-1);
        if ~copyFiles.Exists.FaceFlips
            info.Records.RestedOnWhy = 'there is no flips file, so there is nothing to record';
        elseif restedInfo.Exists
            info.Records.RestedOnWhy = 'the copy already has a rested-on record for the flips (copied from the library): it is kept as it is';
        elseif isempty(copyFingerprints.Flips)
            info.Records.RestedOnWhy = 'the flips file could not be read, so its own fingerprint is not known';
        else
            [coversFingerprint, whyNot] = fcn_INTERNAL_covers(workingFolder);
            if isempty(coversFingerprint)
                info.Records.RestedOnWhy = sprintf('the covers are not known, so no record is written: %s', whyNot);
            else
                [~, restedInfo] = fcn_CarMesh3D_recordRestedOn(workingFolder, 'flips', ...
                    Fingerprints=struct('Covers', coversFingerprint, 'Flips', copyFingerprints.Flips), Who=who, FigNum=-1);
                info.Records.FlagRestedOnWritten = logical(restedInfo.FlagWritten);
                if restedInfo.FlagWritten
                    info.Steps{end+1} = 'wrote the flips'' rested-on record (the covers'' fingerprint and the flips'' own)';
                    info.FilesWritten{end+1} = restedInfo.File;
                else
                    info.Records.RestedOnWhy = sprintf('fcn_CarMesh3D_recordRestedOn did not write it: %s', restedInfo.Refused);
                end
            end
        end

        % 5. This action's one journal line, in the copy
        [~, journalInfo] = fcn_CarMesh3D_recordJournal(workingFolder, Action=journalAction, File=journalFile, ...
            Before='', After=libraryBefore.FolderFingerprint, Who=who, FigNum=-1);
        info.Records.FlagJournalWritten = logical(journalInfo.FlagWritten);
        if journalInfo.FlagWritten
            info.Steps{end+1} = 'added this action''s journal line in the copy';
        end
    end
end

% END: the state after, and the row's promises
[state, info] = fcn_CarMesh3D_actionEnd(context, info, FigNum=-1);

%% Any debugging?
% (nothing is drawn: the result, as text)
if flag_do_plots
    fprintf(1, 'Make a working copy of %s at %s: done %d, dry run %d. %s\n', libraryFolder, workingFolder, info.FlagDone, info.FlagDryRun, info.Refused);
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
% were left in.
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

%% fcn_INTERNAL_covers
function [coversFingerprint, whyNot] = fcn_INTERNAL_covers(folder)
% The covers' fingerprint of a folder's labels (rule R9), ONLY when it is
% known: the 'labeled' form was made from the stage-1 cache with nothing
% left out (ruling CG26). '' and the reason otherwise.
coversFingerprint = '';
whyNot = '';
try
    [labeledMesh, source] = fcn_CarMesh3D_meshForm(folder, 'labeled', FigNum=-1);
catch formError
    whyNot = sprintf('fcn_CarMesh3D_meshForm stopped with an error: %s', formError.message);
    return;
end
if isempty(labeledMesh)
    whyNot = strtrim(['there is no labeled mesh. ' char(source.Reason)]);
elseif ~strcmp(source.Base, 'stage1') || ~isequal(logical(source.FlagFallback), false)
    whyNot = strtrim(['the labeled mesh was not made from the stage-1 cache with nothing left out. ' char(source.Reason)]);
else
    try
        labelFingerprints = fcn_CarMesh3D_meshLabelFingerprints(labeledMesh, FigNum=-1);
        coversFingerprint = char(labelFingerprints.Covers);
    catch labelError
        whyNot = sprintf('fcn_CarMesh3D_meshLabelFingerprints stopped with an error: %s', labelError.message);
    end
end
end % Ends fcn_INTERNAL_covers
