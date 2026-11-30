% script_test_fcn_CarMesh3D_quietFigures.m
% Tests the quiet stand-in for figure (quietFigures\figure.m) used while
% fcn_CarMesh3D_main runs a vehicle's build: every window stays hidden.

% REVISION HISTORY:
%
% 2026_11_28 by Sean Brennan, sbrennan@psu.edu
% - In script_test_quietFigures
%   % * First write (drafted with Claude)

%% Set up the workspace
close all hidden force;
% (the repo's Utilities\quietFigures; beside the functions in a development copy)
functionsFolder = fileparts(which('fcn_CarMesh3D_main'));
quietFolder = fullfile(fileparts(functionsFolder), 'Utilities', 'quietFigures');
if ~isfolder(quietFolder)
    quietFolder = fullfile(functionsFolder, 'quietFigures');
end
addpath(quietFolder, '-begin');
quietCleanup = onCleanup(@() rmpath(quietFolder));
assert(contains(which('figure'), 'quietFigures'));

%% TEST case: asked for as visible, made hidden
fprintf(1,'TEST case: Visible on is ignored\n');
h1 = figure('Visible', 'on', 'Name', 'test: labels');
assert(strcmp(h1.Visible, 'off') && strcmp(h1.Name, 'test: labels'));

%% TEST case: figure(n) for an existing window: made current, not shown
fprintf(1,'TEST case: figure(n)\n');
h2 = figure(h1.Number);
assert(isequal(h2, h1) && strcmp(h1.Visible, 'off') && isequal(gcf, h1));
figure(h1);
assert(strcmp(h1.Visible, 'off'));

%% TEST case: figure(n) for a new number, and plain figure
fprintf(1,'TEST case: new windows\n');
h3 = figure(987654);
assert(h3.Number == 987654 && strcmp(h3.Visible, 'off'));
h4 = figure;
assert(strcmp(h4.Visible, 'off'));
set(figure(987654), 'Position', [50 50 400 300]);
assert(strcmp(h3.Visible, 'off'));

%% TEST case: no window shown
assert(isempty(findall(groot, 'Type', 'figure', 'Visible', 'on')));

%% Clean up
delete([h1 h3 h4]);
clear quietCleanup
assert(~contains(which('figure'), 'quietFigures'));
