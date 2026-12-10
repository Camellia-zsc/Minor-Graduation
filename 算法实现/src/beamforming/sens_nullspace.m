function [F, info] = sens_nullspace(H, Asens, P, alpha)
%SENS_NULLSPACE  感知波束的零空间投影（Null-Space Projection, NSP）。
%
%   [F, info] = SENS_NULLSPACE(H, Asens, P, alpha)
%
%   H     : M x N x U 通信信道
%   Asens : M x N x V 目标导向矢量（模长为 1）
%   P     : 感知功率预算（标量或 1 x M）
%   alpha : 投影正则化，0（默认）表示严格投影；>0 时允许少量泄漏
%
%   F     : M x N x V 感知波束矩阵
%
%   原理
%   记 AP m 的本地通信信道矩阵 Hm (N x U)。希望感知波束 f 满足
%
%                   Hm^H f = 0
%
%   即该 AP 朝感知目标辐射时，对所有通信用户的空间泄漏严格为零。
%   把 Hm 的列空间正交补上的投影矩阵记作
%
%                   Q = I - Hm (Hm^H Hm)^{-1} Hm^H
%
%   （Q 为 Hm 列空间的正交投影补，满足 Q = Q^H = Q^2 且 Hm^H Q = 0）。
%   于是把原始感知波束 a（目标导向矢量）投影进去：
%
%                   f = Q a
%
%   直接得到 Hm^H f = 0，感知泄漏被彻底消除。
%
%   代价：零空间维数为 N - rank(Hm)。当用户数接近或超过天线数时，
%   零空间消失，投影后感知波束被压成零向量，感知能力丧失。
%   这正是零空间方案的根本约束。
%
%   alpha > 0 时使用软投影
%                   Q = I - Hm (Hm^H Hm + alpha I)^{-1} Hm^H
%   Q 不再是幂等投影，泄漏约为 O(alpha)，但对病态信道更稳健。
%
%   数值实现
%   严格投影用 SVD 取 Hm 列空间的标准正交基 V，Q = I - V V^H；
%   正则化投影用 Cholesky，Q = I - Vc Vc^H，Vc = Hm / chol(Hm^H Hm + alpha I)。

if nargin < 4 || isempty(alpha)
    alpha = 0;
end

[M, N, U] = size(H);
V = size(Asens, 3);
F = zeros(M, N, V);
info.null_dim = zeros(M, 1);
info.degenerate = false(M, V);

for m = 1:M
    Hm = reshape(H(m, :, :), N, U);

    if alpha > 0
        G = Hm' * Hm + alpha * eye(U);
        Rc = chol(G);
        Vc = Hm / Rc;
        Q = eye(N) - Vc * Vc';
    else
        [Ub, S, ~] = svd(Hm, 'econ');
        s = diag(S);
        smax = max(s);
        if smax == 0
            Vb = zeros(N, 0);
        else
            keep = s > max(size(Hm)) * eps(smax);
            Vb = Ub(:, keep);          % 列空间的标准正交基（N x rank）
        end
        Q = eye(N) - Vb * Vb';
        info.null_dim(m) = N - size(Vb, 1);
    end

    for v = 1:V
        av = reshape(Asens(m, :, v), N, 1);
        fv = Q * av;
        nf = norm(fv);
        if nf < 1e-10
            % 零空间不存在（或目标方向完全落在通信子空间内），感知波束被清零
            F(m, :, v) = zeros(1, N);
            info.degenerate(m, v) = true;
        else
            F(m, :, v) = (fv / nf).';
        end
    end
end

F = normalize_ap_power(F, P);

info.type = 'sens_nullspace';
info.alpha = alpha;
if any(info.degenerate(:))
    info.note = '存在零空间退化的 (AP, 目标) 组合，感知波束被清零。';
else
    info.note = '感知波束对所有通信用户的空间泄漏严格为零。';
end
end
