% script_test_fcn_CarMesh3D_processAllowed.m
% Tests fcn_CarMesh3D_processAllowed
% Whether an action is allowed in a state, read from the transitions
% table: every row allowed where it should be and refused where a
% forbidden row or a rule of reading says so. The states are worked out
% from made-up facts (classify, then decide): no vehicle, no file and no
% window is needed. The tables are fetched here, in the test, and handed
% to the functions.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processAllowed
%   % * First write (drafted with Claude)
%   % * After the rulings RL18 to RL39 (drafted with Claude): the flags of
%   %   % the state, known and not known; the library's folder and a folder
%   %   % of kind 'other'; a held gate; no mode named; what a finding
%   %   % locks; notices handed to a repair; gates with no check
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processAllowed
%   % * Row TR19 of the tables (ruling RL77; drafted with Claude): the
%   %   % state CoversMoved with its three checks; where row TR07 is
%   %   % taken out of the table, row TR19 is taken out with it
%   % * Tables of version 2026-12-28c (drafted with Claude): the repair
%   %   % of ON01 is refused by the table, with its reason (ruling RL67);
%   %   % the rows of a repeat that changes nothing (TR20 to TR23, ruling
%   %   % RL79) allow exactly what the row with a change allows, and
%   %   % where a row is changed or taken out, its twin is too
%   % * Row TR24 (ruling RL86; drafted with Claude): its two checks,
%   %   % allowed exactly when TR08 is, and changed with TR08
%   % * The made-up facts gain Stage1Cache, as gather's now have it
%   %   % (drafted with Claude; provisional, open question Q180)

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_processAllowed
%   % * Row FT06 (data the writer refuses) has no case here: a state does
%   %   % not show it (see the function's header)

%% Set up the workspace
close all;

%% DEMO case: may the mesh be built in this state?
figNum = 10001;
titleString = sprintf('DEMO case: may the mesh be built in this state?');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% For automatic testing only: the state of a made-up healthy working copy
% (in real use: gather the facts of a folder, classify them, decide)
tables = fcn_CarMesh3D_processSteps;
state = fcn_INTERNAL_stateOf(fcn_INTERNAL_nominalFacts(), tables);

% state: the state of a folder, from fcn_CarMesh3D_processDecide
% 'build': the action's key, as in the transitions table
% Tables: the tables of the process; the function does not fetch them itself
% FigNum: given, so the answer is printed (nothing is plotted)
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(state, 'build', Tables=tables, FigNum=figNum);

% Check variable types and sizes
assert(islogical(flagAllowed) && isscalar(flagAllowed));
assert(ischar(reason) && isrow(reason));

% Check variable values: gates 1 and 2 are passed, in a working copy, so
% the build is allowed, by row TR08
assert(flagAllowed);
buildRow = tables.Transitions(strcmp({tables.Transitions.ID}, 'TR08'));
assert(strcmp(reason, sprintf('Allowed by row TR08 (build): %s.', buildRow.AllowedWhenText)));

% Nothing is plotted
assert(isempty(findobj('Number',figNum)));

%% TEST case: every transition row, allowed in a state where it should be and refused where it should not
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: every row, allowed and refused\n', figNum);
tables = fcn_CarMesh3D_processSteps;
nominal = fcn_INTERNAL_nominalFacts();
states = struct();
states.Nominal = fcn_INTERNAL_stateOf(nominal, tables);
facts = nominal; facts.Gate(1).Fingerprint = 'changed';
states.GateOneStale = fcn_INTERNAL_stateOf(facts, tables);
facts = nominal; facts.Gate(1).Answer = 'No';
states.GateOneFailed = fcn_INTERNAL_stateOf(facts, tables);
facts = nominal; facts.Gate(2).Answer = 'No';
states.GateTwoFailed = fcn_INTERNAL_stateOf(facts, tables);
facts = nominal; facts.Lamps.NumWithoutKind = 2;
states.GateFourOpen = fcn_INTERNAL_stateOf(facts, tables);
facts = nominal; facts.Files.Exists.LampFunctions = false; facts.Files.Readable.LampFunctions = false;
states.GateFiveOpen = fcn_INTERNAL_stateOf(facts, tables);
facts = nominal; facts.Review.FlagApproved = false;
states.NotApproved = fcn_INTERNAL_stateOf(facts, tables);
facts = nominal; facts.Review.NumReviewAnswered = 0; facts.Review.FlagApproved = false;
states.NotReviewed = fcn_INTERNAL_stateOf(facts, tables);
states.NoFlips = fcn_INTERNAL_stateOf(fcn_INTERNAL_noFlips(nominal), tables);
facts = nominal; facts.Commit.ChangedFiles = cell(1, 0);
states.NoChanges = fcn_INTERNAL_stateOf(facts, tables);
states.NewVehicle = fcn_INTERNAL_stateOf(fcn_INTERNAL_newVehicleFacts(), tables);
facts = fcn_INTERNAL_newVehicleFacts(); facts.Files.Exists.Script = false; facts.Files.Readable.Script = false;
states.NoScript = fcn_INTERNAL_stateOf(facts, tables);
facts = nominal; facts.ScriptReplaysFlips = false;
states.NoReplay = fcn_INTERNAL_stateOf(facts, tables);                    % (off-nominal, ON10: step 2 cannot start)
states.Library = fcn_INTERNAL_stateOf(fcn_INTERNAL_libraryFacts(), tables);
facts = nominal; facts.Kind = 'other';
states.OtherKind = fcn_INTERNAL_stateOf(facts, tables);
facts = nominal; facts.FaceFlips.NumMissing = 3;
states.FlipsMissing = fcn_INTERNAL_stateOf(facts, tables);                % (off-nominal, ON06)
facts = nominal; facts.Commit.FlagLibraryChanged = true; facts.Library.ChangedSinceStart.Flips = true;
states.LibraryChanged = fcn_INTERNAL_stateOf(facts, tables);              % (off-nominal, ON08)
facts = nominal; facts.RestedOn.Start = []; facts.RestedOn.StartExists = false;
states.NoStartRecord = fcn_INTERNAL_stateOf(facts, tables);               % (off-nominal, ON11)
facts = nominal; facts.Gate(1).AnswerFingerprint = '';
states.NoFingerprint = fcn_INTERNAL_stateOf(facts, tables);               % (off-nominal, ON04)
facts = nominal; facts.Files.Readable.Mesh = false;
states.Error = fcn_INTERNAL_stateOf(facts, tables);                       % (error, ERR03)
% (ruling RL77: the covers are no longer the covers in the flips' record,
% gate 1 is passed again: step 2 is out of date, and only a save of the
% flips, row TR19 when they are the same flips, makes it done again)
facts = nominal; facts.LabelFingerprints.Covers = 'C2';
states.CoversMoved = fcn_INTERNAL_stateOf(facts, tables);
assert(strcmp(states.CoversMoved.Class, 'nominal') && strcmp(states.CoversMoved.Steps(2).State, 'outOfDate') && strcmp(states.CoversMoved.Gates(1).State, 'passed'));
assert(strcmp(states.FlipsMissing.Class, 'offNominal') && strcmp(states.LibraryChanged.Class, 'offNominal') && strcmp(states.Error.Class, 'error'));
assert(isequal({states.NoStartRecord.Findings.Code}, {'ON11'}) && isequal({states.NoFingerprint.Findings.Code}, {'ON04'}));
assert(strcmp(states.Library.Class, 'nominal') && strcmp(states.OtherKind.Class, 'nominal'));

% One line per check: the row it is about, the state, the action, the
% target, the mode, allowed?, and words the reason must hold
checks = { ...
    'TR01', 'Library',       'makeWorkingCopy',   [],     '',           true,  {'TR01'}
    'TR01', 'Nominal',       'makeWorkingCopy',   [],     '',           false, {'the flag "inLibrary" is false'}
    'TR01', 'Error',         'makeWorkingCopy',   [],     '',           false, {'FT05', 'classed error'}
    'TR02', 'Nominal',       'saveLabelEdits',    [],     'markCovers', true,  {'TR02'}
    'TR02', 'GateOneStale',  'saveLabelEdits',    [],     'markCovers', true,  {'TR02'}
    'TR02', 'GateOneFailed', 'saveLabelEdits',    [],     'markCovers', true,  {'TR02'}
    'TR02', 'NewVehicle',    'saveLabelEdits',    [],     'markCovers', false, {'the flag "meshExists" is false'}
    'TR16', 'Nominal',       'saveLabelEdits',    [],     'nameLamps',  true,  {'TR02'}
    'TR16', 'GateTwoFailed', 'saveLabelEdits',    [],     'nameLamps',  false, {'gate 2', 'is not passed or implied'}
    'TR16', 'Nominal',       'saveLabelEdits',    [],     '',           false, {'no mode was named', 'markCovers, nameLamps'}
    'TR16', 'Nominal',       'saveLabelEdits',    [],     'paintAll',   false, {'no alternative for the mode "paintAll"'}
    'TR04', 'Nominal',       'answerGate',        1,      '',           true,  {'TR04'}
    'TR04', 'Nominal',       'answerGate',        2,      '',           true,  {'TR04'}
    'TR04', 'GateOneStale',  'answerGate',        1,      '',           true,  {'TR04'}
    'TR04', 'GateTwoFailed', 'answerGate',        2,      '',           true,  {'TR04'}
    'TR04', 'NoFingerprint', 'answerGate',        1,      '',           true,  {'TR04'}
    'FT01', 'GateOneFailed', 'answerGate',        2,      '',           false, {'FT01', 'gate 2 is held by gate 1', 'D011'}
    'FT01', 'GateTwoFailed', 'answerGate',        5,      '',           false, {'FT01', 'gate 5 is held by gate 2'}
    'TR04', 'NoFlips',       'answerGate',        2,      '',           false, {'"Turn faces outward" is not done'}
    'TR04', 'Nominal',       'answerGate',        3,      '',           false, {'gate 3 has no check of its own'}
    'TR04', 'Nominal',       'answerGate',        6,      '',           false, {'gate 6 has no check of its own'}
    'TR04', 'Nominal',       'answerGate',        [],     '',           false, {'Target='}
    'TR04', 'Nominal',       'answerGate',        9,      '',           false, {'not a gate of the table'}
    'TR07', 'Nominal',       'saveFaceFlips',     [],     '',           true,  {'TR'}
    'TR07', 'NoFlips',       'saveFaceFlips',     [],     '',           true,  {'TR'}
    'TR07', 'FlipsMissing',  'saveFaceFlips',     [],     '',           true,  {'TR'}
    'FT03', 'GateOneStale',  'saveFaceFlips',     [],     '',           false, {'FT03', 'gate 1', 'it is stale', 'R5'}
    'FT03', 'GateOneFailed', 'saveFaceFlips',     [],     '',           false, {'FT03', 'it is failed'}
    'TR19', 'CoversMoved',   'saveFaceFlips',     [],     '',           true,  {'TR'}
    'TR19', 'CoversMoved',   'answerGate',        2,      '',           false, {'"Turn faces outward" is not done'}
    'TR19', 'CoversMoved',   'build',             [],     '',           false, {'gate 2'}
    'TR08', 'Nominal',       'build',             [],     '',           true,  {'TR08'}
    'TR08', 'NoStartRecord', 'build',             [],     '',           true,  {'TR08'}
    'FT02', 'GateTwoFailed', 'build',             [],     '',           false, {'FT02', 'gate 2', '"Do all faces point out?"', 'it is failed'}
    'FT02', 'GateOneStale',  'build',             [],     '',           false, {'FT02', 'gate 1', 'it is stale'}
    'TR24', 'Nominal',       'build',             [],     '',           true,  {'TR'}
    'TR24', 'GateTwoFailed', 'build',             [],     '',           false, {'gate 2'}
    'TR09', 'Nominal',       'saveLampFunctions', [],     '',           true,  {'TR'}
    'TR09', 'GateFiveOpen',  'saveLampFunctions', [],     '',           true,  {'TR'}
    'TR09', 'GateFourOpen',  'saveLampFunctions', [],     '',           false, {'gate 4', 'is not passed or implied'}
    'TR18', 'Nominal',       'saveReviewAnswers', [],     '',           true,  {'TR18'}
    'TR18', 'NotReviewed',   'saveReviewAnswers', [],     '',           true,  {'TR18'}
    'TR18', 'GateFiveOpen',  'saveReviewAnswers', [],     '',           false, {'gate 5', 'is not passed or implied'}
    'TR10', 'Nominal',       'approveReview',     [],     '',           true,  {'TR10'}
    'TR10', 'NotApproved',   'approveReview',     [],     '',           true,  {'TR10'}
    'TR10', 'NotReviewed',   'approveReview',     [],     '',           false, {'step 6 "Review all gates" is not done', 'it is notDone'}
    'TR10', 'GateFiveOpen',  'approveReview',     [],     '',           false, {'gate 5', 'is not passed or implied'}
    'TR11', 'Nominal',       'commit',            [],     '',           true,  {'TR11'}
    'TR11', 'NotApproved',   'commit',            [],     '',           false, {'gate 6', 'is not passed or implied'}
    'TR11', 'LibraryChanged', 'commit',           [],     '',           false, {'the flag "libraryUnchanged" is false', 'ON08', 'set the working copy aside and make a new one'}
    'TR11', 'NoStartRecord', 'commit',            [],     '',           false, {'the flag "libraryUnchanged" is not known', 'ON11', 'write the start record'}
    'TR11', 'Library',       'commit',            [],     '',           false, {'FT04', 'the library''s copy'}
    'TR12', 'Nominal',       'discard',           [],     '',           true,  {'TR12'}
    'TR12', 'FlipsMissing',  'discard',           [],     '',           true,  {'TR12'}
    'TR12', 'Error',         'discard',           [],     '',           true,  {'TR12'}
    'TR12', 'Library',       'discard',           [],     '',           false, {'FT04'}
    'TR13', 'FlipsMissing',  'repair',            'ON06', '',           true,  {'TR13'}
    'TR13', 'NoStartRecord', 'repair',            'ON11', '',           true,  {'TR13'}
    'TR13', 'FlipsMissing',  'repair',            [],     '',           false, {'the finding to repair was not named'}
    'TR13', 'FlipsMissing',  'repair',            'ON05', '',           false, {'the finding ON05 is not present'}
    'TR13', 'Nominal',       'repair',            'ON06', '',           false, {'the finding ON06 is not present'}
    'TR13', 'NoFingerprint', 'repair',            'ON04', '',           false, {'the finding ON04 has no repair of its own'}
    'TR13', 'Error',         'repair',            'ERR03', '',          false, {'FT05'}
    'TR14', 'Nominal',       'setAside',          [],     '',           true,  {'TR14'}
    'TR14', 'LibraryChanged', 'setAside',         [],     '',           true,  {'TR14'}
    'TR14', 'Error',         'setAside',          [],     '',           true,  {'TR14'}
    'TR14', 'NoChanges',     'setAside',          [],     '',           false, {'the flag "workingCopyWithChanges" is false'}
    'TR14', 'Library',       'setAside',          [],     '',           false, {'FT04'}
    'TR15', 'Nominal',       'resume',            [],     '',           true,  {'TR15'}
    'TR15', 'NoChanges',     'resume',            [],     '',           false, {'the flag "workingCopyWithChanges" is false'}
    'TR15', 'Error',         'resume',            [],     '',           false, {'TR15 does not run in a folder classed error'}
    'TR17', 'NewVehicle',    'importModel',       [],     '',           true,  {'TR17'}
    'TR17', 'Nominal',       'importModel',       [],     '',           false, {'the flag "noMesh" is false'}
    'TR17', 'NoScript',      'importModel',       [],     '',           false, {'step 0 "Import the model" cannot start', 'the flag "importInputsExist" is false'}
    'TR07', 'NoReplay',      'saveFaceFlips',     [],     '',           false, {'step 2 "Turn faces outward" cannot start', 'does not replay saved flips'}
    'TR13', 'NoReplay',      'repair',            'ON10', '',           true,  {'TR13'}
    '',     'Nominal',       'paintItBlack',      [],     '',           false, {'no row of the transitions table'}
    '',     'Nominal',       'anyWrite',          [],     '',           false, {'no row of the transitions table'}
    };
for ithCheck = 1:size(checks, 1)
    [rowID, stateName, actionKey, target, mode, wantedAllowed, wantedWords] = checks{ithCheck, :};
    where = sprintf('check %d (%s, %s in the state %s)', ithCheck, rowID, actionKey, stateName);
    [flagAllowed, reason] = fcn_CarMesh3D_processAllowed(states.(stateName), actionKey, Tables=tables, Target=target, Mode=mode);
    assert(islogical(flagAllowed) && isscalar(flagAllowed) && ischar(reason) && ~isempty(reason), '%s: the outputs', where);
    assert(flagAllowed == wantedAllowed, '%s: allowed is %d. %s', where, flagAllowed, reason);
    assert(startsWith(reason, 'Allowed by row ') == wantedAllowed && startsWith(reason, 'Refused') == ~wantedAllowed, '%s: %s', where, reason);
    assert(~contains(reason, 'caller must check'), '%s: something is left to the caller: %s', where, reason);
    for ithWord = 1:numel(wantedWords)
        assert(contains(reason, wantedWords{ithWord}), '%s: the reason does not say "%s": %s', where, wantedWords{ithWord}, reason);
    end
end
% (every transition row of the table has a check where it allows, and
% every forbidden row a state can show has one where it refuses)
allRows = tables.Transitions;
checkedRows = unique(checks(:, 1))';
wantedRows = {allRows(strcmp({allRows.Table}, 'transition')).ID};
% (TR03 and TR20 to TR23 are the rows of a repeat that changes nothing:
% an outcome, so no state shows them apart from the row with a change)
assert(isempty(setdiff(setdiff(wantedRows, {'TR03', 'TR05', 'TR06', 'TR20', 'TR21', 'TR22', 'TR23'}), checkedRows)), 'No check for: %s', strjoin(setdiff(wantedRows, checkedRows), ', '));
% (ruling RL79: each of those rows allows its action exactly when the row
% with a change does: the same conditions, the same steps, the same classes)
twins = {'TR20', 'TR08'; 'TR21', 'TR04'; 'TR22', 'TR18'; 'TR23', 'TR10'};
for ithTwin = 1:size(twins, 1)
    quietRow = allRows(strcmp({allRows.ID}, twins{ithTwin, 1}));
    changeRow = allRows(strcmp({allRows.ID}, twins{ithTwin, 2}));
    assert(isscalar(quietRow) && isscalar(changeRow), 'The rows %s and %s are not each in the table once.', twins{ithTwin, :});
    assert(strcmp(quietRow.ActionKey, changeRow.ActionKey) && isequal(quietRow.ActionKeys, changeRow.ActionKeys), '%s: its action key is not that of %s', twins{ithTwin, :});
    assert(isequal(quietRow.When, changeRow.When) && isequal(quietRow.Steps, changeRow.Steps) && isequal(quietRow.Classes, changeRow.Classes), ...
        '%s is not allowed exactly when %s is.', twins{ithTwin, :});
    assert(strcmp(quietRow.Variant, 'nothingChanged') && ~quietRow.FlagWrites && quietRow.JournalLines == 0, '%s: not a row that writes nothing', twins{ithTwin, 1});
end
% (ruling RL86: row TR24, the build that only brings the records up to
% date, is allowed exactly when TR08 is, and alone it allows the build)
refreshRow = allRows(strcmp({allRows.ID}, 'TR24'));
buildTwin = allRows(strcmp({allRows.ID}, 'TR08'));
assert(isscalar(refreshRow) && isequal(refreshRow.When, buildTwin.When) && isequal(refreshRow.Steps, buildTwin.Steps) ...
    && isequal(refreshRow.Classes, buildTwin.Classes) && strcmp(refreshRow.ActionKey, buildTwin.ActionKey));
refreshOnly = tables; refreshOnly.Transitions(ismember({allRows.ID}, {'TR08', 'TR20'})) = [];
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(states.Nominal, 'build', Tables=refreshOnly);
assert(flagAllowed && contains(reason, 'TR24'));
assert(~fcn_CarMesh3D_processAllowed(states.GateTwoFailed, 'build', Tables=refreshOnly));
% (so with the rows that write taken out, the action is still judged, by
% its row that writes nothing; and with both taken out, by no row)
withoutChange = tables; withoutChange.Transitions(ismember({allRows.ID}, {'TR04', 'TR05', 'TR06', 'TR08', 'TR10', 'TR18'})) = [];
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(states.Nominal, 'build', Tables=withoutChange);
assert(flagAllowed && contains(reason, 'TR20'));
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(states.Nominal, 'answerGate', Tables=withoutChange, Target=2);
assert(flagAllowed && contains(reason, 'TR21'));
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(states.Nominal, 'saveReviewAnswers', Tables=withoutChange);
assert(flagAllowed && contains(reason, 'TR22'));
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(states.Nominal, 'approveReview', Tables=withoutChange);
assert(flagAllowed && contains(reason, 'TR23'));
assert(~fcn_CarMesh3D_processAllowed(states.GateTwoFailed, 'build', Tables=withoutChange) && ~fcn_CarMesh3D_processAllowed(states.GateOneFailed, 'answerGate', Tables=withoutChange, Target=2));
assert(~fcn_CarMesh3D_processAllowed(states.GateFiveOpen, 'saveReviewAnswers', Tables=withoutChange) && ~fcn_CarMesh3D_processAllowed(states.NotReviewed, 'approveReview', Tables=withoutChange));
assert(all(ismember({'FT01', 'FT02', 'FT03'}, checkedRows)));
allKeys = unique([allRows(strcmp({allRows.Table}, 'transition')).ActionKeys], 'stable');
assert(numel(allKeys) == 14);
assert(isempty(findobj('Number',figNum)));

%% TEST case: the kind of folder (rulings RL4, RL19, RL33): an error folder, the library's folder, a folder of kind 'other'
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: what each kind of folder allows\n', figNum);
% (every action, with every target and mode a caller could give)
kindCases = {'Error', {'discard', 'setAside'}; 'Library', {'makeWorkingCopy'}; 'OtherKind', cell(1, 0); 'Nominal', setdiff(allKeys, {'makeWorkingCopy', 'importModel', 'repair'})};
for ithKind = 1:size(kindCases, 1)
    thisState = states.(kindCases{ithKind, 1});
    allowedKeys = cell(1, 0);
    for ithKey = 1:numel(allKeys)
        for oneTarget = {[], 1, 2, 'ON06'}
            for oneMode = {'', 'markCovers', 'nameLamps'}
                [flagAllowed, reason] = fcn_CarMesh3D_processAllowed(thisState, allKeys{ithKey}, Tables=tables, Target=oneTarget{1}, Mode=oneMode{1});
                assert(~isempty(reason) && ~contains(reason, 'caller must check'));
                if flagAllowed
                    allowedKeys{end+1} = allKeys{ithKey}; %#ok<SAGROW>
                elseif strcmp(thisState.Class, 'error')
                    % (an action that writes is refused by the class, row FT05)
                    flagWrites = any(arrayfun(@(oneRow) oneRow.FlagWrites && any(strcmp(oneRow.ActionKeys, allKeys{ithKey})), allRows));
                    assert(~flagWrites || (contains(reason, 'FT05') && contains(reason, 'classed error (ERR03)')), '%s: %s', allKeys{ithKey}, reason);
                end
            end
        end
    end
    assert(isempty(setxor(allowedKeys, kindCases{ithKind, 2})), 'In the state %s these are allowed: %s', kindCases{ithKind, 1}, strjoin(unique(allowedKeys), ', '));
end
% (the library's folder with its working copy already there, or not asked about: no second copy)
facts = fcn_INTERNAL_libraryFacts(); facts.WorkingCopy.FlagExists = true;
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(fcn_INTERNAL_stateOf(facts, tables), 'makeWorkingCopy', Tables=tables);
assert(~flagAllowed && contains(reason, 'the flag "noWorkingCopy" is false'));
facts = fcn_INTERNAL_libraryFacts(); facts.WorkingCopy.FlagKnown = false;
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(fcn_INTERNAL_stateOf(facts, tables), 'makeWorkingCopy', Tables=tables);
assert(~flagAllowed && contains(reason, 'the flag "noWorkingCopy" is not known'));
assert(isempty(findobj('Number',figNum)));

%% TEST case: a flag that is not known is refused, and the reason names it (rulings RL19, RL24)
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: flags that are not known\n', figNum);
% One line per flag word of the table: the state it is tried in; the
% actions that read it there (with target and mode); an action that does
% not read it and stays allowed
flagCases = { ...
    'isWorkingCopy',          'Nominal',    {'saveLabelEdits', [], 'markCovers'; 'saveLabelEdits', [], 'nameLamps'; 'answerGate', 1, ''; 'saveFaceFlips', [], ''; 'build', [], ''; ...
                                             'saveLampFunctions', [], ''; 'saveReviewAnswers', [], ''; 'approveReview', [], ''; 'commit', [], ''; 'discard', [], ''; ...
                                             'setAside', [], ''; 'resume', [], ''},  cell(0, 3)
    'meshExists',             'Nominal',    {'saveLabelEdits', [], 'markCovers'},   {'saveLabelEdits', [], 'nameLamps'}
    'libraryUnchanged',       'Nominal',    {'commit', [], ''},                     {'build', [], ''}
    'workingCopyWithChanges', 'Nominal',    {'setAside', [], ''; 'resume', [], ''}, {'discard', [], ''}
    'noMesh',                 'NewVehicle', {'importModel', [], ''},                {'discard', [], ''}
    'importInputsExist',      'NewVehicle', {'importModel', [], ''},                {'discard', [], ''}
    'inLibrary',              'Library',    {'makeWorkingCopy', [], ''},            cell(0, 3)
    'noWorkingCopy',          'Library',    {'makeWorkingCopy', [], ''},            cell(0, 3)};
assert(isequal(sort(flagCases(:, 1))', sort(fieldnames(states.Nominal.Flags))'));   % (every flag of the state, and no other)
for ithFlag = 1:size(flagCases, 1)
    flagWord = flagCases{ithFlag, 1};
    knownState = states.(flagCases{ithFlag, 2});
    for flagForm = 1:2
        % (not known as an empty field, and as no field at all)
        unknownState = knownState;
        if flagForm == 1
            unknownState.Flags.(flagWord) = [];
        else
            unknownState.Flags = rmfield(unknownState.Flags, flagWord);
        end
        readers = flagCases{ithFlag, 3};
        for ithAction = 1:size(readers, 1)
            assert(fcn_CarMesh3D_processAllowed(knownState, readers{ithAction, 1}, Tables=tables, Target=readers{ithAction, 2}, Mode=readers{ithAction, 3}), ...
                '%s is not allowed with the flag %s known.', readers{ithAction, 1}, flagWord);
            [flagAllowed, reason] = fcn_CarMesh3D_processAllowed(unknownState, readers{ithAction, 1}, Tables=tables, Target=readers{ithAction, 2}, Mode=readers{ithAction, 3});
            assert(~flagAllowed && contains(reason, sprintf('the flag "%s" is not known', flagWord)), '%s with the flag %s not known: %d, %s', ...
                readers{ithAction, 1}, flagWord, flagAllowed, reason);
        end
        others = flagCases{ithFlag, 4};
        for ithAction = 1:size(others, 1)
            assert(fcn_CarMesh3D_processAllowed(unknownState, others{ithAction, 1}, Tables=tables, Target=others{ithAction, 2}, Mode=others{ithAction, 3}), ...
                '%s does not read the flag %s, and is refused.', others{ithAction, 1}, flagWord);
        end
    end
end
% (the commit's reason names the finding that is the way on: ON11 when
% "library unchanged" is not known, ON08 when the library changed)
% RL47: but only when the state holds that finding
[~, reason] = fcn_CarMesh3D_processAllowed(states.NoStartRecord, 'commit', Tables=tables);
assert(contains(reason, 'the flag "libraryUnchanged" is not known (finding ON11') && ~contains(reason, 'ON08'));
[~, reason] = fcn_CarMesh3D_processAllowed(states.LibraryChanged, 'commit', Tables=tables);
assert(contains(reason, 'the flag "libraryUnchanged" is false (finding ON08') && ~contains(reason, 'ON11'));
% (a state that holds neither: the library's folder was simply not given, and the reason says that)
unknownState = states.Nominal; unknownState.Flags.libraryUnchanged = [];
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(unknownState, 'commit', Tables=tables);
assert(~flagAllowed && contains(reason, 'the library''s folder was not given') && ~contains(reason, 'ON11') && ~contains(reason, 'ON08'));
unknownState.Flags.libraryUnchanged = false;
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(unknownState, 'commit', Tables=tables);
assert(~flagAllowed && contains(reason, 'the flag "libraryUnchanged" is false') && ~contains(reason, 'ON11') && ~contains(reason, 'ON08'));
% (a flag value that is not one logical true or false is not known)
unknownState = states.Nominal; unknownState.Flags.isWorkingCopy = 1;
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(unknownState, 'build', Tables=tables);
assert(~flagAllowed && contains(reason, 'the flag "isWorkingCopy" is not known'));
% (the eighth flag word, findingPresent, is not a fact of the folder: it is read from the findings and the notices)
assert(~isfield(states.Nominal.Flags, 'findingPresent'));
assert(isempty(findobj('Number',figNum)));

%% TEST case: a working copy with no start record (ON11, ruling RL24): the commit is refused, the saves are allowed
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: no start record\n', figNum);
thisState = states.NoStartRecord;
assert(isempty(thisState.Flags.libraryUnchanged));
assert(~fcn_CarMesh3D_processAllowed(thisState, 'commit', Tables=tables));
for oneSave = {'saveLabelEdits', 'markCovers'; 'saveLabelEdits', 'nameLamps'; 'saveFaceFlips', ''; 'build', ''; 'saveLampFunctions', ''; 'saveReviewAnswers', ''; 'approveReview', ''}'
    assert(fcn_CarMesh3D_processAllowed(thisState, oneSave{1}, Tables=tables, Mode=oneSave{2}), '%s is refused with no start record.', oneSave{1});
end
assert(fcn_CarMesh3D_processAllowed(thisState, 'answerGate', Tables=tables, Target=1) && fcn_CarMesh3D_processAllowed(thisState, 'repair', Tables=tables, Target='ON11'));
% (does not fire: with the record, and the library unchanged, the commit is allowed)
assert(fcn_CarMesh3D_processAllowed(states.Nominal, 'commit', Tables=tables));
assert(isempty(findobj('Number',figNum)));

%% TEST case: the ladder's lock (rule R5, D015; rulings RL18, RL26): a gate not passed locks every later step's action
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: the ladder''s lock, and held gates\n', figNum);
laterActions = {'saveFaceFlips', ''; 'build', ''; 'saveLabelEdits', 'nameLamps'; 'saveLampFunctions', ''; 'saveReviewAnswers', ''; 'commit', ''};   % (steps 2 to 7)
lockStates = {'GateOneStale', 1; 'GateOneFailed', 1; 'GateTwoFailed', 2; 'GateFourOpen', 4; 'GateFiveOpen', 5; 'NotApproved', 6};
for ithState = 1:size(lockStates, 1)
    lockGate = lockStates{ithState, 2};
    thisState = states.(lockStates{ithState, 1});
    for ithAction = 1:size(laterActions, 1)
        actionStep = ithAction + 1;
        flagAllowed = fcn_CarMesh3D_processAllowed(thisState, laterActions{ithAction, 1}, Tables=tables, Mode=laterActions{ithAction, 2});
        % (the step's action is allowed exactly when its step is above the gate, or is the gate's own step)
        assert(flagAllowed == (actionStep <= lockGate), 'Gate %d not passed, the action of step %d: allowed is %d', lockGate, actionStep, flagAllowed);
        % (and it agrees with what the state says is open: RR2)
        assert(flagAllowed == thisState.Steps(actionStep).FlagOpen);
    end
    % (going back: the painter as step 1's editor is open; the gate itself
    % may be answered when it has a check of its own and its step is done)
    assert(fcn_CarMesh3D_processAllowed(thisState, 'saveLabelEdits', Tables=tables, Mode='markCovers'));
    assert(fcn_CarMesh3D_processAllowed(thisState, 'answerGate', Tables=tables, Target=lockGate) == any(lockGate == [1 2]));
    % (a gate below it is held, and answering it is refused: FT01)
    if lockGate < 6
        [flagAllowed, reason] = fcn_CarMesh3D_processAllowed(thisState, 'answerGate', Tables=tables, Target=lockGate + 1);
        assert(~flagAllowed && contains(reason, 'FT01'));
    end
end
% RR1: a held gate never satisfies "passed", whatever its own state
% underneath. Gate 1 stale and gate 2 passed underneath (made with a table
% in which gate 2 does not wait for gate 1): the build is refused
changedTables = tables; changedTables.Gates(2).WorkedOutGates = zeros(1, 0);
facts = nominal; facts.Gate(1).Fingerprint = 'changed';
heldState = fcn_INTERNAL_stateOf(facts, changedTables);
assert(strcmp(heldState.Gates(1).State, 'stale') && strcmp(heldState.Gates(2).State, 'passed') && heldState.Gates(2).FlagHeld);
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(heldState, 'build', Tables=tables);
assert(~flagAllowed && contains(reason, 'FT02') && contains(reason, 'gate 1'));
% (and with a row that asks for gate 2 alone, as before ruling RL18: still refused, because gate 2 is held)
changedTables = tables; changedTables.Transitions(strcmp({allRows.ID}, 'TR08')).When.GatesPassed = 2;
changedTables.Transitions(strcmp({allRows.ID}, 'TR20')).When.GatesPassed = 2;   % (the same build with nothing changed: ruling RL79)
changedTables.Transitions(strcmp({allRows.ID}, 'TR24')).When.GatesPassed = 2;   % (and the one that refreshes the records: ruling RL86)
changedTables.Transitions(strcmp({allRows.ID}, 'FT02')).RefusedGate = 2;
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(heldState, 'build', Tables=changedTables);
assert(~flagAllowed && contains(reason, 'gate 2') && contains(reason, 'it is held by gate 1'));
% (the same for "passed or implied": gates 3 to 6 implied underneath, held by gate 2)
assert(isequal({states.GateTwoFailed.Gates(3:6).State}, {'implied', 'implied', 'implied', 'implied'}) && all([states.GateTwoFailed.Gates(3:6).FlagHeld]));
changedTables = tables; changedTables.Transitions(strcmp({allRows.ID}, 'TR09')).When.GatesPassedOrImplied = 3:4;
changedTables.Transitions(strcmp({allRows.ID}, 'TR03')).When(4).GatesPassedOrImplied = 3:4;
assert(~fcn_CarMesh3D_processAllowed(states.GateTwoFailed, 'saveLampFunctions', Tables=changedTables));
assert(fcn_CarMesh3D_processAllowed(states.Nominal, 'saveLampFunctions', Tables=changedTables));
assert(isempty(findobj('Number',figNum)));

%% TEST case: the class rule (RR5 c, ruling RL21): what a finding locks, and what it never locks
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: off-nominal folders\n', figNum);
% ON06 touches step 2. Saving flips is the action that clears it: allowed.
% Answering gate 2 is another action on step 2: refused. Its repair: allowed
assert(fcn_CarMesh3D_processAllowed(states.FlipsMissing, 'saveFaceFlips', Tables=tables));
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(states.FlipsMissing, 'answerGate', Tables=tables, Target=2);
assert(~flagAllowed && contains(reason, 'ON06'));
assert(fcn_CarMesh3D_processAllowed(states.FlipsMissing, 'repair', Tables=tables, Target='ON06'));
% RL51: that repair changes step 2's own file (FlagNeedsStepGates), so it
% needs step 2's gates, as saving flips does: with gate 1 stale it is refused
facts = nominal; facts.FaceFlips.NumMissing = 3; facts.Gate(1).Fingerprint = 'changed';
state = fcn_INTERNAL_stateOf(facts, tables);
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(state, 'repair', Tables=tables, Target='ON06');
assert(~flagAllowed && contains(reason, 'this repair changes the file of step 2') && contains(reason, 'gate 1'));
assert(~fcn_CarMesh3D_processAllowed(state, 'saveFaceFlips', Tables=tables));
% (a repair of a record or a derived file needs no gate: ON11's, with gate 1 stale)
facts = nominal; facts.RestedOn.Start = []; facts.RestedOn.StartExists = false; facts.Gate(1).Fingerprint = 'changed';
assert(fcn_CarMesh3D_processAllowed(fcn_INTERNAL_stateOf(facts, tables), 'repair', Tables=tables, Target='ON11'));
% (actions on the steps it does not touch stay as the gates say)
assert(fcn_CarMesh3D_processAllowed(states.FlipsMissing, 'saveLabelEdits', Tables=tables, Mode='markCovers'));
assert(fcn_CarMesh3D_processAllowed(states.FlipsMissing, 'answerGate', Tables=tables, Target=1));
% ON05 touches steps 1 and 4. Saving label edits clears it: allowed in both modes. Answering gate 1 is locked
facts = nominal; facts.LabelEdits.NumEmptyFilter = 1;
state = fcn_INTERNAL_stateOf(facts, tables);
assert(fcn_CarMesh3D_processAllowed(state, 'saveLabelEdits', Tables=tables, Mode='markCovers'));
assert(fcn_CarMesh3D_processAllowed(state, 'saveLabelEdits', Tables=tables, Mode='nameLamps'));
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(state, 'answerGate', Tables=tables, Target=1);
assert(~flagAllowed && contains(reason, 'step 1 needs attention first: finding ON05'));
assert(fcn_CarMesh3D_processAllowed(state, 'build', Tables=tables) && fcn_CarMesh3D_processAllowed(state, 'saveFaceFlips', Tables=tables));
% ON10 touches step 2 and no ordinary action clears it: saving flips is locked; its repair is not
facts = nominal; facts.ScriptReplaysFlips = false;
state = fcn_INTERNAL_stateOf(facts, tables);
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(state, 'saveFaceFlips', Tables=tables);
assert(~flagAllowed && contains(reason, 'step 2 needs attention first: finding ON10') && contains(reason, 'regenerate the script'));
assert(fcn_CarMesh3D_processAllowed(state, 'repair', Tables=tables, Target='ON10'));
% ON08, the library changed under the copy: the commit is refused (row TR11, ruling RL7), and so is step 2 (the flips changed there)
assert(~fcn_CarMesh3D_processAllowed(states.LibraryChanged, 'commit', Tables=tables));
assert(~fcn_CarMesh3D_processAllowed(states.LibraryChanged, 'saveFaceFlips', Tables=tables));
assert(fcn_CarMesh3D_processAllowed(states.LibraryChanged, 'build', Tables=tables));
assert(fcn_CarMesh3D_processAllowed(states.LibraryChanged, 'repair', Tables=tables, Target='ON08'));
% ON04, an answer with no fingerprint: "none needed: check the gate
% again". Its folder still allows answering that gate, and everything else on step 1
assert(isequal(states.NoFingerprint.Findings.Steps, 1) && strcmp(states.NoFingerprint.Gates(1).State, 'stale'));
assert(fcn_CarMesh3D_processAllowed(states.NoFingerprint, 'answerGate', Tables=tables, Target=1));
assert(fcn_CarMesh3D_processAllowed(states.NoFingerprint, 'saveLabelEdits', Tables=tables, Mode='markCovers'));
% ON01, no stage-1 cache, touches no step: every action as in the nominal
% folder (ruling RL23). Its repair is REFUSED BY THE TABLE until plan step
% P7, with the table's own words as the reason (ruling RL67); with the
% row's RefusedReason emptied, the same repair is allowed
facts = nominal; facts.Files.Exists.Stage1 = false; facts.Files.Readable.Stage1 = false;
state = fcn_INTERNAL_stateOf(facts, tables);
for ithKey = 1:numel(allKeys)
    if strcmp(allKeys{ithKey}, 'repair'), continue; end
    assert(fcn_CarMesh3D_processAllowed(state, allKeys{ithKey}, Tables=tables, Target=1, Mode='nameLamps') == ...
        fcn_CarMesh3D_processAllowed(states.Nominal, allKeys{ithKey}, Tables=tables, Target=1, Mode='nameLamps'));
end
assert(any(strcmp({state.Findings.Code}, 'ON01')));
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(state, 'repair', Tables=tables, Target='ON01');
assert(~flagAllowed && startsWith(reason, 'Refused') && contains(reason, 'TR13') ...
    && contains(reason, 'making the stage-1 cache alone is not built yet (P7)'), 'The repair of ON01: %s', reason);
indexON01 = strcmp({tables.Repairs.Code}, 'ON01');
assert(strcmp(tables.Repairs(indexON01).RefusedReason, 'making the stage-1 cache alone is not built yet (P7)'));
assert(isequal({tables.Repairs(~cellfun(@isempty, {tables.Repairs.RefusedReason})).Code}, {'ON01'}));
changedTables = tables; changedTables.Repairs(indexON01).RefusedReason = '';
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(state, 'repair', Tables=changedTables, Target='ON01');
assert(flagAllowed && contains(reason, 'TR13'));
% (the refusal is the table's, for any row: given a reason, ON06's repair is refused with it)
changedTables = tables; changedTables.Repairs(strcmp({tables.Repairs.Code}, 'ON06')).RefusedReason = 'not on a Sunday';
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(states.FlipsMissing, 'repair', Tables=changedTables, Target='ON06');
assert(~flagAllowed && contains(reason, 'the repair of ON06 cannot run: not on a Sunday'));
% (a finding that is not present is still "not present" first)
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(states.Nominal, 'repair', Tables=tables, Target='ON01');
assert(~flagAllowed && contains(reason, 'the finding ON01 is not present'));
assert(isempty(findobj('Number',figNum)));

%% TEST case: a repair in a nominal folder, handed a notice of the health check (ruling RL25)
figNum = 20007;
fprintf(1,'Figure %.0f: TEST case: notices\n', figNum);
notice = struct('Code', 'ON02', 'Text', 'an edit file''s fingerprint changed and the journal has no line for it', 'Evidence', 'made up', ...
    'Repair', 'add a journal line', 'FlagAsks', false, 'Steps', 2);
% Fires: the notice is handed in, and its repair is allowed though the folder is nominal
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(states.Nominal, 'repair', Tables=tables, Target='ON02', Notices=notice);
assert(flagAllowed && contains(reason, 'TR13'));
% Does not fire: no notice; another finding named; no finding named
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(states.Nominal, 'repair', Tables=tables, Target='ON02');
assert(~flagAllowed && contains(reason, 'the finding ON02 is not present'));
assert(~fcn_CarMesh3D_processAllowed(states.Nominal, 'repair', Tables=tables, Target='ON06', Notices=notice));
assert(~fcn_CarMesh3D_processAllowed(states.Nominal, 'repair', Tables=tables, Notices=notice));
% RL44: a notice counts ONLY for a finding of the folder-health check. A
% caller cannot make any other finding present by handing it in: not
% ON11 (whose repair would open a commit), nor ON08, nor ON06
for oneCode = {'ON11', 'ON08', 'ON06', 'ON01', 'ON05', 'ON10'}
    forged = notice; forged.Code = oneCode{1};
    [flagAllowed, reason] = fcn_CarMesh3D_processAllowed(states.Nominal, 'repair', Tables=tables, Target=oneCode{1}, Notices=forged);
    assert(~flagAllowed && contains(reason, sprintf('the finding %s is not present', oneCode{1})), 'A notice made %s present: %s', oneCode{1}, reason);
    [flagAllowed, reason] = fcn_CarMesh3D_processAllowed(states.Nominal, 'repair', Tables=tables, Target=oneCode{1}, Notices=[notice, forged]);
    assert(~flagAllowed, 'A notice made %s present: %s', oneCode{1}, reason);
end
% (the same repairs are allowed when the STATE holds the finding)
assert(fcn_CarMesh3D_processAllowed(states.NoStartRecord, 'repair', Tables=tables, Target='ON11'));
assert(fcn_CarMesh3D_processAllowed(states.LibraryChanged, 'repair', Tables=tables, Target='ON08'));
assert(fcn_CarMesh3D_processAllowed(states.FlipsMissing, 'repair', Tables=tables, Target='ON06'));
% (a notice is not a finding of the state: it locks nothing)
assert(fcn_CarMesh3D_processAllowed(states.Nominal, 'saveFaceFlips', Tables=tables, Notices=notice));
% (a code that is no row of the repair table cannot be repaired; nor on the library's folder)
madeUp = notice; madeUp.Code = 'ON77';
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(states.Nominal, 'repair', Tables=tables, Target='ON77', Notices=madeUp);
assert(~flagAllowed && contains(reason, 'not a row of the repair table'));
assert(~fcn_CarMesh3D_processAllowed(states.Library, 'repair', Tables=tables, Target='ON02', Notices=notice));
assert(isempty(findobj('Number',figNum)));

%% TEST case: no override exists (D015): FlagOverride changes no answer
figNum = 20008;
fprintf(1,'Figure %.0f: TEST case: FlagOverride changes nothing\n', figNum);
stateNames = fieldnames(states);
numCompared = 0;
for ithState = 1:numel(stateNames)
    for ithKey = 1:numel(allKeys)
        [flagPlain, reasonPlain] = fcn_CarMesh3D_processAllowed(states.(stateNames{ithState}), allKeys{ithKey}, Tables=tables, Target=2, Mode='nameLamps');
        [flagOverride, reasonOverride] = fcn_CarMesh3D_processAllowed(states.(stateNames{ithState}), allKeys{ithKey}, Tables=tables, Target=2, Mode='nameLamps', FlagOverride=true);
        assert(flagPlain == flagOverride, '%s in the state %s: the override changed the answer', allKeys{ithKey}, stateNames{ithState});
        assert(strcmp(reasonOverride, [reasonPlain ' No override exists (D015).']));
        assert(~isempty(reasonPlain));
        numCompared = numCompared + 1;
    end
end
assert(numCompared == numel(stateNames) * 14 && numel(stateNames) >= 18);
% (the case the override was first meant for: a step done before, its gate above no longer passed)
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(states.GateOneStale, 'saveFaceFlips', Tables=tables, FlagOverride=true);
assert(~flagAllowed && contains(reason, 'FT03') && endsWith(reason, 'No override exists (D015).'));
assert(isempty(findobj('Number',figNum)));

%% TEST case: pure: the same inputs twice give the same outputs; the tables and a whole state are needed
figNum = 20009;
fprintf(1,'Figure %.0f: TEST case: the same answer twice; the tables are needed\n', figNum);
[flagOne, reasonOne] = fcn_CarMesh3D_processAllowed(states.GateTwoFailed, 'build', Tables=tables);
[flagTwo, reasonTwo] = fcn_CarMesh3D_processAllowed(states.GateTwoFailed, 'build', Tables=tables);
[flagThree, reasonThree] = fcn_CarMesh3D_processAllowed(states.GateTwoFailed, 'build', Tables=fcn_CarMesh3D_processSteps);
assert(isequal(flagOne, flagTwo, flagThree) && isequal(reasonOne, reasonTwo, reasonThree));
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processAllowed(states.Nominal, 'build')), 'CarMesh3D:noTables'));
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processAllowed(states.Nominal, 'build', FigNum=-1)), 'CarMesh3D:noTables'));
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processAllowed(struct('Class', 'nominal'), 'build', Tables=tables)), 'CarMesh3D:badInput'));
% (a state of the older form, with no kind and no flags, is refused in every mode: nothing would be known of the folder)
oldState = rmfield(states.Nominal, {'Kind', 'Flags'});
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processAllowed(oldState, 'build', Tables=tables)), 'CarMesh3D:badInput'));
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processAllowed(oldState, 'build', Tables=tables, FigNum=-1)), 'CarMesh3D:badInput'));
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processAllowed(states.Nominal, 7, Tables=tables)), 'CarMesh3D:badInput'));
% (RL54: a state made with tables of another version is refused, whatever the action)
otherVersion = states.Nominal; otherVersion.TablesVersion = '2026-12-27c';
for oneKey = {'build', 'discard', 'commit', 'makeWorkingCopy'}
    [flagAllowed, reason] = fcn_CarMesh3D_processAllowed(otherVersion, oneKey{1}, Tables=tables);
    assert(~flagAllowed && contains(reason, 'version "2026-12-27c"') && contains(reason, tables.Version));
end
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processAllowed(rmfield(states.Nominal, 'TablesVersion'), 'build', Tables=tables)), 'CarMesh3D:badInput'));
% (a state that holds a finding which is no row of the repair table is an error, never "locks nothing")
strangeState = states.FlipsMissing; strangeState.Findings(1).Code = 'ON77';
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processAllowed(strangeState, 'build', Tables=tables)), 'CarMesh3D:badInput'));
% (a FlagHeld that is not a plain logical false reads as held)
oddState = states.Nominal; oddState.Gates(2).FlagHeld = [];
assert(~fcn_CarMesh3D_processAllowed(oddState, 'build', Tables=tables) && ~fcn_CarMesh3D_processAllowed(oddState, 'answerGate', Tables=tables, Target=2));
oddState.Gates(2).FlagHeld = 0;
assert(~fcn_CarMesh3D_processAllowed(oddState, 'build', Tables=tables));
% (a string for the action, the mode and the target is the same as char)
assert(fcn_CarMesh3D_processAllowed(states.FlipsMissing, "repair", Tables=tables, Target="ON06"));
assert(~fcn_CarMesh3D_processAllowed(states.GateTwoFailed, "saveLabelEdits", Tables=tables, Mode="nameLamps"));
assert(isempty(findobj('Number',figNum)));

%% TEST case: table-driven: a changed value of the tables changes the answer, with no change of code
figNum = 20010;
fprintf(1,'Figure %.0f: TEST case: a changed table\n', figNum);
indexOf = @(id) find(strcmp({tables.Transitions.ID}, id));
% Row TR08 no longer asks for any gate: the build is allowed with gate 2 failed
assert(~fcn_CarMesh3D_processAllowed(states.GateTwoFailed, 'build', Tables=tables));
changedTables = tables; changedTables.Transitions(indexOf('TR08')).When.GatesPassed = zeros(1, 0);
assert(fcn_CarMesh3D_processAllowed(states.GateTwoFailed, 'build', Tables=changedTables));
% Rows TR08 and TR20 (the same build with nothing changed: ruling RL79) ask for gates 1, 2 and 6 passed: refused in the
% nominal state (gate 6 is implied, not passed)
changedTables = tables; changedTables.Transitions(indexOf('TR08')).When.GatesPassed = [1 2 6];
changedTables.Transitions(indexOf('TR20')).When.GatesPassed = [1 2 6];
changedTables.Transitions(indexOf('TR24')).When.GatesPassed = [1 2 6];
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(states.Nominal, 'build', Tables=changedTables);
assert(~flagAllowed && contains(reason, 'gate 6') && contains(reason, 'it is implied'));
% Row TR09 asks for gates 1 to 5: the lamp functions are refused while gate 5 is not implied
assert(fcn_CarMesh3D_processAllowed(states.GateFiveOpen, 'saveLampFunctions', Tables=tables));
changedTables = tables; changedTables.Transitions(indexOf('TR09')).When.GatesPassedOrImplied = 1:5;
changedTables.Transitions(indexOf('TR03')).When(4).GatesPassedOrImplied = 1:5;   % (the same save with nothing changed: ruling RL5)
assert(~fcn_CarMesh3D_processAllowed(states.GateFiveOpen, 'saveLampFunctions', Tables=changedTables));
% Row TR15 given the class error: resuming is then allowed in an error folder
changedTables = tables; changedTables.Transitions(indexOf('TR15')).Classes = {'nominal', 'offNominal', 'error'};
assert(fcn_CarMesh3D_processAllowed(states.Error, 'resume', Tables=changedTables));
% Row TR12 without the class error: the discard is refused there (it writes: row FT05)
changedTables = tables; changedTables.Transitions(indexOf('TR12')).Classes = {'nominal', 'offNominal'};
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(states.Error, 'discard', Tables=changedTables);
assert(~flagAllowed && contains(reason, 'FT05'));
% Row TR13 without the class nominal (as before ruling RL25): a notice's repair is refused in a nominal folder
changedTables = tables; changedTables.Transitions(indexOf('TR13')).Classes = {'offNominal'};
assert(~fcn_CarMesh3D_processAllowed(states.Nominal, 'repair', Tables=changedTables, Target='ON02', Notices=notice));
% Rows TR08, TR20 and TR24 taken out (the three rows of a build): no row has the action, so it is refused everywhere
changedTables = tables; changedTables.Transitions([indexOf('TR08'), indexOf('TR20'), indexOf('TR24')]) = [];
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(states.Nominal, 'build', Tables=changedTables);
assert(~flagAllowed && contains(reason, 'no row of the transitions table'));
% Rows TR07 and TR19 taken out (the two rows of a flips save that writes: TR19 is ruling RL77's): saving flips is still
% judged, by row TR03's alternative for that key (ActionKeys, When.ActionKey)
changedTables = tables; changedTables.Transitions([indexOf('TR07'), indexOf('TR19')]) = [];
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(states.Nominal, 'saveFaceFlips', Tables=changedTables);
assert(flagAllowed && contains(reason, 'TR03'));
assert(~fcn_CarMesh3D_processAllowed(states.GateOneStale, 'saveFaceFlips', Tables=changedTables));
% (and TR03's alternatives for the other saves are not used for it: with
% its own alternative taken out too, nothing allows it)
changedTables.Transitions(strcmp({changedTables.Transitions.ID}, 'TR03')).When(3) = [];
assert(~fcn_CarMesh3D_processAllowed(states.Nominal, 'saveFaceFlips', Tables=changedTables));
% The class rule reads the repair table (RL21): with no action that
% clears ON06, saving flips is locked; with "no repair needed", it is open again
indexON06 = strcmp({tables.Repairs.Code}, 'ON06');
changedTables = tables; changedTables.Repairs(indexON06).ClearedBy = '';
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(states.FlipsMissing, 'saveFaceFlips', Tables=changedTables);
assert(~flagAllowed && contains(reason, 'step 2 needs attention first: finding ON06') && contains(reason, 'drop them or redo the step'));
changedTables.Repairs(indexON06).FlagNeedsRepair = false;
assert(fcn_CarMesh3D_processAllowed(states.FlipsMissing, 'saveFaceFlips', Tables=changedTables));
% (a finding with no RepairKey cannot be repaired; given one, it can)
assert(~fcn_CarMesh3D_processAllowed(states.NoFingerprint, 'repair', Tables=tables, Target='ON04'));
changedTables = tables; changedTables.Repairs(strcmp({tables.Repairs.Code}, 'ON04')).RepairKey = 'answerAgain';
assert(fcn_CarMesh3D_processAllowed(states.NoFingerprint, 'repair', Tables=changedTables, Target='ON04'));
% The flag libraryUnchanged alone refuses a commit: with ON08's row
% locking no step, row TR11's flag still holds it; without the flag, it goes
changedTables = tables; changedTables.Repairs(strcmp({tables.Repairs.Code}, 'ON08')).FlagNeedsRepair = false;
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(states.LibraryChanged, 'commit', Tables=changedTables);
assert(~flagAllowed && contains(reason, 'the flag "libraryUnchanged" is false') && contains(reason, 'finding ON08') && ~contains(reason, 'needs attention'));
changedTables.Transitions(indexOf('TR11')).When.Flags = {'isWorkingCopy'};
assert(fcn_CarMesh3D_processAllowed(states.LibraryChanged, 'commit', Tables=changedTables));
% A forbidden row's gates are the table's: FT02 on gate 1 alone gives no reason for a build held up by gate 2
changedTables = tables; changedTables.Transitions(indexOf('FT02')).RefusedGate = 1;
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(states.GateTwoFailed, 'build', Tables=changedTables);
assert(~flagAllowed && ~contains(reason, 'FT02') && contains(reason, 'TR08: gate 2'));
% Which gate can be answered is the table's (RL26): gate 3 given a check of its own can be answered
assert(~fcn_CarMesh3D_processAllowed(states.Nominal, 'answerGate', Tables=tables, Target=3));
changedTables = tables; changedTables.Gates(3).Check = 'automatic';
assert(fcn_CarMesh3D_processAllowed(states.Nominal, 'answerGate', Tables=changedTables, Target=3));
% Which repair needs its step's gates is the table's (RL51): ON06's without that, with gate 1 stale, is allowed
facts = nominal; facts.FaceFlips.NumMissing = 3; facts.Gate(1).Fingerprint = 'changed';
state = fcn_INTERNAL_stateOf(facts, tables);
assert(~fcn_CarMesh3D_processAllowed(state, 'repair', Tables=tables, Target='ON06'));
changedTables = tables; changedTables.Repairs(indexON06).FlagNeedsStepGates = false;
assert(fcn_CarMesh3D_processAllowed(state, 'repair', Tables=changedTables, Target='ON06'));
% Which findings may be handed in as a notice is the table's (RL44): ON06 found by the health check may be
changedTables = tables; changedTables.Repairs(indexON06).FoundBy = 'health'; changedTables.Repairs(indexON06).FlagNeedsStepGates = false;
forged = notice; forged.Code = 'ON06';
assert(fcn_CarMesh3D_processAllowed(states.Nominal, 'repair', Tables=changedTables, Target='ON06', Notices=forged));
% A word of the tables that is not in tables.Words stops the function, and
% so does a condition it has no rule for: nothing is ignored (RL54)
changedTables = tables; changedTables.Transitions(indexOf('TR08')).When.Flags = {'isWorkingCopy', 'sunnyDay'};
changedTables.Transitions(indexOf('TR20')).When.Flags = {'isWorkingCopy', 'sunnyDay'};   % (the same build with nothing changed: ruling RL79)
changedTables.Transitions(indexOf('TR24')).When.Flags = {'isWorkingCopy', 'sunnyDay'};   % (and the one that refreshes the records: ruling RL86)
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processAllowed(states.Nominal, 'build', Tables=changedTables)), 'CarMesh3D:badTable'));
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processAllowed(states.Nominal, 'discard', Tables=changedTables)), 'CarMesh3D:badTable'));
otherTables = tables; otherTables.Transitions(indexOf('TR08')).When.FlagFullMoon = true;
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processAllowed(states.Nominal, 'build', Tables=otherTables)), 'CarMesh3D:badTable'));
otherTables = tables; otherTables.Transitions(indexOf('TR08')).ActionKeys = {'construct'};
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processAllowed(states.Nominal, 'build', Tables=otherTables)), 'CarMesh3D:badTable'));
otherTables = tables; otherTables.Transitions(indexOf('FT02')).RefusedWhen = 'gateSleepy';
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processAllowed(states.Nominal, 'build', Tables=otherTables)), 'CarMesh3D:badTable'));
otherTables = tables; otherTables.Transitions(indexOf('TR08')).Classes = {'nominal', 'almostNominal'};
assert(strcmp(fcn_INTERNAL_errorOf(@() fcn_CarMesh3D_processAllowed(states.Nominal, 'build', Tables=otherTables)), 'CarMesh3D:badTable'));
% (a flag word that IS in the tables' list, and that the state does not hold, is "not known", so refused)
changedTables.Words.Flags = [tables.Words.Flags, {'sunnyDay'}];
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(states.Nominal, 'build', Tables=changedTables);
assert(~flagAllowed && contains(reason, 'the flag "sunnyDay" is not known'));
sunnyState = states.Nominal; sunnyState.Flags.sunnyDay = true;
assert(fcn_CarMesh3D_processAllowed(sunnyState, 'build', Tables=changedTables));
assert(isempty(findobj('Number',figNum)));

%% TEST case: items with no state (ruling RL28): an action whose condition reads one is refused, and says so
figNum = 20011;
fprintf(1,'Figure %.0f: TEST case: items with no state\n', figNum);
% The lamp counts not known: step 4 and gate 4 have no state, and nothing that needs gate 4 is allowed
facts = nominal; facts.Lamps.FlagCountsKnown = false;
state = fcn_INTERNAL_stateOf(facts, tables);
assert(isempty(state.Steps(4).State) && isempty(state.Gates(4).State) && ~isempty(state.NotKnown));
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(state, 'saveLampFunctions', Tables=tables);
assert(~flagAllowed && contains(reason, 'gate 4') && contains(reason, 'its state is not known'));
assert(~fcn_CarMesh3D_processAllowed(state, 'commit', Tables=tables) && ~fcn_CarMesh3D_processAllowed(state, 'saveReviewAnswers', Tables=tables));
% (RL45: an action ON an item with no state is refused too: naming the lamps is step 4's own action)
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(state, 'saveLabelEdits', Tables=tables, Mode='nameLamps');
assert(~flagAllowed && contains(reason, 'step 4 "Name each lamp" has no state'));
% (what neither is on it nor reads it is as usual)
assert(fcn_CarMesh3D_processAllowed(state, 'build', Tables=tables) && fcn_CarMesh3D_processAllowed(state, 'saveLabelEdits', Tables=tables, Mode='markCovers'));
% The review's answers not counted: step 6 has no state, so the approval (which asks for step 6 done) is refused
facts = nominal; facts.Review.NumReviewAnswered = NaN;
state = fcn_INTERNAL_stateOf(facts, tables);
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(state, 'approveReview', Tables=tables);
assert(~flagAllowed && contains(reason, 'step 6') && contains(reason, 'its state is not known'));
assert(~fcn_CarMesh3D_processAllowed(state, 'saveReviewAnswers', Tables=tables));   % (step 6's own action)
assert(fcn_CarMesh3D_processAllowed(state, 'saveLampFunctions', Tables=tables));
% The covers not known: gate 1 has no state; answering it asks only that it is not held and its step done
facts = nominal; facts.LabelFingerprintsKnown = false;
state = fcn_INTERNAL_stateOf(facts, tables);
assert(isempty(state.Gates(1).State) && isempty(state.Gates(2).State));
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(state, 'saveFaceFlips', Tables=tables);
assert(~flagAllowed && contains(reason, 'gate 1') && contains(reason, 'its state is not known'));
assert(~fcn_CarMesh3D_processAllowed(state, 'build', Tables=tables) && fcn_CarMesh3D_processAllowed(state, 'saveLabelEdits', Tables=tables, Mode='markCovers'));
% (RL45: a gate with no state cannot be answered, though it is not held and its step is done)
[flagAllowed, reason] = fcn_CarMesh3D_processAllowed(state, 'answerGate', Tables=tables, Target=1);
assert(~state.Gates(1).FlagHeld && strcmp(state.Steps(1).State, 'done') && ~flagAllowed && contains(reason, 'gate 1 has no state'));
% A set-aside copy: nothing at all (its flags say it is no working copy)
facts = nominal; facts.Kind = 'setAside'; facts.SetAsideTime = '2026-12-27_1601';
state = fcn_INTERNAL_stateOf(facts, tables);
for ithKey = 1:numel(allKeys)
    assert(~fcn_CarMesh3D_processAllowed(state, allKeys{ithKey}, Tables=tables, Target=1, Mode='markCovers'), 'A set-aside copy allows %s.', allKeys{ithKey});
end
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
[wantedAllowed, wantedReason] = fcn_CarMesh3D_processAllowed(states.GateTwoFailed, 'build', Tables=tables);
[fastAllowed, fastReason] = fcn_CarMesh3D_processAllowed(states.GateTwoFailed, 'build', Tables=tables, FigNum=[]);
assert(isequal(fastAllowed, wantedAllowed) && isequal(fastReason, wantedReason));
assert(isempty(findobj('Number',figNum)));

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
[fastAllowed, fastReason] = fcn_CarMesh3D_processAllowed(states.GateTwoFailed, 'build', Tables=tables, FigNum=-1);
assert(isequal(fastAllowed, wantedAllowed) && isequal(fastReason, wantedReason));
assert(isempty(findobj('Number',figNum)));

%% BUG cases
% (none)

%% Fail conditions
if 1==0
    %% No tables: the function does not fetch them itself
    fcn_CarMesh3D_processAllowed(states.Nominal, 'build');

    %% The action is not text
    fcn_CarMesh3D_processAllowed(states.Nominal, 7, Tables=fcn_CarMesh3D_processSteps);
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

%% fcn_INTERNAL_stateOf
function state = fcn_INTERNAL_stateOf(facts, tables)
% The state for made-up facts: the derived facts brought in step (as
% gather derives them), then classify, then decide, with the same tables
facts = fcn_INTERNAL_syncFacts(facts);
[folderClass, findings] = fcn_CarMesh3D_processClassify(facts, Tables=tables);
state = fcn_CarMesh3D_processDecide(facts, folderClass, findings, Tables=tables);
end % Ends fcn_INTERNAL_stateOf

%% fcn_INTERNAL_errorOf
function identifier = fcn_INTERNAL_errorOf(call)
% The identifier of the error a call stops with; '' when it does not stop
identifier = '';
try
    call();
catch callError
    identifier = callError.identifier;
    if isempty(identifier)
        identifier = 'an error with no identifier';
    end
end
end % Ends fcn_INTERNAL_errorOf

%% fcn_INTERNAL_noFlips
function facts = fcn_INTERNAL_noFlips(facts)
% The same facts with no face flips saved (and none in the last build)
facts.Files.Exists.FaceFlips = false;
facts.Files.Readable.FaceFlips = false;
facts.Fingerprints.Flips = '';
facts.BuildRecord.Flips = '';
facts.FaceFlips = struct('Exists', false, 'Readable', false, 'FlagNumSavedKnown', true, 'NumSaved', 0, 'NumMissing', 0, ...
    'CoversFingerprint', '', 'FlagRecordIsCurrent', false, 'FlagRecordIsCurrentKnown', true);
end % Ends fcn_INTERNAL_noFlips

%% fcn_INTERNAL_newVehicleFacts
function facts = fcn_INTERNAL_newVehicleFacts()
% Made-up facts of a new vehicle's working copy: a script and parameters,
% and nothing made yet (no mesh, no edits, no answers)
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
facts.RawMeshExpectedKnown = false;
facts.LabelEdits = struct('Exists', false, 'Readable', false, 'FlagKnown', true, 'NumEdits', 0, 'NumEmptyFilter', 0);
facts.LabelFingerprintsKnown = false;
facts.LabelFingerprints = struct('Covers', '', 'Names', '');
facts.FaceFlips = struct('Exists', false, 'Readable', false, 'FlagNumSavedKnown', true, 'NumSaved', 0, 'NumMissing', 0, ...
    'CoversFingerprint', '', 'FlagRecordIsCurrent', false, 'FlagRecordIsCurrentKnown', true);
facts.RestedOn.Flips = [];   % (the start record stays: the copy was made with one)
facts.RestedOn.FlipsExists = false;
facts.RestedOn.FlipsReadable = false;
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
facts.RestedOn.StartExists = false;
facts.RestedOn.StartReadable = false;
noChange = struct('Labels', false, 'Flips', false, 'Script', false, 'Parameters', false, 'RawMesh', false, 'Mesh', false);
facts.Library = struct('FlagGiven', false, 'FlagSameAsFolder', false, 'Folder', '', ...
    'Fingerprints', struct('Labels', '', 'Flips', '', 'Script', '', 'Parameters', '', 'RawMesh', '', 'Mesh', ''), ...
    'DiffersFromFolder', noChange, 'FlagKnown', false, 'ComparedWithStart', noChange, 'ChangedSinceStart', noChange, 'NotInStart', {cell(1, 0)}, ...
    'FingerprintsUnreadable', {cell(1, 0)}, 'FolderFingerprintAtStart', '', 'FolderFingerprint', '', 'FlagFolderFingerprintKnown', false);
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
