% script_test_fcn_CarMesh3D_processGather.m
% Tests fcn_CarMesh3D_processGather
% The function that gathers the facts about a vehicle's folder, from which
% the process state is worked out (layer 3 of the process design). The
% tests show: every field of the facts is always there, with its class;
% the same folder gives the same facts again; nothing is written; each
% fact follows its own file and no other; and the journal's content is in
% no fact. Everything is done on demo copies of the Fit in a new folder
% under tempdir, never on a real vehicle's folder; the folder is left
% there and its path is printed.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processGather
%   % * First write (drafted with Claude)
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processGather
%   % * Ruling RL78 (drafted with Claude): the fact
%   %   % Review.QuestionFingerprints: its shape in every gathering; no
%   %   % entry at depth 'quick' and for a damaged folder; at depth 'full'
%   %   % layer 2's fingerprints, or none known on a stand-in mesh
%   % * Ruling RL87, for decision D027 (drafted with Claude): gate 2's
%   %   % fingerprint is of the assessment's fingerprint and the covers';
%   %   % it follows a change of the covers alone (case 20016); it is not
%   %   % given when the covers are not known (case 20017)
%   % * Ruling RL89 (drafted with Claude): the flips file's fingerprint
%   %   % is its third part; the same flips in another order move it
%   %   % though they turn the same faces, and the same flips saved again
%   %   % do not (case 20017)
%   % * The fact Stage1Cache (drafted with Claude; provisional, open
%   %   % question Q180): its shape, and a stage-1 cache made from other
%   %   % flips is used and named (case 20017)

% TO-DO:
%
% (none)

%% Set up the workspace
close all;

% For automatic testing only: two demo copies of the Fit in a new folder
% under tempdir (the second stands in for the library), and what must be
% the same at the end
vehicleID = '2009_Honda_Fit_Sport';
pathBefore = path;
cleanupPath = onCleanup(@() path(pathBefore));
numFiguresBefore = numel(findall(groot, 'Type', 'figure'));
numTimersBefore = numel(timerfindall);
testRoot = [tempname '_CarMesh3D_processGather'];
mkdir(testRoot);
fprintf(1, 'The test folders are under: %s\n', testRoot);
fprintf(1, 'Making two demo copies of the vehicle (a few seconds)...\n');
demoFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=testRoot, FigNum=-1);
demoFolder = demoFiles.Folder;
realFolder = demoFiles.SourceFolder;
libraryFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=fullfile(testRoot, 'library'), FigNum=-1);
libraryFolder = libraryFiles.Folder;
% (the copies are inside the test folder, and are not the vehicle's own folder)
canonicalRoot = lower(char(java.io.File(testRoot).getCanonicalPath()));
assert(startsWith(lower(demoFolder), canonicalRoot) && ~strcmpi(demoFolder, realFolder));
assert(startsWith(lower(libraryFolder), canonicalRoot) && ~strcmpi(libraryFolder, realFolder) && ~strcmpi(libraryFolder, demoFolder));
fprintf(1, 'Reading every file of the real vehicle''s folder, to show at the end that none changed (a few seconds)...\n');
realBefore = fcn_INTERNAL_snapshot(realFolder);
% (the tests start from a copy with no start record and no record of what
% the flips rested on. If the vehicle's folder has one, and so the copies,
% it is moved to a folder beside them, inside the test folder: nothing is
% deleted.)
asideFolder = fullfile(testRoot, 'movedAside');
mkdir(asideFolder);
for copyFolder = {demoFolder, libraryFolder}
    for shortName = {fullfile('checks', sprintf('flipsRestedOn_%s.mat', vehicleID)), sprintf('workingCopyStart_%s.mat', vehicleID)}
        if isfile(fullfile(copyFolder{1}, shortName{1}))
            [~, baseName] = fileparts(shortName{1});
            movefile(fullfile(copyFolder{1}, shortName{1}), fullfile(asideFolder, sprintf('%s_%d.mat', baseName, numel(dir(asideFolder)))));
        end
    end
end
% (the fields that depend on the depth: fcn_INTERNAL_quickPart at the end
% of this script takes them out)
% (which facts differ between two gatherings. The journal's two flags are
% left out: a first write makes the journal, if the copy had none.)
journalFlags = {'Files.Exists.Journal', 'Files.Readable.Journal'};
diffOf = @(first, second) reshape(setdiff(fcn_INTERNAL_diffFields(first, second, ''), journalFlags), 1, []);
canonical = @(name) lower(char(java.io.File(name).getCanonicalPath()));
anyTrue = @(flags) any(cell2mat(struct2cell(flags)));

%% DEMO case: the facts of a vehicle's folder, quickly (no mesh is loaded)
figNum = 10001;
titleString = sprintf('DEMO case: the facts of a vehicle''s folder, quickly (no mesh is loaded)');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% folder: the vehicle's folder (here a demo copy of the Fit)
facts = fcn_CarMesh3D_processGather(demoFolder);

% Check variable types and sizes: every field, with its class
fcn_INTERNAL_checkShape(facts);

% Check variable values
assert(strcmp(facts.ID, vehicleID) && strcmp(canonical(facts.Folder), canonical(demoFolder)) && strcmp(facts.Depth, 'quick'));
assert(strcmp(facts.Kind, 'other') && isempty(facts.SetAsideTime));   % (a copy under tempdir, no library given)
% (the files, as layer 1 gives them: the same structures)
filesNow = fcn_CarMesh3D_recordFiles(demoFolder);
assert(isequal(facts.Files.Exists, filesNow.Exists) && isequal(facts.Files.Readable, filesNow.Readable) && isequal(facts.Files.Checked, filesNow.Checked));
assert(facts.Files.Exists.Mesh && facts.Files.Exists.Script && facts.Files.Exists.Stage1);
assert(isequal(facts.Fingerprints, fcn_CarMesh3D_recordFingerprints(demoFolder)));
assert(isequal(facts.BuildRecord, fcn_CarMesh3D_recordBuildInputs(demoFolder)));
[~, editsInfo] = fcn_CarMesh3D_recordLabelEdits(demoFolder);
[~, flipsInfo] = fcn_CarMesh3D_recordFaceFlips(demoFolder);
assert(facts.LabelEdits.NumEdits == editsInfo.NumEdits && facts.LabelEdits.NumEmptyFilter == editsInfo.NumEmptyFilter);
assert(facts.FaceFlips.NumSaved == flipsInfo.NumSaved);
% (no rested-on record: nothing the flips were saved against, no start)
assert(isempty(facts.RestedOn.Flips) && isempty(facts.RestedOn.Start));
assert(isempty(facts.FaceFlips.CoversFingerprint) && ~facts.FaceFlips.FlagRecordIsCurrent);
% (quick: both gate checks are skipped, and nothing that needs a mesh is given)
assert(all([facts.Gate.FlagSkipped]) && ~any([facts.Gate.Ran]));
assert(~facts.LabelFingerprintsKnown && isempty(facts.LabelFingerprints.Covers) && isempty(facts.LabelFingerprints.Names));
assert(isnan(facts.FaceFlips.NumMissing) && ~facts.Files.MeshForms.Labeled.FlagAsked);
% (quick: no review question's fingerprint is known: there is no entry, RL78)
assert(isstruct(facts.Review.QuestionFingerprints) && isequal(size(facts.Review.QuestionFingerprints), [1 0]));
% (the library was not given)
assert(~facts.Library.FlagGiven && ~facts.Library.FlagKnown && ~facts.Commit.FlagLibraryChangedKnown);
% (the raw mesh is not looked for anywhere else: CG28)
assert(isempty(facts.RawMeshNote));
% (the script's facts, as layer 1 gives them; flips are replayed only by
% a script that holds the call and is known not to build from a body style)
scriptFacts = fcn_CarMesh3D_recordScript(demoFolder);
assert(facts.Script.FlagRead && strcmp(facts.Script.Fingerprint, facts.Fingerprints.Script));
assert(facts.Script.FlagHoldsFlipCall == scriptFacts.FlagReplaysFlips && facts.Script.FlagFromBodyStyle == scriptFacts.FlagFromBodyStyle ...
    && facts.Script.FlagFromBodyStyleKnown == scriptFacts.FlagFromBodyStyleKnown);
assert(facts.FlagScriptFactsKnown == (scriptFacts.FlagReplaysFlipsKnown && scriptFacts.FlagFromBodyStyleKnown));
assert(facts.ScriptReplaysFlips == (scriptFacts.FlagReplaysFlips && scriptFacts.FlagFromBodyStyleKnown && ~scriptFacts.FlagFromBodyStyle));
fprintf(1, 'The script: holds the flip call %d; from a body style %d (known %d); replays flips %d\n', facts.Script.FlagHoldsFlipCall, ...
    facts.Script.FlagFromBodyStyle, facts.Script.FlagFromBodyStyleKnown, facts.ScriptReplaysFlips);
% (the plain flags: a copy under tempdir is neither kind; it has a mesh;
% nothing was compared, so "library unchanged" is not known, not false)
assert(facts.Flags.meshExists && facts.Flags.meshExistsKnown && ~facts.Flags.noMesh && facts.Flags.noMeshKnown);
assert(~facts.Flags.inLibrary && facts.Flags.inLibraryKnown && ~facts.Flags.isWorkingCopy && facts.Flags.isWorkingCopyKnown);
assert(~facts.Flags.libraryUnchangedKnown && ~facts.Flags.noWorkingCopyKnown && ~facts.Commit.FlagChangedFilesKnown);
% (the script and the parameters are there and readable: RL53)
assert(facts.Flags.importInputsExist && facts.Flags.importInputsExistKnown);
assert(~isfield(facts, 'UnknownGates') && ~isfield(facts, 'FlagUnknownGatesKnown'));   % (ruling RL15)
% (each count and record has its reader's Exists and Readable beside it,
% and here every one was read: ruling RL38)
assert(facts.LabelEdits.Exists && facts.LabelEdits.Readable && facts.LabelEdits.FlagKnown);
assert(facts.FaceFlips.Exists && facts.FaceFlips.Readable && facts.FaceFlips.FlagNumSavedKnown && facts.FaceFlips.FlagRecordIsCurrentKnown);
assert(facts.Answers.Exists && facts.Answers.Readable && facts.Answers.FlagKnown);
assert(~facts.RestedOn.FlipsExists && facts.RestedOn.FlagFlipsKnown && ~facts.RestedOn.StartExists && facts.RestedOn.FlagStartKnown);
assert(facts.FlagFingerprintsKnown && isempty(facts.FingerprintsUnreadable) && facts.FlagBuildRecordKnown);
% (whether the raw mesh should be in the folder is known only when it is: RL39)
assert(facts.RawMeshExpectedKnown == facts.Files.Exists.RawMesh);
% (no watched file changed while the facts were gathered)
assert(facts.FlagSteady);

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% DEMO case: the facts in full (the meshes are loaded and both gate checks run)
figNum = 10002;
titleString = sprintf('DEMO case: the facts in full (the meshes are loaded and both gate checks run)');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
fprintf(1, 'Loading the meshes and checking which way every face points (about 15 seconds)...\n');

% Depth: 'full' also loads the meshes and runs the two gates' checks
[factsFull, seconds] = fcn_CarMesh3D_processGather(demoFolder, Depth='full');

% Check variable types and sizes
fcn_INTERNAL_checkShape(factsFull);
secondsFields = {'Files', 'Fingerprints', 'Records', 'Library', 'Commit', 'MeshForms', 'LabelFingerprints', 'Gate1', 'Gate2', 'Lamps', 'Review', 'Total'};
assert(isstruct(seconds) && isscalar(seconds) && isequal(fieldnames(seconds)', secondsFields));
assert(all(cellfun(@(name) isnumeric(seconds.(name)) && isscalar(seconds.(name)) && seconds.(name) >= 0, secondsFields)));

% Check variable values
assert(strcmp(factsFull.Depth, 'full') && ~any([factsFull.Gate.FlagSkipped]));
% (the four forms were asked for, and each gave a mesh, from its own file)
formFields = {'Raw', 'Stage1', 'Built', 'Labeled'};
formBases = {'raw', 'stage1', 'built', 'stage1'};
for ithForm = 1:4
    oneForm = factsFull.Files.MeshForms.(formFields{ithForm});
    assert(oneForm.FlagAsked && oneForm.FlagMesh && strcmp(oneForm.Base, formBases{ithForm}) && ~oneForm.FlagFallback, 'form %s', formFields{ithForm});
end
% (the labels' two fingerprints, as layer 2 gives them for the labeled mesh)
labeledMesh = fcn_CarMesh3D_meshForm(demoFolder, 'labeled');
labelFingerprints = fcn_CarMesh3D_meshLabelFingerprints(labeledMesh);
assert(factsFull.LabelFingerprintsKnown && isequal(factsFull.LabelFingerprints, labelFingerprints));
% (both checks ran)
assert(all([factsFull.Gate.Ran]) && all(cellfun(@isempty, {factsFull.Gate.Problem})));
assert(all(cellfun(@(text) numel(text) == 64, {factsFull.Gate.Fingerprint})) && ~any(cellfun(@isempty, {factsFull.Gate.CheckText})));
% (gate 2 as today's assessment gives it when handed the folder: the same
% mesh, the stage-1 mesh with the saved flips. Its FINGERPRINT is not the
% assessment's alone: it is one fingerprint of the assessment's and of the
% covers', in that order, since gate 2's answer rests on both: ruling
% RL87, decision D027. So an answer saved by today's windows, with the
% assessment's fingerprint, does not match it.)
todayTwo = fcn_CarMesh3D_assess_faceDirections(demoFolder, Mode='check', FigNum=-1);
assert(factsFull.Gate(2).Pass == todayTwo.Pass && strcmp(factsFull.Gate(2).CheckText, todayTwo.CheckText));
% (and of the flips file's own fingerprint, third: ruling RL89)
assert(strcmp(factsFull.Gate(2).Fingerprint, fcn_CarMesh3D_fingerprint(todayTwo.Fingerprint, factsFull.LabelFingerprints.Covers, factsFull.Fingerprints.Flips)));
assert(~isempty(factsFull.Fingerprints.Flips) && ~strcmp(factsFull.Gate(2).Fingerprint, fcn_CarMesh3D_fingerprint(todayTwo.Fingerprint, factsFull.LabelFingerprints.Covers)));
assert(~strcmp(factsFull.Gate(2).Fingerprint, todayTwo.Fingerprint) && ~any(strcmp(factsFull.NotKnown(:, 1), 'Gate(2).Fingerprint')));
% (the stage-1 form was asked for, so whether the cache was made from what
% the folder holds now is known; which it is depends on the vehicle's
% folder: printed, not asserted. Provisional, Q180.)
assert(factsFull.Stage1Cache.FlagKnown && factsFull.Stage1Cache.FlagInputsDiffer == ~isempty(factsFull.Stage1Cache.InputsThatDiffer));
fprintf(1, 'The stage-1 cache was made from other inputs than the folder holds now: %d (%s)\n', factsFull.Stage1Cache.FlagInputsDiffer, ...
    strjoin(factsFull.Stage1Cache.InputsThatDiffer, ', '));
% (gate 1 is given the labeled mesh; today's assessment loads its own,
% chosen by file times, so the two may differ: said, not asserted)
todayOne = fcn_CarMesh3D_assess_lampsAndGlass(demoFolder, Mode='check', FigNum=-1);
fprintf(1, 'Gate 1: the fingerprint equals today''s: %d; Pass equals: %d; CheckText equals: %d\n', ...
    strcmp(factsFull.Gate(1).Fingerprint, todayOne.Fingerprint), factsFull.Gate(1).Pass == todayOne.Pass, ...
    strcmp(factsFull.Gate(1).CheckText, todayOne.CheckText));
% (the saved flips were matched against the stage-1 mesh)
assert(~isnan(factsFull.FaceFlips.NumMissing) && factsFull.FaceFlips.NumMissing >= 0 && factsFull.FaceFlips.NumMissing <= factsFull.FaceFlips.NumSaved);
% (the lamp units: known when there is a lamp-functions file)
assert(factsFull.Lamps.FlagUnitsKnown == factsFull.Files.Exists.LampFunctions && ~isempty(factsFull.Lamps.UnitsFromLabels));
% (the 'display' form was asked for too, and gave a mesh)
assert(factsFull.Files.MeshForms.Display.FlagAsked && factsFull.Files.MeshForms.Display.FlagMesh);
% (the lamp counts, as layer 2 counts them on the BUILT mesh, the mesh
% today's rule counts on)
builtMesh = fcn_CarMesh3D_meshForm(demoFolder, 'built');
lampCounts = fcn_CarMesh3D_meshLampCounts(builtMesh);
assert(factsFull.Lamps.FlagCountsKnown && strcmp(factsFull.Lamps.CountsMeshForm, 'built'));
assert(factsFull.Lamps.NumLampFaces == lampCounts.NumLampFaces && factsFull.Lamps.NumWithoutKind == lampCounts.NumWithoutKind ...
    && factsFull.Lamps.FlagEveryLampHasKind == lampCounts.FlagEveryLampHasKind);
fprintf(1, 'Lamps on the built mesh: %d lamp faces, %d light faces without a kind\n', factsFull.Lamps.NumLampFaces, factsFull.Lamps.NumWithoutKind);
% (the review's checks: the form passed is 'display' (ruling RL32), and
% the facts are those layer 2 gives for that mesh, the list of checks
% asked for with no preference read, and the saved answers. Which answers
% match is a fact about the vehicle's folder: printed, not asserted.)
assert(strcmp(factsFull.Review.MeshForm, 'display') && ~factsFull.Review.FlagSkipped);
displayMesh = fcn_CarMesh3D_meshForm(demoFolder, 'display');
reviewNow = fcn_CarMesh3D_meshReviewFingerprints(displayMesh, fcn_CarMesh3D_reviewChecks(TurnedOff={}, FigNum=-1), Answers=fcn_CarMesh3D_recordAnswers(demoFolder));
assert(factsFull.Review.NumReviewAnswered == reviewNow.NumAnswered);
assert(isequal(factsFull.Review.NotKnownChecks, reshape(reviewNow.NotKnown(:, 1), 1, [])));
% (the form's source is in the facts: what it was made from, and what
% the record of the last build said)
assert(any(strcmp(factsFull.Files.MeshForms.Display.BuildRecord, {'none', 'labelsSame', 'labelsChanged'})));
% (the stopgap of ruling RL37: with no record of a build and a label-edits
% file, or a 'display' mesh that fell back, the match is NOT KNOWN,
% whatever the comparison on that mesh gave; else it is layer 2's)
if factsFull.Files.MeshForms.Display.FlagFallback || (isempty(factsFull.BuildRecord) && factsFull.LabelEdits.Exists)
    assert(~factsFull.Review.FlagAnswersMatchKnown && ~factsFull.Review.FlagAnswersMatch);
    assert(any(strcmp(factsFull.NotKnown(:, 1), 'Review.FlagAnswersMatchKnown')));
else
    assert(factsFull.Review.FlagAnswersMatchKnown == reviewNow.FlagAnswersMatchKnown);
    assert(~factsFull.Review.FlagAnswersMatchKnown || factsFull.Review.FlagAnswersMatch == reviewNow.FlagAnswersMatch);
end
% (ruling RL78: the fingerprint an answer to each review question would
% rest on NOW. One entry per question layer 2 lists for that mesh, in its
% order; on a stand-in mesh (the two cases of the stopgap) none is known,
% each with the reason; else each is layer 2's, known or not; 'realism'
% is never known today: it reads another vehicle's mesh)
questionsNow = factsFull.Review.QuestionFingerprints;
assert(numel(questionsNow) == numel(reviewNow.Checks) && numel(questionsNow) >= 7);
assert(all(strcmp({questionsNow.Key}, {reviewNow.Checks.Key})) && all(strcmp({questionsNow.Assessment}, {reviewNow.Checks.Assessment})));
reviewListNow = fcn_CarMesh3D_reviewChecks(TurnedOff={}, FigNum=-1);
reviewKeysNow = reshape(cellstr(reviewListNow.Key), 1, []);
assert(all(ismember(reviewKeysNow, {questionsNow.Key})));
if factsFull.Files.MeshForms.Display.FlagFallback || (isempty(factsFull.BuildRecord) && factsFull.LabelEdits.Exists)
    assert(~any([questionsNow.FlagKnown]) && all(cellfun(@isempty, {questionsNow.Fingerprint})));
    assert(all(strcmp({questionsNow.Reason}, factsFull.NotKnown{strcmp(factsFull.NotKnown(:, 1), 'Review.FlagAnswersMatchKnown'), 2})));
else
    assert(isequal([questionsNow.FlagKnown], [reviewNow.Checks.FlagKnown]) && all(strcmp({questionsNow.Fingerprint}, {reviewNow.Checks.Fingerprint})));
    assert(any([questionsNow.FlagKnown]) && all(cellfun(@(text) numel(text) == 64, {questionsNow([questionsNow.FlagKnown]).Fingerprint})));
    % (a saved answer matches exactly when its saved fingerprint is the one given here)
    for ithAnswer = 1:numel(reviewNow.Answers)
        oneQuestion = questionsNow(strcmp({questionsNow.Assessment}, reviewNow.Answers(ithAnswer).Assessment) & strcmp({questionsNow.Key}, reviewNow.Answers(ithAnswer).Key));
        assert(isscalar(oneQuestion) && reviewNow.Answers(ithAnswer).FlagMatches == (oneQuestion.FlagKnown && strcmp(oneQuestion.Fingerprint, reviewNow.Answers(ithAnswer).SavedFingerprint)));
    end
end
realismNow = questionsNow(strcmp({questionsNow.Key}, 'realism'));
assert(isscalar(realismNow) && ~realismNow.FlagKnown && isempty(realismNow.Fingerprint) && ~isempty(realismNow.Reason));
fprintf(1, 'The review''s questions: %d, the fingerprint of %d known now\n', numel(questionsNow), nnz([questionsNow.FlagKnown]));
% (gate 2 says that its memo is emptied, and what that costs: RL35)
assert(~isempty(factsFull.Gate(2).Note) && isempty(factsFull.Gate(1).Note) && factsFull.FlagSteady);
fprintf(1, 'The review: %d answered, %d compared, %d matching; match %d (known %d); checks not known: %s\n', reviewNow.NumAnswered, ...
    reviewNow.NumCompared, reviewNow.NumMatching, reviewNow.FlagAnswersMatch, reviewNow.FlagAnswersMatchKnown, strjoin(factsFull.Review.NotKnownChecks, ', '));
for ithAnswer = 1:numel(reviewNow.Answers)
    fprintf(1, '   %s: known %d, matches %d\n', reviewNow.Answers(ithAnswer).Key, reviewNow.Answers(ithAnswer).FlagKnown, reviewNow.Answers(ithAnswer).FlagMatches);
end
fprintf(1, 'Seconds:');
for ithField = 1:numel(secondsFields)
    fprintf(1, ' %s %.2f', secondsFields{ithField}, seconds.(secondsFields{ithField}));
end
fprintf(1, '\n');

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% DEMO case: the facts with the library's copy given
figNum = 10003;
titleString = sprintf('DEMO case: the facts with the library''s copy given');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% LibraryFolder: the folder of the library's copy of the same vehicle
% (here a second demo copy stands in for it)
factsLibrary = fcn_CarMesh3D_processGather(demoFolder, LibraryFolder=libraryFolder);

% Check variable types and sizes
fcn_INTERNAL_checkShape(factsLibrary);

% Check variable values
watchedNames = {'Labels', 'Flips', 'Script', 'Parameters', 'RawMesh', 'Mesh'};
assert(factsLibrary.Library.FlagGiven && strcmp(canonical(factsLibrary.Library.Folder), canonical(libraryFolder)));
assert(isequal(factsLibrary.Library.Fingerprints, fcn_CarMesh3D_recordFingerprints(libraryFolder)));
% (two copies of one vehicle: no watched file differs)
assert(~any(cellfun(@(name) factsLibrary.Library.DiffersFromFolder.(name), watchedNames)));
% (no start record in this folder yet: whether the library changed since is not known)
assert(~factsLibrary.Library.FlagKnown && ~factsLibrary.Commit.FlagLibraryChangedKnown && ~factsLibrary.Commit.FlagLibraryChanged);
% (a library folder given, and it is another folder: a working copy)
assert(strcmp(factsLibrary.Kind, 'working'));
% (every other fact is as without the library)
% (the two folders were compared: two fresh copies of one vehicle hold
% the same, so a commit would carry nothing)
assert(factsLibrary.Commit.FlagChangedFilesKnown && isempty(factsLibrary.Commit.ChangedFiles) && isempty(factsLibrary.Commit.OnlyInLibrary));
comparison = fcn_CarMesh3D_recordFolderCompare(demoFolder, libraryFolder);
assert(isequal(factsLibrary.Commit.ChangedFiles, [comparison.Changed, comparison.OnlyInFolder]) && isequal(factsLibrary.Commit.OnlyInLibrary, comparison.OnlyInLibrary));
% (the flags: a working copy, with no changes; with no start record
% "library unchanged" is NOT KNOWN, never true: ruling RL24)
assert(factsLibrary.Flags.isWorkingCopy && factsLibrary.Flags.isWorkingCopyKnown && ~factsLibrary.Flags.inLibrary);
assert(factsLibrary.Flags.workingCopyWithChangesKnown && ~factsLibrary.Flags.workingCopyWithChanges);
assert(~factsLibrary.Flags.libraryUnchangedKnown && ~factsLibrary.Flags.libraryUnchanged);
assert(any(strcmp(factsLibrary.NotKnown(:, 1), 'Flags.libraryUnchangedKnown')));
changedFacts = diffOf(facts, factsLibrary);
assert(all(ismember({'Kind', 'KindFrom', 'Library.FlagGiven', 'Library.Folder', 'Library.Fingerprints.Script', 'Commit.FlagChangedFilesKnown', 'NotKnown'}, changedFacts)));
assert(all(ismember(changedFacts, {'Kind', 'KindFrom', 'Library.FlagGiven', 'Library.Folder', 'Commit.FlagChangedFilesKnown', 'NotKnown', ...
    'Flags.isWorkingCopy', 'Flags.noWorkingCopyKnown'}) | startsWith(changedFacts, 'Library.Fingerprints.')), 'differs: %s', strjoin(changedFacts, ', '));
assert(factsLibrary.Library.FlagGiven && ~factsLibrary.Library.FlagSameAsFolder && ~factsLibrary.Library.FlagFolderFingerprintKnown);

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: an empty folder, a set-aside folder, and the kinds of folder
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: an empty folder, a set-aside folder, and the kinds of folder\n', figNum);
% (an empty folder: every field there, at its empty value, at both depths)
emptyFolder = fullfile(testRoot, 'empty', vehicleID);
mkdir(emptyFolder);
for depthName = {'quick', 'full'}
    factsEmpty = fcn_CarMesh3D_processGather(emptyFolder, Depth=depthName{1});
    fcn_INTERNAL_checkShape(factsEmpty);
    assert(~anyTrue(factsEmpty.Files.Exists) && ~anyTrue(factsEmpty.Files.Readable));
    assert(all(cellfun(@isempty, struct2cell(factsEmpty.Fingerprints))) && isempty(factsEmpty.BuildRecord));
    assert(~any([factsEmpty.Gate.Ran]) && ~factsEmpty.LabelFingerprintsKnown && strcmp(factsEmpty.Kind, 'other'));
end
% (full, with no mesh: the checks were asked for and could not run)
assert(~any([factsEmpty.Gate.FlagSkipped]) && ~any(cellfun(@isempty, {factsEmpty.Gate.Problem})));
assert(factsEmpty.Files.MeshForms.Labeled.FlagAsked && ~factsEmpty.Files.MeshForms.Labeled.FlagMesh && ~isempty(factsEmpty.Files.MeshForms.Labeled.Reason));
emptyListing = dir(emptyFolder);
assert(all([emptyListing.isdir]));   % (gathering made no file and no folder)

% (a set-aside folder, with files in it: the kind, the ID and the time
% from its name, and nothing else)
setAsideFolder = fullfile(testRoot, 'setAsides', [vehicleID '_setAside_2026_12_27_101500']);
mkdir(setAsideFolder);
copyfile(fullfile(demoFolder, sprintf('faceFlips_%s.mat', vehicleID)), fullfile(setAsideFolder, sprintf('faceFlips_%s.mat', vehicleID)));
factsSetAside = fcn_CarMesh3D_processGather(setAsideFolder, Depth='full');
fcn_INTERNAL_checkShape(factsSetAside);
assert(strcmp(factsSetAside.Kind, 'setAside') && strcmp(factsSetAside.ID, vehicleID) && strcmp(factsSetAside.SetAsideTime, '2026_12_27_101500'));
% (nothing inside was looked at: no file is said to be there or not, and
% every count and record is "not known", not zero or "none")
assert(isnan(factsSetAside.LabelEdits.NumEdits) && ~factsSetAside.LabelEdits.FlagKnown && ~factsSetAside.Answers.FlagKnown ...
    && ~factsSetAside.RestedOn.FlagStartKnown && ~factsSetAside.FlagBuildRecordKnown && ~factsSetAside.FlagFingerprintsKnown && ~factsSetAside.FlagSteady);
% (of a set-aside folder only "not the library's copy" and "not a working
% copy" are known; whether it has a mesh was not asked)
assert(factsSetAside.Flags.inLibraryKnown && ~factsSetAside.Flags.inLibrary && factsSetAside.Flags.isWorkingCopyKnown && ~factsSetAside.Flags.isWorkingCopy);
assert(~factsSetAside.Flags.meshExistsKnown && ~factsSetAside.Flags.noMeshKnown && ~factsSetAside.Flags.libraryUnchangedKnown);
% (the empty folder: no mesh, and that is known)
assert(factsEmpty.Flags.noMesh && factsEmpty.Flags.noMeshKnown && ~factsEmpty.Flags.meshExists && ~factsEmpty.FlagScriptFactsKnown);
% (... and nothing to import from, which is known too; of the set-aside
% folder it is not known)
assert(~factsEmpty.Flags.importInputsExist && factsEmpty.Flags.importInputsExistKnown && ~factsSetAside.Flags.importInputsExistKnown);
assert(all(cellfun(@isempty, struct2cell(factsSetAside.Files.Checked))));
assert(~anyTrue(factsSetAside.Files.Exists) && isnan(factsSetAside.FaceFlips.NumSaved) && isempty(factsSetAside.Fingerprints.Flips));
% (the empty folder: its counts are known, and are zero)
assert(factsEmpty.LabelEdits.FlagKnown && factsEmpty.LabelEdits.NumEdits == 0 && factsEmpty.FaceFlips.FlagNumSavedKnown && factsEmpty.FaceFlips.NumSaved == 0 ...
    && factsEmpty.Answers.FlagKnown && factsEmpty.FlagBuildRecordKnown && ~factsEmpty.RawMeshExpectedKnown);
assert(~any([factsSetAside.Gate.Ran]) && ~factsSetAside.Files.MeshForms.Labeled.FlagAsked);
% (no file inside is looked at: a set-aside name that is no folder at all
% gives the same facts, and no error)
ghostFolder = fullfile(testRoot, 'setAsides', 'noSuchFolder', [vehicleID '_setAside_2026_12_27_101500']);
factsGhost = fcn_CarMesh3D_processGather(ghostFolder, Depth='full');
assert(isequal(diffOf(factsSetAside, factsGhost), {'Folder'}));
assert(~isfolder(fileparts(ghostFolder)));

% (the kinds that go by the names of the folders above)
workingFolder = fullfile(testRoot, 'kinds', 'Working', vehicleID);
dataFolder = fullfile(testRoot, 'kinds', 'Data', 'Samples', vehicleID);
mkdir(workingFolder);
mkdir(dataFolder);
factsWorking = fcn_CarMesh3D_processGather(workingFolder);
factsData = fcn_CarMesh3D_processGather(dataFolder);
assert(strcmp(factsWorking.Kind, 'working') && strcmp(factsData.Kind, 'library'));
% (the library folder given as its own library: the library's copy)
factsOwn = fcn_CarMesh3D_processGather(libraryFolder, LibraryFolder=libraryFolder);
assert(strcmp(factsOwn.Kind, 'library') && ~any(cellfun(@(name) factsOwn.Library.DiffersFromFolder.(name), watchedNames)));
% (and then there is no OTHER copy: the library counts as not given for
% every comparison, ruling RL34)
assert(~factsOwn.Library.FlagGiven && factsOwn.Library.FlagSameAsFolder && ~factsOwn.Library.FlagKnown ...
    && ~factsOwn.Flags.libraryUnchangedKnown && ~factsOwn.Flags.libraryUnchanged && ~factsOwn.Commit.FlagChangedFilesKnown);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the kind is told from evidence; a library folder is never taken for a working copy (ruling RL33)
figNum = 20015;
fprintf(1,'Figure %.0f: TEST case: the kind, from evidence\n', figNum);
% (a flag that opens a write on a working copy)
opensWrites = @(someFacts) someFacts.Flags.isWorkingCopy || someFacts.Flags.workingCopyWithChanges || someFacts.Flags.libraryUnchanged;
kindLibrary = fullfile(testRoot, 'kindCases', 'lib', vehicleID);
kindWork = fullfile(testRoot, 'kindCases', 'work', vehicleID);
mkdir(kindLibrary);
mkdir(kindWork);
% 1. the same folder spelt with the other slashes, in capitals, with '..'
% and with a slash at its end is the SAME folder: given as LibraryFolder
% it says "this is the library"
otherSpellings = {strrep(kindLibrary, '\', '/'), upper(kindLibrary), fullfile(kindLibrary, '..', vehicleID), [kindLibrary filesep], ...
    fullfile(testRoot, 'kindCases', 'work', '..', 'lib', '.', vehicleID)};
for ithSpelling = 1:numel(otherSpellings)
    kindFacts = fcn_CarMesh3D_processGather(kindLibrary, LibraryFolder=otherSpellings{ithSpelling});
    assert(strcmp(kindFacts.Kind, 'library') && ~opensWrites(kindFacts) && kindFacts.Library.FlagSameAsFolder, 'spelling %d: %s', ithSpelling, kindFacts.KindFrom);
    % (and the folder itself given in that spelling: the same ID and facts)
    kindFacts = fcn_CarMesh3D_processGather(otherSpellings{ithSpelling}, LibraryFolder=kindLibrary);
    assert(strcmp(kindFacts.Kind, 'library') && ~opensWrites(kindFacts) && strcmp(kindFacts.ID, vehicleID), 'spelling %d (the folder): %s', ithSpelling, kindFacts.KindFrom);
end
% (a relative path: the ID comes from the canonical path, here '.')
oldFolder = cd(kindLibrary);
restoreFolder = onCleanup(@() cd(oldFolder));
kindFacts = fcn_CarMesh3D_processGather('.', LibraryFolder=kindLibrary);
clear restoreFolder
assert(strcmp(kindFacts.Kind, 'library') && strcmp(kindFacts.ID, vehicleID) && strcmp(canonical(kindFacts.Folder), canonical(kindLibrary)));
% 2. LibraryFolder and WorkingFolder given as the same folder: the
% caller's error, however they are spelt
for bothCase = {{kindLibrary, kindLibrary}, {kindWork, upper(strrep(kindWork, '\', '/'))}, {kindWork, kindWork}}
    errorID = '';
    try
        fcn_CarMesh3D_processGather(kindLibrary, LibraryFolder=bothCase{1}{1}, WorkingFolder=bothCase{1}{2});
    catch bothError
        errorID = bothError.identifier;
    end
    assert(strcmp(errorID, 'CarMesh3D:badInput'), 'both given equal: "%s"', errorID);
end
% 3. the folder given as its own WorkingFolder, with no other evidence:
% the caller says it is the working copy
kindFacts = fcn_CarMesh3D_processGather(kindWork, WorkingFolder=kindWork);
assert(strcmp(kindFacts.Kind, 'working') && kindFacts.WorkingCopy.FlagExists);
% 4. the two given the right way round: a working copy, and the library's
kindFacts = fcn_CarMesh3D_processGather(kindWork, LibraryFolder=kindLibrary);
assert(strcmp(kindFacts.Kind, 'working'));
kindFacts = fcn_CarMesh3D_processGather(kindLibrary, WorkingFolder=kindWork);
assert(strcmp(kindFacts.Kind, 'library') && ~opensWrites(kindFacts));
% 5. CONFLICTS give 'other', which opens nothing, and KindFrom says why.
% A folder under Data that the caller treats as a working copy:
kindFacts = fcn_CarMesh3D_processGather(dataFolder, LibraryFolder=kindLibrary);
assert(strcmp(kindFacts.Kind, 'other') && ~opensWrites(kindFacts) && contains(kindFacts.KindFrom, 'conflict') && ~kindFacts.Commit.FlagChangedFilesKnown);
kindFacts = fcn_CarMesh3D_processGather(dataFolder, WorkingFolder=dataFolder);
assert(strcmp(kindFacts.Kind, 'other') && ~opensWrites(kindFacts) && contains(kindFacts.KindFrom, 'conflict'));
% A folder under Working that the caller calls the library:
kindFacts = fcn_CarMesh3D_processGather(workingFolder, LibraryFolder=workingFolder);
assert(strcmp(kindFacts.Kind, 'other') && ~opensWrites(kindFacts) && ~kindFacts.Flags.inLibrary);
% A START RECORD IN A FOLDER THE CALLER CALLS THE LIBRARY (the reviewer's
% first example): never 'working'
[~, writeInfo] = fcn_CarMesh3D_recordRestedOn(kindLibrary, 'start', Fingerprints=fcn_CarMesh3D_recordFingerprints(kindLibrary), Who='TEST');
assert(writeInfo.FlagWritten);
for ithSpelling = 0:numel(otherSpellings)
    spelling = kindLibrary;
    if ithSpelling > 0
        spelling = otherSpellings{ithSpelling};
    end
    kindFacts = fcn_CarMesh3D_processGather(kindLibrary, LibraryFolder=spelling);
    fcn_INTERNAL_checkShape(kindFacts);
    assert(strcmp(kindFacts.Kind, 'other') && ~opensWrites(kindFacts) && contains(kindFacts.KindFrom, 'start record') && contains(kindFacts.KindFrom, 'conflict'));
    assert(kindFacts.Flags.isWorkingCopyKnown && kindFacts.Flags.workingCopyWithChangesKnown && ~kindFacts.Flags.libraryUnchangedKnown && ~kindFacts.Flags.inLibrary);
end
kindFacts = fcn_CarMesh3D_processGather(kindLibrary, WorkingFolder=kindWork);
assert(strcmp(kindFacts.Kind, 'other') && ~opensWrites(kindFacts));
% (with no word from the caller, the start record alone says "working")
kindFacts = fcn_CarMesh3D_processGather(kindLibrary);
assert(strcmp(kindFacts.Kind, 'working'));
% 6. a WorkingFolder of another name is not this vehicle's: an error
errorID = '';
try
    fcn_CarMesh3D_processGather(kindWork, WorkingFolder=fullfile(testRoot, 'kindCases', 'work', 'Another_Vehicle'));
catch nameError
    errorID = nameError.identifier;
end
assert(strcmp(errorID, 'CarMesh3D:badInput'));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the same facts on a second call, after the function is cleared, and at both depths
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: the same facts again; quick and full agree\n', figNum);
fprintf(1, 'One more full call (about 15 seconds)...\n');
assert(isequaln(fcn_CarMesh3D_processGather(demoFolder), facts));
clear fcn_CarMesh3D_processGather
assert(isequaln(fcn_CarMesh3D_processGather(demoFolder), facts));
assert(isequaln(fcn_CarMesh3D_processGather(demoFolder, Depth='full'), factsFull));
% (every fact that quick gives, full gives the same)
assert(isequaln(fcn_INTERNAL_quickPart(facts), fcn_INTERNAL_quickPart(factsFull)));
% (and the facts that differ are only those that need a mesh)
depthDiffers = diffOf(facts, factsFull);
assert(all(strcmp(depthDiffers, 'Depth') | strcmp(depthDiffers, 'NotKnown') | strcmp(depthDiffers, 'LabelFingerprintsKnown') ...
    | strcmp(depthDiffers, 'FaceFlips.NumMissing') | startsWith(depthDiffers, 'Files.MeshForms.') | startsWith(depthDiffers, 'LabelFingerprints.') ...
    | startsWith(depthDiffers, 'Stage1Cache.') ...
    | startsWith(depthDiffers, 'Gate(') | startsWith(depthDiffers, 'Lamps.') | startsWith(depthDiffers, 'Review.')), 'differs: %s', strjoin(depthDiffers, ', '));
assert(facts.Review.FlagSkipped && isnan(facts.Review.NumReviewAnswered) && ~facts.Review.FlagAnswersMatchKnown && isempty(facts.Review.MeshForm));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: gathering writes nothing
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: gathering writes nothing\n', figNum);
fprintf(1, 'Reading every file of the test folder, before and after (a few seconds)...\n');
before = fcn_INTERNAL_snapshot(testRoot);
fcn_CarMesh3D_processGather(demoFolder);
fcn_CarMesh3D_processGather(demoFolder, LibraryFolder=libraryFolder, Depth='full');
fcn_CarMesh3D_processGather(emptyFolder, Depth='full');
fcn_CarMesh3D_processGather(setAsideFolder, Depth='full');
after = fcn_INTERNAL_snapshot(testRoot);
assert(isempty(fcn_INTERNAL_changedFiles(before, after)), 'changed: %s', strjoin(fcn_INTERNAL_changedFiles(before, after), ', '));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: with the stage-1 cache moved aside, the label fingerprints are not known
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: the stage-1 cache moved aside\n', figNum);
fprintf(1, 'Two full calls (about 15 seconds)...\n');
stage1File = fullfile(demoFolder, 'cache', 'stage1_mesh.mat');
stage1Aside = fullfile(asideFolder, 'stage1_mesh.mat');
movefile(stage1File, stage1Aside);
factsNoCache = fcn_CarMesh3D_processGather(demoFolder, Depth='full');
movefile(stage1Aside, stage1File);
fcn_INTERNAL_checkShape(factsNoCache);
assert(~factsNoCache.LabelFingerprintsKnown && isempty(factsNoCache.LabelFingerprints.Covers) && isempty(factsNoCache.LabelFingerprints.Names));
assert(~factsNoCache.Files.Exists.Stage1);
% (the built mesh stood in, and the facts say so)
assert(factsNoCache.Files.MeshForms.Labeled.FlagMesh && strcmp(factsNoCache.Files.MeshForms.Labeled.Base, 'built') && factsNoCache.Files.MeshForms.Labeled.FlagFallback);
assert(any(strcmp(factsNoCache.NotKnown(:, 1), 'LabelFingerprintsKnown')));
% (a check that cannot be given the mesh it is about has NOT run, ruling
% RL36: neither gate ran on the stand-in, and each says why; the flips
% were not matched against it, nor the lamp units read from it)
assert(~any([factsNoCache.Gate.Ran]) && ~any([factsNoCache.Gate.Pass]) && ~any([factsNoCache.Gate.FlagSkipped]));
assert(contains(factsNoCache.Gate(1).Problem, 'stand-in') && contains(factsNoCache.Gate(2).Problem, 'stand-in'));
assert(all(ismember({'Gate(1).Ran', 'Gate(2).Ran', 'FaceFlips.NumMissing', 'Lamps.FlagUnitsKnown'}, factsNoCache.NotKnown(:, 1))));
assert(isnan(factsNoCache.FaceFlips.NumMissing) && ~factsNoCache.Lamps.FlagUnitsKnown && isempty(factsNoCache.Lamps.UnitsFromLabels));
assert(factsNoCache.Files.MeshForms.Stage1.FlagFallback && strcmp(factsNoCache.Files.MeshForms.Stage1.Base, 'built'));
% (the lamp counts are on the built mesh, which is there: still known)
assert(factsNoCache.Lamps.FlagCountsKnown);
% (the watched files did not change: their fingerprints are the same)
assert(isequal(factsNoCache.Fingerprints, factsFull.Fingerprints));
% (the cache back in place: the facts are as before)
assert(isequaln(fcn_CarMesh3D_processGather(demoFolder, Depth='full'), factsFull));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the face-direction check's memo is emptied: gate 2 follows a change of the glass labels alone (ruling RL35)
figNum = 20016;
fprintf(1,'Figure %.0f: TEST case: gate 2 after a change of the glass labels only\n', figNum);
fprintf(1, 'Two full calls and one check worked out apart (about 40 seconds)...\n');
% (in the stage-1 cache, every glass face is given another part: the
% mesh's shape, and so the memo's key, stay the same)
cacheBefore = load(stage1File);
cacheChanged = cacheBefore;
partNames = cellstr(cacheChanged.cacheOutputs.vehicleMesh.LabelPartNames);
glassPart = find(strcmp(partNames, 'glass'), 1);
otherPart = find(~ismember(partNames, {'glass', 'light'}), 1);
flagGlassFace = cacheChanged.cacheOutputs.vehicleMesh.LabelFacePart == glassPart;
assert(~isempty(glassPart) && ~isempty(otherPart) && any(flagGlassFace(:)));
cacheChanged.cacheOutputs.vehicleMesh.LabelFacePart(flagGlassFace) = otherPart;
save(stage1File, '-struct', 'cacheChanged');
factsNoGlass = fcn_CarMesh3D_processGather(demoFolder, Depth='full');
% (the same check worked out apart, with no memo: which way each face of
% the stage-1 mesh with the saved flips points)
checkMesh = fcn_CarMesh3D_applyFaceFlips(fcn_CarMesh3D_meshForm(demoFolder, 'stage1'), fcn_CarMesh3D_recordFaceFlips(demoFolder), FigNum=-1);
[outwardSign, sidesInfo] = fcn_CarMesh3D_outwardSides(checkMesh, FigNum=-1);
numInNow = nnz(sidesInfo.Rule(:) == 1 & outwardSign(:) < 0);
assert(factsNoGlass.Gate(2).Ran && startsWith(factsNoGlass.Gate(2).CheckText, sprintf('%d faces point in', numInNow)), ...
    'gate 2 says "%s"; worked out apart: %d faces point in', factsNoGlass.Gate(2).CheckText, numInNow);
% (the shape did not change: the assessment's fingerprint, the memo's key,
% is the same as before, todayTwo's. Gate 2's fingerprint is of that and
% of the covers as they are now, ruling RL87; and since glass is a cover,
% taking the glass away changed the covers, so gate 2's fingerprint is
% another than before: a gate 2 answer saved before would be out of date,
% as row TR02 says)
assert(factsNoGlass.LabelFingerprintsKnown && ~strcmp(factsNoGlass.LabelFingerprints.Covers, factsFull.LabelFingerprints.Covers));
assert(strcmp(factsNoGlass.Gate(2).Fingerprint, fcn_CarMesh3D_fingerprint(todayTwo.Fingerprint, factsNoGlass.LabelFingerprints.Covers, factsNoGlass.Fingerprints.Flips)));
assert(strcmp(factsNoGlass.Fingerprints.Flips, factsFull.Fingerprints.Flips));   % (the flips did not change: only the covers moved it)
assert(~strcmp(factsNoGlass.Gate(2).Fingerprint, factsFull.Gate(2).Fingerprint));
fprintf(1, 'Gate 2 with the glass labels: "%s"; without them: "%s" (the same shape: a memo keyed by the shape would have given the first for both)\n', ...
    factsFull.Gate(2).CheckText, factsNoGlass.Gate(2).CheckText);
% (the cache saved again with the values it had: the facts as they were)
save(stage1File, '-struct', 'cacheBefore');
assert(isequaln(fcn_CarMesh3D_processGather(demoFolder, Depth='full'), factsFull));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a change to the script changes the script's facts, and no other
figNum = 20012;
fprintf(1,'Figure %.0f: TEST case: the script changes\n', figNum);
scriptFile = fullfile(demoFolder, sprintf('script_CarMesh3D_vehicle_%s.m', vehicleID));
fileID = fopen(scriptFile, 'r');
scriptBytes = fread(fileID, Inf, '*uint8');
fclose(fileID);
% (one more comment line: the script's fingerprint, in its two places)
fileID = fopen(scriptFile, 'w');
fwrite(fileID, [scriptBytes; uint8(sprintf('\n%% a line added by the test\n'))']);
fclose(fileID);
changedFacts = diffOf(facts, fcn_CarMesh3D_processGather(demoFolder));
assert(isequal(changedFacts, sort({'Fingerprints.Script', 'Script.Fingerprint'})), 'changed: %s', strjoin(changedFacts, ', '));
% (the call that replays the flips taken out of the code: the script no
% longer holds it, and so does not replay flips)
if facts.Script.FlagHoldsFlipCall
    fileID = fopen(scriptFile, 'w');
    fwrite(fileID, uint8(strrep(char(scriptBytes'), 'fcn_CarMesh3D_applyFaceFlips(', 'fcn_CarMesh3D_notTheFlips(')));
    fclose(fileID);
    factsNoCall = fcn_CarMesh3D_processGather(demoFolder);
    changedFacts = diffOf(facts, factsNoCall);
    assert(all(ismember({'Fingerprints.Script', 'Script.Fingerprint', 'Script.FlagHoldsFlipCall'}, changedFacts)) ...
        && all(ismember(changedFacts, {'Fingerprints.Script', 'Script.Fingerprint', 'Script.FlagHoldsFlipCall', 'ScriptReplaysFlips'})), 'changed: %s', strjoin(changedFacts, ', '));
    assert(~factsNoCall.Script.FlagHoldsFlipCall && ~factsNoCall.ScriptReplaysFlips);
    assert(any(strcmp(changedFacts, 'ScriptReplaysFlips')) == facts.ScriptReplaysFlips);
end
% (the script as it was: the facts as they were)
fileID = fopen(scriptFile, 'w');
fwrite(fileID, scriptBytes);
fclose(fileID);
assert(isequaln(fcn_CarMesh3D_processGather(demoFolder), facts));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a lamp kind taken off the built mesh changes the lamp counts
figNum = 20013;
fprintf(1,'Figure %.0f: TEST case: the built mesh changes\n', figNum);
fprintf(1, 'Two full calls (a few seconds each)...\n');
meshFile = fullfile(demoFolder, sprintf('vehicleMesh_%s.mat', vehicleID));
meshBefore = load(meshFile);
meshChanged = meshBefore;
lampFaces = find(meshChanged.vehicleMesh.LabelFaceLamp > 0);
meshChanged.vehicleMesh.LabelFaceLamp(lampFaces(1)) = 0;
save(meshFile, '-struct', 'meshChanged');
factsFewerLamps = fcn_CarMesh3D_processGather(demoFolder, Depth='full');
changedFacts = diffOf(factsFull, factsFewerLamps);
assert(all(ismember({'Fingerprints.Mesh', 'Lamps.NumLampFaces'}, changedFacts)));
% (only facts that rest on the built mesh may change: the counts, and the
% review's checks, which are given the 'display' form made from it)
assert(all(ismember(changedFacts, {'Fingerprints.Mesh', 'Lamps.NumLampFaces', 'Lamps.NumWithoutKind', 'Lamps.FlagEveryLampHasKind', 'NotKnown'}) ...
    | startsWith(changedFacts, 'Review.')), 'changed: %s', strjoin(changedFacts, ', '));
assert(factsFewerLamps.Lamps.NumLampFaces == factsFull.Lamps.NumLampFaces - 1);
fprintf(1, 'With one lamp kind taken off the built mesh, these facts changed: %s\n', strjoin(changedFacts, ', '));
% (the mesh saved again with the values it had: the facts as they were)
save(meshFile, '-struct', 'meshBefore');
assert(isequaln(fcn_CarMesh3D_processGather(demoFolder, Depth='full'), factsFull));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a change to the label edits changes the facts about the labels, and no other
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: the label edits change\n', figNum);
edits = fcn_CarMesh3D_recordLabelEdits(demoFolder);
assert(numel(edits) >= 2, 'The vehicle needs two label edits or more for this test.');
[~, writeInfo] = fcn_CarMesh3D_recordLabelEdits(demoFolder, Edits=edits(1:end-1), Who='TEST');
assert(writeInfo.FlagWritten);
factsEdited = fcn_CarMesh3D_processGather(demoFolder);
changedFacts = diffOf(facts, factsEdited);
assert(isequal(changedFacts, sort({'Fingerprints.Labels', 'LabelEdits.NumEdits'})), 'changed: %s', strjoin(changedFacts, ', '));
assert(factsEdited.LabelEdits.NumEdits == numel(edits) - 1);
% (in full: only facts that rest on the labels may change; gate 2, the
% flips and the build record do not)
fprintf(1, 'One full call (a few seconds)...\n');
factsEditedFull = fcn_CarMesh3D_processGather(demoFolder, Depth='full');
changedFacts = diffOf(factsFull, factsEditedFull);
assert(all(ismember({'Fingerprints.Labels', 'LabelEdits.NumEdits'}, changedFacts)));
assert(all(ismember(changedFacts, {'Fingerprints.Labels', 'LabelEdits.NumEdits'}) | startsWith(changedFacts, 'LabelFingerprints.') ...
    | startsWith(changedFacts, 'Gate(1).') | startsWith(changedFacts, 'Lamps.')), 'changed: %s', strjoin(changedFacts, ', '));
fprintf(1, 'With one label edit taken out, these facts changed: %s\n', strjoin(changedFacts, ', '));
facts = factsEdited;   % (the folder's facts from here on)
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a change to the face flips changes the facts about the flips, and no other
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: the face flips change\n', figNum);
flips = fcn_CarMesh3D_recordFaceFlips(demoFolder);
assert(size(flips.Points, 1) >= 3, 'The vehicle needs three saved flips or more for this test.');
fewerFlips = struct('Points', flips.Points(1:end-1, :), 'Normals', flips.Normals(1:end-1, :), 'NumFaces', flips.NumFaces);
[~, writeInfo] = fcn_CarMesh3D_recordFaceFlips(demoFolder, Flips=fewerFlips, Who='TEST');
assert(writeInfo.FlagWritten);
factsFlipped = fcn_CarMesh3D_processGather(demoFolder);
changedFacts = diffOf(facts, factsFlipped);
assert(isequal(changedFacts, sort({'Fingerprints.Flips', 'FaceFlips.NumSaved'})), 'changed: %s', strjoin(changedFacts, ', '));
assert(factsFlipped.FaceFlips.NumSaved == facts.FaceFlips.NumSaved - 1);
facts = factsFlipped;
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a build record changes the fact BuildRecord, and no other
figNum = 20007;
fprintf(1,'Figure %.0f: TEST case: a build record\n', figNum);
% (a record that differs from any the copy may hold already, so that it
% is written whatever the vehicle's folder held)
buildInputs = facts.Fingerprints;
buildInputs.Script = repmat('12', 1, 32);
[writtenRecord, writeInfo] = fcn_CarMesh3D_recordBuildInputs(demoFolder, Inputs=buildInputs);
assert(writeInfo.FlagWritten);
factsBuilt = fcn_CarMesh3D_processGather(demoFolder);
changedFacts = diffOf(facts, factsBuilt);
assert(~isempty(changedFacts) && all(ismember(changedFacts, {'BuildRecord', 'BuildRecordExists', 'Files.Exists.BuildRecord', 'Files.Readable.BuildRecord'}) ...
    | startsWith(changedFacts, 'BuildRecord.')), 'changed: %s', strjoin(changedFacts, ', '));
assert(isequal(factsBuilt.BuildRecord, writtenRecord) && factsBuilt.Files.Exists.BuildRecord);
% (no fact says "built by a fallback": with no record the fact is only
% that there is none, decision D020)
assert(~isfield(factsBuilt, 'FlagBuiltByFallback'));
facts = factsBuilt;
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the record of what the flips were saved against
figNum = 20008;
fprintf(1,'Figure %.0f: TEST case: the flips'' rested-on record\n', figNum);
coversThen = repmat('ab', 1, 32);
[flipsRecord, writeInfo] = fcn_CarMesh3D_recordRestedOn(demoFolder, 'flips', ...
    Fingerprints=struct('Covers', coversThen, 'Flips', facts.Fingerprints.Flips), Who='TEST');
assert(writeInfo.FlagWritten);
factsRested = fcn_CarMesh3D_processGather(demoFolder);
changedFacts = diffOf(facts, factsRested);
assert(isequal(changedFacts, sort({'RestedOn.Flips', 'RestedOn.FlipsExists', 'RestedOn.FlipsReadable', 'FaceFlips.CoversFingerprint', ...
    'FaceFlips.FlagRecordIsCurrent'})), 'changed: %s', strjoin(changedFacts, ', '));
assert(isequal(factsRested.RestedOn.Flips, flipsRecord) && strcmp(factsRested.FaceFlips.CoversFingerprint, coversThen) && factsRested.FaceFlips.FlagRecordIsCurrent);
% (the flips saved again without their record: the record is of older
% flips, and the facts say it is not current, CG30)
[~, writeInfo] = fcn_CarMesh3D_recordFaceFlips(demoFolder, Flips=flips, Who='TEST');
assert(writeInfo.FlagWritten);
factsOlder = fcn_CarMesh3D_processGather(demoFolder);
changedFacts = diffOf(factsRested, factsOlder);
assert(isequal(changedFacts, sort({'Fingerprints.Flips', 'FaceFlips.NumSaved', 'FaceFlips.FlagRecordIsCurrent'})), 'changed: %s', strjoin(changedFacts, ', '));
assert(~factsOlder.FaceFlips.FlagRecordIsCurrent && strcmp(factsOlder.FaceFlips.CoversFingerprint, coversThen));
% (a record that holds no Flips fingerprint cannot say which flips it is
% of: NOT current, and that is known. CG30 read plainly, ruling RL38.)
[~, writeInfo] = fcn_CarMesh3D_recordRestedOn(demoFolder, 'flips', Fingerprints=struct('Covers', coversThen), Who='TEST');
assert(writeInfo.FlagWritten);
factsNoFlips = fcn_CarMesh3D_processGather(demoFolder);
assert(~factsNoFlips.FaceFlips.FlagRecordIsCurrent && factsNoFlips.FaceFlips.FlagRecordIsCurrentKnown);
% (the record of the flips as they are now: current)
[~, writeInfo] = fcn_CarMesh3D_recordRestedOn(demoFolder, 'flips', Fingerprints=struct('Covers', coversThen, 'Flips', factsNoFlips.Fingerprints.Flips), Who='TEST');
assert(writeInfo.FlagWritten);
factsNoFlips = fcn_CarMesh3D_processGather(demoFolder);
assert(factsNoFlips.FaceFlips.FlagRecordIsCurrent && factsNoFlips.FaceFlips.FlagRecordIsCurrentKnown);
facts = factsNoFlips;
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the start record, and the library changing since the working copy was made
figNum = 20009;
fprintf(1,'Figure %.0f: TEST case: the start record and the library\n', figNum);
% (the start record as the action that makes a working copy will write
% it: the library's six watched fingerprints, and the ONE fingerprint of
% every file a commit carries, Fingerprints.Folder: ruling RL34)
libraryThen = fcn_CarMesh3D_recordFingerprints(libraryFolder);
libraryFolderThen = fcn_CarMesh3D_recordFolderFingerprint(libraryFolder);
assert(numel(libraryFolderThen.Fingerprint) == 64);
libraryThen.Folder = libraryFolderThen.Fingerprint;
[startRecord, writeInfo] = fcn_CarMesh3D_recordRestedOn(demoFolder, 'start', Fingerprints=libraryThen, Who='TEST');
assert(writeInfo.FlagWritten);
factsStarted = fcn_CarMesh3D_processGather(demoFolder);
changedFacts = diffOf(facts, factsStarted);
% (the start record makes it a working copy; as one, whether it holds
% changes is no longer known without the library, and "no working copy"
% is known to be false)
assert(isequal(changedFacts, sort({'RestedOn.Start', 'RestedOn.StartExists', 'RestedOn.StartReadable', 'Kind', 'KindFrom', 'Flags.isWorkingCopy', ...
    'Flags.workingCopyWithChangesKnown', 'Flags.noWorkingCopyKnown', 'NotKnown'})), 'changed: %s', strjoin(changedFacts, ', '));
assert(isequal(factsStarted.RestedOn.Start, startRecord) && strcmp(factsStarted.Kind, 'working'));
% (a start record and no library given: "library unchanged" is not known)
assert(~factsStarted.Flags.libraryUnchangedKnown && ~factsStarted.Flags.libraryUnchanged);
% (with the library given: known, and no watched file of it changed)
factsStartedLibrary = fcn_CarMesh3D_processGather(demoFolder, LibraryFolder=libraryFolder);
assert(factsStartedLibrary.Library.FlagKnown && factsStartedLibrary.Commit.FlagLibraryChangedKnown && ~factsStartedLibrary.Commit.FlagLibraryChanged);
assert(~any(cellfun(@(name) factsStartedLibrary.Library.ChangedSinceStart.(name), watchedNames)) && isempty(factsStartedLibrary.Library.NotInStart));
assert(all(cellfun(@(name) factsStartedLibrary.Library.ComparedWithStart.(name), watchedNames)));
assert(factsStartedLibrary.Flags.libraryUnchanged && factsStartedLibrary.Flags.libraryUnchangedKnown);
% (by the folder's fingerprint: the start record's and the library's now)
assert(factsStartedLibrary.Library.FlagFolderFingerprintKnown && strcmp(factsStartedLibrary.Library.FolderFingerprint, libraryFolderThen.Fingerprint) ...
    && strcmp(factsStartedLibrary.Library.FolderFingerprintAtStart, libraryFolderThen.Fingerprint));
% (this copy's label edits were changed above: a commit would carry them)
assert(factsStartedLibrary.Commit.FlagChangedFilesKnown && any(strcmp(factsStartedLibrary.Commit.ChangedFiles, sprintf('labelEdits_%s.mat', vehicleID))));
assert(factsStartedLibrary.Flags.workingCopyWithChanges && factsStartedLibrary.Flags.workingCopyWithChangesKnown);
% (the library's flips change: that file, and no other, changed since)
libraryFlips = fcn_CarMesh3D_recordFaceFlips(libraryFolder);
twoFewer = struct('Points', libraryFlips.Points(1:end-2, :), 'Normals', libraryFlips.Normals(1:end-2, :), 'NumFaces', libraryFlips.NumFaces);
[~, writeInfo] = fcn_CarMesh3D_recordFaceFlips(libraryFolder, Flips=twoFewer, Who='TEST');
assert(writeInfo.FlagWritten);
factsLibraryMoved = fcn_CarMesh3D_processGather(demoFolder, LibraryFolder=libraryFolder);
changedFacts = diffOf(factsStartedLibrary, factsLibraryMoved);
assert(isequal(changedFacts, sort({'Library.Fingerprints.Flips', 'Library.ChangedSinceStart.Flips', 'Library.DiffersFromFolder.Flips', ...
    'Library.FolderFingerprint', 'Commit.FlagLibraryChanged', 'Commit.ChangedFiles', 'Flags.libraryUnchanged'})), 'changed: %s', strjoin(changedFacts, ', '));
assert(factsLibraryMoved.Library.ChangedSinceStart.Flips && factsLibraryMoved.Commit.FlagLibraryChanged);
assert(~factsLibraryMoved.Flags.libraryUnchanged && factsLibraryMoved.Flags.libraryUnchangedKnown);
assert(any(strcmp(factsLibraryMoved.Commit.ChangedFiles, sprintf('faceFlips_%s.mat', vehicleID))));
% (a file only this folder has, then a file only the library has: each
% changes its own list and no other fact)
fileID = fopen(fullfile(demoFolder, 'testNote.txt'), 'w');
fprintf(fileID, 'a file made by the test\n');
fclose(fileID);
factsNote = fcn_CarMesh3D_processGather(demoFolder, LibraryFolder=libraryFolder);
assert(isequal(diffOf(factsLibraryMoved, factsNote), {'Commit.ChangedFiles'}) && any(strcmp(factsNote.Commit.ChangedFiles, 'testNote.txt')));
fileID = fopen(fullfile(libraryFolder, 'testLibraryNote.txt'), 'w');
fprintf(fileID, 'a file made by the test\n');
fclose(fileID);
factsLibraryNote = fcn_CarMesh3D_processGather(demoFolder, LibraryFolder=libraryFolder);
% (a file added to the library is a change of the library: its folder
% fingerprint, of every file a commit carries, is another)
assert(isequal(diffOf(factsNote, factsLibraryNote), sort({'Commit.OnlyInLibrary', 'Library.FolderFingerprint'})) ...
    && isequal(factsLibraryNote.Commit.OnlyInLibrary, {'testLibraryNote.txt'}));
% (a library folder of another name is not this vehicle's: an error)
errorID = '';
try
    fcn_CarMesh3D_processGather(demoFolder, LibraryFolder=testRoot);
catch libraryError
    errorID = libraryError.identifier;
end
assert(strcmp(errorID, 'CarMesh3D:badInput'));
facts = factsStarted;
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the plain flags, known and not known, on stand-ins for a working copy and the library
figNum = 20014;
fprintf(1,'Figure %.0f: TEST case: the plain flags\n', figNum);
% (two empty folders of the vehicle's name stand in: the flags need only
% the records and the fingerprints, which are all '' here)
flagWork = fullfile(testRoot, 'flags', 'work', vehicleID);
flagLibrary = fullfile(testRoot, 'flags', 'lib', vehicleID);
mkdir(flagWork);
mkdir(flagLibrary);
isNotKnown = @(someFacts, name) ~someFacts.Flags.([name 'Known']) && ~someFacts.Flags.(name) && any(strcmp(someFacts.NotKnown(:, 1), ['Flags.' name 'Known']));
isKnown = @(someFacts, name, value) someFacts.Flags.([name 'Known']) && someFacts.Flags.(name) == value && ~any(strcmp(someFacts.NotKnown(:, 1), ['Flags.' name 'Known']));
% 1. nothing given, no start record: neither kind; nothing was compared
flagFacts = fcn_CarMesh3D_processGather(flagWork);
fcn_INTERNAL_checkShape(flagFacts);
assert(isKnown(flagFacts, 'inLibrary', false) && isKnown(flagFacts, 'isWorkingCopy', false) && isKnown(flagFacts, 'noMesh', true) && isKnown(flagFacts, 'meshExists', false));
assert(isNotKnown(flagFacts, 'libraryUnchanged') && isNotKnown(flagFacts, 'noWorkingCopy') && isKnown(flagFacts, 'workingCopyWithChanges', false));
% 2. the library given, no start record: a working copy with no changes;
% "library unchanged" NOT KNOWN (never true with nothing to compare with)
flagFacts = fcn_CarMesh3D_processGather(flagWork, LibraryFolder=flagLibrary);
fcn_INTERNAL_checkShape(flagFacts);
assert(isKnown(flagFacts, 'isWorkingCopy', true) && isKnown(flagFacts, 'inLibrary', false) && isKnown(flagFacts, 'noWorkingCopy', false));
assert(isNotKnown(flagFacts, 'libraryUnchanged') && isKnown(flagFacts, 'workingCopyWithChanges', false));
% 3. a start record that names one watched file only, the library
% unchanged: not every file was compared, so NOT KNOWN
[~, writeInfo] = fcn_CarMesh3D_recordRestedOn(flagWork, 'start', Fingerprints=struct('Labels', ''), Who='TEST');
assert(writeInfo.FlagWritten);
flagFacts = fcn_CarMesh3D_processGather(flagWork, LibraryFolder=flagLibrary);
fcn_INTERNAL_checkShape(flagFacts);
assert(isNotKnown(flagFacts, 'libraryUnchanged') && ~flagFacts.Commit.FlagLibraryChangedKnown && numel(flagFacts.Library.NotInStart) == 5);
assert(flagFacts.Library.ComparedWithStart.Labels && ~flagFacts.Library.ComparedWithStart.Flips);
whyNot = flagFacts.NotKnown{strcmp(flagFacts.NotKnown(:, 1), 'Flags.libraryUnchangedKnown'), 2};
assert(contains(whyNot, 'the start record does not cover every file a commit carries'));
% 4. a whole start record, no library given: a working copy (by its
% record); "library unchanged" and "with changes" NOT KNOWN
[~, writeInfo] = fcn_CarMesh3D_recordRestedOn(flagWork, 'start', Fingerprints=fcn_CarMesh3D_recordFingerprints(flagLibrary), Who='TEST');
assert(writeInfo.FlagWritten);
flagFacts = fcn_CarMesh3D_processGather(flagWork);
fcn_INTERNAL_checkShape(flagFacts);
assert(isKnown(flagFacts, 'isWorkingCopy', true) && isNotKnown(flagFacts, 'libraryUnchanged') && isNotKnown(flagFacts, 'workingCopyWithChanges'));
assert(isKnown(flagFacts, 'noWorkingCopy', false));
% 5. that start record (all six watched files, every one unchanged) and
% the library given: STILL NOT KNOWN. Six files are not every file a
% commit carries (ruling RL34); the six are a detail for the report.
flagFacts = fcn_CarMesh3D_processGather(flagWork, LibraryFolder=flagLibrary);
fcn_INTERNAL_checkShape(flagFacts);
assert(isNotKnown(flagFacts, 'libraryUnchanged') && isKnown(flagFacts, 'workingCopyWithChanges', false));
assert(flagFacts.Library.FlagKnown && isempty(flagFacts.Library.NotInStart) && ~flagFacts.Library.FlagFolderFingerprintKnown);
whyNot = flagFacts.NotKnown{strcmp(flagFacts.NotKnown(:, 1), 'Flags.libraryUnchangedKnown'), 2};
assert(contains(whyNot, 'the start record does not cover every file a commit carries'));
% 5b. a start record with the fingerprint of the whole library folder,
% the library unchanged: true, and known
wholeStart = fcn_CarMesh3D_recordFingerprints(flagLibrary);
wholeStart.Folder = getfield(fcn_CarMesh3D_recordFolderFingerprint(flagLibrary), 'Fingerprint'); %#ok<GFLD>
[~, writeInfo] = fcn_CarMesh3D_recordRestedOn(flagWork, 'start', Fingerprints=wholeStart, Who='TEST');
assert(writeInfo.FlagWritten && numel(wholeStart.Folder) == 64);
flagFacts = fcn_CarMesh3D_processGather(flagWork, LibraryFolder=flagLibrary);
fcn_INTERNAL_checkShape(flagFacts);
assert(isKnown(flagFacts, 'libraryUnchanged', true) && isKnown(flagFacts, 'workingCopyWithChanges', false));
% (the library given as the working folder itself is no library to
% compare with: not known, and by the conflict the kind is 'other')
flagFacts = fcn_CarMesh3D_processGather(flagWork, LibraryFolder=flagWork);
assert(isNotKnown(flagFacts, 'libraryUnchanged') && strcmp(flagFacts.Kind, 'other') && isKnown(flagFacts, 'isWorkingCopy', false));
% 6. a file that is NOT one of the six watched files is added to the
% library (a lamp-functions file): changed, false and known, though
% none of the six watched files changed
fileID = fopen(fullfile(flagLibrary, sprintf('lampFunctions_%s.csv', vehicleID)), 'w');
fprintf(fileID, 'Unit,Default,Source\n');
fclose(fileID);
flagFacts = fcn_CarMesh3D_processGather(flagWork, LibraryFolder=flagLibrary);
fcn_INTERNAL_checkShape(flagFacts);
assert(isKnown(flagFacts, 'libraryUnchanged', false));
assert(~any(cellfun(@(name) flagFacts.Library.ChangedSinceStart.(name), watchedNames)));
% (a file only the library has was removed from the working copy, or
% never reached it: that is a change of the working copy too)
assert(isequal(flagFacts.Commit.OnlyInLibrary, {sprintf('lampFunctions_%s.csv', vehicleID)}) && isempty(flagFacts.Commit.ChangedFiles));
assert(isKnown(flagFacts, 'workingCopyWithChanges', true));
% 7. a file in the working copy: with changes
fileID = fopen(fullfile(flagWork, 'testNote.txt'), 'w');
fprintf(fileID, 'a file made by the test\n');
fclose(fileID);
flagFacts = fcn_CarMesh3D_processGather(flagWork, LibraryFolder=flagLibrary);
assert(isKnown(flagFacts, 'workingCopyWithChanges', true));
% 8. the library's copy, with the working copy's folder given: there is one
flagFacts = fcn_CarMesh3D_processGather(flagLibrary, WorkingFolder=flagWork);
fcn_INTERNAL_checkShape(flagFacts);
assert(strcmp(flagFacts.Kind, 'library') && isKnown(flagFacts, 'inLibrary', true) && isKnown(flagFacts, 'isWorkingCopy', false));
assert(flagFacts.WorkingCopy.FlagGiven && flagFacts.WorkingCopy.FlagKnown && flagFacts.WorkingCopy.FlagExists && isKnown(flagFacts, 'noWorkingCopy', false));
assert(isKnown(flagFacts, 'workingCopyWithChanges', false) && isNotKnown(flagFacts, 'libraryUnchanged'));
% 9. ... with a working folder that is not there, in a parent folder
% that is: no working copy (and asking did not make the folder)
mkdir(fullfile(testRoot, 'flags', 'emptyWorking'));
noWorkYet = fullfile(testRoot, 'flags', 'emptyWorking', vehicleID);
flagFacts = fcn_CarMesh3D_processGather(flagLibrary, WorkingFolder=noWorkYet);
fcn_INTERNAL_checkShape(flagFacts);
assert(flagFacts.WorkingCopy.FlagGiven && ~flagFacts.WorkingCopy.FlagExists && flagFacts.WorkingCopy.FlagParentExists && flagFacts.WorkingCopy.FlagKnown);
assert(isKnown(flagFacts, 'noWorkingCopy', true) && isKnown(flagFacts, 'inLibrary', true));
assert(~isfolder(noWorkYet));
% 9b. ... with a working folder whose PARENT is not there either (a
% wrong path, a drive that is not connected): NOT KNOWN, never "none"
noSuchWork = fullfile(testRoot, 'flags', 'noSuchWork', vehicleID);
flagFacts = fcn_CarMesh3D_processGather(flagLibrary, WorkingFolder=noSuchWork);
fcn_INTERNAL_checkShape(flagFacts);
assert(flagFacts.WorkingCopy.FlagGiven && ~flagFacts.WorkingCopy.FlagExists && ~flagFacts.WorkingCopy.FlagParentExists && ~flagFacts.WorkingCopy.FlagKnown);
assert(isNotKnown(flagFacts, 'noWorkingCopy') && isKnown(flagFacts, 'inLibrary', true));
assert(~isfolder(fileparts(noSuchWork)));
% 10. ... with no working folder given: NOT KNOWN, never "none"
flagFacts = fcn_CarMesh3D_processGather(flagLibrary, LibraryFolder=flagLibrary);
fcn_INTERNAL_checkShape(flagFacts);
assert(isKnown(flagFacts, 'inLibrary', true) && isNotKnown(flagFacts, 'noWorkingCopy') && ~flagFacts.WorkingCopy.FlagKnown);
% (the working folder given changes only the facts about it)
changedFacts = diffOf(fcn_CarMesh3D_processGather(demoFolder), fcn_CarMesh3D_processGather(demoFolder, WorkingFolder=demoFolder));
assert(all(startsWith(changedFacts, 'WorkingCopy.') | strcmp(changedFacts, 'NotKnown') | strcmp(changedFacts, 'KindFrom')), 'changed: %s', strjoin(changedFacts, ', '));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a gate answer changes that gate's answer facts, and no other gate's
figNum = 20010;
fprintf(1,'Figure %.0f: TEST case: a gate answer\n', figNum);
[~, ~, writeInfo] = fcn_CarMesh3D_recordAnswers(demoFolder, Key='lampsAndGlass', Answer='No', Fingerprint=repmat('cd', 1, 32), Who='TEST');
assert(writeInfo.FlagWritten, 'not written: %s', writeInfo.Refused);
factsAnswered = fcn_CarMesh3D_processGather(demoFolder);
changedFacts = diffOf(facts, factsAnswered);
allowedFacts = {'Gate(1).Answer', 'Gate(1).AnswerFingerprint', 'Gate(1).Who', 'Gate(1).When', 'AnswerKeys', 'Review.FlagRestedOnMatches', ...
    'Files.Exists.Answers', 'Files.Readable.Answers'};
assert(all(ismember(changedFacts, allowedFacts)) && all(ismember({'Gate(1).AnswerFingerprint', 'Gate(1).Who'}, changedFacts)), 'changed: %s', strjoin(changedFacts, ', '));
assert(strcmp(factsAnswered.Gate(1).Answer, 'No') && strcmp(factsAnswered.Gate(1).AnswerFingerprint, repmat('cd', 1, 32)) && strcmp(factsAnswered.Gate(1).Who, 'TEST'));
assert(~isempty(factsAnswered.Gate(1).When) && any(strcmp(factsAnswered.AnswerKeys, 'lampsAndGlass')));
% (the second gate's answer)
[~, ~, writeInfo] = fcn_CarMesh3D_recordAnswers(demoFolder, Key='faceDirections', Answer='Yes', Fingerprint=repmat('ef', 1, 32), Who='TEST');
assert(writeInfo.FlagWritten, 'not written: %s', writeInfo.Refused);
factsAnsweredTwo = fcn_CarMesh3D_processGather(demoFolder);
changedFacts = diffOf(factsAnswered, factsAnsweredTwo);
assert(all(ismember(changedFacts, strrep(allowedFacts, 'Gate(1)', 'Gate(2)'))), 'changed: %s', strjoin(changedFacts, ', '));
assert(strcmp(factsAnsweredTwo.Gate(2).Answer, 'Yes') && strcmp(factsAnsweredTwo.Gate(2).AnswerFingerprint, repmat('ef', 1, 32)));
% (the answer is given as saved, whatever its fingerprint: no fact judges it)
fprintf(1, 'One full call (a few seconds)...\n');
factsAnsweredFull = fcn_CarMesh3D_processGather(demoFolder, Depth='full');
assert(factsAnsweredFull.Gate(2).Ran && ~strcmp(factsAnsweredFull.Gate(2).Fingerprint, factsAnsweredFull.Gate(2).AnswerFingerprint) ...
    && strcmp(factsAnsweredFull.Gate(2).Answer, 'Yes'));
assert(isequaln(fcn_INTERNAL_quickPart(factsAnsweredFull), fcn_INTERNAL_quickPart(factsAnsweredTwo)));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the journal's content is in no fact
figNum = 20011;
fprintf(1,'Figure %.0f: TEST case: the journal''s content is in no fact\n', figNum);
% (the journal now holds the lines of this script's writes; a full
% gathering with the library given, searched for each of its lines)
journal = fcn_CarMesh3D_recordJournal(demoFolder);
journalLines = strtrim(splitlines(string(fileread(fullfile(demoFolder, sprintf('meshHistory_%s.csv', vehicleID))))));
journalLines = journalLines(strlength(journalLines) > 20);
journalDetails = strtrim(string(journal.Details));
journalDetails = journalDetails(strlength(journalDetails) > 10);
assert(numel(journalLines) >= 5 && numel(journalDetails) >= 5);   % (the test has something to look for)
factsLast = fcn_CarMesh3D_processGather(demoFolder, LibraryFolder=libraryFolder, Depth='full');
factsText = fcn_INTERNAL_allText(factsLast);
assert(contains(factsText, factsLast.Fingerprints.Labels) && contains(factsText, 'lampsAndGlass'));   % (the search does see the facts' text)
for ithLine = 1:numel(journalLines)
    assert(~contains(factsText, journalLines(ithLine)), 'A journal line is in the facts: %s', journalLines(ithLine));
end
for ithLine = 1:numel(journalDetails)
    assert(~contains(factsText, journalDetails(ithLine)), 'A journal line''s details are in the facts: %s', journalDetails(ithLine));
end
% (the journal is there and readable: that much the facts do say)
assert(factsLast.Files.Exists.Journal && factsLast.Files.Readable.Journal);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a file that is there and cannot be read is "not known", never zero or "none" (ruling RL38)
figNum = 20017;
fprintf(1,'Figure %.0f: TEST case: files that cannot be read\n', figNum);
% (a folder whose edits, flips, answers and three records are each a file
% of bytes that are no MAT file, and whose script is a file of no bytes)
damagedFolder = fullfile(testRoot, 'damaged', vehicleID);
mkdir(fullfile(damagedFolder, 'checks'));
damagedNames = {sprintf('labelEdits_%s.mat', vehicleID), sprintf('faceFlips_%s.mat', vehicleID), sprintf('workingCopyStart_%s.mat', vehicleID), ...
    fullfile('checks', sprintf('review_%s.mat', vehicleID)), fullfile('checks', sprintf('buildInputs_%s.mat', vehicleID)), ...
    fullfile('checks', sprintf('flipsRestedOn_%s.mat', vehicleID))};
for ithName = 1:numel(damagedNames)
    fileID = fopen(fullfile(damagedFolder, damagedNames{ithName}), 'w');
    fwrite(fileID, uint8([0 1 2 255 254 77 13 10 5]));
    fclose(fileID);
end
fclose(fopen(fullfile(damagedFolder, sprintf('script_CarMesh3D_vehicle_%s.m', vehicleID)), 'w'));
factsDamaged = fcn_CarMesh3D_processGather(damagedFolder);
fcn_INTERNAL_checkShape(factsDamaged);
% (the label edits: there, not readable, the counts not known)
assert(factsDamaged.LabelEdits.Exists && ~factsDamaged.LabelEdits.Readable && ~factsDamaged.LabelEdits.FlagKnown ...
    && isnan(factsDamaged.LabelEdits.NumEdits) && isnan(factsDamaged.LabelEdits.NumEmptyFilter));
% (the face flips)
assert(factsDamaged.FaceFlips.Exists && ~factsDamaged.FaceFlips.Readable && ~factsDamaged.FaceFlips.FlagNumSavedKnown && isnan(factsDamaged.FaceFlips.NumSaved));
% (the answers: no gate answer, no key and no approval may be read from them)
assert(factsDamaged.Answers.Exists && ~factsDamaged.Answers.Readable && ~factsDamaged.Answers.FlagKnown && isempty(factsDamaged.AnswerKeys) ...
    && ~factsDamaged.Review.FlagApproved && ~factsDamaged.Review.FlagRestedOnKnown);
% (and no review question's fingerprint is given: no entry, RL78)
assert(isempty(factsDamaged.Review.QuestionFingerprints));
% (the two rested-on records: damaged is "not known", not "no record")
assert(factsDamaged.RestedOn.FlipsExists && ~factsDamaged.RestedOn.FlipsReadable && ~factsDamaged.RestedOn.FlagFlipsKnown && isempty(factsDamaged.RestedOn.Flips));
assert(factsDamaged.RestedOn.StartExists && ~factsDamaged.RestedOn.StartReadable && ~factsDamaged.RestedOn.FlagStartKnown && isempty(factsDamaged.RestedOn.Start));
assert(~factsDamaged.FaceFlips.FlagRecordIsCurrentKnown && ~factsDamaged.FaceFlips.FlagRecordIsCurrent);
% (the build record)
assert(factsDamaged.BuildRecordExists && isempty(factsDamaged.BuildRecord) && ~factsDamaged.FlagBuildRecordKnown);
% (the script of no bytes: it has no fingerprint, and that is said)
assert(~factsDamaged.FlagFingerprintsKnown && any(strcmp(factsDamaged.FingerprintsUnreadable, 'Script')) && isempty(factsDamaged.Fingerprints.Script));
% (each has its row in NotKnown)
assert(all(ismember({'LabelEdits.FlagKnown', 'FaceFlips.FlagNumSavedKnown', 'Answers.FlagKnown', 'RestedOn.FlagFlipsKnown', 'RestedOn.FlagStartKnown', ...
    'FaceFlips.FlagRecordIsCurrentKnown', 'FlagBuildRecordKnown', 'FlagFingerprintsKnown'}, factsDamaged.NotKnown(:, 1))));
% (a start record that cannot be read, with the library given: "library
% unchanged" is not known)
damagedLibrary = fullfile(testRoot, 'damaged', 'lib', vehicleID);
mkdir(damagedLibrary);
factsDamaged = fcn_CarMesh3D_processGather(damagedFolder, LibraryFolder=damagedLibrary);
assert(~factsDamaged.Flags.libraryUnchangedKnown && ~factsDamaged.Flags.libraryUnchanged && ~factsDamaged.Library.FlagKnown);

% (a vehicle with its meshes, whose edits and flips cannot be read: a
% third demo copy. Neither gate's check has run, ruling RL36: the labeled
% mesh would lack the saved edits, and the saved flips cannot be applied)
fprintf(1, 'A third demo copy, and one full call (a few seconds)...\n');
brokenFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=fullfile(testRoot, 'broken'), FigNum=-1);
brokenFolder = brokenFiles.Folder;
assert(startsWith(lower(brokenFolder), canonicalRoot) && ~strcmpi(brokenFolder, realFolder));
% (first, on that copy while it is whole: a record that says the stage-1
% cache was made from other flips. The cache is used all the same, both
% checks run, and the facts say which input differs. Provisional, Q180.)
fprintf(1, 'Two more full calls on it (about 30 seconds)...\n');
brokenNow = fcn_CarMesh3D_recordFingerprints(brokenFolder);
[~, restedInfo] = fcn_CarMesh3D_recordRestedOn(brokenFolder, 'stage1', Fingerprints=struct('Flips', repmat('0', 1, 64), ...
    'RawMesh', brokenNow.RawMesh, 'Script', brokenNow.Script, 'Parameters', brokenNow.Parameters));
assert(restedInfo.FlagWritten, 'The stage-1 record was not written: %s', restedInfo.Refused);
factsOtherFlips = fcn_CarMesh3D_processGather(brokenFolder, Depth='full');
fcn_INTERNAL_checkShape(factsOtherFlips);
assert(factsOtherFlips.Stage1Cache.FlagKnown && factsOtherFlips.Stage1Cache.FlagInputsDiffer && isequal(factsOtherFlips.Stage1Cache.InputsThatDiffer, {'Flips'}));
assert(strcmp(factsOtherFlips.Files.MeshForms.Stage1.Base, 'stage1') && ~factsOtherFlips.Files.MeshForms.Stage1.FlagFallback ...
    && strcmp(factsOtherFlips.Files.MeshForms.Labeled.Base, 'stage1') && ~factsOtherFlips.Files.MeshForms.Labeled.FlagFallback);
assert(all([factsOtherFlips.Gate.Ran]) && factsOtherFlips.LabelFingerprintsKnown && ~isnan(factsOtherFlips.FaceFlips.NumMissing));
assert(~any(strcmp(factsOtherFlips.NotKnown(:, 1), 'Stage1Cache.FlagKnown')));
% (ruling RL89: the same flips saved in the other order turn the same
% faces, so the assessment's fingerprint is the same; the flips file's own
% fingerprint is another, and so is gate 2's, which is of the assessment's,
% the covers' and the flips file's. A flip taken away on a cache that
% already holds it turns no face either: only the file's fingerprint
% shows such a change.)
fprintf(1, 'The same flips in the other order, and one more full call (about 20 seconds)...\n');
assessBefore = fcn_CarMesh3D_assess_faceDirections(brokenFolder, Mode='fingerprint', FigNum=-1);
brokenFlips = fcn_CarMesh3D_recordFaceFlips(brokenFolder);
assert(size(brokenFlips.Points, 1) >= 2, 'This case needs a vehicle with two face flips or more.');
[~, flipsWrite] = fcn_CarMesh3D_recordFaceFlips(brokenFolder, Flips=struct('Points', flipud(brokenFlips.Points), ...
    'Normals', flipud(brokenFlips.Normals), 'NumFaces', brokenFlips.NumFaces), Who='TEST');
assert(flipsWrite.FlagWritten, 'The flips were not written: %s', flipsWrite.Refused);
assessAfter = fcn_CarMesh3D_assess_faceDirections(brokenFolder, Mode='fingerprint', FigNum=-1);
factsReordered = fcn_CarMesh3D_processGather(brokenFolder, Depth='full');
assert(strcmp(assessAfter.Fingerprint, assessBefore.Fingerprint), 'The same flips in another order turned other faces.');
assert(~strcmp(factsReordered.Fingerprints.Flips, factsOtherFlips.Fingerprints.Flips) && strcmp(factsReordered.LabelFingerprints.Covers, factsOtherFlips.LabelFingerprints.Covers));
assert(factsReordered.Gate(2).Ran && ~strcmp(factsReordered.Gate(2).Fingerprint, factsOtherFlips.Gate(2).Fingerprint));
assert(strcmp(factsReordered.Gate(2).Fingerprint, fcn_CarMesh3D_fingerprint(assessAfter.Fingerprint, factsReordered.LabelFingerprints.Covers, factsReordered.Fingerprints.Flips)));
% (and the same flips saved once more write no file: nothing moves)
[~, flipsWrite] = fcn_CarMesh3D_recordFaceFlips(brokenFolder, Flips=struct('Points', flipud(brokenFlips.Points), ...
    'Normals', flipud(brokenFlips.Normals), 'NumFaces', brokenFlips.NumFaces), Who='SOMEONE ELSE');
flipsAgain = fcn_CarMesh3D_recordFingerprints(brokenFolder);
assert(~flipsWrite.FlagWritten && strcmp(flipsAgain.Flips, factsReordered.Fingerprints.Flips));
% (then the label edits alone cannot be read: gate 2's check still runs,
% on the stage-1 mesh with the flips, but the covers are not known, so
% gate 2's fingerprint, which is of both, is not given: ruling RL87)
fileID = fopen(fullfile(brokenFolder, damagedNames{1}), 'w');
fwrite(fileID, uint8([0 1 2 255 254 77 13 10 5]));
fclose(fileID);
factsNoCovers = fcn_CarMesh3D_processGather(brokenFolder, Depth='full');
fcn_INTERNAL_checkShape(factsNoCovers);
assert(~factsNoCovers.LabelFingerprintsKnown && ~factsNoCovers.Gate(1).Ran);
assert(factsNoCovers.Gate(2).Ran && isempty(factsNoCovers.Gate(2).Fingerprint) && ~isempty(factsNoCovers.Gate(2).CheckText));
assert(any(strcmp(factsNoCovers.NotKnown(:, 1), 'Gate(2).Fingerprint')));
for ithName = 1:2
    fileID = fopen(fullfile(brokenFolder, damagedNames{ithName}), 'w');
    fwrite(fileID, uint8([0 1 2 255 254 77 13 10 5]));
    fclose(fileID);
end
factsBroken = fcn_CarMesh3D_processGather(brokenFolder, Depth='full');
fcn_INTERNAL_checkShape(factsBroken);
assert(~any([factsBroken.Gate.Ran]) && ~any([factsBroken.Gate.Pass]) && ~any([factsBroken.Gate.FlagSkipped]) && ~any(cellfun(@isempty, {factsBroken.Gate.Problem})));
assert(contains(factsBroken.Gate(2).Problem, 'flips'));
assert(~factsBroken.LabelFingerprintsKnown && isnan(factsBroken.FaceFlips.NumMissing) && ~factsBroken.Lamps.FlagUnitsKnown);
assert(all(ismember({'Gate(1).Ran', 'Gate(2).Ran', 'LabelFingerprintsKnown', 'FaceFlips.NumMissing'}, factsBroken.NotKnown(:, 1))));
% (the built mesh is whole: what rests on it alone is still known)
assert(factsBroken.Lamps.FlagCountsKnown && factsBroken.Flags.meshExists);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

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
fastFacts = fcn_CarMesh3D_processGather(demoFolder, FigNum=[]);
assert(isequaln(fastFacts, factsAnsweredTwo));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
fastFacts = fcn_CarMesh3D_processGather(demoFolder, LibraryFolder=libraryFolder, Depth='full', FigNum=-1);
assert(isequaln(fastFacts, factsLast));
assert(isequaln(fcn_CarMesh3D_processGather(demoFolder, FigNum=-1), factsAnsweredTwo));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Fast mode still checks the folder and the depth - NO FIGURE, FAST MODE
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode, a folder that is missing or empty and a wrong depth are errors\n',figNum);
badFolders = {'', filesep, '2031_NoSuch_Vehicle_Anywhere', fullfile(testRoot, 'noSuchFolder', vehicleID)};
for ithFolder = 1:numel(badFolders)
    errorID = '';
    try
        fcn_CarMesh3D_processGather(badFolders{ithFolder}, FigNum=-1);
    catch folderError
        errorID = folderError.identifier;
    end
    assert(strcmp(errorID, 'CarMesh3D:noFolder'), 'Folder "%s": no error, or another: "%s"', badFolders{ithFolder}, errorID);
end
assert(~isfolder(fullfile(testRoot, 'noSuchFolder')));
errorID = '';
try
    fcn_CarMesh3D_processGather(demoFolder, Depth='deep', FigNum=-1);
catch depthError
    errorID = depthError.identifier;
end
assert(strcmp(errorID, 'CarMesh3D:badInput'));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Nothing left behind, and the real vehicle untouched
fprintf(1, 'Reading every file of the real vehicle''s folder again (a few seconds)...\n');
realAfter = fcn_INTERNAL_snapshot(realFolder);
assert(isempty(fcn_INTERNAL_changedFiles(realBefore, realAfter)), 'A file of the real vehicle changed.');
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);
assert(numel(timerfindall) == numTimersBefore);
assert(isequal(path, pathBefore));
fprintf(1, 'Left in place (not removed): %s\n', testRoot);

%% BUG cases
% (none)

%% Fail conditions
if 1==0
    %% The folder does not exist
    fcn_CarMesh3D_processGather('Z:\noSuchFolder\2009_Honda_Fit_Sport');

    %% A depth that is not known
    fcn_CarMesh3D_processGather(demoFolder, Depth='deep');

    %% A library folder that is another vehicle's
    fcn_CarMesh3D_processGather(demoFolder, LibraryFolder=testRoot);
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

%% fcn_INTERNAL_checkShape
function fcn_INTERNAL_checkShape(facts)
% Every field of the facts is there, in the order of the function's
% header, each with its class and size. An error names the field.
isText = @(value) ischar(value) && (isrow(value) || isempty(value));
isFlag = @(value) islogical(value) && isscalar(value);
isCount = @(value) isnumeric(value) && isscalar(value);
isNames = @(value) iscellstr(value) && size(value, 1) == 1 && ismatrix(value); %#ok<ISCLSTR>
isRecord = @(value) (isnumeric(value) && isempty(value)) || (isstruct(value) && isscalar(value));
fileNames = {'Script', 'Parameters', 'RawMesh', 'LabelEdits', 'FaceFlips', 'LampFunctions', 'LampSources', ...
    'Mesh', 'Levels', 'Outline', 'Journal', 'Answers', 'BuildRecord', 'Stage1'};
watchedNames = {'Labels', 'Flips', 'Script', 'Parameters', 'RawMesh', 'Mesh'};

assert(isstruct(facts) && isscalar(facts));
topFields = {'Kind', 'KindFrom', 'ID', 'Folder', 'SetAsideTime', 'Depth', 'FlagSteady', 'Files', 'Stage1Cache', 'Fingerprints', 'FingerprintsUnreadable', ...
    'FlagFingerprintsKnown', 'BuildRecord', 'BuildRecordExists', 'FlagBuildRecordKnown', ...
    'ScriptReplaysFlips', 'ScriptFromBodyStyle', 'FlagScriptFactsKnown', 'Script', 'RawMeshNote', 'RawMeshExpectedKnown', 'LabelEdits', ...
    'LabelFingerprintsKnown', 'LabelFingerprints', 'FaceFlips', 'RestedOn', 'Answers', 'Gate', 'Lamps', 'Review', ...
    'AnswerKeys', 'Commit', 'Library', 'WorkingCopy', 'Flags', 'NotKnown'};
assert(isequal(fieldnames(facts)', topFields), 'The facts'' fields are: %s', strjoin(fieldnames(facts)', ', '));

assert(any(strcmp(facts.Kind, {'library', 'working', 'setAside', 'other'})));
for name = {'KindFrom', 'ID', 'Folder', 'SetAsideTime', 'RawMeshNote'}
    assert(isText(facts.(name{1})), name{1});
end
assert(~isempty(facts.KindFrom) && ~isempty(facts.ID) && ~isempty(facts.Folder));
assert(any(strcmp(facts.Depth, {'quick', 'full'})));
for name = {'FlagSteady', 'FlagFingerprintsKnown', 'BuildRecordExists', 'FlagBuildRecordKnown', 'ScriptReplaysFlips', 'ScriptFromBodyStyle', ...
        'FlagScriptFactsKnown', 'RawMeshExpectedKnown', 'LabelFingerprintsKnown'}
    assert(isFlag(facts.(name{1})), name{1});
end
assert(isNames(facts.FingerprintsUnreadable) && (facts.FlagFingerprintsKnown || ~isempty(facts.FingerprintsUnreadable) || strcmp(facts.Kind, 'setAside')));
% (a watched file that could not be read has no fingerprint)
assert(all(cellfun(@(name) isempty(facts.Fingerprints.(name)), facts.FingerprintsUnreadable)));
% (whether the raw mesh should be in the folder: never known when it is not there)
assert(facts.RawMeshExpectedKnown == facts.Files.Exists.RawMesh);
% (a build record that is not known is [], and its file is there)
assert(facts.FlagBuildRecordKnown || strcmp(facts.Kind, 'setAside') || (isempty(facts.BuildRecord) && facts.BuildRecordExists));
scriptFields = {'FlagRead', 'FlagHoldsFlipCall', 'FlagFromBodyStyle', 'FlagFromBodyStyleKnown', 'Fingerprint'};
assert(isequal(fieldnames(facts.Script)', scriptFields) && all(cellfun(@(name) isFlag(facts.Script.(name)), scriptFields(1:4))) && isText(facts.Script.Fingerprint));
% (not known: both script facts are false, never a guess)
assert(facts.FlagScriptFactsKnown || (~facts.ScriptReplaysFlips && ~facts.ScriptFromBodyStyle));

% Files: the fourteen files, as fcn_CarMesh3D_recordFiles names them (so
% the function's own list of them is checked against layer 1's)
assert(isequal(fieldnames(facts.Files)', {'Exists', 'Readable', 'Checked', 'MeshForms'}));
layerOneFiles = fcn_CarMesh3D_recordFiles(tempdir);   % (any folder that exists: only the field names are used)
assert(isequal(fieldnames(layerOneFiles.Exists)', fileNames));
for name = {'Exists', 'Readable', 'Checked'}
    assert(isequal(fieldnames(facts.Files.(name{1}))', fileNames), name{1});
end
assert(all(cellfun(@(name) isFlag(facts.Files.Exists.(name)) && isFlag(facts.Files.Readable.(name)) && isText(facts.Files.Checked.(name)), fileNames)));
assert(isequal(fieldnames(facts.Files.MeshForms)', {'Raw', 'Stage1', 'Built', 'Labeled', 'Display'}));
for name = {'Raw', 'Stage1', 'Built', 'Labeled', 'Display'}
    oneForm = facts.Files.MeshForms.(name{1});
    assert(isequal(fieldnames(oneForm)', {'FlagAsked', 'FlagMesh', 'Base', 'FlagFallback', 'Reason', 'BuildRecord'}));
    assert(isFlag(oneForm.FlagAsked) && isFlag(oneForm.FlagMesh) && isText(oneForm.Base) && isFlag(oneForm.FlagFallback) && isText(oneForm.Reason) ...
        && isText(oneForm.BuildRecord), name{1});
end
% (whether the stage-1 cache was made from what the folder holds now:
% known only when the 'stage1' form was asked for; inputs are named
% exactly when they differ. Provisional, Q180.)
assert(isequal(fieldnames(facts.Stage1Cache)', {'FlagKnown', 'FlagInputsDiffer', 'InputsThatDiffer'}));
assert(isFlag(facts.Stage1Cache.FlagKnown) && isFlag(facts.Stage1Cache.FlagInputsDiffer) && isNames(facts.Stage1Cache.InputsThatDiffer));
assert(facts.Stage1Cache.FlagInputsDiffer == ~isempty(facts.Stage1Cache.InputsThatDiffer) && (facts.Stage1Cache.FlagKnown || ~facts.Stage1Cache.FlagInputsDiffer));
assert(all(ismember(facts.Stage1Cache.InputsThatDiffer, {'Flips', 'RawMesh', 'Script', 'Parameters'})));
assert(~facts.Stage1Cache.FlagKnown || facts.Files.MeshForms.Stage1.FlagAsked);

assert(isequal(fieldnames(facts.Fingerprints)', watchedNames) && all(cellfun(@(name) isText(facts.Fingerprints.(name)), watchedNames)));
assert(isRecord(facts.BuildRecord));
% (each count and record with its reader's Exists and Readable; what is
% not known is NaN or [], never zero or a guess: ruling RL38)
assert(isequal(fieldnames(facts.LabelEdits)', {'Exists', 'Readable', 'FlagKnown', 'NumEdits', 'NumEmptyFilter'}));
assert(isFlag(facts.LabelEdits.Exists) && isFlag(facts.LabelEdits.Readable) && isFlag(facts.LabelEdits.FlagKnown) ...
    && isCount(facts.LabelEdits.NumEdits) && isCount(facts.LabelEdits.NumEmptyFilter));
assert(facts.LabelEdits.FlagKnown == ~isnan(facts.LabelEdits.NumEdits) && facts.LabelEdits.FlagKnown == ~isnan(facts.LabelEdits.NumEmptyFilter));
assert(isequal(fieldnames(facts.LabelFingerprints)', {'Covers', 'Names'}) && isText(facts.LabelFingerprints.Covers) && isText(facts.LabelFingerprints.Names));
assert(facts.LabelFingerprintsKnown == ~isempty(facts.LabelFingerprints.Covers) && facts.LabelFingerprintsKnown == ~isempty(facts.LabelFingerprints.Names));
assert(isequal(fieldnames(facts.FaceFlips)', {'Exists', 'Readable', 'FlagNumSavedKnown', 'NumSaved', 'NumMissing', 'CoversFingerprint', ...
    'FlagRecordIsCurrent', 'FlagRecordIsCurrentKnown'}));
assert(isFlag(facts.FaceFlips.Exists) && isFlag(facts.FaceFlips.Readable) && isFlag(facts.FaceFlips.FlagNumSavedKnown) && isCount(facts.FaceFlips.NumSaved) ...
    && isCount(facts.FaceFlips.NumMissing) && isText(facts.FaceFlips.CoversFingerprint) && isFlag(facts.FaceFlips.FlagRecordIsCurrent) ...
    && isFlag(facts.FaceFlips.FlagRecordIsCurrentKnown));
assert(facts.FaceFlips.FlagNumSavedKnown == ~isnan(facts.FaceFlips.NumSaved));
assert(facts.FaceFlips.FlagRecordIsCurrentKnown || ~facts.FaceFlips.FlagRecordIsCurrent);
assert(isequal(fieldnames(facts.RestedOn)', {'Flips', 'FlipsExists', 'FlipsReadable', 'FlagFlipsKnown', 'Start', 'StartExists', 'StartReadable', 'FlagStartKnown'}));
assert(isRecord(facts.RestedOn.Flips) && isRecord(facts.RestedOn.Start));
assert(all(cellfun(@(name) isFlag(facts.RestedOn.(name)), {'FlipsExists', 'FlipsReadable', 'FlagFlipsKnown', 'StartExists', 'StartReadable', 'FlagStartKnown'})));
% (a record is given exactly when its file is there and readable)
assert(isstruct(facts.RestedOn.Flips) == (facts.RestedOn.FlipsExists && facts.RestedOn.FlipsReadable));
assert(isstruct(facts.RestedOn.Start) == (facts.RestedOn.StartExists && facts.RestedOn.StartReadable));
assert(isequal(fieldnames(facts.Answers)', {'Exists', 'Readable', 'FlagKnown'}) && isFlag(facts.Answers.Exists) && isFlag(facts.Answers.Readable) && isFlag(facts.Answers.FlagKnown));
% (answers not known: no answer, no key and no approval is given)
assert(facts.Answers.FlagKnown || (isempty(facts.AnswerKeys) && ~facts.Review.FlagApproved && all(cellfun(@isempty, {facts.Gate.Answer}))));

% Gate: 1 x 2
gateFields = {'Key', 'Ran', 'Pass', 'CheckText', 'Fingerprint', 'Answer', 'AnswerFingerprint', 'Who', 'When', 'FlagSkipped', 'Problem', 'Note'};
assert(isstruct(facts.Gate) && isequal(size(facts.Gate), [1 2]) && isequal(fieldnames(facts.Gate)', gateFields));
assert(isequal({facts.Gate.Key}, {'lampsAndGlass', 'faceDirections'}));
for ithGate = 1:2
    gate = facts.Gate(ithGate);
    assert(isFlag(gate.Ran) && isFlag(gate.Pass) && isFlag(gate.FlagSkipped));
    assert(all(cellfun(@(name) isText(gate.(name)), {'CheckText', 'Fingerprint', 'Answer', 'AnswerFingerprint', 'Who', 'When', 'Problem', 'Note'})));
    % (a check ran, or was skipped for the depth, or says why not; never two)
    assert(nnz([gate.Ran, gate.FlagSkipped, ~isempty(gate.Problem)]) <= 1);
    assert(gate.Ran || (~gate.Pass && isempty(gate.CheckText) && isempty(gate.Fingerprint)));
end
% (gate 1's check gives its fingerprint whenever it ran. Gate 2's is of
% its check and of the covers, ruling RL87: given exactly when the check
% ran and the covers' fingerprint is known)
assert(~facts.Gate(1).Ran || numel(facts.Gate(1).Fingerprint) == 64);
assert((numel(facts.Gate(2).Fingerprint) == 64) == (facts.Gate(2).Ran && facts.LabelFingerprintsKnown && ~any(strcmp(facts.FingerprintsUnreadable, 'Flips'))) ...
    && any(numel(facts.Gate(2).Fingerprint) == [0 64]));

assert(isequal(fieldnames(facts.Lamps)', {'FlagCountsKnown', 'NumLampFaces', 'NumWithoutKind', 'FlagEveryLampHasKind', 'CountsMeshForm', ...
    'FlagUnitsKnown', 'UnitsFromLabels', 'UnitsInFile'}));
assert(isFlag(facts.Lamps.FlagCountsKnown) && isCount(facts.Lamps.NumLampFaces) && isCount(facts.Lamps.NumWithoutKind) ...
    && isFlag(facts.Lamps.FlagEveryLampHasKind) && isText(facts.Lamps.CountsMeshForm) ...
    && isFlag(facts.Lamps.FlagUnitsKnown) && isNames(facts.Lamps.UnitsFromLabels) && isNames(facts.Lamps.UnitsInFile));
% (counts not known: NaN, and no "every lamp has a kind")
assert(facts.Lamps.FlagCountsKnown == ~isnan(facts.Lamps.NumLampFaces) && facts.Lamps.FlagCountsKnown == ~isnan(facts.Lamps.NumWithoutKind));
assert(facts.Lamps.FlagCountsKnown || (~facts.Lamps.FlagEveryLampHasKind && isempty(facts.Lamps.CountsMeshForm)));
reviewFields = {'FlagApproved', 'NumReviewAnswered', 'FlagAnswersMatch', 'FlagAnswersMatchKnown', 'NotKnownChecks', 'MeshForm', 'FlagSkipped', ...
    'FlagRestedOnMatches', 'FlagRestedOnKnown', 'QuestionFingerprints'};
assert(isequal(fieldnames(facts.Review)', reviewFields));
% (ruling RL78: the fingerprint an answer to each review question would
% rest on now. One row of entries, each known with a fingerprint and no
% reason, or not known with a reason and no fingerprint; no entry unless
% the review's checks were run, which needs depth 'full'; no question twice)
questions = facts.Review.QuestionFingerprints;
assert(isstruct(questions) && size(questions, 1) == 1 && ismatrix(questions));
assert(isequal(fieldnames(questions)', {'Assessment', 'Key', 'FlagKnown', 'Fingerprint', 'Reason'}));
assert(isempty(questions) || (strcmp(facts.Depth, 'full') && strcmp(facts.Review.MeshForm, 'display')), 'Review.QuestionFingerprints has entries, and the checks were not run');
for ithQuestion = 1:numel(questions)
    oneQuestion = questions(ithQuestion);
    assert(isText(oneQuestion.Assessment) && isText(oneQuestion.Key) && ~isempty(oneQuestion.Assessment) && ~isempty(oneQuestion.Key), 'Review.QuestionFingerprints(%d): its keys', ithQuestion);
    assert(isFlag(oneQuestion.FlagKnown) && isText(oneQuestion.Fingerprint) && isText(oneQuestion.Reason), 'Review.QuestionFingerprints(%d): its classes', ithQuestion);
    assert(oneQuestion.FlagKnown == ~isempty(oneQuestion.Fingerprint) && oneQuestion.FlagKnown == isempty(oneQuestion.Reason), ...
        'Review.QuestionFingerprints(%d): known, fingerprint and reason disagree', ithQuestion);
end
assert(numel(unique(strcat({questions.Assessment}, ':', {questions.Key}))) == numel(questions));
assert(all(cellfun(@(name) isFlag(facts.Review.(name)), {'FlagApproved', 'FlagAnswersMatch', 'FlagAnswersMatchKnown', 'FlagSkipped', 'FlagRestedOnMatches', 'FlagRestedOnKnown'})));
assert(isCount(facts.Review.NumReviewAnswered) && isNames(facts.Review.NotKnownChecks) && any(strcmp(facts.Review.MeshForm, {'', 'display'})));
assert(facts.Review.FlagAnswersMatchKnown || ~facts.Review.FlagAnswersMatch || ~isempty(facts.Review.NotKnownChecks));
assert(isNames(facts.AnswerKeys));
assert(isequal(fieldnames(facts.Commit)', {'ChangedFiles', 'OnlyInLibrary', 'Unreadable', 'FlagChangedFilesKnown', 'FlagLibraryChanged', 'FlagLibraryChangedKnown'}));
assert(isNames(facts.Commit.ChangedFiles) && isNames(facts.Commit.OnlyInLibrary) && isNames(facts.Commit.Unreadable) && isFlag(facts.Commit.FlagChangedFilesKnown) ...
    && isFlag(facts.Commit.FlagLibraryChanged) && isFlag(facts.Commit.FlagLibraryChangedKnown));
assert(facts.Commit.FlagChangedFilesKnown || (isempty(facts.Commit.ChangedFiles) && isempty(facts.Commit.OnlyInLibrary)));
assert(facts.Commit.FlagLibraryChangedKnown || ~facts.Commit.FlagLibraryChanged);
% (only a working copy is compared with the library)
assert(~facts.Commit.FlagChangedFilesKnown || strcmp(facts.Kind, 'working'));
assert(isequal(fieldnames(facts.Library)', {'FlagGiven', 'FlagSameAsFolder', 'FlagKnown', 'Folder', 'Fingerprints', 'FingerprintsUnreadable', ...
    'ChangedSinceStart', 'ComparedWithStart', 'DiffersFromFolder', 'NotInStart', 'FolderFingerprintAtStart', 'FolderFingerprint', 'FlagFolderFingerprintKnown'}));
assert(isFlag(facts.Library.FlagGiven) && isFlag(facts.Library.FlagSameAsFolder) && isFlag(facts.Library.FlagKnown) && isText(facts.Library.Folder) ...
    && isNames(facts.Library.NotInStart) && isNames(facts.Library.FingerprintsUnreadable) && isText(facts.Library.FolderFingerprintAtStart) ...
    && isText(facts.Library.FolderFingerprint) && isFlag(facts.Library.FlagFolderFingerprintKnown));
% (the folder given as its own library is no library to compare with)
assert(~(facts.Library.FlagGiven && facts.Library.FlagSameAsFolder) && (facts.Library.FlagGiven || ~facts.Library.FlagKnown));
% ("library unchanged" rests on the folder fingerprint, and on nothing else)
assert(facts.Commit.FlagLibraryChangedKnown == facts.Library.FlagFolderFingerprintKnown && facts.Flags.libraryUnchangedKnown == facts.Library.FlagFolderFingerprintKnown);
assert(~facts.Library.FlagFolderFingerprintKnown || (numel(facts.Library.FolderFingerprint) == 64 && numel(facts.Library.FolderFingerprintAtStart) == 64 ...
    && facts.Flags.libraryUnchanged == strcmp(facts.Library.FolderFingerprint, facts.Library.FolderFingerprintAtStart)));
assert(isequal(fieldnames(facts.Library.Fingerprints)', watchedNames) && all(cellfun(@(name) isText(facts.Library.Fingerprints.(name)), watchedNames)));
for name = {'ChangedSinceStart', 'ComparedWithStart', 'DiffersFromFolder'}
    assert(isequal(fieldnames(facts.Library.(name{1}))', watchedNames) && all(cellfun(@(watched) isFlag(facts.Library.(name{1}).(watched)), watchedNames)));
end
% (a file reads "changed since the start" only when it was compared)
assert(all(cellfun(@(watched) facts.Library.ComparedWithStart.(watched) || ~facts.Library.ChangedSinceStart.(watched), watchedNames)));
assert(isequal(fieldnames(facts.WorkingCopy)', {'FlagGiven', 'FlagKnown', 'FlagExists', 'FlagParentExists', 'Folder'}));
assert(isFlag(facts.WorkingCopy.FlagGiven) && isFlag(facts.WorkingCopy.FlagKnown) && isFlag(facts.WorkingCopy.FlagExists) ...
    && isFlag(facts.WorkingCopy.FlagParentExists) && isText(facts.WorkingCopy.Folder));
assert(facts.WorkingCopy.FlagKnown == (facts.WorkingCopy.FlagExists || facts.WorkingCopy.FlagParentExists));
assert(~(facts.WorkingCopy.FlagExists && facts.WorkingCopy.FlagParentExists));

% Flags: the seven plain flags, each with its twin ...Known, in this
% order; a flag that is not known is false (it means nothing then)
flagNames = {'inLibrary', 'isWorkingCopy', 'noWorkingCopy', 'workingCopyWithChanges', 'meshExists', 'noMesh', 'libraryUnchanged', 'importInputsExist'};
flagFields = reshape([flagNames; strcat(flagNames, 'Known')], 1, []);
% (what an import needs: the script and the parameters, there and
% readable; known whenever the files were looked at. Ruling RL53.)
assert(facts.Flags.importInputsExistKnown == ~strcmp(facts.Kind, 'setAside'));
assert(facts.Flags.importInputsExist == (facts.Files.Exists.Script && facts.Files.Readable.Script && facts.Files.Exists.Parameters && facts.Files.Readable.Parameters));
assert(isequal(fieldnames(facts.Flags)', flagFields) && all(cellfun(@(name) isFlag(facts.Flags.(name)), flagFields)));
assert(all(cellfun(@(name) facts.Flags.([name 'Known']) || ~facts.Flags.(name), flagNames)));
assert(~(facts.Flags.inLibrary && facts.Flags.isWorkingCopy) && ~(facts.Flags.meshExists && facts.Flags.noMesh));
% (the flags that open a write on a working copy are never true on a
% folder that is not one: a library folder least of all. Ruling RL33.)
assert(strcmp(facts.Kind, 'working') || (~facts.Flags.isWorkingCopy && ~facts.Flags.workingCopyWithChanges));
assert(facts.Flags.inLibrary == strcmp(facts.Kind, 'library') && facts.Flags.isWorkingCopy == strcmp(facts.Kind, 'working'));
% ("no working copy" only of the library's copy, and only when the
% place for one is there and empty)
assert(~facts.Flags.noWorkingCopy || (facts.Flags.inLibrary && facts.WorkingCopy.FlagParentExists && ~facts.WorkingCopy.FlagExists));
% (a mesh "exists" only when its file is there and readable)
assert(facts.Flags.meshExists == (facts.Files.Exists.Mesh && facts.Files.Readable.Mesh));

% NotKnown: one row for EVERY flag that says "not worked out", with a
% reason, and no row for one that was worked out
assert(iscellstr(facts.NotKnown) && size(facts.NotKnown, 2) == 2); %#ok<ISCLSTR>
assert(~any(cellfun(@isempty, facts.NotKnown(:))) && numel(unique(facts.NotKnown(:, 1))) == size(facts.NotKnown, 1));
knownList = { ...
    'Stage1Cache.FlagKnown',                facts.Stage1Cache.FlagKnown; ...
    'Gate(2).Fingerprint',                  ~(facts.Gate(2).Ran && isempty(facts.Gate(2).Fingerprint)); ...
    'FlagFingerprintsKnown',                facts.FlagFingerprintsKnown; ...
    'FlagBuildRecordKnown',                 facts.FlagBuildRecordKnown; ...
    'FlagScriptFactsKnown',                 facts.FlagScriptFactsKnown; ...
    'RawMeshExpectedKnown',                 facts.RawMeshExpectedKnown; ...
    'LabelEdits.FlagKnown',                 facts.LabelEdits.FlagKnown; ...
    'LabelFingerprintsKnown',               facts.LabelFingerprintsKnown; ...
    'FaceFlips.FlagNumSavedKnown',          facts.FaceFlips.FlagNumSavedKnown; ...
    'FaceFlips.NumMissing',                 ~isnan(facts.FaceFlips.NumMissing); ...
    'FaceFlips.FlagRecordIsCurrentKnown',   facts.FaceFlips.FlagRecordIsCurrentKnown; ...
    'RestedOn.FlagFlipsKnown',              facts.RestedOn.FlagFlipsKnown; ...
    'RestedOn.FlagStartKnown',              facts.RestedOn.FlagStartKnown; ...
    'Answers.FlagKnown',                    facts.Answers.FlagKnown; ...
    'Gate(1).Ran',                          facts.Gate(1).Ran; ...
    'Gate(2).Ran',                          facts.Gate(2).Ran; ...
    'Lamps.FlagCountsKnown',                facts.Lamps.FlagCountsKnown; ...
    'Lamps.FlagUnitsKnown',                 facts.Lamps.FlagUnitsKnown; ...
    'Review.NumReviewAnswered',             ~isnan(facts.Review.NumReviewAnswered); ...
    'Review.FlagAnswersMatchKnown',         facts.Review.FlagAnswersMatchKnown; ...
    'Review.FlagRestedOnKnown',             facts.Review.FlagRestedOnKnown; ...
    'Commit.FlagChangedFilesKnown',         facts.Commit.FlagChangedFilesKnown; ...
    'Commit.FlagLibraryChangedKnown',       facts.Commit.FlagLibraryChangedKnown; ...
    'Library.FlagKnown',                    facts.Library.FlagKnown; ...
    'Library.FlagFolderFingerprintKnown',   facts.Library.FlagFolderFingerprintKnown; ...
    'WorkingCopy.FlagKnown',                facts.WorkingCopy.FlagKnown; ...
    'FlagSteady',                           facts.FlagSteady || strcmp(facts.Kind, 'setAside')};
for ithFlag = 1:numel(flagNames)
    knownList(end+1, :) = {['Flags.' flagNames{ithFlag} 'Known'], facts.Flags.([flagNames{ithFlag} 'Known'])}; %#ok<AGROW>
end
for ithRow = 1:size(knownList, 1)
    assert(any(strcmp(facts.NotKnown(:, 1), knownList{ithRow, 1})) == ~knownList{ithRow, 2}, 'NotKnown and the flag disagree: %s', knownList{ithRow, 1});
end

% No fact is a state word or a judgement: no field of that name
allNames = lower(fcn_INTERNAL_allFieldNames(facts));
assert(~any(contains(allNames, {'state', 'stale', 'passed', 'failed', 'outofdate', 'held', 'implied'})));
end % Ends fcn_INTERNAL_checkShape

%% fcn_INTERNAL_quickPart
function facts = fcn_INTERNAL_quickPart(facts)
% The facts with every field that depends on the depth taken out or
% blanked: what is left must be the same at 'quick' and at 'full'
facts.Depth = '';
facts.NotKnown = {};
facts.Files = rmfield(facts.Files, 'MeshForms');
facts = rmfield(facts, {'LabelFingerprintsKnown', 'LabelFingerprints', 'Lamps', 'Stage1Cache'});
facts.FaceFlips = rmfield(facts.FaceFlips, 'NumMissing');
facts.Gate = rmfield(facts.Gate, {'Ran', 'Pass', 'CheckText', 'Fingerprint', 'FlagSkipped', 'Problem', 'Note'});
facts.Review = rmfield(facts.Review, {'NumReviewAnswered', 'FlagAnswersMatch', 'FlagAnswersMatchKnown', 'NotKnownChecks', 'MeshForm', 'FlagSkipped', ...
    'QuestionFingerprints'});
end % Ends fcn_INTERNAL_quickPart

%% fcn_INTERNAL_diffFields
function names = fcn_INTERNAL_diffFields(first, second, prefix)
% The fields (with their path, such as Gate(1).Answer) in which two
% structures differ, sorted. Structures are gone into field by field; a
% structure against something else, or two structure arrays of other
% sizes or fields, count as one difference at their own path.
names = {};
if isstruct(first) && isstruct(second) && isequal(size(first), size(second)) && isequal(fieldnames(first), fieldnames(second))
    fields = fieldnames(first);
    for ithElement = 1:numel(first)
        elementPrefix = prefix;
        if ~isscalar(first)
            elementPrefix = sprintf('%s(%d)', prefix, ithElement);
        end
        for ithField = 1:numel(fields)
            if isempty(elementPrefix)
                path = fields{ithField};
            else
                path = [elementPrefix '.' fields{ithField}];
            end
            names = [names, fcn_INTERNAL_diffFields(first(ithElement).(fields{ithField}), second(ithElement).(fields{ithField}), path)]; %#ok<AGROW>
        end
    end
elseif ~isequaln(first, second)
    names = {prefix};
end
names = sort(names);
end % Ends fcn_INTERNAL_diffFields

%% fcn_INTERNAL_allText
function textOut = fcn_INTERNAL_allText(value)
% Every text anywhere inside a value (structures, cells, tables, strings,
% char arrays), and every field name, as one string with line breaks
% between the pieces
textOut = "";
if ischar(value)
    textOut = string(reshape(value', 1, [])) + newline;
elseif isstring(value)
    textOut = strjoin(reshape(value(~ismissing(value)), 1, []), newline) + newline;
elseif iscell(value)
    for ithCell = 1:numel(value)
        textOut = textOut + fcn_INTERNAL_allText(value{ithCell});
    end
elseif isstruct(value)
    fields = fieldnames(value);
    for ithElement = 1:numel(value)
        for ithField = 1:numel(fields)
            textOut = textOut + string(fields{ithField}) + newline + fcn_INTERNAL_allText(value(ithElement).(fields{ithField}));
        end
    end
elseif istable(value)
    textOut = fcn_INTERNAL_allText(table2cell(value)) + fcn_INTERNAL_allText(value.Properties.VariableNames);
end
end % Ends fcn_INTERNAL_allText

%% fcn_INTERNAL_allFieldNames
function names = fcn_INTERNAL_allFieldNames(value)
% Every field name anywhere inside a structure
names = {};
if isstruct(value)
    fields = fieldnames(value);
    names = fields(:)';
    for ithElement = 1:numel(value)
        for ithField = 1:numel(fields)
            names = [names, fcn_INTERNAL_allFieldNames(value(ithElement).(fields{ithField}))]; %#ok<AGROW>
        end
    end
end
names = unique(names);
end % Ends fcn_INTERNAL_allFieldNames

%% fcn_INTERNAL_snapshot
function snapshot = fcn_INTERNAL_snapshot(folder)
% Every file under a folder, each with the fingerprint of its bytes: a
% map from the file's name inside the folder to that fingerprint
snapshot = containers.Map('KeyType', 'char', 'ValueType', 'char');
listing = dir(fullfile(folder, '**', '*'));
listing = listing(~[listing.isdir]);
for ithFile = 1:numel(listing)
    fullName = fullfile(listing(ithFile).folder, listing(ithFile).name);
    fileID = fopen(fullName, 'r');
    bytes = fread(fileID, Inf, '*uint8');
    fclose(fileID);
    snapshot(fullName(numel(folder)+2:end)) = fcn_CarMesh3D_fingerprint(bytes);
end
end % Ends fcn_INTERNAL_snapshot

%% fcn_INTERNAL_changedFiles
function changed = fcn_INTERNAL_changedFiles(before, after)
% The files that were added, removed or changed between two snapshots
% (sorted names; {} when the two are the same)
names = union(before.keys, after.keys);
changed = {};
for ithName = 1:numel(names)
    name = names{ithName};
    if ~(isKey(before, name) && isKey(after, name) && strcmp(before(name), after(name)))
        changed{end+1} = name; %#ok<AGROW>
    end
end
changed = sort(changed);
end % Ends fcn_INTERNAL_changedFiles
