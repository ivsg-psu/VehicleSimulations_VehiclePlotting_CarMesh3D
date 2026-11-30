function result = fcn_CarMesh3D_assess_faceDirections(vehicleInput, options)
% fcn_CarMesh3D_assess_faceDirections
% V&V assessment, and the human question of the main window's second gate,
% "Do all faces point out?" (T100, Sean 2026-11-28 14:52). The vehicle
% with its face flips applied (the faceFlips file beside its mesh, as the
% build will replay them), colored by the way each face points as seen
% from outside: green out, red in, gray cannot tell (the same colors as
% Turn Faces Outward), from the front left and the rear right, the two
% pictures locked as opposite views.
%
% Every V&V assessment function works the same way (the V&V design file,
% Documentation_CarMesh3D_GUIdesign_VandV.md, section 3):
%   Mode='describe'     no vehicle, no file, no figure: its title,
%                       question, answers and tooltip, for the menus
%   Mode='fingerprint'  the fingerprint of the data it would show, without
%                       drawing (so an old answer is known to be out of
%                       date). Here the direction of each face counts: a
%                       flip after the answer makes it out of date.
%   Mode='draw'         (default) draws its pictures into Parent (or a
%                       figure of its own), then returns
%   Mode='check'        the automatic half of the gate: Pass when at most
%                       MaxShareIn of the faces whose side can be told
%                       point in (a few in creases, wheel wells and around
%                       the mirrors are normal), and CheckText
%
% The side seen from outside (fcn_CarMesh3D_outwardSides) takes about 10 s
% on a 20,000-face mesh, so it is worked out once per fingerprint and kept
% for this MATLAB session (the main window asks for the check at every
% refresh).
%
% FORMAT:
%
%       result = fcn_CarMesh3D_assess_faceDirections(vehicleInput,...
%           (Mode=mode), (Key=key), (Parent=panel), (MaxShareIn=share), (FigNum=figNum))
%
% INPUTS:
%
%      vehicleInput: a vehicle ID or folder, or the structure
%      fcn_CarMesh3D_reviewInput makes ([] in describe mode).
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Mode: 'draw' (default), 'describe', 'fingerprint' or 'check'.
%
%      Key: which question; this one has one ('faceDirections').
%
%      Parent: the panel to draw in; [] (default) for a figure of its own.
%
%      MaxShareIn: the largest share of the told faces that may point in
%      for the automatic check to pass. Default 0.03 (the committed Fit
%      has about 0.019).
%
%      FigNum: the figure to use with no Parent; -1 for fast mode.
%
% OUTPUTS:
%
%      result: a structure with Key, Title, Question, Detail, Answers,
%      ProblemAnswers, Help, GroupKey, GroupTitle, GroupHelp; and, in the
%      other modes, Fingerprint, Skip, Note, NumIn, NumOut, NumUnknown;
%      in check mode also Pass and CheckText.
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_reviewInput, fcn_CarMesh3D_applyFaceFlips,
%      fcn_CarMesh3D_outwardSides, fcn_CarMesh3D_assessAxes,
%      fcn_CarMesh3D_addCadMouse, fcn_CarMesh3D_fingerprint
%
% EXAMPLES:
%
%       fcn_CarMesh3D_assess_faceDirections('2009_Honda_Fit_Sport', FigNum=1);
%
%       % Asked as a question, alone (as the main window's second gate):
%       fcn_CarMesh3D_reviewVehicle('2009_Honda_Fit_Sport', Assessments={@fcn_CarMesh3D_assess_faceDirections});
%
%       See the script: script_test_fcn_CarMesh3D_assess_faceDirections.m
%       for a full test suite.
%
% This function was written on 2026_11_28 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_11_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_assess_faceDirections
%   % * First write: the second gate of the main window (T100, Sean
%   %   % 14:52: "Do all faces point out" greyed, as it was not built)

% TO-DO:
%
% (none)

arguments
    vehicleInput              % Vehicle ID, folder or reviewInput structure ([] to describe)
    options.Mode = 'draw'     % 'draw', 'describe', 'fingerprint' or 'check'
    options.Key = ''          % Which question ('' for the first)
    options.Parent = []       % The panel to draw in
    options.MaxShareIn = 0.03 % The share of told faces that may point in, for the check to pass
    options.FigNum = []       % A figure of its own; -1 fast mode
end

%% Main code
described = struct('Key', 'faceDirections', 'Title', 'Face directions', ...
    'Question', 'Is the outside green: no red patch that is a real mistake?', ...
    'Answers', {{'Yes', 'No'}}, 'ProblemAnswers', {{'No'}}, ...
    'Help', ['Green: the face points out. Red: it points in, as seen from outside (a flip is suggested). ' ...
    'Gray: the shape cannot tell (inside the body, wheel wells, the edges of open panels); left as it is. ' ...
    'A few red faces in creases, wheel wells and around the mirrors are normal. No if a panel, a window or ' ...
    'a lamp shows red.'], ...
    'Detail', 'If No: Turn faces outward again, Save, then check again.', ...
    'GroupKey', 'faceDirections', 'GroupTitle', 'Face directions', ...
    'GroupHelp', 'Every face seen from outside points out (the second gate)');
if strcmpi(options.Mode, 'describe')
    result = described;
    return;
end

vehicle = fcn_CarMesh3D_reviewInput(vehicleInput, FigNum=-1);
mesh = vehicle.Mesh;
% (the mesh Turn Faces Outward edits: the stage-1 mesh if the vehicle has
% one; T103, Sean 21:06, a face red here was green there)
if isfield(vehicle, 'Files') && isfield(vehicle.Files, 'Folder') && isfield(vehicle.Files, 'MeshFile')
    mesh = fcn_CarMesh3D_faceDirectionsMesh(vehicle.Files, FigNum=-1);
end
% (the flips saved in Turn Faces Outward, applied as the build will)
if isfield(vehicle, 'Files') && isfield(vehicle.Files, 'Folder') && isfield(vehicle, 'ID')
    flipsFile = fullfile(vehicle.Files.Folder, sprintf('faceFlips_%s.mat', vehicle.ID));
    if isfile(flipsFile)
        mesh = fcn_CarMesh3D_applyFaceFlips(mesh, flipsFile, FigNum=-1);
    end
end
result = described;
result.Skip = '';
% (the answer's fingerprint: which corners each face has, in its order,
% so a face turned over makes the answer out of date; the corners' places
% are left out, as a build moves them by a few millimeters and turns no
% face; T110, Sean 2026-11-30 08:23. The worked-out sides are kept by the
% whole mesh, places too)
result.Fingerprint = fcn_CarMesh3D_fingerprint(size(mesh.Vertices, 1), mesh.Faces);
if strcmpi(options.Mode, 'fingerprint')
    return;
end

% Which way each face points, seen from outside (kept per fingerprint)
persistent sidesCache
if isempty(sidesCache)
    sidesCache = containers.Map('KeyType', 'char', 'ValueType', 'any');
end
sidesKey = fcn_CarMesh3D_fingerprint(mesh.Vertices, mesh.Faces);
if isKey(sidesCache, sidesKey)
    sides = sidesCache(sidesKey);
else
    [outwardSign, info] = fcn_CarMesh3D_outwardSides(mesh, FigNum=-1);
    sides = struct('Out', info.Rule(:) == 1 & outwardSign(:) > 0, 'In', info.Rule(:) == 1 & outwardSign(:) < 0);
    if sidesCache.Count > 20
        remove(sidesCache, sidesCache.keys);   % (a session's worth; never grows without end)
    end
    sidesCache(sidesKey) = sides;
end
result.NumOut = nnz(sides.Out);
result.NumIn = nnz(sides.In);
result.NumUnknown = numel(sides.Out) - result.NumOut - result.NumIn;
shareIn = result.NumIn/max(1, result.NumOut + result.NumIn);
result.Note = sprintf('%s: %d faces point out, %d point in (%.1f%% of those told), %d cannot tell', ...
    vehicle.Name, result.NumOut, result.NumIn, 100*shareIn, result.NumUnknown);

if strcmpi(options.Mode, 'check')
    result.Pass = shareIn <= options.MaxShareIn;
    if result.Pass
        result.CheckText = sprintf('%d faces point in (%.1f%%, at most %.0f%% allowed)', result.NumIn, 100*shareIn, 100*options.MaxShareIn);
    else
        result.CheckText = sprintf('%d faces point in (%.1f%%, more than %.0f%%): turn them outward', result.NumIn, 100*shareIn, 100*options.MaxShareIn);
    end
    return;
end

% The pictures: the faces colored by direction
colors = repmat([0.55 0.55 0.55], numel(sides.Out), 1);
colors(sides.Out,:) = repmat([0.12 0.62 0.23], nnz(sides.Out), 1);
colors(sides.In,:) = repmat([0.83 0.13 0.13], nnz(sides.In), 1);
legendEntries = struct('Name', {'points out', 'points in', 'cannot tell'}, ...
    'Color', {[0.12 0.62 0.23], [0.83 0.13 0.13], [0.55 0.55 0.55]});
captions = {'Face directions, from the front left', 'Face directions, from the rear right'};
axesHandles = fcn_CarMesh3D_assessAxes(options.Parent, 2, Legend=legendEntries, FigNum=options.FigNum);
views = [145 20; -35 20];   % (azimuth, elevation: front left, rear right; +x forward, +y left)
for ith_view = 1:2
    axesNow = axesHandles(ith_view);
    % (back faces lit as front ones: the color, not the shading, says
    % which way a face points, as in Turn Faces Outward)
    patch(axesNow, 'Vertices', mesh.Vertices, 'Faces', mesh.Faces, 'FaceColor', 'flat', 'FaceVertexCData', colors, ...
        'EdgeColor', 'none', 'FaceLighting', 'flat', 'BackFaceLighting', 'reverselit', ...
        'AmbientStrength', 0.55, 'DiffuseStrength', 0.55, 'SpecularStrength', 0.05, 'Tag', 'faceDirectionsModel');
    view(axesNow, views(ith_view, 1), views(ith_view, 2));
    axis(axesNow, 'equal', 'off');
    camlight(axesNow, 'headlight');
    title(axesNow, captions{ith_view}, 'FontWeight', 'normal', 'FontSize', 11);
    axesNow.Title.Visible = 'on';
end
% (the CAD-style mouse on both pictures, locked as opposite views, as in
% the first gate)
fcn_CarMesh3D_addCadMouse(axesHandles, FigNum=-1);
fcn_INTERNAL_lockOpposite(axesHandles(1), axesHandles(2));
end % Ends main function

%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_lockOpposite
function fcn_INTERNAL_lockOpposite(axesOne, axesTwo)
% Two views locked as opposites: a change to either camera (turn, pan,
% zoom) sets the other to the same view from 180 degrees round the
% vertical axis through the camera's target
for axesNow = [axesOne, axesTwo]
    for propertyName = {'View', 'CameraPosition', 'CameraTarget', 'CameraViewAngle', 'CameraUpVector'}
        addlistener(axesNow, propertyName{1}, 'PostSet', @(~,~) fcn_INTERNAL_followOpposite(axesNow, axesOne, axesTwo));
    end
end
end % Ends fcn_INTERNAL_lockOpposite

%% fcn_INTERNAL_followOpposite
function fcn_INTERNAL_followOpposite(source, axesOne, axesTwo)
% (the other axes set from this one; a flag stops the change coming back)
if ~isvalid(axesOne) || ~isvalid(axesTwo) || isappdata(axesOne, 'lockOppositeBusy')
    return;
end
other = axesTwo;
if source == axesTwo
    other = axesOne;
end
setappdata(axesOne, 'lockOppositeBusy', true);
cleanup = onCleanup(@() fcn_INTERNAL_clearBusy(axesOne));
turn = [-1 0 0; 0 -1 0; 0 0 1];   % (180 degrees about the vertical axis)
target = source.CameraTarget;
offset = source.CameraPosition - target;
other.CameraTarget = target;
other.CameraPosition = target + offset*turn';
other.CameraUpVector = source.CameraUpVector*turn';
other.CameraViewAngle = source.CameraViewAngle;
clear cleanup
end % Ends fcn_INTERNAL_followOpposite

%% fcn_INTERNAL_clearBusy
function fcn_INTERNAL_clearBusy(axesHandle)
if isvalid(axesHandle) && isappdata(axesHandle, 'lockOppositeBusy')
    rmappdata(axesHandle, 'lockOppositeBusy');
end
end % Ends fcn_INTERNAL_clearBusy
