function [scriptFacts, info] = fcn_CarMesh3D_recordScript(folder, options)
% fcn_CarMesh3D_recordScript
% Reads a vehicle's build script, script_CarMesh3D_vehicle_<ID>.m, and
% returns FACTS about it, and none of its text: whether its code replays
% the saved face flips, whether it builds the vehicle from a body style
% (an exemplar, refit) in place of a model of its own, and the
% fingerprint of the script. So the code that gathers a folder's state
% can know these without holding the script (ruling RL11 of the process
% design: one reader per file, in layer 1).
%
% This is a layer-1 function ("the vehicle record") of the process design
% (Documents/Documentation_CarMesh3D_processStructure.md, sections 4.2 and
% 11.9): it opens no window, reads no preference, writes no file, looks
% only inside the folder given, and uses no file time. The script is READ
% as text. It is never run.
%
% HOW EACH FACT IS TOLD. Both are read from the script's CODE only: the
% text is first cut down to its code, with every comment taken out (from a
% percent sign to the end of the line, the rest of a line after
% continuation dots, and the lines between %{ and %}) and with the inside
% of every quoted text blanked. So a comment that mentions a function, and
% a function's file name inside quotes (each script lists
% 'fcn_CarMesh3D_applyFaceFlips.m' among the files its stage-1 cache
% watches), do not count.
%
%   FlagReplaysFlips: true when the code CALLS the function that replays
%   saved flips, fcn_CarMesh3D_applyFaceFlips: its name, not after a
%   letter, a digit, a dot or an @, followed by an opening bracket.
%       WHERE THIS RULE COMES FROM: no code decides this today. The main
%       window (fcn_CarMesh3D_main) does not look at the script for it and
%       gives no warning (searched 2026-12-27: it holds neither
%       "applyFaceFlips" nor "replay"). The rule is the design file's own
%       (finding F5, difference DF11, off-nominal finding ON10): an older
%       copy of the script template has "no fcn_CarMesh3D_applyFaceFlips".
%       WHAT IT DOES NOT SAY: that the call is reached when the script
%       runs. In today's template the call sits in the branch for a
%       vehicle with a model of its own: a script built from a body style
%       holds the call and never runs it. So flips are replayed by a build
%       only when FlagReplaysFlips is true AND FlagFromBodyStyle is known
%       and false. The caller combines the two.
%       WHAT THIS CANNOT SEE (the script is read, not run):
%         - a call that is written and never reached: inside a branch
%           that never runs (if false, or the body-style branch above),
%           or inside a local function that nothing calls. It counts.
%         - a call that is made and not written as a call: through a
%           handle (@fcn_CarMesh3D_applyFaceFlips, then the handle
%           called), through feval or eval with the name as text, or
%           from inside another function the script calls. It does NOT
%           count.
%         - a statement that is only a name, spaces and a quote (x '),
%           which is read as a command with a text: a call after it on
%           the same line is not seen.
%       A quote after a name and spaces elsewhere (a = b '; then a call
%       on the same line) IS read as the transpose it is, and the call
%       counts.
%
%   FlagFromBodyStyle: the script's own rule, read without running it.
%   Every script of today decides this itself, in one line of its code:
%       flagFromBodyStyle = isempty(modelFile);
%   and sets modelFile once, among its settings. No function outside the
%   scripts decides it (searched 2026-12-27: the name flagFromBodyStyle is
%   in no file of Functions). So this function looks for exactly that:
%   one such line, and one line that sets modelFile, both starting in the
%   first column (so not inside an if or a loop), and it reads what
%   modelFile is set to when that is plain enough to read without running
%   anything:
%       ''  or  []                           empty: from a body style
%       'some text'  or  "any text"          not empty: its own model
%       fullfile('a', 'b', ...) of quoted    not empty: its own model
%           texts, at least one not empty
%   In EVERY other case (no such line, two of them, an indented one, a
%   value worked out some other way, modelFile or the flag set as one of
%   several outputs, [modelFile, x] = ..., or in part, modelFile(1) = ...)
%   FlagFromBodyStyleKnown is false and
%   FlagFromBodyStyle is false: no rule is invented, and info.BodyStyleNote
%   says which case it was. A script whose code never names
%   flagFromBodyStyle is "not known", not "its own model".
%
% WHAT IS RETURNED OF THE SCRIPT: three true/false values, a count, the
% fingerprint, the file's name and fixed sentences written in this
% function. No line, word or value of the script is in any output.
%
% FORMAT:
%
%       [scriptFacts, info] = fcn_CarMesh3D_recordScript(folder, (FigNum=figNum))
%
% INPUTS:
%
%      folder: a vehicle's folder: its own, a working copy or a demo copy.
%      The folder's name is the vehicle's ID. The folder must exist: a
%      missing or empty folder name is an error in every mode, fast mode
%      too (error CarMesh3D:noFolder).
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      FigNum: not used (no plot); -1 for fast mode (the folder is
%      checked in every mode, so fast mode skips nothing here).
%
% OUTPUTS:
%
%      scriptFacts: a structure:
%           FlagReplaysFlips: true when the script's code calls
%               fcn_CarMesh3D_applyFaceFlips (see above). False when the
%               script is missing or cannot be read.
%           FlagReplaysFlipsKnown: true when the script was read (the
%               same as info.Readable).
%           FlagFromBodyStyle: true when the script builds from a body
%               style. False when that is not known.
%           FlagFromBodyStyleKnown: true when the script's own rule could
%               be read (see above).
%           Fingerprint: the script's fingerprint, the one
%               fcn_CarMesh3D_recordFingerprints gives in its field
%               Script (of the text, line endings ignored); '' when the
%               script is missing. For a script that is there and could
%               not be read here, it is whatever that function gives (it
%               has its own way of reading), or '' when that function
%               stops: do not use it then.
%
%      info: a structure:
%           Folder: the folder, as a full path
%           ID: the vehicle's ID (the folder's name)
%           File: the script's full name (whether or not it is there)
%           Exists: true when the script is there
%           Readable: true when it opens and every byte of it was read
%           NumFlipCalls: how many calls of fcn_CarMesh3D_applyFaceFlips
%               the code holds (0 when not read)
%           BodyStyleNote: one fixed sentence saying how
%               FlagFromBodyStyle was told, or why it is not known
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_recordFingerprints
%
% EXAMPLES:
%
%       [scriptFacts, info] = fcn_CarMesh3D_recordScript(demoFiles.Folder);
%
%       See the script: script_test_fcn_CarMesh3D_recordScript.m
%       for a full test suite.
%
% This function was written on 2026_12_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_recordScript
%   % * First write (drafted with Claude): layer 1 of the process design;
%   %   % ruling RL11 of its section 11.9 (the two facts about the script
%   %   % that fcn_CarMesh3D_processGather could not gather)
%   % * After review (drafted with Claude): a quote after a name and
%   %   % spaces is read as a transpose where MATLAB reads one, so a call
%   %   % after it on the same line counts; the body-style rule is "not
%   %   % known" when the setting or the flag is set as one of several
%   %   % outputs or in part; the header says what a reading cannot see

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_recordScript
%   % * The rule for FlagFromBodyStyle is the scripts' own line, read as
%   %   % text: the lead to confirm it, or to rule that it stays "not
%   %   % known" (design file, section 11.9, ruling RL11)

arguments
    folder
    options.FigNum = []     % Not used; -1 for fast mode
end

%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if the FigNum option is given
% a value of -1, which is not a valid figure number.
% (In this function the one check there is, the folder, holds in every
% mode, so flag_max_speed and flag_check_inputs are set as in every IVSG
% function and then gate nothing: hence the note to the Code Analyzer on
% the next line.)
%#ok<*NASGU>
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
% The folder is checked in every mode, fast mode too, as in every
% function of this layer: a missing or empty folder name is an error.
[folder, vehicleID] = fcn_INTERNAL_folderAndID(folder);

%% Main code starts here

% EDIT HERE: the script's file name (%s is the vehicle's ID), the function
% whose call replays the saved flips, and the two names of the script's
% own body-style rule (the flag it sets, and the setting it tests)
scriptNamePattern = 'script_CarMesh3D_vehicle_%s.m';
replayFunction = 'fcn_CarMesh3D_applyFaceFlips';
bodyStyleFlagName = 'flagFromBodyStyle';
modelSettingName = 'modelFile';
% End of EDIT HERE

scriptFile = fullfile(folder, sprintf(scriptNamePattern, vehicleID));

scriptFacts = struct('FlagReplaysFlips', false, 'FlagReplaysFlipsKnown', false, ...
    'FlagFromBodyStyle', false, 'FlagFromBodyStyleKnown', false, 'Fingerprint', '');
info = struct('Folder', fcn_INTERNAL_fullPath(folder), 'ID', vehicleID, 'File', scriptFile, ...
    'Exists', isfile(scriptFile), 'Readable', false, 'NumFlipCalls', 0, ...
    'BodyStyleNote', 'Not known: there is no script.');

if info.Exists
    % The fingerprint is layer 1's own, so that it is the same value
    % everywhere (it reads the file itself; a file that cannot be opened
    % stops it, and then there is no fingerprint)
    try
        fingerprints = fcn_CarMesh3D_recordFingerprints(folder, FigNum=-1);
        scriptFacts.Fingerprint = fingerprints.Script;
    catch
        scriptFacts.Fingerprint = '';
    end

    [scriptText, flagRead] = fcn_INTERNAL_readText(scriptFile);
    info.Readable = flagRead;
    if ~flagRead
        info.BodyStyleNote = 'Not known: the script could not be read.';
    else
        % The code alone: comments out, the inside of quoted texts blanked
        [codeLines, flagIndented] = fcn_INTERNAL_codeOnly(scriptText);
        scriptText = '';   %#ok<NASGU> % (the text itself goes no further than this)

        % Does the code call the function that replays the flips?
        callPattern = ['(?<![A-Za-z0-9_.@])' replayFunction '\s*\('];
        numCalls = 0;
        for ith_line = 1:numel(codeLines)
            numCalls = numCalls + numel(regexp(codeLines{ith_line}, callPattern, 'start'));
        end
        info.NumFlipCalls = numCalls;
        scriptFacts.FlagReplaysFlips = numCalls > 0;
        scriptFacts.FlagReplaysFlipsKnown = true;

        % Is it built from a body style? (the script's own rule)
        [scriptFacts.FlagFromBodyStyle, scriptFacts.FlagFromBodyStyleKnown, info.BodyStyleNote] = ...
            fcn_INTERNAL_bodyStyleRule(codeLines, flagIndented, bodyStyleFlagName, modelSettingName);
    end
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
% exist, or has no name (a drive's root).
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

%% fcn_INTERNAL_fullPath
function fullPath = fcn_INTERNAL_fullPath(folder)
% The folder as a full path (a folder given by a name relative to
% MATLAB's current folder is turned into its whole name). When MATLAB
% cannot say, the folder as it was given.
fullPath = folder;
[flagFound, attributes] = fileattrib(folder);
if flagFound && isstruct(attributes) && isfield(attributes, 'Name') && ~isempty(attributes(1).Name)
    fullPath = regexprep(char(attributes(1).Name), '[\\/]+$', '');
end
end % Ends fcn_INTERNAL_fullPath

%% fcn_INTERNAL_readText
function [scriptText, flagRead] = fcn_INTERNAL_readText(fileName)
% The file's text, and true when the file opened and EVERY byte of it was
% read (the number of bytes read is compared with the file's length, so a
% file that opens but gives up part-way, such as one locked by another
% program, is "not read").
scriptText = '';
flagRead = false;
fileID = fopen(fileName, 'r');
if fileID < 0
    return;
end
closeFile = onCleanup(@() fclose(fileID));
try
    if fseek(fileID, 0, 'eof') ~= 0
        return;
    end
    numBytes = ftell(fileID);
    frewind(fileID);
    bytes = fread(fileID, Inf, '*uint8');
    if numBytes < 0 || numel(bytes) ~= numBytes
        return;
    end
    scriptText = native2unicode(bytes(:)', 'UTF-8');
    flagRead = true;
catch
    scriptText = '';
    flagRead = false;
end
end % Ends fcn_INTERNAL_readText

%% fcn_INTERNAL_codeOnly
function [codeLines, flagIndented] = fcn_INTERNAL_codeOnly(scriptText)
% The script's code, statement line by statement line, with:
%   - every comment taken out: from a percent sign (outside a quoted text)
%     to the end of the line; the lines between %{ and %}; and what
%     follows continuation dots (...) on a line;
%   - a line that ends in continuation dots joined with the next one;
%   - the INSIDE of every quoted text ('...' or "...") replaced by the
%     letter x, the quotes kept: so 'model' becomes 'xxxxx', an empty text
%     stays '', and no name inside a quoted text can be taken for code.
% flagIndented says, for each line returned, whether it started with a
% space or a tab in the file.
% IS A SINGLE QUOTE THE START OF A TEXT, OR MATLAB'S TRANSPOSE?
%   - Straight after a letter, a digit, an underscore, a closing bracket,
%     a dot or another quote: a transpose.
%   - After a name or a closing bracket AND SPACES (a "spaced
%     transpose", such as  a = b ';): a transpose too, EXCEPT where
%     MATLAB itself reads a text there:
%       inside square brackets or braces, where a space starts a new
%       entry of the list ([a 'text'], {a 'text'}); inside round
%       brackets within them it is a transpose again;
%       after the first word of a statement, which is a command with
%       its words (disp 'text', case 'text', hold on).
%   - Anywhere else (after =, a comma, an opening bracket, an operator,
%     at the start of a line): the start of a text.
% The brackets left open are carried from line to line, so a list that
% goes over several lines is read as one list.
rawLines = regexp(scriptText, '\r\n|\n|\r', 'split');
codeLines = cell(1, numel(rawLines));
flagIndented = false(1, numel(rawLines));
numLines = 0;
blockDepth = 0;          % (how deep inside %{ ... %} the line is)
flagJoin = false;        % (the line before ended in continuation dots)
openBrackets = '';       % (the brackets left open so far, innermost last)
for ith_line = 1:numel(rawLines)
    rawLine = rawLines{ith_line};
    trimmedLine = strtrim(rawLine);
    % (a block comment starts and ends with a line that holds only its mark)
    if strcmp(trimmedLine, '%{')
        blockDepth = blockDepth + 1;
        continue;
    end
    if strcmp(trimmedLine, '%}') && blockDepth > 0
        blockDepth = blockDepth - 1;
        continue;
    end
    if blockDepth > 0
        continue;
    end

    % Walk along the line, one character at a time
    codeLine = rawLine;
    numCharacters = numel(rawLine);
    quoteOpen = '';      % ('' outside a quoted text; else the quote that opened it)
    cutAt = numCharacters + 1;
    flagContinues = false;
    % (where the statement being read starts on this line; 0 when it
    % started on a line before, so that its first word is not on this one)
    statementStart = 1;
    if flagJoin
        statementStart = 0;
    end
    ith_character = 1;
    while ith_character <= numCharacters
        character = rawLine(ith_character);
        if ~isempty(quoteOpen)
            if character == quoteOpen
                if ith_character < numCharacters && rawLine(ith_character + 1) == quoteOpen
                    % (a doubled quote inside a text is one quote of the text)
                    codeLine(ith_character:ith_character + 1) = 'xx';
                    ith_character = ith_character + 2;
                    continue;
                end
                quoteOpen = '';
            else
                codeLine(ith_character) = 'x';
            end
        elseif character == '%'
            cutAt = ith_character;
            break;
        elseif character == '.' && ith_character + 2 <= numCharacters && strcmp(rawLine(ith_character:ith_character + 2), '...')
            cutAt = ith_character;
            flagContinues = true;
            break;
        elseif character == '"'
            quoteOpen = '"';
        elseif character == ''''
            if ~fcn_INTERNAL_isTranspose(rawLine, ith_character, openBrackets, statementStart)
                quoteOpen = '''';
            end
        elseif any(character == '([{')
            openBrackets(end+1) = character; %#ok<AGROW>
        elseif any(character == ')]}')
            if ~isempty(openBrackets)
                openBrackets(end) = [];
            end
        elseif any(character == ';,') && isempty(openBrackets)
            statementStart = ith_character + 1;
        end
        ith_character = ith_character + 1;
    end
    codeLine = codeLine(1:cutAt - 1);

    if flagJoin && numLines > 0
        codeLines{numLines} = [codeLines{numLines} ' ' codeLine];
    else
        numLines = numLines + 1;
        codeLines{numLines} = codeLine;
        flagIndented(numLines) = ~isempty(rawLine) && any(rawLine(1) == sprintf(' \t'));
    end
    flagJoin = flagContinues;
end
codeLines = codeLines(1:numLines);
flagIndented = flagIndented(1:numLines);
end % Ends fcn_INTERNAL_codeOnly

%% fcn_INTERNAL_isTranspose
function flagTranspose = fcn_INTERNAL_isTranspose(rawLine, quotePlace, openBrackets, statementStart)
% True when the single quote at this place of the line is MATLAB's
% transpose, false when it starts a quoted text (the rule is written out
% in fcn_INTERNAL_codeOnly). openBrackets holds the brackets left open
% before the quote, innermost last; statementStart is where the
% statement being read starts on this line (0: on a line before).
flagTranspose = false;
if quotePlace <= 1
    return;
end
afterPattern = '[A-Za-z0-9_\)\]\}'']';
before = rawLine(quotePlace - 1);
if before == '.' || ~isempty(regexp(before, afterPattern, 'once'))
    % (straight after a name, a number, a closing bracket, a dot or a quote)
    flagTranspose = true;
    return;
end
if ~any(before == sprintf(' \t'))
    return;
end
% After spaces: what is the last thing before them?
lastPlace = find(~isspace(rawLine(1:quotePlace - 1)), 1, 'last');
if isempty(lastPlace) || isempty(regexp(rawLine(lastPlace), afterPattern, 'once'))
    return;   % (nothing, or an operator, a comma, an opening bracket: a text starts)
end
if ~isempty(openBrackets)
    % (inside a list a space starts a new entry: a text; inside round
    % brackets it does not: a transpose)
    flagTranspose = openBrackets(end) == '(';
    return;
end
if statementStart >= 1 && statementStart <= lastPlace ...
        && ~isempty(regexp(strtrim(rawLine(statementStart:lastPlace)), '^[A-Za-z]\w*$', 'once'))
    return;   % (the first word of a statement, then a text: a command with its words)
end
flagTranspose = true;
end % Ends fcn_INTERNAL_isTranspose

%% fcn_INTERNAL_bodyStyleRule
function [flagFromBodyStyle, flagKnown, note] = fcn_INTERNAL_bodyStyleRule(codeLines, flagIndented, flagName, settingName)
% The script's own rule for "built from a body style", read from its code
% (see the header): one line  <flagName> = isempty(<settingName>);  and one
% line that sets <settingName>, both in the first column, the setting
% given a value plain enough to read. Anything else is "not known". The
% note is always one of the fixed sentences below: nothing of the script.
flagFromBodyStyle = false;
flagKnown = false;

% Every place the code sets the flag, and every place it sets the setting
% (a name followed by one equals sign, not two)
setsFlag = fcn_INTERNAL_assignments(codeLines, flagName);
setsSetting = fcn_INTERNAL_assignments(codeLines, settingName);

% The other ways code can set a variable, which the search above does
% not see: as one of several outputs ([modelFile, x] = ...), and a part
% of it (modelFile(1) = ..., modelFile{1} = ..., modelFile.x = ...). With
% any of these the value cannot be read from one line: not known.
if fcn_INTERNAL_setsAnotherWay(codeLines, flagName)
    note = 'Not known: the script''s code sets its body-style flag in a way this function does not read (as one of several outputs, or a part of it).';
    return;
end
if fcn_INTERNAL_setsAnotherWay(codeLines, settingName)
    note = 'Not known: the script''s code sets its model setting in a way this function does not read (as one of several outputs, or a part of it).';
    return;
end

if isempty(setsFlag)
    note = 'Not known: the script''s code never sets its body-style flag.';
    return;
end
if size(setsFlag, 1) > 1
    note = 'Not known: the script''s code sets its body-style flag more than once.';
    return;
end
ruleLine = regexprep(codeLines{setsFlag(1, 1)}, '\s+', '');
rulePattern = ['^' flagName '=isempty\(' settingName '\);?$'];
if isempty(regexp(ruleLine, rulePattern, 'once')) || flagIndented(setsFlag(1, 1))
    note = 'Not known: the script''s body-style flag is not set by the one line this function knows (the flag = isempty of the model setting, in the first column).';
    return;
end
if isempty(setsSetting)
    note = 'Not known: the script''s code never sets its model setting.';
    return;
end
if size(setsSetting, 1) > 1
    note = 'Not known: the script''s code sets its model setting more than once.';
    return;
end
settingLine = codeLines{setsSetting(1, 1)};
if flagIndented(setsSetting(1, 1)) || setsSetting(1, 2) ~= 1 || setsSetting(1, 1) > setsFlag(1, 1)
    note = 'Not known: the script''s model setting is not set on a line of its own in the first column, before the body-style flag.';
    return;
end

% What the setting is set to: the rest of the line, up to its semicolon
value = strtrim(settingLine(setsSetting(1, 3):end));
value = strtrim(regexprep(value, ';\s*$', ''));
quotedText = '''x*''';                          % (a text in single quotes, its inside blanked)
if any(strcmp(value, {'''''', '[]'}))
    flagFromBodyStyle = true;
    flagKnown = true;
    note = 'Known: the model setting is set to an empty value, so the script builds from a body style.';
elseif ~isempty(regexp(value, '^''x+''$', 'once')) || ~isempty(regexp(value, '^"x*"$', 'once'))
    flagKnown = true;
    note = 'Known: the model setting is set to a text that is not empty, so the script imports a model of its own.';
elseif ~isempty(regexp(value, ['^fullfile\(\s*' quotedText '(\s*,\s*' quotedText ')*\s*\)$'], 'once')) ...
        && ~isempty(regexp(value, '''x+''', 'once'))
    flagKnown = true;
    note = 'Known: the model setting is set to a file name put together from quoted texts, so the script imports a model of its own.';
else
    note = 'Not known: the value the model setting is given cannot be read without running the script.';
end
end % Ends fcn_INTERNAL_bodyStyleRule

%% fcn_INTERNAL_setsAnotherWay
function flagFound = fcn_INTERNAL_setsAnotherWay(codeLines, name)
% True when the code sets the variable of this name in a way
% fcn_INTERNAL_assignments does not see:
%   - as one of several outputs: the name inside square brackets that
%     are followed by one equals sign ([name, x] = ..., [~, name] = ...);
%   - a part of it: the name, then an index or a field (round brackets,
%     braces or a dot), then one equals sign before the statement ends
%     (name(1) = ..., name{2} = ..., name.x = ...).
% The equals sign must be a setting, not a comparison (not ==, ~=, <=,
% >=). The second search errs toward "found": it also takes
% g(name(1), 2); w = 3 on one line, which sets nothing of the name; the
% answer is then "not known", never a wrong value.
flagFound = false;
severalOutputs = ['\[[^\]=;]*(?<![A-Za-z0-9_.])' name '(?![A-Za-z0-9_])[^\]=;]*\]\s*=(?!=)'];
partOfIt = ['(?<![A-Za-z0-9_.])' name '\s*[\(\{\.][^=;]*(?<![~<>])=(?!=)'];
for ith_line = 1:numel(codeLines)
    if ~isempty(regexp(codeLines{ith_line}, severalOutputs, 'once')) || ~isempty(regexp(codeLines{ith_line}, partOfIt, 'once'))
        flagFound = true;
        return;
    end
end
end % Ends fcn_INTERNAL_setsAnotherWay

%% fcn_INTERNAL_assignments
function places = fcn_INTERNAL_assignments(codeLines, name)
% Every place the code sets the variable of this name: one row per place,
% with the line's number, the column the name starts in, and the column
% just after the equals sign. The name must stand alone (not the end of a
% longer name, not a field after a dot) and be followed by ONE equals
% sign.
places = zeros(0, 3);
pattern = ['(?<![A-Za-z0-9_.])' name '\s*=(?!=)'];
for ith_line = 1:numel(codeLines)
    [starts, ends] = regexp(codeLines{ith_line}, pattern, 'start', 'end');
    for ith_place = 1:numel(starts)
        places(end+1, :) = [ith_line, starts(ith_place), ends(ith_place) + 1]; %#ok<AGROW>
    end
end
end % Ends fcn_INTERNAL_assignments
