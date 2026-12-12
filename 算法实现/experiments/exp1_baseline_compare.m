function agg = exp1_baseline_compare(cfg)
%EXP1_BASELINE_COMPARE  实验一：五种基线方案的横向对比。
%
%   回答的问题：MRT、ZF、RZF 三种通信预编码与 MRT、零空间投影两种感知
%   波束组合起来，在同等功率预算下各自的通信速率、最差用户 SINR 和
%   感知信噪比分别是多少？零空间投影是否真的用感知性能换来了通信性能？
%
%   方案
%     Comm MRT + Sens MRT   传统基线：通信匹配滤波 + 感知匹配滤波
%     Comm ZF  + Sens MRT   通信迫零抑制用户间干扰，感知不做处理
%     Comm RZF + Sens MRT   通信正则化迫零，感知不做处理
%     Comm ZF  + Sens NSP   通信迫零 + 感知波束投影到通信信道零空间
%     Comm RZF + Sens NSP   对应 Fang 2026 论文的 Comm RZF-Sensing NS
%
%   输出六联图
%     (1) 和速率          (2) 最差用户 SINR      (3) 照射比
%     (4) 用户 SINR 累积分布（公平性）
%     (5) ZF 噪声放大因子箱线图（ZF 的代价）
%     (6) 感知泄漏（对数轴，零空间方案严格为 0）

if nargin < 1
    cfg = default_params();
end
setup_paths();
rng(cfg.rng_seed);

schemes = struct('comm', {}, 'sens', {}, 'scope', {}, 'name', {});
schemes(1) = mk('mrt', 'mrt',  'Comm MRT + Sens MRT');
schemes(2) = mk('zf',  'mrt',  'Comm ZF + Sens MRT');
schemes(3) = mk('rzf', 'mrt',  'Comm RZF + Sens MRT');
schemes(4) = mk('zf',  'null', 'Comm ZF + Sens NSP');
schemes(5) = mk('rzf', 'null', 'Comm RZF + Sens NSP');

topo_list = cell(cfg.n_trials, 1);
for t = 1:cfg.n_trials
    topo_list{t} = deploy_topology(cfg);
end

agg = run_mc(cfg, schemes, topo_list);

% ---------------- 指标表 ----------------
fprintf('\n================ 实验一：基线方案对比 ================\n');
fprintf('蒙特卡洛 %d 次 | M=%d AP, N=%d 天线, U=%d 用户, V=%d 目标 | P=%.1f W/AP, 通信占比 %.2f\n\n', ...
    cfg.n_trials, cfg.M, cfg.N, cfg.U, cfg.V, cfg.P_ap, cfg.p_comm_ratio);
fprintf('%-24s %8s %10s %11s %10s %11s %10s\n', ...
    '方案', '和速率', '均SINR', '最差SINR', '照射比', '感知泄漏', '噪声放大');
fprintf('%s\n', repmat('-', 1, 92));
for s = 1:numel(agg)
    fprintf('%-24s %8.3f %8.2fdB %9.2fdB %8.2fdB %11.2e %8.2fdB\n', agg(s).name, ...
        agg(s).sum_rate, ...
        10*log10(max(agg(s).mean_sinr, 1e-12)), ...
        10*log10(max(mean(agg(s).raw_min_sinr), 1e-12)), ...
        10*log10(max(mean(agg(s).raw_snr_total), 1e-12)), ...
        agg(s).leak_sens_max, ...
        10*log10(max(agg(s).max_noise_enh, 1e-12)));
end
fprintf('\n注: 增益损失按所有样本、AP 和用户中的最大值报告 (dB)。\n');
fprintf('    "感知泄漏" 为感知波束对通信用户的最大泄漏，越小越好。\n\n');

% ---------------- 绘图 ----------------
figdir = ensure_fig_dir(cfg);
fig = figure('Position', [40 40 1680 900], 'Color', 'w');

short = {'MRT+MRT', 'ZF+MRT', 'RZF+MRT', 'ZF+NSP', 'RZF+NSP'};

% (1) 和速率
subplot(2, 3, 1);
bar([agg.sum_rate], 0.55);
set(gca, 'XTickLabel', short, 'FontSize', 9);
ylabel('和速率 (bps/Hz)');
title('(1) 通信速率');
grid on;

% (2) 最差用户 SINR
subplot(2, 3, 2);
bar(10*log10(max([agg.min_sinr], 1e-12)), 0.55);
set(gca, 'XTickLabel', short, 'FontSize', 9);
ylabel('最差用户 SINR (dB)');
title('(2) 通信公平性');
grid on;

% (3) 照射比
subplot(2, 3, 3);
bar(10*log10(max([agg.snr_total], 1e-12)), 0.55);
set(gca, 'XTickLabel', short, 'FontSize', 9);
ylabel('照射增益 / 参考噪声 (dB)');
title('(3) 目标方向照射');
grid on;

% (4) 用户 SINR 累积分布
subplot(2, 3, 4);
hold on;
for s = 1:numel(agg)
    x = sort(agg(s).raw_sinr(:));
    x = x(x > 0);
    cdf = (1:numel(x))' / numel(x);
    plot(10*log10(x), cdf, 'LineWidth', 1.8, 'DisplayName', short{s});
end
hold off;
xlabel('用户 SINR (dB)');
ylabel('累积概率');
title('(4) 用户 SINR 累积分布');
legend('Location', 'best');
grid on;
xlim([-10 25]);

% (5) ZF 噪声放大因子箱线图
subplot(2, 3, 5);
ne_cell = cell(1, numel(agg));
for s = 1:numel(agg)
    ne_cell{s} = 10*log10(max(agg(s).raw_noise_enh(:), 1e-12));
end
n_pts = cellfun(@numel, ne_cell);
ne_mat = zeros(max(n_pts), numel(agg));
for s = 1:numel(agg)
    ne_mat(1:n_pts(s), s) = ne_cell{s};
end
groups = repelem((1:numel(short))',size(ne_mat,1));
boxchart(categorical(groups,1:numel(short),short,'Ordinal',true),ne_mat(:));
ylabel('相对 MRT 的增益损失 (dB)');
title('(5) ZF 噪声放大代价');
grid on;

% (6) 感知泄漏
subplot(2, 3, 6);
leak = max([agg.leak_sens_max], 1e-32);
bar(10*log10(leak),0.55,'BaseValue',-320);
set(gca, 'XTickLabel', short, 'FontSize', 9);
ylabel('最大泄漏功率 (dBW，底限 -320)');
title('(6) 感知对通信的泄漏');
grid on;

export_panel(fig,figdir,'exp1_baseline_compare');
fprintf('图已保存: %s\n\n', fullfile(figdir, 'exp1_baseline_compare.png'));
end

%--------------------------------------------------------------------------
function s = mk(comm, sens, name)
s = struct('comm', comm, 'sens', sens, 'scope', 'local', 'name', name);
end
