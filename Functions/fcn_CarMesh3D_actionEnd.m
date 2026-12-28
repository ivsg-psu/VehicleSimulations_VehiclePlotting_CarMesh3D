function [state, info] = fcn_CarMesh3D_actionEnd(context, info, options)
% fcn_CarMesh3D_actionEnd
% The SECOND of the two shared parts of every action of layer 4
% (Documents/Documentation_CarMesh3D_processStructure.md, section 7 and
% ruling RL58 of its section 11.9). Every action ends here, whatever
% happened, so that no action can skip a step. It gathers, classifies and
% decides again, returns the state AFTER the action, and checks the
% promises of the action's row of the transitions table against what
% fcn_CarMesh3D_actionBegin noted before (context.Before):
%   - every name in the row's MustNotChange still has the fingerprint it
%     had;
%   - the journal gained exactly the row's JournalLines lines of the
%     ACTION'S OWN, and no line that the row does not account for (see THE
%     JOURNAL'S LINES below);
%   - every name in the row's MustChange did change, where a fingerprint
%     can show it.
% A BROKEN PROMISE IS NEVER HIDDEN AND NEVER "REPAIRED" HERE: it becomes a
% plain sentence in info.Broken, and info.FlagDone is then false. A
% promise that this function has no like-for-like evidence for is named
% in info.NotChecked, with the reason, so that nobody takes silence for a
% check.
%
% THE JOURNAL'S LINES (ruling RL70). The writers of layer 1 each add a
% line of their own, so the journal gains more than a row's JournalLines.
% The lines added are sorted:
%   (a) the action's own: those whose Action is info.JournalAction. There
%       must be exactly the row's JournalLines of them (at most, when the
%       action stopped part-way);
%   (b) carried lines: those in info.CarriedLines (a commit carries the
%       working copy's journal: ruling RL62). Allowed;
%   (s) the script's lines: those in info.ScriptLines, the lines the
%       vehicle's own script wrote in the journal while the action ran it
%       (a build writes one, "built", with no file name in its Details).
%       Allowed ONLY for a row whose ActionKey is 'build' or
%       'importModel'; for any other row, lines handed in so are a broken
%       promise, named, and account for nothing;
%   (c) every other line must be a record writer's line for something the
%       row lets change: its Details is "<File>: <Before> -> <After>", and
%       the file is the one the EDIT HERE block gives for a name of the
%       row's MustChange or MayChange. A row that makes a fresh working
%       copy (its MustChange holds WorkingCopy and StartRecord) also
%       allows the names of row TR01, the action that makes it (ruling
%       RL61). Any other line is a broken promise, named.
%
% IT WRITES NOTHING, opens no window and asks the person nothing. It
% reads the folders through fcn_CarMesh3D_actionBegin (which is how it
% gathers, classifies and decides again: the same code as before the
% action, so the two states are worked out the same way) and through
% layer 1.
%
% THREE WAYS IN:
%   1. The action was REFUSED by allowed (context.FlagAllowed is false):
%      nothing was written, so nothing is gathered. The state returned is
%      the state before, and info.Refused is allowed's reason.
%   2. A DRY RUN (info.FlagDryRun is true): the same; nothing was written.
%      info.Refused is allowed's reason when it refused, else ''.
%   3. The action RAN. If it stopped part-way, the action has put the
%      reason in info.Refused before calling: then the row's MustNotChange
%      promises are still checked (what was to stay must have stayed),
%      the MustChange promises and the journal count are not (the action
%      already says it did not finish), and FlagDone is false.
%
% HOW THE ACTION TELLS THIS FUNCTION WHAT IT DID, in fields of info it
% sets before the call (each may be left out):
%      FolderAfter: the folder whose state is the state after. Default:
%          context.Folder. An action that moved, replaced or removed the
%          folder it was judged on names here the folder that now stands
%          for the vehicle: the fresh working copy, or the library's copy
%          after a discard. It must be context.WorkingFolder or
%          context.LibraryFolder (or context.Folder).
%      JournalFolder: the folder whose journal must have gained the row's
%          lines. Default: the working copy (context.WorkingFolder) when
%          it is known, else context.Folder.
%      JournalLinesBefore: how many lines that journal held before.
%          Default: what context.Before holds for that folder (0 for a
%          folder that was not there). An action that REPLACED the folder
%          by a new one (set aside, commit) gives 0 for the new one.
%      JournalAction: the Action text of the action's own journal line
%          ('' for an action that writes none).
%      CarriedLines: the lines the action carried into JournalFolder's
%          journal, as fcn_CarMesh3D_recordJournal returns them ([] for
%          none). For a commit; not for a script's lines.
%      ScriptLines: the lines the vehicle's own script wrote in
%          JournalFolder's journal while the action ran it: either the
%          lines themselves, as fcn_CarMesh3D_recordJournal returns them
%          (a table; preferred: each accounts for one equal new line, as
%          a carried line does), or their count (one number N: the first
%          N new lines that are neither the action's own, nor carried,
%          nor a record writer's for a name the row lets change, are
%          taken as the script's). [] or 0 for none. Only for a row whose
%          ActionKey is 'build' or 'importModel' (see THE JOURNAL'S
%          LINES).
%      SetAsideFolder: where a set-aside copy went (for the names
%          SetAsideFolder and SetAsideFiles of row TR14).
%      RowID: the ID of the row whose promises are checked, when the
%          action's key has several rows (a label save). Default: the
%          first of context.Rows.
%      Refused, FilesWritten, FlagDryRun: see OUTPUTS.
%
% WHAT EACH NAME OF A ROW'S LISTS IS CHECKED BY (the EDIT HERE block in
% the code). "The working copy" and "the library" are the folders of
% context.WorkingFolder and context.LibraryFolder:
%      Labels, Flips, Mesh, RawMesh   the working copy's watched
%          fingerprint of that file (by what the file holds)
%      Lamps, Answers, BuildRecord, RestedOn, Stage1RestedOn   the working
%          copy's file lampFunctions_<ID>.csv, checks\review_<ID>.mat,
%          checks\buildInputs_<ID>.mat, checks\flipsRestedOn_<ID>.mat,
%          checks\stage1RestedOn_<ID>.mat (what the stage-1 cache was made
%          from: rulings RL69, RL83), by the fingerprint of its bytes (''
%          when there is no such file)
%      StartRecord   the working copy's start record, as
%          fcn_CarMesh3D_recordRestedOn reads it (the whole record: what
%          it holds, when and by whom it was written)
%      Library       the library copy's whole-folder fingerprint
%          (fcn_CarMesh3D_recordFolderFingerprint: every file a commit
%          carries; so not cache\, not the journal, not the build log)
%      WorkingCopy   whether the working copy's folder is there, and its
%          start record: "made, made fresh, or gone" shows as one of the
%          two changing
%      SetAsideFolder   info.SetAsideFolder is there now
%      SetAsideFiles    every file of info.SetAsideFolder that a commit
%          carries and that is compared by bytes has the fingerprint it
%          had in the working copy, and none is missing or new. NOT
%          CHECKED HERE: the six watched files (in a set-aside folder,
%          whose name is not the vehicle's ID, layer 1 fingerprints them
%          by bytes, and before by value: not like for like) and the
%          files a commit leaves out (cache\, the journal, the build
%          log). info.NotChecked says so every time.
%      Journal       by its new lines (see above), not as a name
%      Everything    the working copy's and the library's whole-folder
%          fingerprints and the start record
%      Derived, and any other name: no rule here: named in NotChecked.
% A whole-folder fingerprint that is not complete (a file could not be
% read) cannot show "unchanged": that is reported in Broken, as "could
% not be shown".
%
% FORMAT:
%
%       [state, info] = fcn_CarMesh3D_actionEnd(context, info, (FigNum=figNum))
%
% INPUTS:
%
%      (It takes no folder of its own and has no default folder: the
%      folders are those the context holds, which the caller of
%      fcn_CarMesh3D_actionBegin gave: ruling RL73.)
%
%      context: what fcn_CarMesh3D_actionBegin returned for this action.
%
%      info: the action's own account so far: a structure (or [] for
%      none) with any of the fields listed above, and whatever else the
%      action reports. Fields this function does not know are kept as
%      they are.
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      FigNum: if given (and not -1), the result is printed. Nothing is
%      plotted. -1 prints nothing (fast mode).
%
% OUTPUTS:
%
%      state: the state after the action, as fcn_CarMesh3D_processDecide
%      returns it for info.FolderAfter; the state before when the action
%      was refused by allowed or was a dry run; [] when it could not be
%      worked out (info.Broken says why).
%
%      info: the info given, completed. Always there:
%           FlagDone: true when the action ran to its end AND no promise
%               is broken
%           Refused: why the action did not run, or where it stopped (''
%               when it ran to its end)
%           Broken: the broken promises, a 1 x N cell array of plain
%               sentences (1 x 0 when none)
%           NotChecked: the promises not checked, with the reason each
%               (1 x N cell array of sentences)
%           FilesWritten: the files the action says it wrote (1 x N cell
%               array; as the action gave it)
%           JournalLinesAdded: the lines the journal of JournalFolder
%               gained (NaN when not counted)
%           StateBefore: context.State
%           Seconds: the time since fcn_CarMesh3D_actionBegin was called
%           FlagDryRun: as given (false when not given)
%           FlagAllowed, Reason: context's
%           RowID: the row whose promises were checked ('' when none)
%           FolderAfter, JournalFolder, JournalLinesBefore,
%           SetAsideFolder: as used (see above)
%           ClassAfter: the class of the folder after ('' when not worked
%               out)
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_actionBegin, fcn_CarMesh3D_recordFolderFingerprint,
%      fcn_CarMesh3D_recordJournal
%
% EXAMPLES:
%
%       context = fcn_CarMesh3D_actionBegin(workingFolder, 'discard', LibraryFolder=libraryFolder);
%       % ... the action's writes, through layer 1 ...
%       [state, info] = fcn_CarMesh3D_actionEnd(context, struct('FolderAfter', context.LibraryFolder));
%
%       See the script: script_test_fcn_CarMesh3D_actionEnd.m
%       for a full test suite.
%
% This function was written on 2026_12_28 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_actionEnd
%   % * First write (drafted with Claude): layer 4 of the process design,
%   %   % ruling RL58 of its section 11.9
%   % * Ruling RL70: JournalLines counts the action's own lines; every
%   %   % other new line must be a record writer's for a name the row lets
%   %   % change, or a carried line (RL62)
%   % * Ruling RL83 (drafted with Claude): the name Stage1RestedOn in the
%   %   % EDIT HERE block. New input info.ScriptLines: the lines the
%   %   % vehicle's own script wrote, allowed only for a row whose
%   %   % ActionKey is 'build' or 'importModel' (they were handed in as
%   %   % CarriedLines, a field meant for commits)

% TO-DO:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_actionEnd
%   % * The row's StateChanges and GatesKeep are not checked here (ruling
%   %   % RL58 names the fingerprints and the journal only)
%   % * SetAsideFiles for the watched files, once layer 1 can fingerprint
%   %   % a set-aside folder's files as it does a working copy's

arguments
    context
    info
    options.FigNum = []   % Prints the result if given; -1 for fast mode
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
% The context is checked in every mode: without what begin noted, no
% promise can be checked, and "done" would be a guess.
neededFields = {'Folder', 'Tables', 'ActionKey', 'Target', 'Mode', 'Notices', 'LibraryFolder', 'WorkingFolder', 'State', 'FlagAllowed', 'Reason', 'Rows', 'Before', 'Timer'};
if ~(isstruct(context) && isscalar(context) && all(isfield(context, neededFields)))
    error('CarMesh3D:badInput', 'context must be the structure fcn_CarMesh3D_actionBegin returns.');
end
if isempty(info)
    info = struct();
end
if ~(isstruct(info) && isscalar(info))
    error('CarMesh3D:badInput', 'info must be one structure, or [] for none.');
end
if 0==flag_max_speed
    if flag_check_inputs
        if ~(isempty(options.FigNum) || (isnumeric(options.FigNum) && isscalar(options.FigNum)))
            error('CarMesh3D:badInput', 'FigNum must be empty or one number.');
        end
    end
end

% Does the user want the result printed? (nothing is plotted)
flag_do_plots = 0;
if 0==flag_max_speed && ~isempty(options.FigNum)
    flag_do_plots = 1;
end

%% Main code starts here

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% EDIT HERE: what each name of a row's MustChange, MustNotChange and
% MayChange is checked by. One row per name: the name, the kind of
% evidence, and for a file its name inside the folder as layer 1 lists it
% (small letters, forward slashes; %s is the vehicle's ID in small
% letters). The kinds:
%   'watched'   the working copy's watched fingerprint of that name
%   'file'      the working copy's file of this name, by its bytes
%   'start'     the working copy's start record
%   'library'   the library copy's whole-folder fingerprint
%   'copy'      the working copy as a whole: there or not, and its start
%               record
%   'asideFolder', 'asideFiles'   the set-aside folder (see the header)
%   'journal'   counted by lines, not checked as a name
%   'all'       the working copy's and the library's whole-folder
%               fingerprints, and the start record
% A name that is not here is named in info.NotChecked.
% THE THIRD COLUMN is also how a journal line is matched to a name (ruling
% RL70): the file a record writer names in its line's Details. So the
% watched names and the start record give their file too.
% (The five file names are those of fcn_CarMesh3D_recordFiles,
% fcn_CarMesh3D_recordBuildInputs and fcn_CarMesh3D_recordRestedOn, kinds
% 'flips' and 'stage1'; this function's test compares them with what
% those functions write.)
% scriptLineKeys: the ActionKey of the rows for which the vehicle's own
% script may have written journal lines (info.ScriptLines): the actions
% that run that script.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
scriptLineKeys = {'build', 'importModel'};
evidenceList = { ...
    'Labels',         'watched',     'labeledits_%s.mat'; ...
    'Flips',          'watched',     'faceflips_%s.mat'; ...
    'Mesh',           'watched',     ''; ...
    'RawMesh',        'watched',     ''; ...
    'Lamps',          'file',        'lampfunctions_%s.csv'; ...
    'Answers',        'file',        'checks/review_%s.mat'; ...
    'BuildRecord',    'file',        'checks/buildinputs_%s.mat'; ...
    'RestedOn',       'file',        'checks/flipsrestedon_%s.mat'; ...
    'Stage1RestedOn', 'file',        'checks/stage1restedon_%s.mat'; ...
    'StartRecord',    'start',       'workingcopystart_%s.mat'; ...
    'Library',        'library',     ''; ...
    'WorkingCopy',    'copy',        ''; ...
    'SetAsideFolder', 'asideFolder', ''; ...
    'SetAsideFiles',  'asideFiles',  ''; ...
    'Journal',        'journal',     ''; ...
    'Everything',     'all',         ''};
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% END OF EDIT HERE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% The info, with every field this function fills
defaults = {'FlagDone', false; 'Refused', ''; 'Broken', cell(1, 0); 'NotChecked', cell(1, 0); 'FilesWritten', cell(1, 0); ...
    'JournalLinesAdded', NaN; 'StateBefore', []; 'Seconds', 0; 'FlagDryRun', false; 'FlagAllowed', false; 'Reason', ''; ...
    'RowID', ''; 'FolderAfter', ''; 'JournalFolder', ''; 'JournalLinesBefore', []; 'SetAsideFolder', ''; 'ClassAfter', ''; ...
    'JournalAction', ''; 'CarriedLines', []; 'ScriptLines', []};
for ith_default = 1:size(defaults, 1)
    if ~isfield(info, defaults{ith_default, 1})
        info.(defaults{ith_default, 1}) = defaults{ith_default, 2};
    end
end
info.Refused = char(info.Refused);
info.Broken = reshape(cellstr(info.Broken), 1, []);
info.NotChecked = reshape(cellstr(info.NotChecked), 1, []);
info.FilesWritten = reshape(cellstr(info.FilesWritten), 1, []);
info.FlagDryRun = isequal(logical(info.FlagDryRun), true);
info.FlagDone = false;
info.StateBefore = context.State;
info.FlagAllowed = isequal(context.FlagAllowed, true);
info.Reason = context.Reason;
flagStopped = ~isempty(info.Refused);   % (the action says it stopped part-way)

if ~info.FlagAllowed || info.FlagDryRun
    % Ways in 1 and 2: nothing was written, so nothing is gathered
    state = context.State;
    if ~info.FlagAllowed && isempty(info.Refused)
        info.Refused = context.Reason;
    end
else
    % Way in 3: the action ran. The state after, worked out as before
    folderAfter = char(info.FolderAfter);
    if isempty(folderAfter)
        folderAfter = context.Folder;
    end
    info.FolderAfter = folderAfter;
    state = [];
    after = [];
    try
        if fcn_INTERNAL_sameFolder(folderAfter, context.LibraryFolder)
            after = fcn_CarMesh3D_actionBegin(folderAfter, context.ActionKey, Target=context.Target, Mode=context.Mode, ...
                Notices=context.Notices, WorkingFolder=context.WorkingFolder, FigNum=-1);
        elseif fcn_INTERNAL_sameFolder(folderAfter, context.WorkingFolder)
            after = fcn_CarMesh3D_actionBegin(folderAfter, context.ActionKey, Target=context.Target, Mode=context.Mode, ...
                Notices=context.Notices, LibraryFolder=context.LibraryFolder, FigNum=-1);
        elseif fcn_INTERNAL_sameFolder(folderAfter, context.Folder)
            after = fcn_CarMesh3D_actionBegin(folderAfter, context.ActionKey, Target=context.Target, Mode=context.Mode, ...
                Notices=context.Notices, FigNum=-1);
        else
            info.Broken{end+1} = sprintf(['The state after could not be worked out: the folder named for it (%s) is neither the working ' ...
                'copy nor the library''s copy of this action.'], folderAfter);
        end
    catch afterError
        info.Broken{end+1} = sprintf('The state after could not be worked out for %s: %s', folderAfter, afterError.message);
    end

    if ~isempty(after)
        state = after.State;
        info.ClassAfter = after.Class;
        if isempty(state)
            info.Broken{end+1} = sprintf('The state after could not be worked out for %s. %s', folderAfter, after.Reason);
        end

        % The row whose promises are checked
        row = [];
        if ~isempty(context.Rows)
            rowIndex = 1;
            if ~isempty(char(info.RowID))
                rowIndex = find(strcmp({context.Rows.ID}, char(info.RowID)), 1);
            end
            if isempty(rowIndex)
                info.Broken{end+1} = sprintf('The row %s is not a row of the action "%s": no promise could be checked.', char(info.RowID), context.ActionKey);
            else
                row = context.Rows(rowIndex);
                info.RowID = row.ID;
            end
        else
            info.Broken{end+1} = sprintf('The transitions table has no row for the action "%s": no promise could be checked.', context.ActionKey);
        end

        if ~isempty(row)
            snapsBefore = struct('Working', context.Before.Working, 'Library', context.Before.Library);
            snapsAfter = struct('Working', after.Before.Working, 'Library', after.Before.Library);
            % (the set-aside folder, when the action names one)
            aside = [];
            if ~isempty(char(info.SetAsideFolder))
                aside = fcn_INTERNAL_listFolder(char(info.SetAsideFolder));
            end

            % What must not change (checked also when the action stopped part-way)
            for ith_name = 1:numel(row.MustNotChange)
                [broken, notChecked] = fcn_INTERNAL_checkName(row.MustNotChange{ith_name}, false, evidenceList, snapsBefore, snapsAfter, aside, row.ID);
                info.Broken = [info.Broken, broken];
                info.NotChecked = [info.NotChecked, notChecked];
            end

            if ~flagStopped
                % What must change, where a fingerprint can show it
                for ith_name = 1:numel(row.MustChange)
                    [broken, notChecked] = fcn_INTERNAL_checkName(row.MustChange{ith_name}, true, evidenceList, snapsBefore, snapsAfter, aside, row.ID);
                    info.Broken = [info.Broken, broken];
                    info.NotChecked = [info.NotChecked, notChecked];
                end
            end

            % The journal: the action's own lines as the row says, and no
            % line the row does not account for (RL70)
            journalFolder = char(info.JournalFolder);
            if isempty(journalFolder)
                journalFolder = context.WorkingFolder;
            end
            if isempty(journalFolder)
                journalFolder = context.Folder;
            end
            info.JournalFolder = journalFolder;
            if fcn_INTERNAL_sameFolder(journalFolder, context.LibraryFolder)
                journalBefore = snapsBefore.Library;
                journalAfter = snapsAfter.Library;
            elseif fcn_INTERNAL_sameFolder(journalFolder, context.WorkingFolder)
                journalBefore = snapsBefore.Working;
                journalAfter = snapsAfter.Working;
            else
                journalBefore = context.Before.Folder;
                journalAfter = after.Before.Folder;
            end
            linesBefore = info.JournalLinesBefore;
            if isempty(linesBefore)
                linesBefore = journalBefore.JournalLines;
            end
            info.JournalLinesBefore = linesBefore;
            linesAfter = journalAfter.JournalLines;
            if ~journalAfter.Exists
                linesAfter = 0;
            end
            if isnan(linesBefore) || isnan(linesAfter)
                info.Broken{end+1} = sprintf('The journal of %s is there and cannot be read: the lines it gained could not be counted (row %s promises %d).', ...
                    journalFolder, row.ID, row.JournalLines);
            else
                info.JournalLinesAdded = linesAfter - linesBefore;
                if info.JournalLinesAdded < 0
                    info.Broken{end+1} = sprintf('The journal of %s lost %d line(s) (row %s).', journalFolder, -info.JournalLinesAdded, row.ID);
                end

                % The names whose writers may have added a line
                allowedNames = [row.MustChange, row.MayChange];
                if any(strcmp(row.MustChange, 'WorkingCopy')) && any(strcmp(row.MustChange, 'StartRecord'))
                    % (a fresh working copy is made, by the action of row TR01)
                    copyRow = context.Tables.Transitions(strcmp({context.Tables.Transitions.ID}, 'TR01'));
                    allowedNames = [allowedNames, copyRow.MustChange, copyRow.MayChange];
                end
                allowedFiles = cell(1, 0);
                for ith_name = 1:numel(allowedNames)
                    place = find(strcmp(evidenceList(:, 1), allowedNames{ith_name}), 1);
                    if ~isempty(place) && ~isempty(evidenceList{place, 3})
                        allowedFiles{end+1} = sprintf(evidenceList{place, 3}, lower(journalAfter.ID)); %#ok<AGROW>
                    end
                end

                % The lines the vehicle's own script wrote: only for a row
                % of an action that runs that script. Handed in for any
                % other row, they are named and account for nothing
                scriptLines = info.ScriptLines;
                flagScriptGiven = (istable(scriptLines) && height(scriptLines) > 0) ...
                    || (isnumeric(scriptLines) && isscalar(scriptLines) && scriptLines > 0);
                if ~flagScriptGiven && ~isempty(scriptLines) && ~(isnumeric(scriptLines) && isscalar(scriptLines)) && ~istable(scriptLines)
                    info.Broken{end+1} = sprintf(['The action handed in lines of the vehicle''s script (info.ScriptLines) that are neither a table of ' ...
                        'journal lines nor one count: they account for nothing (row %s).'], row.ID);
                    scriptLines = [];
                elseif flagScriptGiven && ~any(strcmp(row.ActionKey, scriptLineKeys))
                    info.Broken{end+1} = sprintf(['The action handed in lines of the vehicle''s script (info.ScriptLines) for row %s, whose action "%s" ' ...
                        'runs no script: only a row of %s may have them. They account for nothing.'], row.ID, row.ActionKey, strjoin(scriptLineKeys, ' or '));
                    scriptLines = [];
                end

                [numOwn, foreign] = fcn_INTERNAL_sortLines(journalFolder, linesBefore, info.JournalLinesAdded, ...
                    char(info.JournalAction), info.CarriedLines, allowedFiles, scriptLines);
                if ~flagStopped && numOwn ~= row.JournalLines
                    info.Broken{end+1} = sprintf('The journal of %s gained %d line(s) of the action''s own; row %s promises exactly %d.', ...
                        journalFolder, numOwn, row.ID, row.JournalLines);
                elseif flagStopped && numOwn > row.JournalLines
                    info.Broken{end+1} = sprintf('The journal of %s gained %d line(s) of the action''s own, though it stopped part-way; row %s promises %d at most.', ...
                        journalFolder, numOwn, row.ID, row.JournalLines);
                end
                for ith_line = 1:numel(foreign)
                    info.Broken{end+1} = sprintf('The journal of %s gained a line that row %s does not account for: %s', journalFolder, row.ID, foreign{ith_line});
                end
            end
        end
    end
    info.FlagDone = ~flagStopped && isempty(info.Broken);
end
info.Seconds = toc(context.Timer);

%% Any debugging?
% (nothing is drawn: the result, as text)
if flag_do_plots
    fprintf(1, 'Action "%s": done %d, dry run %d. %s\n', context.ActionKey, info.FlagDone, info.FlagDryRun, info.Refused);
    for ith_line = 1:numel(info.Broken)
        fprintf(1, '  BROKEN: %s\n', info.Broken{ith_line});
    end
    for ith_line = 1:numel(info.NotChecked)
        fprintf(1, '  not checked: %s\n', info.NotChecked{ith_line});
    end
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

%% fcn_INTERNAL_listFolder
function listing = fcn_INTERNAL_listFolder(folder)
% A set-aside folder as layer 1 lists it: whether it is there, the files
% a commit carries, and each one's fingerprint ('' for one that could
% not be read). In a folder whose name is not the vehicle's ID no file is
% a watched one, so every file here is fingerprinted by its bytes.
listing = struct('Folder', folder, 'Exists', false, 'Files', {cell(1, 0)}, 'FileFingerprints', {cell(1, 0)}, 'Skipped', {cell(1, 0)});
try
    [~, folderInfo] = fcn_CarMesh3D_recordFolderFingerprint(folder, FigNum=-1);
catch folderError
    if strcmp(folderError.identifier, 'CarMesh3D:noFolder')
        return;
    end
    rethrow(folderError);
end
listing.Exists = true;
listing.Files = folderInfo.Files;
listing.FileFingerprints = folderInfo.FileFingerprints;
listing.Skipped = folderInfo.Skipped;
end % Ends fcn_INTERNAL_listFolder

%% fcn_INTERNAL_sortLines
function [numOwn, foreign] = fcn_INTERNAL_sortLines(journalFolder, linesBefore, linesAdded, ownAction, carriedLines, allowedFiles, scriptLines)
% The lines a journal gained (the last linesAdded of it), sorted: numOwn,
% how many are the action's own (their Action is ownAction); foreign, the
% lines that are neither its own, nor carried, nor the vehicle's script's
% (scriptLines: a table of lines, or a count, or [] for none), nor a
% record writer's line naming one of allowedFiles (small letters, forward
% slashes), each as text.
numOwn = 0;
foreign = cell(1, 0);
if linesAdded <= 0
    return;
end
journal = fcn_CarMesh3D_recordJournal(journalFolder, FigNum=-1);
newLines = journal(linesBefore + 1:end, :);
% (each carried line, and each line of the script given as a line,
% accounts for one equal new line)
accountedFor = {carriedLines, scriptLines};
for ith_list = 1:numel(accountedFor)
    theseLines = accountedFor{ith_list};
    if istable(theseLines)
        for ith_line = 1:height(theseLines)
            flagSame = newLines.Time == theseLines.Time(ith_line) & newLines.Who == theseLines.Who(ith_line) ...
                & newLines.Action == theseLines.Action(ith_line) & newLines.Details == theseLines.Details(ith_line);
            newLines(find(flagSame, 1), :) = [];
        end
    end
end
% (the script's lines given as a count: that many of the lines that
% nothing else accounts for)
numScriptLeft = 0;
if isnumeric(scriptLines) && isscalar(scriptLines) && scriptLines > 0
    numScriptLeft = scriptLines;
end
for ith_line = 1:height(newLines)
    if ~isempty(ownAction) && strcmp(char(newLines.Action(ith_line)), ownAction)
        numOwn = numOwn + 1;
        continue;
    end
    named = regexp(char(newLines.Details(ith_line)), '^([^:]+): ', 'tokens', 'once');
    if isempty(named) || ~any(strcmp(strrep(lower(named{1}), '\', '/'), allowedFiles))
        if numScriptLeft > 0
            numScriptLeft = numScriptLeft - 1;
            continue;
        end
        foreign{end+1} = sprintf('Action "%s", Details "%s".', char(newLines.Action(ith_line)), char(newLines.Details(ith_line))); %#ok<AGROW>
    end
end
end % Ends fcn_INTERNAL_sortLines

%% fcn_INTERNAL_fileValue
function value = fcn_INTERNAL_fileValue(snapshot, pattern)
% The fingerprint of one carried file of a snapshot, by its name as
% layer 1 lists it; '' when the folder has no such file. A file that is
% there and could not be read gives '?' with its name, which equals
% nothing else.
value = '';
if ~snapshot.Exists
    return;
end
fileName = sprintf(pattern, lower(snapshot.ID));
place = find(strcmp(snapshot.Files, fileName), 1);
if ~isempty(place)
    value = snapshot.FileFingerprints{place};
    if isempty(value)
        value = ['?' fileName];
    end
end
end % Ends fcn_INTERNAL_fileValue

%% fcn_INTERNAL_checkName
function [broken, notChecked] = fcn_INTERNAL_checkName(name, flagMustChange, evidenceList, snapsBefore, snapsAfter, aside, rowID)
% One name of a row's MustChange (flagMustChange true) or MustNotChange
% (false), checked by its kind of evidence. broken: the sentences of
% what does not hold; notChecked: the sentences of what could not be
% checked like for like. Both 1 x N cell arrays.
broken = cell(1, 0);
notChecked = cell(1, 0);
place = find(strcmp(evidenceList(:, 1), name), 1);
if flagMustChange
    promise = 'must change';
else
    promise = 'must not change';
end
if isempty(place)
    notChecked{end+1} = sprintf('"%s" (%s, row %s): this function has no fingerprint for it.', name, promise, rowID);
    return;
end
workBefore = snapsBefore.Working;
workAfter = snapsAfter.Working;
flagKnown = true;      % (false: the two values cannot show "unchanged")
whyNotKnown = '';
switch evidenceList{place, 2}
    case 'journal'
        return;   % (counted by lines in the main function)
    case 'watched'
        % (the file's own fingerprint; '' when the file, or the folder, is not there)
        valueBefore = workBefore.Fingerprints.(name);
        valueAfter = workAfter.Fingerprints.(name);
        what = sprintf('the working copy''s %s', name);
    case 'file'
        valueBefore = fcn_INTERNAL_fileValue(workBefore, evidenceList{place, 3});
        valueAfter = fcn_INTERNAL_fileValue(workAfter, evidenceList{place, 3});
        what = sprintf('the working copy''s %s (%s)', name, sprintf(evidenceList{place, 3}, '<ID>'));
    case 'start'
        valueBefore = workBefore.StartRecord;
        valueAfter = workAfter.StartRecord;
        what = 'the working copy''s start record';
    case 'copy'
        valueBefore = {workBefore.Exists, workBefore.StartRecord};
        valueAfter = {workAfter.Exists, workAfter.StartRecord};
        what = 'the working copy as a whole (there or not, and its start record)';
    case 'library'
        valueBefore = {snapsBefore.Library.Exists, snapsBefore.Library.FolderFingerprint};
        valueAfter = {snapsAfter.Library.Exists, snapsAfter.Library.FolderFingerprint};
        what = 'the library''s copy (its whole-folder fingerprint)';
        if ~snapsBefore.Library.FlagGiven
            flagKnown = false;
            whyNotKnown = 'the action was not told where the library''s copy is';
        elseif ~(snapsBefore.Library.FlagComplete && snapsAfter.Library.FlagComplete)
            flagKnown = false;
            whyNotKnown = 'its whole-folder fingerprint is not complete (a file could not be read, or the folder is not there)';
        end
    case 'all'
        valueBefore = {workBefore.Exists, workBefore.FolderFingerprint, workBefore.StartRecord, snapsBefore.Library.Exists, snapsBefore.Library.FolderFingerprint};
        valueAfter = {workAfter.Exists, workAfter.FolderFingerprint, workAfter.StartRecord, snapsAfter.Library.Exists, snapsAfter.Library.FolderFingerprint};
        what = 'every file of both copies (the two whole-folder fingerprints and the start record)';
        flagWorkFine = ~workBefore.Exists || (workBefore.FlagComplete && workAfter.FlagComplete);
        flagLibraryFine = ~snapsBefore.Library.Exists || (snapsBefore.Library.FlagComplete && snapsAfter.Library.FlagComplete);
        if ~(flagWorkFine && flagLibraryFine)
            flagKnown = false;
            whyNotKnown = 'a whole-folder fingerprint is not complete (a file could not be read)';
        end
    case 'asideFolder'
        if isempty(aside)
            broken{end+1} = sprintf('Row %s: the action did not say where the set-aside copy went, so "%s" could not be shown.', rowID, name);
        elseif flagMustChange && ~aside.Exists
            broken{end+1} = sprintf('Row %s promises a set-aside folder: %s is not there.', rowID, aside.Folder);
        end
        return;
    case 'asideFiles'
        if isempty(aside) || ~aside.Exists
            broken{end+1} = sprintf('Row %s: the set-aside folder is not there (or was not named), so "%s" could not be shown unchanged.', rowID, name);
            return;
        end
        % (the files compared by bytes on both sides: every carried file
        % of the working copy before that was not a watched one)
        namesBefore = workBefore.Files(~workBefore.FlagWatched);
        printsBefore = workBefore.FileFingerprints(~workBefore.FlagWatched);
        watchedNames = workBefore.Files(workBefore.FlagWatched);
        for ith_file = 1:numel(namesBefore)
            placeNow = find(strcmp(aside.Files, namesBefore{ith_file}), 1);
            if isempty(placeNow)
                broken{end+1} = sprintf('Row %s promises every file inside the set-aside folder unchanged: %s is missing from %s.', rowID, namesBefore{ith_file}, aside.Folder); %#ok<AGROW>
            elseif isempty(printsBefore{ith_file}) || ~strcmp(printsBefore{ith_file}, aside.FileFingerprints{placeNow})
                broken{end+1} = sprintf('Row %s promises every file inside the set-aside folder unchanged: %s does not hold what it held (or could not be read).', rowID, namesBefore{ith_file}); %#ok<AGROW>
            end
        end
        % (a file there now that was not there before: the start record
        % is left out of a working copy's listing and is in this one's,
        % under the vehicle's ID; it is not "new")
        knownNames = [workBefore.Files, {sprintf('workingcopystart_%s.mat', lower(workBefore.ID))}];
        newNames = setdiff(aside.Files, knownNames);
        if ~isempty(newNames)
            broken{end+1} = sprintf('Row %s promises every file inside the set-aside folder unchanged: these are new there: %s.', rowID, strjoin(newNames, ', '));
        end
        missingWatched = setdiff(watchedNames, aside.Files);
        if ~isempty(missingWatched)
            broken{end+1} = sprintf('Row %s promises every file inside the set-aside folder unchanged: these are missing there: %s.', rowID, strjoin(missingWatched, ', '));
        end
        notChecked{end+1} = sprintf(['"%s" (row %s): %d file(s) compared by their bytes. Not compared: the %d watched file(s) (layer 1 fingerprints them by value ' ...
            'in a working copy and by bytes in a set-aside folder: only their presence was checked), the start record, and the files a commit leaves out ' ...
            '(cache\\, the journal, the build log).'], name, rowID, numel(namesBefore), numel(watchedNames));
        return;
end
if ~flagKnown
    if ~flagMustChange
        broken{end+1} = sprintf('Row %s promises that %s does not change: that could not be shown, because %s.', rowID, what, whyNotKnown);
    else
        notChecked{end+1} = sprintf('"%s" (%s, row %s): %s.', name, promise, rowID, whyNotKnown);
    end
elseif flagMustChange && isequal(valueBefore, valueAfter)
    broken{end+1} = sprintf('Row %s promises that %s changes: it is as it was.', rowID, what);
elseif ~flagMustChange && ~isequal(valueBefore, valueAfter)
    broken{end+1} = sprintf('Row %s promises that %s does not change: it changed.', rowID, what);
end
end % Ends fcn_INTERNAL_checkName
