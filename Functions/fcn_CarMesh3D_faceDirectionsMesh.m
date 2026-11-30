function [baseMesh, source] = fcn_CarMesh3D_faceDirectionsMesh(vehicleFiles, options)
% fcn_CarMesh3D_faceDirectionsMesh
% The mesh whose face directions are judged and fixed: the build's
% stage-1 mesh (the labeled mesh before the build simplifies and fits it,
% from the vehicle's cache\stage1_mesh.mat) when the vehicle has one, else
% the built mesh (its vehicleMesh file). The face flips are saved by
% position on this mesh, and the build replays them on it.
%
% Turn Faces Outward (fcn_CarMesh3D_fixFaceDirections) and the check "Do
% all faces point out?" (fcn_CarMesh3D_assess_faceDirections) both take
% their mesh from here, so they judge the same faces. (T103, Sean
% 2026-11-28 21:06: a face red in the check was green in Turn Faces
% Outward; the window used the stage-1 mesh and the check the built one.)
%
% FORMAT:
%
%       [baseMesh, source] = fcn_CarMesh3D_faceDirectionsMesh(vehicleFiles, (FigNum=figNum))
%
% INPUTS:
%
%      vehicleFiles: the vehicle's files (fcn_CarMesh3D_findVehicleFiles),
%      or its ID or folder.
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      FigNum: not used (nothing is plotted); -1 skips input checks.
%
% OUTPUTS:
%
%      baseMesh: the mesh (Vertices, Faces, labels), with no flips applied.
%
%      source: 'stage1' or 'meshFile', which was used.
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_findVehicleFiles
%
% EXAMPLES:
%
%       [baseMesh, source] = fcn_CarMesh3D_faceDirectionsMesh('2009_Honda_Fit_Sport');
%
%       See the script: script_test_fcn_CarMesh3D_assess_faceDirections.m,
%       which checks that the window and the check agree.
%
% This function was written on 2026_11_28 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_11_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_faceDirectionsMesh
%   % * First write: the mesh loading of fcn_CarMesh3D_fixFaceDirections,
%   %   % moved here so the check uses the same mesh (T103)

% TO-DO:
%
% (none)

arguments
    vehicleFiles
    options.FigNum = []   % Not used; -1 skips input checks
end

%% Debugging and Input checks
if ischar(vehicleFiles) || isstring(vehicleFiles)
    vehicleFiles = fcn_CarMesh3D_findVehicleFiles(char(vehicleFiles), FigNum=-1);
end
if ~isequal(options.FigNum, -1)
    if ~(isstruct(vehicleFiles) && isfield(vehicleFiles, 'Folder') && isfield(vehicleFiles, 'MeshFile'))
        error('CarMesh3D:badInput', 'vehicleFiles must be a vehicle''s files (fcn_CarMesh3D_findVehicleFiles), ID or folder.');
    end
end

%% Main code
baseMesh = [];
source = '';
stage1File = fullfile(vehicleFiles.Folder, 'cache', 'stage1_mesh.mat');
if isfile(stage1File)
    stage1 = load(stage1File, 'cacheOutputs');
    if isfield(stage1, 'cacheOutputs') && isfield(stage1.cacheOutputs, 'vehicleMesh')
        baseMesh = stage1.cacheOutputs.vehicleMesh;
        source = 'stage1';
    end
end
if isempty(baseMesh)
    loaded = load(vehicleFiles.MeshFile, 'vehicleMesh');
    baseMesh = loaded.vehicleMesh;
    source = 'meshFile';
end
end % Ends main function
