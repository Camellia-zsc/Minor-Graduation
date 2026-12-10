# 文献

本目录存放本课题的参考文献。**出版社原版 PDF 未纳入 Git 仓库**
（本仓库为公开仓库，原版 PDF 涉及版权，故只在版本库中保留书目信息）。

本地仍保留完整的 PDF 与由其抽取的全文文本（`工作材料/pdf_text/`），
如需将其一并入库，执行：

```bash
git add -f 文献 工作材料/pdf_text
git commit -m "chore: add reference PDFs and extracted text"
git push
```

## 清单

| # | 文献 | 出处 | 在本课题中的作用 |
| --- | --- | --- | --- |
| 1 | F. Liu, Y. Cui, C. Masouros, J. Xu, T. X. Han, Y. C. Eldar, S. Buzzi, *"Integrated Sensing and Communications: Toward Dual-Functional Wireless Networks for 6G and Beyond"* | IEEE JSAC, Vol. 40, No. 6, pp. 1728–1767, Jun. 2022 | 通感一体化的领域全景与分类框架，见 `产出/02_Liu_2022_*` |
| 2 | 方志玉 等，*"面向 Cell-free 架构的联合通信感知一体化波束成形与接入点匹配优化"* | 2026 | **本课题的直接对标工作**：Cell-free 通感联合波束成形 + AP 匹配，其 MRT / RZF / 零空间投影三条基线已在 `算法实现/` 中复现，见 `产出/04_Fang_2026_*` |
| 3 | 刘凡 等，*"雷达通信频谱共享及一体化：综述与展望"* | 2020 | 零空间预编码的理论依据与适用性讨论，见 `产出/03_通信与阵列信号基础推导.md` |
| 4 | 林粤伟 等，*"通信感知一体化硬件设计——现状与展望"* | 2025 | 硬件实现约束（移相器恒模、射频链路数）的背景 |
| 5 | *"雷达通信一体化资源复用、波形共享和微波光子研究进展"* | — | 资源复用与波形共享的技术谱系 |

另外，算法实现过程中参考了两个公开代码库（未复制代码，仅对齐闭式解与指标口径）：

- [umut-demirhan/Cell-free-ISAC-beamforming](https://github.com/umut-demirhan/Cell-free-ISAC-beamforming) — arXiv:2301.11328 官方 MATLAB 代码，零空间投影与 RZF 的实现口径
- [emilbjornson/cell-free-book](https://github.com/emilbjornson/cell-free-book) — 《Foundations of User-Centric Cell-Free Massive MIMO》官方代码，per-AP RZF 的正则化系数取法

