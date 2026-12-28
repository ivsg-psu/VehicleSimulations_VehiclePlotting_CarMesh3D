function [state, info] = fcn_CarMesh3D_actionRepair(workingFolder, libraryFolder, repair, options)
% fcn_CarMesh3D_actionRepair
% The action "a repair" (row TR13 of the transitions table and the repair
% table of section 6.8, Documents/Documentation_CarMesh3D_processStructure.md;
% rulings RL21, RL23, RL25, RL44, RL51, RL58, RL67 and RL70 of its section
% 11.9): one function for every repair. It is given the finding's code or
% the repair's key, as the tables name them, and does only what that row
% says. It is an action of layer 4: it checks first that it is allowed,
% writes only through layer 1, and checks its row's promises at the end. It
% opens no window and asks the person nothing: where a row says the person
% is asked (FlagAsks), the caller has asked before calling.
%
% EACH ROW OF THE REPAIR TABLE, what is written and by which writer:
%   ON01 rebuildStage1   REFUSED by allowed: making the stage-1 cache alone
%                        is not built yet (P7; ruling RL67).
%   ON02 journalNote     One journal line, "changed outside, seen"
%                        (fcn_CarMesh3D_recordJournal), for the file of the
%                        notice handed in (the first handed in whose file the
%                        health check, asked again, still names). One file
%                        per call.
%   ON04 (no key)        REFUSED by allowed: check the gate again.
%   ON05 removeEdit      The label edits without those that have no picking
%                        filter (fcn_CarMesh3D_recordLabelEdits); when none
%                        would be left, the file is moved aside by it.
%   ON06 dropFlips       The flips without those that match no face of the
%                        stage-1 mesh (fcn_CarMesh3D_recordFaceFlips); and,
%                        when the flips' rested-on record was of the flips
%                        as they were, that record with the same covers and
%                        the new flips' fingerprint
%                        (fcn_CarMesh3D_recordRestedOn).
%   ON08 setAsideAndRecopy  The working copy set aside and made again, by
%                        the action of row TR14
%                        (fcn_CarMesh3D_actionSetAside).
%   ON09 buildAgain      REFUSED: it is the build action's work.
%   ON10 regenerateScript   REFUSED: no writer of layer 1 writes a script.
%   ON11 writeStartRecord   The start record, from the library as it is now
%                        (fcn_CarMesh3D_recordRestedOn). The person has said
%                        that the library has not changed since the copy was
%                        made.
% Every repair that writes adds one journal line of its own.
%
% THE PROMISES CHECKED are those of row TR13 as the repair's own row of the
% repair table fills it in (MustChange, MayChange, MustNotChange,
% JournalLines; ruling RL81); the library's copy must never change.
%
% A repair whose finding is not present is refused; nothing is written.
%
% FORMAT:
%
%       [state, info] = fcn_CarMesh3D_actionRepair(workingFolder, libraryFolder, repair, (Notices=notices), (Who=name), (FlagDryRun=false), (FigNum=figNum))
%
% INPUTS:
%
%      workingFolder: the vehicle's working copy.
%
%      libraryFolder: the vehicle's folder in the library (only read).
%
%      repair: the finding's code ('ON05') or the repair's key
%      ('removeEdit').
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Notices: the notices of fcn_CarMesh3D_processHealth, needed for ON02.
%
%      Who: who does it; handed to layer 1. Default: the computer's user
%      name.
%
%      FlagDryRun: true to ask only: nothing is written, and info.DryRun
%      says what would happen. Default false.
%
%      FigNum: if given (and not -1), the result is printed. Nothing is
%      plotted. -1 prints nothing (fast mode).
%
% OUTPUTS:
%
%      state: the state of the working copy after the action; before it,
%      when the action was refused by allowed or was a dry run.
%
%      info: as fcn_CarMesh3D_actionEnd completes it, and:
%           LibraryFolder, WorkingFolder: the two folders, canonical
%           Code, RepairKey: the repair's row ('' when there is no such row)
%           Steps: what was done, in order, as sentences
%           Records: NumRemoved (edits or flips taken out), SetAsideAction
%               (the info of fcn_CarMesh3D_actionSetAside, or []) and
%               FlagJournalWritten (this action's own line)
%           DryRun: for a dry run: FlagAllowed, Reason and Steps
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_processSteps, fcn_CarMesh3D_actionBegin,
%      fcn_CarMesh3D_actionEnd, fcn_CarMesh3D_actionSetAside,
%      fcn_CarMesh3D_processHealth, fcn_CarMesh3D_recordJournal,
%      fcn_CarMesh3D_recordLabelEdits, fcn_CarMesh3D_recordFaceFlips,
%      fcn_CarMesh3D_recordRestedOn, fcn_CarMesh3D_meshForm,
%      fcn_CarMesh3D_applyFaceFlips
%
% EXAMPLES:
%
%       [state, info] = fcn_CarMesh3D_actionRepair(workingFolder, libraryFolder, 'ON06', Who='SBB');
%
%       See the script: script_test_fcn_CarMesh3D_actionRepair.m
%       for a full test suite.
%
% This function was written on 2026_12_28 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_actionRepair
%   % * First write (drafted with Claude): layer 4 of the process design,
%   %   % row TR13 and the repair table
%   % * After a review (drafted with Claude): the repair row's own lists are
%   %   % checked; ON06 applies the kept flips together before writing; ON02
%   %   % repairs the notice handed in; ON01 is left to allowed

% TO-DO:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_actionRepair
%   % * ON01 at plan step P7; ON10 once a layer-1 writer makes scripts
%   % * ON06: fcn_CarMesh3D_applyFaceFlips matches each flip to its nearest
%   %   % face on its own, so applying them together cannot today leave one
%   %   % missing that matched alone (two flips on one face both match). The
%   %   % check before writing stays, for a matching rule that changes

arguments
    workingFolder
    libraryFolder
    repair
    options.Notices = []         % The health check's notices (for ON02)
    options.Who = ''             % Who does it; '' for the computer's user name
    options.FlagDryRun = false   % True: ask only, write nothing
    options.FigNum = []          % Prints the result if given; -1 for fast mode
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
% The folders, the repair and Who are checked in every mode: this action
% writes.
for name = {workingFolder, libraryFolder, repair}
    if ~((ischar(name{1}) && isrow(name{1})) || (isstring(name{1}) && isscalar(name{1}))) || strlength(string(name{1})) == 0
        error('CarMesh3D:badInput', 'workingFolder, libraryFolder and repair must each be text.');
    end
end
who = options.Who;
if ~((ischar(who) && (isrow(who) || isempty(who))) || (isstring(who) && isscalar(who) && ~ismissing(who)))
    error('CarMesh3D:badInput', 'Who must be one row of text (or a string scalar, or empty).');
end
who = char(who);
repair = char(repair);
if 0==flag_max_speed
    if flag_check_inputs
        if ~(isscalar(options.FlagDryRun) && (islogical(options.FlagDryRun) || isnumeric(options.FlagDryRun)))
            error('CarMesh3D:badInput', 'FlagDryRun must be true or false.');
        end
    end
end
flagDryRun = isscalar(options.FlagDryRun) && logical(options.FlagDryRun);

% Does the user want the result printed? (nothing is plotted)
flag_do_plots = 0;
if 0==flag_max_speed && ~isempty(options.FigNum)
    flag_do_plots = 1;
end

%% Main code starts here

% EDIT HERE: this action's key in the transitions table; the words of its
% own journal line (ON02's are the repair table's words); the repairs this
% function does not make, with the reason; and the fields of a label edit
% that pick faces (as in fcn_CarMesh3D_recordLabelEdits, whose own count of
% edits with none of them is compared before anything is written)
actionKey = 'repair';
journalWords = 'repair';
journalWordsON02 = 'changed outside, seen';
notBuilt = { ...
    'ON09', 'building again is the build action''s work (fcn_CarMesh3D_actionBuild), not a repair of this function'; ...
    'ON10', 'regenerating a script is not built: no writer of layer 1 writes a vehicle''s script'};
filterFields = {'Points', 'FaceIndices', 'Region', 'Material', 'Group', 'CurrentPart'};
% End of EDIT HERE

% The row, found by its code or its key (an unknown name goes to allowed,
% which says that there is no such row)
tables = fcn_CarMesh3D_processSteps(FigNum=-1);
place = find(strcmp({tables.Repairs.Code}, repair) | strcmp({tables.Repairs.RepairKey}, repair), 1);
code = repair;
repairKey = '';
if ~isempty(place)
    code = tables.Repairs(place).Code;
    repairKey = tables.Repairs(place).RepairKey;
end

% BEGIN: the facts, the state, and whether it is allowed (on the working copy)
context = fcn_CarMesh3D_actionBegin(char(workingFolder), actionKey, Target=code, Notices=options.Notices, ...
    LibraryFolder=char(libraryFolder), FigNum=-1);
folder = context.Folder;
info = struct();
info.FlagDryRun = flagDryRun;
info.LibraryFolder = context.LibraryFolder;
info.WorkingFolder = folder;
info.Code = '';
info.RepairKey = repairKey;
if ~isempty(place)
    info.Code = code;
end
info.Steps = cell(1, 0);
info.Records = struct('NumRemoved', 0, 'SetAsideAction', [], 'FlagJournalWritten', false);
info.DryRun = [];
info.Refused = '';
info.FilesWritten = cell(1, 0);
info.Broken = cell(1, 0);
info.FolderAfter = folder;
info.JournalFolder = folder;
info.JournalAction = sprintf('%s %s (%s)', journalWords, code, repairKey);

% A repair this function does not make
blocked = '';
blockedPlace = find(strcmp(notBuilt(:, 1), code), 1);
if ~isempty(blockedPlace)
    blocked = sprintf('Refused: %s.', notBuilt{blockedPlace, 2});
end

if flagDryRun
    info.DryRun = struct('FlagAllowed', context.FlagAllowed && isempty(blocked), 'Reason', context.Reason, 'Steps', {cell(1, 0)});
    if context.FlagAllowed && ~isempty(blocked)
        info.DryRun.Reason = blocked;
    elseif context.FlagAllowed
        info.DryRun.Steps = {sprintf('repair %s in %s: %s', code, folder, tables.Repairs(place).Repair), 'add one journal line'};
    end
elseif context.FlagAllowed
    % (row TR13 filled in by this repair's own row of the repair table: what
    % end checks. TR13's own "must not change", the library, stays)
    row = context.Rows(strcmp({context.Rows.ID}, 'TR13'));
    row.MustChange = tables.Repairs(place).MustChange;
    row.MayChange = tables.Repairs(place).MayChange;
    row.MustNotChange = unique([row.MustNotChange, tables.Repairs(place).MustNotChange], 'stable');
    row.JournalLines = tables.Repairs(place).JournalLines;
    context.Rows = row;
    info.RowID = row.ID;
    info.Refused = blocked;
    ownFile = '';       % (what this action's own line says, when anything)
    ownBefore = '';
    ownAfter = '';
    flagOwnLine = false;
    vehicleID = context.Before.Folder.ID;
    % (an error from a writer stops the action part-way; end is still
    % called: ruling RL80)
    try
        if isempty(info.Refused)
            switch code
                case 'ON02'
                    % (the health check asked again: what is so now)
                    notices = fcn_CarMesh3D_processHealth(folder, FigNum=-1);
                    % (the notice repaired is the one handed in)
                    noticePlace = fcn_INTERNAL_handedNotice(notices, options.Notices, code);
                    if isempty(noticePlace)
                        info.Refused = ['Nothing to repair: the file of the notice handed in no longer differs from what the journal ' ...
                            'last said of it.'];
                    else
                        ownFile = notices(noticePlace).File;
                        ownBefore = notices(noticePlace).FingerprintInJournal;
                        ownAfter = notices(noticePlace).FingerprintNow;
                        info.JournalAction = journalWordsON02;
                        flagOwnLine = true;
                    end

                case 'ON05'
                    [edits, readInfo] = fcn_CarMesh3D_recordLabelEdits(folder, FigNum=-1);
                    flagEmpty = fcn_INTERNAL_hasNoFilter(edits, filterFields);
                    if ~any(flagEmpty) || nnz(flagEmpty) ~= readInfo.NumEmptyFilter
                        info.Refused = sprintf(['Nothing was written: %d edit(s) were picked to be removed, and the reader of the edits counts %d ' ...
                            'with no picking filter.'], nnz(flagEmpty), readInfo.NumEmptyFilter);
                    else
                        kept = edits(~flagEmpty);
                        if isempty(kept)
                            [~, writerInfo] = fcn_CarMesh3D_recordLabelEdits(folder, FlagSetAside=true, Who=who, FigNum=-1);
                        else
                            [~, writerInfo] = fcn_CarMesh3D_recordLabelEdits(folder, Edits=kept, Who=who, FigNum=-1);
                        end
                        if writerInfo.FlagWritten
                            info.Records.NumRemoved = nnz(flagEmpty);
                            ownFile = sprintf('labelEdits_%s.mat', vehicleID);
                            ownBefore = readInfo.Fingerprint;
                            ownAfter = writerInfo.Fingerprint;
                            info.FilesWritten{end+1} = fullfile(folder, ownFile);
                            info.Steps{end+1} = sprintf('removed %d label edit(s) with no picking filter', nnz(flagEmpty));
                            flagOwnLine = true;
                        else
                            info.Refused = writerInfo.Refused;
                        end
                    end

                case 'ON06'
                    [flips, readInfo] = fcn_CarMesh3D_recordFaceFlips(folder, FigNum=-1);
                    [mesh, source] = fcn_CarMesh3D_meshForm(folder, 'stage1', FigNum=-1);
                    if isempty(mesh) || ~strcmp(source.Base, 'stage1') || ~isequal(logical(source.FlagFallback), false)
                        info.Refused = sprintf('Nothing was written: there is no stage-1 mesh to match the flips against. %s', char(source.Reason));
                    else
                        flagMatched = fcn_INTERNAL_matched(mesh, flips);
                        newFlips = struct('Points', flips.Points(flagMatched, :), 'Normals', flips.Normals(flagMatched, :), 'NumFaces', flips.NumFaces);
                        % (judged as gather judges them: applied together)
                        [~, together] = fcn_CarMesh3D_applyFaceFlips(mesh, newFlips, FigNum=-1);
                        if all(flagMatched)
                            info.Refused = 'Nothing to repair: every saved flip matches a face.';
                        elseif together.NumMissing ~= 0
                            info.Refused = sprintf(['Nothing was written: %d of the flips that would be kept match no face when they are ' ...
                                'applied together.'], together.NumMissing);
                        else
                            record = fcn_CarMesh3D_recordRestedOn(folder, 'flips', FigNum=-1);
                            [~, writerInfo] = fcn_CarMesh3D_recordFaceFlips(folder, Flips=newFlips, Who=who, FigNum=-1);
                            if ~isempty(writerInfo.Refused)
                                info.Refused = writerInfo.Refused;
                            end
                            if writerInfo.FlagWritten
                                info.Records.NumRemoved = nnz(~flagMatched);
                                ownFile = sprintf('faceFlips_%s.mat', vehicleID);
                                ownBefore = readInfo.Fingerprint;
                                ownAfter = writerInfo.Fingerprint;
                                info.FilesWritten{end+1} = fullfile(folder, ownFile);
                                info.Steps{end+1} = sprintf('dropped %d saved flip(s) that matched no face', nnz(~flagMatched));
                                flagOwnLine = true;
                                % (the record of the flips as they were is
                                % carried to the flips as they are: the
                                % covers it holds are not changed)
                                if ~isempty(record) && isfield(record.Fingerprints, 'Flips') && strcmp(record.Fingerprints.Flips, readInfo.Fingerprint)
                                    prints = record.Fingerprints;
                                    prints.Flips = writerInfo.Fingerprint;
                                    [~, restedInfo] = fcn_CarMesh3D_recordRestedOn(folder, 'flips', Fingerprints=prints, Who=who, FigNum=-1);
                                    if restedInfo.FlagWritten
                                        info.FilesWritten{end+1} = restedInfo.File;
                                        info.Steps{end+1} = 'carried the flips'' rested-on record to the flips as they are';
                                    else
                                        info.Refused = sprintf('The flips were saved, but their rested-on record was not. %s', restedInfo.Refused);
                                    end
                                end
                            end
                        end
                    end

                case 'ON08'
                    [~, asideInfo] = fcn_CarMesh3D_actionSetAside(folder, context.LibraryFolder, Who=who, FigNum=-1);
                    info.Records.SetAsideAction = asideInfo;
                    info.Refused = asideInfo.Refused;
                    info.Steps = [info.Steps, asideInfo.Steps];
                    info.FilesWritten = [info.FilesWritten, asideInfo.FilesWritten];
                    info.Broken = [info.Broken, asideInfo.Broken];
                    info.SetAsideFolder = asideInfo.SetAsideFolder;   % (for the row's promises)
                    if ~isempty(asideInfo.SetAsideFolder)
                        % (the line that stands for this repair is the fresh
                        % copy's, whose journal starts with no line)
                        info.FolderAfter = asideInfo.FolderAfter;
                        info.JournalAction = asideInfo.JournalAction;
                        info.JournalLinesBefore = 0;
                    end

                case 'ON11'
                    library = context.Before.Library;
                    if ~(library.Exists && library.FlagComplete)
                        info.Refused = 'Nothing was written: the library''s copy could not be read whole, so the start record could not say what this copy starts from.';
                    else
                        prints = library.Fingerprints;
                        prints.Folder = library.FolderFingerprint;
                        [~, startInfo] = fcn_CarMesh3D_recordRestedOn(folder, 'start', Fingerprints=prints, Who=who, FigNum=-1);
                        if startInfo.FlagWritten
                            info.FilesWritten{end+1} = startInfo.File;
                            info.Steps{end+1} = 'wrote the start record from the library as it is now';
                            flagOwnLine = true;
                        else
                            info.Refused = sprintf('The start record was not written. %s', startInfo.Refused);
                        end
                    end

                otherwise
                    info.Refused = sprintf('Refused: the repair of %s has no code here.', code);
            end
        end

        % This action's one journal line
        if flagOwnLine
            [~, journalInfo] = fcn_CarMesh3D_recordJournal(folder, Action=info.JournalAction, File=ownFile, ...
                Before=ownBefore, After=ownAfter, Who=who, FigNum=-1);
            info.Records.FlagJournalWritten = logical(journalInfo.FlagWritten);
            if journalInfo.FlagWritten
                info.Steps{end+1} = 'added this action''s journal line';
            end
        end
    catch writeError
        info.Refused = sprintf('The repair stopped with an error: %s', writeError.message);
    end
end

% END: the state after, and the row's promises
[state, info] = fcn_CarMesh3D_actionEnd(context, info, FigNum=-1);

%% Any debugging?
% (nothing is drawn: the result, as text)
if flag_do_plots
    fprintf(1, 'Repair %s in %s: done %d, dry run %d. %s\n', code, folder, info.FlagDone, info.FlagDryRun, info.Refused);
    for ith_line = 1:numel(info.Broken)
        fprintf(1, '  BROKEN: %s\n', info.Broken{ith_line});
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

%% fcn_INTERNAL_hasNoFilter
function flagEmpty = fcn_INTERNAL_hasNoFilter(edits, filterFields)
% True for each edit (a structure) in which no picking field has a value
flagEmpty = false(1, numel(edits));
for ith_edit = 1:numel(edits)
    thisEdit = edits{ith_edit};
    if isstruct(thisEdit) && isscalar(thisEdit)
        flagHas = cellfun(@(name) isfield(thisEdit, name) && ~isempty(thisEdit.(name)), filterFields);
        flagEmpty(ith_edit) = ~any(flagHas);
    end
end
end % Ends fcn_INTERNAL_hasNoFilter

%% fcn_INTERNAL_handedNotice
function place = fcn_INTERNAL_handedNotice(fresh, handed, code)
% The place, among the health check's notices of now, of the first notice
% handed in that is still there, matched by its file (by its text when it
% names none); [] when none is
place = [];
if ~isstruct(handed)
    return;
end
for ith_handed = 1:numel(handed)
    if ~isfield(handed, 'Code') || ~strcmp(handed(ith_handed).Code, code)
        continue;
    end
    if isfield(handed, 'File') && ~isempty(handed(ith_handed).File)
        place = find(strcmp({fresh.File}, handed(ith_handed).File), 1);
    elseif isfield(handed, 'Text')
        place = find(strcmp({fresh.Text}, handed(ith_handed).Text), 1);
    end
    if ~isempty(place)
        return;
    end
end
end % Ends fcn_INTERNAL_handedNotice

%% fcn_INTERNAL_matched
function flagMatched = fcn_INTERNAL_matched(mesh, flips)
% True for each saved flip that matches a face of the mesh, by the matching
% rule of fcn_CarMesh3D_applyFaceFlips, asked one flip at a time
numFlips = size(flips.Points, 1);
flagMatched = false(numFlips, 1);
for ith_flip = 1:numFlips
    oneFlip = struct('Points', flips.Points(ith_flip, :), 'Normals', flips.Normals(ith_flip, :));
    [~, oneInfo] = fcn_CarMesh3D_applyFaceFlips(mesh, oneFlip, FigNum=-1);
    flagMatched(ith_flip) = oneInfo.NumMatched == 1;
end
end % Ends fcn_INTERNAL_matched
