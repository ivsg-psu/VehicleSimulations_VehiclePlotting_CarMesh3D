function [flips, info] = fcn_CarMesh3D_recordFaceFlips(folder, options)
% fcn_CarMesh3D_recordFaceFlips
% Reads a vehicle folder's face flips, faceFlips_<ID>.mat, and writes
% them when given new ones. The face flips are the faces a person turned
% to point outward (in fcn_CarMesh3D_fixFaceDirections), each saved by
% where the face is (its center) and the way it should point (its
% normal); the build replays them (fcn_CarMesh3D_applyFaceFlips).
%
% This is the one reader and the one writer of that file in layer 1 ("the
% vehicle record") of the process design
% (Documents/Documentation_CarMesh3D_processStructure.md, sections 4.2 and
% 11.9). It opens no window, reads no preference, and writes only inside
% the folder given. The file's format is today's: one variable,
% faceFlips, a structure with Points (N x 3), Normals (N x 3), NumFaces
% (the size of the mesh they were saved on), Who and SavedOn. So the
% face-direction window, the build and this function can use the same
% file.
%
% The writer's rules (the contract, section 11.9):
%   1. It refuses flips that break the file's rule, and says why in
%      info.Refused: not a structure with Points, Normals and NumFaces;
%      Points and Normals that are not numbers in N x 3 with the same N,
%      or that hold a NaN or an Inf;
%      NumFaces that is not one number; a field the file does not have.
%   2. It skips a write that changes nothing: the file is left untouched
%      when it already holds the same Points, Normals and NumFaces (who
%      saved them and when do not count, as in the window today).
%   3. When it writes, it stamps SavedOn with the time, reads the file
%      back, and adds one line to the journal
%      (fcn_CarMesh3D_recordJournal). The write counts (info.FlagWritten)
%      only when the file read back holds the flips given, as the window
%      checks today; if it does not, info.Refused says the save failed
%      and the journal line says "face flips save failed".
%   4. A file that is there but cannot be read is not written over.
%   A list of no flips (0 x 3) is written as it is: the window does so
%   today.
%
% FORMAT:
%
%       [flips, info] = fcn_CarMesh3D_recordFaceFlips(folder, (Flips=flips), (Who=name), (FigNum=figNum))
%
% INPUTS:
%
%      folder: a vehicle's folder: its own, a working copy or a demo copy.
%      The folder's name is the vehicle's ID. The folder must exist: a
%      missing or empty folder name is an error in every mode, fast mode
%      too (error CarMesh3D:noFolder). This function never makes the
%      vehicle's folder.
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Flips: the flips to write, a structure with Points, Normals and
%      NumFaces (Who and SavedOn may be there too; SavedOn is set by the
%      writer). Not given (or []): the file is only read.
%
%      Who: who is saving, kept in the file and in the journal. Default:
%      the Who of Flips if it has one, else the computer's user name. A
%      caller in a window must pass Who: today's window writes the
%      initials set in Shared GUI settings, not the Windows user name.
%
%      FigNum: not used (no plot); -1 for fast mode (Who is not checked;
%      the folder and the writer's rules are checked in every mode).
%
% OUTPUTS:
%
%      flips: the flips the file holds now (after the write, if one was
%      made), as saved. With no file, or a file that cannot be read: a
%      structure of no flips (Points and Normals 0 x 3, NumFaces [], Who
%      and SavedOn '').
%
%      info: a structure:
%           Exists: true when the file is there
%           Readable: true when it loads and its flips are a structure
%               with Points and Normals (false also when there is no
%               file)
%           NumSaved: how many flips it holds (as
%               fcn_CarMesh3D_applyFaceFlips counts them)
%           Fingerprint: the fingerprint of what the file holds ('' with
%               no file), as fcn_CarMesh3D_recordFingerprints gives it
%               (who and when do not count)
%           FlagWritten: true when this call wrote the file
%           Refused: why the flips given were not written ('' when they
%               were written, when nothing needed writing, or when none
%               were given)
%           FlagJournalWritten: true when this call added its line to the
%               journal. False with FlagWritten true means the flips
%               were saved and the journal could not be written (it is
%               open in another program, or cannot be read): a warning
%               was given by fcn_CarMesh3D_recordJournal, and the caller
%               may add the line later. Saving the same flips again does
%               not add it: that write is skipped.
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_recordFingerprints, fcn_CarMesh3D_recordJournal
%
% EXAMPLES:
%
%       [flips, info] = fcn_CarMesh3D_recordFaceFlips(demoFiles.Folder);
%
%       See the script: script_test_fcn_CarMesh3D_recordFaceFlips.m
%       for a full test suite.
%
% This function was written on 2026_12_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_recordFaceFlips
%   % * First write (drafted with Claude): layer 1 of the process design,
%   %   % the contract of its section 11.9. The reading and writing are
%   %   % those of fcn_CarMesh3D_fixFaceDirections (its saveFlips and
%   %   % fcn_INTERNAL_sameFlips), which keeps its own until that window is
%   %   % switched over (plan step P5)

% TO-DO:
%
% (none)

arguments
    folder
    options.Flips = []      % The flips to write; [] (not given) to only read
    options.Who = ''        % Who is saving; '' for Flips.Who, else the user name
    options.FigNum = []     % Not used; -1 for fast mode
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
% The folder is checked in every mode, fast mode too: with a missing or
% empty folder name a write would land in MATLAB's current folder.
[folder, vehicleID] = fcn_INTERNAL_folderAndID(folder);

if 0==flag_max_speed
    if flag_check_inputs
        % Check the Who input
        if ~(ischar(options.Who) || (isstring(options.Who) && isscalar(options.Who)))
            error('CarMesh3D:badInput', 'Who must be text.');
        end
        % (the Flips are checked by the writer's own rules below, which
        % refuse and say why; they hold in fast mode too)
    end
end

%% Main code starts here

shortName = sprintf('faceFlips_%s.mat', vehicleID);
flipsFile = fullfile(folder, shortName);

% Read the file as it is
[flips, flagExists, flagReadable] = fcn_INTERNAL_readFlips(flipsFile);
flagWritten = false;
flagJournalWritten = false;
refused = '';
fingerprintNow = [];   % ([]: not worked out yet)

% Write? ([] means no flips were given)
flagGiven = ~(isnumeric(options.Flips) && isempty(options.Flips));
if flagGiven
    newFlips = options.Flips;
    refused = fcn_INTERNAL_whyRefused(newFlips, flagExists, flagReadable);
    % (written only when the flips change: the same faces turned the same
    % way on a mesh of the same size leave the file as it is, as the
    % window does today; decision D003)
    if isempty(refused) && ~(flagReadable && fcn_INTERNAL_sameFlips(flips, newFlips))
        who = char(options.Who);
        if isempty(who) && isfield(newFlips, 'Who')
            who = char(newFlips.Who);
        end
        if isempty(who)
            who = fcn_INTERNAL_userName();
        end
        before = fcn_CarMesh3D_recordFingerprints(folder, FigNum=-1);
        % (the file's five fields, in the order the window saves them)
        faceFlips = struct('Points', newFlips.Points, 'Normals', newFlips.Normals, 'NumFaces', newFlips.NumFaces, ...
            'Who', who, 'SavedOn', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
        save(flipsFile, 'faceFlips');
        after = fcn_CarMesh3D_recordFingerprints(folder, FigNum=-1);
        fingerprintNow = after.Flips;
        % (read back: the file must hold what was meant to be saved, as
        % the window checks today; and what is returned is what the file
        % holds)
        [flips, flagExists, flagReadable] = fcn_INTERNAL_readFlips(flipsFile);
        flagWritten = flagReadable && fcn_INTERNAL_sameFlips(flips, newFlips);
        action = 'face flips saved';
        if ~flagWritten
            action = 'face flips save failed';
            refused = 'The flips were saved, but the file read back does not hold them: the save failed. Look at the file, and save again.';
        end
        % (a journal that cannot be written is a warning there, and a
        % flag here: the flips are saved all the same)
        [~, journalInfo] = fcn_CarMesh3D_recordJournal(folder, Action=action, File=shortName, ...
            Before=before.Flips, After=after.Flips, Who=who, FigNum=-1);
        flagJournalWritten = journalInfo.FlagWritten;
    end
end

if isempty(fingerprintNow)
    fingerprintsNow = fcn_CarMesh3D_recordFingerprints(folder, FigNum=-1);
    fingerprintNow = fingerprintsNow.Flips;
end
% (how many flips: as fcn_CarMesh3D_applyFaceFlips counts them)
numSaved = 0;
if size(flips.Points, 1) == size(flips.Normals, 1)
    numSaved = size(flips.Points, 1);
end
info = struct('Exists', flagExists, 'Readable', flagReadable, 'NumSaved', numSaved, 'Fingerprint', fingerprintNow, ...
    'FlagWritten', flagWritten, 'Refused', refused, 'FlagJournalWritten', flagJournalWritten);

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
% exist, or has no name (a drive's root): this function never makes the
% vehicle's folder, and never writes into MATLAB's current folder by
% mistake.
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

%% fcn_INTERNAL_readFlips
function [flips, flagExists, flagReadable] = fcn_INTERNAL_readFlips(flipsFile)
% The flips the file holds (a structure of no flips when there is no
% file or it cannot be read), whether the file is there, and whether it
% could be read: it loads, and its faceFlips is a structure with Points
% and Normals
flips = struct('Points', zeros(0,3), 'Normals', zeros(0,3), 'NumFaces', [], 'Who', '', 'SavedOn', '');
flagReadable = false;
flagExists = isfile(flipsFile);
if ~flagExists
    return;
end
try
    loaded = load(flipsFile);
    if isfield(loaded, 'faceFlips') && isstruct(loaded.faceFlips) && isscalar(loaded.faceFlips) ...
            && isfield(loaded.faceFlips, 'Points') && isfield(loaded.faceFlips, 'Normals')
        flagReadable = true;
        flips = loaded.faceFlips;
    end
catch
    % (not a MAT file, or damaged: not readable)
end
end % Ends fcn_INTERNAL_readFlips

%% fcn_INTERNAL_sameFlips
function flagSame = fcn_INTERNAL_sameFlips(oldFlips, newFlips)
% True when the two hold the same flips: the same faces (Points), turned
% the same way (Normals), on a mesh of the same size. Who saved them and
% when do not count (fcn_CarMesh3D_fixFaceDirections, fcn_INTERNAL_sameFlips)
flagSame = isfield(oldFlips, 'NumFaces') && isequal(oldFlips.Points, newFlips.Points) ...
    && isequal(oldFlips.Normals, newFlips.Normals) && isequal(oldFlips.NumFaces, newFlips.NumFaces);
end % Ends fcn_INTERNAL_sameFlips

%% fcn_INTERNAL_whyRefused
function refused = fcn_INTERNAL_whyRefused(newFlips, flagExists, flagReadable)
% Why these flips are not written ('' when they may be)
refused = '';
fileFields = {'Points', 'Normals', 'NumFaces', 'Who', 'SavedOn'};
if ~(isstruct(newFlips) && isscalar(newFlips) && all(isfield(newFlips, {'Points', 'Normals', 'NumFaces'})))
    refused = 'The flips must be one structure with Points, Normals and NumFaces.';
    return;
end
extraFields = setdiff(fieldnames(newFlips), fileFields);
if ~isempty(extraFields)
    refused = sprintf('The flips have a field the file does not have: %s.', strjoin(extraFields, ', '));
    return;
end
flagNumbers = isnumeric(newFlips.Points) && isnumeric(newFlips.Normals) ...
    && ismatrix(newFlips.Points) && ismatrix(newFlips.Normals) ...
    && size(newFlips.Points, 2) == 3 && size(newFlips.Normals, 2) == 3 ...
    && size(newFlips.Points, 1) == size(newFlips.Normals, 1);
if ~flagNumbers
    refused = 'Points and Normals must be numbers in N-by-3, with one normal for each point.';
    return;
end
if ~(all(isfinite(newFlips.Points(:))) && all(isfinite(newFlips.Normals(:))))
    refused = 'Points and Normals must be finite numbers: a NaN or Inf is not a place or a direction.';
    return;
end
if ~(isnumeric(newFlips.NumFaces) && isscalar(newFlips.NumFaces))
    refused = 'NumFaces must be one number: the number of faces of the mesh the flips were saved on.';
    return;
end
if flagExists && ~flagReadable
    refused = 'The face flips file is there but cannot be read: it is not written over. Look at the file first.';
end
end % Ends fcn_INTERNAL_whyRefused

%% fcn_INTERNAL_userName
function name = fcn_INTERNAL_userName()
% The computer's user name (as fcn_CarMesh3D_recordJournal finds it)
name = getenv('USERNAME');
if isempty(name)
    name = getenv('USER');
end
if isempty(name)
    name = 'unknown';
end
end % Ends fcn_INTERNAL_userName
