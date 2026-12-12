function res = run_scheme(cfg, H, Asens, opts)
%RUN_SCHEME  组合通信预编码与感知波束，输出完整的性能指标。
%
%   res = RUN_SCHEME(cfg, H, Asens, opts)
%
%   输入
%     cfg   : 参数结构体（DEFAULT_PARAMS）
%     H     : M x N x U 通信信道
%     Asens : M x N x V 感知导向矢量
%     opts  : 方案选项，字段如下
%       .comm        : 'mrt' | 'zf' | 'rzf'   通信预编码方式
%       .sens        : 'mrt' | 'null'         感知波束方式
%       .scope       : 'local' | 'global'     预编码作用域
%       .p_comm_ratio: 通信功率占比 (0~1)
%       .kappa       : RZF 无量纲正则化系数；[] 表示自动
%       .null_alpha  : 零空间投影正则化；0 表示严格投影
%       .lambda      : 0 为感知 MRT，1 为完整投影，默认 1
%       .power_mode  : 'equal'（每个 AP 内各数据流等功率，默认）| 'total'
%       .name        : 方案名称（用于绘图图例）
%
%   输出
%     res  : 结构体，含 Fcomm / Fsens / 通信指标 / 感知指标 / 功率校验

if nargin < 4
    opts = struct();
end
opts = fill_default(opts, 'comm',        'mrt');
opts = fill_default(opts, 'sens',        'mrt');
opts = fill_default(opts, 'scope',       'local');
opts = fill_default(opts, 'p_comm_ratio', cfg.p_comm_ratio);
if isfield(cfg,'alpha_rzf'), default_kappa=cfg.alpha_rzf; else, default_kappa=[]; end
opts = fill_default(opts, 'kappa',       default_kappa);
opts = fill_default(opts, 'null_alpha',  cfg.null_alpha);
opts = fill_default(opts, 'lambda', 1);
opts = fill_default(opts, 'power_mode',  'equal');
opts = fill_default(opts, 'name',        sprintf('%s + %s', upper(opts.comm), upper(opts.sens)));

M = cfg.M;  U = cfg.U;
validateattributes(opts.p_comm_ratio,{'numeric'},{'scalar','real','>=',0,'<=',1});
validateattributes(cfg.P_ap,{'numeric'},{'scalar','real','finite','nonnegative'});
assert(any(strcmpi(opts.scope,{'local','global'})), 'Invalid power scope.');

% ---------- 功率分配 ----------
P_comm_ap = opts.p_comm_ratio * cfg.P_ap;      % 每个 AP 的通信功率
P_sens_ap = (1 - opts.p_comm_ratio) * cfg.P_ap; % 每个 AP 的感知功率

% ---------- 通信预编码 ----------
switch lower(opts.comm)
    case 'mrt'
        [Fcomm, info_comm] = prec_mrt(H, P_comm_ap);
    case 'zf'
        [Fcomm, info_comm] = prec_zf(H, P_comm_ap, 0, opts.scope, opts.power_mode);
    case 'rzf'
        kappa = opts.kappa;
        if isempty(kappa)
            kappa = U * cfg.sigma_u2 / max(P_comm_ap, eps);
        end
        [Fcomm, info_comm] = prec_rzf(H, P_comm_ap, kappa, opts.scope, opts.power_mode);
    otherwise
        error('run_scheme:comm', '未知的通信预编码方式: %s', opts.comm);
end

% ---------- 感知波束 ----------
switch lower(opts.sens)
    case 'mrt'
        [Fsens, info_sens] = sens_mrt(Asens, P_sens_ap);
    case 'null'
        [Fsens, info_sens] = sens_nullspace(H, Asens, P_sens_ap, opts.null_alpha,opts.lambda);
    otherwise
        error('run_scheme:sens', '未知的感知波束方式: %s', opts.sens);
end

% ---------- 性能评估 ----------
res.comm    = eval_comm(H, Fcomm, Fsens, cfg.sigma_u2);
res.sensing = eval_sensing(Asens, Fcomm, Fsens, cfg.sigma_s2);

res.Fcomm = Fcomm;
res.Fsens = Fsens;
res.info_comm = info_comm;
res.info_sens = info_sens;
res.name = opts.name;
res.opts = opts;

% ---------- 功率校验 ----------
pow_comm = zeros(1, M);
pow_sens = zeros(1, M);
for m = 1:M
    pow_comm(m) = sum(abs(reshape(Fcomm(m, :, :), [], 1)).^2);
    pow_sens(m) = sum(abs(reshape(Fsens(m, :, :), [], 1)).^2);
end
res.pow_comm = pow_comm;
res.pow_sens = pow_sens;
res.pow_total = pow_comm + pow_sens;
tol = 1e-9 * max(cfg.P_ap,1);
res.ap_power_ok = all(res.pow_total <= cfg.P_ap+tol);
res.unused_power = max(0,M*cfg.P_ap-sum(res.pow_total));
res.power_ok = res.ap_power_ok;
if strcmpi(opts.scope,'global')
    res.power_ok = sum(res.pow_total) <= M*(cfg.P_ap+tol);
end
res.full_power = res.power_ok && res.unused_power <= M*tol;

% ---------- 零陷校验 ----------
% 干扰（用户间）与感知泄漏是否被压到零
res.leak_user = max(res.comm.interf_user);
res.leak_sens = max(res.comm.interf_sens);
end

%--------------------------------------------------------------------------
function s = fill_default(s, field, value)
if ~isfield(s, field) || isempty(s.(field))
    s.(field) = value;
end
end
