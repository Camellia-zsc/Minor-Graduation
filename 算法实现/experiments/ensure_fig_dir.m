function figdir = ensure_fig_dir()
%ENSURE_FIG_DIR  返回并创建图片输出目录。

root = fileparts(fileparts(mfilename('fullpath')));
figdir = fullfile(root, 'figures');
if ~exist(figdir, 'dir')
    mkdir(figdir);
end
end
