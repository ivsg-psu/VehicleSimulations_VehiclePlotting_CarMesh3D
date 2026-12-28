function [result, info] = fcn_CarMesh3D_recordFolder(operation, folder, options)
% fcn_CarMesh3D_recordFolder
% The ONE function that copies, renames or recycles a vehicle's WHOLE
% folder. THIS FUNCTION NEVER REMOVES A FILE, OR A FOLDER THAT HOLDS
% ANYTHING, FOR GOOD, IN ANY OPERATION: a file a commit takes out is moved
% aside inside the target folder, and a discarded folder's files go to
% the computer's Recycle Bin; when that cannot be done the folder is left
% where it is and info.Refused says so.
%
% This is a layer-1 function ("the vehicle record") of the process design
% (Documents/Documentation_CarMesh3D_processStructure.md, section 11.9,
% rulings RL59 and RL68): it opens no window and reads no preference. It
% uses no file time for any decision. It writes NO journal line: the
% action that calls it does (ruling RL58).
%
% WHICH FILES A FOLDER'S COPY HOLDS is not decided here: the listing and
% the list of what a commit leaves out are
% fcn_CarMesh3D_recordFolderFingerprint's, which this function calls
% (directly, and through fcn_CarMesh3D_recordFolderCompare). This file
% holds no list of files.
%
% THE FOUR OPERATIONS:
%
%   'copy'    makes Target a copy of the folder's commit-carried files.
%       Target must not exist, or be an empty folder; its parent must
%       exist; a Target that holds anything is refused (never merged
%       into). Afterwards it is verified: Target's folder fingerprint
%       (fcn_CarMesh3D_recordFolderFingerprint) equals the folder's and
%       is complete. If not, info.Refused says so and what was copied is
%       LEFT IN PLACE for the caller to see. Folders that hold no carried
%       file are not made in the copy.
%
%   'sync'    makes Target's commit-carried files equal the folder's,
%       for a commit: the files fcn_CarMesh3D_recordFolderCompare(folder,
%       Target) lists as Changed or OnlyInFolder are copied over. A file
%       that is only in Target (it was removed in the folder) is NOT
%       deleted: it is moved into Target\removedAtCommit\<time>\ under
%       its own path (the folder's name is in the EDIT HERE block, and
%       must be on the shared list of what is left out: this is checked
%       before anything is written). Files of Target that the list
%       leaves out are never touched. A watched file whose VALUES are the
%       same (saved again) is not copied: Target keeps its own. Verified
%       afterwards as for 'copy'.
%
%   'rename'  renames the folder to Target (for setting a copy aside):
%       the same parent folder, Target's name beginning with the
%       folder's name, Target not there yet.
%
%   'recycle' sends the folder to the Recycle Bin. HOW, AND WHY THIS WAY:
%       MATLAB's own help says the recycle state is for "files you remove
%       using the delete function"; the help of rmdir does not mention
%       the bin (read 2026-12-28, R2025b). So this function does NOT
%       trust rmdir(folder, 's') to honour it. With the recycle state
%       set to 'on' for this one call (and put back in onCleanup), each
%       FILE is removed with delete, which sends it to the bin; then the
%       folders, now empty, are removed with rmdir WITHOUT 's', which
%       cannot remove a folder that holds anything. If a file cannot be
%       sent to the bin, the operation stops there: the folder and
%       everything not yet sent are left where they are, and
%       info.Refused says how many files went and which one did not.
%       (Windows puts each file back in its old place from the bin; the
%       bin holds the files one by one, not the folder as one item.)
%
% CarryToo (rulings RL59, RL68): the shared list leaves the folder cache\
% out, and a working copy needs the stage-1 cache to be usable, as the
% library does after a commit. CarryToo names left-out FOLDERS to carry
% as well, for 'copy' and for 'sync'. WHO PASSES IT: the actions that
% make a working copy and that commit (fcn_CarMesh3D_actionMakeWorkingCopy,
% fcn_CarMesh3D_actionCommit) pass CarryToo={'cache'}; nobody else. A
% carried folder is not part of the folder fingerprint, so it is
% verified by comparing bytes, file by file. In 'sync' a file that is
% only in Target's carried folder is moved aside like any other.
%
% GUARDS AGAINST A WRONG PATH (each an error, CarMesh3D:badInput, in
% every mode, before anything is written): an operation that is not one
% of the four; a folder or Target that is a drive's root or whose full
% path has fewer than three parts (C:\a\b has three); one folder inside
% the other, or the two the same; for 'copy' and 'sync', two folders of
% different names (the vehicle's ID); for 'rename', a Target in another
% parent folder or whose name does not begin with the folder's name; a
% Target missing where one is needed, or given for 'recycle'; in EVERY
% operation, a folder that does not itself (subfolders do not count) hold
% at least one of its own watched files (those of
% fcn_CarMesh3D_recordFingerprints, named for the folder's name), so that
% a folder of vehicles, such as Data, is never taken for a vehicle's (a
% set-aside folder, whose files still carry the name it had before, is
% refused too); a CarryToo name that is not a left-out folder of the
% shared list. The last two need the folder's listing, which reads the
% watched files; the others are made before any file is read. A folder
% that must exist and does not is CarMesh3D:noFolder (the folder, always;
% Target, for 'sync').
%
% REFUSALS (not errors: info.Refused says why, result is false, and
% NOTHING was written unless the text says what was): a Target that
% holds files, or whose parent is missing ('copy'); a Target that exists
% ('rename'); a file that cannot be read on either side; a folder
% fingerprint that is not complete; a folder that could not be made, or a
% copy or move that failed (what was done before it stays); a
% verification that failed (everything stays); the bin not taking a file;
% for 'recycle', a folder on a network (UNC) path, or on a drive with no
% folder <drive>:\$Recycle.Bin. NOTHING IS ROLLED BACK: a refused 'sync'
% can leave Target mixed (some files moved aside, some copied, the rest
% as they were), and the caller must report it.
%
% WHAT IS NOT KEPT, AND WHAT IS NOT CHECKED:
%   - 'sync' copies a changed file OVER Target's file: Target's old
%     version of it is kept nowhere by this function (only the files a
%     commit removes are moved aside).
%   - 'recycle': a file larger than the Recycle Bin's limit, and any file
%     when the bin is set to "remove files immediately", is removed for
%     good by Windows, and code cannot see either.
%   - a junction or link inside the folder is not detected.
%
% FORMAT:
%
%       [result, info] = fcn_CarMesh3D_recordFolder(operation, folder, (Target=targetFolder), (Who=name), ...
%           (CarryToo=folderNames), (FlagDryRun=false), (FigNum=figNum))
%
% INPUTS:
%
%      operation: 'copy', 'sync', 'rename' or 'recycle'.
%
%      folder: the vehicle's folder the operation starts from. It must
%      exist (error CarMesh3D:noFolder, in every mode).
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Target: the other folder, for 'copy', 'sync' and 'rename'.
%
%      Who: who asked. Not used and not written anywhere by this
%      function (it writes no journal line); accepted so that every
%      layer-1 writer is called the same way. Default ''.
%
%      CarryToo: left-out folders to carry as well, a cell array of
%      names such as {'cache'} (see above). Default {}.
%
%      FlagDryRun: true does every check and works out what would be
%      done, writes NOTHING, and returns it in info (FilesCopied,
%      FilesMovedAside, NumBytes, Planned). Default false.
%
%      FigNum: not used (no plot); -1 for fast mode (every check is made
%      in every mode, so fast mode skips nothing here).
%
% OUTPUTS:
%
%      result: true when the operation was done and verified; in a dry
%      run, true when nothing refuses it.
%
%      info: a structure:
%           Operation: as given
%           Folder, Target: the two folders, as full paths ('' for no
%               Target)
%           FlagDone: true when the operation was done and verified
%               (false in a dry run)
%           Refused: why it was not done; '' when it was, or would be
%           FilesCopied: the files copied (or, in a dry run, that would
%               be), as paths inside the folder; 1 x N cell
%           FilesMovedAside: for 'sync', the files of Target moved
%               aside, as paths inside Target; for 'recycle', the files
%               sent to the bin, as paths inside the folder; 1 x N cell
%           NumBytes: the bytes of the files copied (after a failure
%               part-way, of those actually copied; for 'recycle', of the
%               files sent to the bin; 0 for 'rename')
%           FlagVerified: true when the check after the operation held:
%               equal and complete folder fingerprints and, for carried
%               folders, equal bytes ('copy', 'sync'); the folder under
%               its new name and not its old ('rename'); the folder
%               gone ('recycle': that it is gone, NOT that its files are
%               in the bin). False in a dry run.
%           FlagDryRun: as given
%           AsideFolder: for 'sync', the folder inside Target the files
%               were moved to ('' when none was)
%           Fingerprint: for 'copy' and 'sync', the folder fingerprint
%               both folders have after a verified operation ('' else)
%           Planned: one sentence saying what was, or would be, done
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_recordFolderFingerprint,
%      fcn_CarMesh3D_recordFolderCompare
%
% EXAMPLES:
%
%       [result, info] = fcn_CarMesh3D_recordFolder('copy', vehicleFolder, Target=workFolder, CarryToo={'cache'});
%
%       See the script: script_test_fcn_CarMesh3D_recordFolder.m
%       for a full test suite.
%
% This function was written on 2026_12_28 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_recordFolder
%   % * First write (drafted with Claude): layer 1 of the process design,
%   %   % rulings RL59 and RL68 of its section 11.9 (contract point CG5)
%   % * After a review (drafted with Claude): every operation refuses a
%   %   % folder holding none of its watched files; 'recycle' refuses a
%   %   % network path and a drive with no Recycle Bin folder; NumBytes
%   %   % after a part-way failure counts what was copied; a failed mkdir
%   %   % is a refusal; CarryToo is checked before the folder is
%   %   % fingerprinted

% TO-DO:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_recordFolder
%   % * 'recycle' sends the files to the bin one by one (see the header):
%   %   % if MathWorks documents that rmdir with 's' honours the recycle
%   %   % state, the folder could go as one item

arguments
    operation
    folder
    options.Target = ''          % The other folder ('copy', 'sync', 'rename')
    options.Who = ''             % Not used here: no journal line is written
    options.CarryToo = {}        % Left-out folders to carry as well, such as {'cache'}
    options.FlagDryRun = false   % True: check and plan, write nothing
    options.FigNum = []          % Not used; -1 for fast mode
end

%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if the FigNum option is given
% a value of -1, which is not a valid figure number.
% (In this function every check holds in every mode, since each guards
% a write: flag_max_speed and flag_check_inputs are set as in every IVSG
% function and then gate nothing; hence the note to the Code Analyzer.)
%#ok<*NASGU>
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

% EDIT HERE: the operations; the fewest parts a folder's full path may
% have (C:\a\b has three); and the folder inside Target that 'sync'
% moves a removed file into. That name must be a left-out folder of the
% shared list in fcn_CarMesh3D_recordFolderFingerprint (checked below
% before anything is written).
operationNames = {'copy', 'sync', 'rename', 'recycle'};
minPathParts = 3;
asideFolderName = 'removedAtCommit';
% End of EDIT HERE

% Every check here is made in every mode: each one guards a write.
if ~((ischar(operation) || (isstring(operation) && isscalar(operation))) && any(strcmp(char(operation), operationNames)))
    error('CarMesh3D:badInput', 'operation must be one of: %s.', strjoin(operationNames, ', '));
end
operation = char(operation);
if ~(isscalar(options.FlagDryRun) && (islogical(options.FlagDryRun) || isnumeric(options.FlagDryRun)))
    error('CarMesh3D:badInput', 'FlagDryRun must be true or false.');
end
flagDryRun = logical(options.FlagDryRun);
if ~(ischar(options.Who) || (isstring(options.Who) && isscalar(options.Who)))
    error('CarMesh3D:badInput', 'Who must be text.');
end
if ~(iscellstr(options.CarryToo) || isstring(options.CarryToo))
    error('CarMesh3D:badInput', 'CarryToo must be a cell array of folder names.');
end
carryToo = reshape(cellstr(options.CarryToo), 1, []);
if ~isempty(carryToo) && ~any(strcmp(operation, {'copy', 'sync'}))
    error('CarMesh3D:badInput', 'CarryToo is for the operations copy and sync only.');
end

% A path written out from a drive or a root is judged by its TEXT first,
% before the disk is asked anything: a drive's root, or too few parts
fcn_INTERNAL_checkText(folder, minPathParts, 'folder');
fcn_INTERNAL_checkText(options.Target, minPathParts, 'Target');

% 'recycle' of a network (UNC) path is refused here, by its text, before
% anything is asked of the server
if strcmp(operation, 'recycle') && fcn_INTERNAL_isNetworkPath(folder) && ...
        (isempty(options.Target) || (isstring(options.Target) && isscalar(options.Target) && strlength(options.Target) == 0))
    info = fcn_INTERNAL_newInfo(operation, regexprep(char(folder), '[\\/]+$', ''), '', flagDryRun);
    info.Refused = fcn_INTERNAL_noBinText('it is on a network (UNC) path');
    result = false;
    if flag_do_debug
        fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
    end
    return;
end

% The folder: it must exist, and be deep enough to be a vehicle's
[folder, vehicleID] = fcn_INTERNAL_folderAndID(folder);
folder = fcn_INTERNAL_fullPath(folder);
fcn_INTERNAL_checkDepth(folder, minPathParts, 'folder');

% The Target
flagNeedsTarget = any(strcmp(operation, {'copy', 'sync', 'rename'}));
target = options.Target;
flagTargetGiven = (ischar(target) && ~isempty(target)) || (isstring(target) && isscalar(target) && strlength(target) > 0);
if flagNeedsTarget && ~flagTargetGiven
    error('CarMesh3D:badInput', 'The operation %s needs a Target folder.', operation);
end
if ~flagNeedsTarget && ~(isempty(target) || (isstring(target) && isscalar(target) && strlength(target) == 0))
    error('CarMesh3D:badInput', 'The operation %s takes no Target.', operation);
end
targetID = '';
if flagNeedsTarget
    target = regexprep(char(target), '[\\/]+$', '');
    if strcmp(operation, 'sync')
        [target, targetID] = fcn_INTERNAL_folderAndID(target);   % (it must exist)
    else
        [~, targetName, targetExtension] = fileparts(target);
        targetID = [targetName targetExtension];
        if isempty(targetID)
            error('CarMesh3D:badInput', 'Target has no name: "%s".', target);
        end
    end
    target = fcn_INTERNAL_fullPath(target);
    fcn_INTERNAL_checkDepth(target, minPathParts, 'Target');
    % (neither inside the other, and not the same)
    lowFolder = [lower(folder) filesep];
    lowTarget = [lower(target) filesep];
    if startsWith(lowTarget, lowFolder) || startsWith(lowFolder, lowTarget)
        error('CarMesh3D:badInput', 'The folder and Target must be two folders, neither inside the other: "%s" and "%s".', folder, target);
    end
    if any(strcmp(operation, {'copy', 'sync'})) && ~strcmp(vehicleID, targetID)
        error('CarMesh3D:badInput', 'The folder and Target must have the same name (the vehicle''s ID): "%s" and "%s".', vehicleID, targetID);
    end
    if strcmp(operation, 'rename')
        if ~strcmpi(fileparts(folder), fileparts(target))
            error('CarMesh3D:badInput', 'A folder is renamed inside its own parent folder: Target is in another.');
        end
        if ~startsWith(targetID, vehicleID) || strcmp(targetID, vehicleID)
            error('CarMesh3D:badInput', 'Target''s name must begin with the folder''s name and be another name: "%s" and "%s".', vehicleID, targetID);
        end
    end
else
    target = '';
end

% A vehicle's folder holds at least one of its own watched files: this
% keeps a folder of vehicles (such as Data) from being taken for one
[~, listed] = fcn_CarMesh3D_recordFolderFingerprint(folder, FlagListOnly=true, FigNum=-1);
if ~(listed.Watched.FlagRead && any(structfun(@(flag) flag, listed.Watched.Exists)))
    error('CarMesh3D:badInput', 'The folder "%s" holds none of the watched files of a vehicle named "%s": it is not taken for a vehicle''s folder. Refused.', folder, vehicleID);
end
% (the CarryToo names, checked before the folder is fingerprinted)
fcn_INTERNAL_carriedFiles(listed, carryToo, asideFolderName);

%% Main code starts here

info = fcn_INTERNAL_newInfo(operation, folder, target, flagDryRun);

switch operation
    case 'copy'
        info = fcn_INTERNAL_copy(info, carryToo, asideFolderName);
    case 'sync'
        info = fcn_INTERNAL_sync(info, carryToo, asideFolderName);
    case 'rename'
        info = fcn_INTERNAL_rename(info);
    otherwise   % ('recycle')
        info = fcn_INTERNAL_recycle(info);
end
if flagDryRun
    result = isempty(info.Refused);
else
    result = info.FlagDone;
end

%% Any debugging?
% (nothing is plotted: FigNum is used only for fast mode)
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

%% fcn_INTERNAL_copy
function info = fcn_INTERNAL_copy(info, carryToo, asideFolderName)
% 'copy': Target becomes a copy of the folder's carried files (and of the
% carried-too folders' files)
folder = info.Folder;
target = info.Target;

% What the folder holds, and its fingerprint
[sourceFingerprint, sourceInfo] = fcn_CarMesh3D_recordFolderFingerprint(folder, FigNum=-1);
carriedFiles = fcn_INTERNAL_carriedFiles(sourceInfo, carryToo, asideFolderName);
files = [sourceInfo.FilesOnDisk, carriedFiles];
info.FilesCopied = files;
info.NumBytes = fcn_INTERNAL_totalBytes(folder, files);
info.Planned = sprintf('Copy %d files of %s into %s.', numel(files), folder, target);
if ~sourceInfo.FlagComplete
    info.Refused = sprintf('The folder holds a file that cannot be read (%s): nothing was copied.', strjoin(sourceInfo.Unreadable, ', '));
    info.FilesCopied = cell(1, 0);
    info.NumBytes = 0;
    return;
end

% Target: not there, or there and empty; its parent there
if isfile(target)
    info.Refused = 'Target is a file, not a folder: nothing was copied.';
elseif isfolder(target) && numel(dir(target)) > 2
    info.Refused = 'Target holds files or folders already: a copy is never merged into them. Nothing was copied.';
elseif ~isfolder(fileparts(target))
    info.Refused = 'Target''s parent folder does not exist: nothing was copied.';
end
if ~isempty(info.Refused)
    info.FilesCopied = cell(1, 0);
    info.NumBytes = 0;
    return;
end
if info.FlagDryRun
    return;
end

% Copy, file by file
[flagCopied, problem, numCopied] = fcn_INTERNAL_copyFiles(folder, target, files);
if ~flagCopied
    info.Refused = sprintf('%s. %d of %d files were copied and are left in place.', problem, numCopied, numel(files));
    info.FilesCopied = files(1:numCopied);
    info.NumBytes = fcn_INTERNAL_totalBytes(folder, info.FilesCopied);
    return;
end
if ~isfolder(target)
    % (a folder with no carried file: its copy is an empty folder)
    [flagMade, message] = mkdir(target);
    if ~flagMade
        info.Refused = sprintf('Target could not be made (%s): nothing was copied.', message);
        return;
    end
end

% Verify: the same folder fingerprint, complete; the carried-too files by
% their bytes
[targetFingerprint, targetInfo] = fcn_CarMesh3D_recordFolderFingerprint(target, FigNum=-1);
flagFingerprint = targetInfo.FlagComplete && ~isempty(targetFingerprint.Fingerprint) && strcmp(targetFingerprint.Fingerprint, sourceFingerprint.Fingerprint);
[flagCarried, carriedProblem] = fcn_INTERNAL_sameCarried(folder, target, carryToo, asideFolderName);
info.FlagVerified = flagFingerprint && flagCarried;
if ~flagFingerprint
    info.Refused = 'After copying, Target''s folder fingerprint is not the folder''s (or is not complete). What was copied is left in place.';
elseif ~flagCarried
    info.Refused = sprintf('After copying, a carried folder differs: %s. What was copied is left in place.', carriedProblem);
else
    info.Fingerprint = targetFingerprint.Fingerprint;
    info.FlagDone = true;
end
end % Ends fcn_INTERNAL_copy

%% fcn_INTERNAL_sync
function info = fcn_INTERNAL_sync(info, carryToo, asideFolderName)
% 'sync': Target's carried files are made equal to the folder's; a file
% only in Target is moved aside inside Target, never deleted
folder = info.Folder;
target = info.Target;

% What differs (the commit-carried files)
[comparison, compareInfo] = fcn_CarMesh3D_recordFolderCompare(folder, target, FigNum=-1);
% (the aside folder must be on the shared list of what is left out, or a
% file moved there would be counted as a file of the library)
if ~any(strcmp(compareInfo.SkipRules(:, 1), 'inFolder') & strcmp(compareInfo.SkipRules(:, 2), asideFolderName))
    info.Refused = sprintf('The folder "%s" is not on the shared list of what a commit leaves out: nothing was written.', asideFolderName);
    return;
end
if ~isempty(compareInfo.Unreadable)
    info.Refused = sprintf('A file cannot be read in one of the two folders (%s): nothing was written.', strjoin(compareInfo.Unreadable, ', '));
    return;
end
% (the carried-too folders, compared by bytes)
[~, sourceList] = fcn_CarMesh3D_recordFolderFingerprint(folder, FlagListOnly=true, FigNum=-1);
[~, targetList] = fcn_CarMesh3D_recordFolderFingerprint(target, FlagListOnly=true, FigNum=-1);
sourceCarried = fcn_INTERNAL_carriedFiles(sourceList, carryToo, asideFolderName);
targetCarried = fcn_INTERNAL_carriedFiles(targetList, carryToo, asideFolderName);
carriedToCopy = cell(1, 0);
for ith_file = 1:numel(sourceCarried)
    place = find(strcmpi(targetCarried, sourceCarried{ith_file}), 1);
    if isempty(place)
        carriedToCopy{end+1} = sourceCarried{ith_file}; %#ok<AGROW>
    else
        [flagSame, flagRead] = fcn_INTERNAL_sameBytes(fullfile(folder, sourceCarried{ith_file}), fullfile(target, targetCarried{place}));
        if ~flagRead
            info.Refused = sprintf('A carried file cannot be read in one of the two folders (%s): nothing was written.', sourceCarried{ith_file});
            return;
        end
        if ~flagSame
            carriedToCopy{end+1} = sourceCarried{ith_file}; %#ok<AGROW>
        end
    end
end
carriedAside = targetCarried(~ismember(lower(targetCarried), lower(sourceCarried)));

toCopy = [comparison.Changed, comparison.OnlyInFolder, carriedToCopy];
toMoveAside = [comparison.OnlyInLibrary, reshape(carriedAside, 1, [])];
info.FilesCopied = toCopy;
info.FilesMovedAside = toMoveAside;
info.NumBytes = fcn_INTERNAL_totalBytes(folder, toCopy);
info.Planned = sprintf('Copy %d files of %s over those of %s, and move %d files of it aside.', numel(toCopy), folder, target, numel(toMoveAside));
if info.FlagDryRun
    return;
end

% Move aside first (so that nothing copied lands on a file to be moved)
if ~isempty(toMoveAside)
    timeText = char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
    asideFolder = fullfile(target, asideFolderName, timeText);
    numTried = 1;
    while isfolder(asideFolder)
        numTried = numTried + 1;
        asideFolder = fullfile(target, asideFolderName, sprintf('%s_%d', timeText, numTried));
    end
    info.AsideFolder = asideFolder;
    for ith_file = 1:numel(toMoveAside)
        newPlace = fullfile(asideFolder, toMoveAside{ith_file});
        if ~isfolder(fileparts(newPlace))
            [flagMade, message] = mkdir(fileparts(newPlace));
            if ~flagMade
                info.Refused = sprintf('The folder to move %s aside into could not be made (%s). %d files were moved aside before it and stay there; no file was copied.', ...
                    toMoveAside{ith_file}, message, ith_file - 1);
                info.FilesMovedAside = toMoveAside(1:ith_file - 1);
                info.FilesCopied = cell(1, 0);
                info.NumBytes = 0;
                return;
            end
        end
        [flagMoved, message] = movefile(fullfile(target, toMoveAside{ith_file}), newPlace);
        if ~flagMoved || isfile(fullfile(target, toMoveAside{ith_file})) || ~isfile(newPlace)
            info.Refused = sprintf('The file %s could not be moved aside (%s). %d files were moved aside before it and stay there; no file was copied.', ...
                toMoveAside{ith_file}, message, ith_file - 1);
            info.FilesMovedAside = toMoveAside(1:ith_file - 1);
            info.FilesCopied = cell(1, 0);
            info.NumBytes = 0;
            return;
        end
    end
end

% Copy
[flagCopied, problem, numCopied] = fcn_INTERNAL_copyFiles(folder, target, toCopy);
if ~flagCopied
    info.Refused = sprintf('%s. %d of %d files were copied and are left in place.', problem, numCopied, numel(toCopy));
    info.FilesCopied = toCopy(1:numCopied);
    info.NumBytes = fcn_INTERNAL_totalBytes(folder, info.FilesCopied);
    return;
end

% Verify: equal and complete folder fingerprints; the carried-too
% folders by their bytes
[sourceFingerprint, sourceInfo] = fcn_CarMesh3D_recordFolderFingerprint(folder, FigNum=-1);
[targetFingerprint, targetInfo] = fcn_CarMesh3D_recordFolderFingerprint(target, FigNum=-1);
flagFingerprint = sourceInfo.FlagComplete && targetInfo.FlagComplete && ~isempty(sourceFingerprint.Fingerprint) ...
    && strcmp(sourceFingerprint.Fingerprint, targetFingerprint.Fingerprint);
[flagCarried, carriedProblem] = fcn_INTERNAL_sameCarried(folder, target, carryToo, asideFolderName);
info.FlagVerified = flagFingerprint && flagCarried;
if ~flagFingerprint
    info.Refused = 'After the files were copied, the two folder fingerprints are not equal (or not complete). Everything is left as it is.';
elseif ~flagCarried
    info.Refused = sprintf('After the files were copied, a carried folder differs: %s. Everything is left as it is.', carriedProblem);
else
    info.Fingerprint = targetFingerprint.Fingerprint;
    info.FlagDone = true;
end
end % Ends fcn_INTERNAL_sync

%% fcn_INTERNAL_rename
function info = fcn_INTERNAL_rename(info)
% 'rename': the folder under Target's name, in the same parent folder
info.Planned = sprintf('Rename %s to %s.', info.Folder, info.Target);
if isfolder(info.Target) || isfile(info.Target)
    info.Refused = 'Target exists already: nothing was renamed.';
    return;
end
if info.FlagDryRun
    return;
end
[flagMoved, message] = movefile(info.Folder, info.Target);
info.FlagVerified = isfolder(info.Target) && ~isfolder(info.Folder);
if ~flagMoved || ~info.FlagVerified
    info.Refused = sprintf('The folder could not be renamed (%s).', message);
    return;
end
info.FlagDone = true;
end % Ends fcn_INTERNAL_rename

%% fcn_INTERNAL_recycle
function info = fcn_INTERNAL_recycle(info)
% 'recycle': every file of the folder to the Recycle Bin (delete, with
% the recycle state on), then the emptied folders removed (rmdir with no
% 's', which removes only a folder that holds nothing). See the header
% for why. The recycle state is put back whatever happens.
folder = info.Folder;
listing = dir(fullfile(folder, '**', '*'));
fileListing = listing(~[listing.isdir]);
files = cell(1, numel(fileListing));
for ith_file = 1:numel(fileListing)
    fullName = fullfile(fileListing(ith_file).folder, fileListing(ith_file).name);
    files{ith_file} = fullName(numel(folder) + 2:end);
end
info.Planned = sprintf('Send the %d files of %s to the Recycle Bin, and remove its emptied folders.', numel(files), folder);

% Where Windows has no Recycle Bin, delete removes a file for good: refuse
% before anything is sent (see the header for what cannot be checked)
drive = regexp(folder, '^[A-Za-z]:', 'match', 'once');
if fcn_INTERNAL_isNetworkPath(folder)
    info.Refused = fcn_INTERNAL_noBinText('it is on a network (UNC) path');
elseif isempty(drive) || ~isfolder([drive '\$Recycle.Bin'])
    info.Refused = fcn_INTERNAL_noBinText('its drive has no Recycle Bin folder');
end
if ~isempty(info.Refused)
    return;
end
if info.FlagDryRun
    info.FilesMovedAside = files;
    info.NumBytes = sum([fileListing.bytes]);
    return;
end

stateBefore = recycle;
putBack = onCleanup(@() recycle(stateBefore));
recycle('on');
if ~strcmp(recycle, 'on')
    info.Refused = 'The Recycle Bin could not be turned on: the folder is left where it is.';
    return;
end
numSent = 0;
numBytes = 0;
for ith_file = 1:numel(files)
    fullName = fullfile(folder, files{ith_file});
    problem = '';
    try
        delete(fullName);
    catch deleteError
        problem = deleteError.message;
    end
    if isfile(fullName)
        info.Refused = sprintf('The file %s could not be sent to the Recycle Bin (%s). %d files went to the bin before it; the folder and the rest are left where they are.', ...
            files{ith_file}, problem, numSent);
        info.FilesMovedAside = files(1:numSent);
        info.NumBytes = numBytes;
        return;
    end
    numSent = numSent + 1;
    numBytes = numBytes + fileListing(ith_file).bytes;
end
info.FilesMovedAside = files;
info.NumBytes = numBytes;

% The folders, now empty: the deepest first, then the folder itself
% (rmdir with no 's' refuses a folder that holds anything)
folderListing = listing([listing.isdir] & ~ismember({listing.name}, {'.', '..'}));
subfolders = cell(1, numel(folderListing));
for ith_folder = 1:numel(folderListing)
    subfolders{ith_folder} = fullfile(folderListing(ith_folder).folder, folderListing(ith_folder).name);
end
[~, order] = sort(cellfun(@numel, subfolders), 'descend');
subfolders = [subfolders(order), {folder}];
for ith_folder = 1:numel(subfolders)
    if isfolder(subfolders{ith_folder})
        [flagRemoved, message] = rmdir(subfolders{ith_folder});
        if ~flagRemoved
            info.Refused = sprintf('The files went to the Recycle Bin, and the emptied folder %s could not be removed (%s): it is left where it is.', subfolders{ith_folder}, message);
            return;
        end
    end
end
info.FlagVerified = ~isfolder(folder);
if ~info.FlagVerified
    info.Refused = 'The folder is still there after its files went to the Recycle Bin.';
    return;
end
info.FlagDone = true;
end % Ends fcn_INTERNAL_recycle

%% fcn_INTERNAL_newInfo
function info = fcn_INTERNAL_newInfo(operation, folder, target, flagDryRun)
% The info structure before anything is done
info = struct('Operation', operation, 'Folder', folder, 'Target', target, 'FlagDone', false, 'Refused', '', ...
    'FilesCopied', {cell(1, 0)}, 'FilesMovedAside', {cell(1, 0)}, 'NumBytes', 0, 'FlagVerified', false, ...
    'FlagDryRun', flagDryRun, 'AsideFolder', '', 'Fingerprint', '', 'Planned', '');
end % Ends fcn_INTERNAL_newInfo

%% fcn_INTERNAL_isNetworkPath
function flagNetwork = fcn_INTERNAL_isNetworkPath(pathText)
% True when the path, as written, starts with two slashes (\\server\share).
% Nothing on the disk or the network is asked.
flagNetwork = (ischar(pathText) || (isstring(pathText) && isscalar(pathText))) ...
    && ~isempty(regexp(char(pathText), '^[\\/]{2}', 'once'));
end % Ends fcn_INTERNAL_isNetworkPath

%% fcn_INTERNAL_noBinText
function text = fcn_INTERNAL_noBinText(why)
% The reason a 'recycle' is refused before anything is sent
text = sprintf('The folder cannot be sent to the Recycle Bin (%s): its files would be removed for good. It is left where it is.', why);
end % Ends fcn_INTERNAL_noBinText

%% fcn_INTERNAL_carriedFiles
function carriedFiles = fcn_INTERNAL_carriedFiles(listInfo, carryToo, asideFolderName)
% The files of the carried-too folders: the left-out files of the
% listing that are in one of the folders named. A name must be a
% left-out FOLDER of the shared list (and not the aside folder).
carriedFiles = cell(1, 0);
for ith_name = 1:numel(carryToo)
    name = carryToo{ith_name};
    flagRule = strcmp(listInfo.SkipRules(:, 1), 'inFolder') & strcmp(listInfo.SkipRules(:, 2), name);
    if ~any(flagRule) || strcmp(name, asideFolderName)
        error('CarMesh3D:badInput', 'CarryToo names "%s", which is not a left-out folder that can be carried.', name);
    end
    carriedFiles = [carriedFiles, listInfo.SkippedOnDisk(startsWith(listInfo.SkippedOnDisk, [name filesep]))]; %#ok<AGROW>
end
end % Ends fcn_INTERNAL_carriedFiles

%% fcn_INTERNAL_sameCarried
function [flagSame, problem] = fcn_INTERNAL_sameCarried(folder, target, carryToo, asideFolderName)
% True when the carried-too folders hold the same files with the same
% bytes in both folders (listed now, compared file by file)
flagSame = true;
problem = '';
if isempty(carryToo)
    return;
end
[~, sourceList] = fcn_CarMesh3D_recordFolderFingerprint(folder, FlagListOnly=true, FigNum=-1);
[~, targetList] = fcn_CarMesh3D_recordFolderFingerprint(target, FlagListOnly=true, FigNum=-1);
sourceCarried = fcn_INTERNAL_carriedFiles(sourceList, carryToo, asideFolderName);
targetCarried = fcn_INTERNAL_carriedFiles(targetList, carryToo, asideFolderName);
if ~isequal(sort(lower(sourceCarried)), sort(lower(targetCarried)))
    flagSame = false;
    problem = 'the two do not hold the same files';
    return;
end
for ith_file = 1:numel(sourceCarried)
    [flagSameFile, flagRead] = fcn_INTERNAL_sameBytes(fullfile(folder, sourceCarried{ith_file}), fullfile(target, sourceCarried{ith_file}));
    if ~(flagSameFile && flagRead)
        flagSame = false;
        problem = sprintf('the file %s is not the same, or cannot be read', sourceCarried{ith_file});
        return;
    end
end
end % Ends fcn_INTERNAL_sameCarried

%% fcn_INTERNAL_copyFiles
function [flagCopied, problem, numCopied] = fcn_INTERNAL_copyFiles(folder, target, files)
% Copies the files (paths inside the folder) to the same paths inside
% Target, making the folders they need. It stops at the first file that
% cannot be copied.
flagCopied = true;
problem = '';
numCopied = 0;
for ith_file = 1:numel(files)
    newPlace = fullfile(target, files{ith_file});
    if ~isfolder(fileparts(newPlace))
        [flagMade, message] = mkdir(fileparts(newPlace));
        if ~flagMade
            flagCopied = false;
            problem = sprintf('The folder for %s could not be made (%s)', files{ith_file}, message);
            return;
        end
    end
    [flagOne, message] = copyfile(fullfile(folder, files{ith_file}), newPlace, 'f');
    if ~flagOne || ~isfile(newPlace)
        flagCopied = false;
        problem = sprintf('The file %s could not be copied (%s)', files{ith_file}, message);
        return;
    end
    numCopied = numCopied + 1;
end
end % Ends fcn_INTERNAL_copyFiles

%% fcn_INTERNAL_totalBytes
function numBytes = fcn_INTERNAL_totalBytes(folder, files)
% The lengths of the files (paths inside the folder), added up
numBytes = 0;
for ith_file = 1:numel(files)
    listed = dir(fullfile(folder, files{ith_file}));
    if isscalar(listed)
        numBytes = numBytes + listed.bytes;
    end
end
end % Ends fcn_INTERNAL_totalBytes

%% fcn_INTERNAL_sameBytes
function [flagSame, flagRead] = fcn_INTERNAL_sameBytes(fileA, fileB)
% Compares two files byte for byte, in pieces of 4 MB. flagRead is true
% when both opened and every byte of each was read; flagSame only when
% both were read and hold the same bytes.
chunkBytes = 4 * 1024 * 1024;
flagSame = false;
flagRead = false;
fileIDA = fopen(fileA, 'r');
if fileIDA < 0
    return;
end
closeA = onCleanup(@() fclose(fileIDA));
fileIDB = fopen(fileB, 'r');
if fileIDB < 0
    return;
end
closeB = onCleanup(@() fclose(fileIDB));
try
    fseek(fileIDA, 0, 'eof');
    fseek(fileIDB, 0, 'eof');
    lengthA = ftell(fileIDA);
    lengthB = ftell(fileIDB);
    frewind(fileIDA);
    frewind(fileIDB);
    numReadA = 0;
    numReadB = 0;
    flagDiffer = false;
    while true
        pieceA = fread(fileIDA, chunkBytes, '*uint8');
        pieceB = fread(fileIDB, chunkBytes, '*uint8');
        numReadA = numReadA + numel(pieceA);
        numReadB = numReadB + numel(pieceB);
        if isempty(pieceA) && isempty(pieceB)
            break;
        end
        if ~isequal(pieceA, pieceB)
            flagDiffer = true;
        end
        if numel(pieceA) ~= numel(pieceB)
            break;
        end
    end
    flagRead = lengthA >= 0 && lengthB >= 0 && (flagDiffer || (numReadA == lengthA && numReadB == lengthB));
    flagSame = flagRead && ~flagDiffer && lengthA == lengthB;
catch
    flagSame = false;
    flagRead = false;
end
end % Ends fcn_INTERNAL_sameBytes

%% fcn_INTERNAL_folderAndID
function [folder, vehicleID] = fcn_INTERNAL_folderAndID(folder)
% The folder with no slash at its end, and the vehicle's ID, which is the
% folder's name. An error when the folder is not text, is empty, does not
% exist, or has no name (a drive's root).
if ~(ischar(folder) || (isstring(folder) && isscalar(folder)))
    error('CarMesh3D:noFolder', 'folder must be the name of a vehicle''s folder (text).');
end
folder = regexprep(char(folder), '[\\/]+$', '');
[~, folderName, folderExtension] = fileparts(folder);
vehicleID = [folderName folderExtension];
if isempty(folder) || isempty(vehicleID) || ~isfolder(folder)
    error('CarMesh3D:noFolder', 'folder must be a vehicle''s folder that exists: "%s" is not one.', folder);
end
end % Ends fcn_INTERNAL_folderAndID

%% fcn_INTERNAL_fullPath
function fullPath = fcn_INTERNAL_fullPath(folder)
% The folder as a full path. A folder that exists is asked of MATLAB. One
% that does not exist yet (a Target) is its parent's full path, when the
% parent exists, with its own name; else the name as given, made full
% from MATLAB's current folder when it does not start at a drive or root.
fullPath = folder;
if isfolder(folder)
    [flagFound, attributes] = fileattrib(folder);
    if flagFound && isstruct(attributes) && isfield(attributes, 'Name') && ~isempty(attributes(1).Name)
        fullPath = regexprep(char(attributes(1).Name), '[\\/]+$', '');
    end
    return;
end
[parent, name, extension] = fileparts(folder);
if ~isempty(parent) && isfolder(parent)
    fullPath = fullfile(fcn_INTERNAL_fullPath(parent), [name extension]);
elseif isempty(regexp(folder, '^([A-Za-z]:[\\/]|[\\/])', 'once'))
    fullPath = fullfile(pwd, folder);
end
end % Ends fcn_INTERNAL_fullPath

%% fcn_INTERNAL_checkText
function fcn_INTERNAL_checkText(pathText, minPathParts, what)
% An error when a path, as written, is a drive's root, or starts at a
% drive or a root and has too few parts. Nothing on the disk is asked.
% (What is not text, or is empty, is judged by the checks that follow.)
if ~(ischar(pathText) || (isstring(pathText) && isscalar(pathText))) || strlength(string(pathText)) == 0
    return;
end
pathText = char(pathText);
stripped = regexprep(pathText, '[\\/]+$', '');
if isempty(stripped) || ~isempty(regexp(stripped, '^[A-Za-z]:$', 'once'))
    error('CarMesh3D:badInput', 'The %s "%s" is a drive''s root: refused.', what, pathText);
end
if ~isempty(regexp(stripped, '^([A-Za-z]:[\\/]|[\\/])', 'once'))
    fcn_INTERNAL_checkDepth(stripped, minPathParts, what);
end
end % Ends fcn_INTERNAL_checkText

%% fcn_INTERNAL_checkDepth
function fcn_INTERNAL_checkDepth(fullPath, minPathParts, what)
% An error when the full path is a drive's root or has fewer parts than
% a vehicle's folder can have: a guard against a wrong path
parts = regexp(fullPath, '[\\/]+', 'split');
parts = parts(~cellfun(@isempty, parts));
if numel(parts) < minPathParts
    error('CarMesh3D:badInput', 'The %s "%s" is too near the top of a drive to be a vehicle''s folder (fewer than %d parts): refused.', what, fullPath, minPathParts);
end
end % Ends fcn_INTERNAL_checkDepth
