function agg = run_mc(cfg, opts_list, topo_list)
%RUN_MC  蒙特卡洛仿真：多组拓扑下批量运行若干方案并统计平均性能。
%
%   agg = RUN_MC(cfg, opts_list, topo_list)
%
%   opts_list  : 结构体数组，每个元素是一组 run_scheme 的选项
%   topo_list  : 元胞数组，每个元素是一组拓扑（DEPLOY_TOPOLOGY 的输出）
%
%   agg        : 结构体数组，长度与 opts_list 相同，字段包括
%                name / sum_rate / min_sinr / snr_total / snr_dedicated
%                以及对应的 _std 后缀字段和原始样本 raw。

n_sch = numel(opts_list);
n_tri = numel(topo_list);

agg = struct();
for s = 1:n_sch
    agg(s).name = opts_list(s).name;
end

raw_sum_rate   = zeros(n_sch, n_tri);
raw_min_sinr   = zeros(n_sch, n_tri);
raw_snr_total  = zeros(n_sch, n_tri);
raw_snr_ded    = zeros(n_sch, n_tri);
raw_leak_user  = zeros(n_sch, n_tri);
raw_leak_sens  = zeros(n_sch, n_tri);
raw_power_ok   = true(n_sch, n_tri);
raw_sinr       = zeros(n_sch, cfg.U, n_tri);        % 逐用户 SINR
raw_ne         = zeros(n_sch, cfg.M*cfg.U, n_tri);   % 逐 (AP,用户) 噪声放大因子
raw_ne_max     = zeros(n_sch, n_tri);                % 每次试验的最大噪声放大因子

for t = 1:n_tri
    topo = topo_list{t};
    [H, Asens] = build_channel(cfg, topo);
    for s = 1:n_sch
        res = run_scheme(cfg, H, Asens, opts_list(s));
        raw_sum_rate(s, t)  = res.comm.sum_rate;
        raw_min_sinr(s, t)  = res.comm.min_sinr;
        raw_snr_total(s, t) = res.sensing.snr_total(1);
        raw_snr_ded(s, t)  = res.sensing.snr_dedicated(1);
        raw_leak_user(s, t) = res.leak_user;
        raw_leak_sens(s, t) = res.leak_sens;
        raw_power_ok(s, t) = res.power_ok;
        raw_sinr(s, :, t) = res.comm.sinr.';
        raw_ne(s, :, t) = reshape(res.comm.noise_enh.', [], 1);
        raw_ne_max(s, t) = res.comm.max_noise_enh;
    end
end

for s = 1:n_sch
    agg(s).name            = opts_list(s).name;
    agg(s).sum_rate        = mean(raw_sum_rate(s, :));
    agg(s).sum_rate_std    = std(raw_sum_rate(s, :));
    agg(s).min_sinr        = mean(raw_min_sinr(s, :));
    agg(s).min_sinr_std    = std(raw_min_sinr(s, :));
    agg(s).snr_total       = mean(raw_snr_total(s, :));
    agg(s).snr_total_std   = std(raw_snr_total(s, :));
    agg(s).snr_dedicated   = mean(raw_snr_ded(s, :));
    agg(s).snr_ded_std     = std(raw_snr_ded(s, :));
    agg(s).leak_user_max   = max(raw_leak_user(s, :));
    agg(s).leak_sens_max   = max(raw_leak_sens(s, :));
    agg(s).power_ok_all    = all(raw_power_ok(s, :));
    agg(s).raw_sum_rate    = raw_sum_rate(s, :);
    agg(s).raw_snr_total   = raw_snr_total(s, :);
    agg(s).raw_min_sinr    = raw_min_sinr(s, :);
    agg(s).raw_snr_ded     = raw_snr_ded(s, :);
    agg(s).raw_sinr        = reshape(raw_sinr(s, :, :), cfg.U, n_tri);
    agg(s).raw_noise_enh   = reshape(raw_ne(s, :, :), cfg.M*cfg.U, n_tri);
    agg(s).mean_sinr       = mean(mean(raw_sinr(s, :, :)));
    agg(s).max_noise_enh   = max(raw_ne_max(s, :));
    agg(s).mean_noise_enh  = mean(raw_ne_max(s, :));
end
end
