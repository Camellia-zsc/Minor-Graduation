%RUN_QUICK  快速模式：减少蒙特卡洛次数，用于调试和快速看趋势。
%
%       >> run_quick
%
%   与 run_all 的区别：蒙特卡洛次数从 100 降到 20，
%   总耗时从约 3 分钟降到约 40 秒。图仍然全部生成，
%   但数值噪声明显变大，正式出图请用 run_all。

clear;
clc;

root = fileparts(mfilename('fullpath'));
addpath(genpath(root));
cd(root);

fprintf('\n=== 快速模式（蒙特卡洛 20 次）===\n\n');

cfg = default_params();
cfg.n_trials = 20;

ok = test_algorithms();
if ~ok
    error('run_quick:testFailed', '算法正确性测试未通过。');
end

exp0_topology(cfg);
exp1_baseline_compare(cfg);
exp2_power_split_tradeoff(cfg);
exp3_antenna_scaling(cfg);
exp4_target_separation(cfg);
exp5_beampattern(cfg);
exp6_power_sweep(cfg);

fprintf('快速模式完成，图片在: %s\n', fullfile(root, 'figures'));
