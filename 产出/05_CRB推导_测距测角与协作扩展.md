# CRB 推导：测距、测角与协作扩展（面向协作通感一体化联合波束成形）

> **文档用途** 服务于毕设“通信感知联合波束成形”的理论章节与仿真指标定义。
> 前三节给出 CRB 的来源与通用公式；第 4–6 节给出**测角**与**测距**的完整闭式推导；第 7 节把它扩展到多节点协作；第 8 节说明发射波束增益如何进入 CRB，并把 CRB 指标变成联合优化里的约束；第 9–10 节给数值算例、仿真代码和常见错误。
>
> **可复现性** 文中所有闭式都用“直接构造复高斯 FIM 再求逆”的方式逐项核对过，脚本见 `工作材料/crb_verify.py`（测角 48 组参数比值 1.00000，测距偏差 <0.05%，多点定位与理论式 $2R\sigma_\theta/\sqrt M$ 完全一致）。

---

## 0 记号与约定

| 符号 | 含义 |
| --- | --- |
| $N$ | 单节点天线数（均匀线阵 ULA） |
| $d,\ \lambda$ | 阵元间距、载波波长；$d/\lambda$ 常取 $1/2$ |
| $\theta$ | 目标方向与**阵列法线（broadside）**的夹角，$\theta\in(-\pi/2,\pi/2)$ |
| $\mathbf a(\theta)$ | 阵列导向矢量 |
| $\mathbf w_m$ | 节点 $m$ 的发射波束成形向量 |
| $s(t)$ | 已知发射波形（导频/感知序列），能量 $E_s$ |
| $\beta,\ \alpha$ | 复幅度：$\alpha$ 为信道+目标散射系数，$\beta$ 为阵列输出端等效复幅度 |
| $\sigma^2$ | 每阵元复高斯噪声方差，$\mathbf n\sim\mathcal{CN}(\mathbf 0,\sigma^2\mathbf I)$ |
| $L$ | 快拍/脉冲数（相干积累） |
| $\beta_{\rm rms}$ | 波形均方根带宽（Hz） |
| $\gamma$ | 每阵元回波信噪比 $\gamma=|\beta|^2/\sigma^2$ |

导向矢量取**法线为参考、半波长间距**的形式：

$$
\mathbf a(\theta)=\Big[1,\ e^{j2\pi\frac{d}{\lambda}\sin\theta},\ \dots,\ e^{j2\pi\frac{d}{\lambda}(N-1)\sin\theta}\Big]^{T},
\qquad \|\mathbf a(\theta)\|^2=N .
$$

若你的阵列以**轴线**为参考（端射为 0°），把下文的 $\cos\theta$ 换成 $\sin\theta$ 即可，结论形式不变。

**单节点回波模型**（单点目标、单基地、匹配滤波后去载频并按距离对齐）：

$$
\mathbf r(l)=\beta\,\mathbf a(\theta)+\mathbf n(l),\qquad l=1,\dots,L,
\qquad \beta=\alpha\,\mathbf a^{T}(\theta)\mathbf w .
$$

注意 $\beta$ 里已经含了发射波束增益：$|\beta|^2=|\alpha|^2\,g(\theta)$，其中 $g(\theta)=|\mathbf a^{T}(\theta)\mathbf w|^2$ 就是发射波束方向图在第 $\theta$ 个方向的功率增益（第 8 节专门用它）。

### 0.1 为什么 $\beta=\alpha\,\mathbf a^{T}(\theta)\mathbf w$（模型的三步来历）

**(1) 发射端的相干叠加是 $\mathbf a^{T}\mathbf w$，不是 $\mathbf a^{H}\mathbf w$。** 阵元 $n$ 沿 x 轴排布、目标在 $\theta$ 方向时，它比参考阵元近 $n d\sin\theta$，到得早、相位超前：

$$
\text{阵元 }n\text{ 的相位因子}=e^{+j2\pi\frac{d}{\lambda}n\sin\theta}=a_n(\theta),
\qquad
\text{远场合成场}\propto\sum_n a_n(\theta)x_n=\mathbf a^{T}(\theta)\mathbf x=\big(\mathbf a^{T}(\theta)\mathbf w\big)s(t).
$$

所以目标处收到的是**复标量** $\mathbf a^{T}(\theta)\mathbf w$ 乘波形。波束指向 $\theta$ 时取 $\mathbf w\propto\mathbf a^{*}(\theta)$（共轭），此时 $\mathbf a^{T}\mathbf w=\sqrt{NP}$；由 Cauchy–Schwarz 有

$$
|\mathbf a^{T}(\theta)\mathbf w|^{2}\le\|\mathbf a\|^{2}\|\mathbf w\|^{2}=NP
\quad(\text{上界是 }NP\text{，不是 }N^{2}P).
$$

**(2) 点目标只给出一个共同复振幅（所以 $\beta$ 是标量）。** 远场下回波对所有接收阵元是同一个平面波，故

$$
\beta=\underbrace{\alpha}_{\text{散射}\times\text{双程损耗}\times e^{j\varphi}}\cdot\underbrace{\mathbf a^{T}(\theta)\mathbf w}_{\text{发射复增益}},
\qquad
|\alpha|^{2}=\frac{\lambda^{2}\sigma_{\rm RCS}}{(4\pi)^{3}R^{4}},
$$

后者由单基地雷达方程 $P_r=P_tG_tG_r\lambda^{2}\sigma/((4\pi)^{3}R^{4})$ 反推（与 $|\alpha|^{2}|\mathbf a^{T}\mathbf w|^{2}N$ 完全一致）。

**(3) 接收端又“摊开”成 $\mathbf a(\theta)$。** 回波从 $\theta$ 方向来，各阵元相对相位仍为 $a_n(\theta)$，故 $\mathbf r=\beta\mathbf a(\theta)+\mathbf n$。

合并三步得到往返（秩 1）形式，以及两个直接用得上的结论：

$$
\mathbf r=\alpha\big[\mathbf a(\theta)\mathbf a^{T}(\theta)\big]\mathbf w\,s+\mathbf n
\quad\Longrightarrow\quad
\begin{cases}
\text{双程阵列增益}=N(\text{发})\times N(\text{收})=N^{2}\\
\text{多目标时秩}=\text{目标数（自由度约束的来源）}
\end{cases}
$$

双基地/协作时只换热的部分：$\mathbf r=\alpha\,\mathbf a_R(\theta_R)\mathbf a_T^{T}(\theta_T)\mathbf w+\mathbf n$，形状不变，节点可以只发或只收。

> **两个常见错误**：(i) 发射端误用 $\mathbf a^{H}\mathbf w$（那是接收匹配滤波式）；(ii) 把 $|\mathbf a^{T}\mathbf w|^{2}$ 的上界记成 $N^{2}P$。另外，估计角度时**不要**先做接收波束成形——角度信息就在跨阵元的相位斜率里，合并成标量就抹掉了（CRB 用 $\|\mathbf P^{\perp}_{\mathbf a}\mathbf a'\|^{2}$ 正是要利用这个斜率）。

### 0.2 逐步推导（含相位记账与远场验证）

**几何**：阵列置于 $x$ 轴，阵元 $n$ 位于 $(nd,0)$；目标位于 $R(\sin\theta,\cos\theta)$，$\theta$ 自阵列法线量起。

**(1) 阵元到目标的距离**

$$
d_n=\sqrt{(R\sin\theta-nd)^{2}+(R\cos\theta)^{2}}
=\sqrt{R^{2}-2R\,nd\sin\theta+(nd)^{2}}
\approx R-nd\sin\theta,
\qquad \text{误差 }O\big((nd)^{2}/R\big).
$$

**(2) 发射：各阵元的场在目标处相加**

$$
x_n(t)=w_n\,s(t)\,e^{j2\pi f_ct}
\ \xrightarrow{\ \text{传播}\ }\
\frac{w_n\,s(t-\tau_n)}{4\pi d_n}\,e^{j2\pi f_c(t-\tau_n)},
\qquad \tau_n=\frac{d_n}{c}.
$$

两个关键替换：

$$
e^{-j2\pi f_c\tau_n}=e^{-j2\pi f_cR/c}\cdot e^{+j2\pi\frac{d}{\lambda}n\sin\theta}
=e^{-j2\pi f_cR/c}\,a_n(\theta),
\qquad
s(t-\tau_n)\approx s(t-R/c)\quad(\text{窄带}).
$$

第二个替换就是**窄带（平面波前）假设**：跨阵元的包络时延差 $(Nd\sin\theta)/c$ 远小于 $1/B$。于是目标处的总场

$$
y_{\rm tg}(t)=\frac{1}{4\pi R}e^{-j2\pi f_cR/c}\Big(\sum_n a_n(\theta)w_n\Big)s\!\left(t-\frac{R}{c}\right)
=\frac{\mathbf a^{T}(\theta)\mathbf w}{4\pi R}e^{-j2\pi f_cR/c}s\!\left(t-\frac{R}{c}\right).
$$

**(3) 散射**：点目标乘复散射系数 $\kappa$（$|\kappa|^2=4\pi\lambda^2\sigma_{\rm RCS}$，含随机相位）。

**(4) 回传：同一几何反过来，得到向量**

$$
r_m(t)=\kappa\,\frac{y_{\rm tg}(t-\tau'_m)}{4\pi d_m}e^{-j2\pi f_c\tau'_m},
\qquad \tau'_m=\frac{R-md\sin\theta}{c},
$$

整理后（$e^{-j2\pi f_c(\tau_n+\tau'_m)}=e^{-j4\pi R/\lambda}a_n(\theta)a_m(\theta)$）：

$$
r_m(t)=\underbrace{\frac{\kappa\,\big(\mathbf a^{T}(\theta)\mathbf w\big)}{(4\pi R)^{2}}e^{-j4\pi R/\lambda}}_{\text{与 }m\text{ 无关的公共复振幅}}\cdot a_m(\theta)\cdot s\!\left(t-\frac{2R}{c}\right).
$$

**(5) 匹配滤波 + 距离对齐**：$s(t-2R/c)$ 变成常数（能量归一化后为 1），噪声仍在每个阵元上，于是

$$
\mathbf r(l)=\beta\,\mathbf a(\theta)+\mathbf n(l),
\qquad
\beta=\underbrace{\frac{\kappa}{(4\pi R)^{2}}e^{-j4\pi R/\lambda}}_{\alpha}\cdot\mathbf a^{T}(\theta)\mathbf w .
$$

**相位/幅度记账表**

| 因子 | 物理来源 | 去向 |
| --- | --- | --- |
| $e^{+j2\pi\frac{d}{\lambda}n\sin\theta}$ | 阵元 $n$ 比参考阵元近 $nd\sin\theta$（发） | 进 $\mathbf a^{T}(\theta)$ |
| $e^{+j2\pi\frac{d}{\lambda}m\sin\theta}$ | 回波到阵元 $m$ 的同一几何（收） | 进 $\mathbf a(\theta)$ |
| $e^{-j4\pi R/\lambda}$ | 往返载波相位（每移动 $\lambda/8$ 就转 90°） | 进 $\alpha$ |
| $(4\pi R)^{-2}$ | 双程自由空间损耗 | 进 $\alpha$ |
| $\kappa$ | 目标散射（RCS + 随机相位） | 进 $\alpha$ |
| $s(t-\cdot)$ | 波形与公共时延 | 匹配滤波后消失 |

**远场验证**（按真实几何逐阵元传播、散射、回传、匹配滤波，再与 $\beta\mathbf a(\theta)$ 比较；脚本 `工作材料/beta_model_check.py`）：

| $R$ | $\|\mathbf r-\beta\mathbf a\|/\|\beta\mathbf a\|$ | 近场曲率相位 $\frac{2\pi}{\lambda}\frac{((N-1)d)^2\cos^2\theta}{2R}$ |
| --- | --- | --- |
| 50 m | $2.3\times10^{-2}$ | 0.068 rad |
| 500 m | $2.3\times10^{-3}$ | 0.0068 rad |
| 5 km | $3.4\times10^{-4}$ | 0.00068 rad |
| 50 km | $2.5\times10^{-4}$ | 0.00007 rad |

残差随 $1/R$ 下降：**远场极限下 $\mathbf r=\beta\mathbf a(\theta)$ 严格成立**，剩下的都是二次相位项（球面波前）。同一脚本还给出：$|\mathbf a^{T}\mathbf w|^{2}=N P$（匹配时取到上界），而误用 $|\mathbf a^{H}\mathbf w|^{2}$ 会低 $19.6$ dB——这正是"发射用转置"的量化证据。

**前提被破坏时会发生什么**（写进论文的"模型适用条件"）

| 破坏的前提 | 后果 | 处理方式 |
| --- | --- | --- |
| 远场（$R\gtrsim 2D^{2}/\lambda$） | $\mathbf a$ 变成同时依赖 $\theta$ 与 $R$ 的球面波矢量 | 近场 CRB，需估 $(\theta,R)$ 二维参数 |
| 窄带（$B\cdot Nd\sin\theta/c\ll1$） | 包络不能对齐，出现波束斜视（beam squint） | 真延时或频域相位补偿，按子带处理 |
| 无多径 | $\mathbf r=\sum_l\beta_l\mathbf a(\theta_l)+\mathbf n$，不再是秩 1 | 把多径当干扰（波束置零）或当观测（增大几何） |
| 阵元共用本振 | $\mathbf w$ 无法形成相干波束 | 相位同步/校准；协作场景即"相干 vs 非相干"分界 |
| 单点目标 | 扩展目标不再是单一 $\mathbf a(\theta)$ | 目标回波建模为积分或分布式散射中心 |

---

## 1 CRB 是什么、为什么成立

### 1.1 定义

设观测 $\mathbf y$ 的概率密度为 $p(\mathbf y;\boldsymbol\xi)$，未知**确定性**参数 $\boldsymbol\xi\in\mathbb R^{K}$。定义得分函数与 Fisher 信息矩阵（FIM）：

$$
\boldsymbol\psi(\mathbf y;\boldsymbol\xi)=\frac{\partial\ln p(\mathbf y;\boldsymbol\xi)}{\partial\boldsymbol\xi},
\qquad
\mathbf I(\boldsymbol\xi)=\mathbb E\big[\boldsymbol\psi\boldsymbol\psi^{T}\big]
=-\mathbb E\!\left[\frac{\partial^2\ln p}{\partial\boldsymbol\xi\partial\boldsymbol\xi^{T}}\right].
$$

**Cramér–Rao 界**：对任意**无偏**估计 $\hat{\boldsymbol\xi}$，

$$
\operatorname{Cov}(\hat{\boldsymbol\xi})\ \succeq\ \mathbf I^{-1}(\boldsymbol\xi),
\qquad\text{标量情形：}\ \operatorname{Var}(\hat\xi)\ \ge\ \frac{1}{I(\xi)} .
$$

这里 $\succeq$ 表示矩阵半正定序，即对任意非零 $\mathbf u$ 有 $\mathbf u^{T}\operatorname{Cov}(\hat{\boldsymbol\xi})\mathbf u\ge \mathbf u^{T}\mathbf I^{-1}\mathbf u$。

### 1.2 证明（标量，两行）

无偏性 $\int \hat\xi(\mathbf y)p(\mathbf y;\xi)\,d\mathbf y=\xi$ 两边对 $\xi$ 求导：

$$
\int \hat\xi\,\frac{\partial p}{\partial\xi}\,d\mathbf y=1
\ \Longrightarrow\
\mathbb E\big[\hat\xi\,\psi\big]=1
\ \Longrightarrow\
\mathbb E\big[(\hat\xi-\xi)\psi\big]=1 .
$$

对随机变量 $\hat\xi-\xi$ 与 $\psi$ 用 Cauchy–Schwarz：

$$
1=\mathbb E\big[(\hat\xi-\xi)\psi\big]^{2}
\le \mathbb E\big[(\hat\xi-\xi)^{2}\big]\ \mathbb E\big[\psi^{2}\big]
=\operatorname{Var}(\hat\xi)\cdot I(\xi).
$$

向量情形把 Cauchy–Schwarz 换成矩阵形式，得到 $\operatorname{Cov}(\hat{\boldsymbol\xi})\succeq\mathbf I^{-1}$。

### 1.3 三个必须记住的性质

1. **只在无偏类里成立**：有偏估计（如某些正则化、稀疏估计）可以低于 CRB，此时应比较 MSE 并加上偏差项。
2. **可达性**：高信噪比下最大似然估计的方差趋于 CRB；低信噪比会出现"门限效应"，仿真 RMSE 会明显偏离 CRB 之上。
3. **可加性**：若同一参数由若干**独立**观测共同估计，则 FIM 相加（第 7 节协作部分全靠这一条）。

---

## 2 复高斯观测下的 Fisher 信息

设 $\mathbf y=\boldsymbol\mu(\boldsymbol\xi)+\mathbf n$，$\mathbf n\sim\mathcal{CN}(\mathbf 0,\mathbf C)$ 且与 $\boldsymbol\xi$ 独立，$\mathbf C$ 已知。令

$$
\mathbf D(\boldsymbol\xi)=\frac{\partial\boldsymbol\mu}{\partial\boldsymbol\xi}
=\Big[\frac{\partial\boldsymbol\mu}{\partial\xi_1},\dots,\frac{\partial\boldsymbol\mu}{\partial\xi_K}\Big]
\in\mathbb C^{N\times K},
$$

（$\boldsymbol\xi$ 视为实参数向量）则

$$
\boxed{\ \mathbf I(\boldsymbol\xi)=2\,\mathrm{Re}\Big\{\mathbf D^{H}\mathbf C^{-1}\mathbf D\Big\}\ }
$$

**推导**：$\ln p=-(\mathbf y-\boldsymbol\mu)^{H}\mathbf C^{-1}(\mathbf y-\boldsymbol\mu)-\ln\det(\pi\mathbf C)$，于是

$$
\frac{\partial\ln p}{\partial\xi_i}
=2\,\mathrm{Re}\Big\{(\mathbf y-\boldsymbol\mu)^{H}\mathbf C^{-1}\frac{\partial\boldsymbol\mu}{\partial\xi_i}\Big\},
$$

$$
\frac{\partial^{2}\ln p}{\partial\xi_i\partial\xi_j}
=-2\,\mathrm{Re}\Big\{\frac{\partial\boldsymbol\mu^{H}}{\partial\xi_i}\mathbf C^{-1}\frac{\partial\boldsymbol\mu}{\partial\xi_j}\Big\},
$$

取负期望即得 $\mathbf I_{ij}=2\mathrm{Re}\{\mathbf d_i^{H}\mathbf C^{-1}\mathbf d_j\}$。

**白噪声特例** $\mathbf C=\sigma^2\mathbf I$：$\mathbf I=\frac{2}{\sigma^2}\mathrm{Re}\{\mathbf D^{H}\mathbf D\}$。本文后续都用这一形式。

---

## 3 未知复幅度：用投影"消去"冗余参数

目标回波的复幅度（RCS、双程损耗、随机初相）几乎总是未知的，但它不是我们关心的参数，属于**冗余参数（nuisance parameter）**。处理方法是分块 FIM 的 Schur 补。

把参数排成 $\boldsymbol\xi=[\theta,\ \mathrm{Re}\beta,\ \mathrm{Im}\beta]^{T}$，$\mathbf D=[\,\beta\mathbf a'(\theta),\ \mathbf a(\theta),\ j\mathbf a(\theta)\,]$（记 $\mathbf a'=\partial\mathbf a/\partial\theta$）。分块：

$$
\mathbf I=\begin{bmatrix}
I_{\theta\theta} & \mathbf I_{\theta\beta}\\
\mathbf I_{\beta\theta} & \mathbf I_{\beta\beta}
\end{bmatrix},
\qquad
\mathbf I_{\beta\beta}=\frac{2\|\mathbf a\|^{2}}{\sigma^{2}}\mathbf I_2
=\frac{2N}{\sigma^{2}}\mathbf I_2 .
$$

等价（有效）Fisher 信息为

$$
I_{\rm eq}(\theta)=I_{\theta\theta}-\mathbf I_{\theta\beta}\mathbf I_{\beta\beta}^{-1}\mathbf I_{\beta\theta}
=\frac{2|\beta|^{2}}{\sigma^{2}}\Big(\|\mathbf a'\|^{2}-\frac{|\mathbf a^{H}\mathbf a'|^{2}}{\|\mathbf a\|^{2}}\Big)
=\frac{2|\beta|^{2}}{\sigma^{2}}\big\|\mathbf P^{\perp}_{\mathbf a}\mathbf a'\big\|^{2},
$$

$$
\mathbf P^{\perp}_{\mathbf a}=\mathbf I-\frac{\mathbf a\mathbf a^{H}}{\|\mathbf a\|^{2}} .
$$

**物理解释**：复幅度未知，意味着观测中"沿 $\mathbf a$ 方向"（以及"沿 $j\mathbf a$ 方向"）的分量只能用来估计幅度和相位，不能用来估计角度；可用的信息只有导数 $\mathbf a'$ 在 $\mathbf a$ 的正交补上的那一部分。**这一步最容易漏，漏掉会把 CRB 算小 3–4 倍**（见第 9 节）。

可以验证结果与 $\beta$ 的相位 $\angle\beta$ 无关（相位只是一个全局旋转），这正是我们期望的性质。

---

## 4 测角 CRB（ULA，未知复幅度）

### 4.1 求导

$$
\mathbf a'(\theta)=\frac{\partial\mathbf a}{\partial\theta}
=j\,k\,\mathbf D_N\,\mathbf a(\theta),
\qquad k=\frac{2\pi d}{\lambda}\cos\theta,\quad
\mathbf D_N=\mathrm{diag}(0,1,\dots,N-1).
$$

### 4.2 两个二次型

$$
\|\mathbf a'\|^{2}=k^{2}\sum_{n=0}^{N-1}n^{2}
=k^{2}\,\frac{(N-1)N(2N-1)}{6},
$$

$$
\frac{|\mathbf a^{H}\mathbf a'|^{2}}{\|\mathbf a\|^{2}}
=\frac{k^{2}\big(\sum_n n\big)^{2}}{N}
=k^{2}\,\frac{N(N-1)^{2}}{4}.
$$

### 4.3 投影分量（关键一步）

$$
\big\|\mathbf P^{\perp}_{\mathbf a}\mathbf a'\big\|^{2}
=k^{2}\left[\frac{(N-1)N(2N-1)}{6}-\frac{N(N-1)^{2}}{4}\right]
=k^{2}\,\frac{N(N-1)(N+1)}{12}
=k^{2}\,\frac{N(N^{2}-1)}{12}.
$$

### 4.4 结果

$$
\boxed{\ \mathrm{CRB}_{\theta}=\frac{1}{L\,I_{\rm eq}(\theta)}
=\frac{6\,\sigma^{2}}{L\,|\beta|^{2}\,k^{2}\,N(N^{2}-1)}
=\frac{6}{L\,\gamma\,k^{2}\,N(N^{2}-1)}\ }
\qquad [\mathrm{rad}^{2}]
$$

代入 $d=\lambda/2$（$k=\pi\cos\theta$）：

$$
\mathrm{CRB}_{\theta}=\frac{6}{L\,\gamma\,\pi^{2}\cos^{2}\theta\ N\,(N^{2}-1)},
\qquad
\sigma_{\theta}\ [\mathrm{deg}]=\frac{180}{\pi}\sqrt{\mathrm{CRB}_\theta}.
$$

一般阵元间距用 $\big\|\mathbf P^{\perp}_{\mathbf a}\mathbf a'\big\|^{2}=k^{2}\big(\sum n^{2}-\frac{(\sum n)^{2}}{N}\big)$ 更稳妥（$d=\lambda/2$ 时二者恒等，已数值验证）。

### 4.5 三条推论（写进论文讨论部分）

1. **孔径律**：$N\gg1$ 时 $\mathrm{CRB}_\theta\propto 1/(L\gamma N^{3})$。$N$ 加倍，角度精度改善约 **8 倍（9 dB）**——这是"天线越多越准"的定量版本，也是大规模阵列用于感知的根本原因。
2. **端射变差**：因子 $\cos^{2}\theta$ 说明偏离法线时精度下降——端射方向有效孔径（投影口径）变小。因此**波束指向与目标方位的匹配**会直接体现在 CRB 里，不是只影响波束增益。
3. **与幅度是否已知有关**：若复幅度已知（非随机目标、或已通过长时间积累估出），无需投影，此时
$$
\mathrm{CRB}_{\theta}^{\text{已知幅度}}
=\frac{3}{L\,\gamma\,k^{2}(N-1)N(2N-1)},
$$
与未知幅度情形相差因子 $\dfrac{2(2N-1)}{N+1}$（$N=8$ 时约 3.3 倍，渐近约 4 倍）。**不同教材里"3"与"6"的差别往往来自这里，而不是算错**；写论文时务必注明建模假设。

---

## 5 测距 CRB（时延，均方根带宽）

### 5.1 模型

单目标、单基地，回波为发射波形的时延副本（先只考虑时延 $\tau$，双程距离 $R=c\tau/2$）：

$$
r(t)=\beta\,s(t-\tau)+n(t),\qquad \frac{\partial r}{\partial\tau}=-\beta\,\dot s(t-\tau).
$$

$\dot s=\mathrm ds/\mathrm dt$。由第 2 节（连续时间白噪声，功率谱密度 $N_0$）：

$$
I(\tau)=\frac{2|\beta|^{2}}{N_0}\int|\dot s(t-\tau)|^{2}\,\mathrm dt
=\frac{2|\beta|^{2}}{N_0}\int|\dot s(t)|^{2}\,\mathrm dt .
$$

### 5.2 Parseval + 均方根带宽

把 $\dot s$ 换到频域：$\mathcal F\{\dot s\}=j2\pi f\,S(f)$，于是

$$
\int|\dot s(t)|^{2}\,\mathrm dt
=\int(2\pi f)^{2}|S(f)|^{2}\,\mathrm df
=4\pi^{2}\beta_{\rm rms}^{2}E_s,
\qquad
\beta_{\rm rms}^{2}=\frac{\int f^{2}|S(f)|^{2}\,\mathrm df}{\int|S(f)|^{2}\,\mathrm df},
\quad E_s=\int|S(f)|^{2}\mathrm df .
$$

（已用高斯脉冲数值验证：$\int|\dot s|^{2}\mathrm dt=4\pi^2\beta_{\rm rms}^2E_s$，误差 $10^{-6}$ 量级。）

### 5.3 结果

$$
I(\tau)=\frac{8\pi^{2}\beta_{\rm rms}^{2}\,|\beta|^{2}E_s}{N_0},
\qquad
\boxed{\ \mathrm{CRB}_{\tau}=\frac{1}{8\pi^{2}\beta_{\rm rms}^{2}\,\gamma_E}\ }
\quad [\mathrm{s}^{2}],\qquad \gamma_E=\frac{|\beta|^{2}E_s}{N_0}
$$

$$
\boxed{\ \mathrm{CRB}_{R}=\Big(\frac{c}{2}\Big)^{2}\mathrm{CRB}_{\tau}
=\frac{c^{2}}{32\pi^{2}\beta_{\rm rms}^{2}\,\gamma_E}\ }
\quad [\mathrm{m}^{2}]
$$

$L$ 个脉冲相干积累时 $\gamma_E\to L\gamma_E$。

**矩形谱（带宽 $B$）的常用特例**：$\beta_{\rm rms}^{2}=B^{2}/12$，于是

$$
\mathrm{CRB}_{R}=\frac{3c^{2}}{8\pi^{2}B^{2}\gamma_E}
\simeq 0.15\ \frac{(c/2B)^{2}}{\gamma_E},
$$

即 CRB 的标准差约为"距离分辨率 $c/2B$"的 $0.39/\sqrt{\gamma_E}$ 倍：**分辨率是分辨两个目标的能力，CRB 是单目标参数估计的精度下限，两者不是一回事**，不要混用。

**关于未知复幅度**：时延的投影项为 $|\langle s,\dot s\rangle|^{2}/E_s$，而 $\langle s,\dot s\rangle=j2\pi\bar f E_s$（$\bar f$ 为谱质心）。只要波形谱关于载频对称（$\bar f=0$，OFDM 关闭直流子载波、对称导频都满足），该项为零，5.3 的结论无需修正；否则要用 $\|\dot s\|^{2}-\frac{|\langle s,\dot s\rangle|^{2}}{E_s}$ 代替 $\|\dot s\|^{2}$。

---

## 6 角度–时延联合 FIM 与可分性

联合参数 $[\tau,\theta]$，交叉项

$$
\mathbf I_{\tau\theta}=2\,\mathrm{Re}\Big\{(\beta\dot s\otimes\mathbf a)^{H}(\beta s\otimes\mathbf a')\Big\}
=2|\beta|^{2}\,\mathrm{Re}\big\{\langle\dot s,s\rangle\,\langle\mathbf a,\mathbf a'\rangle\big\}
\propto \bar f\cdot k .
$$

结论：**当波形谱质心 $\bar f=0$ 时交叉项为零，测角与测距的 FIM 分块对角，两个 CRB 可以分别计算**（这也是仿真里可以分开画两条 CRB 曲线的依据）。若存在未知多普勒频移，则 $\tau$ 与 $f_D$ 强耦合，必须做距离–多普勒二维 FIM 求逆，此时"距离–速度模糊"会显著抬高 CRB。

---

## 7 多节点协作：CRB 怎么随节点数下降

### 7.1 单参数：FIM 直接相加

节点间噪声独立、参数**同一个**（如共同的目标位置），则

$$
\mathbf I_{\rm tot}(\boldsymbol\xi)=\sum_{m=1}^{M}\mathbf I_m(\boldsymbol\xi),
\qquad
\mathrm{CRB}=\Big(\sum_m\mathbf I_m\Big)^{-1}.
$$

若 $M$ 个节点条件相同（同 $N$、同 $\gamma$、同视角），$\mathrm{CRB}\propto 1/M$：**标准差按 $1/\sqrt M$ 下降**（$M=4$ 时 CRB 改善 6 dB，$M=8$ 时 9 dB）。这与通信里的分集增益是同一个数学结构。

### 7.2 目标位置：链式法则 + 几何因子（GDOP）

节点 $m$ 测得自己的视角 $\theta_m$ 与距离 $r_m$，它们都是目标位置 $\mathbf p$ 的函数。每节点贡献

$$
\mathbf J_m=\frac{\partial[\theta_m,r_m]}{\partial\mathbf p}
=\begin{bmatrix}\mathbf u_{\perp,m}^{T}/r_m\\[2pt] \mathbf u_m^{T}\end{bmatrix},
\qquad
\boldsymbol\Lambda_m=\mathrm{diag}\Big(\frac{1}{\mathrm{CRB}_{\theta,m}},\ \frac{1}{\mathrm{CRB}_{r,m}}\Big),
$$

$$
\boxed{\ \mathbf F(\mathbf p)=\sum_{m}\mathbf J_m^{T}\boldsymbol\Lambda_m\mathbf J_m,
\qquad
\operatorname{CRB}(\mathbf p)=\mathbf F^{-1}(\mathbf p)\ }
$$

$\mathbf u_m$ 为节点指向目标的单位视线向量，$\mathbf u_{\perp,m}$ 为其法向。位置误差的 RMS 半径 $=\sqrt{\mathrm{tr}\{\operatorname{CRB}(\mathbf p)\}}$。

**几何直觉与一个算例**：若只有角度观测、目标在半径 $R$ 的圆心上、$M$ 个节点均匀分布在圆周上、每节点角度标准差 $\sigma_\theta$，则角度信息矩阵为 $\frac{M}{2R^{2}\sigma_\theta^{2}}\mathbf I$，故

$$
\sqrt{\mathrm{tr}\{\operatorname{CRB}(\mathbf p)\}}=\frac{2R\sigma_\theta}{\sqrt M}.
$$

取 $R=50$ m、$\sigma_\theta=0.1^\circ$：$M=3$ 时约 10.1 cm，$M=4$ 时 8.7 cm，$M=8$ 时 6.2 cm。

**单节点的致命问题**：$M=1$ 时 $\mathbf F$ 秩为 1（只有一个方向的观测），只能定横向位置，沿视线方向完全不可辨（CRB 无穷大）。这正是任务书要求"多节点协作"的最硬的数学理由——**协作不是为了把 SNR 抬一点，而是为了把秩亏的观测变成可解**。多节点同侧、共线时同样会病态，所以**节点布局（几何）与波束指向一样是设计变量**。

### 7.3 相干 vs 非相干

- **信号级（相干）融合**：节点间载波相位已校准，可把 $M$ 个阵列拼成一个虚拟大孔径阵列 $\mathbf a_{\rm vir}(\theta)=[\mathbf a_1^{T}e^{j\phi_1},\dots,\mathbf a_M^{T}e^{j\phi_M}]^{T}$，等效阵元数 $\sum N_m$、等效孔径 $D_{\rm tot}$。此时角度 FIM 近似 $\propto (D_{\rm tot}/\lambda)^{2}\sum N_m$，精度可以远好于 7.1 的线性叠加。
- **数据级（非相干）融合**：节点各自处理、只交换估计值或信号级统计量，则只能用 7.1/7.2 的加性结果，精度随 $\sqrt M$ 改善，但对相位误差稳健。

**相位误差的代价**：设第 $m$ 个节点的本振相位误差 $\phi_m\sim\mathcal N(0,\sigma_\phi^{2})$，相干合并的有效增益衰减因子为 $\big|\mathbb E[e^{j\phi_m}]\big|^{2}=e^{-\sigma_\phi^{2}}$。$\sigma_\phi=20^\circ$（0.35 rad）时衰减约 12%，$\sigma_\phi=60^\circ$ 时约 37%。这解释了综述里"20 ppm 时钟在 1 ms 内产生 20 ns 定时偏移、对应约 6 m 测距误差"的结论：**同步误差直接吃 CRB**，所以仿真里"相位误差 0/5/10/20°"这组变量是有物理依据的。

---

## 8 与联合波束成形的接口（本毕设的核心）

### 8.1 波束增益进入 CRB 的分母

回波复幅度 $\beta=\alpha\,\mathbf a^{T}(\theta)\mathbf w$，故每阵元回波 SNR

$$
\gamma=\frac{|\beta|^{2}}{\sigma^{2}}=\frac{|\alpha|^{2}g(\theta)}{\sigma^{2}},
\qquad g(\theta)=|\mathbf a^{T}(\theta)\mathbf w|^{2}\le N\|\mathbf w\|^{2}.
$$

代入第 4 节：

$$
\boxed{\
\mathrm{CRB}_{\theta}
=\frac{6\,\sigma^{2}}{L\,|\alpha|^{2}\,g(\theta)\,\pi^{2}\cos^{2}\theta\,N(N^{2}-1)}
\ }
$$

对称地，测距 CRB 也 $\propto 1/g(\theta)$。**结论：通信–感知的折中在 CRB 上的表现，就是"总功率如何在通信波束与感知波束之间分配"，而波束方向图 $g(\theta)$ 是那个唯一的接口。**

### 8.2 把 CRB 指标变成优化约束

要求 $\mathrm{CRB}_\theta\le\varepsilon$，等价于对波束增益的下界约束：

$$
g(\theta)\ \ge\ G_{\min}
\triangleq\frac{6\,\sigma^{2}}{L\,|\alpha|^{2}\,\pi^{2}\cos^{2}\theta\,N(N^{2}-1)\,\varepsilon}
\ \Longleftrightarrow\
\big|\mathbf a^{T}(\theta)\mathbf w\big|^{2}\ge G_{\min}.
$$

这与"感知方向接收功率不低于门限"的约束**同形**（方志玉等 2026 的 Cell-free 工作里就是这一条），因此可以直接沿用其 SOCP/满意度最大化框架；差别只在于门限 $G_{\min}$ 由 CRB 指标反解得到，而不是拍一个数。

### 8.3 一句可直接写进论文的话

> 在单目标、未知复幅度、白噪声假设下，测角精度上限只通过发射波束在目标方向的功率增益 $g(\theta)$ 依赖波束成形向量；因此通信感知联合波束成形问题可以写成"最大化最小通信满意度 s.t. $g(\theta_m)\ge G_{\min}(m)$"，其中 $G_{\min}$ 由 CRB 门限解析给出。

---

## 9 数值算例（可直接放进论文的表格）

**测角**：$d=\lambda/2$、$\theta=0^\circ$、未知复幅度，$\sigma_\theta$ 单位度：

| $N$ | $L=1$, $\gamma=0$ dB | $L=1$, $\gamma=10$ dB | $L=1$, $\gamma=20$ dB | $L=64$, $\gamma=10$ dB |
| --- | --- | --- | --- | --- |
| 4 | 5.767 | 1.824 | 0.577 | — |
| 8 | 1.990 | 0.629 | 0.199 | 0.0787 |
| 16 | 0.699 | 0.221 | 0.070 | 0.0276 |
| 32 | 0.247 | 0.078 | 0.025 | 0.0098 |
| 64 | 0.087 | 0.028 | 0.009 | — |

**测距**：矩形谱，$\sigma_R$ 单位 m：

| $B$ | 分辨率 $c/2B$ | $\gamma_E=0$ dB | $10$ dB | $20$ dB |
| --- | --- | --- | --- | --- |
| 20 MHz | 7.49 m | 2.922 | 0.924 | 0.292 |
| 100 MHz | 1.50 m | 0.584 | 0.185 | 0.058 |
| 400 MHz | 0.37 m | 0.146 | 0.046 | 0.015 |

**协作**：$M$ 个条件相同节点 → CRB $\propto1/M$，标准差 $\propto1/\sqrt M$。

---

## 10 仿真实现与常见错误

### 10.1 参考代码（可直接粘进你的 Python 仿真）

```python
import numpy as np

C0 = 299_792_458.0

def steering_ula(N, theta, d_lambda=0.5):
    n = np.arange(N)
    return np.exp(1j * 2*np.pi * d_lambda * n * np.sin(theta))

def crb_angle_ula(N, theta, snr_echo, L=1, d_lambda=0.5):
    """测角 CRB（rad^2）——未知复幅度、单目标、白噪声。
    snr_echo: 每阵元回波 SNR = |beta|^2/sigma^2
    """
    n = np.arange(N)
    k2 = (2*np.pi*d_lambda*np.cos(theta))**2
    proj = (n**2).sum() - (n.sum()**2)/N          # ||P_perp a'||^2 / k^2
    return 1.0 / (2.0 * snr_echo * L * k2 * proj)

def crb_range_rect(B, snr_energy, c=C0):
    """测距 CRB（m^2）——矩形谱、单目标。
    snr_energy: 匹配滤波后能量信噪比 |beta|^2 E_s / N0
    """
    beta2 = B**2 / 12.0
    return c**2 / (32*np.pi**2 * beta2 * snr_energy)

def crb_position(nodes, target, sigma_theta, sigma_r=None):
    """多节点角度(+测距)联合定位 CRB，返回 2x2 协方差与 RMS 半径。"""
    F = np.zeros((2, 2))
    for p in nodes:
        v = np.asarray(target, float) - np.asarray(p, float)
        r = np.linalg.norm(v); u = v / r; uperp = np.array([-u[1], u[0]])
        lam_theta = 1.0 / sigma_theta**2            # 统一 sigma_theta 的情形
        J = np.vstack([uperp / r, u])
        Lam = np.diag([lam_theta, 0.0 if sigma_r is None else 1.0/sigma_r**2])
        F += J.T @ Lam @ J
    return np.linalg.inv(F)
```

### 10.2 七条容易踩的坑

1. **忘了投影**（把 $\beta$ 当已知）：CRB 会小 3–4 倍，曲线好看但不真实。
2. **$d/\lambda$ 与 $\cos\theta$ 因子漏掉**：直接用 $1/(\gamma N^{3})$ 会把精度算得偏乐观，尤其在大角度。
3. **快拍数 $L$ 忘记乘**：CRB 与 $L$ 成反比（相干积累），仿真里若每帧只用一个脉冲就不要写 $L=64$。
4. **噪声口径不一致**：$\gamma$ 是"每阵元、每快拍"的 SNR；若你用的是合并后 SNR 或总能量 SNR，公式里的因子会差 $N$ 或 $L$。
5. **单位**：CRB 是**方差**（rad²、m²），与 RMSE（标准差）差一个开方；角度还要乘 $180/\pi$。
6. **把 CRB 当预测值**：低 SNR 时 ML 估计有门限效应，实测 RMSE 会高于 CRB；正确的用法是"高 SNR 段贴合、低 SNR 段偏离"，并把它作为观察点写进分析。
7. **把分辨率当精度**：$c/2B$、$\lambda/(N d\cos\theta)$ 是分辨能力；单目标参数估计精度由 CRB 描述。

### 10.3 建议在论文/汇报里怎么用

- 第 2 章（理论基础）：放第 2–5 节的推导，给出测角、测距两个闭式，并注明"未知复幅度"假设与 $d=\lambda/2$。
- 第 3 章（系统模型）：用第 8.1 节把 $\beta=\alpha\mathbf a^T\mathbf w$ 与波束向量连起来，说明 CRB 只通过 $g(\theta)$ 依赖 $\mathbf w$。
- 第 4 章（优化）：用第 8.2 节把"感知精度要求"写成波束增益下界约束，或用 $\mathrm{CRB}$ 的加权和作为感知侧目标。
- 第 5 章（仿真）：每条 RMSE 曲线同图叠一条 CRB 曲线（第 9 节量级可作 sanity check）；再画"CRB vs 节点数 / 相位误差 / 通信速率"的折中曲线——这就是综述 Fig. 12 那种图的"我的版本"。

---

## 附：一页速查

| 量 | 闭式（$d=\lambda/2$、未知复幅度、白噪声） |
| --- | --- |
| 测角方差 | $\mathrm{CRB}_\theta=\dfrac{6}{L\,\gamma\,\pi^{2}\cos^{2}\theta\,N(N^{2}-1)}$ rad² |
| 测距方差（时延） | $\mathrm{CRB}_\tau=\dfrac{1}{8\pi^{2}\beta_{\rm rms}^{2}\,\gamma_E}$ s² |
| 测距方差（距离） | $\mathrm{CRB}_R=\dfrac{c^{2}}{32\pi^{2}\beta_{\rm rms}^{2}\gamma_E}$ m²，矩形谱时 $=\dfrac{3c^{2}}{8\pi^{2}B^{2}\gamma_E}$ |
| 协作（同参数、$M$ 节点） | $\mathrm{CRB}=(\sum_m \mathbf I_m)^{-1}\approx \mathrm{CRB}_{\text{单节点}}/M$ |
| 定位（角度+测距） | $\mathbf F=\sum_m\mathbf J_m^{T}\boldsymbol\Lambda_m\mathbf J_m$，$\operatorname{CRB}(\mathbf p)=\mathbf F^{-1}$ |
| 与波束的关系 | $\gamma=|\alpha|^{2}g(\theta)/\sigma^{2}$，$g(\theta)=|\mathbf a^{T}(\theta)\mathbf w|^{2}$ |
| CRB 约束 → 波束约束 | $\mathrm{CRB}_\theta\le\varepsilon \iff g(\theta)\ge \dfrac{6\sigma^{2}}{L|\alpha|^{2}\pi^{2}\cos^{2}\theta\,N(N^{2}-1)\,\varepsilon}$ |
