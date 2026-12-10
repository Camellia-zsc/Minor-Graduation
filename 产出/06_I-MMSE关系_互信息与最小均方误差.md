# I–MMSE 关系：互信息对 SNR 的导数等于最小均方误差的一半

> **用途** 这是 Liu 等 2022 综述第 III 节（性能折中）、特别是 III-B“信息论极限”用到的那条关系：
> $$\frac{\mathrm d I(\mathrm{snr})}{\mathrm d\,\mathrm{snr}}=\frac12\,\mathrm{MMSE}(\mathrm{snr})$$
> 本文分两问回答：**（一）为什么 $I$ 可以代表速率；（二）这条式子有什么意义**。中间给出完整证明、复数基带版本、数值验证与易错点。
>
> **可复现性** 数值验证脚本：`工作材料/i_mmse_check.py`（BPSK／QPSK 精确积分加差分，比值 1.0000；高斯信源闭式手验完全相等）。
>
> **文献出处** Guo, Shamai, Verdú, *Mutual information and minimum mean-square error in Gaussian channels*, IEEE Trans. Inf. Theory, 51(4): 1261–1282, 2005；de Bruijn 恒等式见 Cover & Thomas《Elements of Information Theory》第 17 章；综述原文见 `02_Liu_2022_逐段中英对照校正版.md` 第 III-B 节。

---

## 0 记号与约定

**信道模型（先用实值）**

$$
Y=\sqrt{\mathrm{snr}}\;X+N,\qquad N\sim\mathcal N(0,1),\qquad \mathbb E[X^{2}]=1 ,
$$

输入分布 $p_X$ **任意**（不要求高斯）。记

$$
I(\mathrm{snr})=I(X;Y)=h(Y)-h(N)=h(Y)-\tfrac12\ln(2\pi e),
$$

$$
\mathrm{MMSE}(\mathrm{snr})=\mathbb E\Big[\big(X-\mathbb E[X\mid Y]\big)^{2}\Big]=\mathbb E\big[\mathrm{Var}(X\mid Y)\big],
$$

$$
J(Y)=\mathbb E\!\left[\Big(\frac{\partial \ln p_Y(y)}{\partial y}\Big)^{2}\right]
\quad(\text{密度对“平移”的 Fisher 信息}).
$$

**三条约定（因子 $\tfrac12$ 的全部来源）**

| 约定 | 本文取值 | 换成别的会怎样 |
| --- | --- | --- |
| 信号为**实值** | 1 个实维 | 复基带（2 实维）时因子 $\tfrac12\to1$，见第 5 节 |
| 噪声方差归一为 1，$\mathrm{snr}=1/\sigma^{2}$ | 是 | 若改用 $P/N_0$ 等其它定义需换算 |
| 熵用 **nats** | $\tfrac12\ln(2\pi e)$ | 换 bit 需除以 $\ln 2$ |

---

## 1 为什么 $I$ 可以代表速率

### 1.1 因为 $I$ 就是“可达速率的上确界”——Shannon 编码定理

对给定输入分布 $p_X$，信道编码定理（直接部分与逆定理部分）给出：

> 存在速率为 $R$ 的信道编码使最大错误概率 $\to 0$（码长 $n\to\infty$），**当且仅当** $R<I(X;Y)$。

因此 $I(X;Y)$ 是“这批输入下能可靠传输的最高速率”；对所有输入分布取最大，就是容量

$$
C=\max_{p_X} I(X;Y).
$$

高斯信道在高斯输入下取得该最大值：

$$
C=\tfrac12\ln(1+\mathrm{snr})\ \text{(实)}\qquad C=\ln(1+\mathrm{snr})\ \text{(复，每复符号)} .
$$

所以“$I$ 象征速率”不是比喻，而是**同一个量的两种叫法**：$I$ 是信息量（nats／信道使用），速率是它按 $\ln2$ 换算、按带宽缩放后的工程名字。

### 1.2 单位换算

| 说法 | 表达 | 例（实高斯，$\mathrm{snr}=10$） |
| --- | --- | --- |
| 每信道使用的信息量 | $I$ (nats) | 1.19895 nats |
| 每符号比特数 | $I/\ln 2$ (bit/symbol) | 1.7297 bit |
| 频谱效率 | $I/\ln 2$ (bit/s/Hz) | 1.7297 bit/s/Hz |
| 绝对速率 | $B\cdot I/\ln2$ (bit/s) | 带宽 100 MHz 时 173 Mbit/s |

### 1.3 为什么综述的横轴写 “average achievable rate” 而不是 “capacity”

三个原因，都写在综述第 III 节的语境里：

1. **输入被约束**。ISAC 的发射波形要兼顾感知：恒模／低 PAPR／有限星座／专用感知流，都不能取到“高斯输入”这个最优分布，因此实际速率是**该约束下**的 $I$，低于容量。数值例子（复基带，$\mathrm{snr}=10$ dB）：复高斯容量 $3.4594$ bit/symbol，而 QPSK 只能取到 $1.9936$ bit/symbol——那 $1.47$ bit 的差就是“为感知而牺牲的输入自由度”。
2. **多用户／多节点要平均**。速率要对用户或节点取平均（公平性、衰落、调度），所以是“average”。
3. **有限码长与实现开销**。信道编码定理是渐近结论，实际码长有限、导频与信令有开销，工程速率低于 $I$。

因此“可达速率”= 给定输入分布与实际约束下的 $I$（再取平均）。这也正是综述 Fig. 12 那种“平均可达速率 vs 检测概率”曲线能画出来的前提：两侧都是同一套信道条件下的量。

### 1.4 一句话

> $I$ 不是“象征”速率，而是速率的**上确界**；把 $I$ 按 $\ln2$ 换成比特、乘带宽、再按实际输入约束与平均方式取值，就得到工程意义上的“速率”。

---

## 2 三个量的位置关系

| 量 | 定义 | 含义 | 在毕设里对应 |
| --- | --- | --- | --- |
| $I(\mathrm{snr})$ | $h(Y)-h(N)$ | 接收信号中关于发送信号的信息量 | 通信侧：可达速率 |
| $\mathrm{MMSE}(\mathrm{snr})$ | $\mathbb E[\mathrm{Var}(X\mid Y)]$ | 后验方差，最优估计器剩下的误差 | 感知侧：参数估计精度（高 SNR 近似 CRB） |
| $J(Y)$ | $\mathbb E[(\partial_y\ln p_Y)^2]$ | 密度陡峭度／得分函数能量 | 桥梁 |

**核心事实**：$J$ 由 MMSE 完全决定（见 3.3 的 $J=1-\mathrm{snr}\cdot\mathrm{MMSE}$），而 $I$ 的变化率由 $J$ 决定（见 3.2 的 de Bruijn），于是 $I$ 与 MMSE 互相决定——一个给曲线，另一个就能反演出来。

---

## 3 证明（四步，全部是恒等式）

### 3.1 等价改写：把 snr 挪到噪声上

$$
Y=\sqrt{\mathrm{snr}}\Big(X+\frac{N}{\sqrt{\mathrm{snr}}}\Big)=\sqrt{\mathrm{snr}}\,(X+\sigma Z),
\qquad \sigma^{2}=\frac{1}{\mathrm{snr}},\quad Z\sim\mathcal N(0,1).
$$

缩放使熵平移 $\tfrac12\ln\mathrm{snr}$，结合 $\tfrac12\ln\mathrm{snr}=-\ln\sigma$：

$$
I(\sigma)=h(X+\sigma Z)-\ln\sigma-\tfrac12\ln(2\pi e).
$$

### 3.2 de Bruijn 恒等式

对 $Y_t=Y_0+\sqrt t\,Z$，

$$
\frac{\mathrm d}{\mathrm dt}h(Y_t)=\frac12 J(Y_t)
\qquad\Longrightarrow\qquad
\frac{\mathrm d}{\mathrm d\sigma}h(X+\sigma Z)=\sigma J(X+\sigma Z).
$$

于是

$$
\frac{\mathrm d I}{\mathrm d\sigma}=\sigma J(X+\sigma Z)-\frac1\sigma .
$$

### 3.3 Tweedie 公式与 $J$ 和 MMSE 的关系

对 $Y=\sqrt{\mathrm{snr}}X+N$，直接对密度求导：

$$
\frac{\partial \ln p_Y(y)}{\partial y}=\sqrt{\mathrm{snr}}\;\mathbb E[X\mid Y=y]-y ,
\qquad
J(Y)=\mathbb E\Big[\big(\sqrt{\mathrm{snr}}\,\mathbb E[X\mid Y]-Y\big)^{2}\Big].
$$

把 $Y=\sqrt{\mathrm{snr}}X+N$ 代入方括号：

$$
\sqrt{\mathrm{snr}}\,\mathbb E[X\mid Y]-Y=-\sqrt{\mathrm{snr}}\big(X-\mathbb E[X\mid Y]\big)-N .
$$

平方展开后，交叉项由两条正交性化简：

$$
\mathbb E\big[(X-\mathbb E[X\mid Y])Y\big]=0,\qquad
\mathbb E\big[(X-\mathbb E[X\mid Y])X\big]=\mathrm{MMSE},
$$

得 $\mathbb E[(X-\mathbb E[X\mid Y])N]=-\sqrt{\mathrm{snr}}\,\mathrm{MMSE}$，于是

$$
\boxed{\;J(Y)=1-\mathrm{snr}\cdot\mathrm{MMSE}(\mathrm{snr})\;}
$$

**这是整条证明的枢纽**：被减掉的 $\mathrm{snr}\cdot\mathrm{MMSE}$ 正是“信号已被解释掉、不能再用于定位”的部分，剩下的 $1$ 才是观测仍携带的平移信息。这也解释了为什么最终出现的是 MMSE 而不是别的误差。

在 $\sigma$ 参数化下（同一后验、噪声方差 $\sigma^2$）：

$$
J(X+\sigma Z)=\frac{\sigma^{2}-\mathrm{MMSE}}{\sigma^{4}} .
$$

### 3.4 合并

$$
\frac{\mathrm d I}{\mathrm d\sigma}=\sigma\cdot\frac{\sigma^{2}-\mathrm{MMSE}}{\sigma^{4}}-\frac1\sigma
=-\frac{\mathrm{MMSE}}{\sigma^{3}},
\qquad
\frac{\mathrm d\sigma}{\mathrm d\,\mathrm{snr}}=-\tfrac12\sigma^{3}.
$$

两式相乘：

$$
\boxed{\;\frac{\mathrm d I(\mathrm{snr})}{\mathrm d\,\mathrm{snr}}=\frac12\,\mathrm{MMSE}(\mathrm{snr})\;}
\qquad\blacksquare
$$

---

## 4 为什么“必然”成立：三种理解

### 4.1 熵的（几何）理解

$\mathrm{snr}$ 增加时只有 $h(Y)$ 变；而 $h$ 对噪声方差的变化率由密度陡峭度 $J$ 决定。密度越陡，在估计意义上就是后验方差越小、MMSE 越小。**“信息增长的速度”与“还剩多少估计误差”是同一个几何性质的两种说法。**

### 4.2 会计的（面积）理解

$$
I(\mathrm{snr})=\frac12\int_0^{\mathrm{snr}}\mathrm{MMSE}(u)\,\mathrm du .
$$

**互信息等于 MMSE 曲线下的面积**（乘 $\tfrac12$）。知道一条就完全确定另一条：$I$ 与 MMSE 不是两个指标，而是同一张曲线的两种读法。

### 4.3 为什么不需要高斯输入

de Bruijn 与 Tweedie 对任意 $p_X$ 成立，所以恒等式对任意星座（BPSK、QPSK、任意有限字符集）都成立；高斯信源只是让两边都能写成闭式。第 6 节的数值验证用的正是 BPSK 与 QPSK。

### 4.4 高斯信源手验

$X\sim\mathcal N(0,1)$：$I=\tfrac12\ln(1+\mathrm{snr})$，$\mathrm{MMSE}=1/(1+\mathrm{snr})$，

$$
\frac{\mathrm d I}{\mathrm d\,\mathrm{snr}}=\frac{1}{2(1+\mathrm{snr})}=\frac12\mathrm{MMSE}.
$$

| $\mathrm{snr}$ | $I$ (nats) | MMSE | $\mathrm dI/\mathrm d\,\mathrm{snr}$ | $\tfrac12$MMSE |
| --- | --- | --- | --- | --- |
| 1 | 0.34657 | 0.50000 | 0.25000 | 0.25000 |
| 10 | 1.19895 | 0.09091 | 0.04545 | 0.04545 |
| 100 | 2.30756 | 0.00990 | 0.00495 | 0.00495 |

---

## 5 复数基带情形（仿真里真正用的）

复信道 $Y=\sqrt{\mathrm{snr}}\,X+N$，$N\sim\mathcal{CN}(0,1)$（每复维方差 1），$\mathbb E|X|^{2}=1$。同一推导给出

$$
\boxed{\;\frac{\mathrm d I(\mathrm{snr})}{\mathrm d\,\mathrm{snr}}=\mathrm{MMSE}(\mathrm{snr})\;}
\qquad(\text{nats／复符号})
$$

与实情形只差因子 2，来源就是**实维计数**：一个复符号含 2 个实维，$\tfrac12$ 是“每实维”的归一化。写论文时必须交代用实基带还是复基带，否则因子会差 2 倍。

---

## 6 数值验证

### 6.1 实信道 BPSK（精确积分 + 中心差分）

| snr (dB) | $I$ (nats) | $\mathrm dI/\mathrm d\,\mathrm{snr}$ | $\tfrac12$MMSE | 比值 |
| --- | --- | --- | --- | --- |
| 0 | 0.33706 | 0.224800 | 0.224800 | 1.0000 |
| 5 | 0.59573 | 0.056363 | 0.056363 | 1.0000 |
| 10 | 0.69091 | 0.001206 | 0.001206 | 1.0000 |

（15 dB 以上 $I$ 饱和到 $\ln2=0.6931$、MMSE 指数衰减，差分精度不足，属数值问题而非关系失效。）

### 6.2 复信道 QPSK（二维精确积分）

| snr (dB) | $I$ (nats) | $\mathrm dI/\mathrm d\,\mathrm{snr}$ | MMSE | 比值 |
| --- | --- | --- | --- | --- |
| 0 | 0.67456 | 0.449600 | 0.449600 | 1.0000 |
| 5 | 1.19181 | 0.112727 | 0.112727 | 1.0000 |
| 10 | 1.38185 | 0.002411 | 0.002411 | 1.0000 |

注意 0 dB 时实信道的导数 $0.2248$ 恰为复信道 $0.4496$ 的一半——第 5 节那个因子 2 的直观体现。

---

## 7 这条式子有什么意义

### 7.1 数学意义：它是恒等式，不是不等式

不等式形式的界可以松弛、可以达不到；**恒等式意味着两种描述可无损互转**。给一条 $I(\mathrm{snr})$ 曲线，微分即得 MMSE 曲线；给 MMSE 曲线，积分即得速率曲线。于是“信息论”（能传多少）与“估计论”（能估多准）在同一个信道里不是两套独立理论，而是同一对象的两套坐标。

### 7.2 边际换算：多给 1 dB 换来多少速率

实高斯信道，从 10 dB 提到 11 dB：

$$
\Delta I=\tfrac12\ln\frac{1+12.589}{1+10}=0.10569\ \text{nats}=0.1525\ \text{bit/symbol},
$$

而按面积公式累加该区间的 $\tfrac12\mathrm{MMSE}$ 得到同一个数（两者相等，正好交叉验证了恒等式）。复基带同区间为 $0.21138$ nats $=0.3050$ bit/symbol。

**工程读法**：这条式子把“再花 1 dB 功率”与“估计精度还能提高多少”直接换算成一个数，这就是“速率—精度”折中的会计工具。

### 7.3 对通感一体的意义

1. **两个指标共用一个预算**。通信速率与感知精度都消耗同一份 SNR（功率、带宽、空间自由度），而这条式子说明它们其实是同一张曲线的两端：画“速率 vs 感知误差”的 Pareto 曲线时，原则上只需扫一个资源分配参数，另一侧自然出现，不必分别调参。
2. **“高斯输入对通信最优、对感知不最优”的定量来源**。高斯输入同时最大化 $I$ 与 MMSE，而 MMSE 大就意味着估计差。综述 III-B 的那句话（高斯输入有利于通信、不利于估计）本质就是这个恒等式的一次应用；反过来，恒模／低 PAPR 波形牺牲一点速率，却把 MMSE 压下来——这正是 SCD／CCD／JD 三类设计的取舍根源。
3. **与 CRB 接轨，使优化问题可解**。高 SNR 下 Bayes MMSE 逼近经典 CRB，于是

$$
\frac{\mathrm d I}{\mathrm d\,\mathrm{snr}}\Big|_{\text{高 SNR}}\approx\frac12\mathrm{CRB}^{-1}(\mathrm{snr}),
$$

即“感知精度要求”可以直接翻译成“速率损失”。更进一步：联合优化里 $\max R\ \text{s.t.}\ \mathrm{MSE}\le\varepsilon$ 与 $\max R\ \text{s.t.}\ \mathrm{CRB}\le\varepsilon$ 在该区间等价，而后者可以化成波束增益的下界约束（见 `05_CRB推导…` 第 8 节），从而进入 SOCP 框架。
4. **解释综述的图为什么是凸的单调曲线**。Fig. 12 中检测概率与平均可达速率的折中曲线，其边界可由 capacity–distortion 的 Pareto 边界刻画，而 I–MMSE 正是求解该边界的解析工具（综述 III-B 用“目标回波视作带反馈的信道”的模型）。

### 7.4 一个必须说清的精确性问题

I–MMSE 里的 MMSE 是**对随机发送符号（或随机信道状态）的 Bayes 后验方差**；而感知指标常用的是**对确定性参数（角度 θ、距离 R）的经典 CRB**。两者

- 在高 SNR（先验相对似然近似平坦）下**渐近相等**；
- 但**不能无条件互换**。

所以在论文里不能写“符号估计的 MMSE 等于角度估计误差”。正确的表述是：

> 把目标参数视为随机变量（或在高 SNR 下用经典 CRB 近似），用 I–MMSE 把“速率”与“参数估计精度”联系在同一折中曲线上；综述 III-B 的 capacity–distortion 模型即采用这一视角（那里被估计的是信道状态，语义自洽）。

### 7.5 写作建议（可直接放进第 2 章或第 3 章）

1. 先声明约定：实基带还是复基带、snr 的定义、熵用 nats 还是 bit；
2. 引用 Guo–Shamai–Verdú 定理给出恒等式，指出它对任意输入分布成立；
3. 用它把“速率”与“估计误差”绑定，说明折中曲线是同一对象；
4. 给出高 SNR 近似 $\mathrm dI/\mathrm d\mathrm{snr}\approx\tfrac12\mathrm{CRB}^{-1}$，把 CRB 与速率挂上；
5. 声明 Bayes 与经典的差别。

---

## 8 容易踩的误解

1. **它不是香农容量公式的变形**，而是对任意输入分布成立的恒等式；写成“高斯信道下才成立”是错的（BPSK／QPSK 数值已验证）。
2. **因子 $\tfrac12$ 依赖约定**：实值、噪声方差归一、nats。换基带、换 snr 定义、换 bit，因子都会变——论文里必须写清。
3. **MMSE 是后验方差（最优估计器的误差）**，既不是某个具体算法的误差，也不等于 CRB；三者关系是“高 SNR 下渐近相等”。
4. **$I$ 是上确界而非实际速率**：编码定理是渐近结论，有限码长、导频开销、硬件误差都会让工程速率低于 $I$；写“可达速率”时要注明是渐近可达。
5. **别把“符号的 MMSE”当成“角度的误差”**（见 7.4）。

---

## 9 一页速查

| 结论 | 表达式 |
| --- | --- |
| 速率与信息量 | 速率 $=B\cdot I/\ln2$；容量 $C=\max_{p_X}I$；复高斯 $C=\ln(1+\mathrm{snr})$ |
| 实信道 I–MMSE | $\dfrac{\mathrm dI}{\mathrm d\mathrm{snr}}=\dfrac12\mathrm{MMSE}(\mathrm{snr})$ |
| 复基带 I–MMSE | $\dfrac{\mathrm dI}{\mathrm d\mathrm{snr}}=\mathrm{MMSE}(\mathrm{snr})$（nats／复符号） |
| 积分形式 | $I(\mathrm{snr})=\dfrac12\int_0^{\mathrm{snr}}\mathrm{MMSE}(u)\,\mathrm du$（实）／$\int_0^{\mathrm{snr}}\mathrm{MMSE}(u)\,\mathrm du$（复） |
| 关键中间式 | $J(Y)=1-\mathrm{snr}\cdot\mathrm{MMSE}(\mathrm{snr})$ |
| 高斯特例 | $I=\tfrac12\ln(1+\mathrm{snr})$，$\mathrm{MMSE}=1/(1+\mathrm{snr})$ |
| 与 CRB 的关系 | 高 SNR 下 $\mathrm{MMSE}\approx\mathrm{CRB}$，故 $\mathrm dI/\mathrm d\mathrm{snr}\approx\tfrac12\mathrm{CRB}^{-1}$ |
| 用例 | $\mathrm{snr}=10\to11$ dB：$\Delta I=0.1525$ bit（实）／$0.3050$ bit（复） |
