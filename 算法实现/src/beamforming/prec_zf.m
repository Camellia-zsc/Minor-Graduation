function [F, info] = prec_zf(H, P, alpha, scope, power_mode)
%PREC_ZF  迫零（Zero-Forcing）通信预编码。
%
%   [F, info] = PREC_ZF(H, P, alpha, scope)
%
%   H      : M x N x U 通信信道
%   P      : 通信功率预算（标量表示逐 AP 相同，或 1 x M 逐 AP 指定）
%   alpha  : 正则化因子，0 表示严格 ZF，>0 时退化为正则化迫零
%   scope  : 'local'（默认，逐 AP 本地预编码）| 'global'（虚拟阵列整体预编码）
%
%   F      : M x N x U 波束矩阵
%
%   原理
%   记 AP m 的本地信道矩阵 Hm = [h_{m,1}, ..., h_{m,U}] (N x U)，希望
%   波束矩阵 Fm (N x U) 满足
%
%                   Hm^H Fm = I_U
%
%   即发往用户 u 的波束在用户 v (v≠u) 处严格为零。严格 ZF 的闭式解为
%
%                   Fm = Hm (Hm^H Hm)^{-1}
%
%   加正则化后
%
%                   Fm = Hm (Hm^H Hm + alpha I)^{-1}
%
%   此时干扰不再严格为零，而是被压到 O(alpha) 量级，换来噪声不被放大。
%
%   两种 scope 的取舍
%     'local' : 每个 AP 只用自己的本地信道做迫零，可配合 per-AP 功率约束，
%               符合 cell-free 的分布式实现习惯；由于每个 AP 各自置零，
%               用户端相干叠加后的干扰同样为零。
%     'global': 把 M 个 AP 的天线拼成 M*N 的"虚拟阵列"统一做迫零，
%               对应 Demirhan & Alkhateeb (arXiv:2301.11328) 参考代码中的
%               紧凑模型。此时约束的是全网总功率，各 AP 实际功率不再相等。
%
%   数值实现
%   严格 ZF 用 SVD 求解并按奇异值截断，避免 Hm^H Hm 病态时的数值爆炸；
%   正则化版本用 Cholesky 分解求解 (Hc'*Hc + alpha I)^{-1} Hc。

if nargin < 3 || isempty(alpha)
    alpha = 0;
end
if nargin < 4 || isempty(scope)
    scope = 'local';
end
if nargin < 5 || isempty(power_mode)
    power_mode = 'equal';
end

[M, N, U] = size(H);

switch lower(scope)
    case 'local'
        F = zeros(M, N, U);
        info.rank = zeros(M, 1);
        for m = 1:M
            Hm = reshape(H(m, :, :), N, U);        % N x U
            [W, r] = local_zf(Hm, alpha);
            F(m, :, :) = reshape(W, [1 N U]);
            info.rank(m) = r;
        end
        % per-AP 功率约束：逐列（逐用户）等功率，不破坏正交零陷
        F = normalize_ap_power(F, P, power_mode);

    case 'global'
        Hstack = zeros(M*N, U);
        for m = 1:M
            rows = (m-1)*N + (1:N);
            for u = 1:U
                Hstack(rows, u) = reshape(H(m, :, u), N, 1);
            end
        end
        [W, r] = local_zf(Hstack, alpha);
        F = zeros(M, N, U);
        for m = 1:M
            rows = (m-1)*N + (1:N);
            for u = 1:U
                F(m, :, u) = reshape(W(rows, u), 1, N);
            end
        end
        % 全网总功率约束（全局缩放标量，保持虚拟阵列的相对结构）
        P = P(:).';
        if isscalar(P), P = repmat(P,1,M); end
        F = F .* sqrt(sum(P) / max(sum(abs(F(:)).^2),realmin));
        info.rank = r;

    otherwise
        error('prec_zf:scope', 'scope 只能是 ''local'' 或 ''global''。');
end

info.type  = 'zf';
info.scope = scope;
info.alpha = alpha;
info.power_mode = power_mode;
end

%--------------------------------------------------------------------------
function [W, rank] = local_zf(Hm, alpha)
N = size(Hm, 1);
U = size(Hm, 2);

if alpha > 0
    % 正则化：Cholesky 求解，数值稳定
    G = Hm' * Hm + alpha * eye(U);
    Rc = chol(G);
    W = (Hm / Rc) / Rc';          % = Hm * (Hm^H Hm + alpha I)^{-1}
    rank = U;
else
    % 严格 ZF：SVD 求解并截断数值零空间
    % 注意 MATLAB 的第三个输出是 V 本身，分解写成 Hm = Us*S*Vh'，
    % 因此 ZF 解为 W = Us*diag(1/s)*Vh'。
    [Us, S, Vh] = svd(Hm, 'econ');
    s = diag(S(:,1:min(N,U)));
    smax = max(s);
    if smax == 0
        W = zeros(N, U);
        rank = 0;
        return;
    end
    keep = s > max(size(Hm)) * eps(smax);
    rank = sum(keep);
    % W = Us * diag(1/s) * Vh'，满足 Hm^H W = Vh*Vh' = I
    % 注意：1./s(keep) 取转置后成为行向量 (1 x r)，隐式扩展才会作用在
    % Us 的列上；若保持列向量，缩放会落到行上，零陷随之失效。
    W = (Us(:, keep) .* (1./s(keep)).') * Vh(:, keep)';
end
end
