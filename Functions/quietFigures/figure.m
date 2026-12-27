function varargout = figure(varargin)
% figure (CarMesh3D's quiet build)
% MATLAB's figure, always hidden. fcn_CarMesh3D_main puts this folder first
% on the path only while it runs a vehicle's build script, so the plot
% windows the script makes (some asked for as 'Visible','on', some by
% number) never show (Sean, 2026-11-28 08:21 and 09:33: a build's windows
% popped up on the screen). The windows are deleted when the build ends.
% Nothing else ever sees this function: the folder is taken off the path
% again at once.
%
% THIS FOLDER MUST NEVER BE ADDED TO THE PATH BY ANYTHING ELSE: a file
% named figure.m on the path replaces MATLAB's own figure for everything
% that runs. The demo script adds the Functions folder itself and not its
% subfolders, so this folder is not on the path in normal use. Do not use
% addpath(genpath(...)) on the Functions folder.
%
% figure, figure(n), figure(h) and figure(Name, Value, ...) all work as
% MATLAB's do, but the window stays hidden: an existing window is made
% current without being shown, a new one is made hidden, and any 'Visible'
% given is replaced by 'off'.

% This function was written on 2026_11_28 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_11_28 by Sean Brennan, sbrennan@psu.edu
% - In figure (quietFigures)
%   % * First write (drafted with Claude), in Utilities\quietFigures
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In figure (quietFigures)
%   % * Moved to Functions\quietFigures (drafted with Claude; decision
%   %   % of 2026-12-27, Q176 A): git ignores Utilities\, so no other
%   %   % computer got this file. The code is unchanged; the warning
%   %   % about the path was added to the header

args = varargin;
% (an existing window, by handle or number: made current, never shown)
if isscalar(args) && (isgraphics(args{1}, 'figure') || (isnumeric(args{1}) && isscalar(args{1}) && ishandle(args{1}) ...
        && isgraphics(args{1}, 'figure')))
    if isnumeric(args{1})
        handle = findall(groot, 'Type', 'figure', 'Number', args{1});
        handle = handle(1);
    else
        handle = args{1};
    end
    set(groot, 'CurrentFigure', handle);
    if nargout > 0
        varargout{1} = handle;
    end
    return;
end
% (every 'Visible' given is dropped; the window is made hidden)
keep = true(1, numel(args));
startIndex = 1 + (mod(numel(args), 2) == 1);   % (figure(n, Name, Value, ...))
for ith_arg = startIndex:2:numel(args) - 1
    if (ischar(args{ith_arg}) || isstring(args{ith_arg})) && strcmpi(char(args{ith_arg}), 'Visible')
        keep([ith_arg, ith_arg + 1]) = false;
    end
end
args = args(keep);
% (made with hidden as the default: MATLAB takes no Name, Value pairs
% with a number, so a numbered window gets its other properties after)
visibleBefore = get(groot, 'DefaultFigureVisible');
set(groot, 'DefaultFigureVisible', 'off');
try
    if ~isempty(args) && isnumeric(args{1})
        handle = builtin('figure', args{1});
        if numel(args) > 1
            set(handle, args{2:end});
        end
    else
        handle = builtin('figure', args{:});
    end
    set(handle, 'Visible', 'off');
catch figureError
    set(groot, 'DefaultFigureVisible', visibleBefore);
    rethrow(figureError);
end
set(groot, 'DefaultFigureVisible', visibleBefore);
if nargout > 0
    varargout{1} = handle;
end
end
