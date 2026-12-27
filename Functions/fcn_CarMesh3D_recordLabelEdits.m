function [edits, info] = fcn_CarMesh3D_recordLabelEdits(folder, options)
% fcn_CarMesh3D_recordLabelEdits
% Reads a vehicle folder's label edits, labelEdits_<ID>.mat, and writes
% them when given new ones. The label edits are the fixes a person made
% to the labels of the downloaded mesh (painted in
% fcn_CarMesh3D_paintLabels); the vehicle's script replays them at every
% build (fcn_CarMesh3D_editLabels).
%
% This is the one reader and the one writer of that file in layer 1 ("the
% vehicle record") of the process design
% (Documents/Documentation_CarMesh3D_processStructure.md, sections 4.2 and
% 11.9). It opens no window, reads no preference, and writes only inside
% the folder given. The file's format is today's: one variable,
% labelEditsAfterSimplify, a cell array with one structure per edit (the
% edits of fcn_CarMesh3D_editLabels). So the painter, the build and this
% function can use the same file.
%
% The writer's rules (the contract, section 11.9):
%   1. It refuses edits that break the file's rule, and says why in
%      info.Refused. Refused: an edit with no picking filter (none of
%      Points, FaceIndices, Region, Material, Group, CurrentPart has a
%      value), because fcn_CarMesh3D_editLabels applies such an edit to
%      EVERY face (work item W027); edits that are not a cell array of
%      structures; and an empty list of edits (see 4).
%   2. It skips a write that changes nothing: the file is left untouched
%      when it already holds exactly these edits.
%   3. When it writes, it adds one line to the journal
%      (fcn_CarMesh3D_recordJournal).
%   4. It never removes or replaces what it cannot account for: a file
%      that is there but cannot be read is not written over, and an empty
%      list of edits is refused. (Today the painter removes the file when
%      no edit is left. Removing a person's file is not done here; that
%      is left for an action of layer 4 to decide.)
%   A name a person gave an edit is kept: the edits are written exactly
%   as given (work item W009).
%
% FORMAT:
%
%       [edits, info] = fcn_CarMesh3D_recordLabelEdits(folder, (Edits=edits), (Who=name), (FigNum=figNum))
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
%      Edits: the edits to write, a cell array of edit structures. Not
%      given (or []): the file is only read. Note that {} is not "not
%      given": it asks to write an empty list, which is refused.
%
%      Who: who is saving, for the journal. Default: the computer's user
%      name. A caller in a window must pass Who: today's windows write
%      the initials set in Shared GUI settings, not the Windows user
%      name.
%
%      FigNum: not used (no plot); -1 for fast mode (Who is not checked;
%      the folder and the writer's rules are checked in every mode).
%
% OUTPUTS:
%
%      edits: the edits the file holds now (after the write, if one was
%      made): a cell array of structures; {} when there is no file, when
%      the file cannot be read, or when it holds no edits.
%
%      info: a structure:
%           Exists: true when the file is there
%           Readable: true when it loads and its edits are a cell array
%               (false also when there is no file)
%           NumEdits: how many edits it holds
%           NumEmptyFilter: how many of them have no picking filter
%           Fingerprint: the fingerprint of what the file holds ('' with
%               no file), as fcn_CarMesh3D_recordFingerprints gives it
%           FlagWritten: true when this call wrote the file
%           Refused: why the edits given were not written ('' when they
%               were written, when nothing needed writing, or when none
%               were given)
%           FlagJournalWritten: true when this call added its line to the
%               journal. False with FlagWritten true means the edits
%               were saved and the journal could not be written (it is
%               open in another program, or cannot be read): a warning
%               was given by fcn_CarMesh3D_recordJournal, and the caller
%               may add the line later. Saving the same edits again does
%               not add it: that write is skipped.
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_recordFingerprints, fcn_CarMesh3D_recordJournal
%
% EXAMPLES:
%
%       [edits, info] = fcn_CarMesh3D_recordLabelEdits(demoFiles.Folder);
%
%       See the script: script_test_fcn_CarMesh3D_recordLabelEdits.m
%       for a full test suite.
%
% This function was written on 2026_12_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_recordLabelEdits
%   % * First write (drafted with Claude): layer 1 of the process design,
%   %   % the contract of its section 11.9. The reading and writing are
%   %   % those of fcn_CarMesh3D_paintLabels (its saveEdits, loadEdits and
%   %   % fcn_INTERNAL_sameEdits), which keeps its own until the painter is
%   %   % switched over (plan step P5)

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_recordLabelEdits
%   % * Who removes the file when no edit is left (today the painter
%   %   % does): to be decided with the layer-4 action that saves edits

arguments
    folder
    options.Edits = []      % The edits to write; [] (not given) to only read
    options.Who = ''        % Who is saving; '' for the computer's user name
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
        % (the Edits are checked by the writer's own rules below, which
        % refuse and say why; they hold in fast mode too)
    end
end

%% Main code starts here

% EDIT HERE: the fields of an edit that pick faces (fcn_CarMesh3D_editLabels,
% fcn_INTERNAL_selectFaces). An edit in which none of them has a value has
% "no picking filter": it would pick every face.
filterFields = {'Points', 'FaceIndices', 'Region', 'Material', 'Group', 'CurrentPart'};
% End of EDIT HERE

shortName = sprintf('labelEdits_%s.mat', vehicleID);
editsFile = fullfile(folder, shortName);

% Read the file as it is
[edits, flagExists, flagReadable] = fcn_INTERNAL_readEdits(editsFile);
flagWritten = false;
flagJournalWritten = false;
refused = '';
fingerprintNow = [];   % ([]: not worked out yet)

% Write? ([] means no edits were given; {} is an empty list, given)
flagGiven = ~(isnumeric(options.Edits) && isempty(options.Edits));
if flagGiven
    newEdits = options.Edits;
    refused = fcn_INTERNAL_whyRefused(newEdits, filterFields, flagExists, flagReadable);
    % (written only when it changes: the same edits leave the file as it
    % is, as the painter does today; decision D003)
    if isempty(refused) && ~(flagReadable && isequal(edits, newEdits))
        before = fcn_CarMesh3D_recordFingerprints(folder, FigNum=-1);
        labelEditsAfterSimplify = newEdits;
        save(editsFile, 'labelEditsAfterSimplify');
        flagWritten = true;
        after = fcn_CarMesh3D_recordFingerprints(folder, FigNum=-1);
        fingerprintNow = after.Labels;
        % (a journal that cannot be written is a warning there, and a
        % flag here: the edits are saved all the same)
        [~, journalInfo] = fcn_CarMesh3D_recordJournal(folder, Action='label edits saved', File=shortName, ...
            Before=before.Labels, After=after.Labels, Who=char(options.Who), FigNum=-1);
        flagJournalWritten = journalInfo.FlagWritten;
        % (read back: what is returned is what the file holds)
        [edits, flagExists, flagReadable] = fcn_INTERNAL_readEdits(editsFile);
    end
end

if isempty(fingerprintNow)
    fingerprintsNow = fcn_CarMesh3D_recordFingerprints(folder, FigNum=-1);
    fingerprintNow = fingerprintsNow.Labels;
end
info = struct('Exists', flagExists, 'Readable', flagReadable, 'NumEdits', numel(edits), ...
    'NumEmptyFilter', nnz(fcn_INTERNAL_isEmptyFilter(edits, filterFields)), 'Fingerprint', fingerprintNow, ...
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

%% fcn_INTERNAL_readEdits
function [edits, flagExists, flagReadable] = fcn_INTERNAL_readEdits(editsFile)
% The edits the file holds ({} when there is no file, when it cannot be
% read, or when it has no edits), whether the file is there, and whether
% it could be read. A file that loads but has no labelEditsAfterSimplify
% in it counts as readable with no edits, as today's readers take it.
edits = {};
flagReadable = false;
flagExists = isfile(editsFile);
if ~flagExists
    return;
end
try
    loaded = load(editsFile);
    if ~isfield(loaded, 'labelEditsAfterSimplify')
        flagReadable = true;
    elseif iscell(loaded.labelEditsAfterSimplify)
        flagReadable = true;
        edits = loaded.labelEditsAfterSimplify;
    end
catch
    % (not a MAT file, or damaged: not readable)
end
end % Ends fcn_INTERNAL_readEdits

%% fcn_INTERNAL_isEmptyFilter
function flagEmpty = fcn_INTERNAL_isEmptyFilter(edits, filterFields)
% True for each edit (a structure) in which no picking field has a value
flagEmpty = false(1, numel(edits));
for ith_edit = 1:numel(edits)
    thisEdit = edits{ith_edit};
    if ~(isstruct(thisEdit) && isscalar(thisEdit))
        continue;   % (not an edit at all: fcn_INTERNAL_whyRefused says so)
    end
    flagHasFilter = false;
    for ith_field = 1:numel(filterFields)
        if isfield(thisEdit, filterFields{ith_field}) && ~isempty(thisEdit.(filterFields{ith_field}))
            flagHasFilter = true;
        end
    end
    flagEmpty(ith_edit) = ~flagHasFilter;
end
end % Ends fcn_INTERNAL_isEmptyFilter

%% fcn_INTERNAL_whyRefused
function refused = fcn_INTERNAL_whyRefused(newEdits, filterFields, flagExists, flagReadable)
% Why these edits are not written ('' when they may be)
refused = '';
if ~iscell(newEdits)
    refused = 'The edits must be a cell array with one structure per edit.';
    return;
end
if isempty(newEdits)
    refused = ['An empty list of edits is not written: today the painter removes the file when no edit is left, ' ...
        'and removing a file is not done by this function.'];
    return;
end
flagStructure = cellfun(@(oneEdit) isstruct(oneEdit) && isscalar(oneEdit), newEdits);
if ~all(flagStructure(:))
    refused = sprintf('Edit %s is not a structure (one structure per edit).', mat2str(find(~flagStructure(:)')));
    return;
end
flagEmpty = fcn_INTERNAL_isEmptyFilter(newEdits, filterFields);
if any(flagEmpty)
    refused = sprintf(['Edit %s has no picking filter (none of %s has a value), so it would be applied to every face ' ...
        '(W027). Nothing was written.'], mat2str(find(flagEmpty)), strjoin(filterFields, ', '));
    return;
end
if flagExists && ~flagReadable
    refused = 'The label edits file is there but cannot be read: it is not written over. Look at the file first.';
end
end % Ends fcn_INTERNAL_whyRefused
