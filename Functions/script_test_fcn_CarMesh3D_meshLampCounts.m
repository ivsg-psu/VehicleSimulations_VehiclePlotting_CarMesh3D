% script_test_fcn_CarMesh3D_meshLampCounts.m
% Tests fcn_CarMesh3D_meshLampCounts
% The counts of a mesh's lamp faces: the faces with a lamp kind, and the
% light faces without one (layer 2 of the process design, ruling RL12).
% Most cases use a small mesh made here. The case on the Fit only READS
% its folder (its built mesh); nothing is written anywhere.
%
% "The same numbers as the main window's": the main window's own function
% (fcn_INTERNAL_lampKinds, a local function of fcn_CarMesh3D_main) cannot
% be called from outside, so its lines are RESTATED here, in
% fcn_INTERNAL_mainLampKinds below (copied on 2026-12-27, with the mesh
% given in place of the mesh file's name). The comparison is therefore
% with a copy: it shows that the two agree as long as the copy is true to
% main, and it does not notice a later change of main.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_meshLampCounts
%   % * First write (drafted with Claude)

% TO-DO:
%
% (none)

%% Set up the workspace
close all;

% For automatic testing only: what must be the same at the end
numFiguresBefore = numel(findall(groot, 'Type', 'figure'));
numTimersBefore = numel(timerfindall);

%% DEMO case: the lamp counts of a small labeled mesh
figNum = 10001;
titleString = sprintf('DEMO case: the lamp counts of a small labeled mesh');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% vehicleMesh: a labeled mesh. Here six faces: two body, one trim, one
% glass, and two lights (a headlamp and a turn signal)
vehicleMesh = fcn_INTERNAL_smallMesh();
counts = fcn_CarMesh3D_meshLampCounts(vehicleMesh);

% Check variable types and sizes
countNames = {'FlagLabeled', 'NumFaces', 'NumLightFaces', 'NumLampFaces', 'NumWithoutKind', 'FlagEveryLampHasKind'};
assert(isstruct(counts) && isscalar(counts) && isequal(fieldnames(counts)', countNames));
assert(islogical(counts.FlagLabeled) && isscalar(counts.FlagLabeled));
assert(islogical(counts.FlagEveryLampHasKind) && isscalar(counts.FlagEveryLampHasKind));
assert(isnumeric(counts.NumFaces) && isscalar(counts.NumFaces) && isnumeric(counts.NumLightFaces) && isscalar(counts.NumLightFaces));
assert(isnumeric(counts.NumLampFaces) && isscalar(counts.NumLampFaces) && isnumeric(counts.NumWithoutKind) && isscalar(counts.NumWithoutKind));

% Check variable values
assert(counts.FlagLabeled && counts.NumFaces == 6 && counts.NumLightFaces == 2);
assert(counts.NumLampFaces == 2 && counts.NumWithoutKind == 0 && counts.FlagEveryLampHasKind);
fcn_INTERNAL_assertSameAsMain(vehicleMesh, counts);

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% DEMO case: the lamp counts of a real vehicle's built mesh (the Fit, read only)
figNum = 10002;
titleString = sprintf('DEMO case: the lamp counts of a real vehicle''s built mesh');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% For automatic testing only: the Fit's own folder, which is only read
repoRoot = fileparts(fileparts(which('fcn_CarMesh3D_meshLampCounts')));
fitFolder = fullfile(repoRoot, 'Data', 'BodyStyles', 'Hatchback', '2009_Honda_Fit_Sport');
assert(isfolder(fitFolder), 'The Fit''s folder was not found: %s', fitFolder);

% The mesh the main window counts is the built one: what the last build
% saved
fprintf(1, 'Loading the Fit''s built mesh (a second or two)...\n');
builtMesh = fcn_CarMesh3D_meshForm(fitFolder, 'built');
fitCounts = fcn_CarMesh3D_meshLampCounts(builtMesh);
fprintf(1, '  The Fit''s built mesh: %d faces, %d light faces, %d lamp faces with a kind, %d light faces without one; every lamp has a kind: %d\n', ...
    fitCounts.NumFaces, fitCounts.NumLightFaces, fitCounts.NumLampFaces, fitCounts.NumWithoutKind, fitCounts.FlagEveryLampHasKind);
[fitMark, fitText] = fcn_INTERNAL_mainLampKinds(builtMesh);
fprintf(1, '  The main window''s rule (restated) on the same mesh: mark ''%s'', text "%s"\n', fitMark, fitText);

% Check variable values
assert(fitCounts.FlagLabeled && fitCounts.NumFaces == size(builtMesh.Faces, 1));
assert(fitCounts.NumLampFaces > 0 && fitCounts.NumLightFaces > 0);
assert(fitCounts.NumWithoutKind >= 0 && fitCounts.NumWithoutKind <= fitCounts.NumLightFaces);
fcn_INTERNAL_assertSameAsMain(builtMesh, fitCounts);
% (the same mesh again gives the same counts)
assert(isequal(fcn_CarMesh3D_meshLampCounts(builtMesh), fitCounts));

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a light face without a kind
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: a light face without a kind\n', figNum);
% (face 6, a light, loses its kind: one lamp face fewer, one without)
changedMesh = vehicleMesh;
changedMesh.LabelFaceLamp(6) = 0;
changed = fcn_CarMesh3D_meshLampCounts(changedMesh);
assert(changed.NumLampFaces == counts.NumLampFaces - 1 && changed.NumWithoutKind == counts.NumWithoutKind + 1);
assert(changed.NumLightFaces == counts.NumLightFaces && ~changed.FlagEveryLampHasKind);
fcn_INTERNAL_assertSameAsMain(changedMesh, changed);
% (both lights lose their kind: no lamp face at all)
changedMesh.LabelFaceLamp(5) = 0;
changed = fcn_CarMesh3D_meshLampCounts(changedMesh);
assert(changed.NumLampFaces == 0 && changed.NumWithoutKind == 2 && ~changed.FlagEveryLampHasKind);
fcn_INTERNAL_assertSameAsMain(changedMesh, changed);
% (a body face made a light, with no kind: one more without)
changedMesh = vehicleMesh;
changedMesh.LabelFacePart(1) = 3;
changed = fcn_CarMesh3D_meshLampCounts(changedMesh);
assert(changed.NumLightFaces == 3 && changed.NumLampFaces == 2 && changed.NumWithoutKind == 1 && ~changed.FlagEveryLampHasKind);
fcn_INTERNAL_assertSameAsMain(changedMesh, changed);
% (the same on the Fit's mesh, in memory: one of its lamp faces loses its kind)
if isfield(builtMesh, 'LabelFaceLamp')
    lightIndex = find(strcmp(cellstr(builtMesh.LabelPartNames), 'light'));
    oneLampFace = find(ismember(builtMesh.LabelFacePart(:), lightIndex) & double(builtMesh.LabelFaceLamp(:)) > 0, 1);
    assert(~isempty(oneLampFace));
    changedFit = builtMesh;
    changedFit.LabelFaceLamp(oneLampFace) = 0;
    changed = fcn_CarMesh3D_meshLampCounts(changedFit);
    assert(changed.NumLampFaces == fitCounts.NumLampFaces - 1 && changed.NumWithoutKind == fitCounts.NumWithoutKind + 1 && ~changed.FlagEveryLampHasKind);
    fcn_INTERNAL_assertSameAsMain(changedFit, changed);
end
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the main window's rule at its edges
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: the rule at its edges\n', figNum);
% (a lamp kind on a face that is NOT a light, here a body face: it is
% counted as a lamp face, as the main window counts it)
changedMesh = vehicleMesh;
changedMesh.LabelFaceLamp(1) = 2;
changed = fcn_CarMesh3D_meshLampCounts(changedMesh);
assert(changed.NumLampFaces == 3 && changed.NumWithoutKind == 0 && changed.NumLightFaces == 2 && changed.FlagEveryLampHasKind);
fcn_INTERNAL_assertSameAsMain(changedMesh, changed);
% (no light face at all, and a kind on a body face: "every lamp has a
% kind" is true, by the main window's rule)
changedMesh = vehicleMesh;
changedMesh.LabelFacePart(5:6) = 1;
changed = fcn_CarMesh3D_meshLampCounts(changedMesh);
assert(changed.NumLightFaces == 0 && changed.NumLampFaces == 2 && changed.NumWithoutKind == 0 && changed.FlagEveryLampHasKind);
fcn_INTERNAL_assertSameAsMain(changedMesh, changed);
% (no part named light)
changedMesh = vehicleMesh;
changedMesh.LabelPartNames = {'body', 'glass', 'lamp', 'trim'};
changed = fcn_CarMesh3D_meshLampCounts(changedMesh);
assert(changed.FlagLabeled && changed.NumLightFaces == 0 && changed.NumLampFaces == 2 && changed.NumWithoutKind == 0);
fcn_INTERNAL_assertSameAsMain(changedMesh, changed);
% (no LabelFaceLamp: every light face is without a kind)
changedMesh = rmfield(vehicleMesh, 'LabelFaceLamp');
changed = fcn_CarMesh3D_meshLampCounts(changedMesh);
assert(changed.FlagLabeled && changed.NumLampFaces == 0 && changed.NumWithoutKind == 2 && ~changed.FlagEveryLampHasKind);
fcn_INTERNAL_assertSameAsMain(changedMesh, changed);
% (a LabelFaceLamp that does not have one entry per face is not used)
changedMesh = vehicleMesh;
changedMesh.LabelFaceLamp = [1; 2];
changed = fcn_CarMesh3D_meshLampCounts(changedMesh);
assert(changed.NumLampFaces == 0 && changed.NumWithoutKind == 2);
fcn_INTERNAL_assertSameAsMain(changedMesh, changed);
% (a kind that is not a number, NaN: neither a lamp face nor "without")
changedMesh = vehicleMesh;
changedMesh.LabelFaceLamp = double(vehicleMesh.LabelFaceLamp);
changedMesh.LabelFaceLamp(6) = NaN;
changed = fcn_CarMesh3D_meshLampCounts(changedMesh);
assert(changed.NumLampFaces == 1 && changed.NumWithoutKind == 0 && changed.FlagEveryLampHasKind);
fcn_INTERNAL_assertSameAsMain(changedMesh, changed);
% (the same labels held as other kinds of number, as rows, and the names
% as strings: the same counts)
changedMesh = vehicleMesh;
changedMesh.LabelFacePart = single(vehicleMesh.LabelFacePart');
changedMesh.LabelFaceLamp = uint8(vehicleMesh.LabelFaceLamp');
changedMesh.LabelPartNames = string(vehicleMesh.LabelPartNames');
assert(isequal(fcn_CarMesh3D_meshLampCounts(changedMesh), counts));
fcn_INTERNAL_assertSameAsMain(changedMesh, counts);
% (a mesh with no face)
changedMesh = vehicleMesh;
changedMesh.Faces = zeros(0, 3);
changedMesh.LabelFacePart = zeros(0, 1);
changedMesh.LabelFaceLamp = zeros(0, 1);
changed = fcn_CarMesh3D_meshLampCounts(changedMesh);
assert(changed.FlagLabeled && changed.NumFaces == 0 && changed.NumLampFaces == 0 && changed.NumWithoutKind == 0 && ~changed.FlagEveryLampHasKind);
fcn_INTERNAL_assertSameAsMain(changedMesh, changed);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a mesh without labels is "not labeled", not an error
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: a mesh without labels\n', figNum);
notLabeled = struct('FlagLabeled', false, 'NumFaces', NaN, 'NumLightFaces', NaN, 'NumLampFaces', NaN, 'NumWithoutKind', NaN, 'FlagEveryLampHasKind', false);
unlabeledMeshes = {rmfield(vehicleMesh, 'LabelFacePart'), rmfield(vehicleMesh, 'LabelPartNames'), ...
    struct('Vertices', vehicleMesh.Vertices, 'Faces', vehicleMesh.Faces), struct()};
for ithMesh = 1:numel(unlabeledMeshes)
    assert(isequaln(fcn_CarMesh3D_meshLampCounts(unlabeledMeshes{ithMesh}), notLabeled), 'Unlabeled mesh %d', ithMesh);
    % (the main window's rule: its starting mark and sentence)
    [mark, text] = fcn_INTERNAL_mainLampKinds(unlabeledMeshes{ithMesh});
    assert(strcmp(mark, 'notDone') && strcmp(text, 'Paint which lamp is which.'));
end
% (labels that cannot be counted, part names that are numbers: the same,
% as the main window's function says 'notDone' for an error inside it)
changedMesh = vehicleMesh;
changedMesh.LabelPartNames = [1 2 3 4];
assert(isequaln(fcn_CarMesh3D_meshLampCounts(changedMesh), notLabeled));
[mark, text] = fcn_INTERNAL_mainLampKinds(changedMesh);
assert(strcmp(mark, 'notDone') && strcmp(text, 'Paint which lamp is which.'));
% (what is not a mesh at all is an error)
notMeshes = {[], 7, 'aMesh', {vehicleMesh}, [vehicleMesh vehicleMesh]};
for ithMesh = 1:numel(notMeshes)
    errorID = '';
    try
        fcn_CarMesh3D_meshLampCounts(notMeshes{ithMesh});
    catch meshError
        errorID = meshError.identifier;
    end
    assert(strcmp(errorID, 'CarMesh3D:badInput'), 'Not a mesh %d: no error, or another: "%s"', ithMesh, errorID);
end
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Fast Mode Tests
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%  ______        _     __  __           _        _______        _
% |  ____|      | |   |  \/  |         | |      |__   __|      | |
% | |__ __ _ ___| |_  | \  / | ___   __| | ___     | | ___  ___| |_ ___
% |  __/ _` / __| __| | |\/| |/ _ \ / _` |/ _ \    | |/ _ \/ __| __/ __|
% | | | (_| \__ \ |_  | |  | | (_) | (_| |  __/    | |  __/\__ \ |_\__ \
% |_|  \__,_|___/\__| |_|  |_|\___/ \__,_|\___|    |_|\___||___/\__|___/
%
%
% See: http://patorjk.com/software/taag/#p=display&f=Big&t=Fast%20Mode%20Tests
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% Basic fast mode - NO FIGURE
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty figNum\n',figNum);
assert(isequal(fcn_CarMesh3D_meshLampCounts(vehicleMesh, FigNum=[]), counts));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
assert(isequal(fcn_CarMesh3D_meshLampCounts(vehicleMesh, FigNum=-1), counts));
assert(isequal(fcn_CarMesh3D_meshLampCounts(builtMesh, FigNum=-1), fitCounts));
% (in fast mode what is not a mesh is not checked: it is "not labeled")
assert(isequaln(fcn_CarMesh3D_meshLampCounts(7, FigNum=-1), notLabeled));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Compare speeds of pre-calculation versus post-calculation versus a fast variant
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
numRepeats = 20;
startTime = tic;
for ithRepeat = 1:numRepeats
    fcn_CarMesh3D_meshLampCounts(builtMesh, FigNum=[]);
end
secondsNormal = toc(startTime) / numRepeats;
startTime = tic;
for ithRepeat = 1:numRepeats
    fcn_CarMesh3D_meshLampCounts(builtMesh, FigNum=-1);
end
secondsFast = toc(startTime) / numRepeats;
fprintf(1, '  The Fit''s built mesh: %.5f s a call with the checks, %.5f s in fast mode\n', secondsNormal, secondsFast);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Nothing left behind
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);
assert(numel(timerfindall) == numTimersBefore);

%% BUG cases
% (none)

%% Fail conditions
if 1==0
    %% Not a mesh
    fcn_CarMesh3D_meshLampCounts(7);
end

%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   ______                _   _
%  |  ____|              | | (_)
%  | |__ _   _ _ __   ___| |_ _  ___  _ __  ___
%  |  __| | | | '_ \ / __| __| |/ _ \| '_ \/ __|
%  | |  | |_| | | | | (__| |_| | (_) | | | \__ \
%  |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Functions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_smallMesh
function vehicleMesh = fcn_INTERNAL_smallMesh()
% A small labeled mesh: six faces in a strip. Faces 1 and 2 are body,
% face 3 is trim, face 4 is glass, face 5 is a light with the kind
% headlamp, face 6 a light with the kind turn signal.
vehicleMesh.Vertices = [0 0 0; 1 0 0; 0 1 0; 1 1 0; 0 2 0; 1 2 0; 0 3 0; 1 3 0];
vehicleMesh.Faces = [1 2 3; 2 4 3; 3 4 5; 4 6 5; 5 6 7; 6 8 7];
vehicleMesh.LabelPartNames = {'body', 'glass', 'light', 'trim'};
vehicleMesh.LabelFacePart = [1; 1; 4; 2; 3; 3];
vehicleMesh.LabelLampNames = {'headlamp', 'turnSignalLamp', 'reflector'};
vehicleMesh.LabelFaceLamp = [0; 0; 0; 0; 1; 2];
end % Ends fcn_INTERNAL_smallMesh

%% fcn_INTERNAL_mainLampKinds
function [mark, text] = fcn_INTERNAL_mainLampKinds(vehicleMesh)
% The lines of fcn_CarMesh3D_main's local function fcn_INTERNAL_lampKinds,
% RESTATED (copied 2026-12-27; main's function cannot be called from
% here). The one change: main is given the mesh FILE and loads it
% (loaded = load(meshFile, 'vehicleMesh')); here the mesh is given.
mark = 'notDone';
text = 'Paint which lamp is which.';
try
    if ~isfield(vehicleMesh, 'LabelFacePart') || ~isfield(vehicleMesh, 'LabelPartNames')
        return;
    end
    lightIndex = find(strcmp(cellstr(vehicleMesh.LabelPartNames), 'light'));
    flagLight = ismember(vehicleMesh.LabelFacePart(:), lightIndex);
    lampKind = zeros(numel(flagLight), 1);
    if isfield(vehicleMesh, 'LabelFaceLamp') && numel(vehicleMesh.LabelFaceLamp) == numel(flagLight)
        lampKind = double(vehicleMesh.LabelFaceLamp(:));
    end
    numWithout = nnz(flagLight & lampKind == 0);
    numLamp = nnz(lampKind > 0);
    if numLamp > 0 && numWithout == 0
        mark = 'done';
        text = sprintf('%d lamp faces, every one with a kind.', numLamp);
    else
        text = sprintf('%d lamp faces with a kind; %d light faces without one.', numLamp, numWithout);
    end
catch
end
end % Ends fcn_INTERNAL_mainLampKinds

%% fcn_INTERNAL_assertSameAsMain
function fcn_INTERNAL_assertSameAsMain(vehicleMesh, counts)
% The counts give the main window's mark and sentence for the same mesh:
% the mark is 'done' exactly when FlagEveryLampHasKind is true, and the
% sentence written from the counts is the main window's, word for word.
[mark, text] = fcn_INTERNAL_mainLampKinds(vehicleMesh);
assert(strcmp(mark, 'done') == counts.FlagEveryLampHasKind, 'The mark differs from the main window''s');
if counts.FlagEveryLampHasKind
    textFromCounts = sprintf('%d lamp faces, every one with a kind.', counts.NumLampFaces);
else
    textFromCounts = sprintf('%d lamp faces with a kind; %d light faces without one.', counts.NumLampFaces, counts.NumWithoutKind);
end
assert(strcmp(text, textFromCounts), 'The numbers differ from the main window''s: "%s" against "%s"', textFromCounts, text);
end % Ends fcn_INTERNAL_assertSameAsMain
