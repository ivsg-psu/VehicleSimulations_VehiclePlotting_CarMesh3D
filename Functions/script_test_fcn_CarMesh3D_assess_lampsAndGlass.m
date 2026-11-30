% script_test_fcn_CarMesh3D_assess_lampsAndGlass.m
% Tests fcn_CarMesh3D_assess_lampsAndGlass (the main window's Validate
% Import question). Runs on a demo copy of the Fit; nothing is saved to it.

% REVISION HISTORY:
%
% 2026_11_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_assess_lampsAndGlass
%   % * First write (drafted with Claude)

%% Set up the workspace
close all;

%% DEMO case: the pictures, in a figure of its own
fprintf(1,'DEMO case: the pictures\n');
demoFiles = fcn_CarMesh3D_makeDemoCopy('2009_Honda_Fit_Sport', DemoFolder=tempname, FigNum=-1);
figNum = 10001;
result = fcn_CarMesh3D_assess_lampsAndGlass(demoFiles.Folder, FigNum=figNum);
assert(strcmp(result.Key, 'lampsAndGlass') && isempty(result.Skip));
assert(contains(result.Note, 'glass faces') && contains(result.Note, 'lamp faces'));
assert(numel(findall(figure(figNum), 'Type', 'axes')) >= 2);
% (the required labels marked * in the key under the pictures; no text
% on the axes, T103)
keyTexts = strings(1, 0);
for objectHandle = findall(figure(figNum))'
    for propertyName = {'String', 'Text', 'DisplayName', 'UserData'}
        if isprop(objectHandle, propertyName{1})
            value = objectHandle.(propertyName{1});
            if ischar(value) || isstring(value) || iscellstr(value)
                keyTexts = [keyTexts, reshape(string(value), 1, [])]; %#ok<AGROW>
            end
        end
    end
end
for layoutHandle = findall(figure(figNum), 'Type', 'tiledlayout')'
    keyTexts = [keyTexts, reshape(string(layoutHandle.XLabel.String), 1, [])]; %#ok<AGROW>
end
assert(any(contains(keyTexts, ' *')), 'the required labels are marked * in the key (T103)');

%% TEST case: check mode: the gate's automatic half
fprintf(1,'TEST case: check\n');
checked = fcn_CarMesh3D_assess_lampsAndGlass(demoFiles.Folder, Mode='check');
assert(islogical(checked.Pass) && checked.Pass && contains(checked.CheckText, 'PASS'));
% (no lamps marked: the automatic check fails; no glass alone does not,
% as an open car has none: the import report's gate, Sean 2026-11-27 02:42)
noLamps = fcn_CarMesh3D_reviewInput(demoFiles.Folder, FigNum=-1);
noLamps.Mesh.LabelFaceLamp(:) = 0;
checked = fcn_CarMesh3D_assess_lampsAndGlass(noLamps, Mode='check');
assert(~checked.Pass && contains(checked.CheckText, 'STOP'), 'no lamps: the automatic check fails');

%% TEST case: the labels the next steps need: glass, headlamps, tail/brake lamps (T100)
fprintf(1,'TEST case: the required labels\n');
noTail = fcn_CarMesh3D_reviewInput(demoFiles.Folder, FigNum=-1);
tailIndex = find(strcmp(cellstr(noTail.Mesh.LabelLampNames), 'tailBrakeLamp'));
noTail.Mesh.LabelFaceLamp(ismember(noTail.Mesh.LabelFaceLamp, tailIndex)) = 0;
checked = fcn_CarMesh3D_assess_lampsAndGlass(noTail, Mode='check');
assert(~checked.Pass && contains(checked.CheckText, 'tail/brake'), 'no tail/brake lamp faces: the check stops');

%% TEST case: describe mode needs no vehicle
fprintf(1,'TEST case: describe\n');
described = fcn_CarMesh3D_assess_lampsAndGlass([], Mode='describe');
assert(all(isfield(described, {'Key','Title','Question','Detail','Answers','ProblemAnswers','Help','GroupKey','GroupTitle','GroupHelp'})));
assert(isequal(described.Answers, {'Yes', 'No'}) && isequal(described.ProblemAnswers, {'No'}));

%% TEST case: the fingerprint changes when a glass or lamp label changes, and not otherwise
fprintf(1,'TEST case: the fingerprint\n');
first = fcn_CarMesh3D_assess_lampsAndGlass(demoFiles.Folder, Mode='fingerprint');
again = fcn_CarMesh3D_assess_lampsAndGlass(demoFiles.Folder, Mode='fingerprint');
assert(strcmp(first.Fingerprint, again.Fingerprint));
vehicle = fcn_CarMesh3D_reviewInput(demoFiles.Folder, FigNum=-1);
glassIndex = find(strcmp(cellstr(vehicle.Mesh.LabelPartNames), 'glass'));
bodyIndex = find(strcmp(cellstr(vehicle.Mesh.LabelPartNames), 'body'));
glassFace = find(vehicle.Mesh.LabelFacePart == glassIndex, 1);
vehicle.Mesh.LabelFacePart(glassFace) = bodyIndex;
changed = fcn_CarMesh3D_assess_lampsAndGlass(vehicle, Mode='fingerprint');
assert(~strcmp(first.Fingerprint, changed.Fingerprint));
% (turning faces over changes no label: the answer stays good; the loop
% Sean found in T100, 2026-11-28 14:52)
flipped = fcn_CarMesh3D_reviewInput(demoFiles.Folder, FigNum=-1);
flipped.Mesh.Faces(1:2:end, :) = flipped.Mesh.Faces(1:2:end, [1 3 2]);
turned = fcn_CarMesh3D_assess_lampsAndGlass(flipped, Mode='fingerprint');
assert(strcmp(first.Fingerprint, turned.Fingerprint), 'turning faces over made the answer out of date');
% (a build moves the corners a few millimeters and changes no label: the
% answer stays good; T110, Sean 2026-11-30 08:23)
moved = fcn_CarMesh3D_reviewInput(demoFiles.Folder, FigNum=-1);
moved.Mesh.Vertices = moved.Mesh.Vertices*1.001 + 0.002;
shifted = fcn_CarMesh3D_assess_lampsAndGlass(moved, Mode='fingerprint');
assert(strcmp(first.Fingerprint, shifted.Fingerprint), 'moving the corners made the answer out of date');

%% TEST case: asked alone in the V&V window, its answer is saved and the vehicle's other answers kept
fprintf(1,'TEST case: asked alone in the V&V window\n');
[~, reviewWindow] = fcn_CarMesh3D_reviewVehicle(demoFiles.Folder, Assessments={@fcn_CarMesh3D_assess_labels}, Reviewer='TST', FlagVisible=false);
hooks = reviewWindow.UserData;
hooks.Answer('Yes', '');
delete(reviewWindow);
[~, reviewWindow] = fcn_CarMesh3D_reviewVehicle(demoFiles.Folder, Assessments={@fcn_CarMesh3D_assess_lampsAndGlass}, Reviewer='TST', FlagVisible=false);
hooks = reviewWindow.UserData;
hooks.Answer('Yes', '');
reviewFile = hooks.ReviewFile();
delete(reviewWindow);
saved = load(reviewFile, 'vvAnswers');
assert(any(saved.vvAnswers.Key == "lampsAndGlass" & saved.vvAnswers.Answer == "Yes"));
assert(any(saved.vvAnswers.Key == "labels" & saved.vvAnswers.Answer == "Yes"), 'the other assessment''s answer is kept');

%% TEST case: the two pictures turn together, as opposite views (Sean, T101)
fprintf(1,'TEST case: locked opposite views\n');
lockFigure = uifigure('Visible', 'off');
lockPanel = uipanel(lockFigure);
fcn_CarMesh3D_assess_lampsAndGlass(vehicle, Parent=lockPanel);
lockAxes = findall(lockFigure, 'Type', 'axes');
assert(numel(lockAxes) == 2);
view(lockAxes(1), 60, 30);
drawnow;
[az1, el1] = view(lockAxes(1));
[az2, el2] = view(lockAxes(2));
assert(abs(mod(az2 - az1, 360) - 180) < 1 && abs(el2 - el1) < 1, 'turning one turns the other to the opposite view');
camzoom(lockAxes(2), 1.5);
drawnow;
assert(abs(lockAxes(1).CameraViewAngle - lockAxes(2).CameraViewAngle) < 1e-6, 'zoom follows too');
assert(~isempty(lockFigure.WindowButtonDownFcn), 'the CAD-style mouse is on');
delete(lockFigure);

%% Clean up
close all;
rmdir(fileparts(demoFiles.Folder), 's');

fprintf(1, 'All tests of fcn_CarMesh3D_assess_lampsAndGlass passed.\n');
