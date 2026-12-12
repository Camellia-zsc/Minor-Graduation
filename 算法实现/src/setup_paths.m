function root = setup_paths()
%SETUP_PATHS  把本项目的所有源码子目录加入 MATLAB 搜索路径。
%
%   root = SETUP_PATHS() 返回项目根目录路径。

root = fileparts(fileparts(mfilename('fullpath')));

addpath(root);
addpath(fullfile(root, 'src'));
addpath(fullfile(root, 'src', 'config'));
addpath(fullfile(root, 'src', 'channel'));
addpath(fullfile(root, 'src', 'beamforming'));
addpath(fullfile(root, 'src', 'evaluation'));
addpath(fullfile(root, 'src', 'scheme'));
for part = {'waveform','receiver','sensing','cooperation','optimization'}
    folder = fullfile(root,'src',part{1});
    if isfolder(folder), addpath(folder); end
end
addpath(fullfile(root, 'experiments'));
addpath(fullfile(root, 'tests'));
end
