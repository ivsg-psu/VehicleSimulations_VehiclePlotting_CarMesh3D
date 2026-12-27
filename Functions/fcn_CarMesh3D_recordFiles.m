function [files, info] = fcn_CarMesh3D_recordFiles(folder, options)
% fcn_CarMesh3D_recordFiles
% Says, for each file of a vehicle's folder that the process knows,
% whether the file is there (Exists) and whether it can be read as its
% kind (Readable). It returns NOTHING of what any file holds: only true
% and false. So code that gathers the state of a folder can know that the
% journal is there and readable without ever reading the journal's
% content (contract point CG2 of the process design: constraint AC5
% forbids the state from being read out of the journal).
%
% This is a layer-1 function ("the vehicle record") of the process design
% (Documents/Documentation_CarMesh3D_processStructure.md, sections 4.2 and
% 11.9): it opens no window, reads no preference, writes no file, looks
% only inside the folder given (never in the library), and uses no file
% time. It does not call fcn_CarMesh3D_recordJournal or
% fcn_CarMesh3D_meshHistory, so it may be called from layer 3, where a
% call to the journal's reader is not allowed.
%
% What "readable as its kind" means here, for each kind of file (the list
% of files, with the kind of each, is the EDIT HERE block in the code):
%   'text' (the script): the file opens and its bytes can be read.
%   'csv' (the two lamp files): it opens, and its first line names the
%       columns the file's reader needs (fcn_CarMesh3D_lampFunctions reads
%       the columns Unit, Default and Source; fcn_CarMesh3D_lampSources
%       needs none, so for it the file only has to open).
%   'journal': it opens and its first line is the journal's header line,
%       Time,Who,Action,Details (the test fcn_CarMesh3D_recordJournal
%       makes), or the file is empty (a journal with no line yet). Only
%       that first line is read, and it is not kept: no line of the
%       journal is read, kept or returned.
%   'mat': MATLAB can list the file's variables, and the list holds the
%       variable the file's readers load, of the right class. Some files
%       follow their own reader's rule: the label edits and the review
%       answers are readable when the variable is absent, and not readable
%       only when it is there with the wrong class (as
%       fcn_CarMesh3D_recordLabelEdits and fcn_CarMesh3D_recordAnswers
%       take them); the parameters file is readable when it holds a
%       structure and no structure in it is empty
%       (fcn_CarMesh3D_loadVehicleSpec takes the first structure and
%       refuses an empty one; which one is "first" is not known from the
%       list, so one empty structure is enough for "not readable").
%   'flips' (the face flips): the file is small, so it is loaded, and the
%       test is that of its own reader, fcn_CarMesh3D_recordFaceFlips:
%       faceFlips is a scalar structure with Points and Normals. What was
%       loaded is dropped: nothing of it is returned.
%
% How a 'mat' file is tested: with whos('-file', ...), which reads only
% the list of the file's variables (names, classes and sizes), not their
% values. Why: the raw mesh, the built mesh, the detail levels and the
% stage-1 cache are large, and loading them only to say "readable" would
% cost seconds per folder and would bring their content into this
% function. What this gives up: whos does not read the values, so a file
% whose list of variables is whole but whose data is damaged further in
% reads as readable here and fails when it is loaded; and it cannot look
% inside a variable.
%
% SO DO NOT OVER-TRUST Readable: the output Checked says, for each file,
% how deep the test went ('content', 'variables', 'header' or 'opens').
% For the three meshes (RawMesh, Mesh, Stage1) Readable only says that
% the file lists the right variable as a structure. The real test of a
% mesh is fcn_CarMesh3D_meshForm's: the variable is a scalar structure
% with Vertices and Faces (for the stage-1 cache, cacheOutputs.vehicleMesh
% is), reported in its output source. A caller that needs to know that a
% mesh can be used must combine the flags here with that source.
%
% FORMAT:
%
%       [files, info] = fcn_CarMesh3D_recordFiles(folder, (FigNum=figNum))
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
%      FigNum: not used (no plot); -1 for fast mode (the folder is
%      checked in every mode, so fast mode skips nothing here).
%
% OUTPUTS:
%
%      files: a structure with three fields, Exists, Readable and Checked.
%      Exists and Readable are each a structure of true/false, and
%      Checked a structure of words, all with these fields, in this
%      order:
%           Script:        script_CarMesh3D_vehicle_<ID>.m
%           Parameters:    vehicleParameters_<ID>.mat
%           RawMesh:       rawMesh_<ID>.mat
%           LabelEdits:    labelEdits_<ID>.mat
%           FaceFlips:     faceFlips_<ID>.mat
%           LampFunctions: lampFunctions_<ID>.csv
%           LampSources:   lampFunctionsSources_<ID>.csv
%           Mesh:          vehicleMesh_<ID>.mat (the built mesh)
%           Levels:        vehicleLevels_<ID>.mat (the detail levels)
%           Outline:       vehicleOutline_<ID>.mat
%           Journal:       meshHistory_<ID>.csv
%           Answers:       checks\review_<ID>.mat
%           BuildRecord:   checks\buildInputs_<ID>.mat
%           Stage1:        cache\stage1_mesh.mat
%      Readable is false for a file that is missing.
%      Checked says how deep the test behind Readable looks for that file
%      (the same word whether or not the file is there):
%           'content':   the file is loaded and what it holds is tested
%                        as its own reader tests it (FaceFlips)
%           'variables': only the list of the .mat file's variables is
%                        read: names, classes, sizes (Parameters, RawMesh,
%                        LabelEdits, Mesh, Levels, Outline, Answers,
%                        BuildRecord, Stage1)
%           'header':    only the first line is read, for the column
%                        names (LampFunctions, Journal)
%           'opens':     the file opens and can be read; nothing in it is
%                        tested (Script, LampSources)
%
%      info: a structure:
%           Folder: the folder, as a full path
%           ID: the vehicle's ID (the folder's name)
%           NumExist: how many of the files are there
%           NumReadable: how many of them can be read as their kind
%
% DEPENDENCIES:
%
%      (none)
%
% EXAMPLES:
%
%       [files, info] = fcn_CarMesh3D_recordFiles(demoFiles.Folder);
%
%       See the script: script_test_fcn_CarMesh3D_recordFiles.m
%       for a full test suite.
%
% This function was written on 2026_12_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_recordFiles
%   % * First write (drafted with Claude): layer 1 of the process design;
%   %   % closes contract point CG2 of its section 11.9 (Exists and
%   %   % Readable for the journal with none of its content)
%   % * After review (drafted with Claude): the face flips are tested as
%   %   % their own reader tests them (loaded; Points and Normals); a
%   %   % parameters file with an empty structure is not readable; new
%   %   % output field Checked, how deep each file's test looks

% TO-DO:
%
% (none)

arguments
    folder
    options.FigNum = []     % Not used; -1 for fast mode
end

%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if the FigNum option is given
% a value of -1, which is not a valid figure number.
% (In this function the one check there is, the folder, holds in every
% mode, so flag_max_speed and flag_check_inputs are set as in every IVSG
% function and then gate nothing: hence the note to the Code Analyzer on
% the next line.)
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
% The folder is checked in every mode, fast mode too, as in every
% function of this layer: a missing or empty folder name is an error.
[folder, vehicleID] = fcn_INTERNAL_folderAndID(folder);

%% Main code starts here

% EDIT HERE: the files of a vehicle's folder that the process knows. One
% row per file:
%   1. the field of the outputs;
%   2. the file's name inside the folder (%s is the vehicle's ID; a
%      forward slash stands for a subfolder);
%   3. its kind: 'text', 'csv', 'journal', 'mat' or 'flips' (see the
%      header);
%   4. what it must hold: for 'mat' and 'flips', the variable; for 'csv'
%      and 'journal', the column names its first line must have, with
%      commas between them ('' for none);
%   5. for 'mat', the variable's class ('' for any class);
%   6. for 'mat', the rule: 'must' (the variable must be there),
%      'ifPresent' (readable without the variable; not readable when it
%      is there with another class), 'anyOfClass' (a variable of the
%      class in column 5 must be there, and none of that class may be
%      empty; column 4 is not used).
% How deep each test looks (the output Checked) follows from the kind:
% 'flips' is 'content'; 'mat' is 'variables'; 'journal', and 'csv' with
% columns named, is 'header'; 'text', and 'csv' with no column named, is
% 'opens'.
% Each name and variable is the one the code reads today (the function
% named at the end of the row).
knownFiles = { ...
    'Script',        'script_CarMesh3D_vehicle_%s.m',   'text',    '',                         '',       '';           ... % fcn_CarMesh3D_recordFingerprints
    'Parameters',    'vehicleParameters_%s.mat',        'mat',     '',                         'struct', 'anyOfClass'; ... % fcn_CarMesh3D_loadVehicleSpec: the first structure in the file
    'RawMesh',       'rawMesh_%s.mat',                  'mat',     'rawMesh',                  'struct', 'must';       ... % fcn_CarMesh3D_meshForm
    'LabelEdits',    'labelEdits_%s.mat',               'mat',     'labelEditsAfterSimplify',  'cell',   'ifPresent';  ... % fcn_CarMesh3D_recordLabelEdits
    'FaceFlips',     'faceFlips_%s.mat',                'flips',   'faceFlips',                '',       '';           ... % fcn_CarMesh3D_recordFaceFlips: loaded, a scalar structure with Points and Normals
    'LampFunctions', 'lampFunctions_%s.csv',            'csv',     'Unit,Default,Source',      '',       '';           ... % fcn_CarMesh3D_lampFunctions
    'LampSources',   'lampFunctionsSources_%s.csv',     'csv',     '',                         '',       '';           ... % fcn_CarMesh3D_lampSources: it fills in any column that is missing
    'Mesh',          'vehicleMesh_%s.mat',              'mat',     'vehicleMesh',              'struct', 'must';       ... % fcn_CarMesh3D_meshForm
    'Levels',        'vehicleLevels_%s.mat',            'mat',     'detailLevels',             '',       'must';       ... % fcn_CarMesh3D_loadDetailLevels (the name: fcn_CarMesh3D_findVehicleFiles)
    'Outline',       'vehicleOutline_%s.mat',           'mat',     'vehicleOutline',           '',       'must';       ... % fcn_CarMesh3D_loadOutline2D (the name: fcn_CarMesh3D_findVehicleFiles)
    'Journal',       'meshHistory_%s.csv',              'journal', 'Time,Who,Action,Details',  '',       '';           ... % fcn_CarMesh3D_recordJournal
    'Answers',       'checks/review_%s.mat',            'mat',     'vvAnswers',                'table',  'ifPresent';  ... % fcn_CarMesh3D_recordAnswers
    'BuildRecord',   'checks/buildInputs_%s.mat',       'mat',     'buildInputs',              'struct', 'must';       ... % fcn_CarMesh3D_recordBuildInputs
    'Stage1',        'cache/stage1_mesh.mat',           'mat',     'cacheOutputs',             'struct', 'must'};          % fcn_CarMesh3D_meshForm
% End of EDIT HERE

flagsExist = struct();
flagsReadable = struct();
wordsChecked = struct();
numExist = 0;
numReadable = 0;
for ith_file = 1:size(knownFiles, 1)
    fieldName = knownFiles{ith_file, 1};
    shortName = strrep(strrep(knownFiles{ith_file, 2}, '%s', vehicleID), '/', filesep);
    fileName = fullfile(folder, shortName);
    flagExists = isfile(fileName);
    flagReadable = false;
    % How deep this file's test looks (the same word, file or no file)
    switch knownFiles{ith_file, 3}
        case 'flips'
            wordsChecked.(fieldName) = 'content';
        case 'mat'
            wordsChecked.(fieldName) = 'variables';
        case 'journal'
            wordsChecked.(fieldName) = 'header';
        case 'csv'
            if isempty(knownFiles{ith_file, 4})
                wordsChecked.(fieldName) = 'opens';
            else
                wordsChecked.(fieldName) = 'header';
            end
        otherwise   % ('text')
            wordsChecked.(fieldName) = 'opens';
    end
    if flagExists
        switch knownFiles{ith_file, 3}
            case 'mat'
                flagReadable = fcn_INTERNAL_matReadable(fileName, knownFiles{ith_file, 4}, knownFiles{ith_file, 5}, knownFiles{ith_file, 6});
            case 'flips'
                flagReadable = fcn_INTERNAL_flipsReadable(fileName, knownFiles{ith_file, 4});
            case 'text'
                flagReadable = fcn_INTERNAL_textReadable(fileName);
            case 'csv'
                flagReadable = fcn_INTERNAL_headerReadable(fileName, knownFiles{ith_file, 4}, false);
            case 'journal'
                flagReadable = fcn_INTERNAL_headerReadable(fileName, knownFiles{ith_file, 4}, true);
        end
    end
    flagsExist.(fieldName) = flagExists;
    flagsReadable.(fieldName) = flagReadable;
    numExist = numExist + flagExists;
    numReadable = numReadable + flagReadable;
end
files = struct('Exists', flagsExist, 'Readable', flagsReadable, 'Checked', wordsChecked);
info = struct('Folder', fcn_INTERNAL_fullPath(folder), 'ID', vehicleID, 'NumExist', numExist, 'NumReadable', numReadable);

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

%% fcn_INTERNAL_matReadable
function flagReadable = fcn_INTERNAL_matReadable(fileName, variableName, className, rule)
% True when MATLAB can list the variables of the .mat file and the list
% passes the file's rule (see the EDIT HERE block). Only the names and
% classes of the variables are read (whos), never their values.
flagReadable = false;
try
    listed = whos('-file', fileName);
catch
    return;   % (not a MAT file, or damaged)
end
names = {listed.name};
classes = {listed.class};
switch rule
    case 'anyOfClass'
        % (one of that class is there, and none of that class is empty:
        % the reader takes the first one and refuses an empty one, and
        % which one is first is not known from this list)
        match = strcmp(classes, className);
        flagEmpty = arrayfun(@(oneVariable) prod(oneVariable.size) == 0, listed(:)');
        flagReadable = any(match) && ~any(flagEmpty(match));
    case 'ifPresent'
        match = strcmp(names, variableName);
        flagReadable = ~any(match) || isempty(className) || all(strcmp(classes(match), className));
    otherwise   % ('must')
        match = strcmp(names, variableName);
        flagReadable = any(match) && (isempty(className) || all(strcmp(classes(match), className)));
end
end % Ends fcn_INTERNAL_matReadable

%% fcn_INTERNAL_flipsReadable
function flagReadable = fcn_INTERNAL_flipsReadable(fileName, variableName)
% True when the face flips file can be read as its own reader reads it
% (fcn_CarMesh3D_recordFaceFlips, fcn_INTERNAL_readFlips): it loads, and
% its variable is a scalar structure with Points and Normals. The file is
% small, so it is loaded; what was loaded is dropped here.
flagReadable = false;
try
    loaded = load(fileName);
    flagReadable = isfield(loaded, variableName) && isstruct(loaded.(variableName)) && isscalar(loaded.(variableName)) ...
        && isfield(loaded.(variableName), 'Points') && isfield(loaded.(variableName), 'Normals');
catch
    % (not a MAT file, or damaged: not readable)
end
end % Ends fcn_INTERNAL_flipsReadable

%% fcn_INTERNAL_textReadable
function flagReadable = fcn_INTERNAL_textReadable(fileName)
% True when the file opens and its bytes can be read. What was read is
% dropped here: nothing of it leaves this function.
flagReadable = false;
fileID = fopen(fileName, 'r');
if fileID < 0
    return;
end
closeFile = onCleanup(@() fclose(fileID));
try
    fread(fileID, Inf, '*uint8');
    flagReadable = true;
catch
    % (it opened but could not be read)
end
end % Ends fcn_INTERNAL_textReadable

%% fcn_INTERNAL_headerReadable
function flagReadable = fcn_INTERNAL_headerReadable(fileName, neededColumns, flagExact)
% True when the file opens and its FIRST line names the columns needed.
% neededColumns is their names with commas between them ('' for none).
% flagExact true (the journal): the first line must be exactly those
% columns in that order, as fcn_CarMesh3D_recordJournal tests it, and an
% empty file passes (a journal with no line yet). flagExact false (a lamp
% file): the columns must be among those of the first line. Only the
% first line is read, and it is dropped here: no row of the file is read.
flagReadable = false;
fileID = fopen(fileName, 'r');
if fileID < 0
    return;
end
closeFile = onCleanup(@() fclose(fileID));
try
    firstLine = fgetl(fileID);
catch
    return;   % (it opened but could not be read)
end
if ~ischar(firstLine)
    % (an empty file: a journal with no line yet; for a lamp file, good
    % only when no column is needed)
    flagReadable = flagExact || isempty(neededColumns);
    return;
end
firstLine(firstLine == char(65279)) = [];   % (a byte-order mark some editors add)
firstLine = strrep(strtrim(firstLine), '"', '');
if flagExact
    flagReadable = strcmp(firstLine, neededColumns);
elseif isempty(neededColumns)
    flagReadable = true;
else
    flagReadable = all(ismember(strsplit(neededColumns, ','), strtrim(strsplit(firstLine, ','))));
end
end % Ends fcn_INTERNAL_headerReadable
