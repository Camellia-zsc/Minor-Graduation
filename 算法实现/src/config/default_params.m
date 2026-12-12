function p = default_params()
%DEFAULT_PARAMS  通感一体化（ISAC）协作波束成形仿真的默认参数。
%
%   p = DEFAULT_PARAMS() 返回参数结构体。所有长度单位为米，功率单位为瓦。
%
%   参数分为五组：
%     1. 阵列与拓扑（AP 数量、天线数、部署半径）
%     2. 通信与感知资源（用户数、目标数、功率分配、噪声）
%     3. 信道模型（LoS / Rician / i.i.d. 复高斯）
%     4. 数值与算法参数（随机种子、RZF 正则化因子）
%     5. 实验设置（蒙特卡洛次数）

% ---------- 1. 阵列与拓扑 ----------
p.M = 4;                % 接入点 AP 数量
p.N = 16;               % 每个 AP 的天线数（ULA）
p.d_over_lambda = 0.5;  % 天线间距 / 波长（半波长间距）
p.ap_radius = 80;       % AP 均匀分布在半径 ap_radius 的圆周上 (m)
p.area_radius = 120;    % 用户与目标分布在半径 area_radius 的圆内 (m)
p.height = 0;           % 统一高度，平面部署 (m)

% ---------- 2. 通信与感知资源 ----------
p.U = 3;                % 通信用户数
p.V = 1;                % 感知目标数
p.P_ap = 1;             % 每个 AP 的总发射功率预算 (W)
p.p_comm_ratio = 0.5;   % 分配给通信的功率比例，其余给感知
p.sigma_u2 = 0.1;       % 用户端噪声方差
p.sigma_s2 = 0.1;       % 感知（雷达）接收端噪声方差

% ---------- 3. 信道模型 ----------
p.channel_type = 'rician';  % 'los' | 'rician' | 'iid'
p.K_rician_dB = 15;         % Rician K 因子 (dB)
p.pathloss_exp = 2.5;       % 路径损耗指数 beta = (d0/d)^beta
p.d0 = 10;                  % 参考距离 (m)，该距离上增益为 1
p.shadow_sigma_dB = 4;      % 阴影衰落标准差 (dB)

% ---------- 4. 数值与算法参数 ----------
p.rng_seed = 20260909;   % 随机种子，保证结果可复现
p.alpha_rzf = [];        % RZF 无量纲因子，留空时按每站通信功率计算
p.null_alpha = 0;       % 配合 lambda=1 实现严格投影

% ---------- 5. 实验设置 ----------
p.n_trials = 100;        % 蒙特卡洛次数（拓扑随机化）

% ---------- 6. 波形、回波、融合及联合设计 ----------
p.fc = 3.5e9;
p.c0 = 299792458;
p.K = 256;               % 占用全部子载波，FFT 为酉变换
p.df = 120e3;
p.L = 32;                % 每帧 OFDM 符号数
p.cp = 64;
p.snr_db = -5:5:25;
p.echo_db = -35:5:5;
p.tap_delays = [0 3 5 6 8];
p.tap_db = [0 -8 -17 -21 -25];
p.max_bits = 1e7;
p.min_errors = 200;
p.echo_radius = 80;      % 双程幅度归一化参考距离 (m)
p.echo_noise = 100;      % 单位反射率参考噪声方差
p.angle_grid = 0:0.25:180;
p.prior_deg = 2;
p.prior_range_sd = 4;
p.node_counts = [1 2 4 8];
p.total_antennas = 64;
p.total_watts = 4;
p.phase_sd = [0 5 10 20 30 45];
p.grid = 0:0.05:1;
p.threshold_db = 0;
p.thresholds = [-5 0 5 10];
p.prior_sweep = [0 2 5 10];
end
