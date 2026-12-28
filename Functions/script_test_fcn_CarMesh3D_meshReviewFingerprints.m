% script_test_fcn_CarMesh3D_meshReviewFingerprints.m
% Tests fcn_CarMesh3D_meshReviewFingerprints
% The fingerprint NOW of each check of the review, worked out from a mesh,
% and whether a review's saved answers still match them (layer 2 of the
% process design, ruling RL14).
% Most cases use a small mesh made here. The Fit's own folder is only
% READ (its built mesh). Its saved answers and its other mesh forms are
% read from a demo copy in a new folder under tempdir; nothing is written
% there by this test either. The test folder is left there and its path
% is printed.
%
% The list of checks is taken with NO preference read:
% fcn_CarMesh3D_reviewChecks(TurnedOff={}, FigNum=-1). This test reads,
% sets and removes no MATLAB preference.
%
% The realism check is never run here, by the function or by the test:
% it reads other vehicles' folders.
%
% "As the main window does today": the main window's own function
% (fcn_INTERNAL_reviewMatches, a local function of fcn_CarMesh3D_main)
% cannot be called from outside, so its lines are RESTATED here, in
% fcn_INTERNAL_mainReviewMatches below (copied on 2026-12-27), with two
% changes that are stated there: the checks are handed the mesh in place
% of the folder, and the list of checks and the answers are given, not
% read. The comparison is therefore with a copy, on the same mesh: it
% does not show that the main window, which loads the mesh itself, gets
% the same fingerprints for a folder.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_meshReviewFingerprints
%   % * First write (drafted with Claude)
%   % * The four cases of ruling RL37 (drafted with Claude): a known
%   %   % mismatch settles the match; no answered row, and an answer that
%   %   % cannot be compared with no known mismatch, are "not known"

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_meshReviewFingerprints
%   % * A comparison with fingerprints the Model Reviewer itself saved on
%   %   % a demo copy, once it is settled which form of the mesh the
%   %   % caller gives

%% Set up the workspace
close all;

% For automatic testing only: what must be the same at the end, the
% Fit's own folder (only read), and a demo copy of it under tempdir
vehicleID = '2009_Honda_Fit_Sport';
pathBefore = path;
cleanupPath = onCleanup(@() path(pathBefore));
numFiguresBefore = numel(findall(groot, 'Type', 'figure'));
numTimersBefore = numel(timerfindall);
testRoot = [tempname '_CarMesh3D_meshReviewFingerprints'];
mkdir(testRoot);
fprintf(1, 'The test folders are under: %s\n', testRoot);
demoFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=testRoot, FigNum=-1);
demoFolder = demoFiles.Folder;
fitFolder = demoFiles.SourceFolder;
assert(startsWith(lower(demoFolder), lower(char(java.io.File(testRoot).getCanonicalPath()))) && ~strcmpi(demoFolder, fitFolder));
fprintf(1, 'Reading every file of the real vehicle''s folder, to show at the end that none changed (a few seconds)...\n');
realBefore = fcn_INTERNAL_snapshot(fitFolder);
demoBefore = fcn_INTERNAL_snapshot(testRoot);

% The keys of the review's checks, in order, and what each one's
% fingerprint is made of (written out here from reading each assessment
% function, not taken from the function under test, so a change of
% either shows)
allKeys = {'overall', 'labels', 'patchyLabels', 'normals', 'headlights', 'brakeLights', 'realism'};
meshOnlyKeys = allKeys(1:6);

%% DEMO case: the fingerprints of the review's checks, from a small mesh
figNum = 10001;
titleString = sprintf('DEMO case: the fingerprints of the review''s checks, from a small mesh');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% checks: the list of the review's checks. TurnedOff={} makes
% fcn_CarMesh3D_reviewChecks read no preference; FigNum=-1 prints nothing
checks = fcn_CarMesh3D_reviewChecks(TurnedOff={}, FigNum=-1);

% vehicleMesh: a mesh. Here six labeled faces: two body, one trim, one
% glass, and two lights (a headlamp and a tail lamp)
vehicleMesh = fcn_INTERNAL_smallMesh();
[reviewFacts, info] = fcn_CarMesh3D_meshReviewFingerprints(vehicleMesh, checks);

% Check variable types and sizes
factNames = {'Checks', 'NotKnown', 'FlagAllKnown', 'FlagAnswersGiven', 'Answers', 'NumAnswered', 'NumCompared', 'NumMatching', ...
    'FlagAnswersMatch', 'FlagAnswersMatchKnown'};
assert(isstruct(reviewFacts) && isscalar(reviewFacts) && isequal(fieldnames(reviewFacts)', factNames));
assert(isstruct(reviewFacts.Checks) && size(reviewFacts.Checks, 1) == 1 ...
    && isequal(fieldnames(reviewFacts.Checks)', {'Assessment', 'Key', 'FlagKnown', 'Fingerprint', 'Reason'}));
assert(iscell(reviewFacts.NotKnown) && size(reviewFacts.NotKnown, 2) == 2);
assert(isstruct(reviewFacts.Answers) && isequal(size(reviewFacts.Answers), [1 0]) ...
    && isequal(fieldnames(reviewFacts.Answers)', {'Assessment', 'Key', 'SavedFingerprint', 'FingerprintNow', 'FlagKnown', 'FlagMatches'}));
for name = {'FlagAllKnown', 'FlagAnswersGiven', 'FlagAnswersMatch', 'FlagAnswersMatchKnown'}
    assert(islogical(reviewFacts.(name{1})) && isscalar(reviewFacts.(name{1})), '%s is not true or false', name{1});
end
assert(isstruct(info) && isequal(fieldnames(info)', {'NumChecks', 'NumKnown', 'MeshOnlyChecks'}));

% Check variable values: every check of the list is there, in order, with
% a fingerprint or in NotKnown
assert(isequal(cellstr(checks.Key)', allKeys), 'The review''s list of checks is not the one this test was written for');
assert(isequal({reviewFacts.Checks.Key}, allKeys) && isequal({reviewFacts.Checks.Assessment}, allKeys));
fcn_INTERNAL_assertEveryKeyAccounted(reviewFacts, allKeys);
% (the six that need the mesh alone have a fingerprint; realism is not
% known, and says why)
assert(isequal({reviewFacts.Checks([reviewFacts.Checks.FlagKnown]).Key}, meshOnlyKeys));
assert(isequal(reviewFacts.NotKnown(:, 1)', {'realism'}) && contains(reviewFacts.NotKnown{1, 2}, 'another vehicle'));
assert(~reviewFacts.FlagAllKnown && info.NumChecks == 7 && info.NumKnown == 6 && isequal(info.MeshOnlyChecks, meshOnlyKeys));
% (no answers were given)
assert(~reviewFacts.FlagAnswersGiven && ~reviewFacts.FlagAnswersMatch && ~reviewFacts.FlagAnswersMatchKnown);
assert(reviewFacts.NumAnswered == 0 && reviewFacts.NumCompared == 0 && reviewFacts.NumMatching == 0);
% (each fingerprint is the one the check itself gives for this mesh, and
% what the header says it is made of)
smallFingerprints = fcn_INTERNAL_fingerprintsByKey(reviewFacts);
assert(strcmp(smallFingerprints.overall, fcn_CarMesh3D_fingerprint(vehicleMesh.Vertices, vehicleMesh.Faces, vehicleMesh.FaceColors, vehicleMesh.FaceAlpha)));
assert(strcmp(smallFingerprints.labels, fcn_CarMesh3D_fingerprint(vehicleMesh.Vertices, vehicleMesh.Faces, vehicleMesh.LabelFacePart, vehicleMesh.LabelFaceLamp)));
assert(strcmp(smallFingerprints.patchyLabels, smallFingerprints.labels));
assert(strcmp(smallFingerprints.normals, fcn_CarMesh3D_fingerprint(vehicleMesh.Vertices, vehicleMesh.Faces)));
assert(strcmp(smallFingerprints.headlights, fcn_CarMesh3D_fingerprint(vehicleMesh.Vertices, vehicleMesh.Faces, vehicleMesh.LabelFaceLamp, vehicleMesh.FaceColors)));
assert(strcmp(smallFingerprints.brakeLights, smallFingerprints.headlights));

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% DEMO case: the fingerprints of a real vehicle's built mesh (the Fit, read only), and its saved answers
figNum = 10002;
titleString = sprintf('DEMO case: the fingerprints of a real vehicle''s built mesh, and its saved answers');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% The mesh: what the last build saved (the Fit's own folder, only read)
fprintf(1, 'Loading the Fit''s built mesh (a second or two)...\n');
builtMesh = fcn_CarMesh3D_meshForm(fitFolder, 'built');
% Answers: the review's saved answers, as layer 1 reads them (here from
% the demo copy)
[answers, ~, answersInfo] = fcn_CarMesh3D_recordAnswers(demoFolder);
startTime = tic;
[fitFacts, fitInfo] = fcn_CarMesh3D_meshReviewFingerprints(builtMesh, checks, Answers=answers);
secondsFirst = toc(startTime);

% Check variable values: every check's key is there, with a fingerprint or
% in NotKnown
fcn_INTERNAL_assertEveryKeyAccounted(fitFacts, allKeys);
assert(isequal({fitFacts.Checks([fitFacts.Checks.FlagKnown]).Key}, meshOnlyKeys) && isequal(fitFacts.NotKnown(:, 1)', {'realism'}));
assert(fitInfo.NumChecks == 7 && fitInfo.NumKnown == 6);
for ithCheck = 1:6
    assert(isequal(size(fitFacts.Checks(ithCheck).Fingerprint), [1 64]) && isempty(regexp(fitFacts.Checks(ithCheck).Fingerprint, '[^0-9a-f]', 'once')));
end
% (a second call gives the same, to the last field)
startTime = tic;
[secondFacts, secondInfo] = fcn_CarMesh3D_meshReviewFingerprints(builtMesh, checks, Answers=answers);
secondsSecond = toc(startTime);
assert(isequal(secondFacts, fitFacts) && isequal(secondInfo, fitInfo));
fprintf(1, '  The Fit''s built mesh (%d faces): %d checks, %d with a fingerprint; %.2f s the first call, %.2f s the second\n', ...
    size(builtMesh.Faces, 1), fitInfo.NumChecks, fitInfo.NumKnown, secondsFirst, secondsSecond);
for ithRow = 1:size(fitFacts.NotKnown, 1)
    fprintf(1, '  NOT KNOWN: %s: %s\n', fitFacts.NotKnown{ithRow, 1}, fitFacts.NotKnown{ithRow, 2});
end

% PRINTED, NOT ASSERTED: which of the Fit's saved answers match now, for
% each form of the mesh a caller could give (the answers were saved by
% the Model Reviewer, which loads the mesh its own way: see the
% function's header, difference 1)
assert(answersInfo.Exists && answersInfo.Readable && fitFacts.FlagAnswersGiven);
fprintf(1, '  The Fit''s saved answers: %d rows in the file; %d answered rows of the review''s checks.\n', height(answers), fitFacts.NumAnswered);
formNames = {'built', 'display', 'labeled', 'stage1'};
for ithForm = 1:numel(formNames)
    if ithForm == 1
        formMesh = builtMesh;
        formFacts = fitFacts;
    else
        fprintf(1, '  Loading the form ''%s'' from the demo copy (a few seconds)...\n', formNames{ithForm});
        formMesh = fcn_CarMesh3D_meshForm(demoFolder, formNames{ithForm});
        if isempty(formMesh)
            fprintf(1, '  FORM ''%s'': no mesh\n', formNames{ithForm});
            continue;
        end
        formFacts = fcn_CarMesh3D_meshReviewFingerprints(formMesh, checks, Answers=answers);
    end
    fprintf(1, '  FORM ''%s'': FlagAnswersMatch %d, FlagAnswersMatchKnown %d (%d answered, %d compared, %d matching)\n', formNames{ithForm}, ...
        formFacts.FlagAnswersMatch, formFacts.FlagAnswersMatchKnown, formFacts.NumAnswered, formFacts.NumCompared, formFacts.NumMatching);
    for ithAnswer = 1:numel(formFacts.Answers)
        oneAnswer = formFacts.Answers(ithAnswer);
        if ~oneAnswer.FlagKnown
            word = 'NOT KNOWN';
        elseif oneAnswer.FlagMatches
            word = 'matches';
        else
            word = 'DOES NOT MATCH';
        end
        fprintf(1, '      %-14s %-15s saved %.12s...  now %.12s...\n', oneAnswer.Key, word, [oneAnswer.SavedFingerprint repmat(' ', 1, 12)], [oneAnswer.FingerprintNow repmat('-', 1, 12)]);
    end
    % (whatever the form, the same as the main window's rule, restated,
    % on the same mesh, for the checks that can be run)
    fcn_INTERNAL_assertSameAsMain(formFacts, formMesh, answers, checks);
end

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a changed label changes the fingerprints of the checks that look at it, and no other
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: which checks see which change\n', figNum);
% What each check's fingerprint is made of, from reading the assessment
% functions on 2026-12-27 (the function's header lists the same):
%   overall: Vertices, Faces, FaceColors, FaceAlpha
%   labels and patchyLabels: Vertices, Faces, LabelFacePart, LabelFaceLamp
%   normals: Vertices, Faces
%   headlights and brakeLights: Vertices, Faces, LabelFaceLamp, FaceColors
% So, EXPECTED:
%   a face's part changed (LabelFacePart): labels and patchyLabels, since
%       only they show the parts' colours by label; the lamps' checks go
%       by the lamp kind, the others by the shape and the drawn colours
%   a face's lamp kind changed (LabelFaceLamp): labels, patchyLabels,
%       headlights, brakeLights (all four draw by lamp kind); not overall
%       and not normals
%   a face's colour changed (FaceColors): overall, headlights, brakeLights
%   a face's see-through value changed (FaceAlpha): overall only
%   a vertex moved, or a face turned over: all six
fitFingerprints = fcn_INTERNAL_fingerprintsByKey(fitFacts);
assert(all(isfield(builtMesh, {'LabelFacePart', 'LabelFaceLamp', 'FaceColors', 'FaceAlpha'})), 'The Fit''s built mesh lacks a field this case changes');
% (a face's part changed in memory: its number moved to another part of the list)
changedMesh = builtMesh;
numParts = numel(cellstr(builtMesh.LabelPartNames));
changedMesh.LabelFacePart(1) = mod(double(builtMesh.LabelFacePart(1)), numParts) + 1;
assert(changedMesh.LabelFacePart(1) ~= builtMesh.LabelFacePart(1));
fcn_INTERNAL_assertChanged(changedMesh, checks, fitFingerprints, {'labels', 'patchyLabels'}, 'a face''s part');
% (a face's lamp kind changed)
changedMesh = builtMesh;
changedMesh.LabelFaceLamp(1) = double(builtMesh.LabelFaceLamp(1)) + 1;
fcn_INTERNAL_assertChanged(changedMesh, checks, fitFingerprints, {'labels', 'patchyLabels', 'headlights', 'brakeLights'}, 'a face''s lamp kind');
% (a face's colour changed)
changedMesh = builtMesh;
changedMesh.FaceColors(1, 1) = 1 - builtMesh.FaceColors(1, 1) * 0.5;
assert(changedMesh.FaceColors(1, 1) ~= builtMesh.FaceColors(1, 1));
fcn_INTERNAL_assertChanged(changedMesh, checks, fitFingerprints, {'overall', 'headlights', 'brakeLights'}, 'a face''s colour');
% (a face's see-through value changed)
changedMesh = builtMesh;
changedMesh.FaceAlpha(1) = 1 - builtMesh.FaceAlpha(1) * 0.5;
assert(changedMesh.FaceAlpha(1) ~= builtMesh.FaceAlpha(1));
fcn_INTERNAL_assertChanged(changedMesh, checks, fitFingerprints, {'overall'}, 'a face''s see-through value');
% (a vertex moved by a millimeter)
changedMesh = builtMesh;
changedMesh.Vertices(1, 3) = builtMesh.Vertices(1, 3) + 0.001;
fcn_INTERNAL_assertChanged(changedMesh, checks, fitFingerprints, meshOnlyKeys, 'a vertex');
% (a face turned over: its vertices in the other order)
changedMesh = builtMesh;
changedMesh.Faces(1, :) = builtMesh.Faces(1, [1 3 2]);
fcn_INTERNAL_assertChanged(changedMesh, checks, fitFingerprints, meshOnlyKeys, 'a face turned over');
% (a field no check looks at: nothing changes)
changedMesh = builtMesh;
changedMesh.SomethingElse = 'not looked at';
fcn_INTERNAL_assertChanged(changedMesh, checks, fitFingerprints, {}, 'a field no check looks at');
% (the same on the small mesh: a body face made trim)
changedMesh = vehicleMesh;
changedMesh.LabelFacePart(1) = 4;
fcn_INTERNAL_assertChanged(changedMesh, checks, smallFingerprints, {'labels', 'patchyLabels'}, 'the small mesh: a face''s part');
% (a mesh with no labels and no colours still gives all six fingerprints)
bareMesh = struct('Vertices', vehicleMesh.Vertices, 'Faces', vehicleMesh.Faces);
bareFacts = fcn_CarMesh3D_meshReviewFingerprints(bareMesh, checks);
assert(isequal({bareFacts.Checks([bareFacts.Checks.FlagKnown]).Key}, meshOnlyKeys));
bareFingerprints = fcn_INTERNAL_fingerprintsByKey(bareFacts);
assert(strcmp(bareFingerprints.normals, smallFingerprints.normals) && ~strcmp(bareFingerprints.labels, smallFingerprints.labels));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: saved answers that match, and that do not
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: saved answers\n', figNum);
% (answers made here for the small mesh: every check answered on the
% fingerprint now; the two gates' rows as the main window saves them; one
% row not asked. The columns are those of the review's file.)
answerKeys = [allKeys, {'lampsAndGlass', 'faceDirections'}];
savedFingerprints = cell(1, numel(answerKeys));
for ithKey = 1:numel(answerKeys)
    if isfield(smallFingerprints, answerKeys{ithKey})
        savedFingerprints{ithKey} = smallFingerprints.(answerKeys{ithKey});
    else
        savedFingerprints{ithKey} = fcn_CarMesh3D_fingerprint('some other data', answerKeys{ithKey});
    end
end
madeAnswers = fcn_INTERNAL_answersTable(answerKeys, answerKeys, savedFingerprints, repmat({'answered'}, 1, numel(answerKeys)));
% (realism left out for now: every answered row of the review can be compared)
withoutRealism = madeAnswers(madeAnswers.Key ~= "realism", :);
matching = fcn_CarMesh3D_meshReviewFingerprints(vehicleMesh, checks, Answers=withoutRealism);
assert(matching.FlagAnswersGiven && matching.FlagAnswersMatch && matching.FlagAnswersMatchKnown);
assert(matching.NumAnswered == 6 && matching.NumCompared == 6 && matching.NumMatching == 6);
assert(isequal({matching.Answers.Key}, meshOnlyKeys) && all([matching.Answers.FlagMatches]) && all([matching.Answers.FlagKnown]));
% (the gates' own rows are not judged here, as in the main window)
assert(~any(ismember({'lampsAndGlass', 'faceDirections'}, {matching.Answers.Key})));
fcn_INTERNAL_assertSameAsMain(matching, vehicleMesh, withoutRealism, checks);
% (the mesh changes under the answers: a face's lamp kind. The four
% checks that look at it no longer match; every answer is judged, not
% only the first)
changedMesh = vehicleMesh;
changedMesh.LabelFaceLamp(6) = 1;
stale = fcn_CarMesh3D_meshReviewFingerprints(changedMesh, checks, Answers=withoutRealism);
assert(~stale.FlagAnswersMatch && stale.FlagAnswersMatchKnown && stale.NumCompared == 6 && stale.NumMatching == 2);
assert(isequal({stale.Answers(~[stale.Answers.FlagMatches]).Key}, {'labels', 'patchyLabels', 'headlights', 'brakeLights'}));
assert(all(strcmp({stale.Answers.SavedFingerprint}, {matching.Answers.FingerprintNow})));
fcn_INTERNAL_assertSameAsMain(stale, changedMesh, withoutRealism, checks);
% (one saved fingerprint is another: only that answer does not match)
oneOff = withoutRealism;
oneOff.Fingerprint(oneOff.Key == "normals") = string(fcn_CarMesh3D_fingerprint('other'));
oneOffFacts = fcn_CarMesh3D_meshReviewFingerprints(vehicleMesh, checks, Answers=oneOff);
assert(~oneOffFacts.FlagAnswersMatch && oneOffFacts.NumMatching == 5 && isequal({oneOffFacts.Answers(~[oneOffFacts.Answers.FlagMatches]).Key}, {'normals'}));
fcn_INTERNAL_assertSameAsMain(oneOffFacts, vehicleMesh, oneOff, checks);
% (rows that are not "answered" are not judged: skipped, turned off,
% stale, not asked, empty)
notAnswered = withoutRealism;
notAnswered.Status(notAnswered.Key == "overall") = "skipped";
notAnswered.Status(notAnswered.Key == "labels") = "turned off";
notAnswered.Status(notAnswered.Key == "patchyLabels") = "";
notAnswered.Status(notAnswered.Key == "headlights") = "not asked";
notAnswered.Fingerprint(notAnswered.Key == "overall") = "";
partFacts = fcn_CarMesh3D_meshReviewFingerprints(vehicleMesh, checks, Answers=notAnswered);
assert(partFacts.FlagAnswersMatch && partFacts.FlagAnswersMatchKnown && partFacts.NumAnswered == 2 && isequal({partFacts.Answers.Key}, {'normals', 'brakeLights'}));
fcn_INTERNAL_assertSameAsMain(partFacts, vehicleMesh, notAnswered, checks);
% (RL37, case b: no answered row at all. Nothing was judged, so the match
% is NOT KNOWN, and NumAnswered 0 says why. The main window's rule says
% "does not match" here: the helper checks that too.)
noneAnswered = withoutRealism;
noneAnswered.Status(:) = "";
noneFacts = fcn_CarMesh3D_meshReviewFingerprints(vehicleMesh, checks, Answers=noneAnswered);
assert(~noneFacts.FlagAnswersMatch && ~noneFacts.FlagAnswersMatchKnown && noneFacts.NumAnswered == 0 && isequal(size(noneFacts.Answers), [1 0]));
fcn_INTERNAL_assertSameAsMain(noneFacts, vehicleMesh, noneAnswered, checks);
% (an answers table with no row: the same)
emptyFacts = fcn_CarMesh3D_meshReviewFingerprints(vehicleMesh, checks, Answers=withoutRealism([], :));
assert(emptyFacts.FlagAnswersGiven && ~emptyFacts.FlagAnswersMatch && ~emptyFacts.FlagAnswersMatchKnown && emptyFacts.NumAnswered == 0);
% (an answered question of a listed check that the list does not name:
% it is asked of its check, as the main window does)
otherQuestion = withoutRealism(withoutRealism.Key == "normals", :);
otherQuestion.Key = "normalsCloseUp";
otherFacts = fcn_CarMesh3D_meshReviewFingerprints(vehicleMesh, checks, Answers=otherQuestion);
assert(otherFacts.NumAnswered == 1 && otherFacts.FlagAnswersMatch && strcmp(otherFacts.Checks(end).Key, 'normalsCloseUp') && strcmp(otherFacts.Checks(end).Assessment, 'normals'));
assert(numel(otherFacts.Checks) == 8);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a check that cannot be run is "not known", never left out
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: checks that are not known\n', figNum);
% THE FOUR CASES OF RULING RL37, each with realism answered or not:
% (case d: realism answered, which cannot be compared, and every other
% answer matches: no known mismatch, something not known, so the match is
% NOT KNOWN, and FlagAnswersMatch is false)
withRealism = fcn_CarMesh3D_meshReviewFingerprints(vehicleMesh, checks, Answers=madeAnswers);
assert(withRealism.NumAnswered == 7 && withRealism.NumCompared == 6 && withRealism.NumMatching == 6);
assert(~withRealism.FlagAnswersMatch && ~withRealism.FlagAnswersMatchKnown && ~withRealism.FlagAllKnown);
realismAnswer = withRealism.Answers(strcmp({withRealism.Answers.Key}, 'realism'));
assert(~realismAnswer.FlagKnown && ~realismAnswer.FlagMatches && isempty(realismAnswer.FingerprintNow) && ~isempty(realismAnswer.SavedFingerprint));
% (case d again: only realism answered: nothing could be compared)
onlyRealism = fcn_CarMesh3D_meshReviewFingerprints(vehicleMesh, checks, Answers=madeAnswers(madeAnswers.Key == "realism", :));
assert(onlyRealism.NumAnswered == 1 && onlyRealism.NumCompared == 0 && ~onlyRealism.FlagAnswersMatch && ~onlyRealism.FlagAnswersMatchKnown);
% (case a: realism answered AND one other answer known not to match: the
% one known mismatch settles the whole. Does not match, and KNOWN,
% whatever else is not known)
oneOffWithRealism = madeAnswers;
oneOffWithRealism.Fingerprint(oneOffWithRealism.Key == "normals") = string(fcn_CarMesh3D_fingerprint('other'));
settled = fcn_CarMesh3D_meshReviewFingerprints(vehicleMesh, checks, Answers=oneOffWithRealism);
assert(settled.NumAnswered == 7 && settled.NumCompared == 6 && settled.NumMatching == 5);
assert(~settled.FlagAnswersMatch && settled.FlagAnswersMatchKnown);
% (case a with only two rows answered: realism, and one that does not match)
settledTwo = fcn_CarMesh3D_meshReviewFingerprints(vehicleMesh, checks, Answers=oneOffWithRealism(ismember(oneOffWithRealism.Key, ["realism", "normals"]), :));
assert(settledTwo.NumAnswered == 2 && settledTwo.NumCompared == 1 && settledTwo.NumMatching == 0 && ~settledTwo.FlagAnswersMatch && settledTwo.FlagAnswersMatchKnown);
% (case a with everything known: a mismatch, known)
assert(~oneOffFacts.FlagAnswersMatch && oneOffFacts.FlagAnswersMatchKnown);
% (case c: all known and all matching: matches, known)
assert(matching.FlagAnswersMatch && matching.FlagAnswersMatchKnown && matching.NumCompared == matching.NumAnswered);
% (case b: no answered row: not known, with NumAnswered 0 saying why; and
% the same with no Answers given at all)
assert(~noneFacts.FlagAnswersMatch && ~noneFacts.FlagAnswersMatchKnown && noneFacts.NumAnswered == 0);
notGiven = fcn_CarMesh3D_meshReviewFingerprints(vehicleMesh, checks);
assert(~notGiven.FlagAnswersGiven && ~notGiven.FlagAnswersMatch && ~notGiven.FlagAnswersMatchKnown && notGiven.NumAnswered == 0);
% (a list made by hand. A stand-in function under a known key is NOT
% run: the reason says so, and not that it stopped. A key that was never
% read is not run either. A list with no Questions column is taken as
% one question per check.)
standIn = @(varargin) error('CarMesh3D:testStandIn', 'The stand-in was called.');
handList = table(["overall"; "somethingNew"; "normals"; "realism"], {standIn; standIn; @fcn_CarMesh3D_assess_normals; standIn}, ...
    'VariableNames', {'Key', 'Function'});
handFacts = fcn_CarMesh3D_meshReviewFingerprints(vehicleMesh, handList);
fcn_INTERNAL_assertEveryKeyAccounted(handFacts, {'overall', 'somethingNew', 'normals', 'realism'});
assert(isequal([handFacts.Checks.FlagKnown], [false false true false]));
assert(isequal(handFacts.NotKnown(:, 1)', {'overall', 'somethingNew', 'realism'}));
assert(contains(handFacts.NotKnown{1, 2}, 'not the repo''s own function') && contains(handFacts.NotKnown{2, 2}, 'not on the list') ...
    && contains(handFacts.NotKnown{3, 2}, 'another vehicle'));
assert(~any(contains(handFacts.NotKnown(:, 2), 'stand-in')));   % (no stand-in was called)
assert(strcmp(handFacts.Checks(3).Fingerprint, smallFingerprints.normals));
% (a listed check that stops with an error is not known, with the
% error's message: here a mesh with no vertices, in fast mode, where the
% mesh is not checked first)
brokenFacts = fcn_CarMesh3D_meshReviewFingerprints(struct('Faces', vehicleMesh.Faces), checks, FigNum=-1);
fcn_INTERNAL_assertEveryKeyAccounted(brokenFacts, allKeys);
assert(~any([brokenFacts.Checks.FlagKnown]) && size(brokenFacts.NotKnown, 1) == 7);
assert(all(startsWith(brokenFacts.NotKnown(1:6, 2), 'the check could not run:')));
% (an empty list)
noChecks = fcn_CarMesh3D_meshReviewFingerprints(vehicleMesh, checks([], :), Answers=madeAnswers);
assert(isequal(size(noChecks.Checks), [1 0]) && isequal(size(noChecks.NotKnown), [0 2]) && noChecks.FlagAllKnown && noChecks.NumAnswered == 0 && ~noChecks.FlagAnswersMatch);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: inputs that are not what they should be
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: bad inputs\n', figNum);
badCalls = { ...
    @() fcn_CarMesh3D_meshReviewFingerprints(7, checks), ...
    @() fcn_CarMesh3D_meshReviewFingerprints(struct('Faces', vehicleMesh.Faces), checks), ...
    @() fcn_CarMesh3D_meshReviewFingerprints([vehicleMesh vehicleMesh], checks), ...
    @() fcn_CarMesh3D_meshReviewFingerprints(vehicleMesh, {'overall'}), ...
    @() fcn_CarMesh3D_meshReviewFingerprints(vehicleMesh, checks(:, {'Key', 'Title'})), ...
    @() fcn_CarMesh3D_meshReviewFingerprints(vehicleMesh, table("overall", {'notAFunction'}, 'VariableNames', {'Key', 'Function'})), ...
    @() fcn_CarMesh3D_meshReviewFingerprints(vehicleMesh, checks, Answers='answers'), ...
    @() fcn_CarMesh3D_meshReviewFingerprints(vehicleMesh, checks, Answers=madeAnswers(:, {'Key', 'Fingerprint'}))};
for ithCall = 1:numel(badCalls)
    errorID = '';
    try
        badCalls{ithCall}();
    catch inputError
        errorID = inputError.identifier;
    end
    assert(strcmp(errorID, 'CarMesh3D:badInput'), 'Bad input %d: no error, or another: "%s"', ithCall, errorID);
end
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
[fastFacts, fastInfo] = fcn_CarMesh3D_meshReviewFingerprints(builtMesh, checks, Answers=answers, FigNum=[]);
assert(isequal(fastFacts, fitFacts) && isequal(fastInfo, fitInfo));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
[fastFacts, fastInfo] = fcn_CarMesh3D_meshReviewFingerprints(builtMesh, checks, Answers=answers, FigNum=-1);
assert(isequal(fastFacts, fitFacts) && isequal(fastInfo, fitInfo));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Nothing left behind, nothing written, and the real vehicle untouched
fprintf(1, 'Reading every file of the real vehicle''s folder again (a few seconds)...\n');
realAfter = fcn_INTERNAL_snapshot(fitFolder);
assert(isempty(fcn_INTERNAL_changedFiles(realBefore, realAfter)), 'A file of the real vehicle changed.');
demoAfter = fcn_INTERNAL_snapshot(testRoot);
assert(isempty(fcn_INTERNAL_changedFiles(demoBefore, demoAfter)), 'A file of the demo copy changed.');
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);
assert(numel(timerfindall) == numTimersBefore);
assert(isequal(path, pathBefore));
fprintf(1, 'Left in place (not removed): %s\n', testRoot);

%% BUG cases
% (none)

%% Fail conditions
if 1==0
    %% Not a mesh
    fcn_CarMesh3D_meshReviewFingerprints(7, fcn_CarMesh3D_reviewChecks(TurnedOff={}, FigNum=-1));

    %% Not a list of checks
    fcn_CarMesh3D_meshReviewFingerprints(struct('Vertices', zeros(3), 'Faces', [1 2 3]), {'overall'});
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

%% fcn_INTERNAL_smallMesh
function vehicleMesh = fcn_INTERNAL_smallMesh()
% A small labeled mesh: six faces in a strip. Faces 1 and 2 are body,
% face 3 is trim, face 4 is glass, face 5 is a light with the kind
% headlamp, face 6 a light with the kind tail and brake lamp.
vehicleMesh.Vertices = [0 0 0; 1 0 0; 0 1 0; 1 1 0; 0 2 0; 1 2 0; 0 3 0; 1 3 0];
vehicleMesh.Faces = [1 2 3; 2 4 3; 3 4 5; 4 6 5; 5 6 7; 6 8 7];
vehicleMesh.FaceColors = [0.8 0.8 0.8; 0.8 0.8 0.8; 0.2 0.2 0.2; 0.6 0.8 1; 1 1 0.7; 0.8 0 0];
vehicleMesh.FaceAlpha = [1; 1; 1; 0.4; 1; 1];
vehicleMesh.LabelPartNames = {'body', 'glass', 'light', 'trim'};
vehicleMesh.LabelFacePart = [1; 1; 4; 2; 3; 3];
vehicleMesh.LabelLampNames = {'headlamp', 'tailBrakeLamp', 'turnSignalLamp'};
vehicleMesh.LabelFaceLamp = [0; 0; 0; 0; 1; 2];
end % Ends fcn_INTERNAL_smallMesh

%% fcn_INTERNAL_answersTable
function answers = fcn_INTERNAL_answersTable(assessments, keys, fingerprints, statuses)
% A table of review answers with the fourteen columns of the review's
% file (fcn_CarMesh3D_reviewVehicle), one row per key given
numRows = numel(keys);
blank = strings(numRows, 1);
answers = table(string(assessments(:)), string(keys(:)), blank, blank, repmat("Yes", numRows, 1), false(numRows, 1), blank, ...
    repmat("TST", numRows, 1), repmat("2026-12-27 00:00:00", numRows, 1), string(fingerprints(:)), string(statuses(:)), blank, ...
    zeros(numRows, 1), nan(numRows, 1), ...
    'VariableNames', {'Assessment', 'Key', 'Title', 'Question', 'Answer', 'Problem', 'Comment', 'Who', 'When', ...
    'Fingerprint', 'Status', 'Note', 'Seconds', 'Score'});
end % Ends fcn_INTERNAL_answersTable

%% fcn_INTERNAL_fingerprintsByKey
function fingerprints = fcn_INTERNAL_fingerprintsByKey(reviewFacts)
% The known fingerprints as a structure, one field per question's key
fingerprints = struct();
for ith_check = 1:numel(reviewFacts.Checks)
    if reviewFacts.Checks(ith_check).FlagKnown
        fingerprints.(reviewFacts.Checks(ith_check).Key) = reviewFacts.Checks(ith_check).Fingerprint;
    end
end
end % Ends fcn_INTERNAL_fingerprintsByKey

%% fcn_INTERNAL_assertEveryKeyAccounted
function fcn_INTERNAL_assertEveryKeyAccounted(reviewFacts, keys)
% Every key of the list is in Checks, and each is EITHER known with a
% fingerprint, OR in NotKnown with a reason: never both, never neither.
assert(isequal({reviewFacts.Checks.Key}, keys), 'The checks returned are not the list''s');
notKnownKeys = reviewFacts.NotKnown(:, 1)';
for ith_check = 1:numel(reviewFacts.Checks)
    oneCheck = reviewFacts.Checks(ith_check);
    flagInNotKnown = any(strcmp(notKnownKeys, oneCheck.Key));
    if oneCheck.FlagKnown
        assert(~isempty(oneCheck.Fingerprint) && isempty(oneCheck.Reason) && ~flagInNotKnown, 'The check %s is known and not known', oneCheck.Key);
    else
        assert(isempty(oneCheck.Fingerprint) && ~isempty(oneCheck.Reason) && flagInNotKnown, 'The check %s is neither known nor in NotKnown', oneCheck.Key);
        assert(strcmp(reviewFacts.NotKnown{strcmp(notKnownKeys, oneCheck.Key), 2}, oneCheck.Reason));
    end
end
assert(size(reviewFacts.NotKnown, 1) == nnz(~[reviewFacts.Checks.FlagKnown]));
assert(reviewFacts.FlagAllKnown == all([reviewFacts.Checks.FlagKnown]));
end % Ends fcn_INTERNAL_assertEveryKeyAccounted

%% fcn_INTERNAL_assertChanged
function fcn_INTERNAL_assertChanged(changedMesh, checks, fingerprintsBefore, expectedKeys, what)
% The checks whose fingerprint differs from before, for a changed mesh,
% are exactly the expected ones
changedFacts = fcn_CarMesh3D_meshReviewFingerprints(changedMesh, checks);
fingerprintsAfter = fcn_INTERNAL_fingerprintsByKey(changedFacts);
keys = fieldnames(fingerprintsBefore)';
assert(isequal(fieldnames(fingerprintsAfter)', keys));
changedKeys = keys(cellfun(@(key) ~strcmp(fingerprintsBefore.(key), fingerprintsAfter.(key)), keys));
assert(isequal(sort(changedKeys(:)'), sort(expectedKeys(:)')), 'After a change of %s the checks that changed are {%s}, expected {%s}', ...
    what, strjoin(changedKeys, ', '), strjoin(expectedKeys, ', '));
fprintf(1, '   changed %s: the fingerprints that changed: {%s}\n', what, strjoin(changedKeys, ', '));
end % Ends fcn_INTERNAL_assertChanged

%% fcn_INTERNAL_mainReviewMatches
function flagMatches = fcn_INTERNAL_mainReviewMatches(given, answers, checkList)
% The lines of fcn_CarMesh3D_main's local function
% fcn_INTERNAL_reviewMatches, RESTATED (copied 2026-12-27; main's function
% cannot be called from here), with these changes:
%   - main reads the answers from the review file and the list of checks
%     from fcn_CarMesh3D_reviewChecks(FigNum=-1); here both are given;
%   - main hands each check the working copy's FOLDER; here the check is
%     handed the mesh, in the structure "given";
%   - main keeps its result per review file, file time and mesh time;
%     nothing is kept here.
% The caller gives a list WITHOUT the realism check, which is never run
% by this test.
flagMatches = false; %#ok<NASGU>
try
    numChecked = 0;
    flagMatches = true;
    for ith_row = 1:height(answers)
        match = find(string(checkList.Key) == answers.Assessment(ith_row), 1);
        if answers.Status(ith_row) ~= "answered" || isempty(match)
            continue;
        end
        result = checkList.Function{match}(given, Mode='fingerprint', Key=char(answers.Key(ith_row)), FigNum=-1);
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
end % Ends fcn_INTERNAL_mainReviewMatches

%% fcn_INTERNAL_assertSameAsMain
function fcn_INTERNAL_assertSameAsMain(reviewFacts, vehicleMesh, answers, checks)
% The main window's rule (restated), on the same mesh, with the list
% and the answers cut down to the checks that can be run (realism taken
% out of both), gives FlagAnswersMatch.
assert(all(ismember(setdiff(cellstr(checks.Key)', {'realism'}), {'overall', 'labels', 'patchyLabels', 'normals', 'headlights', 'brakeLights'})));
given = struct('ID', '', 'Name', '', 'Files', struct(), 'Mesh', vehicleMesh, 'MeshSource', '', 'BodyStyle', '');
runList = checks(checks.Key ~= "realism", :);
runAnswers = answers(answers.Assessment ~= "realism", :);
flagMain = fcn_INTERNAL_mainReviewMatches(given, runAnswers, runList);
if reviewFacts.FlagAnswersMatchKnown
    % (known: the same answer as the main window's rule)
    assert(flagMain == reviewFacts.FlagAnswersMatch, 'FlagAnswersMatch is %d; the main window''s rule, restated, says %d', reviewFacts.FlagAnswersMatch, flagMain);
elseif reviewFacts.NumAnswered == 0
    % (no answered row: "not known" here, by ruling RL37; the main
    % window's rule says "does not match")
    assert(~flagMain && ~reviewFacts.FlagAnswersMatch);
else
    % (not known because an answer could not be compared: the main
    % window's rule over the answers that could be has found no mismatch)
    assert(flagMain || reviewFacts.NumCompared == 0);
    assert(~reviewFacts.FlagAnswersMatch);
end
end % Ends fcn_INTERNAL_assertSameAsMain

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
