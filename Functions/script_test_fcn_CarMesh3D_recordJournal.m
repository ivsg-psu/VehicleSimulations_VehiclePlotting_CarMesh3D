% script_test_fcn_CarMesh3D_recordJournal.m
% Tests fcn_CarMesh3D_recordJournal
% The reader and writer of a vehicle's journal, meshHistory_<ID>.csv
% (layer 1 of the process design). The key test is equivalence with
% today's code, fcn_CarMesh3D_meshHistory, which reads and writes the
% same file and can be called with no window. Everything is done on a
% demo copy of the Fit in a new folder under tempdir, never on a real
% vehicle's folder; the folder is left there and its path is printed.
%
% Care taken with today's writer: given a folder that has no journal,
% fcn_CarMesh3D_meshHistory adds its line to the journal of the vehicle's
% own folder in the library. So this test calls it to write only where
% the journal already exists (the demo copy), and checks at the end that
% no file of the real vehicle changed.

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_recordJournal
%   % * First write (drafted with Claude)
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_recordJournal
%   % * Added the cases of CarryFrom (drafted with Claude)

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
testRoot = [tempname '_CarMesh3D_recordJournal'];
mkdir(testRoot);
fprintf(1, 'The test folders are under: %s\n', testRoot);
demoFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=testRoot, FigNum=-1);
demoFolder = demoFiles.Folder;
realFolder = demoFiles.SourceFolder;
% (the copy is inside the test folder, and is not the vehicle's own folder)
assert(startsWith(lower(demoFolder), lower(char(java.io.File(testRoot).getCanonicalPath()))) && ~strcmpi(demoFolder, realFolder));
journalFile = fullfile(demoFolder, sprintf('meshHistory_%s.csv', vehicleID));
journalName = fullfile(vehicleID, sprintf('meshHistory_%s.csv', vehicleID));    % (its name inside testRoot)
assert(isfile(journalFile), 'The Fit has no journal: this test needs one.');
fprintf(1, 'Reading every file of the real vehicle''s folder, to show at the end that none changed (a few seconds)...\n');
realBefore = fcn_INTERNAL_snapshot(realFolder);
columnNames = {'Time', 'Who', 'Action', 'Details'};

%% DEMO case: read a vehicle's journal
figNum = 10001;
titleString = sprintf('DEMO case: read a vehicle''s journal');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% folder: the vehicle's folder (here a demo copy of the Fit)
journal = fcn_CarMesh3D_recordJournal(demoFolder);

% Check variable types and sizes
assert(istable(journal));
assert(isequal(journal.Properties.VariableNames, columnNames));
assert(all(varfun(@isstring, journal, 'OutputFormat', 'uniform')));

% Check variable values
assert(height(journal) > 0);
fprintf(1, '  the Fit: %d lines, the last one: %s by %s, %s\n', height(journal), journal.Action(end), journal.Who(end), journal.Time(end));

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% DEMO case: add one line to the journal
figNum = 10002;
titleString = sprintf('DEMO case: add one line to the journal');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);

% For automatic testing only: every file of the test folder, before
before = fcn_INTERNAL_snapshot(testRoot);

% Action: what was done. File: the file it wrote. Before, After: that
% file's fingerprint before and after ('' for no file). Who: who did it.
% info.FlagWritten: true when the line was added to the file.
[journalWithLine, lineInfo] = fcn_CarMesh3D_recordJournal(demoFolder, Action='label edits saved', ...
    File='labelEdits_2009_Honda_Fit_Sport.mat', Before='', After='0123abcd', Who='TST');

% Check variable values: the old lines as they were, and the new one last
after = fcn_INTERNAL_snapshot(testRoot);
assert(isstruct(lineInfo) && isequal(fieldnames(lineInfo)', {'Readable', 'FlagWritten'}));
assert(lineInfo.Readable && lineInfo.FlagWritten);
[~, readInfo] = fcn_CarMesh3D_recordJournal(demoFolder);
assert(readInfo.Readable && ~readInfo.FlagWritten);   % (a read adds no line)
assert(height(journalWithLine) == height(journal) + 1);
assert(isequal(journalWithLine(1:end-1, :), journal));
assert(~isempty(regexp(char(journalWithLine.Time(end)), '^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$', 'once')));
assert(journalWithLine.Who(end) == "TST" && journalWithLine.Action(end) == "label edits saved");
assert(journalWithLine.Details(end) == "labelEdits_2009_Honda_Fit_Sport.mat: (none) -> 0123abcd");
% (c) write then read returns the same data
assert(isequal(fcn_CarMesh3D_recordJournal(demoFolder), journalWithLine));
% (only the journal changed, in the whole test folder)
changed = fcn_INTERNAL_changedFiles(before, after);
assert(isequal(changed, {journalName}), 'changed: %s', strjoin(changed, ', '));

% Nothing is plotted
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: (a) the new reader returns what today's reader returns
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: the new reader against today''s reader\n', figNum);
before = fcn_INTERNAL_snapshot(testRoot);
history = fcn_CarMesh3D_meshHistory(demoFolder, FigNum=-1);   % (today's reader)
journal = fcn_CarMesh3D_recordJournal(demoFolder);
after = fcn_INTERNAL_snapshot(testRoot);
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));   % (reading wrote no file)
assert(strcmpi(history.HistoryFile, journalFile));   % (the same file)
% (today's reader returns the file's lines, sorted by time, plus at most
% one line it makes up itself from the mesh file: the build. Every line
% of the file must be there, the same in all four columns.)
[extraToday, extraNew] = fcn_INTERNAL_compareLines(history.Entries, journal);
assert(isempty(extraNew), 'Lines the new reader has and today''s has not: %s', strjoin(extraNew, ' // '));
assert(numel(extraToday) <= 1 && all(contains(extraToday, '|script|built|')), ...
    'Lines today''s reader has and the new one has not: %s', strjoin(extraToday, ' // '));
fprintf(1, '  %d lines in the file; today''s reader adds %d of its own (the build, from the mesh file)\n', height(journal), numel(extraToday));
% (the line the new writer added in the DEMO case is read by today's
% reader, and is its "last change")
assert(any(history.Entries.Who == "TST" & history.Entries.Action == "label edits saved" ...
    & history.Entries.Details == "labelEdits_2009_Honda_Fit_Sport.mat: (none) -> 0123abcd"));
assert(strcmp(history.LastChange.Who, 'TST') && strcmp(history.LastChange.Action, 'label edits saved'));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: (b) a line written by today's writer is read by the new reader, and the file serves both
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: today''s writer against the new reader\n', figNum);
assert(isfile(journalFile));   % (so today's writer writes here, not in the library)
before = fcn_INTERNAL_snapshot(testRoot);
historyAfter = fcn_CarMesh3D_meshHistory(demoFolder, Action='note', Details='a line, with a comma, by today''s writer', Who='SBB', FigNum=-1);
after = fcn_INTERNAL_snapshot(testRoot);
changed = fcn_INTERNAL_changedFiles(before, after);
assert(isequal(changed, {journalName}), 'changed: %s', strjoin(changed, ', '));
journalAfter = fcn_CarMesh3D_recordJournal(demoFolder);
% (the lines before, the new writer's among them, came through today's
% rewrite of the file unchanged; today's line is last)
assert(height(journalAfter) == height(journal) + 1);
assert(isequal(journalAfter(1:end-1, :), journal));
assert(journalAfter.Who(end) == "SBB" && journalAfter.Action(end) == "note" ...
    && journalAfter.Details(end) == "a line, with a comma, by today's writer");
[extraToday, extraNew] = fcn_INTERNAL_compareLines(historyAfter.Entries, journalAfter);
assert(isempty(extraNew) && numel(extraToday) <= 1);
% (and the other way once more: a line by the new writer after today's)
journalLast = fcn_CarMesh3D_recordJournal(demoFolder, Action='face flips saved', File='faceFlips.mat', Before='aa', After='bb', Who='TST');
assert(isequal(journalLast(1:end-1, :), journalAfter));
historyLast = fcn_CarMesh3D_meshHistory(demoFolder, FigNum=-1);
[extraToday, extraNew] = fcn_INTERNAL_compareLines(historyLast.Entries, journalLast);
assert(isempty(extraNew) && numel(extraToday) <= 1);
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: what a line holds: the default name, no details, text made safe for one row
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: what a line holds\n', figNum);
% (no Who: the computer's user name, as today's writer; no File, Before
% or After: no details)
plainLine = fcn_CarMesh3D_recordJournal(demoFolder, Action='note');
userName = getenv('USERNAME');
if isempty(userName)
    userName = getenv('USER');
end
if isempty(userName)
    userName = 'unknown';
end
assert(plainLine.Who(end) == string(userName) && plainLine.Details(end) == "" && plainLine.Action(end) == "note");
% (a line break and double quotes would break the one-row-per-line file:
% they are written as a space and as single quotes)
oddLine = fcn_CarMesh3D_recordJournal(demoFolder, Action=sprintf('two\nlines, "quoted"'), File='a,b.mat', Before='x', After='', Who='T"S"T');
assert(oddLine.Action(end) == "two lines, 'quoted'" && oddLine.Who(end) == "T'S'T" && oddLine.Details(end) == "a,b.mat: x -> (none)");
assert(height(oddLine) == height(plainLine) + 1);
reread = fcn_CarMesh3D_recordJournal(demoFolder);
assert(isequal(reread, oddLine));
historyOdd = fcn_CarMesh3D_meshHistory(demoFolder, FigNum=-1);
[extraToday, extraNew] = fcn_INTERNAL_compareLines(historyOdd.Entries, reread);
assert(isempty(extraNew) && numel(extraToday) <= 1);
% (a folder given with a slash at its end is the same folder)
assert(isequal(fcn_CarMesh3D_recordJournal([demoFolder filesep]), reread));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: (d) no journal yet: no lines, and the first line starts one in the folder given
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: a missing file\n', figNum);
emptyFolder = fullfile(testRoot, 'empty', vehicleID);
mkdir(emptyFolder);
noJournal = fcn_CarMesh3D_recordJournal(emptyFolder);
assert(istable(noJournal) && height(noJournal) == 0 && isequal(noJournal.Properties.VariableNames, columnNames));
emptyListing = dir(emptyFolder);
assert(all([emptyListing.isdir]));   % (reading made no file)
% (the first line: a new journal inside the folder given, though the real
% vehicle of this name has a journal of its own; today's writer would
% have added the line to that one, so it is not called here)
before = fcn_INTERNAL_snapshot(testRoot);
firstJournal = fcn_CarMesh3D_recordJournal(emptyFolder, Action='note', Who='TST');
after = fcn_INTERNAL_snapshot(testRoot);
assert(height(firstJournal) == 1 && firstJournal.Action(1) == "note");
changed = fcn_INTERNAL_changedFiles(before, after);
assert(isequal(changed, {fullfile('empty', journalName)}), 'changed: %s', strjoin(changed, ', '));
assert(isequal(fcn_CarMesh3D_recordJournal(emptyFolder), firstJournal));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: (d) a file that is not a journal is not read as one, and not written over
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: a file that cannot be read\n', figNum);
junkFolder = fullfile(testRoot, 'junk', vehicleID);
mkdir(junkFolder);
junkBytes = uint8([0 1 2 255 254 77 13 10 5]);
fileID = fopen(fullfile(junkFolder, sprintf('meshHistory_%s.csv', vehicleID)), 'w');
fwrite(fileID, junkBytes);
fclose(fileID);
junkJournal = fcn_CarMesh3D_recordJournal(junkFolder);
assert(istable(junkJournal) && height(junkJournal) == 0 && isequal(junkJournal.Properties.VariableNames, columnNames));
% (a line is not added: a warning, and the file as it was)
before = fcn_INTERNAL_snapshot(testRoot);
lastwarn('');
warningState = warning('off', 'CarMesh3D:journalUnreadable');
cleanupWarning = onCleanup(@() warning(warningState));
[junkWrite, junkInfo] = fcn_CarMesh3D_recordJournal(junkFolder, Action='note', Who='TST');
[~, warningID] = lastwarn;
clear cleanupWarning   % (the warning is put back on)
after = fcn_INTERNAL_snapshot(testRoot);
assert(strcmp(warningID, 'CarMesh3D:journalUnreadable'));
assert(height(junkWrite) == 0 && ~junkInfo.Readable && ~junkInfo.FlagWritten);
assert(isempty(fcn_INTERNAL_changedFiles(before, after)));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: a journal that cannot be written: a warning and a flag, not an error
figNum = 20006;
fprintf(1,'Figure %.0f: TEST case: a journal that cannot be written\n', figNum);
% (a folder that has, where its journal file would be, a FOLDER of that
% name: there is no file to read, so the journal reads as empty, and
% MATLAB cannot write the file. No other program is needed.)
lockedFolder = fullfile(testRoot, 'locked', vehicleID);
lockedPlace = fullfile(lockedFolder, sprintf('meshHistory_%s.csv', vehicleID));
mkdir(lockedPlace);
% (first, that this really makes MATLAB's writetable fail, on its own)
flagWritetableFailed = false;
try
    writetable(table("a", 'VariableNames', {'Time'}), lockedPlace, 'QuoteStrings', 'all');
catch
    flagWritetableFailed = true;
end
assert(flagWritetableFailed && isfolder(lockedPlace));
before = fcn_INTERNAL_snapshot(testRoot);
lastwarn('');
warningState = warning('off', 'CarMesh3D:journalNotWritten');
cleanupWarning = onCleanup(@() warning(warningState));
[lockedJournal, lockedInfo] = fcn_CarMesh3D_recordJournal(lockedFolder, Action='note', Who='TST');
[~, warningID] = lastwarn;
clear cleanupWarning   % (the warning is put back on)
after = fcn_INTERNAL_snapshot(testRoot);
% (no error: the call came back; the warning says the line was not added;
% the journal returned is without the line; nothing changed on disk)
assert(strcmp(warningID, 'CarMesh3D:journalNotWritten'));
assert(lockedInfo.Readable && ~lockedInfo.FlagWritten);
assert(istable(lockedJournal) && height(lockedJournal) == 0);
assert(isempty(fcn_INTERNAL_changedFiles(before, after)) && isfolder(lockedPlace));
% (an empty file is a journal with no line yet)
blankFolder = fullfile(testRoot, 'blank', vehicleID);
mkdir(blankFolder);
fileID = fopen(fullfile(blankFolder, sprintf('meshHistory_%s.csv', vehicleID)), 'w');
fclose(fileID);
assert(height(fcn_CarMesh3D_recordJournal(blankFolder)) == 0);
blankWrite = fcn_CarMesh3D_recordJournal(blankFolder, Action='note', Who='TST');
assert(height(blankWrite) == 1 && isequal(fcn_CarMesh3D_recordJournal(blankFolder), blankWrite));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% TEST case: another folder's journal is carried in: only the lines not held, in order
figNum = 20007;
fprintf(1,'Figure %.0f: TEST case: carrying a journal\n', figNum);
toFolder = fullfile(testRoot, 'carryTo', vehicleID);
fromFolder = fullfile(testRoot, 'carryFrom', vehicleID);
mkdir(toFolder);
mkdir(fromFolder);
fcn_CarMesh3D_recordJournal(toFolder, Action='shared', Who='TST');
copyfile(fullfile(toFolder, sprintf('meshHistory_%s.csv', vehicleID)), fromFolder);
fcn_CarMesh3D_recordJournal(toFolder, Action='only here', Who='TST');
fcn_CarMesh3D_recordJournal(fromFolder, Action='first there', Who='TST');
sourceLines = fcn_CarMesh3D_recordJournal(fromFolder, Action='second there', Who='TST');
destinationLines = fcn_CarMesh3D_recordJournal(toFolder);
before = fcn_INTERNAL_snapshot(testRoot);
[carried, carryInfo] = fcn_CarMesh3D_recordJournal(toFolder, CarryFrom=fromFolder);
after = fcn_INTERNAL_snapshot(testRoot);
assert(carryInfo.FlagWritten && carryInfo.Readable && carryInfo.SourceReadable && carryInfo.NumCarried == 2);
assert(isequal(carryInfo.CarriedLines, sourceLines(2:3, :)));
assert(isequal(carried, [destinationLines; sourceLines(2:3, :)]) && isequal(fcn_CarMesh3D_recordJournal(toFolder), carried));
% (only the destination's journal changed)
assert(isequal(fcn_INTERNAL_changedFiles(before, after), {fullfile('carryTo', journalName)}));
% (again: nothing left to carry, nothing written)
[~, carryInfo] = fcn_CarMesh3D_recordJournal(toFolder, CarryFrom=fromFolder, FigNum=-1);
assert(~carryInfo.FlagWritten && carryInfo.NumCarried == 0);
assert(isempty(fcn_INTERNAL_changedFiles(after, fcn_INTERNAL_snapshot(testRoot))));
% (a journal that cannot be read, on either side: nothing written, reported)
warningState = warning('off', 'CarMesh3D:journalUnreadable');
cleanupWarning = onCleanup(@() warning(warningState));
[~, fromJunkInfo] = fcn_CarMesh3D_recordJournal(toFolder, CarryFrom=junkFolder);
[~, toJunkInfo] = fcn_CarMesh3D_recordJournal(junkFolder, CarryFrom=fromFolder);
clear cleanupWarning   % (the warning is put back on)
assert(~fromJunkInfo.SourceReadable && ~fromJunkInfo.FlagWritten && fromJunkInfo.NumCarried == 0);
assert(~toJunkInfo.Readable && ~toJunkInfo.FlagWritten && toJunkInfo.NumCarried == 0);
assert(isempty(fcn_INTERNAL_changedFiles(after, fcn_INTERNAL_snapshot(testRoot))));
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
fastJournal = fcn_CarMesh3D_recordJournal(demoFolder, FigNum=[]);
assert(isequal(fastJournal, reread));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
fastJournal = fcn_CarMesh3D_recordJournal(demoFolder, FigNum=-1);
assert(isequal(fastJournal, reread));
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore);   % (no figure was made)

%% Fast mode still checks the folder - NO FIGURE, FAST MODE
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode, a folder that is missing or empty is an error, and nothing is made\n',figNum);
% (a folder name with no path would be looked for, and written to, under
% MATLAB's current folder: nothing may appear there)
hereBefore = dir(pwd);
badFolders = {'', filesep, '2031_NoSuch_Vehicle_Anywhere', fullfile(testRoot, 'noSuchFolder', vehicleID)};
badCalls = {@(folder) fcn_CarMesh3D_recordJournal(folder, FigNum=-1), ...
    @(folder) fcn_CarMesh3D_recordJournal(folder, Action='note', Who='TST', FigNum=-1)};
for ithFolder = 1:numel(badFolders)
    for ithCall = 1:numel(badCalls)
        errorID = '';
        try
            badCalls{ithCall}(badFolders{ithFolder});
        catch folderError
            errorID = folderError.identifier;
        end
        assert(strcmp(errorID, 'CarMesh3D:noFolder'), 'Folder "%s", call %d: no error, or another: "%s"', badFolders{ithFolder}, ithCall, errorID);
    end
end
% (nothing new there that these functions could have made: a folder named
% as the vehicle or "checks", or one of the vehicle's files. Other new
% names are not counted: another person may be saving code in this
% folder while the test runs.)
hereAfter = dir(pwd);
newNames = setdiff({hereAfter.name}, {hereBefore.name});
madeHere = regexp(newNames, '^(checks$|2031_NoSuch|labelEdits_|faceFlips_|meshHistory_|review_|buildInputs_)', 'once');
assert(all(cellfun(@isempty, madeHere)), 'Made in the current folder: %s', strjoin(newNames, ', '));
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
    fcn_CarMesh3D_recordJournal('Z:\noSuchFolder\2009_Honda_Fit_Sport');

    %% Action is not text
    fcn_CarMesh3D_recordJournal(demoFolder, Action=7);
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

%% fcn_INTERNAL_compareLines
function [extraToday, extraNew] = fcn_INTERNAL_compareLines(todayEntries, newJournal)
% Compares two tables of journal lines, whatever their order: the lines
% only today's reader has, and the lines only the new reader has, each
% as text (the four columns joined by |). A line that is there twice
% must be there twice in both.
todayLines = sort(cellstr(todayEntries.Time + "|" + todayEntries.Who + "|" + todayEntries.Action + "|" + todayEntries.Details));
newLines = sort(cellstr(newJournal.Time + "|" + newJournal.Who + "|" + newJournal.Action + "|" + newJournal.Details));
extraToday = {};
extraNew = {};
allLines = unique([todayLines; newLines]);
for ithLine = 1:numel(allLines)
    numToday = nnz(strcmp(todayLines, allLines{ithLine}));
    numNew = nnz(strcmp(newLines, allLines{ithLine}));
    if numToday > numNew
        extraToday = [extraToday; repmat(allLines(ithLine), numToday - numNew, 1)]; %#ok<AGROW>
    elseif numNew > numToday
        extraNew = [extraNew; repmat(allLines(ithLine), numNew - numToday, 1)]; %#ok<AGROW>
    end
end
end % Ends fcn_INTERNAL_compareLines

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
