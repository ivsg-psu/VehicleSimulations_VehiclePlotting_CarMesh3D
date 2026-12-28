function [fingerprints, info] = fcn_CarMesh3D_recordFingerprints(folder, options)
% fcn_CarMesh3D_recordFingerprints
% One fingerprint for each file of a vehicle's folder that the process
% watches: the five inputs of the build (the label edits, the face flips,
% the script, the parameters, the raw mesh) and the built mesh. A
% fingerprint is of what the file HOLDS, not of the file: saving the same
% values again, a copy, or a git pull gives the same fingerprint; any
% change of the values gives a different one. So "did this change?" is
% answered by comparing fingerprints, never file times (decision D003).
%
% This is a layer-1 function ("the vehicle record") of the process design
% (Documents/Documentation_CarMesh3D_processStructure.md, sections 4.2 and
% 11.9): it opens no window, reads no preference and writes no file. It
% works the fingerprints out as the main window does today
% (fcn_INTERNAL_buildInputs and fcn_INTERNAL_fileFingerprint in
% fcn_CarMesh3D_main), so the two give the same values for the same
% folder.
%
% How each kind of file is fingerprinted (fcn_CarMesh3D_fingerprint):
%   'text'  (the script): its text, with line endings ignored.
%   'data'  (a .mat file): each variable's name and values.
%   'flips' (the face flips): as 'data', without who saved them and when.
% A file that is missing gives '' (empty text). A file that cannot be read
% as its kind gives the fingerprint of its bytes, so a change still shows.
%
% A FILE THAT IS THERE AND CANNOT BE READ HAS NO FINGERPRINT (ruling RL38
% of the design file): a file that cannot be opened, a file whose bytes
% cannot all be read (the number of bytes read is compared with the
% file's length: a file locked by another program opens and gives none),
% and a file of no bytes at all. Each gives '' and is named in the second
% output, info.Unreadable. It never stops this function with an error,
% and it never gets the fingerprint of "no bytes". SO '' ALONE DOES NOT
% MEAN "MISSING": a caller that must tell missing from unreadable reads
% info.Exists and info.Readable. "Readable" here means only that the
% file's bytes could be read: whether they are a good file of its kind is
% fcn_CarMesh3D_recordFiles' question.
%
% Speed: every file is read and fingerprinted at every call, and nothing
% is kept in memory between calls. So a change is always seen, also one
% that leaves the file's size and time the same, and no file time is ever
% used (constraint AC5 holds with no exception). Measured on 2026-12-27
% on all 34 vehicles of the library: a whole folder takes about 0.03 s,
% the slowest 0.09 s. (Until then a file over 1 MB had its fingerprint
% kept while its time and size stayed the same; that saved at most
% 0.06 s a folder and could miss such a change. Decision D019.)
%
% FORMAT:
%
%       [fingerprints, info] = fcn_CarMesh3D_recordFingerprints(folder, (FlagFresh=flagFresh), (FigNum=figNum))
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
%      FlagFresh: no longer does anything: every call reads every file
%      (see "Speed" above). It is still accepted, true or false, so that
%      a call written before 2026-12-27 keeps working. Default false.
%
%      FigNum: not used (no plot); -1 for fast mode (FlagFresh is not
%      checked; the folder is checked in every mode).
%
% OUTPUTS:
%
%      fingerprints: a structure with one field per file, each a 1 x 64
%      char array, or '' when the file is missing or cannot be read:
%           Labels:     labelEdits_<ID>.mat
%           Flips:      faceFlips_<ID>.mat
%           Script:     script_CarMesh3D_vehicle_<ID>.m
%           Parameters: vehicleParameters_<ID>.mat
%           RawMesh:    rawMesh_<ID>.mat
%           Mesh:       vehicleMesh_<ID>.mat (the built mesh)
%
%      info: a structure:
%           Exists: a structure of true/false with the same six fields:
%               the file is there
%           Readable: a structure of true/false with the same six
%               fields: the file is there and all its bytes were read
%               (false for a missing file, a file that cannot be opened
%               or read, and a file of no bytes)
%           Unreadable: the fields whose file is there and not readable,
%               a 1 x N cell array of field names in the order above
%               (1 x 0 when there is none)
%           Names: a structure with the same six fields: each file's
%               name inside the folder (the one home of these names:
%               fcn_CarMesh3D_recordFolderFingerprint takes them from
%               here)
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_fingerprint
%
% EXAMPLES:
%
%       fingerprints = fcn_CarMesh3D_recordFingerprints(demoFiles.Folder);
%
%       See the script: script_test_fcn_CarMesh3D_recordFingerprints.m
%       for a full test suite.
%
% This function was written on 2026_12_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_recordFingerprints
%   % * First write (drafted with Claude): layer 1 of the process design,
%   %   % the contract of its section 11.9. The code is that of
%   %   % fcn_CarMesh3D_main's fcn_INTERNAL_buildInputs and
%   %   % fcn_INTERNAL_fileFingerprint, which stay in main until the main
%   %   % window is switched over (plan step P5)
%   % * The memo for files over 1 MB removed (drafted with Claude;
%   %   % decision D019): every file is read at every call. FlagFresh is
%   %   % still accepted and does nothing
%   % * A file that is there and cannot be read has no fingerprint and
%   %   % stops nothing (drafted with Claude; ruling RL38): new second
%   %   % output info, with Exists, Readable, Unreadable and Names. Until
%   %   % now a file that could not be opened stopped the function, and
%   %   % one that opened and gave no bytes got the fingerprint of nothing

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_recordFingerprints
%   % * fcn_CarMesh3D_main to call this function in place of its own copy
%   %   % (plan step P5)

arguments
    folder
    options.FlagFresh = false   % Does nothing now; kept so older calls work
    options.FigNum = []         % Not used; -1 for fast mode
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
% The folder is checked in every mode, fast mode too, as in the writers
% of this layer: a missing or empty folder name is an error.
[folder, vehicleID] = fcn_INTERNAL_folderAndID(folder);

if 0==flag_max_speed
    if flag_check_inputs
        % Check the FlagFresh input
        if ~(isscalar(options.FlagFresh) && (islogical(options.FlagFresh) || isnumeric(options.FlagFresh)))
            error('CarMesh3D:badInput', 'FlagFresh must be true or false.');
        end
    end
end

%% Main code starts here

% EDIT HERE: the files that are fingerprinted. One row per file: the
% field of the output, the file's name (%s is the vehicle's ID), and its
% kind ('text', 'data' or 'flips'; see the header). The first five are
% the build's inputs, in the order fcn_CarMesh3D_main lists them.
watchedFiles = { ...
    'Labels',     'labelEdits_%s.mat',               'data'; ...
    'Flips',      'faceFlips_%s.mat',                'flips'; ...
    'Script',     'script_CarMesh3D_vehicle_%s.m',   'text'; ...
    'Parameters', 'vehicleParameters_%s.mat',        'data'; ...
    'RawMesh',    'rawMesh_%s.mat',                  'data'; ...
    'Mesh',       'vehicleMesh_%s.mat',              'data'};
% End of EDIT HERE

fingerprints = struct();
flagsExist = struct();
flagsReadable = struct();
shortNames = struct();
unreadable = cell(1, 0);
for ith_file = 1:size(watchedFiles, 1)
    fieldName = watchedFiles{ith_file, 1};
    shortName = sprintf(watchedFiles{ith_file, 2}, vehicleID);
    [fingerprints.(fieldName), flagsExist.(fieldName), flagsReadable.(fieldName)] = ...
        fcn_INTERNAL_fileFingerprint(fullfile(folder, shortName), watchedFiles{ith_file, 3});
    shortNames.(fieldName) = shortName;
    if flagsExist.(fieldName) && ~flagsReadable.(fieldName)
        unreadable{end+1} = fieldName; %#ok<AGROW>
    end
end
info = struct('Exists', flagsExist, 'Readable', flagsReadable, 'Unreadable', {unreadable}, 'Names', shortNames);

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

%% fcn_INTERNAL_fileFingerprint
function [fingerprint, flagExists, flagReadable] = fcn_INTERNAL_fileFingerprint(fileName, kind)
% The fingerprint of what one file holds ('' when it is missing, and when
% it is there and cannot be read), whether the file is there, and whether
% its bytes could be read. This is fcn_CarMesh3D_main's function of the
% same name, with two changes: nothing is kept in memory, so the file is
% read at every call (decision D019); and the file's bytes are read
% first, so a file that cannot be opened or read, or that holds no byte,
% has no fingerprint and stops nothing (ruling RL38).
fingerprint = '';
flagReadable = false;
flagExists = isfile(fileName);
if ~flagExists
    return;
end
[bytes, flagRead] = fcn_INTERNAL_readBytes(fileName);
if ~flagRead || isempty(bytes)
    return;
end
flagReadable = true;

try
    if strcmp(kind, 'text')
        % (a script: its text, with the carriage returns taken out, so
        % Windows and Unix line endings give the same fingerprint)
        fingerprint = fcn_CarMesh3D_fingerprint(strrep(fileread(fileName), char(13), ''));
    else
        contents = load(fileName);
        if strcmp(kind, 'flips') && isfield(contents, 'faceFlips') && isstruct(contents.faceFlips)
            % (who saved the flips and when is not part of what they are)
            contents.faceFlips = rmfield(contents.faceFlips, intersect(fieldnames(contents.faceFlips), {'Who', 'SavedOn'}));
        end
        % (each variable by its name and its values; getByteStreamFromArray
        % turns any MATLAB value, a table or a structure too, into its
        % bytes, the same for the same values)
        names = sort(fieldnames(contents));
        parts = cell(1, 2*numel(names));
        for ith_name = 1:numel(names)
            parts{2*ith_name - 1} = names{ith_name};
            parts{2*ith_name} = getByteStreamFromArray(contents.(names{ith_name}));
        end
        fingerprint = fcn_CarMesh3D_fingerprint(parts);
    end
catch
    % (it cannot be read as its kind: the file's bytes, read above, so a
    % change still shows)
    fingerprint = fcn_CarMesh3D_fingerprint(bytes);
end
end % Ends fcn_INTERNAL_fileFingerprint

%% fcn_INTERNAL_readBytes
function [bytes, flagRead] = fcn_INTERNAL_readBytes(fileName)
% The file's bytes (a column), and true when the file opened and EVERY
% byte of it was read: the number of bytes read is compared with the
% file's length, so a file that opens and gives up part-way, such as one
% locked by another program, is "not read". Nothing here can stop with an
% error.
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
