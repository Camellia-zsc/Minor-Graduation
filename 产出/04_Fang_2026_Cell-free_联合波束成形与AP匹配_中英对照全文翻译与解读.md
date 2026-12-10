# Cell-Free Joint Beamforming and AP-User/Target Association Optimization for Integrated Sensing and Communication

## 方志玉等 2026 年 Cell-free 通感一体化论文中英对照与拓展解读

> **来源说明** 这份文档依据本工作区中的《面向Cell-free架构的联合通信感知一体化波束成形与接入点匹配优化》PDF 编写，原文发表于《电子与信息学报》2026 年第 48 卷第 5 期，DOI：10.11999/JEIT250574。工作区中与 Cell-free 直接对应的原文是这一篇方法研究论文，包含中文正文和英文摘要。
>
> **阅读结构** 中文正文保留原文，紧跟英文翻译和拓展解读。公式保留原编号。拓展解读用于解释变量含义、约束来源、推导过程以及它和你的协作通感一体化毕设之间的关系。
>
> **论文主线** 文章先用二进制无线电地图 BRM 预测 AP 与用户或目标之间的 LOS 状态，再用预测信道优化通信波束和感知波束，最后用遗传算法搜索 AP 与用户或目标的匹配关系。外层是 AP 选择，内层是波束成形和功率分配。

## 论文结构导航

1. 摘要和引言，说明 Cell-free 架构与 ISAC 的结合动机。
2. 系统模型，建立多径信道、感知接收模型和通信速率模型。
3. 联合优化，介绍 BRM、满意度函数、SOCP 波束成形和 GA 匹配。
4. 仿真与分析，比较 GA 匹配、最短路径匹配、MRT 和零空间投影方案。
5. 结束语，总结 BRM 辅助的 AP-用户/目标联合优化方法。

## 术语基准

| English | 中文 |
| --- | --- |
| cell-free architecture | Cell-free 架构或无蜂窝架构 |
| access point, AP | 接入点 |
| central processing unit, CPU | 中央处理单元 |
| communication user, CU | 通信用户 |
| sensing target, ST | 感知目标 |
| integrated sensing and communication, ISAC | 通信感知一体化 |
| uniform planar array, UPA | 均匀平面阵列 |
| line of sight, LOS | 视距传播 |
| non-line of sight, NLOS | 非视距传播 |
| channel state information, CSI | 信道状态信息 |
| binary radio map, BRM | 二进制无线电地图 |
| beamforming | 波束成形 |
| association or matching | 关联或匹配 |
| cooperation cluster | 协作簇 |
| maximum ratio transmission, MRT | 最大比传输 |
| regularized zero-forcing, RZF | 正则化迫零 |
| null-space projection | 零空间投影 |
| satisfaction function | 满意度函数 |
| second-order cone programming, SOCP | 二阶锥规划 |
| genetic algorithm, GA | 遗传算法 |
| received power | 接收功率 |
| achievable rate | 可达速率 |

---

## 论文题目、元数据与摘要

<a id="S001"></a>
### 来源 p.1、p.9–10 S001

**中文题目**

面向Cell-free架构的联合通信感知一体化波束成形与接入点匹配优化

**English title**

Cell-Free Joint Beamforming and AP-User/Target Association Optimization for Integrated Sensing and Communication

**English abstract**

**Objective** Integrated Sensing And Communication (ISAC) is a key technology for Sixth-Generation (6G) networks. The cell-free architecture is a promising regional coverage paradigm for 6G. Cooperation among Access Points (APs) mitigates coverage imbalance, interference, and capacity limitations in conventional cellular systems, while enabling communication and sensing services for low-altitude targets with wide-area continuous coverage. However, existing studies on cell-free systems often rely on statistical channel models, which fail to capture realistic propagation characteristics in complex environments. The global Channel State Information (CSI) required for transmission optimization is difficult to obtain, and instantaneous CSI cannot be guaranteed due to the high mobility of low-altitude targets. To address these issues, a joint beamforming and AP-user/target association optimization method based on a Binary Radio Map (BRM) is proposed. The environmental information provided by the BRM is used to predict channels between APs and users/targets, thereby providing global channel information for joint optimization. On this basis, an ISAC satisfaction-based optimization model is constructed, and an iterative optimization algorithm for beamforming design and AP-user/target association is developed using a genetic algorithm.

**中文翻译**

通信感知一体化是第六代移动通信网络的关键技术。Cell-free 架构是面向 6G 的一种有潜力的区域覆盖方案。多个接入点之间的协作能够缓解传统蜂窝系统中的覆盖不均衡、干扰和容量限制，同时可以为低空目标提供通信与感知服务，实现大范围连续覆盖。然而，现有 Cell-free 研究往往依赖统计信道模型，这类模型难以准确反映复杂环境中的真实传播特性。传输优化所需的全局信道状态信息难以获得，低空目标的高机动性也使瞬时信道状态信息无法得到保证。为解决这些问题，本文提出一种基于二进制无线电地图的联合波束成形和 AP-用户/目标关联优化方法。该方法利用二进制无线电地图提供的环境信息，预测 AP 与用户或目标之间的信道，为联合优化提供全局信道信息。在此基础上，文章建立基于 ISAC 满意度的优化模型，并利用遗传算法设计波束成形和 AP-用户/目标关联的迭代优化算法。

**Methods** First, the channels between APs and users/targets are predicted using environmental information derived from the BRM. An ISAC satisfaction-based optimization model is then established to unify communication and sensing performance. Due to the coupling between communication and sensing and the non-convex nature of the problem, the optimization problem is decomposed into two subproblems corresponding to communication and sensing beamforming. In each iteration, the beamforming design is reformulated as a Second-Order Cone Program (SOCP) to obtain beamforming matrices that maximize the satisfaction function. An iterative solution algorithm is applied to compute the communication and sensing beamforming matrices efficiently. Subsequently, based on the optimized satisfaction function, an AP-user/target association optimization method is designed using a genetic algorithm.

**Methods 中文翻译**

首先，利用 BRM 提取的环境信息预测 AP 与用户或目标之间的信道。随后建立 ISAC 满意度优化模型，把通信性能和感知性能统一到同一个评价函数中。由于通信与感知之间存在耦合，且原问题具有非凸性，文章把优化问题分解为通信波束成形和感知波束成形两个子问题。在每一轮迭代中，将波束成形问题改写为二阶锥规划，以求得使满意度函数最大的波束矩阵。通过迭代算法高效计算通信和感知波束矩阵。最后，根据优化得到的满意度，使用遗传算法优化 AP-用户/目标关联关系。

**Results and Discussions** Simulation results verify the effectiveness of the BRM-assisted channel prediction and association optimization method. Compared with the conventional AP association method based on the shortest path, the proposed approach reduces the required transmission power by approximately 5 dBm while achieving higher user/target satisfaction. As the transmission power increases, the satisfaction of users/targets gradually improves and approaches 1. In contrast, under the conventional scheme, a large gap remains between the maximum and minimum satisfaction values at the same transmission power. When the transmission power is 40 dBm, the proposed method effectively reduces this disparity and balances performance among different users/targets. Although the null-space projection scheme leads to some degradation in sensing performance, the minimum received sensing power remains stable. This indicates that the overall system satisfaction is not affected and that sensing requirements are still satisfied.

**Results and Discussions 中文翻译**

仿真结果验证了 BRM 辅助信道预测和关联优化方法的有效性。与基于最短路径的传统 AP 关联方法相比，所提方法在获得更高用户或目标满意度的同时，可以使所需发射功率降低约 5 dBm。随着发射功率增加，用户和目标的满意度逐渐提高并接近 1。传统方法在相同发射功率下仍然存在较大的最大满意度与最小满意度差距。当发射功率为 40 dBm 时，所提方法能够有效减小这种差距，使不同用户和目标之间的性能更加均衡。零空间投影方案虽然会造成一定的感知性能下降，但最小感知接收功率基本保持稳定。这说明系统综合满意度没有受到明显影响，感知需求仍然可以满足。

**Conclusions** This study addresses the AP-user/target association problem in low-altitude airspace. The BRM is used to predict channels between APs and users/targets and to provide global channel information for joint optimization. By maximizing the minimum user/target satisfaction, ISAC beamforming is optimized, and AP-user/target association is iteratively refined using a genetic algorithm. Simulation results show that the proposed method effectively improves AP-user/target association and enhances integrated communication and sensing performance compared with existing approaches.

**Conclusions 中文翻译**

本文研究低空空域中的 AP-用户/目标关联问题。文章利用 BRM 预测 AP 与用户或目标之间的信道，为联合优化提供全局信道信息；通过最大化用户和目标中的最小满意度来优化 ISAC 波束，并使用遗传算法迭代改进 AP-用户/目标关联关系。仿真结果表明，与已有方法相比，所提方法能够有效改善 AP-用户/目标关联，并提升通信感知一体化性能。

**拓展解读**

这篇文章可以拆成两个相互嵌套的优化问题。给定一个 AP 协作簇时，内层问题决定每个 AP 的通信波束、感知波束和功率分配。给定内层优化得到的满意度后，外层遗传算法决定哪些 AP 为哪个用户或目标服务。

Cell-free 的核心变化是用户不再固定归属于某一个小区或某一个基站。多个分布式 AP 通过 CPU 协同工作。这样可以改善边缘位置的覆盖，也可以从多个方向照射或观测低空目标，但代价是 AP 选择、前传交换、同步和全局信道获取都变得更加重要。

文章的关键建模决定是使用 BRM 预测 LOS 状态，再构造一个简化信道。它没有在每个时刻完整估计瞬时复信道，而是从地图和位置关系预测传播条件。这种方法降低了 CSI 获取压力，也使优化问题可计算。你的毕设可以先采用已知 CSI 完成波束成形，再把 BRM 或位置驱动信道预测作为后续扩展。

---

## 1 引言

<a id="S002"></a>
### 来源 p.1 S002

**中文原文**

通信感知一体化（Integrated Sensing And Communication，ISAC）技术被认为是 6G 中的关键技术之一。ISAC 系统通过共享频谱、硬件等资源，在保证通信功能的同时实现对目标的精确感知，例如位置检测和速度估计。已有研究利用太赫兹通信的超高带宽实现高速率通信传输和高精度目标感知，也有研究基于正交频分复用设计通感一体化波形，在通信和感知之间取得性能折中。

**English translation**

Integrated Sensing and Communication (ISAC) is regarded as one of the key technologies for 6G. By sharing spectrum, hardware and other resources, an ISAC system can sense targets accurately while maintaining communication services, for example, by detecting positions and estimating velocities. Existing studies have used the ultra-wide bandwidth of terahertz communication to achieve high-rate transmission and high-precision target sensing. Other studies have designed ISAC waveforms based on Orthogonal Frequency Division Multiplexing (OFDM) to obtain a performance tradeoff between communication and sensing.

**拓展解读**

通信系统希望把已知符号可靠地送到用户，感知系统希望从回波中估计未知目标参数。二者都需要射频链路、天线和信号处理，因此可以共享硬件与频谱。共享资源会带来设备节省，但也会让通信速率、感知功率、干扰和波束方向相互耦合。

在你的毕设中，通信性能可以用可达速率、SINR 或 BER 表示，感知性能可以用目标方向增益、回波接收功率、检测概率或距离和角度误差表示。文章选择可达速率和感知接收功率，并用满意度函数把两个量映射到同一条 0 到 1 的尺度。

<a id="S003"></a>
### 来源 p.1 S003

**中文原文**

Cell-free 架构可通过大量接入点（Access Point，AP）之间的协作，缓解小区制的覆盖不均衡、干扰与容量需求等问题，是 6G 的潜在区域覆盖架构。将 Cell-free 架构与 ISAC 结合，能进一步提升系统感知服务的覆盖能力，近来受到研究者的广泛关注。已有研究在 Cell-free 大规模 MIMO 架构中使用低空无人机代替 AP 提供通信服务，也有研究通过估计信道的平均功率强度设计 AP 激活与动态关联策略，以较少的 AP 维持良好的通信性能。

**English translation**

Through cooperation among a large number of Access Points (APs), a cell-free architecture can mitigate coverage imbalance, interference and capacity limitations caused by the cellular paradigm. It is therefore a promising regional coverage architecture for 6G. Combining the cell-free architecture with ISAC can further improve the coverage of sensing services and has attracted increasing research attention. Existing studies have used low-altitude unmanned aerial vehicles as alternative APs to provide communication services in cell-free massive MIMO systems. Other studies have estimated the average channel power and designed AP activation and dynamic association strategies to maintain good communication performance with fewer active APs.

**拓展解读**

传统蜂窝系统先划分小区，再把用户交给一个基站或少数协作基站。Cell-free 系统把许多低功率 AP 分散部署在区域内，再通过 CPU 统一协调。某个用户附近的 AP 可以提供较强链路，远处 AP 可以停止服务或参与较少。

文章中的 AP 匹配就是“哪些 AP 服务哪个用户或目标”。如果所有 AP 都服务所有对象，理论上的协作自由度较高，但计算、前传和同步开销也会快速增加。若只选择最近 AP，计算简单，但复杂城市环境中的最近距离不一定对应最好的 LOS 条件或最好的综合性能。

<a id="S004"></a>
### 来源 p.1 S004

**中文原文**

本文研究面向 Cell-free 架构下的通信感知一体化波束成形与 AP-用户/目标匹配方法。区别于现有小区体制，基于 Cell-free 架构的 ISAC 系统需要对接入 AP 的波束成形与 AP-用户/目标匹配进行联合优化。但以往对于去蜂窝架构的研究往往依赖简化的统计信道模型，例如 LOS 假设和 Rician 模型。在复杂场景中，这些模型无法准确反映实际传播特性。由于低空目标具有高机动性，优化传输参数所需的全局 CSI 难以获取，瞬时 CSI 也难以保证。为了解决上述问题，本文研究一种基于 BRM 的联合通信感知一体化波束成形与 AP 匹配优化方法。

本文的主要贡献如下：利用数字城市模型构建 BRM，数字化记录每个位置的 LOS 状态，减少导频开销并为 AP 提供全局传播环境信息；利用 BRM 记录 AP 与目标或用户位置对的 LOS 状态，构建预测信道模型并提供联合优化所需的全局信道信息；建立基于 ISAC 满意度的优化模型，并借助遗传算法对 AP-用户/目标匹配进行迭代优化。

**English translation**

This paper studies joint ISAC beamforming and AP-user/target association for cell-free architectures. Unlike a conventional cellular system, a cell-free ISAC system must jointly optimize the beamforming of the serving APs and the association between APs and users or targets. Previous studies on cell-free architectures often relied on simplified statistical channel models, such as line-of-sight assumptions and Rician models. Such models cannot accurately describe propagation in complex environments. Because low-altitude targets are highly mobile, the global CSI required for optimizing transmission parameters is difficult to obtain, and instantaneous CSI cannot be guaranteed. To address these issues, the paper develops a BRM-based joint ISAC beamforming and AP association optimization method.

The main contributions are as follows. A BRM is constructed from a digital city model to record the LOS state at each location, reduce pilot overhead and provide APs with global propagation information. The LOS state of each AP-target or AP-user position pair is recorded in the BRM and used to construct a predicted channel model for joint optimization. An ISAC satisfaction-based optimization model is established, and a genetic algorithm is used to iteratively optimize AP-user/target association.

**拓展解读**

这里的“消除对 CSI 的依赖”需要按文章的具体模型理解。文章仍然需要一个可用于波束优化的预测信道，只是这个信道由位置、LOS 状态和路径损耗构造，而不是每个时刻依赖完整的瞬时 CSI。BRM 不是凭空知道信道，它把环境几何信息和传播状态压缩成可以查询的先验信息。

文章的三层逻辑是：环境地图提供传播条件，传播条件生成预测信道，预测信道进入波束成形和 AP 匹配优化。你的毕设如果采用固定节点和已知 CSI，可以把第一层替换为几何信道模型，保留后两层。

---

## 2 系统模型

<a id="C001"></a>
### Fig. 1 系统模型图

**Source**：p.2 F001，原 PDF 图 1。

![Fig. 1 system model](cellfree_assets/fig1_system_model.png)

**中文图注**：图 1 系统模型图。

**English caption**：Fig. 1. System model.

**图示解读**

区域中分布着多个 ISAC AP，AP 通过前传或高速连接接入中央处理单元。蓝色人物代表通信用户，空中的无人机或目标代表感知目标。AP 可以根据匹配结果组成协作簇，共同发射通信符号并照射感知目标。

<a id="S005"></a>
### 来源 p.2 S005

**中文原文**

如图 1 所示，在环境中分布 M 个 AP，使用 \(\mathcal{M}\) 表示 AP 的集合。每个 AP 装备 \(N_x\times N_y\) 的均匀平面阵列（Uniform Planar Array，UPA）天线，为 U 个通信用户（Communication User，CU）提供通信服务，同时感知低空中的 V 个目标，CU 装备单天线。分别使用 \(\mathcal{U}\) 和 \(\mathcal{V}\) 表示通信用户和感知目标的集合，低空中用户或目标的集合表示为 \(\mathcal{K}=\mathcal{U}\cup\mathcal{V}\)。AP m 与用户或目标 k 之间的信道模型可以表示为

$$
\mathbf h_{mk}=\sum_{l=1}^{L_k}\beta_{mk}^{l}\mathbf a(\theta_{mk}^{l},\phi_{mk}^{l}).
\tag{1}
$$

**English translation**

As shown in Fig. 1, M APs are distributed in the environment, and \(\mathcal{M}\) denotes the set of APs. Each AP is equipped with an \(N_x\times N_y\) Uniform Planar Array (UPA) and provides communication services to U Communication Users (CUs), while sensing V low-altitude targets. Each CU has a single antenna. The sets of communication users and sensing targets are denoted by \(\mathcal{U}\) and \(\mathcal{V}\), respectively. The set of all users and targets is \(\mathcal{K}=\mathcal{U}\cup\mathcal{V}\). The channel between AP m and user or target k is modeled as

$$
\mathbf h_{mk}=\sum_{l=1}^{L_k}\beta_{mk}^{l}\mathbf a(\theta_{mk}^{l},\phi_{mk}^{l}).
\tag{1}
$$

**拓展解读**

\(\mathbf h_{mk}\) 是 AP m 到对象 k 的信道向量，长度等于 AP 的天线数 \(N_xN_y\)。它描述每根 AP 天线发出的信号到达用户或目标时的复数增益和相位变化。

\(L_k\) 表示多径条数。第 l 条路径的复增益是 \(\beta_{mk}^{l}\)，方向由俯仰角 \(\theta_{mk}^{l}\) 和方位角 \(\phi_{mk}^{l}\) 决定，\(\mathbf a(\theta,\phi)\) 是对应的阵列导向矢量。因此，式（1）可以理解为“每条路径的增益乘以该方向的阵列响应，再把所有路径叠加”。

若只保留直射路径，信道近似为 \(\mathbf h_{mk}\approx\beta_{mk}^{1}\mathbf a(\theta_{mk}^{1},\phi_{mk}^{1})\)。若存在散射和反射，多径项会造成相长或相消叠加。阵列规模越大，方向信息越明显，但信道向量的维度和波束优化变量也越多。

<a id="S006"></a>
### 来源 p.2 S006

**中文原文**

其中，\(L_k\) 表示多径传播的路径数，\(\beta_{mk}^{l}\) 表示 AP m 与用户或目标 k 之间的第 l 条路径所对应的信道增益，\(\mathbf a(\theta_{mk}^{l},\phi_{mk}^{l})\) 表示第 l 条路径所对应的导向矢量，\(\theta_{mk}^{l}\) 和 \(\phi_{mk}^{l}\) 分别表示对应的俯仰角和方位角。\(l=1\) 时表示直射路径，当直射路径被阻断时 \(\beta_{mk}^{1}=0\)。

**English translation**

Here, \(L_k\) is the number of propagation paths, \(\beta_{mk}^{l}\) is the channel gain of the l-th path between AP m and user or target k, and \(\mathbf a(\theta_{mk}^{l},\phi_{mk}^{l})\) is the steering vector associated with that path. The variables \(\theta_{mk}^{l}\) and \(\phi_{mk}^{l}\) denote its elevation and azimuth angles, respectively. The first path, \(l=1\), is the direct path. When the direct path is blocked, \(\beta_{mk}^{1}=0\).

**拓展解读**

这里把 LOS 状态和多径模型连接起来。LOS 存在时，第 1 条路径可以成为主要传播路径。LOS 被建筑物遮挡时，文章将 \(\beta_{mk}^{1}\) 置为 0，随后用额外损耗表示 NLOS 条件下的衰减。这个模型没有生成完整的 NLOS 多径，而是用一个简化的预测模型快速比较不同 AP 关联方案。

在实际仿真中，\(\beta_{mk}^{l}\) 的幅度和相位可以写成路径损耗、阴影衰落和随机相位的乘积。文章的 BRM 模型更关注一个二进制问题：这对位置之间是否存在 LOS 路径。

<a id="S007"></a>
### 来源 p.2 S007

**中文原文**

在系统初始化阶段，各 AP 通过波束扫描实现三维空域的立体覆盖，获取潜在服务目标的空间方位信息，CU 主动请求接入，ST 通过反射散射信号被 AP 检测。由于目标反射波强度仅取决于其雷达散射截面（Radar Cross Section，RCS）特性，因此本文中只考虑下行传输，假设 ISAC 系统中的 AP 均接入同一中央处理单元（Central Processing Unit，CPU），目标的反射波已经被接收 AP 接收并有效识别低空中的移动目标。在这一条件下设计通信感知一体化波束向量与 AP-用户/目标匹配优化。

**English translation**

During system initialization, each AP performs beam scanning to achieve three-dimensional spatial coverage and obtain the directions of potential service targets. CUs actively request access, while STs are detected by APs through reflected and scattered signals. Because the strength of a target echo depends on its Radar Cross Section (RCS), this paper considers only downlink transmission. It assumes that all APs in the ISAC system are connected to the same Central Processing Unit (CPU), and that the reflected signals from the targets have already been received by the APs and used to identify low-altitude mobile targets. Under these assumptions, the communication and sensing beamforming vectors and the AP-user/target associations are optimized.

**拓展解读**

这段给出了重要的边界条件。文章把目标发现、回波接收和目标识别视为已经完成，重点研究下行波束和 AP 匹配。这样做可以把研究问题集中在发射端优化。

对于你的毕设，这对应于“先假定目标位置和角度已知，再研究通信和感知波束怎么分配”。如果后续加入距离、多普勒或角度估计，需要另行建立回波模型和接收处理流程。

### 2.1 感知系统模型

<a id="S008"></a>
### 来源 p.2 S008

**中文原文**

在感知系统模型中，AP m 的发射信号经空间传播至 ST v 时，其接收信号为

$$
y_v=\sum_{m\in\mathcal M}\mathbf g_{mv}^{\mathrm H}\mathbf f_{mv}x_v
\sum_{m\in\mathcal M}\sum_{\substack{v'\in\mathcal V\\v'\ne v}}\mathbf g_{mv}^{\mathrm H}\mathbf f_{mv'}x_{v'}
\sum_{m\in\mathcal M}\sum_{u\in\mathcal U}\mathbf g_{mv}^{\mathrm H}\mathbf w_{mu}x_u+n_v.
\tag{2}
$$

**English translation**

In the sensing system model, when the signal transmitted by AP m propagates through space to sensing target v, the received signal at the target is

$$
y_v=\sum_{m\in\mathcal M}\mathbf g_{mv}^{\mathrm H}\mathbf f_{mv}x_v
\sum_{m\in\mathcal M}\sum_{\substack{v'\in\mathcal V\\v'\ne v}}\mathbf g_{mv}^{\mathrm H}\mathbf f_{mv'}x_{v'}
\sum_{m\in\mathcal M}\sum_{u\in\mathcal U}\mathbf g_{mv}^{\mathrm H}\mathbf w_{mu}x_u+n_v.
\tag{2}
$$

**拓展解读**

式（2）把目标 v 接收到的信号分成四部分。第一项是面向目标 v 的感知波束，第二项是面向其他目标 \(v'\) 的感知波束泄漏，第三项是通信波束泄漏，最后一项是噪声。

\(\mathbf g_{mv}\) 是 AP m 到目标 v 的感知链路，\(\mathbf f_{mv}\) 是 AP m 面向目标 v 的感知波束，\(\mathbf w_{mu}\) 是 AP m 面向通信用户 u 的通信波束。由于文章研究的是下行发射设计，接收模型把目标接收到的空间信号写成这些波束经过信道后的叠加。

<a id="S009"></a>
### 来源 p.2 S009

**中文原文**

其中，\(\mathbf g_{mv}\) 与 \(\mathbf f_{mv}\) 分别表示 AP m 与 ST v 之间的感知链路和发射波束，\(x_v\) 为单位功率的感知发射信号，\(n_v\) 表示均值为 0、方差为 \(\sigma_v^2\) 的加性高斯白噪声。在感知场景中，接收 AP 处的接收信号的主要作用为检测感知目标的参数，例如径向速度和距离，因此将通信信号归类为噪声处理，后续统一由 \(n_v\) 表示。

**English translation**

Here, \(\mathbf g_{mv}\) and \(\mathbf f_{mv}\) denote the sensing channel between AP m and ST v and the transmit beam intended for ST v, respectively. The variable \(x_v\) is a unit-power sensing signal, and \(n_v\) is additive white Gaussian noise with zero mean and variance \(\sigma_v^2\). In sensing, the received signal at an AP is mainly used to detect target parameters such as radial velocity and range. Therefore, the communication signals are treated as noise and are included in \(n_v\) in the subsequent model.

**拓展解读**

把通信信号并入噪声是一种建模简化。实际系统中，若 CPU 知道通信符号或通信波形，也可能先重构通信信号，再从接收信号中抵消它。文章选择把通信泄漏统一计入噪声，意味着它主要关心感知波束的接收功率和通信波束对感知的影响。

这也说明文章中的感知指标是功率型指标，而不是完整的距离或速度估计误差。若感知信号 \(x_v\) 为单位功率，波束和信道的内积决定目标方向上的有效幅度，内积模平方决定接收功率。

<a id="S010"></a>
### 来源 p.2 S010

**中文原文**

针对通信与感知波束的互干扰问题，本文提出基于零空间投影的干扰消除策略。通过将感知波束向量投影至通信信道的零空间，可有效消除感知波束对通信链路的干扰。感知波束的零空间投影矩阵可以构造为

$$
\mathbf Q_m=\mathbf I-\mathbf H_m(\mathbf H_m^{\mathrm H}\mathbf H_m)^{-1}\mathbf H_m^{\mathrm H},
\tag{3}
$$

其中

$$
\mathbf H_m=[\mathbf h_{m1},\mathbf h_{m2},\ldots,\mathbf h_{mU}]
\in\mathbb C^{N_xN_y\times U}.
$$

**English translation**

To address mutual interference between communication and sensing beams, the paper proposes a null-space projection strategy. By projecting the sensing beam vectors onto the null space of the communication channels, the interference from sensing beams to communication links can be effectively eliminated. The projection matrix for the sensing beam at AP m is constructed as

$$
\mathbf Q_m=\mathbf I-\mathbf H_m(\mathbf H_m^{\mathrm H}\mathbf H_m)^{-1}\mathbf H_m^{\mathrm H},
\tag{3}
$$

where

$$
\mathbf H_m=[\mathbf h_{m1},\mathbf h_{m2},\ldots,\mathbf h_{mU}]
\in\mathbb C^{N_xN_y\times U}.
$$

**拓展解读：零空间投影的推导**

\(\mathbf H_m\) 把 AP m 到所有通信用户的信道列在一起。矩阵 \(\mathbf H_m\mathbf H_m^{\mathrm H}\) 的维度是 \(N_xN_y\times N_xN_y\)，而本文写成 \((\mathbf H_m^{\mathrm H}\mathbf H_m)^{-1}\)，要求列满秩且用户数不超过天线数。按照论文公式，\(\mathbf Q_m\) 是对通信信道列空间的正交补投影。

若要把一个原始感知波束 \(\mathbf f_{mv}\) 投影到通信信道零空间，做法是

$$
\widetilde{\mathbf f}_{mv}=\mathbf Q_m\mathbf f_{mv}.
$$

因为 \(\mathbf Q_m\) 投影到 \(\mathbf H_m\) 的正交补，所以满足

$$
\mathbf H_m^{\mathrm H}\mathbf Q_m\mathbf f_{mv}=\mathbf 0
$$

或逐个用户写成

$$
\mathbf h_{mu}^{\mathrm H}\widetilde{\mathbf f}_{mv}=0,\qquad u\in\mathcal U.
$$

这正是“感知波束对所有通信用户的空间泄漏为零”的数学条件。零空间存在需要足够的空间自由度。若 AP 天线数接近或小于同时服务的通信用户数，零空间可能很小，投影后感知波束的有效增益会下降。

注意矩阵维度。若 \(\mathbf H_m\in\mathbb C^{N\times U}\)，标准列空间投影常写成

$$
\mathbf Q_m=\mathbf I_N-\mathbf H_m(\mathbf H_m^{\mathrm H}\mathbf H_m)^{-1}\mathbf H_m^{\mathrm H}.
$$

这要求 \(\mathbf H_m^{\mathrm H}\mathbf H_m\) 可逆。若信道列相关或矩阵病态，可使用伪逆或正则化投影。文章仿真采用其给定模型，解读时应把式（3）理解为理想零空间投影。

<a id="S011"></a>
### 来源 p.2 S011

**中文原文**

感知波束向量在通信信道零空间内的投影矩阵为 \(\widetilde{\mathbf f}_{mv}=\mathbf Q_m\mathbf f_{mv}\)。经此处理后，ST v 接收到的信号可以被表示为

$$
y_v=\sum_{m\in\mathcal M}\widetilde{\mathbf g}_{mv}^{\mathrm H}\mathbf f_{mv}x_v
\sum_{m\in\mathcal M}\sum_{\substack{v'\in\mathcal V\\v'\ne v}}
\widetilde{\mathbf g}_{mv}^{\mathrm H}\mathbf f_{mv'}x_{v'}+n_v,
\tag{4}
$$

其中等效信道满足 \(\widetilde{\mathbf g}_{mv}^{\mathrm H}=\mathbf g_{mv}^{\mathrm H}\mathbf Q_m\)。

**English translation**

The sensing beam is projected into the null space of the communication channels according to \(\widetilde{\mathbf f}_{mv}=\mathbf Q_m\mathbf f_{mv}\). After this operation, the signal received by ST v can be written as

$$
y_v=\sum_{m\in\mathcal M}\widetilde{\mathbf g}_{mv}^{\mathrm H}\mathbf f_{mv}x_v
\sum_{m\in\mathcal M}\sum_{\substack{v'\in\mathcal V\\v'\ne v}}
\widetilde{\mathbf g}_{mv}^{\mathrm H}\mathbf f_{mv'}x_{v'}+n_v,
\tag{4}
$$

where the equivalent channel is \(\widetilde{\mathbf g}_{mv}^{\mathrm H}=\mathbf g_{mv}^{\mathrm H}\mathbf Q_m\).

**拓展解读**

式（4）不再单独写通信波束项，因为感知波束已经被设计到通信信道零空间中，通信波束对通信链路的干扰被模型化为已经消除。目标 v 仍然受到其他目标感知波束的影响。

从矩阵角度看，投影既改变了波束，也改变了可以与原波束相乘的等效信道。文章定义 \(\widetilde{\mathbf g}_{mv}^{\mathrm H}=\mathbf g_{mv}^{\mathrm H}\mathbf Q_m\)，这样后续公式可以继续使用原符号 \(\mathbf f_{mv}\) 表示投影前的设计变量。

<a id="S012"></a>
### 来源 p.2 S012

**中文原文**

感知目标 v 接收来自 AP m 的信号功率可表示为

$$
p_{mv}=\operatorname{tr}\left(
\widetilde{\mathbf g}_{mv}\widetilde{\mathbf g}_{mv}^{\mathrm H}
\mathbf F_m\mathbf F_m^{\mathrm H}\right),
\tag{5}
$$

其中 \(\mathbf F_m=[\mathbf f_{m1},\mathbf f_{m2},\ldots,\mathbf f_{mV}]\)。假设采用最大比传输 ST v 的接收功率为

$$
p_v=\sum_m p_{mv}=\sum_m\alpha_{mv}\|\widetilde{\mathbf g}_{mv}\|^2,
\tag{6}
$$

其中 \(\alpha_{mv}\) 为功率分配因子。

**English translation**

The signal power received by sensing target v from AP m is expressed as

$$
p_{mv}=\operatorname{tr}\left(
\widetilde{\mathbf g}_{mv}\widetilde{\mathbf g}_{mv}^{\mathrm H}
\mathbf F_m\mathbf F_m^{\mathrm H}\right),
\tag{5}
$$

Here, \(\mathbf F_m=[\mathbf f_{m1},\mathbf f_{m2},\ldots,\mathbf f_{mV}]\). Under maximum-ratio transmission, the received power at ST v is

$$
p_v=\sum_m p_{mv}=\sum_m\alpha_{mv}\|\widetilde{\mathbf g}_{mv}\|^2,
\tag{6}
$$

where \(\alpha_{mv}\) is the power allocation factor.

**公式说明**

从标量关系看，若发射波束与等效信道方向对齐，接收幅度与 \(\|\widetilde{\mathbf g}_{mv}\|\) 成正比，接收功率与 \(\|\widetilde{\mathbf g}_{mv}\|^2\) 成正比。于是式（6）把每个 AP 对目标的贡献写成“功率分配因子乘以等效信道增益”。

严格地说，式（5）的排版和转录容易让人把两个矩阵相加误读为功率表达式。结合上下文，感知功率应当由接收方向上的二次型或波束矩阵迹来计算。后续式（6）明确采用 \(\alpha_{mv}\|\widetilde{\mathbf g}_{mv}\|^2\)，因此本文的优化解读以式（6）和式（19）的功率分配形式为准。

最大比传输的直观做法是令波束方向接近信道共轭方向。例如单个目标时，可取

$$
\mathbf f_{mv}=\sqrt{\alpha_{mv}}\frac{\widetilde{\mathbf g}_{mv}}
{\|\widetilde{\mathbf g}_{mv}\|}.
$$

此时 \(\|\mathbf f_{mv}\|^2=\alpha_{mv}\)，并且

$$
\left|\widetilde{\mathbf g}_{mv}^{\mathrm H}\mathbf f_{mv}\right|^2
=\alpha_{mv}\|\widetilde{\mathbf g}_{mv}\|^2.
$$

多个目标同时存在时，不同目标的感知波束会共享 AP 的功率和空间自由度，因此需要式（15）和式（19）中的联合约束。

### 2.2 通信系统模型

<a id="S013"></a>
### 来源 p.3 S013

**中文原文**

在 ISAC 系统中，通过将感知波束限定在通信信道的零空间内进行传输，可消除感知波束对通信链路的同频干扰。在 CU u 处的接收信号可以表示为

$$
y_u=\sum_{m\in\mathcal M}\mathbf h_{mu}^{\mathrm H}\mathbf w_{mu}x_u
\sum_{m\in\mathcal M}\sum_{u'\in\mathcal U\setminus\{u\}}
\mathbf h_{mu}^{\mathrm H}\mathbf w_{mu'}x_{u'}+n_u.
\tag{7}
$$

其中 \(x_u\) 表示单位功率的通信信号，通信的可达速率表示为

$$
\gamma_u=\log_2\left(
1+
\frac{\left|\sum_{m\in\mathcal M}\mathbf h_{mu}^{\mathrm H}\mathbf w_{mu}\right|^2}
{\sum_{u'\in\mathcal U\setminus\{u\}}
\left|\sum_{m\in\mathcal M}\mathbf h_{mu}^{\mathrm H}\mathbf w_{mu'}\right|^2+\sigma_u^2}
\right).
\tag{8}
$$

**English translation**

In the ISAC system, the sensing beams are transmitted within the null space of the communication channels, which removes the co-channel interference from sensing beams to communication links. The received signal at CU u is

$$
y_u=\sum_{m\in\mathcal M}\mathbf h_{mu}^{\mathrm H}\mathbf w_{mu}x_u
\sum_{m\in\mathcal M}\sum_{u'\in\mathcal U\setminus\{u\}}
\mathbf h_{mu}^{\mathrm H}\mathbf w_{mu'}x_{u'}+n_u.
\tag{7}
$$

Here, \(x_u\) is a unit-power communication signal, and the achievable communication rate is

$$
\gamma_u=\log_2\left(
1+
\frac{\left|\sum_{m\in\mathcal M}\mathbf h_{mu}^{\mathrm H}\mathbf w_{mu}\right|^2}
{\sum_{u'\in\mathcal U\setminus\{u\}}
\left|\sum_{m\in\mathcal M}\mathbf h_{mu}^{\mathrm H}\mathbf w_{mu'}\right|^2+\sigma_u^2}
\right).
\tag{8}
$$

**拓展解读**

式（7）把通信用户 u 的接收信号分成目标信号、其他用户的多用户干扰和噪声。目标信号是所有 AP 面向 u 的波束在用户信道方向上的相干叠加。

式（8）的分式是 SINR。分子是用户 u 的有用信号功率，分母是其他用户造成的干扰功率加噪声功率。根据高斯信道容量公式，SINR 为 \(\rho\) 时，可达速率为 \(\log_2(1+\rho)\)。

这里的 \(\sum_m\) 在模平方之前，表示文章假设不同 AP 能够进行相干联合传输。若各 AP 之间没有相位同步，模型可能改为功率相加，或者加入随机相位误差。相干协作通常能带来更高峰值，但对同步和 CSI 更敏感。

---

## 3 联合通信感知一体化波束成形与 AP 匹配优化

<a id="S014"></a>
### 来源 p.3 S014

**中文原文**

本文提出一种基于 BRM 辅助一体化通信感知波束成形的方案，流程如图 2 所示。首先利用 BRM 对全局信道信息进行预测，然后随机选择参与服务的 AP 组成协作簇，为用户或目标提供通信与感知服务。在此基础上设计一体化 ISAC 波束向量与 AP-用户/目标匹配的迭代优化。每一轮迭代中，首先将波束成形问题归纳为一个二阶锥规划问题，求解满意度函数最大化的 AP 波束成形矩阵；然后根据优化后的满意度函数，设计基于遗传算法的 AP 匹配优化方法。

**English translation**

This paper proposes a BRM-assisted ISAC beamforming scheme, whose procedure is shown in Fig. 2. First, the global channel information is predicted using the BRM. The APs participating in service are then selected to form cooperation clusters that provide communication and sensing services to users or targets. An iterative optimization is designed for the ISAC beamforming vectors and the AP-user/target associations. In each iteration, the beamforming problem is first formulated as a Second-Order Cone Programming problem to maximize the satisfaction function and obtain the AP beamforming matrices. The AP association is then optimized using a genetic algorithm according to the optimized satisfaction values.

**拓展解读**

可以把图 2 看成一个交替优化框架：

1. BRM 根据 AP 与对象的位置关系预测信道。
2. 给定当前 AP 匹配关系，优化通信波束和感知波束。
3. 根据通信和感知性能计算对象满意度。
4. 遗传算法改变 AP 匹配关系。
5. 重复上述过程，直到满意度或匹配结果收敛。

波束成形和 AP 选择互相影响。选了不同 AP，信道矩阵和零空间会变；波束成形结果又会改变 AP 匹配的适应度。因此文章采用外层 GA 搜索离散匹配，内层 SOCP 或功率分配求解连续波束。

<a id="C002"></a>
### Fig. 2 AP 匹配优化流程图

![Fig. 2 AP association optimization flow](cellfree_assets/fig2_optimization_flow.png)

**中文图注**：图 2 AP 匹配优化流程图。

**English caption**：Fig. 2. AP association optimization flowchart.

**图示解读**

流程从 BRM 预测全局信道信息开始，进入 AP 协作簇初始化和更新，再进入最大化满意度的通信感知波束优化。若没有达到收敛条件，就回到 AP-用户/目标匹配优化并继续迭代。达到收敛后输出通信波束、感知波束和 AP 匹配结果。

### 3.1 二进制无线电地图

<a id="S015"></a>
### 来源 p.3 S015

**中文原文**

在 BRM 中存储了大量参考 AP-用户/目标位置对之间的 LOS 路径状态，帮助 AP 获取全局 CSI。每一个元素使用 \(\{\mathbf b_k,\mathbf b_m,s\}\) 表示，其中 \(\mathbf b_k=(b_{k,x},b_{k,y},b_{k,z})\) 为低空用户或目标 k 的三维坐标，AP m 的坐标使用 \(\mathbf b_m=(b_{m,x},b_{m,y})\) 表示。使用 \(s\in\{0,1\}\) 表示 \(\mathbf b_k\) 与 \(\mathbf b_m\) 之间的 LOS 状态。当 LOS 路径存在时 \(s=1\)，LOS 路径中断时 \(s=0\)。

**English translation**

The BRM stores the LOS path state for a large number of reference AP-user/target position pairs and helps APs obtain global CSI. Each element is represented by \(\{\mathbf b_k,\mathbf b_m,s\}\), where \(\mathbf b_k=(b_{k,x},b_{k,y},b_{k,z})\) is the three-dimensional coordinate of low-altitude user or target k, and \(\mathbf b_m=(b_{m,x},b_{m,y})\) is the coordinate of AP m. The variable \(s\in\{0,1\}\) represents the LOS state between \(\mathbf b_k\) and \(\mathbf b_m\). A value of \(s=1\) indicates that the LOS path exists, while \(s=0\) indicates that it is blocked.

**拓展解读**

BRM 可以理解为一个位置到传播状态的查询表。输入是 AP 坐标和用户或目标坐标，输出是 LOS 是否存在。因为目标坐标有高度，\(\mathbf b_k\) 是三维坐标；文章中 AP 位于地面，所以 \(\mathbf b_m\) 只写二维坐标。

BRM 的信息量比完整复 CSI 少。它主要提供几何和遮挡先验，再通过 DNN 预测未存储位置对的 LOS 概率。预测结果用于选择直射或额外损耗信道。

<a id="S016"></a>
### 来源 p.3 S016

**中文原文**

然而，传统 BRM 系统存在两大技术瓶颈。第一，多接入点协同场景下，大量部署 BRM 会导致计算复杂度呈指数级增长；第二，随着部署规模扩大，会导致全空间 AP-用户/目标位置对的存储需求急剧膨胀。针对这一难题，本文基于深度神经网络的轻量化数字孪生架构，如图 3 所示。

**English translation**

Traditional BRM systems have two main technical bottlenecks. First, in multi-AP cooperation scenarios, deploying a large number of BRMs can cause the computational complexity to grow rapidly. Second, as the deployment scale increases, the storage required for all AP-user/target position pairs becomes extremely large. To address this issue, the paper develops a lightweight digital-twin architecture based on a Deep Neural Network, as shown in Fig. 3.

**拓展解读**

如果为每个 AP、每个三维位置和每种传播状态都保存一个条目，地图会随空间分辨率、AP 数量和高度层数增长。DNN 的作用是用训练好的函数近似位置对到 LOS 概率的映射，从而减少直接存储全部位置对的需求。

这一步的训练成本和推理误差是新的因素。文章的仿真使用 500 轮训练、批次大小 32 和学习率 0.0001。对你的毕设而言，先用几何 LOS 判断函数可以复现主算法，再把 DNN 预测作为独立实验。

<a id="C003"></a>
### Fig. 3 深度神经网络

![Fig. 3 DNN architecture](cellfree_assets/fig3_dnn.png)

**中文图注**：图 3 深度神经网络。

**English caption**：Fig. 3. Deep neural network.

**图示解读**

网络输入是 AP 和用户或目标的位置向量，隐藏层由全连接层、批量归一化层和激活函数组成，输出 LOS 概率。隐藏层使用 PReLU，输出层使用 Softmax。DNN 在这里承担传播状态预测器的作用。

<a id="S017"></a>
### 来源 p.3 S017

**中文原文**

网络的每一层都包括 1 个全连接子层、1 个批量归一化子层和 1 个激活函数。将参考 AP 与用户或目标位置向量 \((\mathbf b_m,\mathbf b_k)\) 作为网络输入，网络最终输出对应存在 LOS 传播路径的概率。训练阶段采用稀疏分类交叉熵作为损失函数，配合自适应矩估计优化算法，实现任意 AP-用户/目标的 LOS 状态预测。除输出层使用 Softmax 函数外，网络中的每一层使用 PReLU 激活函数。网络最终输出对应 LOS 传播路径的概率，可以表示为

$$
p_{mk}(\mathrm{LoS})=\mathrm{DNN}(\mathbf b_m,\mathbf b_k).
\tag{9}
$$

**English translation**

Each network layer contains a fully connected sublayer, a batch-normalization sublayer and an activation function. The position vectors of the reference AP and the user or target, \((\mathbf b_m,\mathbf b_k)\), are used as the network input. The network outputs the probability that a LOS propagation path exists. During training, sparse categorical cross-entropy is used as the loss function together with an adaptive-moment optimization algorithm to predict the LOS state for arbitrary AP-user/target pairs. PReLU is used in the network layers, while Softmax is used at the output layer. The predicted LOS probability is

$$
p_{mk}(\mathrm{LoS})=\mathrm{DNN}(\mathbf b_m,\mathbf b_k).
\tag{9}
$$

**拓展解读**

式（9）是一个分类器。输入是位置，输出是 \(0\) 到 \(1\) 之间的概率。文章设定概率低于 0.5 时认为 LOS 链路中断。这个阈值把连续概率转成二进制传播状态。

DNN 训练时的真实标签来自 BRM 或数字城市模型中的 LOS 判断。推理时，只需要输入一个新位置对就可以得到预测概率。这里的概率不是信道幅度，也不是用户满意度，它只表示传播状态属于 LOS 类别的置信度。

<a id="S018"></a>
### 来源 p.3 S018

**中文原文**

LOS 存在概率值范围在区间 \([0,1]\) 内，低于 0.5 时则认为存在严重遮挡或干扰导致 LOS 链路中断，并根据推断结果生成预测信道。AP m 与用户或目标 k 之间的信道模型可以表示为

$$
\mathbf h_{mk}=
\begin{cases}
\dfrac{1}{\sqrt{L_{mk}}}\mathbf a(\theta_{mk}^{1},\phi_{mk}^{1}),
& p_{mk}(\mathrm{LoS})\ge \mu,\\[6pt]
\dfrac{1}{\sqrt{L_{mk}L_{\mathrm{add}}}}\mathbf a(\theta_{mk}^{1},\phi_{mk}^{1}),
& p_{mk}(\mathrm{LoS})<\mu.
\end{cases}
\tag{10}
$$

其中 \(L_{mk}\) 表示 AP m 与用户或目标 k 之间的大尺度衰落，\(L_{\mathrm{add}}\) 表示传播过程中的额外损耗。

**English translation**

The LOS probability lies in \([0,1]\). If it is below 0.5, the link is considered blocked by severe obstruction or interference, and a predicted channel is generated from the inferred state. The channel between AP m and user or target k is modeled as

$$
\mathbf h_{mk}=
\begin{cases}
\dfrac{1}{\sqrt{L_{mk}}}\mathbf a(\theta_{mk}^{1},\phi_{mk}^{1}),
& p_{mk}(\mathrm{LoS})\ge \mu,\\[6pt]
\dfrac{1}{\sqrt{L_{mk}L_{\mathrm{add}}}}\mathbf a(\theta_{mk}^{1},\phi_{mk}^{1}),
& p_{mk}(\mathrm{LoS})<\mu.
\end{cases}
\tag{10}
$$

Here, \(L_{mk}\) is the large-scale attenuation between AP m and user or target k, and \(L_{\mathrm{add}}\) is the additional propagation loss.

**拓展解读**

式（10）把预测的 LOS 状态转成信道幅度。LOS 条件下，信道幅度按 \(1/\sqrt{L_{mk}}\) 衰减；NLOS 条件下再除以 \(\sqrt{L_{\mathrm{add}}}\)，所以接收功率会额外除以 \(L_{\mathrm{add}}\)。

为什么是平方根。若功率增益按 \(1/L_{mk}\) 衰减，那么复信道幅度应按 \(1/\sqrt{L_{mk}}\) 衰减。接收功率由幅度模平方得到：

$$
\left\|\frac{1}{\sqrt{L_{mk}}}\mathbf a\right\|^2
=\frac{\|\mathbf a\|^2}{L_{mk}}.
$$

\(\mu\) 是 LOS 分类阈值。原文正文先说低于 0.5 时判定中断，式（10）用 \(\mu\) 表示阈值。实现时应令 \(\mu=0.5\)，或者把阈值作为可扫描参数。

### 3.2 ISAC 波束成形优化

<a id="S019"></a>
### 来源 p.3–4 S019

**中文原文**

在 ISAC 系统中，传统方法衡量通信与感知的性能往往采用不同的指标，即 CU 的可达速率与 ST 的接收功率，这会导致联合优化困难。对此，本文采用一种满意度效用函数，实现通信与感知性能的统一量化，表示为

$$
F_k(\mathbf b_{\mathcal D_k})=
\begin{cases}
\dfrac{1}{1+\exp\left(-\lambda_k(\gamma_k-\Gamma_k)-c\right)},&k\in\mathcal U,\\[8pt]
\dfrac{1}{1+\exp\left(-\lambda_k(p_k-P_k)-c\right)},&k\in\mathcal V.
\end{cases}
\tag{11}
$$

其中，\(\Gamma_u\) 和 \(P_v\) 分别表示用户可达速率和目标接收功率的目标值，\(\mathcal D_k\) 表示集合 \(\mathcal M\) 的一个子集，\(\mathbf b_{\mathcal D_k}=\{\mathbf b_k^1,\mathbf b_k^2,\ldots,\mathbf b_k^m\}\) 中每一个 \(\mathbf b_k^m\) 包含为用户或目标 k 提供服务的 AP m 位置信息，\(\lambda\) 为调节满意度值的灵敏度，c 确保可达速率超过目标速率或接收功率超过目标接收功率时满意度接近 1。

**English translation**

In ISAC systems, communication and sensing performance are usually measured by different metrics, namely the achievable rate of a CU and the received power of an ST. This makes joint optimization difficult. To quantify communication and sensing performance on a common scale, the paper adopts the following satisfaction utility function:

$$
F_k(\mathbf b_{\mathcal D_k})=
\begin{cases}
\dfrac{1}{1+\exp\left(-\lambda_k(\gamma_k-\Gamma_k)-c\right)},&k\in\mathcal U,\\[8pt]
\dfrac{1}{1+\exp\left(-\lambda_k(p_k-P_k)-c\right)},&k\in\mathcal V.
\end{cases}
\tag{11}
$$

Here, \(\Gamma_u\) and \(P_v\) are the target values of the user achievable rate and the target received power, respectively. \(\mathcal D_k\) is a subset of \(\mathcal M\). Each position vector in \(\mathbf b_{\mathcal D_k}=\{\mathbf b_k^1,\mathbf b_k^2,\ldots,\mathbf b_k^m\}\) contains the position of an AP serving user or target k. The parameter \(\lambda\) controls the sensitivity of the satisfaction value, and c makes the satisfaction approach 1 when the achievable rate or received power exceeds its target.

**拓展解读：满意度函数的含义**

式（11）是一个 S 形 logistic 函数。它把速率或功率与目标值的差距映射到 0 和 1 之间。通信用户使用 \(\gamma_u-\Gamma_u\)，感知目标使用 \(p_v-P_v\)。当性能低于目标时，满意度较低；当性能接近或超过目标时，满意度快速上升并趋近于 1。

\(\lambda_k\) 控制曲线的陡峭程度。较大的 \(\lambda_k\) 会让满意度在目标附近变化更快，表示系统对是否达到门限更敏感。参数 c 把曲线向满意度较高的一侧平移。实现时需要保持正文和公式的符号约定一致，并在仿真中画出 \(F\) 随速率或功率变化的曲线。

把通信速率和感知功率直接相加会遇到单位不同的问题。满意度函数先分别完成归一化，再允许使用最小满意度作为公平性指标。这个处理相当于说，速率提高 1 bit/(s·Hz) 和功率提高 1 dBm 不需要直接比较，而是比较它们距离各自服务目标还有多远。

<a id="S020"></a>
### 来源 p.4 S020

**中文原文**

为了同时保证通信可达速率和感知接收功率，联合优化通信与感知波束，优化问题可表示为

$$
\begin{aligned}
\mathcal P_1:\quad
&\max_{\mathbf W_m,\mathbf F_m}\ \min_{k\in\mathcal U\cup\mathcal V}
F_k(\mathbf b_{\mathcal D_k})\\
&\text{s.t.}\quad
\operatorname{tr}(\mathbf W_m\mathbf W_m^{\mathrm H}
\mathbf F_m\mathbf F_m^{\mathrm H})\le P_m^{\max},
\quad \forall m\in\mathcal M,\\
&\qquad\mathbf F_m\mathbf F_m^{\mathrm H}\succeq 0,
\quad\forall m\in\mathcal M.
\end{aligned}
\tag{12}
$$

其中 \(\mathbf W_m=[\mathbf w_{m1},\ldots,\mathbf w_{mU}]\)，\(P_m^{\max}\) 表示 AP m 的最大传输功率。

**English translation**

To guarantee both the achievable communication rates and the received sensing powers, the communication and sensing beams are jointly optimized as

$$
\begin{aligned}
\mathcal P_1:\quad
&\max_{\mathbf W_m,\mathbf F_m}\ \min_{k\in\mathcal U\cup\mathcal V}
F_k(\mathbf b_{\mathcal D_k})\\
&\text{s.t.}\quad
\operatorname{tr}(\mathbf W_m\mathbf W_m^{\mathrm H}
\mathbf F_m\mathbf F_m^{\mathrm H})\le P_m^{\max},
\quad \forall m\in\mathcal M,\\
&\qquad\mathbf F_m\mathbf F_m^{\mathrm H}\succeq 0,
\quad\forall m\in\mathcal M.
\end{aligned}
\tag{12}
$$

Here, \(\mathbf W_m=[\mathbf w_{m1},\ldots,\mathbf w_{mU}]\), and \(P_m^{\max}\) is the maximum transmit power of AP m.

**拓展解读**

这是一个最大化最小满意度的公平性问题。先找一个共同的满意度下限，再让这个下限尽可能高。这样可以避免只让少数近距离用户获得很高性能，而使边缘用户或低空目标得不到服务。

\(\mathbf W_m\mathbf W_m^{\mathrm H}\) 表示通信波束的空间协方差，\(\mathbf F_m\mathbf F_m^{\mathrm H}\) 表示感知波束的空间协方差。迹等于总功率：

$$
\operatorname{tr}(\mathbf W_m\mathbf W_m^{\mathrm H})
=\sum_{u\in\mathcal U}\|\mathbf w_{mu}\|^2,
\qquad
\operatorname{tr}(\mathbf F_m\mathbf F_m^{\mathrm H})
=\sum_{v\in\mathcal V}\|\mathbf f_{mv}\|^2.
$$

因此式（12）的第一条约束表示每个 AP 都有独立的功率上限。它不是只限制全系统总功率，这一点对分布式 AP 系统很重要。

<a id="S021"></a>
### 来源 p.4 S021

**中文原文**

当满足条件 \(F_k(\mathbf b_{\mathcal D_k})\ge \mathcal F(\mathbf b_{\mathcal D_k})\) 时，\(\mathcal F(\mathbf b_{\mathcal D_k})=\min_{k\in\mathcal U\cup\mathcal V}F_k(\mathbf b_{\mathcal D_k})\) 成立，\(\mathcal F\) 称为综合满意度。问题 \(\mathcal P_1\) 可以等效地表示为

$$
\begin{aligned}
\mathcal P_2:\quad
&\max_{\mathbf W_m,\mathbf F_m}\ \mathcal F(\mathbf b_{\mathcal D_k})\\
&\text{s.t.}\quad
F_k(\mathbf b_{\mathcal D_k})\ge \mathcal F(\mathbf b_{\mathcal D_k}),
\quad\forall k\in\mathcal U\cup\mathcal V,\\
&\qquad
\operatorname{tr}(\mathbf w_{mu}\mathbf w_{mu}^{\mathrm H}
+\mathbf f_{mv}\mathbf f_{mv}^{\mathrm H})\le P_m^{\max},
\quad\forall m\in\mathcal M,\\
&\qquad\mathbf f_{mv}\mathbf f_{mv}^{\mathrm H}\succeq 0,
\quad\forall m\in\mathcal M.
\end{aligned}
\tag{13}
$$

**English translation**

When \(F_k(\mathbf b_{\mathcal D_k})\ge\mathcal F(\mathbf b_{\mathcal D_k})\) holds for every user and target, the common value \(\mathcal F(\mathbf b_{\mathcal D_k})=\min_{k\in\mathcal U\cup\mathcal V}F_k(\mathbf b_{\mathcal D_k})\) is the overall satisfaction. Problem \(\mathcal P_1\) can therefore be written equivalently as

$$
\begin{aligned}
\mathcal P_2:\quad
&\max_{\mathbf W_m,\mathbf F_m}\ \mathcal F(\mathbf b_{\mathcal D_k})\\
&\text{s.t.}\quad
F_k(\mathbf b_{\mathcal D_k})\ge \mathcal F(\mathbf b_{\mathcal D_k}),
\quad\forall k\in\mathcal U\cup\mathcal V,\\
&\qquad
\operatorname{tr}(\mathbf w_{mu}\mathbf w_{mu}^{\mathrm H}
+\mathbf f_{mv}\mathbf f_{mv}^{\mathrm H})\le P_m^{\max},
\quad\forall m\in\mathcal M,\\
&\qquad\mathbf f_{mv}\mathbf f_{mv}^{\mathrm H}\succeq 0,
\quad\forall m\in\mathcal M.
\end{aligned}
\tag{13}
$$

**拓展解读**

式（13）引入了一个辅助变量 \(\mathcal F\)，把“最大化所有对象满意度中的最小值”改写成“最大化一个共同下限”。这种写法便于使用凸优化工具。

这里的功率约束在文章排版中按波束项展开。完整理解时应把每个 AP 的所有通信波束和感知波束功率加总，并限制在 \(P_m^{\max}\) 内。后面式（14）和式（15）进一步把总功率分为通信功率 \(P_{m,C}\) 与感知功率 \(P_{m,S}\)。

<a id="S022"></a>
### 来源 p.4 S022

**中文原文**

由于约束条件具有非凸特性，使得问题 \(\mathcal P_2\) 难以有效求解，进一步将 \(\mathcal P_2\) 分解为 \(\mathcal P_{2.1}\) 和 \(\mathcal P_{2.2}\) 两个子问题。通信子问题为

$$
\begin{aligned}
\mathcal P_{2.1}:\quad
&\max_{\mathbf w_{mu}}\ F_u(\mathbf b_{\mathcal D_u})\\
&\text{s.t.}\quad
\sum_{u\in\mathcal U}\operatorname{tr}(\mathbf w_{mu}\mathbf w_{mu}^{\mathrm H})
\le P_{m,C},\quad\forall m\in\mathcal M,\\
&\qquad F_u(\mathbf b_{\mathcal D_u})\ge
\mathcal F(\mathbf b_{\mathcal D_u}),\quad\forall u\in\mathcal U.
\end{aligned}
\tag{14}
$$

感知子问题为

$$
\begin{aligned}
\mathcal P_{2.2}:\quad
&\max_{\mathbf f_{mv}}\ F_v(\mathbf b_{\mathcal D_v})\\
&\text{s.t.}\quad
F_v(\mathbf b_{\mathcal D_v})\ge\mathcal F(\mathbf b_{\mathcal D_v}),\quad\forall v\in\mathcal V,\\
&\qquad\sum_{v\in\mathcal V}\operatorname{tr}(\mathbf f_{mv}\mathbf f_{mv}^{\mathrm H})
\le P_{m,S},\quad\forall m\in\mathcal M,\\
&\qquad\sum_{v\in\mathcal V}\mathbf f_{mv}\mathbf f_{mv}^{\mathrm H}\succeq0,
\quad\forall m\in\mathcal M.
\end{aligned}
\tag{15}
$$

**English translation**

Because the constraints are non-convex, \(\mathcal P_2\) is difficult to solve directly. It is therefore decomposed into two subproblems, \(\mathcal P_{2.1}\) and \(\mathcal P_{2.2}\). The communication subproblem is

$$
\begin{aligned}
\mathcal P_{2.1}:\quad
&\max_{\mathbf w_{mu}}\ F_u(\mathbf b_{\mathcal D_u})\\
&\text{s.t.}\quad
\sum_{u\in\mathcal U}\operatorname{tr}(\mathbf w_{mu}\mathbf w_{mu}^{\mathrm H})
\le P_{m,C},\quad\forall m\in\mathcal M,\\
&\qquad F_u(\mathbf b_{\mathcal D_u})\ge
\mathcal F(\mathbf b_{\mathcal D_u}),\quad\forall u\in\mathcal U.
\end{aligned}
\tag{14}
$$

The sensing subproblem is

$$
\begin{aligned}
\mathcal P_{2.2}:\quad
&\max_{\mathbf f_{mv}}\ F_v(\mathbf b_{\mathcal D_v})\\
&\text{s.t.}\quad
F_v(\mathbf b_{\mathcal D_v})\ge\mathcal F(\mathbf b_{\mathcal D_v}),\quad\forall v\in\mathcal V,\\
&\qquad\sum_{v\in\mathcal V}\operatorname{tr}(\mathbf f_{mv}\mathbf f_{mv}^{\mathrm H})
\le P_{m,S},\quad\forall m\in\mathcal M,\\
&\qquad\sum_{v\in\mathcal V}\mathbf f_{mv}\mathbf f_{mv}^{\mathrm H}\succeq0,
\quad\forall m\in\mathcal M.
\end{aligned}
\tag{15}
$$

**拓展解读**

文章把非凸联合问题拆成通信和感知两个模块。通信模块使用 \(P_{m,C}\)，感知模块使用 \(P_{m,S}\)，二者满足

$$
P_{m,C}+P_{m,S}\le P_m^{\max}.
$$

在固定综合满意度下，通信模块需要达到一个最低速率，感知模块需要达到一个最低接收功率。文章通过外层搜索满意度水平，再分别求解两个模块的可行性。

这个分解降低了求解难度，但也引入交替优化误差。通信波束改变后，感知零空间和剩余空间自由度会改变；感知波束改变后，AP 可用功率也会改变。因此需要迭代，直到通信和感知满意度接近。

#### 3.2.1 通信子问题的 SOCP 转换

<a id="S023"></a>
### 来源 p.4–5 S023

**中文原文**

对于通信用户，满意度约束导致问题 \(\mathcal P_{2.1}\) 具有非凸特性。文章将其转化为通信功率最小化问题，同时设置满意度阈值保证 QoS：

$$
\widetilde{\mathcal P}_{2.1}:\quad
\min_{\mathbf w_{mu}}P_{m,C}
=\sum_{u\in\mathcal U}\operatorname{tr}
(\mathbf w_{mu}\mathbf w_{mu}^{\mathrm H})
$$

$$
\text{s.t.}\quad
F_u(\mathbf b_{\mathcal D_u})\ge\mathcal F_C(\mathbf b_{\mathcal D_u}),
\quad\forall u\in\mathcal U.
\tag{16}
$$

**English translation**

For communication users, the satisfaction constraint makes \(\mathcal P_{2.1}\) non-convex. The paper reformulates it as a communication-power minimization problem while imposing a satisfaction threshold to guarantee the required QoS:

$$
\widetilde{\mathcal P}_{2.1}:\quad
\min_{\mathbf w_{mu}}P_{m,C}
=\sum_{u\in\mathcal U}\operatorname{tr}
(\mathbf w_{mu}\mathbf w_{mu}^{\mathrm H})
$$

$$
\text{s.t.}\quad
F_u(\mathbf b_{\mathcal D_u})\ge\mathcal F_C(\mathbf b_{\mathcal D_u}),
\quad\forall u\in\mathcal U.
\tag{16}
$$

**拓展解读：从满意度门限到速率门限**

设目标满意度为 \(\overline F_u\)，通信用户的 logistic 关系为

$$
\overline F_u
=\frac{1}{1+\exp[-\lambda_u(\gamma_u-\Gamma_u)-c]}.
$$

先移项：

$$
\frac{1}{\overline F_u}-1
=\exp[-\lambda_u(\gamma_u-\Gamma_u)-c].
$$

两边取自然对数：

$$
\ln\left(\frac{1}{\overline F_u}-1\right)
=-\lambda_u(\gamma_u-\Gamma_u)-c.
$$

解出所需最低速率：

$$
\gamma_u\ge
\overline\gamma_u
=\Gamma_u-
\frac{\ln(1/\overline F_u-1)+c}{\lambda_u}.
$$

由于 \(\gamma_u=\log_2(1+\mathrm{SINR}_u)\)，再得到 SINR 门限

$$
\mathrm{SINR}_u\ge
\eta_u=2^{\overline\gamma_u}-1.
$$

这一步是从式（11）到式（17）的关键。满意度函数看起来是非线性的，但固定满意度门限后，可以把它转成普通的速率门限和 SINR 门限。

<a id="S024"></a>
### 来源 p.4–5 S024

**中文原文**

将式（8）与式（11）代入式（16）中，优化问题的约束可以进一步表示为通信用户的 SINR 约束。由于左侧有用信号 \(\left|\sum_{m\in\mathcal M}\mathbf h_{mu}^{\mathrm H}\mathbf w_{mu}\right|\) 经过相位旋转并不会改变其大小，最终将问题 \(\widetilde{\mathcal P}_{2.1}\) 中的约束转化为一个 SOCP 问题。

**English translation**

By substituting (8) and (11) into (16), the constraints can be written as SINR constraints for the communication users. A phase rotation of the desired signal \(\left|\sum_{m\in\mathcal M}\mathbf h_{mu}^{\mathrm H}\mathbf w_{mu}\right|\) does not change its magnitude. Therefore, the constraints in \(\widetilde{\mathcal P}_{2.1}\) can be transformed into a Second-Order Cone Programming problem.

**SOCP 形式**

令

$$
s_u=\sum_{m\in\mathcal M}\mathbf h_{mu}^{\mathrm H}\mathbf w_{mu},
$$

并令其他用户干扰向量为

$$
\mathbf i_u=
\begin{bmatrix}
\sum_m\mathbf h_{mu}^{\mathrm H}\mathbf w_{m1}\\
\vdots\\
\sum_m\mathbf h_{mu}^{\mathrm H}\mathbf w_{m(u-1)}\\
\sum_m\mathbf h_{mu}^{\mathrm H}\mathbf w_{m(u+1)}\\
\vdots\\
\sum_m\mathbf h_{mu}^{\mathrm H}\mathbf w_{mU}\\
\sigma_u
\end{bmatrix}.
$$

SINR 约束

$$
\frac{|s_u|^2}{\|\mathbf i_u\|_2^2}\ge\eta_u
$$

等价于

$$
|s_u|\ge\sqrt{\eta_u}\|\mathbf i_u\|_2.
$$

通过把所有通信波束整体乘以一个相位因子，可以令 \(s_u\) 为实数且非负，于是得到标准二阶锥约束

$$
\frac{1}{\sqrt{\eta_u}}\operatorname{Re}(s_u)
\ge\|\mathbf i_u\|_2,
\qquad
\operatorname{Im}(s_u)=0.
\tag{17–18}
$$

**拓展解读**

SOCP 的形式是“一个线性或仿射表达式大于一个二范数”。右侧是干扰和噪声的二范数，左侧是有用信号的实部乘以门限系数。这个结构可以交给凸优化求解器。

相位旋转为什么合法。通信用户真正关心的是有用信号幅度 \(|s_u|\)，而不是复平面的绝对相位。令所有波束乘以合适的公共相位不会改变 \(|s_u|\)，但可以让 \(s_u\) 落在实轴正半轴上。这样就能把模长约束写成实部约束。

二阶锥转换的成立依赖几个条件。信道 \(\mathbf h_{mu}\) 在本轮优化中固定，满意度门限已经转换成固定的 \(\eta_u\)，功率约束是二次范数约束，且没有把 AP 关联变量同时放进连续优化。AP 关联交给外层 GA 处理。

#### 3.2.2 感知子问题的功率分配

<a id="S025"></a>
### 来源 p.4–5 S025

**中文原文**

对于感知目标，\(F_v(\mathbf b_{\mathcal D_v})\) 随着 \(p_v\) 的增加而单调增加，意味着 \(\min p_v\) 问题等价于求解感知目标接收功率 \(p_v\)。使用 \(\mathcal T_v(\mathbf b_{\mathcal D_v})\) 表示目标接收功率，同时将式（6）代入约束条件，可以得到

$$
\begin{aligned}
\widetilde{\mathcal P}_{2.2}:\quad
&\max_{\alpha_{mv}}\ \mathcal T_v(\mathbf b_{\mathcal D_v})\\
&\text{s.t.}\quad
\sum_{m\in\mathcal M}\alpha_{mv}\|\widetilde{\mathbf g}_{mv}\|^2
\ge \mathcal T_v(\mathbf b_{\mathcal D_v}),\quad\forall v\in\mathcal V,\\
&\qquad \alpha_{mv}\ge0,\quad\forall v\in\mathcal V,\forall m\in\mathcal M,\\
&\qquad\sum_{v\in\mathcal V}\alpha_{mv}\le P_{m,S},
\quad\forall m\in\mathcal M.
\end{aligned}
\tag{19}
$$

**English translation**

For sensing targets, \(F_v(\mathbf b_{\mathcal D_v})\) increases monotonically with \(p_v\). Therefore, the minimum-satisfaction problem can be expressed through the received sensing power \(p_v\). Denoting the target received power by \(\mathcal T_v(\mathbf b_{\mathcal D_v})\) and substituting (6) into the constraints gives

$$
\begin{aligned}
\widetilde{\mathcal P}_{2.2}:\quad
&\max_{\alpha_{mv}}\ \mathcal T_v(\mathbf b_{\mathcal D_v})\\
&\text{s.t.}\quad
\sum_{m\in\mathcal M}\alpha_{mv}\|\widetilde{\mathbf g}_{mv}\|^2
\ge \mathcal T_v(\mathbf b_{\mathcal D_v}),\quad\forall v\in\mathcal V,\\
&\qquad \alpha_{mv}\ge0,\quad\forall v\in\mathcal V,\forall m\in\mathcal M,\\
&\qquad\sum_{v\in\mathcal V}\alpha_{mv}\le P_{m,S},
\quad\forall m\in\mathcal M.
\end{aligned}
\tag{19}
$$

**拓展解读**

感知模块的变量 \(\alpha_{mv}\) 是 AP m 分给目标 v 的功率。每个目标的总接收功率是所有 AP 贡献的加权和，权重是等效信道增益 \(\|\widetilde{\mathbf g}_{mv}\|^2\)。

式（19）的第三条约束表示同一个 AP 分给所有目标的功率不能超过感知功率预算 \(P_{m,S}\)。如果某个目标离 AP 较近，或者零空间投影后有效信道较强，给它少量功率就可能达到较高接收功率。这个资源分配关系也解释了为什么 AP 选择不能只看几何距离。

### 3.2.3 问题求解算法

<a id="S026"></a>
### 来源 p.5 S026

**中文原文**

算法 1 给出了求解问题 \(\mathcal P_2\) 的伪代码。算法外层采用 SOCP 方法，搜索更新 \(\{F_u(\mathbf b_{\mathcal D_u}),P_{m,C}\}\)，每次搜索需要调用 1 次内层线性优化以更新局部变量。设外层收敛需要 \(p_{\mathrm{out}}\) 次迭代，每次外层优化的计算复杂度为 \(O(U^3(N_x^2N_y^2+1)^3)\)，内层线性优化问题每轮复杂度为 \(O(M^3V^3)\)，每轮外层迭代需要 \(O(U^3(N_x^2N_y^2+1)^3)\) 次内层迭代收敛。因此总计算复杂度表示为

$$
O\left(
p_{\mathrm{out}}U^3(N_x^2N_y^2+1)^3
+p_{\mathrm{in}}M^3V^3
\right).
$$

**English translation**

Algorithm 1 provides pseudocode for solving \(\mathcal P_2\). The outer loop uses SOCP to search and update \(\{F_u(\mathbf b_{\mathcal D_u}),P_{m,C}\}\). Each search calls an inner linear optimization to update local variables. If the outer loop requires \(p_{\mathrm{out}}\) iterations to converge, the computational complexity of each outer optimization is \(O(U^3(N_x^2N_y^2+1)^3)\). The inner linear optimization has per-round complexity \(O(M^3V^3)\), and each outer iteration requires \(O(U^3(N_x^2N_y^2+1)^3)\) inner iterations to converge. The total complexity is written as

$$
O\left(
p_{\mathrm{out}}U^3(N_x^2N_y^2+1)^3
+p_{\mathrm{in}}M^3V^3
\right).
$$

**拓展解读**

复杂度表达式给出参数增长趋势。用户数 U 增加时，通信 SOCP 的代价会显著增加；感知目标数 V 和 AP 数 M 增加时，感知功率分配的代价增加；UPA 天线数 \(N_xN_y\) 增加时，波束变量维度增加。

实际运行时间还取决于 SOCP 求解器、停止精度、外层满意度搜索次数和 GA 的种群规模。复杂度公式更适合比较规模趋势，不宜直接当作实际秒数。

<a id="S027"></a>
### 算法 1 的中文转述

1. 输入迭代精度 \(\varepsilon_0,\varepsilon_1\)、最大 AP 发射功率 \(P_m^{\max}\)、CU 满意度范围 \([F_C^{\min},F_C^{\max}]\)、ST 满意度范围 \([F_S^{\min},F_S^{\max}]\)、通信和感知链路以及噪声方差。
2. 当感知满意度和通信满意度的差值大于外层精度时，取通信满意度范围的中点作为当前目标。
3. 在通信满意度约束下求解通信功率最小化问题，得到 \(P_{m,C}\)。
4. 若通信功率超过 AP 最大功率，则降低可行的通信满意度上限；否则令感知功率为 \(P_m^{\max}-P_{m,C}\)。
5. 把感知满意度映射为感知接收功率区间。
6. 在感知功率区间内进行二分搜索，求解感知功率分配。
7. 根据感知和通信满意度的大小更新通信满意度搜索区间。
8. 两个满意度满足精度后停止，输出最佳通信波束、功率分配因子和综合满意度。

**English translation**

Algorithm 1 alternates between a communication feasibility search and a sensing power allocation search. It uses bisection on the communication satisfaction interval and the sensing satisfaction interval. The available AP power is split between communication and sensing. The iterations terminate when the two module satisfaction values are sufficiently close.

**拓展解读**

算法的核心思想不是一次性直接求出所有波束，而是搜索一个可实现的共同满意度。给定通信满意度门限，求满足它所需的最小通信功率；剩余功率交给感知模块，再检查感知目标是否能够达到相同水平。若通信容易满足而感知较困难，算法会降低共同门限或调整 AP 匹配。

---

### 3.3 基于 GA 的 AP-用户/目标匹配优化

<a id="S028"></a>
### 来源 p.5 S028

**中文原文**

在面对大规模优化问题时，启发式算法可以快速获得可行解。如图 4 所示，借助 BRM 的孪生网络选择能够提供高 QoS 的 AP 协作簇，实现 AP 与低空目标的稳定匹配。如图 5 所示，遗传算法流程主要包括：选择 AP 编码、随机初始化种群、计算适应度值、选择、交叉和变异操作。

**English translation**

For large-scale optimization problems, heuristic algorithms can quickly obtain feasible solutions. As shown in Fig. 4, a BRM-based digital-twin network is used to select AP cooperation clusters that provide high QoS and to establish stable associations between APs and low-altitude targets. As shown in Fig. 5, the genetic algorithm consists mainly of AP encoding, random population initialization, fitness evaluation, selection, crossover and mutation.

**拓展解读**

AP-用户/目标匹配是离散组合问题。一个长度为 M 的二进制向量就能表示一个对象是否连接到每个 AP，但所有可能向量数量为 \(2^M\)。当 M 较大时，穷举搜索不现实，因此文章用 GA 在候选匹配中进行随机化搜索。

GA 不需要目标函数可导，适合处理 AP 关联、最小协作规模和覆盖约束。代价是它不能像凸优化那样直接给出全局最优保证，结果会受到初始种群、交叉、变异和随机种子的影响。

<a id="C004"></a>
### Fig. 4 协作簇模型

![Fig. 4 cooperation cluster model](cellfree_assets/fig4_cooperation_clusters.png)

**中文图注**：图 4 协作簇模型。

**English caption**：Fig. 4. Cooperation cluster model.

**图示解读**

不同颜色区域代表不同 AP 协作簇。一个协作簇包含共同服务通信用户和感知目标的 AP。协作簇之间可以使用不同的空间资源或服务不同对象。文章的匹配变量决定每个对象属于哪些 AP 协作簇。

<a id="S029"></a>
### 3.3.1 遗传编码，来源 p.5 S029

**中文原文**

为了使用户或目标获得更好的 QoS，文章设计如下染色体编码方案。每条染色体对应一种低空用户或目标 k 与 AP 的匹配方案，由长度为 M 的二进制染色体表示，其中 M 为 ISAC 网络中 AP 的数量。染色体第 m 位基因 \(c_m^k\) 的映射规则为

$$
c_m^k=
\begin{cases}
1,&m\in\mathcal D_k,\\
0,&\text{其他}.
\end{cases}
\tag{20}
$$

**English translation**

To improve the QoS of users and targets, the paper uses the following chromosome encoding. Each chromosome represents one association between low-altitude user or target k and the APs. It is a binary chromosome of length M, where M is the number of APs in the ISAC network. The mapping rule for its m-th gene is

$$
c_m^k=
\begin{cases}
1,&m\in\mathcal D_k,\\
0,&\text{otherwise}.
\end{cases}
\tag{20}
$$

**拓展解读**

例如 M=5 时，染色体 \([1,0,1,0,1]\) 表示对象 k 由 AP 1、AP 3 和 AP 5 服务。对每个用户或目标都要有一个这样的向量。

最基本的可行性约束是每个感知目标至少连接一定数量的 AP。文章仿真中要求每个低空目标至少连接 4 个 AP，且单个协作簇不超过 4 个 AP。实际实现时，还可以加入每个 AP 的最大服务对象数、覆盖范围和总功率约束。

### 3.3.2 适应度评估

<a id="S030"></a>
### 来源 p.5 S030

**中文原文**

在这部分工作中，初始化种群大小 \(\rho\)，根据式（11）评价染色体的优劣。对于 CU 和 ST，适应度值分别是可达速率和接收功率；对于种群个体，适应度值为 AP 协作簇所能提供的综合满意度。同时可以加入岛屿模型保持种群的多样性，每个岛屿之间互不干涉、独立进化，在繁衍一定代数后岛屿之间进行基因交流，从而保持种群多样性。

**English translation**

The population size \(\rho\) is initialized, and the quality of each chromosome is evaluated using (11). For a CU and an ST, the respective performance measures are the achievable rate and received power. For a population individual, the fitness is the overall satisfaction provided by its AP cooperation cluster. An island model can also be added to preserve population diversity. The islands evolve independently and exchange genes after a fixed number of generations.

**拓展解读**

适应度函数可以写成

$$
\operatorname{fitness}(\text{chromosome})
=\min_{k\in\mathcal U\cup\mathcal V}
F_k(\mathbf b_{\mathcal D_k}),
$$

这样 GA 会优先保留能够提高最差用户或目标满意度的 AP 组合。若只最大化所有对象的平均满意度，少数对象可能长期处于低满意度，因此文章使用最小值体现公平性。

岛屿模型是多个小种群并行进化。各岛屿保持不同的候选匹配，周期性迁移少量个体。这样可以减少所有种群过早收敛到同一个局部方案的概率。

### 3.3.3 选择

<a id="S031"></a>
### 来源 p.6 S031

**中文原文**

GA 采取保留优质基因的策略维持种群进化方向，采用基于适应度值的选择机制筛选高适应度个体参与繁殖，从而确保子代继承优质基因。同时，为了避免过早收敛并保持种群多样性，本文采用锦标赛选择模型。每次从种群中随机抽取 t 个个体比较适应度值，保留优秀的个体作为父代。

**English translation**

The GA preserves high-quality genes to maintain the direction of population evolution. A fitness-based selection mechanism chooses high-fitness individuals for reproduction so that their offspring inherit favorable genes. To avoid premature convergence and preserve population diversity, the paper uses tournament selection. In each tournament, t individuals are randomly sampled from the population, compared by fitness and the best one is selected as a parent.

**拓展解读**

锦标赛选择的压力由 t 决定。t 较大时，最优个体更容易被选中，收敛较快，但多样性下降；t 较小时，弱个体也有机会繁殖，搜索范围更大。

### 3.3.4 交叉和变异

<a id="S032"></a>
### 来源 p.6 S032

**中文原文**

本文采用两点交叉作为核心基因重组策略。随机选取染色体序列中的两个交叉点 \(p_1\) 和 \(p_2\)，父代 \(P_1\) 和 \(P_2\) 在区间 \([p_1,p_2]\) 的基因片段互换，生成子代 \(C_1\) 和 \(C_2\)。最终结合自适应变异算子，动态调整变异概率，实现全局搜索能力与局部收敛速率的平衡，有效规避早熟收敛问题。

**English translation**

Two-point crossover is used as the main gene-recombination strategy. Two crossover positions \(p_1\) and \(p_2\) are selected randomly. The parent chromosomes \(P_1\) and \(P_2\) exchange the gene segments within \([p_1,p_2]\) to produce offspring \(C_1\) and \(C_2\). An adaptive mutation operator then adjusts the mutation probability dynamically to balance global exploration and local convergence and to avoid premature convergence.

**拓展解读**

交叉组合已有 AP 选择模式，变异则随机翻转某个基因。对二进制编码来说，变异就是把 0 改为 1 或把 1 改为 0。若只交叉而不变异，种群最终只能使用初始种群中已经出现过的 AP 组合；变异提供了探索新组合的机会。

<a id="C005"></a>
### Fig. 5、Fig. 6 遗传算法流程和两点交叉

![Fig. 5 GA flow](cellfree_assets/fig5_ga_flow.png)

![Fig. 6 two-point crossover](cellfree_assets/fig6_two_point_crossover.png)

**中文图注**

图 5 GA 流程框图。图 6 两点交叉。

**English caption**

Fig. 5. GA flowchart. Fig. 6. Two-point crossover.

**图示解读**

图 5 的流程是建立初始种群、评估适应度、选择交叉和变异、输出结果，再判断是否达到最大轮数。图 6 展示两个父代在两个交叉点之间交换基因片段，形成两个子代。

---

## 4 仿真与分析

<a id="S033"></a>
### 来源 p.6 S033

**中文原文**

针对低空空域 AP-用户/目标的匹配优化问题，开展联合优化仿真验证。在 \(1.2\text{ km}\times1.1\text{ km}\) 的密集城区场景中，部署 64 个装备 \(8\times8\) UPA 的 AP 节点。6 个 CU 的高度限定在 0～100 m，5 个 ST 的高度限制在 0～500 m。加性噪声方差为 \(-100\) dBm，最大发射功率为 40 dBm。BRM 及其孪生网络的仿真参数与 3.1 节相同。模型基于 PyTorch 框架实现，在 NVIDIA RTX 4090 GPU 上进行训练，训练轮次为 500 轮，批次大小为 32，学习率为 0.0001。

**English translation**

To evaluate AP-user/target association in low-altitude airspace, joint optimization simulations are conducted. In a dense urban area of \(1.2\text{ km}\times1.1\text{ km}\), 64 AP nodes equipped with \(8\times8\) UPAs are deployed. The heights of six CUs are restricted to 0–100 m, and the heights of five STs are restricted to 0–500 m. The additive-noise variance is \(-100\) dBm, and the maximum transmit power is 40 dBm. The simulation parameters of the BRM and its digital-twin network are the same as those in Section 3.1. The model is implemented in PyTorch and trained on an NVIDIA RTX 4090 GPU for 500 epochs with a batch size of 32 and a learning rate of 0.0001.

**拓展解读**

仿真规模为 64 个 AP、6 个通信用户和 5 个感知目标。每个 AP 有 64 根天线，理论阵列规模较大，因此零空间投影具有较多空间自由度。每个目标至少连接 4 个 AP，说明文章在匹配阶段保留了多 AP 协作。

需要区分噪声功率和发射功率的单位。dBm 是功率单位，仿真中 \(-100\) dBm 表示很低的噪声功率，40 dBm 表示 10 W 的最大功率。功率换算为瓦特时使用

$$
P[\mathrm W]=10^{(P[\mathrm{dBm}]-30)/10}.
$$

<a id="T001"></a>
### Table 1 满意度模型的仿真参数

| 模型 | 数值 |
| --- | --- |
| \(\Gamma_u\) | \(12\ \text{bit}/(\text{s}\cdot\text{Hz})\) |
| \(P_v\) | \(-35\ \text{dBm}\) |
| \(\{\lambda_u,c\}\) | \(\{4,7\}\) |

**English translation**

Table 1. Simulation parameters of the satisfaction model.

| Model parameter | Value |
| --- | --- |
| \(\Gamma_u\) | \(12\ \text{bit}/(\text{s}\cdot\text{Hz})\) |
| \(P_v\) | \(-35\ \text{dBm}\) |
| \(\{\lambda_u,c\}\) | \(\{4,7\}\) |

**拓展解读**

\(\Gamma_u=12\) 表示通信用户的速率目标。\(P_v=-35\) dBm 表示感知目标的接收功率目标。 \(\lambda_u=4\) 和 \(c=7\) 控制 logistic 曲线的形状。文中表格用 \(\lambda_u\) 表示灵敏度，感知目标可使用相应的 \(\lambda_v\)。

### 对比方案

<a id="S034"></a>
### 来源 p.6 S034

**中文原文**

为验证所提方案的有效性，对比传统基于最短路径的 AP-用户/目标匹配方法。ISAC 波束方案分别采用满意度模型联合优化的方法（Satisfaction module OPT）、优化通信波束向量并采用 MRT 感知波束向量的方法（Comm OPT-Sensing MRT），以及通信波束向量采用 RZF、感知投影至通信信道零空间的波束成形方案（Comm RZF-Sensing NS）。

**English translation**

To verify the proposed method, it is compared with a conventional AP-user/target association method based on the shortest path. The ISAC beamforming baselines include a joint optimization based on the satisfaction model, denoted Satisfaction module OPT; optimized communication beamforming combined with MRT sensing beamforming, denoted Comm OPT-Sensing MRT; and RZF communication beamforming combined with sensing beams projected into the null space of the communication channels, denoted Comm RZF-Sensing NS.

**拓展解读**

三个方案分别体现三种设计思路。Satisfaction module OPT 同时考虑通信和感知；Comm OPT-Sensing MRT 让通信波束优化，但感知波束只按最大比方向发射；Comm RZF-Sensing NS 通过 RZF 减少多用户干扰，再把感知波束投影到通信零空间。

MRT 的优点是接收功率高、实现简单。它没有主动抑制通信用户之间的干扰，也没有处理感知波束对通信用户的泄漏。RZF 在 ZF 的基础上加入正则化，在噪声较大或信道矩阵病态时通常更稳健。零空间投影可以抑制感知到通信的干扰，但会消耗感知波束的空间自由度。

### AP 匹配结果

<a id="S035"></a>
### 来源 p.6–7 S035

**中文原文**

图 7 展示了不同发射功率下 AP 匹配方法的性能。实线为使用启发式算法获得的综合满意度，虚线为基于最短路径的匹配方法获得的用户或目标综合满意度。AP 与低空用户或目标的匹配优化使用多个并行 GA 优化，以降低算法的随机性，增强 AP 与低空目标匹配的性能。通过 BRM 预测信道辅助满意度函数优化，选择提供高满意度的 AP 组成协作簇后，经过真实信道传输验证，与基于最短路径的传统 AP 匹配方法相比，发射功率降低约 5 dBm，同时提供更高的目标或用户满意度。

**English translation**

Figure 7 shows the performance of AP association methods under different transmit powers. The solid curves represent the overall satisfaction obtained with the heuristic algorithm, and the dashed curves represent the satisfaction obtained with the shortest-path association method. Multiple GA instances are run in parallel to reduce randomness and improve the association between APs and low-altitude targets. After AP cooperation clusters with high satisfaction are selected using BRM-predicted channels and satisfaction optimization, the result is verified over the actual channel. Compared with the conventional shortest-path association method, the proposed method reduces the required transmit power by approximately 5 dBm while providing higher target and user satisfaction.

**拓展解读**

5 dBm 的功率差对应约 3.16 倍的线性功率比，因为

$$
10^{5/10}\approx3.16.
$$

这说明 AP 匹配对系统性能的影响很大。一个 AP 到对象的欧氏距离较短，并不保证它有 LOS，也不保证它和其他 AP 形成的联合波束能够获得较好的相干增益。BRM 提供的遮挡信息让 GA 能够避开传播条件差的 AP 组合。

文章先用预测信道选 AP，再用真实信道验证，这个设置可以检验地图预测误差对最终传输的影响。若预测信道和真实信道差异较大，训练阶段获得的 AP 组合可能在实际信道中退化。

<a id="C006"></a>
### Fig. 7 不同发射功率下的综合满意度

![Fig. 7 satisfaction versus transmit power](cellfree_assets/fig7_satisfaction_vs_power.png)

**中文图注**：图 7 在不同发射功率下的综合满意度。

**English caption**：Fig. 7. Overall satisfaction under different transmit powers.

**图示解读**

横轴是最大 AP 发射功率，纵轴是用户或目标满意度。GA 匹配的 Satisfaction module OPT 曲线更早达到高满意度，表示它在较低发射功率下就能满足服务目标。最短路径匹配的曲线右移，说明需要更高发射功率。

### 最小和最大满意度

<a id="S036"></a>
### 来源 p.7 S036

**中文原文**

当信号沿 LOS 传播时，以最短路径选择 AP 的方法可以提供较好的 QoS。但在城市等复杂场景中存在大量散射体，ISAC 信号传播为非理想状态，因此沿最短路径传播方式往往不是最优解。用户或目标随机分布在城市各处，造成 AP 协作簇感知不同距离的低空目标，需要进行精细优化。

图 8 表明，虽然采用 MRT 可以获得接近最优的感知功率，将感知波束投影到通信信道也可以有效减少感知波束带来的干扰，但在用户或目标随机分布的情况下，不同距离带来的综合满意度差异值过大。

**English translation**

When signals propagate along LOS paths, selecting APs according to the shortest path can provide good QoS. However, dense urban environments contain many scatterers, and ISAC propagation is non-ideal. Therefore, shortest-path propagation is often not optimal. Users and targets are randomly distributed throughout the city, so an AP cooperation cluster must serve low-altitude targets at different distances and requires fine-grained optimization.

Figure 8 shows that MRT can achieve sensing power close to the optimum, and projecting sensing beams into the communication-channel null space can effectively reduce the interference from sensing beams. However, when users and targets are randomly distributed, the differences in overall satisfaction caused by different distances remain large.

**拓展解读**

最短路径只使用距离这个变量。BRM 还可以提供遮挡和 LOS 状态。两个距离相近的 AP，可能一个有直射路径，另一个被建筑遮挡。对于多 AP 协作，还要考虑多个信道向量能否提供互补的空间方向。

图 8 的最大满意度和最小满意度差距可以作为公平性指标。差距越大，说明至少有一个对象获得了较好服务，而另一个对象仍然是系统瓶颈。最大化最小满意度的模型正是为了压低这个差距。

<a id="C007"></a>
### Fig. 8 发射功率 40 dBm 下低空目标的满意度最大值与最小值差异

![Fig. 8 min max satisfaction](cellfree_assets/fig8_min_max_satisfaction.png)

**中文图注**：图 8 发射功率 40 dBm 下低空目标的满意度最大与最小值差异对比。

**English caption**：Fig. 8. Difference between the maximum and minimum satisfaction of low-altitude targets at 40 dBm transmit power.

**图示解读**

Satisfaction module OPT 的最小满意度更高，最大和最小值都接近 1。Comm OPT-Sensing MRT 和 Comm RZF-Sensing NS 的最大满意度仍然较高，但最小满意度明显下降，表示它们在个别目标上存在服务短板。

### 通信与感知性能

<a id="S037"></a>
### 来源 p.7 S037

**中文原文**

图 9 展示了发射功率为 40 dBm 时不同优化方法的通信与感知性能。正交空间投影技术能有效消除感知对通信的干扰，但感知波束被约束于通信信道的零空间内，可能导致感知性能下降。在非零空间投影的满意度优化方案中，感知信号的最大接收功率提升约 2 dBm，但由于感知波束的干扰，通信速率损失约 8%。由于感知波束采用 MRT 方法而未考虑通信波束的影响，在通信用户与感知目标密集分布时，感知波束干扰带来的通信速率损失会进一步增大。值得注意的是，零空间投影方案下，感知信号的最小接收功率基本保持稳定，表明系统满意度未受明显影响，感知系统仍能达到最佳接收功率。

**English translation**

Figure 9 presents communication and sensing performance at a transmit power of 40 dBm. Orthogonal spatial projection effectively removes the interference from sensing to communication, but constraining sensing beams to the null space of the communication channels may reduce sensing performance. In the non-null-space Satisfaction Module OPT scheme, the maximum received sensing power increases by approximately 2 dBm, but the communication rate decreases by approximately 8% because of sensing-beam interference. Since the MRT sensing beams do not account for the communication beams, the rate loss caused by sensing-beam interference becomes larger when communication users and sensing targets are densely distributed. Under the null-space projection scheme, the minimum received sensing power remains nearly stable, indicating that the overall satisfaction is not significantly affected and that the sensing system can still achieve the required received power.

**拓展解读**

这里体现了零空间投影的典型折中。投影前，感知波束可以完全沿着目标信道方向，感知接收功率更高；投影后，感知波束只能使用通信信道的正交补空间，目标方向增益可能下降。

通信方面，零空间投影把感知波束造成的泄漏压到零，因此通信速率更稳定。感知方面，只要剩余空间自由度和目标信道条件足够，最差目标仍然可以达到功率门限。文章最终采用满意度而不是单独追求最大感知功率，所以接受少量感知功率下降来换取通信可靠性和公平性。

<a id="C008"></a>
### Fig. 9 发射功率 40 dBm 下低空目标的通信与感知性能对比

![Fig. 9 communication and sensing performance](cellfree_assets/fig9_comm_sensing_performance.png)

**中文图注**：图 9 发射功率 40 dBm 下低空目标的通信与感知性能对比。

**English caption**：Fig. 9. Communication and sensing performance of low-altitude targets at 40 dBm transmit power.

**图示解读**

图 9(a) 比较最小和最大通信速率，图 9(b) 比较最小和最大感知接收功率。满意度优化方案让通信和感知性能的最小值更接近最大值，体现了 max-min 公平性。

### 遗传算法迭代过程

<a id="S038"></a>
### 来源 p.7–8 S038

**中文原文**

图 10 展示了使用 GA 进行低空目标与 AP 关联的不同阶段。在同一协作簇下需要关联的低空目标用蓝色表示，与低空目标相关联的 AP 用红色表示。图 10(a) 采用随机分配策略建立初始匹配关系，确保每个低空目标至少与 4 个 AP 相连，满足基础通信感知覆盖需求。图 10(b) 通过 GA 逐步优化关联方案，达到稳定收敛状态。图 10(c) 表示通过 GA 形成 AP 协作簇，共同传输通信符号并感知低空目标，在发射功率达到 36 dBm 时用户或感知满意度达到最大，同时约束 AP 协作簇的最大规模为 4 个 AP。

**English translation**

Figure 10 shows different stages of low-altitude target and AP association with GA. The low-altitude targets that need to be associated within the same cooperation cluster are shown in blue, and the APs associated with the low-altitude targets are shown in red. Figure 10(a) establishes the initial association randomly while ensuring that each target is connected to at least four APs to satisfy basic communication and sensing coverage. Figure 10(b) progressively optimizes the associations with GA until a stable state is reached. Figure 10(c) shows the AP cooperation clusters formed by GA. The APs jointly transmit communication symbols and sense low-altitude targets. The user or sensing satisfaction reaches its maximum at a transmit power of 36 dBm, with the maximum cooperation-cluster size constrained to four APs.

**拓展解读**

图 10 是外层离散优化的可视化结果。初始阶段只保证基本连接，优化阶段逐步交换 AP 关联关系，最终形成满足性能和规模约束的协作簇。

图中每个目标连接至少 4 个 AP 的设定体现了覆盖约束。协作簇上限为 4 个 AP 则体现了可扩展性约束。全网络有 64 个 AP，但一个对象只使用其中一小部分，这可以控制前传和联合处理规模。

<a id="C009"></a>
### Fig. 10 GA 迭代

![Fig. 10 GA iterations](cellfree_assets/fig10_ga_iterations.png)

**中文图注**：图 10 GA 迭代。

**English caption**：Fig. 10. GA iterations.

**图示解读**

(a) 是开始阶段，(b) 是优化阶段，(c) 是优化结束阶段。空心三角形表示未匹配 AP，红色三角形表示已匹配 AP，蓝色圆点表示已经匹配的通信用户，叉号表示已经匹配的感知目标。图中的三维坐标说明匹配不仅考虑平面距离，还面向不同高度的低空目标。

<a id="T002"></a>
### Table 2 遗传算法参数

**中文原文**

| 参数 | 数值 |
| --- | --- |
| 变异率 | \([0.01,0.3]\) |
| 种群大小 | 40 |
| 交叉率 | 0.7 |
| 选择率 | 0.5 |
| 岛屿个数 | 2 |
| 迁移率 | 0.2 |
| 迁移间隔 | 5 |

**English translation**

| Parameter | Value |
| --- | --- |
| Mutation rate | \([0.01,0.3]\) |
| Population size | 40 |
| Crossover rate | 0.7 |
| Selection rate | 0.5 |
| Number of islands | 2 |
| Migration rate | 0.2 |
| Migration interval | 5 |

**拓展解读**

种群大小为 40，表示每一代保留 40 个 AP 匹配候选。交叉率 0.7 表示多数候选会参与基因重组。变异率在 0.01 到 0.3 之间自适应变化，迭代早期可以提高探索能力，后期可以降低随机扰动。两个岛屿每隔 5 代进行基因迁移，迁移率为 0.2。

---

## 5 结束语

<a id="S039"></a>
### 来源 p.7–8 S039

**中文原文**

本文针对低空空域 AP-用户/目标匹配问题，借助 BRM 实现 AP 与用户或目标的匹配优化，同时对低空中的目标提供通信和感知服务。利用 BRM 提供的环境信息对 AP 与用户或目标之间的信道进行预测，提供联合优化所需的全局信道信息。通过最大化最小用户或目标满意度优化 ISAC 波束，借助遗传算法进行 AP-用户/目标匹配的迭代优化。仿真表明，所提方法能有效完成 AP 与用户或目标的匹配，与现有方案相比能够有效提升系统的通信感知一体化性能。

**English translation**

This paper addresses AP-user/target association in low-altitude airspace. A BRM is used to optimize the association between APs and users or targets while providing communication and sensing services to low-altitude targets. The environmental information supplied by the BRM is used to predict the channels between APs and users or targets and to provide the global channel information required for joint optimization. ISAC beams are optimized by maximizing the minimum user or target satisfaction, and AP-user/target associations are iteratively optimized with a genetic algorithm. Simulations show that the proposed method effectively completes AP-user/target association and improves integrated communication and sensing performance compared with existing schemes.

**拓展解读**

文章的完整链条可以写成

$$
\text{位置和环境信息}
\longrightarrow
\text{LOS 预测}
\longrightarrow
\text{预测信道}
\longrightarrow
\text{通信/感知波束}
\longrightarrow
\text{满意度}
\longrightarrow
\text{AP 匹配}.
$$

对你的毕设而言，最值得借鉴的是模型分层。先固定 AP 和用户或目标的位置，再建立信道；然后优化波束；最后考虑 AP 选择。这样每一层都可以单独验证，也方便解释仿真结果。

如果把这篇文章的思路缩小到你的研究规模，可以使用少量协作节点、一个通信用户和一个感知目标，先比较 MRT、ZF、RZF 和零空间投影；再加入 max-min 满意度；最后增加 AP 选择。这样能够保留 Cell-free 的主要思想，同时控制模型复杂度。

---

## 公式关系与推导索引

### 1. 多径信道到 LOS 简化信道

一般多径信道是

$$
\mathbf h_{mk}=\sum_l\beta_{mk}^{l}\mathbf a(\theta_{mk}^{l},\phi_{mk}^{l}).
$$

文章的 BRM 模型只保留第 1 条路径，并根据 LOS 概率决定是否加入额外损耗：

$$
\mathbf h_{mk}
=\frac{\mathbf a(\theta_{mk}^{1},\phi_{mk}^{1})}
{\sqrt{L_{mk}}}
\quad\text{或}\quad
\mathbf h_{mk}
=\frac{\mathbf a(\theta_{mk}^{1},\phi_{mk}^{1})}
{\sqrt{L_{mk}L_{\mathrm{add}}}}.
$$

因此 BRM 的主要作用是决定传播状态，路径损耗和阵列方向决定信道幅度和方向。

### 2. 零空间投影到通信干扰消除

通信信道矩阵为

$$
\mathbf H_m=[\mathbf h_{m1},\ldots,\mathbf h_{mU}].
$$

零空间投影矩阵为

$$
\mathbf Q_m=\mathbf I-\mathbf H_m
(\mathbf H_m^{\mathrm H}\mathbf H_m)^{-1}\mathbf H_m^{\mathrm H}.
$$

投影后的感知波束满足

$$
\widetilde{\mathbf f}_{mv}=\mathbf Q_m\mathbf f_{mv},
\qquad
\mathbf H_m^{\mathrm H}\widetilde{\mathbf f}_{mv}=\mathbf0.
$$

这个结果说明感知波束在每个通信用户方向上的复数内积为零。

### 3. 可达速率到 SOCP

速率约束

$$
\gamma_u\ge\overline\gamma_u
$$

等价于

$$
\frac{|s_u|^2}{\|\mathbf i_u\|_2^2}
\ge 2^{\overline\gamma_u}-1=\eta_u.
$$

通过相位旋转令 \(s_u\) 为实数非负，得到

$$
\frac{1}{\sqrt{\eta_u}}\operatorname{Re}(s_u)
\ge\|\mathbf i_u\|_2.
$$

这就是二阶锥约束的标准结构。

### 4. 感知满意度到功率分配

感知满意度是 \(p_v\) 的单调函数，因此给定满意度门限后可以先求所需功率门限 \(\overline p_v\)。在 MRT 形式下

$$
p_v=\sum_m\alpha_{mv}\|\widetilde{\mathbf g}_{mv}\|^2.
$$

每个目标的功率由多个 AP 贡献，每个 AP 的功率总和不能超过 \(P_{m,S}\)。

### 5. max-min 公平性

整体目标为

$$
\max \min_{k\in\mathcal U\cup\mathcal V}F_k.
$$

它优先抬高最差对象的满意度。与平均满意度目标相比，它更适合解释“通信用户和感知目标都需要达到最低 QoS”的场景。

---

## 图表逐项索引

| Source | Original caption | 中文图表标题 | 作用 |
| --- | --- | --- | --- |
| Fig. 1 | System model | 系统模型图 | 展示 CPU、分布式 AP、通信用户和低空目标 |
| Fig. 2 | AP association optimization flowchart | AP 匹配优化流程图 | 展示 BRM、波束优化和 GA 的迭代关系 |
| Fig. 3 | Deep neural network | 深度神经网络 | 展示位置到 LOS 概率的预测器 |
| Fig. 4 | Cooperation cluster model | 协作簇模型 | 展示 AP 与用户或目标的分簇关系 |
| Fig. 5 | GA flowchart | GA 流程框图 | 展示种群迭代过程 |
| Fig. 6 | Two-point crossover | 两点交叉 | 展示二进制 AP 编码的基因重组 |
| Fig. 7 | Overall satisfaction under different transmit powers | 不同发射功率下的综合满意度 | 比较 GA 匹配和最短路径匹配 |
| Fig. 8 | Difference between maximum and minimum satisfaction | 满意度最大值与最小值差异 | 检查 max-min 公平性 |
| Fig. 9 | Communication and sensing performance | 通信与感知性能对比 | 观察 MRT、RZF 和零空间投影的折中 |
| Fig. 10 | GA iterations | GA 迭代 | 展示初始匹配到最终协作簇的变化 |
| Table 1 | Satisfaction model parameters | 满意度模型仿真参数 | 给出通信速率、感知功率和 logistic 参数 |
| Table 2 | Genetic algorithm parameters | 遗传算法参数 | 给出种群、交叉、变异和岛屿设置 |

---

## 这篇文章与你的毕设的对应关系

| 文章中的模块 | 你的毕设可以对应为 |
| --- | --- |
| 多个分布式 AP | 多个协作无线节点或接入点 |
| AP-用户/目标匹配 | 选择哪些节点服务通信用户和感知目标 |
| 预测信道 | 已知 CSI、几何信道或位置驱动的 LOS 信道 |
| 通信波束 \(\mathbf w_{mu}\) | 面向通信用户的预编码向量 |
| 感知波束 \(\mathbf f_{mv}\) | 面向目标方向的发射波束 |
| 零空间投影 | 消除感知波束对通信用户的空间干扰 |
| MRT | 最大化单个目标接收功率的基线 |
| RZF | 在多用户干扰和噪声之间折中的通信基线 |
| 满意度函数 | 把速率和感知功率映射到同一尺度 |
| max-min 目标 | 保护最差通信用户或感知目标 |
| GA | 搜索离散 AP 协作关系 |
| BRM | 引入环境遮挡和 LOS 信息 |

建议先实现窄带、固定位置和已知 CSI 的版本，验证式（7）和式（8）的通信链路，再实现 MRT、RZF 和零空间投影，最后加入 AP 选择与 max-min 满意度。文章的 BRM 和 DNN 可以作为环境感知扩展。

---

## 参考文献

原文参考文献如下，保留英文书目信息，便于检索。编号与原文一致。

1. IMT-2030 Promotion Group. White paper: “Overall vision and potential key technologies of 6G.” China Internet, 2021, 6: 8–9.
2. LIU Fan, MASOUROS C, PETROPULU A P, et al. Joint radar and communication design: Applications, state-of-the-art, and the road ahead. IEEE Transactions on Communications, 2020, 68(6): 3834–3862. DOI: 10.1109/TCOMM.2020.2973976.
3. LIU Xiangnan, ZHANG Haijun, LONG Keping, et al. Proximal policy optimization-based transmit beamforming and phase-shift design in an IRS-aided ISAC system for the THz band. IEEE Journal on Selected Areas in Communications, 2022, 40(7): 2056–2069. DOI: 10.1109/JSAC.2022.3158696.
4. LIU Juan, LIU Wenjia, HOU Xiaolin, et al. An OFDM compatible sensing waveform design for 6G ISAC system. 2024 IEEE 29th Asia Pacific Conference on Communications, 2024: 71–76. DOI: 10.1109/APCC62576.2024.10767937.
5. CHENG Xiang, DUAN Dongliang, GAO Shijian, et al. Integrated sensing and communications for vehicular communication networks. IEEE Internet of Things Journal, 2022, 9(23): 23441–23451. DOI: 10.1109/JIOT.2022.3191386.
6. LIU Rang, LI Ming, LIU Qian. Joint space-time adaptive processing and beamforming design for cell-free ISAC systems. ICASSP 2025, 2025: 1–5. DOI: 10.1109/ICASSP49660.2025.10887688.
7. BJÖRNSON E, SANGUINETTI L. Cell-free versus cellular massive MIMO: What processing is needed for cell-free to win? IEEE SPAWC, 2019: 1–5. DOI: 10.1109/SPAWC.2019.8815488.
8. DEMIRHAN U, ALKHATEEB A. Learning beamforming in cell-free massive MIMO ISAC systems. IEEE SPAWC, 2024: 326–330. DOI: 10.1109/SPAWC60668.2024.10694569.
9. WANG Zihuan, WONG V W S. Cooperative ISAC for localization and velocity estimation using OFDM waveforms in cell-free MIMO systems. ICASSP 2025: 1–5. DOI: 10.1109/ICASSP49660.2025.10888115.
10. WANG Lifu, ZHANG Qi. Cell-free massive MIMO with UAV access points: UAV location optimization. IEEE/CIC ICCC, 2022: 262–267. DOI: 10.1109/ICCC55456.2022.9880734.
11. SHI Ke, DAI Zhuoyin, ZENG Yong. Dynamic AP association for UAV-centric aerial-ground communication with cell-free massive MIMO. ICCC AI, 2023: 139–144. DOI: 10.1109/CCCAI59026.2023.00033.
12. LIU Xiao, LIU Yuanwei, CHEN Yue. Reinforcement learning in multiple-UAV networks: Deployment and movement design. IEEE Transactions on Vehicular Technology, 2019, 68(8): 8036–8049. DOI: 10.1109/TVT.2019.2922849.
13. SAMIR M, SHARAFEDDINE S, ASSI C M. UAV trajectory planning for data collection from time-constrained IoT devices. IEEE Transactions on Wireless Communications, 2020, 19(1): 34–46. DOI: 10.1109/TWC.2019.2940447.
14. KUMAR N, SINGH S P, PRADHAN P M. Scalable cell-free massive MIMO systems with graph coloring based pilot assignment. WPMC, 2024: 1–6. DOI: 10.1109/WPMC63271.2024.10863435.
15. CHEN Junting, YATNALLI U, GESBERT D. Learning radio maps for UAV-aided wireless networks: A segmented regression approach. ICC, 2017: 1–6. DOI: 10.1109/ICC.2017.7997333.
16. ZENG Yong, XU Xiaoli. Toward environment-aware 6G communications via channel knowledge map. IEEE Wireless Communications, 2021, 28(3): 84–91. DOI: 10.1109/MWC.001.2000327.
17. YANG Bin, WANG Wei, ZHANG Wei. Cell-free massive MIMO beamforming based on radio map. ICC, 2024: 4506–4511. DOI: 10.1109/ICC51166.2024.10622568.
18. XIA Xiaochen, XU Kui, XIE Wei. Multiple aerial base station deployment and user association based on binary radio map. IEEE Internet of Things Journal, 2023, 10(19): 17206–17219. DOI: 10.1109/JIOT.2023.3272555.
19. CHEN Li, WANG Bin, CHEN Xiaohang, et al. Utility-based resource allocation for mixed traffic in wireless networks. INFOCOM Workshops, 2011: 91–96. DOI: 10.1109/INFCOMW.2011.5928944.
20. LEE K H, FISCHER I, WU Y H, et al. Evolving deeper LLM thinking. arXiv:2501.09891, 2025.
21. NGUYEN T, NGUYEN V D, NGUYEN H V, et al. Massive MIMO joint communications and sensing with MRT beamforming approach. IEEE Radar Conference, 2024: 1–6. DOI: 10.1109/RadarConf2458775.2024.10549340.
22. DEMIRHAN U, ALKHATEEB A. Cell-free joint sensing and communication MIMO: A max-min fair beamforming approach. Asilomar Conference on Signals, Systems, and Computers, 2023: 381–386. DOI: 10.1109/IEEECONF59524.2023.10477011.

---

## 阅读范围与核对说明

正文、英文摘要、主要公式、图表标题、算法逻辑、仿真设置和结论已按原文结构整理。公式（5）在 PDF 排版中存在矩阵符号紧贴的问题，文档通过式（6）和后续功率分配模型解释其物理含义。式（3）按论文写法保留，实际实现时需要检查 \(\mathbf H_m\) 的维度、矩阵秩和伪逆处理。图表使用原 PDF 页面渲染后的局部裁剪，便于在 Markdown 中对照阅读。
