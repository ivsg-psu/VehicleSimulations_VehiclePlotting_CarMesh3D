% script_test_fcn_CarMesh3D_meshForm.m
% Tests fcn_CarMesh3D_meshForm
% The named forms of a vehicle's mesh (layer 2 of the process design:
% Documents/Documentation_CarMesh3D_processStructure.md, sections 5 and
% 11.9). Everything is done on ONE demo copy of the Fit in a new folder
% under tempdir, on a demo copy of the sample vehicle, and on small
% folders made from them, never on a real vehicle's folder; the folders
% are left there and their path is printed.
%
% What "today's code" is here: each form is compared with the loader that
% gives it today: fcn_CarMesh3D_faceDirectionsMesh ('stage1'),
% fcn_CarMesh3D_meshWithLabelEdits ('labeled' and 'display'), and a plain
% load of the file ('raw'; 'built', as fcn_CarMesh3D_main does). The label
% painter's own loading (fcn_CarMesh3D_paintLabels, lines 564 to 575)
% cannot be called without opening the painter, so its few lines are
% written out here.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_meshForm
%   % * First write (drafted with Claude)
%   % * After the supervisor's review: cases for a new edit with no
%   %   % record of a build (20004, case C), 'labeled' with no label edits
%   %   % file (20011), a folder given by its bare name (20012) and
%   %   % unreadable label edits in 'display' (20009); the figure count is
%   %   % compared in place of findobj; the memo claim is taken out (the
%   %   % memo is layer 1's, tested there); the warning state is put back
%   %   % by onCleanup
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_meshForm
%   % * A case for a stale stage-1 cache (20013, ruling RL69; drafted with
%   %   % Claude)
%   % * Case 20013 now expects a stale cache to be used and reported
%   %   % (drafted with Claude; provisional, the lead's default A for open
%   %   % question Q180); the two new fields of source

% TO-DO:
%
% (none)

%% Set up the workspace
close all;

% For automatic testing only: a demo copy of the Fit in a new folder under
% tempdir, and what must be the same at the end
vehicleID = '2009_Honda_Fit_Sport';
sampleID = '2026_CarMesh3D_Sample_GUITestVehicle';
formNames = {'raw', 'stage1', 'labeled', 'built', 'display'};
pathBefore = path;
cleanupPath = onCleanup(@() path(pathBefore));
numFiguresBefore = numel(findall(groot, 'Type', 'figure'));
numTimersBefore = numel(timerfindall);
testRoot = [tempname '_CarMesh3D_meshForm'];
mkdir(testRoot);
fprintf(1, 'The test folders are under: %s\n', testRoot);
fprintf(1, 'Copying the Fit''s folder (a few seconds)...\n');
demoFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=testRoot, FigNum=-1);
demoFolder = demoFiles.Folder;
realFolder = demoFiles.SourceFolder;
assert(contains(demoFolder, '_CarMesh3D_meshForm') && ~strcmpi(demoFolder, realFolder));
fprintf(1, 'Reading every file of the real vehicle''s folder, to show at the end that none changed (a few seconds)...\n');
realBefore = fcn_INTERNAL_snapshot(realFolder);
rawFile = fullfile(demoFolder, sprintf('rawMesh_%s.mat', vehicleID));
stage1File = fullfile(demoFolder, 'cache', 'stage1_mesh.mat');
meshFile = fullfile(demoFolder, sprintf('vehicleMesh_%s.mat', vehicleID));
editsFile = fullfile(demoFolder, sprintf('labelEdits_%s.mat', vehicleID));
flipsFile = fullfile(demoFolder, sprintf('faceFlips_%s.mat', vehicleID));
needed = {rawFile, stage1File, meshFile, editsFile, flipsFile};
for ithFile = 1:numel(needed)
    assert(isfile(needed{ithFile}), 'The Fit has no %s: this test needs it.', needed{ithFile});
end
% (the names of these files inside a vehicle's folder, for the small
% folders made further down)
shortRaw = sprintf('rawMesh_%s.mat', vehicleID);
shortStage1 = fullfile('cache', 'stage1_mesh.mat');
shortMesh = sprintf('vehicleMesh_%s.mat', vehicleID);
shortEdits = sprintf('labelEdits_%s.mat', vehicleID);
shortFlips = sprintf('faceFlips_%s.mat', vehicleID);
shortLamps = sprintf('lampFunctions_%s.csv', vehicleID);
shortLampSources = sprintf('lampFunctionsSources_%s.csv', vehicleID);

%% DEMO case: the mesh the viewers show ('display'), and what it was made from
figNum = 10001;
titleString = sprintf('DEMO case: the mesh the viewers show (''display''), and what it was made from');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% folder: the vehicle's folder (here a demo copy of the Fit)
% form: which form of the mesh: 'raw', 'stage1', 'labeled', 'built' or 'display'
[vehicleMesh, source] = fcn_CarMesh3D_meshForm(demoFolder, 'display');

% Check variable types and sizes
assert(isstruct(vehicleMesh) && isscalar(vehicleMesh));
assert(size(vehicleMesh.Vertices, 2) == 3 && size(vehicleMesh.Faces, 2) == 3);
assert(isstruct(source) && isscalar(source));
assert(isequal(fieldnames(source)', {'Form', 'Base', 'Files', 'Fingerprints', 'FlagFallback', 'Reason', 'BuildRecord', 'Applied', ...
    'FlagStage1Stale', 'Stage1StaleInputs'}));
assert(islogical(source.FlagStage1Stale) && isscalar(source.FlagStage1Stale) && iscellstr(source.Stage1StaleInputs) ...
    && isequal(size(source.Stage1StaleInputs, 1), 1) && source.FlagStage1Stale == ~isempty(source.Stage1StaleInputs)); %#ok<ISCLSTR>
assert(isequal(fieldnames(source.Files), fieldnames(source.Fingerprints)));
assert(islogical(source.FlagFallback) && isscalar(source.FlagFallback));

% Check variable values
assert(strcmp(source.Form, 'display'));
assert(any(strcmp(source.Base, {'built', 'stage1'})));
assert(istable(vehicleMesh.LampFunctions));
assert(source.Applied.FlagOrientFaces && source.Applied.FlagFaceFlips && source.Applied.FlagLampFunctions);
fprintf(1, '  made from the %s mesh; the record of the last build: %s\n', source.Base, source.BuildRecord);

% Nothing is plotted: no figure was made (figNum only numbers the case)
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);

%% DEMO case: the mesh the painter and Turn Faces Outward work on ('stage1')
figNum = 10002;
titleString = sprintf('DEMO case: the mesh the painter and Turn Faces Outward work on (''stage1'')');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% folder: the vehicle's folder; form: 'stage1', the build's stage-1 mesh
[stage1Mesh, stage1Source] = fcn_CarMesh3D_meshForm(demoFolder, 'stage1');

% Check variable types and sizes
assert(isstruct(stage1Mesh) && isscalar(stage1Mesh));
assert(size(stage1Mesh.Vertices, 2) == 3 && size(stage1Mesh.Faces, 2) == 3);

% Check variable values: it came from the stage-1 cache, with no fallback
assert(strcmp(stage1Source.Base, 'stage1') && ~stage1Source.FlagFallback && isempty(stage1Source.Reason));
assert(strcmp(stage1Source.Files.Stage1, stage1File));
assert(numel(stage1Source.Fingerprints.Stage1) == 64);

% Nothing is plotted: no figure was made (figNum only numbers the case)
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);

%% TEST case: table 5.1 by a run: each form's files, sizes, fingerprints and time
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: table 5.1 by a run\n', figNum);
% (the functions are cleared from memory first, so the first call of each
% form is timed as a first call)
clear fcn_CarMesh3D_meshForm fcn_CarMesh3D_recordFingerprints
meshes = struct();
sources = struct();
for ithForm = 1:numel(formNames)
    thisForm = formNames{ithForm};
    firstTimer = tic;
    [thisMesh, thisSource] = fcn_CarMesh3D_meshForm(demoFolder, thisForm);
    firstSeconds = toc(firstTimer);
    secondTimer = tic;
    [againMesh, againSource] = fcn_CarMesh3D_meshForm(demoFolder, thisForm);
    secondSeconds = toc(secondTimer);
    % (the same folder gives the same result on every call)
    assert(isequaln(againMesh, thisMesh) && isequaln(againSource, thisSource));
    assert(~isempty(thisMesh), 'The Fit has no %s mesh: %s', thisForm, thisSource.Reason);
    meshes.(thisForm) = thisMesh;
    sources.(thisForm) = thisSource;
    usedNames = fieldnames(thisSource.Files);
    usedNames = usedNames(~cellfun(@isempty, struct2cell(thisSource.Files)));
    fprintf(1, '  %-8s base %-6s fallback %d; %d vertices, %d faces; first call %.2f s, second %.2f s\n', thisForm, thisSource.Base, ...
        thisSource.FlagFallback, size(thisMesh.Vertices, 1), size(thisMesh.Faces, 1), firstSeconds, secondSeconds);
    fprintf(1, '           fingerprint of Vertices and Faces: %s\n', fcn_CarMesh3D_fingerprint(thisMesh.Vertices, thisMesh.Faces));
    fprintf(1, '           files used: %s\n', strjoin(usedNames', ', '));
    fprintf(1, '           applied: label edits %d (%d), lamp covers %d, faces agree %d (%d turned), flips %d (%d turned), lamp functions %d\n', ...
        thisSource.Applied.FlagLabelEdits, thisSource.Applied.NumEdits, thisSource.Applied.FlagLampCovers, thisSource.Applied.FlagOrientFaces, ...
        thisSource.Applied.NumFacesTurned, thisSource.Applied.FlagFaceFlips, thisSource.Applied.NumFlipsTurned, thisSource.Applied.FlagLampFunctions);
    % (every used file has a fingerprint, but the record of the build;
    % every file not used has none)
    for ithName = 1:numel(usedNames)
        assert(isfile(thisSource.Files.(usedNames{ithName})));
        if ~strcmp(usedNames{ithName}, 'BuildRecord')
            assert(numel(thisSource.Fingerprints.(usedNames{ithName})) == 64, 'No fingerprint for %s.', usedNames{ithName});
        end
    end
    notUsed = setdiff(fieldnames(thisSource.Files), usedNames);
    for ithName = 1:numel(notUsed)
        assert(isempty(thisSource.Fingerprints.(notUsed{ithName})));
    end
end
% (the files each form is made from, as table 5.1 has them)
assert(~isempty(sources.raw.Files.RawMesh) && isempty(sources.raw.Files.Mesh) && isempty(sources.raw.Files.Stage1));
assert(~isempty(sources.stage1.Files.Stage1) && isempty(sources.stage1.Files.LabelEdits));
assert(~isempty(sources.labeled.Files.Stage1) && ~isempty(sources.labeled.Files.LabelEdits) && isempty(sources.labeled.Files.Mesh));
assert(~isempty(sources.built.Files.Mesh) && isempty(sources.built.Files.Stage1));
assert(~isempty(sources.display.Files.FaceFlips));
assert(sources.labeled.Applied.FlagLabelEdits && sources.labeled.Applied.FlagLampCovers && ~sources.labeled.Applied.FlagFaceFlips);
% (layer 1's fingerprints are the ones reported)
watched = fcn_CarMesh3D_recordFingerprints(demoFolder);
assert(strcmp(sources.raw.Fingerprints.RawMesh, watched.RawMesh) && strcmp(sources.built.Fingerprints.Mesh, watched.Mesh));
assert(strcmp(sources.labeled.Fingerprints.LabelEdits, watched.Labels) && strcmp(sources.display.Fingerprints.FaceFlips, watched.Flips));
% (what the table says of the stage-1 mesh, "hand flips replayed", put to
% the run: how many saved flips would still turn a face of each form, and
% when the cache and the flips were saved. Printed, not asserted: it is a
% fact about the vehicle's files as they are, not about this function.)
savedFlips = load(flipsFile, 'faceFlips');
cacheSaved = load(stage1File, 'cacheDate');
for ithForm = 2:numel(formNames)
    [~, replayInfo] = fcn_CarMesh3D_applyFaceFlips(meshes.(formNames{ithForm}), savedFlips.faceFlips, FigNum=-1);
    fprintf(1, '  replaying the %d saved flips on %-8s would turn %d faces (0: they are all in it)\n', replayInfo.NumSaved, ...
        formNames{ithForm}, replayInfo.NumTurned);
end
fprintf(1, '  the stage-1 cache was saved %s; the face flips were saved %s\n', cacheSaved.cacheDate, char(string(savedFlips.faceFlips.SavedOn)));
fprintf(1, '  labeled equals built (table 5.1: built is "labeled at build time"): %d\n', isequaln(rmfield(meshes.built, intersect(fieldnames(meshes.built), {'BuildInfo'})), meshes.labeled));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);

%% TEST case: each form equals what today's loader gives
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: each form equals today''s loader\n', figNum);
% raw: the variable rawMesh of the raw mesh file
todayRaw = load(rawFile, 'rawMesh');
assert(isequaln(meshes.raw, todayRaw.rawMesh));
% stage1: fcn_CarMesh3D_faceDirectionsMesh, and the painter's own lines
[todayStage1, todayStage1Source] = fcn_CarMesh3D_faceDirectionsMesh(demoFolder);
assert(strcmp(todayStage1Source, 'stage1'));
assert(isequaln(meshes.stage1, todayStage1));
painterMesh = fcn_INTERNAL_painterBaseMesh(demoFolder, vehicleID);
assert(isequaln(meshes.stage1, painterMesh));
% labeled: fcn_CarMesh3D_meshWithLabelEdits told to always start from the
% stage-1 mesh, with nothing added after the edits and the covers
[todayLabeled, todayLabeledInfo] = fcn_CarMesh3D_meshWithLabelEdits(demoFolder, FlagAlways=true, FlagOrientFaces=false, ...
    FlagFaceFlips=false, FlagLampFunctions=false, FigNum=-1);
assert(strcmp(todayLabeledInfo.Source, 'stage-1 mesh with the saved edits'));
assert(isequaln(meshes.labeled, todayLabeled));
assert(sources.labeled.Applied.NumEdits == todayLabeledInfo.NumEdits);
% built: a plain load of the mesh file (fcn_CarMesh3D_main, about lines 2195 and 2213)
todayBuilt = load(meshFile, 'vehicleMesh');
assert(isequaln(meshes.built, todayBuilt.vehicleMesh));
% display: fcn_CarMesh3D_meshWithLabelEdits. Today it has two ways to
% make "the same" mesh: from the mesh file, or from the stage-1 mesh with
% the edits; the file times choose. Both are made here.
[todayFromFile, todayFromFileInfo] = fcn_CarMesh3D_meshWithLabelEdits(demoFolder, FigNum=-1);
[todayFromStage1, todayFromStage1Info] = fcn_CarMesh3D_meshWithLabelEdits(demoFolder, FlagAlways=true, FigNum=-1);
fprintf(1, '  today, by its file times: "%s"; with FlagAlways: "%s"; the two meshes are equal: %d\n', todayFromFileInfo.Source, ...
    todayFromStage1Info.Source, isequaln(rmfield(todayFromFile, intersect(fieldnames(todayFromFile), {'BuildInfo'})), todayFromStage1));
fprintf(1, '  the function starts from the %s mesh (the record of the last build: %s)\n', sources.display.Base, sources.display.BuildRecord);
if strcmp(sources.display.Base, 'built')
    todayDisplay = fcn_CarMesh3D_meshWithLabelEdits(demoFolder, FlagAlways=false, FigNum=-1);
    todayDisplayInfo = todayFromFileInfo;
    % (this comparison needs today's code to have chosen the mesh file too)
    assert(strcmp(todayFromFileInfo.Source, 'mesh file'), 'Today''s loader starts from the stage-1 mesh for this folder; the function from the built mesh.');
else
    todayDisplay = todayFromStage1;
    todayDisplayInfo = todayFromStage1Info;
end
assert(isequaln(meshes.display, todayDisplay));
assert(sources.display.Applied.NumFacesTurned == todayDisplayInfo.NumFacesTurned);
assert(sources.display.Applied.NumFlipsTurned == todayDisplayInfo.NumFlipsTurned);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);

%% TEST case: the function writes no file, and a later call gives the same result
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: no file written; called again, the same result\n', figNum);
% (This function keeps nothing in memory. Layer 1's fingerprint function
% keeps a memo, for files over 1 MB only; every file of the Fit is
% smaller, so no memo is in play here, and none is tested here: it is
% tested in script_test_fcn_CarMesh3D_recordFingerprints.)
before = fcn_INTERNAL_snapshot(testRoot);
for ithForm = 1:numel(formNames)
    [thisMesh, thisSource] = fcn_CarMesh3D_meshForm(demoFolder, formNames{ithForm});
    assert(isequaln(thisMesh, meshes.(formNames{ithForm})) && isequaln(thisSource, sources.(formNames{ithForm})));
end
after = fcn_INTERNAL_snapshot(testRoot);
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));
% (a folder given with a slash at its end, or as a string, is the same folder)
[thisMesh, thisSource] = fcn_CarMesh3D_meshForm([demoFolder filesep], "built");
assert(isequaln(thisMesh, meshes.built) && isequaln(thisSource, sources.built));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);

%% TEST case: file times decide nothing (no record of a build)
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: file times decide nothing (no record of a build)\n', figNum);
% (a small folder with the files 'display' needs and no record of a
% build; the mesh file and the label edits start with the same file time)
timesFolder = fcn_INTERNAL_smallFolder(testRoot, 'times', vehicleID, demoFolder, ...
    {shortMesh, shortStage1, shortEdits, shortFlips, shortLamps, shortLampSources});
timesEdits = fullfile(timesFolder, shortEdits);
timesMesh = fullfile(timesFolder, shortMesh);
startTime = java.io.File(timesMesh).lastModified();
assert(java.io.File(timesEdits).setLastModified(startTime));
assert(~isfile(fullfile(timesFolder, 'checks', sprintf('buildInputs_%s.mat', vehicleID))));
originalEdits = load(timesEdits, 'labelEditsAfterSimplify');
[startMesh, startSource] = fcn_CarMesh3D_meshForm(timesFolder, 'display');
[~, todayInfo] = fcn_CarMesh3D_meshWithLabelEdits(timesFolder, FigNum=-1);
assert(strcmp(startSource.Base, 'built') && strcmp(startSource.BuildRecord, 'none') && ~startSource.FlagFallback);
assert(strcmp(todayInfo.Source, 'mesh file'));
fprintf(1, '  start (same content, same times):       today "%s"; the function: base %s, record %s\n', todayInfo.Source, startSource.Base, startSource.BuildRecord);
% Case A: the SAME content, the label edits' file one minute newer than
% the mesh file (as after a copy or a checkout). Today's code changes its
% source; the function does not.
assert(java.io.File(timesEdits).setLastModified(startTime + 60000));
[caseAMesh, caseASource] = fcn_CarMesh3D_meshForm(timesFolder, 'display');
[todayAMesh, todayAInfo] = fcn_CarMesh3D_meshWithLabelEdits(timesFolder, FigNum=-1);
assert(strcmp(todayAInfo.Source, 'stage-1 mesh with the saved edits'));
assert(isequaln(caseAMesh, startMesh) && isequaln(caseASource, startSource));
fprintf(1, '  case A (same content, edits file newer): today "%s" (its mesh equals the start''s: %d); the function: base %s, the same mesh as at the start\n', ...
    todayAInfo.Source, isequaln(rmfield(startMesh, intersect(fieldnames(startMesh), {'BuildInfo'})), todayAMesh), caseASource.Base);
assert(java.io.File(timesEdits).setLastModified(startTime));
% Case B: DIFFERENT content (the last label edit taken out), the file
% times as at the start. Today's code keeps the mesh file. With no record
% of a build the function cannot know either: it keeps the built mesh and
% says that there is no record.
labelEditsAfterSimplify = originalEdits.labelEditsAfterSimplify(1:end-1);
save(timesEdits, 'labelEditsAfterSimplify');
assert(java.io.File(timesEdits).setLastModified(startTime));
[caseBMesh, caseBSource] = fcn_CarMesh3D_meshForm(timesFolder, 'display');
[~, todayBInfo] = fcn_CarMesh3D_meshWithLabelEdits(timesFolder, FigNum=-1);
assert(strcmp(todayBInfo.Source, 'mesh file'));
assert(strcmp(caseBSource.Base, 'built') && strcmp(caseBSource.BuildRecord, 'none'));
assert(isequaln(caseBMesh, startMesh));
fprintf(1, '  case B (other content, same times):     today "%s"; the function: base %s, record %s (neither sees the change)\n', ...
    todayBInfo.Source, caseBSource.Base, caseBSource.BuildRecord);
% (put back: the original edits, at the start's time)
labelEditsAfterSimplify = originalEdits.labelEditsAfterSimplify;
save(timesEdits, 'labelEditsAfterSimplify');
assert(java.io.File(timesEdits).setLastModified(startTime));
% Case C, the state the function's header calls a stopgap: a NEW label
% edit saved (20 body faces of the stage-1 mesh painted as glass, the
% edits' file newer than the mesh file, as after a save in the painter),
% and no record of a build. Today's code shows the new edit. The function
% does not: it returns the built mesh, and says there is no record. This
% case puts that difference on record; it is to be settled before any
% caller is switched over (design file, section 11.9, open point CG20).
partNames = cellstr(meshes.stage1.LabelPartNames);
bodyFaces = find(meshes.stage1.LabelFacePart(:) == find(strcmp(partNames, 'body'), 1), 20);
assert(numel(bodyFaces) == 20);
bodyCorners = meshes.stage1.Faces(bodyFaces, :);
bodyCenters = (meshes.stage1.Vertices(bodyCorners(:,1), :) + meshes.stage1.Vertices(bodyCorners(:,2), :) + meshes.stage1.Vertices(bodyCorners(:,3), :)) / 3;
newEdit = struct('Name', 'new edit by the test', 'Points', bodyCenters, 'Part', 'glass');
labelEditsAfterSimplify = [reshape(originalEdits.labelEditsAfterSimplify, 1, []), {newEdit}];
save(timesEdits, 'labelEditsAfterSimplify');
assert(java.io.File(timesEdits).setLastModified(startTime + 60000));
[caseCMesh, caseCSource] = fcn_CarMesh3D_meshForm(timesFolder, 'display');
[todayCMesh, todayCInfo] = fcn_CarMesh3D_meshWithLabelEdits(timesFolder, FigNum=-1);
% (today: the stage-1 mesh with all 14 edits; the new one shows as faces
% whose part differs from case A's mesh, which had the same source and 13 edits)
assert(strcmp(todayCInfo.Source, 'stage-1 mesh with the saved edits') && todayCInfo.NumEdits == numel(originalEdits.labelEditsAfterSimplify) + 1);
numShownToday = nnz(todayCMesh.LabelFacePart(:) ~= todayAMesh.LabelFacePart(:));
assert(numShownToday > 0);
% (the function: the built mesh, exactly as at the start; the new edit is not in it)
assert(strcmp(caseCSource.Base, 'built') && strcmp(caseCSource.BuildRecord, 'none') && ~caseCSource.FlagFallback);
assert(caseCSource.Applied.NumEdits == 0 && isempty(caseCSource.Files.LabelEdits));
assert(isequaln(caseCMesh, startMesh));
fprintf(1, ['  case C (a NEW edit saved, no record):   today "%s", %d edits, the new edit shows (%d faces change part); ' ...
    'the function: base %s, record %s, the same mesh as at the start (the new edit is hidden until a build)\n'], ...
    todayCInfo.Source, todayCInfo.NumEdits, numShownToday, caseCSource.Base, caseCSource.BuildRecord);
% (put back: the original edits, at the start's time)
labelEditsAfterSimplify = originalEdits.labelEditsAfterSimplify;
save(timesEdits, 'labelEditsAfterSimplify');
assert(java.io.File(timesEdits).setLastModified(startTime));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);

%% TEST case: with a record of the build, the label edits' fingerprint decides
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: with a record of the build, the fingerprint decides\n', figNum);
% (the record of a build that read the files as they are now, written by
% layer 1's writer into the small folder)
fcn_CarMesh3D_recordBuildInputs(timesFolder, Inputs=fcn_CarMesh3D_recordFingerprints(timesFolder));
[recordMesh, recordSource] = fcn_CarMesh3D_meshForm(timesFolder, 'display');
assert(strcmp(recordSource.BuildRecord, 'labelsSame') && strcmp(recordSource.Base, 'built'));
assert(~isempty(recordSource.Files.BuildRecord) && isfile(recordSource.Files.BuildRecord));
assert(isequaln(recordMesh, startMesh));
% Case A again: the same content, the edits' file newer
assert(java.io.File(timesEdits).setLastModified(startTime + 60000));
[caseAMesh, caseASource] = fcn_CarMesh3D_meshForm(timesFolder, 'display');
[~, todayAInfo] = fcn_CarMesh3D_meshWithLabelEdits(timesFolder, FigNum=-1);
assert(strcmp(todayAInfo.Source, 'stage-1 mesh with the saved edits'));
assert(strcmp(caseASource.BuildRecord, 'labelsSame') && strcmp(caseASource.Base, 'built') && isequaln(caseAMesh, startMesh));
fprintf(1, '  case A (same content, edits file newer): today "%s"; the function: base %s, record %s\n', todayAInfo.Source, caseASource.Base, caseASource.BuildRecord);
% Case B again: other content, the file times as at the start. Now the
% function sees the change and starts from the stage-1 mesh with the
% edits as they are; today's code still returns the mesh file.
labelEditsAfterSimplify = originalEdits.labelEditsAfterSimplify(1:end-1);
save(timesEdits, 'labelEditsAfterSimplify');
assert(java.io.File(timesEdits).setLastModified(startTime));
[caseBMesh, caseBSource] = fcn_CarMesh3D_meshForm(timesFolder, 'display');
[~, todayBInfo] = fcn_CarMesh3D_meshWithLabelEdits(timesFolder, FigNum=-1);
[todayAlwaysMesh, todayAlwaysInfo] = fcn_CarMesh3D_meshWithLabelEdits(timesFolder, FlagAlways=true, FigNum=-1);
assert(strcmp(todayBInfo.Source, 'mesh file'));
assert(strcmp(caseBSource.BuildRecord, 'labelsChanged') && strcmp(caseBSource.Base, 'stage1') && ~caseBSource.FlagFallback);
assert(caseBSource.Applied.NumEdits == numel(originalEdits.labelEditsAfterSimplify) - 1);
assert(~isempty(caseBSource.Files.Stage1) && ~isempty(caseBSource.Files.LabelEdits) && isempty(caseBSource.Files.Mesh));
% (and it is the mesh today's code makes when told to start from the stage-1 mesh)
assert(isequaln(caseBMesh, todayAlwaysMesh));
assert(caseBSource.Applied.NumFacesTurned == todayAlwaysInfo.NumFacesTurned && caseBSource.Applied.NumFlipsTurned == todayAlwaysInfo.NumFlipsTurned);
fprintf(1, '  case B (other content, same times):     today "%s"; the function: base %s, record %s\n', todayBInfo.Source, caseBSource.Base, caseBSource.BuildRecord);
% (put back: the original edits saved again, a new file with a new time
% and the same content: the record matches again)
labelEditsAfterSimplify = originalEdits.labelEditsAfterSimplify;
save(timesEdits, 'labelEditsAfterSimplify');
[backMesh, backSource] = fcn_CarMesh3D_meshForm(timesFolder, 'display');
assert(strcmp(backSource.BuildRecord, 'labelsSame') && isequaln(backMesh, startMesh));
assert(java.io.File(timesEdits).setLastModified(startTime));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);

%% TEST case: no stage-1 cache: the built mesh stands in, and source says so
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: no stage-1 cache\n', figNum);
noCacheFolder = fcn_INTERNAL_smallFolder(testRoot, 'noStage1', vehicleID, demoFolder, {shortMesh, shortEdits, shortFlips});
[fallbackMesh, fallbackSource] = fcn_CarMesh3D_meshForm(noCacheFolder, 'stage1');
assert(fallbackSource.FlagFallback && strcmp(fallbackSource.Base, 'built'));
assert(contains(fallbackSource.Reason, 'is missing') && contains(fallbackSource.Reason, 'stage-1'));
assert(isempty(fallbackSource.Files.Stage1) && ~isempty(fallbackSource.Files.Mesh) && isempty(fallbackSource.Fingerprints.Stage1));
assert(isequaln(fallbackMesh, meshes.built));
fprintf(1, '  stage1:  %s\n', fallbackSource.Reason);
% (today's loader falls back the same way, and says 'meshFile')
[todayMesh, todaySource] = fcn_CarMesh3D_faceDirectionsMesh(noCacheFolder);
assert(strcmp(todaySource, 'meshFile') && isequaln(fallbackMesh, todayMesh));
% (labeled: the built mesh as it is, the edits not applied again)
[fallbackMesh, fallbackSource] = fcn_CarMesh3D_meshForm(noCacheFolder, 'labeled');
assert(fallbackSource.FlagFallback && strcmp(fallbackSource.Base, 'built') && ~fallbackSource.Applied.FlagLabelEdits && ~fallbackSource.Applied.FlagLampCovers);
assert(contains(fallbackSource.Reason, 'not applied again'));
assert(isequaln(fallbackMesh, meshes.built));
fprintf(1, '  labeled: %s\n', fallbackSource.Reason);
% (display needs no stage-1 cache when it starts from the built mesh)
[fallbackMesh, fallbackSource] = fcn_CarMesh3D_meshForm(noCacheFolder, 'display');
assert(~fallbackSource.FlagFallback && strcmp(fallbackSource.Base, 'built') && ~isempty(fallbackMesh));
% (no raw mesh there: no mesh, and the reason)
[noMesh, noSource] = fcn_CarMesh3D_meshForm(noCacheFolder, 'raw');
assert(isempty(noMesh) && isempty(noSource.Base) && ~noSource.FlagFallback);
assert(contains(noSource.Reason, 'raw mesh') && contains(noSource.Reason, 'is missing'));
fprintf(1, '  raw:     %s\n', noSource.Reason);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);

%% TEST case: a stage-1 cache that cannot be read: the same fallback, no error (DF22)
figNum = 20007;
fprintf(1,'Figure %.0f: TEST case: a stage-1 cache that cannot be read\n', figNum);
junkCacheFolder = fcn_INTERNAL_smallFolder(testRoot, 'junkStage1', vehicleID, demoFolder, {shortMesh, shortEdits, shortFlips});
fcn_INTERNAL_writeJunk(fullfile(junkCacheFolder, shortStage1));
% (today's loader stops with an error on this folder)
todayMessage = '';
try
    fcn_CarMesh3D_faceDirectionsMesh(junkCacheFolder);
catch todayError
    todayMessage = todayError.message;
end
fprintf(1, '  today, fcn_CarMesh3D_faceDirectionsMesh: "%s"\n', strtrim(regexprep(todayMessage, '\s+', ' ')));
assert(~isempty(todayMessage), 'Today''s loader no longer stops on a cache that cannot be read: this case''s note is out of date.');
[fallbackMesh, fallbackSource] = fcn_CarMesh3D_meshForm(junkCacheFolder, 'stage1');
assert(fallbackSource.FlagFallback && strcmp(fallbackSource.Base, 'built') && contains(fallbackSource.Reason, 'cannot be read'));
assert(isequaln(fallbackMesh, meshes.built));
fprintf(1, '  stage1:  %s\n', fallbackSource.Reason);
[fallbackMesh, fallbackSource] = fcn_CarMesh3D_meshForm(junkCacheFolder, 'labeled');
assert(fallbackSource.FlagFallback && strcmp(fallbackSource.Base, 'built') && contains(fallbackSource.Reason, 'cannot be read'));
assert(isequaln(fallbackMesh, meshes.built));
% (a cache that loads but holds no mesh: the same fallback)
emptyCacheFolder = fcn_INTERNAL_smallFolder(testRoot, 'emptyStage1', vehicleID, demoFolder, {shortMesh});
mkdir(fullfile(emptyCacheFolder, 'cache'));
somethingElse = 1;
save(fullfile(emptyCacheFolder, shortStage1), 'somethingElse');
% (for automatic testing only: load's warning that the variable is not in
% the file is turned off for this call, and put back even on an error)
warningState = warning('off', 'MATLAB:load:variableNotFound');
cleanupWarning = onCleanup(@() warning(warningState));
[fallbackMesh, fallbackSource] = fcn_CarMesh3D_meshForm(emptyCacheFolder, 'stage1');
clear cleanupWarning   % (this puts the warning state back now)
assert(fallbackSource.FlagFallback && strcmp(fallbackSource.Base, 'built') && contains(fallbackSource.Reason, 'holds no mesh'));
assert(isequaln(fallbackMesh, meshes.built));
fprintf(1, '  stage1:  %s\n', fallbackSource.Reason);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);

%% TEST case: no built mesh, and one that cannot be read: no mesh, and the reason
figNum = 20008;
fprintf(1,'Figure %.0f: TEST case: no built mesh\n', figNum);
noMeshFolder = fcn_INTERNAL_smallFolder(testRoot, 'noMesh', vehicleID, demoFolder, {shortStage1, shortEdits});
[noMesh, noSource] = fcn_CarMesh3D_meshForm(noMeshFolder, 'built');
assert(isempty(noMesh) && isempty(noSource.Base) && ~noSource.FlagFallback);
assert(contains(noSource.Reason, 'built mesh') && contains(noSource.Reason, 'is missing'));
fprintf(1, '  built:   %s\n', noSource.Reason);
[noMesh, noSource] = fcn_CarMesh3D_meshForm(noMeshFolder, 'display');
assert(isempty(noMesh) && isempty(noSource.Base) && contains(noSource.Reason, 'is missing'));
assert(~noSource.Applied.FlagOrientFaces && ~noSource.Applied.FlagLampFunctions);
fprintf(1, '  display: %s (the record of the last build: %s)\n', noSource.Reason, noSource.BuildRecord);
% (the stage-1 mesh and the labeled mesh need no built mesh)
[thisMesh, thisSource] = fcn_CarMesh3D_meshForm(noMeshFolder, 'labeled');
assert(isequaln(thisMesh, meshes.labeled) && ~thisSource.FlagFallback);
% (neither a cache that can be read nor a built mesh that can: no mesh, both reasons)
junkBothFolder = fcn_INTERNAL_smallFolder(testRoot, 'junkBoth', vehicleID, demoFolder, {});
fcn_INTERNAL_writeJunk(fullfile(junkBothFolder, shortStage1));
fcn_INTERNAL_writeJunk(fullfile(junkBothFolder, shortMesh));
fcn_INTERNAL_writeJunk(fullfile(junkBothFolder, shortRaw));
for ithForm = 1:numel(formNames)
    [noMesh, noSource] = fcn_CarMesh3D_meshForm(junkBothFolder, formNames{ithForm});
    assert(isempty(noMesh) && isempty(noSource.Base) && contains(noSource.Reason, 'cannot be read'), 'Form %s.', formNames{ithForm});
    assert(all(cellfun(@isempty, struct2cell(noSource.Files))) && all(cellfun(@isempty, struct2cell(noSource.Fingerprints))));
    fprintf(1, '  junk files, %-8s %s\n', [formNames{ithForm} ':'], noSource.Reason);
end
[~, noSource] = fcn_CarMesh3D_meshForm(junkBothFolder, 'stage1');
assert(noSource.FlagFallback && contains(noSource.Reason, 'stage-1') && contains(noSource.Reason, 'built mesh'));
% (an empty folder: no mesh of any form, no error)
emptyFolder = fcn_INTERNAL_smallFolder(testRoot, 'empty', vehicleID, demoFolder, {});
for ithForm = 1:numel(formNames)
    [noMesh, noSource] = fcn_CarMesh3D_meshForm(emptyFolder, formNames{ithForm});
    assert(isempty(noMesh) && isempty(noSource.Base) && contains(noSource.Reason, 'is missing'), 'Form %s.', formNames{ithForm});
end
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);

%% TEST case: label edits or face flips that cannot be read are left out, and source says so
figNum = 20009;
fprintf(1,'Figure %.0f: TEST case: edits or flips that cannot be read\n', figNum);
junkEditsFolder = fcn_INTERNAL_smallFolder(testRoot, 'junkEdits', vehicleID, demoFolder, {shortMesh, shortStage1});
fcn_INTERNAL_writeJunk(fullfile(junkEditsFolder, shortEdits));
fcn_INTERNAL_writeJunk(fullfile(junkEditsFolder, shortFlips));
[thisMesh, thisSource] = fcn_CarMesh3D_meshForm(junkEditsFolder, 'labeled');
assert(thisSource.FlagFallback && strcmp(thisSource.Base, 'stage1') && contains(thisSource.Reason, 'label edits') && contains(thisSource.Reason, 'cannot be read'));
assert(~thisSource.Applied.FlagLabelEdits && thisSource.Applied.FlagLampCovers && isempty(thisSource.Files.LabelEdits));
% (it is the stage-1 mesh with the covers found again, and no edit)
assert(isequaln(thisMesh, fcn_CarMesh3D_findLampCovers(meshes.stage1, FigNum=-1)));
fprintf(1, '  labeled: %s\n', thisSource.Reason);
[thisMesh, thisSource] = fcn_CarMesh3D_meshForm(junkEditsFolder, 'display');
assert(thisSource.FlagFallback && strcmp(thisSource.Base, 'built') && contains(thisSource.Reason, 'face flips') && contains(thisSource.Reason, 'cannot be read'));
assert(~thisSource.Applied.FlagFaceFlips && thisSource.Applied.FlagOrientFaces && isempty(thisSource.Files.FaceFlips));
% (the label edits that cannot be read are reported too, although the
% built mesh is used and there is no record of a build)
assert(strcmp(thisSource.BuildRecord, 'none'));
assert(contains(thisSource.Reason, 'label edits') && contains(thisSource.Reason, 'is not known'));
% (and with the flips readable, the label edits alone set the flag)
junkEditsOnlyFolder = fcn_INTERNAL_smallFolder(testRoot, 'junkEditsOnly', vehicleID, demoFolder, {shortMesh, shortFlips});
fcn_INTERNAL_writeJunk(fullfile(junkEditsOnlyFolder, shortEdits));
[~, editsOnlySource] = fcn_CarMesh3D_meshForm(junkEditsOnlyFolder, 'display');
assert(editsOnlySource.FlagFallback && strcmp(editsOnlySource.Base, 'built') && editsOnlySource.Applied.FlagFaceFlips);
assert(contains(editsOnlySource.Reason, 'label edits') && ~contains(editsOnlySource.Reason, 'face flips'));
fprintf(1, '  display, only the edits unreadable: %s\n', editsOnlySource.Reason);
% (it is today's mesh with the flips left out)
assert(isequaln(rmfield(thisMesh, 'LampFunctions'), fcn_CarMesh3D_orientFaces(meshes.built, FigNum=-1)));
fprintf(1, '  display: %s\n', thisSource.Reason);
% (a vehicle with no label edits and no flips at all: nothing to report)
plainFolder = fcn_INTERNAL_smallFolder(testRoot, 'plain', vehicleID, demoFolder, {shortMesh, shortStage1});
[thisMesh, thisSource] = fcn_CarMesh3D_meshForm(plainFolder, 'labeled');
assert(~thisSource.FlagFallback && isempty(thisSource.Reason) && ~thisSource.Applied.FlagLabelEdits && thisSource.Applied.FlagLampCovers);
assert(isequaln(thisMesh, fcn_CarMesh3D_findLampCovers(meshes.stage1, FigNum=-1)));
[thisMesh, thisSource] = fcn_CarMesh3D_meshForm(plainFolder, 'display');
assert(~thisSource.FlagFallback && isempty(thisSource.Reason) && ~thisSource.Applied.FlagFaceFlips);
assert(isequaln(thisMesh, fcn_CarMesh3D_meshWithLabelEdits(plainFolder, FigNum=-1)));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);

%% TEST case: 'labeled' with a stage-1 cache and NO label edits file: today's loader gives another mesh
figNum = 20011;
fprintf(1,'Figure %.0f: TEST case: labeled, with no label edits file (every vehicle but the Fit)\n', figNum);
% (the folder 'plain' of the case above: the built mesh, the stage-1
% cache, no label edits. The function gives what table 5.1 says: the
% stage-1 mesh with the lamp covers found again. Today's loader, with the
% same flags as in the equality case further up, gives the BUILT mesh:
% with no edits it never starts from the stage-1 mesh. The difference is
% listed in the function's header; this case puts it on record.)
[plainLabeled, plainSource] = fcn_CarMesh3D_meshForm(plainFolder, 'labeled');
[todayPlain, todayPlainInfo] = fcn_CarMesh3D_meshWithLabelEdits(plainFolder, FlagAlways=true, FlagOrientFaces=false, ...
    FlagFaceFlips=false, FlagLampFunctions=false, FigNum=-1);
assert(strcmp(todayPlainInfo.Source, 'mesh file') && todayPlainInfo.NumEdits == 0);
assert(isequaln(todayPlain, meshes.built));
assert(strcmp(plainSource.Base, 'stage1') && ~plainSource.FlagFallback && isempty(plainSource.Files.Mesh));
assert(isequaln(plainLabeled, fcn_CarMesh3D_findLampCovers(meshes.stage1, FigNum=-1)));
assert(~isequaln(plainLabeled, todayPlain));
fprintf(1, '  today: "%s" (the built mesh); the function: base %s, lamp covers found again\n', todayPlainInfo.Source, plainSource.Base);
% (how far apart the two are in this folder. On the Fit's files this
% counts three things at once: the 13 label edits that only the built
% mesh holds, the out-of-date stage-1 cache, and the fields a build adds.)
fprintf(1, '  the two differ in: %d face rows, %d vertex rows, %d part labels, %d lamp labels; fields only in the built mesh: %s\n', ...
    nnz(any(plainLabeled.Faces ~= todayPlain.Faces, 2)), nnz(any(plainLabeled.Vertices ~= todayPlain.Vertices, 2)), ...
    nnz(plainLabeled.LabelFacePart(:) ~= todayPlain.LabelFacePart(:)), nnz(plainLabeled.LabelFaceLamp(:) ~= todayPlain.LabelFaceLamp(:)), ...
    strjoin(setdiff(fieldnames(todayPlain), fieldnames(plainLabeled))', ', '));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);

%% TEST case: a folder given by its bare name is that folder, not the library's vehicle of that name
figNum = 20012;
fprintf(1,'Figure %.0f: TEST case: a folder given by its bare name\n', figNum);
% (a small folder whose lamp-functions file differs from the library's:
% the first lamp unit's first signal is set to 0.123 and its row marked
% edited, written as fcn_CarMesh3D_lampFunctions writes the file)
bareFolder = fcn_INTERNAL_smallFolder(testRoot, 'bareName', vehicleID, demoFolder, {shortMesh, shortFlips, shortLamps, shortLampSources});
lampTable = meshes.display.LampFunctions;
signalColumn = 4;   % (the columns are Unit, Kind, Position, then one per signal)
libraryValue = lampTable{1, signalColumn};
testValue = 0.123;
assert(isnumeric(libraryValue) && isscalar(libraryValue) && abs(libraryValue - testValue) > 0.01);
lampTable{1, signalColumn} = testValue;
lampTable.Default(1) = {'edited'};
lampTable.Source(1) = {'changed by the test'};
writetable(lampTable, fullfile(bareFolder, shortLamps), 'Delimiter', ',', 'QuoteStrings', 'all');
[fullPathMesh, fullPathSource] = fcn_CarMesh3D_meshForm(bareFolder, 'display');
assert(abs(fullPathMesh.LampFunctions{1, signalColumn} - testValue) < 1e-9);
% (for automatic testing only: the current folder is the small folder's
% parent for one call, and is put back even on an error)
folderBefore = cd(fullfile(testRoot, 'bareName'));
cleanupFolder = onCleanup(@() cd(folderBefore));
[bareNameMesh, bareNameSource] = fcn_CarMesh3D_meshForm(vehicleID, 'display');
clear cleanupFolder   % (this puts the current folder back now)
assert(strcmpi(pwd, folderBefore));
% (the same mesh and the same files as by the full path: this folder's
% lamp file, not the library's)
assert(abs(bareNameMesh.LampFunctions{1, signalColumn} - testValue) < 1e-9, 'The lamp functions came from another folder: %g, not %g.', ...
    bareNameMesh.LampFunctions{1, signalColumn}, testValue);
assert(isequaln(bareNameMesh, fullPathMesh) && isequaln(bareNameSource, fullPathSource));
assert(strcmp(bareNameSource.Files.Mesh, fullfile(bareFolder, shortMesh)));
fprintf(1, '  by its bare name: the first lamp value is %.3f (this folder''s file; the library''s is %.3f)\n', ...
    bareNameMesh.LampFunctions{1, signalColumn}, libraryValue);
% (a folder that does not exist is refused, in fast mode too, as layer 1 does)
errorID = '';
try
    fcn_CarMesh3D_meshForm(fullfile(testRoot, 'notThere', vehicleID), 'built', FigNum=-1);
catch folderError
    errorID = folderError.identifier;
end
assert(strcmp(errorID, 'CarMesh3D:noFolder'));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);

%% TEST case: the sample vehicle (a built mesh and nothing else)
figNum = 20010;
fprintf(1,'Figure %.0f: TEST case: the sample vehicle %s\n', figNum, sampleID);
sampleFiles = fcn_CarMesh3D_makeDemoCopy(sampleID, DemoFolder=fullfile(testRoot, 'sample'), FigNum=-1);
sampleFolder = sampleFiles.Folder;
assert(contains(sampleFolder, '_CarMesh3D_meshForm') && ~strcmpi(sampleFolder, sampleFiles.SourceFolder));
sampleBefore = fcn_INTERNAL_snapshot(sampleFiles.SourceFolder);
sampleHas = [isfile(fullfile(sampleFolder, sprintf('rawMesh_%s.mat', sampleID))), isfile(fullfile(sampleFolder, 'cache', 'stage1_mesh.mat')), ...
    isfile(fullfile(sampleFolder, sprintf('labelEdits_%s.mat', sampleID))), isfile(fullfile(sampleFolder, sprintf('faceFlips_%s.mat', sampleID))), ...
    isfile(sampleFiles.MeshFile)];
fprintf(1, '  it has: raw mesh %d, stage-1 cache %d, label edits %d, face flips %d, built mesh %d\n', sampleHas);
sampleBuilt = load(sampleFiles.MeshFile, 'vehicleMesh');
for ithForm = 1:numel(formNames)
    thisForm = formNames{ithForm};
    [thisMesh, thisSource] = fcn_CarMesh3D_meshForm(sampleFolder, thisForm);
    fprintf(1, '  %-8s base %-6s fallback %d; %s\n', thisForm, thisSource.Base, thisSource.FlagFallback, thisSource.Reason);
    switch thisForm
        case 'raw'
            % (equal to nothing of today's: there is no raw mesh file)
            assert(isequal(isempty(thisMesh), ~sampleHas(1)));
        case 'stage1'
            [todayMesh, todaySource] = fcn_CarMesh3D_faceDirectionsMesh(sampleFolder);
            assert(isequaln(thisMesh, todayMesh));
            assert(isequal(thisSource.FlagFallback, strcmp(todaySource, 'meshFile')));
        case 'labeled'
            if ~sampleHas(2)
                % (no cache: the built mesh as it is, as today's loader gives it)
                assert(thisSource.FlagFallback && isequaln(thisMesh, sampleBuilt.vehicleMesh));
            end
        case 'built'
            assert(isequaln(thisMesh, sampleBuilt.vehicleMesh));
        case 'display'
            [todayMesh, todayInfo] = fcn_CarMesh3D_meshWithLabelEdits(sampleFolder, FigNum=-1);
            assert(strcmp(todayInfo.Source, 'mesh file') && strcmp(thisSource.Base, 'built'));
            assert(isequaln(thisMesh, todayMesh));
    end
end
assert(isempty(fcn_INTERNAL_changedFiles(sampleBefore, fcn_INTERNAL_snapshot(sampleFiles.SourceFolder))), 'A file of the real sample vehicle changed.');
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);

%% TEST case: a stale stage-1 cache is used, and reported (ruling RL69; report-only is provisional, Q180)
figNum = 20013;
fprintf(1,'Figure %.0f: TEST case: a stale stage-1 cache\n', figNum);
% (two small folders with the same files: one with the cache and one
% without it, which gives the missing-cache result: a stale cache must
% NOT give that)
shortScript = sprintf('script_CarMesh3D_vehicle_%s.m', vehicleID);
shortParameters = sprintf('vehicleParameters_%s.mat', vehicleID);
withoutCache = {shortRaw, shortMesh, shortEdits, shortFlips, shortScript, shortParameters};
staleFolder = fcn_INTERNAL_smallFolder(testRoot, 'stale', vehicleID, demoFolder, [withoutCache, {shortStage1}]);
missingFolder = fcn_INTERNAL_smallFolder(testRoot, 'staleMissing', vehicleID, demoFolder, withoutCache);
assert(isfile(fullfile(staleFolder, shortScript)) && isfile(fullfile(staleFolder, shortParameters)));
cacheForms = {'stage1', 'labeled', 'display'};
% (a record of a build with other label edits, so that 'display' starts
% from 'labeled' and so from the cache)
buildInputs = fcn_CarMesh3D_recordFingerprints(staleFolder);
buildInputs.Labels = repmat('0', 1, 64);
fcn_CarMesh3D_recordBuildInputs(staleFolder, Inputs=buildInputs);
fcn_CarMesh3D_recordBuildInputs(missingFolder, Inputs=buildInputs);

% No record of what the cache was made from: the cache is used
noRecordMeshes = struct();
noRecordSources = struct();
missingMeshes = struct();
missingSources = struct();
for ithForm = 1:numel(cacheForms)
    thisForm = cacheForms{ithForm};
    [noRecordMeshes.(thisForm), noRecordSources.(thisForm)] = fcn_CarMesh3D_meshForm(staleFolder, thisForm);
    [missingMeshes.(thisForm), missingSources.(thisForm)] = fcn_CarMesh3D_meshForm(missingFolder, thisForm);
    assert(strcmp(noRecordSources.(thisForm).Base, 'stage1') && ~noRecordSources.(thisForm).FlagFallback);
    assert(strcmp(missingSources.(thisForm).Base, 'built') && missingSources.(thisForm).FlagFallback);
    % (nothing to compare, or no cache used: nothing is reported)
    assert(~noRecordSources.(thisForm).FlagStage1Stale && isequal(noRecordSources.(thisForm).Stage1StaleInputs, cell(1, 0)));
    assert(~missingSources.(thisForm).FlagStage1Stale && isequal(missingSources.(thisForm).Stage1StaleInputs, cell(1, 0)));
end

% A record that matches: the same result as with no record
fingerprintsNow = fcn_CarMesh3D_recordFingerprints(staleFolder);
matching = struct('Flips', fingerprintsNow.Flips, 'RawMesh', fingerprintsNow.RawMesh, ...
    'Script', fingerprintsNow.Script, 'Parameters', fingerprintsNow.Parameters);
[~, restedInfo] = fcn_CarMesh3D_recordRestedOn(staleFolder, 'stage1', Fingerprints=matching);
assert(restedInfo.FlagWritten);
for ithForm = 1:numel(cacheForms)
    thisForm = cacheForms{ithForm};
    [thisMesh, thisSource] = fcn_CarMesh3D_meshForm(staleFolder, thisForm);
    assert(isequaln(thisMesh, noRecordMeshes.(thisForm)) && isequaln(thisSource, noRecordSources.(thisForm)));
end

% One wrong fingerprint, each of the four in turn: the cache is USED, with
% the same mesh and the same source as with no record, but for the two
% fields that report it; the one that differed is named
inputNames = {'Flips', 'RawMesh', 'Script', 'Parameters'};
for ithName = 1:numel(inputNames)
    wrong = matching;
    wrong.(inputNames{ithName}) = repmat('0', 1, 64);
    [~, restedInfo] = fcn_CarMesh3D_recordRestedOn(staleFolder, 'stage1', Fingerprints=wrong);
    assert(restedInfo.FlagWritten);
    for ithForm = 1:numel(cacheForms)
        thisForm = cacheForms{ithForm};
        [thisMesh, thisSource] = fcn_CarMesh3D_meshForm(staleFolder, thisForm);
        assert(isequaln(thisMesh, noRecordMeshes.(thisForm)), 'Form %s, wrong %s: the stale cache was not used.', thisForm, inputNames{ithName});
        assert(~isequaln(thisMesh, missingMeshes.(thisForm)) || isequaln(noRecordMeshes.(thisForm), missingMeshes.(thisForm)));
        assert(thisSource.FlagStage1Stale && isequal(thisSource.Stage1StaleInputs, inputNames(ithName)), 'Form %s, wrong %s: reported %s.', ...
            thisForm, inputNames{ithName}, strjoin(thisSource.Stage1StaleInputs, ', '));
        % (everything else as with no record: the base, no fallback, no reason)
        expectedSource = noRecordSources.(thisForm);
        expectedSource.FlagStage1Stale = true;
        expectedSource.Stage1StaleInputs = inputNames(ithName);
        assert(isequaln(thisSource, expectedSource), 'Form %s, wrong %s: the source differs in more than the two fields.', thisForm, inputNames{ithName});
        assert(strcmp(thisSource.Base, 'stage1') && ~thisSource.FlagFallback && ~isempty(thisSource.Files.Stage1));
    end
    fprintf(1, '  wrong %-10s used, and reported: %s\n', [inputNames{ithName} ':'], strjoin(thisSource.Stage1StaleInputs, ', '));
end
% (two wrong at once: both are named, in the order Flips, RawMesh, Script, Parameters)
wrong = matching;
wrong.Parameters = repmat('0', 1, 64);
wrong.Flips = repmat('0', 1, 64);
fcn_CarMesh3D_recordRestedOn(staleFolder, 'stage1', Fingerprints=wrong);
[~, thisSource] = fcn_CarMesh3D_meshForm(staleFolder, 'stage1');
assert(thisSource.FlagStage1Stale && isequal(thisSource.Stage1StaleInputs, {'Flips', 'Parameters'}));
% (a form that does not use the cache reports nothing)
[~, thisSource] = fcn_CarMesh3D_meshForm(staleFolder, 'built');
assert(~thisSource.FlagStage1Stale && isempty(thisSource.Stage1StaleInputs));

% A file there now that cannot be read (no byte in it) has no fingerprint:
% it cannot be shown to match, even with '' in the record. The cache is
% used all the same, and the file is named.
unknown = matching;
unknown.Script = '';
fcn_CarMesh3D_recordRestedOn(staleFolder, 'stage1', Fingerprints=unknown);
fileID = fopen(fullfile(staleFolder, shortScript), 'w');
fclose(fileID);
[thisMesh, thisSource] = fcn_CarMesh3D_meshForm(staleFolder, 'stage1');
assert(~thisSource.FlagFallback && strcmp(thisSource.Base, 'stage1') && isequaln(thisMesh, noRecordMeshes.stage1));
assert(thisSource.FlagStage1Stale && isequal(thisSource.Stage1StaleInputs, {'Script'}));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);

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
for ithForm = 1:numel(formNames)
    [thisMesh, thisSource] = fcn_CarMesh3D_meshForm(demoFolder, formNames{ithForm}, FigNum=[]);
    assert(isequaln(thisMesh, meshes.(formNames{ithForm})) && isequaln(thisSource, sources.(formNames{ithForm})));
end
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
for ithForm = 1:numel(formNames)
    [thisMesh, thisSource] = fcn_CarMesh3D_meshForm(demoFolder, formNames{ithForm}, FigNum=-1);
    assert(isequaln(thisMesh, meshes.(formNames{ithForm})) && isequaln(thisSource, sources.(formNames{ithForm})));
end
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);

%% Nothing left behind, and the real vehicle untouched
fprintf(1, 'Reading every file of the real vehicle''s folder again (a few seconds)...\n');
realAfter = fcn_INTERNAL_snapshot(realFolder);
assert(isempty(fcn_INTERNAL_changedFiles(realBefore, realAfter)), 'A file of the real vehicle changed.');
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);
assert(numel(timerfindall) == numTimersBefore);
assert(isequal(path, pathBefore));
fprintf(1, 'Left in place (not removed): %s\n', testRoot);

%% BUG cases
% (none)

%% Fail conditions
if 1==0
    %% The folder does not exist
    fcn_CarMesh3D_meshForm('Z:\noSuchFolder\2009_Honda_Fit_Sport', 'built');

    %% The form is not one of the five
    fcn_CarMesh3D_meshForm(demoFolder, 'finished');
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

%% fcn_INTERNAL_painterBaseMesh
function baseMesh = fcn_INTERNAL_painterBaseMesh(vehicleFolder, vehicleID)
% The mesh the label painter starts from, before it applies any edit: its
% own lines (fcn_CarMesh3D_paintLabels, 564 to 575), written out here
% because the painter cannot be called without opening its window
baseMesh = [];
stage1File = fullfile(vehicleFolder, 'cache', 'stage1_mesh.mat');
if isfile(stage1File)
    stage1 = load(stage1File, 'cacheOutputs');
    if isfield(stage1, 'cacheOutputs') && isfield(stage1.cacheOutputs, 'vehicleMesh')
        baseMesh = stage1.cacheOutputs.vehicleMesh;
    end
end
if isempty(baseMesh)
    loaded = load(fullfile(vehicleFolder, sprintf('vehicleMesh_%s.mat', vehicleID)), 'vehicleMesh');
    baseMesh = loaded.vehicleMesh;
end
end % Ends fcn_INTERNAL_painterBaseMesh

%% fcn_INTERNAL_smallFolder
function smallFolder = fcn_INTERNAL_smallFolder(testRoot, caseName, vehicleID, demoFolder, shortNames)
% A new vehicle folder <testRoot>\<caseName>\<vehicleID>, holding copies
% of the named files of the demo copy (names inside the vehicle's folder).
% A named file the demo copy does not have is left out.
smallFolder = fullfile(testRoot, caseName, vehicleID);
mkdir(smallFolder);
for ithName = 1:numel(shortNames)
    fromFile = fullfile(demoFolder, shortNames{ithName});
    toFile = fullfile(smallFolder, shortNames{ithName});
    if ~isfile(fromFile)
        continue;
    end
    if ~isfolder(fileparts(toFile))
        mkdir(fileparts(toFile));
    end
    [flagCopied, copyMessage] = copyfile(fromFile, toFile);
    assert(flagCopied, copyMessage);
end
end % Ends fcn_INTERNAL_smallFolder

%% fcn_INTERNAL_writeJunk
function fcn_INTERNAL_writeJunk(fileName)
% A new file of a few bytes that are not a MAT file
if ~isfolder(fileparts(fileName))
    mkdir(fileparts(fileName));
end
fileID = fopen(fileName, 'w');
fwrite(fileID, uint8([0 1 2 255 254 77 13 10 5]));
fclose(fileID);
end % Ends fcn_INTERNAL_writeJunk

%% fcn_INTERNAL_snapshot
function snapshot = fcn_INTERNAL_snapshot(folder)
% Every file under a folder, each with the fingerprint of its bytes: a
% map from the file's name inside the folder to that fingerprint
snapshot = containers.Map('KeyType', 'char', 'ValueType', 'char');
listing = dir(fullfile(folder, '**', '*'));
listing = listing(~[listing.isdir]);
for ithFile = 1:numel(listing)
    fullName = fullfile(listing(ithFile).folder, listing(ithFile).name);
    fileID = fopen(fullName, 'r');
    bytes = fread(fileID, Inf, '*uint8');
    fclose(fileID);
    snapshot(fullName(numel(folder)+2:end)) = fcn_CarMesh3D_fingerprint(bytes);
end
end % Ends fcn_INTERNAL_snapshot

%% fcn_INTERNAL_changedFiles
function changed = fcn_INTERNAL_changedFiles(before, after)
% The files that were added, removed or changed between two snapshots
% (sorted names; {} when the two are the same)
names = union(before.keys, after.keys);
changed = {};
for ithName = 1:numel(names)
    name = names{ithName};
    if ~(isKey(before, name) && isKey(after, name) && strcmp(before(name), after(name)))
        changed{end+1} = name; %#ok<AGROW>
    end
end
changed = sort(changed);
end % Ends fcn_INTERNAL_changedFiles
