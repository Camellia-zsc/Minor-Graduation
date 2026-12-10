function out = eval_comm(H, Fcomm, Fsens, sigma2)
%EVAL_COMM  通信侧性能评估（cell-free 相干叠加模型）。
%
%   out = EVAL_COMM(H, Fcomm, Fsens, sigma2)
%
%   H     : M x N x U 通信信道
%   Fcomm : M x N x U 通信波束
%   Fsens : M x N x V 感知波束
%   sigma2: 用户端噪声方差
%
%   用户 u 的接收信号（各 AP 相干叠加）
%
%     y_u = sum_m h_{m,u}^H f_{m,u} s_u
%           + sum_v sum_m h_{m,u}^H f_{m,v} s_v
%           + sum_t sum_m h_{m,u}^H f_{m,t} c_t
%           + n_u
%
%   SINR_u = |d_u|^2 / ( sum_{v≠u} |i_uv|^2 + sum_t |i_ut|^2 + sigma^2 )
%
%   其中 d_u, i_uv, i_ut 都是对所有 AP 的相干求和。这一点很重要：
%   干扰必须在 AP 维度上先相干求和、再取模平方，直接把各 AP 的功率
%   相加会低估干扰（因为各 AP 的干扰在用户端是相干叠加的）。
%
%   附加诊断量一：ZF 噪声放大因子（逐 AP）
%       kappa_{m,u} = ||h_{m,u}||^2 / |h_{m,u}^H f_{m,u}|^2
%   其中 f 用单位模版本计算。MRT 时恒等于 1；ZF 为了对其他用户置零，
%   必须牺牲有效信道增益，kappa > 1 即为经典的 "ZF 噪声放大"。
%
%   附加诊断量二：cell-free 相干合并效率（逐用户）
%       gain_ratio_u = ( |d_u|^2 / sum_m ||f_{m,u}||^2 ) / sum_m ||h_{m,u}||^2
%   取值在 (0, 1]，等于 1 表示各 AP 的贡献完全对齐（含功率配比在内）。

[M, N, U] = size(H);
V = size(Fsens, 3);

des      = zeros(U, 1);
interf_u = zeros(U, 1);
interf_s = zeros(U, 1);
pow_u    = zeros(U, 1);
norm_h2  = zeros(U, 1);

for u = 1:U
    d = 0;
    for m = 1:M
        hu = reshape(H(m, :, u), 1, N);
        d = d + sum(conj(hu) .* reshape(Fcomm(m, :, u), 1, N));
        pow_u(u)   = pow_u(u)   + sum(abs(reshape(Fcomm(m, :, u), 1, N)).^2);
        norm_h2(u) = norm_h2(u) + sum(abs(hu).^2);
    end
    des(u) = abs(d)^2;

    % 其他用户的干扰（先跨 AP 相干求和）
    for v = 1:U
        if v == u
            continue;
        end
        iv = 0;
        for m = 1:M
            hu = reshape(H(m, :, u), 1, N);
            iv = iv + sum(conj(hu) .* reshape(Fcomm(m, :, v), 1, N));
        end
        interf_u(u) = interf_u(u) + abs(iv)^2;
    end

    % 感知波束的泄漏
    for t = 1:V
        it = 0;
        for m = 1:M
            hu = reshape(H(m, :, u), 1, N);
            it = it + sum(conj(hu) .* reshape(Fsens(m, :, t), 1, N));
        end
        interf_s(u) = interf_s(u) + abs(it)^2;
    end
end

sinr = des ./ (interf_u + interf_s + sigma2);

out.sinr        = sinr;
out.rate        = log2(1 + sinr);
out.sum_rate    = sum(out.rate);
out.min_sinr    = min(sinr);
out.max_sinr    = max(sinr);
out.desired     = des;
out.interf_user = interf_u;
out.interf_sens = interf_s;
out.user_power  = pow_u;

% ZF 噪声放大因子（逐 AP）
noise_enh = nan(M, U);
for m = 1:M
    for u = 1:U
        hu = reshape(H(m, :, u), 1, N);
        fu = reshape(Fcomm(m, :, u), 1, N);
        nf = norm(fu);
        if nf > 0
            g = abs(sum(conj(hu) .* (fu / nf)))^2;
            if g > 0
                noise_enh(m, u) = sum(abs(hu).^2) / g;
            end
        end
    end
end

% cell-free 相干合并效率
gain_ratio = nan(U, 1);
for u = 1:U
    if pow_u(u) > 0 && des(u) > 0 && norm_h2(u) > 0
        gain_ratio(u) = (des(u) / pow_u(u)) / norm_h2(u);
    end
end

out.noise_enh      = noise_enh;
out.max_noise_enh  = max(noise_enh(~isnan(noise_enh)));
out.mean_noise_enh = mean(noise_enh(~isnan(noise_enh)));
out.gain_ratio     = gain_ratio;
out.mean_gain_ratio = mean(gain_ratio(~isnan(gain_ratio)));
end
