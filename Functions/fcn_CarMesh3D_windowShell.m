function shell = fcn_CarMesh3D_windowShell(functionName, options)
% fcn_CarMesh3D_windowShell
% The frame every CarMesh3D window is built in (Sean, 2026-11-28 09:07 to
% 09:20: style C1, the side rail): one look and one set of tests for every
% GUI.
%
%   +------+----------+----------------------------------------------+
%   | rail | panels   | Title — vehicle                              |
%   |      | (pushed, | Version: fcn_....m, last modified ...         |
%   | tool | 0 px     +----------------------------------------------+
%   | icons| when     |                                              |
%   |      | closed)  |   the window's content (the 3D view, ...)    |
%   |------|          |                                              |
%   | view |          |                                              |
%   | icons|          |                                              |
%   |  X   |          |                                              |
%   +------+----------+----------------------------------------------+
%
%   - THE RAIL, at the left, full height, in the colour of the window's
%     role (editor yellow, viewer blue, gate green, main gray; Sean 08:13:
%     the chrome only, never the 3D view). Tools at the top, view tools at
%     the bottom (the split of style C5), and the close button last.
%   - PANELS open from rail icons and PUSH the content aside (Sean 09:18:
%     "Push, plus Pinned for the editors"): a viewer, gate or main window
%     has one panel open at a time; an editor may pin two, stacked (a
%     third replaces the lower one). An icon clicked again closes its
%     panel. The panels are those of fcn_CarMesh3D_makePanelMenu, so the
%     menu's tests still hold.
%   - THE TITLE reads "Title — vehicle" (Sean 08:52), in the window's name
%     too (the taskbar); the Version line under it names the function and
%     its file's last change.
%   - Every rail icon has its words as a tooltip.
%
% FORMAT:
%
%       shell = fcn_CarMesh3D_windowShell(functionName, (Role=role),...
%           (Title=text), (Vehicle=text), (Position=[x y w h]),...
%           (FlagVisible=flag), (MaxOpen=n), (PanelWidth=pixels),...
%           (Exit=function), (ExitTooltip=text), (Tag=tag), (FigNum=figNum))
%
% INPUTS:
%
%      functionName: the function that makes the window, such as
%      'fcn_CarMesh3D_viewLabels' (its title comes from the list in
%      fcn_CarMesh3D_addTitleBar).
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Role: 'editor', 'viewer', 'gate' or 'main': the rail's colour, and
%      how many panels may be open (two for an editor). Default 'viewer'.
%
%      Title: the title, in place of the list's. Default ''.
%
%      Vehicle: the vehicle's name, shown after the title. Default ''.
%
%      Position: the window's position [x y width height]. Default
%      [80 80 1300 820].
%
%      FlagVisible: false builds the window hidden (tests). Default true.
%
%      MaxOpen: the most panels open at once, 1 or 2. Default: 2 for an
%      editor, 1 otherwise.
%
%      PanelWidth: the panel column's width when a panel is open, in
%      pixels. Default 320.
%
%      Exit: f(), the window's close, run by the rail's last button and the
%      window's own close (X). Default: delete the window.
%
%      ExitTooltip: the close button's tooltip. Default 'Close this window'
%      ('Close and return to CarMesh3D' for a window the main window opened).
%
%      Tag: the window's Tag. Default ''.
%
%      OnPanelsChange: f(openNames), called after panels open or close,
%      with the open panels' names (top first). Default: none.
%
%      FlagTrack: true keeps a file for the window in Working\openWindows
%      while it is open (fcn_CarMesh3D_trackOpenWindows), so Claude and
%      scripts can tell it is open. Default []: the same as FlagVisible (a
%      window built hidden and shown later passes its own FlagVisible).
%
%      OpenWindowsFolder: the folder for that file. Default '' (the
%      CarMesh3D Working\openWindows folder; tests give a temporary one).
%
%      FigNum: not used (nothing is plotted). If set to -1, input checking
%      is skipped (fast mode). Default [].
%
% OUTPUTS:
%
%      shell: a structure:
%           Figure: the window (a uifigure)
%           Content: the panel for the window's content (under the title)
%           Menu: the panel menu (fcn_CarMesh3D_makePanelMenu)
%           AddPanel(name, icon, tooltip): a panel opened by a new rail
%               icon at the top; returns the panel (a uipanel)
%           AddButton(name, icon, callback, section, tooltip): a rail
%               button that runs callback(); section 'top' (tools) or
%               'bottom' (view tools); returns the button
%           Open(name): open a panel (or close it, if open); '' closes all
%           OpenNames(): the open panels' names
%           SetTitle(text), SetVehicle(text): the title's two parts
%           SetSubtitle(text): text after the Version line
%           SetRole(role): the rail's colour
%           Title(): the title as shown ("Title — vehicle")
%           RailButtons(): the rail's buttons, top to bottom (tests)
%           Exit(): the close button's action
%           Role(): the role
%           ContentWidth(): the content's width in pixels, from the
%               window's own width (reliable just after a resize)
%           Relayout(): the panel column fitted to the window's width
%               again (done on every resize; a hidden window may not
%               report its resizes)
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_addTitleBar (the list of titles),
%      fcn_CarMesh3D_makePanelMenu, fcn_CarMesh3D_trackOpenWindows
%
% EXAMPLES:
%
%       shell = fcn_CarMesh3D_windowShell('fcn_CarMesh3D_viewOrientation', ...
%           Role='viewer', Vehicle='2009 Honda Fit Sport');
%       settingsPanel = shell.AddPanel('Settings', char(9881), 'Settings');
%       shell.AddButton('Reset view', char(8634), @() disp('reset'), 'bottom', 'Reset view');
%
%       See the script: script_test_fcn_CarMesh3D_windowShell.m for a full
%       test suite.
%
% This function was written on 2026_11_28 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_11_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_windowShell
%   % * First write: style C1 with the split rail, push panels, two pinned
%   %   % for editors, colour by role, "Title — vehicle" (Sean 08:52 to
%   %   % 09:20)
%
% 2026_12_10 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_CarMesh3D_windowShell
%   % * A shown window keeps a file in Working\openWindows while open
%   %   % (options FlagTrack, OpenWindowsFolder), removed on any close, so
%   %   % Claude can tell whether CarMesh3D windows are open (W018, D006,
%   %   % Q134 A)

% TO-DO:
%
% (none)

arguments
    functionName
    options.Role = 'viewer'                 % 'editor', 'viewer', 'gate' or 'main'
    options.Title = ''                      % The title, in place of the list's
    options.Vehicle = ''                    % The vehicle's name, after the title
    options.Position = [80 80 1300 820]     % The window's position
    options.FlagVisible = true              % false builds the window hidden (tests)
    options.MaxOpen = []                    % Most panels open at once: [] for the role's
    options.PanelWidth = 320                % The panel column's width when open
    options.Exit = []                       % f(): the window's close
    options.ExitTooltip = 'Close this window'
    options.Tag = ''                        % The window's Tag
    options.OnPanelsChange = []             % f(openNames): after panels open or close
    options.FlagTrack = []                  % Keep a file while open; [] for FlagVisible
    options.OpenWindowsFolder = ''          % That file's folder; '' for Working\openWindows
    options.FigNum = []                     % Not used; -1 for fast mode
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

roleNames = {'editor', 'viewer', 'gate', 'main'};
if 0==flag_max_speed && flag_check_inputs
    if ~(ischar(functionName) || (isstring(functionName) && isscalar(functionName))) || isempty(char(functionName))
        error('CarMesh3D:badInput', 'functionName must be the name of a function, as text.');
    end
    if ~any(strcmp(char(options.Role), roleNames))
        error('CarMesh3D:badInput', 'Role must be one of: %s.', strjoin(roleNames, ', '));
    end
    if ~isempty(options.MaxOpen) && ~any(options.MaxOpen == [1 2])
        error('CarMesh3D:badInput', 'MaxOpen must be 1 or 2.');
    end
    if ~(isnumeric(options.Position) && numel(options.Position) == 4)
        error('CarMesh3D:badInput', 'Position must be [x y width height].');
    end
    if ~isempty(options.Exit) && ~isa(options.Exit, 'function_handle')
        error('CarMesh3D:badInput', 'Exit must be a function handle or empty.');
    end
end

%% Main code
functionName = char(functionName);
role = char(options.Role);
maxOpen = options.MaxOpen;
if isempty(maxOpen)
    maxOpen = 1 + strcmp(role, 'editor');
end
titleText = char(options.Title);
if isempty(titleText)
    titleText = fcn_CarMesh3D_addTitleBar([], functionName);
end
vehicleText = char(options.Vehicle);
railWidth = 46;
minContent = 500;       % (the content keeps at least this width when a panel is open)
minPanel = 320;         % (and a panel never goes under this: the panels' rows are laid out for 320 px, the
                        % shared panels' width; a 300 px Overall Display cut off its radio buttons)
requestedWidth = 0;     % (the panel column's width asked for: 0 when closed)
iconFont = 'Segoe UI Symbol';   % (the rail's symbols; MATLAB falls back if missing)

% The function's file, and when it was last changed (its version)
functionFile = which(functionName);
modifiedText = '(file not found)';
if ~isempty(functionFile) && isfile(functionFile)
    fileInfo = dir(functionFile);
    modifiedText = char(datetime(fileInfo.datenum, 'ConvertFrom', 'datenum', 'Format', 'yyyy-MM-dd HH:mm'));
end

figureHandle = uifigure('Name', titleText, 'Position', options.Position, ...
    'Visible', matlab.lang.OnOffSwitchState(logical(options.FlagVisible)), 'Tag', char(options.Tag));

% rail | panel column | content
rootGrid = uigridlayout(figureHandle, [1 3], 'ColumnWidth', {railWidth, 0, '1x'}, 'RowHeight', {'1x'}, ...
    'Padding', [0 0 0 0], 'ColumnSpacing', 0);
railPanel = uipanel(rootGrid, 'BorderType', 'none', 'Tag', 'shellRail');
railPanel.Layout.Row = 1;
railPanel.Layout.Column = 1;
railGrid = uigridlayout(railPanel, [3 1], 'RowHeight', {'fit', '1x', 'fit'}, 'Padding', [3 6 3 6], 'RowSpacing', 0);
topGrid = uigridlayout(railGrid, [1 1], 'RowHeight', {}, 'Padding', [0 0 0 0], 'RowSpacing', 4);
topGrid.Layout.Row = 1;
bottomGrid = uigridlayout(railGrid, [1 1], 'RowHeight', {}, 'Padding', [0 6 0 0], 'RowSpacing', 4);
bottomGrid.Layout.Row = 3;

columnPanel = uipanel(rootGrid, 'BorderType', 'none', 'BackgroundColor', [1 1 1], 'Tag', 'shellPanels');
columnPanel.Layout.Row = 1;
columnPanel.Layout.Column = 2;
% (the panel menu's own button, never shown: the rail opens the panels. It
% sits in a hidden panel outside the grid, so the grid keeps one row)
hiddenMenuButton = uibutton(uipanel(figureHandle, 'Visible', 'off', 'Position', [1 1 2 2]), 'Text', '', 'Visible', 'off');
menu = fcn_CarMesh3D_makePanelMenu(hiddenMenuButton, columnPanel, Width=options.PanelWidth, ...
    Resize=@resizeColumn, OnChange=@(names) onPanelsChange(names), FigNum=-1);

mainGrid = uigridlayout(rootGrid, [2 1], 'RowHeight', {50, '1x'}, 'Padding', [0 0 0 0], 'RowSpacing', 0);
mainGrid.Layout.Row = 1;
mainGrid.Layout.Column = 3;
titleGrid = uigridlayout(mainGrid, [2 1], 'RowHeight', {28, 16}, 'Padding', [12 3 12 3], 'RowSpacing', 0, ...
    'BackgroundColor', [1 1 1]);
nameLabel = uilabel(titleGrid, 'Text', '', 'FontSize', 22, 'FontWeight', 'bold', 'FontColor', [0.12 0.12 0.12], ...
    'Tag', 'titleBarTitle');
versionText = sprintf('Version: %s.m, last modified %s', functionName, modifiedText);
versionLabel = uilabel(titleGrid, 'Text', versionText, ...
    'FontSize', 11, 'FontColor', [0.4 0.4 0.4], 'Tag', 'titleBarVersion');
contentPanel = uipanel(mainGrid, 'BorderType', 'none', 'Tag', 'shellContent');
contentPanel.Layout.Row = 2;
titleGrid.Layout.Row = 1;

railButtons = gobjects(0);
railKinds = {};       % 'panel' or 'action', per rail button
railNames = {};
railSections = {};
exitButton = uibutton(bottomGrid, 'Text', char(10005), 'FontName', iconFont, 'FontSize', 16, ...
    'Tooltip', char(options.ExitTooltip), 'Tag', 'shellExit', 'ButtonPushedFcn', @(~,~) doExit());
placeRail();
setRole(role);
updateTitle();
% (the window's own close is text, not a handle into this file: a handle
% into a file breaks when the file is changed while the window is open,
% and the window then cannot be closed (Sean, 2026-11-28 08:15). If the
% close fails, the window is deleted.)
setappdata(figureHandle, 'CarMesh3D_shellExit', @doExit);
setappdata(figureHandle, 'CarMesh3D_shellSetTitle', @setTitle);   % (for a window that renames its child: fcn_CarMesh3D_main)
setappdata(figureHandle, 'CarMesh3D_shellAddButton', @addButton);   % (for a window that adds a button to its child's rail: fcn_CarMesh3D_main's Turn with the others)
resizeListener = addlistener(figureHandle, 'SizeChanged', @(~,~) onWindowResized()); %#ok<NASGU>
set(figureHandle, 'CloseRequestFcn', ['try, zzShellExit = getappdata(gcbf, ''CarMesh3D_shellExit''); ' ...
    'if isa(zzShellExit, ''function_handle''), zzShellExit(); else, delete(gcbf); end; ' ...
    'catch, delete(gcbf); end; clear zzShellExit']);

% A file in Working\openWindows while the window is open, so Claude and
% scripts can tell it is open (W018, D006). It is removed when the window
% is deleted, however that happens (its close, close all force, delete);
% a file left behind means MATLAB itself stopped (a crash).
flagTrack = options.FlagTrack;
if isempty(flagTrack)
    flagTrack = options.FlagVisible;
end
openWindowFile = '';
if flagTrack
    try
        openWindowFile = fcn_CarMesh3D_trackOpenWindows('open', Window=functionName, Vehicle=vehicleText, ...
            Folder=char(options.OpenWindowsFolder), FigNum=-1);
        setappdata(figureHandle, 'CarMesh3D_openWindowFile', openWindowFile);
        % (the file's name is given by value, and the function by its name,
        % not by a handle into this file)
        addlistener(figureHandle, 'ObjectBeingDestroyed', ...
            @(~,~) fcn_CarMesh3D_trackOpenWindows('close', File=openWindowFile, FigNum=-1));
    catch trackError
        warning('CarMesh3D:openWindowFile', 'This window will not be listed as open: %s', trackError.message);
    end
end

shell = struct('Figure', figureHandle, 'Content', contentPanel, 'Menu', menu, 'AddPanel', @addPanel, ...
    'AddButton', @addButton, 'Open', @openPanel, 'OpenNames', @() menu.OpenNames(), 'SetTitle', @setTitle, ...
    'SetVehicle', @setVehicle, 'SetSubtitle', @setSubtitle, 'SetRole', @setRole, 'Title', @getTitle, 'RailButtons', @getRailButtons, ...
    'Exit', @doExit, 'Role', @getRole, 'MaxOpen', maxOpen, 'Relayout', @onWindowResized, 'ContentWidth', @getContentWidth);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Nested functions: they share the frame's state above
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

    function panelHandle = addPanel(name, icon, tooltip)
        name = char(name);
        if nargin < 3 || isempty(tooltip)
            tooltip = name;
        end
        panelHandle = menu.AddPanel(name, [1 1 1]);
        newButton(name, icon, @() openPanel(name), 'top', tooltip, 'panel');
    end

    function buttonHandle = addButton(name, icon, callback, section, tooltip)
        if nargin < 4 || isempty(section)
            section = 'top';
        end
        if nargin < 5 || isempty(tooltip)
            tooltip = char(name);
        end
        if ~any(strcmp(section, {'top', 'bottom'}))
            error('CarMesh3D:badInput', 'A rail button''s section is ''top'' or ''bottom''.');
        end
        buttonHandle = newButton(char(name), icon, callback, section, tooltip, 'action');
    end

    function buttonHandle = newButton(name, icon, callback, section, tooltip, kind)
        if strcmp(section, 'top')
            parent = topGrid;
        else
            parent = bottomGrid;
        end
        buttonHandle = uibutton(parent, 'Text', char(icon), 'FontName', iconFont, 'FontSize', 17, ...
            'Tooltip', char(tooltip), 'Tag', ['rail_' regexprep(name, '[^A-Za-z0-9]', '')], ...
            'UserData', name, 'ButtonPushedFcn', @(~,~) callback());
        % (an icon given as a picture file, such as the headlamp from
        % fcn_CarMesh3D_icons('headlamp', FlagFile=true): a symbol has no
        % lamp; T101, Sean 23:21)
        iconText = char(icon);
        if endsWith(lower(iconText), '.png') && isfile(iconText)
            buttonHandle.Text = '';
            buttonHandle.Icon = iconText;
        end
        railButtons(end+1) = buttonHandle;
        railKinds{end+1} = kind;
        railNames{end+1} = name;
        railSections{end+1} = section;
        placeRail();
        setRole(role);
    end

    function placeRail()
        % (top: in order; bottom: in order, then the close button last)
        flagTop = strcmp(railSections, 'top');
        topButtons = railButtons(flagTop);
        topGrid.RowHeight = repmat({36}, 1, max(1, numel(topButtons)));
        for ith_button = 1:numel(topButtons)
            topButtons(ith_button).Layout.Row = ith_button;
        end
        bottomButtons = railButtons(~flagTop);
        bottomGrid.RowHeight = repmat({36}, 1, numel(bottomButtons) + 1);
        for ith_button = 1:numel(bottomButtons)
            bottomButtons(ith_button).Layout.Row = ith_button;
        end
        exitButton.Layout.Row = numel(bottomButtons) + 1;
    end

    function openPanel(name)
        name = char(name);
        if isempty(name)
            menu.Open('');
            return;
        end
        openNow = menu.OpenNames();
        if any(strcmp(openNow, name))
            menu.Close(name);
        elseif maxOpen == 1
            menu.OpenPanels({name});
        else
            menu.Open(name);
        end
        markRail();
    end

    function onPanelsChange(names)
        markRail();
        if ~isempty(options.OnPanelsChange)
            options.OnPanelsChange(names);
        end
    end

    function resizeColumn(width)
        % (the panel column's width: as asked, but in a narrow window it
        % gives way, so the content keeps at least minContent pixels; the
        % panel never goes under minPanel)
        requestedWidth = width;
        if isvalid(rootGrid)
            rootGrid.ColumnWidth{2} = fcn_INTERNAL_panelWidth(width, figureHandle.Position(3), railWidth, minContent, minPanel);
        end
    end

    function onWindowResized()
        if isvalid(rootGrid) && requestedWidth > 0
            rootGrid.ColumnWidth{2} = fcn_INTERNAL_panelWidth(requestedWidth, figureHandle.Position(3), railWidth, minContent, minPanel);
        end
    end

    function markRail()
        % (an open panel's icon is shown pressed: a darker shade of the rail)
        if ~isvalid(figureHandle)
            return;
        end
        colors = fcn_INTERNAL_roleColors(role);
        openNow = menu.OpenNames();
        for ith_button = 1:numel(railButtons)
            if ~isvalid(railButtons(ith_button))
                continue;
            end
            flagOpen = strcmp(railKinds{ith_button}, 'panel') && any(strcmp(openNow, railNames{ith_button}));
            if flagOpen
                railButtons(ith_button).BackgroundColor = colors.Pressed;
            else
                railButtons(ith_button).BackgroundColor = colors.Rail;
            end
        end
    end

    function setRole(newRole)
        newRole = char(newRole);
        if ~any(strcmp(newRole, roleNames))
            error('CarMesh3D:badInput', 'Role must be one of: %s.', strjoin(roleNames, ', '));
        end
        role = newRole;
        colors = fcn_INTERNAL_roleColors(role);
        railPanel.BackgroundColor = colors.Rail;
        railGrid.BackgroundColor = colors.Rail;
        topGrid.BackgroundColor = colors.Rail;
        bottomGrid.BackgroundColor = colors.Rail;
        allButtons = [railButtons, exitButton];
        for ith_button = 1:numel(allButtons)
            allButtons(ith_button).BackgroundColor = colors.Rail;
            allButtons(ith_button).FontColor = colors.Text;
        end
        markRail();
    end

    function setTitle(newTitle)
        titleText = char(newTitle);
        updateTitle();
    end

    function setSubtitle(subtitle)
        % (text after the Version line, as fcn_CarMesh3D_addTitleBar's)
        if isempty(char(subtitle))
            versionLabel.Text = versionText;
        else
            versionLabel.Text = sprintf('%s      |      %s', versionText, char(subtitle));
        end
    end

    function setVehicle(newVehicle)
        vehicleText = char(newVehicle);
        updateTitle();
        if ~isempty(openWindowFile)
            fcn_CarMesh3D_trackOpenWindows('update', File=openWindowFile, Vehicle=vehicleText, FigNum=-1);
        end
    end

    function updateTitle()
        shown = getTitle();
        nameLabel.Text = shown;
        figureHandle.Name = shown;
    end

    function shown = getTitle()
        shown = titleText;
        if ~isempty(vehicleText)
            shown = sprintf('%s %s %s', titleText, char(8212), vehicleText);
        end
    end

    function buttons = getRailButtons()
        flagTop = strcmp(railSections, 'top');
        buttons = [railButtons(flagTop), railButtons(~flagTop), exitButton];
    end

    function width = getContentWidth()
        % (the content's width, from the window's own width: the window
        % less the rail and the panel column. A hidden window's grids can
        % report their old sizes for a moment after a resize.)
        width = figureHandle.Position(3) - railWidth - fcn_INTERNAL_panelWidth(requestedWidth, figureHandle.Position(3), railWidth, minContent, minPanel);
    end

    function roleOut = getRole()
        roleOut = role;
    end

    function doExit()
        if ~isempty(options.Exit)
            try
                options.Exit();
                return;
            catch
                % (a close that fails still closes: the window must never
                % be left that cannot be closed, the 08:15 lesson)
            end
        end
        if isvalid(figureHandle)
            delete(figureHandle);
        end
    end

end % Ends main function

%% fcn_INTERNAL_roleColors
function colors = fcn_INTERNAL_roleColors(role)
% The rail's colours by the window's role (Sean, 2026-11-28 08:13):
% editors yellow, viewers blue, gates green, main gray. EDIT HERE.
switch role
    case 'editor'
        colors = struct('Rail', [0.980 0.780 0.459], 'Pressed', [0.937 0.624 0.153], 'Text', [0.388 0.220 0.024]);
    case 'viewer'
        colors = struct('Rail', [0.710 0.831 0.957], 'Pressed', [0.522 0.718 0.922], 'Text', [0.047 0.267 0.486]);
    case 'gate'
        colors = struct('Rail', [0.753 0.867 0.592], 'Pressed', [0.592 0.769 0.349], 'Text', [0.153 0.314 0.039]);
    otherwise   % main
        colors = struct('Rail', [0.827 0.820 0.780], 'Pressed', [0.706 0.698 0.663], 'Text', [0.173 0.173 0.165]);
end
end % Ends fcn_INTERNAL_roleColors

%% fcn_INTERNAL_panelWidth
function width = fcn_INTERNAL_panelWidth(requested, windowWidth, railWidth, minContent, minPanel)
% The panel column's width: the width asked for, less what the content
% needs in a narrow window, never under minPanel (0 stays 0: closed)
if requested <= 0
    width = 0;
    return;
end
width = round(max(minPanel, min(requested, windowWidth - railWidth - minContent)));
end % Ends fcn_INTERNAL_panelWidth
