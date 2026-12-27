function seen = fcn_CarMesh3D_processCasePress(caseEntry, options)
% fcn_CarMesh3D_processCasePress
% Makes one case of the process-case catalogue (fcn_CarMesh3D_processCases)
% by pressing today's main window's own hooks, and returns what was seen.
%
% It makes a fresh demo copy of the case vehicle (2009_Honda_Fit_Sport) in
% a folder of its own, opens the main window on it, hidden, performs the
% case's Start tokens and then its Action, each by the callback a person's
% click would run, and records the window's marks and texts and a hash of
% each process file's bytes, before and after the Action. It then says
% whether what was seen agrees with the case's Expected result. This is
% the "seen in today's windows" part of a case (the design file
% Documents/Documentation_CarMesh3D_processStructure.md, section 11.2): a
% second opinion, never the source of an expected result.
%
% What is written, and where:
% - the case's own folder in TestRoot (the demo copy, its working
%   copies, the files taken away);
% - the saved starting states in StateCache, when that option is given;
% - by the main window itself, as for a person: lines added to its logs
%   CarMesh3D_mainLog.txt and CarMesh3D_pickVehicleLog.txt in the
%   computer's temporary folder; for a build, a run folder of its own in
%   the temporary folder and a second MATLAB with no window; on Commit
%   and Discard, the old working copy sent to the Recycle Bin (and
%   removed for good if that fails); and each time it opens, a working
%   copy that has no changes is removed for good (rmdir) and made again
%   (fcn_CarMesh3D_main, about line 338; the design file's DF09). All of
%   these are inside the case's folder in TestRoot;
% - a build also saves the MATLAB preference ('CarMesh3D',
%   'MainLastBuildSeconds'): it is read first and put back as it was.
% Nothing is written in the repo: a TestRoot or StateCache that is the
% repo's folder, or anywhere inside it, is refused.
% Every window opened is closed and no timer is left, also after an
% error. No file is deleted by this function itself: a file "taken away"
% by a damage token is moved into a folder "removed" in the case's
% folder.
%
% A token starting with 'paint', and 'tryStep:4', open the painter, a
% large window that has taken the cursor even when hidden: run those
% cases only when the person at the computer has agreed.
%
% FORMAT:
%
%       seen = fcn_CarMesh3D_processCasePress(caseEntry, (TestRoot=folder), (StateCache=folder), (FigNum=figNum))
%
% INPUTS:
%
%      caseEntry: one entry of the cases of fcn_CarMesh3D_processCases.
%      Its FlagPressable must be true: a case with nothing to press in
%      today's windows is refused with an error.
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      TestRoot: the folder the case is made in. Default: a new folder in
%      the computer's temporary folder (tempname). The case gets a folder
%      of its own inside it, <TestRoot>\<case ID>_<time>, holding the demo
%      copy ("vehicle"), the working copies ("Working") and the files
%      taken away ("removed").
%
%      StateCache: a folder in which starting states are saved and found
%      again, to save time when many cases share a Start. Default '': no
%      state is saved or used, and every Start is pressed from a fresh
%      demo copy. When given: after each Start token, the main window is
%      closed, the case's library copy and working copies are copied
%      into <StateCache>\state_<hash>, and the window is opened again
%      (hidden, it resumes the working copy and asks nothing). The hash
%      is of the Start tokens so far, of the bytes of every file of the
%      source vehicle, and of the code of the windows the tokens press
%      (the main window, the review, Turn Faces Outward, the painter,
%      the lamp-functions window) and of this function: a changed
%      vehicle or changed window code never reuses an old state. A later
%      case copies in the saved state of the longest beginning of its
%      Start, and presses only the rest. A state is only ever added,
%      never changed or removed: a state folder that was cut short (it
%      has no complete.txt) is left alone and the state is made again
%      in a new folder beside it. A start that holds a damaged file is
%      not saved. Use a folder for test data (the temporary folder).
%      Known limit: one case (TC-ERR03-f) has given a different result
%      from a saved state than by replay (the design file's DF20).
%
%      FigNum: if given (and not -1), one line per token and the result
%      are printed. Nothing is plotted. -1 skips input checks.
%
% OUTPUTS:
%
%      seen: a structure with fields
%
%           ID, Row: the case's
%
%           CaseRoot, LibraryFolder, WorkFolder: where the case was made
%
%           Before, After: what the main window said before and after the
%           Action, each a structure with
%                ActionMarks (1x7), GateMarks (1x6), ActionTexts (1x7):
%                the window's own marks and texts
%                Steps (1x7), Gates (1x6): the marks in the words of the
%                design file's section 6.3 (see the note below)
%                Changes: the files the window lists as not committed
%                Work, Library: a hash of the bytes of each process file
%                in the working copy and in the library copy ('none' for
%                a file that does not exist), with fields Labels, Flips,
%                Lamps, Mesh, Answers, BuildRecord, Journal, Stage1,
%                Parameters, RawMesh
%                JournalLines: the number of lines of the journal
%                (meshHistory), fields Work and Library
%                Approval: from the review file: its Decision, When it
%                was made, the number of answers it says it rested on
%                (NumRestedOn), and how many of those carry another
%                fingerprint than the same answer has in the file now
%                (NumRestedOnDiffer). Only fingerprints saved in the
%                file are compared: none is worked out again from the
%                mesh, so "the approval rests on what the mesh is now"
%                is not checked here
%                FlagMarksRead: false when the window's marks could not
%                be read (before it is opened, or after an error of the
%                window itself): the marks are then empty
%                FlagSaidDamaged: true if a status text says a file is
%                damaged or cannot be read
%
%           ChangedWork, ChangedLibrary: the files (field names above)
%           whose bytes changed over the Action
%
%           NewChanges, GoneChanges: the files that joined or left the
%           window's "not committed" list over the Action
%
%           FlagWentThrough, FlagRefused: whether the Action did what it
%           asks (its window opened, its file was written); refused is
%           the opposite
%
%           FlagSaidDamaged: true if a status text says a file cannot be
%           read or is damaged
%
%           NumSetAside: the set-aside folders after the Action
%
%           SetAsideUnchanged: for the action 'reopenSetAside', true if
%           every file of the working copy was found with the same bytes
%           in the new set-aside folder (NaN for other actions);
%           SetAsideNote says what was compared
%
%           Notes: one line per token, as it was performed
%
%           StartNotDone: the Start tokens today's window did not do (a
%           window that stayed shut)
%
%           Seconds: the time the whole case took; ActionSeconds: the
%           Action alone
%
%           Timing: the seconds of each part: SetUp (the demo copy, or
%           the copy of a saved state), Open, Start, SaveStates,
%           Snapshots, Action, Close
%
%           NumFromCache: how many Start tokens came from a saved state
%           (0 with no StateCache); StatesSaved: the state folders this
%           call added
%
%           ErrorText: the error, if a token stopped with one; else ''.
%           ErrorWhen: 'start', 'action' or 'after' (the reading of the
%           state after the action). An error at 'start' counts as a
%           Start token not done, so the case is 'startNotAsExpected'
%
%           Differences: where what was seen differs from the case's
%           ExpectedBefore and Expected, one line each; empty when it
%           agrees
%
%           DifferenceTags: one tag per line of Differences, where the
%           kind of difference is known by itself: 'W002' (a gate
%           expected held reads passed while its own step is done),
%           'NEW:journal' (a journal line
%           was expected and none was written), 'DF10' (a folder
%           expected to be classed error shows marks and names no
%           file); '' for the rest, which the catalogue names
%
%           SeenToday: 'agrees'; 'differs'; or 'startNotAsExpected' when
%           a Start token was not done, or the state before the Action
%           differs from ExpectedBefore in a way that has no tag (the
%           action was then not tried from the intended start)
%
%           Group: 'agrees', 'onlyW002', 'onlyJournal',
%           'onlyW002andJournal', 'other' or 'startNotAsExpected': which
%           kinds of difference the case has
%
%      The marks in the design file's words: a step's mark is already one
%      of them. A gate's 'done' is 'passed' for gates 1 and 2 and
%      'implied' for gates 3 to 6; 'outOfDate' is 'stale'; 'notDone' and
%      an unlit gate are 'notChecked'. Today's window has no mark for
%      'held': an expected 'held' is met by 'notChecked', which is how a
%      held gate is to be shown (D011). Today's window has no class
%      either: an expected class 'error' is met only if a status text
%      says a file is damaged; for 'offNominal' the marks alone are
%      compared.
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_makeDemoCopy
%      fcn_CarMesh3D_findVehicleFiles
%      fcn_CarMesh3D_main (and the windows it opens)
%
% EXAMPLES:
%
%       cases = fcn_CarMesh3D_processCases;
%       seen = fcn_CarMesh3D_processCasePress(cases(strcmp({cases.ID}, 'TC-TR06-a')));
%
%       See the script: script_test_fcn_CarMesh3D_processCasePress.m
%       for a full test suite.
%
% This function was written on 2026_12_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processCasePress
%   % * First write: the hook presses of the three P0b runs (scratch
%   %   % scripts claudeRun_P0b_slice, slice2, slice3), driven by a case's
%   %   % tokens
%   % * Added the StateCache option (saved starting states) and the
%   %   % Timing output; the window's marks are refreshed 3 times for a
%   %   % snapshot, not 4, and not again after each token (a refresh
%   %   % takes over a second: profile in scratch\AG1\AG1_profile.log)
%   % * After the supervisor's review: the state before the action is
%   %   % compared too; the journal's lines; a refused action must leave
%   %   % every hashed file alone; tags on the differences; the tokens
%   %   % paintFix1 and lampsToggle; the set-aside folder compared file
%   %   % by file; a test folder inside the repo's vehicle folders is
%   %   % refused; the state cache's key holds the windows' code
%   % * After the second review: an error in a Start token is a start
%   %   % not made; W002 only where the gate's own step is done; an
%   %   % approval must be newly written and its rested-on fingerprints
%   %   % equal the answers'; any folder inside the repo is refused;
%   %   % after an error of the window the snapshot holds no marks

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processCasePress
%   % * (none)

arguments
    caseEntry
    options.TestRoot = ''     % Where the case is made; '' for a new folder in the temporary folder
    options.StateCache = ''   % Where starting states are saved and found again; '' for none
    options.FigNum = []       % Prints each token if given; -1 skips input checks
end

%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if the FigNum option is given
% a value of -1, which is not a valid figure number.
flag_max_speed = 0; % The default. This runs code with all error checking
if isequal(options.FigNum,-1)
    flag_do_debug = 0; % Flag to print the debugging lines
    flag_check_inputs = 0; % Flag to perform input checking
    flag_max_speed = 1;
else
    % Check to see if we are externally setting debug mode to be "on"
    flag_do_debug = 0; % Flag to print the debugging lines
    flag_check_inputs = 1; % Flag to perform input checking
    MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS = getenv("MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS");
    MATLABFLAG_CARMESH3D_FLAG_DO_DEBUG = getenv("MATLABFLAG_CARMESH3D_FLAG_DO_DEBUG");
    if ~isempty(MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS) && ~isempty(MATLABFLAG_CARMESH3D_FLAG_DO_DEBUG)
        flag_do_debug = str2double(MATLABFLAG_CARMESH3D_FLAG_DO_DEBUG);
        flag_check_inputs  = str2double(MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS);
    end
end

if flag_do_debug
    debugStack = dbstack;
    fprintf(1,'STARTING function: %s, in file: %s\n',debugStack(1).name,debugStack(1).file);
end

if 0==flag_max_speed && flag_check_inputs
    neededFields = {'ID', 'Row', 'Start', 'Action', 'Expected', 'FlagPressable'};
    if ~(isstruct(caseEntry) && isscalar(caseEntry) && all(isfield(caseEntry, neededFields)))
        error('CarMesh3D:badInput', 'caseEntry must be one entry of the cases of fcn_CarMesh3D_processCases.');
    end
    if ~(ischar(options.TestRoot) || (isstring(options.TestRoot) && isscalar(options.TestRoot)))
        error('CarMesh3D:badInput', 'TestRoot must be a folder name (text).');
    end
    if ~(ischar(options.StateCache) || (isstring(options.StateCache) && isscalar(options.StateCache)))
        error('CarMesh3D:badInput', 'StateCache must be a folder name (text).');
    end
end

% (always checked, fast mode or not: a case with nothing to press cannot
% be made here)
if ~caseEntry.FlagPressable
    error('CarMesh3D:notPressable', ['The case %s has nothing to press in today''s windows ' ...
        '(its FlagPressable is false): it is a case for the new process functions only.'], caseEntry.ID);
end

% (always checked too: test data never goes into the repo, where a
% case's files could be taken for a vehicle's or be committed)
repoRoot = fileparts(fileparts(mfilename('fullpath')));
fcn_INTERNAL_refuseVehicleFolders(char(options.TestRoot), 'TestRoot', repoRoot);
fcn_INTERNAL_refuseVehicleFolders(char(options.StateCache), 'StateCache', repoRoot);

% Does the user want each token printed? (nothing is plotted)
flag_do_plots = 0;
if 0==flag_max_speed && ~isempty(options.FigNum)
    flag_do_plots = 1;
end

%% Main code
caseStart = tic;
vehicleID = '2009_Honda_Fit_Sport';   % (the case vehicle: the design file's section 6.10, first slice)

% Whatever happens: the windows and timers made here are removed, new
% figures stay hidden, and the build's shared preference is put back
figuresBefore = findall(groot, 'Type', 'figure');
timersBefore = timerfindall;
oldVisible = get(groot, 'DefaultFigureVisible');
set(groot, 'DefaultFigureVisible', 'off');
flagHadPreference = ispref('CarMesh3D', 'MainLastBuildSeconds');
oldPreference = [];
if flagHadPreference
    oldPreference = getpref('CarMesh3D', 'MainLastBuildSeconds');
end
cleanupObject = onCleanup(@() fcn_INTERNAL_cleanUp(figuresBefore, timersBefore, oldVisible, flagHadPreference, oldPreference));

% The case's own folder
testRoot = char(options.TestRoot);
if isempty(testRoot)
    testRoot = tempname;
end
caseRoot = fullfile(testRoot, sprintf('%s_%s', caseEntry.ID, char(datetime('now', 'Format', 'yyyyMMdd_HHmmssSSS'))));
press = struct('Window', [], 'VehicleID', vehicleID, 'LibraryFolder', fullfile(caseRoot, 'vehicle', vehicleID), 'WorkFolder', '', ...
    'WorkingRoot', fullfile(caseRoot, 'Working'), 'RemovedFolder', fullfile(caseRoot, 'removed'), ...
    'DamagedFile', '', 'DamagedBytes', []);
if ~isfolder(press.RemovedFolder)
    mkdir(press.RemovedFolder);
end

seen = struct('ID', caseEntry.ID, 'Row', caseEntry.Row, 'CaseRoot', caseRoot, 'LibraryFolder', press.LibraryFolder, ...
    'WorkFolder', '', 'Before', [], 'After', [], 'ChangedWork', {{}}, 'ChangedLibrary', {{}}, ...
    'NewChanges', {{}}, 'GoneChanges', {{}}, 'FlagWentThrough', false, 'FlagRefused', true, 'FlagSaidDamaged', false, ...
    'NumSetAside', 0, 'Notes', {{}}, 'StartNotDone', {{}}, 'Seconds', NaN, 'ActionSeconds', NaN, 'ErrorText', '', ...
    'Differences', {{}}, 'DifferenceTags', {{}}, 'SeenToday', 'differs', 'Group', 'other', 'SetAsideUnchanged', NaN, ...
    'SetAsideNote', '', 'ErrorWhen', '', 'NumFromCache', 0, 'StatesSaved', {{}}, ...
    'Timing', struct('SetUp', 0, 'Open', 0, 'Start', 0, 'SaveStates', 0, 'Snapshots', 0, 'Action', 0, 'Close', 0));

% The saved starting states (off unless StateCache is given). The longest
% beginning of this case's Start that was saved before is copied in, in
% place of a fresh demo copy; only the rest of the Start is then pressed.
startTokens = caseEntry.Start(:)';
stateCache = char(options.StateCache);
stateFolders = cell(1, numel(startTokens));   % (where each beginning of the Start is, or would be, kept)
setUpStart = tic;
if ~isempty(stateCache) && ~isempty(startTokens)
    % (the key: the source vehicle's files, and the code of the windows
    % the tokens press and of this function, so that a state made from
    % another vehicle or by older code is never used)
    sourceFiles = fcn_CarMesh3D_findVehicleFiles(vehicleID, FigNum=-1);
    sourceFingerprint = fcn_INTERNAL_folderFingerprint(sourceFiles.Folder);
    codeFiles = {'fcn_CarMesh3D_main.m', 'fcn_CarMesh3D_reviewVehicle.m', 'fcn_CarMesh3D_fixFaceDirections.m', ...
        'fcn_CarMesh3D_paintLabels.m', 'fcn_CarMesh3D_editLampFunctions.m', [mfilename '.m']};
    for ithFile = 1:numel(codeFiles)
        sourceFingerprint = [sourceFingerprint ';' fcn_INTERNAL_hash(fullfile(fileparts(mfilename('fullpath')), codeFiles{ithFile}))]; %#ok<AGROW>
    end
    for ithToken = 1:numel(startTokens)
        stateFolders{ithToken} = fcn_INTERNAL_stateFolder(stateCache, sourceFingerprint, startTokens(1:ithToken));
    end
    for ithToken = numel(startTokens):-1:1
        if ~isempty(fcn_INTERNAL_findState(stateFolders{ithToken}))
            seen.NumFromCache = ithToken;
            break;
        end
    end
end
if seen.NumFromCache > 0
    % (the library copy and its working copies, as they were saved)
    stateFolder = fcn_INTERNAL_findState(stateFolders{seen.NumFromCache});
    copyfile(fullfile(stateFolder, 'vehicle'), fullfile(caseRoot, 'vehicle'));
    copyfile(fullfile(stateFolder, 'Working'), fullfile(caseRoot, 'Working'));
    saved = load(fullfile(stateFolder, 'state.mat'), 'startNotDone');
    seen.StartNotDone = saved.startNotDone;
    for ithToken = 1:seen.NumFromCache
        seen.Notes{end+1} = sprintf('start %s: from the saved state %s', startTokens{ithToken}, stateFolder);
    end
else
    fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=fullfile(caseRoot, 'vehicle'), FigNum=-1);
end
seen.Timing.SetUp = toc(setUpStart);

phase = 'start';         % ('start', then 'action', then 'after': where an error came)
currentToken = 'open';   % (the token being performed, for an error's message)
try
    % Every case but "open" itself starts with the main window open. On a
    % saved state the hidden window resumes the changed working copy: it
    % asks nothing (the question "resume or set aside" is only asked when
    % the window is visible).
    if ~strcmp(caseEntry.Action, 'open')
        tokenStart = tic;
        [press, ~, note] = fcn_INTERNAL_doToken(press, 'open');
        seen.Timing.Open = toc(tokenStart);
        seen.Notes{end+1} = sprintf('start open: %s (%.1f s)', note, seen.Timing.Open);
        if flag_do_plots
            fprintf(1, '%s  %s\n', caseEntry.ID, seen.Notes{end});
        end
    end
    for ithToken = seen.NumFromCache + 1:numel(startTokens)
        tokenStart = tic;
        currentToken = startTokens{ithToken};
        [press, flagStartDone, note] = fcn_INTERNAL_doToken(press, startTokens{ithToken});
        seen.Timing.Start = seen.Timing.Start + toc(tokenStart);
        seen.Notes{end+1} = sprintf('start %s: %s (%.1f s)', startTokens{ithToken}, note, toc(tokenStart));
        if ~flagStartDone
            % (the start could not be made as written: said, not hidden)
            seen.StartNotDone{end+1} = startTokens{ithToken};
        end
        if flag_do_plots
            fprintf(1, '%s  %s\n', caseEntry.ID, seen.Notes{end});
        end
        % This beginning of the Start saved for later cases: only a start
        % that was made as written, and not one that holds a damaged file
        % (a damage takes under a second to make again)
        if ~isempty(stateCache) && isempty(seen.StartNotDone) && isempty(press.DamagedFile) && isempty(fcn_INTERNAL_findState(stateFolders{ithToken}))
            saveStart = tic;
            % (a folder of this name cut short earlier is left as it is,
            % and the state is made again in a new folder beside it)
            newFolder = fcn_INTERNAL_newStateFolder(stateFolders{ithToken});
            press = fcn_INTERNAL_saveState(press, caseRoot, newFolder, startTokens(1:ithToken), seen.StartNotDone);
            seen.StatesSaved{end+1} = newFolder;
            seen.Timing.SaveStates = seen.Timing.SaveStates + toc(saveStart);
            seen.Notes{end+1} = sprintf('state after %s saved in %s (%.1f s)', startTokens{ithToken}, newFolder, toc(saveStart));
        end
    end

    % Before, the Action, after
    snapshotStart = tic;
    currentToken = 'the reading of the state before the action';
    seen.Before = fcn_INTERNAL_snapshot(press, true);
    seen.Timing.Snapshots = toc(snapshotStart);
    workHashesBefore = [];
    if strcmp(caseEntry.Action, 'reopenSetAside')
        % (every file of the working copy, to find it unchanged in the
        % set-aside folder afterwards)
        workHashesBefore = fcn_INTERNAL_folderHashes(press.WorkFolder);
        setAsideBefore = dir(fullfile(press.WorkingRoot, sprintf('%s_setAside_*', vehicleID)));
    end
    actionStart = tic;
    phase = 'action';
    currentToken = caseEntry.Action;
    [press, seen.FlagWentThrough, note] = fcn_INTERNAL_doToken(press, caseEntry.Action);
    phase = 'after';
    seen.ActionSeconds = toc(actionStart);
    seen.Timing.Action = seen.ActionSeconds;
    seen.Notes{end+1} = sprintf('action %s: %s (%.1f s)', caseEntry.Action, note, seen.ActionSeconds);
    if flag_do_plots
        fprintf(1, '%s  %s\n', caseEntry.ID, seen.Notes{end});
    end
    snapshotStart = tic;
    seen.After = fcn_INTERNAL_snapshot(press, true);
    seen.Timing.Snapshots = seen.Timing.Snapshots + toc(snapshotStart);
    if ~isempty(workHashesBefore)
        setAsideAfter = dir(fullfile(press.WorkingRoot, sprintf('%s_setAside_*', vehicleID)));
        newOnes = setdiff({setAsideAfter.name}, {setAsideBefore.name});
        if isscalar(newOnes)
            setAsideHashes = fcn_INTERNAL_folderHashes(fullfile(press.WorkingRoot, newOnes{1}));
            names = union(keys(workHashesBefore), keys(setAsideHashes));
            flagSame = cellfun(@(name) isKey(workHashesBefore, name) && isKey(setAsideHashes, name) ...
                && strcmp(workHashesBefore(name), setAsideHashes(name)), names);
            seen.SetAsideUnchanged = all(flagSame);
            seen.SetAsideNote = sprintf('%d file(s) compared in %s; changed, new or gone: %d', numel(names), newOnes{1}, nnz(~flagSame));
        else
            seen.SetAsideUnchanged = false;
            seen.SetAsideNote = sprintf('%d new set-aside folder(s) were made, not one', numel(newOnes));
        end
    end
catch caseError
    seen.ErrorText = caseError.message;
    if ~isempty(caseError.stack)
        seen.ErrorText = sprintf('%s (%s line %d)', seen.ErrorText, caseError.stack(1).name, caseError.stack(1).line);
    end
    % An error before the Action means the start was not made: it is said
    % as a Start token not done, so the case cannot count as a plain
    % "differs" of its Action
    seen.ErrorWhen = phase;
    if strcmp(phase, 'start')
        seen.StartNotDone{end+1} = sprintf('%s (stopped with an error)', currentToken);
    end
    % What can still be read, so that the result is not empty. Where the
    % window's marks cannot be read any more (the window itself stops
    % with an error), the snapshot holds the files' hashes and no marks:
    % it is never a copy of an earlier snapshot.
    if isempty(seen.Before)
        try
            seen.Before = fcn_INTERNAL_snapshot(press, true);
        catch
            seen.Before = fcn_INTERNAL_snapshot(press, false);
        end
    end
    try
        seen.After = fcn_INTERNAL_snapshot(press, true);
    catch
        seen.After = fcn_INTERNAL_snapshot(press, false);
    end
end
seen.WorkFolder = press.WorkFolder;
seen.FlagRefused = ~seen.FlagWentThrough;

% What changed over the Action
hashKeys = fieldnames(seen.After.Work);
seen.ChangedWork = hashKeys(cellfun(@(key) ~strcmp(seen.Before.Work.(key), seen.After.Work.(key)), hashKeys))';
seen.ChangedLibrary = hashKeys(cellfun(@(key) ~strcmp(seen.Before.Library.(key), seen.After.Library.(key)), hashKeys))';
if seen.After.FlagMarksRead
    seen.NewChanges = setdiff(seen.After.Changes, seen.Before.Changes);
    seen.GoneChanges = setdiff(seen.Before.Changes, seen.After.Changes);
end   % (else the window's list could not be read afterwards: nothing is said of it)
seen.NumSetAside = numel(dir(fullfile(press.WorkingRoot, sprintf('%s_setAside_*', vehicleID))));
seen.FlagSaidDamaged = seen.After.FlagSaidDamaged;

% Against the case's expected results, before and after the Action. Each
% difference has a tag where the kind of difference is known by itself:
%   W002         a gate expected held reads passed (implied)
%   NEW:journal  a journal line was expected and none was written
%   DF10         a folder expected to be classed error shows marks, and
%                nothing says a file is damaged
% Other differences have no tag here: the catalogue names them.
[beforeLines, beforeTags] = fcn_INTERNAL_compareState(caseEntry.ExpectedBefore, seen.Before, 'before the action');
[afterLines, afterTags] = fcn_INTERNAL_compare(caseEntry, seen);
seen.Differences = [beforeLines, afterLines];
seen.DifferenceTags = [beforeTags, afterTags];
% The start was not the expected one when a Start token was not done, or
% when the state before the action differs in a way that is not one of
% the tagged kinds (those are how today's window shows, or fails to
% show, a state: the state underneath is the expected one)
flagStartNotAsExpected = ~isempty(seen.StartNotDone) || any(cellfun(@isempty, beforeTags));
if flagStartNotAsExpected
    seen.SeenToday = 'startNotAsExpected';
    seen.Group = 'startNotAsExpected';
elseif isempty(seen.Differences)
    seen.SeenToday = 'agrees';
    seen.Group = 'agrees';
else
    seen.SeenToday = 'differs';
    kinds = unique(seen.DifferenceTags);
    if isequal(kinds, {'W002'})
        seen.Group = 'onlyW002';
    elseif isequal(kinds, {'NEW:journal'})
        seen.Group = 'onlyJournal';
    elseif isequal(kinds, {'NEW:journal', 'W002'})
        seen.Group = 'onlyW002andJournal';
    else
        seen.Group = 'other';
    end
end

% The main window closed by its own Close (the cleanup removes the rest)
closeStart = tic;
try
    if ~isempty(press.Window) && isvalid(press.Window.Figure)
        press.Window.Close();
    end
catch
end
seen.Timing.Close = toc(closeStart);
seen.Seconds = toc(caseStart);

%% Plot the results (for debugging)?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____       _
%  |  __ \     | |
%  | |  | | ___| |__  _   _  __ _
%  | |  | |/ _ \ '_ \| | | |/ _` |
%  | |__| |  __/ |_) | |_| | (_| |
%  |_____/ \___|_.__/ \__,_|\__, |
%                            __/ |
%                           |___/
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if flag_do_plots
    % (no plot: the result, as text)
    fprintf(1, '%s  seen today: %s (%.0f s)\n', caseEntry.ID, seen.SeenToday, seen.Seconds);
    for ithDifference = 1:numel(seen.Differences)
        fprintf(1, '%s    %s\n', caseEntry.ID, seen.Differences{ithDifference});
    end
end

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',debugStack(1).name,debugStack(1).file);
end

end % Ends main function

%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   ______                _   _
%  |  ____|              | | (_)
%  | |__ _   _ _ __   ___| |_ _  ___  _ __  ___
%  |  __| | | | '_ \ / __| __| |/ _ \| '_ \/ __|
%  | |  | |_| | | | | (__| |_| | (_) | | | \__ \
%  |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Functions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_doToken
function [press, flagWentThrough, note] = fcn_INTERNAL_doToken(press, token)
% Performs one step token by pressing the windows' own hooks. Says whether
% the step did what it asks (its window opened, its file was written),
% and gives a short note of what happened.
parts = strsplit(token, ':');
window = press.Window;
flagWentThrough = false;
switch parts{1}
    case 'open'
        [~, press.Window] = fcn_CarMesh3D_main(press.LibraryFolder, WorkingRoot=press.WorkingRoot, FlagVisible=false);
        press.WorkFolder = press.Window.WorkingFolder();
        flagWentThrough = true;
        note = 'opened';

    case {'gate1Yes', 'gate1No', 'gate2Yes', 'gate2No'}
        % A gate's question opened from the main window, the answer
        % picked and submitted, as a person would
        gateNumber = str2double(token(5));
        answer = token(6:end);
        hashBefore = fcn_INTERNAL_hash(fcn_INTERNAL_fileOf(press, 'Answers', press.WorkFolder));
        window.Check(gateNumber);
        drawnow;
        gateWindow = fcn_INTERNAL_child(window, 'review');
        if ~isempty(gateWindow)
            gateWindow.UserData.Pick(answer);
            gateWindow.UserData.Submit();
            drawnow;
        end
        fcn_INTERNAL_closeChildren(window);
        flagWritten = ~strcmp(hashBefore, fcn_INTERNAL_hash(fcn_INTERNAL_fileOf(press, 'Answers', press.WorkFolder)));
        flagWentThrough = ~isempty(gateWindow) && flagWritten;
        note = sprintf('question opened=%d, answers file written=%d', ~isempty(gateWindow), flagWritten);

    case {'flips', 'flipsNone', 'flipsHalf'}
        % Turn Faces Outward opened, faces turned, its Save pressed
        window.Step(2);
        drawnow;
        facesWindow = fcn_INTERNAL_child(window, 'faces');
        note = sprintf('faces window opened=%d', ~isempty(facesWindow));
        if ~isempty(facesWindow)
            faces = [];
            if strcmp(parts{1}, 'flips')
                faces = str2double(parts{2}):str2double(parts{3});
            elseif strcmp(parts{1}, 'flipsHalf')
                fixedMesh = facesWindow.UserData.FixedMesh();
                faces = 1:floor(size(fixedMesh.Faces, 1)/2);
            end
            if ~isempty(faces)
                facesWindow.UserData.Flip(faces);
            end
            pressButton = findall(facesWindow, 'Tag', 'facesDone');
            pressButton.ButtonPushedFcn(pressButton, []);
            drawnow;
            note = sprintf('%s, %d face(s) turned', note, numel(faces));
            flagWentThrough = true;
        end
        fcn_INTERNAL_closeChildren(window);

    case {'paint', 'paintNone', 'paintFix1', 'paintFix1None'}
        % The painter opened by one of its two routes, one body face
        % painted (the painter saves), or only Save pressed
        routeNote = '';
        if startsWith(parts{1}, 'paintFix1')
            % "Mark lamps and glass": gate 1's Fix button, pressed as a
            % person can press it, so only while it is enabled
            window.Refresh();
            fixButton = findall(window.Figure, 'Tag', 'mainFix1');
            flagEnabled = isscalar(fixButton) && strcmp(char(fixButton.Enable), 'on');
            routeNote = sprintf('button "Mark lamps and glass" enabled=%d, ', flagEnabled);
            if flagEnabled
                fixButton.ButtonPushedFcn(fixButton, []);
            end
        else
            window.Step(4);   % ("Name each lamp")
        end
        drawnow;
        painterWindow = fcn_INTERNAL_child(window, 'painter');
        note = sprintf('%spainter opened=%d', routeNote, ~isempty(painterWindow));
        if ~isempty(painterWindow)
            painter = painterWindow.UserData;
            if endsWith(parts{1}, 'None')
                painter.Save();
            else
                mesh = painter.WorkingMesh();
                centers = (mesh.Vertices(mesh.Faces(:,1),:) + mesh.Vertices(mesh.Faces(:,2),:) + mesh.Vertices(mesh.Faces(:,3),:))/3;
                bodyFaces = find(mesh.LabelFacePart == find(strcmp(mesh.LabelPartNames, 'body')));
                whichFace = bodyFaces(str2double(parts{3}));
                painter.SetFlagMirror(false);
                painter.Paint(parts{2}, centers(whichFace,:), false);
                note = sprintf('%s, body face %d painted as %s', note, whichFace, parts{2});
            end
            drawnow;
            painter.Close();
            drawnow;
            flagWentThrough = true;
        end
        fcn_INTERNAL_closeChildren(window);

    case 'build'
        % Row 3's button; the build runs in a second MATLAB with no window
        before = fcn_INTERNAL_hashes(press, press.WorkFolder);
        window.Step(3);
        drawnow;
        fcn_INTERNAL_closeChildren(window);
        after = fcn_INTERNAL_hashes(press, press.WorkFolder);
        flagWentThrough = ~strcmp(before.Mesh, after.Mesh) || ~strcmp(before.BuildRecord, after.BuildRecord);
        note = sprintf('built=%d', flagWentThrough);

    case 'tryStep'
        % A row's button pressed; a window that opens is closed, unsaved
        stepNumber = str2double(parts{2});
        before = fcn_INTERNAL_hashes(press, press.WorkFolder);
        libraryBefore = fcn_INTERNAL_hashes(press, press.LibraryFolder);
        window.Step(stepNumber);
        drawnow;
        kinds = {window.Children().Kind};
        stepKinds = {'', 'faces', '', 'painter', 'lampFunctions', 'review', ''};
        flagOpened = ~isempty(stepKinds{stepNumber}) && any(strcmp(kinds, stepKinds{stepNumber}));
        fcn_INTERNAL_closeChildren(window);
        flagWritten = ~isequal(before, fcn_INTERNAL_hashes(press, press.WorkFolder)) ...
            || ~isequal(libraryBefore, fcn_INTERNAL_hashes(press, press.LibraryFolder));
        flagWentThrough = flagOpened || flagWritten;
        note = sprintf('window opened=%d (children: %s), files written=%d', flagOpened, strjoin(kinds, ','), flagWritten);

    case 'lampsToggle'
        % "Wire the lamps" opened, the first lamp's value for one signal
        % switched on or off (the window's own SetValue, as a double
        % click on the cell does), and its Save pressed
        window.Step(5);
        drawnow;
        lampWindow = fcn_INTERNAL_child(window, 'lampFunctions');
        note = sprintf('lamp window opened=%d', ~isempty(lampWindow));
        if ~isempty(lampWindow)
            editor = lampWindow.UserData;
            lampTable = editor.Table();
            signalName = editor.Signal();
            columnNames = lampTable.Properties.VariableNames;
            if ~((ischar(signalName) || isstring(signalName)) && any(strcmp(columnNames, char(signalName))))
                flagNumeric = cellfun(@(name) isnumeric(lampTable.(name)), columnNames);
                signalName = columnNames{find(flagNumeric, 1)};
            end
            signalName = char(signalName);
            oldValue = lampTable.(signalName)(1);
            editor.SetValue(1, signalName, double(oldValue == 0));
            newTable = editor.Table();
            editor.Save();
            drawnow;
            flagWentThrough = newTable.(signalName)(1) ~= oldValue;
            note = sprintf('%s, lamp 1 signal %s: %g to %g, saved', note, signalName, oldValue, newTable.(signalName)(1));
        end
        fcn_INTERNAL_closeChildren(window);

    case 'approve'
        % The review opened from row 6 and Approve chosen
        window.Step(6);
        drawnow;
        reviewWindow = fcn_INTERNAL_child(window, 'review');
        % (it went through only if the review file was written with the
        % decision: the library copy already holds an older approval, so
        % the decision alone would show nothing)
        hashBefore = fcn_INTERNAL_hash(fcn_INTERNAL_fileOf(press, 'Answers', press.WorkFolder));
        note = sprintf('review opened=%d', ~isempty(reviewWindow));
        flagApprove = false;
        if ~isempty(reviewWindow)
            reviewWindow.UserData.Decide('Approve', '');
            drawnow;
            summary = reviewWindow.UserData.Summary();
            if isstruct(summary) && isfield(summary, 'Decision')
                note = sprintf('%s, decision=%s', note, char(summary.Decision));
                flagApprove = strcmp(char(summary.Decision), 'Approve');
            end
        end
        fcn_INTERNAL_closeChildren(window);
        flagWritten = ~strcmp(hashBefore, fcn_INTERNAL_hash(fcn_INTERNAL_fileOf(press, 'Answers', press.WorkFolder)));
        flagWentThrough = flagApprove && flagWritten;
        note = sprintf('%s, answers file written=%d', note, flagWritten);

    case 'commit'
        numBefore = numel(window.Changes());
        gatesBefore = strjoin(cellfun(@fcn_INTERNAL_text, window.GateMarks(), 'UniformOutput', false), '|');
        window.Commit();
        drawnow;
        press.WorkFolder = window.WorkingFolder();
        flagWentThrough = numBefore > 0 && isempty(window.Changes());
        note = sprintf('files not committed before=%d, committed=%d, gates before=%s', numBefore, flagWentThrough, gatesBefore);

    case 'discard'
        numBefore = numel(window.Changes());
        window.Discard();
        drawnow;
        press.WorkFolder = window.WorkingFolder();
        flagWentThrough = isempty(window.Changes());
        note = sprintf('files not committed before=%d, after=%d', numBefore, numel(window.Changes()));

    case {'reopen', 'reopenSetAside'}
        % The main window closed and opened again; hidden, it resumes a
        % changed working copy unless told to set it aside
        setAsidePattern = fullfile(press.WorkingRoot, sprintf('%s_setAside_*', press.VehicleID));
        numBefore = numel(dir(setAsidePattern));
        window.Close();
        drawnow;
        if strcmp(parts{1}, 'reopen')
            [~, press.Window] = fcn_CarMesh3D_main(press.LibraryFolder, WorkingRoot=press.WorkingRoot, FlagVisible=false);
        else
            [~, press.Window] = fcn_CarMesh3D_main(press.LibraryFolder, WorkingRoot=press.WorkingRoot, Resume=false, FlagVisible=false);
        end
        press.WorkFolder = press.Window.WorkingFolder();
        numAfter = numel(dir(setAsidePattern));
        if strcmp(parts{1}, 'reopen')
            flagWentThrough = numAfter == numBefore;
        else
            flagWentThrough = numAfter == numBefore + 1;
        end
        note = sprintf('set-aside folders before=%d, after=%d', numBefore, numAfter);

    case 'damage'
        % (no Refresh here or after putBack: every later reading of the
        % window's marks refreshes them itself, and a refresh costs over
        % a second, nearly all in gate 1's automatic check)
        [press, note] = fcn_INTERNAL_damage(press, parts(2:end));
        flagWentThrough = true;

    case 'putBack'
        if isempty(press.DamagedFile)
            error('CarMesh3D:badCase', 'The token putBack has no damaged file before it.');
        end
        fcn_INTERNAL_writeBytes(press.DamagedFile, press.DamagedBytes);
        flagWentThrough = true;
        [~, shortName, extension] = fileparts(press.DamagedFile);
        note = sprintf('%s%s put back, %d bytes', shortName, extension, numel(press.DamagedBytes));

    otherwise
        error('CarMesh3D:unknownToken', 'The step token ''%s'' has no press in today''s windows.', token);
end
end % Ends fcn_INTERNAL_doToken

%% fcn_INTERNAL_saveState
function press = fcn_INTERNAL_saveState(press, caseRoot, stateFolder, tokens, startNotDone)
% Saves the case's folders as they are now (the library copy and its
% working copies) as a starting state for later cases. The main window is
% closed first, by its own Close, so that nothing is half written, and
% opened again afterwards (hidden, it resumes the working copy). A state
% is only ever added: this is not called for a folder that exists.
press.Window.Close();
drawnow;
if isvalid(press.Window.Figure)
    error('CarMesh3D:stateCache', 'The main window did not close, so the starting state was not saved.');
end
mkdir(stateFolder);
copyfile(fullfile(caseRoot, 'vehicle'), fullfile(stateFolder, 'vehicle'));
copyfile(fullfile(caseRoot, 'Working'), fullfile(stateFolder, 'Working'));
save(fullfile(stateFolder, 'state.mat'), 'tokens', 'startNotDone');
% (written last: a state without this file was cut short, and is not used)
fileID = fopen(fullfile(stateFolder, 'complete.txt'), 'w');
fprintf(fileID, 'Starting state after: %s\nSaved %s by fcn_CarMesh3D_processCasePress\n', strjoin(tokens, ', '), ...
    char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
fclose(fileID);
[~, press.Window] = fcn_CarMesh3D_main(press.LibraryFolder, WorkingRoot=press.WorkingRoot, FlagVisible=false);
press.WorkFolder = press.Window.WorkingFolder();
end % Ends fcn_INTERNAL_saveState

%% fcn_INTERNAL_stateFolder
function stateFolder = fcn_INTERNAL_stateFolder(stateCache, sourceFingerprint, tokens)
% Where the starting state after these tokens is kept: a folder named by
% a hash of the tokens and of the source vehicle's files, so that a
% changed vehicle, or a changed way of saving (the version), gives a new
% folder and never reuses an old state
stateVersion = 1;
keyText = sprintf('v%d;%s;%s', stateVersion, sourceFingerprint, strjoin(tokens, '|'));
digest = java.security.MessageDigest.getInstance('MD5');
digest.update(uint8(keyText));
hashText = sprintf('%02x', typecast(digest.digest(), 'uint8'));
stateFolder = fullfile(stateCache, ['state_' hashText(1:16)]);
end % Ends fcn_INTERNAL_stateFolder

%% fcn_INTERNAL_folderFingerprint
function fingerprint = fcn_INTERNAL_folderFingerprint(folder)
% One hash of every file in a folder and its subfolders: each file's
% name (relative to the folder) and its bytes. File times play no part.
listing = dir(fullfile(folder, '**', '*'));
listing = listing(~[listing.isdir]);
fullNames = sort(fullfile({listing.folder}, {listing.name}));
digest = java.security.MessageDigest.getInstance('MD5');
for ithFile = 1:numel(fullNames)
    digest.update(uint8(fullNames{ithFile}(numel(folder) + 2:end)));
    bytes = fcn_INTERNAL_readBytes(fullNames{ithFile});
    if ~isempty(bytes)
        digest.update(bytes);
    end
end
fingerprint = sprintf('%02x', typecast(digest.digest(), 'uint8'));
end % Ends fcn_INTERNAL_folderFingerprint

%% fcn_INTERNAL_damage
function [press, note] = fcn_INTERNAL_damage(press, parts)
% Damages one file of the working copy in one stated way. The file's
% bytes are kept first, so that the token putBack can restore them. A
% file "removed" is moved into the case's "removed" folder, never deleted.
kind = parts{1};
key = '';
if numel(parts) > 1
    key = parts{2};
end
switch kind
    case 'emptyFilter'
        key = 'Labels';
    case 'lampRename'
        key = 'Lamps';
    case {'answerNoFingerprint', 'unknownGate'}
        key = 'Answers';
    case 'flipsNoMatch'
        key = 'Flips';
end
fileName = fcn_INTERNAL_fileOf(press, key, press.WorkFolder);
if ~isfile(fileName)
    error('CarMesh3D:badCase', 'The file to damage does not exist: %s', fileName);
end
press.DamagedFile = fileName;
press.DamagedBytes = fcn_INTERNAL_readBytes(fileName);
[~, shortName, extension] = fileparts(fileName);
note = sprintf('%s of %s%s', kind, shortName, extension);
switch kind
    case 'garbage'
        fcn_INTERNAL_writeBytes(fileName, uint8('this is not a file of its kind'));
    case 'remove'
        movefile(fileName, fullfile(press.RemovedFolder, [shortName extension]));
    case 'emptyFilter'
        loaded = load(fileName);
        edits = loaded.labelEditsAfterSimplify;
        edits{end}.Points = zeros(0, 3);
        loaded.labelEditsAfterSimplify = edits;
        save(fileName, '-struct', 'loaded');
        note = sprintf('%s (the last of %d edits)', note, numel(edits));
    case 'lampRename'
        lampTable = readtable(fileName, 'TextType', 'char', 'Delimiter', ',', 'VariableNamingRule', 'preserve');
        note = sprintf('%s (unit "%s" renamed "made-up lamp")', note, lampTable.Unit{1});
        lampTable.Unit{1} = 'made-up lamp';
        writetable(lampTable, fileName);
    case 'answerNoFingerprint'
        loaded = load(fileName);
        row = find(loaded.vvAnswers.Key == "lampsAndGlass", 1);
        loaded.vvAnswers.Fingerprint(row) = "";
        save(fileName, '-struct', 'loaded');
        note = sprintf('%s (row %d, answer "%s")', note, row, char(loaded.vvAnswers.Answer(row)));
    case 'unknownGate'
        loaded = load(fileName);
        newRow = loaded.vvAnswers(1,:);
        newRow.Assessment = "madeUpAssessment";
        newRow.Key = "madeUpGate";
        loaded.vvAnswers = [loaded.vvAnswers; newRow];
        save(fileName, '-struct', 'loaded');
    case 'flipsNoMatch'
        loaded = load(fileName);
        numBefore = size(loaded.faceFlips.Points, 1);
        loaded.faceFlips.Points = [loaded.faceFlips.Points; 50 + (1:5)', 50*ones(5,1), 50*ones(5,1)];
        loaded.faceFlips.Normals = [loaded.faceFlips.Normals; repmat([0 0 1], 5, 1)];
        save(fileName, '-struct', 'loaded');
        note = sprintf('%s (5 flips far from the mesh added to %d)', note, numBefore);
    case 'missingVariable'
        notTheVariable = 1;        save(fileName, 'notTheVariable');
    case 'wrongFields'
        faceFlips = struct('NotPoints', 1, 'NotNormals', 2);        save(fileName, 'faceFlips');
    otherwise
        error('CarMesh3D:unknownToken', 'The damage ''%s'' is not one this function can make.', kind);
end
end % Ends fcn_INTERNAL_damage

%% fcn_INTERNAL_fileOf
function fileName = fcn_INTERNAL_fileOf(press, key, folder)
% The full name of one process file in a folder (the working copy or the
% library copy), by its short key
ID = press.VehicleID;
switch key
    case 'Labels'
        relativeName = sprintf('labelEdits_%s.mat', ID);
    case 'Flips'
        relativeName = sprintf('faceFlips_%s.mat', ID);
    case 'Lamps'
        relativeName = sprintf('lampFunctions_%s.csv', ID);
    case 'Mesh'
        relativeName = sprintf('vehicleMesh_%s.mat', ID);
    case 'Answers'
        relativeName = fullfile('checks', sprintf('review_%s.mat', ID));
    case 'BuildRecord'
        relativeName = fullfile('checks', sprintf('buildInputs_%s.mat', ID));
    case 'Journal'
        relativeName = sprintf('meshHistory_%s.csv', ID);
    case 'Stage1'
        relativeName = fullfile('cache', 'stage1_mesh.mat');
    case 'Parameters'
        relativeName = sprintf('vehicleParameters_%s.mat', ID);
    case 'RawMesh'
        relativeName = sprintf('rawMesh_%s.mat', ID);
    otherwise
        error('CarMesh3D:badCase', 'No process file is known by the key ''%s''.', key);
end
fileName = fullfile(folder, relativeName);
end % Ends fcn_INTERNAL_fileOf

%% fcn_INTERNAL_hashes
function hashes = fcn_INTERNAL_hashes(press, folder)
% A hash of each process file's bytes in one folder
keys = {'Labels', 'Flips', 'Lamps', 'Mesh', 'Answers', 'BuildRecord', 'Journal', 'Stage1', 'Parameters', 'RawMesh'};
hashes = struct();
for ithKey = 1:numel(keys)
    if isempty(folder)
        hashes.(keys{ithKey}) = 'none';
    else
        hashes.(keys{ithKey}) = fcn_INTERNAL_hash(fcn_INTERNAL_fileOf(press, keys{ithKey}, folder));
    end
end
end % Ends fcn_INTERNAL_hashes

%% fcn_INTERNAL_hash
function hashText = fcn_INTERNAL_hash(fileName)
% A short hash of a file's bytes; 'none' when the file does not exist
if ~isfile(fileName)
    hashText = 'none';
    return;
end
digest = java.security.MessageDigest.getInstance('MD5');
bytes = fcn_INTERNAL_readBytes(fileName);
if ~isempty(bytes)
    digest.update(bytes);
end
hashText = sprintf('%02x', typecast(digest.digest(), 'uint8'));
hashText = hashText(1:8);
end % Ends fcn_INTERNAL_hash

%% fcn_INTERNAL_readBytes
function bytes = fcn_INTERNAL_readBytes(fileName)
% A file's bytes
fileID = fopen(fileName, 'r');
bytes = fread(fileID, Inf, '*uint8');
fclose(fileID);
end % Ends fcn_INTERNAL_readBytes

%% fcn_INTERNAL_writeBytes
function fcn_INTERNAL_writeBytes(fileName, bytes)
% A file written from bytes (its folder made if it is not there)
folder = fileparts(fileName);
if ~isfolder(folder)
    mkdir(folder);
end
fileID = fopen(fileName, 'w');
fwrite(fileID, bytes);
fclose(fileID);
end % Ends fcn_INTERNAL_writeBytes

%% fcn_INTERNAL_snapshot
function snapshot = fcn_INTERNAL_snapshot(press, flagReadMarks)
% What the main window says now, and a hash of each process file's bytes
% in the working copy and in the library copy. Before the window is open,
% the marks are empty and the working copy has no files. With
% flagReadMarks false only the files are read (for after an error of the
% window itself): the marks stay empty and FlagMarksRead is false.
snapshot = fcn_INTERNAL_emptySnapshot();
snapshot.Library = fcn_INTERNAL_hashes(press, press.LibraryFolder);
snapshot.JournalLines.Library = fcn_INTERNAL_journalLines(fcn_INTERNAL_fileOf(press, 'Journal', press.LibraryFolder));
if isempty(press.Window)
    snapshot.Work = fcn_INTERNAL_hashes(press, '');
    return;
end
snapshot.Work = fcn_INTERNAL_hashes(press, press.WorkFolder);
snapshot.JournalLines.Work = fcn_INTERNAL_journalLines(fcn_INTERNAL_fileOf(press, 'Journal', press.WorkFolder));
snapshot.Approval = fcn_INTERNAL_approval(fcn_INTERNAL_fileOf(press, 'Answers', press.WorkFolder));
if ~flagReadMarks
    return;
end
window = press.Window;
% (each of the three readings below refreshes the window's marks itself)
snapshot.ActionMarks = window.ActionMarks();
snapshot.GateMarks = window.GateMarks();
snapshot.ActionTexts = window.ActionTexts();
changes = window.Changes();
if ~isempty(changes)
    snapshot.Changes = changes(:)';
end
snapshot.FlagMarksRead = true;
damageWords = {'damaged', 'cannot be read', 'could not be read', 'not readable', 'unreadable'};
allTexts = lower(strjoin(cellfun(@fcn_INTERNAL_text, snapshot.ActionTexts, 'UniformOutput', false), ' | '));
snapshot.FlagSaidDamaged = any(cellfun(@(word) contains(allTexts, word), damageWords));
% The marks in the words of the design file's section 6.3
for ithStep = 1:7
    snapshot.Steps{ithStep} = fcn_INTERNAL_text(snapshot.ActionMarks{ithStep});
    if strcmp(snapshot.Steps{ithStep}, '-')
        snapshot.Steps{ithStep} = '';
    end
end
for ithGate = 1:6
    switch fcn_INTERNAL_text(snapshot.GateMarks{ithGate})
        case 'done'
            if ithGate <= 2
                snapshot.Gates{ithGate} = 'passed';
            else
                snapshot.Gates{ithGate} = 'implied';
            end
        case 'failed'
            snapshot.Gates{ithGate} = 'failed';
        case 'outOfDate'
            snapshot.Gates{ithGate} = 'stale';
        otherwise   % ('notDone', 'cannotStart', or unlit)
            snapshot.Gates{ithGate} = 'notChecked';
    end
end
end % Ends fcn_INTERNAL_snapshot

%% fcn_INTERNAL_emptySnapshot
function snapshot = fcn_INTERNAL_emptySnapshot()
% A snapshot with nothing in it yet
snapshot = struct('ActionMarks', {repmat({''}, 1, 7)}, 'GateMarks', {repmat({''}, 1, 6)}, ...
    'ActionTexts', {repmat({''}, 1, 7)}, 'Steps', {repmat({''}, 1, 7)}, 'Gates', {repmat({''}, 1, 6)}, ...
    'Changes', {{}}, 'Work', struct(), 'Library', struct(), 'JournalLines', struct('Work', 0, 'Library', 0), ...
    'Approval', struct('Decision', '', 'When', '', 'NumRestedOn', NaN, 'NumRestedOnDiffer', NaN), 'FlagSaidDamaged', false, ...
    'FlagMarksRead', false);
keys = {'Labels', 'Flips', 'Lamps', 'Mesh', 'Answers', 'BuildRecord', 'Journal', 'Stage1', 'Parameters', 'RawMesh'};
for ithKey = 1:numel(keys)
    snapshot.Work.(keys{ithKey}) = 'none';
    snapshot.Library.(keys{ithKey}) = 'none';
end
end % Ends fcn_INTERNAL_emptySnapshot

%% fcn_INTERNAL_compare
function [differences, tags] = fcn_INTERNAL_compare(caseEntry, seen)
% Where what was seen after the Action differs from the case's expected
% result, one line each, and each line's tag ('' when the kind of
% difference is not known by itself). The expected result is never
% changed here: it is only read.
expected = caseEntry.Expected;
differences = {};
tags = {};
if ~isempty(seen.ErrorText)
    differences{end+1} = sprintf('stopped with an error: %s', seen.ErrorText);
    tags{end+1} = '';
end
if ~isempty(seen.StartNotDone)
    differences{end+1} = sprintf('the start could not be made: today''s window did not do %s', strjoin(seen.StartNotDone, ', '));
    tags{end+1} = '';
end
if expected.FlagRefused && ~seen.FlagRefused
    differences{end+1} = 'expected refused; the action went through';
    tags{end+1} = '';
elseif ~expected.FlagRefused && seen.FlagRefused
    differences{end+1} = 'expected to go through; the action did nothing';
    tags{end+1} = '';
end

% The state after
[stateLines, stateTags] = fcn_INTERNAL_compareState(expected, seen.After, 'after the action');
differences = [differences, stateLines];
tags = [tags, stateTags];

% The files. A refused action, and one for which every file is to be
% kept, may write nothing at all: every hashed file of both copies (the
% journal, the answers, the cache and the inputs included) keeps its
% bytes, and the list of files not committed stays the same.
sevenFiles = {'Labels', 'Flips', 'Lamps', 'Mesh', 'Answers', 'BuildRecord', 'Journal'};
flagNothingWritten = expected.FlagRefused || isempty(setdiff(sevenFiles, expected.FilesKeep));
if flagNothingWritten
    if ~isempty(seen.ChangedWork) || ~isempty(seen.ChangedLibrary) || ~isempty(seen.NewChanges) || ~isempty(seen.GoneChanges)
        differences{end+1} = sprintf(['nothing was to be written; changed in the working copy [%s], in the library copy [%s]; ' ...
            'files not committed: new [%s], gone [%s]'], strjoin(seen.ChangedWork, ', '), strjoin(seen.ChangedLibrary, ', '), ...
            strjoin(seen.NewChanges, ', '), strjoin(seen.GoneChanges, ', '));
        tags{end+1} = '';
    end
else
    % (the journal is judged by its lines, below, not by its bytes)
    notChanged = setdiff(setdiff(expected.FilesChange, {'Journal'}), seen.ChangedWork);
    if ~isempty(notChanged)
        differences{end+1} = sprintf('working copy: expected to change and did not: %s', strjoin(notChanged, ', '));
        tags{end+1} = '';
    end
    changed = intersect(setdiff(expected.FilesKeep, {'Journal'}), seen.ChangedWork);
    if ~isempty(changed)
        differences{end+1} = sprintf('working copy: expected to keep its bytes and changed: %s', strjoin(changed, ', '));
        tags{end+1} = '';
    end
    notChanged = setdiff(expected.LibraryChange, seen.ChangedLibrary);
    if ~isempty(notChanged)
        differences{end+1} = sprintf('library copy: expected to change and did not: %s', strjoin(notChanged, ', '));
        tags{end+1} = '';
    end
    changed = intersect(expected.LibraryKeep, seen.ChangedLibrary);
    if ~isempty(changed)
        differences{end+1} = sprintf('library copy: expected to keep its bytes and changed: %s', strjoin(changed, ', '));
        tags{end+1} = '';
    end
    % The journal of the working copy, by its lines
    linesAdded = seen.After.JournalLines.Work - seen.Before.JournalLines.Work;
    if isequal(expected.JournalLines, 1) && linesAdded == 0
        differences{end+1} = 'journal: expected exactly one line added; none was written';
        tags{end+1} = 'NEW:journal';
    elseif isequal(expected.JournalLines, 1) && linesAdded ~= 1
        differences{end+1} = sprintf('journal: expected exactly one line added; its lines went from %d to %d', ...
            seen.Before.JournalLines.Work, seen.After.JournalLines.Work);
        tags{end+1} = '';
    elseif isequal(expected.JournalLines, 0) && linesAdded ~= 0
        differences{end+1} = sprintf('journal: expected unchanged; its lines went from %d to %d', ...
            seen.Before.JournalLines.Work, seen.After.JournalLines.Work);
        tags{end+1} = '';
    end
end

% The set-aside folders
if ~isnan(expected.NumSetAside) && seen.NumSetAside ~= expected.NumSetAside
    differences{end+1} = sprintf('set-aside folders: expected %d, seen %d', expected.NumSetAside, seen.NumSetAside);
    tags{end+1} = '';
end
if expected.FlagSetAsideUnchanged && ~isequal(seen.SetAsideUnchanged, true)
    differences{end+1} = sprintf('set aside: expected every file of the working copy unchanged in the set-aside folder; %s', seen.SetAsideNote);
    tags{end+1} = '';
end

% The approval and what it rested on (read from the review file)
% (a new approval: its time differs from the one the file held before,
% since the library copy already holds an older approval; it rests on
% some answers; and each of those has the fingerprint the same answer
% has in the file now)
if expected.FlagApprovalRestedOn
    approvalNow = seen.After.Approval;
    flagNew = strcmp(approvalNow.Decision, 'Approve') && ~isempty(approvalNow.When) && ~strcmp(approvalNow.When, seen.Before.Approval.When);
    if ~(flagNew && approvalNow.NumRestedOn > 0 && isequal(approvalNow.NumRestedOnDiffer, 0))
        differences{end+1} = sprintf(['approval: expected a new approval that records the fingerprints it rested on; the file holds decision ''%s'' ' ...
            'of %s (before the action: %s), with %g rested-on row(s), %g of them with another fingerprint than the answer has now'], ...
            approvalNow.Decision, approvalNow.When, seen.Before.Approval.When, approvalNow.NumRestedOn, approvalNow.NumRestedOnDiffer);
        tags{end+1} = '';
    end
end
% (KeptInVersions is for the repairs, which today's windows do not have:
% it is not compared here)
end % Ends fcn_INTERNAL_compare

%% fcn_INTERNAL_compareState
function [differences, tags] = fcn_INTERNAL_compareState(expected, snapshot, whenText)
% Where the window's marks differ from an expected state (gates, steps,
% class), one line each, with each line's tag. Today's window has no
% class and no "held": an expected class 'error' (no step or gate has a
% state) is met only if a status text says a file is damaged, and an
% expected 'held' is met by 'notChecked', which is how a held gate is to
% be shown (D011). For 'offNominal' the marks alone are compared.
differences = {};
tags = {};
% (no marks to compare: the window was not open yet, or it stopped with
% an error when its marks were read. That is a difference of its own,
% unless nothing was expected of the marks.)
if ~snapshot.FlagMarksRead
    flagNothingExpected = iscell(expected.Gates) && all(cellfun(@isempty, expected.Gates)) ...
        && iscell(expected.Steps) && all(cellfun(@isempty, expected.Steps)) && ~strcmp(expected.Class, 'error');
    if ~flagNothingExpected
        differences{end+1} = sprintf('%s: the window''s marks could not be read', whenText);
        tags{end+1} = '';
    end
    return;
end
if strcmp(expected.Class, 'error')
    if ~snapshot.FlagSaidDamaged
        fileText = '';
        if isfield(expected, 'FindingFile') && ~isempty(expected.FindingFile)
            fileText = sprintf(' naming the file %s', expected.FindingFile);
        end
        differences{end+1} = sprintf(['%s: expected class error%s, with no step or gate state; the window shows marks ' ...
            '(gates %s; steps %s) and no status text says a file is damaged or cannot be read'], whenText, fileText, ...
            strjoin(snapshot.Gates, '|'), strjoin(snapshot.Steps, '|'));
        tags{end+1} = 'DF10';
    end
    return;
end
if iscell(expected.Gates)
    for ithGate = 1:6
        want = expected.Gates{ithGate};
        got = snapshot.Gates{ithGate};
        flagMet = isempty(want) || strcmp(want, got) || (strcmp(want, 'held') && strcmp(got, 'notChecked'));
        if ~flagMet
            differences{end+1} = sprintf('%s, gate %d: expected %s, seen %s (mark ''%s'')', whenText, ithGate, want, got, ...
                fcn_INTERNAL_text(snapshot.GateMarks{ithGate})); %#ok<AGROW>
            % (W002 is: a gate whose own step is done reads passed below a
            % gate that is not passed. A gate that reads passed while its
            % own step is not done is something else, and gets no tag.)
            if strcmp(want, 'held') && strcmp(got, 'implied') && strcmp(snapshot.Steps{ithGate}, 'done')
                tags{end+1} = 'W002'; %#ok<AGROW>
            else
                tags{end+1} = ''; %#ok<AGROW>
            end
        end
    end
end
if iscell(expected.Steps)
    for ithStep = 1:7
        want = expected.Steps{ithStep};
        got = snapshot.Steps{ithStep};
        if ~isempty(want) && ~strcmp(want, got)
            differences{end+1} = sprintf('%s, step %d: expected %s, seen %s (text: %s)', whenText, ithStep, want, got, ...
                fcn_INTERNAL_text(snapshot.ActionTexts{ithStep})); %#ok<AGROW>
            tags{end+1} = ''; %#ok<AGROW>
        end
    end
end
end % Ends fcn_INTERNAL_compareState

%% fcn_INTERNAL_refuseVehicleFolders
function fcn_INTERNAL_refuseVehicleFolders(folder, optionName, repoRoot)
% Stops with an error if a folder for test data is the repo's folder or
% lies anywhere inside it: its vehicle folders (Data, DataSomeday,
% Working, LargeData), its Functions, or any other (full paths compared,
% whatever the case of the letters)
if isempty(folder)
    return;
end
if isempty(regexp(folder, '^([A-Za-z]:|[\\/])', 'once'))
    folder = fullfile(pwd, folder);   % (a relative name is taken from the current folder)
end
fullName = lower(char(java.io.File(folder).getCanonicalPath()));
guardName = lower(char(java.io.File(repoRoot).getCanonicalPath()));
if strcmp(fullName, guardName) || startsWith(fullName, [guardName filesep])
    error('CarMesh3D:badTestFolder', ['%s may not be the repo''s folder or lie inside it (%s): the cases are test data, ' ...
        'and belong in the temporary folder.'], optionName, folder);
end
end % Ends fcn_INTERNAL_refuseVehicleFolders

%% fcn_INTERNAL_findState
function stateFolder = fcn_INTERNAL_findState(baseFolder)
% The saved state of this name that is whole (it has complete.txt): the
% folder itself, or one made beside it (_2, _3, ...) after an earlier
% one was cut short. '' when there is none.
stateFolder = '';
if isfile(fullfile(baseFolder, 'complete.txt'))
    stateFolder = baseFolder;
    return;
end
others = dir([baseFolder '_*']);
for ithOther = 1:numel(others)
    candidate = fullfile(others(ithOther).folder, others(ithOther).name);
    if others(ithOther).isdir && isfile(fullfile(candidate, 'complete.txt'))
        stateFolder = candidate;
        return;
    end
end
end % Ends fcn_INTERNAL_findState

%% fcn_INTERNAL_newStateFolder
function stateFolder = fcn_INTERNAL_newStateFolder(baseFolder)
% A folder name for a new saved state that does not exist yet: the name
% itself, or the first of _2, _3, ... (nothing is overwritten or removed)
stateFolder = baseFolder;
number = 1;
while isfolder(stateFolder)
    number = number + 1;
    stateFolder = sprintf('%s_%d', baseFolder, number);
end
end % Ends fcn_INTERNAL_newStateFolder

%% fcn_INTERNAL_folderHashes
function hashes = fcn_INTERNAL_folderHashes(folder)
% A hash of every file in a folder and its subfolders, by the file's
% name relative to the folder
hashes = containers.Map('KeyType', 'char', 'ValueType', 'char');
listing = dir(fullfile(folder, '**', '*'));
listing = listing(~[listing.isdir]);
for ithFile = 1:numel(listing)
    fullName = fullfile(listing(ithFile).folder, listing(ithFile).name);
    hashes(fullName(numel(folder) + 2:end)) = fcn_INTERNAL_hash(fullName);
end
end % Ends fcn_INTERNAL_folderHashes

%% fcn_INTERNAL_journalLines
function numLines = fcn_INTERNAL_journalLines(fileName)
% The number of lines of a journal file (0 when there is no file)
numLines = 0;
if isfile(fileName)
    bytes = fcn_INTERNAL_readBytes(fileName);
    numLines = nnz(bytes == 10);
    if ~isempty(bytes) && bytes(end) ~= 10
        numLines = numLines + 1;   % (a last line with no line end)
    end
end
end % Ends fcn_INTERNAL_journalLines

%% fcn_INTERNAL_approval
function approval = fcn_INTERNAL_approval(fileName)
% The review's decision, when it was made, the number of answers it says
% it rested on, and how many of those rested-on answers carry another
% fingerprint than the same answer has in the file now; read from the
% review file ('' and NaN when they cannot be read). The fingerprints
% compared are the ones saved in the file: none is worked out again from
% the mesh here.
approval = struct('Decision', '', 'When', '', 'NumRestedOn', NaN, 'NumRestedOnDiffer', NaN);
try
    saved = load(fileName, 'vvSummary', 'vvAnswers');
    approval.Decision = char(saved.vvSummary.Decision);
    if isfield(saved.vvSummary, 'When')
        approval.When = char(saved.vvSummary.When);
    end
    approval.NumRestedOn = 0;
    if isfield(saved.vvSummary, 'RestedOn') && ~isempty(saved.vvSummary.RestedOn)
        restedOn = saved.vvSummary.RestedOn;
        approval.NumRestedOn = size(restedOn, 1);
        approval.NumRestedOnDiffer = 0;
        for ithRow = 1:height(restedOn)
            if restedOn.Status(ithRow) ~= "answered"
                continue;   % (an answer it did not rest on: skipped, stale or turned off)
            end
            match = find(saved.vvAnswers.Assessment == restedOn.Assessment(ithRow) & saved.vvAnswers.Key == restedOn.Key(ithRow), 1);
            if isempty(match) || saved.vvAnswers.Fingerprint(match) ~= restedOn.Fingerprint(ithRow)
                approval.NumRestedOnDiffer = approval.NumRestedOnDiffer + 1;
            end
        end
    end
catch
    % (the file could not be read to its end: the count of differing rows
    % is then unknown, never the zero it may have held part-way)
    approval.NumRestedOnDiffer = NaN;
end
end % Ends fcn_INTERNAL_approval

%% fcn_INTERNAL_child
function childFigure = fcn_INTERNAL_child(window, kind)
% The first open child window of a kind; empty when there is none
childFigure = [];
openChildren = window.Children();
if isempty(openChildren)
    return;
end
match = find(strcmp({openChildren.Kind}, kind), 1);
if ~isempty(match) && isvalid(openChildren(match).Figure)
    childFigure = openChildren(match).Figure;
end
end % Ends fcn_INTERNAL_child

%% fcn_INTERNAL_closeChildren
function fcn_INTERNAL_closeChildren(window)
% Closes every child window the main window still has open
openChildren = window.Children();
for ithChild = 1:numel(openChildren)
    if isvalid(openChildren(ithChild).Figure)
        close(openChildren(ithChild).Figure);
        drawnow;
    end
end
end % Ends fcn_INTERNAL_closeChildren

%% fcn_INTERNAL_text
function textOut = fcn_INTERNAL_text(value)
% A mark or text as one printable line ('-' for empty)
if isempty(value)
    textOut = '-';
else
    textOut = strrep(char(string(value)), newline, ' / ');
end
end % Ends fcn_INTERNAL_text

%% fcn_INTERNAL_cleanUp
function fcn_INTERNAL_cleanUp(figuresBefore, timersBefore, oldVisible, flagHadPreference, oldPreference)
% Leaves no window or timer of this run behind, whatever happened, and
% puts back the figure default and the build's shared preference
try
    figuresNow = findall(groot, 'Type', 'figure');
    for ithFigure = 1:numel(figuresNow)
        flagWasThere = any(arrayfun(@(old) isequal(old, figuresNow(ithFigure)), figuresBefore));
        if ~flagWasThere && isvalid(figuresNow(ithFigure))
            delete(figuresNow(ithFigure));
        end
    end
catch
end
try
    timersNow = timerfindall;
    for ithTimer = 1:numel(timersNow)
        flagWasThere = false;
        for ithOld = 1:numel(timersBefore)
            flagWasThere = flagWasThere || isequal(timersBefore(ithOld), timersNow(ithTimer));
        end
        if ~flagWasThere
            stop(timersNow(ithTimer));
            delete(timersNow(ithTimer));
        end
    end
catch
end
set(groot, 'DefaultFigureVisible', oldVisible);
try
    if flagHadPreference
        setpref('CarMesh3D', 'MainLastBuildSeconds', oldPreference);
    elseif ispref('CarMesh3D', 'MainLastBuildSeconds')
        rmpref('CarMesh3D', 'MainLastBuildSeconds');
    end
catch
end
end % Ends fcn_INTERNAL_cleanUp
