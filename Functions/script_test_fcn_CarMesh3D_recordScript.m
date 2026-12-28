% script_test_fcn_CarMesh3D_recordScript.m
% Tests fcn_CarMesh3D_recordScript
% Facts about a vehicle's build script, and none of its text: whether its
% code replays the saved face flips, whether it builds from a body style,
% and its fingerprint (layer 1 of the process design, ruling RL11).
% Everything that is changed is in a new folder under tempdir: a demo copy
% of the Fit, and small scripts written here. A file is "removed" by
% moving it (movefile) to a folder beside the copy, inside the test
% folder: nothing is deleted. The test folder is left there and its path
% is printed. The last DEMO case only READS the script of every vehicle
% under Data and DataSomeday, and prints what it finds.
%
% No code decides "does the script replay flips?" today (the main window
% does not look), so there is nothing of today's to compare with: the
% cases here test the rule written in the function's header.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_recordScript
%   % * First write (drafted with Claude)
%   % * After review (drafted with Claude): a spaced transpose; a text
%   %   % after a name and spaces; what a reading cannot see; the
%   %   % body-style rule with several outputs and with a part set

% TO-DO:
%
% (none)

%% Set up the workspace
close all;

% For automatic testing only: a demo copy of the Fit in a new folder under
% tempdir, and what must be the same at the end
vehicleID = '2009_Honda_Fit_Sport';
pathBefore = path;
cleanupPath = onCleanup(@() path(pathBefore));
numFiguresBefore = numel(findall(groot, 'Type', 'figure'));
numTimersBefore = numel(timerfindall);
testRoot = [tempname '_CarMesh3D_recordScript'];
mkdir(testRoot);
fprintf(1, 'The test folders are under: %s\n', testRoot);
demoFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=testRoot, FigNum=-1);
demoFolder = demoFiles.Folder;
realFolder = demoFiles.SourceFolder;
% (the copy is inside the test folder, and is not the vehicle's own folder)
assert(startsWith(lower(demoFolder), lower(char(java.io.File(testRoot).getCanonicalPath()))) && ~strcmpi(demoFolder, realFolder));
fprintf(1, 'Reading every file of the real vehicle''s folder, to show at the end that none changed (a few seconds)...\n');
realBefore = fcn_INTERNAL_snapshot(realFolder);
% (where a "removed" file is moved to: beside the copy, in the test folder)
setAsideFolder = fullfile(testRoot, 'setAside');
mkdir(setAsideFolder);
scriptName = sprintf('script_CarMesh3D_vehicle_%s.m', vehicleID);
scriptFile = fullfile(demoFolder, scriptName);
replayName = 'fcn_CarMesh3D_applyFaceFlips';
% (a small vehicle folder for scripts written here)
smallID = '2031_Test_Small_Script';
smallFolder = fullfile(testRoot, 'small', smallID);
mkdir(smallFolder);
smallScript = fullfile(smallFolder, sprintf('script_CarMesh3D_vehicle_%s.m', smallID));

%% DEMO case: does a vehicle's script replay saved flips, and is it from a body style?
figNum = 10001;
titleString = sprintf('DEMO case: does a vehicle''s script replay saved flips, and is it from a body style?');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% For automatic testing only: every file of the test folder, before
before = fcn_INTERNAL_snapshot(testRoot);

% folder: the vehicle's folder (here a demo copy of the Fit)
[scriptFacts, info] = fcn_CarMesh3D_recordScript(demoFolder);

% For automatic testing only: every file of the test folder, after
after = fcn_INTERNAL_snapshot(testRoot);

% Check variable types and sizes
factNames = {'FlagReplaysFlips', 'FlagReplaysFlipsKnown', 'FlagFromBodyStyle', 'FlagFromBodyStyleKnown', 'Fingerprint'};
infoNames = {'Folder', 'ID', 'File', 'Exists', 'Readable', 'NumFlipCalls', 'BodyStyleNote'};
assert(isstruct(scriptFacts) && isscalar(scriptFacts) && isequal(fieldnames(scriptFacts)', factNames));
assert(isstruct(info) && isscalar(info) && isequal(fieldnames(info)', infoNames));
assert(islogical(scriptFacts.FlagReplaysFlips) && isscalar(scriptFacts.FlagReplaysFlips));
assert(islogical(scriptFacts.FlagReplaysFlipsKnown) && isscalar(scriptFacts.FlagReplaysFlipsKnown));
assert(islogical(scriptFacts.FlagFromBodyStyle) && isscalar(scriptFacts.FlagFromBodyStyle));
assert(islogical(scriptFacts.FlagFromBodyStyleKnown) && isscalar(scriptFacts.FlagFromBodyStyleKnown));
assert(ischar(scriptFacts.Fingerprint) && isequal(size(scriptFacts.Fingerprint), [1 64]));
assert(islogical(info.Exists) && islogical(info.Readable) && isnumeric(info.NumFlipCalls) && ischar(info.BodyStyleNote));

% Check variable values: the Fit's script replays flips (one call in its
% code; the same name inside quotes, in its list of watched files, does
% not count), and it imports a model of its own
assert(info.Exists && info.Readable);
assert(scriptFacts.FlagReplaysFlips && scriptFacts.FlagReplaysFlipsKnown && info.NumFlipCalls == 1);
assert(scriptFacts.FlagFromBodyStyleKnown && ~scriptFacts.FlagFromBodyStyle);
assert(startsWith(info.BodyStyleNote, 'Known:'));
assert(strcmp(info.ID, vehicleID) && strcmpi(info.File, scriptFile));
% (the script really names the function twice: once as a call, once in quotes)
fitText = fileread(scriptFile);
assert(numel(strfind(fitText, replayName)) == 2 && contains(fitText, ['''' replayName '.m''']));
% (the fingerprint is the one fcn_CarMesh3D_recordFingerprints gives)
allFingerprints = fcn_CarMesh3D_recordFingerprints(demoFolder);
assert(strcmp(scriptFacts.Fingerprint, allFingerprints.Script));
% (the function wrote, changed and removed no file)
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% DEMO case: every vehicle's script under Data and DataSomeday (read only; printed, not asserted)
figNum = 10002;
titleString = sprintf('DEMO case: every vehicle''s script under Data and DataSomeday');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% For automatic testing only: the repo's two folders of vehicles, which
% are only read
repoRoot = fileparts(fileparts(which('fcn_CarMesh3D_recordScript')));
groupNames = {'Data', 'DataSomeday'};
notReplaying = {};
fromBodyStyle = {};
notKnown = {};
numScripts = 0;
fprintf(1, '  %-12s %-46s %-8s %-6s %-10s %s\n', 'Group', 'Vehicle', 'Replays', 'Calls', 'BodyStyle', 'BodyStyleKnown');
for ithGroup = 1:numel(groupNames)
    listing = dir(fullfile(repoRoot, groupNames{ithGroup}, '**', 'script_CarMesh3D_vehicle_*.m'));
    for ithScript = 1:numel(listing)
        [~, folderID] = fileparts(listing(ithScript).folder);
        if ~strcmp(listing(ithScript).name, sprintf('script_CarMesh3D_vehicle_%s.m', folderID))
            continue;   % (the template, or a script that is not its folder's)
        end
        % folder: one vehicle's own folder (read only)
        [oneFacts, oneInfo] = fcn_CarMesh3D_recordScript(listing(ithScript).folder);
        numScripts = numScripts + 1;
        fprintf(1, '  %-12s %-46s %-8d %-6d %-10d %d\n', groupNames{ithGroup}, folderID, oneFacts.FlagReplaysFlips, ...
            oneInfo.NumFlipCalls, oneFacts.FlagFromBodyStyle, oneFacts.FlagFromBodyStyleKnown);
        if ~oneFacts.FlagReplaysFlips
            notReplaying{end+1} = sprintf('%s (%s)', folderID, groupNames{ithGroup}); %#ok<SAGROW>
        end
        if oneFacts.FlagFromBodyStyle
            fromBodyStyle{end+1} = sprintf('%s (%s)', folderID, groupNames{ithGroup}); %#ok<SAGROW>
        end
        if ~oneFacts.FlagFromBodyStyleKnown
            notKnown{end+1} = sprintf('%s (%s)', folderID, groupNames{ithGroup}); %#ok<SAGROW>
        end
    end
end
fprintf(1, '  %d scripts read.\n', numScripts);
fprintf(1, '  SCRIPTS THAT DO NOT REPLAY FLIPS (%d): %s\n', numel(notReplaying), strjoin(notReplaying, '; '));
fprintf(1, '  SCRIPTS BUILT FROM A BODY STYLE (%d): %s\n', numel(fromBodyStyle), strjoin(fromBodyStyle, '; '));
fprintf(1, '  SCRIPTS WHOSE BODY-STYLE RULE COULD NOT BE READ (%d): %s\n', numel(notKnown), strjoin(notKnown, '; '));
assert(numScripts > 0);

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the Fit's script with its call removed does not replay
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: the call removed\n', figNum);
textLines = regexp(fitText, '\r\n|\n', 'split');
flagCallLine = contains(textLines, [replayName '(']);
assert(nnz(flagCallLine) == 1);
% (only the call's line taken out: the name is still there in quotes, in
% the list of watched files, and that does not count)
fcn_INTERNAL_writeText(scriptFile, strjoin(textLines(~flagCallLine), newline));
[oneFacts, oneInfo] = fcn_CarMesh3D_recordScript(demoFolder);
assert(contains(fileread(scriptFile), replayName));
assert(~oneFacts.FlagReplaysFlips && oneFacts.FlagReplaysFlipsKnown && oneInfo.NumFlipCalls == 0 && oneInfo.Readable);
assert(~strcmp(oneFacts.Fingerprint, scriptFacts.Fingerprint));   % (the script changed, so its fingerprint did)
% (both taken out: the call, and the name in quotes)
bothRemoved = strrep(strjoin(textLines(~flagCallLine), newline), ['''' replayName '.m'', '], '');
assert(~contains(bothRemoved, replayName));
fcn_INTERNAL_writeText(scriptFile, bothRemoved);
[oneFacts, oneInfo] = fcn_CarMesh3D_recordScript(demoFolder);
assert(~oneFacts.FlagReplaysFlips && oneFacts.FlagReplaysFlipsKnown && oneInfo.NumFlipCalls == 0);
% (the rest of the script is as it was: still a model of its own)
assert(oneFacts.FlagFromBodyStyleKnown && ~oneFacts.FlagFromBodyStyle);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the call only inside comments and quoted texts does not replay
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: the call only in comments\n', figNum);
% (the Fit's script with the call's line turned into a comment)
commentedLines = textLines;
commentedLines{flagCallLine} = ['% ' strtrim(textLines{flagCallLine})];
fcn_INTERNAL_writeText(scriptFile, strjoin(commentedLines, newline));
assert(numel(strfind(fileread(scriptFile), [replayName '('])) == 1);
[oneFacts, oneInfo] = fcn_CarMesh3D_recordScript(demoFolder);
assert(~oneFacts.FlagReplaysFlips && oneInfo.NumFlipCalls == 0 && oneInfo.Readable);
% (a small script with the call written in every place that is not code:
% a whole-line comment, a comment after code, a block comment, after
% continuation dots, inside single and double quotes, and after a
% transpose's quote on the same line as a comment)
commentOnly = { ...
    'modelFile = fullfile(''model'',''a.glb'');', ...
    'flagFromBodyStyle = isempty(modelFile);', ...
    ['% vehicleMesh = ' replayName '(vehicleMesh, faceFlipsFile);'], ...
    ['x = 1;   % then ' replayName '(vehicleMesh, faceFlipsFile)'], ...
    '%{', ...
    ['vehicleMesh = ' replayName '(vehicleMesh, faceFlipsFile);'], ...
    '%}', ...
    ['y = [1, ...   ' replayName '(vehicleMesh, faceFlipsFile)'], ...
    '    2];', ...
    ['fprintf(1, ''call ' replayName '(a, b) by hand, it''''s easy\n'');'], ...
    ['z = "' replayName '(a, b)";'], ...
    ['w = x''; v = y''; % ' replayName '(a, b)'], ...
    ['stage1Functions = {''' replayName '.m'', ''other.m''};']};
fcn_INTERNAL_writeText(smallScript, strjoin(commentOnly, newline));
[oneFacts, oneInfo] = fcn_CarMesh3D_recordScript(smallFolder);
assert(oneInfo.Exists && oneInfo.Readable && strcmp(oneInfo.ID, smallID));
assert(~oneFacts.FlagReplaysFlips && oneFacts.FlagReplaysFlipsKnown && oneInfo.NumFlipCalls == 0);
assert(oneFacts.FlagFromBodyStyleKnown && ~oneFacts.FlagFromBodyStyle);
% (the same with Windows line endings: the same answers)
fcn_INTERNAL_writeText(smallScript, strjoin(commentOnly, sprintf('\r\n')));
[windowsFacts, windowsInfo] = fcn_CarMesh3D_recordScript(smallFolder);
assert(isequal(windowsFacts, oneFacts) && isequal(windowsInfo, oneInfo));   % (the fingerprint too: line endings are ignored)
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: what counts as a call, and what does not
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: what counts as a call\n', figNum);
% (a real call counts: with a space before its bracket, after a transpose
% on the same line, inside an if, and twice on one line)
realCalls = { ...
    ['a = b''; c = ' replayName ' (m, f); d = ''q'';'], ...
    'if true', ...
    ['    [m, flipsInfo] = ' replayName '(m, f, FigNum=-1);'], ...
    'end', ...
    ['m = ' replayName '(' replayName '(m, f), g);']};
fcn_INTERNAL_writeText(smallScript, strjoin(realCalls, newline));
[oneFacts, oneInfo] = fcn_CarMesh3D_recordScript(smallFolder);
assert(oneFacts.FlagReplaysFlips && oneInfo.NumFlipCalls == 4);
% (not calls: a handle, a longer name that ends or starts with the name, a
% field of that name, and the bare name with no bracket)
notCalls = { ...
    ['h = @' replayName ';'], ...
    ['m = my_' replayName '(m, f);'], ...
    ['m = ' replayName 'Later(m, f);'], ...
    ['m = tools.' replayName '(m, f);'], ...
    ['name = ' replayName ';']};
fcn_INTERNAL_writeText(smallScript, strjoin(notCalls, newline));
[oneFacts, oneInfo] = fcn_CarMesh3D_recordScript(smallFolder);
assert(~oneFacts.FlagReplaysFlips && oneInfo.NumFlipCalls == 0);
% (A SPACED TRANSPOSE: a quote after a name and spaces is a transpose, not
% the start of a text, so a call after it on the same line still counts:
% at the top of a statement, inside round brackets, and inside round
% brackets within a list. Each line alone, so that one line cannot hide
% another's miss.)
spacedTranspose = { ...
    ['a = b ''; c = ' replayName '(m, f);'], ...
    ['d = f(a '', b); e = ' replayName '(m, f);'], ...
    ['g = [f(a '') b]; h = ' replayName '(m, f);'], ...
    ['k = (a + b) ''; m = ' replayName '(m, f); n = ''q'';']};
for ithLine = 1:numel(spacedTranspose)
    fcn_INTERNAL_writeText(smallScript, spacedTranspose{ithLine});
    [oneFacts, oneInfo] = fcn_CarMesh3D_recordScript(smallFolder);
    assert(oneFacts.FlagReplaysFlips && oneInfo.NumFlipCalls == 1, 'Spaced transpose, line %d: the call after it was not counted', ithLine);
end
% (... and where MATLAB reads a TEXT after a name and spaces, the call
% written inside that text still does not count: a new entry of a list
% in square brackets or braces, also on a continued line and on the next
% line of a list with no dots; and a command with its words)
spacedText = { ...
    {['names = {a ''' replayName '(x)''};']}, ...
    {['names = [a ''' replayName '(x)''];']}, ...
    {['disp ''' replayName '(x)''']}, ...
    {['if true, disp ''' replayName '(x)'', end']}, ...
    {'switch k', ['    case ''' replayName '(x)'''], 'end'}, ...
    {'list = [a ...', ['    b ''' replayName '(x)''];']}, ...
    {'list = {a', ['    b ''' replayName '(x)''};']}, ...
    {['names = {f(1) ''' replayName '(x)'' ''' replayName '(y)''};']}};
for ithCase = 1:numel(spacedText)
    fcn_INTERNAL_writeText(smallScript, strjoin(spacedText{ithCase}, newline));
    [oneFacts, oneInfo] = fcn_CarMesh3D_recordScript(smallFolder);
    assert(~oneFacts.FlagReplaysFlips && oneInfo.NumFlipCalls == 0, 'Text after a space, case %d: a call inside a text was counted', ithCase);
end
% (WHAT A READING CANNOT SEE, shown so that it is on record: a call in a
% branch that never runs COUNTS; a call made through feval, eval or a
% handle does NOT)
fcn_INTERNAL_writeText(smallScript, strjoin({'if false', ['    m = ' replayName '(m, f);'], 'end'}, newline));
[oneFacts, oneInfo] = fcn_CarMesh3D_recordScript(smallFolder);
assert(oneFacts.FlagReplaysFlips && oneInfo.NumFlipCalls == 1);
fcn_INTERNAL_writeText(smallScript, strjoin({['m = feval(''' replayName ''', m, f);'], ['eval(''m = ' replayName '(m, f);'');'], ...
    ['replay = @' replayName ';'], 'm = replay(m, f);'}, newline));
[oneFacts, oneInfo] = fcn_CarMesh3D_recordScript(smallFolder);
assert(~oneFacts.FlagReplaysFlips && oneInfo.NumFlipCalls == 0);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: from a body style, read from the script's own rule
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: from a body style\n', figNum);
ruleLine = 'flagFromBodyStyle = isempty(modelFile);';
% Each row: the script's lines, FlagFromBodyStyle, FlagFromBodyStyleKnown
bodyCases = { ...
    {'modelFile = '''';   % (no model: the body style''s exemplar, refit)', ruleLine},        true,  true;  ... % as the Generic samples
    {'modelFile = [];', ruleLine},                                                           true,  true;  ...
    {'modelFile = ''sample'';', ruleLine},                                                   false, true;  ... % as the sample sedan
    {'modelFile = ''model\source\2010 Toyota Prius.glb'';', ruleLine},                       false, true;  ...
    {'modelFile = fullfile(''model'',''source'',''FITFINAL.glb'');', ruleLine},              false, true;  ...
    {'modelFile = fullfile(''model'', ...   % (continued on the next line)', '    ''a.glb'');', ruleLine}, false, true; ...
    {'modelFile = "";', ruleLine},                                                           false, true;  ... % (isempty("") is false in MATLAB)
    {'modelFile = fullfile('''', '''');', ruleLine},                                         false, false; ... % (every part empty: not read)
    {'modelFile = fullfile(modelFolder, ''a.glb'');', ruleLine},                             false, false; ... % (worked out: not read)
    {'modelFile = lower(''A.GLB'');', ruleLine},                                             false, false; ...
    {'modelFile = '''';', 'modelFile = ''a.glb'';', ruleLine},                               false, false; ... % (set twice)
    {'if true', '    modelFile = '''';', 'end', ruleLine},                                   false, false; ... % (inside an if)
    {'x = 1; modelFile = '''';', ruleLine},                                                  false, false; ... % (not on a line of its own)
    {ruleLine, 'modelFile = '''';'},                                                         false, false; ... % (set after the flag)
    {'modelFile = '''';'},                                                                   false, false; ... % (no flag at all)
    {'modelFile = '''';', '% flagFromBodyStyle = isempty(modelFile);'},                      false, false; ... % (the flag only in a comment)
    {'modelFile = '''';', 'flagFromBodyStyle = true;'},                                      false, false; ... % (another rule)
    {'modelFile = '''';', 'flagFromBodyStyle = isempty(bodyStyle);'},                        false, false; ...
    {'modelFile = '''';', ruleLine, 'flagFromBodyStyle = false;'},                           false, false; ... % (the flag set twice)
    {'% modelFile = '''';', ruleLine},                                                       false, false; ... % (the setting only in a comment)
    {'modelFile = '''';', '[modelFile, other] = fileparts(''a'');', ruleLine},               false, false; ... % (set again as one of several outputs)
    {'[~, modelFile] = fileparts(''a'');', ruleLine},                                        false, false; ... % (set only as one of several outputs)
    {'modelFile = ''a.glb'';', 'modelFile(1) = ''b'';', ruleLine},                           false, false; ... % (a part of it set)
    {'modelFile = '''';', 'modelFile{1} = ''b'';', ruleLine},                                false, false; ...
    {'modelFile = '''';', 'modelFile.name = ''b'';', ruleLine},                              false, false; ...
    {'modelFile = '''';', 'modelFile (2) = ''b'';', ruleLine},                               false, false; ...
    {'modelFile = '''';', ruleLine, '[flagFromBodyStyle, other] = deal(true);'},             false, false; ... % (the flag set again as one of several outputs)
    {'modelFile = '''';', ruleLine, 'flagFromBodyStyle(1) = false;'},                        false, false; ...
    {'modelFile = ''a.glb'';', ruleLine, 'if modelFile(1) == ''a'', end', 'if modelFile(1) ~= ''b'', end', ...
        '[~, shortName] = fileparts(modelFile);', 'if numel(modelFile) >= 3, end'},          false, true;  ... % (comparisons and uses are not settings)
    {'% modelFile = ''a.glb'';', 'modelFile = '''';', ruleLine, 'if modelFile == "x", end'}, true,  true};      % (a comment and a comparison are not settings)
for ithCase = 1:size(bodyCases, 1)
    fcn_INTERNAL_writeText(smallScript, strjoin(bodyCases{ithCase, 1}, newline));
    [oneFacts, oneInfo] = fcn_CarMesh3D_recordScript(smallFolder);
    assert(oneFacts.FlagFromBodyStyleKnown == bodyCases{ithCase, 3}, 'Body-style case %d: Known is wrong', ithCase);
    assert(oneFacts.FlagFromBodyStyle == bodyCases{ithCase, 2}, 'Body-style case %d: the flag is wrong', ithCase);
    assert(startsWith(oneInfo.BodyStyleNote, 'Known:') == bodyCases{ithCase, 3}, 'Body-style case %d: the note is wrong', ithCase);
    assert(~oneFacts.FlagReplaysFlips && oneFacts.FlagReplaysFlipsKnown);
end
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: no text of the script is in any output
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: none of the script''s text is returned\n', figNum);
% (a marker in every kind of place: in code, in a quoted text, in a
% comment, as the model's name, and in the two lines the function reads)
marker = 'SCRIPTMARKER314159';
markedLines = { ...
    ['% ' marker ' in a comment'], ...
    ['modelFile = fullfile(''' marker ''',''' marker '.glb'');   % ' marker], ...
    ['flagFromBodyStyle = isempty(modelFile);   % ' marker], ...
    [marker ' = 7;'], ...
    ['note = ''' marker ''';'], ...
    ['m = ' replayName '(' marker ', ''' marker ''');']};
fcn_INTERNAL_writeText(smallScript, strjoin(markedLines, newline));
[markedFacts, markedInfo] = fcn_CarMesh3D_recordScript(smallFolder);
assert(markedFacts.FlagReplaysFlips && markedInfo.NumFlipCalls == 1 && markedFacts.FlagFromBodyStyleKnown && ~markedFacts.FlagFromBodyStyle);
assert(~contains(jsonencode(markedFacts), marker) && ~contains(jsonencode(markedInfo), marker));
% (the only texts in the outputs: the fingerprint, the folder, the ID, the
% file's name, and a note that is one of the function's own sentences)
assert(isempty(regexp(markedFacts.Fingerprint, '[^0-9a-f]', 'once')));
assert(strcmpi(markedInfo.File, smallScript) && strcmp(markedInfo.ID, smallID));
assert(strcmp(markedInfo.BodyStyleNote, 'Known: the model setting is set to a file name put together from quoted texts, so the script imports a model of its own.'));
% (a script of junk bytes can be read, and gives no fact and no text)
fcn_INTERNAL_writeBytes(smallScript, uint8([0 1 2 255 254 77 13 10 5 39 37 46 46 46]));
[junkFacts, junkInfo] = fcn_CarMesh3D_recordScript(smallFolder);
assert(junkInfo.Exists && junkInfo.Readable && ~junkFacts.FlagReplaysFlips && ~junkFacts.FlagFromBodyStyleKnown && ~junkFacts.FlagFromBodyStyle);
% (an empty script too)
fcn_INTERNAL_writeBytes(smallScript, uint8([]));
[emptyFacts, emptyInfo] = fcn_CarMesh3D_recordScript(smallFolder);
assert(emptyInfo.Exists && emptyInfo.Readable && ~emptyFacts.FlagReplaysFlips && emptyFacts.FlagReplaysFlipsKnown && ~emptyFacts.FlagFromBodyStyleKnown);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a missing script
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: a missing script\n', figNum);
% (moved to the folder beside the copy; nothing is deleted)
movefile(scriptFile, fullfile(setAsideFolder, scriptName));
[goneFacts, goneInfo] = fcn_CarMesh3D_recordScript(demoFolder);
assert(~goneInfo.Exists && ~goneInfo.Readable && goneInfo.NumFlipCalls == 0);
assert(~goneFacts.FlagReplaysFlips && ~goneFacts.FlagReplaysFlipsKnown && ~goneFacts.FlagFromBodyStyle && ~goneFacts.FlagFromBodyStyleKnown);
assert(isempty(goneFacts.Fingerprint) && ischar(goneFacts.Fingerprint));
assert(strcmp(goneInfo.BodyStyleNote, 'Not known: there is no script.'));
assert(strcmpi(goneInfo.File, scriptFile));   % (the name it looked for)
% (a FOLDER of the script's name is not a script)
mkdir(scriptFile);
[folderFacts, folderInfo] = fcn_CarMesh3D_recordScript(demoFolder);
assert(~folderInfo.Exists && ~folderInfo.Readable && isequal(folderFacts, goneFacts));
% (an empty vehicle folder: the same, and nothing is made in it)
emptyFolder = fullfile(testRoot, 'empty', vehicleID);
mkdir(emptyFolder);
[emptyFolderFacts, emptyFolderInfo] = fcn_CarMesh3D_recordScript(emptyFolder);
assert(isequal(emptyFolderFacts, goneFacts) && ~emptyFolderInfo.Exists);
emptyListing = dir(emptyFolder);
assert(all([emptyListing.isdir]) && numel(emptyListing) == 2);   % (no file and no folder was made)
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a script that cannot be read
figNum = 20007;
fprintf(1,'Figure %.0f: TEST case: a script that cannot be read\n', figNum);
% (the small script, with a real call in it, held locked by Java while the
% function is called: the file is there, it opens, and its bytes cannot be
% read. The lock is taken and let go inside the local function below.)
fcn_INTERNAL_writeText(smallScript, strjoin([{'modelFile = '''';', ruleLine}, realCalls], newline));
[readableFacts, readableInfo] = fcn_CarMesh3D_recordScript(smallFolder);
assert(readableInfo.Readable && readableFacts.FlagReplaysFlips && readableFacts.FlagFromBodyStyle && readableFacts.FlagFromBodyStyleKnown);
[lockedFacts, lockedInfo] = fcn_INTERNAL_callWhileLocked(smallScript, smallFolder);
assert(lockedInfo.Exists && ~lockedInfo.Readable && lockedInfo.NumFlipCalls == 0);
assert(~lockedFacts.FlagReplaysFlips && ~lockedFacts.FlagReplaysFlipsKnown && ~lockedFacts.FlagFromBodyStyle && ~lockedFacts.FlagFromBodyStyleKnown);
assert(strcmp(lockedInfo.BodyStyleNote, 'Not known: the script could not be read.'));
assert(ischar(lockedFacts.Fingerprint));
% (let go again: it reads as before)
[againFacts, againInfo] = fcn_CarMesh3D_recordScript(smallFolder);
assert(isequal(againFacts, readableFacts) && isequal(againInfo, readableInfo));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: the function writes no file, whatever the script
figNum = 20008;
fprintf(1,'Figure %.0f: TEST case: no file is written\n', figNum);
before = fcn_INTERNAL_snapshot(testRoot);
[lastFacts, lastInfo] = fcn_CarMesh3D_recordScript(smallFolder);
fcn_CarMesh3D_recordScript(demoFolder);
fcn_CarMesh3D_recordScript(emptyFolder);
after = fcn_INTERNAL_snapshot(testRoot);
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));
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
[fastFacts, fastInfo] = fcn_CarMesh3D_recordScript(smallFolder, FigNum=[]);
assert(isequal(fastFacts, lastFacts) && isequal(fastInfo, lastInfo));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
[fastFacts, fastInfo] = fcn_CarMesh3D_recordScript(smallFolder, FigNum=-1);
assert(isequal(fastFacts, lastFacts) && isequal(fastInfo, lastInfo));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Fast mode still checks the folder - NO FIGURE, FAST MODE
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode, a folder that is missing or empty is an error\n',figNum);
badFolders = {'', filesep, '2031_NoSuch_Vehicle_Anywhere', fullfile(testRoot, 'noSuchFolder', vehicleID), 7};
badCalls = {@(folder) fcn_CarMesh3D_recordScript(folder), @(folder) fcn_CarMesh3D_recordScript(folder, FigNum=-1)};
for ithFolder = 1:numel(badFolders)
    for ithCall = 1:numel(badCalls)
        errorID = '';
        try
            badCalls{ithCall}(badFolders{ithFolder});
        catch folderError
            errorID = folderError.identifier;
        end
        assert(strcmp(errorID, 'CarMesh3D:noFolder'), 'Bad folder %d, call %d: no error, or another: "%s"', ithFolder, ithCall, errorID);
    end
end
assert(~isfolder(fullfile(testRoot, 'noSuchFolder')));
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
    fcn_CarMesh3D_recordScript('Z:\noSuchFolder\2009_Honda_Fit_Sport');

    %% The folder is not text
    fcn_CarMesh3D_recordScript(7);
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

%% fcn_INTERNAL_writeText
function fcn_INTERNAL_writeText(fileName, text)
% Writes a text file over with the text given (only ever a file of the
% test folder under tempdir)
fcn_INTERNAL_writeBytes(fileName, unicode2native(text, 'UTF-8'));
end % Ends fcn_INTERNAL_writeText

%% fcn_INTERNAL_writeBytes
function fcn_INTERNAL_writeBytes(fileName, bytes)
% Writes a file over with the bytes given (only ever a file of the test
% folder under tempdir)
assert(contains(fileName, '_CarMesh3D_recordScript') && startsWith(lower(fileName), lower(regexprep(tempdir, '[\\/]+$', ''))), ...
    'Not a file of the test folder: %s', fileName);
fileID = fopen(fileName, 'w');
fwrite(fileID, bytes);
fclose(fileID);
end % Ends fcn_INTERNAL_writeBytes

%% fcn_INTERNAL_callWhileLocked
function [scriptFacts, info] = fcn_INTERNAL_callWhileLocked(fileName, folder)
% Calls the function on the folder while the file is held locked (Java's
% lock on the whole file, which on Windows stops every other read of its
% bytes). The lock is let go whatever happens. Nothing is written to the
% file: it is only held.
assert(contains(fileName, '_CarMesh3D_recordScript'), 'Not a file of the test folder: %s', fileName);
heldFile = java.io.RandomAccessFile(fileName, 'rw');
heldChannel = heldFile.getChannel();
heldLock = heldChannel.lock();
letGo = onCleanup(@() fcn_INTERNAL_letGo(heldLock, heldChannel, heldFile));
[scriptFacts, info] = fcn_CarMesh3D_recordScript(folder);
end % Ends fcn_INTERNAL_callWhileLocked

%% fcn_INTERNAL_letGo
function fcn_INTERNAL_letGo(heldLock, heldChannel, heldFile)
% Lets a Java file lock go, and closes its file
heldLock.release();
heldChannel.close();
heldFile.close();
end % Ends fcn_INTERNAL_letGo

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
