function [P, grid] = beampattern(beams, grid_deg, N, d_over_lambda)
%BEAMPATTERN  计算发射波束图（辐射方向图）。
%
%   [P, grid] = BEAMPATTERN(beams, grid_deg, N, d_over_lambda)
%
%   beams : M x N x S，某 AP 上的一组波束（S 个数据流）
%   grid_deg : 扫描角度（度，1 x G）
%   N     : 天线数
%   d_over_lambda : 天线间距 / 波长
%
%   P     : 1 x G，多 AP 叠加后的总辐射功率图
%   grid  : 1 x G 角度
%
%   原理
%   沿角度 theta 发射的单位功率增益为
%
%       P(theta) = sum_s |a(theta)^H f_s|^2
%
%   多 AP 协作时，用户/目标方向上的总增益是各 AP 贡献的相干叠加，
%   因此需要把各 AP 的波束合并后再计算，而不是把各 AP 的功率图相加。

if nargin < 4 || isempty(d_over_lambda)
    d_over_lambda = 0.5;
end

grid_deg = grid_deg(:).';
grid = grid_deg;
A = steer_ula(deg2rad(grid_deg), N, d_over_lambda);    % N x G

[M, ~, S] = size(beams);
P = zeros(1, numel(grid));

for m = 1:M
    Fm = reshape(beams(m, :, :), N, S);
    for s = 1:S
        fs = reshape(Fm(:, s), N, 1);
        P = P + (abs(A' * fs).^2).';  % 跨 AP 相干叠加
    end
end
end
