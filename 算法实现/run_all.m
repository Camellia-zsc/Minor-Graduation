%RUN_ALL  一键运行全部测试与实验。
%
%   在 MATLAB 中把本文件所在目录设为当前目录后执行：
%
%       >> run_all
%
%   依次执行：
%     0. 算法正确性单元测试
%     1. 实验零：系统拓扑与信道模型可视化
%     2. 实验一：基线方案横向对比（六联图）
%     3. 实验二：通信/感知功率分配折中
%     4. 实验三：空间自由度（天线数与用户数）扫描
%     5. 实验四：目标-用户角度间隔扫描
%     6. 实验五：发射波束图对比
%     7. 实验六：发射功率扫描
%
%   所有图片输出到 figures/，数值结果保存到 results.mat。
%   想快点看结果，可以把 cfg.n_trials 调小。

clear;
clc;

root = fileparts(mfilename('fullpath'));
addpath(genpath(root));
cd(root);

fprintf('\n########################################################\n');
fprintf('#   通感一体化协作波束成形：MRT / ZF / 零空间投影\n');
fprintf('#   MATLAB 算法库  自测与实验\n');
fprintf('########################################################\n\n');

cfg = default_params();

% ---------- 1. 正确性测试 ----------
ok = test_algorithms();
if ~ok
    error('run_all:testFailed', '算法正确性测试未通过，终止后续实验。');
end

% ---------- 2~8. 实验 ----------
[~,curve0] = exp0_topology(cfg);
agg1 = exp1_baseline_compare(cfg);
curve2 = exp2_power_split_tradeoff(cfg);
curve3 = exp3_antenna_scaling(cfg);
curve4 = exp4_target_separation(cfg);
[~,curve5] = exp5_beampattern(cfg);
curve6 = exp6_power_sweep(cfg);

% ---------- 保存数值结果 ----------
results = struct();
results.cfg = cfg;
results.exp0 = curve0;
results.exp1 = agg1;
results.exp2 = curve2;
results.exp3 = curve3;
results.exp4 = curve4;
results.exp5 = curve5;
results.exp6 = curve6;
results.timestamp = datestr(now, 'yyyy-mm-dd HH:MM:SS');
save(fullfile(root, 'results.mat'), 'results');

% ---------- 汇总 ----------
figdir = fullfile(root, 'figures');
figs = dir(fullfile(figdir, '*.png'));
fprintf('\n########################################################\n');
fprintf('#   全部完成\n');
fprintf('########################################################\n');
fprintf('数值结果: %s\n', fullfile(root, 'results.mat'));
fprintf('图片 (%d 张):\n', numel(figs));
for i = 1:numel(figs)
    fprintf('   %s\n', fullfile(figdir, figs(i).name));
end
fprintf('\n在 MATLAB 里查看某张图：\n');
fprintf('   >> open(''%s'')\n', fullfile(figdir, figs(1).name));
fprintf('\n');
