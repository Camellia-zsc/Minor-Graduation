function [fig,curve] = exp5_beampattern(cfg)
%EXP5_BEAMPATTERN  实验五：发射波束图对比。
%
%   回答的问题：从波束图上直观看出三种方法在空间上的行为差异。
%
%   预期现象
%     - 感知 MRT：目标方向出现主瓣，但在用户方向也有明显旁瓣，
%       这些旁瓣就是干扰通信用户的泄漏来源；
%     - 通信 ZF 在满列秩时抑制其它用户流，RZF 允许残差；
%     - 纯视距下的感知严格投影在用户方向形成零陷。多径下
%       与通信信道正交不等于在几何方向图上处处为零。
%
%   角度约定
%   本项目采用 ULA 端射约定 a_n = exp(1j*2*pi*(d/lambda)*n*cos(theta))，
%   波束图只依赖 cos(theta)，因此 theta 与 -theta 等价，
%   完整的角度区间是 [0, 180] 度。画图时必须用这个区间。

if nargin < 1
    cfg = default_params();
end
setup_paths();
rng(cfg.rng_seed);

cfg.channel_type = 'los';
topo = deploy_topology(cfg);
[H, A] = build_channel(cfg, topo);

schemes = [ ...
    mk('mrt', 'mrt',  'Comm MRT + Sens MRT'), ...
    mk('zf',  'mrt',  'Comm ZF + Sens MRT'), ...
    mk('rzf', 'mrt',  'Comm RZF + Sens MRT'), ...
    mk('rzf', 'null', 'Comm RZF + Sens NSP')];

ang_grid = 0:0.5:180;
P = zeros(numel(schemes), numel(ang_grid));
for s = 1:numel(schemes)
    res = run_scheme(cfg, H, A, schemes(s));
    beams = combine_streams(res.Fcomm, res.Fsens);
    P(s, :) = beampattern(beams, ang_grid, cfg.N, cfg.d_over_lambda);
    P(s, :) = P(s, :) / max(P(s, :));
end

% 方向标记（相对 AP1 的等效角）
ue_ang = zeros(cfg.U, 1);
for u = 1:cfg.U
    d = topo.ue_pos(:, u) - topo.ap_pos(:, 1);
    ue_ang(u) = rad2deg(ula_angle_map(atan2(d(2), d(1))));
end
d = topo.target_pos(:, 1) - topo.ap_pos(:, 1);
tgt_ang = rad2deg(ula_angle_map(atan2(d(2), d(1))));

figdir = ensure_fig_dir(cfg);
fig = figure('Position', [80 80 1360 520], 'Color', 'w');

subplot(1, 2, 1);
hold on;
for s = 1:numel(schemes)
    plot(ang_grid, 10*log10(max(P(s, :), 1e-6)), 'LineWidth', 1.8, ...
        'DisplayName', schemes(s).name);
end
for u = 1:cfg.U
    xline(ue_ang(u), '--', 'Color', [0.45 0.65 0.25], 'LineWidth', 1.0, ...
        'HandleVisibility', 'off');
end
xline(tgt_ang, '-', 'Color', [0.85 0.33 0.10], 'LineWidth', 1.6, 'HandleVisibility', 'off');
hold off;
xlabel('等效方位角 (deg)');
ylabel('归一化增益 (dB)');
title(sprintf('各站方向图功率和 (M=%d, N=%d)', cfg.M, cfg.N));
legend('Location', 'southwest');
grid on;
ylim([-30 2]);

% AP1 的局部感知波束图：直观展示零空间投影在用户方向压出的零陷
% 注意这里只画感知波束、不含通信波束，否则通信分量的贡献会把零陷盖住。
subplot(1, 2, 2);
res_mrt = run_scheme(cfg, H, A, mk('rzf', 'mrt',  'mrt'));
res_nsp = run_scheme(cfg, H, A, mk('rzf', 'null', 'nsp'));
P1 = beampattern(res_mrt.Fsens(1, :, :), ang_grid, cfg.N, cfg.d_over_lambda);
P2 = beampattern(res_nsp.Fsens(1, :, :), ang_grid, cfg.N, cfg.d_over_lambda);
plot(ang_grid, 10*log10(max(P1/max(P1), 1e-6)), 'LineWidth', 1.8, 'DisplayName', '感知 MRT');
hold on;
plot(ang_grid, 10*log10(max(P2/max(P1), 1e-6)), 'LineWidth', 1.8, 'DisplayName', '感知 零空间投影');
for u = 1:cfg.U
    xline(ue_ang(u), '--', 'Color', [0.45 0.65 0.25], 'LineWidth', 1.0, ...
        'HandleVisibility', 'off');
end
xline(tgt_ang, '-', 'Color', [0.85 0.33 0.10], 'LineWidth', 1.6, 'HandleVisibility', 'off');
hold off;
xlabel('等效方位角 (deg)');
ylabel('归一化增益 (dB)');
title('AP1 感知波束图：绿色虚线为用户方向');
legend('Location', 'southwest');
grid on;
ylim([-30 2]);

curve = struct('angles',ang_grid,'total',P,'mrt',P1,'nsp',P2,'userAngles',ue_ang,'targetAngle',tgt_ang);
export_panel(fig,figdir,'exp5_beampattern');
fprintf('\n图已保存: %s\n\n', fullfile(figdir, 'exp5_beampattern.png'));
end

%--------------------------------------------------------------------------
function beams = combine_streams(Fcomm, Fsens)
% 把通信流与感知流拼成同一个 M x N x S 数组
[M, N, U] = size(Fcomm);
V = size(Fsens, 3);
beams = zeros(M, N, U + V);
beams(:, :, 1:U) = Fcomm;
beams(:, :, U+1:end) = Fsens;
end

%--------------------------------------------------------------------------
function s = mk(comm, sens, name)
s = struct('comm', comm, 'sens', sens, 'scope', 'local', 'name', name);
end
