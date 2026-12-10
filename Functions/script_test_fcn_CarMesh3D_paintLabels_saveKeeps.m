% script_test_fcn_CarMesh3D_paintLabels_saveKeeps.m
% Tests that a save in the painter never drops paint saved before without
% asking (T114, Sean 2026-11-30: a save in "Mark lamps and glass" dropped
% the Fit's 758 review faces; G44). Runs hidden, on a demo copy of the Fit,
% with ConfirmFcn answering the painter's question.

% Revision history
% 2026_11_30 by Claude for S. Brennan
% -- first write
% 2026_12_10 by Claude for S. Brennan
% -- a save with no change leaves the edits file untouched (W013)
% -- set-up paints 3 trim faces itself (the Fit committed 2026-12-08 no
%    longer has the 758 review-painted faces the test relied on)

%% Set up: a demo copy of the Fit (never the Fit itself)
fprintf(1,'Set up: a demo copy of the Fit\n');
vehicleID = '2009_Honda_Fit_Sport';
demoFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=fullfile(tempname, 'vehicle'), FigNum=-1);
assert(startsWith(demoFiles.Folder, tempdir), 'The test works on a temporary copy only');
editsFile = fullfile(demoFiles.Folder, sprintf('labelEdits_%s.mat', vehicleID));
editNames = @() cellfun(@(oneEdit) oneEdit.Name, getfield(load(editsFile), 'labelEditsAfterSimplify'), 'UniformOutput', false);
% (how many faces the saved paint covers: the painter writes its paint
% again in its own words, so names may change, never the faces)
paintedFaces = @() fcn_INTERNAL_paintedFaces(editsFile);

% (the painter's questions, recorded; the answer set before each step)
confirmFcn = @(question, choices) fcn_INTERNAL_answer(question, choices);

[~, ~, painter] = fcn_CarMesh3D_paintLabels(demoFiles.Folder, FlagVisible=false, ConfirmFcn=confirmFcn, FlagVersions=false);
% (set-up: some trim paint saved first, so there is review paint for a save
% to keep or drop. The test once used the Fit's own 758 painted faces of
% 2026-11-26; the Fit committed 2026-12-08 keeps 2 painted glass faces)
fcn_INTERNAL_setAnswer('');
painter.SetFlagMirror(false);   % (one face at a time, not its mirror too)
setupMesh = painter.WorkingMesh();
setupLayers = painter.Layers();
setupFaces = find(strlength(setupLayers.Applied) == 0, 3);
for ith_face = 1:numel(setupFaces)
    setupCorners = setupMesh.Vertices(setupMesh.Faces(setupFaces(ith_face),:),:);
    painter.Paint('trim', mean(setupCorners, 1), false);   % (Paint saves)
end
assert(isempty(fcn_INTERNAL_asked()), '(set-up) painting asked nothing');
namesAtStart = editNames();
flagPaintAtStart = startsWith(namesAtStart, 'review: painted');
assert(any(flagPaintAtStart) && any(contains(namesAtStart(flagPaintAtStart), 'trim')), '(set-up) review paint saved, trim among it');
facesAtStart = paintedFaces();
numAtStart = painter.NumPainted();
assert(numAtStart >= 3 && ~painter.IsUnsaved(), '(set-up) the saved paint is on the faces');

%% TEST case: Revert to start, then Save, "Keep it and save": nothing is lost
fprintf(1,'TEST case: keep the paint saved before\n');
fcn_INTERNAL_setAnswer('Keep it and save');
painter.RevertToStart();
painter.Save();
questions = fcn_INTERNAL_asked();
assert(isscalar(questions), 'Asked once');
assert(contains(questions{1}, sprintf('%d faces', numAtStart)) && contains(questions{1}, 'trim'), ...
    'The question says how many faces, and which labels: %s', questions{1});
namesNow = editNames();
assert(isequal(namesNow(~startsWith(namesNow, 'review: painted')), namesAtStart(~flagPaintAtStart)), 'The scripted fixes are still there, unchanged');
assert(paintedFaces() == facesAtStart, 'The paint saved before still covers %d faces (it covers %d)', facesAtStart, paintedFaces());
assert(painter.NumPainted() == numAtStart && ~painter.IsUnsaved(), 'The paint is back on the faces, and saved');

%% TEST case: Save with nothing changed leaves the edits file as it was
% (a new save time made the main window build again for nothing; W013,
% Sean 2026-12-10)
fprintf(1,'TEST case: a save with no change does not write the file\n');
fileBefore = dir(editsFile);
bytesBefore = fileread(editsFile);
pause(1.1);   % (file times have one-second steps on some disks)
fcn_INTERNAL_setAnswer('');
painter.Save();
fileAfter = dir(editsFile);
assert(strcmp(fileread(editsFile), bytesBefore) && fileAfter.datenum == fileBefore.datenum, ...
    'Save rewrote an edits file that already held the same edits');

%% TEST case: the same, "Cancel": the file is not touched, the window keeps its changes
fprintf(1,'TEST case: cancel\n');
bytesBefore = fileread(editsFile);
fcn_INTERNAL_setAnswer('Cancel');
painter.RevertToStart();
painter.Save();
assert(isscalar(fcn_INTERNAL_asked()), 'Asked once');
assert(strcmp(fileread(editsFile), bytesBefore), 'Cancel: the edits file is not touched');
assert(painter.IsUnsaved(), 'Cancel: the changes are still there, not saved');
painter.RevertToSaved();

%% TEST case: new paint alone: no question
fprintf(1,'TEST case: new paint, no question\n');
fcn_INTERNAL_setAnswer('');
painter.SetFlagMirror(false);   % (one face, not its mirror too)
mesh = painter.WorkingMesh();
layers = painter.Layers();
freeFace = find(strlength(layers.Applied) == 0, 1);
corners = mesh.Vertices(mesh.Faces(freeFace,:),:);
painter.Paint('trim', mean(corners, 1), false);   % (Paint saves)
assert(isempty(fcn_INTERNAL_asked()), 'Nothing saved before was taken off: no question');
assert(paintedFaces() == facesAtStart + 1 && painter.NumPainted() == numAtStart + 1, 'The new face is added to the saved paint');

%% TEST case: "Take it off and save": the paint goes, the kept fixes stay
fprintf(1,'TEST case: take it off\n');
fcn_INTERNAL_setAnswer('Take it off and save');
painter.RevertToStart();
painter.Save();
assert(isscalar(fcn_INTERNAL_asked()), 'Asked once');
namesNow = editNames();
assert(~any(startsWith(namesNow, 'review: painted')), 'The paint is taken off, as asked');
assert(isequal(namesNow, namesAtStart(~flagPaintAtStart)), 'The scripted fixes stay, unchanged');
painter.Close();

fprintf(1,'All tests passed\n');

%% Functions follow
function count = fcn_INTERNAL_paintedFaces(editsFile)
% (faces covered by the saved paint edits: one point per face)
loaded = load(editsFile, 'labelEditsAfterSimplify');
count = 0;
for ith_edit = 1:numel(loaded.labelEditsAfterSimplify)
    oneEdit = loaded.labelEditsAfterSimplify{ith_edit};
    if startsWith(oneEdit.Name, 'review: painted')
        count = count + size(oneEdit.Points, 1);
    end
end
end

function choice = fcn_INTERNAL_answer(question, choices)
% (records the question; answers with the choice set for this step)
global zzPaintAsked zzPaintAnswer %#ok<GVMIS>
zzPaintAsked{end+1} = question;
assert(~isempty(zzPaintAnswer) && any(strcmp(choices, zzPaintAnswer)), 'Asked when no question was expected: %s', question);
choice = zzPaintAnswer;
end

function fcn_INTERNAL_setAnswer(answer)
global zzPaintAsked zzPaintAnswer %#ok<GVMIS>
zzPaintAsked = {};
zzPaintAnswer = answer;
end

function questions = fcn_INTERNAL_asked()
global zzPaintAsked %#ok<GVMIS>
questions = zzPaintAsked;
end
