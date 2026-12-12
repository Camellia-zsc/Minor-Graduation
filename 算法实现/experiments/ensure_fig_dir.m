function figdir = ensure_fig_dir(cfg)
%ENSURE_FIG_DIR  返回并创建图片输出目录。

root = fileparts(fileparts(mfilename('fullpath')));
figdir = fullfile(root, 'figures');
if nargin && isfield(cfg,'figdir'), figdir = cfg.figdir; end
if ~exist(figdir, 'dir')
    mkdir(figdir);
end
end
