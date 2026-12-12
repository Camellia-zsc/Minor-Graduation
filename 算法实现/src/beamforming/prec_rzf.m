function [F, info] = prec_rzf(H, P, kappa, scope, power_mode)
%PREC_RZF  正则化迫零（Regularized Zero-Forcing）通信预编码。
%
%   [F, info] = PREC_RZF(H, P, kappa, scope)
%
%   H     : M x N x U 通信信道
%   P     : 通信功率预算（标量或 1 x M）
%   kappa : 无量纲正则化系数，通常取 U*sigma_u2/P_comm_ap
%           （Bjornson 等 "Foundations of User-Centric Cell-Free Massive
%             MIMO" 中的标准取法）
%   scope : 'local'（默认）| 'global'
%
%   F     : M x N x U 波束矩阵
%
%   原理
%   在 ZF 的 Gram 矩阵上加一个正则项：
%
%                   Fm = Hm (Hm^H Hm + alpha I)^{-1}
%
%   严格 ZF 要求 Hm^H Hm 可逆。当用户信道接近相关或天线数不足时，
%   ZF 需要的发射功率趋于无穷（噪声放大）。加入 alpha 后：
%
%     - 用户间干扰从 0 变成 O(alpha)，换来噪声不再被无限放大；
%     - 在低信噪比、强多径、CSI 有限精度的实际系统中更稳健。
%
%   alpha 的量纲处理
%   alpha 与 ||h||^2 同量纲才有物理意义。代码在每个 AP 上取
%
%                   alpha_m = kappa * mean_u( ||h_{m,u}||^2 )
%
%   使 kappa 保持无量纲，从而 kappa = U*sigma_u2/P_comm_ap 可直接沿用
%   文献中的取值而不受路径损耗尺度的影响。
%
%   功率分配
%   默认逐流等功率。total 模式仅缩放整体，保留列之间原始功率比。

if nargin < 3 || isempty(kappa)
    error('prec_rzf:kappa', '请显式给出 kappa（或在 run_scheme 中自动计算）。');
end
if nargin < 4 || isempty(scope)
    scope = 'local';
end
if nargin < 5 || isempty(power_mode)
    power_mode = 'equal';
end

[M, N, U] = size(H);
validateattributes(kappa,{'numeric'},{'scalar','finite','real','nonnegative'});
if strcmpi(scope,'global')
    Hs = reshape(permute(H,[2 1 3]),N*M,U);
    alpha = kappa*mean(sum(abs(Hs).^2,1));
    [F, info] = prec_zf(H,P,alpha,'global',power_mode);
    info.type = 'rzf';
    info.kappa = kappa;
    return
end
alpha = zeros(M, 1);
for m = 1:M
    Hm = reshape(H(m, :, :), N, U);
    nh2 = sum(abs(Hm).^2, 1);            % 每个用户的 ||h||^2
    nh2 = nh2(nh2 > 0);
    if isempty(nh2)
        alpha(m) = 0;
    else
        alpha(m) = kappa * mean(nh2);
    end
end

% 逐 AP 求解（各 AP 的 alpha 不同），G = Hm^H Hm + alpha I
F = zeros(M, N, U);
for m = 1:M
    Hm = reshape(H(m, :, :), N, U);
    if alpha(m) == 0
        F(m,:,:) = reshape(pinv(Hm'),[1 N U]);
        continue
    end
    G = Hm' * Hm + alpha(m) * eye(U);
    Rc = chol(G);
    W = (Hm / Rc) / Rc';                % = Hm * (Hm^H Hm + alpha I)^{-1}
    F(m, :, :) = reshape(W, [1 N U]);
end

if strcmpi(scope, 'local')
    F = normalize_ap_power(F, P, power_mode);
else
    error('prec_rzf:scope', 'scope 只能是 ''local'' 或 ''global''。');
end

info.type  = 'rzf';
info.scope = scope;
info.kappa = kappa;
info.alpha = alpha;
info.power_mode = power_mode;
end
