function context = fcn_CarMesh3D_actionBegin(folder, actionKey, options)
% fcn_CarMesh3D_actionBegin
% The FIRST of the two shared parts of every action of layer 4 ("one
% function per thing a person can do to a vehicle":
% Documents/Documentation_CarMesh3D_processStructure.md, section 7 and
% ruling RL58 of its section 11.9). Every action starts here, so that no
% action can skip a step: this function gathers the facts of the folder
% at depth 'full', classifies them, works out the state, and asks
% fcn_CarMesh3D_processAllowed whether the action may run. It also notes
% what the second shared part, fcn_CarMesh3D_actionEnd, needs to check
% the promises of the action's row of the transitions table afterwards.
%
% IT WRITES NOTHING. It opens no window, asks the person nothing, and
% reads the folders only through layer 3 (fcn_CarMesh3D_processGather)
% and layer 1 (the fcn_CarMesh3D_record... functions).
%
% THE TABLES ARE BUILT ONCE, HERE (fcn_CarMesh3D_processSteps), and handed
% to classify, decide and allowed as Tables=, and to the caller in
% context.Tables (ruling CG4).
%
% FACTS THAT WERE NOT STEADY. If a watched file changed while the facts
% were gathered, classify and decide refuse them (error
% CarMesh3D:factsNotSteady, ruling RL46). The facts are then gathered
% ONCE more. If they are still not steady, nothing is guessed:
% context.FlagAllowed is false, context.Reason is that error's message,
% and context.Class and context.State are empty.
%
% WHICH FOLDER IS WHICH. An action works on two folders of one vehicle:
% the library's copy and the working copy. The caller gives the folder
% the action is judged on first, and the OTHER one by name:
%   - judged on the working copy (commit, discard, set aside, every save):
%     folder is the working copy, LibraryFolder= the library's copy;
%   - judged on the library's copy (make a working copy): folder is the
%     library's copy, WorkingFolder= where the working copy would be.
% Both are handed to fcn_CarMesh3D_processGather, which tells the kind of
% folder from this and from the folders' own evidence (its header; ruling
% RL33), and makes every path canonical. context.LibraryFolder and
% context.WorkingFolder then say which folder has which part, as
% canonical paths ('' when it cannot be said).
%
% FORMAT:
%
%       context = fcn_CarMesh3D_actionBegin(folder, actionKey, (Target=target), (Mode=mode), (Notices=notices), ...
%           (LibraryFolder=libraryFolder), (WorkingFolder=workingFolder), (FigNum=figNum))
%
% INPUTS:
%
%      folder: the vehicle's folder the action is judged on (see above).
%      It must exist: fcn_CarMesh3D_processGather's error for a folder
%      that is not there (CarMesh3D:noFolder) is not caught here. Its
%      error for folders that do not belong together (CarMesh3D:badInput:
%      the names differ, or both are one folder) becomes a REFUSED
%      context: FlagAllowed false, Reason says why, Facts and State [],
%      LibraryFolder and WorkingFolder '', and nothing noted in Before.
%
%      There is no default folder for folder, LibraryFolder or
%      WorkingFolder: the caller names each (ruling RL73).
%
%      actionKey: the action's key, as in the transitions table's
%      ActionKeys ('makeWorkingCopy', 'commit', 'discard', 'setAside',
%      ...).
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Target, Mode, Notices: handed to fcn_CarMesh3D_processAllowed as
%      they are (the gate or finding the action is about; the mode of a
%      label save; the health check's notices for a repair). Defaults [],
%      '' and [].
%
%      LibraryFolder: the library's copy of this vehicle, when folder is
%      the working copy. '' (default): not given.
%
%      WorkingFolder: where this vehicle's working copy is or would be,
%      when folder is the library's copy. '' (default): not given.
%
%      FigNum: if given (and not -1), the answer is printed. Nothing is
%      plotted. -1 prints nothing (fast mode: the text inputs' classes
%      are not checked).
%
% OUTPUTS:
%
%      context: one structure:
%           Folder: the folder judged, canonical (as gather gives it)
%           ActionKey, Target, Mode, Notices: as given
%           LibraryFolder, WorkingFolder: the two folders' parts, as
%               canonical paths; '' when not known
%           Tables: the tables of fcn_CarMesh3D_processSteps
%           Facts: the facts, as fcn_CarMesh3D_processGather returns them
%           Class, Findings: as fcn_CarMesh3D_processClassify returns
%               them ('' and [] when the facts were not steady)
%           State: the state BEFORE the action, as
%               fcn_CarMesh3D_processDecide returns it ([] when the facts
%               were not steady)
%           FlagAllowed: true when the action may run
%           Reason: allowed's sentence, never empty
%           Rows: the rows of tables.Transitions whose Table is
%               'transition' and whose ActionKeys hold the action's key
%               (1 by 0 when the table has no such action)
%           Before: what fcn_CarMesh3D_actionEnd compares with afterwards:
%               Fingerprints: the six watched fingerprints of Folder
%               FolderFingerprint: Folder's whole-folder fingerprint
%                   (fcn_CarMesh3D_recordFolderFingerprint; '' when it is
%                   not complete)
%               LibraryFingerprint: the library copy's whole-folder
%                   fingerprint ('' when no library is known, or it is
%                   not complete)
%               JournalLines: how many lines Folder's journal holds (read
%                   through fcn_CarMesh3D_recordJournal; NaN when the
%                   journal is there and cannot be read)
%               Folder, Working, Library: one snapshot each, of the
%                   folder judged, of the working copy and of the
%                   library's copy. A snapshot is a structure:
%                   FlagGiven (a folder was named), Folder, Exists (the
%                   folder is there), ID, Fingerprints (the six),
%                   FolderFingerprint, FlagComplete, Files and
%                   FileFingerprints (every file a commit carries, with
%                   its own fingerprint; names in small letters with
%                   forward slashes), FlagWatched, Unreadable,
%                   StartRecord (the start record, or []),
%                   StartRecordExists, JournalLines, JournalReadable
%           Timer: a stopwatch started when this function was called (for
%               info.Seconds of fcn_CarMesh3D_actionEnd)
%           Seconds: how long this function took
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_processSteps, fcn_CarMesh3D_processGather,
%      fcn_CarMesh3D_processClassify, fcn_CarMesh3D_processDecide,
%      fcn_CarMesh3D_processAllowed,
%      fcn_CarMesh3D_recordFolderFingerprint,
%      fcn_CarMesh3D_recordRestedOn, fcn_CarMesh3D_recordJournal
%
% EXAMPLES:
%
%       context = fcn_CarMesh3D_actionBegin(workingFolder, 'commit', LibraryFolder=libraryFolder);
%       fprintf(1, '%d: %s\n', context.FlagAllowed, context.Reason);
%
%       See the script: script_test_fcn_CarMesh3D_actionBegin.m
%       for a full test suite.
%
% This function was written on 2026_12_28 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_actionBegin
%   % * First write (drafted with Claude): layer 4 of the process design,
%   %   % ruling RL58 of its section 11.9

% TO-DO:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_actionBegin
%   % * The snapshot reads every file a commit carries, whole, for both
%   %   % folders: measure it on the largest vehicle before plan step P5

arguments
    folder
    actionKey
    options.Target = []          % The gate (a number) or the finding (its code) the action is about
    options.Mode = ''            % 'markCovers' or 'nameLamps', for saveLabelEdits
    options.Notices = []         % The health check's notices, for a repair
    options.LibraryFolder = ''   % The library's copy, when folder is the working copy
    options.WorkingFolder = ''   % Where the working copy is or would be, when folder is the library's copy
    options.FigNum = []          % Prints the answer if given; -1 for fast mode
end

%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if the FigNum option is given
% a value of -1, which is not a valid figure number.
flag_max_speed = 0; % The default. This runs code with all error checking
if isequal(options.FigNum,-1)
    flag_do_debug = 0; % Flag to print on entry and exit, for debugging
    flag_check_inputs = 0; % Flag to perform input checking
    flag_max_speed = 1;
else
    % Check to see if we are externally setting debug mode to be "on"
    flag_do_debug = 0; % Flag to print on entry and exit, for debugging
    flag_check_inputs = 1; % Flag to perform input checking
    MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS = getenv("MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS");
    MATLABFLAG_CARMESH3D_FLAG_DO_DEBUG = getenv("MATLABFLAG_CARMESH3D_FLAG_DO_DEBUG");
    if ~isempty(MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS) && ~isempty(MATLABFLAG_CARMESH3D_FLAG_DO_DEBUG)
        flag_do_debug = str2double(MATLABFLAG_CARMESH3D_FLAG_DO_DEBUG);
        flag_check_inputs  = str2double(MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS);
    end
end

if flag_do_debug % If debugging is on, print on entry/exit to the function
    st = dbstack; %#ok<*UNRCH>
    fprintf(1,'STARTING function: %s, in file: %s\n',st(1).name,st(1).file);
end

%% check input arguments?
if 0==flag_max_speed
    if flag_check_inputs
        % Check the text inputs
        if ~((ischar(actionKey) && isrow(actionKey)) || (isstring(actionKey) && isscalar(actionKey)))
            error('CarMesh3D:badInput', 'The action must be one name, as text.');
        end
        for name = {'LibraryFolder', 'WorkingFolder', 'Mode'}
            value = options.(name{1});
            if ~(ischar(value) || (isstring(value) && isscalar(value)))
                error('CarMesh3D:badInput', '%s must be text.', name{1});
            end
        end
    end
end

% Does the user want the answer printed? (nothing is plotted)
flag_do_plots = 0;
if 0==flag_max_speed && ~isempty(options.FigNum)
    flag_do_plots = 1;
end

%% Main code starts here

beginTimer = tic;
actionKey = char(actionKey);
libraryGiven = char(options.LibraryFolder);
workingGiven = char(options.WorkingFolder);

% The tables, built once and handed on (ruling CG4)
tables = fcn_CarMesh3D_processSteps(FigNum=-1);
allRows = tables.Transitions;
flagMine = false(1, numel(allRows));
for ith_row = 1:numel(allRows)
    flagMine(ith_row) = strcmp(allRows(ith_row).Table, 'transition') && any(strcmp(allRows(ith_row).ActionKeys, actionKey));
end

% Gather, classify, decide. Facts that were not steady are gathered once
% more (ruling RL46); still not steady: refused, with that reason.
folderClass = '';
findings = [];
state = [];
notSteadyReason = '';
notTogetherReason = '';
facts = [];
for ith_try = 1:2
    try
        facts = fcn_CarMesh3D_processGather(folder, LibraryFolder=libraryGiven, WorkingFolder=workingGiven, Depth='full', FigNum=-1);
    catch gatherError
        % (folders that do not belong together: refused, not an error)
        if ~strcmp(gatherError.identifier, 'CarMesh3D:badInput')
            rethrow(gatherError);
        end
        notTogetherReason = gatherError.message;
        break;
    end
    try
        [folderClass, findings] = fcn_CarMesh3D_processClassify(facts, Tables=tables, FigNum=-1);
        state = fcn_CarMesh3D_processDecide(facts, folderClass, findings, Tables=tables, FigNum=-1);
        notSteadyReason = '';
        break;
    catch decideError
        if ~strcmp(decideError.identifier, 'CarMesh3D:factsNotSteady')
            rethrow(decideError);
        end
        folderClass = '';
        findings = [];
        state = [];
        notSteadyReason = decideError.message;
    end
end

% May the action run?
if ~isempty(notTogetherReason)
    flagAllowed = false;
    reason = sprintf('Refused: the folders given do not belong together. %s', notTogetherReason);
elseif isempty(notSteadyReason)
    [flagAllowed, reason] = fcn_CarMesh3D_processAllowed(state, actionKey, Tables=tables, ...
        Target=options.Target, Mode=options.Mode, Notices=options.Notices, FigNum=-1);
else
    flagAllowed = false;
    reason = sprintf('Refused: the facts of the folder were gathered twice and were not steady either time. %s', notSteadyReason);
end

% Which folder has which part (canonical paths, from gather)
libraryFolder = '';
workingFolder = '';
if isempty(facts)
    % (gather refused the folders: only the folder judged is named, and
    % nothing is noted, since nothing will be written or compared)
    judgedFolder = char(java.io.File(char(folder)).getCanonicalPath());
else
    judgedFolder = facts.Folder;
    if facts.Library.FlagGiven
        libraryFolder = facts.Library.Folder;
    elseif facts.Library.FlagSameAsFolder
        libraryFolder = judgedFolder;
    end
    if facts.WorkingCopy.FlagGiven
        workingFolder = facts.WorkingCopy.Folder;
    end
    if isempty(libraryFolder) && ~isempty(workingFolder) && ~fcn_INTERNAL_sameFolder(workingFolder, judgedFolder)
        libraryFolder = judgedFolder;
    end
    if isempty(workingFolder) && ~isempty(libraryFolder) && ~fcn_INTERNAL_sameFolder(libraryFolder, judgedFolder)
        workingFolder = judgedFolder;
    end
end

% What fcn_CarMesh3D_actionEnd compares with afterwards
before = struct();
if isempty(facts)
    before.Folder = fcn_INTERNAL_snapshot('');
else
    before.Folder = fcn_INTERNAL_snapshot(judgedFolder);
end
if fcn_INTERNAL_sameFolder(workingFolder, judgedFolder)
    before.Working = before.Folder;
else
    before.Working = fcn_INTERNAL_snapshot(workingFolder);
end
if fcn_INTERNAL_sameFolder(libraryFolder, judgedFolder)
    before.Library = before.Folder;
else
    before.Library = fcn_INTERNAL_snapshot(libraryFolder);
end
before.Fingerprints = before.Folder.Fingerprints;
before.FolderFingerprint = before.Folder.FolderFingerprint;
before.LibraryFingerprint = before.Library.FolderFingerprint;
before.JournalLines = before.Folder.JournalLines;

context = struct();
context.Folder = judgedFolder;
context.ActionKey = actionKey;
context.Target = options.Target;
context.Mode = char(options.Mode);
context.Notices = options.Notices;
context.LibraryFolder = libraryFolder;
context.WorkingFolder = workingFolder;
context.Tables = tables;
context.Facts = facts;
context.Class = folderClass;
context.Findings = findings;
context.State = state;
context.FlagAllowed = flagAllowed;
context.Reason = reason;
context.Rows = allRows(flagMine);
context.Before = before;
context.Timer = beginTimer;
context.Seconds = toc(beginTimer);

%% Any debugging?
% (nothing is drawn: the answer, as text)
if flag_do_plots
    fprintf(1, 'Action "%s" on %s: allowed %d. %s\n', actionKey, judgedFolder, flagAllowed, reason);
end

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function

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

%% fcn_INTERNAL_sameFolder
function flagSame = fcn_INTERNAL_sameFolder(folderOne, folderTwo)
% True when two canonical paths are the same folder: the same text,
% ignoring letter case on Windows. Two empty names are not "the same".
if isempty(folderOne) || isempty(folderTwo)
    flagSame = false;
elseif ispc
    flagSame = strcmpi(folderOne, folderTwo);
else
    flagSame = strcmp(folderOne, folderTwo);
end
end % Ends fcn_INTERNAL_sameFolder

%% fcn_INTERNAL_snapshot
function snapshot = fcn_INTERNAL_snapshot(folder)
% What one folder holds, as fingerprints, read through layer 1 only: the
% six watched fingerprints, the whole-folder fingerprint with every
% carried file's own, the start record, and the journal's line count. A
% folder that is not there (or was not named) gives Exists false and the
% empty values; that is an answer, not an error.
emptySix = struct('Labels', '', 'Flips', '', 'Script', '', 'Parameters', '', 'RawMesh', '', 'Mesh', '');
snapshot = struct('FlagGiven', ~isempty(folder), 'Folder', folder, 'Exists', false, 'ID', '', 'Fingerprints', emptySix, ...
    'FolderFingerprint', '', 'FlagComplete', false, 'Files', {cell(1, 0)}, 'FileFingerprints', {cell(1, 0)}, 'FlagWatched', false(1, 0), ...
    'Unreadable', {cell(1, 0)}, 'StartRecord', [], 'StartRecordExists', false, 'JournalLines', 0, 'JournalReadable', true);
if isempty(folder)
    return;
end
try
    [folderFingerprint, folderInfo] = fcn_CarMesh3D_recordFolderFingerprint(folder, FigNum=-1);
catch folderError
    if strcmp(folderError.identifier, 'CarMesh3D:noFolder')
        return;   % (the folder is not there)
    end
    rethrow(folderError);
end
snapshot.Exists = true;
snapshot.ID = folderInfo.ID;
if folderInfo.Watched.FlagRead
    snapshot.Fingerprints = folderInfo.Watched.Fingerprints;
end
snapshot.FolderFingerprint = char(folderFingerprint.Fingerprint);
snapshot.FlagComplete = logical(folderInfo.FlagComplete) && ~isempty(snapshot.FolderFingerprint);
snapshot.Files = folderInfo.Files;
snapshot.FileFingerprints = folderInfo.FileFingerprints;
snapshot.FlagWatched = folderInfo.FlagWatched;
snapshot.Unreadable = folderInfo.Unreadable;
[snapshot.StartRecord, startInfo] = fcn_CarMesh3D_recordRestedOn(folder, 'start', FigNum=-1);
snapshot.StartRecordExists = logical(startInfo.Exists);
[journal, journalInfo] = fcn_CarMesh3D_recordJournal(folder, FigNum=-1);
snapshot.JournalReadable = logical(journalInfo.Readable);
if snapshot.JournalReadable
    snapshot.JournalLines = height(journal);
else
    snapshot.JournalLines = NaN;
end
end % Ends fcn_INTERNAL_snapshot
