function [fingerprints, info] = fcn_CarMesh3D_meshLabelFingerprints(vehicleMesh, options)
% fcn_CarMesh3D_meshLabelFingerprints
% Two fingerprints of a mesh's labels, one for each purpose the labels
% serve (the process design's rule R9, decisions D025 to D027):
%
%   Covers: for each face, whether it is a cover at all, that is, whether
%   its part is glass or light. This is what the first steps of the
%   process care about: a cover lies over other faces, and it must be
%   marked so that the faces beneath it can be clicked in "Turn faces
%   outward". Glass and light are ONE kind of cover here: a face changed
%   from glass to a lamp, or back, does not change this fingerprint.
%
%   Names: what each face is called as a lamp: its lamp, its further
%   lamps, the lamp a cover lies over, and whether its part is light at
%   all. This is what "Name each lamp" and the lamp wiring care about.
%
% So "did the person change which faces are covers?" and "did the person
% change what the lamps are called?" can be answered separately, which
% one fingerprint of the whole label-edits file cannot do: rewording a
% note, renaming a lamp or changing a lamp's colour leaves Covers the
% same. A change to the covers usually changes Names too, because the
% mesh keeps, for each cover, the lamp it lies over.
%
% This is a layer-2 function ("mesh products") of the process design
% (Documents/Documentation_CarMesh3D_processStructure.md, section 6.4,
% rule R9). It is given a mesh and reads no file, opens no window and
% writes nothing. The mesh to give it is the labeled form:
% fcn_CarMesh3D_meshForm(folder, 'labeled').
%
% The fingerprints do not depend on the order of the mesh's list of lamp
% names (LabelLampNames) or of its part names: lamps are taken by name,
% so adding a lamp type to the list changes nothing.
%
% TWO LIMITS THE CALLER MUST KNOW:
%   1. The fingerprints are only as good as the mesh given. With no
%      readable stage-1 cache, fcn_CarMesh3D_meshForm(folder, 'labeled')
%      returns the BUILT mesh, on which the saved label edits were not
%      replayed: a face painted since the last build is then not in
%      these fingerprints. Use them only when that function's second
%      output says source.Base is 'stage1' and source.FlagFallback is
%      false.
%   2. Both fingerprints are per face, in the order of the mesh's faces.
%      A stage-1 mesh made again with its faces in another order or
%      number gives other fingerprints though no label changed. (Whether
%      a rebuild from the same raw mesh keeps the order is not yet shown
%      by a test: open point CG26 of the design file.)
%
% FORMAT:
%
%       [fingerprints, info] = fcn_CarMesh3D_meshLabelFingerprints(vehicleMesh, (FigNum=figNum))
%
% INPUTS:
%
%      vehicleMesh: a labeled mesh structure, with one row per face in
%      LabelFacePart and the part names in LabelPartNames. Used when the
%      mesh has them: LabelFaceAlsoParts, LabelFaceLamp, LabelLampNames,
%      LabelFaceAlsoLamps, LabelFaceCoverLamp.
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      FigNum: not used (no plot); -1 for fast mode (the mesh is not
%      checked).
%
% OUTPUTS:
%
%      fingerprints: a structure with two fields, each a 1 x 64 char
%      array:
%           Covers: of which faces are covers (glass or light)
%           Names:  of what each face is called as a lamp
%
%      info: a structure:
%           NumFaces: how many faces the mesh has
%           NumCoverFaces: how many of them are covers
%           NumLampFaces: how many have a lamp name of any kind
%           LampNamesUsed: the lamp names in use, sorted (a cell array)
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_fingerprint
%
% EXAMPLES:
%
%       labeledMesh = fcn_CarMesh3D_meshForm(folder, 'labeled');
%       fingerprints = fcn_CarMesh3D_meshLabelFingerprints(labeledMesh);
%
%       See the script: script_test_fcn_CarMesh3D_meshLabelFingerprints.m
%       for a full test suite.
%
% This function was written on 2026_12_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_meshLabelFingerprints
%   % * First write (drafted with Claude): rule R9 of the process design.
%   %   % Sean, 2026-12-27: the painter is "used foundationally for very
%   %   % different purposes" at two steps, so the labels are judged by
%   %   % purpose (decisions D025, D026, D027)

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_meshLabelFingerprints
%   % * Tried on one vehicle so far (the Fit); try on a second vehicle
%   %   % before the gates rest on these fingerprints (plan step P3)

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
        % The mesh must be a labeled mesh: one part per face, and the
        % parts' names
        if ~(isstruct(vehicleMesh) && isscalar(vehicleMesh) && isfield(vehicleMesh, 'Faces') ...
                && isfield(vehicleMesh, 'LabelFacePart') && isfield(vehicleMesh, 'LabelPartNames'))
            error('CarMesh3D:badInput', 'vehicleMesh must be a labeled mesh: a structure with Faces, LabelFacePart and LabelPartNames.');
        end
        if numel(vehicleMesh.LabelFacePart) ~= size(vehicleMesh.Faces, 1)
            error('CarMesh3D:badInput', 'vehicleMesh.LabelFacePart must have one row per face.');
        end
    end
end

%% Main code starts here

% EDIT HERE: the parts that are covers. A face whose part is one of
% these, or that has one of these as a further part, is a cover.
coverPartNames = {'glass', 'light'};
% End of EDIT HERE

numFaces = size(vehicleMesh.Faces, 1);
partNames = cellstr(vehicleMesh.LabelPartNames(:));
facePart = double(vehicleMesh.LabelFacePart(:));

% Which faces are covers: by the face's own part ...
coverPartIndices = find(ismember(partNames, coverPartNames));
flagCover = ismember(facePart, coverPartIndices);
% ... or by one of its further parts (one column per part name)
if isfield(vehicleMesh, 'LabelFaceAlsoParts') && size(vehicleMesh.LabelFaceAlsoParts, 1) == numFaces
    alsoParts = logical(vehicleMesh.LabelFaceAlsoParts);
    coverColumns = coverPartIndices(coverPartIndices <= size(alsoParts, 2));
    flagCover = flagCover | any(alsoParts(:, coverColumns), 2);
end
fingerprints.Covers = fcn_CarMesh3D_fingerprint('covers', uint8(flagCover(:)));

% What each face is called as a lamp. Lamps are taken by NAME, so the
% order of the mesh's list of lamp names does not matter: each table
% below holds, per face, a number into the SORTED list of names in use.
lampNames = {};
if isfield(vehicleMesh, 'LabelLampNames') && ~isempty(vehicleMesh.LabelLampNames)
    lampNames = cellstr(vehicleMesh.LabelLampNames(:));
end
numLampNames = numel(lampNames);
% (a name listed twice is one name: sortedNames is the list without
% repeats, in order, and placeOf says where each listed name is in it)
[sortedNames, ~, placeOf] = unique(lampNames(:)');
placeOf = placeOf(:)';

% (the face's own lamp, and the lamp a cover lies over: 0 means none)
faceLamp = fcn_INTERNAL_lampColumn(vehicleMesh, 'LabelFaceLamp', numFaces, numLampNames, placeOf);
coverLamp = fcn_INTERNAL_lampColumn(vehicleMesh, 'LabelFaceCoverLamp', numFaces, numLampNames, placeOf);
% (the face's further lamps: one true/false column per name)
alsoLamps = false(numFaces, numel(sortedNames));
if isfield(vehicleMesh, 'LabelFaceAlsoLamps') && size(vehicleMesh.LabelFaceAlsoLamps, 1) == numFaces
    numColumns = min(numLampNames, size(vehicleMesh.LabelFaceAlsoLamps, 2));
    for ith_column = 1:numColumns
        alsoLamps(:, placeOf(ith_column)) = alsoLamps(:, placeOf(ith_column)) | logical(vehicleMesh.LabelFaceAlsoLamps(:, ith_column));
    end
end
% (a face's own lamp is not a FURTHER lamp. fcn_CarMesh3D_editLabels
% marks each lamp face's own kind in this table once any edit uses
% further lamps, on every lamp face of the mesh; without this line that
% would change the names of faces nobody renamed.)
ownLampFaces = find(faceLamp > 0);
alsoLamps(sub2ind(size(alsoLamps), ownLampFaces, faceLamp(ownLampFaces))) = false;

% (whether the face's part is light: a glass face made a light, or a
% light made glass, is naming work even when no lamp name changes with
% it, decision D026)
flagLight = ismember(facePart, find(strcmp(partNames, 'light')));

% The names in use, and each table written against that list
flagUsed = false(1, numel(sortedNames));
flagUsed(faceLamp(faceLamp > 0)) = true;
flagUsed(coverLamp(coverLamp > 0)) = true;
flagUsed = flagUsed | any(alsoLamps, 1);
usedNames = sortedNames(flagUsed);
newNumber = zeros(1, numel(sortedNames));    % (a name's place in the full list to its place among those in use)
newNumber(flagUsed) = 1:nnz(flagUsed);
faceLampSorted = zeros(numFaces, 1);
faceLampSorted(faceLamp > 0) = newNumber(faceLamp(faceLamp > 0));
coverLampSorted = zeros(numFaces, 1);
coverLampSorted(coverLamp > 0) = newNumber(coverLamp(coverLamp > 0));
alsoLampsSorted = alsoLamps(:, flagUsed);
% (the names go in as a list, one by one, so that no two lists of names
% can run together into the same text)
fingerprints.Names = fcn_CarMesh3D_fingerprint('names', numel(usedNames), usedNames(:)', ...
    uint16(faceLampSorted), uint16(coverLampSorted), uint8(alsoLampsSorted), uint8(flagLight(:)));

info.NumFaces = numFaces;
info.NumCoverFaces = nnz(flagCover);
info.NumLampFaces = nnz(faceLamp > 0 | coverLamp > 0 | any(alsoLamps, 2));
info.LampNamesUsed = usedNames(:)';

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

%% fcn_INTERNAL_lampColumn
function lampColumn = fcn_INTERNAL_lampColumn(vehicleMesh, fieldName, numFaces, numLampNames, placeOf)
% One lamp per face from the mesh's field, as the place of its name in
% the sorted list of names (0 = none). A mesh without the field, or with
% a field of another length, gives all zeros; a number that is not in
% the mesh's list of lamp names counts as none.
lampColumn = zeros(numFaces, 1);
if isfield(vehicleMesh, fieldName) && numel(vehicleMesh.(fieldName)) == numFaces
    listed = double(vehicleMesh.(fieldName)(:));
    listed(~isfinite(listed) | listed < 1 | listed > numLampNames | listed ~= round(listed)) = 0;
    lampColumn(listed > 0) = placeOf(listed(listed > 0));
end
end % Ends fcn_INTERNAL_lampColumn
