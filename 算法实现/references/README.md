# 上游项目与复现记录

2026 年 12 月 12 日在 MATLAB R2023b 中验证。版本固定到提交，不依赖会变化的默认分支。主仿真自行实现，只调用基础 MATLAB。原版比对为可选步骤，原作者脚本可能需要通信、相控阵、信号处理等额外产品。未把上游代码或依赖随项目再分发。

|本地目录|上游及固定提交|许可与依据|核对范围|
|---|---|---|---|
|`ofdm`|[YongzhiWu/OFDM_ISAC_simulator](https://github.com/YongzhiWu/OFDM_ISAC_simulator/tree/ef1bb08807ff71d70bd35d08cfc8fdc02d0ffae0)|MIT，Copyright 2022 YongzhiWu|`OFDM_ISAC_simulation.m` 的五抽头信道、CP、均衡与距离谱|
|`doa`|[morriswmz/doa-tools](https://github.com/morriswmz/doa-tools/tree/76c1cb7f365615d719fbb050c7ea52b616a28c33)|MIT，Copyright 2018 Mianzhi Wang|`array/ula_1d.m`、`estimator/music_1d.m`、侧射角与端射角换算|
|`isac`|[Demirhan 与 Alkhateeb 的官方实现](https://github.com/umut-demirhan/Cell-free-ISAC-beamforming/tree/c015e32d6b12049f8b0b84ef43a37e6a8e05da9e)|CC BY-NC-SA 4.0，非商业共享许可，见上游 README|`beam_matched_filter`、`beam_nulling`、`compute_sensing_SNR`|
|`book`|[Demir、Björnson 与 Sanguinetti 专著配套代码](https://github.com/emilbjornson/cell-free-book/tree/efe7d7f8be5d09ced9d5f02f4a51e8eacccc093f)|GPLv2，见 `code/functionComputeSE_downlink.m` 文件头|已知等效下行信道的 MR 频谱效率，含导频开销|

以规划时的 GitHub 项目页为准，四个项目均达到百星筛选线。学术依据分别包括 Schmidt 的 MUSIC 原文、Demirhan 等的 arXiv:2301.11328、Demir 等专著 DOI 10.1561/2000000109。Wu 仓库按软件引用，不把它称为同行评议论文。

## 运行比对

在项目外的同一目录下准备表中四个名称的仓库，并切换至给出的提交。验证目录可信且源码未改动后，在 `算法实现` 下运行下列命令。入口在内存中执行上游脚本的缩小算例。

```matlab
addpath('references')
check_upstream(fullfile(tempdir,'isac-ref-1212'))
```

|测试|本机结果|差异说明|
|---|---|---|
|MRT、严格 NSP 最大元素差|5.722e-17、2.559e-16|每站总功率 1，流数一致。原版用伪逆，本地用 SVD|
|单目标照射比绝对误差|0|上游标量取 10，本地参考噪声取 0.1|
|专著 MR 用户频谱效率最大差|1.11e-16|固定一组信道，协方差迹对齐瞬时范数平方，导频前因子 197/200，用户噪声 1|
|MUSIC 已知协方差|侧射 30°，本地端射 60°|16 元半波长 ULA。两套阵列导向矢量差低于 1e-10|
|条件角度 CRB|侧射 −45°、0°、30°、66° 四点相对方差误差均低于 1e-10|原版 `performance/crb_general_det_1d.m`，信号功率 2.5、噪声 0.8、256 个快拍，比较本地 `echo_bound` 的弧度标准差平方|
|原版 OFDM 通信|0、9、18 dB 对应 0.181569、0.0292206、0.00134786|24 帧，串行，原始按接收信号功率加噪|
|原版 OFDM 测距|−20、−10、0 dB 对应 0.0499125、0.0390189、0.0390189 m|12 帧，原版 30 GHz、960 kHz 间隔、30 m 目标，原样保留距离下标偏差|

本地系统使用相同的发射帧进行通信与感知，修改了载频、带宽、时延下标和噪声定义，加入多站阵列、双程损耗、带误差先验、位置融合与二维网格设计。缩小复现仅用于核对指定模块，未复现整书或原论文的全部图表，未运行 CVX 联合最优解。上游星数不作为数值正确性的证据。

## 新设计的研究边界

- [Xu 和 Zhang，2023](https://arxiv.org/abs/2312.13048) 讨论如何在目标位置有概率先验时优化感知下界与通信速率。其发射协方差优化用到了后验 CRB。本项目借鉴先验不确定性应当进入目标函数的思路。
- [Xia 等，2025](https://arxiv.org/abs/2510.04600) 在多接收终端系统中研究基于到达时间的定位下界和协同波束设计。[Cheng 等，2023](https://arxiv.org/abs/2307.05127) 讨论同步条件及跨站回波对检测的作用。本项目只处理可理想分离的单基地回波，采用加权极坐标量测转化到二维位置的信息近似。
- 本地增量包括 `qpsk_ber` 对有限星座干扰的条件枚举、`position_risk` 的九点积分与慢时间匹配损失、`rematch_delay` 基于已估角度的压缩回波重匹配、`screen_fusion` 的异常量测筛选。均独立实现。位置风险不是上述论文的完整 PCRB，网格搜索也没有全局最优性或学术首创性保证。
