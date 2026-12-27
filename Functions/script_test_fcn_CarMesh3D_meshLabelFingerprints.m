% script_test_fcn_CarMesh3D_meshLabelFingerprints.m
% Tests fcn_CarMesh3D_meshLabelFingerprints
% Two fingerprints of a mesh's labels: which faces are covers (glass or
% light), and what each face is called as a lamp (rule R9 of the process
% design). Most cases use a small mesh made here. The cases on the Fit
% only READ its folder (its saved label edits and its stage-1 mesh); the
% edits are changed in memory and nothing is written anywhere.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_meshLabelFingerprints
%   % * First write (drafted with Claude)

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_meshLabelFingerprints
%   % * A second vehicle with saved label edits, when one exists

%% Set up the workspace
close all;

% For automatic testing only: what must be the same at the end
numFiguresBefore = numel(findall(groot, 'Type', 'figure'));
numTimersBefore = numel(timerfindall);

%% DEMO case: the two fingerprints of a small labeled mesh
figNum = 10001;
titleString = sprintf('DEMO case: the two fingerprints of a small labeled mesh');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% vehicleMesh: a labeled mesh. Here six faces: two body, one trim that is
% also glass, one glass over the headlamp, and two lights (a headlamp,
% and a turn signal that is also a reflector)
vehicleMesh = fcn_INTERNAL_smallMesh();
[fingerprints, info] = fcn_CarMesh3D_meshLabelFingerprints(vehicleMesh);

% Check variable types and sizes
assert(isstruct(fingerprints) && isequal(fieldnames(fingerprints)', {'Covers', 'Names'}));
assert(ischar(fingerprints.Covers) && isequal(size(fingerprints.Covers), [1 64]));
assert(ischar(fingerprints.Names) && isequal(size(fingerprints.Names), [1 64]));
assert(isstruct(info) && isequal(fieldnames(info)', {'NumFaces', 'NumCoverFaces', 'NumLampFaces', 'LampNamesUsed'}));

% Check variable values
assert(~strcmp(fingerprints.Covers, fingerprints.Names));
assert(info.NumFaces == 6 && info.NumCoverFaces == 4 && info.NumLampFaces == 3);
assert(isequal(info.LampNamesUsed, {'headlamp', 'reflector', 'turnSignalLamp'}));

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% DEMO case: the fingerprints of a real vehicle's labels (the Fit, read only)
figNum = 10002;
titleString = sprintf('DEMO case: the fingerprints of a real vehicle''s labels');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% For automatic testing only: the Fit's own folder, which is only read
repoRoot = fileparts(fileparts(which('fcn_CarMesh3D_meshLabelFingerprints')));
fitFolder = fullfile(repoRoot, 'Data', 'BodyStyles', 'Hatchback', '2009_Honda_Fit_Sport');
assert(isfolder(fitFolder), 'The Fit''s folder was not found: %s', fitFolder);

% The mesh to fingerprint is the labeled form: the stage-1 mesh with the
% saved label edits replayed on it
fprintf(1, 'Loading the Fit''s labeled mesh (a few seconds)...\n');
startTime = tic;
labeledMesh = fcn_CarMesh3D_meshForm(fitFolder, 'labeled');
secondsForMesh = toc(startTime);
startTime = tic;
[fitFingerprints, fitInfo] = fcn_CarMesh3D_meshLabelFingerprints(labeledMesh);
secondsForFingerprints = toc(startTime);
fprintf(1, '  %d faces, %d covers, %d lamp faces; the labeled mesh took %.2f s, the fingerprints %.3f s\n', ...
    fitInfo.NumFaces, fitInfo.NumCoverFaces, fitInfo.NumLampFaces, secondsForMesh, secondsForFingerprints);

% Check variable values
assert(fitInfo.NumFaces == size(labeledMesh.Faces, 1));
assert(fitInfo.NumCoverFaces > 0 && fitInfo.NumCoverFaces < fitInfo.NumFaces);
assert(fitInfo.NumLampFaces > 0);
% (the same mesh again gives the same fingerprints)
assert(isequal(fcn_CarMesh3D_meshLabelFingerprints(labeledMesh), fitFingerprints));

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: naming work leaves the covers the same
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: naming work leaves the covers the same\n', figNum);
% (a lamp renamed: face 5 from headlamp to turn signal)
changedMesh = vehicleMesh;
changedMesh.LabelFaceLamp(5) = 2;
changed = fcn_CarMesh3D_meshLabelFingerprints(changedMesh);
assert(strcmp(changed.Covers, fingerprints.Covers) && ~strcmp(changed.Names, fingerprints.Names));
% (a further lamp added to face 5)
changedMesh = vehicleMesh;
changedMesh.LabelFaceAlsoLamps(5, 3) = true;
changed = fcn_CarMesh3D_meshLabelFingerprints(changedMesh);
assert(strcmp(changed.Covers, fingerprints.Covers) && ~strcmp(changed.Names, fingerprints.Names));
% (a face's OWN lamp marked in the table of further lamps, as
% fcn_CarMesh3D_editLabels does on every lamp face once any edit uses
% further lamps: nobody renamed anything, so nothing changes)
changedMesh = vehicleMesh;
changedMesh.LabelFaceAlsoLamps(5, 1) = true;
changedMesh.LabelFaceAlsoLamps(6, 2) = true;
assert(isequal(fcn_CarMesh3D_meshLabelFingerprints(changedMesh), fingerprints));
% (the same labels held as other kinds of number, and as rows)
changedMesh = vehicleMesh;
changedMesh.LabelFacePart = single(vehicleMesh.LabelFacePart');
changedMesh.LabelFaceLamp = uint8(vehicleMesh.LabelFaceLamp');
changedMesh.LabelFaceCoverLamp = int32(vehicleMesh.LabelFaceCoverLamp');
changedMesh.LabelFaceAlsoLamps = double(vehicleMesh.LabelFaceAlsoLamps);
changedMesh.LabelPartNames = string(vehicleMesh.LabelPartNames');
changedMesh.LabelLampNames = string(vehicleMesh.LabelLampNames');
assert(isequal(fcn_CarMesh3D_meshLabelFingerprints(changedMesh), fingerprints));
% (a colour changed: neither fingerprint looks at colours)
changedMesh = vehicleMesh;
changedMesh.FaceColors(5, :) = [1 0 0];
assert(isequal(fcn_CarMesh3D_meshLabelFingerprints(changedMesh), fingerprints));
% (a body face made trim: neither a cover nor a lamp)
changedMesh = vehicleMesh;
changedMesh.LabelFacePart(1) = 4;
assert(isequal(fcn_CarMesh3D_meshLabelFingerprints(changedMesh), fingerprints));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: glass and light are one kind of cover (decision D026)
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: glass and light are one kind of cover\n', figNum);
% (the glass face 4 made a light, with a lamp name: the covers are the
% same faces as before; the names changed)
changedMesh = vehicleMesh;
changedMesh.LabelFacePart(4) = 3;
changedMesh.LabelFaceLamp(4) = 1;
changed = fcn_CarMesh3D_meshLabelFingerprints(changedMesh);
assert(strcmp(changed.Covers, fingerprints.Covers) && ~strcmp(changed.Names, fingerprints.Names));
% (the light face 6 made glass, keeping its lamp name: still the same
% covers, and still naming work, though no lamp name changed)
changedMesh = vehicleMesh;
changedMesh.LabelFacePart(6) = 2;
changed = fcn_CarMesh3D_meshLabelFingerprints(changedMesh);
assert(strcmp(changed.Covers, fingerprints.Covers) && ~strcmp(changed.Names, fingerprints.Names));
% (the glass face 4 made a light with NO lamp name, which a hand-written
% edit can do: the same covers, and the names change)
changedMesh = vehicleMesh;
changedMesh.LabelFacePart(4) = 3;
changed = fcn_CarMesh3D_meshLabelFingerprints(changedMesh);
assert(strcmp(changed.Covers, fingerprints.Covers) && ~strcmp(changed.Names, fingerprints.Names));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a face that becomes a cover, or stops being one, changes the covers
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: a change of which faces are covers shows\n', figNum);
% (the body face 1 painted as glass)
changedMesh = vehicleMesh;
changedMesh.LabelFacePart(1) = 2;
[changed, changedInfo] = fcn_CarMesh3D_meshLabelFingerprints(changedMesh);
assert(~strcmp(changed.Covers, fingerprints.Covers) && strcmp(changed.Names, fingerprints.Names));
assert(changedInfo.NumCoverFaces == 5);
% (the glass face 4 painted as body)
changedMesh = vehicleMesh;
changedMesh.LabelFacePart(4) = 1;
changed = fcn_CarMesh3D_meshLabelFingerprints(changedMesh);
assert(~strcmp(changed.Covers, fingerprints.Covers));
% (the body face 2 given glass as a further part)
changedMesh = vehicleMesh;
changedMesh.LabelFaceAlsoParts(2, 2) = true;
changed = fcn_CarMesh3D_meshLabelFingerprints(changedMesh);
assert(~strcmp(changed.Covers, fingerprints.Covers));
% (which face is the cover matters, not only how many: the cover moved
% from face 4 to face 1)
changedMesh = vehicleMesh;
changedMesh.LabelFacePart(4) = 1;
changedMesh.LabelFacePart(1) = 2;
[changed, changedInfo] = fcn_CarMesh3D_meshLabelFingerprints(changedMesh);
assert(changedInfo.NumCoverFaces == info.NumCoverFaces && ~strcmp(changed.Covers, fingerprints.Covers));
% (the trim face 3 no longer also glass)
changedMesh = vehicleMesh;
changedMesh.LabelFaceAlsoParts(3, 2) = false;
changed = fcn_CarMesh3D_meshLabelFingerprints(changedMesh);
assert(~strcmp(changed.Covers, fingerprints.Covers));
% (the lamp a cover lies over is a name, not a cover)
changedMesh = vehicleMesh;
changedMesh.LabelFaceCoverLamp(4) = 2;
changed = fcn_CarMesh3D_meshLabelFingerprints(changedMesh);
assert(strcmp(changed.Covers, fingerprints.Covers) && ~strcmp(changed.Names, fingerprints.Names));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the order of the lamp names and of the part names does not matter
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: lamps and parts are taken by name\n', figNum);
% (the same labels, with the list of lamp names in another order and one
% more name in it, and every per-face number changed to match)
changedMesh = vehicleMesh;
changedMesh.LabelLampNames = {'newLamp'; 'reflector'; 'turnSignalLamp'; 'headlamp'};
oldToNew = [4 3 2];   % (headlamp, turnSignalLamp, reflector in the new list)
changedMesh.LabelFaceLamp(vehicleMesh.LabelFaceLamp > 0) = oldToNew(vehicleMesh.LabelFaceLamp(vehicleMesh.LabelFaceLamp > 0));
changedMesh.LabelFaceCoverLamp(vehicleMesh.LabelFaceCoverLamp > 0) = oldToNew(vehicleMesh.LabelFaceCoverLamp(vehicleMesh.LabelFaceCoverLamp > 0));
changedMesh.LabelFaceAlsoLamps = false(6, 4);
changedMesh.LabelFaceAlsoLamps(:, oldToNew) = vehicleMesh.LabelFaceAlsoLamps;
assert(isequal(fcn_CarMesh3D_meshLabelFingerprints(changedMesh), fingerprints));
% (and the check has teeth: with the numbers NOT changed to match the new
% list, the names differ)
wrongMesh = changedMesh;
wrongMesh.LabelFaceLamp = vehicleMesh.LabelFaceLamp;
wrongNames = fcn_CarMesh3D_meshLabelFingerprints(wrongMesh);
assert(~strcmp(wrongNames.Names, fingerprints.Names));
wrongMesh = changedMesh;
wrongMesh.LabelFaceCoverLamp = vehicleMesh.LabelFaceCoverLamp;
wrongNames = fcn_CarMesh3D_meshLabelFingerprints(wrongMesh);
assert(~strcmp(wrongNames.Names, fingerprints.Names));
% (a name listed twice is one name: the reflector listed a second time,
% and face 6's further lamp moved to the second listing)
changedMesh = vehicleMesh;
changedMesh.LabelLampNames = {'headlamp'; 'turnSignalLamp'; 'reflector'; 'reflector'};
changedMesh.LabelFaceAlsoLamps = false(6, 4);
changedMesh.LabelFaceAlsoLamps(6, 4) = true;
assert(isequal(fcn_CarMesh3D_meshLabelFingerprints(changedMesh), fingerprints));
% (two lists of names that would run together as one text are told apart)
firstMesh = vehicleMesh;
firstMesh.LabelLampNames = {'a|b'; 'c'; 'reflector'};
secondMesh = vehicleMesh;
secondMesh.LabelLampNames = {'a'; 'b|c'; 'reflector'};
firstNames = fcn_CarMesh3D_meshLabelFingerprints(firstMesh);
secondNames = fcn_CarMesh3D_meshLabelFingerprints(secondMesh);
assert(~strcmp(firstNames.Names, secondNames.Names));
% (the part names in another order)
changedMesh = vehicleMesh;
changedMesh.LabelPartNames = {'light'; 'glass'; 'trim'; 'body'; 'wheel'};
oldToNew = [4 2 1 3 5];   % (body, glass, light, trim, wheel in the new list)
changedMesh.LabelFacePart = oldToNew(vehicleMesh.LabelFacePart)';
changedMesh.LabelFaceAlsoParts = false(6, 5);
changedMesh.LabelFaceAlsoParts(:, oldToNew) = vehicleMesh.LabelFaceAlsoParts;
assert(isequal(fcn_CarMesh3D_meshLabelFingerprints(changedMesh), fingerprints));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a mesh with parts and no lamp tables
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: a mesh with no lamp tables\n', figNum);
bareMesh = rmfield(vehicleMesh, {'LabelFaceLamp', 'LabelLampNames', 'LabelFaceAlsoLamps', 'LabelFaceCoverLamp'});
[bare, bareInfo] = fcn_CarMesh3D_meshLabelFingerprints(bareMesh);
assert(strcmp(bare.Covers, fingerprints.Covers));        % (the same faces are covers)
assert(~strcmp(bare.Names, fingerprints.Names));         % (no lamp has a name)
assert(bareInfo.NumLampFaces == 0 && isempty(bareInfo.LampNamesUsed));
% (a lamp number that is not in the list counts as no lamp)
oddMesh = vehicleMesh;
oddMesh.LabelFaceLamp(1) = 99;
assert(isequal(fcn_CarMesh3D_meshLabelFingerprints(oddMesh), fingerprints));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the Fit's own edits, changed in memory (nothing is written)
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: the Fit''s edits, changed in memory (about 10 s)\n', figNum);
edits = fcn_CarMesh3D_recordLabelEdits(fitFolder);
stage1Mesh = fcn_CarMesh3D_meshForm(fitFolder, 'stage1');
assert(numel(edits) >= 2, 'The Fit has too few label edits for this case.');
% (the labeled form is made in two steps, as in a vehicle's script: the
% edits are replayed on the stage-1 mesh, then the lamps' clear covers
% are found again. The same two steps here, on edits changed in memory.)
labeledFrom = @(theseEdits) fcn_CarMesh3D_findLampCovers( ...
    fcn_CarMesh3D_editLabels(stage1Mesh, Edits=theseEdits, FigNum=-1), FigNum=-1);
% (the edits as saved give the labeled form's fingerprints)
replayed = fcn_CarMesh3D_meshLabelFingerprints(labeledFrom(edits));
assert(isequal(replayed, fitFingerprints));
% (which edits name a lamp, and which paint glass)
flagLampEdit = cellfun(@(thisEdit) isfield(thisEdit, 'LightType') && ~isempty(thisEdit.LightType), edits);
flagGlassEdit = cellfun(@(thisEdit) isfield(thisEdit, 'Part') && strcmp(thisEdit.Part, 'glass'), edits);
assert(any(flagLampEdit) && any(flagGlassEdit), 'The Fit''s edits no longer hold both a lamp edit and a glass edit.');
% (a note reworded: neither fingerprint changes)
changedEdits = edits;
changedEdits{1}.Name = [changedEdits{1}.Name ' (a note added by the test)'];
changed = fcn_CarMesh3D_meshLabelFingerprints(labeledFrom(changedEdits));
assert(isequal(changed, fitFingerprints));
% (a lamp renamed: the names change, the covers do not)
whichLamp = find(flagLampEdit, 1);
changedEdits = edits;
if strcmp(changedEdits{whichLamp}.LightType, 'markerLamp')
    changedEdits{whichLamp}.LightType = 'reflector';
else
    changedEdits{whichLamp}.LightType = 'markerLamp';
end
changed = fcn_CarMesh3D_meshLabelFingerprints(labeledFrom(changedEdits));
assert(strcmp(changed.Covers, fitFingerprints.Covers) && ~strcmp(changed.Names, fitFingerprints.Names));
% (a glass edit taken away: the covers change only when the edit made a
% face a cover that was not one before. An edit that paints glass over
% faces that were already lights does not: glass and light are one kind
% of cover, decision D026. So each glass edit is taken away in turn and
% what happens to the covers is printed, not required. On the Fit as
% saved on 2026-12-27, neither of its two glass edits changes the
% covers: both paint glass over faces that are already lights.)
whichGlass = find(flagGlassEdit);
flagCoversChanged = false(size(whichGlass));
for ithGlass = 1:numel(whichGlass)
    changedEdits = edits;
    changedEdits(whichGlass(ithGlass)) = [];
    [changed, changedInfo] = fcn_CarMesh3D_meshLabelFingerprints(labeledFrom(changedEdits));
    flagCoversChanged(ithGlass) = ~strcmp(changed.Covers, fitFingerprints.Covers);
    fprintf(1, '  without glass edit %d: covers changed = %d (%d cover faces, %d with it)\n', ...
        whichGlass(ithGlass), flagCoversChanged(ithGlass), changedInfo.NumCoverFaces, fitInfo.NumCoverFaces);
    % (a different count of covers must always be a different
    % fingerprint; this cannot show that the fingerprint is right when
    % the count is the same, which the cases on the small mesh do)
    assert(flagCoversChanged(ithGlass) || changedInfo.NumCoverFaces == fitInfo.NumCoverFaces);
end
% (one more edit, made here: two body faces painted as glass, picked by
% their centres as the painter picks them. These faces were not covers,
% so the covers change; no lamp is named, so the names need not.)
bodyIndex = find(strcmp(labeledMesh.LabelPartNames, 'body'), 1);
bodyFaces = find(labeledMesh.LabelFacePart == bodyIndex & ~any(labeledMesh.LabelFaceAlsoParts, 2), 2);
assert(numel(bodyFaces) == 2, 'The Fit''s labeled mesh has no two plain body faces.');
faceCentres = zeros(2, 3);
for ithFace = 1:2
    faceCentres(ithFace, :) = mean(labeledMesh.Vertices(labeledMesh.Faces(bodyFaces(ithFace), :), :), 1);
end
newGlassEdit = struct('Part', 'glass', 'Name', 'test: two body faces painted as glass', ...
    'Points', faceCentres, 'PointTolerance', 0.005);
changedEdits = [edits(:); {newGlassEdit}];
[changed, changedInfo] = fcn_CarMesh3D_meshLabelFingerprints(labeledFrom(changedEdits));
fprintf(1, '  with two body faces painted as glass: %d cover faces (%d before)\n', changedInfo.NumCoverFaces, fitInfo.NumCoverFaces);
assert(changedInfo.NumCoverFaces > fitInfo.NumCoverFaces);
assert(~strcmp(changed.Covers, fitFingerprints.Covers));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% FAST mode case: FigNum=-1 gives the same fingerprints
figNum = 80001;
fprintf(1,'Figure %.0f: FAST mode case: the same fingerprints\n', figNum);
[fastFingerprints, fastInfo] = fcn_CarMesh3D_meshLabelFingerprints(vehicleMesh, FigNum=-1);
assert(isequal(fastFingerprints, fingerprints) && isequal(fastInfo, info));
[emptyFigFingerprints, emptyFigInfo] = fcn_CarMesh3D_meshLabelFingerprints(vehicleMesh, FigNum=[]);
assert(isequal(emptyFigFingerprints, fingerprints) && isequal(emptyFigInfo, info));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: wrong inputs are refused
figNum = 20007;
fprintf(1,'Figure %.0f: TEST case: wrong inputs are refused\n', figNum);
badMeshes = {5, 'a mesh', rmfield(vehicleMesh, 'LabelFacePart'), rmfield(vehicleMesh, 'LabelPartNames'), ...
    setfield(vehicleMesh, 'LabelFacePart', [1; 2])}; %#ok<SFLD>
for ithBad = 1:numel(badMeshes)
    flagRefused = false;
    try
        fcn_CarMesh3D_meshLabelFingerprints(badMeshes{ithBad});
    catch badError
        flagRefused = strcmp(badError.identifier, 'CarMesh3D:badInput');
    end
    assert(flagRefused, 'Bad mesh %d was not refused.', ithBad);
end

%% At the end: nothing was left behind
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);
assert(numel(timerfindall) == numTimersBefore);

%% Fail conditions
if 1==0
    %% The mesh is not a structure
    fcn_CarMesh3D_meshLabelFingerprints(5);

    %% The mesh has no labels
    fcn_CarMesh3D_meshLabelFingerprints(struct('Faces', [1 2 3]));
end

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

%% fcn_INTERNAL_smallMesh
function vehicleMesh = fcn_INTERNAL_smallMesh()
% A labeled mesh of six faces: 1 and 2 body, 3 trim that is also glass,
% 4 glass that lies over the headlamp, 5 a light that is a headlamp, 6 a
% light that is a turn signal and also a reflector. Every table the
% function looks at holds something, so a case that changes the order of
% the names has something to get wrong. Only the fields the function
% looks at, and colours.
vehicleMesh.Vertices = rand(18, 3);
vehicleMesh.Faces = reshape(1:18, 3, 6)';
vehicleMesh.LabelPartNames = {'body'; 'glass'; 'light'; 'trim'; 'wheel'};
vehicleMesh.LabelFacePart = [1; 1; 4; 2; 3; 3];
vehicleMesh.LabelFaceAlsoParts = false(6, 5);
vehicleMesh.LabelFaceAlsoParts(3, 2) = true;
vehicleMesh.LabelLampNames = {'headlamp'; 'turnSignalLamp'; 'reflector'};
vehicleMesh.LabelFaceLamp = [0; 0; 0; 0; 1; 2];
vehicleMesh.LabelFaceAlsoLamps = false(6, 3);
vehicleMesh.LabelFaceAlsoLamps(6, 3) = true;
vehicleMesh.LabelFaceCoverLamp = [0; 0; 0; 1; 0; 0];
vehicleMesh.FaceColors = repmat([0.5 0.5 0.5], 6, 1);
end % Ends fcn_INTERNAL_smallMesh
