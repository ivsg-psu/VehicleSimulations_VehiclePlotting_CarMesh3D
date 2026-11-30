% script_test_fcn_CarMesh3D_windowShell.m
% Tests fcn_CarMesh3D_windowShell: the side rail, its colours by role,
% panels that push the content (one at a time, two for editors), the
% title "Title — vehicle", the close button. Every window is hidden.

% REVISION HISTORY:
%
% 2026_11_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_fcn_CarMesh3D_windowShell
%   % * First write (drafted with Claude)

% TO-DO:
%
% (none)

%% Set up the workspace
close all hidden force;

%% DEMO case: a viewer's frame, with a panel and a view button
fprintf(1,'DEMO case: a viewer frame\n');
shell = fcn_CarMesh3D_windowShell('fcn_CarMesh3D_viewOrientation', Role='viewer', ...
    Vehicle='2009 Honda Fit Sport', FlagVisible=false);
settingsPanel = shell.AddPanel('Settings', char(9881), 'Settings');
resetCount = 0;
shell.AddButton('Reset view', char(8634), @() evalin('base', 'resetCount = resetCount + 1;'), 'bottom', 'Reset view');
assert(isvalid(shell.Figure) && strcmp(shell.Figure.Visible, 'off'));
assert(isa(settingsPanel, 'matlab.ui.container.Panel'));
assert(strcmp(shell.Title(), ['Orientation ' char(8212) ' 2009 Honda Fit Sport']));
assert(strcmp(shell.Figure.Name, shell.Title()), 'the window''s name is the title');
titleLabel = findall(shell.Figure, 'Tag', 'titleBarTitle');
assert(isscalar(titleLabel) && strcmp(titleLabel.Text, shell.Title()));
versionLabel = findall(shell.Figure, 'Tag', 'titleBarVersion');
assert(contains(versionLabel.Text, 'fcn_CarMesh3D_viewOrientation.m'));

%% TEST case: the rail's order: tools on top, view tools at the bottom, close last
fprintf(1,'TEST case: rail order\n');
buttons = shell.RailButtons();
assert(numel(buttons) == 3);
assert(strcmp(buttons(1).Tag, 'rail_Settings') && strcmp(buttons(2).Tag, 'rail_Resetview') && strcmp(buttons(3).Tag, 'shellExit'));
assert(all(arrayfun(@(b) ~isempty(b.Tooltip), buttons)), 'every rail icon has its words as a tooltip');

%% TEST case: a panel pushes the content: the column opens and closes
fprintf(1,'TEST case: push panels\n');
rootGrid = findall(shell.Figure, 'Type', 'uigridlayout', '-depth', 1);
assert(isscalar(rootGrid) && numel(rootGrid.RowHeight) == 1, 'the frame is one row: rail, panels, content side by side');
assert(findall(shell.Figure, 'Tag', 'shellRail').Layout.Row == 1 && findall(shell.Figure, 'Tag', 'shellContent').Parent.Layout.Row == 1);
assert(isequal(rootGrid.ColumnWidth{2}, 0), 'no panel open: the column takes no room');
buttons(1).ButtonPushedFcn(buttons(1), []);
assert(isequal(shell.OpenNames(), {'Settings'}));
assert(isequal(rootGrid.ColumnWidth{2}, 320), 'a panel open: the column opens');
assert(~isequal(buttons(1).BackgroundColor, buttons(2).BackgroundColor), 'the open panel''s icon is shown pressed');
buttons(1).ButtonPushedFcn(buttons(1), []);
assert(isempty(shell.OpenNames()) && isequal(rootGrid.ColumnWidth{2}, 0), 'clicked again: closed');

%% TEST case: a wide panel gives way in a narrow window (never under 320 px), so the content keeps 500 px
fprintf(1,'TEST case: narrow window\n');
wide = fcn_CarMesh3D_windowShell('fcn_CarMesh3D_viewOutline', FlagVisible=false, PanelWidth=420, Position=[50 50 1000 600]);
wide.AddPanel('Settings', char(9881));
wide.Open('Settings');
wideGrid = findall(wide.Figure, 'Type', 'uigridlayout', '-depth', 1);
wide.Figure.Position(3) = 900;
drawnow;
wide.Relayout();   % (a hidden window may not report its resizes)
assert(wideGrid.ColumnWidth{2} == 900 - 46 - 500, 'the panel column narrows in a narrow window');
wide.Figure.Position(3) = 1000;
drawnow;
wide.Relayout();
assert(wideGrid.ColumnWidth{2} == 420 || wideGrid.ColumnWidth{2} == wide.Figure.Position(3) - 546, 'and widens again');
wide.Figure.Position(3) = 700;
drawnow;
wide.Relayout();
assert(wideGrid.ColumnWidth{2} == 320, 'never under 320');
assert(wide.ContentWidth() == 700 - 46 - 320, 'the content''s width, from the window''s');
delete(wide.Figure);

%% TEST case: a viewer has one panel open at a time
fprintf(1,'TEST case: one panel at a time\n');
shell.AddPanel('Display', char(9680), 'Display');
shell.Open('Settings');
shell.Open('Display');
assert(isequal(shell.OpenNames(), {'Display'}), 'opening a second panel replaces the first');
shell.Open('');
assert(isempty(shell.OpenNames()));

%% TEST case: a view button runs its action
fprintf(1,'TEST case: view button\n');
buttons = shell.RailButtons();
resetButton = findobj(buttons, 'Tag', 'rail_Resetview');
resetButton.ButtonPushedFcn(resetButton, []);
assert(evalin('base', 'resetCount') == 1);

%% TEST case: an editor pins two panels; a third replaces the lower one
fprintf(1,'TEST case: editor pins two\n');
editor = fcn_CarMesh3D_windowShell('fcn_CarMesh3D_fixFaceDirections', Role='editor', FlagVisible=false);
editor.AddPanel('Display', char(9680));
editor.AddPanel('Pick tools', char(9998));
editor.AddPanel('Settings', char(9881));
editor.Open('Display');
editor.Open('Pick tools');
assert(isequal(editor.OpenNames(), {'Display', 'Pick tools'}));
editor.Open('Settings');
assert(isequal(editor.OpenNames(), {'Display', 'Settings'}));
assert(editor.MaxOpen == 2 && shell.MaxOpen == 1);

%% TEST case: colours by role, on the rail only
fprintf(1,'TEST case: colours by role\n');
railColor = @(s) findall(s.Figure, 'Tag', 'shellRail').BackgroundColor;
editorColor = railColor(editor);
viewerColor = railColor(shell);
assert(~isequal(editorColor, viewerColor));
assert(editorColor(1) > editorColor(3), 'editor: yellow');
assert(viewerColor(3) > viewerColor(1), 'viewer: blue');
shell.SetRole('gate');
gateColor = railColor(shell);
assert(gateColor(2) > gateColor(1) && gateColor(2) > gateColor(3), 'gate: green');
contentColor = findall(shell.Figure, 'Tag', 'shellContent').BackgroundColor;
assert(abs(contentColor(1) - contentColor(3)) < 0.05, 'the content is never coloured');
shell.SetRole('viewer');

%% TEST case: the title follows SetTitle and SetVehicle
fprintf(1,'TEST case: title\n');
shell.SetTitle('Validate Import');
assert(strcmp(shell.Figure.Name, ['Validate Import ' char(8212) ' 2009 Honda Fit Sport']));
shell.SetVehicle('');
assert(strcmp(shell.Figure.Name, 'Validate Import'));

%% TEST case: the close button and the window's X run Exit
fprintf(1,'TEST case: close\n');
exitCount = 0;
closer = fcn_CarMesh3D_windowShell('fcn_CarMesh3D_viewOutline', FlagVisible=false, ...
    Exit=@() evalin('base', 'exitCount = exitCount + 1;'), ExitTooltip='Close and return to CarMesh3D');
buttons = closer.RailButtons();
assert(strcmp(buttons(end).Tooltip, 'Close and return to CarMesh3D'));
buttons(end).ButtonPushedFcn(buttons(end), []);
close(closer.Figure);
assert(exitCount == 2 && isvalid(closer.Figure), 'the host''s Exit decides');
delete(closer.Figure);

%% TEST case: a close that fails still closes the window (the 08:15 lesson)
fprintf(1,'TEST case: failing close\n');
broken = fcn_CarMesh3D_windowShell('fcn_CarMesh3D_viewOutline', FlagVisible=false, Exit=@() error('test:fail', 'fails'));
close(broken.Figure);
assert(~isvalid(broken.Figure));

%% TEST case: the window closes even when the frame's own close is broken (a code change while it was open)
fprintf(1,'TEST case: broken close handle\n');
stale = fcn_CarMesh3D_windowShell('fcn_CarMesh3D_viewOutline', FlagVisible=false);
setappdata(stale.Figure, 'CarMesh3D_shellExit', str2func('zz_no_such_function_anywhere'));
close(stale.Figure);
assert(~isvalid(stale.Figure));

%% TEST case: no window was ever shown
fprintf(1,'TEST case: no window shown\n');
assert(isempty(findall(groot, 'Type', 'figure', 'Visible', 'on')), 'a hidden test left a window shown');

%% Clean up
delete(shell.Figure);
delete(editor.Figure);
clear resetCount exitCount

%% Fail conditions
if 1==0
    %% Not a role
    fcn_CarMesh3D_windowShell('fcn_CarMesh3D_viewOutline', Role='painter');
end
