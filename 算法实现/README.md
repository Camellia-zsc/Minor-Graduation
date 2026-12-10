# 通感一体化协作波束成形：MRT / ZF / 零空间投影

本目录是一套**自包含、可复现**的 MATLAB 算法库，实现 Cell-free 架构下
通感一体化（ISAC）场景中的三种经典波束成形方法：

| 方法 | 作用对象 | 核心作用 |
| --- | --- | --- |
| **MRT**（最大比传输 / 匹配滤波） | 通信、感知 | 与信道对齐，最大化阵列增益 |
| **ZF**（迫零） | 通信 | 把发往用户 u 的波束在用户 v 处压成零 |
| **RZF**（正则化迫零） | 通信 | 在干扰抑制与噪声放大之间取折中 |
| **零空间投影（NSP）** | 感知 | 把感知波束投影到通信信道零空间，消除对用户的泄漏 |

三种方法可以自由组合，形成 5 条典型基线，与 Fang 等 2026 年那篇
Cell-free 通感论文的对比方案一一对应。

---

## 一 怎么运行

MATLAB R2023b（Windows），无任何额外工具箱依赖。总耗时约 3 分钟。

### 方式 A：MATLAB 图形界面（推荐）

1. 双击打开 MATLAB；
2. 在命令窗口（Command Window）里输入：

```matlab
cd('D:\辅修毕设\算法实现')
run_all
```

3. 跑完后到 `D:\辅修毕设\算法实现\figures\` 目录看图。

也可以直接在 MATLAB 里双击 `run_all.m` 文件运行（它会自己把当前目录设好）。

### 方式 B：命令行（后台跑，不占界面）

在 PowerShell / CMD 里执行：

```powershell
matlab -batch "run('D:\辅修毕设\算法实现\run_all.m')"
```

### 方式 C：快速模式（想先看趋势）

```matlab
run_quick
```

蒙特卡洛次数从 100 降到 20，耗时约 40 秒，7 张图照样全出，
但数值噪声大，正式出图请用 `run_all`。

### 方式 D：只跑某一个实验

```matlab
setup_paths;                       % 把源码目录加入搜索路径
cfg = default_params();            % 默认参数（可改）
cfg.n_trials = 50;                 % 想快一点就调小

test_algorithms;                   % 只跑正确性测试
exp1_baseline_compare(cfg);        % 只跑某个实验
```

七个实验的函数名：

| 函数 | 产出图 |
| --- | --- |
| `exp0_topology(cfg)` | 拓扑部署 + 信道增益热力图 + 信道模型对比 |
| `exp1_baseline_compare(cfg)` | 五方案六联图（速率/公平/感知/SINR分布/噪声放大/泄漏） |
| `exp2_power_split_tradeoff(cfg)` | 功率分配折中曲线 |
| `exp3_antenna_scaling(cfg)` | 天线数与用户数扫描 |
| `exp4_target_separation(cfg)` | 目标-用户角度间隔扫描 |
| `exp5_beampattern(cfg)` | 波束图对比 |
| `exp6_power_sweep(cfg)` | 发射功率扫描 |

### 改参数

所有参数集中在 `src/config/default_params.m`。常见改法：

```matlab
cfg = default_params();
cfg.M = 8;              % AP 数量
cfg.N = 64;             % 每个 AP 的天线数
cfg.U = 5;              % 用户数
cfg.V = 2;              % 感知目标数
cfg.P_ap = 10;          % 每 AP 发射功率 (W)
cfg.p_comm_ratio = 0.7; % 通信功率占比
cfg.channel_type = 'los';   % 'los' | 'rician' | 'iid'
cfg.n_trials = 200;     % 蒙特卡洛次数
```

### 单独跑某个方案、拿具体数值

```matlab
cfg = default_params();
rng(cfg.rng_seed);
topo = deploy_topology(cfg);
[H, Asens] = build_channel(cfg, topo);

opts = struct('comm', 'rzf', 'sens', 'null', 'scope', 'local', ...
              'name', 'Comm RZF + Sens NSP');
res = run_scheme(cfg, H, Asens, opts);

res.comm.sum_rate          % 通信和速率 (bps/Hz)
res.comm.min_sinr          % 最差用户 SINR
res.comm.noise_enh         % 逐 AP 的 ZF 噪声放大因子
res.sensing.snr_total      % 感知 SNR
res.leak_sens              % 感知泄漏（零空间方案应严格为 0）
```

### 产出物

- 图片：`figures/*.png`（7 张，分辨率 150 dpi，可直接进论文）
- 数值：`results.mat`（含 `results.cfg` 与 `results.exp1` 结构体）
- 命令窗口：每个实验都会打印完整的指标表


---

## 二 目录结构

```
算法实现/
├── run_all.m                     一键运行全部测试与实验（约 3 分钟）
├── run_quick.m                   快速模式（蒙特卡洛 20 次，约 40 秒）
├── README.md
├── src/
│   ├── setup_paths.m             搜索路径初始化
│   ├── config/
│   │   └── default_params.m      默认参数
│   ├── channel/
│   │   ├── steer_ula.m           ULA 导向矢量（当前部署使用）
│   │   ├── steer_ura.m           URA 导向矢量（已提供，尚未接入，见第十节）
│   │   ├── deploy_topology.m     AP / 用户 / 目标位置生成
│   │   └── build_channel.m       Cell-free 信道与感知导向矢量
│   ├── beamforming/
│   │   ├── prec_mrt.m            通信 MRT 预编码
│   │   ├── prec_zf.m             通信 ZF 预编码（含 scope / alpha）
│   │   ├── prec_rzf.m            通信 RZF 预编码
│   │   ├── sens_mrt.m            感知 MRT 波束
│   │   ├── sens_nullspace.m      感知零空间投影
│   │   └── normalize_ap_power.m  功率归一化（equal / total 两种模式）
│   ├── evaluation/
│   │   ├── eval_comm.m           SINR / 和速率 / 噪声放大因子
│   │   ├── eval_sensing.m        感知增益与 SNR
│   │   ├── beampattern.m         发射波束图
│   │   └── ula_angle_map.m       ULA 端射约定的等效角映射
│   └── scheme/
│       ├── run_scheme.m          组合通信预编码 + 感知波束
│       └── run_mc.m              蒙特卡洛批量运行
├── experiments/
│   ├── exp0_topology.m           拓扑与信道模型可视化
│   ├── exp1_baseline_compare.m   基线横向对比（六联图）
│   ├── exp2_power_split_tradeoff.m  功率分配折中
│   ├── exp3_antenna_scaling.m    空间自由度扫描
│   ├── exp4_target_separation.m  目标-用户角度间隔扫描
│   ├── exp5_beampattern.m        波束图对比
│   └── exp6_power_sweep.m        发射功率扫描
├── tests/
│   └── test_algorithms.m         11 项正确性单元测试
├── figures/                      生成的图片（7 张）
└── results.mat                   数值结果
```

---

## 三 系统模型与符号约定

### 3.1 拓扑与阵列

- `M` 个 AP，均匀分布在半径 `ap_radius` 的圆周上；
- 每个 AP 一条 `N` 天线的 ULA，半波长间距；
- `U` 个单天线用户、`V` 个单天线感知目标，随机分布在服务区内。

**阵列约定（重要）**：ULA 采用端射约定，导向矢量为

$$
a(\theta)=\Big[e^{\mathrm j2\pi\frac d\lambda n\cos\theta}\Big]_{n=0}^{N-1}
$$

与 Demirhan & Alkhateeb (arXiv:2301.11328) 参考代码一致。
波束图只依赖 $\cos\theta$，因此 $\theta$ 与 $-\theta$ 等价，
**画波束图的角度区间必须是 $[0^\circ,180^\circ]$**，这一点在 `ula_angle_map.m`
中统一处理。所有 AP 的阵列沿全局 x 轴同向，因此全网相干叠加后的
总波束图在全局方位角下是有意义的。

### 3.2 信道

$$
h_{m,u}=\sqrt{\beta_{m,u}}\,g_{m,u},\qquad
\beta_{m,u}=\left(\frac{d_0}{\max(d,d_0)}\right)^{\alpha}\cdot 10^{\xi/10}
$$

- `los`：$g=a(\theta)$；
- `rician`（默认）：$g=\sqrt{\frac{K}{K+1}}a+\sqrt{\frac{1}{K+1}}w$，$w\sim\mathcal{CN}(0,I)$；
- `iid`：$g=w$。

感知目标按单位 RCS 处理，$a_{m,v}$ 为 AP $m$ 指向目标 $v$ 的单位导向矢量。

### 3.3 下行信号与 SINR

$$
y_u=\sum_m h_{m,u}^{H}x_m+n_u,\qquad
x_m=\sum_u f_{m,u}s_u+\sum_v f_{m,v}c_v
$$

$$
\mathrm{SINR}_u=
\frac{\big|\sum_m h_{m,u}^{H}f_{m,u}\big|^2}
{\displaystyle\sum_{v\neq u}\Big|\sum_m h_{m,u}^{H}f_{m,v}\Big|^2
+\displaystyle\sum_v\Big|\sum_m h_{m,u}^{H}f_{m,v}\Big|^2+\sigma_u^2}
$$

**关键实现细节**：干扰项必须**先在 AP 维度上相干求和、再取模平方**。
各 AP 的干扰在用户端是相干叠加的，若直接把各 AP 的功率相加会显著
低估干扰，这一点在 `eval_comm.m` 中严格实现。

---

## 四 三种方法的推导与代码映射

### 4.1 MRT（最大比传输）

$$
f_{m,u}=\sqrt{p_{m,u}}\;\frac{h_{m,u}}{\|h_{m,u}\|}
$$

单位功率下 $|h^Hf|^2/\|f\|^2=\|h\|^2$，即达到最大信道增益。
优点是简单、单用户时最优；缺点是不抑制其他用户干扰，也不感知其他用户。

代码：`src/beamforming/prec_mrt.m`、`src/beamforming/sens_mrt.m`

### 4.2 ZF（迫零）

记 AP $m$ 的本地信道矩阵 $H_m=[h_{m,1},\dots,h_{m,U}]\in\mathbb C^{N\times U}$，
要求 $H_m^HF_m=I_U$，即发往用户 $u$ 的波束在用户 $v$ 处严格为零。闭式解：

$$
F_m^{\text{ZF}}=H_m\big(H_m^HH_m\big)^{-1}
$$

代码：`src/beamforming/prec_zf.m`

- 严格 ZF 用 **SVD** 求解并按奇异值截断，避免 $H_m^HH_m$ 病态时数值爆炸；
- `scope='local'`（默认）：逐 AP 本地预编码，配 per-AP 功率约束。
  由于每个 AP 各自置零，用户端相干叠加后的干扰同样为零。
- `scope='global'`：把 $M$ 个 AP 拼成 $M\times N$ 的"虚拟阵列"统一做 ZF，
  对应 Demirhan 参考代码中的紧凑模型；此时约束的是全网总功率。

### 4.3 RZF（正则化迫零）

$$
F_m^{\text{RZF}}=H_m\big(H_m^HH_m+\alpha I\big)^{-1}
$$

严格 ZF 在用户信道接近相关或天线数不足时需要发无限功率（噪声放大）。
加入 $\alpha$ 后，干扰从 0 变成 $O(\alpha)$，换来噪声不再被无限放大。

$\alpha$ 与 $\|h\|^2$ 同量纲才有物理意义，代码在每个 AP 上取

$$
\alpha_m=\kappa\cdot\mathrm{mean}_u\|h_{m,u}\|^2
$$

使 $\kappa$ 保持无量纲，从而 $\kappa=U\sigma_u^2/P_{\text{comm}}$ 可直接沿用
Björnson 等《Foundations of User-Centric Cell-Free Massive MIMO》的标准取法。

代码：`src/beamforming/prec_rzf.m`

### 4.4 零空间投影（NSP）

把感知波束 $f$ 约束成对所有通信用户零泄漏，即 $H_m^Hf=0$。
记 $Q_m=I-H_m(H_m^HH_m)^{-1}H_m^H$ 为 $H_m$ 列空间正交补上的投影矩阵
（$Q_m=Q_m^H=Q_m^2$ 且 $H_m^HQ_m=0$），则

$$
\widetilde f_{m,v}=Q_m\,a_{m,v}\quad\Longrightarrow\quad H_m^H\widetilde f_{m,v}=0
$$

**代价**：零空间维数为 $N-\mathrm{rank}(H_m)$。当用户数接近或超过天线数时
零空间消失，投影后感知波束被压成零向量。该退化在代码中被显式检测并
通过 `info_sens.degenerate` 标志报告。

代码：`src/beamforming/sens_nullspace.m`

- 严格投影用 SVD 取 $H_m$ 列空间的标准正交基，$Q_m=I-VV^H$；
- `alpha>0` 时改用软投影 $Q_m=I-H_m(H_m^HH_m+\alpha I)^{-1}H_m^H$，
  允许 $O(\alpha)$ 的残留泄漏但对病态信道更稳健。

---

## 五 功率分配：一个必须讲清楚的选择

`normalize_ap_power.m` 提供两种归一化模式：

| 模式 | 做法 | 适用场景 |
| --- | --- | --- |
| `'equal'`（默认） | 每个 AP 内各数据流等功率，每个流拿 $P(m)/S$ | 基线对比，与 Demirhan 参考实现的 `beam_normalization` 一致 |
| `'total'` | 每个 AP 只用一个标量缩放到 $P(m)$，保留预编码器自身的功率分布 | 敏感性分析 |

**为什么默认必须是 `'equal'`**：严格 ZF 的原始波束范数差异极大，
$\sum_u\|f_{m,u}\|^2=\mathrm{tr}(G^{-1})$ 可以达到几百（当两个用户信道接近共线时）。
若用 `'total'` 模式一刀切缩放到总功率，少数用户会吃掉整个 AP 的预算，
有效信号被一起压垮，导致 ZF 的和速率反而**低于** MRT——这是不合理的失真。
`'equal'` 模式通过逐列（逐用户）归一化实现，而**逐列缩放不改变 ZF 的正交零陷**，
所以既能等功率分配，又完整保留 ZF 的结构。

这一条是本库与参考实现最需要对齐的地方，建议在论文里明确写出你的口径。

---

## 六 评价指标

### 通信侧（`eval_comm.m`）

- `sinr` / `rate` / `sum_rate` / `min_sinr`：SINR 与和速率；
- `interf_user` / `interf_sens`：用户间干扰、感知泄漏（零空间方案应严格为 0）；
- **`noise_enh`（逐 AP 的 ZF 噪声放大因子）**：

$$
\kappa_{m,u}=\frac{\|h_{m,u}\|^2}{\big|h_{m,u}^Hf_{m,u}\big|^2}
$$

  MRT 时恒等于 1；ZF 为了对其他用户置零必须牺牲有效信道增益，
  $\kappa>1$ 即经典的"ZF 噪声放大"。这是量化 ZF 代价最直接的指标。

- `gain_ratio`：cell-free 相干合并效率，取值 $(0,1]$。

### 感知侧（`eval_sensing.m`）

$$
G_{\text{total}}(v)=\sum_m\sum_s\big|a_{m,v}^Hf_{m,s}\big|^2
$$

统计所有数据流（通信 + 感知）朝目标方向辐射的总能量，因为目标会反射
所有朝向它的能量，雷达接收端无法区分该能量来自数据流还是专用感知波束。
这与 Demirhan 参考代码的口径一致。`snr_dedicated` 单独给出专用感知波束的贡献。

---

## 七 七个实验与全部可视化

| 实验 | 图 | 回答的问题 | 关键结论 |
| --- | --- | --- | --- |
| **0 拓扑与信道模型** | 三联图 | 系统长什么样？信道模型换了结论还成立吗？ | 方法排序（RZF+NSP > ZF+NSP > RZF+MRT > MRT+MRT > ZF+MRT）在 LoS/Rician/i.i.d. 下完全一致 |
| **1 基线横向对比** | 六联图 | 五种组合在同功率下各是多少？ | RZF+NSP 通信最优（6.49 bps/Hz），感知代价约 1.4 dB；ZF 噪声放大 14.4 dB，RZF 仅 3.0 dB，MRT 为 0 |
| **2 功率分配折中** | 三联图 | 通信/感知功率怎么分？ | NSP 曲线整体位于 MRT 曲线右侧：同等感知 SNR 下通信更好 |
| **3 空间自由度** | 三联图 | 零空间方案何时有效？ | NSP 感知损失随 N 增大而减小（4.44 dB @N=4 → 0.41 dB @N=64），随 U 增大而恶化 |
| **4 目标-用户角度间隔** | 三联图 | 零空间何时失效？ | 目标贴近用户时 NSP 感知 SNR 骤降 5.6 dB，但通信速率始终更高；第三幅图画出净收益 |
| **5 波束图对比** | 两联图 | 三种方法在空间上长什么样？ | NSP 在所有用户方向压出零陷，同时保留目标主瓣 |
| **6 发射功率扫描** | 三联图 | 不同功率区间各有什么优势？ | RZF+NSP 在全区间最优且优势随功率增大；感知 SNR 曲线与 MRT 平行，说明代价是"固定的空间自由度损失"而非功率效率损失 |

### 图与论文章节的对应关系

| 图文件 | 建议放在论文的哪一节 |
| --- | --- |
| `exp0_topology.png` | 系统模型 / 仿真设置（(a) 部署图、(b) 信道增益、(c) 信道模型稳健性） |
| `exp1_baseline_compare.png` | 对比实验主图；(4) 累积分布用于公平性分析，(5) 用于"ZF 代价"小节，(6) 用于"零空间消除泄漏"的论证 |
| `exp2_power_split_tradeoff.png` | 通信-感知折中分析；(a) 是最典型的帕累托前沿图 |
| `exp3_antenna_scaling.png` | 空间自由度对零空间方案的影响；对应 Fang 2026 用 64 天线的动机论证 |
| `exp4_target_separation.png` | 零空间方案的适用条件与失效边界 |
| `exp5_beampattern.png` | 波束成形机理说明；(b) 可直接证明"零空间投影在用户方向压出零陷" |
| `exp6_power_sweep.png` | 不同功率区间的性能对比（论文里最常用的一类图） |

### 实验一六联图各格的含义

1. **通信速率**：五种方案的总和速率，零空间方案最高。
2. **通信公平性**：最差用户 SINR，零空间方案把通信侧最差用户抬高了 1.35 dB。
3. **感知性能**：感知 SNR，零空间方案比 MRT 低约 1.4 dB——这就是交换比。
4. **用户 SINR 累积分布**：横轴 SINR、纵轴累积概率。曲线越靠右越好，
   零空间方案整条曲线右移，说明收益不是只惠及个别用户。
5. **ZF 噪声放大代价箱线图**：$\kappa=\|h\|^2/|h^Hf|^2$ 的分布。
   MRT 恒为 0 dB，ZF 中位数约 3 dB 但尾部可达 14 dB，RZF 明显收窄。
6. **感知泄漏**（对数轴）：MRT 类方案泄漏在 $10^0$ 量级，
   零空间方案严格为 0（$10^{-29}$，即数值零）。


---

## 八 参考的开源项目

本库在实现前检索了相关领域的开源实现，下面几个是最有参考价值的，
以及本库与它们的差异。

| 项目 | 语言 | 借鉴内容 | 本库的差异 |
| --- | --- | --- | --- |
| [umut-demirhan/Cell-free-ISAC-beamforming](https://github.com/umut-demirhan/Cell-free-ISAC-beamforming) | MATLAB | arXiv:2301.11328 官方代码。`beam_matched_filter` / `beam_nulling` / `beam_regularized_zeroforcing` 的闭式解，感知 SNR 的统计口径，ULA 端射导向矢量约定 | 本库改为逐列等功率归一化（见第五节），并补上 ZF 正交性的严格数值实现、作用域选项和噪声放大因子诊断 |
| [ianshu1230/isac-mimo-beamforming](https://github.com/ianshu1230/isac-mimo-beamforming) | Python | ZF/RZF 通信 + 零空间感知的功率分配扫描、角度间隔扫描、波束图三类实验的设计思路 | 本库扩展到多 AP cell-free 相干叠加模型，并加入 Rician 信道与路径损耗 |
| [mehdizd97/distributed-cellfree-isac](https://github.com/mehdizd97/distributed-cellfree-isac) | Python | 分布式 cell-free 中"本地 RZF + 零空间共轭(NS-C)"的分工，确认了逐 AP 本地设计的合理性 | 本库把 NS-C 单独做成可复用函数，并显式报告零空间退化 |
| [emilbjornson/cell-free-book](https://github.com/emilbjornson/cell-free-book) | MATLAB | 《Foundations of User-Centric Cell-Free Massive MIMO》官方代码。per-AP RZF 的 $\kappa=U\sigma^2/\rho_{\max}$ 取法与 cell-free 下行 SE 计算 | 本库的 $\alpha_m=\kappa\cdot\mathrm{mean}\|h\|^2$ 显式做了量纲对齐，使 $\kappa$ 可直接沿用文献取值 |
| [NicholasSeu/MAT_UatF_SCA](https://github.com/NicholasSeu/MAT_UatF_SCA) | MATLAB | cell-free 局部 MRT 预编码的实现范式 | — |

**没有直接复用任何一份代码**：本库的函数接口、维度约定（$M\times N\times U$）、
数值实现（Cholesky / SVD）与实验组织都是重新设计的。
但闭式解的形式、指标口径和角度约定都严格对齐了上述来源，
因此数值结果可以与它们相互印证。

---

## 九 实现中踩过的坑（建议写进论文的"实现细节"一节）

1. **MATLAB 的 `svd` 第三个输出是 $V$ 而不是 $V^H$**。
   分解是 $A=USV^H$，因此 ZF 解要写成 $U\Sigma^{-1}V^H$。
   搞反会导致 ZF 完全不置零，且现象很隐蔽（干扰不为零但不爆炸）。
2. **隐式扩展的方向**。对 $16\times3$ 矩阵按列缩放，缩放向量必须是
   $1\times3$ 行向量；写成 $3\times1$ 会作用在行上，或者直接报维度错误。
3. **ZF 的 Gram 矩阵用 Cholesky、SVD 双保险**。
   $H^HH$ 在用户信道相关时病态，严格 ZF 会得到巨大的波束范数。
4. **干扰必须跨 AP 相干求和后再取模平方**（见 3.3）。
5. **波束图的角度区间是 $[0^\circ,180^\circ]$**，不是 $[-90^\circ,90^\circ]$（见 3.1）。
6. **`beampattern` 里 $1\times G$ 与 $G\times1$ 相加会被广播成 $G\times G$**，
   矩阵乘之前要显式转置。

---

## 十 已知简化与扩展方向

当前版本的简化（都是有意的，为了让三种方法的核心机制凸显出来）：

- 窄带、平面部署、ULA 水平阵列；
- 感知目标按单位 RCS 处理，不建模目标距离带来的回波强度差异；
- 感知指标只用到"目标方向接收能量"，没有接入检测器、距离/角度估计与 CRLB；
- 通信侧没有做 max-min 公平性的功率分配，只用等功率基线；
- 没有考虑 AP 关联（选哪些 AP 服务哪个用户），只做固定拓扑下的波束设计。

按优先级排列的扩展方向：

1. **接入 max-min 功率分配**：参考 Björnson `functionDownlinkSE_maxmin`，
   在 per-AP 功率约束下优化 $\eta_k$，这是让 ZF/RZF 真正发挥作用的关键；
2. **AP 关联**：用满意度模型 + GA 选择协作簇（对应 Fang 2026 论文的外层搜索）；
3. **感知指标升级**：接入检测器（GLRT / CFAR）与距离角度估计、CRB；
4. **宽带 OFDM**：把单频窄带波束换成每子载波波束；
5. **URA 与毫米波**：引入移相器恒模约束与混合波束成形。

> `src/channel/steer_ura.m` 已经写好 URA 导向矢量
> $a=\text{kron}(a_v,a_h)$，但当前 `build_channel.m` 只走 ULA 分支，
> 且 `beampattern.m` 是按一维角度网格写的。接入 URA 时需要同时把
> `build_channel` 的阵列几何和 `beampattern` 的二维（方位-俯仰）切面一起改，
> 因此这里没有留一条半成品的分支。

---

## 十一 正确性测试

`tests/test_algorithms.m` 包含 11 项检查，全部通过才算实验有效：

1. 严格 ZF 的正交性 $H_m^HF_m$ 为对角阵；
2. cell-free 相干叠加后用户间干扰为零；
3. 零空间投影后感知泄漏严格为零；
4. per-AP 总功率等于预算；
5. 零空间方案功率同样达标；
6. MRT 的噪声放大因子恒为 1；
7. ZF 的噪声放大因子大于 1；
8. RZF 的噪声放大因子不高于 ZF；
9. 感知波束图峰值对准目标方向；
10. 零空间投影不提高感知总增益；
11. 零空间维数退化时感知波束被清零。

典型输出（数值随随机种子变化，符号不应变化）：

```
[PASS] ZF 正交性 Hm^H*Fm 为对角阵               数值 = 6.489e-16
[PASS] ZF 用户间干扰为零                        数值 = 3.671e-32
[PASS] 零空间投影感知泄漏为零                   数值 = 1.152e-33
[PASS] per-AP 总功率等于预算                    数值 = 1.110e-16
[PASS] MRT 噪声放大因子 = 1                    数值 = 4.441e-16
[PASS] ZF 噪声放大因子 > 1                     数值 = 1.292e+01
```

改动任何算法后，务必先跑 `test_algorithms` 再看实验结果。

---

## 十二 参考文献

1. U. Demirhan, A. Alkhateeb, *"Cell-Free ISAC MIMO Systems: Joint Sensing and Communication Beamforming"*, arXiv:2301.11328, 2023.
2. O. T. Demir, E. Björnson, L. Sanguinetti, *"Foundations of User-Centric Cell-Free Massive MIMO"*, Foundations and Trends in Signal Processing, 2021.
3. 方志玉 等，*"面向 Cell-free 架构的联合通信感知一体化波束成形与接入点匹配优化"*，2026（见 `D:\辅修毕设\产出\04_Fang_2026_*.md`）。
4. Y.-E. Shu, *"ISAC MIMO Beamforming — a minimal, reproducible case study"*, NTU ADSP term paper（`ianshu1230/isac-mimo-beamforming`）。
5. Z. Zhang 等，*"An Overview of Signal Processing Techniques for Joint Communication and Radar Sensing"*。

