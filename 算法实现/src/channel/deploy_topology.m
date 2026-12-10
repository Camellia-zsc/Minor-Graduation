function topo = deploy_topology(p)
%DEPLOY_TOPOLOGY  生成 Cell-free 拓扑：AP、用户、感知目标的位置。
%
%   AP 均匀分布在半径 p.ap_radius 的圆周上；用户与目标随机分布在半径
%   p.area_radius 的圆内，并强制最小间距，避免信道完全重合的退化情形。

M = p.M;  U = p.U;  V = p.V;

% AP：圆周上均匀分布
ap_angle = 2*pi*(0:M-1)/M + (pi/4) + 0.05*randn(1, M);
topo.ap_pos = [p.ap_radius*cos(ap_angle); p.ap_radius*sin(ap_angle)];   % 2 x M

% 用户与目标：圆内均匀随机，带最小间距约束
pts = zeros(2, 0);
while size(pts, 2) < U + V
    r = p.area_radius * sqrt(rand(1, 400));
    th = 2*pi*rand(1, 400);
    cand = [r.*cos(th); r.*sin(th)];
    for k = 1:size(cand, 2)
        if isempty(pts) || all(sqrt(sum((pts - cand(:, k)).^2, 1)) > 15)
            pts = [pts, cand(:, k)];
        end
        if size(pts, 2) >= U + V
            break;
        end
    end
end

topo.ue_pos = pts(:, 1:U);
topo.target_pos = pts(:, U+1:U+V);
end
