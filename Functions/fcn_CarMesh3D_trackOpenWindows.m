function result = fcn_CarMesh3D_trackOpenWindows(action, options)
% fcn_CarMesh3D_trackOpenWindows
% Keeps a small text file for each CarMesh3D window that is open on the
% screen, so that anyone (Claude's own MATLAB, a script, a person in File
% Explorer) can tell whether CarMesh3D windows are open, without asking
% (Sean, 2026-12-10 15:04; D006, Q134 A). A window's file is written when
% it opens and removed when it closes (any close: its X button, close all
% force, delete). A file whose MATLAB is no longer running was left by a
% crash: the main window reports it on its next start and removes it.
%
% The files are in <CarMesh3D>\Working\openWindows\ (git-ignored), named
% <window>_<MATLAB process ID>_<time opened>.txt, and read as plain text:
%
%       Window: fcn_CarMesh3D_main
%       Vehicle: 2009 Honda Fit Sport
%       MATLAB process ID: 12345
%       MATLAB started: 2026-12-10 15:58:02
%       Opened: 2026-12-10 16:05:11
%
% To check by hand: the process ID and start time against PowerShell's
% Get-Process MATLAB | Select-Object Id, StartTime, CPU
%
% FORMAT:
%
%       result = fcn_CarMesh3D_trackOpenWindows(action, (Window=name),...
%           (Vehicle=text), (File=file), (Folder=folder), (FigNum=figNum))
%
% INPUTS:
%
%      action: what to do:
%           'open': write a window's file; result is the file's full path
%           'update': rewrite a window's file (File=) with a new Vehicle=
%           'close': remove a window's file (File=); result is true if it
%               was there
%           'list': result is a structure array, one per file: File,
%               Window, Vehicle, ProcessID, ProcessStarted, Opened,
%               FlagAlive (its MATLAB is still running), FlagThisMATLAB
%           'clearCrashed': remove the files whose MATLAB is no longer
%               running; result is what 'list' gave for them
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Window: the window's function name ('open'). Default ''.
%
%      Vehicle: the vehicle's name ('open', 'update'). Default ''.
%
%      File: a window's file, as 'open' returned it ('update', 'close').
%      Default ''.
%
%      Folder: the folder of the files. Default: Working\openWindows
%      beside the folder this function is in (tests give a temporary one).
%
%      FigNum: not used (nothing is plotted). If set to -1, input checking
%      is skipped (fast mode). Default [].
%
% OUTPUTS:
%
%      result: as given for each action above.
%
% DEPENDENCIES:
%
%      (none; Windows' .NET, which MATLAB reaches on Windows, tells whether
%      a process is running. Elsewhere every file counts as alive, so none
%      is removed by mistake.)
%
% EXAMPLES:
%
%       flagFile = fcn_CarMesh3D_trackOpenWindows('open', Window='fcn_CarMesh3D_main', Vehicle='2009 Honda Fit Sport');
%       openNow = fcn_CarMesh3D_trackOpenWindows('list');
%       fcn_CarMesh3D_trackOpenWindows('close', File=flagFile);
%
%       See the script: script_test_fcn_CarMesh3D_trackOpenWindows.m for a
%       full test suite.
%
% This function was written on 2026_12_10 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_10 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_CarMesh3D_trackOpenWindows
%   % * First write (W018, D006, Q134 A): a file per open window, so
%   %   % Claude can tell whether Sean's CarMesh3D windows are open, and a
%   %   % crash is seen on the next start

% TO-DO:
%
% (none)

arguments
    action
    options.Window = ''         % The window's function name ('open')
    options.Vehicle = ''        % The vehicle's name ('open', 'update')
    options.File = ''           % A window's file ('update', 'close')
    options.Folder = ''         % The files' folder; '' for Working\openWindows
    options.FigNum = []         % Not used; -1 for fast mode
end

%% Debugging and Input checks
flag_max_speed = 0;
if isequal(options.FigNum,-1)
    flag_check_inputs = 0;
    flag_max_speed = 1;
else
    flag_check_inputs = 1;
    MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS = getenv("MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS");
    if ~isempty(MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS)
        flag_check_inputs = str2double(MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS);
    end
end

actionNames = {'open', 'update', 'close', 'list', 'clearCrashed'};
if 0==flag_max_speed && flag_check_inputs
    if ~(ischar(action) || (isstring(action) && isscalar(action))) || ~any(strcmp(char(action), actionNames))
        error('CarMesh3D:badInput', 'action must be one of: %s.', strjoin(actionNames, ', '));
    end
    if any(strcmp(char(action), {'update', 'close'})) && isempty(char(options.File))
        error('CarMesh3D:badInput', 'The action ''%s'' needs File=, the file ''open'' returned.', char(action));
    end
    if strcmp(char(action), 'open') && isempty(char(options.Window))
        error('CarMesh3D:badInput', 'The action ''open'' needs Window=, the window''s function name.');
    end
end

%% Main code
action = char(action);
folder = char(options.Folder);
if isempty(folder)
    folder = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'Working', 'openWindows');
end

switch action
    case 'open'
        if ~isfolder(folder)
            mkdir(folder);
        end
        [processID, processStarted] = fcn_INTERNAL_thisMATLAB();
        openedAt = datetime('now');
        windowName = regexprep(char(options.Window), '[^A-Za-z0-9]', '');
        % (the time to the millisecond, so two windows of one kind opened
        % in one MATLAB get two files)
        result = fullfile(folder, sprintf('%s_%d_%s.txt', windowName, processID, char(datetime(openedAt, 'Format', 'yyyyMMdd_HHmmssSSS'))));
        fcn_INTERNAL_write(result, struct('Window', char(options.Window), 'Vehicle', char(options.Vehicle), ...
            'ProcessID', processID, 'ProcessStarted', processStarted, 'Opened', char(datetime(openedAt, 'Format', 'yyyy-MM-dd HH:mm:ss'))));

    case 'update'
        result = false;
        fileName = char(options.File);
        if isfile(fileName)
            entry = fcn_INTERNAL_read(fileName);
            entry.Vehicle = char(options.Vehicle);
            fcn_INTERNAL_write(fileName, entry);
            result = true;
        end

    case 'close'
        result = false;
        fileName = char(options.File);
        if isfile(fileName)
            delete(fileName);
            result = true;
        end

    case {'list', 'clearCrashed'}
        result = struct('File', {}, 'Window', {}, 'Vehicle', {}, 'ProcessID', {}, 'ProcessStarted', {}, ...
            'Opened', {}, 'FlagAlive', {}, 'FlagThisMATLAB', {});
        files = dir(fullfile(folder, '*.txt'));
        [thisID, thisStarted] = fcn_INTERNAL_thisMATLAB();
        for ith_file = 1:numel(files)
            fileName = fullfile(files(ith_file).folder, files(ith_file).name);
            entry = fcn_INTERNAL_read(fileName);
            % (this MATLAB: its ID, and its start time where both are known;
            % the same ID with another start time was an earlier MATLAB)
            flagThisMATLAB = isequal(entry.ProcessID, thisID) && ...
                (isempty(entry.ProcessStarted) || isempty(thisStarted) || strcmp(entry.ProcessStarted, thisStarted));
            result(end+1) = struct('File', fileName, 'Window', entry.Window, 'Vehicle', entry.Vehicle, ...
                'ProcessID', entry.ProcessID, 'ProcessStarted', entry.ProcessStarted, 'Opened', entry.Opened, ...
                'FlagAlive', flagThisMATLAB || fcn_INTERNAL_isRunning(entry.ProcessID, entry.ProcessStarted), ...
                'FlagThisMATLAB', flagThisMATLAB); %#ok<AGROW>
        end
        if strcmp(action, 'clearCrashed')
            result = result(~[result.FlagAlive]);
            for ith_file = 1:numel(result)
                if isfile(result(ith_file).File)
                    delete(result(ith_file).File);
                end
            end
        end
end

end % Ends main function

%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_thisMATLAB
function [processID, processStarted] = fcn_INTERNAL_thisMATLAB()
% This MATLAB's process ID, and when it started (to tell it from a later
% process that happens to get the same ID)
processStarted = '';
try
    processID = double(feature('getpid'));
catch
    processID = NaN;
end
if ispc && NET.isNETSupported
    try
        process = System.Diagnostics.Process.GetCurrentProcess();
        if isnan(processID)
            processID = double(process.Id);
        end
        processStarted = char(process.StartTime.ToString('yyyy-MM-dd HH:mm:ss'));
    catch
    end
end
end % Ends fcn_INTERNAL_thisMATLAB

%% fcn_INTERNAL_isRunning
function flagRunning = fcn_INTERNAL_isRunning(processID, processStarted)
% Whether that MATLAB is still running: its process ID is in use, by a
% process that started when the file says. Where this cannot be told (not
% Windows), true: a file is never removed on a guess.
flagRunning = true;
if ~(ispc && NET.isNETSupported) || isnan(processID)
    return;
end
try
    process = System.Diagnostics.Process.GetProcessById(int32(processID));
    startedNow = char(process.StartTime.ToString('yyyy-MM-dd HH:mm:ss'));
    flagRunning = isempty(processStarted) || strcmp(startedNow, processStarted);
catch
    flagRunning = false;   % (no process with that ID)
end
end % Ends fcn_INTERNAL_isRunning

%% fcn_INTERNAL_write
function fcn_INTERNAL_write(fileName, entry)
% One window's file, as plain lines a person can read
fileID = fopen(fileName, 'w');
if fileID < 0
    warning('CarMesh3D:openWindowFile', 'Could not write %s', fileName);
    return;
end
fprintf(fileID, 'Window: %s\nVehicle: %s\nMATLAB process ID: %d\nMATLAB started: %s\nOpened: %s\n', ...
    entry.Window, entry.Vehicle, entry.ProcessID, entry.ProcessStarted, entry.Opened);
fclose(fileID);
end % Ends fcn_INTERNAL_write

%% fcn_INTERNAL_read
function entry = fcn_INTERNAL_read(fileName)
% One window's file read back (fields left empty if a line is missing)
entry = struct('Window', '', 'Vehicle', '', 'ProcessID', NaN, 'ProcessStarted', '', 'Opened', '');
try
    lines = splitlines(fileread(fileName));
catch
    return;
end
keys = {'Window: ', 'Window'; 'Vehicle: ', 'Vehicle'; 'MATLAB process ID: ', 'ProcessID'; ...
    'MATLAB started: ', 'ProcessStarted'; 'Opened: ', 'Opened'};
for ith_line = 1:numel(lines)
    for ith_key = 1:size(keys, 1)
        if startsWith(lines{ith_line}, keys{ith_key, 1})
            entry.(keys{ith_key, 2}) = strtrim(lines{ith_line}(numel(keys{ith_key, 1})+1:end));
        end
    end
end
entry.ProcessID = str2double(entry.ProcessID);
end % Ends fcn_INTERNAL_read
