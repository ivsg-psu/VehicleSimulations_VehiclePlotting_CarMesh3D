function fingerprints = fcn_CarMesh3D_recordFingerprints(folder, options)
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
% Speed: a large file's fingerprint (over 1 MB: the meshes) is kept in
% memory while the file's time and size stay the same, so it is read once
% and not at every call. Small files (the edits, the script) are read at
% every call: they are the files a person changes, and reading them is
% quick. The kept values are only a memo: FlagFresh=true, or
% "clear fcn_CarMesh3D_recordFingerprints", gives the same result
% (constraint AC5), with one limit, the same as the main window's memo
% today: a large file given other values with exactly the same size and
% the same file time is not noticed until FlagFresh=true is used. (Saving
% a file changes its time, so this takes a file put back by hand or by a
% tool that keeps file times.)
%
% FORMAT:
%
%       fingerprints = fcn_CarMesh3D_recordFingerprints(folder, (FlagFresh=flagFresh), (FigNum=figNum))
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
%      FlagFresh: true to read every file again, using nothing kept in
%      memory. Default false.
%
%      FigNum: not used (no plot); -1 for fast mode (FlagFresh is not
%      checked; the folder is checked in every mode).
%
% OUTPUTS:
%
%      fingerprints: a structure with one field per file, each a 1 x 64
%      char array, or '' when the file is missing:
%           Labels:     labelEdits_<ID>.mat
%           Flips:      faceFlips_<ID>.mat
%           Script:     script_CarMesh3D_vehicle_<ID>.m
%           Parameters: vehicleParameters_<ID>.mat
%           RawMesh:    rawMesh_<ID>.mat
%           Mesh:       vehicleMesh_<ID>.mat (the built mesh)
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

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_recordFingerprints
%   % * fcn_CarMesh3D_main to call this function in place of its own copy
%   %   % (plan step P5)

arguments
    folder
    options.FlagFresh = false   % True to use nothing kept in memory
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
% A file larger than this (bytes) has its fingerprint kept in memory
memoMinBytes = 1e6;
% End of EDIT HERE

fingerprints = struct();
for ith_file = 1:size(watchedFiles, 1)
    fileName = fullfile(folder, sprintf(watchedFiles{ith_file, 2}, vehicleID));
    fingerprints.(watchedFiles{ith_file, 1}) = fcn_INTERNAL_fileFingerprint(fileName, watchedFiles{ith_file, 3}, ...
        logical(options.FlagFresh), memoMinBytes);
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
function fingerprint = fcn_INTERNAL_fileFingerprint(fileName, kind, flagFresh, memoMinBytes)
% The fingerprint of what one file holds ('' when it is missing). This is
% fcn_CarMesh3D_main's function of the same name, with two changes: the
% memo can be passed by (flagFresh), and it is used only for large files.
persistent kept
if isempty(kept)
    kept = containers.Map('KeyType', 'char', 'ValueType', 'any');
end
fingerprint = '';
if ~isfile(fileName)
    return;
end

% The memo: the fingerprint kept for this file at this time and size
listing = dir(fileName);
flagMemo = listing.bytes > memoMinBytes;
key = sprintf('%s|%s|%.10f|%d', kind, fileName, listing.datenum, listing.bytes);
if flagMemo && ~flagFresh && isKey(kept, key)
    fingerprint = kept(key);
    return;
end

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
    % (it cannot be read as its kind: the file's bytes, so a change still
    % shows)
    fileID = fopen(fileName, 'r');
    bytes = fread(fileID, Inf, '*uint8');
    fclose(fileID);
    fingerprint = fcn_CarMesh3D_fingerprint(bytes);
end

if flagMemo
    if kept.Count > 200
        remove(kept, kept.keys);   % (a session's worth; never grows without end)
    end
    kept(key) = fingerprint;
end
end % Ends fcn_INTERNAL_fileFingerprint
