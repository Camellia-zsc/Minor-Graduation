function [curve, fig] = exp2_power_split_tradeoff(cfg)
%EXP2_POWER_SPLIT_TRADEOFF  实验二：通信/感知功率分配的折中曲线。
%
%   回答的问题：把 AP 的功率在通信与感知之间怎么分最好？
%   零空间投影把感知波束锁在通信零空间里，是否值得为此牺牲感知增益？
%
%   做法
%     扫描通信功率占比 p_comm_ratio in [0, 0.95]，
%     每个占比下做蒙特卡洛平均，得到
%       - 通信和速率
%       - 照射比
%     并画出 (和速率, 照射比) 平面上的折中曲线。
%
%   预期结论
%     通信占比增大 -> 和速率上升、照射比 下降；
%     NSP 曲线整体位于 MRT 曲线的左侧（同等照射比 下通信更好），
%     但在照射比 很高的一端会被 MRT 反超——这是零空间方案的根本代价。

if nargin < 1
    cfg = default_params();
end
setup_paths();
rng(cfg.rng_seed);

ratios = 0:0.025:0.95;
n_sch = 5;
schemes = mk_schemes();

n_tri = cfg.n_trials;
samples = zeros(n_tri,numel(ratios),n_sch,2);
rate = zeros(n_sch, numel(ratios));
snr  = zeros(n_sch, numel(ratios));

for t = 1:n_tri
    topo = deploy_topology(cfg);
    [H, A] = build_channel(cfg, topo);
    for r = 1:numel(ratios)
        for s = 1:n_sch
            opts = schemes(s);
            opts.p_comm_ratio = ratios(r);
            res = run_scheme(cfg, H, A, opts);
            samples(t,r,s,:) = [res.comm.sum_rate res.sensing.snr_total(1)];
            rate(s, r) = rate(s, r) + res.comm.sum_rate;
            snr(s, r)  = snr(s, r)  + res.sensing.snr_total(1);
        end
    end
end
rate = rate / n_tri;
snr  = snr / n_tri;

curve = struct();
curve.ratios = ratios;
curve.rate = rate;
curve.snr = snr;
curve.names = {schemes.name};
curve.samples = samples;

fprintf('\n================ 实验二：功率分配折中 ================\n');
fprintf('通信占比 ->  和速率 / 照射比(dB)\n');
fprintf('%-24s', '方案');
for r = [1 9 17 25 33 39]
    fprintf('%8.2f', ratios(r));
end
fprintf('\n');
for s = 1:n_sch
    fprintf('%-24s', curve.names{s});
    for r = [1 9 17 25 33 39]
        fprintf('%8.2f', 10*log10(max(snr(s, r), 1e-12)));
    end
    fprintf('\n');
end
fprintf('\n');

% ---------------- 绘图 ----------------
figdir = ensure_fig_dir(cfg);
fig = figure('Position', [60 80 1680 500], 'Color', 'w');

subplot(1, 3, 1);
hold on;
for s = 1:n_sch
    plot(rate(s, :), 10*log10(max(snr(s, :), 1e-12)), '-o', 'LineWidth', 1.8, ...
        'MarkerSize', 4, 'DisplayName', curve.names{s});
end
hold off;
xlabel('通信和速率 (bps/Hz)');
ylabel('照射比 (dB)');
title('通信-感知折中曲线');
legend('Location', 'best');
grid on;
axis tight;

subplot(1, 3, 2);
hold on;
for s = 1:n_sch
    plot(ratios, 10*log10(max(snr(s, :), 1e-12)), '-o', 'LineWidth', 1.6, ...
        'MarkerSize', 4, 'DisplayName', curve.names{s});
end
hold off;
xlabel('通信功率占比');
ylabel('照射比 (dB)');
title('照射比 随功率分配的变化');
legend('Location', 'southwest');
grid on;
axis tight;

subplot(1, 3, 3);
hold on;
for s = 1:n_sch
    plot(ratios, rate(s, :), '--o', 'LineWidth', 1.6, 'MarkerSize', 4, ...
        'DisplayName', curve.names{s});
end
hold off;
xlabel('通信功率占比');
ylabel('通信和速率 (bps/Hz)');
title('和速率随功率分配的变化');
legend('Location', 'northwest');
grid on;
axis tight;

export_panel(fig,figdir,'exp2_power_split_tradeoff');
fprintf('图已保存: %s\n\n', fullfile(figdir, 'exp2_power_split_tradeoff.png'));
end

%--------------------------------------------------------------------------
function schemes = mk_schemes()
schemes = struct('comm', {}, 'sens', {}, 'scope', {}, 'name', {});
schemes(1) = mk('mrt', 'mrt',  'Comm MRT + Sens MRT');
schemes(2) = mk('zf',  'mrt',  'Comm ZF + Sens MRT');
schemes(3) = mk('rzf', 'mrt',  'Comm RZF + Sens MRT');
schemes(4) = mk('zf',  'null', 'Comm ZF + Sens NSP');
schemes(5) = mk('rzf', 'null', 'Comm RZF + Sens NSP');
end

%--------------------------------------------------------------------------
function s = mk(comm, sens, name)
s = struct('comm', comm, 'sens', sens, 'scope', 'local', 'name', name);
end
