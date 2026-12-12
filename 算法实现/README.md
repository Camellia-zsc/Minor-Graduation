# MATLAB 协作通感仿真

从本目录启动 MATLAB R2023b。主流程只用基础 MATLAB。首次运行会添加 `src`、`experiments`、`tests` 的搜索路径，图形在后台导出，脚本不关闭已有的图窗。

```matlab
cd('D:\辅修毕设\算法实现')
replay_frame()                       % 查看第 274 帧，重估前后的谱峰与逐站误差
run_research('quick')                % 20 帧，原方法、通信保护、先验共享及定位目标
run_validation('quick')              % 20 帧，同一原始回波噪声，比较三种接收处理
run_validation('formal','report')    % 从已保存的 1000 帧数据重算统计和作图
```

在资源管理器中打开 [论文复验图](figures/formal/validation/) 或 [原始对照图](figures/formal/research/)。各图读法见 [实验解读](实验解读.md)，公式、设计取舍与复验方法见 [算法说明](算法说明.md)。

## 运行入口

|命令|工作内容|输出|
|---|---|---|
|`run_quick`、`run_all`|保留原接口，仅运行 Exp0 至 Exp6|原有图目录|
|`run_stage(1)`|Exp0 至 Exp6，MRT、ZF、RZF、NSP|`results/quick/stage1.mat`|
|`run_stage(2)`|Exp7 至 Exp9，OFDM、BER、五方案通信比较|`stage2.mat`|
|`run_stage(3)`|Exp10 至 Exp13，双程回波、FFT、MUSIC、理论下界|`stage3.mat`|
|`run_stage(4)`|Exp14 至 Exp17，资源对照、方位、残余相位|`stage4.mat`|
|`run_stage(5)`|Exp18 至 Exp21，原能量目标及消融、门限、先验扫描|`stage5.mat`|
|`run_stage(6,'formal')`|读取阶段 1 至 5 正式结果，校验并重算配对统计|`results/formal/audit.csv`|
|`run_research('formal')`|Exp22 至 Exp25，旧帧回放及 500 个独立场景，每帧十种波束|`results/formal/research/`|
|`run_validation('formal')`|Exp26 至 Exp27，再生成 1000 个场景，五种发射方案共用原始噪声|`results/formal/validation/`|
|`run_thesis`|按顺序重新计算全套正式结果，会替换同名生成文件|`results/formal/`、`figures/formal/`|

`run_stage(k,'formal')` 前五阶段每个主要扫描点 500 帧。默认是 20 帧快速验证。`run_stage(2,'quick',struct('snr_db',-5:5:15))` 这类自定义运行写入 `custom_quick`，不改标准结果。阶段 6 需要五份同配置的数据。两个扩展入口均支持第 2 个参数 `'simulate'` 只采样，`'report'` 仅读 MAT、验收和出图，默认 `'all'`。快速结果只用于检查流程。

## 单帧调试

```matlab
addpath('src')
setup_paths()
c = default_params();
s = network_scene(c,c.rng_seed+260001);
[b,prior,g] = cooperative_design(c,s.H,s.ap,s.axis,s.predRange,s.predAngle);
s.A = prior.A;                       % 用发射端实际使用的先验构造接收参考
s.Z = complex_noise(c.K*c.L,c.N,c.M);
[row,old,est] = score_frame(c,s,b);
[xy,gate] = screen_fusion(c,s.ap,s.axis,est,s.predRange,s.predAngle,prior.xy);
disp(b.opts)                         % rho、lambda、BER 约束和门限可行性
disp([row.ber row.rate norm(xy-s.xy)])
disp(gate.keep)                      % 按 AP 排列的接受标记
```

`row.position_m`、`row.range_m`、`row.angle_deg` 在 MAT 的逐帧结构中保存的是原接收机的**平方误差**，统计时先对帧求平均再开平方。`old.position` 是原加权融合，`est` 是重匹配后的站级量测，`xy` 是新融合坐标。复验矩阵 `d.error2(t,j,k,h)` 依次索引帧、发射方案、先验误差和接收阶段，单位为平方米。`d.names` 和 `d.widths` 给出标签。帧内各用户交错取相同数量的比特，正式总量略低于一千万时检查错误数是否已超过 200。

## 文件导航

|目录|主要函数和职责|
|---|---|
|`src/config`、`src/channel`|`default_params` 集中设置载波、阵列、噪声等。`deploy_topology`、`build_channel` 生成场景和信道。`steer_ula` 按阵列轴向定义角度。|
|`src/beamforming`、`src/scheme`|`prec_*` 计算通信权重，`sens_*` 生成感知波束，`normalize_ap_power` 执行功率约束，`run_scheme` 统一输出波束和诊断。|
|`src/waveform`、`src/receiver`|`ofdm_frame` 产生独立 QPSK、酉 IFFT、循环前缀和接收噪声，`receive_link` 叠加真实数据流、过信道、均衡并计数。|
|`src/sensing`|`echo_template`、`echo_observation` 构造压缩回波。`estimate_echo` 估计角度和初始距离，`delay_peak` 与 `refine_peak` 细化峰值，`rematch_delay` 重估距离，`echo_bound` 给出理想条件下界。|
|`src/cooperation`|`network_scene`、`set_target` 共用随机场景。`pool_prior` 在发射前融合带误差的先验。`screen_fusion` 与 `fuse_position` 在接收后筛选并融合量测。|
|`src/optimization`|`joint_grid` 用一次站级 SVD 遍历网格，`select_joint` 保留原目标，`select_protected` 限制误码，`position_risk` 评估几何风险，`cooperative_design` 封装新方案。|
|`src/evaluation`|`eval_comm` 计算多站相干 SINR，`eval_sensing` 计算照射，`qpsk_ber` 计算条件误码概率，`score_frame` 联合评分，`trial_ci`、`ber_ci` 给出区间。|
|`experiments`|`*_experiments` 组织扫描，`validate_receiver` 共用原始噪声，`research_report`、`validation_report` 做配对统计与图形验收。|
|`tests`、`references`|基线、链路、求解器和新增回归测试。可选 [开源版本核验](references/README.md) 需要本地的第三方仓库。|

```matlab
addpath('src'); setup_paths()
assert(test_algorithms(false))
test_link(default_params())
test_design(default_params())
test_research()
```
