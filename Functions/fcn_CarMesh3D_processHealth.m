function [notices, info] = fcn_CarMesh3D_processHealth(folder, options)
% fcn_CarMesh3D_processHealth
% The folder-health check of a vehicle's folder: it compares what the
% watched edit files hold now with what the folder's journal last said of
% them, and returns a NOTICE for each file that was changed with no line
% in the journal ("changed outside": finding ON02 of the repair table in
% Documents/Documentation_CarMesh3D_processStructure.md, section 6.8).
%
% It returns notices only, never a state. Nothing it returns may be given
% to fcn_CarMesh3D_processClassify or fcn_CarMesh3D_processDecide: a
% vehicle's state is worked out from its files alone, and the journal is
% a record for people (constraint AC5 of that design file). A notice goes
% to the report (fcn_CarMesh3D_processReport), which shows it beside the
% state, and to the repair of ON02 (row TR13; rulings RL25 and D022).
%
% THIS IS THE ONE FUNCTION OF LAYER 3 THAT READS THE JOURNAL, by the repo
% owner's decision D022 (question Q162). It reads it only through
% fcn_CarMesh3D_recordJournal, in one line of the code. gather, classify,
% decide and allowed never read it.
%
% It writes nothing, opens no window, uses no file time and no clock, and
% keeps nothing between calls: the same folder gives the same notices.
%
% HOW A CHANGE IS FOUND WITH NO FILE TIME. When a layer-1 writer saves an
% edit file it adds one line to the journal, whose Details are
%       <file>: <fingerprint before> -> <fingerprint after>
% (fcn_CarMesh3D_recordJournal). So, for each watched file:
%   1. the fingerprint of what the file holds NOW is taken
%      (fcn_CarMesh3D_recordFingerprints; '' when the file is missing);
%   2. the journal's LAST line that carries a fingerprint for that file
%      is found, and its fingerprint "after" is read ("(none)" is read
%      as '', no file);
%   3. a notice is given ONLY when there is such a line and the two
%      differ.
% WHAT IS NOT KNOWN IS NOT A FAULT (the lead's ruling of 2026-12-27 on
% this function). A file for which the journal has no line with a
% fingerprint cannot be compared: it gives no notice, and is named in
% info.FilesNotComparable with the reason. JOURNALS WRITTEN BY TODAY'S
% WINDOWS CARRY NO FINGERPRINTS (fcn_CarMesh3D_meshHistory writes "label
% edits saved" with a count of faces in its Details), so this check
% stays silent on them until the new writers (layer 1, in use from plan
% step P5) have written a line for the file. An old line with no
% fingerprint is passed over: the last line WITH a fingerprint is the
% one used, wherever it is. Seen on a copy of the 2009 Honda Fit,
% 2026-12-27: 33 journal lines, none with a fingerprint, so no notice
% and both edit files not comparable.
% A journal that is not there gives NO notice, whatever the files hold: a
% folder from before the journal existed was not "changed outside", it
% was only never written down, and its journal starts at the first write
% (design file 6.8, the survey's row "a built mesh and no meshHistory
% file": nominal). The same holds for a journal with no line yet, and
% for a journal that cannot be read (info.FlagJournalReadable says so;
% a journal nobody can read is not evidence of anything).
%
% WHICH FILES ARE WATCHED (the EDIT HERE block in the code): the label
% edits and the face flips. They are the two edit files whose writer puts
% the file's own fingerprint in its journal line, so that the line can be
% compared with the file.
%
% KNOWN WEAKNESSES. They are stated here and not worked around:
%   - Journal lines written in a working copy are lost at a commit today
%     (design file 6.10, DF23; section 11.9, CG13). So, once the new
%     writers are in use, a fresh working copy can show notices for
%     files that were changed, properly, before the last commit: the
%     library's journal then holds an older line with a fingerprint, or
%     none.
%   - A file changed outside in a folder whose journal has no line with
%     a fingerprint for it is NOT seen (see above): the check is silent
%     there, not reassuring. info.FilesNotComparable names such files,
%     and the report says so in one line.
%   - The review's answers file is not watched: its journal lines hold
%     the fingerprint of the one answer given, not of the file, and no
%     layer-1 function gives a fingerprint of the whole answers file.
%   - The lamp-functions file is not watched: its writer
%     (fcn_CarMesh3D_lampFunctions) adds no journal line, and
%     fcn_CarMesh3D_recordFingerprints does not fingerprint it.
%   - A watched file that is there and cannot be read has no fingerprint
%     (fcn_CarMesh3D_recordFingerprints, its info.Unreadable; ruling
%     RL38). What it holds is not known, so it is not compared, gives no
%     notice, and is named in info.FilesNotComparable. That the file
%     cannot be read is classify's to report, from gather's facts.
%   - A file changed outside and then changed back to what the journal
%     last said gives no notice: only what the file holds now is seen.
%   - A set-aside folder (<ID>_setAside_<time>) is asked for files named
%     after the whole folder name, as the record functions do, so it has
%     no journal here and gives no notice (ruling CG17).
%
% FORMAT:
%
%       [notices, info] = fcn_CarMesh3D_processHealth(folder, (FigNum=figNum))
%
% INPUTS:
%
%      folder: a vehicle's folder: its own, a working copy or a demo copy.
%      The folder's name is the vehicle's ID. The folder must exist (error
%      CarMesh3D:noFolder, from the record functions, in fast mode too).
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      FigNum: if given (and not -1), the notices are printed. Nothing is
%      drawn. -1 prints nothing (fast mode: the folder's class is not
%      checked here; the record functions check the folder in every mode).
%
% OUTPUTS:
%
%      notices: a 1 by N structure array (1 by 0 when there is none), one
%      per watched file that differs from the journal, in the order of
%      the watched files. Each has the fields of a finding of
%      fcn_CarMesh3D_processClassify, with the texts taken from the row
%      of the repair table (fcn_CarMesh3D_processSteps), and three more:
%           Code: 'ON02'
%           Text: what is seen, in the table's words
%           Evidence: the file and the two fingerprints, as text
%           Repair: the repair, in the table's words
%           FlagAsks: true if the repair asks the person first
%           Steps: the steps the notice touches (1 by N numbers): the
%               row's Steps, and the steps whose Files, in the steps
%               table, hold this file
%           File: the file's name inside the folder
%           FingerprintNow: the fingerprint of what the file holds now
%               ('' when the file is missing)
%           FingerprintInJournal: the fingerprint "after" of the
%               journal's last line with a fingerprint for the file (''
%               when that line says "(none)": no file)
%      Nothing else of the journal is in any output: no time, no name, no
%      action and no other line's text.
%
%      info: a structure:
%           FlagJournalExists: the journal's file is there
%           FlagJournalReadable: it is there and can be read as a journal
%           NumLines: how many lines it holds (0 when it cannot be read)
%           FilesChecked: the names, inside the folder, of the watched
%               files that were compared with the journal (1 by N cell
%               array of text; 1 by 0 when the journal is missing, cannot
%               be read or has no line, since nothing is compared then)
%           FilesNotComparable: the watched files that are there and
%               could not be compared, with the reason: an N by 2 cell
%               array of text (the file's name inside the folder, why);
%               0 by 2 when there is none. A file is here when the
%               journal has no line with a fingerprint for it, or when
%               the file cannot be read. Empty too when the journal is
%               missing, cannot be read or has no line (see the two
%               flags and NumLines for that)
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_processSteps, fcn_CarMesh3D_recordFiles,
%      fcn_CarMesh3D_recordFingerprints, fcn_CarMesh3D_recordJournal
%
% EXAMPLES:
%
%       [notices, info] = fcn_CarMesh3D_processHealth(demoFiles.Folder);
%
%       See the script: script_test_fcn_CarMesh3D_processHealth.m
%       for a full test suite.
%
% This function was written on 2026_12_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processHealth
%   % * First write (drafted with Claude): the folder-health check of the
%   %   % process design (decision D022; section 11.9, "Closed by the
%   %   % lead", and ruling RL25): notice ON02
%   % * After the lead's ruling of the same day (drafted with Claude): a
%   %   % notice only when the journal has a line with a fingerprint for
%   %   % the file; info.FilesNotComparable; an unreadable file (RL38)

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processHealth
%   % * The answers file and the lamp-functions file, once a layer-1
%   %   % function gives each a fingerprint and their writers put it in
%   %   % the journal line (see KNOWN WEAKNESSES)
%   % * The notices for files changed before the last commit go away once
%   %   % a commit carries the journal (CG13, plan step P4)

arguments
    folder
    options.FigNum = []   % Prints the notices if given; -1 for fast mode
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
if 0==flag_max_speed
    if flag_check_inputs
        % Check the folder input: text (that it exists is checked by the
        % record functions, in every mode)
        if ~(ischar(folder) || (isstring(folder) && isscalar(folder)))
            error('CarMesh3D:noFolder', 'folder must be the name of a vehicle''s folder (text).');
        end
        if ~(isempty(options.FigNum) || (isnumeric(options.FigNum) && isscalar(options.FigNum)))
            error('CarMesh3D:badInput', 'FigNum must be empty or one number.');
        end
    end
end

% Does the user want the notices printed? (nothing is drawn)
flag_do_plots = 0;
if 0==flag_max_speed && ~isempty(options.FigNum)
    flag_do_plots = 1;
end

%% Main code starts here

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% EDIT HERE: the notice this check gives, and the edit files it watches.
%
% noticeCode: the row of the repair table (fcn_CarMesh3D_processSteps)
% whose words the notices carry. The row must say FoundBy 'health'.
%
% watchedFiles, one line per file:
%   {its name in fcn_CarMesh3D_recordFingerprints and in the steps
%    table's Files, the file's name inside the folder with %s for the
%    vehicle's ID, as its writer puts it in the journal line}
% A file belongs here only if its layer-1 writer puts the file's own
% fingerprint, as fcn_CarMesh3D_recordFingerprints gives it, in the
% "after" of its journal line.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
noticeCode = 'ON02';
watchedFiles = {
    'Labels', 'labelEdits_%s.mat'
    'Flips',  'faceFlips_%s.mat'
    };
noFileWord = '(none)';   % (what a journal line says for "no file")
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% END OF EDIT HERE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

notices = struct('Code', {}, 'Text', {}, 'Evidence', {}, 'Repair', {}, 'FlagAsks', {}, 'Steps', {}, ...
    'File', {}, 'FingerprintNow', {}, 'FingerprintInJournal', {});
notices = reshape(notices, 1, 0);
info = struct('FlagJournalExists', false, 'FlagJournalReadable', false, 'NumLines', 0, 'FilesChecked', [], 'FilesNotComparable', []);
info.FilesChecked = cell(1, 0);
info.FilesNotComparable = cell(0, 2);

% The words of the notice, from the repair table (the one home of them)
tables = fcn_CarMesh3D_processSteps(FigNum=-1);
repairRow = tables.Repairs(strcmp({tables.Repairs.Code}, noticeCode));
if ~isscalar(repairRow) || ~strcmp(repairRow.FoundBy, 'health')
    error('CarMesh3D:badTable', 'The repair table has no row %s found by the folder-health check (FoundBy ''health'').', noticeCode);
end

% Is the journal there, and can it be read? (asked of layer 1, which
% gives the two flags and nothing of the journal's content)
folder = char(folder);
files = fcn_CarMesh3D_recordFiles(folder, FigNum=-1);
info.FlagJournalExists = logical(files.Exists.Journal);
info.FlagJournalReadable = info.FlagJournalExists && logical(files.Readable.Journal);

if info.FlagJournalReadable
    % The journal's lines: the ONE place layer 3 reads the journal
    % (decision D022). Only the Details column is used below.
    [journal, journalInfo] = fcn_CarMesh3D_recordJournal(folder, FigNum=-1);
    info.FlagJournalReadable = logical(journalInfo.Readable);
    if info.FlagJournalReadable
        info.NumLines = height(journal);
    end
end

% With no journal, a journal that cannot be read, or a journal with no
% line yet, nothing is compared (see the header for why)
if info.FlagJournalReadable && info.NumLines > 0
    % The vehicle's ID is the folder's name, as in the record functions
    [~, folderName, folderExtension] = fileparts(regexprep(folder, '[\\/]+$', ''));
    vehicleID = [folderName folderExtension];
    [fingerprints, fingerprintInfo] = fcn_CarMesh3D_recordFingerprints(folder, FigNum=-1);
    % (the files that are there and cannot be read: they have no
    % fingerprint, which is "not known", never "no file": ruling RL38)
    unreadableNames = cell(1, 0);
    if isstruct(fingerprintInfo) && isfield(fingerprintInfo, 'Unreadable') && iscellstr(fingerprintInfo.Unreadable)
        unreadableNames = reshape(fingerprintInfo.Unreadable, 1, []);
    end
    details = cellstr(journal.Details);
    stepFiles = {tables.Steps.Files};
    stepNumbers = [tables.Steps.Number];

    for ithFile = 1:size(watchedFiles, 1)
        watchedName = watchedFiles{ithFile, 1};
        shortName = sprintf(watchedFiles{ithFile, 2}, vehicleID);
        if ~isfield(fingerprints, watchedName)
            error('CarMesh3D:badTable', 'The watched file %s has no fingerprint in fcn_CarMesh3D_recordFingerprints.', watchedName);
        end
        if any(strcmp(unreadableNames, watchedName))
            % (what it holds is not known, so it cannot be compared)
            info.FilesNotComparable(end+1, :) = {shortName, 'the file is there and cannot be read, so what it holds is not known'};
            continue;
        end
        fingerprintNow = char(fingerprints.(watchedName));

        % The journal's last line with a fingerprint for this file, and
        % its "after"
        [flagHasLine, fingerprintInJournal] = fcn_INTERNAL_lastAfter(details, shortName, noFileWord);
        if ~flagHasLine
            % (no such line: nothing to compare with, so no notice. Not
            % known is not a fault. A file that is there is named.)
            if ~isempty(fingerprintNow)
                info.FilesNotComparable(end+1, :) = {shortName, 'the journal has no line with a fingerprint for it'};
            end
            continue;
        end
        info.FilesChecked{end+1} = shortName;
        if strcmp(fingerprintNow, fingerprintInJournal)
            continue;   % (the journal agrees with the file)
        end

        % The evidence: the file and the two fingerprints, nothing else
        evidence = sprintf('%s holds %s now; the journal''s last line for it ends with %s', shortName, ...
            fcn_INTERNAL_orWord(fingerprintNow, 'no file'), fcn_INTERNAL_orWord(fingerprintInJournal, noFileWord));

        % The steps it touches: the row's own, and by StepsFrom 'file' the
        % steps whose Files hold this file
        steps = reshape(repairRow.Steps, 1, []);
        if strcmp(repairRow.StepsFrom, 'file')
            flagHolds = cellfun(@(names) any(strcmp(names, watchedName)), stepFiles);
            steps = unique([steps, stepNumbers(flagHolds)]);
        end

        notice = struct('Code', repairRow.Code, 'Text', repairRow.Finding, 'Evidence', evidence, 'Repair', repairRow.Repair, ...
            'FlagAsks', logical(repairRow.FlagAsks), 'Steps', steps, 'File', shortName, ...
            'FingerprintNow', fingerprintNow, 'FingerprintInJournal', fingerprintInJournal);
        notices(end+1) = notice; %#ok<AGROW>
    end
end

%% Print the results (for debugging)?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____       _
%  |  __ \     | |
%  | |  | | ___| |__  _   _  __ _
%  | |  | |/ _ \ '_ \| | | |/ _` |
%  | |__| |  __/ |_) | |_| | (_| |
%  |_____/ \___|_.__/ \__,_|\__, |
%                            __/ |
%                           |___/
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if flag_do_plots
    % (nothing is drawn: the notices, as text)
    fprintf(1, 'Folder health: journal there %d, readable %d, %d line(s); %d file(s) compared, %d could not be; %d notice(s)\n', ...
        info.FlagJournalExists, info.FlagJournalReadable, info.NumLines, numel(info.FilesChecked), size(info.FilesNotComparable, 1), numel(notices));
    for ithNotice = 1:numel(notices)
        fprintf(1, '  %s  %s\n        %s\n', notices(ithNotice).Code, notices(ithNotice).Text, notices(ithNotice).Evidence);
    end
end

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function

%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   ______                _   _
%  |  ____|              | | (_)
%  | |__ _   _ _ __   ___| |_ _  ___  _ __  ___
%  |  __| | | | '_ \ / __| __| |/ _ \| '_ \/ __|
%  | |  | |_| | | | | (__| |_| | (_) | | | \__ \
%  |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Functions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_lastAfter
function [flagHasLine, fingerprintAfter] = fcn_INTERNAL_lastAfter(details, shortName, noFileWord)
% The fingerprint "after" of the last journal line written for one file.
% A line is for the file when its Details have the form a layer-1 writer
% gives them: "<file>: <before> -> <after>". The word for "no file" is
% returned as ''. flagHasLine is false when no line has that form.
flagHasLine = false;
fingerprintAfter = '';
prefix = [shortName ': '];
for ithLine = numel(details):-1:1
    oneLine = details{ithLine};
    if ~strncmp(oneLine, prefix, numel(prefix))
        continue;
    end
    parts = regexp(oneLine(numel(prefix)+1:end), '^(\S+) -> (\S+)$', 'tokens', 'once');
    if isempty(parts)
        continue;
    end
    flagHasLine = true;
    fingerprintAfter = parts{2};
    if strcmp(fingerprintAfter, noFileWord)
        fingerprintAfter = '';
    end
    return;
end
end % Ends fcn_INTERNAL_lastAfter

%% fcn_INTERNAL_orWord
function textOut = fcn_INTERNAL_orWord(textIn, word)
% A fingerprint, or the word given when it is empty
textOut = textIn;
if isempty(textOut)
    textOut = word;
end
end % Ends fcn_INTERNAL_orWord
