function [journal, info] = fcn_CarMesh3D_recordJournal(folder, options)
% fcn_CarMesh3D_recordJournal
% Reads a vehicle folder's journal, meshHistory_<ID>.csv, and adds one
% line to it when given an action. The journal is a record for people and
% for debugging: who changed which file and when, with the fingerprint of
% what the file held before and after. No state is ever read from it (the
% files are the truth; rule G40 and constraint AC5 of the process design,
% Documents/Documentation_CarMesh3D_processStructure.md, sections 4.2 and
% 11.9). This is a layer-1 function ("the vehicle record"): it opens no
% window, reads no preference, and writes only inside the folder given.
%
% The file is the one fcn_CarMesh3D_meshHistory reads and writes, in the
% same format: one row per change (Time, Who, Action, Details), newest
% last, every value in quotes. A line added here is read by
% fcn_CarMesh3D_meshHistory, and a line added there is read here.
%
% Why this function writes the file itself and does not hand the write to
% fcn_CarMesh3D_meshHistory: given a folder that has no journal yet, that
% function looks for one in the vehicle's own folder in the library and
% adds its line THERE. A layer-1 writer must never write outside the
% folder it is given (a working copy or a demo copy must not change the
% library).
%
% CARRYING ANOTHER FOLDER'S JOURNAL (ruling RL62). Given CarryFrom=, every
% line of that folder's journal which folder's journal does not already
% hold (whole lines are compared, all four columns) is added at the end of
% folder's journal, in the other journal's order, as it stands (its time
% and who are kept). A line the other journal holds twice and this one once
% is added once. Nothing is written but folder's journal; when either
% journal cannot be read, nothing is written.
%
% FORMAT:
%
%       [journal, info] = fcn_CarMesh3D_recordJournal(folder, (Action=action), (File=fileName), ...
%           (Before=fingerprintBefore), (After=fingerprintAfter), (Who=name), (CarryFrom=otherFolder), (FigNum=figNum))
%
% INPUTS:
%
%      folder: a vehicle's folder: its own, a working copy or a demo copy.
%      The folder's name is the vehicle's ID. The folder must exist: a
%      missing or empty folder name is an error in every mode, fast mode
%      too (error CarMesh3D:noFolder). This function never makes the
%      vehicle's folder.
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Action: what was done, in a few words ('label edits saved', 'face
%      flips saved', 'reviewed: approved'). Given: one line is added to
%      the journal. '' (default): the journal is only read.
%
%      File: the file the action wrote, as a name inside the folder
%      ('labelEdits_<ID>.mat'). Default ''.
%
%      Before, After: the fingerprint of what that file held before the
%      write and after it ('' for "no file", written as (none)). Default
%      ''. File, Before and After make the line's Details:
%      "<File>: <Before> -> <After>".
%
%      Who: who did it. Default: the computer's user name. A caller in a
%      window must pass Who: today's windows write the initials set in
%      Shared GUI settings, not the Windows user name.
%
%      CarryFrom: another folder of the same vehicle (its name is the
%      same ID), whose journal's lines are carried into folder's (see
%      above). '' (default): none. Not to be given together with Action.
%      The folder must exist (error CarMesh3D:noFolder, in every mode); it
%      is only read.
%
%      FigNum: not used (no plot); -1 for fast mode (no checks of the
%      text options; the folders are checked in every mode).
%
% OUTPUTS:
%
%      journal: the journal's lines as a table of strings (Time, Who,
%      Action, Details), in the file's order, with the new line last if
%      one was added. No file: a table with no rows. A file that cannot
%      be read as a journal (it does not start with the header line
%      Time,Who,Action,Details, or MATLAB cannot read it as a table): a
%      table with no rows; and when a line was to be added, a warning,
%      and nothing is written (the file is left for a person to look
%      at).
%
%      info: a structure:
%           Readable: false when the file is there and cannot be read as
%               a journal
%           FlagWritten: true when this call added its line to the file.
%               False when no Action was given, when the file cannot be
%               read as a journal, and when the file could not be written
%               (it is open in another program, or locked). A failed
%               write is not an error: a warning is given
%               (CarMesh3D:journalNotWritten), the journal is returned as
%               the file holds it, without the line, and the caller reads
%               this flag. So a data file saved just before is never made
%               to look like a failed save by its journal line.
%               With CarryFrom, true when lines were added.
%      and, only when CarryFrom is given:
%           NumCarried: how many lines were added
%           CarriedLines: those lines, as a table like journal
%           SourceReadable: false when the other folder's journal is there
%               and cannot be read (no file there is a journal with no
%               line)
%
% DEPENDENCIES:
%
%      (none)
%
% EXAMPLES:
%
%       journal = fcn_CarMesh3D_recordJournal(demoFiles.Folder);
%
%       See the script: script_test_fcn_CarMesh3D_recordJournal.m
%       for a full test suite.
%
% This function was written on 2026_12_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_recordJournal
%   % * First write (drafted with Claude): layer 1 of the process design,
%   %   % the contract of its section 11.9
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_recordJournal
%   % * Added CarryFrom (drafted with Claude): carries another folder's
%   %   % journal lines into this one (ruling RL62)

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_recordJournal
%   % * fcn_CarMesh3D_meshHistory to read and write the file through this
%   %   % function, when the windows are switched over (plan step P5)

arguments
    folder
    options.Action = ''     % What was done; '' to only read
    options.File = ''       % The file the action wrote
    options.Before = ''     % Its fingerprint before the write
    options.After = ''      % Its fingerprint after the write
    options.Who = ''        % Who did it; '' for the computer's user name
    options.CarryFrom = ''  % A folder whose journal's lines are carried in
    options.FigNum = []     % Not used; -1 for fast mode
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
% The folder is checked in every mode, fast mode too: with a missing or
% empty folder name a write would land in MATLAB's current folder.
[folder, vehicleID] = fcn_INTERNAL_folderAndID(folder);

% The folder to carry from, checked in every mode too
flagCarry = ~((ischar(options.CarryFrom) || isstring(options.CarryFrom)) && all(strlength(string(options.CarryFrom)) == 0));
sourceFolder = '';
if flagCarry
    [sourceFolder, sourceID] = fcn_INTERNAL_folderAndID(options.CarryFrom);
    if ~strcmpi(sourceID, vehicleID)
        error('CarMesh3D:badInput', 'CarryFrom must be a folder of the same vehicle: its name is "%s", not "%s".', sourceID, vehicleID);
    end
    if strlength(string(options.Action)) > 0
        error('CarMesh3D:badInput', 'Action and CarryFrom cannot be given together: carry first, then add the line.');
    end
end

if 0==flag_max_speed
    if flag_check_inputs
        % Check the text options
        for name = {'Action', 'File', 'Before', 'After', 'Who'}
            value = options.(name{1});
            if ~(ischar(value) || (isstring(value) && isscalar(value)))
                error('CarMesh3D:badInput', '%s must be text.', name{1});
            end
        end
    end
end

%% Main code starts here

journalFile = fullfile(folder, sprintf('meshHistory_%s.csv', vehicleID));
columnNames = {'Time', 'Who', 'Action', 'Details'};

% Read the journal
flagWritten = false;
[journal, flagReadable] = fcn_INTERNAL_read(journalFile, columnNames);

% Carry the other folder's lines?
carriedLines = journal([], :);
flagSourceReadable = true;
if flagCarry
    [sourceJournal, flagSourceReadable] = fcn_INTERNAL_read(fullfile(sourceFolder, sprintf('meshHistory_%s.csv', vehicleID)), columnNames);
    if ~(flagReadable && flagSourceReadable)
        warning('CarMesh3D:journalUnreadable', 'A journal cannot be read as a table, so no line was carried from %s to %s.', sourceFolder, folder);
    else
        % (whole lines are compared; each line already held accounts for
        % one equal line of the other journal)
        heldKeys = journal.Time + char(31) + journal.Who + char(31) + journal.Action + char(31) + journal.Details;
        sourceKeys = sourceJournal.Time + char(31) + sourceJournal.Who + char(31) + sourceJournal.Action + char(31) + sourceJournal.Details;
        flagNew = true(height(sourceJournal), 1);
        for ith_line = 1:height(sourceJournal)
            place = find(heldKeys == sourceKeys(ith_line), 1);
            if ~isempty(place)
                flagNew(ith_line) = false;
                heldKeys(place) = [];
            end
        end
        if any(flagNew)
            try
                writetable([journal; sourceJournal(flagNew, :)], journalFile, 'QuoteStrings', 'all');
                carriedLines = sourceJournal(flagNew, :);
                journal = [journal; carriedLines];
                flagWritten = true;
            catch writeError
                warning('CarMesh3D:journalNotWritten', 'The journal %s could not be written, so no line was carried into it: %s', ...
                    journalFile, writeError.message);
            end
        end
    end
end

% Add one line?
if strlength(string(options.Action)) > 0
    if ~flagReadable
        % (writing would replace a file nobody could read: leave it)
        warning('CarMesh3D:journalUnreadable', 'The journal %s cannot be read as a table: no line was added.', journalFile);
    else
        who = char(options.Who);
        if isempty(who)
            who = fcn_INTERNAL_userName();
        end
        details = '';
        if ~isempty(char(options.File)) || ~isempty(char(options.Before)) || ~isempty(char(options.After))
            details = sprintf('%s: %s -> %s', char(options.File), fcn_INTERNAL_orNone(options.Before), fcn_INTERNAL_orNone(options.After));
        end
        newRow = table(string(char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss'))), fcn_INTERNAL_oneLine(who), ...
            fcn_INTERNAL_oneLine(options.Action), fcn_INTERNAL_oneLine(details), 'VariableNames', columnNames);
        % (the whole table is written again, every value in quotes: the
        % format fcn_CarMesh3D_meshHistory writes. A file that cannot be
        % written, open in another program or locked, is a warning and
        % not an error: see info.FlagWritten in the header)
        try
            writetable([journal; newRow], journalFile, 'QuoteStrings', 'all');
            journal = [journal; newRow];
            flagWritten = true;
        catch writeError
            warning('CarMesh3D:journalNotWritten', 'The journal %s could not be written, so its line "%s" was not added: %s', ...
                journalFile, char(newRow.Action), writeError.message);
        end
    end
end
info = struct('Readable', flagReadable, 'FlagWritten', flagWritten);
if flagCarry
    info.NumCarried = height(carriedLines);
    info.CarriedLines = carriedLines;
    info.SourceReadable = flagSourceReadable;
end

%% Any debugging?
% (nothing is plotted: FigNum is used only for fast mode)
if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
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

%% fcn_INTERNAL_folderAndID
function [folder, vehicleID] = fcn_INTERNAL_folderAndID(folder)
% The folder with no slash at its end, and the vehicle's ID, which is the
% folder's name. An error when the folder is not text, is empty, does not
% exist, or has no name (a drive's root): this function never makes the
% vehicle's folder, and never writes into MATLAB's current folder by
% mistake.
if ~(ischar(folder) || (isstring(folder) && isscalar(folder)))
    error('CarMesh3D:noFolder', 'folder must be the name of a vehicle''s folder (text).');
end
folder = regexprep(char(folder), '[\\/]+$', '');
[~, folderName, folderExtension] = fileparts(folder);
vehicleID = [folderName folderExtension];
if isempty(folder) || isempty(vehicleID) || ~isfolder(folder)
    error('CarMesh3D:noFolder', 'folder must be a vehicle''s folder that exists: "%s" is not one.', folder);
end
end % Ends fcn_INTERNAL_folderAndID

%% fcn_INTERNAL_read
function [journal, flagReadable] = fcn_INTERNAL_read(journalFile, columnNames)
% A journal file's lines, every column as text, as
% fcn_CarMesh3D_meshHistory reads it. No file: no line. A file that is not
% a journal: no line, and flagReadable false.
journal = table(strings(0,1), strings(0,1), strings(0,1), strings(0,1), 'VariableNames', columnNames);
flagReadable = true;
if ~isfile(journalFile)
    return;
end
try
    % (a journal starts with its header line. A file that starts with
    % anything else is not a journal: MATLAB's reader would still make
    % rows out of it, and a write would then replace the file with those
    % rows. An empty file is a journal with no line yet.)
    fileID = fopen(journalFile, 'r');
    firstLine = fgetl(fileID);
    fclose(fileID);
    if ischar(firstLine)
        firstLine(firstLine == char(65279)) = [];   % (a byte-order mark some editors add)
        if ~strcmp(strrep(strtrim(firstLine), '"', ''), strjoin(columnNames, ','))
            error('CarMesh3D:journalHeader', 'not a journal');   % (caught just below)
        end
    end
    importOptions = delimitedTextImportOptions('NumVariables', 4, 'VariableNames', columnNames, ...
        'VariableTypes', repmat({'string'}, 1, 4), 'DataLines', [2 Inf], 'Delimiter', ',');
    importOptions = setvaropts(importOptions, columnNames, 'QuoteRule', 'remove', 'FillValue', "");
    loaded = readtable(journalFile, importOptions);
    loaded.Details(ismissing(loaded.Details)) = "";
    journal = [journal; loaded];
catch
    flagReadable = false;
end
end % Ends fcn_INTERNAL_read

%% fcn_INTERNAL_userName
function name = fcn_INTERNAL_userName()
% The computer's user name (as fcn_CarMesh3D_meshHistory finds it)
name = getenv('USERNAME');
if isempty(name)
    name = getenv('USER');
end
if isempty(name)
    name = 'unknown';
end
end % Ends fcn_INTERNAL_userName

%% fcn_INTERNAL_orNone
function textOut = fcn_INTERNAL_orNone(textIn)
% A fingerprint, or the word (none) for an empty one (no file)
textOut = char(textIn);
if isempty(textOut)
    textOut = '(none)';
end
end % Ends fcn_INTERNAL_orNone

%% fcn_INTERNAL_oneLine
function textOut = fcn_INTERNAL_oneLine(textIn)
% Text made safe for one row of the file: a line break becomes a space,
% and a double quote becomes a single one (every value is written in
% double quotes)
textOut = string(regexprep(char(textIn), '[\r\n]+', ' '));
textOut = strrep(textOut, '"', '''');
end % Ends fcn_INTERNAL_oneLine
