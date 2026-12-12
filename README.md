# 辅修毕设 · 协作通感一体化联合波束成形

本仓库是本人**辅修毕业设计**的工作区，围绕"协作通感一体化（ISAC）系统的
通信感知联合波束成形设计"展开。

从 [MATLAB 运行指南](算法实现/README.md) 开始复现。另有 [算法与消融说明](算法实现/算法说明.md)、[Exp0 至 Exp27 逐图解读](算法实现/实验解读.md) 和[固定版本的开源项目核验记录](算法实现/references/README.md)。

## 目录

| 目录 | 内容 |
| --- | --- |
| [`算法实现/`](算法实现/) | 波束基线、OFDM 通信、测距测角、协作定位、联合设计、原始数据与验收脚本 |
| `毕设交付/` | 本地保存的十页精简稿、原六章长稿、英文科技论文节译和排版脚本 |
| [`产出/`](产出/) | 论文正文素材：核心文献的中英对照全文翻译与解读、公式推导、方案设计地图 |
| [`工作材料/`](工作材料/) | 中间材料：PDF 文本抽取、CRB 与 I-MMSE 关系的验证脚本 |
| [`文献/`](文献/) | 参考文献书目（原版 PDF 因版权未入库，见该目录 README） |
| [`系统文件/`](系统文件/) | 任务书、选题说明 |
| [`组会ppt/`](组会ppt/) | 组会汇报 PPT 及其生成、评审脚本 |
| [`assets/`](assets/) 和 [`lessons/`](lessons/) | 课上讲义（HTML + 样式） |
| 根目录 `*.py` | 文献解读件的生成与校验脚本（抽取、图注、章节、ID 一致性等） |

## 当前进展

正式数据覆盖 28 组实验。主场景使用三名用户、一个静止点目标、已知通信信道、带误差的目标先验、无杂波且可理想分离的本地回波。主要扫描每点 500 帧，最终复验每点 1000 帧。详细结果见 [CSV 和 MAT](算法实现/results/formal/) 与 [PNG 和 PDF](算法实现/figures/formal/)。

在固定 64 根天线和 4 W 总功率时，从单站到四站，平均 BER 从 10.66% 降至 4.64%。四站在大误差样本中表现更好，位置误差中位数略有上升。独立的联合设计实验中，联合搜索比固定 RZF+NSP 更常满足 0 dB 门限，却提高了平均 BER。定位 RMSE 差值的配对区间包含零。

加入有限星座误码约束、先验共享和角度重匹配后，另用 1000 帧复验。角度先验标准差为 10° 时，共享定位方案的 BER 为 4.59%，定位 RMSE 为 1.61 cm。相同接收机下，固定 RZF+NSP 为 4.81% 和 11.86 cm。仅共享先验便可达到 1.62 cm，位置风险目标相对共享能量目标的额外定位收益尚不明确。见[逐项统计](算法实现/results/formal/validation/exp26.csv)和[配对区间](算法实现/results/formal/validation/exp27.csv)。

![同一回波的距离重匹配](算法实现/figures/formal/research/replay_274.png)

## 复现方式

```matlab
cd('算法实现')
replay_frame()             % 复现第 274 帧的匹配失配
run_validation('quick')    % 运行新增接收机和波束比较
run_stage(2)               % 先试 OFDM 及 BER，写入 quick 目录
run_stage(6,'formal')      % 验收 Exp0 至 Exp21
run_research('formal','report')
run_validation('formal','report')
% run_thesis               % 从头重跑全部正式实验，耗时较长
```

主程序在 MATLAB R2023b 通过验证。独立上游复现和文档排版另有依赖。旧版 `run_quick`、`run_all` 仍只跑 Exp0 至 Exp6。

## 工具脚本

根目录的 Python 脚本用于维护 `产出/` 下的文献解读件：

| 脚本 | 作用 |
| --- | --- |
| `extract_pdfs.py` | 抽取 PDF 全文为分页文本 |
| `sections.py` `headings.py` `figcaps.py` `imgrects.py` | 解析章节结构、标题、图片题注与位置 |
| `build_reader_meta.py` `fix_source_map*.py` | 生成与修补 source map（原文锚点 ↔ 译文段落） |
| `check_ids.py` `verify_*.py` | 校验 ID 一致性、波束图映射与产出完整性 |

