% script_test_fcn_CarMesh3D_assess_faceDirections.m
% Tests fcn_CarMesh3D_assess_faceDirections (the main window's second
% gate, "Do all faces point out?")
%
% This script was written on 2026_11_28 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_11_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_assess_faceDirections
%   % * First write (T100)

%% Set up the workspace
close all;

%% DEMO case: the pictures, in a figure of its own
fprintf(1,'DEMO case: the pictures\n');
demoFiles = fcn_CarMesh3D_makeDemoCopy('2009_Honda_Fit_Sport', DemoFolder=tempname, FigNum=-1);
figNum = 10001;
result = fcn_CarMesh3D_assess_faceDirections(demoFiles.Folder, FigNum=figNum);
assert(strcmp(result.Key, 'faceDirections'));
assert(result.NumOut > 0 && result.NumIn >= 0 && result.NumUnknown >= 0);
assert(numel(findobj(figure(figNum), 'Tag', 'faceDirectionsModel')) == 2, 'two pictures');

%% TEST case: describe mode needs no vehicle
fprintf(1,'TEST case: describe\n');
described = fcn_CarMesh3D_assess_faceDirections([], Mode='describe');
assert(strcmp(described.Key, 'faceDirections') && any(strcmp(described.ProblemAnswers, 'No')));

%% TEST case: check mode: the share of faces pointing in
fprintf(1,'TEST case: check mode\n');
tic;
checked = fcn_CarMesh3D_assess_faceDirections(demoFiles.Folder, Mode='check');
firstSeconds = toc;
assert(islogical(checked.Pass) && ~isempty(checked.CheckText));
tic;
again = fcn_CarMesh3D_assess_faceDirections(demoFiles.Folder, Mode='check');
assert(toc < max(3, firstSeconds/2), 'the second check is kept, not worked out again (the main window asks at every refresh)');
assert(isequal(again.Pass, checked.Pass));
strict = fcn_CarMesh3D_assess_faceDirections(demoFiles.Folder, Mode='check', MaxShareIn=0);
assert(strict.Pass == (strict.NumIn == 0));

%% TEST case: a saved flip changes the fingerprint (the direction counts here)
fprintf(1,'TEST case: the fingerprint follows the flips\n');
first = fcn_CarMesh3D_assess_faceDirections(demoFiles.Folder, Mode='fingerprint');
vehicle = fcn_CarMesh3D_reviewInput(demoFiles.Folder, FigNum=-1);
mesh = vehicle.Mesh;
centers = (mesh.Vertices(mesh.Faces(1:5,1),:) + mesh.Vertices(mesh.Faces(1:5,2),:) + mesh.Vertices(mesh.Faces(1:5,3),:))/3;
edgeOne = mesh.Vertices(mesh.Faces(1:5,2),:) - mesh.Vertices(mesh.Faces(1:5,1),:);
edgeTwo = mesh.Vertices(mesh.Faces(1:5,3),:) - mesh.Vertices(mesh.Faces(1:5,1),:);
normals = -cross(edgeOne, edgeTwo, 2);
normals = normals./max(vecnorm(normals, 2, 2), eps);
faceFlips = struct('Points', centers, 'Normals', normals, 'NumFaces', size(mesh.Faces,1), 'Who', 'TST', 'SavedOn', 'now'); %#ok<NASGU>
save(fullfile(vehicle.Files.Folder, sprintf('faceFlips_%s.mat', vehicle.ID)), 'faceFlips');
flipped = fcn_CarMesh3D_assess_faceDirections(demoFiles.Folder, Mode='fingerprint');
assert(~strcmp(first.Fingerprint, flipped.Fingerprint), 'a saved flip makes an earlier answer out of date');

%% TEST case: moving the corners a little (as a build does) keeps the answer (T110)
fprintf(1,'TEST case: the fingerprint ignores small moves\n');
plain = fcn_CarMesh3D_reviewInput(demoFiles.Folder, FigNum=-1);
plain.Files = rmfield(plain.Files, 'MeshFile');   % (the mesh as given, not the stage-1 mesh from the folder)
before = fcn_CarMesh3D_assess_faceDirections(plain, Mode='fingerprint');
plain.Mesh.Vertices = plain.Mesh.Vertices*1.001 + 0.002;
after = fcn_CarMesh3D_assess_faceDirections(plain, Mode='fingerprint');
assert(strcmp(before.Fingerprint, after.Fingerprint), 'moving the corners made the answer out of date (T110: a build did)');

%% TEST case: Turn Faces Outward and this check judge the same faces (T103, Sean 21:06)
fprintf(1,'TEST case: the window and the check agree\n');
[~, ~, facesWindow] = fcn_CarMesh3D_fixFaceDirections(demoFiles.Folder, FlagVisible=false);
suggested = facesWindow.Suggested();
facesWindow.Flip(suggested(1:2:min(end, 60)));   % (some of the faces pointing in, turned out)
facesWindow.Save();
windowStatus = facesWindow.Status();
facesWindow.Close();
checked = fcn_CarMesh3D_assess_faceDirections(demoFiles.Folder, Mode='check');
if checked.NumIn ~= windowStatus.NumSuggested
    error('the check finds %d faces pointing in, Turn Faces Outward %d: they must agree', checked.NumIn, windowStatus.NumSuggested);
end

%% TEST case: asked alone in the V&V window
fprintf(1,'TEST case: asked in the V&V window\n');
[~, reviewWindow] = fcn_CarMesh3D_reviewVehicle(demoFiles.Folder, Assessments={@fcn_CarMesh3D_assess_faceDirections}, Reviewer='TST', FlagVisible=false);
hooks = reviewWindow.UserData;
hooks.Answer('Yes', '');
reviewFile = hooks.ReviewFile();
delete(reviewWindow);
saved = load(reviewFile, 'vvAnswers');
assert(any(saved.vvAnswers.Key == "faceDirections" & saved.vvAnswers.Answer == "Yes"));

%% Clean up
close all;
try
    rmdir(fileparts(demoFiles.Folder), 's');
catch
end
fprintf(1, 'All tests of fcn_CarMesh3D_assess_faceDirections passed.\n');
