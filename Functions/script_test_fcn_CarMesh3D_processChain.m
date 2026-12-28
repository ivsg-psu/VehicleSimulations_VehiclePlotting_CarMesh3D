% script_test_fcn_CarMesh3D_processChain.m
% Tests the chain of the process state on ONE REAL FOLDER:
% fcn_CarMesh3D_processGather (depth 'full'), then
% fcn_CarMesh3D_processClassify, fcn_CarMesh3D_processDecide and
% fcn_CarMesh3D_processAllowed, on a demo copy of 2009_Honda_Fit_Sport in
% a new folder under tempdir (never a real vehicle's folder). Nothing is
% written in the copy.
%
% The three functions have their own test scripts, which run on MADE-UP
% facts. This script is what ties those made-up facts to gather's real
% ones: it checks that the real facts go through the chain without an
% error, and that the field names of the real facts are the field names
% of the made-up nominal facts AT EVERY LEVEL of nesting. If gather gains,
% loses or renames a field, this test says which, and the made-up facts
% of the four scripts are corrected to match (the helper
% fcn_INTERNAL_nominalFacts is the same in all four).
%
% A full gather takes about 15 seconds. The temporary folder is left where
% it is: nothing is deleted by code. Its path is printed.

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processChain
%   % * First write (drafted with Claude): the reviewer's fifth assertion
%   %   % of the process design's section 11.9 (2026-12-27)
%   % * The made-up facts gain Stage1Cache, as gather's now have it
%   %   % (drafted with Claude; provisional, open question Q180)

% TO-DO:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processChain
%   % * The same chain on a working copy with its library folder given,
%   %   % once the actions of plan step P4 can make one with a start record

%% Set up the workspace
close all;

% For automatic testing only: a demo copy of the Fit in a new folder under
% tempdir, and what must be the same at the end
vehicleID = '2009_Honda_Fit_Sport';
numFiguresBefore = numel(findall(groot, 'Type', 'figure'));
numTimersBefore = numel(timerfindall);
testRoot = [tempname '_CarMesh3D_processChain'];
mkdir(testRoot);
fprintf(1, 'The test folder is: %s (it is left there: nothing is deleted by code)\n', testRoot);
demoFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=testRoot, FigNum=-1);
demoFolder = demoFiles.Folder;
% (the copy is inside the test folder, and is not the vehicle's own folder)
assert(startsWith(lower(demoFolder), lower(char(java.io.File(testRoot).getCanonicalPath()))) && ~strcmpi(demoFolder, demoFiles.SourceFolder));
listingBefore = fcn_INTERNAL_listing(testRoot);
assert(numel(listingBefore) > 5);

%% DEMO case: one real folder, from its facts to "may the mesh be built?"
figNum = 10001;
titleString = sprintf('DEMO case: one real folder, from its facts to "may the mesh be built?"');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
fprintf(1,'Gathering the facts of the copy at depth ''full'' (about 15 s)...\n');

% tables: the steps, transitions and repairs of the process; the three
% functions below are handed them, and fetch nothing themselves
tables = fcn_CarMesh3D_processSteps;

% demoFolder: the vehicle's folder (here a copy)
% Depth: 'full', so that the meshes are loaded and the checks run; decide
% and classify refuse facts of depth 'quick'
facts = fcn_CarMesh3D_processGather(demoFolder, Depth='full');

% The class of the folder and what was found; the state; and one question
[folderClass, findings] = fcn_CarMesh3D_processClassify(facts, Tables=tables);
state = fcn_CarMesh3D_processDecide(facts, folderClass, findings, Tables=tables);
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(state, 'build', Tables=tables);

% Check variable types and sizes
assert(isstruct(facts) && isscalar(facts) && strcmp(facts.Depth, 'full') && strcmp(facts.ID, vehicleID));
assert(ischar(folderClass) && isstruct(findings) && size(findings, 1) <= 1);
assert(isstruct(state) && isscalar(state) && isequal(size(state.Steps), [1 7]) && isequal(size(state.Gates), [1 6]));
assert(islogical(flagAllowed) && isscalar(flagAllowed) && ischar(reason) && ~isempty(reason));

% Check variable values: one of the three classes; every word one of the
% design file's (or empty); the state says which tables it was made with
assert(any(strcmp(folderClass, tables.Words.Classes)) && strcmp(state.Class, folderClass) && strcmp(state.TablesVersion, tables.Version));
assert(all(ismember({state.Steps.State}, [{''}, tables.Words.StepStates])) && all(ismember({state.Gates.State}, [{''}, tables.Words.GateStates])));
assert(~isempty(state.Next) && ischar(state.Kind) && strcmp(state.Kind, facts.Kind));
fprintf(1, 'The copy is classed %s (kind %s); %d of 6 checks passed; %s\n', folderClass, state.Kind, state.NumPassed, state.Next);
fprintf(1, 'build: allowed %d. %s\n', flagAllowed, reason);

% Nothing is plotted
assert(isempty(findobj('Number',figNum)));

%% TEST case: the real facts have the field names of the made-up facts, at every level
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: the shape of the real facts and of the made-up ones\n', figNum);
madeUp = fcn_INTERNAL_nominalFacts();
[onlyReal, onlyMadeUp, numCompared, notCompared] = fcn_INTERNAL_compareNames(facts, madeUp, 'facts');
fprintf(1, '%d structures compared; not compared (a structure on one side only): %s\n', numCompared, strjoin(notCompared, ', '));
assert(isempty(onlyReal) && isempty(onlyMadeUp), 'Fields only in gather''s facts: %s. Fields only in the made-up facts: %s.', ...
    strjoin(onlyReal, ', '), strjoin(onlyMadeUp, ', '));
assert(numCompared >= 25);
% (the comparison does see a difference when there is one: at the top, deep down, and inside a structure array)
changed = madeUp; changed.SomethingNew = 1;
[onlyReal, onlyMadeUp] = fcn_INTERNAL_compareNames(facts, changed, 'facts');
assert(isempty(onlyReal) && isequal(onlyMadeUp, {'facts.SomethingNew'}));
changed = madeUp; changed.Files.MeshForms.Stage1 = rmfield(changed.Files.MeshForms.Stage1, 'Base');
[onlyReal, onlyMadeUp] = fcn_INTERNAL_compareNames(facts, changed, 'facts');
assert(isequal(onlyReal, {'facts.Files.MeshForms.Stage1.Base'}) && isempty(onlyMadeUp));
changed = madeUp; changed.Gate = rmfield(changed.Gate, 'Problem');
[onlyReal, onlyMadeUp] = fcn_INTERNAL_compareNames(facts, changed, 'facts');
assert(isequal(onlyReal, {'facts.Gate.Problem'}) && isempty(onlyMadeUp));
% (and the made-up facts go through the same chain)
[madeUpClass, madeUpFindings] = fcn_CarMesh3D_processClassify(madeUp, Tables=tables);
madeUpState = fcn_CarMesh3D_processDecide(madeUp, madeUpClass, madeUpFindings, Tables=tables);
assert(strcmp(madeUpClass, 'nominal') && isequal(fieldnames(madeUpState), fieldnames(state)));
assert(isequal(sort(fieldnames(madeUpState.Flags)), sort(fieldnames(state.Flags))));
assert(isempty(findobj('Number',figNum)));

%% TEST case: every action can be asked of the real state, and every fact the rules read is there
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: every action on the real state\n', figNum);
allRows = tables.Transitions;
allKeys = unique([allRows(strcmp({allRows.Table}, 'transition')).ActionKeys], 'stable');
allowedKeys = cell(1, 0);
for ithKey = 1:numel(allKeys)
    for oneTarget = {[], 1, 2, 'ON01'}
        for oneMode = {'', 'markCovers', 'nameLamps'}
            [flagAllowed, reason] = fcn_CarMesh3D_processAllowed(state, allKeys{ithKey}, Tables=tables, Target=oneTarget{1}, Mode=oneMode{1});
            assert(islogical(flagAllowed) && ~isempty(reason));
            if flagAllowed
                allowedKeys{end+1} = allKeys{ithKey}; %#ok<SAGROW>
            end
        end
    end
end
fprintf(1, 'Allowed in this state: %s\n', strjoin(unique(allowedKeys), ', '));
% (the facts are not of the kind classify calls an error for their form:
% every field and twin the rules read is in gather's real facts)
assert(~any(strcmp({findings.Code}, 'ERR00')), 'The real facts are classed ERR00: %s', strjoin({findings(strcmp({findings.Code}, 'ERR00')).Evidence}, ' | '));
% (a demo copy under tempdir is neither the library's folder nor a working
% copy: its kind is 'other', and a folder of that kind allows nothing: RL33)
if strcmp(state.Kind, 'other')
    assert(isempty(allowedKeys), 'A folder of kind other allows: %s', strjoin(unique(allowedKeys), ', '));
end
% (the same facts give the same class and state again: nothing is kept between calls)
[classAgain, findingsAgain] = fcn_CarMesh3D_processClassify(facts, Tables=tables);
assert(isequal(classAgain, folderClass) && isequal(findingsAgain, findings));
assert(isequal(fcn_CarMesh3D_processDecide(facts, classAgain, findingsAgain, Tables=tables), state));
assert(isempty(findobj('Number',figNum)));

%% TEST case: nothing was written in the copy, and nothing is left open
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: the copy is as it was\n', figNum);
listingAfter = fcn_INTERNAL_listing(testRoot);
assert(isequal(listingAfter, listingBefore), 'The files of the test folder changed during the test.');
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore && numel(timerfindall) == numTimersBefore);
assert(isempty(findobj('Number',figNum)));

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
[fastClass, fastFindings] = fcn_CarMesh3D_processClassify(facts, Tables=tables, FigNum=[]);
fastState = fcn_CarMesh3D_processDecide(facts, fastClass, fastFindings, Tables=tables, FigNum=[]);
assert(isequal(fastClass, folderClass) && isequal(fastState, state));
assert(isempty(findobj('Number',figNum)));

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
[fastClass, fastFindings] = fcn_CarMesh3D_processClassify(facts, Tables=tables, FigNum=-1);
fastState = fcn_CarMesh3D_processDecide(facts, fastClass, fastFindings, Tables=tables, FigNum=-1);
assert(isequal(fastClass, folderClass) && isequal(fastState, state));
assert(isempty(findobj('Number',figNum)));

%% BUG cases
% (none)

%% Fail conditions
if 1==0
    %% Facts gathered at depth 'quick' are refused by classify and decide
    quickFacts = fcn_CarMesh3D_processGather(demoFolder);
    fcn_CarMesh3D_processClassify(quickFacts, Tables=fcn_CarMesh3D_processSteps);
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

%% fcn_INTERNAL_compareNames
function [onlyFirst, onlySecond, numCompared, notCompared] = fcn_INTERNAL_compareNames(first, second, name)
% Compares the field names of two structures at every level of nesting.
% onlyFirst, onlySecond: the full names (facts.Files.Exists.Mesh) of the
% fields that one side has and the other has not. A field that is a
% structure on both sides is compared in turn (a structure array by its
% first entry); one that is a structure on one side only (a record that
% is [] when there is none) cannot be, and is listed in notCompared.
onlyFirst = cell(1, 0);
onlySecond = cell(1, 0);
notCompared = cell(1, 0);
numCompared = 1;
namesFirst = fieldnames(first);
namesSecond = fieldnames(second);
onlyFirst = [onlyFirst, strcat([name '.'], reshape(setdiff(namesFirst, namesSecond), 1, []))];
onlySecond = [onlySecond, strcat([name '.'], reshape(setdiff(namesSecond, namesFirst), 1, []))];
common = reshape(intersect(namesFirst, namesSecond), 1, []);
for ithName = 1:numel(common)
    thisName = common{ithName};
    if isempty(first) || isempty(second)
        continue;
    end
    valueFirst = first(1).(thisName);
    valueSecond = second(1).(thisName);
    fullName = [name '.' thisName];
    if isstruct(valueFirst) && isstruct(valueSecond)
        [deeperFirst, deeperSecond, deeperCount, deeperNot] = fcn_INTERNAL_compareNames(valueFirst, valueSecond, fullName);
        onlyFirst = [onlyFirst, deeperFirst]; %#ok<AGROW>
        onlySecond = [onlySecond, deeperSecond]; %#ok<AGROW>
        notCompared = [notCompared, deeperNot]; %#ok<AGROW>
        numCompared = numCompared + deeperCount;
    elseif isstruct(valueFirst) || isstruct(valueSecond)
        notCompared{end+1} = fullName; %#ok<AGROW>
    end
end
end % Ends fcn_INTERNAL_compareNames

%% fcn_INTERNAL_listing
function listing = fcn_INTERNAL_listing(folder)
% Every file under a folder with its size and its time of last change, as
% lines of text in a fixed order: the same lines before and after mean
% that nothing in it was written, added or removed
entries = dir(fullfile(folder, '**', '*'));
entries = entries(~[entries.isdir]);
listing = sort(arrayfun(@(oneEntry) sprintf('%s|%d|%.6f', fullfile(oneEntry.folder, oneEntry.name), oneEntry.bytes, oneEntry.datenum), ...
    entries, 'UniformOutput', false));
end % Ends fcn_INTERNAL_listing

%% fcn_INTERNAL_syncFacts
function facts = fcn_INTERNAL_syncFacts(facts)
% Works out again the facts that gather derives from other facts, as the
% header of fcn_CarMesh3D_processGather says each is derived, so that a
% test can change one plain fact and keep the made-up facts in step:
% Lamps.FlagEveryLampHasKind, and facts.Flags with its twins ...Known.
% (A test of a flag that is "not known" sets the flag after this.)
lamps = facts.Lamps;
facts.Lamps.FlagEveryLampHasKind = isequal(lamps.FlagCountsKnown, true) && lamps.NumLampFaces > 0 && lamps.NumWithoutKind == 0;
flagWorking = strcmp(facts.Kind, 'working');
flagLibrary = strcmp(facts.Kind, 'library');
flagSetAside = strcmp(facts.Kind, 'setAside');
flags = struct();
flags.inLibrary = flagLibrary;
flags.inLibraryKnown = true;
flags.isWorkingCopy = flagWorking;
flags.isWorkingCopyKnown = true;
flags.noWorkingCopy = flagLibrary && facts.WorkingCopy.FlagKnown && ~facts.WorkingCopy.FlagExists;
flags.noWorkingCopyKnown = ~flagSetAside && (facts.WorkingCopy.FlagKnown || flagWorking);
flags.workingCopyWithChanges = flagWorking && facts.Commit.FlagChangedFilesKnown && ~isempty(facts.Commit.ChangedFiles);
flags.workingCopyWithChangesKnown = ~flagSetAside && (facts.Commit.FlagChangedFilesKnown || ~flagWorking);
flags.meshExists = facts.Files.Exists.Mesh && facts.Files.Readable.Mesh;
flags.meshExistsKnown = ~flagSetAside;
flags.noMesh = ~facts.Files.Exists.Mesh;
flags.noMeshKnown = ~flagSetAside;
flagCompared = ~flagSetAside && ~isempty(facts.RestedOn.Start) && facts.Library.FlagGiven && facts.Commit.FlagLibraryChangedKnown;
flags.libraryUnchanged = flagCompared && ~facts.Commit.FlagLibraryChanged;
flags.libraryUnchangedKnown = flagCompared;
flags.importInputsExist = facts.Files.Exists.Script && facts.Files.Exists.Parameters;
flags.importInputsExistKnown = ~flagSetAside;
facts.Flags = flags;
end % Ends fcn_INTERNAL_syncFacts

%% fcn_INTERNAL_nominalFacts
function facts = fcn_INTERNAL_nominalFacts()
% Made-up facts of a healthy working copy with every step done and every
% gate answered Yes, in the form fcn_CarMesh3D_processGather returns them
% at depth 'full' (its header lists the fields). Every fact is known.
% Nothing here is read from a file: the fingerprints are short made-up
% words. (The same helper is in the test scripts of classify, decide and
% allowed, and here: a test script cannot share a local function.)
fileNames = {'Script', 'Parameters', 'RawMesh', 'LabelEdits', 'FaceFlips', 'LampFunctions', 'LampSources', ...
    'Mesh', 'Levels', 'Outline', 'Journal', 'Answers', 'BuildRecord', 'Stage1'};
facts = struct();
facts.Kind = 'working';
facts.KindFrom = 'made up for a test';
facts.ID = '2026_Test_Made_Up';
facts.Folder = 'C:\made\up\Working\2026_Test_Made_Up';
facts.SetAsideTime = '';
facts.Depth = 'full';
facts.FlagSteady = true;
for ithFile = 1:numel(fileNames)
    facts.Files.Exists.(fileNames{ithFile}) = true;
    facts.Files.Readable.(fileNames{ithFile}) = true;
    facts.Files.Checked.(fileNames{ithFile}) = 'variables';
end
facts.Files.MeshForms.Raw = struct('FlagAsked', true, 'FlagMesh', true, 'Base', 'raw', 'FlagFallback', false, 'Reason', '');
facts.Files.MeshForms.Stage1 = struct('FlagAsked', true, 'FlagMesh', true, 'Base', 'stage1', 'FlagFallback', false, 'Reason', '');
facts.Files.MeshForms.Built = struct('FlagAsked', true, 'FlagMesh', true, 'Base', 'built', 'FlagFallback', false, 'Reason', '');
facts.Files.MeshForms.Labeled = struct('FlagAsked', true, 'FlagMesh', true, 'Base', 'stage1', 'FlagFallback', false, 'Reason', '');
facts.Files.MeshForms.Display = struct('FlagAsked', true, 'FlagMesh', true, 'Base', 'built', 'FlagFallback', false, 'Reason', '');
formNames = fieldnames(facts.Files.MeshForms);
for ithForm = 1:numel(formNames)
    facts.Files.MeshForms.(formNames{ithForm}).BuildRecord = '';
end
facts.Files.MeshForms.Display.BuildRecord = 'labelsSame';
% (the stage-1 cache was made from what the folder holds now; not part of the state. Provisional, Q180)
facts.Stage1Cache = struct('FlagKnown', true, 'FlagInputsDiffer', false, 'InputsThatDiffer', {cell(1, 0)});
facts.Fingerprints = struct('Labels', 'L1', 'Flips', 'F1', 'Script', 'S1', 'Parameters', 'P1', 'RawMesh', 'R1', 'Mesh', 'M1');
facts.FingerprintsUnreadable = cell(1, 0);
facts.FlagFingerprintsKnown = true;
facts.BuildRecord = struct('Labels', 'L1', 'Flips', 'F1', 'Script', 'S1', 'Parameters', 'P1', 'RawMesh', 'R1');
facts.BuildRecordExists = true;
facts.FlagBuildRecordKnown = true;
facts.ScriptReplaysFlips = true;
facts.ScriptFromBodyStyle = false;
facts.FlagScriptFactsKnown = true;
facts.Script = struct('FlagRead', true, 'FlagHoldsFlipCall', true, 'FlagFromBodyStyle', false, 'FlagFromBodyStyleKnown', true, 'Fingerprint', 'S1');
facts.RawMeshNote = '';
facts.RawMeshExpectedKnown = true;
facts.LabelEdits = struct('Exists', true, 'Readable', true, 'FlagKnown', true, 'NumEdits', 3, 'NumEmptyFilter', 0);
facts.LabelFingerprintsKnown = true;
facts.LabelFingerprints = struct('Covers', 'C1', 'Names', 'N1');
facts.FaceFlips = struct('Exists', true, 'Readable', true, 'FlagNumSavedKnown', true, 'NumSaved', 5, 'NumMissing', 0, ...
    'CoversFingerprint', 'C1', 'FlagRecordIsCurrent', true, 'FlagRecordIsCurrentKnown', true);
facts.RestedOn = struct('Flips', struct('Kind', 'flips', 'Fingerprints', struct('Covers', 'C1', 'Flips', 'F1'), 'When', '2026-12-27 09:00:00', 'Who', 'TESTER'), ...
    'Start', struct('Kind', 'start', 'Fingerprints', struct('Labels', 'L0', 'Flips', 'F0', 'Folder', 'FF1'), 'When', '2026-12-27 08:00:00', 'Who', 'TESTER'), ...
    'FlipsExists', true, 'FlipsReadable', true, 'StartExists', true, 'StartReadable', true, 'FlagFlipsKnown', true, 'FlagStartKnown', true);
facts.Answers = struct('Exists', true, 'Readable', true, 'FlagKnown', true);
facts.Gate = struct('Key', {'lampsAndGlass', 'faceDirections'}, 'Ran', true, 'Pass', true, ...
    'CheckText', {'Lamps and glass are told apart', '1.9% of the told faces point in'}, 'Fingerprint', {'G1', 'G2'}, ...
    'Answer', 'Yes', 'AnswerFingerprint', {'G1', 'G2'}, 'Who', 'TESTER', 'When', '2026-12-27 10:00', 'FlagSkipped', false, 'Problem', '', 'Note', '');
facts.Lamps = struct('FlagCountsKnown', true, 'NumLampFaces', 40, 'NumWithoutKind', 0, 'FlagEveryLampHasKind', true, 'CountsMeshForm', 'built', ...
    'FlagUnitsKnown', true, 'UnitsFromLabels', {{'headlampLeft', 'headlampRight'}}, 'UnitsInFile', {{'headlampLeft', 'headlampRight'}});
facts.Review = struct('FlagApproved', true, 'NumReviewAnswered', 6, 'FlagAnswersMatch', true, 'FlagAnswersMatchKnown', true, ...
    'NotKnownChecks', {cell(1, 0)}, 'MeshForm', 'display', 'FlagSkipped', false, 'FlagRestedOnMatches', true, 'FlagRestedOnKnown', true);
facts.Review.QuestionFingerprints = struct('Assessment', cell(1, 0), 'Key', cell(1, 0), 'FlagKnown', cell(1, 0), ...
    'Fingerprint', cell(1, 0), 'Reason', cell(1, 0));
facts.AnswerKeys = {'brakeLights', 'faceDirections', 'headlights', 'labels', 'lampsAndGlass', 'normals', 'overall', 'patchyLabels'};
facts.Commit = struct('ChangedFiles', {{'labelEdits_2026_Test_Made_Up.mat'}}, 'FlagChangedFilesKnown', true, 'OnlyInLibrary', {cell(1, 0)}, ...
    'Unreadable', {cell(1, 0)}, 'FlagLibraryChanged', false, 'FlagLibraryChangedKnown', true);
noChange = struct('Labels', false, 'Flips', false, 'Script', false, 'Parameters', false, 'RawMesh', false, 'Mesh', false);
allCompared = struct('Labels', true, 'Flips', true, 'Script', true, 'Parameters', true, 'RawMesh', true, 'Mesh', true);
facts.Library = struct('FlagGiven', true, 'FlagSameAsFolder', false, 'Folder', 'C:\made\up\Data\2026_Test_Made_Up', ...
    'Fingerprints', struct('Labels', 'L0', 'Flips', 'F0', 'Script', 'S1', 'Parameters', 'P1', 'RawMesh', 'R1', 'Mesh', 'M0'), ...
    'DiffersFromFolder', noChange, 'FlagKnown', true, 'ComparedWithStart', allCompared, 'ChangedSinceStart', noChange, 'NotInStart', {cell(1, 0)}, ...
    'FingerprintsUnreadable', {cell(1, 0)}, 'FolderFingerprintAtStart', 'FF1', 'FolderFingerprint', 'FF1', 'FlagFolderFingerprintKnown', true);
facts.WorkingCopy = struct('FlagGiven', false, 'Folder', '', 'FlagKnown', false, 'FlagExists', false, 'FlagParentExists', false);
facts.NotKnown = cell(0, 2);
facts = fcn_INTERNAL_syncFacts(facts);
end % Ends fcn_INTERNAL_nominalFacts
