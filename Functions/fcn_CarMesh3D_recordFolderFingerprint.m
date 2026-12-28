function [folderFingerprint, info] = fcn_CarMesh3D_recordFolderFingerprint(folder, options)
% fcn_CarMesh3D_recordFolderFingerprint
% ONE fingerprint of a vehicle's folder: of every file a commit carries,
% by what each file HOLDS. Two folders of the same vehicle with the same
% fingerprint hold the same files with the same contents; a file added,
% removed or changed gives another fingerprint. So "did the library
% change since this working copy was made?" and "is the working copy the
% same as the library?" can each be answered by comparing two short
% texts (ruling RL34 of the process design).
%
% This is a layer-1 function ("the vehicle record") of the process design
% (Documents/Documentation_CarMesh3D_processStructure.md, sections 4.2 and
% 11.9): it opens no window, reads no preference, writes no file, looks
% only inside the folder given, and uses no file time. It lists the
% folder with its subfolders and reads the files.
%
% THIS FILE IS THE ONE HOME OF TWO THINGS (one list in one place):
%   - the LISTING of a vehicle's folder, and
%   - the list of what a commit LEAVES OUT (the EDIT HERE block).
% fcn_CarMesh3D_recordFolderCompare has neither: it calls this function
% with FlagListOnly=true for each of its two folders. The names of the
% six watched files are not here either: they come from
% fcn_CarMesh3D_recordFingerprints (its info.Names).
%
% WHAT IS LEFT OUT, and listed in info.Skipped so that nothing is hidden:
%   - everything in the folder cache\ (the build's caches);
%   - the journal: every file whose name starts with meshHistory_;
%   - the build log: every file named buildLog.txt;
%   - the start record, workingCopyStart_<ID>.mat, directly in the folder
%     (it belongs to the working copy and never reaches the library:
%     decision D023, contract point CG27);
%   - everything in the folder removedAtCommit\ (files a commit took out
%     of the library, moved there by fcn_CarMesh3D_recordFolder in place
%     of being deleted: ruling RL59).
% The first three are what fcn_CarMesh3D_main's commit leaves out today
% (its fcn_INTERNAL_changedFiles).
%
% WHAT EACH CARRIED FILE ADDS TO THE FINGERPRINT: its name and what it
% holds.
%   - Its name is its path inside the folder, written with forward
%     slashes and in small letters (so the same folder gives the same
%     fingerprint on any drive and any computer, and a name that differs
%     only in capitals is the same name, as it is on Windows). The files
%     are taken in the sorted order of these names.
%   - The six files the process watches (the label edits, the face
%     flips, the script, the parameters, the raw mesh, the built mesh)
%     are taken by their VALUE fingerprint, from
%     fcn_CarMesh3D_recordFingerprints. So a .mat file saved again with
%     the same values, the script with other line endings, and flips
%     saved again by another person leave the folder's fingerprint the
%     same.
%   - Every other file is taken by the fingerprint of its BYTES. So any
%     other .mat file saved again (the outline, the detail levels, the
%     review answers, the build record), even with the same values,
%     changes the folder's fingerprint: a .mat file keeps the time it
%     was saved inside it.
% The folder's fingerprint is fcn_CarMesh3D_fingerprint of the sorted
% list of {name, fingerprint} pairs. A folder with no carried file has a
% fingerprint too (of the empty list).
%
% A FILE THAT CANNOT BE READ: a carried file that cannot be opened, or
% whose bytes cannot all be read, or a watched file that
% fcn_CarMesh3D_recordFingerprints calls unreadable (among them a watched
% file of no bytes), is named in info.Unreadable; info.FlagComplete is
% then false and the Fingerprint is '' (empty text). NOBODY MAY TREAT AN
% EMPTY FINGERPRINT AS A VALUE: two folders that both give '' are not
% "the same".
%
% MEMORY: each file compared by bytes is read WHOLE, one at a time, and
% then let go: fcn_CarMesh3D_fingerprint takes a whole value and cannot
% be fed a file piece by piece. (The largest file a commit carries in
% Data is printed by this function's test.)
%
% No file's time is read. A file's length is not used for any decision:
% the listing's lengths are passed on in info.NumBytes only, for
% fcn_CarMesh3D_recordFolderCompare.
%
% FORMAT:
%
%       [folderFingerprint, info] = fcn_CarMesh3D_recordFolderFingerprint(folder, (FlagListOnly=flagListOnly), (FigNum=figNum))
%
% INPUTS:
%
%      folder: a vehicle's folder: its own, a working copy or a demo copy.
%      The folder's name is the vehicle's ID. The folder must exist: a
%      missing or empty folder name is an error in every mode, fast mode
%      too (error CarMesh3D:noFolder).
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      FlagListOnly: true to list the folder and say what is carried and
%      what is left out, WITHOUT reading the files compared by bytes: no
%      folder fingerprint is worked out (Fingerprint is '', every entry
%      of info.FileFingerprints is '', info.FlagComplete is false). The
%      six watched files are still read, by the one call of
%      fcn_CarMesh3D_recordFingerprints that also gives their names; its
%      result is passed on in info.Watched. This is how
%      fcn_CarMesh3D_recordFolderCompare gets the listing and the
%      watched files' fingerprints. Default false.
%
%      FigNum: not used (no plot); -1 for fast mode (FlagListOnly is not
%      checked; the folder is checked in every mode).
%
% OUTPUTS:
%
%      folderFingerprint: a structure:
%           Fingerprint: the folder's fingerprint, a 1 x 64 char array;
%               '' when info.FlagComplete is false
%           NumFiles: how many files a commit carries
%
%      info: a structure. Every list is a 1 x N cell array (1 x 0 when
%      empty); the first six are in the same order, the sorted order of
%      Files:
%           Files: the carried files' names inside the folder, with
%               forward slashes, in small letters, sorted
%           FileFingerprints: each one's fingerprint (value or bytes, see
%               above); '' for a file that could not be read, and for
%               every file with FlagListOnly
%           FilesOnDisk: the same files as the folder spells them (with
%               the computer's own slashes and capitals)
%           NumBytes: each one's length in the listing (a 1 x N row of
%               numbers; used for no decision here)
%           FlagWatched: true for each of the six watched files (a 1 x N
%               row of true/false)
%           WatchedField: for a watched file, its field of
%               fcn_CarMesh3D_recordFingerprints' output ('Labels', ...);
%               '' for the rest
%           Watched: what fcn_CarMesh3D_recordFingerprints gave for this
%               folder, in a structure: FlagRead (false when that
%               function stopped; then the rest is empty and Reason
%               holds its message), Fingerprints (its first output),
%               Exists, Readable, Unreadable, Names (its second), Reason
%           Unreadable: the carried files that could not be read (as in
%               Files); 1 x 0 with FlagListOnly
%           Skipped: the files left out (written as in Files), sorted
%           SkippedOnDisk: the same as the folder spells them
%           SkipRules: the rules of what is left out, as text (one row
%               per rule: its kind and its name)
%           FlagComplete: true when a fingerprint was worked out from
%               every carried file; false when one could not be read,
%               and with FlagListOnly
%           FlagListOnly: as given
%           Folder: the folder, as a full path
%           ID: the vehicle's ID (the folder's name)
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_recordFingerprints, fcn_CarMesh3D_fingerprint
%
% EXAMPLES:
%
%       folderFingerprint = fcn_CarMesh3D_recordFolderFingerprint(demoFiles.Folder);
%
%       See the script: script_test_fcn_CarMesh3D_recordFolderFingerprint.m
%       for a full test suite.
%
% This function was written on 2026_12_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_recordFolderFingerprint
%   % * First write (drafted with Claude): layer 1 of the process design,
%   %   % ruling RL34 of its section 11.9. The listing of a folder and the
%   %   % list of what a commit leaves out moved here from
%   %   % fcn_CarMesh3D_recordFolderCompare, which now calls this function
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_recordFolderFingerprint
%   % * The folder removedAtCommit added to what is left out (drafted
%   %   % with Claude; ruling RL59, for fcn_CarMesh3D_recordFolder)

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_recordFolderFingerprint
%   % * Files compared by bytes are read whole: if a commit ever carries a
%   %   % very large file, fcn_CarMesh3D_fingerprint needs a way to take a
%   %   % file piece by piece

arguments
    folder
    options.FlagListOnly = false   % True: list only, read no file
    options.FigNum = []            % Not used; -1 for fast mode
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
% The folder is checked in every mode, fast mode too, as in every
% function of this layer: a missing or empty folder name is an error.
[folder, vehicleID] = fcn_INTERNAL_folderAndID(folder);
folder = fcn_INTERNAL_fullPath(folder);

if 0==flag_max_speed
    if flag_check_inputs
        % Check the FlagListOnly input
        if ~(isscalar(options.FlagListOnly) && (islogical(options.FlagListOnly) || isnumeric(options.FlagListOnly)))
            error('CarMesh3D:badInput', 'FlagListOnly must be true or false.');
        end
    end
end
flagListOnly = isscalar(options.FlagListOnly) && logical(options.FlagListOnly);

%% Main code starts here

% EDIT HERE: what a commit leaves out. One row per rule: its kind and
% its name (%s is the vehicle's ID). The kinds:
%   'inFolder'   every file in the subfolder of this name, directly under
%                the vehicle's folder, and in its subfolders
%   'nameStarts' every file whose name starts with this, in any subfolder
%   'named'      every file of exactly this name, in any subfolder
%   'atTop'      the file of exactly this name directly in the vehicle's
%                folder (not one of the same name in a subfolder)
% The first three are what fcn_CarMesh3D_main's commit leaves out today
% (its fcn_INTERNAL_changedFiles): the cache folder, the journal, the
% build log. The fourth is the start record of a working copy (decision
% D023, contract point CG27), which fcn_CarMesh3D_recordRestedOn keeps
% directly in the folder.
skipRules = { ...
    'inFolder',   'cache'; ...
    'nameStarts', 'meshHistory_'; ...
    'named',      'buildLog.txt'; ...
    'atTop',      'workingCopyStart_%s.mat'; ...
    'inFolder',   'removedAtCommit'};
% (the fifth: where fcn_CarMesh3D_recordFolder's 'sync' moves a file
% that a commit takes out of the library, in place of deleting it; that
% function checks that its folder's name is on this list. Ruling RL59.)
% End of EDIT HERE
skipRules(:, 2) = cellfun(@(name) sprintf(name, vehicleID), skipRules(:, 2), 'UniformOutput', false);

% Every file of the folder, and which are left out
[namesOnDisk, numBytes] = fcn_INTERNAL_listFiles(folder);
flagSkipped = fcn_INTERNAL_isSkipped(namesOnDisk, skipRules);
skippedOnDisk = namesOnDisk(flagSkipped);
[skipped, order] = sort(fcn_INTERNAL_plainName(skippedOnDisk));
skippedOnDisk = skippedOnDisk(order);
namesOnDisk = namesOnDisk(~flagSkipped);
numBytes = numBytes(~flagSkipped);

% The carried files, in the sorted order of their plain names
[plainNames, order] = sort(fcn_INTERNAL_plainName(namesOnDisk));
namesOnDisk = namesOnDisk(order);
numBytes = numBytes(order);
numFiles = numel(plainNames);

% Which of them are the six watched files: their names are
% fcn_CarMesh3D_recordFingerprints', which gives them with the
% fingerprints, in one call made once, here (with FlagListOnly too)
flagWatched = false(1, numFiles);
watchedField = repmat({''}, 1, numFiles);
watchedFingerprints = [];
watchedInfo = [];
flagWatchedRead = false;
watchedReason = '';
try
    [watchedFingerprints, watchedInfo] = fcn_CarMesh3D_recordFingerprints(folder, FigNum=-1);
    flagWatchedRead = true;
catch watchedError
    % (that function stops for nothing but a folder that is gone; if it
    % does, no file is known to be watched, the listing is still given,
    % no folder fingerprint is, and the reason is passed on)
    watchedReason = watchedError.message;
end
watched = struct('FlagRead', flagWatchedRead, 'Fingerprints', [], 'Exists', [], 'Readable', [], 'Unreadable', {cell(1, 0)}, 'Names', [], 'Reason', watchedReason);
if flagWatchedRead
    watched.Fingerprints = watchedFingerprints;
    watched.Exists = watchedInfo.Exists;
    watched.Readable = watchedInfo.Readable;
    watched.Unreadable = watchedInfo.Unreadable;
    watched.Names = watchedInfo.Names;
end
if flagWatchedRead
    fieldNames = fieldnames(watchedInfo.Names);
    for ith_field = 1:numel(fieldNames)
        place = find(strcmp(plainNames, fcn_INTERNAL_plainName({watchedInfo.Names.(fieldNames{ith_field})})), 1);
        if ~isempty(place)
            flagWatched(place) = true;
            watchedField{place} = fieldNames{ith_field};
        end
    end
end

% Each carried file's fingerprint
fileFingerprints = repmat({''}, 1, numFiles);
flagUnreadable = false(1, numFiles);
if ~flagListOnly
    for ith_file = 1:numFiles
        if flagWatched(ith_file)
            % (a watched file: by what it holds; '' when it could not be
            % read)
            fileFingerprints{ith_file} = watchedFingerprints.(watchedField{ith_file});
            flagUnreadable(ith_file) = isempty(fileFingerprints{ith_file}) || ~watchedInfo.Readable.(watchedField{ith_file});
        else
            % (every other file: by its bytes, read whole)
            [bytes, flagRead] = fcn_INTERNAL_readBytes(fullfile(folder, namesOnDisk{ith_file}));
            if flagRead
                fileFingerprints{ith_file} = fcn_CarMesh3D_fingerprint(bytes);
            else
                flagUnreadable(ith_file) = true;
            end
        end
        if flagUnreadable(ith_file)
            fileFingerprints{ith_file} = '';
        end
    end
end
flagComplete = ~flagListOnly && flagWatchedRead && ~any(flagUnreadable);

folderFingerprint = struct('Fingerprint', '', 'NumFiles', numFiles);
if flagComplete
    % (the sorted list of {name, fingerprint} pairs, one row per file)
    pairs = [reshape(plainNames, [], 1), reshape(fileFingerprints, [], 1)];
    folderFingerprint.Fingerprint = fcn_CarMesh3D_fingerprint('folder', numFiles, pairs);
end

info = struct();
info.Files = fcn_INTERNAL_row(plainNames);
info.FileFingerprints = fcn_INTERNAL_row(fileFingerprints);
info.FilesOnDisk = fcn_INTERNAL_row(namesOnDisk);
info.NumBytes = reshape(numBytes, 1, []);
info.FlagWatched = flagWatched;
info.WatchedField = fcn_INTERNAL_row(watchedField);
info.Watched = watched;
info.Unreadable = fcn_INTERNAL_row(plainNames(flagUnreadable));
info.Skipped = fcn_INTERNAL_row(skipped);
info.SkippedOnDisk = fcn_INTERNAL_row(skippedOnDisk);
info.SkipRules = skipRules;
info.FlagComplete = flagComplete;
info.FlagListOnly = flagListOnly;
info.Folder = folder;
info.ID = vehicleID;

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
% The folder as a full path (a folder given by a name relative to
% MATLAB's current folder is turned into its whole name). When MATLAB
% cannot say, the folder as it was given.
fullPath = folder;
[flagFound, attributes] = fileattrib(folder);
if flagFound && isstruct(attributes) && isfield(attributes, 'Name') && ~isempty(attributes(1).Name)
    fullPath = regexprep(char(attributes(1).Name), '[\\/]+$', '');
end
end % Ends fcn_INTERNAL_fullPath

%% fcn_INTERNAL_listFiles
function [names, numBytes] = fcn_INTERNAL_listFiles(folder)
% Every file under the folder, its subfolders too: each file's name
% relative to the folder (a column cell array), and its length in bytes.
% Only the names, the folders and the lengths of the listing are used:
% never a file's time.
listing = dir(fullfile(folder, '**', '*'));
listing = listing(~[listing.isdir]);
names = cell(numel(listing), 1);
numBytes = zeros(numel(listing), 1);
for ith_file = 1:numel(listing)
    fullName = fullfile(listing(ith_file).folder, listing(ith_file).name);
    names{ith_file} = fullName(numel(folder) + 2:end);
    numBytes(ith_file) = listing(ith_file).bytes;
end
end % Ends fcn_INTERNAL_listFiles

%% fcn_INTERNAL_plainName
function plainNames = fcn_INTERNAL_plainName(names)
% File names as they go into the fingerprint: forward slashes, small
% letters
plainNames = lower(strrep(names, '\', '/'));
end % Ends fcn_INTERNAL_plainName

%% fcn_INTERNAL_isSkipped
function flagSkipped = fcn_INTERNAL_isSkipped(names, skipRules)
% For each file (a name relative to the vehicle's folder, as the folder
% spells it), true when one of the rules leaves it out (the kinds are
% explained in the EDIT HERE block)
flagSkipped = false(numel(names), 1);
for ith_file = 1:numel(names)
    relativeName = names{ith_file};
    [~, shortName, extension] = fileparts(relativeName);
    shortName = [shortName extension];
    for ith_rule = 1:size(skipRules, 1)
        ruleName = skipRules{ith_rule, 2};
        switch skipRules{ith_rule, 1}
            case 'inFolder'
                flagRule = startsWith(relativeName, [ruleName filesep]);
            case 'nameStarts'
                flagRule = startsWith(shortName, ruleName);
            case 'named'
                flagRule = strcmp(shortName, ruleName);
            otherwise   % ('atTop')
                flagRule = strcmp(relativeName, ruleName);
        end
        if flagRule
            flagSkipped(ith_file) = true;
            break;
        end
    end
end
end % Ends fcn_INTERNAL_isSkipped

%% fcn_INTERNAL_readBytes
function [bytes, flagRead] = fcn_INTERNAL_readBytes(fileName)
% The file's bytes (a column), and true when the file opened and EVERY
% byte of it was read (the number of bytes read is compared with the
% file's length, so a file that opens but gives up part-way, such as one
% locked by another program, is "not read")
bytes = zeros(0, 1, 'uint8');
flagRead = false;
fileID = fopen(fileName, 'r');
if fileID < 0
    return;
end
closeFile = onCleanup(@() fclose(fileID));
try
    if fseek(fileID, 0, 'eof') ~= 0
        return;
    end
    numBytes = ftell(fileID);
    frewind(fileID);
    bytes = fread(fileID, Inf, '*uint8');
    flagRead = numBytes >= 0 && numel(bytes) == numBytes;
catch
    bytes = zeros(0, 1, 'uint8');
    flagRead = false;
end
end % Ends fcn_INTERNAL_readBytes

%% fcn_INTERNAL_row
function names = fcn_INTERNAL_row(names)
% A list of names as a 1 x N cell array (1 x 0 when there is none)
names = reshape(names, 1, []);
if isempty(names)
    names = cell(1, 0);
end
end % Ends fcn_INTERNAL_row
