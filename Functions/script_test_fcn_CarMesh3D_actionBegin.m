% script_test_fcn_CarMesh3D_actionBegin.m
% Tests fcn_CarMesh3D_actionBegin: the first shared part of every action
% of layer 4 (gather at depth 'full', classify, decide, allowed, and what
% is noted for the check of promises afterwards).
%
% EVERYTHING IS DONE IN A NEW FOLDER UNDER tempdir, on demo copies of
% 2009_Honda_Fit_Sport: one demo copy stands in as the LIBRARY's copy, in
% <test folder>\Library\<ID>, and the working copy is made beside it by
% fcn_CarMesh3D_actionMakeWorkingCopy, in <test folder>\Working\<ID>, so
% that fcn_CarMesh3D_processGather tells the kinds of folder as it would
% for the real ones. No folder inside the repo is ever handed to an
% action: every folder is checked against tempdir first.
%
% A full gather takes about 15 seconds, and this script makes about eight
% of them: expect two to three minutes. The test folder is left where it
% is: nothing is deleted by code. Its path is printed.
%
% NOT RUN HERE, only read: the second gather when the facts were not
% steady (a file would have to change while the facts are gathered).

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_actionBegin
%   % * First write (drafted with Claude)

% TO-DO:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_actionBegin
%   % * A case for facts that are not steady, once a test can change a
%   %   % file while the facts are gathered

%% Set up the workspace
close all;

% For automatic testing only: the test folders under tempdir, and what
% must be the same at the end
vehicleID = '2009_Honda_Fit_Sport';
numFiguresBefore = numel(findall(groot, 'Type', 'figure'));
numTimersBefore = numel(timerfindall);
tempRoot = char(java.io.File(tempdir).getCanonicalPath());
testRoot = [tempname '_CarMesh3D_actionBegin'];
mkdir(fullfile(testRoot, 'Library'));
mkdir(fullfile(testRoot, 'Working'));
testRoot = char(java.io.File(testRoot).getCanonicalPath());
fprintf(1, 'The test folder is: %s (it is left there: nothing is deleted by code)\n', testRoot);
demoFiles = fcn_CarMesh3D_makeDemoCopy(vehicleID, DemoFolder=fullfile(testRoot, 'Library'), FigNum=-1);
libraryFolder = demoFiles.Folder;
workingFolder = fullfile(testRoot, 'Working', vehicleID);
% (NEVER a path inside the repo: every folder handed on starts with tempdir)
fcn_INTERNAL_mustBeTemp(tempRoot, libraryFolder, workingFolder);
assert(~strcmpi(libraryFolder, demoFiles.SourceFolder));

%% DEMO case: may a working copy be made of this vehicle?
figNum = 10001;
titleString = sprintf('DEMO case: may a working copy be made of this vehicle?');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
fprintf(1,'Gathering the facts of the library folder at depth ''full'' (about 15 s)...\n');
listingBefore = fcn_INTERNAL_bytes(testRoot);

% libraryFolder: the folder the action is judged on (here the library's copy)
% 'makeWorkingCopy': the action's key in the transitions table
% WorkingFolder: where the working copy would be, so that "no working
% copy exists" is a fact
context = fcn_CarMesh3D_actionBegin(libraryFolder, 'makeWorkingCopy', WorkingFolder=workingFolder);

% Check variable types and sizes
assert(isstruct(context) && isscalar(context));
assert(all(isfield(context, {'Folder', 'ActionKey', 'Target', 'Mode', 'Notices', 'LibraryFolder', 'WorkingFolder', 'Tables', 'Facts', 'Class', ...
    'Findings', 'State', 'FlagAllowed', 'Reason', 'Rows', 'Before', 'Timer', 'Seconds'})));
assert(islogical(context.FlagAllowed) && isscalar(context.FlagAllowed) && ischar(context.Reason) && ~isempty(context.Reason));
assert(all(isfield(context.Before, {'Fingerprints', 'FolderFingerprint', 'LibraryFingerprint', 'JournalLines', 'Folder', 'Working', 'Library'})));

% Check variable values: the library's copy, no working copy yet, allowed by row TR01
assert(strcmpi(context.Folder, libraryFolder) && strcmpi(context.LibraryFolder, libraryFolder) && strcmpi(context.WorkingFolder, workingFolder));
assert(strcmp(context.Facts.Kind, 'library') && strcmp(context.State.Kind, 'library') && strcmp(context.Facts.Depth, 'full'));
assert(context.FlagAllowed, 'Making a working copy was refused: %s', context.Reason);
assert(isscalar(context.Rows) && strcmp(context.Rows.ID, 'TR01'));
assert(strcmp(context.Tables.Version, context.State.TablesVersion));
% (what was noted: the library is there and complete; the working copy is not there)
assert(context.Before.Library.Exists && context.Before.Library.FlagComplete && numel(context.Before.LibraryFingerprint) == 64);
assert(context.Before.Working.FlagGiven && ~context.Before.Working.Exists && context.Before.Working.JournalLines == 0);
assert(isequal(context.Before.Fingerprints, fcn_CarMesh3D_recordFingerprints(libraryFolder)));
assert(strcmp(context.Before.FolderFingerprint, context.Before.LibraryFingerprint));
assert(context.Before.JournalLines == height(fcn_CarMesh3D_recordJournal(libraryFolder)));
fprintf(1, 'Kind %s, class %s: allowed %d. %s\n', context.Facts.Kind, context.Class, context.FlagAllowed, context.Reason);

% It wrote nothing
assert(isequal(fcn_INTERNAL_bytes(testRoot), listingBefore), 'fcn_CarMesh3D_actionBegin changed a file.');

% Nothing is plotted
assert(isempty(findobj('Number',figNum)));

%% TEST case: a working copy (made by the action), a commit refused with the gate named, a discard allowed
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: a working copy\n', figNum);
fprintf(1,'Making the working copy (two full gathers, about 35 s)...\n');
[~, copyInfo] = fcn_INTERNAL_act(tempRoot, @fcn_CarMesh3D_actionMakeWorkingCopy, libraryFolder, workingFolder, 'Who', 'TESTER', 'FigNum', -1);
assert(isempty(copyInfo.Refused), 'The working copy could not be made: %s', copyInfo.Refused);
listingBefore = fcn_INTERNAL_bytes(testRoot);
fprintf(1,'Asking for a commit and for a discard (two full gathers, about 30 s)...\n');
commitContext = fcn_CarMesh3D_actionBegin(workingFolder, 'commit', LibraryFolder=libraryFolder);
discardContext = fcn_CarMesh3D_actionBegin(workingFolder, 'discard', LibraryFolder=libraryFolder);
assert(strcmp(commitContext.Facts.Kind, 'working') && strcmpi(commitContext.WorkingFolder, workingFolder) && strcmpi(commitContext.LibraryFolder, libraryFolder));
% (a fresh copy of the Fit: its saved gate answers are out of date, which is the real state of that vehicle)
assert(~commitContext.FlagAllowed && contains(commitContext.Reason, 'gate 1') && contains(commitContext.Reason, 'TR11'), commitContext.Reason);
assert(isscalar(commitContext.Rows) && strcmp(commitContext.Rows.ID, 'TR11'));
assert(discardContext.FlagAllowed && strcmp(discardContext.Rows.ID, 'TR12'), discardContext.Reason);
% (what was noted: both folders, the start record, the working copy's journal)
assert(commitContext.Before.Working.Exists && commitContext.Before.Library.Exists && isstruct(commitContext.Before.Working.StartRecord));
assert(strcmp(commitContext.Before.Working.StartRecord.Fingerprints.Folder, commitContext.Before.LibraryFingerprint));
assert(commitContext.Before.JournalLines == height(fcn_CarMesh3D_recordJournal(workingFolder)) && commitContext.Before.JournalLines >= 1);
assert(isempty(commitContext.Before.Library.StartRecord) && ~commitContext.Before.Library.StartRecordExists);
% (the same folder asked twice gives the same state and the same notes)
assert(isequal(commitContext.State, discardContext.State) && isequal(commitContext.Before, discardContext.Before));
assert(isequal(fcn_INTERNAL_bytes(testRoot), listingBefore), 'fcn_CarMesh3D_actionBegin changed a file.');
assert(isempty(findobj('Number',figNum)));

%% TEST case: the same library folder, now that a working copy exists: refused
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: a working copy exists (one full gather, about 15 s)\n', figNum);
context = fcn_CarMesh3D_actionBegin(libraryFolder, 'makeWorkingCopy', WorkingFolder=workingFolder);
assert(strcmp(context.Facts.Kind, 'library') && ~context.FlagAllowed && contains(context.Reason, 'noWorkingCopy'), context.Reason);
assert(context.Before.Working.Exists);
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
% (a folder of kind 'other': the library folder asked with no other
% folder named, so nothing says what it is. Nothing is allowed there.)
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty figNum (one full gather, about 15 s)\n',figNum);
context = fcn_CarMesh3D_actionBegin(libraryFolder, 'discard', FigNum=[]);
assert(strcmp(context.Facts.Kind, 'other') && ~context.FlagAllowed && isempty(context.LibraryFolder) && isempty(context.WorkingFolder));
assert(~context.Before.Library.FlagGiven && ~context.Before.Working.FlagGiven && context.Before.Folder.Exists && isempty(context.Before.LibraryFingerprint));
assert(isempty(findobj('Number',figNum)));

%% Basic fast mode - NO FIGURE, FAST MODE
% (an action that is not in the table: refused, with no row)
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1 (one full gather, about 15 s)\n',figNum);
context = fcn_CarMesh3D_actionBegin(workingFolder, 'noSuchAction', LibraryFolder=libraryFolder, FigNum=-1);
assert(~context.FlagAllowed && isempty(context.Rows) && contains(context.Reason, 'noSuchAction'));
assert(isequal(context.State, commitContext.State));
assert(isempty(findobj('Number',figNum)));

%% BUG cases
% (none)

%% Nothing was written by any of these calls, and nothing is left open
assert(isequal(fcn_INTERNAL_bytes(testRoot), listingBefore), 'fcn_CarMesh3D_actionBegin changed a file.');
assert(numel(findall(groot, 'Type', 'figure')) == numFiguresBefore && numel(timerfindall) == numTimersBefore);

%% Fail conditions
if 1==0
    %% A folder that does not exist
    fcn_CarMesh3D_actionBegin(fullfile(tempdir, 'noSuchFolder_CarMesh3D'), 'discard');

    %% An action that is not text
    fcn_CarMesh3D_actionBegin(libraryFolder, 5);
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

%% fcn_INTERNAL_mustBeTemp
function fcn_INTERNAL_mustBeTemp(tempRoot, varargin)
% Stops unless every folder given, made canonical, lies inside tempdir's
% canonical path: no test may hand an action a folder of the repo
for ith_folder = 1:numel(varargin)
    canonical = char(java.io.File(char(varargin{ith_folder})).getCanonicalPath());
    assert(startsWith(lower(canonical), [lower(tempRoot) filesep]), 'This folder is not under tempdir, so no action may be given it: %s', canonical);
end
end % Ends fcn_INTERNAL_mustBeTemp

%% fcn_INTERNAL_act
function varargout = fcn_INTERNAL_act(tempRoot, actionFunction, folderOne, folderTwo, varargin)
% Calls an action on two folders, and refuses any folder that is not
% under tempdir
fcn_INTERNAL_mustBeTemp(tempRoot, folderOne, folderTwo);
[varargout{1:nargout}] = actionFunction(folderOne, folderTwo, varargin{:});
end % Ends fcn_INTERNAL_act

%% fcn_INTERNAL_bytes
function listing = fcn_INTERNAL_bytes(folder, flagTimes)
% Every file under a folder as lines of text in a fixed order: its name
% inside the folder, its length and a hash of its bytes, and (unless
% flagTimes is false) its time of last change. The same lines before and
% after mean that nothing in it was written, added or removed.
if nargin < 2
    flagTimes = true;
end
entries = dir(fullfile(folder, '**', '*'));
entries = entries(~[entries.isdir]);
listing = cell(numel(entries), 1);
for ith_entry = 1:numel(entries)
    fullName = fullfile(entries(ith_entry).folder, entries(ith_entry).name);
    fileID = fopen(fullName, 'r');
    bytes = fread(fileID, Inf, '*uint8');
    fclose(fileID);
    digest = java.security.MessageDigest.getInstance('MD5');
    if ~isempty(bytes)
        digest.update(bytes);
    end
    line = sprintf('%s|%d|%s', fullName(numel(folder) + 2:end), numel(bytes), sprintf('%02x', typecast(digest.digest(), 'uint8')));
    if flagTimes
        line = sprintf('%s|%.6f', line, entries(ith_entry).datenum);
    end
    listing{ith_entry} = line;
end
listing = sort(listing);
end % Ends fcn_INTERNAL_bytes
