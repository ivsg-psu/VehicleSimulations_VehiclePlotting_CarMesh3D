function counts = fcn_CarMesh3D_meshLampCounts(vehicleMesh, options)
% fcn_CarMesh3D_meshLampCounts
% Counts a mesh's lamp faces: how many faces have a lamp kind (headlamp,
% turn signal, ...), and how many faces whose part is "light" have none.
% These are the two numbers behind the main window's row "Name each
% lamp": the row is done when there is at least one lamp face and no
% light face is left without a kind.
%
% This is a layer-2 function ("mesh products") of the process design
% (Documents/Documentation_CarMesh3D_processStructure.md, section 11.9,
% ruling RL12). It is given a mesh and reads no file, opens no window and
% writes nothing. It returns numbers and true/false only: no state word
% ("done", "not done") and no sentence. Those belong to the layer above.
%
% WHERE THE RULE COMES FROM, AND WHERE THIS DIFFERS. The counting is that
% of the main window's own function, fcn_INTERNAL_lampKinds in
% fcn_CarMesh3D_main (which stays there until the main window is switched
% over, plan step P5), line for line:
%   - a "light face" is a face whose part (LabelFacePart) is the part
%     named 'light' in LabelPartNames;
%   - a face's lamp kind is its number in LabelFaceLamp (0 = none); when
%     the mesh has no LabelFaceLamp, or one that does not have one entry
%     per face, every face counts as having no kind;
%   - NumWithoutKind is the light faces whose kind is 0;
%   - NumLampFaces is the faces whose kind is above 0, WHATEVER their
%     part: a face with a lamp kind that is not a light face is counted
%     (as the main window counts it).
% The differences, each on purpose:
%   1. The main window's function is given the built mesh's FILE and loads
%      it; this one is given the mesh (the caller gets it from
%      fcn_CarMesh3D_meshForm), so it reads no file.
%   2. The main window's function returns a mark ('done' or 'notDone') and
%      a sentence; this one returns the numbers and FlagEveryLampHasKind,
%      which is true exactly when that mark would be 'done'.
%   3. A mesh that cannot be counted: the main window's function says
%      'notDone' with its starting sentence, for a mesh without labels and
%      also for any error inside it. Here a mesh without labels, or with
%      labels that cannot be counted (part names that are not text), gives
%      FlagLabeled false and the counts NaN, and what is not a mesh at all
%      is an error (CarMesh3D:badInput; in fast mode it is not checked,
%      and gives FlagLabeled false).
%
% FORMAT:
%
%       counts = fcn_CarMesh3D_meshLampCounts(vehicleMesh, (FigNum=figNum))
%
% INPUTS:
%
%      vehicleMesh: a mesh structure. Counted when it has LabelFacePart
%      (one part number per face) and LabelPartNames (the parts' names).
%      Used when the mesh has it: LabelFaceLamp (one lamp kind per face).
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      FigNum: not used (no plot); -1 for fast mode (the mesh is not
%      checked).
%
% OUTPUTS:
%
%      counts: a structure:
%           FlagLabeled: true when the mesh has LabelFacePart and
%               LabelPartNames, so that it could be counted
%           NumFaces: how many faces were counted (the entries of
%               LabelFacePart); NaN when not labeled
%           NumLightFaces: the faces whose part is 'light'; NaN when not
%               labeled
%           NumLampFaces: the faces with a lamp kind; NaN when not labeled
%           NumWithoutKind: the light faces with no lamp kind; NaN when
%               not labeled
%           FlagEveryLampHasKind: true when NumLampFaces is above 0 and
%               NumWithoutKind is 0 (the main window's "done"); false
%               when not labeled
%
% DEPENDENCIES:
%
%      (none)
%
% EXAMPLES:
%
%       builtMesh = fcn_CarMesh3D_meshForm(folder, 'built');
%       counts = fcn_CarMesh3D_meshLampCounts(builtMesh);
%
%       See the script: script_test_fcn_CarMesh3D_meshLampCounts.m
%       for a full test suite.
%
% This function was written on 2026_12_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_meshLampCounts
%   % * First write (drafted with Claude): layer 2 of the process design,
%   %   % ruling RL12 of its section 11.9. The counting is that of
%   %   % fcn_CarMesh3D_main's fcn_INTERNAL_lampKinds, which stays in main
%   %   % until the main window is switched over (plan step P5)

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_meshLampCounts
%   % * fcn_CarMesh3D_main to call this function in place of its own copy
%   %   % (plan step P5)

arguments
    vehicleMesh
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
if 0==flag_max_speed
    if flag_check_inputs
        % The mesh must be one structure (a mesh without labels is not an
        % error: it is reported as not labeled)
        if ~(isstruct(vehicleMesh) && isscalar(vehicleMesh))
            error('CarMesh3D:badInput', 'vehicleMesh must be a mesh: one structure.');
        end
    end
end

%% Main code starts here

% EDIT HERE: the name of the part whose faces are lamps
lightPartName = 'light';
% End of EDIT HERE

counts = struct('FlagLabeled', false, 'NumFaces', NaN, 'NumLightFaces', NaN, ...
    'NumLampFaces', NaN, 'NumWithoutKind', NaN, 'FlagEveryLampHasKind', false);

if isstruct(vehicleMesh) && isscalar(vehicleMesh) ...
        && isfield(vehicleMesh, 'LabelFacePart') && isfield(vehicleMesh, 'LabelPartNames')
    try
        % (the lines of fcn_CarMesh3D_main's fcn_INTERNAL_lampKinds)
        lightIndex = find(strcmp(cellstr(vehicleMesh.LabelPartNames), lightPartName));
        flagLight = ismember(vehicleMesh.LabelFacePart(:), lightIndex);
        lampKind = zeros(numel(flagLight), 1);
        if isfield(vehicleMesh, 'LabelFaceLamp') && numel(vehicleMesh.LabelFaceLamp) == numel(flagLight)
            lampKind = double(vehicleMesh.LabelFaceLamp(:));
        end
        numLampFaces = nnz(lampKind > 0);
        numWithoutKind = nnz(flagLight & lampKind == 0);
        % (all worked out before any is given back, so that labels that
        % cannot be counted leave every count at NaN)
        counts.FlagLabeled = true;
        counts.NumFaces = numel(flagLight);
        counts.NumLightFaces = nnz(flagLight);
        counts.NumLampFaces = numLampFaces;
        counts.NumWithoutKind = numWithoutKind;
        counts.FlagEveryLampHasKind = numLampFaces > 0 && numWithoutKind == 0;
    catch
        % (labels of a kind that cannot be counted, such as part names
        % that are numbers: not labeled, as the main window's function
        % says 'notDone' for any error inside it)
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
% (none)
