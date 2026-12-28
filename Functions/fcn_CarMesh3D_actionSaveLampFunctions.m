function [state, info] = fcn_CarMesh3D_actionSaveLampFunctions(workingFolder, libraryFolder, lampTable, options)
% fcn_CarMesh3D_actionSaveLampFunctions
% The action "save the lamp functions" (rows TR09 and TR03 of the
% transitions table, Documents/Documentation_CarMesh3D_processStructure.md,
% section 6.9; rulings RL5, RL58, RL70 and RL75 of its section 11.9): the
% lamp-to-function matrix a person set is saved in the working copy. It is an
% action of layer 4: it checks first that it is allowed, writes only through
% fcn_CarMesh3D_lampFunctions with FlagSave (the writer the contract names)
% and fcn_CarMesh3D_recordJournal, and checks its row's promises at the end.
% It opens no window and asks the person nothing.
%
% WHAT IT WRITES: the lamp file, lampFunctions_<ID>.csv (its writer adds no
% journal line), then ONE journal line of the action's own.
%
% THE WRITER TAKES ONLY THE ROWS MARKED 'edited' from the matrix given; the
% others are the file's edited rows and the defaults. So a matrix that the
% writer would not keep as given (for one: a row the file marks 'edited',
% given back as 'yes') is refused, and nothing is written: a person's change
% is never dropped without a word.
%
% NOTHING CHANGED (the file is there and saving would leave the matrix as it
% is read now): row TR03: no file is written and no journal line.
%
% FORMAT:
%
%       [state, info] = fcn_CarMesh3D_actionSaveLampFunctions(workingFolder, libraryFolder, lampTable, (Who=name), (FlagDryRun=false), (FigNum=figNum))
%
% INPUTS:
%
%      workingFolder: the vehicle's working copy.
%
%      libraryFolder: the vehicle's folder in the library (only read).
%
%      lampTable: the matrix, a table as fcn_CarMesh3D_lampFunctions returns
%      it (Unit, one column per signal, Default, Source), with the rows a
%      person changed marked 'edited'.
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Who: who does it; handed to layer 1. Default: the computer's user
%      name.
%
%      FlagDryRun: true to ask only: nothing is written, and info.DryRun
%      says what would happen. Default false.
%
%      FigNum: if given (and not -1), the result is printed. Nothing is
%      plotted. -1 prints nothing (fast mode).
%
% OUTPUTS:
%
%      state: the state of the working copy after the action; before it,
%      when the action was refused or was a dry run.
%
%      info: as fcn_CarMesh3D_actionEnd completes it, and:
%           LibraryFolder, WorkingFolder: the two folders, canonical
%           Steps: what was done, in order, as sentences
%           Records: FingerprintBefore, FingerprintAfter (of the lamp file),
%               RowsNotAsGiven (unit names, when refused for that) and
%               FlagJournalWritten (this action's own line)
%           DryRun: for a dry run: FlagAllowed, Reason and Steps
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_actionBegin, fcn_CarMesh3D_actionEnd,
%      fcn_CarMesh3D_lampFunctions, fcn_CarMesh3D_meshWithLabelEdits,
%      fcn_CarMesh3D_recordFolderFingerprint, fcn_CarMesh3D_recordJournal
%
% EXAMPLES:
%
%       [state, info] = fcn_CarMesh3D_actionSaveLampFunctions(workingFolder, libraryFolder, lampTable, Who='SBB');
%
%       See the script: script_test_fcn_CarMesh3D_actionSaveLampFunctions.m
%       for a full test suite.
%
% This function was written on 2026_12_28 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_actionSaveLampFunctions
%   % * First write (drafted with Claude): layer 4 of the process design,
%   %   % rows TR09 and TR03 (ruling RL75)

% TO-DO:
%
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_actionSaveLampFunctions
%   % * A row the file marks 'edited' cannot be set back to the default: the
%   %   % writer (fcn_CarMesh3D_lampFunctions) has no way to do it yet

arguments
    workingFolder
    libraryFolder
    lampTable
    options.Who = ''             % Who does it; '' for the computer's user name
    options.FlagDryRun = false   % True: ask only, write nothing
    options.FigNum = []          % Prints the result if given; -1 for fast mode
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
% The two folders and Who are checked in every mode: this action writes.
for name = {workingFolder, libraryFolder}
    if ~((ischar(name{1}) && isrow(name{1})) || (isstring(name{1}) && isscalar(name{1}))) || strlength(string(name{1})) == 0
        error('CarMesh3D:badInput', 'workingFolder and libraryFolder must each be the name of a folder (text).');
    end
end
who = options.Who;
if ~((ischar(who) && (isrow(who) || isempty(who))) || (isstring(who) && isscalar(who) && ~ismissing(who)))
    error('CarMesh3D:badInput', 'Who must be one row of text (or a string scalar, or empty).');
end
who = char(who);
if 0==flag_max_speed
    if flag_check_inputs
        if ~(isscalar(options.FlagDryRun) && (islogical(options.FlagDryRun) || isnumeric(options.FlagDryRun)))
            error('CarMesh3D:badInput', 'FlagDryRun must be true or false.');
        end
    end
end
flagDryRun = isscalar(options.FlagDryRun) && logical(options.FlagDryRun);

% Does the user want the result printed? (nothing is plotted)
flag_do_plots = 0;
if 0==flag_max_speed && ~isempty(options.FigNum)
    flag_do_plots = 1;
end

%% Main code starts here

% EDIT HERE: this action's key in the transitions table, and the words of
% its own journal line
actionKey = 'saveLampFunctions';
journalAction = 'save lamp functions';
% End of EDIT HERE

% BEGIN: the facts, the state, and whether it is allowed (on the working copy)
context = fcn_CarMesh3D_actionBegin(char(workingFolder), actionKey, LibraryFolder=char(libraryFolder), FigNum=-1);
folder = context.Folder;
info = struct();
info.FlagDryRun = flagDryRun;
info.LibraryFolder = context.LibraryFolder;
info.WorkingFolder = folder;
info.Steps = cell(1, 0);
info.Records = struct('FingerprintBefore', '', 'FingerprintAfter', '', 'RowsNotAsGiven', {cell(1, 0)}, 'FlagJournalWritten', false);
info.DryRun = [];
info.Refused = '';
info.FilesWritten = cell(1, 0);
info.FolderAfter = folder;
info.JournalFolder = folder;
info.JournalAction = journalAction;

if flagDryRun
    info.DryRun = struct('FlagAllowed', context.FlagAllowed, 'Reason', context.Reason, 'Steps', {cell(1, 0)});
    if context.FlagAllowed
        info.DryRun.Steps = {sprintf('save the lamp functions in %s, if they differ from the saved ones', folder), ...
            'add one journal line, when the file was written'};
    end
elseif context.FlagAllowed
    info.RowID = 'TR03';   % (until a file is written: nothing may change)
    lampName = sprintf('lampFunctions_%s.csv', context.Before.Folder.ID);
    lampFile = fullfile(folder, lampName);
    if ~(istable(lampTable) && height(lampTable) > 0 && all(ismember({'Unit', 'Default', 'Source'}, lampTable.Properties.VariableNames)))
        info.Refused = ['Stopped before anything was written: the lamp functions must be a table with rows and the columns ' ...
            'Unit, Default and Source, as fcn_CarMesh3D_lampFunctions returns it.'];
    end

    % What a save would write, against what is read now (nothing written)
    if isempty(info.Refused)
        try
            vehicleMesh = fcn_CarMesh3D_meshWithLabelEdits(folder, FigNum=-1);
            toWrite = fcn_CarMesh3D_lampFunctions(folder, Mesh=vehicleMesh, Table=lampTable, FigNum=-1);
            readNow = fcn_CarMesh3D_lampFunctions(folder, Mesh=vehicleMesh, FigNum=-1);
            info.Records.RowsNotAsGiven = fcn_INTERNAL_notAsGiven(lampTable, toWrite);
        catch lampError
            info.Refused = sprintf('Stopped before anything was written: the lamp functions could not be worked out: %s', lampError.message);
        end
    end
    if isempty(info.Refused) && ~isempty(info.Records.RowsNotAsGiven)
        info.Refused = sprintf(['Stopped before anything was written: these lamps would not be saved as given: %s. ' ...
            '(Only rows marked ''edited'' are taken; a row already edited in the file cannot be set back to the default here.)'], ...
            strjoin(info.Records.RowsNotAsGiven, ', '));
    end

    if isempty(info.Refused)
        if isfile(lampFile) && isequal(toWrite, readNow)
            info.Steps{end+1} = 'the saved lamp functions are these already: nothing changed, nothing written';
        else
            info.Records.FingerprintBefore = fcn_INTERNAL_lampPrint(folder, lampName);
            % WRITE, through the writer the contract names
            try
                fcn_CarMesh3D_lampFunctions(folder, Mesh=vehicleMesh, Table=lampTable, FlagSave=true, FigNum=-1);
            catch writeError
                info.Refused = sprintf('The lamp functions could not be saved: %s', writeError.message);
            end
            if isempty(info.Refused)
                info.RowID = 'TR09';
                info.Steps{end+1} = 'saved the lamp functions';
                info.FilesWritten{end+1} = lampFile;
                info.Records.FingerprintAfter = fcn_INTERNAL_lampPrint(folder, lampName);

                % This action's one journal line
                [~, journalInfo] = fcn_CarMesh3D_recordJournal(folder, Action=journalAction, File=lampName, ...
                    Before=info.Records.FingerprintBefore, After=info.Records.FingerprintAfter, Who=who, FigNum=-1);
                info.Records.FlagJournalWritten = logical(journalInfo.FlagWritten);
                if journalInfo.FlagWritten
                    info.Steps{end+1} = 'added this action''s journal line';
                end
            end
        end
    end
end

% END: the state after, and the row's promises
[state, info] = fcn_CarMesh3D_actionEnd(context, info, FigNum=-1);

%% Any debugging?
% (nothing is drawn: the result, as text)
if flag_do_plots
    fprintf(1, 'Save lamp functions in %s: done %d, dry run %d, row %s. %s\n', folder, info.FlagDone, info.FlagDryRun, info.RowID, info.Refused);
    for ith_line = 1:numel(info.Broken)
        fprintf(1, '  BROKEN: %s\n', info.Broken{ith_line});
    end
end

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

%% fcn_INTERNAL_notAsGiven
function names = fcn_INTERNAL_notAsGiven(given, toWrite)
% The units of the matrix given that would not be saved as given: a unit
% the vehicle does not have, a signal that is not one, another value, or
% another Default word
names = cell(1, 0);
givenUnits = cellstr(given.Unit);
writeUnits = cellstr(toWrite.Unit);
signalNames = setdiff(given.Properties.VariableNames, {'Unit', 'Kind', 'Position', 'Default', 'Source'}, 'stable');
givenWords = cellstr(given.Default);
writeWordsOfRows = cellstr(toWrite.Default);
for ith_row = 1:height(given)
    place = find(strcmp(writeUnits, givenUnits{ith_row}), 1);
    flagSame = ~isempty(place) && strcmpi(strtrim(givenWords{ith_row}), writeWordsOfRows{place});
    for ith_signal = 1:numel(signalNames)
        flagSame = flagSame && ismember(signalNames{ith_signal}, toWrite.Properties.VariableNames) ...
            && isequal(double(given.(signalNames{ith_signal})(ith_row)), double(toWrite.(signalNames{ith_signal})(place)));
    end
    if ~flagSame
        names{end+1} = givenUnits{ith_row}; %#ok<AGROW>
    end
end
end % Ends fcn_INTERNAL_notAsGiven

%% fcn_INTERNAL_lampPrint
function fingerprint = fcn_INTERNAL_lampPrint(folder, lampName)
% The lamp file's fingerprint as layer 1 gives it (by its bytes, as
% fcn_CarMesh3D_actionEnd takes it); '' when the folder has no such file
[~, folderInfo] = fcn_CarMesh3D_recordFolderFingerprint(folder, FigNum=-1);
fingerprint = '';
place = find(strcmp(folderInfo.Files, lower(lampName)), 1);
if ~isempty(place)
    fingerprint = folderInfo.FileFingerprints{place};
end
end % Ends fcn_INTERNAL_lampPrint
