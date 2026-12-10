function [curve, fig] = exp6_power_sweep(cfg)
%EXP6_POWER_SWEEP  实验六：发射功率扫描。
%
%   回答的问题：三种方法在不同发射功率区间各有什么优势？
%
%   这是论文里最常用的一类性能图，横轴是每个 AP 的总发射功率，
%   纵轴是和速率、最差用户 SINR、感知 SNR。
%
%   预期结论
%     - 低功率区（干扰受限）：零空间方案优势最明显，
%       因为它把感知泄漏压到零，通信用户不再被感知波束拖累；
%     - 高功率区（噪声受限）：三种方法的差距收窄，
%       因为干扰相对于噪声越来越不重要；
%     - 感知 SNR 随功率近似 10log10(P) 线性增长，方法之间的差值保持恒定，
%       这说明零空间投影的代价是"固定的空间自由度损失"而非"功率效率损失"。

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

P_list = logspace(-1, 1, 13);        % 0.1 W ~ 10 W
n_sch = numel(schemes);
n_tri = min(cfg.n_trials, 40);

rate = zeros(n_sch, numel(P_list));
minsinr = zeros(n_sch, numel(P_list));
snr = zeros(n_sch, numel(P_list));

for i = 1:numel(P_list)
    c = cfg;
    c.P_ap = P_list(i);
    for t = 1:n_tri
        topo = deploy_topology(c);
        [H, A] = build_channel(c, topo);
        for s = 1:n_sch
            res = run_scheme(c, H, A, schemes(s));
            rate(s, i)    = rate(s, i) + res.comm.sum_rate;
            minsinr(s, i) = minsinr(s, i) + res.comm.min_sinr;
            snr(s, i)     = snr(s, i) + res.sensing.snr_total(1);
        end
    end
end
rate = rate / n_tri;
minsinr = minsinr / n_tri;
snr = snr / n_tri;

curve = struct();
curve.P_list = P_list;
curve.rate = rate;
curve.min_sinr = minsinr;
curve.snr = snr;
curve.names = {schemes.name};

fprintf('\n================ 实验六：发射功率扫描 ================\n');
fprintf('P (W) = ');
fprintf('%8.2f', P_list);
fprintf('\n');
for s = 1:n_sch
    fprintf('%-24s 和速率: ', curve.names{s});
    fprintf('%8.3f', rate(s, :));
    fprintf('\n');
end
fprintf('\n');

% ---------------- 绘图 ----------------
figdir = ensure_fig_dir();
fig = figure('Position', [60 60 1680 520], 'Color', 'w');

subplot(1, 3, 1);
hold on;
for s = 1:n_sch
    plot(P_list, rate(s, :), '-o', 'LineWidth', 1.7, 'MarkerSize', 4, ...
        'DisplayName', curve.names{s});
end
hold off;
xlabel('每个 AP 发射功率 (W)');
ylabel('通信和速率 (bps/Hz)');
title('(1) 和速率 vs 发射功率');
legend('Location', 'northwest');
grid on;
xscale('log');

subplot(1, 3, 2);
hold on;
for s = 1:n_sch
    plot(P_list, 10*log10(max(minsinr(s, :), 1e-12)), '-o', 'LineWidth', 1.7, ...
        'MarkerSize', 4, 'DisplayName', curve.names{s});
end
hold off;
xlabel('每个 AP 发射功率 (W)');
ylabel('最差用户 SINR (dB)');
title('(2) 最差用户 SINR vs 发射功率');
legend('Location', 'northwest');
grid on;
xscale('log');

subplot(1, 3, 3);
hold on;
for s = 1:n_sch
    plot(P_list, 10*log10(max(snr(s, :), 1e-12)), '-o', 'LineWidth', 1.7, ...
        'MarkerSize', 4, 'DisplayName', curve.names{s});
end
hold off;
xlabel('每个 AP 发射功率 (W)');
ylabel('感知 SNR (dB)');
title('(3) 感知 SNR vs 发射功率');
legend('Location', 'northwest');
grid on;
xscale('log');

exportgraphics(fig, fullfile(figdir, 'exp6_power_sweep.png'), 'Resolution', 150);
fprintf('图已保存: %s\n\n', fullfile(figdir, 'exp6_power_sweep.png'));
end

%--------------------------------------------------------------------------
function s = mk(comm, sens, name)
s = struct('comm', comm, 'sens', sens, 'scope', 'local', 'name', name);
end
