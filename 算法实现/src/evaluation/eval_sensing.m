function out = eval_sensing(Asens, Fcomm, Fsens, sigma2)
%EVAL_SENSING  感知侧性能评估。
%
%   out = EVAL_SENSING(Asens, Fcomm, Fsens, sigma2)
%
%   Asens : M x N x V 目标导向矢量
%   Fcomm : M x N x U 通信波束
%   Fsens : M x N x V 感知波束
%   sigma2: 感知接收端噪声方差
%
%   指标定义
%   目标 v 被照射到的总能量（所有 AP、所有数据流）：
%
%       G_total(v) = sum_m sum_s |a_{m,v}^H f_{m,s}|^2 ,  s 取遍通信流与感知流
%
%   仅由专用感知波束贡献的能量：
%
%       G_dedicated(v) = sum_m sum_t |a_{m,v}^H f_{m,t}|^2
%
%   照射比 snr_total(v) = G_total(v) / sigma^2，不含双程损耗和接收处理
%
%   之所以把通信波束也计入总照射能量，是因为目标会反射所有朝向它的
%   能量，已知数据的接收端也可利用通信流进行匹配。
%   这与 Demirhan & Alkhateeb 参考实现中的口径一致。

[M, N, V] = size(Asens);
U = size(Fcomm, 3);

g_dedicated = zeros(V, 1);
g_total     = zeros(V, 1);

for v = 1:V
    for m = 1:M
        av = reshape(Asens(m, :, v), 1, N);
        for t = 1:V
            g_dedicated(v) = g_dedicated(v) + ...
                abs(sum(conj(av) .* reshape(Fsens(m, :, t), 1, N)))^2;
        end
        for u = 1:U
            g_total(v) = g_total(v) + ...
                abs(sum(conj(av) .* reshape(Fcomm(m, :, u), 1, N)))^2;
        end
    end
    g_total(v) = g_total(v) + g_dedicated(v);
end

out.gain_dedicated = g_dedicated;
out.gain_total     = g_total;
out.snr_dedicated  = g_dedicated / sigma2;
out.snr_total      = g_total / sigma2;
out.min_snr        = min(out.snr_total);
out.sum_snr        = sum(out.snr_total);
end
