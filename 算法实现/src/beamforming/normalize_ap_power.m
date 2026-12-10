function F = normalize_ap_power(F, P, mode)
%NORMALIZE_AP_POWER  把波束矩阵缩放到每个 AP 的功率预算。
%
%   F = NORMALIZE_AP_POWER(F, P, mode) 中 F 为 M x N x S，含义是
%   F(m,:,u) 为 AP m 发给用户 u 的波束向量（1 x N）。
%
%   P 可以是标量（所有 AP 同预算）或 1 x M 向量（逐 AP 预算）。
%   S = size(F,3) 是数据流个数（通信流或感知流）。
%
%   mode = 'equal'（默认）
%     每个 AP 内各数据流等功率，每个流拿 P(m)/S。
%     实现方式是逐列（逐流）归一化。对 ZF 而言逐列缩放不改变干扰零陷，
%     因此这个模式既保证了等功率分配，又完整保留了 ZF 的正交性。
%     这与 Demirhan & Alkhateeb 参考实现中的 beam_normalization 一致，
%     也是三种方法之间最公平的对比口径。
%
%   mode = 'total'
%     每个 AP 只用一个标量把总功率缩放到 P(m)，保留预编码器自身的
%     功率分布。ZF 的原始波束范数差异极大（trace(G^{-1}) 可能上百），
%     用这个模式时少数用户会吃掉整个 AP 的预算，导致有效信号被压垮，
%     结果明显失真。因此只在做敏感性分析时使用。
%
%   两种模式都只乘正实标量或逐列正实标量，不改变 ZF 的正交零陷结构。

if nargin < 3 || isempty(mode)
    mode = 'equal';
end

[M, N, U] = size(F);

P = P(:).';
if numel(P) == 1
    P = repmat(P, 1, M);
elseif numel(P) ~= M
    error('normalize_ap_power:powerSize', 'P 的长度必须是 1 或 M。');
end

for m = 1:M
    Fm = reshape(F(m, :, :), N, U);
    switch lower(mode)
        case 'equal'
            for s = 1:U
                nf = norm(Fm(:, s));
                if nf > 0
                    Fm(:, s) = Fm(:, s) * sqrt(P(m)/U) / nf;
                end
            end
        case 'total'
            tot = sum(abs(Fm(:)).^2);
            if tot > 0
                Fm = Fm * sqrt(P(m)/tot);
            end
        otherwise
            error('normalize_ap_power:mode', 'mode 只能是 ''equal'' 或 ''total''。');
    end
    F(m, :, :) = reshape(Fm, [1 N U]);
end
end
