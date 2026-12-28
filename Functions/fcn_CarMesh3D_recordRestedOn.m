function [record, info] = fcn_CarMesh3D_recordRestedOn(folder, kind, options)
% fcn_CarMesh3D_recordRestedOn
% Reads, and writes when given Fingerprints, a small record of the
% fingerprints that something rested on at the moment it was saved. Later,
% comparing the record with the fingerprints as they are now says whether
% the thing still stands on what it was made against: no file time is
% compared (decision D003).
%
% There are three such records, one per kind:
%   'stage1': what the stage-1 cache (cache\stage1_mesh.mat) was made from
%       at a build: the face flips, the raw mesh, the script and the
%       parameters (decision D021, ruling RL69). The file is
%       checks\stage1RestedOn_<ID>.mat.
%   'flips': what the saved face flips were saved against: the "covers"
%       fingerprint of the labels, and any others the caller gives
%       (decisions D020 and D027, contract point CG18). The file is
%       checks\flipsRestedOn_<ID>.mat inside the folder, so it travels
%       with the flips. It is NOT put inside the flips file,
%       faceFlips_<ID>.mat: a new field there would change the flips' own
%       fingerprint, and the flips' writer refuses extra fields.
%   'start': what a working copy started from: the library's fingerprints
%       when the copy was made (decision D023). The file is
%       workingCopyStart_<ID>.mat, directly in the folder. It belongs
%       ONLY in a working copy. This function does not know which folder
%       is the library (a layer-1 function is given a folder and looks
%       nowhere else), so it writes the record into any folder it is
%       given: KEEPING IT OUT OF THE LIBRARY IS THE CALLER'S JOB (an
%       action of layer 4, which knows which folder is which, and which
%       must also leave the file out when a working copy is committed to
%       the library).
%
% This is the one reader and the one writer of those three files in layer 1
% ("the vehicle record") of the process design
% (Documents/Documentation_CarMesh3D_processStructure.md, sections 4.2 and
% 11.9). It opens no window, reads no preference, writes only inside the
% folder given, and uses no file time. Each file holds one variable,
% restedOn, a structure with Kind, Fingerprints, When and Who.
%
% The writer's rules (as the others of this layer):
%   1. Fingerprints that are not a scalar structure whose every field is
%      a row of text are refused: nothing is written, and info.Refused
%      says why.
%   2. It skips a write that changes nothing: the file is left untouched
%      (its When and Who stay as they were) when it already holds exactly
%      these Fingerprints: the same fields with the same text.
%   3. A file that is there but cannot be read as a record is not written
%      over (refused: a person looks at it first).
%   4. When it writes, it stamps When with the time, and adds one line to
%      the journal (fcn_CarMesh3D_recordJournal). If the journal cannot
%      be written, the record is saved all the same.
%   5. It makes the checks folder when that is missing, never the
%      vehicle's folder.
%   6. After saving it reads the file back: the write counts
%      (info.FlagWritten) only when the file then holds what was given.
%      If it does not, FlagWritten is false, info.Refused says so, and no
%      journal line is added.
%
% A known limit: the record does not say WHICH flips it belongs to. If
% the flips are saved again and this record is not, the record left
% behind still reads as a good record, of the older flips. So a caller
% that saves flips should put the flips' own fingerprint into
% Fingerprints too (for example Flips=...): a record whose Flips is not
% the fingerprint of the flips file as it is now was left by an older
% save.
%
% FORMAT:
%
%       [record, info] = fcn_CarMesh3D_recordRestedOn(folder, kind, (Fingerprints=fingerprints), (Who=name), (FigNum=figNum))
%
% INPUTS:
%
%      folder: a vehicle's folder: its own, a working copy or a demo copy.
%      The folder's name is the vehicle's ID. The folder must exist: a
%      missing or empty folder name is an error in every mode, fast mode
%      too (error CarMesh3D:noFolder).
%
%      kind: which record: 'flips', 'start' or 'stage1' (see above; the list
%      is the EDIT HERE block in the code). Any other kind is an error in every
%      mode (CarMesh3D:badInput): without it there is no file to name.
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Fingerprints: what the thing rested on: a scalar structure whose
%      every field is a row of text (a char row vector; '' is allowed,
%      for "no file"). The field names are the caller's: for 'flips', for
%      example, struct('Covers', coversFingerprint); for 'start', the
%      structure fcn_CarMesh3D_recordFingerprints returns for the library
%      folder. Not given (or []): the record is only read.
%
%      Who: who saved it: one row of text (char), a string scalar, or
%      empty. Default (and for empty): the computer's user name. Anything
%      else (two rows of text, a number) is an error in every mode
%      (CarMesh3D:badInput), given before anything is written. A caller
%      in a window must pass Who: today's windows write the initials set
%      in Shared GUI settings, not the Windows user name.
%
%      FigNum: not used (no plot); -1 for fast mode (the folder, the
%      kind, Who and the writer's rules are checked in every mode, so
%      fast mode skips nothing here).
%
% OUTPUTS:
%
%      record: the record the file holds now (after the write, if one was
%      made): a structure with
%           Kind: 'flips', 'start' or 'stage1'
%           Fingerprints: the structure that was given when it was saved
%           When: when it was saved, as text, 'yyyy-mm-dd HH:MM:SS'
%           Who: who saved it
%      [] when there is no file, or when it cannot be read as a record of
%      this kind.
%
%      info: a structure:
%           Exists: true when the file is there (after this call)
%           Readable: true when it can be read as a record of this kind
%               (false also when there is no file)
%           FlagWritten: true when this call wrote the record
%           Refused: why what was given was not written ('' when it was
%               written, when nothing needed writing, or when nothing
%               was given)
%           FlagJournalWritten: true when this call added its line to the
%               journal. False with FlagWritten true means the record
%               was saved and the journal could not be written (it is
%               open in another program, or cannot be read): a warning
%               was given by fcn_CarMesh3D_recordJournal, and the caller
%               may add the line later. Recording the same fingerprints
%               again does not add it: that write is skipped.
%           File: the record's file, as a full name (there or not)
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_fingerprint, fcn_CarMesh3D_recordJournal
%
% EXAMPLES:
%
%       % (coversFingerprint: the "covers" fingerprint of the labels,
%       % worked out by the caller from the labeled mesh, decision D027;
%       % flipsFingerprint: the flips' own, fingerprints.Flips of
%       % fcn_CarMesh3D_recordFingerprints)
%       record = fcn_CarMesh3D_recordRestedOn(demoFiles.Folder, 'flips', ...
%           Fingerprints=struct('Covers', coversFingerprint, 'Flips', flipsFingerprint));
%
%       See the script: script_test_fcn_CarMesh3D_recordRestedOn.m
%       for a full test suite.
%
% This function was written on 2026_12_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_recordRestedOn
%   % * First write (drafted with Claude): layer 1 of the process design;
%   %   % the two records that decisions D020, D023 and D027 and contract
%   %   % point CG18 (section 11.9) need
%   % * After review (drafted with Claude): Who is checked in every mode,
%   %   % before any write; the save is read back, and counts as written
%   %   % only when the file holds what was given; the header's example
%   %   % records Covers; the known limit (which flips) written down
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_recordRestedOn
%   % * A third kind, 'stage1': what the stage-1 cache was made from
%   %   % (ruling RL69; drafted with Claude)

% TO-DO:
%
% (none)

arguments
    folder
    kind
    options.Fingerprints = []   % What the thing rested on; [] (not given) to only read
    options.Who = ''            % Who saved it; '' for the computer's user name
    options.FigNum = []         % Not used; -1 for fast mode
end

%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if the FigNum option is given
% a value of -1, which is not a valid figure number.
% (In this function every check holds in every mode, so flag_max_speed
% and flag_check_inputs are set as in every IVSG function and then gate
% nothing: hence the note to the Code Analyzer on the next line.)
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
% MATLAB's current folder.
[folder, vehicleID] = fcn_INTERNAL_folderAndID(folder);

% EDIT HERE: the kinds of record. One row per kind: its name, its file
% inside the folder (%s is the vehicle's ID; a forward slash stands for a
% subfolder), and the journal's words for a save of it.
recordKinds = { ...
    'flips', 'checks/flipsRestedOn_%s.mat',   'flips rested-on recorded'; ...
    'start', 'workingCopyStart_%s.mat',       'working copy start recorded'; ...
    'stage1', 'checks/stage1RestedOn_%s.mat', 'stage-1 cache rested-on recorded'};
% End of EDIT HERE

% The kind is checked in every mode too: it names the file
ith_kind = [];
if ischar(kind) || (isstring(kind) && isscalar(kind))
    kind = char(kind);
    ith_kind = find(strcmp(recordKinds(:, 1), kind), 1);
end
if isempty(ith_kind)
    error('CarMesh3D:badInput', 'kind must be one of: %s.', strjoin(recordKinds(:, 1)', ', '));
end

% Who is checked in every mode too, and before anything is written: a
% Who that the journal cannot take (two rows of text, a number) would
% otherwise save the record and then stop with an error at the journal
% line, and a second try would be skipped as "the same", so the journal
% line would be lost. It must be one row of text (char), a string scalar,
% or empty.
who = options.Who;
flagGoodWho = (ischar(who) && (isrow(who) || isempty(who))) || (isstring(who) && isscalar(who) && ~ismissing(who));
if ~flagGoodWho
    error('CarMesh3D:badInput', 'Who must be one row of text (or a string scalar, or empty).');
end
who = char(who);
if isempty(who)
    who = fcn_INTERNAL_userName();
end
% (the Fingerprints are checked by the writer's own rule below, which
% refuses and says why; it holds in fast mode too. So flag_max_speed and
% flag_check_inputs gate nothing in this function.)

%% Main code starts here

shortName = strrep(strrep(recordKinds{ith_kind, 2}, '%s', vehicleID), '/', filesep);
recordFile = fullfile(folder, shortName);
recordFolder = fileparts(recordFile);

% Read the record as it is
[record, flagExists, flagReadable] = fcn_INTERNAL_readRecord(recordFile, kind);
flagWritten = false;
flagJournalWritten = false;
refused = '';

% Write? ([] means no fingerprints were given)
flagGiven = ~(isnumeric(options.Fingerprints) && isempty(options.Fingerprints));
if flagGiven
    [fingerprints, refused] = fcn_INTERNAL_checkFingerprints(options.Fingerprints);
    if isempty(refused) && flagExists && ~flagReadable
        refused = 'The record''s file is there but cannot be read: it is not written over. Look at the file first.';
    end
    % (written only when the file does not already hold exactly these)
    if isempty(refused) && ~(flagReadable && isequal(record.Fingerprints, fingerprints))
        before = '';
        if flagReadable
            before = fcn_INTERNAL_recordFingerprint(kind, record.Fingerprints);
        end
        restedOn = struct('Kind', kind, 'Fingerprints', fingerprints, ...
            'When', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), 'Who', who);
        % (the checks folder is made when missing; the vehicle's folder
        % is there: it was checked above)
        if ~isfolder(recordFolder)
            mkdir(recordFolder);
        end
        % (a save that fails, a file open in another program or a full
        % disk, is not an error here: the read-back below says so)
        saveProblem = '';
        try
            save(recordFile, 'restedOn');
        catch saveError
            saveProblem = saveError.message;
        end
        % (read back: what is returned is what the file holds, and the
        % write counts only when the file now holds what was given, as
        % fcn_CarMesh3D_recordFaceFlips checks its save)
        [record, flagExists, flagReadable] = fcn_INTERNAL_readRecord(recordFile, kind);
        flagWritten = flagReadable && isequal(record.Fingerprints, fingerprints) ...
            && strcmp(record.When, restedOn.When) && strcmp(record.Who, restedOn.Who);
        if flagWritten
            % (a journal that cannot be written is a warning there, and a
            % flag here: the record is saved all the same)
            [~, journalInfo] = fcn_CarMesh3D_recordJournal(folder, Action=recordKinds{ith_kind, 3}, File=shortName, ...
                Before=before, After=fcn_INTERNAL_recordFingerprint(kind, fingerprints), Who=who, FigNum=-1);
            flagJournalWritten = journalInfo.FlagWritten;
        else
            refused = strtrim(sprintf('The record could not be saved, or the file does not hold what was given when it is read back: it does not count as written. %s', saveProblem));
        end
    end
end

info = struct('Exists', flagExists, 'Readable', flagReadable, 'FlagWritten', flagWritten, 'Refused', refused, ...
    'FlagJournalWritten', flagJournalWritten, 'File', fullfile(fcn_INTERNAL_fullPath(folder), shortName));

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

%% fcn_INTERNAL_checkFingerprints
function [fingerprints, refused] = fcn_INTERNAL_checkFingerprints(given)
% The fingerprints as they are saved, or why they are refused. They must
% be a scalar structure whose every field is a row of text (char). An
% empty text of any shape is saved as '', so that the same fingerprints
% always compare as the same.
fingerprints = [];
refused = '';
if ~isstruct(given)
    refused = 'Fingerprints must be a structure with one fingerprint (text) in each field: nothing was written.';
    return;
end
if ~isscalar(given)
    refused = 'Fingerprints must be ONE structure (a scalar), not an array of them: nothing was written.';
    return;
end
names = fieldnames(given);
for ith_name = 1:numel(names)
    value = given.(names{ith_name});
    if ~(ischar(value) && (isrow(value) || isempty(value)))
        refused = sprintf('The fingerprint %s is not a row of text (char): nothing was written.', names{ith_name});
        return;
    end
    if isempty(value)
        given.(names{ith_name}) = '';
    end
end
fingerprints = given;
end % Ends fcn_INTERNAL_checkFingerprints

%% fcn_INTERNAL_readRecord
function [record, flagExists, flagReadable] = fcn_INTERNAL_readRecord(recordFile, kind)
% The record the file holds ([] when there is no file or it cannot be
% read), whether the file is there, and whether it could be read as a
% record of this kind: it loads, and its restedOn is a scalar structure
% with Kind (this kind), Fingerprints (as the writer takes them), When
% and Who
record = [];
flagReadable = false;
flagExists = isfile(recordFile);
if ~flagExists
    return;
end
try
    loaded = load(recordFile);
    if ~(isfield(loaded, 'restedOn') && isstruct(loaded.restedOn) && isscalar(loaded.restedOn) ...
            && all(isfield(loaded.restedOn, {'Kind', 'Fingerprints', 'When', 'Who'})))
        return;
    end
    saved = loaded.restedOn;
    [fingerprints, refused] = fcn_INTERNAL_checkFingerprints(saved.Fingerprints);
    if ~isempty(refused) || ~(ischar(saved.Kind) && strcmp(saved.Kind, kind)) || ~ischar(saved.When) || ~ischar(saved.Who)
        return;
    end
    record = struct('Kind', saved.Kind, 'Fingerprints', fingerprints, 'When', saved.When, 'Who', saved.Who);
    flagReadable = true;
catch
    % (not a MAT file, or damaged: not readable)
    record = [];
end
end % Ends fcn_INTERNAL_readRecord

%% fcn_INTERNAL_recordFingerprint
function fingerprint = fcn_INTERNAL_recordFingerprint(kind, fingerprints)
% One fingerprint of a record, for the journal: its kind, then each
% field's name and text, in the order of the names (when it was saved and
% by whom do not count)
names = sort(fieldnames(fingerprints));
parts = cell(1, 1 + 2*numel(names));
parts{1} = kind;
for ith_name = 1:numel(names)
    parts{2*ith_name} = names{ith_name};
    parts{2*ith_name + 1} = fingerprints.(names{ith_name});
end
fingerprint = fcn_CarMesh3D_fingerprint(parts);
end % Ends fcn_INTERNAL_recordFingerprint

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
