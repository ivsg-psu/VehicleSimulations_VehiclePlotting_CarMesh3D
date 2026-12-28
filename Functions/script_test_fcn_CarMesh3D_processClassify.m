% script_test_fcn_CarMesh3D_processClassify.m
% Tests fcn_CarMesh3D_processClassify
% The class of a folder (nominal, off-nominal, error) and its findings,
% from made-up facts: no vehicle, no file and no window is needed, since
% the function reads nothing. The tables are fetched here, in the test,
% and handed to the function.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processClassify
%   % * First write (drafted with Claude)
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processClassify
%   % * The made-up facts gain Stage1Cache, as gather's now have it
%   %   % (drafted with Claude; provisional, open question Q180)

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processClassify
%   % * Test case 20004 says that an answer key that is in no list is NOT
%   %   % found today (ERR04, ruling RL15): change it when the tables hold
%   %   % the review's question keys

%% Set up the workspace
close all;

%% DEMO case: a folder with nothing wrong is nominal
figNum = 10001;
titleString = sprintf('DEMO case: a folder with nothing wrong is nominal');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% For automatic testing only: made-up facts of a healthy working copy,
% in the form fcn_CarMesh3D_processGather returns them
facts = fcn_INTERNAL_nominalFacts();

% tables: the steps, transitions and repairs of the process. The function
% does not fetch them itself: the caller hands them over
tables = fcn_CarMesh3D_processSteps;

% facts: the facts about one folder
% Tables: the tables above
% FigNum: given, so the class and the findings are printed (nothing is plotted)
[folderClass, findings] = fcn_CarMesh3D_processClassify(facts, Tables=tables, FigNum=figNum);

% Check variable types and sizes
assert(ischar(folderClass) && isrow(folderClass));
assert(isstruct(findings) && isequal(size(findings), [1 0]));
assert(isequal(fieldnames(findings)', {'Code', 'Text', 'Evidence', 'Repair', 'FlagAsks', 'Steps'}));

% Check variable values
assert(strcmp(folderClass, 'nominal'));

% Nothing is plotted
assert(isempty(findobj('Number',figNum)));

%% TEST case: each row of the repair table, found and not found
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: the repair rows, found and not found\n', figNum);
tables = fcn_CarMesh3D_processSteps;
nominal = fcn_INTERNAL_nominalFacts();
repairs = tables.Repairs;

% ON01: the stage-1 cache missing or unreadable beside a built mesh
facts = nominal; facts.Files.Exists.Stage1 = false; facts.Files.Readable.Stage1 = false;
[~, findings] = fcn_INTERNAL_expect(facts, tables, 'offNominal', {'ON01'}, {zeros(1, 0)});
assert(~findings.FlagAsks && contains(findings.Repair, 'make the stage-1 cache again'));
facts = nominal; facts.Files.Readable.Stage1 = false;
fcn_INTERNAL_expect(facts, tables, 'offNominal', {'ON01'}, {zeros(1, 0)});
% (ruling RL47: also every case in which the stage-1 form was asked for
% and fell back beside a built mesh: a cache that reads as its kind and
% holds no usable mesh)
facts = nominal; facts.Files.MeshForms.Stage1.FlagFallback = true; facts.Files.MeshForms.Stage1.Base = 'built';
facts.Files.MeshForms.Stage1.Reason = 'the cache holds no mesh';
[~, findings] = fcn_INTERNAL_expect(facts, tables, 'offNominal', {'ON01'}, {zeros(1, 0)});
assert(contains(findings.Evidence, 'the cache holds no mesh'));
facts = nominal; facts.Files.MeshForms.Stage1.Base = 'built';
fcn_INTERNAL_expect(facts, tables, 'offNominal', {'ON01'}, {zeros(1, 0)});
% (not found: the stage-1 form was not asked for; or it was made from the cache)
facts = nominal; facts.Files.MeshForms.Stage1.FlagFallback = true; facts.Files.MeshForms.Stage1.FlagAsked = false;
fcn_INTERNAL_expect(facts, tables, 'nominal', {}, {});
fcn_INTERNAL_expect(nominal, tables, 'nominal', {}, {});
% (not found: with no built mesh a missing cache is the usual start)
facts = fcn_INTERNAL_newVehicleFacts();
fcn_INTERNAL_expect(facts, tables, 'nominal', {}, {});

% ON04: a gate's answer with no fingerprint; the step is the gate's
facts = nominal; facts.Gate(1).AnswerFingerprint = '';
fcn_INTERNAL_expect(facts, tables, 'offNominal', {'ON04'}, {1});
facts = nominal; facts.Gate(2).AnswerFingerprint = '';
fcn_INTERNAL_expect(facts, tables, 'offNominal', {'ON04'}, {2});
% (not found: no answer at all has no fingerprint either, and is nominal)
facts = nominal; facts.Gate(1).Answer = ''; facts.Gate(1).AnswerFingerprint = '';
fcn_INTERNAL_expect(facts, tables, 'nominal', {}, {});

% ON05: a label edit with an empty picking filter
facts = nominal; facts.LabelEdits.NumEmptyFilter = 1;
[~, findings] = fcn_INTERNAL_expect(facts, tables, 'offNominal', {'ON05'}, {[1 4]});
assert(findings.FlagAsks && strcmp(findings.Repair, repairs(strcmp({repairs.Code}, 'ON05')).Repair));
assert(strcmp(findings.Text, repairs(strcmp({repairs.Code}, 'ON05')).Finding) && contains(findings.Evidence, 'NumEmptyFilter is 1'));

% ON06: saved flips that match no face; not found when the count is not known
facts = nominal; facts.FaceFlips.NumMissing = 3;
fcn_INTERNAL_expect(facts, tables, 'offNominal', {'ON06'}, {2});
facts = nominal; facts.FaceFlips.NumMissing = NaN;
fcn_INTERNAL_expect(facts, tables, 'nominal', {}, {});

% The lamp units disagreeing is NO finding (ruling RL22: ON07 is
% withdrawn; a lamp renamed by an allowed save leaves the folder nominal)
facts = nominal; facts.Lamps.UnitsInFile = {'headlampLeft'};
fcn_INTERNAL_expect(facts, tables, 'nominal', {}, {});
facts = nominal; facts.Lamps.UnitsInFile = [facts.Lamps.UnitsInFile, {'fogLamp'}];
fcn_INTERNAL_expect(facts, tables, 'nominal', {}, {});
assert(~any(strcmp({repairs.Code}, 'ON07')));

% ON11 (ruling RL24): a working copy with no record of what it started from
facts = nominal; facts.RestedOn.Start = [];
[~, findings] = fcn_INTERNAL_expect(facts, tables, 'offNominal', {'ON11'}, {7});
assert(findings.FlagAsks && contains(findings.Evidence, 'RestedOn.Start is empty'));
% (ruling RL47: also a start record that is there and cannot be read, and
% one that holds no fingerprint of the whole folder)
facts = nominal; facts.RestedOn.Start = []; facts.RestedOn.FlagStartKnown = false; facts.RestedOn.StartReadable = false;
[~, findings] = fcn_INTERNAL_expect(facts, tables, 'offNominal', {'ON11'}, {7});
assert(contains(findings.Evidence, 'cannot be read'));
facts = nominal; facts.Library.FolderFingerprintAtStart = '';
[~, findings] = fcn_INTERNAL_expect(facts, tables, 'offNominal', {'ON11'}, {7});
assert(contains(findings.Evidence, 'no fingerprint of the whole folder'));
% (not found: the library's own folder has no start record, and needs none; nor has a folder of another kind)
fcn_INTERNAL_expect(fcn_INTERNAL_libraryFacts(), tables, 'nominal', {}, {});
facts = fcn_INTERNAL_libraryFacts(); facts.Kind = 'other';
fcn_INTERNAL_expect(fcn_INTERNAL_syncFacts(facts), tables, 'nominal', {}, {});

% ON08: the library changed under the working copy; the steps are step 7
% and those of the files that changed
facts = nominal; facts.Commit.FlagLibraryChanged = true; facts.Library.ChangedSinceStart.Flips = true;
fcn_INTERNAL_expect(facts, tables, 'offNominal', {'ON08'}, {[2 7]});
facts = nominal; facts.Commit.FlagLibraryChanged = true; facts.Library.ChangedSinceStart.Labels = true; facts.Library.ChangedSinceStart.Mesh = true;
fcn_INTERNAL_expect(facts, tables, 'offNominal', {'ON08'}, {[1 3 4 7]});
% (not found: not known, as for a working copy with no start record)
facts = nominal; facts.Commit.FlagLibraryChanged = true; facts.Commit.FlagLibraryChangedKnown = false;
fcn_INTERNAL_expect(facts, tables, 'nominal', {}, {});

% ON10 (ruling RL48): the script is known not to replay saved flips,
% whether or not flips are saved
facts = nominal; facts.ScriptReplaysFlips = false;
fcn_INTERNAL_expect(facts, tables, 'offNominal', {'ON10'}, {2});
facts = nominal; facts.ScriptReplaysFlips = false; facts.Files.Exists.FaceFlips = false; facts.Files.Readable.FaceFlips = false;
fcn_INTERNAL_expect(facts, tables, 'offNominal', {'ON10'}, {2});
% (not found: the script's facts not known; and a script that builds from
% a body style, which is not judged: an open question, Q178)
facts = nominal; facts.ScriptReplaysFlips = false; facts.FlagScriptFactsKnown = false;
fcn_INTERNAL_expect(facts, tables, 'nominal', {}, {});
facts = nominal; facts.ScriptReplaysFlips = false; facts.ScriptFromBodyStyle = true;
fcn_INTERNAL_expect(facts, tables, 'nominal', {}, {});

% Two findings at once, in the table's order
facts = nominal; facts.FaceFlips.NumMissing = 2; facts.LabelEdits.NumEmptyFilter = 1;
fcn_INTERNAL_expect(facts, tables, 'offNominal', {'ON05', 'ON06'}, {[1 4], 2});

% ON02 (found by the folder-health check) and ON09 (no fact shows it) are
% never reported here, whatever the facts
for ithCase = 1:3
    facts = nominal;
    if ithCase >= 2, facts.FaceFlips.NumMissing = 1; end
    if ithCase == 3, facts.Files.Exists.Mesh = false; end
    [~, findings] = fcn_CarMesh3D_processClassify(facts, Tables=tables);
    assert(~any(ismember({findings.Code}, {'ON02', 'ON09'})));
end
assert(isempty(findobj('Number',figNum)));

%% TEST case: each kind of error, found and not found
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: the kinds of error, found and not found\n', figNum);

% ERR01: the parameters file missing while a mesh or edits exist
facts = nominal; facts.Files.Exists.Parameters = false; facts.Files.Readable.Parameters = false;
[~, findings] = fcn_INTERNAL_expect(facts, tables, 'error', {'ERR01'}, {zeros(1, 0)});
assert(isempty(findings.Repair) && ~findings.FlagAsks && ~isempty(findings.Text) && ~isempty(findings.Evidence));
% (not found: no parameters, and nothing else either)
facts = fcn_INTERNAL_newVehicleFacts(); facts.Files.Exists.Parameters = false; facts.Files.Readable.Parameters = false;
fcn_INTERNAL_expect(facts, tables, 'nominal', {}, {});

% ERR02: the raw mesh missing for a vehicle whose script imports one. Only
% on known facts (ruling RL39): gather must say the raw mesh is expected
% in the folder, which today it never does when the file is not there
facts = nominal; facts.Files.Exists.RawMesh = false; facts.Files.Readable.RawMesh = false;
fcn_INTERNAL_expect(facts, tables, 'error', {'ERR02'}, {zeros(1, 0)});
% (not found: whether it is expected there is not known, as gather gives
% it today; a body-style vehicle has no raw mesh; the script's facts not
% known; a new vehicle whose model is not imported yet)
facts = nominal; facts.Files.Exists.RawMesh = false; facts.Files.Readable.RawMesh = false; facts.RawMeshExpectedKnown = false;
fcn_INTERNAL_expect(facts, tables, 'nominal', {}, {});
facts = nominal; facts.Files.Exists.RawMesh = false; facts.Files.Readable.RawMesh = false; facts.ScriptFromBodyStyle = true;
fcn_INTERNAL_expect(facts, tables, 'nominal', {}, {});
facts = nominal; facts.Files.Exists.RawMesh = false; facts.Files.Readable.RawMesh = false; facts.FlagScriptFactsKnown = false;
fcn_INTERNAL_expect(facts, tables, 'nominal', {}, {});
fcn_INTERNAL_expect(fcn_INTERNAL_newVehicleFacts(), tables, 'nominal', {}, {});
fcn_INTERNAL_expect(fcn_INTERNAL_libraryFacts(), tables, 'nominal', {}, {});

% A fact that is there and could not be read is "not known", never
% "none" (ruling RL38): nothing is found on it
facts = nominal; facts.Gate(1).AnswerFingerprint = ''; facts.Answers.FlagKnown = false;   % (ON04)
fcn_INTERNAL_expect(facts, tables, 'nominal', {}, {});
facts = nominal; facts.AnswerKeys = {'madeUpGate'}; facts.Answers.FlagKnown = false;      % (ERR04)
fcn_INTERNAL_expect(facts, tables, 'nominal', {}, {});
facts = nominal; facts.LabelEdits.NumEmptyFilter = NaN; facts.LabelEdits.FlagKnown = false;   % (ON05)
fcn_INTERNAL_expect(facts, tables, 'nominal', {}, {});

% ERR03: a file exists and cannot be read as its kind
for oneName = {'Script', 'Parameters', 'RawMesh', 'LampFunctions', 'LampSources', 'Mesh', 'Levels', 'Outline', 'Journal', 'BuildRecord'}
    facts = nominal; facts.Files.Readable.(oneName{1}) = false;
    [~, findings] = fcn_INTERNAL_expect(facts, tables, 'error', {'ERR03'}, {zeros(1, 0)});
    assert(contains(findings.Evidence, oneName{1}));
end
% (a mesh file that lists the right variable and gives no mesh: CG29)
facts = nominal; facts.Files.MeshForms.Built.FlagMesh = false; facts.Files.MeshForms.Built.Reason = 'vehicleMesh has no Faces';
[~, findings] = fcn_INTERNAL_expect(facts, tables, 'error', {'ERR03'}, {zeros(1, 0)});
assert(contains(findings.Evidence, 'no Faces'));
% (not found: the same form not asked for; and an unreadable stage-1 cache
% beside a built mesh is the repair row ON01, not an error)
facts = nominal; facts.Files.MeshForms.Built.FlagMesh = false; facts.Files.MeshForms.Built.FlagAsked = false;
fcn_INTERNAL_expect(facts, tables, 'nominal', {}, {});
facts = nominal; facts.Files.Readable.Stage1 = false;
fcn_INTERNAL_expect(facts, tables, 'offNominal', {'ON01'}, {zeros(1, 0)});

% ERR05: a flips, label-edits or answers file whose variable is missing
% or has the wrong fields (the facts say only "exists, not readable")
for oneName = {'LabelEdits', 'FaceFlips', 'Answers'}
    facts = nominal; facts.Files.Readable.(oneName{1}) = false;
    [~, findings] = fcn_INTERNAL_expect(facts, tables, 'error', {'ERR05'}, {zeros(1, 0)});
    assert(contains(findings.Evidence, oneName{1}));
end
% (not found: the file is not there at all)
facts = nominal; facts.Files.Exists.LampSources = false; facts.Files.Readable.LampSources = false;
fcn_INTERNAL_expect(facts, tables, 'nominal', {}, {});

% ERR00: what is neither nominal nor listed. The facts not in gather's
% form; a kind of folder that is no known word; edits with no mesh
[~, findings] = fcn_INTERNAL_expect(rmfield(nominal, 'LabelEdits'), tables, 'error', {'ERR00'}, {zeros(1, 0)});
assert(contains(findings.Evidence, 'LabelEdits.NumEmptyFilter'));
[~, findings] = fcn_INTERNAL_expect(rmfield(nominal, 'Depth'), tables, 'error', {'ERR00'}, {zeros(1, 0)});
assert(contains(findings.Evidence, 'Depth'));
fcn_INTERNAL_expect(struct('Kind', 'working'), tables, 'error', {'ERR00'}, {zeros(1, 0)});
fcn_INTERNAL_expect(42, tables, 'error', {'ERR00'}, {zeros(1, 0)});
facts = nominal; facts.Kind = 'elsewhere';
fcn_INTERNAL_expect(facts, tables, 'error', {'ERR00'}, {zeros(1, 0)});
facts = fcn_INTERNAL_newVehicleFacts(); facts.Files.Exists.FaceFlips = true; facts.Files.Readable.FaceFlips = true;
[~, findings] = fcn_INTERNAL_expect(facts, tables, 'error', {'ERR00'}, {zeros(1, 0)});
assert(contains(findings.Evidence, 'FaceFlips'));
% (the kind of folder against the flags made from it; an entry of the
% gates' facts for no gate of the table; a built mesh with no script)
facts = nominal; facts.Kind = 'library';   % (its flags still say "a working copy")
[~, findings] = fcn_INTERNAL_expect(facts, tables, 'error', {'ERR00', 'ERR00'}, {zeros(1, 0), zeros(1, 0)});
assert(contains(findings(1).Evidence, 'contradict'));
facts = nominal; facts.Gate(2).Key = 'someOtherGate';
[~, findings] = fcn_INTERNAL_expect(facts, tables, 'error', {'ERR00'}, {zeros(1, 0)});
assert(contains(findings.Evidence, 'Key'));
facts = nominal; facts.Files.Exists.Script = false; facts.Files.Readable.Script = false;
[~, findings] = fcn_INTERNAL_expect(fcn_INTERNAL_syncFacts(facts), tables, 'error', {'ERR00'}, {zeros(1, 0)});
assert(contains(findings.Evidence, 'no script'));

% RULING RL45: no default reads "known". Taking away any ONE field or
% twin that classify or decide reads leaves the folder an error (ERR00),
% never nominal. The list is the function's own list of what is read.
readPaths = {'ID', 'SetAsideTime', 'Depth', 'FlagSteady', 'Files.Exists', 'Files.Readable', 'Files.Exists.Mesh', 'Files.Readable.Stage1', ...
    'Files.MeshForms.Raw.FlagAsked', 'Files.MeshForms.Raw.FlagMesh', 'Files.MeshForms.Raw.Reason', ...
    'Files.MeshForms.Built.FlagAsked', 'Files.MeshForms.Built.FlagMesh', 'Files.MeshForms.Built.Reason', ...
    'Files.MeshForms.Stage1.FlagAsked', 'Files.MeshForms.Stage1.FlagFallback', 'Files.MeshForms.Stage1.Base', 'Files.MeshForms.Stage1.Reason', ...
    'Fingerprints', 'FlagFingerprintsKnown', 'BuildRecord', 'FlagBuildRecordKnown', ...
    'ScriptReplaysFlips', 'ScriptFromBodyStyle', 'FlagScriptFactsKnown', 'RawMeshExpectedKnown', ...
    'LabelEdits.FlagKnown', 'LabelEdits.NumEmptyFilter', 'LabelFingerprintsKnown', 'LabelFingerprints.Covers', ...
    'FaceFlips.NumMissing', 'FaceFlips.CoversFingerprint', 'FaceFlips.FlagRecordIsCurrent', 'FaceFlips.FlagRecordIsCurrentKnown', ...
    'RestedOn.Start', 'RestedOn.StartExists', 'RestedOn.FlagStartKnown', 'Answers.FlagKnown', 'Gate', ...
    'Lamps.FlagCountsKnown', 'Lamps.NumLampFaces', 'Lamps.NumWithoutKind', 'Lamps.FlagEveryLampHasKind', ...
    'Lamps.FlagUnitsKnown', 'Lamps.UnitsFromLabels', 'Lamps.UnitsInFile', ...
    'Review.FlagApproved', 'Review.NumReviewAnswered', 'Review.FlagAnswersMatch', 'Review.FlagAnswersMatchKnown', ...
    'Review.FlagRestedOnMatches', 'Review.FlagRestedOnKnown', 'AnswerKeys', ...
    'Commit.ChangedFiles', 'Commit.OnlyInLibrary', 'Commit.FlagLibraryChanged', 'Commit.FlagLibraryChangedKnown', ...
    'Library.FlagGiven', 'Library.ChangedSinceStart', 'Library.FolderFingerprintAtStart', 'Flags', ...
    'Gate.Key', 'Gate.Ran', 'Gate.Pass', 'Gate.CheckText', 'Gate.Fingerprint', 'Gate.Answer', 'Gate.AnswerFingerprint', 'Gate.Who', 'Gate.When', ...
    'Gate.FlagSkipped', 'Gate.Problem'};
for oneFlag = setdiff(tables.Words.Flags, {'findingPresent'})
    readPaths = [readPaths, {['Flags.' oneFlag{1}], ['Flags.' oneFlag{1} 'Known']}]; %#ok<AGROW>
end
assert(numel(readPaths) > 80);
for ithPath = 1:numel(readPaths)
    parts = strsplit(readPaths{ithPath}, '.');
    facts = nominal;
    if isscalar(parts)
        facts = rmfield(facts, parts{1});
    elseif numel(parts) == 2
        facts.(parts{1}) = rmfield(facts.(parts{1}), parts{2});
    elseif numel(parts) == 3
        facts.(parts{1}).(parts{2}) = rmfield(facts.(parts{1}).(parts{2}), parts{3});
    else
        facts.(parts{1}).(parts{2}).(parts{3}) = rmfield(facts.(parts{1}).(parts{2}).(parts{3}), parts{4});
    end
    [folderClass, findings] = fcn_CarMesh3D_processClassify(facts, Tables=tables);
    assert(strcmp(folderClass, 'error') && strcmp(findings(1).Code, 'ERR00') && contains(findings(1).Evidence, parts{end}), ...
        'With %s taken away the class is %s.', readPaths{ithPath}, folderClass);
    % (and so no commit: the state of an error folder has no step open and no gate passed)
    state = fcn_CarMesh3D_processDecide(facts, folderClass, findings, Tables=tables);
    assert(state.NumPassed == 0 && ~any([state.Steps.FlagOpen]) && ~fcn_CarMesh3D_processAllowed(state, 'commit', Tables=tables), ...
        'With %s taken away a commit is allowed.', readPaths{ithPath});
end

% An error and a repair row at once: the class is error, the errors come first
facts = nominal; facts.Files.Readable.Mesh = false; facts.FaceFlips.NumMissing = 2;
fcn_INTERNAL_expect(facts, tables, 'error', {'ERR03', 'ON06'}, {zeros(1, 0), 2});
assert(isempty(findobj('Number',figNum)));

%% TEST case: ERR04, an answer for a gate that is not in the steps list
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: ERR04\n', figNum);
% (rulings RL15, RL27: a key of the answers file that is neither a gate's
% Key nor one of the review's question keys)
% Found: one such key among the others
facts = nominal; facts.AnswerKeys = [facts.AnswerKeys, {'madeUpGate'}];
[~, findings] = fcn_INTERNAL_expect(facts, tables, 'error', {'ERR04'}, {zeros(1, 0)});
assert(contains(findings.Evidence, 'madeUpGate') && contains(findings.Evidence, 'lampsAndGlass') && contains(findings.Evidence, 'realism'));
% Not found: the two gates' keys and every one of the review's keys; and no key at all
assert(all(ismember({'lampsAndGlass', 'faceDirections'}, nominal.AnswerKeys)) && any(ismember(tables.ReviewKeys, nominal.AnswerKeys)));
fcn_INTERNAL_expect(nominal, tables, 'nominal', {}, {});
facts = nominal; facts.AnswerKeys = [{tables.Gates(1:2).Key}, tables.ReviewKeys];
fcn_INTERNAL_expect(facts, tables, 'nominal', {}, {});
facts = nominal; facts.AnswerKeys = cell(1, 0);
fcn_INTERNAL_expect(facts, tables, 'nominal', {}, {});
% Table-driven: a review key taken out of the table, or a gate's key changed, makes its answer unknown
changedTables = tables; changedTables.ReviewKeys = setdiff(tables.ReviewKeys, {'overall'}, 'stable');
[~, findings] = fcn_INTERNAL_expect(nominal, changedTables, 'error', {'ERR04'}, {zeros(1, 0)});
assert(contains(findings.Evidence, 'AnswerKeys holds: overall;'));
changedTables = tables; changedTables.Gates(1).Key = 'lampsAndWindows';
% (and the entry of the gates' facts with that key is then for no gate of the table: ERR00 as well)
[~, findings] = fcn_INTERNAL_expect(nominal, changedTables, 'error', {'ERR00', 'ERR04'}, {zeros(1, 0), zeros(1, 0)});
assert(contains(findings(2).Evidence, 'AnswerKeys holds: lampsAndGlass;') && contains(findings(1).Evidence, 'Key'));
assert(isempty(findobj('Number',figNum)));

%% TEST case: a set-aside copy has no state: nominal, and nothing else is looked at
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: a set-aside copy\n', figNum);
facts = nominal; facts.Kind = 'setAside'; facts.SetAsideTime = '2026-12-27_1601';
facts.Files.Readable.Mesh = false; facts.FaceFlips.NumMissing = 5;   % (would be an error and a finding in any other folder)
fcn_INTERNAL_expect(facts, tables, 'nominal', {}, {});
facts.Depth = 'quick';   % (at any depth: a set-aside copy's files are never looked at)
fcn_INTERNAL_expect(facts, tables, 'nominal', {}, {});
assert(isempty(findobj('Number',figNum)));

%% TEST case: facts of depth 'quick' are refused (rulings RL16, RL28)
figNum = 20009;
fprintf(1,'Figure %.0f: TEST case: quick facts are refused\n', figNum);
facts = nominal; facts.Depth = 'quick';
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processClassify(facts, Tables=tables)), 'CarMesh3D:factsNotFull'));
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processClassify(facts, Tables=tables, FigNum=-1)), 'CarMesh3D:factsNotFull'));
facts.Depth = '';
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processClassify(facts, Tables=tables)), 'CarMesh3D:factsNotFull'));
% (not refused: the same facts at depth 'full')
facts.Depth = 'full';
assert(isempty(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processClassify(facts, Tables=tables))));
assert(isempty(findobj('Number',figNum)));

%% TEST case: pure: the same inputs twice give the same outputs; no tables is an error
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: the same result twice; the tables are needed\n', figNum);
facts = nominal; facts.FaceFlips.NumMissing = 2; facts.Files.Readable.Journal = false;
[classOne, findingsOne] = fcn_CarMesh3D_processClassify(facts, Tables=tables);
[classTwo, findingsTwo] = fcn_CarMesh3D_processClassify(facts, Tables=tables);
assert(isequal(classOne, classTwo) && isequal(findingsOne, findingsTwo));
% (the tables fetched again give the same result too)
[classThree, findingsThree] = fcn_CarMesh3D_processClassify(facts, Tables=fcn_CarMesh3D_processSteps);
assert(isequal(classOne, classThree) && isequal(findingsOne, findingsThree));
% (without tables: an error, in fast mode too; the function fetches none)
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processClassify(nominal)), 'CarMesh3D:noTables'));
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processClassify(nominal, FigNum=-1)), 'CarMesh3D:noTables'));
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processClassify(nominal, Tables=struct('Steps', 1))), 'CarMesh3D:badInput'));
assert(isempty(findobj('Number',figNum)));

%% TEST case: exactly one class for every combination of twelve changes (constraint AC10)
figNum = 20007;
fprintf(1,'Figure %.0f: TEST case: one class for every combination\n', figNum);
changes = { ...
    @(f) setfield(f, 'ScriptReplaysFlips', false), ...
    @(f) fcn_INTERNAL_set(f, {'FaceFlips', 'NumMissing'}, 4), ...
    @(f) fcn_INTERNAL_set(f, {'LabelEdits', 'NumEmptyFilter'}, 2), ...
    @(f) fcn_INTERNAL_set(f, {'RestedOn', 'Start'}, []), ...
    @(f) fcn_INTERNAL_set(f, {'Commit', 'FlagLibraryChanged'}, true), ...
    @(f) fcn_INTERNAL_set(f, {'Files', 'Exists', 'Stage1'}, false), ...
    @(f) fcn_INTERNAL_set(f, {'Files', 'Readable', 'Answers'}, false), ...
    @(f) fcn_INTERNAL_set(f, {'Files', 'Exists', 'Parameters'}, false), ...
    @(f) fcn_INTERNAL_set(f, {'Files', 'Exists', 'RawMesh'}, false), ...
    @(f) fcn_INTERNAL_set(f, {'Files', 'Exists', 'Mesh'}, false), ...
    @(f) setfield(f, 'AnswerKeys', {'x'}), ...
    @(f) fcn_INTERNAL_set(f, {'Lamps', 'UnitsInFile'}, {})};   % (the last one is no finding: ruling RL22)
errorChanges = [7 8 9 10 11];          % (each of these alone makes an error, or does with the others)
repairChanges = 1:6;
numCombinations = 2^numel(changes);
classCounts = struct('nominal', 0, 'offNominal', 0, 'error', 0);
for ithCombination = 0:numCombinations - 1
    flagOn = bitget(ithCombination, 1:numel(changes)) == 1;
    facts = nominal;
    for ithChange = find(flagOn)
        facts = changes{ithChange}(facts);
    end
    [folderClass, findings] = fcn_CarMesh3D_processClassify(facts, Tables=tables, FigNum=-1);
    assert(any(strcmp(folderClass, {'nominal', 'offNominal', 'error'})), 'Combination %d: the class is %s', ithCombination, folderClass);
    classCounts.(folderClass) = classCounts.(folderClass) + 1;
    % (the class follows from the findings, and only from them)
    flagErrorFinding = any(startsWith({findings.Code}, 'ERR'));
    switch folderClass
        case 'nominal'
            assert(isempty(findings), 'Combination %d: nominal with findings', ithCombination);
            assert(~any(flagOn([repairChanges errorChanges])), 'Combination %d: nominal, yet something was changed', ithCombination);
        case 'offNominal'
            assert(~isempty(findings) && ~flagErrorFinding && all(ismember({findings.Code}, {repairs.Code})), 'Combination %d: offNominal', ithCombination);
            assert(any(flagOn(repairChanges)) && ~any(flagOn(errorChanges)), 'Combination %d: offNominal, by the wrong changes', ithCombination);
        case 'error'
            assert(flagErrorFinding, 'Combination %d: error with no error finding', ithCombination);
            assert(any(flagOn(errorChanges)), 'Combination %d: error, with none of the changes that make one', ithCombination);
    end
    % (every finding names a repair from the table, or is an error with none)
    for ithFinding = 1:numel(findings)
        assert(~isempty(findings(ithFinding).Text) && ~isempty(findings(ithFinding).Evidence));
        assert(startsWith(findings(ithFinding).Code, 'ERR') == isempty(findings(ithFinding).Repair));
    end
end
assert(classCounts.nominal >= 1 && classCounts.offNominal >= 1 && classCounts.error >= 1);
assert(classCounts.nominal + classCounts.offNominal + classCounts.error == numCombinations);
assert(isempty(findobj('Number',figNum)));

%% TEST case: table-driven: a changed value of the repair table changes the result, with no change of code
figNum = 20008;
fprintf(1,'Figure %.0f: TEST case: a changed table\n', figNum);
facts = nominal; facts.FaceFlips.NumMissing = 3;
indexON06 = find(strcmp({repairs.Code}, 'ON06'));
% (the row's words, steps and "asks" are the finding's)
changedTables = tables;
changedTables.Repairs(indexON06).Steps = [2 3];
changedTables.Repairs(indexON06).FlagAsks = false;
changedTables.Repairs(indexON06).Repair = 'a repair made up for this test';
[~, findings] = fcn_INTERNAL_expect(facts, changedTables, 'offNominal', {'ON06'}, {[2 3]});
assert(~findings.FlagAsks && strcmp(findings.Repair, 'a repair made up for this test'));
% (the row marked "not detectable", or found by the health check: not reported)
changedTables = tables; changedTables.Repairs(indexON06).FlagDetectable = false;
fcn_INTERNAL_expect(facts, changedTables, 'nominal', {}, {});
changedTables = tables; changedTables.Repairs(indexON06).FoundBy = 'health';
fcn_INTERNAL_expect(facts, changedTables, 'nominal', {}, {});
% (the row taken out of the table: what is seen is no longer a listed
% finding, so the folder is an error: fail closed)
changedTables = tables; changedTables.Repairs(indexON06) = [];
[~, findings] = fcn_INTERNAL_expect(facts, changedTables, 'error', {'ERR00'}, {zeros(1, 0)});
assert(contains(findings.Evidence, 'ON06'));
% (a row for classify that the function has no test for: the table and
% the code must change together)
changedTables = tables; changedTables.Repairs(end+1) = changedTables.Repairs(indexON06); changedTables.Repairs(end).Code = 'ON99';
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processClassify(nominal, Tables=changedTables)), 'CarMesh3D:badTable'));
% (StepsFrom: with 'fixed', the steps the evidence names are not added)
facts = nominal; facts.Commit.FlagLibraryChanged = true; facts.Library.ChangedSinceStart.Flips = true;
changedTables = tables; changedTables.Repairs(strcmp({repairs.Code}, 'ON08')).StepsFrom = 'fixed';
fcn_INTERNAL_expect(facts, changedTables, 'offNominal', {'ON08'}, {7});
% (which file is which step's is the steps table's, ruling RL31: with the
% flips listed under step 3, a change of the library's flips touches step 3)
changedTables = tables; changedTables.Steps(3).Files = cell(1, 0); changedTables.Steps(4).Files = [tables.Steps(4).Files, {'Flips'}];
fcn_INTERNAL_expect(facts, changedTables, 'offNominal', {'ON08'}, {[3 7]});
changedTables = tables; changedTables.Steps(3).Files = cell(1, 0);
fcn_INTERNAL_expect(facts, changedTables, 'offNominal', {'ON08'}, {7});
% (tables of an older form, with no list of the review's keys, are refused)
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processClassify(nominal, Tables=rmfield(tables, 'ReviewKeys'))), 'CarMesh3D:badInput'));
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processClassify(nominal, Tables=rmfield(tables, 'ReviewKeys'), FigNum=-1)), 'CarMesh3D:badInput'));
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
facts = nominal; facts.LabelEdits.NumEmptyFilter = 1;
[wantedClass, wantedFindings] = fcn_CarMesh3D_processClassify(facts, Tables=tables);
[fastClass, fastFindings] = fcn_CarMesh3D_processClassify(facts, Tables=tables, FigNum=[]);
assert(isequal(fastClass, wantedClass) && isequal(fastFindings, wantedFindings));
assert(isempty(findobj('Number',figNum)));

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
[fastClass, fastFindings] = fcn_CarMesh3D_processClassify(facts, Tables=tables, FigNum=-1);
assert(isequal(fastClass, wantedClass) && isequal(fastFindings, wantedFindings));
assert(isempty(findobj('Number',figNum)));

%% BUG cases
% (none)

%% Fail conditions
if 1==0
    %% No tables: the function does not fetch them itself
    fcn_CarMesh3D_processClassify(fcn_INTERNAL_nominalFacts());

    %% FigNum is not a number
    fcn_CarMesh3D_processClassify(fcn_INTERNAL_nominalFacts(), Tables=fcn_CarMesh3D_processSteps, FigNum='one');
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

%% fcn_INTERNAL_expect
function [folderClass, findings] = fcn_INTERNAL_expect(facts, tables, wantedClass, wantedCodes, wantedSteps)
% Classifies the facts and checks the class, the findings' codes in order,
% and the steps each finding touches
[folderClass, findings] = fcn_CarMesh3D_processClassify(facts, Tables=tables);
assert(strcmp(folderClass, wantedClass), 'The class is %s, not %s (findings: %s).', folderClass, wantedClass, strjoin({findings.Code}, ', '));
assert(isequal({findings.Code}, reshape(wantedCodes, 1, numel(wantedCodes))) || (isempty(findings) && isempty(wantedCodes)), ...
    'The findings are %s, not %s.', strjoin({findings.Code}, ', '), strjoin(wantedCodes, ', '));
assert(isequal(size(findings, 1), 1));
for ithFinding = 1:numel(findings)
    assert(isequal(findings(ithFinding).Steps, wantedSteps{ithFinding}), 'Finding %s touches steps [%s], not [%s].', findings(ithFinding).Code, ...
        num2str(findings(ithFinding).Steps), num2str(wantedSteps{ithFinding}));
    assert(isequal(size(findings(ithFinding).Steps, 1), 1) && islogical(findings(ithFinding).FlagAsks));
    assert(ischar(findings(ithFinding).Text) && ischar(findings(ithFinding).Evidence) && ischar(findings(ithFinding).Repair));
end
end % Ends fcn_INTERNAL_expect

%% fcn_INTERNAL_errorOf
function identifier = fcn_INTERNAL_errorOf(call)
% The identifier of the error a call stops with; '' when it does not stop
identifier = '';
try
    call();
catch callError
    identifier = callError.identifier;
end
end % Ends fcn_INTERNAL_errorOf

%% fcn_INTERNAL_set
function facts = fcn_INTERNAL_set(facts, path, value)
% Sets one nested field of the facts (for a list of changes)
facts = setfield(facts, path{:}, value);
end % Ends fcn_INTERNAL_set

%% fcn_INTERNAL_newVehicleFacts
function facts = fcn_INTERNAL_newVehicleFacts()
% Made-up facts of a new vehicle: a script and parameters, and nothing
% made yet (no mesh, no edits, no answers)
facts = fcn_INTERNAL_nominalFacts();
fileNames = fieldnames(facts.Files.Exists);
for ithFile = 1:numel(fileNames)
    flagThere = any(strcmp(fileNames{ithFile}, {'Script', 'Parameters'}));
    facts.Files.Exists.(fileNames{ithFile}) = flagThere;
    facts.Files.Readable.(fileNames{ithFile}) = flagThere;
end
formNames = fieldnames(facts.Files.MeshForms);
for ithForm = 1:numel(formNames)
    facts.Files.MeshForms.(formNames{ithForm}) = struct('FlagAsked', true, 'FlagMesh', false, 'Base', '', 'FlagFallback', false, 'Reason', 'no file', 'BuildRecord', '');
end
facts.Fingerprints = struct('Labels', '', 'Flips', '', 'Script', 'S1', 'Parameters', 'P1', 'RawMesh', '', 'Mesh', '');
facts.BuildRecord = [];
facts.BuildRecordExists = false;
facts.LabelEdits = struct('Exists', false, 'Readable', false, 'FlagKnown', true, 'NumEdits', 0, 'NumEmptyFilter', 0);
facts.LabelFingerprintsKnown = false;
facts.LabelFingerprints = struct('Covers', '', 'Names', '');
facts.FaceFlips = struct('Exists', false, 'Readable', false, 'FlagNumSavedKnown', true, 'NumSaved', 0, 'NumMissing', 0, ...
    'CoversFingerprint', '', 'FlagRecordIsCurrent', false, 'FlagRecordIsCurrentKnown', true);
facts.RestedOn.Flips = [];   % (the start record stays: the copy was made with one)
facts.RestedOn.FlipsExists = false;
facts.RestedOn.FlipsReadable = false;
facts.RawMeshExpectedKnown = false;
facts.Answers = struct('Exists', false, 'Readable', false, 'FlagKnown', true);
for ithGate = 1:2
    facts.Gate(ithGate).Ran = false;
    facts.Gate(ithGate).Pass = false;
    facts.Gate(ithGate).CheckText = '';
    facts.Gate(ithGate).Fingerprint = '';
    facts.Gate(ithGate).Answer = '';
    facts.Gate(ithGate).AnswerFingerprint = '';
    facts.Gate(ithGate).Who = '';
    facts.Gate(ithGate).When = '';
    facts.Gate(ithGate).Problem = 'there is no mesh';
end
facts.Lamps = struct('FlagCountsKnown', false, 'NumLampFaces', NaN, 'NumWithoutKind', NaN, 'FlagEveryLampHasKind', false, 'CountsMeshForm', '', ...
    'FlagUnitsKnown', false, 'UnitsFromLabels', {cell(1, 0)}, 'UnitsInFile', {cell(1, 0)});
facts.Review = struct('FlagApproved', false, 'NumReviewAnswered', 0, 'FlagAnswersMatch', false, 'FlagAnswersMatchKnown', true, ...
    'NotKnownChecks', {cell(1, 0)}, 'MeshForm', '', 'FlagSkipped', false, 'FlagRestedOnMatches', false, 'FlagRestedOnKnown', false);
facts.AnswerKeys = cell(1, 0);
facts.Commit.ChangedFiles = cell(1, 0);
facts = fcn_INTERNAL_syncFacts(facts);
end % Ends fcn_INTERNAL_newVehicleFacts

%% fcn_INTERNAL_libraryFacts
function facts = fcn_INTERNAL_libraryFacts()
% Made-up facts of the same vehicle's LIBRARY folder, gathered with the
% place of its working copy given (none is there): no start record, no
% comparison with a library
facts = fcn_INTERNAL_nominalFacts();
facts.Kind = 'library';
facts.Folder = 'C:\made\up\Data\2026_Test_Made_Up';
facts.RestedOn.Start = [];
noChange = struct('Labels', false, 'Flips', false, 'Script', false, 'Parameters', false, 'RawMesh', false, 'Mesh', false);
facts.Library = struct('FlagGiven', false, 'Folder', '', ...
    'Fingerprints', struct('Labels', '', 'Flips', '', 'Script', '', 'Parameters', '', 'RawMesh', '', 'Mesh', ''), ...
    'DiffersFromFolder', noChange, 'FlagKnown', false, 'ComparedWithStart', noChange, 'ChangedSinceStart', noChange, 'NotInStart', {cell(1, 0)}, ...
    'FlagSameAsFolder', false, 'FingerprintsUnreadable', {cell(1, 0)}, 'FolderFingerprintAtStart', '', 'FolderFingerprint', '', 'FlagFolderFingerprintKnown', false);
facts.Commit = struct('ChangedFiles', {cell(1, 0)}, 'FlagChangedFilesKnown', false, 'OnlyInLibrary', {cell(1, 0)}, ...
    'Unreadable', {cell(1, 0)}, 'FlagLibraryChanged', false, 'FlagLibraryChangedKnown', false);
facts.WorkingCopy = struct('FlagGiven', true, 'Folder', 'C:\made\up\Working\2026_Test_Made_Up', 'FlagKnown', true, 'FlagExists', false, 'FlagParentExists', true);
facts = fcn_INTERNAL_syncFacts(facts);
end % Ends fcn_INTERNAL_libraryFacts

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
flags = struct();
flags.inLibrary = flagLibrary;
flags.inLibraryKnown = true;
flags.isWorkingCopy = flagWorking;
flags.isWorkingCopyKnown = true;
flags.noWorkingCopy = flagLibrary && facts.WorkingCopy.FlagKnown && ~facts.WorkingCopy.FlagExists;
flags.noWorkingCopyKnown = facts.WorkingCopy.FlagKnown || flagWorking;
flags.workingCopyWithChanges = flagWorking && facts.Commit.FlagChangedFilesKnown && ~isempty(facts.Commit.ChangedFiles);
flags.workingCopyWithChangesKnown = facts.Commit.FlagChangedFilesKnown || ~flagWorking;
flags.meshExists = facts.Files.Exists.Mesh;
flags.meshExistsKnown = ~strcmp(facts.Kind, 'setAside');
flags.noMesh = ~facts.Files.Exists.Mesh && flags.meshExistsKnown;
flags.noMeshKnown = flags.meshExistsKnown;
flagCompared = ~isempty(facts.RestedOn.Start) && facts.Library.FlagGiven && facts.Commit.FlagLibraryChangedKnown;
flags.libraryUnchanged = flagCompared && ~facts.Commit.FlagLibraryChanged;
flags.libraryUnchangedKnown = flagCompared;
flags.importInputsExist = facts.Files.Exists.Script && facts.Files.Exists.Parameters;
flags.importInputsExistKnown = ~strcmp(facts.Kind, 'setAside');
facts.Flags = flags;
end % Ends fcn_INTERNAL_syncFacts

%% fcn_INTERNAL_nominalFacts
function facts = fcn_INTERNAL_nominalFacts()
% Made-up facts of a healthy working copy with every step done and every
% gate answered Yes, in the form fcn_CarMesh3D_processGather returns them
% at depth 'full' (its header lists the fields). Every fact is known.
% Nothing here is read from a file: the fingerprints are short made-up
% words. (The same helper is in the three test scripts of classify,
% decide and allowed: a test script cannot share a local function.)
fileNames = {'Script', 'Parameters', 'RawMesh', 'LabelEdits', 'FaceFlips', 'LampFunctions', 'LampSources', ...
    'Mesh', 'Levels', 'Outline', 'Journal', 'Answers', 'BuildRecord', 'Stage1'};
facts = struct();
facts.Kind = 'working';
facts.KindFrom = 'made up for a test';
facts.ID = '2026_Test_Made_Up';
facts.Folder = 'C:\made\up\Working\2026_Test_Made_Up';
facts.SetAsideTime = '';
facts.Depth = 'full';
for ithFile = 1:numel(fileNames)
    facts.Files.Exists.(fileNames{ithFile}) = true;
    facts.Files.Readable.(fileNames{ithFile}) = true;
    facts.Files.Checked.(fileNames{ithFile}) = 'variables';
end
facts.Files.MeshForms.Raw = struct('FlagAsked', true, 'FlagMesh', true, 'Base', 'raw', 'FlagFallback', false, 'Reason', '');
facts.Files.MeshForms.Stage1 = struct('FlagAsked', true, 'FlagMesh', true, 'Base', 'stage1', 'FlagFallback', false, 'Reason', '');
facts.Files.MeshForms.Built = struct('FlagAsked', true, 'FlagMesh', true, 'Base', 'built', 'FlagFallback', false, 'Reason', '');
facts.Files.MeshForms.Labeled = struct('FlagAsked', true, 'FlagMesh', true, 'Base', 'stage1', 'FlagFallback', false, 'Reason', '');
facts.Fingerprints = struct('Labels', 'L1', 'Flips', 'F1', 'Script', 'S1', 'Parameters', 'P1', 'RawMesh', 'R1', 'Mesh', 'M1');
facts.BuildRecord = struct('Labels', 'L1', 'Flips', 'F1', 'Script', 'S1', 'Parameters', 'P1', 'RawMesh', 'R1');
facts.ScriptReplaysFlips = true;
facts.ScriptFromBodyStyle = false;
facts.FlagScriptFactsKnown = true;
facts.RawMeshNote = '';
facts.LabelEdits = struct('NumEdits', 3, 'NumEmptyFilter', 0);
facts.LabelFingerprintsKnown = true;
facts.LabelFingerprints = struct('Covers', 'C1', 'Names', 'N1');
facts.FaceFlips = struct('NumSaved', 5, 'NumMissing', 0, 'CoversFingerprint', 'C1', 'FlagRecordIsCurrent', true);
facts.RestedOn = struct('Flips', struct('Covers', 'C1', 'Flips', 'F1'), 'Start', struct('Labels', 'L0', 'Flips', 'F0'));
facts.Gate = struct('Key', {'lampsAndGlass', 'faceDirections'}, 'Ran', true, 'Pass', true, ...
    'CheckText', {'Lamps and glass are told apart', '1.9% of the told faces point in'}, 'Fingerprint', {'G1', 'G2'}, ...
    'Answer', 'Yes', 'AnswerFingerprint', {'G1', 'G2'}, 'Who', 'TESTER', 'When', '2026-12-27 10:00', 'FlagSkipped', false, 'Problem', '');
facts.Files.MeshForms.Display = struct('FlagAsked', true, 'FlagMesh', true, 'Base', 'built', 'FlagFallback', false, 'Reason', '');
formNames = fieldnames(facts.Files.MeshForms);
for ithForm = 1:numel(formNames)
    facts.Files.MeshForms.(formNames{ithForm}).BuildRecord = '';
end
facts.Files.MeshForms.Display.BuildRecord = 'labelsSame';
% (the stage-1 cache was made from what the folder holds now; not part of the state. Provisional, Q180)
facts.Stage1Cache = struct('FlagKnown', true, 'FlagInputsDiffer', false, 'InputsThatDiffer', {cell(1, 0)});
[facts.Gate.Note] = deal('');
facts.FlagSteady = true;
facts.FingerprintsUnreadable = cell(1, 0);
facts.FlagFingerprintsKnown = true;
facts.BuildRecordExists = true;
facts.FlagBuildRecordKnown = true;
facts.RawMeshExpectedKnown = true;
facts.LabelEdits = struct('Exists', true, 'Readable', true, 'FlagKnown', true, 'NumEdits', 3, 'NumEmptyFilter', 0);
facts.FaceFlips = struct('Exists', true, 'Readable', true, 'FlagNumSavedKnown', true, 'NumSaved', 5, 'NumMissing', 0, ...
    'CoversFingerprint', 'C1', 'FlagRecordIsCurrent', true, 'FlagRecordIsCurrentKnown', true);
facts.RestedOn = struct('Flips', struct('Kind', 'flips', 'Fingerprints', struct('Covers', 'C1', 'Flips', 'F1'), 'When', '2026-12-27 09:00:00', 'Who', 'TESTER'), ...
    'Start', struct('Kind', 'start', 'Fingerprints', struct('Labels', 'L0', 'Flips', 'F0', 'Folder', 'FF1'), 'When', '2026-12-27 08:00:00', 'Who', 'TESTER'), ...
    'FlipsExists', true, 'FlipsReadable', true, 'StartExists', true, 'StartReadable', true, 'FlagFlipsKnown', true, 'FlagStartKnown', true);
facts.Answers = struct('Exists', true, 'Readable', true, 'FlagKnown', true);
facts.Script = struct('FlagRead', true, 'FlagHoldsFlipCall', true, 'FlagFromBodyStyle', false, 'FlagFromBodyStyleKnown', true, 'Fingerprint', 'S1');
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
facts.Library = struct('FlagGiven', true, 'Folder', 'C:\made\up\Data\2026_Test_Made_Up', ...
    'Fingerprints', struct('Labels', 'L0', 'Flips', 'F0', 'Script', 'S1', 'Parameters', 'P1', 'RawMesh', 'R1', 'Mesh', 'M0'), ...
    'DiffersFromFolder', noChange, 'FlagKnown', true, 'ComparedWithStart', allCompared, 'ChangedSinceStart', noChange, 'NotInStart', {cell(1, 0)}, ...
    'FlagSameAsFolder', false, 'FingerprintsUnreadable', {cell(1, 0)}, 'FolderFingerprintAtStart', 'FF1', 'FolderFingerprint', 'FF1', 'FlagFolderFingerprintKnown', true);
facts.WorkingCopy = struct('FlagGiven', false, 'Folder', '', 'FlagKnown', false, 'FlagExists', false, 'FlagParentExists', false);
facts.NotKnown = cell(0, 2);
facts = fcn_INTERNAL_syncFacts(facts);
end % Ends fcn_INTERNAL_nominalFacts
