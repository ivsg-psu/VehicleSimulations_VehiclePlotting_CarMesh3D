% script_test_fcn_CarMesh3D_main.m
% Tests fcn_CarMesh3D_main
% The main window: the steps and their marks, the working copy (resume,
% set aside, Discard, Commit), one editor at a time, any number of
% viewers, the saved view. Every test runs on a demo copy of the vehicle,
% with the working copies in a temporary folder: nothing is written to a
% real vehicle or to the repo's Working folder.

% REVISION HISTORY:
%
% 2026_11_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_main
%   % * First write (drafted with Claude)
%
% 2026_12_08 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_CarMesh3D_main
%   % * A done action's mark is a gray dot, never a green check; the Help
%   %   % page names both kinds of mark (W002, Q123 A)
%
% 2026_12_10 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_CarMesh3D_main
%   % * The build judged by its inputs' fingerprints: the same inputs saved
%   %   % again keep it current, and Commit then does not build again; the
%   %   % status names the input that changed; the build's record of inputs
%   %   % (W013, D003). The gates with no check yet: "Yes (implied)" when
%   %   % their step is done (W014, D004)
%   % * Set-up fitted to the Fit as committed 12-08 (its first gate out of
%   %   % date; its own face flips); a locked row's status read through the
%   %   % ActionTexts hook (Q132 A); the window listed as open, and a crash
%   %   % reported and cleared (W018, D006)
%
% 2026_12_11 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_CarMesh3D_main
%   % * Wire the lamps judged by the lamps its file names (W022): the Fit's
%   %   % count as current; labels saved again with the same lamps keep
%   %   % them current; a file naming another lamp is out of date, and the
%   %   % status names both lamps

% TO-DO:
%
% (none)

%% Set up the workspace
close all;

%% Code demos start here
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____                              ____   __    _____          _
%  |  __ \                            / __ \ / _|  / ____|        | |
%  | |  | | ___ _ __ ___   ___  ___  | |  | | |_  | |     ___   __| | ___
%  | |  | |/ _ \ '_ ` _ \ / _ \/ __| | |  | |  _| | |    / _ \ / _` |/ _ \
%  | |__| |  __/ | | | | | (_) \__ \ | |__| | |   | |___| (_) | (_| |  __/
%  |_____/ \___|_| |_| |_|\___/|___/  \____/|_|    \_____\___/ \__,_|\___|
%
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Demos%20Of%20Code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% DEMO case: open on a demo copy of the Fit; a fresh working copy, nothing changed
fprintf(1,'DEMO case: open; a fresh working copy\n');
testRoot = tempname;
vehicleID = '2009_Honda_Fit_Sport';
demoFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=fullfile(testRoot, 'vehicle'), FigNum=-1);
demoName = fcn_CarMesh3D_findVehicleFiles(demoFiles.Folder, FigNum=-1).Name;
workingRoot = fullfile(testRoot, 'Working');
[~, window] = fcn_CarMesh3D_main(demoFiles.Folder, WorkingRoot=workingRoot, FlagVisible=false);

% Check variable types and sizes
assert(isstruct(window) && all(isfield(window, {'Figure','State','Press','Key','CheckLayout','Marks','Step','Check','Fix','View','Build', ...
    'Commit','Discard','Changes','Children','WorkingFolder','VehicleFolder','Refresh','SaveView','Close'})));
assert(isvalid(window.Figure));

% Check variable values
workFolder = window.WorkingFolder();
assert(strcmp(workFolder, fullfile(workingRoot, vehicleID)) && isfolder(workFolder));
assert(strcmp(window.VehicleFolder(), demoFiles.Folder));
assert(isempty(window.Changes()));
marks = window.Marks();
% (the first gate: not answered yet, or answered before the labels last
% changed, as the Fit committed 2026-12-08 is)
assert(numel(marks) == 7 && any(strcmp(marks{1}, {'notDone', 'outOfDate'})) && strcmp(marks{7}, 'done'));
assert(any(strcmp(marks{3}, {'done', 'outOfDate'})));   % (out of date if the script changed after the last build)
assert(strcmp(window.Figure.Name, ['CarMesh3D ' char(8212) ' ' demoName]));   % ("Title — vehicle": Sean 08:52)
for tag = {'mainMenu', 'mainCommit', 'mainDiscard', 'mainSaveView', 'mainStatus', 'mainHint', 'mainStep1', 'mainStep7', ...
        'mainCheck1', 'mainFix1', 'mainView', 'mainView_Labels', 'mainArrange', 'mainLayoutChoice', 'mainSharedSettings', ...
        'mainGateStatus1', 'mainWorkList', 'shellRail', 'shellExit'}
    assert(~isempty(findall(window.Figure, 'Tag', tag{1})), 'no control tagged %s', tag{1});
end

%% TEST case: two marks per row: the action's, and its gate's (Sean 08:52)
fprintf(1,'TEST case: two marks per row\n');
actionMarks = window.ActionMarks();
gateMarks = window.GateMarks();
assert(strcmp(actionMarks{1}, 'done'), 'a vehicle is chosen: the first action is done');
assert(any(strcmp(gateMarks{1}, {'notDone', 'outOfDate'})), 'its gate waits for the check (or a check again)');
assert(strcmp(gateMarks{2}, 'notDone'), 'the second gate waits for the faces to be saved');
% (the gates whose own check is not built yet pass when the step above
% them is done: "Yes (implied)"; D004, Q127 A. The Fit is built, its lamps
% have kinds and functions, and its review is approved)
assert(strcmp(actionMarks{3}, 'done'), 'the Fit as committed counts as built (its inputs are the committed ones; W013)');
assert(strcmp(actionMarks{6}, 'done'), ['the review counts as current: saved 35 s before the mesh, but every ' ...
    'answer''s fingerprint matches it (W013)']);
actionTexts = window.ActionTexts();
assert(strcmp(actionMarks{5}, 'done'), ['the lamp functions count as current: saved 8 s before the labels, but ' ...
    'they name every lamp the labels give (W022): %s'], actionTexts{5});
for ith_gate = 3:6
    gateButton = findall(window.Figure, 'Tag', sprintf('mainCheck%d', ith_gate));
    if strcmp(actionMarks{ith_gate}, 'done')
        assert(strcmp(gateMarks{ith_gate}, 'done') && contains(gateButton.Text, 'Yes (implied)') && ...
            contains(gateButton.Tooltip, 'still to be built'), 'gate %d: implied by its step', ith_gate);
    else
        assert(isempty(gateMarks{ith_gate}) && ~contains(gateButton.Text, 'Yes'), 'gate %d: its step is not done', ith_gate);
    end
end
status1 = findall(window.Figure, 'Tag', 'mainStatus1');
assert(contains(status1.Text, demoName), 'the vehicle''s name beside Choose a vehicle');
status2 = findall(window.Figure, 'Tag', 'mainStatus2');
assert(contains(status2.Text, 'Opens once'), 'a locked row says what it waits for');
mark1 = findall(window.Figure, 'Tag', 'mainMark1');
% (a done action is a gray dot: a green check means only a gate answered
% Yes; W002, T110, Q123 A)
assert(strcmp(mark1.Text, char(9679)), 'a done action is a dot, not a check (it shows %s)', mark1.Text);
greenMark = [0.12 0.55 0.2];
for ith_row = 1:7
    rowMark = findall(window.Figure, 'Tag', sprintf('mainMark%d', ith_row));
    assert(~strcmp(rowMark.Text, char(10004)), 'row %d: an action mark is never a check', ith_row);
    assert(isempty(rowMark.Text) || ~isequal(round(rowMark.FontColor, 2), greenMark), 'row %d: an action mark is never green', ith_row);
end
helpLabels = findall(window.Figure, 'Type', 'uilabel');
helpLabels = helpLabels(arrayfun(@(oneLabel) contains(oneLabel.Text, 'Only a check that passed is green'), helpLabels));
assert(isscalar(helpLabels), 'the Help page names both kinds of mark');
progressText = findall(window.Figure, 'Tag', 'mainProgressText');
numImplied = nnz(strcmp(gateMarks(3:6), 'done'));
assert(contains(progressText.Text, sprintf('%d of 6 checks passed', numImplied)) && contains(progressText.Text, 'next:'), ...
    'the progress line counts the implied gates: %s', progressText.Text);
assert(numel(findall(window.Figure, '-regexp', 'Tag', '^mainProgress\d$')) == 6, 'one bar segment per gate');

%% TEST case: the rail: one panel at a time, Settings holds the shared settings panel
fprintf(1,'TEST case: the rail and its panels\n');
shell = window.Shell;
assert(strcmp(shell.Role(), 'main') && shell.MaxOpen == 1);
shell.Open('Working copy');
shell.Open('Settings');
assert(isequal(shell.OpenNames(), {'Settings'}));
sharedPanel = findall(window.Figure, 'Tag', 'mainSharedSettings');
assert(~isempty(sharedPanel.Children), 'the shared settings panel is built');
shell.Open('');

%% TEST case: Arrange windows puts the main window inside the screen
fprintf(1,'TEST case: arrange windows\n');
screen = get(groot, 'MonitorPositions');
layoutChoices = findall(window.Figure, 'Tag', 'mainLayoutChoice');
assert(numel(layoutChoices.Items) == 8, 'all eight arrangements offered');
for ith_layout = 1:numel(layoutChoices.Items)
    window.Arrange(layoutChoices.Items{ith_layout});
    position = window.Figure.Position;
    assert(position(3) > 100 && position(4) > 100, 'arrangement %s: a usable size', layoutChoices.Items{ith_layout});
end

%% TEST case: a saved edit shows as a change, and makes the build out of date
fprintf(1,'TEST case: an edit makes the build out of date\n');
pause(1.1);   % (file times have one-second steps on some disks)
faceFlips = struct('Points', [0 0 1], 'Normals', [0 0 1], 'NumFaces', 1, 'Who', 'TST', 'SavedOn', 'now'); %#ok<NASGU>
save(fullfile(workFolder, sprintf('faceFlips_%s.mat', vehicleID)), 'faceFlips');
window.Refresh();
assert(isequal(window.Changes(), {sprintf('faceFlips_%s.mat', vehicleID)}));
marks = window.Marks();
assert(strcmp(marks{3}, 'outOfDate') && strcmp(marks{7}, 'notDone'));
assert(any(strcmp(marks{2}, {'done', 'outOfDate'})));
gateMarks = window.GateMarks();
assert(isempty(gateMarks{3}), 'an out-of-date build implies nothing');

%% TEST case: the same flips saved again, by someone else, later: the build stays current (W013)
fprintf(1,'TEST case: the same inputs saved again do not make the build out of date\n');
committedFlips = load(fullfile(demoFiles.Folder, sprintf('faceFlips_%s.mat', vehicleID)), 'faceFlips');
sameFlips = committedFlips.faceFlips;
sameFlips.Who = 'TST';
sameFlips.SavedOn = char(datetime('now'));
pause(1.1);
fcn_INTERNAL_saveFlips(fullfile(workFolder, sprintf('faceFlips_%s.mat', vehicleID)), sameFlips);
window.Refresh();
marks = window.Marks();
assert(strcmp(marks{3}, 'done'), 'the flips hold what the build read: current, whatever the file time or who saved them');

%% TEST case: the first gate: "Turn faces outward" waits for a Yes to "Are lamps and glass labeled?"
fprintf(1,'TEST case: the first gate\n');
window.Step(2);
assert(~any(strcmp({window.Children().Kind}, 'faces')), 'Turn faces outward is locked until the first gate passes');
check1 = findall(window.Figure, 'Tag', 'mainCheck1');
assert(contains(check1.Text, 'check next') && check1.FontColor(1) > 0.5 && check1.FontColor(2) < 0.3, ...
    'the gate that is next is drawn in red, not greyed (T101)');
% (closed without an answer: the main window says so; T101)
window.Check(1);
openChildren = window.Children();
gateWindow = openChildren(strcmp({openChildren.Kind}, 'review')).Figure;
close(gateWindow);
drawnow;
hint = findall(window.Figure, 'Tag', 'mainHint');
assert(contains(hint.Text, 'closed without an answer'), 'a gate closed without an answer is said so');
window.Check(1);
openChildren = window.Children();
gateWindow = openChildren(strcmp({openChildren.Kind}, 'review')).Figure;
assert(startsWith(gateWindow.Name, 'Validate Import'), 'the gate''s window is titled by its row');
assert(strcmp(findall(gateWindow, 'Tag', 'vvNext').Visible, 'off'), 'one question: no Previous, Next or Summary');
% (a gate of the main window: no vehicle row or counts; the answer waits
% for Submit; no Summary or approval; T101)
vehicleRow = findall(gateWindow, 'Tag', 'vvVehicle');
assert(~strcmp(vehicleRow.Parent.Visible, 'on'), 'no "Vehicle 1 of 1" row in a gate');
submitButton = findall(gateWindow, 'Tag', 'vvSubmit');
assert(isscalar(submitButton) && strcmp(submitButton.Enable, 'off'), 'Submit, off until an answer is picked');
gateHooks = gateWindow.UserData;
gateHooks.Pick('Yes');
assert(isvalid(gateWindow) && strcmp(submitButton.Enable, 'on'), 'picking Yes does not close the window');
gateHooks.Submit();
drawnow;
assert(~isvalid(gateWindow), 'Submit saves and goes back to the main window');
hint = findall(window.Figure, 'Tag', 'mainHint');
assert(contains(hint.Text, 'answered Yes'), 'the main window says what the answer did');
marks = window.Marks();
assert(strcmp(marks{1}, 'done'), 'the first gate passes with the automatic check and a Yes');
progressText = findall(window.Figure, 'Tag', 'mainProgressText');
gateMarks = window.GateMarks();
assert(strcmp(gateMarks{1}, 'done') && contains(progressText.Text, sprintf('%d of 6 checks passed', nnz(strcmp(gateMarks, 'done')))), ...
    'the bar counts the passed gate (and the implied ones): %s', progressText.Text);

%% TEST case: a gate asked again opens on its question, with the earlier answer (T100)
fprintf(1,'TEST case: a gate asked again\n');
window.Check(1);
openChildren = window.Children();
gateWindow = openChildren(strcmp({openChildren.Kind}, 'review')).Figure;
questionText = findall(gateWindow, 'Tag', 'vvQuestion');
assert(isempty(questionText) || ~contains(questionText.Text, 'Approve'), 'no approval in a gate (T100)');
submitButton = findall(gateWindow, 'Tag', 'vvSubmit');
assert(strcmp(submitButton.Enable, 'on'), 'the earlier answer shown, and Submit keeps it (T100)');
gateWindow.UserData.Submit();
drawnow;
marks = window.Marks();
assert(strcmp(marks{1}, 'done'));

%% TEST case: turning faces over does not undo the first gate (the loop Sean found in T100)
fprintf(1,'TEST case: face flips keep the first gate passed\n');
window.Step(2);
openChildren = window.Children();
facesWindow = openChildren(strcmp({openChildren.Kind}, 'faces')).Figure;
facesHooks = facesWindow.UserData;
facesHooks.Flip(1:20);
assert(strcmp(findall(facesWindow, 'Tag', 'facesDone').Text, 'Save and return to the main window'), 'the way on, in words (T100)');
pressButton = findall(facesWindow, 'Tag', 'facesDone');
pressButton.ButtonPushedFcn(pressButton, []);
drawnow;
assert(~isvalid(facesWindow), 'Save and return closes the window');
assert(isfile(fullfile(workFolder, sprintf('faceFlips_%s.mat', vehicleID))), 'the flips were saved');
marks = window.Marks();
assert(strcmp(marks{1}, 'done'), 'face flips left the lamps-and-glass answer as it was (T100: it went red)');
check1 = findall(window.Figure, 'Tag', 'mainCheck1');
assert(~contains(check1.Text, 'check next'), 'the first gate is not "next" again');

%% TEST case: the second gate, "Do all faces point out?" (built for T100)
fprintf(1,'TEST case: the second gate\n');
check2 = findall(window.Figure, 'Tag', 'mainCheck2');
assert(strcmp(check2.Enable, 'on') && contains(check2.Text, 'check next'), 'after the faces are saved, the second gate is next, in red');
window.Step(3);
assert(~any(strcmp({window.Children().Kind}, 'build')), 'the build waits for the second gate');
window.Check(2);
openChildren = window.Children();
gateWindow = openChildren(strcmp({openChildren.Kind}, 'review')).Figure;
assert(startsWith(gateWindow.Name, 'Check Face Directions'));
gateWindow.UserData.Pick('Yes');
gateWindow.UserData.Submit();
drawnow;
hint = findall(window.Figure, 'Tag', 'mainHint');
gateMarks = window.GateMarks();
autoTwo = fcn_CarMesh3D_assess_faceDirections(workFolder, Mode='check');
if autoTwo.Pass
    assert(strcmp(gateMarks{2}, 'done') && contains(hint.Text, 'answered Yes'), 'Yes and the automatic check pass the second gate');
else
    assert(~strcmp(gateMarks{2}, 'done'), 'a Yes alone does not pass when the automatic check does not');
end

%% TEST case: viewers, any number; one editor at a time, and an editor closes V&V
fprintf(1,'TEST case: viewers and editors\n');
window.View('Labels');
window.View('Labels');
kinds = {window.Children().Kind};
assert(nnz(strcmp(kinds, 'viewer')) >= 2);
window.Step(2);   % (turn faces outward: the gate's V&V window closes)
kinds = {window.Children().Kind};
assert(nnz(strcmp(kinds, 'faces')) >= 1 && ~any(strcmp(kinds, 'review')));
window.Fix(1);    % (mark lamps and glass, the painter: the face window closes)
kinds = {window.Children().Kind};
assert(~any(strcmp(kinds, 'faces')) && any(strcmp(kinds, 'painter')));
assert(nnz(strcmp(kinds, 'viewer')) >= 2);   % (viewers stay open)
window.Step(6);   % (V&V: the painter closes)
kinds = {window.Children().Kind};
assert(~any(strcmp(kinds, 'painter')) && any(strcmp(kinds, 'review')));
window.Step(5);   % (lamp functions: V&V closes)
kinds = {window.Children().Kind};
assert(~any(strcmp(kinds, 'review')) && any(strcmp(kinds, 'lampFunctions')));

%% TEST case: closing keeps the working copy; reopening resumes it; Resume=false sets it aside
fprintf(1,'TEST case: resume and set aside\n');
viewState = window.SaveView();
assert(strcmp(viewState.Vehicle, vehicleID) && ~isempty(viewState.Windows));
window.Close();
assert(~isvalid(window.Figure));
assert(~isempty(dir(fullfile(workingRoot, 'views', sprintf('mainView_%s_*.mat', vehicleID)))));
[~, window] = fcn_CarMesh3D_main(demoFiles.Folder, WorkingRoot=workingRoot, FlagVisible=false);
assert(any(strcmp(window.Changes(), sprintf('faceFlips_%s.mat', vehicleID))));   % (resumed; V&V also wrote its review record)
window.Close();
[~, window] = fcn_CarMesh3D_main(demoFiles.Folder, WorkingRoot=workingRoot, Resume=false, FlagVisible=false);
assert(isempty(window.Changes()));   % (a new one)
setAside = dir(fullfile(workingRoot, sprintf('%s_setAside_*', vehicleID)));
assert(numel(setAside) == 1 && isfile(fullfile(setAside(1).folder, setAside(1).name, sprintf('faceFlips_%s.mat', vehicleID))));

%% TEST case: Discard throws the changes away
fprintf(1,'TEST case: Discard\n');
copyfile(fullfile(setAside(1).folder, setAside(1).name, sprintf('faceFlips_%s.mat', vehicleID)), workFolder);
window.Refresh();
assert(~isempty(window.Changes()));
window.Discard();
% (the working copy is the vehicle's own again: its face flips file, if it
% has one (the Fit has since 2026-12-08), byte for byte; none otherwise)
assert(isempty(window.Changes()));
flipsName = sprintf('faceFlips_%s.mat', vehicleID);
if isfile(fullfile(demoFiles.Folder, flipsName))
    assert(isequal(fcn_INTERNAL_bytes(fullfile(workFolder, flipsName)), fcn_INTERNAL_bytes(fullfile(demoFiles.Folder, flipsName))), ...
        'Discard puts back the vehicle''s own face flips');
else
    assert(~isfile(fullfile(workFolder, flipsName)));
end

%% TEST case: Wire the lamps is judged by the lamps the file names, not by file times (W022)
fprintf(1,'TEST case: the lamp functions are judged by the lamps they name\n');
lampFile = fullfile(workFolder, sprintf('lampFunctions_%s.csv', vehicleID));
lampBytes = fcn_INTERNAL_bytes(lampFile);
labelsFile = fullfile(workFolder, sprintf('labelEdits_%s.mat', vehicleID));
sameLabels = load(labelsFile);
pause(1.1);
save(labelsFile, '-struct', 'sameLabels');   % (the labels saved again, later, nothing changed)
window.Refresh();
actionMarks = window.ActionMarks();
actionTexts = window.ActionTexts();
assert(strcmp(actionMarks{5}, 'done'), 'labels saved after the lamp functions, same lamps: still current (%s)', actionTexts{5});
% (a file that names a lamp the labels do not give, in place of one they do)
lampTable = readtable(lampFile, 'TextType', 'char', 'Delimiter', ',', 'VariableNamingRule', 'preserve');
renamedUnit = lampTable.Unit{1};
lampTable.Unit{1} = 'made-up lamp';
writetable(lampTable, lampFile);
window.Refresh();
actionMarks = window.ActionMarks();
actionTexts = window.ActionTexts();
assert(strcmp(actionMarks{5}, 'outOfDate'), 'a file naming other lamps than the labels give is out of date');
assert(contains(actionTexts{5}, renamedUnit) && contains(actionTexts{5}, 'made-up lamp'), ...
    'the status names the lamp with no functions and the one no longer there: %s', actionTexts{5});
gateMarks = window.GateMarks();
assert(isempty(gateMarks{5}), 'out-of-date lamp functions imply nothing');
% (the file put back: current again)
fid = fopen(lampFile, 'w');
fwrite(fid, lampBytes);
fclose(fid);
window.Refresh();
actionMarks = window.ActionMarks();
assert(strcmp(actionMarks{5}, 'done'), 'the file put back names every lamp again');

%% TEST case: Commit puts a change into the vehicle's folder (here the demo copy), with a row in its change log
fprintf(1,'TEST case: Commit\n');
lampFile = fullfile(workFolder, sprintf('lampFunctions_%s.csv', vehicleID));
lampText = fileread(lampFile);
fid = fopen(lampFile, 'w');
fwrite(fid, [lampText sprintf('\n')]);   % (a change that does not make the build out of date)
fclose(fid);
% (and the label edits saved again with nothing changed, newer than the
% mesh: Commit must not build again; Sean 2026-12-10, W013)
labelsFile = fullfile(workFolder, sprintf('labelEdits_%s.mat', vehicleID));
sameLabels = load(labelsFile);
pause(1.1);
save(labelsFile, '-struct', 'sameLabels');
window.Refresh();
assert(isequal(sort(window.Changes()), sort({sprintf('lampFunctions_%s.csv', vehicleID), sprintf('labelEdits_%s.mat', vehicleID)})));
marks = window.Marks();
assert(strcmp(marks{3}, 'done'), 'the labels hold what the build read: the build stays current');
meshBeforeCommit = dir(fullfile(demoFiles.Folder, sprintf('vehicleMesh_%s.mat', vehicleID)));
window.Commit();
assert(isempty(window.Changes()));
meshAfterCommit = dir(fullfile(demoFiles.Folder, sprintf('vehicleMesh_%s.mat', vehicleID)));
assert(isequal(meshBeforeCommit.datenum, meshAfterCommit.datenum), ...
    'Commit built the mesh again though nothing it reads had changed (W013)');
assert(strcmp(fileread(fullfile(demoFiles.Folder, sprintf('lampFunctions_%s.csv', vehicleID))), [lampText sprintf('\n')]));
historyText = fileread(fullfile(demoFiles.Folder, sprintf('meshHistory_%s.csv', vehicleID)));
assert(contains(historyText, 'committed'));

%% TEST case: Build runs the script in the working copy, and the build is done again
fprintf(1,'TEST case: Build (about a minute)\n');
pause(1.1);
save(fullfile(workFolder, sprintf('faceFlips_%s.mat', vehicleID)), 'faceFlips');
window.Refresh();
marks = window.Marks();
assert(strcmp(marks{3}, 'outOfDate'));
% (the status names the input that changed; read from the hook, since the
% row may be locked on screen: the Fit's first gate is out of date; Q132 A)
actionTexts = window.ActionTexts();
assert(contains(actionTexts{3}, 'the face flips'), 'the status names the input that changed: %s', actionTexts{3});
meshBefore = dir(fullfile(demoFiles.Folder, sprintf('vehicleMesh_%s.mat', vehicleID)));
window.Build();
marks = window.Marks();
assert(strcmp(marks{3}, 'done'), 'the build did not finish: see %s', fullfile(workFolder, 'buildLog.txt'));
meshAfter = dir(fullfile(demoFiles.Folder, sprintf('vehicleMesh_%s.mat', vehicleID)));
assert(isequal(meshBefore.datenum, meshAfter.datenum));   % (the vehicle's own mesh did not change)
% (the build keeps a record of what it read; the same flips saved again
% later leave it current: W013, D003)
assert(isfile(fullfile(workFolder, 'checks', sprintf('buildInputs_%s.mat', vehicleID))), 'the build wrote its record of inputs');
reSaved = faceFlips;
reSaved.SavedOn = 'later';
pause(1.1);
fcn_INTERNAL_saveFlips(fullfile(workFolder, sprintf('faceFlips_%s.mat', vehicleID)), reSaved);
window.Refresh();
marks = window.Marks();
assert(strcmp(marks{3}, 'done'), 'flips saved again with the same faces: the build stays current');
gateMarks = window.GateMarks();
gate3 = findall(window.Figure, 'Tag', 'mainCheck3');
assert(strcmp(gateMarks{3}, 'done') && contains(gate3.Text, 'Yes (implied)'), 'a current build implies "Does the mesh match specs?"');

%% TEST case: a second call brings the open window forward (hidden: a new one is allowed for tests)
window.Close();
assert(isempty(getappdata(groot, 'CarMesh3D_mainWindow')) || ~isvalid(getappdata(groot, 'CarMesh3D_mainWindow')));

%% TEST case: a copy of a vehicle keeps its working copy beside it, never in CarMesh3D\Working
fprintf(1,'TEST case: a copy''s working copy stays beside the copy\n');
[~, window] = fcn_CarMesh3D_main(demoFiles.Folder, FlagVisible=false);
assert(startsWith(window.WorkingFolder(), fullfile(testRoot, 'vehicle', 'Working')));
window.Close();

%% TEST case: the layout is remembered: the same viewers reopen, in their places, on any vehicle (Q115 (B))
fprintf(1,'TEST case: the remembered layout\n');
layoutFile = fullfile(testRoot, 'layout.mat');
[~, window] = fcn_CarMesh3D_main(demoFiles.Folder, WorkingRoot=workingRoot, LayoutFile=layoutFile, FlagVisible=false);
assert(isempty(window.Children()));   % (no layout yet: nothing reopens)
window.View('Labels');
window.View('Dimensions');
openChildren = window.Children();
assert(numel(openChildren) >= 2);
openChildren(1).Figure.Position = [111 122 800 500];
window.Close();
loadedLayout = load(layoutFile, 'layout');
assert(nnz([loadedLayout.layout.Open]) >= 2 && any(strcmp({loadedLayout.layout.Kind}, 'main')));
[~, window] = fcn_CarMesh3D_main(demoFiles.Folder, WorkingRoot=workingRoot, LayoutFile=layoutFile, FlagVisible=false);
reopened = window.Children();
assert(numel(reopened) >= 2 && all(strcmp({reopened.Kind}, 'viewer')));
assert(any(arrayfun(@(child) isequal(round(child.Figure.Position(1:2)), [111 122]), reopened)));
window.Close();

%% TEST case: a vehicle switch shows a short note that closes itself (Sean 09:05)
fprintf(1,'TEST case: the switch note\n');
[~, window] = fcn_CarMesh3D_main(demoFiles.Folder, WorkingRoot=workingRoot, FlagVisible=false, SwitchNote='');
assert(~isempty(window.Note()) && isvalid(window.Note()), 'a switch with nothing to say about the old vehicle still shows the note (T101)');
window.Close();
[~, window] = fcn_CarMesh3D_main(demoFiles.Folder, WorkingRoot=workingRoot, FlagVisible=false, ...
    SwitchNote='Your changes to the 2015 Test Car were kept for later.');
note = window.Note();
assert(isvalid(note) && strcmp(note.Visible, 'off'));
noteTitle = findall(note, 'Tag', 'mainSwitchTitle');
noteSmall = findall(note, 'Tag', 'mainSwitchSmall');
assert(strcmp(noteTitle.Text, sprintf('Switching to the %s', demoName)));
assert(contains(noteSmall.Text, 'kept for later') && contains(noteSmall.Text, 'working copy'));
pause(2.5);
assert(~isvalid(note), 'the note closes itself');
window.Close();

%% TEST case: choosing another vehicle switches, even when the current folder holds a folder of its ID (T104)
fprintf(1,'TEST case: choose another vehicle\n');
folderBefore = pwd;
decoyFolder = tempname;
mkdir(fullfile(decoyFolder, '2003_Ford_Focus_SVT'));
cleanupDecoy = onCleanup(@() fcn_INTERNAL_leaveDecoy(folderBefore, decoyFolder));
cd(decoyFolder);
[~, window] = fcn_CarMesh3D_main(demoFiles.Folder, WorkingRoot=workingRoot, FlagVisible=false);
window.Figure.Position = [70 90 900 640];
window.PickVehicle({'2003_Ford_Focus_SVT'});
drawnow;
assert(~isvalid(window.Figure), 'the old window closed');
openWindows = findall(groot, 'Type', 'figure', 'Tag', 'mainWindow');
assert(isscalar(openWindows) && contains(openWindows.Name, 'Focus'), 'the main window switched to the Focus');
assert(isequal(openWindows.Position, [70 90 900 640]), 'the new window takes the old one''s place and size (T104)');
pickLogText = fileread(fullfile(tempdir, 'CarMesh3D_pickVehicleLog.txt'));
assert(contains(pickLogText, 'opened 2003_Ford_Focus_SVT'), 'each step is in the log');
openWindows.UserData.Close();
clear cleanupDecoy

%% TEST case: the 3D windows turn together; Unlink lets one turn on its own (plan step 2)
fprintf(1,'TEST case: turning together\n');
[~, window] = fcn_CarMesh3D_main(demoFiles.Folder, WorkingRoot=workingRoot, FlagVisible=false);
window.View('Labels');
window.View('Orientation');
links = window.Links();
assert(numel(links) == 2 && all([links.Linked]), 'two windows, linked');
assert(all(arrayfun(@(one) ~isempty(one.Button) && isvalid(one.Button), links)), 'each has its rail button');
sideOf = @(axesHandle) (axesHandle.CameraPosition - axesHandle.CameraTarget)/norm(axesHandle.CameraPosition - axesHandle.CameraTarget);
view(links(1).Axes, 30, 40);
assert(norm(sideOf(links(1).Axes) - sideOf(links(2).Axes)) < 1e-6, 'the other window turned to the same side');
distanceBefore = norm(links(2).Axes.CameraPosition - links(2).Axes.CameraTarget);
view(links(1).Axes, -60, 15);
assert(abs(norm(links(2).Axes.CameraPosition - links(2).Axes.CameraTarget) - distanceBefore) < 1e-6, 'each keeps its own zoom');
linkButton = links(2).Button;
linkButton.ButtonPushedFcn(linkButton, []);
sideBefore = sideOf(links(2).Axes);
view(links(1).Axes, 100, 5);
assert(norm(sideOf(links(2).Axes) - sideBefore) < 1e-6, 'an unlinked window stays as it is');
linkButton.ButtonPushedFcn(linkButton, []);
assert(norm(sideOf(links(1).Axes) - sideOf(links(2).Axes)) < 1e-6, 'linked again, it comes back in step');
window.Close();

%% TEST case: the rail's close button closes the window
fprintf(1,'TEST case: the rail close\n');
[~, window] = fcn_CarMesh3D_main(demoFiles.Folder, WorkingRoot=workingRoot, FlagVisible=false);
exitButton = findall(window.Figure, 'Tag', 'shellExit');
exitButton.ButtonPushedFcn(exitButton, []);
assert(~isvalid(window.Figure));

%% TEST case: the window always closes, even when its own close fails (a code change while it was open)
fprintf(1,'TEST case: the window always closes\n');
[~, window] = fcn_CarMesh3D_main(demoFiles.Folder, WorkingRoot=workingRoot, FlagVisible=false);
brokenHooks = window.Figure.UserData;
brokenHooks.Close = @() error('CarMesh3D:test', 'a close that fails');
window.Figure.UserData = brokenHooks;
close(window.Figure);
assert(~isvalid(window.Figure), 'the window is deleted when its own close fails');
assert(~isappdata(groot, 'CarMesh3D_mainWindow') || ~isvalid(getappdata(groot, 'CarMesh3D_mainWindow')));

%% TEST case: the window is listed as open while open; a crash left behind is reported and cleared (W018, D006)
fprintf(1,'TEST case: open windows listed; a crash reported\n');
openFolder = fullfile(testRoot, 'openWindows');
mkdir(openFolder);
% (a file as a crashed MATLAB leaves it: a process ID no process has)
crashFile = fullfile(openFolder, 'fcnCarMesh3DpaintLabels_4294967_20261210_120000000.txt');
fid = fopen(crashFile, 'w');
fprintf(fid, 'Window: fcn_CarMesh3D_paintLabels\nVehicle: x\nMATLAB process ID: 4294967\nMATLAB started: 2026-12-10 11:00:00\nOpened: 2026-12-10 12:00:00\n');
fclose(fid);
[~, window] = fcn_CarMesh3D_main(demoFiles.Folder, WorkingRoot=workingRoot, FlagVisible=false, OpenWindowsFolder=openFolder);
assert(~isfile(crashFile), 'the crash''s file is cleared');
hint = findall(window.Figure, 'Tag', 'mainHint');
assert(contains(hint.Text, 'did not close normally') && contains(hint.Text, 'paintLabels') && contains(hint.Text, '2026-12-10 12:00:00'), ...
    'the hint reports the crash: %s', hint.Text);
openNow = fcn_CarMesh3D_trackOpenWindows('list', Folder=openFolder);
assert(numel(openNow) == 1 && strcmp(openNow.Window, 'fcn_CarMesh3D_main') && openNow.FlagAlive, 'the main window is listed as open');
window.Close();
assert(isempty(fcn_CarMesh3D_trackOpenWindows('list', Folder=openFolder)), 'closing removes it');
% (a hidden window with no folder given, as every other test here, lists nothing)
defaultFolder = fullfile(fileparts(fileparts(which('fcn_CarMesh3D_trackOpenWindows'))), 'Working', 'openWindows');
numBefore = numel(dir(fullfile(defaultFolder, '*.txt')));
[~, window] = fcn_CarMesh3D_main(demoFiles.Folder, WorkingRoot=workingRoot, FlagVisible=false);
assert(numel(dir(fullfile(defaultFolder, '*.txt'))) == numBefore, 'a hidden window is not listed');
window.Close();

%% TEST case: no window was ever shown (the 08:21 leak: a hidden test showed windows on the screen)
fprintf(1,'TEST case: no window shown\n');
shownFigures = findall(groot, 'Type', 'figure', 'Visible', 'on');
assert(isempty(shownFigures), 'a hidden test left a window shown: %s', strjoin(string(get(shownFigures, 'Name')), ', '));

%% Clean up
rmdir(testRoot, 's');

%% Fail conditions
if 1==0
    %% Not a vehicle
    fcn_CarMesh3D_main(3);
end

%% Functions follow
function fcn_INTERNAL_saveFlips(fileName, faceFlips) %#ok<INUSD>
% (face flips saved as Turn Faces Outward saves them: one variable, faceFlips)
save(fileName, 'faceFlips');
end

function fileBytes = fcn_INTERNAL_bytes(fileName)
% (a file's bytes, to tell whether two files hold the same)
fid = fopen(fileName, 'r');
fileBytes = fread(fid, Inf, '*uint8');
fclose(fid);
end

function fcn_INTERNAL_leaveDecoy(folderBefore, decoyFolder)
% (back to the folder the test started in; the decoy folder removed)
cd(folderBefore);
if isfolder(decoyFolder)
    rmdir(decoyFolder, 's');
end
end
