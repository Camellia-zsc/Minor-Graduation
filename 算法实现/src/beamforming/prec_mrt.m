function [F, info] = prec_mrt(H, P)
%PREC_MRT  最大比传输（Matched Filter / Maximum Ratio Transmission）预编码。
%
%   [F, info] = PREC_MRT(H, P)
%
%   H : M x N x U 通信信道
%   P : 通信总功率预算（标量或 1 x M，逐 AP）
%
%   F : M x N x U 波束矩阵
%
%   原理
%   MRT 让波束与信道同相对齐：
%
%                 f_{m,u} = sqrt(p_{m,u}) * h_{m,u} / ||h_{m,u}||
%
%   此时 |h^H f|^2 / ||f||^2 = ||h||^2，是单位功率下能取得的最大信道增益，
%   等价于最大化阵列增益（array gain）。
%
%   特点
%     + 实现最简单，单用户时即为最优；
%     + 不抑制其他用户的干扰，也不感知其他用户的存在；
%     + 在 cell-free 系统中，各 AP 独立按本地信道对齐，
%       用户端收到的是各 AP 贡献的相干叠加。

[M, N, U] = size(H);
F = zeros(M, N, U);

for m = 1:M
    for u = 1:U
        hu = reshape(H(m, :, u), 1, N);
        nh = norm(hu);
        if nh > 0
            F(m, :, u) = hu / nh;
        end
    end
end

% 归一化到功率预算：MRT 各用户功率相同，per-AP 总功率 = P
F = normalize_ap_power(F, P);

info.type = 'mrt';
info.note = '各 AP 独立按本地信道做匹配滤波，无干扰抑制能力。';
end
