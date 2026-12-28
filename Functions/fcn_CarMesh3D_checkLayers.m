function [findings, flagClean] = fcn_CarMesh3D_checkLayers(options)
% fcn_CarMesh3D_checkLayers
% Checks the code against the architectural constraints of the process
% design (Documents/Documentation_CarMesh3D_processStructure.md, section
% 3.1, AC1 to AC12): the ones marked "Script" that a search of the source
% files can settle. Run by its test, so a call that goes upward, a window
% opened in a lower layer or a file written outside its writer is caught
% on every run, with no agent's judgement involved.
%
% The five layers (section 3): L1 the vehicle record, L2 mesh products,
% L3 the process state, L4 actions, L5 windows. A layer calls only its own
% layer or the layers below it. A test tool ('tool') is outside the
% layers: it may open windows and call anything.
%
% What is checked, in every fcn_*.m file in the folder (not in the test
% scripts). Comments and text inside quotes are taken out first, so a
% name that is only written about gives no finding.
%
%   AC1  A listed file (L1 to L5) names a listed function of a higher
%        layer, as a call or as a handle. And: a file named
%        fcn_CarMesh3D_record..., process... or action... that is not on
%        the layer list is reported (every new function's layer is
%        listed).
%   AC2  A listed L1 to L4 file uses a word that makes a figure, a dialog
%        or a ui object, that draws, or that asks for a figure handle
%        (figure, gcf, gca, axes, plot, patch, drawnow, groot, msgbox,
%        waitbar, ui..., the repo's own window makers, and the others in
%        the EDIT HERE block).
%   AC3  A listed L5 file calls load, save, dir, copyfile, movefile,
%        delete, writetable or readtable. A search cannot tell a
%        vehicle's file from another file, so every such call counts,
%        but for delete: delete counts only when it is given a file
%        (command form, a quoted name first, or an input that names a
%        file, folder or path), since windows delete their own graphics
%        objects and timers all the time. A file on the "not yet" list
%        gives no finding; a file on that list that makes no such call
%        (or is not listed as L5) is reported, so the list only shrinks.
%   AC4  The file of decide, of classify or of allowed
%        (fcn_CarMesh3D_processDecide, fcn_CarMesh3D_processClassify,
%        fcn_CarMesh3D_processAllowed) names another fcn_CarMesh3D_
%        function, reads a clock, a preference or a global, keeps a
%        persistent, draws a random number, or calls a function that
%        reads a file.
%   AC5  A listed L2 or L3 file names a reader of the journal
%        (fcn_CarMesh3D_recordJournal, fcn_CarMesh3D_meshHistory), or
%        makes a file-reading call whose inputs name meshHistory or
%        journal. One named exception, by the repo owner's decision D022:
%        fcn_CarMesh3D_processHealth, while it is listed as L3, may name
%        a reader of the journal (it still may not read the journal's
%        file itself).
%   AC6  A listed L2 or L3 file uses a file time: datenum,
%        fcn_CarMesh3D_fileStamps, or the .date, .Date or .datenum field
%        of a dir result. Every use counts, with no function left out.
%   AC7  A file outside L2 (listed or not, tools too) loads a mesh file:
%        a load, matfile or fcn_CarMesh3D_loadCache call whose inputs
%        name a mesh or the stage-1 cache. In a listed L3 or L4 file
%        every load and matfile counts, as a handle too. With a "not
%        yet" list, as AC3.
%   AC8  (a) A listed L2, L3 or L4 file writes a file itself (save,
%        writetable, copyfile, fopen for writing, fcn_CarMesh3D_saveCache,
%        DeleteDirectory, ..., and every delete, whatever it is given):
%        writes belong in the L1 writers. (b) A file that is not L1, L4
%        or a tool (listed or not) calls an L1 reader/writer with data
%        to write (Edits=, Flips=, Key=, ...): L1 writers are called only
%        from L4. A listed L2 or L3 file that calls
%        fcn_CarMesh3D_lampFunctions with FlagSave counts too.
%
% Not checked here (no search settles them): the "Review" halves of AC6
% and AC8, AC9 to AC11 (tests of the cases), AC12
% (fcn_AnimateCar3D_checkCarMesh3D), and the run-twice and
% delete-and-compare tests of AC4 and AC5.
%
% Known misses (a search of the text cannot see them; the supervisor's
% review is the guard):
%   - a name built as text: eval, feval, str2func, builtin;
%   - a handle to an L1 writer (@fcn_CarMesh3D_recordLabelEdits), and
%     write options handed over in a cell or a structure (args{:});
%   - a load in command form whose file name has a * or a . in an odd
%     place (load *.mat), or whose name does not say mesh or stage1;
%   - a rule on file times hidden in an L1 helper that L2 or L3 calls;
%   - system calls (system, dos, !), which can write or remove anything;
%   - files in subfolders, and files whose names do not start with fcn_;
%   - a quote after a name and a space inside an index's own list,
%     x{end 'a'}, is read as the start of a text.
% Known false findings (rare; no fix): case'figure' written with no
% space, and a variable whose name starts with ui and a small letter
% (uid) in an L1 to L4 file.
%
% A listed file that does not exist yet is not a finding: most of the
% listed functions are still to be written.
%
% This function opens no figure, writes no file and changes no path.
%
% FORMAT:
%
%       [findings, flagClean] = fcn_CarMesh3D_checkLayers((Folder=folder), (LayerList=layerList), ...
%           (NotYetFileCalls=names), (NotYetMeshLoads=names), (FigNum=figNum))
%
% INPUTS:
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Folder: the folder whose fcn_*.m files are checked (not its
%      subfolders). Default: this function's folder.
%
%      LayerList: an N-by-2 cell array, one row per function: its name
%      (no .m) and its layer, 'L1' to 'L5' or 'tool'. Default: the list
%      in the EDIT HERE block.
%
%      NotYetFileCalls: the L5 files not yet switched over (AC3), a cell
%      array of names (no .m); {} for none. Default: the EDIT HERE list.
%
%      NotYetMeshLoads: the files that still load a mesh themselves
%      (AC7), a cell array of names (no .m); {} for none. Default: the
%      EDIT HERE list.
%
%      FigNum: not used (no plot); -1 for fast mode (the same result).
%
% OUTPUTS:
%
%      findings: a structure array (N-by-1), one entry per finding, with
%      fields File (the file's name), Line (the line number; 0 for a
%      finding about a list), Constraint ('AC1' to 'AC8') and Text (what
%      was found); 0-by-1 when the code keeps the constraints. A line
%      that breaks one constraint several times gives one finding.
%
%      flagClean: true when there is no finding.
%
%      With no output asked for, a summary is printed instead.
%
% DEPENDENCIES:
%
%      (none)
%
% EXAMPLES:
%
%       See the script: script_test_fcn_CarMesh3D_checkLayers.m
%       for a full test suite.
%
% This function was written on 2026_12_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_checkLayers
%   % * First write (drafted with Claude): the layer check of the process
%   %   % design, section 3.1 and the contract of section 11.9
%   % * After the supervisor's review (ten conditions): AC4 for classify
%   %   % too, with persistent and random numbers; unlisted record,
%   %   % process and action files reported; AC6 with fileStamps and
%   %   % .Date; AC8 with every delete in L2 to L4, saveCache,
%   %   % DeleteDirectory and lampFunctions with FlagSave; AC5 with file
%   %   % reads of the journal; AC7 with every load in L3 and L4 and
%   %   % loadCache; AC2 with the repo's window makers and drawing words;
%   %   % a quote after a space or after "..." read as a transpose where
%   %   % it is one; known misses listed in the header
%   % * After the second review: the brackets a line leaves open are
%   %   % carried to the next line (after continuation dots, and inside a
%   %   % list with no dots), so a quote on a later line of a list is
%   %   % read as on its first; a text after @( ) and after a command
%   %   % with several words (warning off 'id') is a text; a quote after
%   %   % a space inside a call's brackets, x(end '), is a transpose
%   % * Three functions added to the layer list (drafted with Claude):
%   %   % fcn_CarMesh3D_recordFiles and fcn_CarMesh3D_recordRestedOn
%   %   % (L1), fcn_CarMesh3D_meshLabelFingerprints (L2); and
%   %   % fcn_CarMesh3D_recordRestedOn's Fingerprints= as a writing option
%   % * Five more functions on the layer list (drafted with Claude; the
%   %   % lead's rulings RL11 to RL14 and the folder-health check of
%   %   % D022): fcn_CarMesh3D_recordScript and
%   %   % fcn_CarMesh3D_recordFolderCompare (L1),
%   %   % fcn_CarMesh3D_meshLampCounts and
%   %   % fcn_CarMesh3D_meshReviewFingerprints (L2),
%   %   % fcn_CarMesh3D_processHealth (L3); and, by ruling RL34,
%   %   % fcn_CarMesh3D_recordFolderFingerprint (L1). No rule was changed
%   % * AC5's one named exception (drafted with Claude; the repo owner's
%   %   % decision D022, the lead's ruling RL43): the list
%   %   % journalReaderAllowed, holding fcn_CarMesh3D_processHealth
%   % * fcn_CarMesh3D_processAllowed is held to AC4's words too (ruling
%   %   % RL43; added on 2026-12-28, once its file passed)
%   %   % (fcn_CarMesh3D_processAllowed is not yet held to AC4's words:
%   %   % see the note at pureNames)

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_checkLayers
%   % * AC8 (b): fcn_CarMesh3D_lampFunctions with FlagSave is searched
%   %   % for in L2 and L3 only. L5 follows before plan step P5
%   %   % (fcn_CarMesh3D_editLampFunctions does this today).
%   % * The list of L5 files is the windows the design file names; it is
%   %   % to be confirmed.

arguments
    options.Folder = ''             % The folder checked; default: this function's folder
    options.LayerList = []          % N-by-2 cell: name, layer; default: the EDIT HERE list
    options.NotYetFileCalls = []    % AC3's "not yet" list; {} for none
    options.NotYetMeshLoads = []    % AC7's "not yet" list; {} for none
    options.FigNum = []             % Not used; -1 for fast mode
end

%% Main code starts here

% EDIT HERE: each function's layer, and the two "not yet" lists
% (the design file's section 11.9, the contract). 'L1' the vehicle record,
% 'L2' mesh products, 'L3' the process state, 'L4' actions, 'L5' windows,
% 'tool' a test tool (outside the layers). The lists below are changed
% only with the contract; the "not yet" lists only shrink (guardrail GR5).
defaultLayerList = { ...
    'fcn_CarMesh3D_recordFingerprints',        'L1'; ...
    'fcn_CarMesh3D_recordLabelEdits',          'L1'; ...
    'fcn_CarMesh3D_recordFaceFlips',           'L1'; ...
    'fcn_CarMesh3D_recordAnswers',             'L1'; ...
    'fcn_CarMesh3D_recordBuildInputs',         'L1'; ...
    'fcn_CarMesh3D_recordJournal',             'L1'; ...
    'fcn_CarMesh3D_recordFiles',               'L1'; ...
    'fcn_CarMesh3D_recordRestedOn',            'L1'; ...
    'fcn_CarMesh3D_recordScript',              'L1'; ...
    'fcn_CarMesh3D_recordFolderCompare',       'L1'; ...
    'fcn_CarMesh3D_recordFolderFingerprint',   'L1'; ...
    'fcn_CarMesh3D_recordFolder',              'L1'; ...
    'fcn_CarMesh3D_meshForm',                 'L2'; ...
    'fcn_CarMesh3D_meshLabelFingerprints',     'L2'; ...
    'fcn_CarMesh3D_meshLampCounts',            'L2'; ...
    'fcn_CarMesh3D_meshReviewFingerprints',    'L2'; ...
    'fcn_CarMesh3D_processSteps',              'L3'; ...
    'fcn_CarMesh3D_processGather',             'L3'; ...
    'fcn_CarMesh3D_processClassify',           'L3'; ...
    'fcn_CarMesh3D_processDecide',             'L3'; ...
    'fcn_CarMesh3D_processAllowed',            'L3'; ...
    'fcn_CarMesh3D_processReport',             'L3'; ...
    'fcn_CarMesh3D_processHealth',             'L3'; ...
    'fcn_CarMesh3D_actionBegin',               'L4'; ...
    'fcn_CarMesh3D_actionEnd',                 'L4'; ...
    'fcn_CarMesh3D_actionMakeWorkingCopy',    'L4'; ...
    'fcn_CarMesh3D_actionSetAside',            'L4'; ...
    'fcn_CarMesh3D_actionDiscard',             'L4'; ...
    'fcn_CarMesh3D_actionSaveLabelEdits',      'L4'; ...
    'fcn_CarMesh3D_actionSaveFaceFlips',       'L4'; ...
    'fcn_CarMesh3D_actionSaveLampFunctions',   'L4'; ...
    'fcn_CarMesh3D_actionAnswerGate',          'L4'; ...
    'fcn_CarMesh3D_actionSaveReviewAnswers',   'L4'; ...
    'fcn_CarMesh3D_actionApproveReview',       'L4'; ...
    'fcn_CarMesh3D_actionBuild',               'L4'; ...
    'fcn_CarMesh3D_actionImport',              'L4'; ...
    'fcn_CarMesh3D_actionCommit',              'L4'; ...
    'fcn_CarMesh3D_actionRepair',              'L4'; ...
    'fcn_CarMesh3D_main',                      'L5'; ...
    'fcn_CarMesh3D_paintLabels',               'L5'; ...
    'fcn_CarMesh3D_fixFaceDirections',         'L5'; ...
    'fcn_CarMesh3D_reviewVehicle',             'L5'; ...
    'fcn_CarMesh3D_browseLibrary',             'L5'; ...
    'fcn_CarMesh3D_editLampFunctions',         'L5'; ...
    'fcn_CarMesh3D_viewLabels',                'L5'; ...
    'fcn_CarMesh3D_viewDetailLevels',          'L5'; ...
    'fcn_CarMesh3D_viewDimensions',            'L5'; ...
    'fcn_CarMesh3D_viewOrientation',           'L5'; ...
    'fcn_CarMesh3D_viewOutline',               'L5'; ...
    'fcn_CarMesh3D_processCases',              'tool'; ...
    'fcn_CarMesh3D_processCasePress',          'tool'};

% AC3's "not yet" list: the L5 files not yet switched over (plan step P5).
% (fcn_CarMesh3D_editLampFunctions is L5 and not here: it makes none of
% AC3's calls, as found by this check on 2026-12-27)
defaultNotYetFileCalls = { ...
    'fcn_CarMesh3D_main', ...
    'fcn_CarMesh3D_paintLabels', ...
    'fcn_CarMesh3D_fixFaceDirections', ...
    'fcn_CarMesh3D_reviewVehicle', ...
    'fcn_CarMesh3D_browseLibrary', ...
    'fcn_CarMesh3D_viewLabels', ...
    'fcn_CarMesh3D_viewDetailLevels', ...
    'fcn_CarMesh3D_viewDimensions', ...
    'fcn_CarMesh3D_viewOrientation', ...
    'fcn_CarMesh3D_viewOutline'};

% AC7's "not yet" list: the files that still load a mesh themselves
defaultNotYetMeshLoads = { ...
    'fcn_CarMesh3D_browseLibrary', ...
    'fcn_CarMesh3D_faceDirectionsMesh', ...
    'fcn_CarMesh3D_fillBodyStyleMesh', ...
    'fcn_CarMesh3D_listVehicles', ...
    'fcn_CarMesh3D_loadBodyStyles', ...
    'fcn_CarMesh3D_loadDetailLevels', ...
    'fcn_CarMesh3D_loadOutline2D', ...
    'fcn_CarMesh3D_main', ...
    'fcn_CarMesh3D_meshHistory', ...
    'fcn_CarMesh3D_meshWithLabelEdits', ...
    'fcn_CarMesh3D_paintLabels', ...
    'fcn_CarMesh3D_showVehicle', ...
    'fcn_CarMesh3D_viewDetailLevels', ...
    'fcn_CarMesh3D_viewDimensions', ...
    'fcn_CarMesh3D_viewLabels', ...
    'fcn_CarMesh3D_viewOrientation', ...
    'fcn_CarMesh3D_viewOutline'};

% The words each search looks for
functionPrefix = 'fcn_CarMesh3D_';                 % (AC4: any function of this repo)
% (AC1: a file with one of these names is a new function, and must be on
% the layer list)
newFunctionPattern = '^fcn_CarMesh3D_(record|process|action)[A-Z]';
% (AC4: the files of decide, of classify and of allowed.
% fcn_CarMesh3D_processAllowed joined them on 2026-12-28 (ruling RL43),
% once its file had dropped the template's two getenv lines and passed)
pureNames = {'fcn_CarMesh3D_processDecide', 'fcn_CarMesh3D_processClassify', 'fcn_CarMesh3D_processAllowed'};
% (AC5: the journal's readers, and what a journal file's name holds)
journalReaders = {'fcn_CarMesh3D_recordJournal', 'fcn_CarMesh3D_meshHistory'};
journalFilePattern = 'meshHistory|journal';
% (AC5's one exception: the layer-3 functions that may name a reader of
% the journal. The repo owner's decision D022 (Sean Brennan, 2026-12-27,
% Q162 A): finding ON02 is found by a separate folder-health check,
% which may read the journal; gather and decide still never do. The
% design file's section 11.9 gives the check this named list for it
% (ruling RL43). It holds exactly this one name, and counts only while
% the file is listed as L3; a name is added only by the repo owner's
% decision.)
journalReaderAllowed = {'fcn_CarMesh3D_processHealth'};
% (AC2: words that make a window, draw, or ask for a window; the repo's
% own window makers; any word starting with ui and a small letter counts
% too, but for the number types uint8 ...)
windowWords = {'figure', 'gcf', 'gca', 'gcbf', 'gcbo', 'groot', 'axes', 'subplot', 'tiledlayout', 'nexttile', 'clf', ...
    'findobj', 'findall', 'msgbox', 'questdlg', 'warndlg', 'errordlg', 'helpdlg', 'inputdlg', 'listdlg', ...
    'dialog', 'waitbar', 'plot', 'plot3', 'patch', 'surf', 'trisurf', 'drawnow', 'openfig', ...
    'fcn_CarMesh3D_windowShell', 'fcn_CarMesh3D_loadingWindow', 'fcn_CarMesh3D_animateChecks', ...
    'fcn_CarMesh3D_answerQueue', 'fcn_CarMesh3D_openTool', 'fcn_CarMesh3D_browseVehicles'};
% (AC3: the eight calls the constraint names)
fileCallWords = {'load', 'save', 'dir', 'copyfile', 'movefile', 'delete', 'writetable', 'readtable'};
% (AC4: clocks, preferences, globals, persistents and random numbers, as
% words; file readers, as calls. AC5 uses the file readers too.)
clockWords = {'datetime', 'now', 'clock', 'date', 'datestr', 'tic', 'toc', 'cputime', ...
    'getpref', 'setpref', 'ispref', 'addpref', 'rmpref', 'getenv', 'setenv', ...
    'global', 'getappdata', 'setappdata', 'isappdata', ...
    'persistent', 'rand', 'randn', 'randi', 'randperm'};
fileReadWords = {'load', 'matfile', 'fileread', 'fopen', 'fread', 'fgetl', 'fgets', 'fscanf', 'textscan', ...
    'readtable', 'readmatrix', 'readcell', 'readlines', 'readstruct', 'importdata', 'imread', ...
    'dir', 'ls', 'what', 'which', 'type', 'exist', 'isfile', 'isfolder'};
% (AC6: words and fields that carry a file's time)
fileTimeWords = {'datenum', 'fcn_CarMesh3D_fileStamps'};
fileTimeFields = {'datenum', 'date', 'Date'};
% (AC7: a load whose inputs name a mesh or the stage-1 cache; in L3 and
% L4 every plain load counts)
plainLoadWords = {'load', 'matfile'};
meshLoadWords = {'load', 'matfile', 'fcn_CarMesh3D_loadCache'};
meshFilePattern = 'mesh|stage1';
% (AC8: calls that write, move or remove a file, and words that do)
writeWords = {'save', 'writetable', 'writematrix', 'writecell', 'writelines', 'writestruct', 'writetimetable', ...
    'copyfile', 'movefile', 'delete', 'mkdir', 'rmdir', 'fopen', 'fwrite', 'imwrite', 'exportgraphics', ...
    'saveas', 'savefig', 'fcn_CarMesh3D_saveCache'};
removeWords = {'DeleteDirectory', 'DeleteFile'};
% (AC8: the options that make a reader/writer write, from the contract,
% and whose calls are searched: 'notL4' every file that is not L1, L4 or
% a tool; 'L2L3' the listed L2 and L3 files only)
writerOptions = { ...
    'fcn_CarMesh3D_recordLabelEdits',  {'Edits', 'FlagSetAside'},                'notL4'; ...
    'fcn_CarMesh3D_recordFaceFlips',   {'Flips'},                                'notL4'; ...
    'fcn_CarMesh3D_recordAnswers',     {'Key', 'Answer', 'Decision', 'RestedOn'}, 'notL4'; ...
    'fcn_CarMesh3D_recordBuildInputs', {'Inputs'},                               'notL4'; ...
    'fcn_CarMesh3D_recordJournal',     {'Action', 'CarryFrom'},                  'notL4'; ...
    'fcn_CarMesh3D_recordFolder',      {'copy', 'sync', 'rename', 'recycle'},    'notL4'; ...
    'fcn_CarMesh3D_recordRestedOn',    {'Fingerprints'},                         'notL4'; ...
    'fcn_CarMesh3D_lampFunctions',     {'FlagSave'},                             'L2L3'};
% End of EDIT HERE

% The inputs, or their defaults
folder = char(options.Folder);
if isempty(folder)
    folder = fileparts(mfilename('fullpath'));
end
layerList = options.LayerList;
if isnumeric(layerList) && isempty(layerList)
    layerList = defaultLayerList;
end
notYetFileCalls = fcn_INTERNAL_pickList(options.NotYetFileCalls, defaultNotYetFileCalls);
notYetMeshLoads = fcn_INTERNAL_pickList(options.NotYetMeshLoads, defaultNotYetMeshLoads);

% The layer list must be usable: a wrong list is an error, not a finding
layerWords = {'tool', 'L1', 'L2', 'L3', 'L4', 'L5'};   % (rank 0, then 1 to 5)
if ~(iscell(layerList) && (isempty(layerList) || size(layerList, 2) == 2) && iscellstr(layerList))
    error('fcn_CarMesh3D_checkLayers:layerList', 'LayerList must be an N-by-2 cell array of text: a name and a layer.');
end
layerList = reshape(layerList, [], 2);
layerNames = regexprep(layerList(:, 1), '\.m$', '');
[flagKnownLayer, layerRanks] = ismember(layerList(:, 2), layerWords);
layerRanks = layerRanks - 1;
if ~all(flagKnownLayer)
    error('fcn_CarMesh3D_checkLayers:layerWord', 'LayerList has a layer that is not L1 to L5 or tool.');
end
if numel(unique(layerNames)) ~= numel(layerNames)
    error('fcn_CarMesh3D_checkLayers:layerTwice', 'LayerList names a function twice.');
end
if ~isfolder(folder)
    error('fcn_CarMesh3D_checkLayers:folder', 'Folder is not a folder: %s', folder);
end

% The search patterns that do not depend on the file
notInName = '(?![A-Za-z0-9_])';          % (MATLAB's regexp has no \b)
notAfterName = '(?<![A-Za-z0-9_\.])';    % (not the end of a longer name, not a field)
windowPattern = [notAfterName '(' strjoin(windowWords, '|') '|ui(?!nt\d)[a-z][A-Za-z0-9_]*)' notInName];
clockPattern = [notAfterName '(' strjoin(clockWords, '|') ')' notInName];
% (strjoin reads a backslash in its joining text as an escape, so the
% backslashes are put on each word first, and the words joined by | alone)
fileTimePattern = ['(' strjoin(strcat({notAfterName}, fileTimeWords), '|') '|' strjoin(strcat({'\.'}, fileTimeFields), '|') ')' notInName];
removePattern = ['(?<![A-Za-z0-9_])(' strjoin(removeWords, '|') ')' notInName];   % (a method after a dot counts)
journalPattern = [notAfterName '(' strjoin(journalReaders, '|') ')' notInName];
anyFunctionPattern = ['(?<![A-Za-z0-9_])(' functionPrefix '[A-Za-z0-9_]+)'];

rows = cell(0, 4);   % (file, line, constraint, text)
files = dir(fullfile(folder, 'fcn_*.m'));
numFileCallsOf = zeros(numel(notYetFileCalls), 1);   % (for the lists that only shrink)
numMeshLoadsOf = zeros(numel(notYetMeshLoads), 1);
flagSeenFileCalls = false(numel(notYetFileCalls), 1);
flagSeenMeshLoads = false(numel(notYetMeshLoads), 1);
for ithFile = 1:numel(files)
    fileName = files(ithFile).name;
    thisName = fileName(1:end-2);
    if startsWith(fileName, 'fcn_DebugTools_')
        continue;   % (the installer is IVSG's)
    end
    % This file's layer: NaN when it is not listed, 0 for a tool
    thisRank = NaN;
    ithListed = find(strcmp(layerNames, thisName), 1);
    if ~isempty(ithListed)
        thisRank = layerRanks(ithListed);
    end
    [codeLines, keptLines] = fcn_INTERNAL_readCode(fullfile(files(ithFile).folder, fileName));

    % AC1: a new function that is on no list
    if isnan(thisRank) && ~isempty(regexp(thisName, newFunctionPattern, 'once'))
        rows(end+1, :) = {fileName, 0, 'AC1', sprintf(['%s is named as a new function (record, process or action) but is not on ' ...
            'the layer list, so it is checked as no layer'], thisName)}; %#ok<AGROW>
    end

    % AC1: a call upward
    if thisRank >= 1
        higherNames = layerNames(layerRanks > thisRank);
        if ~isempty(higherNames)
            upwardPattern = [notAfterName '(' strjoin(higherNames, '|') ')' notInName];
            [lineNumbers, words] = fcn_INTERNAL_findWords(codeLines, upwardPattern);
            for ithFound = 1:numel(lineNumbers)
                rows(end+1, :) = {fileName, lineNumbers(ithFound), 'AC1', sprintf('%s (%s) names a function of a higher layer: %s', ...
                    thisName, layerWords{thisRank + 1}, words{ithFound})}; %#ok<AGROW>
            end
        end
    end

    % AC2: a window in L1 to L4
    if thisRank >= 1 && thisRank <= 4
        [lineNumbers, words] = fcn_INTERNAL_findWords(codeLines, windowPattern);
        for ithFound = 1:numel(lineNumbers)
            rows(end+1, :) = {fileName, lineNumbers(ithFound), 'AC2', sprintf('%s (%s) makes or asks for a window: %s', ...
                thisName, layerWords{thisRank + 1}, words{ithFound})}; %#ok<AGROW>
        end
    end

    % AC3: file calls in a window, with the "not yet" list
    ithNotYet = find(strcmp(notYetFileCalls, thisName), 1);
    if thisRank == 5 || ~isempty(ithNotYet)
        calls = fcn_INTERNAL_findCalls(codeLines, keptLines, fileCallWords);
        calls = calls(~fcn_INTERNAL_isObjectDelete(calls));
        if ~isempty(ithNotYet)
            flagSeenFileCalls(ithNotYet) = true;
            numFileCallsOf(ithNotYet) = numel(calls);
            if thisRank ~= 5
                rows(end+1, :) = {fileName, 0, 'AC3', sprintf('%s is on the "not yet" list of AC3 but is not listed as L5: take it off the list', thisName)}; %#ok<AGROW>
            end
        else
            rows = fcn_INTERNAL_addCallRows(rows, fileName, 'AC3', sprintf('%s (L5) calls on a file itself', thisName), calls);
        end
    end

    % AC4: decide and classify read nothing and call nothing of this repo
    if any(strcmp(thisName, pureNames))
        [lineNumbers, words] = fcn_INTERNAL_findWords(codeLines, anyFunctionPattern, {thisName});
        for ithFound = 1:numel(lineNumbers)
            rows(end+1, :) = {fileName, lineNumbers(ithFound), 'AC4', sprintf('%s names another function of this repo: %s', thisName, words{ithFound})}; %#ok<AGROW>
        end
        [lineNumbers, words] = fcn_INTERNAL_findWords(codeLines, clockPattern);
        for ithFound = 1:numel(lineNumbers)
            rows(end+1, :) = {fileName, lineNumbers(ithFound), 'AC4', sprintf(['%s reads a clock, a preference or a global, keeps a persistent ' ...
                'or draws a random number: %s'], thisName, words{ithFound})}; %#ok<AGROW>
        end
        calls = fcn_INTERNAL_findCalls(codeLines, keptLines, fileReadWords);
        % (exist(name, 'var') asks about a variable, not a file)
        flagVariable = arrayfun(@(oneCall) strcmp(oneCall.Name, 'exist') && ~isempty(regexp(oneCall.Inputs, '[''"]var[''"]', 'once')), calls);
        rows = fcn_INTERNAL_addCallRows(rows, fileName, 'AC4', sprintf('%s reads a file or a folder', thisName), calls(~flagVariable));
    end

    % AC5 and AC6: the journal's reader, and file times, in L2 and L3
    if thisRank == 2 || thisRank == 3
        [lineNumbers, words] = fcn_INTERNAL_findWords(codeLines, journalPattern, {thisName});
        if thisRank == 3 && any(strcmp(thisName, journalReaderAllowed))
            lineNumbers = [];   % (decision D022: this one L3 file may name the journal's reader)
        end
        for ithFound = 1:numel(lineNumbers)
            rows(end+1, :) = {fileName, lineNumbers(ithFound), 'AC5', sprintf('%s (%s) names a reader of the journal: %s', ...
                thisName, layerWords{thisRank + 1}, words{ithFound})}; %#ok<AGROW>
        end
        % (and a file-reading call on the journal's own file)
        calls = fcn_INTERNAL_findCalls(codeLines, keptLines, fileReadWords);
        calls = calls(fcn_INTERNAL_inputsName(calls, keptLines, journalFilePattern));
        rows = fcn_INTERNAL_addCallRows(rows, fileName, 'AC5', sprintf('%s (%s) reads the journal''s file itself', ...
            thisName, layerWords{thisRank + 1}), calls);
        [lineNumbers, words] = fcn_INTERNAL_findWords(codeLines, fileTimePattern);
        for ithFound = 1:numel(lineNumbers)
            rows(end+1, :) = {fileName, lineNumbers(ithFound), 'AC6', sprintf('%s (%s) uses a file time: %s', ...
                thisName, layerWords{thisRank + 1}, words{ithFound})}; %#ok<AGROW>
        end
    end

    % AC7: a mesh loaded outside L2, with the "not yet" list
    if ~(thisRank == 2)
        calls = fcn_INTERNAL_findCalls(codeLines, keptLines, meshLoadWords);
        calls = calls(~strcmp({calls.Name}', thisName));   % (a file's own first line is not a call)
        flagMesh = fcn_INTERNAL_inputsName(calls, keptLines, meshFilePattern);
        if thisRank == 3 || thisRank == 4
            % (in L3 and L4 every load counts, whatever it is given, and as a handle too)
            flagMesh = flagMesh | ismember({calls.Name}', plainLoadWords);
        end
        calls = calls(flagMesh);
        ithNotYet = find(strcmp(notYetMeshLoads, thisName), 1);
        if ~isempty(ithNotYet)
            flagSeenMeshLoads(ithNotYet) = true;
            numMeshLoadsOf(ithNotYet) = numel(calls);
        else
            rows = fcn_INTERNAL_addCallRows(rows, fileName, 'AC7', sprintf('%s loads a mesh file itself (only L2 may)', thisName), calls);
        end
    elseif any(strcmp(notYetMeshLoads, thisName))
        % (an L2 file needs no place on the list)
        flagSeenMeshLoads(strcmp(notYetMeshLoads, thisName)) = true;
    end

    % AC8 (a): a write outside the L1 writers
    if thisRank >= 2 && thisRank <= 4
        % (every delete counts here, whatever it is given; an fopen that
        % only reads does not)
        calls = fcn_INTERNAL_findCalls(codeLines, keptLines, writeWords);
        calls = calls(~fcn_INTERNAL_isReadOpen(calls) & ~strcmp({calls.Name}', thisName));
        rows = fcn_INTERNAL_addCallRows(rows, fileName, 'AC8', sprintf('%s (%s) writes a file itself (only L1 writers may)', ...
            thisName, layerWords{thisRank + 1}), calls);
        [lineNumbers, words] = fcn_INTERNAL_findWords(codeLines, removePattern);
        for ithFound = 1:numel(lineNumbers)
            rows(end+1, :) = {fileName, lineNumbers(ithFound), 'AC8', sprintf('%s (%s) removes a file or a folder itself: %s', ...
                thisName, layerWords{thisRank + 1}, words{ithFound})}; %#ok<AGROW>
        end
    end

    % AC8 (b): a writer called with data from outside L4
    if ~(thisRank == 0 || thisRank == 1 || thisRank == 4)
        calls = fcn_INTERNAL_findCalls(codeLines, keptLines, writerOptions(:, 1)');
        flagWrites = false(size(calls));
        for ithCall = 1:numel(calls)
            ithWriter = find(strcmp(writerOptions(:, 1), calls(ithCall).Name), 1);
            if strcmp(calls(ithCall).Name, thisName) || ~strcmp(calls(ithCall).Kind, 'call') ...
                    || (strcmp(writerOptions{ithWriter, 3}, 'L2L3') && ~(thisRank == 2 || thisRank == 3))
                continue;
            end
            alternatives = strjoin(writerOptions{ithWriter, 2}, '|');
            writePattern = ['(?<![A-Za-z0-9_\.])(' alternatives ')\s*=(?!=)|[''"](' alternatives ')[''"]'];
            flagWrites(ithCall) = ~isempty(regexp(calls(ithCall).Inputs, writePattern, 'once'));
        end
        rows = fcn_INTERNAL_addCallRows(rows, fileName, 'AC8', sprintf('%s is not an L4 action, and gives a writer data to write', thisName), calls(flagWrites));
    end
end

% The lists only shrink: a file on a "not yet" list that no longer needs
% to be there is a finding (a listed file that does not exist is not)
for ithNotYet = 1:numel(notYetFileCalls)
    if flagSeenFileCalls(ithNotYet) && numFileCallsOf(ithNotYet) == 0
        rows(end+1, :) = {[notYetFileCalls{ithNotYet} '.m'], 0, 'AC3', sprintf(['%s is on the "not yet" list of AC3 but makes no file call ' ...
            'any more: take it off the list'], notYetFileCalls{ithNotYet})}; %#ok<AGROW>
    end
end
for ithNotYet = 1:numel(notYetMeshLoads)
    if flagSeenMeshLoads(ithNotYet) && numMeshLoadsOf(ithNotYet) == 0
        rows(end+1, :) = {[notYetMeshLoads{ithNotYet} '.m'], 0, 'AC7', sprintf(['%s is on the "not yet" list of AC7 but loads no mesh file ' ...
            'any more: take it off the list'], notYetMeshLoads{ithNotYet})}; %#ok<AGROW>
    end
end

findings = reshape(cell2struct(rows, {'File', 'Line', 'Constraint', 'Text'}, 2), [], 1);
flagClean = isempty(findings);

% With no output asked for: a printed summary
if nargout == 0
    fprintf(1, 'fcn_CarMesh3D_checkLayers: %d file(s) checked in %s\n', numel(files), folder);
    for ithFinding = 1:numel(findings)
        fprintf(1, '  %s, line %d: %s: %s\n', findings(ithFinding).File, findings(ithFinding).Line, ...
            findings(ithFinding).Constraint, findings(ithFinding).Text);
    end
    if flagClean
        fprintf(1, '  No finding: the constraints a search can settle are kept.\n');
    else
        fprintf(1, '  %d finding(s).\n', numel(findings));
    end
    clear findings flagClean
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

%% fcn_INTERNAL_pickList
function names = fcn_INTERNAL_pickList(given, defaultNames)
% The list given ({} means none), or the default when nothing was given
if isnumeric(given) && isempty(given)
    names = defaultNames;
else
    names = cellstr(given);
end
names = regexprep(names(:)', '\.m$', '');
end % Ends fcn_INTERNAL_pickList

%% fcn_INTERNAL_readCode
function [codeLines, keptLines] = fcn_INTERNAL_readCode(fileName)
% A file's lines without their comments, twice: keptLines with the text
% in quotes as written, codeLines with that text turned to spaces. The
% two have the same length line by line, so a place found in one is the
% same place in the other. Block comments (%{ to %}) and what follows a
% line's continuation dots are comments too. The brackets a line leaves
% open are carried to the next line, so that a quote on a continuation
% line of a list is read as it is on the list's first line.
keptLines = splitlines(fileread(fileName));
codeLines = keptLines;
blockDepth = 0;
carriedBrackets = '';
startWords = {'function', 'if', 'elseif', 'else', 'for', 'parfor', 'while', 'switch', 'case', 'otherwise', ...
    'try', 'catch', 'return', 'arguments'};
for ithLine = 1:numel(keptLines)
    line = keptLines{ithLine};
    trimmed = strtrim(line);
    if blockDepth > 0 || strcmp(trimmed, '%{')
        if strcmp(trimmed, '%{')
            blockDepth = blockDepth + 1;
        elseif strcmp(trimmed, '%}')
            blockDepth = blockDepth - 1;
        end
        keptLines{ithLine} = '';
        codeLines{ithLine} = '';
        continue;
    end
    numChars = numel(line);
    cutAt = numChars + 1;
    flagContinues = false;   % (true when the line ends in continuation dots)
    % The brackets the lines above left open. A line that starts a new
    % statement by a keyword cannot be inside a list: start again there,
    % so that one line read wrongly cannot change the rest of the file.
    if ~isempty(carriedBrackets) && any(strcmp(strtrim(regexp(line, '^\s*[A-Za-z]+', 'match', 'once')), startWords))
        carriedBrackets = '';
    end
    openBrackets = carriedBrackets;
    if ~any(line == '''' | line == '"')
        % (no quote on the line: the comment starts at the first % or ...)
        firstPercent = find(line == '%', 1);
        firstDots = strfind(line, '...');
        if ~isempty(firstPercent)
            cutAt = firstPercent;
        end
        if ~isempty(firstDots) && firstDots(1) < cutAt
            cutAt = firstDots(1);
            flagContinues = true;
        end
        code = line;
        bracketColumns = find(ismember(line(1:cutAt-1), '()[]{}'));
        for ithBracket = 1:numel(bracketColumns)
            thisChar = line(bracketColumns(ithBracket));
            if thisChar == '(' || thisChar == '[' || thisChar == '{'
                openBrackets(end+1) = thisChar; %#ok<AGROW>
            elseif ~isempty(openBrackets)
                openBrackets(end) = [];
            end
        end
    else
        code = line;
        inQuote = '';
        flagHeader = false(1, numel(openBrackets));   % (for each open bracket: the inputs of an anonymous function, @( )
        headerEndsAt = 0;                             % (the column where such a bracket closed)
        ithChar = 1;
        while ithChar <= numChars
            thisChar = line(ithChar);
            if isempty(inQuote)
                if thisChar == '%'
                    cutAt = ithChar;
                    break;
                elseif thisChar == '.' && ithChar + 2 <= numChars && strcmp(line(ithChar:ithChar+2), '...')
                    cutAt = ithChar;
                    flagContinues = true;
                    break;
                elseif thisChar == '"'
                    inQuote = thisChar;
                elseif thisChar == ''''
                    % (a text starts here, unless the quote is a transpose)
                    if fcn_INTERNAL_isTextStart(line, code, ithChar, openBrackets, headerEndsAt)
                        inQuote = thisChar;
                    end
                elseif thisChar == '(' || thisChar == '[' || thisChar == '{'
                    openBrackets(end+1) = thisChar; %#ok<AGROW>
                    flagHeader(end+1) = thisChar == '(' && ~isempty(regexp(line(1:ithChar-1), '@\s*$', 'once')); %#ok<AGROW>
                elseif (thisChar == ')' || thisChar == ']' || thisChar == '}') && ~isempty(openBrackets)
                    if flagHeader(end)
                        headerEndsAt = ithChar;
                    end
                    openBrackets(end) = [];
                    flagHeader(end) = [];
                end
            elseif thisChar == inQuote
                if ithChar < numChars && line(ithChar+1) == inQuote
                    % (a doubled quote is a quote inside the text)
                    code(ithChar:ithChar+1) = '  ';
                    ithChar = ithChar + 1;
                else
                    inQuote = '';
                end
            else
                code(ithChar) = ' ';
            end
            ithChar = ithChar + 1;
        end
    end
    keptLines{ithLine} = line(1:cutAt-1);
    codeLines{ithLine} = code(1:cutAt-1);
    % What this line leaves open for the next one: after continuation
    % dots, every open bracket; with no dots, only a list ([ ] or { },
    % where a new line is a new row), never a call's bracket. A line with
    % no code (a comment inside a list) changes nothing.
    if ~isempty(strtrim(codeLines{ithLine}))
        if flagContinues || (~isempty(openBrackets) && ~any(openBrackets == '('))
            carriedBrackets = openBrackets;
        else
            carriedBrackets = '';
        end
    end
end
end % Ends fcn_INTERNAL_readCode

%% fcn_INTERNAL_findWords
function [lineNumbers, words] = fcn_INTERNAL_findWords(codeLines, pattern, skipWords)
% The lines where the pattern (one token) is found, and for each line the
% words found, joined by commas. Words in skipWords do not count.
if nargin < 3
    skipWords = {};
end
found = regexp(codeLines, pattern, 'tokens');
candidates = find(~cellfun(@isempty, found));
lineNumbers = zeros(0, 1);
words = cell(0, 1);
for ithCandidate = 1:numel(candidates)
    theseWords = cellfun(@(token) token{1}, found{candidates(ithCandidate)}, 'UniformOutput', false);
    theseWords = setdiff(unique(theseWords, 'stable'), skipWords, 'stable');
    if ~isempty(theseWords)
        lineNumbers(end+1, 1) = candidates(ithCandidate); %#ok<AGROW>
        words{end+1, 1} = strjoin(theseWords, ', '); %#ok<AGROW>
    end
end
end % Ends fcn_INTERNAL_findWords

%% fcn_INTERNAL_findCalls
function calls = fcn_INTERNAL_findCalls(codeLines, keptLines, words)
% Every call of one of the words: as name(...) (Kind 'call', with the
% text between its brackets as written, over several lines if need be),
% in command form, "name file" at the start of a statement (Kind
% 'command'), or as a handle, @name (Kind 'handle').
calls = struct('Line', {}, 'Name', {}, 'Kind', {}, 'Inputs', {});
calls = reshape(calls, 0, 1);
alternatives = strjoin(words, '|');
candidates = find(~cellfun(@isempty, regexp(codeLines, ['(?<![A-Za-z0-9_])(' alternatives ')(?![A-Za-z0-9_])'], 'once')));
callPattern = ['(?<![A-Za-z0-9_\.@])(' alternatives ')\s*\('];
commandPattern = ['(?:^|[;,])\s*(' alternatives ')[ \t]+(?![=\(\+\*/<>~&\|\.,;:\)\]\}])\S'];
handlePattern = ['@\s*(' alternatives ')(?![A-Za-z0-9_\.])'];
for ithCandidate = 1:numel(candidates)
    ithLine = candidates(ithCandidate);
    code = codeLines{ithLine};
    [names, bracketColumns] = regexp(code, callPattern, 'tokens', 'end');
    for ithName = 1:numel(names)
        calls(end+1, 1) = struct('Line', ithLine, 'Name', names{ithName}{1}, 'Kind', 'call', ...
            'Inputs', fcn_INTERNAL_callInputs(codeLines, keptLines, ithLine, bracketColumns(ithName))); %#ok<AGROW>
    end
    names = regexp(code, commandPattern, 'tokens');
    for ithName = 1:numel(names)
        calls(end+1, 1) = struct('Line', ithLine, 'Name', names{ithName}{1}, 'Kind', 'command', 'Inputs', ''); %#ok<AGROW>
    end
    names = regexp(code, handlePattern, 'tokens');
    for ithName = 1:numel(names)
        calls(end+1, 1) = struct('Line', ithLine, 'Name', names{ithName}{1}, 'Kind', 'handle', 'Inputs', ''); %#ok<AGROW>
    end
end
end % Ends fcn_INTERNAL_findCalls

%% fcn_INTERNAL_callInputs
function inputText = fcn_INTERNAL_callInputs(codeLines, keptLines, ithLine, bracketColumn)
% The text between a call's opening bracket (at bracketColumn of line
% ithLine) and its closing bracket, with the text in quotes as written.
% Brackets are counted in codeLines, where a bracket in quotes is a space.
inputText = '';
depth = 0;
lastLine = min(numel(codeLines), ithLine + 60);
for ithRead = ithLine:lastLine
    code = codeLines{ithRead};
    kept = keptLines{ithRead};
    firstColumn = 1;
    if ithRead == ithLine
        firstColumn = bracketColumn;
    end
    for ithChar = firstColumn:numel(code)
        thisChar = code(ithChar);
        if thisChar == '(' || thisChar == '[' || thisChar == '{'
            depth = depth + 1;
            if depth == 1
                continue;   % (the call's own opening bracket)
            end
        elseif thisChar == ')' || thisChar == ']' || thisChar == '}'
            depth = depth - 1;
            if depth == 0
                return;
            end
        end
        inputText(end+1) = kept(ithChar); %#ok<AGROW>
    end
    inputText(end+1) = ' '; %#ok<AGROW>
end
end % Ends fcn_INTERNAL_callInputs

%% fcn_INTERNAL_inputsName
function flagNames = fcn_INTERNAL_inputsName(calls, keptLines, pattern)
% True for each call whose inputs hold the pattern, in any case: the text
% between its brackets, or for the command form the whole line. A handle
% has no inputs to read.
flagNames = false(size(calls));
for ithCall = 1:numel(calls)
    switch calls(ithCall).Kind
        case 'call'
            inputText = calls(ithCall).Inputs;
        case 'command'
            inputText = keptLines{calls(ithCall).Line};
        otherwise
            inputText = '';
    end
    flagNames(ithCall) = ~isempty(regexpi(inputText, pattern, 'once'));
end
end % Ends fcn_INTERNAL_inputsName

%% fcn_INTERNAL_isTextStart
function flagText = fcn_INTERNAL_isTextStart(line, code, ithChar, openBrackets, headerEndsAt)
% True if the single quote at ithChar starts a text, false if it is a
% transpose. code: the line with the text in quotes found so far turned
% to spaces. openBrackets: the brackets open at this place, those left
% open by the lines above included. headerEndsAt: the column where the
% inputs of an anonymous function, @( ), closed (0 for none).
%   x'  a(1)'  [1 2]'  s.f'  "abc"'  x''     a transpose (no space before)
%   = 'a'  , 'a'  ( 'a'                       a text
%   [x 'a']  {x(1) 'a'}                       a text (the next element of
%                                             a list, on any of its lines)
%   @(q) 'a'                                  a text (what the function gives)
%   disp 'a'   case 'a'   warning off 'a'     a text (the command form:
%                                             only words since the
%                                             statement began)
%   y = x ';   f(x ')   x(end ')              a transpose after a space
flagText = true;
if ithChar == 1
    return;
end
previous = line(ithChar-1);
if ~(previous == ' ' || previous == char(9))
    flagText = ithChar - 1 == headerEndsAt || isempty(regexp(previous, '[A-Za-z0-9_\)\]\}\.''"]', 'once'));
    return;
end
% A space before the quote: look at what stands before the space
before = regexprep(code(1:ithChar-1), '\s+$', '');
if isempty(before) || isempty(regexp(before(end), '[A-Za-z0-9_\)\]\}]', 'once'))
    return;   % (the start of the line, or after an operator, a comma, an opening bracket)
end
if numel(before) == headerEndsAt
    return;   % (after the inputs of an anonymous function)
end
if ~isempty(openBrackets)
    % (in a list, the next element; in a call's or an index's brackets,
    % a transpose: two inputs are never parted by a space alone)
    flagText = openBrackets(end) == '[' || openBrackets(end) == '{';
    return;
end
% (outside every bracket: the command form of a call when only words
% stand between the start of the statement and the quote, as in
% disp 'text'; anywhere else, as after y = x, a transpose)
statement = regexp(before, '[^;,]*$', 'match', 'once');
flagText = ~isempty(regexp(statement, '^\s*[A-Za-z_][A-Za-z0-9_]*(\s+[A-Za-z0-9_\.:\-]+)*$', 'once'));
end % Ends fcn_INTERNAL_isTextStart

%% fcn_INTERNAL_isObjectDelete
function flagObject = fcn_INTERNAL_isObjectDelete(calls)
% True for a delete that is not known to be given a file: windows delete
% graphics objects and timers. A delete counts as a file's when it is in
% command form (delete name.mat), when its first input is a name in
% quotes, or when its inputs name a file, a folder or a path.
flagObject = false(size(calls));
for ithCall = 1:numel(calls)
    if ~strcmp(calls(ithCall).Name, 'delete')
        continue;
    end
    switch calls(ithCall).Kind
        case 'command'
            flagObject(ithCall) = false;
        case 'handle'
            flagObject(ithCall) = true;
        otherwise
            inputText = strtrim(calls(ithCall).Inputs);
            flagFile = ~isempty(regexp(inputText, '^[''"]', 'once')) || ~isempty(regexpi(inputText, 'file|folder|path', 'once'));
            flagObject(ithCall) = ~flagFile;
    end
end
end % Ends fcn_INTERNAL_isObjectDelete

%% fcn_INTERNAL_isReadOpen
function flagRead = fcn_INTERNAL_isReadOpen(calls)
% True for an fopen that only reads: one input (MATLAB then opens for
% reading), or a permission in quotes that is 'r', 'rt' or 'rb'. Any
% other fopen counts as a write.
flagRead = false(size(calls));
for ithCall = 1:numel(calls)
    if ~strcmp(calls(ithCall).Name, 'fopen') || ~strcmp(calls(ithCall).Kind, 'call')
        continue;
    end
    inputText = calls(ithCall).Inputs;
    % (count the commas outside brackets and outside quotes)
    depth = 0;
    inQuote = '';
    numCommas = 0;
    for ithChar = 1:numel(inputText)
        thisChar = inputText(ithChar);
        if ~isempty(inQuote)
            if thisChar == inQuote
                inQuote = '';
            end
        elseif thisChar == '''' || thisChar == '"'
            inQuote = thisChar;
        elseif thisChar == '(' || thisChar == '[' || thisChar == '{'
            depth = depth + 1;
        elseif thisChar == ')' || thisChar == ']' || thisChar == '}'
            depth = depth - 1;
        elseif thisChar == ',' && depth == 0
            numCommas = numCommas + 1;
        end
    end
    flagRead(ithCall) = numCommas == 0 || ~isempty(regexp(inputText, ',\s*[''"]r[tb]?[''"]', 'once'));
end
end % Ends fcn_INTERNAL_isReadOpen

%% fcn_INTERNAL_addCallRows
function rows = fcn_INTERNAL_addCallRows(rows, fileName, constraint, message, calls)
% One finding per line that holds one or more of the calls
if isempty(calls)
    return;
end
lineNumbers = unique([calls.Line]);
for ithLine = 1:numel(lineNumbers)
    onLine = calls([calls.Line] == lineNumbers(ithLine));
    rows(end+1, :) = {fileName, lineNumbers(ithLine), constraint, sprintf('%s: %s', message, strjoin(unique({onLine.Name}, 'stable'), ', '))}; %#ok<AGROW>
end
end % Ends fcn_INTERNAL_addCallRows
