function result = fcn_CarMesh3D_assess_lampsAndGlass(vehicleInput, options)
% fcn_CarMesh3D_assess_lampsAndGlass
% V&V assessment, and the human question of the main window's first gate,
% Validate Import (T99 and Q116 (B), Sean 2026-11-27): "Is every window
% glass, and every lamp a lamp: nothing missed, nothing extra?" The
% vehicle with only its glass (light blue) and its lamps (in their lamp
% colors; a lamp with no kind yet in magenta) colored, everything else
% gray, from the front left and the rear right. Everything after this
% gate rests on these two labels: the face directions use the glass (it is
% seen through), and the build finds the lamp covers from both.
%
% Every V&V assessment function works the same way (the V&V design file,
% Documentation_CarMesh3D_GUIdesign_VandV.md, section 3):
%   Mode='describe'     no vehicle, no file, no figure: its title,
%                       question, answers and tooltip, for the menus
%   Mode='fingerprint'  the fingerprint of the data it would show, without
%                       drawing (so an old answer is known to be out of
%                       date)
%   Mode='draw'         (default) draws its pictures into Parent (or a
%                       figure of its own), then returns
%   Mode='check'        the automatic half of the gate, with no person
%                       needed: Pass (true or false) and CheckText (Q116,
%                       Sean 2026-11-27 21:48: each gate is one assessment
%                       function, the main window only routes)
%
% FORMAT:
%
%       result = fcn_CarMesh3D_assess_lampsAndGlass(vehicleInput,...
%           (Mode=mode), (Key=key), (Parent=panel), (FigNum=figNum))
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
%      Key: which question; this one has one ('lampsAndGlass').
%
%      Parent: the panel to draw in; [] (default) for a figure of its own.
%
%      FigNum: the figure to use with no Parent; -1 for fast mode.
%
% OUTPUTS:
%
%      result: a structure with Key, Title, Question, Detail, Answers,
%      ProblemAnswers, Help, GroupKey, GroupTitle, GroupHelp; and, in the
%      other modes, Fingerprint, Skip ('' or why it cannot be asked) and
%      Note (how many glass and lamp faces); in check mode also Pass and
%      CheckText. The automatic check: there are glass faces and lamp
%      faces, and no face is both (the import report's gate,
%      fcn_CarMesh3D_importReport).
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_reviewInput, fcn_CarMesh3D_assessAxes, fcn_CarMesh3D_importReport,
%      fcn_CarMesh3D_plotLabels, fcn_CarMesh3D_plotVehicle,
%      fcn_CarMesh3D_fingerprint
%
% EXAMPLES:
%
%       fcn_CarMesh3D_assess_lampsAndGlass('2009_Honda_Fit_Sport', FigNum=1);
%
%       % Asked as a question, alone (as the main window's Validate Import):
%       fcn_CarMesh3D_reviewVehicle('2009_Honda_Fit_Sport', Assessments={@fcn_CarMesh3D_assess_lampsAndGlass});
%
%       See the script: script_test_fcn_CarMesh3D_assess_lampsAndGlass.m
%       for a full test suite.
%
% This function was written on 2026_11_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_11_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_assess_lampsAndGlass
%   % * First write: the human question of the main window's first gate
%   %   % (Validate Import)
%   % * Mode='check': the gate's automatic half (Q116, Sean 21:48)

% 2026_11_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_assess_lampsAndGlass
%   % * The CAD-style mouse on both pictures, locked as opposite views
%   %   % (Sean, T101)
%   % * Glass, headlamps and tail/brake lamps required (marked * in the
%   %   % key); the question in Sean's words (T100, 22:22)

% TO-DO:
%
% (none)

arguments
    vehicleInput            % Vehicle ID, folder or reviewInput structure ([] to describe)
    options.Mode = 'draw'   % 'draw', 'describe', 'fingerprint' or 'check'
    options.Key = ''        % Which question ('' for the first)
    options.Parent = []     % The panel to draw in
    options.FigNum = []     % A figure of its own; -1 fast mode
end

%% Main code
described = struct('Key', 'lampsAndGlass', 'Title', 'Lamps and glass', ...
    'Question', ['Is glass labeled only where glass is expected (the window openings, or over lamps)? ' ...
    'And is every area that gives off exterior light labeled as some type of lamp (the required ones are marked * in the key)? ' ...
    'Answer Yes only if both are yes.'], ...
    'Answers', {{'Yes', 'No'}}, 'ProblemAnswers', {{'No'}}, ...
    'Help', ['Only the glass (light blue) and the lamps (in their lamp colors; magenta for a lamp with no ' ...
    'kind yet) are colored; everything else is gray. No if a window is gray (missed), a lamp is gray ' ...
    '(missed), or something that is neither is colored (extra), such as a grille in lamp colors or ' ...
    'a body panel in glass blue. Which lamp is which is checked later (Full Labels).'], ...
    'Detail', 'If No: fix it with First Labels (the painter), then Validate Import again. Do not select Yes if unsure.', ...
    'GroupKey', 'lampsAndGlass', 'GroupTitle', 'Lamps and glass', ...
    'GroupHelp', 'Lamps and glass told apart from the body (the first gate, Validate Import)');
if strcmpi(options.Mode, 'describe')
    result = described;
    return;
end

vehicle = fcn_CarMesh3D_reviewInput(vehicleInput, FigNum=-1);
mesh = vehicle.Mesh;
result = described;
result.Skip = '';
partNames = cellstr(fcn_INTERNAL_field(mesh, 'LabelPartNames'));
facePart = fcn_INTERNAL_field(mesh, 'LabelFacePart');
glassIndex = find(strcmp(partNames, 'glass'));
lightIndex = find(strcmp(partNames, 'light'));
flagGlass = ismember(facePart(:), glassIndex);
flagLamp = ismember(facePart(:), lightIndex);
lampKind = fcn_INTERNAL_field(mesh, 'LabelFaceLamp');
if numel(lampKind) == numel(flagLamp)
    flagLamp = flagLamp | lampKind(:) > 0;
end
% (each face's corners sorted: turning a face over changes no label, so
% it must not make the answer out of date; T100, Sean 2026-11-28 14:52.
% The corners' places are left out, only how many there are kept: a build
% moves them by a few millimeters (fitting the sizes) and changes no
% label, so it must not make the answer out of date either; T110, Sean
% 2026-11-30 08:23)
result.Fingerprint = fcn_CarMesh3D_fingerprint(size(mesh.Vertices, 1), sort(mesh.Faces, 2), double(flagGlass), double(flagLamp));
result.Note = sprintf('%s: %d glass faces, %d lamp faces', vehicle.Name, nnz(flagGlass), nnz(flagLamp));
if isempty(facePart)
    result.Skip = 'The mesh has no labels yet.';
end
if strcmpi(options.Mode, 'fingerprint')
    return;
end
if strcmpi(options.Mode, 'check')
    % (the automatic half: the import report's gate)
    result.Pass = false;
    result.CheckText = 'The mesh has no labels yet.';
    if isempty(result.Skip)
        report = fcn_CarMesh3D_importReport(mesh, FigNum=-1);
        result.Pass = logical(report.Gate);
        result.CheckText = report.GateText;
        % (the labels the next steps need, marked * in the pictures: glass,
        % (Turn Faces Outward sees through it; the build finds lamp covers
        % and the 2D outline from it), headlamps and tail/brake lamps; T100, Sean 14:48,
        % 14:55 and 15:20)
        missing = fcn_INTERNAL_missingRequired(mesh, flagGlass);
        if ~isempty(missing)
            result.Pass = false;
            result.CheckText = sprintf('STOP: no %s faces (needed next: marked *)', strjoin(missing, ' and no '));
        end
        % (glass in an odd place, low on the body and not over a lamp, is most
        % often a mislabel: said, and shown orange in the pictures, but not a
        % stop; the person decides. It finds the stray piece under the Fit's
        % H, Sean T100 and T106)
        result.NumOddGlass = report.NumElsewhereFaces;
        if result.Pass && report.NumElsewhereFaces > 0
            result.CheckText = sprintf(['%s; but %d glass face(s) in an odd place (low, not over a lamp; orange in ' ...
                'the pictures): look before answering'], result.CheckText, report.NumElsewhereFaces);
        end
    end
    return;
end

% The pictures: glass and lamps in their label colors, the rest gray
[labelMesh, legendEntries] = fcn_CarMesh3D_plotLabels(mesh, FigNum=-1);
if isfield(labelMesh, 'FaceColors') && size(labelMesh.FaceColors, 1) == numel(flagGlass)
    labelMesh.FaceColors(~(flagGlass | flagLamp), :) = repmat([0.78 0.78 0.78], nnz(~(flagGlass | flagLamp)), 1);
end
keepLegend = arrayfun(@(entry) ~any(strcmpi(entry.Name, {'body', 'trim', 'wheel', 'wheels', 'interior'})), legendEntries);
legendEntries = legendEntries(keepLegend);
% (glass in an odd place, orange: low on the body and not over a lamp,
% most often a mislabel; the import report finds it)
oddGlass = false(numel(flagGlass), 1);
if any(flagGlass) && isempty(result.Skip)
    report = fcn_CarMesh3D_importReport(mesh, FigNum=-1);
    if numel(report.GlassWhere) == numel(flagGlass)
        oddGlass = report.GlassWhere(:) == 3;
    end
end
result.NumOddGlass = nnz(oddGlass);
if any(oddGlass) && isfield(labelMesh, 'FaceColors') && size(labelMesh.FaceColors, 1) == numel(oddGlass)
    labelMesh.FaceColors(oddGlass, :) = repmat([1 0.45 0], nnz(oddGlass), 1);
    if ~isempty(legendEntries)
        legendEntries(end+1) = legendEntries(end);
        legendEntries(end).Name = 'glass in an odd place?';
        legendEntries(end).Color = [1 0.45 0];
    end
end
% (the labels the next steps need, marked *, with a key; T100)
for ith_entry = 1:numel(legendEntries)
    if any(strcmpi(legendEntries(ith_entry).Name, {'glass', 'headlamp', 'tail/brake lamp'}))
        legendEntries(ith_entry).Name = [legendEntries(ith_entry).Name ' *'];
    end
end
captions = {'Glass and lamps, from the front left', 'Glass and lamps, from the rear right'};
axesHandles = fcn_CarMesh3D_assessAxes(options.Parent, 2, Legend=legendEntries, FigNum=options.FigNum);
views = [145 20; -35 20];   % (azimuth, elevation: front left, rear right; +x forward, +y left)
for ith_view = 1:2
    fcn_CarMesh3D_plotVehicle(labelMesh, AxesHandle=axesHandles(ith_view), FigNum=-1);
    view(axesHandles(ith_view), views(ith_view, 1), views(ith_view, 2));
    axis(axesHandles(ith_view), 'equal', 'off');
    title(axesHandles(ith_view), captions{ith_view}, 'FontWeight', 'normal', 'FontSize', 11);
    axesHandles(ith_view).Title.Visible = 'on';
end
% (the CAD-style mouse on both pictures, locked together so the second is
% always the view from the opposite side, 180 degrees round: turn one and
% the other follows; Sean, T101, 2026-11-28 13:13)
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

%% fcn_INTERNAL_field
function value = fcn_INTERNAL_field(structure, name)
% A field's value, or [] when the structure has no such field
value = [];
if isfield(structure, name)
    value = structure.(name);
end
end % Ends fcn_INTERNAL_field

%% fcn_INTERNAL_missingRequired
function missing = fcn_INTERNAL_missingRequired(mesh, flagGlass)
% The labels the next steps need that the mesh has no faces of
missing = {};
if ~any(flagGlass)
    missing{end+1} = 'glass';
end
lampNames = cellstr(fcn_INTERNAL_field(mesh, 'LabelLampNames'));
faceLamp = fcn_INTERNAL_field(mesh, 'LabelFaceLamp');
% (glass, headlamps and tail/brake lamps: Sean, T100, 14:48 and 15:20)
requiredLamps = {'headlamp', 'headlamp'; 'tailBrakeLamp', 'tail/brake lamp'};
for ith_lamp = 1:size(requiredLamps, 1)
    lampIndex = find(strcmp(lampNames, requiredLamps{ith_lamp, 1}));
    if isempty(lampIndex) || ~any(ismember(faceLamp(:), lampIndex))
        missing{end+1} = requiredLamps{ith_lamp, 2}; %#ok<AGROW>
    end
end
end % Ends fcn_INTERNAL_missingRequired
