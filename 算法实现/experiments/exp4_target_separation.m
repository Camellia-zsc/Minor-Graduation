function [curve, fig] = exp4_target_separation(cfg)
%EXP4_TARGET_SEPARATION  实验四：感知目标与通信用户的角度间隔的影响。
%
%   回答的问题：零空间投影什么时候会失效？
%
%   机理
%   感知波束被投影到通信信道 Hm 的零空间里。当目标方向正好落在某个
%   通信用户的方向上时，导向矢量 a_{m,v} 完全落在 Hm 的列空间内，
%   投影后被彻底清零，感知能力归零；反之目标离用户越远，
%   投影后残留的目标方向分量越多，感知性能越好。
%
%   做法
%     退化为单 AP 场景（排除其它 AP 的干扰，使局部效应清晰可辨）：
%     用户放在等效角 0 / 25 / 155 度，感知目标从 27 度扫到 85 度，
%     与 25 度处用户的间隔从 2 度增加到 60 度。
%
%   预期结论
%     间隔小 -> NSP 照射比 急剧下降，MRT 保持高位；
%     间隔大 -> NSP 逐渐追上 MRT；
%     同时 NSP 的通信速率始终不劣于 MRT（因为它把感知泄漏清零了）。

if nargin < 1
    cfg = default_params();
end
setup_paths();
rng(cfg.rng_seed);

c = cfg;
c.M = 1;            % 单 AP，使零空间的局部效应清晰可辨
c.N = 16;
c.U = 3;
c.V = 1;

user_ang = [0 25 155];      % 用户等效角（度）
user_rad = 60;
tgt_rad  = 90;
seps = 2:2:60;              % 目标与 25 度用户的角度间隔

n_tri = cfg.n_trials;
samples = zeros(n_tri,numel(seps),4);
snr_mrt = zeros(numel(seps), 1);
snr_nsp = zeros(numel(seps), 1);
rate_mrt = zeros(numel(seps), 1);
rate_nsp = zeros(numel(seps), 1);

for i = 1:numel(seps)
    acc = zeros(1, 4);
    for t = 1:n_tri
        rng(cfg.rng_seed+t);
        topo = make_topo(user_ang, user_rad, 25 + seps(i), tgt_rad);
        [H, A] = build_channel(c, topo);
        r1 = run_scheme(c, H, A, mk('rzf', 'mrt',  'mrt'));
        r2 = run_scheme(c, H, A, mk('rzf', 'null', 'nsp'));
        samples(t,i,:) = [r1.sensing.snr_total(1) r2.sensing.snr_total(1) r1.comm.sum_rate r2.comm.sum_rate];
        acc = acc + [r1.sensing.snr_total(1), r2.sensing.snr_total(1), ...
                     r1.comm.sum_rate, r2.comm.sum_rate];
    end
    acc = acc / n_tri;
    snr_mrt(i) = acc(1);
    snr_nsp(i) = acc(2);
    rate_mrt(i) = acc(3);
    rate_nsp(i) = acc(4);
end

curve = struct();
curve.seps = seps;
curve.samples = samples;
curve.snr_mrt = snr_mrt;
curve.snr_nsp = snr_nsp;
curve.rate_mrt = rate_mrt;
curve.rate_nsp = rate_nsp;

fprintf('\n================ 实验四：目标-用户角度间隔 ================\n');
fprintf('单 AP 场景, N=%d, U=%d\n', c.N, c.U);
fprintf('  间隔(deg) = ');
fprintf('%7.0f', seps(1:3:end));
fprintf('\n  照射比(dB) MRT = ');
fprintf('%7.2f', 10*log10(max(snr_mrt(1:3:end), 1e-12)));
fprintf('\n  照射比(dB) NSP = ');
fprintf('%7.2f', 10*log10(max(snr_nsp(1:3:end), 1e-12)));
fprintf('\n  和速率      MRT = ');
fprintf('%7.3f', rate_mrt(1:3:end));
fprintf('\n  和速率      NSP = ');
fprintf('%7.3f', rate_nsp(1:3:end));
fprintf('\n\n');

% ---------------- 绘图 ----------------
figdir = ensure_fig_dir(cfg);
fig = figure('Position', [60 60 1680 520], 'Color', 'w');

subplot(1, 3, 1);
plot(seps, 10*log10(max(snr_mrt, 1e-12)), '-o', 'LineWidth', 1.8, 'MarkerSize', 5);
hold on;
plot(seps, 10*log10(max(snr_nsp, 1e-12)), '-s', 'LineWidth', 1.8, 'MarkerSize', 5);
hold off;
xlabel('目标与最近用户的角度间隔 (deg)');
ylabel('照射比 (dB)');
title('用户邻近方向的照射损失');
legend('感知 MRT', '感知 零空间投影', 'Location', 'best');
grid on;

subplot(1, 3, 2);
plot(seps, rate_mrt, '-o', 'LineWidth', 1.8, 'MarkerSize', 5);
hold on;
plot(seps, rate_nsp, '-s', 'LineWidth', 1.8, 'MarkerSize', 5);
hold off;
xlabel('目标与最近用户的角度间隔 (deg)');
ylabel('通信和速率 (bps/Hz)');
title('通信和速率随角度间隔的变化');
legend('感知 MRT', '感知 零空间投影', 'Location', 'southeast');
grid on;

subplot(1, 3, 3);
yyaxis left
plot(seps, 10*log10(max(snr_nsp, 1e-12)) - 10*log10(max(snr_mrt, 1e-12)), ...
    '-o', 'LineWidth', 1.8, 'MarkerSize', 5);
ylabel('照射比变化 (dB)');
yyaxis right
plot(seps, rate_nsp - rate_mrt, '-s', 'LineWidth', 1.8, 'MarkerSize', 5);
hold off;
xlabel('目标与最近用户的角度间隔 (deg)');
ylabel('和速率变化 (bps/Hz)');
title('NSP 相对 MRT 的变化');
grid on;

export_panel(fig,figdir,'exp4_target_separation');
fprintf('图已保存: %s\n\n', fullfile(figdir, 'exp4_target_separation.png'));
end

%--------------------------------------------------------------------------
function topo = make_topo(user_ang, user_rad, tgt_ang, tgt_rad)
% 单 AP 拓扑：AP 在原点，用户与目标按给定极坐标放置
topo.ap_pos = [0; 0];
topo.ue_pos = [user_rad*cosd(user_ang); user_rad*sind(user_ang)];
topo.target_pos = [tgt_rad*cosd(tgt_ang); tgt_rad*sind(tgt_ang)];
end

%--------------------------------------------------------------------------
function s = mk(comm, sens, name)
s = struct('comm', comm, 'sens', sens, 'scope', 'local', 'name', name);
end
