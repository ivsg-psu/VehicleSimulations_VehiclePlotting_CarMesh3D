function [vehicleMesh, source] = fcn_CarMesh3D_meshForm(folder, form, options)
% fcn_CarMesh3D_meshForm
% Returns a named form of a vehicle's mesh for a folder, and says which
% files it was made from. "The mesh" of a vehicle has several forms, and
% before this function each tool loaded its own. Here they have names, and
% one place that loads them.
%
% This is layer 2 ("mesh products") of the process design
% (Documents/Documentation_CarMesh3D_processStructure.md, sections 5 and
% 11.9). It opens no window, reads no preference and writes no file. It
% reads the label edits, the face flips, the fingerprints, the record of
% the last build and the record of what the stage-1 cache was made from
% through layer 1 (the fcn_CarMesh3D_record... functions).
%
% File times and memory: this function reads no file time and keeps
% nothing in memory. Layer 1's fingerprint function
% (fcn_CarMesh3D_recordFingerprints) does both: it reads file times to
% skip reading an unchanged file again, and keeps a memo of the
% fingerprints of files over 1 MB, keyed by the file's size and time. So
% the same folder gives the same mesh on every call, and the same
% source, with one limit that is layer 1's: a file over 1 MB given other
% values with exactly the same size and file time keeps its old entry in
% source.Fingerprints until layer 1 is asked afresh (and, for 'display',
% the comparison with the record of the build uses that same value). The
% memo is tested in layer 1's own test, not here.
%
% THE FORMS (the design file's table 5.1):
%
%   'raw'      the imported mesh, as it came from the download: the
%              variable rawMesh of rawMesh_<ID>.mat.
%   'stage1'   the build's stage-1 mesh (fitted, simplified, faces fixed,
%              before the label edits): cache\stage1_mesh.mat. This is the
%              mesh the label painter and Turn Faces Outward work on
%              (fcn_CarMesh3D_faceDirectionsMesh).
%   'labeled'  'stage1' with the saved label edits applied
%              (fcn_CarMesh3D_editLabels) and the lamps' clear covers
%              found again (fcn_CarMesh3D_findLampCovers), worked out
%              now. These are the two steps the Fit's script takes after
%              its stage 1, and the two fcn_CarMesh3D_meshWithLabelEdits
%              takes. Only the Fit's script finds the covers again there:
%              the template for vehicle scripts does not.
%   'built'    what the last build saved: the variable vehicleMesh of
%              vehicleMesh_<ID>.mat, as it is.
%   'display'  the mesh the viewers show
%              (fcn_CarMesh3D_meshWithLabelEdits): 'built' or 'labeled'
%              (see below), then every face turned to agree with its
%              neighbors (fcn_CarMesh3D_orientFaces), the saved face flips
%              applied again (fcn_CarMesh3D_applyFaceFlips), and the
%              vehicle's lamp functions attached (the field LampFunctions,
%              from fcn_CarMesh3D_lampFunctions).
%
% WHICH MESH 'display' STARTS FROM. The record of the last build
% (checks\buildInputs_<ID>.mat, fcn_CarMesh3D_recordBuildInputs) holds the
% fingerprint of the label edits that build read:
%   - the record's fingerprint equals the label edits' fingerprint now:
%     the built mesh already has them, and 'built' is used;
%   - they differ (edits were saved since the build): 'labeled' is used;
%   - there is no record (a vehicle built before the record existed):
%     'built' is used, and source.BuildRecord says 'none'.
%
% THE NO-RECORD RULE IS A STOPGAP. It departs from the design file's
% section 5.2, which keeps a file-time fallback for a folder with no
% record; no file time may be compared in this layer (constraint AC6),
% and the function that would hold that fallback is not named yet. What
% the stopgap costs: in a folder with no record, a NEW label edit is
% hidden until the next build. Today's loader
% (fcn_CarMesh3D_meshWithLabelEdits) shows it, because the edits' file is
% then newer than the mesh file. This must be settled before any caller
% is switched over to this function (design file, section 11.9, open
% point CG20). The test script holds a case for exactly this state.
%
% A STALE STAGE-1 CACHE IS USED, AND REPORTED (ruling RL69; report-only is
% PROVISIONAL, the lead's default A for open question Q180, until Sean
% answers). After a build, the build action records what the cache was
% made from (checks\stage1RestedOn_<ID>.mat, fcn_CarMesh3D_recordRestedOn,
% kind 'stage1'): the fingerprints of the face flips, the raw mesh, the
% script and the parameters. Where the cache is used ('stage1', 'labeled',
% and 'display' when it starts from 'labeled'), the record is compared
% with those four fingerprints as they are now:
%   - no record that can be read (no file, or a file that is not a good
%     record): nothing is reported;
%   - all four equal: nothing is reported;
%   - any differs, is not in the record, or cannot be worked out now (its
%     file is there and cannot be read): source.FlagStage1Stale is true
%     and source.Stage1StaleInputs names which of Flips, RawMesh, Script
%     and Parameters differ.
% In every one of these the cache is USED AS IT IS: the mesh, and every
% other field of source (Base, FlagFallback, Reason, ...), are what they
% would be with no record at all. Why it is not set aside: only a build
% makes the stage-1 cache again, and a build needs gates 1 and 2, which
% are judged on the stage-1 mesh. Setting the cache aside after the flips
% changed left gates 1 and 2 with no state and nothing but discard
% allowed. The caller is told instead, and decides what to say.
%
% WHEN A MESH, EDITS OR FLIPS FILE IS MISSING OR CANNOT BE READ, this
% function does not stop with an error. The result is the best that can
% be made, and source says what happened:
%   - no stage-1 cache, or one that cannot be read: the built mesh stands
%     in for it ('stage1' and 'labeled'; for 'labeled' the edits are not
%     applied again, since the built mesh holds those of its build).
%     source.FlagFallback is true, source.Base is 'built' and
%     source.Reason says why.
%   - label edits or face flips that are there but cannot be read: they
%     are left out; source.FlagFallback is true and source.Reason says so.
%     ('display' says so for unreadable label edits also when it starts
%     from the built mesh: whether that mesh holds them is then unknown.)
%   - no raw mesh ('raw'), no built mesh ('built', and 'display' when it
%     starts from the built mesh), or neither a stage-1 cache nor a built
%     mesh: vehicleMesh is [] and source.Reason says which file.
% Two things still stop with an error, as they do today: a lamp-functions
% file (lampFunctions_<ID>.csv) that cannot be read as a table, in
% 'display'; and label edits that load as a proper list but hold an edit
% fcn_CarMesh3D_editLabels refuses, in 'labeled'. A folder that does not
% exist is an error too (CarMesh3D:noFolder), as in layer 1.
%
% WHERE THIS DIFFERS FROM TODAY'S LOADERS (each on purpose, or a known
% limit; none of today's loaders is changed yet):
%   1. 'labeled', a stage-1 cache and NO label edits file (every vehicle
%      but the Fit): here, the stage-1 mesh with the lamp covers found
%      again (table 5.1). fcn_CarMesh3D_meshWithLabelEdits with
%      FlagAlways=true gives the BUILT mesh: with no edits it never
%      starts from the stage-1 mesh.
%   2. 'display' with no record of a build: see the stopgap above.
%   3. 'display' never chooses by file times: the same files with other
%      times give the same mesh here, and may not today.
%   4. A stage-1 cache that cannot be read: the built mesh stands in
%      here; fcn_CarMesh3D_faceDirectionsMesh stops with "Unable to read
%      file" (difference DF22 of the design file).
%   5. Label edits saved as a structure array (not a cell array) are
%      applied by today's loader (fcn_CarMesh3D_editLabels takes both);
%      layer 1 calls such a file unreadable, so here they are left out
%      and source says so. No such file has been seen in Data.
%   6. A mesh with no FaceAlpha: fcn_CarMesh3D_meshWithLabelEdits adds
%      one (all ones) whatever its flags; here only 'display' does.
%   7. A set-aside folder (named <ID>_setAside_<time>): the files are
%      looked for under the folder's name, so none is found and the mesh
%      is [] here; today's loaders stop with an error on such a name.
%   8. A missing built mesh: [] and the reason here; an error today.
%   9. The label painter applies only some of the saved edits to its
%      starting mesh (fcn_CarMesh3D_paintLabels, its kept edits); that
%      mesh is neither 'stage1' nor 'labeled'. Its starting mesh, before
%      any edit, is 'stage1'.
%  10. A stale stage-1 cache (above) is used here as
%      fcn_CarMesh3D_faceDirectionsMesh and the label painter use it; only
%      here is the caller told (source.FlagStage1Stale).
%
% FORMAT:
%
%       [vehicleMesh, source] = fcn_CarMesh3D_meshForm(folder, form, (FigNum=figNum))
%
% INPUTS:
%
%      folder: a vehicle's folder: its own, a working copy or a demo copy.
%      The folder's name is the vehicle's ID. A folder given relative to
%      the current folder (a bare name such as '2009_Honda_Fit_Sport') is
%      made a full path first, so every function called here reads that
%      same folder (a bare name handed on would be read as a vehicle ID,
%      and the library's files used). A folder that does not exist is
%      refused in fast mode too (error CarMesh3D:noFolder).
%
%      form: 'raw', 'stage1', 'labeled', 'built' or 'display'.
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      FigNum: not used (no plot); -1 for fast mode (no input checks).
%
% OUTPUTS:
%
%      vehicleMesh: the mesh, a CarMesh3D mesh structure; [] when it
%      cannot be made (source.Reason says why).
%
%      source: a structure:
%           Form: the form asked for
%           Base: the mesh file the result was made from: 'raw', 'stage1'
%               or 'built'; '' when there is no mesh
%           Files: the files that were used, as full paths, one field
%               each: RawMesh, Stage1, Mesh, LabelEdits, FaceFlips,
%               LampFunctions, LampSources, BuildRecord; '' for a file
%               that was not used
%           Fingerprints: the fingerprint of what each used file holds,
%               in the same fields ('' for a file not used). Those of
%               RawMesh, Mesh, LabelEdits and FaceFlips are layer 1's
%               (fcn_CarMesh3D_recordFingerprints). Stage1 is the
%               fingerprint of the mesh read from the cache; the two lamp
%               files' are of their text. BuildRecord is left ''.
%           FlagFallback: true when the mesh is not made the way its form
%               says (see above); Reason says why
%           Reason: why FlagFallback is true, or why there is no mesh; ''
%               otherwise
%           BuildRecord: for 'display', what the record of the last build
%               said: 'labelsSame', 'labelsChanged' or 'none'; '' for the
%               other forms
%           Applied: what was done to the base mesh: FlagLabelEdits,
%               FlagLampCovers, FlagOrientFaces, FlagFaceFlips,
%               FlagLampFunctions (each true or false), NumEdits (label
%               edits applied), NumFacesTurned (by
%               fcn_CarMesh3D_orientFaces) and NumFlipsTurned (by
%               fcn_CarMesh3D_applyFaceFlips)
%           FlagStage1Stale: true when the stage-1 cache was used and its
%               record says it was made from other inputs than the folder
%               holds now (see above; provisional, Q180). False when the
%               cache was not used, and when there is no record to compare
%           Stage1StaleInputs: the names of the inputs that differ, a
%               1 x N cell array of text out of Flips, RawMesh, Script and
%               Parameters; 1 x 0 when FlagStage1Stale is false
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_recordFingerprints, fcn_CarMesh3D_recordLabelEdits,
%      fcn_CarMesh3D_recordFaceFlips, fcn_CarMesh3D_recordBuildInputs,
%      fcn_CarMesh3D_recordRestedOn, fcn_CarMesh3D_editLabels, fcn_CarMesh3D_findLampCovers,
%      fcn_CarMesh3D_orientFaces, fcn_CarMesh3D_applyFaceFlips,
%      fcn_CarMesh3D_lampFunctions, fcn_CarMesh3D_fingerprint
%
% EXAMPLES:
%
%       [vehicleMesh, source] = fcn_CarMesh3D_meshForm(demoFiles.Folder, 'display');
%
%       See the script: script_test_fcn_CarMesh3D_meshForm.m
%       for a full test suite.
%
% This function was written on 2026_12_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_meshForm
%   % * First write (drafted with Claude): layer 2 of the process design,
%   %   % the contract of its section 11.9. The loading is that of
%   %   % fcn_CarMesh3D_meshWithLabelEdits, fcn_CarMesh3D_faceDirectionsMesh
%   %   % and fcn_CarMesh3D_paintLabels, which keep their own until they
%   %   % are switched over (plan step P5)
%   % * After the supervisor's review: a folder given relative to the
%   %   % current folder is made a full path first; a folder that does
%   %   % not exist is refused in every mode (CarMesh3D:noFolder, as in
%   %   % layer 1); 'display' reports label edits that cannot be read
%   %   % also when it starts from the built mesh; the header says where
%   %   % the function differs from today's loaders, that the no-record
%   %   % rule is a stopgap, and whose the file times and the memo are
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_meshForm
%   % * A stage-1 cache whose rested-on record no longer matches the
%   %   % folder is treated as a missing one (ruling RL69; drafted with
%   %   % Claude)
%   % * Changed to report-only (drafted with Claude; provisional, the
%   %   % lead's default A for open question Q180): a stale stage-1 cache
%   %   % is used as it is, as before RL69's reading side, and the new
%   %   % outputs source.FlagStage1Stale and source.Stage1StaleInputs say
%   %   % so. Treated as missing, it left gates 1 and 2 with no state after
%   %   % any change of the flips, and nothing but discard allowed

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_meshForm
%   % * fcn_CarMesh3D_meshWithLabelEdits and
%   %   % fcn_CarMesh3D_faceDirectionsMesh to become calls to this function
%   %   % (plan step P5)
%   % * The rule for 'display' in a folder with no record of a build is a
%   %   % stopgap: to be settled before any caller is switched over
%   %   % (design file, section 11.9, open point CG20)
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_meshForm
%   % * A stale stage-1 cache is used and reported: provisional until
%   %   % Sean answers open question Q180

arguments
    folder
    form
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

% EDIT HERE: the names of the forms (the design file's table 5.1)
formNames = {'raw', 'stage1', 'labeled', 'built', 'display'};
% End of EDIT HERE

if 0==flag_max_speed
    if flag_check_inputs
        % (the folder is checked just below, in fast mode too)
        % Check the form input
        if ~(ischar(form) || (isstring(form) && isscalar(form)))
            error('CarMesh3D:badInput', 'form must be text: one of %s.', strjoin(formNames, ', '));
        end
    end
end
% (checked in fast mode too: a form that is not known has no mesh to give)
form = char(form);
if ~any(strcmp(form, formNames))
    error('CarMesh3D:badInput', 'form must be one of: %s. It was: %s', strjoin(formNames, ', '), form);
end
% (the folder, checked in fast mode too, as layer 1 does: it is made a
% full path here, before any other function sees it. A bare name such as
% '2009_Honda_Fit_Sport' handed on to fcn_CarMesh3D_lampFunctions would be
% read as a vehicle ID, and the library's lamp files used in place of
% this folder's.)
if ~(ischar(folder) || (isstring(folder) && isscalar(folder))) || isempty(char(folder))
    error('CarMesh3D:noFolder', 'folder must be the name of a vehicle''s folder (text).');
end
folder = regexprep(char(folder), '[\\/]+$', '');
if isempty(regexp(folder, '^([A-Za-z]:|[\\/])', 'once'))
    % (no drive letter and no slash in front: relative to the current folder)
    folder = fullfile(pwd, folder);
end
if ~isfolder(folder)
    error('CarMesh3D:noFolder', 'folder must be a vehicle''s folder that exists: "%s" is not one.', folder);
end

%% Main code starts here

% The folder's name is the vehicle's ID
[~, folderName, folderExtension] = fileparts(folder);
vehicleID = [folderName folderExtension];

% Where each file would be. (The mesh files are loaded here; the names of
% the others are only reported in source.Files: layer 1 reads them.)
places = struct( ...
    'RawMesh',       fullfile(folder, sprintf('rawMesh_%s.mat', vehicleID)), ...
    'Stage1',        fullfile(folder, 'cache', 'stage1_mesh.mat'), ...
    'Mesh',          fullfile(folder, sprintf('vehicleMesh_%s.mat', vehicleID)), ...
    'LabelEdits',    fullfile(folder, sprintf('labelEdits_%s.mat', vehicleID)), ...
    'FaceFlips',     fullfile(folder, sprintf('faceFlips_%s.mat', vehicleID)), ...
    'LampFunctions', fullfile(folder, sprintf('lampFunctions_%s.csv', vehicleID)), ...
    'LampSources',   fullfile(folder, sprintf('lampFunctionsSources_%s.csv', vehicleID)), ...
    'BuildRecord',   fullfile(folder, 'checks', sprintf('buildInputs_%s.mat', vehicleID)));

% What is known so far: nothing used, nothing applied
noFiles = struct('RawMesh', '', 'Stage1', '', 'Mesh', '', 'LabelEdits', '', 'FaceFlips', '', ...
    'LampFunctions', '', 'LampSources', '', 'BuildRecord', '');
source = struct('Form', form, 'Base', '', 'Files', noFiles, 'Fingerprints', noFiles, 'FlagFallback', false, ...
    'Reason', '', 'BuildRecord', '', ...
    'Applied', struct('FlagLabelEdits', false, 'FlagLampCovers', false, 'FlagOrientFaces', false, 'FlagFaceFlips', false, ...
    'FlagLampFunctions', false, 'NumEdits', 0, 'NumFacesTurned', 0, 'NumFlipsTurned', 0), ...
    'FlagStage1Stale', false, 'Stage1StaleInputs', {cell(1, 0)});
vehicleMesh = [];

switch form
    case 'raw'
        [vehicleMesh, problem] = fcn_INTERNAL_loadMesh(places.RawMesh, 'rawMesh');
        if isempty(problem)
            source.Base = 'raw';
            source.Files.RawMesh = places.RawMesh;
        else
            source.Reason = sprintf('The raw mesh file (rawMesh_%s.mat) %s.', vehicleID, problem);
        end

    case 'built'
        [vehicleMesh, source] = fcn_INTERNAL_builtMesh(places, source, vehicleID);

    case 'stage1'
        [vehicleMesh, source] = fcn_INTERNAL_stage1Mesh(folder, places, source, vehicleID);

    case 'labeled'
        [vehicleMesh, source] = fcn_INTERNAL_labeledMesh(folder, places, source, vehicleID);

    case 'display'
        % Which mesh to start from: has the build read the label edits as
        % they are now? (their fingerprints are compared, never file times)
        fingerprintsNow = fcn_CarMesh3D_recordFingerprints(folder, FigNum=-1);
        buildRecord = fcn_CarMesh3D_recordBuildInputs(folder, FigNum=-1);
        if isempty(buildRecord)
            % (no record: nothing here can tell, so the built mesh is used
            % and the caller is told)
            source.BuildRecord = 'none';
        else
            source.Files.BuildRecord = places.BuildRecord;
            if isfield(buildRecord, 'Labels') && strcmp(char(buildRecord.Labels), fingerprintsNow.Labels)
                source.BuildRecord = 'labelsSame';
            else
                source.BuildRecord = 'labelsChanged';
            end
        end
        if strcmp(source.BuildRecord, 'labelsChanged')
            [vehicleMesh, source] = fcn_INTERNAL_labeledMesh(folder, places, source, vehicleID);
        else
            [vehicleMesh, source] = fcn_INTERNAL_builtMesh(places, source, vehicleID);
            % (label edits that are there and cannot be read: the built
            % mesh is used all the same, but nothing can say whether it
            % holds them, so the caller is told)
            [~, editsInfo] = fcn_CarMesh3D_recordLabelEdits(folder, FigNum=-1);
            if editsInfo.Exists && ~editsInfo.Readable
                source.FlagFallback = true;
                source.Reason = fcn_INTERNAL_addReason(source.Reason, sprintf(['The label edits file (labelEdits_%s.mat) cannot be read: ' ...
                    'whether the built mesh holds the saved label edits is not known.'], vehicleID));
            end
        end

        if ~isempty(vehicleMesh)
            % (one see-through value per face, always there: as
            % fcn_CarMesh3D_meshWithLabelEdits gives it)
            if ~isfield(vehicleMesh, 'FaceAlpha') || numel(vehicleMesh.FaceAlpha) ~= size(vehicleMesh.Faces,1)
                vehicleMesh.FaceAlpha = ones(size(vehicleMesh.Faces,1),1);
            end

            % Faces turned to point the same way as their neighbors
            [vehicleMesh, orientInfo] = fcn_CarMesh3D_orientFaces(vehicleMesh, FigNum=-1);
            source.Applied.FlagOrientFaces = true;
            source.Applied.NumFacesTurned = orientInfo.NumFlipped;

            % The faces turned by hand, to the way they were saved (after
            % the step above, which could turn them back)
            [faceFlips, flipsInfo] = fcn_CarMesh3D_recordFaceFlips(folder, FigNum=-1);
            if flipsInfo.Exists && flipsInfo.Readable
                [vehicleMesh, turnInfo] = fcn_CarMesh3D_applyFaceFlips(vehicleMesh, faceFlips, FigNum=-1);
                source.Applied.FlagFaceFlips = true;
                source.Applied.NumFlipsTurned = turnInfo.NumTurned;
                source.Files.FaceFlips = places.FaceFlips;
            elseif flipsInfo.Exists
                source.FlagFallback = true;
                source.Reason = fcn_INTERNAL_addReason(source.Reason, sprintf(['The face flips file (faceFlips_%s.mat) cannot ' ...
                    'be read: no saved flip was applied.'], vehicleID));
            end

            % The vehicle's lamp-to-function matrix, on the mesh (its file,
            % else the defaults)
            if isfield(vehicleMesh, 'LabelFaceLamp') && isfield(vehicleMesh, 'LabelLampNames')
                vehicleMesh.LampFunctions = fcn_CarMesh3D_lampFunctions(folder, Mesh=vehicleMesh, FigNum=-1);
                source.Applied.FlagLampFunctions = true;
                if isfile(places.LampFunctions)
                    source.Files.LampFunctions = places.LampFunctions;
                end
                if isfile(places.LampSources)
                    source.Files.LampSources = places.LampSources;
                end
            end
        end
end

% The fingerprint of what each used file holds
source.Fingerprints = fcn_INTERNAL_usedFingerprints(folder, source);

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

%% fcn_INTERNAL_loadMesh
function [loadedMesh, problem] = fcn_INTERNAL_loadMesh(fileName, variableName)
% The mesh a file holds, and what is wrong when there is none: problem is
% '' (the mesh was read), 'is missing', 'cannot be read' (not a MAT file,
% or damaged) or 'holds no mesh' (it loads, but the mesh is not in it).
% variableName is 'rawMesh' or 'vehicleMesh', or 'cacheOutputs' for the
% stage-1 cache, whose mesh is cacheOutputs.vehicleMesh. Never an error.
loadedMesh = [];
if ~isfile(fileName)
    problem = 'is missing';
    return;
end
try
    loaded = load(fileName, variableName);
catch
    problem = 'cannot be read';
    return;
end
problem = 'holds no mesh';
if ~isfield(loaded, variableName)
    return;
end
candidate = loaded.(variableName);
if strcmp(variableName, 'cacheOutputs')
    if ~(isstruct(candidate) && isscalar(candidate) && isfield(candidate, 'vehicleMesh'))
        return;
    end
    candidate = candidate.vehicleMesh;
end
if isstruct(candidate) && isscalar(candidate) && isfield(candidate, 'Vertices') && isfield(candidate, 'Faces')
    loadedMesh = candidate;
    problem = '';
end
end % Ends fcn_INTERNAL_loadMesh

%% fcn_INTERNAL_builtMesh
function [builtMesh, source] = fcn_INTERNAL_builtMesh(places, source, vehicleID)
% The built mesh as it was saved; [] with the reason when there is none
[builtMesh, problem] = fcn_INTERNAL_loadMesh(places.Mesh, 'vehicleMesh');
if isempty(problem)
    source.Base = 'built';
    source.Files.Mesh = places.Mesh;
else
    source.Reason = fcn_INTERNAL_addReason(source.Reason, sprintf('The built mesh file (vehicleMesh_%s.mat) %s.', vehicleID, problem));
end
end % Ends fcn_INTERNAL_builtMesh

%% fcn_INTERNAL_stage1Mesh
function [stage1Mesh, source] = fcn_INTERNAL_stage1Mesh(folder, places, source, vehicleID)
% The stage-1 mesh; when its cache is missing or cannot be read, the built
% mesh stands in, and source says so (FlagFallback, Reason). A cache that
% is stale is used all the same, and source says so (FlagStage1Stale,
% Stage1StaleInputs): report-only, provisional, Q180.
[stage1Mesh, problem] = fcn_INTERNAL_loadMesh(places.Stage1, 'cacheOutputs');
if isempty(problem)
    source.Base = 'stage1';
    source.Files.Stage1 = places.Stage1;
    % (kept for source.Fingerprints: the fingerprint of the mesh as read,
    % before anything is done to it)
    source.Fingerprints.Stage1 = fcn_CarMesh3D_fingerprint({'vehicleMesh', getByteStreamFromArray(stage1Mesh)});
    % (was the cache made from what the folder holds now? Only reported.)
    source.Stage1StaleInputs = fcn_INTERNAL_staleInputs(folder);
    source.FlagStage1Stale = ~isempty(source.Stage1StaleInputs);
    return;
end
source.FlagFallback = true;
source.Reason = fcn_INTERNAL_addReason(source.Reason, sprintf('The stage-1 cache (cache\\stage1_mesh.mat) %s: the built mesh stands in for it.', problem));
[stage1Mesh, source] = fcn_INTERNAL_builtMesh(places, source, vehicleID);
end % Ends fcn_INTERNAL_stage1Mesh

%% fcn_INTERNAL_staleInputs
function differed = fcn_INTERNAL_staleInputs(folder)
% Which of the things the stage-1 cache was made from are not as its
% record has them (ruling RL69): a 1 x N cell of names, {} when all four
% match and when there is no record that can be read
differed = cell(1, 0);
record = fcn_CarMesh3D_recordRestedOn(folder, 'stage1', FigNum=-1);
if isempty(record)
    return;
end
[fingerprintsNow, info] = fcn_CarMesh3D_recordFingerprints(folder, FigNum=-1);
names = {'Flips', 'RawMesh', 'Script', 'Parameters'};
for ith_name = 1:numel(names)
    name = names{ith_name};
    % (a file that is there and cannot be read has no fingerprint of now:
    % it cannot be shown to match)
    if any(strcmp(info.Unreadable, name)) || ~isfield(record.Fingerprints, name) ...
            || ~strcmp(record.Fingerprints.(name), fingerprintsNow.(name))
        differed{end+1} = name; %#ok<AGROW>
    end
end
end % Ends fcn_INTERNAL_staleInputs

%% fcn_INTERNAL_labeledMesh
function [labeledMesh, source] = fcn_INTERNAL_labeledMesh(folder, places, source, vehicleID)
% The stage-1 mesh with the saved label edits and the lamps' clear covers
% found again: the same steps, in the same order, as step 5 of a vehicle's
% script. When the built mesh stands in for the stage-1 mesh, it is
% returned as it is (as fcn_CarMesh3D_meshWithLabelEdits does): it holds
% the edits of its own build.
[labeledMesh, source] = fcn_INTERNAL_stage1Mesh(folder, places, source, vehicleID);
if isempty(labeledMesh)
    return;
end
if ~strcmp(source.Base, 'stage1')
    source.Reason = fcn_INTERNAL_addReason(source.Reason, 'The saved label edits were not applied again: the built mesh holds those of its build.');
    return;
end
[edits, editsInfo] = fcn_CarMesh3D_recordLabelEdits(folder, FigNum=-1);
if editsInfo.Exists && ~editsInfo.Readable
    source.FlagFallback = true;
    source.Reason = fcn_INTERNAL_addReason(source.Reason, sprintf(['The label edits file (labelEdits_%s.mat) cannot be read: ' ...
        'no label edit was applied.'], vehicleID));
elseif editsInfo.Exists
    source.Files.LabelEdits = places.LabelEdits;
end
if ~isempty(edits)
    labeledMesh = fcn_CarMesh3D_editLabels(labeledMesh, Edits=edits, FigNum=-1);
    source.Applied.FlagLabelEdits = true;
    source.Applied.NumEdits = numel(edits);
end
labeledMesh = fcn_CarMesh3D_findLampCovers(labeledMesh, FigNum=-1);
source.Applied.FlagLampCovers = true;
end % Ends fcn_INTERNAL_labeledMesh

%% fcn_INTERNAL_addReason
function reason = fcn_INTERNAL_addReason(reason, moreText)
% One more sentence on the end of the reason
if isempty(reason)
    reason = moreText;
else
    reason = [reason ' ' moreText];
end
end % Ends fcn_INTERNAL_addReason

%% fcn_INTERNAL_usedFingerprints
function fingerprints = fcn_INTERNAL_usedFingerprints(folder, source)
% The fingerprint of what each used file holds ('' for a file not used).
% Layer 1 gives those of the files it watches; the stage-1 mesh's was
% worked out when it was read; the lamp files' are of their text, with
% line endings ignored (as layer 1 does for a script).
fingerprints = source.Fingerprints;
used = source.Files;
if ~(isempty(used.RawMesh) && isempty(used.Mesh) && isempty(used.LabelEdits) && isempty(used.FaceFlips))
    watched = fcn_CarMesh3D_recordFingerprints(folder, FigNum=-1);
    % (the field of source.Files, and layer 1's name for the same file)
    pairs = {'RawMesh', 'RawMesh'; 'Mesh', 'Mesh'; 'LabelEdits', 'Labels'; 'FaceFlips', 'Flips'};
    for ith_pair = 1:size(pairs, 1)
        if ~isempty(used.(pairs{ith_pair, 1}))
            fingerprints.(pairs{ith_pair, 1}) = watched.(pairs{ith_pair, 2});
        end
    end
end
textFiles = {'LampFunctions', 'LampSources'};
for ith_file = 1:numel(textFiles)
    if ~isempty(used.(textFiles{ith_file}))
        fingerprints.(textFiles{ith_file}) = fcn_CarMesh3D_fingerprint(strrep(fileread(used.(textFiles{ith_file})), char(13), ''));
    end
end
end % Ends fcn_INTERNAL_usedFingerprints
