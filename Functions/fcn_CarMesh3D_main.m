function [viewState, window] = fcn_CarMesh3D_main(vehicleInput, options)
% fcn_CarMesh3D_main
% The main window of CarMesh3D: one window that takes a vehicle from its
% download to a reviewed, finished mesh. It lists the steps in order, opens
% each step's window, and shows which steps are done, out of date, or not
% done, so the process lives in the window and not in the user's memory.
% (Design: Documents/Documentation_CarMesh3D_GUIdesign_main.md.)
%
% THE WORKING MODEL. Opening a vehicle makes a working copy of its folder
% in CarMesh3D\Working\<ID>\ (never committed to git). Every window opened
% from here reads and saves there, and the build runs there, so the
% vehicle's own folder does not change until Commit. Discard throws the
% working copy away. An unfinished working copy is offered for resuming
% the next time the window opens.
%
% THE ROWS: do this, then check (Q116 (B), the chart of Sean 2026-11-27
% 21:27). Each row is a command, and a gate: a question with an automatic
% check and, where built, the person's answer (asked in the V&V window and
% kept with a fingerprint, so it goes out of date when its data changes).
% A Yes unlocks the next row; a No sends the user to the fix.
%       Choose a vehicle          Are lamps and glass labeled?  (No: Mark lamps and glass)
%       Turn faces outward        Do all faces point out?
%       Build the mesh            Does the mesh match specs?
%       Name each lamp            Does every lamp have a kind?
%       Wire the lamps            Is every lamp wired?
%       Review all gates          Do you sign it off?
%       Save to the library       (Commit)
% Built so far (one transition at a time): the first gate, with its
% question (fcn_CarMesh3D_assess_lampsAndGlass); "Turn faces outward"
% waits for it. The other gates show their automatic checks. Viewers (the
% View button) open at any time, any number.
%
% Only one editing window (painter, face directions, lamp functions) is
% open at a time; opening one closes the V&V window. Viewers may be open
% in any number.
%
% THE LAYOUT IS REMEMBERED on this computer (Q115 (B), Sean 2026-11-27):
% on closing, where the main window and each window it opened sit on the
% screen (as fractions of the screen, so it scales), and which viewers were
% open. On opening, on any vehicle, the main window goes back to its place
% and the same viewers reopen in theirs; only the vehicle changes. Editors
% and V&V open only when asked, in the place their kind had last.
%
% FORMAT:
%
%       [viewState, window] = fcn_CarMesh3D_main((vehicleInput),...
%           (Resume=flag), (WorkingRoot=folder), (FlagWait=flag),...
%           (FlagVisible=flag), (OpenWindowsFolder=folder), (FigNum=figNum))
%
% INPUTS:
%
%      vehicleInput: (optional) a vehicle ID ('2009_Honda_Fit_Sport') or a
%      vehicle's folder; or a view state (the first output of an earlier
%      call, or the .mat file it was saved in). Default: the repo's demo
%      vehicle, or the last vehicle used here if the Settings say so.
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Resume: true resumes an unfinished working copy of the vehicle
%      without asking; false sets it aside (its folder renamed
%      <ID>_setAside_<time>, untouched inside) and starts a new one. []
%      (default) asks, when the window is visible (else resumes).
%
%      WorkingRoot: the folder for working copies and saved views.
%      Default: CarMesh3D\Working (tests: a temporary folder).
%
%      Vehicle: the vehicle, by name (same as vehicleInput).
%
%      LayoutFile: where the remembered layout is kept (tests). Default
%      '': this computer's MATLAB preference (CarMesh3D, MainLayout) when
%      the window is visible; none when hidden.
%
%      FlagWait: wait until the window is closed, then return. Default
%      false.
%
%      FlagVisible: false builds the window, and the windows it opens,
%      hidden (tests). Default true.
%
%      OpenWindowsFolder: where open windows are listed
%      (fcn_CarMesh3D_trackOpenWindows). Default '': CarMesh3D\Working\
%      openWindows, used when the window is visible. On opening, a file
%      there left by a MATLAB that stopped (a crash) is reported in the
%      hint line and removed. Tests give a temporary folder, which is then
%      used though the window is hidden.
%
%      FigNum: not used (a window); -1 for fast mode.
%
%      For programmers only: while a main window is open, the other
%      windows are meant to be opened from it. (Their check is skipped for
%      hidden windows, and when the environment variable
%      MATLABFLAG_CARMESH3D_FLAG_ALLOW_STANDALONE is 1; step 2 of the
%      design's plan.)
%
% OUTPUTS:
%
%      viewState: (with FlagWait=true; else [], and window.SaveView()
%      gives it) the window's state when it closed: Vehicle (ID),
%      WorkingFolder, Settings, Windows (each open window's function and
%      position as fractions of the screen), SavedOn. Also saved in
%      <WorkingRoot>\views\mainView_<ID>_<yyyy_MM_dd_HHmmss>.mat.
%
%      window: a structure of functions for scripts and tests: Figure;
%      State, Press, Key, CheckLayout (fcn_CarMesh3D_guiDriver); Marks()
%      (each row's gate: 'done', 'outOfDate', 'notDone', 'failed',
%      'cannotStart' or ''); Step(row) (a row's command, as its button);
%      Check(row) (its gate's question); Fix(row) (its If-No button);
%      View(name) (a viewer: 'Labels', 'Dimensions' ...); Build();
%      Commit(); Discard(); Changes() (the working copy's files that
%      differ from the vehicle's); Children() (the open windows: Kind,
%      Figure); WorkingFolder(); VehicleFolder(); Refresh(); Close().
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_findVehicleFiles,
%      fcn_CarMesh3D_demoVehicle, fcn_CarMesh3D_importReport,
%      fcn_CarMesh3D_browseLibrary, fcn_CarMesh3D_paintLabels,
%      fcn_CarMesh3D_fixFaceDirections, fcn_CarMesh3D_editLampFunctions,
%      fcn_CarMesh3D_lampFunctions,
%      fcn_CarMesh3D_viewLabels, fcn_CarMesh3D_viewDimensions,
%      fcn_CarMesh3D_viewOrientation, fcn_CarMesh3D_viewDetailLevels,
%      fcn_CarMesh3D_viewOutline, fcn_CarMesh3D_reviewVehicle,
%      fcn_CarMesh3D_meshHistory, fcn_CarMesh3D_loadingWindow,
%      fcn_CarMesh3D_addTitleBar, fcn_CarMesh3D_makePanelMenu,
%      fcn_CarMesh3D_guiDriver
%
% EXAMPLES:
%
%       fcn_CarMesh3D_main;                           % the default vehicle
%       fcn_CarMesh3D_main('2017_Mazda_CX3_Sport');   % a vehicle by ID
%       viewState = fcn_CarMesh3D_main('2009_Honda_Fit_Sport', FlagWait=true);
%       fcn_CarMesh3D_main(viewState);                % the same again
%
%       See the script: script_test_fcn_CarMesh3D_main.m for a full test
%       suite.
%
% This function was written on 2026_11_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_11_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_main
%   % * First write (step 1 of the design's plan): the steps and their
%   %   % marks, the working model (resume, set aside, Commit, Discard),
%   %   % one editor at a time, any number of viewers, the saved view
%   % * A copy of a vehicle (a demo copy) keeps its working copies beside
%   %   % it, not in CarMesh3D\Working (Sean, 17:33: test on a temporary
%   %   % copy until the window is confirmed)
%   % * The layout remembered on this computer (Q115 (B)): the main
%   %   % window's place, each window's place by kind, and the viewers
%   %   % that were open, reopened on any vehicle; LayoutFile for tests
%   % * The window always closes: its close is a line of text that falls
%   %   % back to deleting the window when its own close fails (a code
%   %   % change while the window was open left it unclosable, 11-28)
%   % * The rows as commands and gates (Q116 (B), Sean's chart of 21:27):
%   %   % the first gate built, "Are lamps and glass labeled?" (automatic
%   %   % check and the person's answer); its fix, "Mark lamps and glass";
%   %   % viewers moved to a View button; titles from the title bar
%   %   % ("CarMesh3D"; each window by its row); the dead "Turn all views
%   %   % together" line removed until its switch exists (T99)
%   % * The browser lands on this window's vehicle; closing it with
%   %   % nothing ticked keeps the vehicle (T99, Sean 19:31)
%   % * A working copy with no changes is made fresh on opening, with
%   %   % no question (Claude, before Sean's first look)

% 2026_11_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_main
%   % * The shared window frame (fcn_CarMesh3D_windowShell): side rail with Working copy,
%   %   % Viewers, Window layout, Settings (the shared settings panel) and Help; the
%   %   % ladder (gates between the buttons, two marks per row, status beside); the
%   %   % progress bar under the title (layout D); the switch note; Arrange windows;
%   %   % Caller='main' for every child; quiet builds (Sean 08:42 to 09:46)

% 2026_11_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_main
%   % * T101 fixes: the switch note on every switch; the next gate in red;
%   %   % a line saying what a closed gate window's answer did

% 2026_12_08 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_CarMesh3D_main
%   % * A green check means only a gate answered Yes (W002; T110, Sean
%   %   % 2026-11-30 08:20; Q123 A, the recommended option, taken while Sean
%   %   % was away): a row's action mark for "done" is a gray dot, since it
%   %   % only says the step's file is saved, not that its gate passed
%   % * The Help page names both kinds of mark (its list was older than
%   %   % the marks: it still showed a warning sign for "out of date")

% 2026_12_10 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_CarMesh3D_main
%   % * BUG fixed: Commit rebuilt the mesh when nothing had changed (W013,
%   %   % Sean 2026-12-10 12:49). The build and the review were judged by
%   %   % file times, and an editor's Save with no change, a copy or a git
%   %   % pull changes those. Now each build writes
%   %   % checks\buildInputs_<ID>.mat, a fingerprint of each input, and the
%   %   % build is out of date only when an input's fingerprint differs
%   %   % (D003, Q126 A); the review stays current while its answers'
%   %   % fingerprints match the mesh
%   % * The gates with no check yet pass when the step above them is done,
%   %   % "Yes (implied)" (W014, D004, Q127 A)
%   % * Hook ActionTexts: each row's status, also while a locked row
%   %   % shows "Opens once ..." instead (for tests; Q132 A)
%   % * Open windows listed in Working\openWindows (W018, D006, Q134 A);
%   %   % option OpenWindowsFolder; on opening, windows left listed by a
%   %   % MATLAB that stopped (a crash) are reported in the hint line
%
% 2026_12_11 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_CarMesh3D_main
%   % * "Wire the lamps" judged by what the files hold, not their times
%   %   % (W022, D003): out of date only when the labels give a lamp unit
%   %   % the lamp-functions file does not name, or the file names one the
%   %   % labels no longer give; the status names them. Before, any label
%   %   % save after the lamp functions' save marked it out of date (the
%   %   % Fit: lamp functions 16:48:45, labels 16:48:53, nothing changed)

% TO-DO:
%
% 2026_11_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_main
%   % * Step 2 of the plan: the children told of saves (viewers redraw),
%   %   % views turning together with per-window Unlink, children blocked
%   %   % on their own
%   % * "New from a download" in step 0

arguments
    vehicleInput = []
    options.Vehicle = []
    options.Resume = []
    options.WorkingRoot = ''
    options.FlagWait = false
    options.FlagVisible = true
    options.LayoutFile = ''
    options.SwitchNote = []     % Set when the vehicle was switched from another main window: the note's small print
    options.OpenWindowsFolder = ''  % Where open windows are listed; '' for Working\openWindows (when visible)
    options.FigNum = []
end

%% Debugging and Input checks
flag_max_speed = 0;
if isequal(options.FigNum,-1)
    flag_check_inputs = 0;
    flag_max_speed = 1;
else
    flag_check_inputs = 1;
    MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS = getenv("MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS");
    if ~isempty(MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS)
        flag_check_inputs = str2double(MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS);
    end
end
if ~isempty(options.Vehicle)
    vehicleInput = options.Vehicle;
end
if 0==flag_max_speed && flag_check_inputs
    if ~(isempty(vehicleInput) || ischar(vehicleInput) || isstring(vehicleInput) || isstruct(vehicleInput))
        error('CarMesh3D:badInput', 'vehicleInput must be a vehicle ID, a vehicle''s folder, a view state, or a view-state file');
    end
end

%% Main code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   __  __       _
%  |  \/  |     (_)
%  | \  / | __ _ _ _ __
%  | |\/| |/ _` | | '_ \
%  | |  | | (_| | | | | |
%  |_|  |_|\__,_|_|_| |_|
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%% A second main window: bring the open one forward instead
openMain = getappdata(groot, 'CarMesh3D_mainWindow');
if ~isempty(openMain) && isvalid(openMain) && options.FlagVisible
    figure(openMain);
    viewState = [];
    window = openMain.UserData;
    return;
end

%%%% The folders
functionsFolder = fileparts(mfilename('fullpath'));
rootFolder = fileparts(functionsFolder);
workingRoot = char(options.WorkingRoot);
if isempty(workingRoot)
    workingRoot = fullfile(rootFolder, 'Working');
end
if ~isfolder(workingRoot)
    mkdir(workingRoot);
end

%%%% Which vehicle (a view state names one)
viewIn = [];
if (ischar(vehicleInput) || isstring(vehicleInput)) && endsWith(char(vehicleInput), '.mat') && isfile(char(vehicleInput))
    loadedView = load(char(vehicleInput), 'viewState');
    vehicleInput = loadedView.viewState;
end
if isstruct(vehicleInput)
    viewIn = vehicleInput; %#ok<NASGU> (step 2: windows restored from a view state)
    vehicleInput = viewIn.Vehicle;
end
if isempty(vehicleInput)
    vehicleInput = fcn_CarMesh3D_demoVehicle(FlagUsePreference=false, FigNum=-1);
    try
        if ispref('CarMesh3D', 'MainStartWith') && strcmp(getpref('CarMesh3D', 'MainStartWith'), 'last') ...
                && ispref('CarMesh3D', 'MainLastVehicle')
            vehicleInput = getpref('CarMesh3D', 'MainLastVehicle');
        end
    catch
    end
end
vehicleFiles = fcn_CarMesh3D_findVehicleFiles(char(vehicleInput), FigNum=-1);
if ~vehicleFiles.Found
    error('CarMesh3D:noVehicle', 'No folder was found for the vehicle %s.', char(vehicleInput));
end
vehicleID = vehicleFiles.ID;
% (a copy of a vehicle, such as a demo copy: its working copies are kept
% beside it, never in CarMesh3D\Working, so a copy's work can never be
% resumed, or committed, as the real vehicle's; Sean 2026-11-27 17:33)
if isempty(char(options.WorkingRoot))
    try
        libraryFiles = fcn_CarMesh3D_findVehicleFiles(vehicleID, FigNum=-1);
        if ~strcmpi(libraryFiles.Folder, vehicleFiles.Folder)
            workingRoot = fullfile(fileparts(vehicleFiles.Folder), 'Working');
        end
    catch
        workingRoot = fullfile(fileparts(vehicleFiles.Folder), 'Working');
    end
end

loading = fcn_CarMesh3D_loadingWindow('Opening the main window', Vehicle=vehicleID, FlagVisible=options.FlagVisible);
loadingCleanup = onCleanup(@() loading.Close()); %#ok<NASGU>

%%%% The working copy (resume, set aside, or a new one)
workFolder = fullfile(workingRoot, vehicleID);
flagResumed = false;
if isfolder(workFolder) && isempty(fcn_INTERNAL_changedFiles(workFolder, vehicleFiles.Folder))
    % (a working copy with no changes: made fresh, nothing to ask; it
    % holds nothing the vehicle's folder does not, so it is deleted)
    rmdir(workFolder, 's');
end
if isfolder(workFolder)
    resumeChoice = options.Resume;
    if isempty(resumeChoice)
        resumeChoice = true;
        if options.FlagVisible
            loading.Close();
            askFigure = fcn_INTERNAL_askFigure();
            choice = uiconfirm(askFigure, sprintf(['%s has an unfinished working copy (changes not ' ...
                'committed). Resume it, or set it aside and start a new one from the vehicle''s committed files? ' ...
                '(A set-aside copy is kept, and listed as unfinished work.)'], vehicleFiles.Name), 'Unfinished work', ...
                'Options', {'Resume', 'Set aside and start new'}, 'DefaultOption', 1);
            delete(askFigure);
            resumeChoice = strcmp(choice, 'Resume');
        end
    end
    if resumeChoice
        flagResumed = true;
    else
        fcn_INTERNAL_setAside(workFolder);
    end
end
if ~isfolder(workFolder)
    fcn_INTERNAL_makeWorkingCopy(vehicleFiles.Folder, workFolder);
end
workFiles = fcn_CarMesh3D_findVehicleFiles(workFolder, FigNum=-1);
if options.FlagVisible   % (tests never change a shared preference)
    try
        setpref('CarMesh3D', 'MainLastVehicle', vehicleID);
    catch
    end
end

%%%% State
children = struct('Kind', {}, 'Name', {}, 'Figure', {});   % (the windows opened from here)
editorKinds = {'painter', 'faces', 'lampFunctions'};
% The rows: a command (left), its gate's question (right), and what to do
% if the answer is No (Q116 (B), the chart of Sean 2026-11-27 21:27)
rowActions = {'Choose a vehicle', 'Turn faces outward', 'Build the mesh', 'Name each lamp', ...
    'Wire the lamps', 'Review all gates', 'Save to the library'};
% (each command's tooltip: its description, then the function it calls,
% for debugging; Sean 21:37 and 21:40)
rowActionHelp = {'In the browser. (fcn_CarMesh3D_browseLibrary)', ...
    'Flip inside-out faces. (fcn_CarMesh3D_fixFaceDirections)', ...
    'Run its script, in the working copy. (script_CarMesh3D_vehicle_<ID>)', ...
    'Headlamp, turn signal, marker ... (fcn_CarMesh3D_paintLabels)', ...
    'To their signals, each with a source. (fcn_CarMesh3D_editLampFunctions)', ...
    'The V&V summary of every gate. (fcn_CarMesh3D_reviewVehicle)', ...
    'Commit the vehicle: the working copy into its own folder. (fcn_CarMesh3D_main, Commit)'};
rowQuestionHelp = {'Validate import. (fcn_CarMesh3D_importReport, fcn_CarMesh3D_assess_lampsAndGlass)', ...
    'No red faces left. (fcn_CarMesh3D_assess_faceDirections)', 'Dimension checks pass. (the build''s checks: to build)', ...
    'FMVSS 108 set present. (lamp kinds: to build)', 'Each with a source. (fcn_CarMesh3D_lampSources: to build)', ...
    'Every gate answered Yes. (fcn_CarMesh3D_reviewVehicle)', ''};
rowQuestions = {'Are lamps and glass labeled?', 'Do all faces point out?', 'Does the mesh match specs?', ...
    'Does every lamp have a kind?', 'Is every lamp wired?', 'Do you sign it off?', ''};
rowFix = {'Mark lamps and glass', 'Turn faces outward', '', '', '', '', ''};
checkNames = {'Labels', 'Dimensions', 'Orientation', 'Detail levels', 'Outline'};
marks = repmat({''}, 1, 10);      % (the checks behind the gates, one per old step)
rowMarks = repmat({''}, 1, 7);    % (each row's gate: 'done', 'outOfDate', 'notDone', 'failed', 'cannotStart')
gateOne = struct('Auto', false, 'Human', '', 'Mark', '', 'Text', '');
gateTwo = struct('Auto', false, 'Human', '', 'Mark', '', 'Text', '', 'Who', '');
checkTwoKey = [];
checkTwoResult = [];
actionMarks = repmat({''}, 1, 7);  % (each row's action: done, out of date, not done)
actionTexts = repmat({''}, 1, 7);  % (each row's status, also while the row is locked and shows "Opens once ...")
gateMarks = repmat({''}, 1, 7);    % (each row's gate: '' while its check is not built)
lastNote = [];
flagClosingChildren = false;   % (closing its children itself: their close notes wait)
linkEntries = struct('Figure', {}, 'Axes', {}, 'Linked', {}, 'Button', {});   % (the windows that turn together)
flagLinkBusy = false;
linkableNames = {'Labels', 'Orientation', 'Turn Faces Outward', 'Name Each Lamp', 'Mark Lamps and Glass'};   % (the windows with one 3D view; not Outline, a top view, nor Dimensions or Detail levels, with many fixed views)

%%%% The window: the side rail (Working copy, Viewers, Window layout,
%%%% Settings, Help), the title "CarMesh3D — vehicle", a status line, the
%%%% ladder of rows, a hint line (style C1, Sean 2026-11-28 09:07 to 09:20)
% (first, windows left listed as open by a MATLAB that has since stopped: a
% crash, reported in the hint line below; W018, D006)
openWindowsFolder = char(options.OpenWindowsFolder);
flagTrackWindows = options.FlagVisible || ~isempty(openWindowsFolder);
crashedWindows = [];
if flagTrackWindows
    try
        crashedWindows = fcn_CarMesh3D_trackOpenWindows('clearCrashed', Folder=openWindowsFolder, FigNum=-1);
    catch
    end
end
shell = fcn_CarMesh3D_windowShell('fcn_CarMesh3D_main', Role='main', Vehicle=vehicleFiles.Name, ...
    Position=[60 80 980 700], FlagVisible=options.FlagVisible, FlagTrack=flagTrackWindows, ...
    OpenWindowsFolder=openWindowsFolder, Exit=@() closeWindow(), Tag='mainWindow', FigNum=-1);
figureHandle = shell.Figure;
setappdata(groot, 'CarMesh3D_mainWindow', figureHandle);
workPanel = shell.AddPanel('Working copy', char(8644), 'Working copy: what changed, Commit, Discard');
viewersPanel = shell.AddPanel('Viewers', char(9678), 'Open a viewer of the working copy (any number at once)');
layoutPanel = shell.AddPanel('Window layout', char(8862), 'Arrange the windows; save the view');
settingsPanel = shell.AddPanel('Settings', char(9881), 'Settings: this window''s, and those every window shares');
helpPanel = shell.AddPanel('Help: the process', '?', 'Help: the process, step by step');
railButtons = shell.RailButtons();
railButtons(1).Tag = 'mainMenu';   % (the rail's first icon: the old ☰ Menu's tag, kept for tests)

rootGrid = uigridlayout(shell.Content, [4 1], 'RowHeight', {10, 22, '1x', 22}, 'Padding', [12 2 12 4], 'RowSpacing', 4, ...
    'BackgroundColor', [1 1 1]);
% The progress bar under the title: one segment per gate, and what is next
% (layout D, Sean 2026-11-28 09:45)
progressGrid = uigridlayout(rootGrid, [1 6], 'ColumnWidth', repmat({'1x'}, 1, 6), 'Padding', [0 0 0 0], ...
    'ColumnSpacing', 3, 'BackgroundColor', [1 1 1]);
progressSegments = gobjects(1, 6);
for ith_segment = 1:6
    progressSegments(ith_segment) = uipanel(progressGrid, 'BorderType', 'none', 'BackgroundColor', [0.85 0.85 0.85], ...
        'Tag', sprintf('mainProgress%d', ith_segment), 'Tooltip', rowQuestions{ith_segment});
end
progressLine = uigridlayout(rootGrid, [1 2], 'ColumnWidth', {'1x', 'fit'}, 'Padding', [0 0 0 0], 'BackgroundColor', [1 1 1]);
progressLabel = uilabel(progressLine, 'Text', '', 'Interpreter', 'html', 'FontSize', 12, 'FontColor', [0.35 0.35 0.35], ...
    'Tag', 'mainProgressText');
statusLabel = uilabel(progressLine, 'Text', '', 'Interpreter', 'html', 'FontSize', 12, 'Tag', 'mainStatus', ...
    'HorizontalAlignment', 'right', 'Tooltip', 'The working copy: open its panel (the first icon on the rail) to Commit or Discard');
stepsPanel = uipanel(rootGrid, 'BorderType', 'none', 'BackgroundColor', 'w');
hintLabel = uilabel(rootGrid, 'Text', '', 'Interpreter', 'html', 'FontColor', [0.35 0.35 0.35], 'Tag', 'mainHint');

% The ladder (Sean 09:05: the gates between the buttons; the status beside
% each button): an action row, then its gate on the line below it, then the
% next action. Columns: the mark, the button, its status, and (gates) the fix
numLadderRows = 13;
stepsGrid = uigridlayout(stepsPanel, [numLadderRows 4], 'RowHeight', repmat({34}, 1, numLadderRows), ...
    'ColumnWidth', {28, 300, '1x', 170}, 'Padding', [4 6 4 6], 'RowSpacing', 2, 'ColumnSpacing', 8, ...
    'Scrollable', 'on', 'BackgroundColor', 'w');
markLabels = gobjects(1, 7);
stepButtons = gobjects(1, 7);
stepStatus = gobjects(1, 7);
gateLines = gobjects(1, 6);
checkButtons = gobjects(1, 6);
gateStatus = gobjects(1, 6);
fixButtons = gobjects(1, 6);
for ith_step = 1:7
    ladderRow = 2*ith_step - 1;
    markLabels(ith_step) = uilabel(stepsGrid, 'Text', '', 'FontSize', 18, 'HorizontalAlignment', 'center', ...
        'Tag', sprintf('mainMark%d', ith_step));
    markLabels(ith_step).Layout.Row = ladderRow;
    markLabels(ith_step).Layout.Column = 1;
    stepButtons(ith_step) = uibutton(stepsGrid, 'Text', rowActions{ith_step}, 'FontWeight', 'bold', 'FontSize', 13, ...
        'HorizontalAlignment', 'left', 'Tag', sprintf('mainStep%d', ith_step), 'Tooltip', rowActionHelp{ith_step}, ...
        'ButtonPushedFcn', @(~,~) openStep(ith_step));
    stepButtons(ith_step).Layout.Row = ladderRow;
    stepButtons(ith_step).Layout.Column = 2;
    stepStatus(ith_step) = uilabel(stepsGrid, 'Text', '', 'Interpreter', 'html', 'WordWrap', 'on', 'FontSize', 12, ...
        'Tag', sprintf('mainStatus%d', ith_step));
    stepStatus(ith_step).Layout.Row = ladderRow;
    stepStatus(ith_step).Layout.Column = [3 4];
    if ith_step == 7
        break;
    end
    % (the gate under this row: a line down the left, then its question)
    gateLines(ith_step) = uilabel(stepsGrid, 'Text', char(9474), 'FontSize', 20, 'HorizontalAlignment', 'center', ...
        'FontColor', [0.6 0.6 0.6]);
    gateLines(ith_step).Layout.Row = ladderRow + 1;
    gateLines(ith_step).Layout.Column = 1;
    checkButtons(ith_step) = uibutton(stepsGrid, 'Text', rowQuestions{ith_step}, 'HorizontalAlignment', 'left', ...
        'FontSize', 12, 'Tag', sprintf('mainCheck%d', ith_step), 'ButtonPushedFcn', @(~,~) checkGate(ith_step), ...
        'Tooltip', sprintf('Check: %s %s', rowQuestions{ith_step}, rowQuestionHelp{ith_step}));
    checkButtons(ith_step).Layout.Row = ladderRow + 1;
    checkButtons(ith_step).Layout.Column = 2;
    gateStatus(ith_step) = uilabel(stepsGrid, 'Text', '', 'Interpreter', 'html', 'WordWrap', 'on', 'FontSize', 11, ...
        'FontColor', [0.35 0.35 0.35], 'Tag', sprintf('mainGateStatus%d', ith_step));
    gateStatus(ith_step).Layout.Row = ladderRow + 1;
    gateStatus(ith_step).Layout.Column = 3;
    if isempty(rowFix{ith_step})
        fixButtons(ith_step) = uilabel(stepsGrid, 'Text', '');
    else
        fixButtons(ith_step) = uibutton(stepsGrid, 'Text', rowFix{ith_step}, 'Tag', sprintf('mainFix%d', ith_step), ...
            'ButtonPushedFcn', @(~,~) fixGate(ith_step), ...
            'Tooltip', 'Mark the lamps and the glass apart from the body, then check again. (fcn_CarMesh3D_paintLabels)');
    end
    fixButtons(ith_step).Layout.Row = ladderRow + 1;
    fixButtons(ith_step).Layout.Column = 4;
end

% Working copy
workGrid = uigridlayout(workPanel, [6 2], 'RowHeight', {40, 30, 30, 22, '1x', 50}, 'ColumnWidth', {'1x', '1x'}, ...
    'Padding', [8 8 8 8], 'RowSpacing', 6, 'BackgroundColor', [1 1 1]);
workSummary = uilabel(workGrid, 'Text', '', 'Interpreter', 'html', 'WordWrap', 'on', 'Tag', 'mainWorkSummary');
workSummary.Layout.Column = [1 2];
commitButton = uibutton(workGrid, 'Text', 'Commit', 'FontWeight', 'bold', 'BackgroundColor', [0.85 0.95 0.85], 'Tag', 'mainCommit', ...
    'ButtonPushedFcn', @(~,~) commitWork(true), 'Tooltip', 'Put the working copy into the vehicle''s own folder (Save to the library).');
commitButton.Layout.Row = 2;
discardButton = uibutton(workGrid, 'Text', 'Discard', 'Tag', 'mainDiscard', 'ButtonPushedFcn', @(~,~) discardWork(true), ...
    'Tooltip', 'Throw the working copy away and start again from the vehicle''s committed files (asks first).');
discardButton.Layout.Row = 2;
changedHeading = uilabel(workGrid, 'Text', 'Files changed:', 'FontWeight', 'bold');
changedHeading.Layout.Row = 4;
workList = uitextarea(workGrid, 'Editable', 'off', 'Value', {''}, 'FontSize', 11, 'Tag', 'mainWorkList');
workList.Layout.Row = 5;
workList.Layout.Column = [1 2];
workLabel = uilabel(workGrid, 'Text', '', 'WordWrap', 'on', 'FontSize', 10, 'FontColor', [0.4 0.4 0.4], 'Tag', 'mainWorking');
workLabel.Layout.Row = 6;
workLabel.Layout.Column = [1 2];

% Viewers (any number, at any step; looking finishes nothing, so they are
% not a row)
viewersGrid = uigridlayout(viewersPanel, [numel(checkNames) + 1, 1], 'RowHeight', [{36}, repmat({30}, 1, numel(checkNames))], ...
    'Padding', [8 8 8 8], 'RowSpacing', 6, 'BackgroundColor', [1 1 1]);
uilabel(viewersGrid, 'Text', 'Each press opens a new viewer of the working copy.', 'WordWrap', 'on', 'FontColor', [0.35 0.35 0.35], ...
    'Tag', 'mainView');
for ith_view = 1:numel(checkNames)
    uibutton(viewersGrid, 'Text', checkNames{ith_view}, 'HorizontalAlignment', 'left', ...
        'Tag', ['mainView_' strrep(checkNames{ith_view}, ' ', '')], 'UserData', checkNames{ith_view}, ...
        'ButtonPushedFcn', @(source,~) openViewer(source.UserData));
end

% Window layout (Sean 08:09: every arrangement offered, each user picks)
layoutNames = fcn_INTERNAL_layoutNames();
layoutGrid = uigridlayout(layoutPanel, [5 1], 'RowHeight', {22, 30, 34, 20, 34}, 'Padding', [8 8 8 8], ...
    'RowSpacing', 6, 'BackgroundColor', [1 1 1]);
uilabel(layoutGrid, 'Text', 'Arrange the open windows:', 'FontWeight', 'bold');
layoutDropdown = uidropdown(layoutGrid, 'Items', layoutNames, 'Value', fcn_INTERNAL_layoutChoice(layoutNames, options.FlagVisible), ...
    'Tag', 'mainLayoutChoice', 'ValueChangedFcn', @(source,~) setLayoutChoice(source.Value));
uibutton(layoutGrid, 'Text', 'Arrange windows', 'Tag', 'mainArrange', 'ButtonPushedFcn', @(~,~) arrangeWindows(layoutDropdown.Value), ...
    'Tooltip', 'Move the main window and the windows it opened into the chosen arrangement.');
uilabel(layoutGrid, 'Text', '');
uibutton(layoutGrid, 'Text', 'Save view', 'Tag', 'mainSaveView', 'ButtonPushedFcn', @(~,~) saveView(), ...
    'Tooltip', 'Save the open windows'' places and the settings, to open the same view later.');

% Settings: this window's own, then the panel every window shares (Sean
% 08:42: the same settings panel as the other GUIs)
settingsOuter = uigridlayout(settingsPanel, [2 1], 'RowHeight', {96, 1300}, 'Padding', [0 0 0 0], 'RowSpacing', 6, ...
    'Scrollable', 'on', 'BackgroundColor', [1 1 1]);
mainSettingsGrid = uigridlayout(settingsOuter, [3 1], 'RowHeight', {22, 26, '1x'}, 'Padding', [8 8 8 4], ...
    'RowSpacing', 4, 'BackgroundColor', [0.96 0.96 0.96]);
uilabel(mainSettingsGrid, 'Text', 'This window: start with which vehicle?', 'FontWeight', 'bold');
startGroup = uibuttongroup(mainSettingsGrid, 'BorderType', 'none', 'Tag', 'mainStartWith', 'BackgroundColor', [0.96 0.96 0.96], ...
    'SelectionChangedFcn', @(source, ~) setStartWith(source.SelectedObject.UserData));
uiradiobutton(startGroup, 'Text', 'The default', 'UserData', 'default', 'Position', [4 2 110 20], 'Tag', 'mainStartWith_default');
uiradiobutton(startGroup, 'Text', 'The last used', 'UserData', 'last', 'Position', [120 2 120 20], 'Tag', 'mainStartWith_last');
uilabel(mainSettingsGrid, 'Text', sprintf('Working copies and saved views: %s', workingRoot), 'WordWrap', 'on', 'FontSize', 10);
fcn_INTERNAL_selectStartWith(startGroup);
sharedSettingsPanel = uipanel(settingsOuter, 'BorderType', 'none', 'Tag', 'mainSharedSettings');
fcn_CarMesh3D_makeSettingsPanel(sharedSettingsPanel, Used={'You', 'Demo vehicle'}, Band=[1 1 1], FigNum=-1);

% Help
helpGrid = uigridlayout(helpPanel, [1 1], 'Padding', [8 8 8 8], 'Scrollable', 'on', 'BackgroundColor', [1 1 1]);
uilabel(helpGrid, 'Interpreter', 'html', 'WordWrap', 'on', 'VerticalAlignment', 'top', 'Text', fcn_INTERNAL_helpText());

% (the close is text, run in the base workspace, not a handle into this
% file: a handle into this file breaks when the file is changed while the
% window is open, and the window then cannot be closed (Sean, 2026-11-28
% 08:15). If the window's own close fails, the window is deleted.)
set(figureHandle, 'CloseRequestFcn', ['try, zzMainHooks = get(gcbf, ''UserData''); zzMainHooks.Close(); ' ...
    'catch, delete(gcbf); if isappdata(groot, ''CarMesh3D_mainWindow''), rmappdata(groot, ''CarMesh3D_mainWindow''); end, end; ' ...
    'clear zzMainHooks'], 'WindowKeyPressFcn', @onKey);
refresh();
if flagResumed
    setHint('Resumed the unfinished working copy. Commit puts it into the vehicle''s folder; Discard throws it away.');
else
    setHint('A fresh working copy of the vehicle: windows opened here save into it. Work down the steps; Commit when done.');
end
if ~isempty(crashedWindows)
    setHint(fcn_INTERNAL_crashNote(crashedWindows, flagResumed));
end

window = struct('Figure', figureHandle, ...
    'State', @() fcn_CarMesh3D_guiDriver(figureHandle, 'state'), ...
    'Press', @(varargin) fcn_CarMesh3D_guiDriver(figureHandle, 'press', varargin{:}), ...
    'Key', @(key, varargin) fcn_CarMesh3D_guiDriver(figureHandle, 'key', key, varargin{:}), ...
    'CheckLayout', @() fcn_CarMesh3D_guiDriver(figureHandle, 'checkLayout'), ...
    'Marks', @getMarks, 'Step', @openStep, 'Check', @checkGate, 'Fix', @fixGate, 'View', @openViewer, 'Build', @() buildWork(), 'Commit', @() commitWork(false), ...
    'Discard', @() discardWork(false), 'Changes', @changedFiles, 'Children', @getChildren, ...
    'WorkingFolder', @() workFolder, 'VehicleFolder', @() vehicleFiles.Folder, 'Refresh', @refresh, ...
    'SaveView', @saveView, 'Close', @closeWindow, 'Shell', shell, 'ActionMarks', @getActionMarks, 'ActionTexts', @getActionTexts, ...
    'GateMarks', @getGateMarks, 'Arrange', @arrangeWindows, 'PickVehicle', @pickVehicle, 'Note', @getNote, 'NoChoice', @onNoChoice, 'Links', @getLinks, 'ToggleLink', @toggleLink);
figureHandle.UserData = window;
viewState = [];
loading.Close();
applyLayout();
if ischar(options.SwitchNote) || isstring(options.SwitchNote)   % (set, even to '': every switch shows the note; T101)
    % (the vehicle was switched: a short note, gone in about 1.5 s; Sean 09:05)
    smallPrint = fcn_INTERNAL_pick(flagResumed, 'Resuming your unfinished working copy.', 'Starting a fresh working copy.');
    if ~isempty(char(options.SwitchNote))
        smallPrint = sprintf('%s %s', char(options.SwitchNote), smallPrint);
    end
    lastNote = fcn_INTERNAL_switchNote(sprintf('Switching to the %s', vehicleFiles.Name), smallPrint, options.FlagVisible);
end

if options.FlagWait && options.FlagVisible && isvalid(figureHandle)
    uiwait(figureHandle);
    viewState = lastViewState();
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Nested functions: they share the window's state above
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

    %% The marks
    function refresh()
        % Each row's two marks, from the working copy's files (rule G40:
        % the item's data is the truth): the action's (done, out of date,
        % not done) and its gate's (passed, failed, not checked)
        if ~isvalid(figureHandle)
            return;
        end
        dropClosed();
        [marks, texts] = fcn_INTERNAL_marks(workFolder, vehicleFiles, workFiles, changedFiles());
        gateOne = fcn_INTERNAL_gateOne(workFolder, workFiles, ~isnan(fcn_INTERNAL_time(workFiles.MeshFile)));
        % (old step -> row: faces 4 -> 2, build 5 -> 3, lamp kinds 6 -> 4,
        % lamp functions 7 -> 5, V&V 9 -> 6, commit 10 -> 7)
        rowMarks = [{gateOne.Mark}, marks([4 5 6 7 9 10])];
        actionMarks = [{'done'}, marks([4 5 6 7 9 10])];
        actionTexts = [{vehicleFiles.Name}, texts([4 5 6 7 9 10])];
        % (the second gate, "Do all faces point out?": checked once the
        % first has passed and the face flips are saved; T100, Sean 14:52)
        if strcmp(gateOne.Mark, 'done') && strcmp(marks{4}, 'done')
            gateTwo = fcn_INTERNAL_gateCheck(@fcn_CarMesh3D_assess_faceDirections, 'faceDirections', workFolder, workFiles, 'the faces turned', checkTwo());
        else
            gateTwo = struct('Auto', false, 'Human', '', 'Mark', 'notDone', 'Who', '', ...
                'Text', 'Checked once "Turn faces outward" is saved (Save and return).');
        end
        gateMarks = [{gateOne.Mark}, {gateTwo.Mark}, repmat({''}, 1, 4)];
        gateTexts = [{gateOne.Text}, {gateTwo.Text}, repmat({'<i>This check is still to be built.</i>'}, 1, 4)];
        % (the gates whose own check is not built yet pass when the step
        % above them is done; the sign-off also needs the review approved.
        % Unlit, they read as "go back": D004, Q127 A, Sean 2026-12-10)
        flagImplied = false(1, 6);
        flagApproved = fcn_INTERNAL_approved(workFolder, vehicleFiles.ID);
        for ith_gate = 3:6
            flagImplied(ith_gate) = strcmp(actionMarks{ith_gate}, 'done') && (ith_gate ~= 6 || flagApproved);
            if flagImplied(ith_gate)
                gateMarks{ith_gate} = 'done';
                gateTexts{ith_gate} = sprintf('<i>Implied: "%s" is done. This gate''s own check is still to be built.</i>', ...
                    rowActions{ith_gate});
            elseif ith_gate == 6 && strcmp(actionMarks{6}, 'done')
                gateTexts{6} = '<i>Reviewed, not approved: approve it in the V&V Summary.</i>';
            end
        end
        [symbols, colors] = fcn_INTERNAL_markStyle();
        [actionSymbols, actionColors] = fcn_INTERNAL_markStyle(true);   % (no green: W002)
        currentRow = 0;
        for ith_row = 1:7
            if isempty(actionMarks{ith_row})
                markLabels(ith_row).Text = '';
            else
                markLabels(ith_row).Text = actionSymbols.(actionMarks{ith_row});
                markLabels(ith_row).FontColor = actionColors.(actionMarks{ith_row});
            end
            flagOpen = ~strcmp(actionMarks{ith_row}, 'cannotStart') && rowUnlocked(ith_row);
            stepButtons(ith_row).Enable = matlab.lang.OnOffSwitchState(flagOpen);
            if ~flagOpen && ~rowUnlocked(ith_row)
                stepStatus(ith_row).Text = sprintf('<font color="#888888">Opens once "%s" is answered Yes.</font>', rowQuestions{ith_row - 1});
            else
                stepStatus(ith_row).Text = actionTexts{ith_row};
            end
            if currentRow == 0 && flagOpen && ~strcmp(actionMarks{ith_row}, 'done')
                currentRow = ith_row;
            end
            if ith_row == 7
                break;
            end
            % (the gate under the row)
            gateMark = gateMarks{ith_row};
            checkButtons(ith_row).FontWeight = 'normal';
            if isempty(gateMark)
                checkButtons(ith_row).Text = sprintf('%s  %s', char(9675), rowQuestions{ith_row});
                checkButtons(ith_row).FontColor = [0.55 0.55 0.55];
                checkButtons(ith_row).Enable = 'off';
            else
                gateSymbol = symbols.(gateMark);
                if strcmp(gateMark, 'done') && flagImplied(ith_row)
                    checkButtons(ith_row).Text = sprintf('%s  %s Yes (implied)', gateSymbol, rowQuestions{ith_row});
                    checkButtons(ith_row).BackgroundColor = [0.88 0.95 0.86];
                elseif strcmp(gateMark, 'done')
                    checkButtons(ith_row).Text = sprintf('%s  %s Yes', gateSymbol, rowQuestions{ith_row});
                    checkButtons(ith_row).BackgroundColor = [0.88 0.95 0.86];
                elseif strcmp(gateMark, 'failed')
                    checkButtons(ith_row).Text = sprintf('%s  %s No', gateSymbol, rowQuestions{ith_row});
                    checkButtons(ith_row).BackgroundColor = [0.98 0.88 0.88];
                else
                    checkButtons(ith_row).Text = sprintf('%s  %s', gateSymbol, rowQuestions{ith_row});
                    checkButtons(ith_row).BackgroundColor = [0.96 0.96 0.96];
                end
                checkButtons(ith_row).FontColor = colors.(gateMark);
                checkButtons(ith_row).Enable = 'on';
                if currentRow == 0 && ~strcmp(gateMark, 'done')
                    currentRow = -ith_row;   % (the gate is where the work is)
                end
            end
            gateStatus(ith_row).Text = gateTexts{ith_row};
            if ith_row == 2 && ~isempty(gateTwo.Human)
                checkButtons(2).Tooltip = sprintf('Answered %s%s. Click to check again. %s', char(gateTwo.Human), gateTwo.Who, rowQuestionHelp{2});
            end
            if ith_row == 1 && ~isempty(gateOne.Human)
                checkButtons(1).Tooltip = sprintf('Answered %s%s. Click to check again. %s', char(gateOne.Human), gateOne.Who, rowQuestionHelp{1});
            end
            if ith_row >= 3 && flagImplied(ith_row)
                checkButtons(ith_row).Tooltip = sprintf('Passed by implication: "%s" is done. This gate''s own check is still to be built. %s', ...
                    rowActions{ith_row}, rowQuestionHelp{ith_row});
            elseif ith_row >= 3
                checkButtons(ith_row).Tooltip = sprintf('Check: %s %s', rowQuestions{ith_row}, rowQuestionHelp{ith_row});
            end
        end
        % (the fix: open until the gate passes)
        fixButtons(1).Enable = matlab.lang.OnOffSwitchState(~strcmp(gateMarks{1}, 'done'));
        fixButtons(2).Enable = matlab.lang.OnOffSwitchState(strcmp(gateMarks{2}, 'failed'));
        % (you are here: the first row, or gate, with work left)
        for ith_row = 1:7
            stepButtons(ith_row).BackgroundColor = [0.96 0.96 0.96];
        end
        if currentRow > 0
            stepButtons(currentRow).BackgroundColor = [0.85 0.91 0.99];
        elseif currentRow < 0
            % (the gate is next: drawn as the thing to do, in red, not
            % greyed; Sean, T101, 13:13)
            nextGate = -currentRow;
            checkButtons(nextGate).BackgroundColor = [0.99 0.9 0.9];
            checkButtons(nextGate).FontColor = [0.72 0.1 0.1];
            checkButtons(nextGate).FontWeight = 'bold';
            if ~strcmp(gateMarks{nextGate}, 'failed')
                checkButtons(nextGate).Text = sprintf('%s  %s  (check next)', char(9675), rowQuestions{nextGate});
            end
        end
        % (the progress bar: one segment per gate; and what is next)
        segmentColors = struct('done', [0.39 0.6 0.13], 'failed', [0.89 0.29 0.29], 'outOfDate', [0.37 0.37 0.35], ...
            'notDone', [0.85 0.85 0.85], 'cannotStart', [0.85 0.85 0.85]);
        numPassed = 0;
        for ith_gate = 1:6
            gateMark = gateMarks{ith_gate};
            if isempty(gateMark)
                progressSegments(ith_gate).BackgroundColor = [0.92 0.92 0.92];
                progressSegments(ith_gate).Tooltip = sprintf('%s (this check is still to be built)', rowQuestions{ith_gate});
            else
                progressSegments(ith_gate).BackgroundColor = segmentColors.(gateMark);
                progressSegments(ith_gate).Tooltip = rowQuestions{ith_gate};
                if flagImplied(ith_gate)
                    progressSegments(ith_gate).Tooltip = sprintf('%s Yes (implied: its own check is still to be built)', rowQuestions{ith_gate});
                end
                numPassed = numPassed + strcmp(gateMark, 'done');
            end
        end
        if currentRow > 0
            nextText = sprintf('next: %s', lower(rowActions{currentRow}));
        elseif currentRow < 0 && strcmp(gateMarks{-currentRow}, 'failed') && ~isempty(rowFix{-currentRow})
            nextText = sprintf('next: %s', lower(rowFix{-currentRow}));
        elseif currentRow < 0
            nextText = sprintf('next: check "%s"', rowQuestions{-currentRow});
        else
            nextText = 'every step is done';
        end
        progressLabel.Text = sprintf('<b>%d of 6 checks passed</b> %s %s', numPassed, char(183), nextText);
        files = changedFiles();
        numChanged = numel(files);
        if numChanged == 0
            statusLabel.Text = 'Working copy: no changes';
            workSummary.Text = 'No changes: the working copy is the same as the vehicle''s folder.';
            workList.Value = {''};
        else
            statusLabel.Text = sprintf('Working copy: <b>%d file(s) not committed</b>', numChanged);
            workSummary.Text = sprintf('<b>%d file(s) changed</b>, not yet committed into the vehicle''s folder.', numChanged);
            workList.Value = files(:);
        end
        workLabel.Text = sprintf('Working copy: %s', workFolder);
    end

    function flagUnlocked = rowUnlocked(rowNumber)
        % A row's command is open once the gate above it has passed (Q116
        % (B)). Built so far: the first gate (row 2 waits for it); the
        % other rows wait only for their inputs (Q118 decides the rest)
        flagUnlocked = true;
        if rowNumber == 2
            flagUnlocked = strcmp(rowMarks{1}, 'done');
        elseif rowNumber == 3
            flagUnlocked = strcmp(gateMarks{2}, 'done');   % (the build waits for "Do all faces point out?")
        end
    end

    function marksOut = getMarks()
        refresh();
        marksOut = rowMarks;
    end

    function noteOut = getNote()
        % (the last switch note, for tests: deleted once it has closed)
        noteOut = lastNote;
    end

    function marksOut = getActionMarks()
        refresh();
        marksOut = actionMarks;
    end

    function textsOut = getActionTexts()
        % (each row's status as worked out, before a locked row's "Opens
        % once ..." replaces it on screen; for tests, Q132 A)
        refresh();
        textsOut = actionTexts;
    end

    function marksOut = getGateMarks()
        refresh();
        marksOut = gateMarks;
    end

    function files = changedFiles()
        files = fcn_INTERNAL_changedFiles(workFolder, vehicleFiles.Folder);
    end

    %% The rows
    function openStep(rowNumber)
        % A row's command
        refresh();
        if strcmp(rowMarks{rowNumber}, 'cannotStart') || ~rowUnlocked(rowNumber)
            if ~rowUnlocked(rowNumber)
                setHint(sprintf('"%s" opens once "%s" is answered Yes.', rowActions{rowNumber}, rowQuestions{rowNumber - 1}));
            else
                setHint(sprintf('"%s" cannot start yet: %s', rowActions{rowNumber}, regexprep(stepStatus(rowNumber).Text, '<[^>]*>', ' ')));
            end
            return;
        end
        switch rowNumber
            case 1
                pickVehicle();
            case 2
                openChild('faces', 'Turn Faces Outward', @() fcn_CarMesh3D_fixFaceDirections(workFolder, Caller='main', FlagVisible=options.FlagVisible));
            case 3
                buildWork();
            case 4
                openChild('painter', 'Name Each Lamp', @() fcn_CarMesh3D_paintLabels(workFolder, Caller='main', FlagVisible=options.FlagVisible));
            case 5
                openChild('lampFunctions', 'Wire the Lamps', @() fcn_CarMesh3D_editLampFunctions(workFolder, Caller='main', FlagVisible=options.FlagVisible));
            case 6
                openChild('review', 'V&V Review', @() fcn_CarMesh3D_reviewVehicle(workFolder, Caller='main', FlagVisible=options.FlagVisible));
            case 7
                commitWork(true);
        end
        refresh();
    end

    function checkGate(rowNumber)
        % A gate's question, asked in the V&V window (its answer is kept
        % with a fingerprint of what it rested on)
        if rowNumber == 2
            openChild('review', 'Check Face Directions', @() fcn_CarMesh3D_reviewVehicle(workFolder, ...
                Assessments={@fcn_CarMesh3D_assess_faceDirections}, Caller='main', FlagVisible=options.FlagVisible));
            refresh();
            return;
        end
        if rowNumber >= 3
            % (no check of its own yet: it passes when its step is done; D004)
            setHint(sprintf('"%s" has no check of its own yet: it passes once "%s" is done.', ...
                rowQuestions{rowNumber}, rowActions{rowNumber}));
            return;
        end
        if rowNumber ~= 1
            return;
        end
        openChild('review', 'Validate Import', @() fcn_CarMesh3D_reviewVehicle(workFolder, ...
            Assessments={@fcn_CarMesh3D_assess_lampsAndGlass}, Caller='main', FlagVisible=options.FlagVisible));
        refresh();
    end

    function fixGate(rowNumber)
        if rowNumber == 2
            openStep(2);
            return;
        end
        if rowNumber ~= 1
            return;
        end
        openChild('painter', 'Mark Lamps and Glass', @() fcn_CarMesh3D_paintLabels(workFolder, Caller='main', FlagVisible=options.FlagVisible));
        refresh();
    end

    function pickVehicle(selected)
        % The browser picks; this window then opens that vehicle (the
        % trunk opens, never the browser). Each step is written to a small
        % log in the temp folder (T104: the switch failed for Sean and not
        % in any scripted run)
        pickLog('start: this window %s; current folder %s', vehicleID, pwd);
        if ~closeEditors(true, true)
            pickLog('stopped: an editor stayed open');
            return;
        end
        % (the browser lands on this window's vehicle; T99, Sean 19:31)
        if nargin < 1
            % (a browser closed while it was still being built is a cancel,
            % not an error: T101, Sean 23:22)
            try
                selected = fcn_CarMesh3D_browseLibrary(Preview=vehicleID, DefaultVehicle=vehicleID, Caller='main', ...
                    FlagWait=options.FlagVisible, FlagVisible=options.FlagVisible);
            catch browseError
                pickLog('the browser stopped: %s', browseError.message);
                if ~isvalid(figureHandle)
                    return;
                end
                if contains(browseError.message, 'deleted')
                    setHint('Select Vehicle was closed before it finished opening: this window keeps its vehicle.');
                else
                    setHint(sprintf('<font color="#b00000">Select Vehicle could not open: %s</font>', browseError.message));
                end
                return;
            end
        end   % (else: a test's pick, as the browser would return it)
        pickLog('the browser returned: %s', strjoin(cellstr(string(selected)), ', '));
        if isempty(selected)
            setHint('No vehicle chosen: this window keeps its vehicle.');
            return;
        end
        newID = char(string(selected(1)));
        % (a fresh demo copy is a full path; a vehicle ID never holds a
        % folder separator. The check was isfolder(newID) alone, which is
        % also true when the Command Window's current folder holds a
        % folder of that ID, such as a body-style folder of vehicles: the
        % likely cause of T100 and T103, "keeps the Honda Fit")
        if contains(newID, filesep) && isfolder(newID)
            % (nothing ticked: the browser returns a fresh demo copy of
            % its default vehicle; the main window keeps its vehicle)
            pickLog('no vehicle chosen (a demo copy came back)');
            setHint('No vehicle chosen: this window keeps its vehicle.');
            return;
        end
        if strcmp(newID, vehicleID)
            % (the same vehicle: said, never silent; Sean 08:52)
            setHint(sprintf('Kept %s.', vehicleFiles.Name));
            lastNote = fcn_INTERNAL_switchNote(sprintf('Keeping the %s', vehicleFiles.Name), ...
                'The same vehicle: its working copy stays as it is.', options.FlagVisible);
            return;
        end
        whatHappened = '';
        fprintf(1, 'CarMesh3D main window: the browser returned %s (this window: %s).\n', newID, vehicleID);   % (said in the Command Window too: T100)
        if ~isempty(changedFiles()) && options.FlagVisible
            % (this window brought to the front first: its question must be
            % seen, not left behind another window; T100, Sean 14:48: the
            % vehicle seemed not to change)
            figure(figureHandle);
            choice = uiconfirm(figureHandle, sprintf('%s has changes not committed. What should happen to them?', vehicleFiles.Name), ...
                'Changing vehicle', 'Options', {'Commit', 'Discard', 'Keep for later', 'Cancel'}, 'DefaultOption', 3, 'CancelOption', 4);
            switch choice
                case 'Cancel'
                    setHint(sprintf('Cancelled: this window keeps the %s.', vehicleFiles.Name));
                    return;
                case 'Commit'
                    if ~commitWork(false)
                        return;
                    end
                    whatHappened = sprintf('Your changes to the %s were committed.', vehicleFiles.Name);
                case 'Discard'
                    discardWork(false);
                    whatHappened = sprintf('Your changes to the %s were discarded.', vehicleFiles.Name);
                otherwise
                    whatHappened = sprintf('Your changes to the %s were kept for later.', vehicleFiles.Name);
            end
        end
        pickLog('closing this window, then opening %s', newID);
        % (the new vehicle's window takes this one's place and size, full
        % screen too; T104, Sean 22:14: it came back smaller, elsewhere)
        keptPosition = figureHandle.Position;
        keptState = figureHandle.WindowState;
        closeWindow();
        try
            [~, newWindow] = fcn_CarMesh3D_main(newID, WorkingRoot=workingRoot, FlagVisible=options.FlagVisible, ...
                OpenWindowsFolder=openWindowsFolder, SwitchNote=whatHappened);
            fcn_INTERNAL_takePlace(newWindow.Figure, keptPosition, keptState);
            pickLog('opened %s', newID);
        catch openError
            pickLog('FAILED to open %s: %s', newID, getReport(openError, 'extended', 'hyperlinks', 'off'));
            rethrow(openError);
        end
    end

    function pickLog(formatText, varargin)
        % (one line per step of a vehicle change, in the temp folder)
        try
            logID = fopen(fullfile(tempdir, 'CarMesh3D_pickVehicleLog.txt'), 'a');
            fprintf(logID, '%s  %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), sprintf(formatText, varargin{:}));
            fclose(logID);
        catch
        end
    end

    function openViewer(which)
        % (one of each viewer but Labels: a second Orientation, Detail
        % levels, Outline or Dimensions shows nothing new, so the open one
        % comes to the front instead; T108, Sean 23:58)
        if ~strcmp(which, 'Labels')
            dropClosed();
            openOne = children(strcmp({children.Kind}, 'viewer') & strcmp({children.Name}, which));
            if ~isempty(openOne)
                if options.FlagVisible
                    figure(openOne(1).Figure);
                end
                setHint(sprintf('%s is already open: brought to the front.', which));
                return;
            end
        end
        switch which
            case 'Labels'
                opener = @() fcn_CarMesh3D_viewLabels(workFiles.MeshFile, Outline=workFiles.OutlineFile, Caller='main', FlagVisible=options.FlagVisible);
            case 'Dimensions'
                opener = @() fcn_CarMesh3D_viewDimensions(workFolder, Caller='main', FlagVisible=options.FlagVisible);
            case 'Orientation'
                opener = @() fcn_CarMesh3D_viewOrientation(workFolder, Caller='main', FlagVisible=options.FlagVisible);
            case 'Detail levels'
                opener = @() fcn_CarMesh3D_viewDetailLevels(workFolder, Caller='main', FlagVisible=options.FlagVisible);
            case 'Outline'
                opener = @() fcn_CarMesh3D_viewOutline(workFolder, Caller='main', FlagVisible=options.FlagVisible);
            otherwise
                return;
        end
        openChild('viewer', which, opener);
    end

    function openChild(kind, name, opener)
        % Opens a window, after closing what it may not share the screen
        % with: one editor at a time; any editor closes V&V; V&V closes
        % the editor
        if any(strcmp(kind, editorKinds))
            if ~closeEditors(true, true)
                return;
            end
        elseif strcmp(kind, 'review')
            if ~closeEditors(true, true)
                return;
            end
        end
        figuresBefore = findall(groot, 'Type', 'figure');
        try
            opener();
        catch openError
            setHint(sprintf('<font color="#b00000">%s could not open: %s</font>', name, openError.message));
            return;
        end
        newFigures = setdiff(findall(groot, 'Type', 'figure'), figuresBefore);
        newFigures = newFigures(isvalid(newFigures) & ~strcmp(get(newFigures, 'Tag'), 'carMesh3DLoading'));
        for ith_figure = 1:numel(newFigures)
            children(end+1) = struct('Kind', kind, 'Name', name, 'Figure', newFigures(ith_figure)); %#ok<AGROW>
            % (when it closes, this window says what happened: T101, Sean
            % 13:13, "without clarity on whether the validation step worked")
            try
                addlistener(newFigures(ith_figure), 'ObjectBeingDestroyed', @(~,~) onChildClosed(kind, name));
            catch
            end
            placeChild(newFigures(ith_figure), kind, name);
            fcn_INTERNAL_retitle(newFigures(ith_figure), name);
            linkTurning(newFigures(ith_figure), name);
        end
        setHint(sprintf('%s opened on the working copy.', name));
    end

    %% Turning together (plan step 2): the 3D windows opened from here
    % turn together. Each keeps its own zoom and what it looks at; only the
    % side it is seen from (the view direction and which way is up) is
    % shared. Each window has a button on its rail to turn on its own, and
    % back. Done here, in the trunk: the windows know nothing of each other
    % (how_we_work, "GUIs form a tree")
    function linkTurning(childFigure, name)
        if ~any(strcmp(name, linkableNames))
            return;
        end
        hooks = childFigure.UserData;
        if ~isstruct(hooks) || ~isfield(hooks, 'Axes') || isempty(hooks.Axes) || ~isvalid(hooks.Axes)
            return;
        end
        axesHandle = hooks.Axes;
        entry = struct('Figure', childFigure, 'Axes', axesHandle, 'Linked', true, 'Button', []);
        addButton = getappdata(childFigure, 'CarMesh3D_shellAddButton');
        if isa(addButton, 'function_handle')
            entry.Button = addButton('Turn with the others', char(10231), @() toggleLink(childFigure), 'bottom', 'Turns with the other windows (click: turn on its own)');
            entry.Button.Tag = 'linkTurning';
        end
        % (it starts from the side the others are seen from)
        others = linkEntries(arrayfun(@(one) isvalid(one.Axes) && one.Linked, linkEntries));
        linkEntries(end+1) = entry;
        if ~isempty(others)
            followCamera(others(end).Axes);
        end
        for propertyName = {'CameraPosition', 'CameraUpVector', 'View'}
            addlistener(axesHandle, propertyName{1}, 'PostSet', @(~,~) followCamera(axesHandle));
        end
    end

    function toggleLink(childFigure)
        match = find(arrayfun(@(one) isequal(one.Figure, childFigure), linkEntries), 1);
        if isempty(match)
            return;
        end
        linkEntries(match).Linked = ~linkEntries(match).Linked;
        button = linkEntries(match).Button;
        if ~isempty(button) && isvalid(button)
            if linkEntries(match).Linked
                set(button, 'Text', char(10231), 'Tooltip', 'Turns with the other windows (click: turn on its own)');
            else
                set(button, 'Text', char(8800), 'Tooltip', 'Turns on its own (click: turn with the other windows)');
            end
        end
        if linkEntries(match).Linked
            others = linkEntries(arrayfun(@(one) isvalid(one.Axes) && one.Linked && ~isequal(one.Figure, childFigure), linkEntries));
            if ~isempty(others)
                followCamera(others(end).Axes);   % (back in step with the others)
            end
        end
    end

    function followCamera(sourceAxes)
        % (the other linked windows seen from the same side as this one)
        if flagLinkBusy || isempty(linkEntries)
            return;
        end
        linkEntries = linkEntries(arrayfun(@(one) isvalid(one.Axes), linkEntries));
        source = find(arrayfun(@(one) isequal(one.Axes, sourceAxes), linkEntries), 1);
        if isempty(source) || ~linkEntries(source).Linked
            return;
        end
        flagLinkBusy = true;
        busyCleanup = onCleanup(@() setLinkBusy(false));
        direction = sourceAxes.CameraPosition - sourceAxes.CameraTarget;
        direction = direction/max(norm(direction), eps);
        upVector = sourceAxes.CameraUpVector;
        for ith_entry = 1:numel(linkEntries)
            if ith_entry == source || ~linkEntries(ith_entry).Linked
                continue;
            end
            other = linkEntries(ith_entry).Axes;
            try
                distance = norm(other.CameraPosition - other.CameraTarget);
                set(other, 'CameraPosition', other.CameraTarget + direction*distance, 'CameraUpVector', upVector);
            catch
            end
        end
        clear busyCleanup
    end

    function setLinkBusy(flagValue)
        flagLinkBusy = flagValue;
    end

    function entriesOut = getLinks()
        linkEntries = linkEntries(arrayfun(@(one) isvalid(one.Axes), linkEntries));
        entriesOut = linkEntries;
    end

    function checked = checkTwo()
        % The second gate's automatic check, worked out again only when a
        % file it rests on changed (about 12 s on a vehicle): with a
        % progress box in this window meanwhile (T103, Sean 21:06: "Save
        % and return" was very sluggish, with nothing shown)
        stampOf = @(file) fcn_INTERNAL_time(file);
        key = [stampOf(workFiles.MeshFile), stampOf(fullfile(workFolder, sprintf('faceFlips_%s.mat', vehicleID))), ...
            stampOf(fullfile(workFolder, 'cache', 'stage1_mesh.mat'))];
        if isequaln(key, checkTwoKey) && ~isempty(checkTwoResult)
            checked = checkTwoResult;
            return;
        end
        progress = [];
        if options.FlagVisible && isvalid(figureHandle)
            figure(figureHandle);
            progress = uiprogressdlg(figureHandle, 'Title', 'Do all faces point out?', 'Indeterminate', 'on', ...
                'Message', 'Checking which way every face points (about 10 to 15 seconds)...');
        end
        progressCleanup = onCleanup(@() fcn_INTERNAL_closeProgress(progress));
        checked = fcn_CarMesh3D_assess_faceDirections(workFolder, Mode='check');
        checkTwoKey = key;
        checkTwoResult = checked;
        clear progressCleanup
    end

    function setClosingChildren(flagValue)
        flagClosingChildren = flagValue;
    end

    function onChildClosed(kind, name)
        % A window opened from here has closed: the marks again, and for a
        % gate's check, what its answer did (not while this window is
        % closing its children itself: it refreshes once they are closed).
        % On screen this runs a moment later, once the child is gone, not
        % inside its closing (T100, Sean 22:22: after Yes the main window
        % disappeared; the update, up to 15 s for the faces check, ran
        % while the check's window was still being deleted)
        if isempty(figureHandle) || ~isvalid(figureHandle) || flagClosingChildren
            return;
        end
        if options.FlagVisible
            laterTimer = timer('StartDelay', 0.1, 'ExecutionMode', 'singleShot', ...
                'TimerFcn', @(~,~) afterChildClosed(kind, name), 'StopFcn', @(source,~) delete(source));
            start(laterTimer);
        else
            afterChildClosed(kind, name);
        end
    end

    function afterChildClosed(kind, name)
        if isempty(figureHandle) || ~isvalid(figureHandle)
            return;
        end
        % (this window back in front first, whatever happens next: T103,
        % the answer queue was in the way; T100, the window was lost)
        if options.FlagVisible
            try
                figure(figureHandle);
            catch
            end
        end
        try
            refresh();
            if strcmp(kind, 'review') && strcmp(name, 'Check Face Directions')
                switch gateMarks{2}
                    case 'done'
                        setHint('<b>Face directions: answered Yes.</b> The check passed: "Build the mesh" is open.');
                    case 'failed'
                        setHint('<b>Face directions: answered No.</b> Turn faces outward again, Save, then check again.');
                    otherwise
                        setHint('<b>Face directions closed without an answer:</b> the check is still to do.');
                end
            end
            if strcmp(kind, 'review') && strcmp(name, 'Validate Import')
                switch gateMarks{1}
                    case 'done'
                        setHint('<b>Validate Import: answered Yes.</b> The check passed: "Turn faces outward" is open.');
                    case 'failed'
                        setHint('<b>Validate Import: answered No.</b> Mark lamps and glass, then check again.');
                        % (what to do after a No, said plainly; T100, Sean 14:48)
                        if options.FlagVisible
                            uiconfirm(figureHandle, ['You answered No: this mesh is missing labels the next steps need ' ...
                                '(the ones marked * in the check), or has parts labeled wrongly. A download like this may not ' ...
                                'work until it is fixed. A tool is provided for this: the button "Mark lamps and glass", where you label the mesh by hand. Then check again; or choose a different vehicle.'], ...
                                'Lamps and glass: No', 'Options', {'Mark lamps and glass', 'Choose a different vehicle', 'Not now'}, ...
                                'DefaultOption', 1, 'CancelOption', 3, 'Icon', 'warning', 'CloseFcn', @(~, event) onNoChoice(event.SelectedOption));
                        end
                    otherwise
                        setHint('<b>Validate Import closed without an answer:</b> the check is still to do.');
                end
            end
        catch updateError
            % (never silent: in the window and in the log)
            mainLog('after %s closed: %s', name, getReport(updateError, 'extended', 'hyperlinks', 'off'));
            setHint(sprintf('<font color="#b00000">Updating after %s closed failed: %s (details in CarMesh3D_mainLog.txt in the temp folder)</font>', name, updateError.message));
        end
    end

    function mainLog(formatText, varargin)
        % (one line per event worth keeping, in the temp folder)
        try
            logID = fopen(fullfile(tempdir, 'CarMesh3D_mainLog.txt'), 'a');
            fprintf(logID, '%s  %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), sprintf(formatText, varargin{:}));
            fclose(logID);
        catch
        end
    end

    function onNoChoice(choice)
        % (the way on after a No at the first gate)
        switch char(choice)
            case 'Mark lamps and glass'
                fixGate(1);
            case 'Choose a different vehicle'
                pickVehicle();
        end
    end

    function flagClosed = closeEditors(flagEditors, flagReview)
        flagClosingChildren = true;
        closingCleanup = onCleanup(@() setClosingChildren(false)); %#ok<NASGU>
        % Closes the open editors and/or V&V through their own close (each
        % asks about unsaved changes); false if one was kept open
        dropClosed();
        flagClosed = true;
        for ith_child = numel(children):-1:1
            thisKind = children(ith_child).Kind;
            if (flagEditors && any(strcmp(thisKind, editorKinds))) || (flagReview && strcmp(thisKind, 'review'))
                close(children(ith_child).Figure);
                drawnow;
                if isvalid(children(ith_child).Figure)
                    flagClosed = false;
                    setHint(sprintf('%s is still open (its close was cancelled).', children(ith_child).Name));
                end
            end
        end
        dropClosed();
    end

    function dropClosed()
        if isempty(children)
            return;
        end
        children = children(arrayfun(@(child) isvalid(child.Figure), children));
    end

    function childrenOut = getChildren()
        dropClosed();
        childrenOut = children;
    end

    %% Build, Commit, Discard
    function flagBuilt = buildWork()
        % Runs the vehicle's script in the working copy (it builds in
        % place: Q111). On Windows the script runs in a second MATLAB with
        % no window, so this one stays free: a progress box in this window
        % shows the step (read from the build's log as it is written), a
        % bar, the time so far, and a button that stops the build (T110,
        % Sean 2026-11-30 08:23: "the first priority (by far) is to build
        % a wait bar so user can know if they can take a break"). The
        % viewers reopen and the checks run once the build is done, in
        % this MATLAB as usual.
        flagBuilt = false;
        if ~closeEditors(true, true)
            return;
        end
        buildStart = tic;
        mainLog('build %s: started', vehicleID);
        logFile = fullfile(workFolder, 'buildLog.txt');
        if ispc
            [flagBuilt, failText, flagStopped] = fcn_INTERNAL_runBuild(figureHandle, functionsFolder, workFiles.ScriptFile, ...
                logFile, options.FlagVisible);
        else
            [flagBuilt, failText] = fcn_INTERNAL_runBuildHere(figureHandle, workFolder, workFiles.ScriptFile, ...
                logFile, functionsFolder, vehicleID, options.FlagVisible);
            flagStopped = false;
        end
        scriptSeconds = toc(buildStart);
        mainLog('build %s: script done in %.0f s (%s)', vehicleID, scriptSeconds, fcn_INTERNAL_buildWord(flagBuilt, flagStopped));
        if flagBuilt
            setHint(sprintf('Built in the working copy in %s. The log: %s', fcn_INTERNAL_minutes(scriptSeconds), logFile));
            try
                setpref('CarMesh3D', 'MainLastBuildSeconds', scriptSeconds);
            catch
            end
        elseif flagStopped
            setHint(sprintf(['<font color="#b00000">The build was stopped after %s. The working copy may be ' ...
                'part built: press Build the mesh again.</font>'], fcn_INTERNAL_minutes(scriptSeconds)));
        else
            setHint(sprintf('<font color="#b00000">The build failed: %s (log: %s)</font>', failText, logFile));
        end
        workFiles = fcn_CarMesh3D_findVehicleFiles(workFolder, FigNum=-1);
        if flagBuilt
            % (what this build read, kept with it: the build is out of date
            % only when an input no longer holds this; D003, Q126 A)
            fcn_INTERNAL_writeBuildInputs(workFolder, vehicleFiles.ID);
            reopenViewers();   % (the viewers show the new build: plan step 2)
            mainLog('build %s: viewers reopened at %.0f s', vehicleID, toc(buildStart));
        end
        refresh();
        mainLog('build %s: checks done at %.0f s', vehicleID, toc(buildStart));
    end

    function reopenViewers()
        % The open viewers closed and opened again on the new build, each
        % in its place and size
        dropClosed();
        openNow = children(strcmp({children.Kind}, 'viewer'));
        if isempty(openNow)
            return;
        end
        names = {openNow.Name};
        places = arrayfun(@(child) child.Figure.Position, openNow, 'UniformOutput', false);
        closeViewers();
        for ith_viewer = 1:numel(names)
            countBefore = numel(children);
            openViewerAgain(names{ith_viewer});
            if numel(children) > countBefore && isvalid(children(end).Figure)
                children(end).Figure.Position = places{ith_viewer};
            end
        end
        setHint(sprintf('Built; %d viewer(s) opened again on the new build.', numel(names)));
    end

    function openViewerAgain(name)
        % (a viewer by its window name; a second Labels is "Labels" too)
        openViewer(regexprep(char(name), ' #\d+$', ''));
    end

    function flagDone = commitWork(flagAsk)
        % The working copy into the vehicle's folder: built first if the
        % build is out of date; then its files copied across, a row in the
        % change log, and the working copy removed (a fresh one is made)
        flagDone = false;
        refresh();
        files = changedFiles();
        if isempty(files)
            setHint('Nothing to commit: the working copy is the same as the vehicle''s folder.');
            return;
        end
        if flagAsk && options.FlagVisible
            choice = uiconfirm(figureHandle, sprintf('Commit %d changed file(s) into %s?\n%s', numel(files), vehicleFiles.Folder, ...
                strjoin(files(1:min(end,12)), ', ')), 'Commit', 'Options', {'Commit', 'Cancel'}, 'DefaultOption', 1, 'CancelOption', 2);
            if ~strcmp(choice, 'Commit')
                return;
            end
        end
        if ~closeEditors(true, true)
            return;
        end
        if strcmp(marks{5}, 'outOfDate') || strcmp(marks{5}, 'notDone')
            if ~buildWork()
                return;
            end
            files = changedFiles();
        end
        for ith_file = 1:numel(files)
            target = fullfile(vehicleFiles.Folder, files{ith_file});
            targetFolder = fileparts(target);
            if ~isfolder(targetFolder)
                mkdir(targetFolder);
            end
            copyfile(fullfile(workFolder, files{ith_file}), target, 'f');
        end
        whoName = 'SBB';
        try
            if ispref('CarMesh3D', 'Initials')
                whoName = char(getpref('CarMesh3D', 'Initials'));
            end
        catch
        end
        try
            fcn_CarMesh3D_meshHistory(vehicleFiles.Folder, Action='committed', Who=whoName, ...
                Details=sprintf('from the main window: %s', strjoin(files, ', ')), FigNum=-1);
        catch
        end
        closeViewers();
        fcn_INTERNAL_remove(workFolder);
        fcn_INTERNAL_makeWorkingCopy(vehicleFiles.Folder, workFolder);
        workFiles = fcn_CarMesh3D_findVehicleFiles(workFolder, FigNum=-1);
        refresh();
        setHint(sprintf('Committed %d file(s) into the vehicle''s folder; a fresh working copy was made.', numel(files)));
        flagDone = true;
    end

    function discardWork(flagAsk)
        if flagAsk && options.FlagVisible
            choice = uiconfirm(figureHandle, ['Throw the working copy away (every change not committed), ' ...
                'and start again from the vehicle''s committed files?'], 'Discard', ...
                'Options', {'Discard', 'Cancel'}, 'DefaultOption', 2, 'CancelOption', 2);
            if ~strcmp(choice, 'Discard')
                return;
            end
        end
        if ~closeEditors(true, true)
            return;
        end
        closeViewers();
        fcn_INTERNAL_remove(workFolder);
        fcn_INTERNAL_makeWorkingCopy(vehicleFiles.Folder, workFolder);
        workFiles = fcn_CarMesh3D_findVehicleFiles(workFolder, FigNum=-1);
        refresh();
        setHint('Discarded: a fresh working copy from the vehicle''s committed files.');
    end

    function closeViewers()
        flagClosingChildren = true;
        closingCleanup = onCleanup(@() setClosingChildren(false)); %#ok<NASGU>
        dropClosed();
        for ith_child = numel(children):-1:1
            if strcmp(children(ith_child).Kind, 'viewer')
                delete(children(ith_child).Figure);
            end
        end
        dropClosed();
    end

    %% The remembered layout (Q115 (B))
    function layout = readLayout()
        layout = struct('Kind', {}, 'Name', {}, 'Position', {}, 'Open', {});
        try
            if ~isempty(options.LayoutFile)
                if isfile(options.LayoutFile)
                    loadedLayout = load(options.LayoutFile, 'layout');
                    layout = loadedLayout.layout;
                end
            elseif options.FlagVisible && ispref('CarMesh3D', 'MainLayout')
                layout = getpref('CarMesh3D', 'MainLayout');
            end
        catch
        end
    end

    function writeLayout(layout)
        try
            if ~isempty(options.LayoutFile)
                save(options.LayoutFile, 'layout');
            elseif options.FlagVisible   % (tests never change a shared preference)
                setpref('CarMesh3D', 'MainLayout', layout);
            end
        catch
        end
    end

    function layout = currentLayout()
        % Where each window sits now; viewers marked open. A window's
        % place is kept per kind and name, the n-th of its kind by order
        dropClosed();
        screen = get(groot, 'ScreenSize');
        layout = readLayout();
        if ~isempty(layout)
            [layout.Open] = deal(false);
        end
        entries = [struct('Kind', 'main', 'Name', 'Main', 'Figure', figureHandle), children];
        counts = containers.Map();
        for ith_entry = 1:numel(entries)
            key = sprintf('%s|%s', entries(ith_entry).Kind, entries(ith_entry).Name);
            if isKey(counts, key)
                counts(key) = counts(key) + 1;
            else
                counts(key) = 1;
            end
            name = entries(ith_entry).Name;
            if counts(key) > 1
                name = sprintf('%s #%d', name, counts(key));
            end
            position = fcn_INTERNAL_fraction(entries(ith_entry).Figure.Position, screen);
            match = find(strcmp({layout.Kind}, entries(ith_entry).Kind) & strcmp({layout.Name}, name), 1);
            if isempty(match)
                match = numel(layout) + 1;
            end
            layout(match).Kind = entries(ith_entry).Kind;
            layout(match).Name = name;
            layout(match).Position = position;
            layout(match).Open = strcmp(entries(ith_entry).Kind, 'viewer');
        end
    end

    function placeChild(childFigure, kind, name)
        % A new window goes where that kind (and name, and n-th) was last
        layout = readLayout();
        if isempty(layout)
            return;
        end
        numSame = nnz(strcmp({children.Kind}, kind) & strcmp({children.Name}, name));
        if numSame > 1
            name = sprintf('%s #%d', name, numSame);
        end
        match = find(strcmp({layout.Kind}, kind) & strcmp({layout.Name}, name), 1);
        if isempty(match)
            match = find(strcmp({layout.Kind}, kind), 1);   % (the kind's last place)
        end
        if ~isempty(match)
            childFigure.Position = fcn_INTERNAL_fromFraction(layout(match).Position, get(groot, 'ScreenSize'));
        end
    end

    function applyLayout()
        % The main window to its place, and the viewers open last time
        % reopened in theirs, on this vehicle
        layout = readLayout();
        if isempty(layout)
            return;
        end
        screen = get(groot, 'ScreenSize');
        mainEntry = find(strcmp({layout.Kind}, 'main'), 1);
        if ~isempty(mainEntry)
            figureHandle.Position = fcn_INTERNAL_fromFraction(layout(mainEntry).Position, screen);
        end
        viewerNames = {layout(strcmp({layout.Kind}, 'viewer') & [layout.Open]).Name};
        for ith_viewer = 1:numel(viewerNames)
            baseName = regexprep(viewerNames{ith_viewer}, ' #\d+$', '');
            if any(strcmp(baseName, checkNames)) && ~strcmp(marks{6}, 'cannotStart')
                openViewer(baseName);
            end
        end
        if ~isempty(viewerNames)
            if options.FlagVisible   % (figure() would show a hidden window: the 08:21 leak)
                figure(figureHandle);
            end
            setHint(sprintf('The layout from last time: %d viewer(s) reopened on this vehicle.', numel(viewerNames)));
        end
    end

    %% The view state
    function state = lastViewState()
        state = getappdata(groot, 'CarMesh3D_mainLastView');
    end

    function state = saveView()
        dropClosed();
        screen = get(groot, 'ScreenSize');
        windows = struct('Kind', {}, 'Name', {}, 'Position', {});
        windows(end+1) = struct('Kind', 'main', 'Name', 'Main', 'Position', fcn_INTERNAL_fraction(figureHandle.Position, screen));
        for ith_child = 1:numel(children)
            windows(end+1) = struct('Kind', children(ith_child).Kind, 'Name', children(ith_child).Name, ...
                'Position', fcn_INTERNAL_fraction(children(ith_child).Figure.Position, screen)); %#ok<AGROW>
        end
        startWith = 'default';
        try
            if ispref('CarMesh3D', 'MainStartWith')
                startWith = getpref('CarMesh3D', 'MainStartWith');
            end
        catch
        end
        state = struct('Vehicle', vehicleID, 'WorkingFolder', workFolder, 'Settings', struct('StartWith', startWith), ...
            'Windows', windows, 'SavedOn', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
        viewsFolder = fullfile(workingRoot, 'views');
        if ~isfolder(viewsFolder)
            mkdir(viewsFolder);
        end
        viewState = state;
        save(fullfile(viewsFolder, sprintf('mainView_%s_%s.mat', vehicleID, char(datetime('now', 'Format', 'yyyy_MM_dd_HHmmss')))), 'viewState');
        setappdata(groot, 'CarMesh3D_mainLastView', state);
        setHint(sprintf('View saved in %s.', viewsFolder));
    end

    %% Small things
    function setHint(textIn)
        if isvalid(hintLabel)
            hintLabel.Text = textIn;
        end
    end

    function setLayoutChoice(value)
        if options.FlagVisible   % (tests never change a shared preference)
            try
                setpref('CarMesh3D', 'MainWindowLayout', char(value));
            catch
            end
        end
    end

    function arrangeWindows(layoutName)
        % The main window and the windows it opened, moved into an
        % arrangement (Sean 08:09: "Arrange windows")
        dropClosed();
        entries = [struct('Kind', 'main', 'Name', 'Main', 'Figure', figureHandle), children];
        positions = fcn_INTERNAL_arrange(char(layoutName), {entries.Kind}, get(groot, 'MonitorPositions'));
        for ith_entry = 1:numel(entries)
            if isvalid(entries(ith_entry).Figure)
                % (the outer size, title bar and frame included: the inner
                % size left the title bars overlapping; T101, Sean 23:21)
                entries(ith_entry).Figure.OuterPosition = positions(ith_entry,:);
            end
        end
        % (every window brought to the front, the main window last: one
        % was left behind other programs; T108, Sean 23:58)
        for ith_entry = numel(entries):-1:1
            if isvalid(entries(ith_entry).Figure) && options.FlagVisible
                figure(entries(ith_entry).Figure);
            end
        end
        setHint(sprintf('Arranged %d window(s): %s.', numel(entries), char(layoutName)));
    end

    function setStartWith(value)
        try
            setpref('CarMesh3D', 'MainStartWith', char(value));
        catch
        end
    end

    function onKey(~, event)
        if strcmp(event.Key, 'escape') && isempty(event.Modifier)
            setHint('');
        end
    end

    function closeWindow()
        % Closes every window opened from here (each asks about its own
        % unsaved changes; a cancel keeps this window open), saves the
        % view, and closes
        if ~isvalid(figureHandle)
            return;
        end
        layoutNow = currentLayout();   % (before any window closes)
        if ~closeEditors(true, true)
            return;
        end
        writeLayout(layoutNow);
        saveView();
        closeViewers();
        if isequal(getappdata(groot, 'CarMesh3D_mainWindow'), figureHandle)
            rmappdata(groot, 'CarMesh3D_mainWindow');
        end
        delete(figureHandle);
    end
end % Ends main function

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

%% fcn_INTERNAL_marks
function [marks, texts] = fcn_INTERNAL_marks(workFolder, vehicleFiles, workFiles, changed)
% Each step's mark ('done', 'outOfDate', 'notDone', 'cannotStart', or ''
% for none) and a short status, from the working copy's files (rule G40:
% the item's data is the truth)
marks = repmat({''}, 1, 10);
texts = repmat({''}, 1, 10);
ID = vehicleFiles.ID;
timeOf = @(file) fcn_INTERNAL_time(fullfile(workFolder, file));
meshTime = fcn_INTERNAL_time(workFiles.MeshFile);
labelsTime = timeOf(sprintf('labelEdits_%s.mat', ID));
flipsTime = timeOf(sprintf('faceFlips_%s.mat', ID));
lampTime = timeOf(sprintf('lampFunctions_%s.csv', ID));
scriptTime = fcn_INTERNAL_time(workFiles.ScriptFile);
flagMesh = ~isnan(meshTime);

% 0 Vehicle
marks{1} = 'done';
texts{1} = vehicleFiles.Name;

% 1 Import, 2 First labels (the import report's gate)
if ~flagMesh
    marks{2} = 'cannotStart';
    texts{2} = 'No mesh yet: build it (step 4).';
    marks{3} = 'notDone';
else
    [flagGate, gateText] = fcn_INTERNAL_gate(workFiles.MeshFile, meshTime);
    marks{2} = fcn_INTERNAL_pick(flagGate, 'done', 'notDone');
    texts{2} = gateText;
    marks{3} = marks{2};
    texts{3} = fcn_INTERNAL_pick(flagGate, 'Lamps and glass are told apart.', 'Paint the lamps and the glass apart from the body.');
end

% 3 Face directions: saved after the last change to the labels
if isnan(flipsTime)
    marks{4} = 'notDone';
    texts{4} = 'No face flips saved yet (none may be needed).';
elseif ~isnan(labelsTime) && labelsTime > flipsTime
    marks{4} = 'outOfDate';
    texts{4} = 'The labels changed after the face flips were saved.';
else
    marks{4} = 'done';
    texts{4} = 'Face flips saved.';
end

% 4 Build: current while its inputs hold what they held at the last build
% (D003, Q126 A: by what the files hold, not their times)
newestEdit = max([labelsTime, flipsTime, scriptTime], [], 'omitnan');
if ~flagMesh
    marks{5} = 'notDone';
    texts{5} = 'Not built yet.';
else
    changedInputs = fcn_INTERNAL_changedInputs(workFolder, vehicleFiles.Folder, ID, changed, meshTime, newestEdit);
    if isempty(changedInputs)
        marks{5} = 'done';
        texts{5} = sprintf('Built %s.', char(datetime(meshTime, 'ConvertFrom', 'datenum', 'Format', 'yyyy-MM-dd HH:mm')));
    else
        marks{5} = 'outOfDate';
        texts{5} = sprintf('Changed since the last build: %s. Build again.', strjoin(changedInputs, ', '));
    end
end

% 5 Full labels: every lamp face has a kind
if ~flagMesh
    marks{6} = 'cannotStart';
    texts{6} = 'Build the mesh first (step 4).';
else
    [marks{6}, texts{6}] = fcn_INTERNAL_lampKinds(workFiles.MeshFile);
end

% 6 Lamp functions: current while the file names the lamp units the labels
% give, no more and no fewer (W022, D003: by what the files hold, not
% their times; a repaint that keeps every lamp leaves them current)
if ~flagMesh
    marks{7} = 'cannotStart';
    texts{7} = 'Build the mesh first (step 4).';
elseif isnan(lampTime)
    marks{7} = 'notDone';
    texts{7} = 'No lamp functions saved yet.';
else
    [newUnits, goneUnits, flagKnown] = fcn_INTERNAL_lampUnitChanges(workFolder, ID);
    if ~flagKnown
        % (the units could not be found: the file times decide, as before)
        if lampTime < meshTime && ~isnan(labelsTime) && labelsTime > lampTime
            marks{7} = 'outOfDate';
            texts{7} = 'The labels changed after the lamp functions were saved.';
        else
            marks{7} = 'done';
            texts{7} = 'Lamp functions saved.';
        end
    elseif isempty(newUnits) && isempty(goneUnits)
        marks{7} = 'done';
        texts{7} = 'Lamp functions saved, for every lamp.';
    else
        parts = {};
        if ~isempty(newUnits)
            parts{end+1} = sprintf('new lamp(s) with no functions: %s', strjoin(newUnits, ', '));
        end
        if ~isempty(goneUnits)
            parts{end+1} = sprintf('lamp(s) no longer in the labels: %s', strjoin(goneUnits, ', '));
        end
        marks{7} = 'outOfDate';
        texts{7} = sprintf('The lamps changed: %s. Wire the lamps again and save.', strjoin(parts, '; '));
    end
end

% 7 Checks (no mark of its own)
if ~flagMesh
    marks{8} = 'cannotStart';
    texts{8} = 'Build the mesh first.';
end

% 8 V&V
if ~flagMesh
    marks{9} = 'cannotStart';
    texts{9} = 'Build the mesh first (step 4).';
else
    reviewFiles = [dir(fullfile(workFolder, '*review*')); dir(fullfile(workFolder, 'checks', 'review_*.mat'))];
    if isempty(reviewFiles)
        marks{9} = 'notDone';
        texts{9} = 'Not reviewed yet.';
    elseif max([reviewFiles.datenum]) < meshTime && ~fcn_INTERNAL_reviewMatches(workFolder, ID, meshTime)
        % (a review saved before the last build still holds when every
        % answer's fingerprint matches the mesh as it is now: W013)
        marks{9} = 'outOfDate';
        texts{9} = 'The mesh changed after the review.';
    else
        marks{9} = 'done';
        texts{9} = 'Reviewed.';
    end
end

% 9 Commit
if isempty(changed)
    marks{10} = 'done';
    texts{10} = 'Nothing to commit.';
else
    marks{10} = 'notDone';
    texts{10} = sprintf('%d file(s) not committed.', numel(changed));
end
end % Ends fcn_INTERNAL_marks

%% fcn_INTERNAL_lampUnitChanges
function [newUnits, goneUnits, flagKnown] = fcn_INTERNAL_lampUnitChanges(workFolder, ID)
% The lamp units the labels give that the lamp-functions file does not
% name (newUnits), and the ones it names that the labels no longer give
% (goneUnits), as the Wire the Lamps window finds them
% (fcn_CarMesh3D_lampFunctions: its info.Added and info.Dropped). flagKnown
% is false when they could not be found. Worked out once per state of the
% files it reads (the labels, the raw mesh, the lamp functions), so the
% window's many refreshes cost nothing more (W022).
persistent kept
if isempty(kept)
    kept = containers.Map('KeyType', 'char', 'ValueType', 'any');
end
key = workFolder;
for fileName = {sprintf('labelEdits_%s.mat', ID), sprintf('rawMesh_%s.mat', ID), sprintf('lampFunctions_%s.csv', ID)}
    info = dir(fullfile(workFolder, fileName{1}));
    if isscalar(info)
        key = sprintf('%s|%s|%.10f|%d', key, fileName{1}, info.datenum, info.bytes);
    else
        key = sprintf('%s|%s|none', key, fileName{1});
    end
end
if isKey(kept, key)
    answer = kept(key);
else
    answer = struct('New', {{}}, 'Gone', {{}}, 'Known', false);
    oldWarning = warning('off', 'CarMesh3D:lampFunctionsDropped');   % (said here, in the status)
    try
        [~, ~, unitInfo] = fcn_CarMesh3D_lampFunctions(workFolder, FigNum=-1);
        answer = struct('New', {cellstr(unitInfo.Added)}, 'Gone', {cellstr(unitInfo.Dropped)}, 'Known', unitInfo.FromFile);
    catch
        % (not known: the caller falls back to the file times)
    end
    warning(oldWarning);
    if kept.Count > 50
        remove(kept, kept.keys);   % (a session's worth; never grows without end)
    end
    kept(key) = answer;
end
newUnits = reshape(answer.New, 1, []);
goneUnits = reshape(answer.Gone, 1, []);
flagKnown = answer.Known;
end % Ends fcn_INTERNAL_lampUnitChanges

%% fcn_INTERNAL_changedInputs
function changedWords = fcn_INTERNAL_changedInputs(workFolder, vehicleFolder, ID, changed, meshTime, newestEdit)
% Which of the build's inputs hold something other than they held at the
% last build, in words ({} when none: the build is current). D003, Q126 A.
% The last build's record is checks\buildInputs_<ID>.mat. A vehicle built
% before that record existed has none: it counts as current when its
% inputs and its mesh are the vehicle's committed ones (as committed, so
% as built), and otherwise the file times decide, as they did before.
words = struct('Labels', 'the labels', 'Flips', 'the face flips', 'Script', 'the script', ...
    'Parameters', 'the parameters', 'RawMesh', 'the raw mesh');
kinds = fieldnames(words);
changedWords = {};
nowInputs = fcn_INTERNAL_buildInputs(workFolder, ID);
record = [];
recordFile = fullfile(workFolder, 'checks', sprintf('buildInputs_%s.mat', ID));
if isfile(recordFile)
    try
        saved = load(recordFile, 'buildInputs');
        record = saved.buildInputs;
    catch
        record = [];   % (an unreadable record counts as none)
    end
end
if isempty(record)
    if any(strcmp(changed, sprintf('vehicleMesh_%s.mat', ID)))
        % (built here before the record existed: the file times decide)
        if ~isnan(newestEdit) && newestEdit > meshTime
            changedWords = {'edits were saved after it'};
        end
        return;
    end
    record = fcn_INTERNAL_buildInputs(vehicleFolder, ID);   % (the committed mesh's inputs)
end
for ith_kind = 1:numel(kinds)
    if ~isfield(record, kinds{ith_kind}) || ~strcmp(nowInputs.(kinds{ith_kind}), record.(kinds{ith_kind}))
        changedWords{end+1} = words.(kinds{ith_kind}); %#ok<AGROW>
    end
end
end % Ends fcn_INTERNAL_changedInputs

%% fcn_INTERNAL_buildInputs
function inputs = fcn_INTERNAL_buildInputs(folder, ID)
% What the build reads, one fingerprint per input ('' when its file is
% missing): the label edits, the face flips, the script's text, the
% vehicle's parameters and the raw mesh (D003, Q126 A)
inputs = struct('Labels', fcn_INTERNAL_fileFingerprint(fullfile(folder, sprintf('labelEdits_%s.mat', ID)), 'data'), ...
    'Flips', fcn_INTERNAL_fileFingerprint(fullfile(folder, sprintf('faceFlips_%s.mat', ID)), 'flips'), ...
    'Script', fcn_INTERNAL_fileFingerprint(fullfile(folder, sprintf('script_CarMesh3D_vehicle_%s.m', ID)), 'text'), ...
    'Parameters', fcn_INTERNAL_fileFingerprint(fullfile(folder, sprintf('vehicleParameters_%s.mat', ID)), 'data'), ...
    'RawMesh', fcn_INTERNAL_fileFingerprint(fullfile(folder, sprintf('rawMesh_%s.mat', ID)), 'data'));
end % Ends fcn_INTERNAL_buildInputs

%% fcn_INTERNAL_fileFingerprint
function fingerprint = fcn_INTERNAL_fileFingerprint(fileName, kind)
% The fingerprint of what a file holds (fcn_CarMesh3D_fingerprint), not of
% the file: saving the same values again, copying, or a git pull gives the
% same fingerprint. kind: 'text' (a script: its text, line endings
% ignored), 'data' (a .mat file: each variable's values), or 'flips' (the
% face flips: their faces and directions, not who saved them or when).
% Each fingerprint is kept while the file's time and size stay the same,
% so the window's many refreshes read each file only once.
persistent kept
if isempty(kept)
    kept = containers.Map('KeyType', 'char', 'ValueType', 'any');
end
fingerprint = '';
if ~isfile(fileName)
    return;
end
info = dir(fileName);
key = sprintf('%s|%s|%.10f|%d', kind, fileName, info.datenum, info.bytes);
if isKey(kept, key)
    fingerprint = kept(key);
    return;
end
try
    if strcmp(kind, 'text')
        fingerprint = fcn_CarMesh3D_fingerprint(strrep(fileread(fileName), char(13), ''));
    else
        contents = load(fileName);
        if strcmp(kind, 'flips') && isfield(contents, 'faceFlips') && isstruct(contents.faceFlips)
            contents.faceFlips = rmfield(contents.faceFlips, intersect(fieldnames(contents.faceFlips), {'Who', 'SavedOn'}));
        end
        % (each variable by its name and its values; getByteStreamFromArray
        % turns any MATLAB value, a table or a structure too, into its
        % bytes, the same for the same values)
        names = sort(fieldnames(contents));
        parts = cell(1, 2*numel(names));
        for ith_name = 1:numel(names)
            parts{2*ith_name - 1} = names{ith_name};
            parts{2*ith_name} = getByteStreamFromArray(contents.(names{ith_name}));
        end
        fingerprint = fcn_CarMesh3D_fingerprint(parts);
    end
catch
    % (unreadable: the file's bytes, so a change still shows)
    fileID = fopen(fileName, 'r');
    bytes = fread(fileID, Inf, '*uint8');
    fclose(fileID);
    fingerprint = fcn_CarMesh3D_fingerprint(bytes);
end
if kept.Count > 200
    remove(kept, kept.keys);   % (a session's worth; never grows without end)
end
kept(key) = fingerprint;
end % Ends fcn_INTERNAL_fileFingerprint

%% fcn_INTERNAL_writeBuildInputs
function fcn_INTERNAL_writeBuildInputs(folder, ID)
% The record of what a build read: checks\buildInputs_<ID>.mat (D003)
buildInputs = fcn_INTERNAL_buildInputs(folder, ID);
buildInputs.BuiltAt = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')); %#ok<STRNU>
checksFolder = fullfile(folder, 'checks');
if ~isfolder(checksFolder)
    mkdir(checksFolder);
end
save(fullfile(checksFolder, sprintf('buildInputs_%s.mat', ID)), 'buildInputs');
end % Ends fcn_INTERNAL_writeBuildInputs

%% fcn_INTERNAL_reviewMatches
function flagMatches = fcn_INTERNAL_reviewMatches(workFolder, ID, meshTime)
% True when every answered question of the V&V review still has the
% fingerprint of the data as it is now: a rebuild that changed nothing an
% answer rested on leaves the review current (W013). The gates' own
% answers in the same file are judged by their gates, not here. Worked
% out once per review file and mesh time.
persistent kept
if isempty(kept)
    kept = containers.Map('KeyType', 'char', 'ValueType', 'logical');
end
flagMatches = false;
reviewFile = fullfile(workFolder, 'checks', sprintf('review_%s.mat', ID));
if ~isfile(reviewFile)
    return;
end
info = dir(reviewFile);
key = sprintf('%s|%.10f|%.10f', reviewFile, info.datenum, meshTime);
if isKey(kept, key)
    flagMatches = kept(key);
    return;
end
try
    saved = load(reviewFile, 'vvAnswers');
    answers = saved.vvAnswers;
    checkList = fcn_CarMesh3D_reviewChecks(FigNum=-1);
    numChecked = 0;
    flagMatches = true;
    for ith_row = 1:height(answers)
        match = find(string(checkList.Key) == answers.Assessment(ith_row), 1);
        if answers.Status(ith_row) ~= "answered" || isempty(match)
            continue;
        end
        result = checkList.Function{match}(workFolder, Mode='fingerprint', Key=char(answers.Key(ith_row)), FigNum=-1);
        numChecked = numChecked + 1;
        if string(result.Fingerprint) ~= answers.Fingerprint(ith_row)
            flagMatches = false;
            break;
        end
    end
    flagMatches = flagMatches && numChecked > 0;
catch
    flagMatches = false;
end
if kept.Count > 200
    remove(kept, kept.keys);
end
kept(key) = flagMatches;
end % Ends fcn_INTERNAL_reviewMatches

%% fcn_INTERNAL_approved
function flagApproved = fcn_INTERNAL_approved(workFolder, ID)
% True when the V&V review's decision is Approve (the sign-off gate, D004)
flagApproved = false;
reviewFile = fullfile(workFolder, 'checks', sprintf('review_%s.mat', ID));
if ~isfile(reviewFile)
    return;
end
try
    saved = load(reviewFile, 'vvSummary');
    flagApproved = isfield(saved, 'vvSummary') && isstruct(saved.vvSummary) && isfield(saved.vvSummary, 'Decision') ...
        && strcmpi(saved.vvSummary.Decision, 'Approve');
catch
end
end % Ends fcn_INTERNAL_approved

%% fcn_INTERNAL_gateOne
function gateOne = fcn_INTERNAL_gateOne(workFolder, workFiles, flagMesh)
% The first gate, "Are lamps and glass labeled?". The gate is one
% assessment function (Q116, Sean 2026-11-27 21:48: the main window only
% routes): fcn_CarMesh3D_assess_lampsAndGlass gives the automatic half
% (Mode='check') and the fingerprint the person's answer must match; the
% answer is read from the vehicle's review file. It passes when both say
% yes.
gateOne = struct('Auto', false, 'Human', '', 'Mark', 'notDone', 'Text', '', 'Who', '');
if ~flagMesh
    gateOne.Mark = 'cannotStart';
    gateOne.Text = 'No mesh yet.';
    return;
end
autoText = '';
human = 'not answered yet (Check)';
try
    checked = fcn_CarMesh3D_assess_lampsAndGlass(workFolder, Mode='check');
    gateOne.Auto = checked.Pass;
    autoText = checked.CheckText;
    reviewFile = fullfile(workFiles.ChecksFolder, sprintf('review_%s.mat', workFiles.ID));
    if isfile(reviewFile)
        saved = load(reviewFile, 'vvAnswers');
        row = find(saved.vvAnswers.Key == "lampsAndGlass" & strlength(saved.vvAnswers.Answer) > 0, 1);
        if ~isempty(row)
            if strcmp(char(saved.vvAnswers.Fingerprint(row)), checked.Fingerprint)
                gateOne.Human = char(saved.vvAnswers.Answer(row));
                human = sprintf('you answered %s', gateOne.Human);
                gateOne.Who = fcn_INTERNAL_answeredBy(saved.vvAnswers, row);
            else
                gateOne.Human = 'stale';
                human = 'your answer is out of date: the labels changed since (Check again)';
            end
        end
    end
catch checkError
    autoText = sprintf('the check could not run: %s', checkError.message);
end
% (what the check found, then the person's answer: idea 8 of 2026-11-28
% 09:41, Sean 09:44)
autoWords = fcn_INTERNAL_pick(gateOne.Auto, 'Automatic check passed', 'Automatic check <font color="#b00000">not passed</font>');
if isempty(autoText)
    gateOne.Text = sprintf('%s; %s.', autoWords, human);
else
    gateOne.Text = sprintf('%s; %s.', autoText, human);
    if ~gateOne.Auto
        gateOne.Text = sprintf('%s: %s', autoWords, gateOne.Text);
    end
end
if gateOne.Auto && strcmp(gateOne.Human, 'Yes')
    gateOne.Mark = 'done';
elseif strcmp(gateOne.Human, 'No') || (~gateOne.Auto && ~isempty(gateOne.Human))
    gateOne.Mark = 'failed';
elseif strcmp(gateOne.Human, 'stale')
    gateOne.Mark = 'outOfDate';
end
end % Ends fcn_INTERNAL_gateOne

%% fcn_INTERNAL_answeredBy
function whoText = fcn_INTERNAL_answeredBy(answers, row)
% ' by SBB on 2026-11-28 09:12', from the review record's columns, if kept
whoText = '';
try
    names = answers.Properties.VariableNames;
    whoColumn = names(ismember(names, {'Reviewer', 'Initials', 'Who'}));
    whenColumn = names(ismember(names, {'AnsweredOn', 'Time', 'When', 'Date'}));
    if ~isempty(whoColumn)
        whoText = sprintf(' by %s', char(string(answers.(whoColumn{1})(row))));
    end
    if ~isempty(whenColumn)
        whoText = sprintf('%s on %s', whoText, char(string(answers.(whenColumn{1})(row))));
    end
catch
end
end % Ends fcn_INTERNAL_answeredBy

%% fcn_INTERNAL_retitle
function fcn_INTERNAL_retitle(childFigure, name)
% A window opened for a row is titled by the row (the painter is "Mark
% Lamps and Glass" or "Name Each Lamp"; the V&V window "Validate Import")
try
    if isappdata(childFigure, 'CarMesh3D_shellSetTitle')
        % (a window in the shared frame: its title, keeping "— vehicle")
        setTitle = getappdata(childFigure, 'CarMesh3D_shellSetTitle');
        setTitle(name);
    else
        childFigure.Name = name;
        titleLabel = findall(childFigure, 'Tag', 'titleBarTitle');
        if ~isempty(titleLabel)
            titleLabel(1).Text = name;
        end
    end
catch
end
end % Ends fcn_INTERNAL_retitle

%% fcn_INTERNAL_gate
function [flagGate, gateText] = fcn_INTERNAL_gate(meshFile, meshTime)
% The import report's gate, kept until the mesh file changes (it takes a
% few seconds on a large mesh, and the marks are refreshed often)
persistent lastFile lastTime lastGate lastText
if isequal(lastFile, meshFile) && isequal(lastTime, meshTime)
    flagGate = lastGate;
    gateText = lastText;
    return;
end
flagGate = false;
gateText = '';
try
    loaded = load(meshFile, 'vehicleMesh');
    report = fcn_CarMesh3D_importReport(loaded.vehicleMesh, FigNum=-1);
    flagGate = report.Gate;
    gateText = report.GateText;
catch
end
lastFile = meshFile;
lastTime = meshTime;
lastGate = flagGate;
lastText = gateText;
end % Ends fcn_INTERNAL_gate

%% fcn_INTERNAL_lampKinds
function [mark, text] = fcn_INTERNAL_lampKinds(meshFile)
% Every face labeled as a lamp part has a lamp kind
mark = 'notDone';
text = 'Paint which lamp is which.';
try
    loaded = load(meshFile, 'vehicleMesh');
    vehicleMesh = loaded.vehicleMesh;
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
end % Ends fcn_INTERNAL_lampKinds

%% fcn_INTERNAL_changedFiles
function files = fcn_INTERNAL_changedFiles(workFolder, vehicleFolder)
% The working copy's files (not its cache) that are new or differ from the
% vehicle's, as paths relative to the folder. The change log and the
% build log do not count.
files = {};
if ~isfolder(workFolder)
    return;
end
listing = dir(fullfile(workFolder, '**', '*'));
listing = listing(~[listing.isdir]);
for ith_file = 1:numel(listing)
    fullName = fullfile(listing(ith_file).folder, listing(ith_file).name);
    relative = fullName(numel(workFolder) + 2:end);
    if startsWith(relative, ['cache' filesep]) || startsWith(listing(ith_file).name, 'meshHistory_') ...
            || strcmp(listing(ith_file).name, 'buildLog.txt')
        continue;
    end
    other = fullfile(vehicleFolder, relative);
    if ~isfile(other) || ~fcn_INTERNAL_sameFile(fullName, other)
        files{end+1} = relative; %#ok<AGROW>
    end
end
end % Ends fcn_INTERNAL_changedFiles

%% fcn_INTERNAL_sameFile
function flagSame = fcn_INTERNAL_sameFile(fileA, fileB)
infoA = dir(fileA);
infoB = dir(fileB);
flagSame = false;
if infoA.bytes ~= infoB.bytes
    return;
end
fidA = fopen(fileA, 'r');
bytesA = fread(fidA, Inf, '*uint8');
fclose(fidA);
fidB = fopen(fileB, 'r');
bytesB = fread(fidB, Inf, '*uint8');
fclose(fidB);
flagSame = isequal(bytesA, bytesB);
end % Ends fcn_INTERNAL_sameFile

%% fcn_INTERNAL_time
function timeValue = fcn_INTERNAL_time(fileName)
timeValue = NaN;
if ~isempty(fileName) && isfile(fileName)
    info = dir(fileName);
    timeValue = info.datenum;
end
end % Ends fcn_INTERNAL_time

%% fcn_INTERNAL_pick
function value = fcn_INTERNAL_pick(flag, valueTrue, valueFalse)
if flag
    value = valueTrue;
else
    value = valueFalse;
end
end % Ends fcn_INTERNAL_pick

%% fcn_INTERNAL_makeWorkingCopy
function fcn_INTERNAL_makeWorkingCopy(vehicleFolder, workFolder)
% A working copy: the vehicle's folder copied whole (its edits, its script,
% and its built mesh for the viewers); the download stays where it is
parentFolder = fileparts(workFolder);
if ~isfolder(parentFolder)
    mkdir(parentFolder);
end
[flagCopied, message] = copyfile(vehicleFolder, workFolder);
if ~flagCopied
    error('CarMesh3D:workingCopy', 'The vehicle''s folder could not be copied to %s:\n%s', workFolder, message);
end
end % Ends fcn_INTERNAL_makeWorkingCopy

%% fcn_INTERNAL_setAside
function fcn_INTERNAL_setAside(workFolder)
% An unfinished working copy set aside, untouched inside (Resume=false)
newName = sprintf('%s_setAside_%s', workFolder, char(datetime('now', 'Format', 'yyyy_MM_dd_HHmmss')));
[flagMoved, message] = movefile(workFolder, newName);
if ~flagMoved
    error('CarMesh3D:setAside', 'The working copy could not be set aside (is a file in it open?):\n%s\n%s', workFolder, message);
end
end % Ends fcn_INTERNAL_setAside

%% fcn_INTERNAL_remove
function fcn_INTERNAL_remove(folder)
% A working copy removed: to the Recycle Bin on Windows, else deleted
if ~isfolder(folder)
    return;
end
if ispc
    try
        NET.addAssembly('Microsoft.VisualBasic');
        Microsoft.VisualBasic.FileIO.FileSystem.DeleteDirectory(folder, ...
            Microsoft.VisualBasic.FileIO.UIOption.OnlyErrorDialogs, Microsoft.VisualBasic.FileIO.RecycleOption.SendToRecycleBin);
        return;
    catch
    end
end
rmdir(folder, 's');
end % Ends fcn_INTERNAL_remove

%% fcn_INTERNAL_writeText
function fcn_INTERNAL_writeText(fileName, textIn)
fid = fopen(fileName, 'w');
if fid > 0
    fwrite(fid, textIn);
    fclose(fid);
end
end % Ends fcn_INTERNAL_writeText

%% fcn_INTERNAL_fraction
function fraction = fcn_INTERNAL_fraction(position, screen)
% A window's place as fractions of the screen, so a view scales to another
fraction = [(position(1) - screen(1))/screen(3), (position(2) - screen(2))/screen(4), position(3)/screen(3), position(4)/screen(4)];
end % Ends fcn_INTERNAL_fraction

%% fcn_INTERNAL_fromFraction
function position = fcn_INTERNAL_fromFraction(fraction, screen)
% A remembered place back in pixels on this screen, kept on the screen
position = [screen(1) + fraction(1)*screen(3), screen(2) + fraction(2)*screen(4), fraction(3)*screen(3), fraction(4)*screen(4)];
position(3:4) = max(position(3:4), [300 200]);
% (a place on any of this computer's screens is kept as it is; only a
% place on no screen is pulled onto the main one. The screen used for
% the fractions is the first screen only, so a window on a second screen
% was pulled back onto the first every time it reopened: T101, Sean
% 23:21, "the menu drifts after reopening into the left screen")
monitors = get(groot, 'MonitorPositions');
center = position(1:2) + position(3:4)/2;
onAScreen = any(center(1) >= monitors(:,1) & center(1) <= monitors(:,1) + monitors(:,3) - 1 & ...
    center(2) >= monitors(:,2) & center(2) <= monitors(:,2) + monitors(:,4) - 1);
if ~onAScreen
    position(1) = min(max(position(1), screen(1)), screen(1) + screen(3) - 100);
    position(2) = min(max(position(2), screen(2)), screen(2) + screen(4) - 100);
end
end % Ends fcn_INTERNAL_fromFraction

%% fcn_INTERNAL_freeFigure
function figureNumber = fcn_INTERNAL_freeFigure()
figureNumber = 7001;
while ishandle(figureNumber)
    figureNumber = figureNumber + 1;
end
end % Ends fcn_INTERNAL_freeFigure

%% fcn_INTERNAL_askFigure
function askFigure = fcn_INTERNAL_askFigure()
% (a small window to hold a question asked before the main window exists)
askFigure = uifigure('Name', 'fcn_CarMesh3D_main', 'Position', [200 300 420 160]);
end % Ends fcn_INTERNAL_askFigure

%% fcn_INTERNAL_selectStartWith
function fcn_INTERNAL_selectStartWith(group)
startWith = 'default';
try
    if ispref('CarMesh3D', 'MainStartWith')
        startWith = getpref('CarMesh3D', 'MainStartWith');
    end
catch
end
buttons = group.Children;
for ith_button = 1:numel(buttons)
    if strcmp(buttons(ith_button).UserData, startWith)
        group.SelectedObject = buttons(ith_button);
    end
end
end % Ends fcn_INTERNAL_selectStartWith

%% fcn_INTERNAL_helpText
function textOut = fcn_INTERNAL_helpText()
textOut = ['<b>The process</b><br>Work down the steps. Each step has a mark beside its button:<br>' ...
    '&#9679; done (its work is saved) &nbsp; &#8635; needs doing again (something before it changed) &nbsp; ' ...
    '&#9675; not done &nbsp; &#8856; cannot start yet (its tooltip says why)<br>' ...
    'and under it a check, a question with its mark: <font color="#1f8c33">&#10004;</font> Yes (passed) &nbsp; ' ...
    '<font color="#bf1a1a">&#10008;</font> No (the fix is beside it) &nbsp; &#9675; not checked yet. ' ...
    'Only a check that passed is green.<br><br>' ...
    '<b>Why this order:</b> lamps and glass are painted first, because many downloads come ' ...
    'without them named, and the face directions use them (glass is seen through). The build then works out the ' ...
    'lamp covers and overlays from those. Then the full labels (which lamp is which), then which signals light ' ...
    'each lamp, then the review.<br><br>' ...
    '<b>The working copy</b><br>Every window opened here saves into a working copy of the vehicle, not into the ' ...
    'vehicle itself. Commit puts it into the vehicle''s folder; Discard throws it away. Closing this window keeps ' ...
    'it, to resume next time.<br><br>' ...
    '<b>Windows</b><br>One editing window at a time (painter, face directions, lamp functions); opening one ' ...
    'closes the V&amp;V window. Viewers (Checks): any number.'];
end % Ends fcn_INTERNAL_helpText

%% fcn_INTERNAL_markStyle
function [symbols, colors] = fcn_INTERNAL_markStyle(flagAction)
% The marks and their colours. Colour is kept for items of focus: a step
% that needs doing again is deep gray, not orange (Q118, Sean 2026-11-28
% 08:24). A green check means a gate answered Yes, nothing else: with
% flagAction true (a row's action mark), "done" is a gray dot, because it
% only says the step's file is saved (W002, Q123 A)
if nargin < 1
    flagAction = false;
end
symbols = struct('done', {char(10004)}, 'outOfDate', {char(8635)}, 'notDone', {char(9675)}, ...
    'cannotStart', {char(8856)}, 'failed', {char(10008)});
colors = struct('done', [0.12 0.55 0.2], 'outOfDate', [0.25 0.25 0.25], 'notDone', [0.5 0.5 0.5], ...
    'cannotStart', [0.7 0.7 0.7], 'failed', [0.75 0.1 0.1]);
if flagAction
    symbols.done = char(9679);
    colors.done = [0.4 0.4 0.4];
end
end % Ends fcn_INTERNAL_markStyle

%% fcn_INTERNAL_layoutNames
function names = fcn_INTERNAL_layoutNames()
% The window arrangements (the mockup of 2026-11-27; Sean 2026-11-28
% 08:09: every one offered, each user picks)
names = {'Flow left to right', 'Steps across the top', 'Even grid', 'Focus on the editor', ...
    'Work above, checks below', 'Cascade', 'Two screens', 'Side by side'};
end % Ends fcn_INTERNAL_layoutNames

%% fcn_INTERNAL_layoutChoice
function choice = fcn_INTERNAL_layoutChoice(names, flagVisible)
% The user's chosen arrangement (a preference on this computer; tests never
% read one)
choice = names{1};
if ~flagVisible
    return;
end
try
    if ispref('CarMesh3D', 'MainWindowLayout')
        saved = char(getpref('CarMesh3D', 'MainWindowLayout'));
        if any(strcmp(saved, names))
            choice = saved;
        end
    end
catch
end
end % Ends fcn_INTERNAL_layoutChoice

%% fcn_INTERNAL_arrange
function positions = fcn_INTERNAL_arrange(layoutName, kinds, screens)
% Where each window goes, [x y width height] per window, for an
% arrangement. kinds: the windows' kinds, the main window first ('main',
% then 'viewer', 'review', or an editor kind). screens: one row per screen
% [x y width height] (get(groot, 'MonitorPositions')).
screen = screens(1,:);
% (no gap between windows: each window's frame on Windows has an
% invisible border of about 7 pixels around its sides and bottom, part of
% its outer size, so windows set edge to edge showed gaps; the places are
% widened by it below. T108, Sean 2026-11-28 23:58)
margin = 0;
invisibleBorder = 7;
top = 40;   % (room for the taskbar and window frames)
area = [screen(1) + margin, screen(2) + top, screen(3) - 2*margin, screen(4) - top - margin];
numWindows = numel(kinds);
positions = zeros(numWindows, 4);
cell2pos = @(column, row, numColumns, numRows, box) [box(1) + (column-1)*box(3)/numColumns, ...
    box(2) + box(4) - row*box(4)/numRows, box(3)/numColumns - margin, box(4)/numRows - margin];
others = 2:numWindows;
flagEditor = ~strcmp(kinds, 'main') & ~strcmp(kinds, 'viewer');
switch layoutName
    case 'Flow left to right'
        positions(1,:) = [area(1), area(2), 0.25*area(3) - margin, area(4)];
        rest = [area(1) + 0.25*area(3), area(2), 0.75*area(3), area(4)];
        positions = fcn_INTERNAL_tile(positions, others, rest, cell2pos, true);
    case 'Steps across the top'
        positions(1,:) = [area(1), area(2) + 0.7*area(4), area(3), 0.3*area(4) - margin];
        rest = [area(1), area(2), area(3), 0.7*area(4)];
        positions = fcn_INTERNAL_tile(positions, others, rest, cell2pos, true);
    case 'Even grid'
        positions = fcn_INTERNAL_tile(positions, 1:numWindows, area, cell2pos, false);
    case 'Focus on the editor'
        positions(1,:) = [area(1), area(2), 0.2*area(3) - margin, area(4)];
        editorIndex = find(flagEditor, 1);
        restIndex = setdiff(others, editorIndex);
        if ~isempty(editorIndex)
            positions(editorIndex,:) = [area(1) + 0.2*area(3), area(2), 0.6*area(3) - margin, area(4)];
            rest = [area(1) + 0.8*area(3), area(2), 0.2*area(3), area(4)];
        else
            rest = [area(1) + 0.2*area(3), area(2), 0.8*area(3), area(4)];
        end
        for ith_window = 1:numel(restIndex)
            positions(restIndex(ith_window),:) = cell2pos(1, ith_window, 1, numel(restIndex), rest);
        end
    case 'Work above, checks below'
        upper = [1, find(flagEditor)];
        lower = setdiff(1:numWindows, upper);
        if isempty(lower)
            positions = fcn_INTERNAL_tile(positions, upper, area, cell2pos, true);
        else
            positions = fcn_INTERNAL_tile(positions, upper, [area(1), area(2) + 0.5*area(4), area(3), 0.5*area(4)], cell2pos, true);
            positions = fcn_INTERNAL_tile(positions, lower, [area(1), area(2), area(3), 0.5*area(4)], cell2pos, true);
        end
    case 'Cascade'
        windowSize = [0.6*area(3), 0.7*area(4)];
        for ith_window = 1:numWindows
            step = 36*(ith_window - 1);
            positions(ith_window,:) = [area(1) + step, area(2) + area(4) - windowSize(2) - step, windowSize];
        end
    case 'Two screens'
        if size(screens, 1) < 2
            positions = fcn_INTERNAL_arrange('Flow left to right', kinds, screens);
            return;
        end
        first = [1, find(flagEditor)];
        second = setdiff(1:numWindows, first);
        positions = fcn_INTERNAL_tile(positions, first, area, cell2pos, true);
        screenTwo = screens(2,:);
        areaTwo = [screenTwo(1) + margin, screenTwo(2) + top, screenTwo(3) - 2*margin, screenTwo(4) - top - margin];
        positions = fcn_INTERNAL_tile(positions, second, areaTwo, cell2pos, false);
    otherwise   % 'Side by side': the main window and the newest other one
        positions(1,:) = [area(1), area(2), 0.5*area(3) - margin, area(4)];
        for ith_window = others
            positions(ith_window,:) = [area(1) + 0.5*area(3), area(2), 0.5*area(3) - margin, area(4)];
        end
end
positions = positions + [-invisibleBorder, -invisibleBorder, 2*invisibleBorder, invisibleBorder];
positions = round(positions);
end % Ends fcn_INTERNAL_arrange

%% fcn_INTERNAL_tile
function positions = fcn_INTERNAL_tile(positions, indices, box, cell2pos, flagColumns)
% Windows tiled in a box: side by side in columns (flagColumns), or in an
% even grid
numTiles = numel(indices);
if numTiles == 0
    return;
end
if flagColumns
    numColumns = numTiles;
    numRows = 1;
    if numTiles > 3
        numColumns = ceil(numTiles/2);
        numRows = 2;
    end
else
    numColumns = ceil(sqrt(numTiles));
    numRows = ceil(numTiles/numColumns);
end
for ith_tile = 1:numTiles
    column = mod(ith_tile - 1, numColumns) + 1;
    row = floor((ith_tile - 1)/numColumns) + 1;
    positions(indices(ith_tile),:) = cell2pos(column, row, numColumns, numRows, box);
end
end % Ends fcn_INTERNAL_tile

%% fcn_INTERNAL_switchNote
function note = fcn_INTERNAL_switchNote(titleText, smallPrint, flagVisible)
% A short note when the vehicle changes (Sean, 2026-11-28 09:05): large
% text, small print under it; it closes itself after about 1.5 s, or at a
% click or a key. Never waits for an answer.
screen = get(groot, 'ScreenSize');
width = 460;
height = 120;
note = uifigure('Name', 'CarMesh3D', 'Tag', 'mainSwitchNote', 'Resize', 'off', 'Color', [1 1 1], ...
    'Position', [screen(1) + (screen(3) - width)/2, screen(2) + (screen(4) - height)/2, width, height], ...
    'Visible', matlab.lang.OnOffSwitchState(logical(flagVisible)));
grid = uigridlayout(note, [2 1], 'RowHeight', {44, '1x'}, 'Padding', [18 14 18 12], 'BackgroundColor', [1 1 1]);
uilabel(grid, 'Text', titleText, 'FontSize', 18, 'FontWeight', 'bold', 'Tag', 'mainSwitchTitle');
uilabel(grid, 'Text', smallPrint, 'FontSize', 11, 'FontColor', [0.4 0.4 0.4], 'WordWrap', 'on', ...
    'VerticalAlignment', 'top', 'Tag', 'mainSwitchSmall');
closeNote = @(~,~) delete(note);
set(note, 'WindowButtonDownFcn', closeNote, 'WindowKeyPressFcn', closeNote);
noteTimer = timer('StartDelay', 1.5, 'TimerFcn', @(source,~) fcn_INTERNAL_endNote(source, note));
start(noteTimer);
end % Ends fcn_INTERNAL_switchNote

%% fcn_INTERNAL_crashNote
function noteText = fcn_INTERNAL_crashNote(crashedWindows, flagResumed)
% The hint shown when CarMesh3D windows were left listed as open by a
% MATLAB that has since stopped (a crash; W018, D006): which windows,
% when they opened, and what was kept
names = regexprep({crashedWindows.Window}, '^fcn_CarMesh3D_', '');
[names, ~, nameIndex] = unique(names, 'stable');
counts = accumarray(nameIndex(:), 1);
for ith_name = 1:numel(names)
    if counts(ith_name) > 1
        names{ith_name} = sprintf('%s (%d)', names{ith_name}, counts(ith_name));
    end
end
opened = sort({crashedWindows.Opened});
noteText = sprintf(['<b>CarMesh3D did not close normally last time:</b> MATLAB stopped with %d window(s) open ' ...
    '(%s; the first opened %s). '], numel(crashedWindows), strjoin(names, ', '), opened{1});
if flagResumed
    noteText = [noteText 'The unfinished working copy was kept and is resumed here: look over its last saves, then Commit or Discard.'];
else
    noteText = [noteText 'This vehicle had no unsaved work to keep.'];
end
end % Ends fcn_INTERNAL_crashNote

%% fcn_INTERNAL_endNote
function fcn_INTERNAL_endNote(noteTimer, note)
try
    if isvalid(note)
        delete(note);
    end
catch
end
try
    stop(noteTimer);
    delete(noteTimer);
catch
end
end % Ends fcn_INTERNAL_endNote

%% fcn_INTERNAL_quietFolder
function quietFolder = fcn_INTERNAL_quietFolder(functionsFolder)
% The folder holding the quiet stand-in for figure (Utilities\quietFigures
% in the repo; beside this file in a development copy)
quietFolder = '';
candidates = {fullfile(fileparts(functionsFolder), 'Utilities', 'quietFigures'), fullfile(functionsFolder, 'quietFigures')};
for ith_candidate = 1:numel(candidates)
    if isfile(fullfile(candidates{ith_candidate}, 'figure.m'))
        quietFolder = candidates{ith_candidate};
        return;
    end
end
end % Ends fcn_INTERNAL_quietFolder

%% fcn_INTERNAL_endQuiet
function fcn_INTERNAL_endQuiet(quietFolder, figuresBefore, visibleBefore)
% The stand-in off the path again; new windows shown again; the build's
% windows deleted
if nargin > 2 && ~isempty(visibleBefore)
    set(groot, 'DefaultFigureVisible', visibleBefore);
end
if ~isempty(quietFolder)
    try
        rmpath(quietFolder);
    catch
    end
end
try
    newFigures = setdiff(findall(groot, 'Type', 'figure'), figuresBefore);
    newFigures = newFigures(isvalid(newFigures) & ~strcmp(get(newFigures, 'Tag'), 'carMesh3DLoading'));
    delete(newFigures);
catch
end
end % Ends fcn_INTERNAL_endQuiet

%% fcn_INTERNAL_buildWord
function text = fcn_INTERNAL_buildWord(flagBuilt, flagStopped)
if flagBuilt
    text = 'built';
elseif flagStopped
    text = 'stopped';
else
    text = 'failed';
end
end % Ends fcn_INTERNAL_buildWord

%% fcn_INTERNAL_runBuild
function [flagBuilt, failText, flagStopped] = fcn_INTERNAL_runBuild(figureHandle, functionsFolder, scriptFile, logFile, flagVisible)
% The vehicle's script run in a second MATLAB with no window (Windows),
% this MATLAB's path given to it, and its plot windows never shown (hidden
% by default, and the quiet stand-in for figure first on its path; not
% -noFigureWindows, under which the build's label picture cannot be made).
% The second MATLAB has no window of its own (CreateNoWindow). Meanwhile a progress box in the main window: the step
% from the build's log, a bar against the last build's time, the time so
% far, and "Stop the build" (T110, Sean 2026-11-30 08:23). The log is
% copied to the working copy's buildLog.txt at the end.
flagBuilt = false;
flagStopped = false;
failText = '';
runFolder = tempname;
mkdir(runFolder);
runCleanup = onCleanup(@() fcn_INTERNAL_removeRunFolder(runFolder));
savedPath = path;
pathFile = fullfile(runFolder, 'buildPath.mat');
save(pathFile, 'savedPath');
runLog = fullfile(runFolder, 'buildLog.txt');
quote = @(text) strrep(char(text), '''', '''''');
quietFolder = fcn_INTERNAL_quietFolder(functionsFolder);
runnerText = sprintf(['load(''%s'', ''savedPath'');\npath(savedPath);\n' ...
    'set(groot, ''DefaultFigureVisible'', ''off'');\n' ...
    'if ~isempty(''%s''), warning(''off'', ''MATLAB:dispatcher:nameConflict''); addpath(''%s'', ''-begin''); end\n' ...
    'run(''%s'');\n'], ...
    quote(pathFile), quote(quietFolder), quote(quietFolder), quote(scriptFile));
fcn_INTERNAL_writeText(fullfile(runFolder, 'carMesh3DBuildRunner.m'), runnerText);
expected = 240;
try
    if ispref('CarMesh3D', 'MainLastBuildSeconds')
        expected = max(30, getpref('CarMesh3D', 'MainLastBuildSeconds'));
    end
catch
end
startTime = datetime('now');
startClock = tic;
box = [];
if flagVisible && ~isempty(figureHandle) && isvalid(figureHandle)
    figure(figureHandle);
    box = uiprogressdlg(figureHandle, 'Title', 'Building the mesh', 'Value', 0, ...
        'Message', 'Starting a MATLAB for the build (about 15 s) ...', 'Cancelable', 'on', 'CancelText', 'Stop the build');
    drawnow;
end
boxCleanup = onCleanup(@() fcn_INTERNAL_closeProgress(box));
% (started through cmd so that what the build prints, warnings too, goes
% to files: with nowhere to write, the first warning ended the build with
% "iostream stream error", as in Claude's hidden tests on 2026-11-28)
exe = fullfile(matlabroot, 'bin', 'win64', 'MATLAB.exe');
commandText = sprintf('/c ""%s" -nosplash -sd "%s" -batch "carMesh3DBuildRunner" -logfile "%s" > "%s" 2> "%s""', ...
    exe, runFolder, runLog, fullfile(runFolder, 'out.txt'), fullfile(runFolder, 'err.txt'));
startInfo = System.Diagnostics.ProcessStartInfo('cmd.exe', commandText);
startInfo.UseShellExecute = false;
startInfo.CreateNoWindow = true;
process = System.Diagnostics.Process.Start(startInfo);
stepText = 'Starting a MATLAB for the build (about 15 s)';
while ~process.HasExited
    if ~isempty(box) && isvalid(box) && box.CancelRequested
        [~, ~] = system(sprintf('taskkill /T /F /PID %d', process.Id));
        flagStopped = true;
        break;
    end
    stepText = fcn_INTERNAL_buildStep(runLog, stepText);
    elapsed = toc(startClock);
    if ~isempty(box) && isvalid(box)
        box.Value = min(0.95, elapsed/expected);
        box.Message = sprintf('%s\n%s so far; the last build took about %s. Started %s.\nYou can leave it: the main window shows the result when it is done.', ...
            stepText, fcn_INTERNAL_minutes(elapsed), fcn_INTERNAL_minutes(expected), char(startTime, 'HH:mm'));
    end
    pause(1);
end
process.WaitForExit(30000);
if ~flagStopped
    flagBuilt = process.HasExited && process.ExitCode == 0;
end
if isfile(runLog)
    copyfile(runLog, logFile, 'f');
else
    fcn_INTERNAL_writeText(logFile, 'The build MATLAB wrote no log.');
end
if ~flagBuilt && ~flagStopped
    failText = fcn_INTERNAL_buildError(logFile);
end
if ~isempty(box) && isvalid(box)
    box.Value = 1;
    box.Message = 'Opening the viewers again and checking the gates ...';
    drawnow;
end
end % Ends fcn_INTERNAL_runBuild

%% fcn_INTERNAL_buildStep
function stepText = fcn_INTERNAL_buildStep(runLog, stepText)
% The step, from the last of these lines the build's log has so far
try
    text = fileread(runLog);
catch
    return;
end
steps = {'Cache stage1_mesh', 'Step 1 of 4: making the mesh from the download (the longest step)'; ...
    'Finished mesh', 'Step 2 of 4: fitting the sizes and saving the mesh'; ...
    'vehicleLevels_', 'Step 3 of 4: the detail levels and the outline'; ...
    'vehicleOutline_', 'Step 4 of 4: the checks and their pictures'};
if strlength(text) > 0 && strcmp(stepText, 'Starting a MATLAB for the build (about 15 s)')
    stepText = 'Reading the vehicle''s files';
end
for ith_step = 1:size(steps, 1)
    if contains(text, steps{ith_step, 1})
        stepText = steps{ith_step, 2};
    end
end
end % Ends fcn_INTERNAL_buildStep

%% fcn_INTERNAL_buildError
function failText = fcn_INTERNAL_buildError(logFile)
% The first error line of a failed build's log, or a plain word
failText = 'see the log';
try
    lines = splitlines(fileread(logFile));
    row = find(startsWith(strtrim(lines), 'Error'), 1);
    if ~isempty(row)
        failText = strtrim(strjoin(lines(row:min(end, row + 1)), ' '));
    end
catch
end
end % Ends fcn_INTERNAL_buildError

%% fcn_INTERNAL_removeRunFolder
function fcn_INTERNAL_removeRunFolder(runFolder)
% (the build's own folder in the temp folder: the runner, the path and
% the log, which was copied to the working copy)
try
    if isfolder(runFolder)
        rmdir(runFolder, 's');
    end
catch
end
end % Ends fcn_INTERNAL_removeRunFolder

%% fcn_INTERNAL_runBuildHere
function [flagBuilt, failText] = fcn_INTERNAL_runBuildHere(figureHandle, ~, scriptFile, logFile, functionsFolder, vehicleID, flagVisible)
% (not Windows) The script run in this MATLAB, as before: its plot windows
% hidden by the quiet stand-in for figure, which is taken off the path as
% soon as the script ends, before anything else opens (T110)
flagBuilt = false;
failText = '';
building = fcn_CarMesh3D_loadingWindow('Building the working copy (a few minutes)', Vehicle=vehicleID, FlagVisible=flagVisible);
buildCleanup = onCleanup(@() building.Close());
quietFolder = fcn_INTERNAL_quietFolder(functionsFolder);
figuresBefore = findall(groot, 'Type', 'figure');
visibleBefore = get(groot, 'DefaultFigureVisible');
if ~isempty(quietFolder)
    warningState = warning('off', 'MATLAB:dispatcher:nameConflict');
    addpath(quietFolder, '-begin');
    warning(warningState);
end
quietCleanup = onCleanup(@() fcn_INTERNAL_endQuiet(quietFolder, figuresBefore, visibleBefore));
try
    assignin('base', 'zzCarMesh3DMainScript', scriptFile);
    set(groot, 'DefaultFigureVisible', 'off');
    output = evalin('base', 'evalc(''run(zzCarMesh3DMainScript)'')');
    evalin('base', 'clear zzCarMesh3DMainScript');
    fcn_INTERNAL_writeText(logFile, output);
    flagBuilt = true;
catch buildError
    fcn_INTERNAL_writeText(logFile, getReport(buildError, 'extended', 'hyperlinks', 'off'));
    failText = buildError.message;
end
clear quietCleanup
building.Close();
if ~isempty(figureHandle) && isvalid(figureHandle)
    figure(figureHandle);
end
end % Ends fcn_INTERNAL_runBuildHere

%% fcn_INTERNAL_minutes
function text = fcn_INTERNAL_minutes(seconds)
% "1 min 05 s", or "40 s"
seconds = round(seconds);
if seconds < 60
    text = sprintf('%d s', seconds);
else
    text = sprintf('%d min %02d s', floor(seconds/60), mod(seconds, 60));
end
end % Ends fcn_INTERNAL_minutes

%% fcn_INTERNAL_gateCheck
function gate = fcn_INTERNAL_gateCheck(assessFunction, key, workFolder, workFiles, changedWords, checked)
% (checked: the automatic check already worked out, or left out)
% A gate from its assessment function (as fcn_INTERNAL_gateOne, for any
% gate): the automatic half (Mode='check'), and the person's answer from
% the review file, kept only while its fingerprint matches. It passes
% when both say yes
gate = struct('Auto', false, 'Human', '', 'Mark', 'notDone', 'Text', '', 'Who', '');
human = 'not answered yet (Check)';
autoText = '';
try
    if nargin < 6 || isempty(checked)
        checked = assessFunction(workFolder, Mode='check');
    end
    gate.Auto = checked.Pass;
    autoText = checked.CheckText;
    reviewFile = fullfile(workFiles.ChecksFolder, sprintf('review_%s.mat', workFiles.ID));
    if isfile(reviewFile)
        saved = load(reviewFile, 'vvAnswers');
        row = find(saved.vvAnswers.Key == string(key) & strlength(saved.vvAnswers.Answer) > 0, 1);
        if ~isempty(row)
            if strcmp(char(saved.vvAnswers.Fingerprint(row)), checked.Fingerprint)
                gate.Human = char(saved.vvAnswers.Answer(row));
                human = sprintf('you answered %s', gate.Human);
                gate.Who = fcn_INTERNAL_answeredBy(saved.vvAnswers, row);
            else
                gate.Human = 'stale';
                human = sprintf('your answer is out of date: %s since (Check again)', changedWords);
            end
        end
    end
catch checkError
    autoText = sprintf('the check could not run: %s', checkError.message);
end
if gate.Auto
    gate.Text = sprintf('%s; %s.', autoText, human);
else
    gate.Text = sprintf('Automatic check <font color="#b00000">not passed</font>: %s; %s.', autoText, human);
end
if gate.Auto && strcmp(gate.Human, 'Yes')
    gate.Mark = 'done';
elseif strcmp(gate.Human, 'No') || (~gate.Auto && ~isempty(gate.Human) && ~strcmp(gate.Human, 'stale'))
    gate.Mark = 'failed';
elseif strcmp(gate.Human, 'stale')
    gate.Mark = 'outOfDate';
end
end % Ends fcn_INTERNAL_gateCheck

%% fcn_INTERNAL_closeProgress
function fcn_INTERNAL_closeProgress(progress)
if ~isempty(progress) && isvalid(progress)
    close(progress);
end
end % Ends fcn_INTERNAL_closeProgress

%% fcn_INTERNAL_takePlace
function fcn_INTERNAL_takePlace(figureHandle, position, windowState)
% (a window put where another was, at its size; maximized or full screen as it was)
if isempty(figureHandle) || ~isvalid(figureHandle)
    return;
end
if strcmp(windowState, 'normal')
    figureHandle.WindowState = 'normal';
    figureHandle.Position = position;
else
    figureHandle.Position = position;
    figureHandle.WindowState = windowState;
end
end % Ends fcn_INTERNAL_takePlace
