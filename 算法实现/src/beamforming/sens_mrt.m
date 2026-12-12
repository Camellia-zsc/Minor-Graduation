function [F, info] = sens_mrt(Asens, P)
%SENS_MRT  感知侧的匹配滤波（MRT）波束。
%
%   [F, info] = SENS_MRT(Asens, P)
%
%   Asens : M x N x V 目标导向矢量（元素模长为 1）
%   P     : 感知功率预算（标量或 1 x M）
%   F     : M x N x V 感知波束矩阵
%
%   原理
%   感知波束沿目标导向矢量对齐：
%
%                   f_{m,v} = sqrt(p_{m,v}) * a_{m,v} / ||a_{m,v}||
%
%   这样 AP m 朝目标 v 方向的辐射增益最大。优点是简单、感知功率最高；
%   缺点是完全不考虑通信用户，可能在用户方向产生很强的旁瓣泄漏，
%   从而恶化通信 SINR。

[M, N, V] = size(Asens);
F = zeros(M, N, V);

for m = 1:M
    for v = 1:V
        av = reshape(Asens(m, :, v), 1, N);
        na = norm(av);
        if na > 0
            F(m, :, v) = av / na;
        end
    end
end

F = normalize_ap_power(F, P);

info.type = 'sens_mrt';
info.note = '感知波束沿目标方向对齐，不考虑通信用户的干扰泄漏。';
end
