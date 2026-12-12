function [curve, fig] = exp3_antenna_scaling(cfg)
%EXP3_ANTENNA_SCALING  实验三：空间自由度对零空间方案的影响。
%
%   回答的问题：零空间方案在什么条件下才有价值？天线数不够时会发生什么？
%
%   两个子实验
%     (a) 天线数扫描：固定 U=3，N 从 4 扫到 64。
%         预期：N 越大，通信零空间维数越多，NSP 感知增益损失越小，
%               照射比 与 MRT 的差距随 N 增大而缩小。
%     (b) 用户数扫描：固定 N=16，U 从 1 扫到 16。
%         预期：U < N 时零空间仍有剩余维度，NSP 仍可用；
%               当信道秩达到 N 时只剩通信波束的附带照射。
%
%   这直接对应方案地图中"零空间需要足够的空间自由度"这一论断，
%   也是 Fang 2026 论文中 64 天线 / 5 目标规模下零空间得以工作的原因。

if nargin < 1
    cfg = default_params();
end
setup_paths();
rng(cfg.rng_seed);

n_tri = cfg.n_trials;

% ---------- (a) 天线数扫描 ----------
N_list = [4 8 16 32 64];
samplesN = zeros(n_tri,numel(N_list),4);
snr_mrt = zeros(numel(N_list), 1);
snr_nsp = zeros(numel(N_list), 1);
rate_mrt = zeros(numel(N_list), 1);
rate_nsp = zeros(numel(N_list), 1);

for i = 1:numel(N_list)
    c = cfg;
    c.N = N_list(i);
    acc_snr_m = 0;  acc_snr_n = 0;  acc_r_m = 0;  acc_r_n = 0;
    for t = 1:n_tri
        rng(cfg.rng_seed+t);
        topo = deploy_topology(c);
        [H, A] = build_channel(c, topo);
        r1 = run_scheme(c, H, A, mk('rzf', 'mrt',  'mrt'));
        r2 = run_scheme(c, H, A, mk('rzf', 'null', 'nsp'));
        acc_snr_m = acc_snr_m + r1.sensing.snr_total(1);
        acc_snr_n = acc_snr_n + r2.sensing.snr_total(1);
        acc_r_m   = acc_r_m   + r1.comm.sum_rate;
        acc_r_n   = acc_r_n   + r2.comm.sum_rate;
        samplesN(t,i,:) = [r1.sensing.snr_total(1) r2.sensing.snr_total(1) r1.comm.sum_rate r2.comm.sum_rate];
    end
    snr_mrt(i) = acc_snr_m / n_tri;
    snr_nsp(i) = acc_snr_n / n_tri;
    rate_mrt(i) = acc_r_m / n_tri;
    rate_nsp(i) = acc_r_n / n_tri;
end

% ---------- (b) 用户数扫描 ----------
U_list = [1 2 3 4 6 8 12 16];
samplesU = zeros(n_tri,numel(U_list),2);
snr_mrt_u = zeros(numel(U_list), 1);
snr_nsp_u = zeros(numel(U_list), 1);

for i = 1:numel(U_list)
    c = cfg;
    c.U = U_list(i);
    acc_m = 0;  acc_n = 0;
    for t = 1:n_tri
        rng(cfg.rng_seed+t);
        master = c; master.U = max(U_list);
        topo = deploy_topology(master);
        topo.ue_pos = topo.ue_pos(:,1:c.U);
        [H, A] = build_channel(c, topo);
        r1 = run_scheme(c, H, A, mk('rzf', 'mrt',  'mrt'));
        r2 = run_scheme(c, H, A, mk('rzf', 'null', 'nsp'));
        acc_m = acc_m + r1.sensing.snr_total(1);
        acc_n = acc_n + r2.sensing.snr_total(1);
        samplesU(t,i,:) = [r1.sensing.snr_total(1) r2.sensing.snr_total(1)];
    end
    snr_mrt_u(i) = acc_m / n_tri;
    snr_nsp_u(i) = acc_n / n_tri;
end

curve = struct();
curve.N_list = N_list;
curve.samplesN = samplesN;
curve.samplesU = samplesU;
curve.snr_mrt = snr_mrt;
curve.snr_nsp = snr_nsp;
curve.rate_mrt = rate_mrt;
curve.rate_nsp = rate_nsp;
curve.U_list = U_list;
curve.snr_mrt_u = snr_mrt_u;
curve.snr_nsp_u = snr_nsp_u;

fprintf('\n================ 实验三：空间自由度 ================\n');
fprintf('(a) 天线数扫描 (U=%d)\n', cfg.U);
fprintf('  N = ');
fprintf('%8d', N_list);
fprintf('\n  照射比(dB) MRT = ');
fprintf('%8.2f', 10*log10(max(snr_mrt, 1e-12)));
fprintf('\n  照射比(dB) NSP = ');
fprintf('%8.2f', 10*log10(max(snr_nsp, 1e-12)));
fprintf('\n  NSP 感知损失(dB) = ');
fprintf('%8.2f', 10*log10(max(snr_mrt, 1e-12)) - 10*log10(max(snr_nsp, 1e-12)));
fprintf('\n');
fprintf('(b) 用户数扫描 (N=%d)\n', cfg.N);
fprintf('  U = ');
fprintf('%8d', U_list);
fprintf('\n  照射比(dB) MRT = ');
fprintf('%8.2f', 10*log10(max(snr_mrt_u, 1e-12)));
fprintf('\n  照射比(dB) NSP = ');
fprintf('%8.2f', 10*log10(max(snr_nsp_u, 1e-12)));
fprintf('\n\n');

% ---------------- 绘图 ----------------
figdir = ensure_fig_dir(cfg);
fig = figure('Position', [60 60 1680 520], 'Color', 'w');

subplot(1, 3, 1);
plot(N_list, 10*log10(max(snr_mrt, 1e-12)), '-o', 'LineWidth', 1.8, 'MarkerSize', 6);
hold on;
plot(N_list, 10*log10(max(snr_nsp, 1e-12)), '-s', 'LineWidth', 1.8, 'MarkerSize', 6);
hold off;
xlabel('每个 AP 的天线数 N');
ylabel('照射比 (dB)');
title(sprintf('天线数扫描 (U=%d)', cfg.U));
legend('感知 MRT', '感知 零空间投影', 'Location', 'southeast');
grid on;

subplot(1, 3, 2);
plot(U_list, 10*log10(max(snr_mrt_u, 1e-12)), '-o', 'LineWidth', 1.8, 'MarkerSize', 6);
hold on;
plot(U_list, 10*log10(max(snr_nsp_u, 1e-12)), '-s', 'LineWidth', 1.8, 'MarkerSize', 6);
hold off;
xlabel('用户数 U');
ylabel('照射比 (dB)');
title(sprintf('用户数扫描 (N=%d)', cfg.N));
legend('感知 MRT', '感知 零空间投影', 'Location', 'southwest');
grid on;
xlim([1 max(U_list)]);

subplot(1, 3, 3);
plot(N_list, rate_mrt, '-o', 'LineWidth', 1.8, 'MarkerSize', 6);
hold on;
plot(N_list, rate_nsp, '-s', 'LineWidth', 1.8, 'MarkerSize', 6);
hold off;
xlabel('每个 AP 的天线数 N');
ylabel('通信和速率 (bps/Hz)');
title('天线数对通信性能的影响');
legend('感知 MRT', '感知 零空间投影', 'Location', 'southeast');
grid on;

export_panel(fig,figdir,'exp3_antenna_scaling');
fprintf('图已保存: %s\n\n', fullfile(figdir, 'exp3_antenna_scaling.png'));
end

%--------------------------------------------------------------------------
function s = mk(comm, sens, name)
s = struct('comm', comm, 'sens', sens, 'scope', 'local', 'name', name);
end
