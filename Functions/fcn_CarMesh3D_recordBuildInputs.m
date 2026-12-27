function [buildRecord, info] = fcn_CarMesh3D_recordBuildInputs(folder, options)
% fcn_CarMesh3D_recordBuildInputs
% Reads a vehicle folder's record of its last build,
% checks\buildInputs_<ID>.mat, and writes it when given the inputs of a
% build. The record holds one fingerprint for each input the build read
% (the label edits, the face flips, the script, the parameters, the raw
% mesh) and when it was built. Comparing it with the fingerprints of the
% files as they are now says whether the built mesh is still current, and
% if not, which input changed (decision D003): no file time is compared.
%
% This is the one reader and the one writer of that file in layer 1 ("the
% vehicle record") of the process design
% (Documents/Documentation_CarMesh3D_processStructure.md, sections 4.2 and
% 11.9). It opens no window, reads no preference, and writes only inside
% the folder given. The file's format is today's (fcn_CarMesh3D_main,
% fcn_INTERNAL_writeBuildInputs): one variable, buildInputs, a structure
% with Labels, Flips, Script, Parameters, RawMesh (each a fingerprint, ''
% for a missing file) and BuiltAt (the time, as text). So the main window
% and this function can use the same file.
%
% The writer's rules (the contract, section 11.9):
%   1. Inputs that are not a structure with the five fingerprints as text
%      are an error: nothing is written.
%   2. It skips a write that changes nothing: the file is left untouched
%      (and its BuiltAt stays) when the record already holds the same
%      five fingerprints.
%   3. When it writes, it stamps BuiltAt with the time, and adds one line
%      to the journal (fcn_CarMesh3D_recordJournal).
%   Only the five inputs and BuiltAt are written. Other fields of Inputs,
%   such as the Mesh fingerprint that fcn_CarMesh3D_recordFingerprints
%   also returns, are left out: the file's format is not changed here.
%
% FORMAT:
%
%       [buildRecord, info] = fcn_CarMesh3D_recordBuildInputs(folder, (Inputs=inputs), (FigNum=figNum))
%
% INPUTS:
%
%      folder: a vehicle's folder: its own, a working copy or a demo copy.
%      The folder's name is the vehicle's ID. The folder must exist: a
%      missing or empty folder name is an error in every mode, fast mode
%      too (error CarMesh3D:noFolder). This function never makes the
%      vehicle's folder (it makes the checks folder inside it when that
%      is missing).
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Inputs: the fingerprints of what a build read, a structure with
%      Labels, Flips, Script, Parameters and RawMesh, as
%      fcn_CarMesh3D_recordFingerprints returns. Not given (or []): the
%      record is only read.
%
%      FigNum: not used (no plot); -1 for fast mode (the folder and
%      rule 1 are checked in every mode, so fast mode skips nothing
%      here).
%
%      The journal line's Who is the computer's user name: this function
%      has no Who input (the contract gives it none). A caller in a
%      window that wants the initials of Shared GUI settings in the
%      journal cannot give them here.
%
% OUTPUTS:
%
%      buildRecord: the record the file holds now (after the write, if
%      one was made): the structure buildInputs. [] when there is no
%      file, or when it cannot be read as a record (as the main window
%      takes it today: an unreadable record counts as none).
%
%      info: a structure:
%           FlagWritten: true when this call wrote the record
%           FlagJournalWritten: true when this call added its line to the
%               journal. False with FlagWritten true means the record
%               was saved and the journal could not be written (it is
%               open in another program, or cannot be read): a warning
%               was given by fcn_CarMesh3D_recordJournal, and the caller
%               may add the line later. Recording the same inputs again
%               does not add it: that write is skipped.
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_fingerprint, fcn_CarMesh3D_recordJournal
%
% EXAMPLES:
%
%       fingerprints = fcn_CarMesh3D_recordFingerprints(demoFiles.Folder);
%       buildRecord = fcn_CarMesh3D_recordBuildInputs(demoFiles.Folder, Inputs=fingerprints);
%
%       See the script: script_test_fcn_CarMesh3D_recordBuildInputs.m
%       for a full test suite.
%
% This function was written on 2026_12_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_recordBuildInputs
%   % * First write (drafted with Claude): layer 1 of the process design,
%   %   % the contract of its section 11.9. The reading and writing are
%   %   % those of fcn_CarMesh3D_main (fcn_INTERNAL_changedInputs and
%   %   % fcn_INTERNAL_writeBuildInputs), which keeps its own until the
%   %   % main window is switched over (plan step P5)

% TO-DO:
%
% (none)

arguments
    folder
    options.Inputs = []     % The fingerprints of what a build read; [] (not given) to only read
    options.FigNum = []     % Not used; -1 for fast mode
end

%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if the FigNum option is given
% a value of -1, which is not a valid figure number.
% (In this function the two checks there are, the folder and the Inputs,
% hold in every mode, so flag_max_speed and flag_check_inputs are set as
% in every IVSG function and then gate nothing: hence the note to the
% Code Analyzer on the next line.)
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
% The folder is checked in every mode, fast mode too: with a missing or
% empty folder name a write would make a checks folder, and the file, in
% MATLAB's current folder. (The Inputs are checked by the writer's own
% rule below, in every mode too. So flag_max_speed and flag_check_inputs
% gate nothing in this function.)
[folder, vehicleID] = fcn_INTERNAL_folderAndID(folder);

%% Main code starts here

% EDIT HERE: the inputs of a build, as the record's fields, in the order
% fcn_CarMesh3D_main writes them
inputKinds = {'Labels', 'Flips', 'Script', 'Parameters', 'RawMesh'};
% End of EDIT HERE

checksFolder = fullfile(folder, 'checks');
shortName = fullfile('checks', sprintf('buildInputs_%s.mat', vehicleID));
recordFile = fullfile(folder, shortName);

% Read the record as it is
buildRecord = fcn_INTERNAL_readRecord(recordFile);
info = struct('FlagWritten', false, 'FlagJournalWritten', false);

% Write? ([] means no inputs were given)
flagGiven = ~(isnumeric(options.Inputs) && isempty(options.Inputs));
if flagGiven
    inputs = options.Inputs;
    % (the writer's own check, in fast mode too: a record with a
    % fingerprint missing would make every later comparison wrong)
    flagGood = isstruct(inputs) && isscalar(inputs) && all(isfield(inputs, inputKinds));
    if flagGood
        flagGood = all(cellfun(@(kind) ischar(inputs.(kind)) || (isstring(inputs.(kind)) && isscalar(inputs.(kind))), inputKinds));
    end
    if ~flagGood
        error('CarMesh3D:badInput', 'Inputs must be a structure with a fingerprint (text) in each of: %s.', strjoin(inputKinds, ', '));
    end

    % The new record, and whether the old one already says the same
    buildInputs = struct();
    flagSame = isstruct(buildRecord) && isscalar(buildRecord);
    for ith_kind = 1:numel(inputKinds)
        kind = inputKinds{ith_kind};
        buildInputs.(kind) = char(inputs.(kind));
        flagSame = flagSame && isfield(buildRecord, kind) && isequal(char(buildRecord.(kind)), buildInputs.(kind));
    end
    if ~flagSame
        before = fcn_INTERNAL_recordFingerprint(buildRecord, inputKinds);
        buildInputs.BuiltAt = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'));
        if ~isfolder(checksFolder)
            mkdir(checksFolder);
        end
        save(recordFile, 'buildInputs');
        info.FlagWritten = true;
        % (a journal that cannot be written is a warning there, and a
        % flag here: the record is saved all the same)
        [~, journalInfo] = fcn_CarMesh3D_recordJournal(folder, Action='build inputs recorded', File=shortName, ...
            Before=before, After=fcn_INTERNAL_recordFingerprint(buildInputs, inputKinds), FigNum=-1);
        info.FlagJournalWritten = journalInfo.FlagWritten;
        % (read back: what is returned is what the file holds)
        buildRecord = fcn_INTERNAL_readRecord(recordFile);
    end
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

%% fcn_INTERNAL_readRecord
function buildRecord = fcn_INTERNAL_readRecord(recordFile)
% The record the file holds; [] when there is no file, when it cannot be
% read, or when it holds no buildInputs structure (as fcn_CarMesh3D_main
% reads it: an unreadable record counts as none)
buildRecord = [];
if ~isfile(recordFile)
    return;
end
try
    saved = load(recordFile);
    if isfield(saved, 'buildInputs') && isstruct(saved.buildInputs)
        buildRecord = saved.buildInputs;
    end
catch
    buildRecord = [];
end
end % Ends fcn_INTERNAL_readRecord

%% fcn_INTERNAL_recordFingerprint
function fingerprint = fcn_INTERNAL_recordFingerprint(buildRecord, inputKinds)
% One fingerprint of a record, for the journal: its five fingerprints in
% order ('' when there is no record; when it was built does not count)
fingerprint = '';
if ~(isstruct(buildRecord) && isscalar(buildRecord))
    return;
end
parts = cell(1, numel(inputKinds));
for ith_kind = 1:numel(inputKinds)
    parts{ith_kind} = '';
    if isfield(buildRecord, inputKinds{ith_kind})
        parts{ith_kind} = char(string(buildRecord.(inputKinds{ith_kind})));
    end
end
fingerprint = fcn_CarMesh3D_fingerprint(parts);
end % Ends fcn_INTERNAL_recordFingerprint
