function [fig,curve] = exp0_topology(cfg)
%EXP0_TOPOLOGY  实验零：系统拓扑与信道模型可视化。
%
%   这一组图是论文里"系统模型"一节的配图：
%     (a) Cell-free 部署拓扑：AP 均匀分布在服务区边缘，用户与目标随机分布；
%     (b) 通信信道增益 |h_{m,u}|^2 热力图（AP x 用户），展示路径损耗的空间分布；
%     (c) 三种信道模型（LoS / Rician / i.i.d.）下五种方案的和速率对比，
%         比较不同信道模型下的排序及变化。

if nargin < 1
    cfg = default_params();
end
setup_paths();
rng(cfg.rng_seed);

topo = deploy_topology(cfg);
[H, A] = build_channel(cfg, topo);

figdir = ensure_fig_dir(cfg);
fig = figure('Position', [60 60 1680 520], 'Color', 'w');

% ---------------- (a) 拓扑部署图 ----------------
subplot(1, 3, 1);
hold on;
ap_circle = linspace(0, 2*pi, 200);
plot(cfg.ap_radius*cos(ap_circle), cfg.ap_radius*sin(ap_circle), '--', ...
    'Color', [0.6 0.6 0.6], 'LineWidth', 1, 'HandleVisibility', 'off');
area_circle = linspace(0, 2*pi, 200);
plot(cfg.area_radius*cos(area_circle), cfg.area_radius*sin(area_circle), ':', ...
    'Color', [0.8 0.8 0.8], 'LineWidth', 1, 'HandleVisibility', 'off');

for u = 1:cfg.U
    plot([topo.ap_pos(1, 1), topo.ue_pos(1, u)], [topo.ap_pos(2, 1), topo.ue_pos(2, u)], ...
        '-', 'Color', [0.3 0.5 0.85], 'LineWidth', 0.8, 'HandleVisibility', 'off');
end
for v = 1:cfg.V
    plot([topo.ap_pos(1, 1), topo.target_pos(1, v)], [topo.ap_pos(2, 1), topo.target_pos(2, v)], ...
        '-', 'Color', [0.9 0.4 0.15], 'LineWidth', 1.4, 'HandleVisibility', 'off');
end
plot(topo.ap_pos(1, :), topo.ap_pos(2, :), '^', 'MarkerSize', 11, ...
    'MarkerFaceColor', [0.2 0.5 0.2], 'MarkerEdgeColor', 'k', 'DisplayName', 'AP');
plot(topo.ue_pos(1, :), topo.ue_pos(2, :), 'o', 'MarkerSize', 9, ...
    'MarkerFaceColor', [0.3 0.5 0.95], 'MarkerEdgeColor', 'k', 'DisplayName', '用户');
plot(topo.target_pos(1, :), topo.target_pos(2, :), '*', 'MarkerSize', 18, ...
    'MarkerFaceColor', [0.95 0.45 0.1], 'MarkerEdgeColor', 'k', 'DisplayName', '感知目标');
hold off;
axis equal;
xlim([-cfg.area_radius*1.1 cfg.area_radius*1.1]);
ylim([-cfg.area_radius*1.1 cfg.area_radius*1.1]);
grid on;
xlabel('x (m)');
ylabel('y (m)');
title(sprintf('(a) Cell-free 部署 (M=%d, U=%d, V=%d)', cfg.M, cfg.U, cfg.V));
legend('Location', 'best');

% ---------------- (b) 信道增益热力图 ----------------
subplot(1, 3, 2);
gain = zeros(cfg.M, cfg.U);
for m = 1:cfg.M
    for u = 1:cfg.U
        gain(m, u) = sum(abs(reshape(H(m, :, u), 1, [])).^2);
    end
end
imagesc(1:cfg.U, 1:cfg.M, 10*log10(max(gain, 1e-12)));
set(gca, 'YDir', 'normal');
set(gca, 'XTick', 1:cfg.U, 'YTick', 1:cfg.M);
colorbar;
xlabel('用户编号');
ylabel('AP 编号');
title('(b) 信道增益 |h|^2 (dB)');

% ---------------- (c) 三种信道模型下的方案对比 ----------------
subplot(1, 3, 3);
schemes = struct('comm', {}, 'sens', {}, 'scope', {}, 'name', {});
schemes(1) = mk('mrt', 'mrt',  'MRT+MRT');
schemes(2) = mk('zf',  'mrt',  'ZF+MRT');
schemes(3) = mk('rzf', 'mrt',  'RZF+MRT');
schemes(4) = mk('zf',  'null', 'ZF+NSP');
schemes(5) = mk('rzf', 'null', 'RZF+NSP');

types = {'los', 'rician', 'iid'};
labels = {'LoS', 'Rician', 'i.i.d.'};
n_tri = cfg.n_trials;
samples = zeros(n_tri,numel(types),numel(schemes));
rate_mat = zeros(numel(types), numel(schemes));

for k = 1:numel(types)
    c = cfg;
    c.channel_type = types{k};
    rng(cfg.rng_seed);
    acc = zeros(1, numel(schemes));
    for t = 1:n_tri
        rng(cfg.rng_seed+t);
        t2 = deploy_topology(c);
        [H2, A2] = build_channel(c, t2);
        for s = 1:numel(schemes)
            res = run_scheme(c, H2, A2, schemes(s));
            acc(s) = acc(s) + res.comm.sum_rate;
            samples(t,k,s) = res.comm.sum_rate;
        end
    end
    rate_mat(k, :) = acc / n_tri;
end

bar(rate_mat);
set(gca, 'XTickLabel', labels, 'FontSize', 10);
legend({schemes.name}, 'Location', 'southoutside', 'NumColumns',3, 'FontSize', 8);
ylabel('通信和速率 (bps/Hz)');
title('(c) 信道模型对方案对比的影响');
grid on;

curve = struct('topo',topo,'gain',gain,'rate',rate_mat,'samples',samples);
export_panel(fig,figdir,'exp0_topology');
fprintf('\n图已保存: %s\n\n', fullfile(figdir, 'exp0_topology.png'));
end

%--------------------------------------------------------------------------
function s = mk(comm, sens, name)
s = struct('comm', comm, 'sens', sens, 'scope', 'local', 'name', name);
end
