function [H, Asens, aux] = build_channel(p, topo)
%BUILD_CHANNEL  生成 Cell-free 系统的通信信道与感知导向矢量。
%
%   [H, Asens, aux] = BUILD_CHANNEL(p, topo)
%
%   输入
%     p    : 参数结构体（见 DEFAULT_PARAMS）
%     topo : 位置结构体（见 DEPLOY_TOPOLOGY），含 ap_pos / ue_pos / target_pos
%
%   输出
%     H     : M x N x U 通信信道，H(m,:,u) 为 AP m 到用户 u 的信道（1 x N）
%     Asens : M x N x V 感知导向矢量，每个元素模长为 1
%     aux   : 辅助信息（距离、角度、路径损耗）
%
%   信道模型
%     h_{m,u} = sqrt(beta_{m,u}) * g_{m,u}
%     beta_{m,u} = (d0/max(d, d0))^alpha * 10^(shadow_dB/10)
%     'los'   : g = a(theta)                                  （纯视距）
%     'rician': g = sqrt(K/(K+1)) a(theta) + sqrt(1/(K+1)) w
%     'iid'   : g = w                                        （各向同性复高斯）
%     其中 w ~ CN(0, I_N)。

M = p.M;  N = p.N;  U = p.U;  V = p.V;

H     = zeros(M, N, U);
Asens = zeros(M, N, V);
aux.dist_ue     = zeros(M, U);
aux.dist_target = zeros(M, V);
aux.angle_ue    = zeros(M, U);
aux.angle_tgt   = zeros(M, V);

K_lin = 10^(p.K_rician_dB/10);
axis_angle = zeros(1,M);
if isfield(topo,'axis_angle'), axis_angle=topo.axis_angle; end

for m = 1:M
    ap = topo.ap_pos(:, m);

    for u = 1:U
        d_vec = topo.ue_pos(:, u) - ap;
        d = norm(d_vec);
        theta = atan2(d_vec(2), d_vec(1))-axis_angle(m);
        a = steer_ula(theta, N, p.d_over_lambda);

        beta = (p.d0/max(d, p.d0))^p.pathloss_exp;
        beta = beta * 10^((p.shadow_sigma_dB*randn)/10);

        switch lower(p.channel_type)
            case 'los'
                g = a;
            case 'rician'
                w = (randn(N, 1) + 1j*randn(N, 1))/sqrt(2);
                g = sqrt(K_lin/(K_lin+1))*a + sqrt(1/(K_lin+1))*w;
            case 'iid'
                g = (randn(N, 1) + 1j*randn(N, 1))/sqrt(2);
            otherwise
                error('build_channel:channelType', '未知信道类型: %s', p.channel_type);
        end

        H(m, :, u) = (sqrt(beta)*g).';
        aux.dist_ue(m, u)     = d;
        aux.angle_ue(m, u)    = theta;
    end

    for v = 1:V
        d_vec = topo.target_pos(:, v) - ap;
        d = norm(d_vec);
        theta = atan2(d_vec(2), d_vec(1))-axis_angle(m);
        % 感知目标按单位 RCS 处理，波束设计只需其方向
        Asens(m, :, v) = steer_ula(theta, N, p.d_over_lambda).';
        aux.dist_target(m, v)  = d;
        aux.angle_tgt(m, v)    = theta;
    end
end
end
