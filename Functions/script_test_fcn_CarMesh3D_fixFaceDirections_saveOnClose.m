% script_test_fcn_CarMesh3D_fixFaceDirections_saveOnClose.m
% Tests that Turn Faces Outward (fcn_CarMesh3D_fixFaceDirections) never
% drops the user's work when it closes: faces selected but not flipped, and
% flips not saved, are asked about whichever way the window closes; and
% after each answer, the flips file holds what the answer meant.
%
% Why: T114, Sean 2026-11-30 10:58. The 834 suggested faces were selected,
% "Save and return to the main window" wrote 0 flips, and nothing said so.
% Reproduced 11:00 on the shell_dev copy: a selection of 8 faces on a box,
% then the Save-and-return button: the file held 0 flips, no question.
%
% The window's questions are answered by ConfirmFcn (a stand-in for the
% dialog), which records each question, so the tests also check that a
% question was (or was not) asked.

% REVISION HISTORY:
%
% 2026_11_30 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_fixFaceDirections_saveOnClose
%   % * First write (drafted with Claude), after T114
%
% 2026_12_10 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_fixFaceDirections_saveOnClose
%   % * Save with nothing changed leaves the file's bytes as they were
%   %   % (W013; drafted with Claude)

% TO-DO:
%
% (none)

%% Set up the workspace
close all;
global zzAnswerQueue zzAskedLog %#ok<GVMIS>

%% TEST case: selected, not flipped; Save and return; "Flip them and save"
fprintf(1,'TEST case: selected, not flipped; Save and return; Flip them and save\n');
[testMesh, sideOfFace, wrongFaces] = fcn_INTERNAL_box();
flipsFile = fcn_INTERNAL_freshFile();
window = fcn_INTERNAL_open(testMesh, flipsFile);
window.SelectSuggested();
assert(isequal(sort(window.Selected()), wrongFaces) && isempty(window.Flipped()));
% (the status line says the selection is not flipped yet)
statusText = fcn_INTERNAL_statusText(window);
assert(contains(statusText, 'not flipped yet'), 'The status line does not mention the unflipped selection: %s', statusText);
fcn_INTERNAL_answers({'Flip them and save'});
window.Press('facesDone');
drawnow;
assert(numel(zzAskedLog) == 1 && contains(zzAskedLog{1}, 'selected but not flipped'), 'No question about the selection');
assert(~isvalid(window.Figure), 'The window did not close');
assert(fcn_INTERNAL_numSaved(flipsFile) == numel(wrongFaces), 'The file does not hold the flips');
% (opened again: the flips are read back, and nothing is suggested)
window = fcn_INTERNAL_open(testMesh, flipsFile);
assert(isequal(sort(window.Flipped()), wrongFaces) && isempty(window.Suggested()));
assert(fcn_INTERNAL_allOut(window.FixedMesh(), sideOfFace));
assert(~window.Status().Unsaved);
% (Save with nothing changed leaves the file as it was: a new save time
% would make the main window build again for nothing; W013, Sean
% 2026-12-10)
bytesBefore = fcn_INTERNAL_bytes(flipsFile);
pause(1.1);   % (file times have one-second steps on some disks)
assert(window.Save(), 'Save said it failed');
assert(isequal(fcn_INTERNAL_bytes(flipsFile), bytesBefore), 'Save rewrote a file that already held the same flips');
fcn_INTERNAL_answers({});
close(window.Figure);   % (nothing changed: no question, closes)
drawnow;
assert(isempty(zzAskedLog) && ~isvalid(window.Figure), 'A question was asked with nothing to save');

%% TEST case: selected, not flipped; Save and return; Cancel keeps everything
fprintf(1,'TEST case: selected, not flipped; Save and return; Cancel\n');
flipsFile = fcn_INTERNAL_freshFile();
window = fcn_INTERNAL_open(testMesh, flipsFile);
window.SelectSuggested();
fcn_INTERNAL_answers({'Cancel'});
window.Press('facesDone');
drawnow;
assert(numel(zzAskedLog) == 1);
assert(isvalid(window.Figure), 'Cancel closed the window');
assert(isequal(sort(window.Selected()), wrongFaces), 'Cancel lost the selection');
assert(~isfile(flipsFile), 'Cancel wrote the file');
fcn_INTERNAL_answers({'Discard'});
close(window.Figure);
drawnow;

%% TEST case: selected, not flipped; Save and return; "Save without them"
fprintf(1,'TEST case: selected, not flipped; Save and return; Save without them\n');
flipsFile = fcn_INTERNAL_freshFile();
window = fcn_INTERNAL_open(testMesh, flipsFile);
window.SelectSuggested();
fcn_INTERNAL_answers({'Save without them'});
window.Press('facesDone');
drawnow;
assert(~isvalid(window.Figure));
assert(isfile(flipsFile) && fcn_INTERNAL_numSaved(flipsFile) == 0, 'Save without them should record no flips');

%% TEST case: flipped, not saved; the window's X; Save
fprintf(1,'TEST case: flipped, not saved; the X; Save\n');
flipsFile = fcn_INTERNAL_freshFile();
window = fcn_INTERNAL_open(testMesh, flipsFile);
window.FlipSuggested();
assert(window.Status().Unsaved);
fcn_INTERNAL_answers({'Save'});
close(window.Figure);   % (the X: the figure's CloseRequestFcn)
drawnow;
assert(numel(zzAskedLog) == 1 && contains(zzAskedLog{1}, 'not saved'), 'No question on closing with unsaved flips');
assert(~isvalid(window.Figure));
assert(fcn_INTERNAL_numSaved(flipsFile) == numel(wrongFaces), 'Save on close did not write the flips');

%% TEST case: flipped, not saved; the window's X; Discard
fprintf(1,'TEST case: flipped, not saved; the X; Discard\n');
flipsFile = fcn_INTERNAL_freshFile();
window = fcn_INTERNAL_open(testMesh, flipsFile);
window.FlipSuggested();
fcn_INTERNAL_answers({'Discard'});
close(window.Figure);
drawnow;
assert(numel(zzAskedLog) == 1 && ~isvalid(window.Figure));
assert(~isfile(flipsFile), 'Discard wrote the file');

%% TEST case: flipped, not saved; the rail's close; Cancel keeps the window
fprintf(1,'TEST case: flipped, not saved; the rail''s close; Cancel\n');
flipsFile = fcn_INTERNAL_freshFile();
window = fcn_INTERNAL_open(testMesh, flipsFile);
window.FlipSuggested();
fcn_INTERNAL_answers({'Cancel'});
window.Close();
drawnow;
assert(numel(zzAskedLog) == 1 && isvalid(window.Figure), 'Cancel closed the window');
assert(window.Status().Unsaved && ~isfile(flipsFile));
fcn_INTERNAL_answers({'Discard'});
window.Close();
drawnow;

%% TEST case: some flipped and some selected; the X; "Flip selected and save"
fprintf(1,'TEST case: flipped and selected; the X; Flip selected and save\n');
flipsFile = fcn_INTERNAL_freshFile();
window = fcn_INTERNAL_open(testMesh, flipsFile);
window.Flip(wrongFaces(1:4));
window.Select(wrongFaces(5:end));
assert(numel(window.Flipped()) == 4 && numel(window.Selected()) == numel(wrongFaces) - 4);
fcn_INTERNAL_answers({'Flip selected and save'});
close(window.Figure);
drawnow;
assert(numel(zzAskedLog) == 1 && contains(zzAskedLog{1}, 'not saved') && contains(zzAskedLog{1}, 'not flipped'));
assert(~isvalid(window.Figure));
assert(fcn_INTERNAL_numSaved(flipsFile) == numel(wrongFaces), 'Not every face was saved');

%% TEST case: some flipped and some selected; the X; "Save flips only"
fprintf(1,'TEST case: flipped and selected; the X; Save flips only\n');
flipsFile = fcn_INTERNAL_freshFile();
window = fcn_INTERNAL_open(testMesh, flipsFile);
window.Flip(wrongFaces(1:4));
window.Select(wrongFaces(5:end));
fcn_INTERNAL_answers({'Save flips only'});
close(window.Figure);
drawnow;
assert(~isvalid(window.Figure));
assert(fcn_INTERNAL_numSaved(flipsFile) == 4, 'Save flips only should save the 4 flipped faces');

%% TEST case: the 2009 Fit (a temporary copy): select the suggested faces, Save and return, Flip them and save
fprintf(1,'TEST case: the 2009 Fit, the T114 steps\n');
demoFiles = fcn_CarMesh3D_makeDemoCopy('2009_Honda_Fit_Sport', DemoFolder=tempname, FigNum=-1);
cleanupDemo = onCleanup(@() fcn_INTERNAL_removeFolder(fileparts(demoFiles.Folder)));
fitFlips = fullfile(demoFiles.Folder, sprintf('faceFlips_%s.mat', '2009_Honda_Fit_Sport'));
if isfile(fitFlips)
    delete(fitFlips);
end
fcn_INTERNAL_answers({});
[~, ~, window] = fcn_CarMesh3D_fixFaceDirections(demoFiles.Folder, FlagVisible=false, Caller='main', ...
    ConfirmFcn=@fcn_INTERNAL_confirm);
numSuggested = numel(window.Suggested());
assert(numSuggested > 0);
window.SelectSuggested();
fcn_INTERNAL_answers({'Flip them and save'});
window.Press('facesDone');
drawnow;
assert(numel(zzAskedLog) == 1 && ~isvalid(window.Figure));
assert(fcn_INTERNAL_numSaved(fitFlips) == numSuggested, 'The Fit''s flips file holds %d flips, not %d', fcn_INTERNAL_numSaved(fitFlips), numSuggested);
% (the main window's check reads the same file: the faces now point out)
result = fcn_CarMesh3D_assess_faceDirections(demoFiles.Folder, FigNum=-1);
fprintf(1,'   the check after saving: %s\n', result.Note);
assert(result.NumIn < numSuggested, 'The check still counts the suggested faces as pointing in');
clear cleanupDemo

clear global zzAnswerQueue zzAskedLog
fprintf(1,'All tests passed\n');

%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   ______                _   _
%  |  ____|              | | (_)
%  | |__ _   _ _ __   ___| |_ _  ___  _ __  ___
%  |  __| | | | '_ \ / __| __| |/ _ \| '_ \/ __|
%  | |  | |_| | | | | (__| |_| | (_) | | | \__ \
%  |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Functions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_open
function window = fcn_INTERNAL_open(testMesh, flipsFile)
[~, ~, window] = fcn_CarMesh3D_fixFaceDirections(testMesh, FlipsFile=flipsFile, FlagVisible=false, Caller='main', ...
    ConfirmFcn=@fcn_INTERNAL_confirm);
end

%% fcn_INTERNAL_answers
function fcn_INTERNAL_answers(answers)
% (the answers the stand-in dialog gives, in order; the log is cleared)
global zzAnswerQueue zzAskedLog %#ok<GVMIS>
zzAnswerQueue = answers;
zzAskedLog = {};
end

%% fcn_INTERNAL_confirm
function choice = fcn_INTERNAL_confirm(message, ~, choices)
% (the stand-in for the dialog: records the question, gives the next
% answer, which must be one of the choices offered)
global zzAnswerQueue zzAskedLog %#ok<GVMIS>
zzAskedLog{end+1} = message;
if isequal(choices, {'OK'})
    choice = 'OK';
    return;
end
assert(~isempty(zzAnswerQueue), 'An unexpected question: %s', message);
choice = zzAnswerQueue{1};
zzAnswerQueue(1) = [];
assert(any(strcmp(choice, choices)), 'The answer "%s" is not offered (%s)', choice, strjoin(choices, ', '));
end

%% fcn_INTERNAL_freshFile
function flipsFile = fcn_INTERNAL_freshFile()
flipsFile = [tempname '_faceFlips_test.mat'];
end

%% fcn_INTERNAL_bytes
function bytes = fcn_INTERNAL_bytes(fileName)
% (a file's bytes, to tell whether it was written again)
fileID = fopen(fileName, 'r');
bytes = fread(fileID, Inf, '*uint8');
fclose(fileID);
end % Ends fcn_INTERNAL_bytes

%% fcn_INTERNAL_numSaved
function numSaved = fcn_INTERNAL_numSaved(flipsFile)
assert(isfile(flipsFile), 'No flips file');
loaded = load(flipsFile, 'faceFlips');
numSaved = size(loaded.faceFlips.Points, 1);
end

%% fcn_INTERNAL_statusText
function textOut = fcn_INTERNAL_statusText(window)
label = findall(window.Figure, 'Tag', 'facesStatus');
textOut = char(label(1).Text);
end

%% fcn_INTERNAL_removeFolder
function fcn_INTERNAL_removeFolder(folder)
if isfolder(folder)
    rmdir(folder, 's');
end
end

%% fcn_INTERNAL_box
function [testMesh, sideOfFace, wrongFaces] = fcn_INTERNAL_box()
% A 1 m box (six sides of 8 triangles) with its top inside out, and a panel
% inside it that cannot be told (as in script_test_fcn_CarMesh3D_fixFaceDirections)
sides = {[-0.5 -0.5  0.5], [1 0 0], [0 1 0];
         [-0.5  0.5 -0.5], [1 0 0], [0 -1 0];
         [ 0.5 -0.5 -0.5], [0 1 0], [0 0 1];
         [-0.5  0.5 -0.5], [0 -1 0], [0 0 1];
         [ 0.5  0.5 -0.5], [-1 0 0], [0 0 1];
         [-0.5 -0.5 -0.5], [1 0 0], [0 0 1];
         [-0.3 -0.3  0.0], [0.6 0 0], [0 0.6 0]};
vertices = zeros(0,3);
faces = zeros(0,3);
sideOfFace = zeros(0,1);
for ith_side = 1:size(sides,1)
    [u, v] = ndgrid([0 0.5 1]);
    sideVertices = sides{ith_side,1} + u(:)*sides{ith_side,2} + v(:)*sides{ith_side,3};
    sideFaces = zeros(0,3);
    for ith_u = 1:2
        for ith_v = 1:2
            corner = ith_u + (ith_v - 1)*3;
            sideFaces(end+1,:) = [corner, corner + 1, corner + 4]; %#ok<AGROW>
            sideFaces(end+1,:) = [corner, corner + 4, corner + 3]; %#ok<AGROW>
        end
    end
    faces = [faces; sideFaces + size(vertices,1)]; %#ok<AGROW>
    vertices = [vertices; sideVertices]; %#ok<AGROW>
    sideOfFace = [sideOfFace; repmat(ith_side, size(sideFaces,1), 1)]; %#ok<AGROW>
end
numFaces = size(faces,1);
testMesh = struct('Vertices', vertices, 'Faces', faces, 'LabelPartNames', {{'body','trim','glass','light','wheel'}}, ...
    'LabelFacePart', ones(numFaces,1), 'FaceColors', repmat([0.2 0.3 0.8], numFaces, 1));
wrongFaces = find(sideOfFace == 1);
testMesh.Faces(wrongFaces,:) = testMesh.Faces(wrongFaces, [1 3 2]);
end

%% fcn_INTERNAL_allOut
function flagOut = fcn_INTERNAL_allOut(vehicleMesh, sideOfFace)
vertices = vehicleMesh.Vertices;
faces = vehicleMesh.Faces(sideOfFace <= 6,:);
normals = cross(vertices(faces(:,2),:) - vertices(faces(:,1),:), vertices(faces(:,3),:) - vertices(faces(:,1),:), 2);
centers = (vertices(faces(:,1),:) + vertices(faces(:,2),:) + vertices(faces(:,3),:))/3;
flagOut = all(sum(normals.*centers, 2) > 0);
end
