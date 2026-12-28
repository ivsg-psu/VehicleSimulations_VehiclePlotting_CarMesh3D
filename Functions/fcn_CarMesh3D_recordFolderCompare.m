function [comparison, info] = fcn_CarMesh3D_recordFolderCompare(folder, libraryFolder, options)
% fcn_CarMesh3D_recordFolderCompare
% Says which files of a vehicle folder (a working copy) differ from those
% of another folder of the same vehicle (the library's copy): the files
% that hold something else, the files only the first folder has, and the
% files only the library has. This is what "Save to the library" would
% carry across, and what "is there unfinished work?" asks.
%
% This is a layer-1 function ("the vehicle record") of the process design
% (Documents/Documentation_CarMesh3D_processStructure.md, sections 4.2 and
% 11.9, ruling RL13): it opens no window, reads no preference, writes no
% file, looks only inside the two folders given, and uses no file time.
% It returns file NAMES only, nothing of what a file holds.
%
% THE LISTING AND THE LIST OF WHAT IS LEFT OUT ARE NOT HERE: their one
% home is fcn_CarMesh3D_recordFolderFingerprint, which this function
% calls once for each folder (with FlagListOnly=true). That call also
% gives the six watched files' names and fingerprints
% (fcn_CarMesh3D_recordFingerprints' results, passed on). So the two
% functions cannot disagree about which files a commit carries.
%
% HOW TWO FILES ARE COMPARED: by what they HOLD.
%   - The six files the process watches (the label edits, the face flips,
%     the script, the parameters, the raw mesh and the built mesh): by
%     their fingerprints. So a .mat file saved again with the same values
%     is the SAME (its bytes differ, since a .mat file keeps the time it
%     was saved inside it); the script with other line endings is the
%     same; and face flips saved again by another person are the same
%     (who saved them and when is not part of what the flips are).
%   - Every other file: byte for byte. Two files of different length are
%     different without being read (a different length proves different
%     bytes); two files of the same length are always read and compared,
%     a piece at a time (4 MB pieces: the EDIT HERE block), so two large
%     files are never both held whole in memory.
%     Nothing is ever called "the same" by its length or its time.
%
% A FILE THAT CANNOT BE READ IS NEVER "THE SAME". A file that is in both
% folders and cannot be read in either of them is named in
% info.Unreadable and counts as Changed:
%   - a watched file that fcn_CarMesh3D_recordFingerprints calls
%     unreadable on either side (it cannot be opened, its bytes cannot
%     all be read, or it holds no byte): such a file has no fingerprint,
%     and two files with no fingerprint are NOT compared as equal;
%   - any other file that cannot be opened, or whose bytes cannot all be
%     read, on either side.
% (Two files of different lengths are Changed without being read, so
% they are not tested for this.)
%
% IF THE WATCHED FILES COULD NOT BE FINGERPRINTED AT ALL in one of the
% folders (fcn_CarMesh3D_recordFingerprints stopped), this is SAID:
% info.FlagByFingerprint is false and info.ByFingerprintReason says why.
% The watched files are then compared byte for byte like the rest, so a
% watched .mat file saved again with the same values counts as changed
% (the main window's rule; an answer that errs toward "changed", never
% toward "the same").
%
% WHAT IS LEFT OUT, in BOTH folders, and listed in comparison.Skipped so
% that nothing is hidden (the list is fcn_CarMesh3D_recordFolderFingerprint's):
%   - everything in the folder cache\ (the build's caches);
%   - the journal: every file whose name starts with meshHistory_;
%   - the build log: every file named buildLog.txt;
%   - the start record, workingCopyStart_<ID>.mat, directly in the folder
%     (it belongs to the working copy and must never reach the library:
%     decision D023, contract point CG27).
%
% WHERE THE RULE COMES FROM, AND WHERE THIS DIFFERS. This is the main
% window's own function, fcn_INTERNAL_changedFiles in fcn_CarMesh3D_main
% (with fcn_INTERNAL_sameFile), which stays there until the main window is
% switched over (plan step P5). The main window's list is, in this
% function's words, Changed and OnlyInFolder together. The differences,
% each on purpose:
%   1. THE WATCHED FILES ARE COMPARED BY VALUE, NOT BY BYTES. The main
%      window compares every file by its bytes, so for a watched .mat
%      file saved again with the same values the main window says
%      "changed" and this function says "the same". This is a known and
%      wanted difference (ruling RL13: "by what the files hold").
%      It holds for the six watched files only: any other .mat file saved
%      again with the same values (the outline, the detail levels, the
%      review answers, the build record) still counts as changed here, as
%      in the main window, because it is compared by its bytes.
%   2. THE START RECORD IS LEFT OUT (CG27). The main window leaves out
%      the cache, the journal and the build log only, so it would list a
%      start record as a changed file and a commit would copy it into
%      the library.
%   3. FILES ONLY THE LIBRARY HAS are reported (OnlyInLibrary). The main
%      window lists the working copy's files only, and does not notice a
%      file that was removed from the working copy.
%   4. The main window compares the lengths from a folder listing first,
%      as this function does for the files compared by bytes; neither
%      uses a file time. The main window reads both files whole.
%   5. A folder that does not exist: the main window gives an empty list
%      for a missing working copy; here a missing folder is an error
%      (CarMesh3D:noFolder), as in every function of this layer.
%   6. A file that cannot be read stops the main window's function with
%      an error; here it is Changed and named (see above).
%   7. Two files whose names differ only in capitals are the same file
%      here on every computer (as on Windows); the main window goes by
%      the computer's own rule.
%
% FORMAT:
%
%       [comparison, info] = fcn_CarMesh3D_recordFolderCompare(folder, libraryFolder, (FigNum=figNum))
%
% INPUTS:
%
%      folder: a vehicle's folder, usually its working copy. The folder's
%      name is the vehicle's ID. The folder must exist: a missing or
%      empty folder name is an error in every mode, fast mode too (error
%      CarMesh3D:noFolder).
%
%      libraryFolder: the folder it is compared with, usually the
%      library's copy of the same vehicle. It must exist (the same error),
%      and its name must be the same ID (error CarMesh3D:badInput, in
%      every mode): the watched files are named by the ID, so two
%      folders of different names could not be compared file by file.
%      This function never finds the library by itself.
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      FigNum: not used (no plot); -1 for fast mode (both folders are
%      checked in every mode, so fast mode skips nothing here).
%
% OUTPUTS:
%
%      comparison: a structure. Each list is a 1 x N cell array of file
%      names relative to the folder, as the folder spells them (a file in
%      a subfolder as checks\name), sorted; 1 x 0 when empty:
%           Changed: the files in both folders that hold something else,
%               or that could not be read
%           OnlyInFolder: the files only the folder has
%           OnlyInLibrary: the files only the library folder has
%           Skipped: the files left out of the comparison, of either
%               folder
%           NumCompared: how many files are in both folders and were
%               compared (changed or not)
%           FlagSame: true when Changed, OnlyInFolder and OnlyInLibrary
%               are all empty
%
%      info: a structure:
%           Folder, LibraryFolder: the two folders, as full paths
%           ID: the vehicle's ID (the folders' name)
%           ByFingerprint: the files, of those in both folders, that were
%               compared by fingerprint (the watched files, when both
%               could be read); the rest were compared byte for byte
%           Unreadable: the files in both folders that could not be read
%               in one of them (they are in Changed)
%           FlagByFingerprint: true when the watched files' fingerprints
%               could be asked for in both folders; false when
%               fcn_CarMesh3D_recordFingerprints stopped in one of them
%               (the watched files were then compared by bytes)
%           ByFingerprintReason: why FlagByFingerprint is false; ''
%               when it is true
%           SkippedInFolder, SkippedInLibrary: Skipped, by folder
%           SkipRules: the rules of what is left out, as text (one row
%               per rule: its kind and its name)
%           ChunkBytes: the size of the pieces files are read in when
%               they are compared by bytes
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_recordFolderFingerprint (which calls
%      fcn_CarMesh3D_recordFingerprints)
%
% EXAMPLES:
%
%       comparison = fcn_CarMesh3D_recordFolderCompare(workFolder, vehicleFolder);
%
%       See the script: script_test_fcn_CarMesh3D_recordFolderCompare.m
%       for a full test suite.
%
% This function was written on 2026_12_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_recordFolderCompare
%   % * First write (drafted with Claude): layer 1 of the process design,
%   %   % ruling RL13 of its section 11.9 and contract point CG27. The
%   %   % rule is that of fcn_CarMesh3D_main's fcn_INTERNAL_changedFiles,
%   %   % which stays in main until the main window is switched over
%   %   % (plan step P5), with the differences listed in the header
%   % * After review (drafted with Claude; rulings RL34 and RL38): the
%   %   % listing, the list of what is left out and the watched files'
%   %   % names now come from fcn_CarMesh3D_recordFolderFingerprint (one
%   %   % list in one place); a watched file that cannot be read on
%   %   % either side is Changed and named, never "the same"; when the
%   %   % watched files cannot be fingerprinted at all this is said
%   %   % (FlagByFingerprint, ByFingerprintReason); files compared by
%   %   % bytes are read a piece at a time

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_recordFolderCompare
%   % * fcn_CarMesh3D_main to call this function in place of its own copy
%   %   % (plan step P5)

arguments
    folder
    libraryFolder
    options.FigNum = []     % Not used; -1 for fast mode
end

%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if the FigNum option is given
% a value of -1, which is not a valid figure number.
% (In this function the checks there are, of the two folders, hold in
% every mode, so flag_max_speed and flag_check_inputs are set as in every
% IVSG function and then gate nothing: hence the note to the Code Analyzer
% on the next line.)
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
% The two folders are checked in every mode, fast mode too, as in every
% function of this layer: a missing or empty folder name is an error, and
% so are two folders of different names (two different vehicles).
[folder, vehicleID] = fcn_INTERNAL_folderAndID(folder);
[libraryFolder, libraryID] = fcn_INTERNAL_folderAndID(libraryFolder);
if ~strcmp(vehicleID, libraryID)
    error('CarMesh3D:badInput', 'The two folders must be of the same vehicle: "%s" and "%s" are not the same name.', vehicleID, libraryID);
end

%% Main code starts here

% EDIT HERE: the size of the pieces two files are read in when they are
% compared byte for byte (4 MB): the most that is held of each file at
% one time
chunkBytes = 4 * 1024 * 1024;
% End of EDIT HERE

% Each folder's listing: the files a commit carries, the files left out,
% and the watched files' fingerprints (the one home of all three is
% fcn_CarMesh3D_recordFolderFingerprint)
[~, here] = fcn_CarMesh3D_recordFolderFingerprint(folder, FlagListOnly=true, FigNum=-1);
[~, there] = fcn_CarMesh3D_recordFolderFingerprint(libraryFolder, FlagListOnly=true, FigNum=-1);
folder = here.Folder;
libraryFolder = there.Folder;

% Which files are in both folders (by their plain names: forward
% slashes, small letters)
[flagInBoth, placeThere] = ismember(here.Files, there.Files);
onlyInFolder = sort(here.FilesOnDisk(~flagInBoth));
onlyInLibrary = sort(there.FilesOnDisk(~ismember(there.Files, here.Files)));

% Could the watched files be fingerprinted, in both folders?
flagByFingerprint = here.Watched.FlagRead && there.Watched.FlagRead;
byFingerprintReason = '';
if ~here.Watched.FlagRead
    byFingerprintReason = sprintf('the watched files of the folder could not be fingerprinted: %s', here.Watched.Reason);
elseif ~there.Watched.FlagRead
    byFingerprintReason = sprintf('the watched files of the library folder could not be fingerprinted: %s', there.Watched.Reason);
end

changed = {};
byFingerprint = {};
unreadable = {};
numCompared = 0;
for ith_file = find(flagInBoth(:)')
    name = here.FilesOnDisk{ith_file};
    ith_there = placeThere(ith_file);
    numCompared = numCompared + 1;
    if here.FlagWatched(ith_file) && flagByFingerprint
        % (a watched file: by what it holds. One that could not be read
        % on either side has no fingerprint: it is Changed and named,
        % and two such files are never "the same")
        fieldName = here.WatchedField{ith_file};
        fingerprintHere = here.Watched.Fingerprints.(fieldName);
        fingerprintThere = there.Watched.Fingerprints.(fieldName);
        if ~here.Watched.Readable.(fieldName) || ~there.Watched.Readable.(fieldName) || isempty(fingerprintHere) || isempty(fingerprintThere)
            unreadable{end+1} = name; %#ok<AGROW>
            flagSameFile = false;
        else
            byFingerprint{end+1} = name; %#ok<AGROW>
            flagSameFile = strcmp(fingerprintHere, fingerprintThere);
        end
    elseif here.NumBytes(ith_file) ~= there.NumBytes(ith_there)
        % (different lengths: different bytes, with no need to read them)
        flagSameFile = false;
    else
        % (the same length proves nothing: both are read and compared, a
        % piece at a time)
        [flagSameFile, flagRead] = fcn_INTERNAL_sameBytes(fullfile(folder, name), fullfile(libraryFolder, there.FilesOnDisk{ith_there}), chunkBytes);
        if ~flagRead
            unreadable{end+1} = name; %#ok<AGROW>
            flagSameFile = false;
        end
    end
    if ~flagSameFile
        changed{end+1} = name; %#ok<AGROW>
    end
end

comparison = struct();
comparison.Changed = fcn_INTERNAL_row(sort(changed));
comparison.OnlyInFolder = fcn_INTERNAL_row(onlyInFolder);
comparison.OnlyInLibrary = fcn_INTERNAL_row(onlyInLibrary);
comparison.Skipped = fcn_INTERNAL_row(union(here.SkippedOnDisk, there.SkippedOnDisk));
comparison.NumCompared = numCompared;
comparison.FlagSame = isempty(comparison.Changed) && isempty(comparison.OnlyInFolder) && isempty(comparison.OnlyInLibrary);

info = struct();
info.Folder = folder;
info.LibraryFolder = libraryFolder;
info.ID = vehicleID;
info.ByFingerprint = fcn_INTERNAL_row(sort(byFingerprint));
info.Unreadable = fcn_INTERNAL_row(sort(unreadable));
info.FlagByFingerprint = flagByFingerprint;
info.ByFingerprintReason = byFingerprintReason;
info.SkippedInFolder = fcn_INTERNAL_row(sort(here.SkippedOnDisk));
info.SkippedInLibrary = fcn_INTERNAL_row(sort(there.SkippedOnDisk));
info.SkipRules = here.SkipRules;
info.ChunkBytes = chunkBytes;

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

%% fcn_INTERNAL_sameBytes
function [flagSame, flagRead] = fcn_INTERNAL_sameBytes(fileA, fileB, chunkBytes)
% Compares two files byte for byte, a piece at a time, so that at most
% one piece of each is in memory. flagRead is true when both files opened
% and EVERY byte of each was read (the number of bytes read is compared
% with each file's length, so a file that opens and gives up part-way,
% such as one locked by another program, is "not read"). flagSame is
% true only when both were read and hold the same bytes. The comparison
% stops at the first piece that differs (the files are then known to
% differ; whether the rest could be read is not found out, and flagRead
% stays true).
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
    if fseek(fileIDA, 0, 'eof') ~= 0 || fseek(fileIDB, 0, 'eof') ~= 0
        return;
    end
    lengthA = ftell(fileIDA);
    lengthB = ftell(fileIDB);
    frewind(fileIDA);
    frewind(fileIDB);
    if lengthA < 0 || lengthB < 0
        return;
    end
    numReadA = 0;
    numReadB = 0;
    while true
        pieceA = fread(fileIDA, chunkBytes, '*uint8');
        pieceB = fread(fileIDB, chunkBytes, '*uint8');
        numReadA = numReadA + numel(pieceA);
        numReadB = numReadB + numel(pieceB);
        if isempty(pieceA) && isempty(pieceB)
            break;
        end
        if numel(pieceA) == numel(pieceB) && ~isequal(pieceA, pieceB)
            % (both pieces were read whole, and they differ)
            flagRead = true;
            return;
        end
        if numel(pieceA) ~= numel(pieceB)
            break;   % (one file ended, or gave up: settled below by the counts)
        end
    end
    flagRead = numReadA == lengthA && numReadB == lengthB;
    flagSame = flagRead && lengthA == lengthB;
catch
    flagSame = false;
    flagRead = false;
end
end % Ends fcn_INTERNAL_sameBytes

%% fcn_INTERNAL_row
function names = fcn_INTERNAL_row(names)
% A list of names as a 1 x N cell array (1 x 0 when there is none)
names = reshape(names, 1, []);
if isempty(names)
    names = cell(1, 0);
end
end % Ends fcn_INTERNAL_row
