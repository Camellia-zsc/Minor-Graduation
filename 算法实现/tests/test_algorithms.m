function ok = test_algorithms(verbose)
%TEST_ALGORITHMS  三种预编码方法的正确性单元测试。
%
%   ok = TEST_ALGORITHMS() 跑完所有检查；ok 为 true 表示全部通过。
%
%   检查项
%     1. 严格 ZF 的正交性：每个 AP 上 Hm^H Fm 为对角阵
%     2. cell-free 相干叠加后用户间干扰仍为零
%     3. 零空间投影后感知泄漏严格为零
%     4. 功率约束：每个 AP 的总发射功率等于预算
%     5. MRT 的 ZF 噪声放大因子恒为 1
%     6. ZF 的噪声放大因子大于 1（ZF 为置零付出了增益代价）
%     7. RZF 的噪声放大因子不高于 ZF（正则化的作用）
%     8. 波束图在目标方向取到峰值
%     9. 零空间投影不提高感知总增益（投影是压缩算子）
%    10. 零空间维数退化时感知波束被清零

if nargin < 1
    verbose = true;
end
setup_paths();
rng(20260909);

cfg = default_params();
cfg.M = 4;  cfg.N = 16;  cfg.U = 3;  cfg.V = 1;

topo = deploy_topology(cfg);
[H, Asens] = build_channel(cfg, topo);

[M, N, U] = size(H);
results = {};

% ---------- 1. 严格 ZF 的正交性 ----------
opts_zf = struct('comm', 'zf', 'sens', 'mrt', 'scope', 'local', 'name', 'ZF');
res_zf = run_scheme(cfg, H, Asens, opts_zf);
ortho_err = 0;
for m = 1:M
    Hm = reshape(H(m, :, :), N, U);
    Fm = reshape(res_zf.Fcomm(m, :, :), N, U);
    G = Hm' * Fm;
    d = diag(G);
    ortho_err = max(ortho_err, norm(G - diag(d), 'fro') / norm(d));
end
results{end+1} = {'ZF 正交性 Hm^H*Fm 为对角阵', ortho_err < 1e-10, ortho_err, ''};

% ---------- 2. cell-free 相干叠加后的用户间干扰 ----------
results{end+1} = {'ZF 用户间干扰为零', res_zf.leak_user < 1e-12, res_zf.leak_user, ''};

% ---------- 3. 零空间投影的感知泄漏 ----------
opts_ns = struct('comm', 'rzf', 'sens', 'null', 'scope', 'local', 'name', 'RZF+NS');
res_ns = run_scheme(cfg, H, Asens, opts_ns);
results{end+1} = {'零空间投影感知泄漏为零', res_ns.leak_sens < 1e-12, res_ns.leak_sens, ''};

% ---------- 4. 功率约束 ----------
results{end+1} = {'per-AP 总功率等于预算', res_zf.power_ok, ...
    max(abs(res_zf.pow_total - cfg.P_ap)), ''};
results{end+1} = {'零空间方案功率同样达标', res_ns.power_ok, ...
    max(abs(res_ns.pow_total - cfg.P_ap)), ''};

% ---------- 5. MRT 的噪声放大因子为 1 ----------
opts_mrt = struct('comm', 'mrt', 'sens', 'mrt', 'scope', 'local', 'name', 'MRT');
res_mrt = run_scheme(cfg, H, Asens, opts_mrt);
ne_err = max(abs(res_mrt.comm.noise_enh(:) - 1));
results{end+1} = {'MRT 噪声放大因子 = 1', ne_err < 1e-9, ne_err, ''};

% ---------- 6. ZF 的噪声放大代价 ----------
results{end+1} = {'ZF 噪声放大因子 > 1', res_zf.comm.max_noise_enh > 1 + 1e-6, ...
    res_zf.comm.max_noise_enh, ''};

% ---------- 7. RZF 的噪声放大不高于 ZF ----------
results{end+1} = {'RZF 噪声放大因子 <= ZF', ...
    res_ns.comm.max_noise_enh <= res_zf.comm.max_noise_enh + 1e-9, ...
    res_ns.comm.max_noise_enh - res_zf.comm.max_noise_enh, ''};

% ---------- 8. 波束图峰值位置 ----------
grid = 0:0.5:180;
Pap = beampattern(res_mrt.Fsens(1, :, :), grid, N, cfg.d_over_lambda);
[~, idx] = max(Pap);
theta_tgt = atan2(topo.target_pos(2, 1) - topo.ap_pos(2, 1), ...
                   topo.target_pos(1, 1) - topo.ap_pos(1, 1));
ang_map = acos(cos(theta_tgt));
[~, it] = min(abs(grid - rad2deg(ang_map)));
results{end+1} = {'感知波束图峰值对准目标方向', abs(grid(idx) - grid(it)) < 1.0, ...
    grid(idx) - grid(it), sprintf('目标等效角 %.1f deg', grid(it))};

% ---------- 9. 零空间投影不提高感知总增益 ----------
opts_rm = struct('comm', 'rzf', 'sens', 'mrt', 'scope', 'local', 'name', 'RZF+MRT');
res_rm = run_scheme(cfg, H, Asens, opts_rm);
results{end+1} = {'零空间投影感知增益不高于 MRT', ...
    res_ns.sensing.snr_total(1) <= res_rm.sensing.snr_total(1) + 1e-9, ...
    res_ns.sensing.snr_total(1) - res_rm.sensing.snr_total(1), ''};

% ---------- 10. 零空间退化 ----------
cfg_small = cfg;
cfg_small.N = 2;
cfg_small.U = 3;
cfg_small.V = 1;
topo2 = deploy_topology(cfg_small);
[H2, A2] = build_channel(cfg_small, topo2);
res_deg = run_scheme(cfg_small, H2, A2, opts_ns);
ndeg = sum(res_deg.info_sens.degenerate(:));
results{end+1} = {'零空间退化时感知波束清零', ndeg > 0, ndeg, ...
    sprintf('%d/(M*V) 组合退化', ndeg)};

% ---------- 输出 ----------
fprintf('\n========== 算法正确性测试 ==========\n');
allok = true;
for i = 1:numel(results)
    r = results{i};
    if r{2}
        flag = 'PASS';
    else
        flag = 'FAIL';
        allok = false;
    end
    if verbose
        fprintf('[%s] %-32s', flag, r{1});
        if isnumeric(r{3})
            fprintf('  数值 = %.3e', r{3});
        end
        if ~isempty(r{4})
            fprintf('  (%s)', r{4});
        end
        fprintf('\n');
    end
end
fprintf('===================================\n');
if allok
    fprintf('总体结果: 全部通过\n\n');
else
    fprintf('总体结果: 存在失败项\n\n');
end

ok = allok;
end
