# -*- coding: utf-8 -*-
"""Build the group-meeting deck from the XJTU template (step-by-step vector drawing)."""
import copy
import sys
from pathlib import Path

from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_SHAPE

sys.path.insert(0, str(Path(__file__).parent))
from deck_lib import *  # noqa

ROOT = Path(r"D:\辅修毕设\组会ppt")
TEMPLATE = ROOT / "辅修组会.pptx"
OUT = ROOT / "第一次组会汇报_协作通感一体化.pptx"
FIG12 = ROOT / "build" / "fig12.png"

W, H = 13.333, 7.5
LM, RM = 0.86, 12.47
CW = RM - LM

# tab geometry copied from the template section pages
TAB_X = {"工作目标": 3.60, "具体工作": 5.93, "后续规划": 8.24}
TAB_LABELS = ["工作目标", "具体工作", "后续规划"]


# ------------------------------------------------------------------ framework
def clone_slide(prs, src):
    new = prs.slides.add_slide(src.slide_layout)
    for shp in list(new.shapes):
        shp._element.getparent().remove(shp._element)
    for shp in src.shapes:
        new.shapes._spTree.append(copy.deepcopy(shp._element))
    return new


def page_frame(slide, num, tag, title, lead=None, lead_h=0.5):
    # section tag (top right)
    add_text(slide, 8.6, 1.06, RM - 8.6, 0.28, tag, size=9.5, color=BLUE_MID,
             align=PP_ALIGN.RIGHT, spc=120)
    # accent bar + title
    rect(slide, 0.64, 1.20, 0.075, 0.40, fill=BLUE)
    add_text(slide, LM, 1.14, 9.5, 0.52, title, size=24, bold=True, color=BLUE_DK,
             line=1.0)
    if lead:
        add_text(slide, LM, 1.82, 10.9, lead_h, lead, size=11, color=GRAY_MID,
                 line=1.4)
    # footer
    hline(slide, LM, 6.88, CW, color="E4E9F1", width=0.9)
    add_text(slide, LM, 6.98, 6.0, 0.24,
             "协作通感一体化系统通信感知联合波束成形设计 · 第一次组会汇报",
             size=8.5, color=GRAY_LT)
    add_text(slide, 10.9, 6.98, RM - 10.9, 0.24, "%02d / 07" % num, size=8.5,
             color=GRAY_LT, align=PP_ALIGN.RIGHT)


def set_active_tab(slide, active):
    """Move the dark tab highlight and recolour the three labels."""
    tab = None
    labels = {}
    for shp in slide.shapes:
        if shp.shape_type == 5 and shp.name == "六青原创高端设计":  # FREEFORM
            tab = shp
        elif shp.has_text_frame and shp.text_frame.text.strip() in TAB_LABELS:
            labels[shp.text_frame.text.strip()] = shp
    if tab is not None:
        tab.left = Inches(TAB_X[active])
    for name, shp in labels.items():
        # keep the centre, but give the label room so it never wraps
        centre = shp.left + shp.width / 2
        shp.width = Inches(1.98)
        shp.left = int(centre - Inches(0.99))
        shp.text_frame.word_wrap = False
        shp.text_frame.auto_size = None
        shp.text_frame.margin_left = 0
        shp.text_frame.margin_right = 0
        tf = shp.text_frame
        p = tf.paragraphs[0]
        for r in p.runs:
            r.font.name = FONT
            rPr = r.font._rPr
            for t in ("ea", "cs"):
                el = rPr.find("{%s}%s" % (A_NS, t))
                if el is not None:
                    el.set("typeface", FONT)
        col = WHITE if name == active else "595959"
        for r in p.runs:
            r.font.color.rgb = rgb(col)


# ------------------------------------------------------------------ slide 2
def slide_goals(slide):
    set_active_tab(slide, "工作目标")
    page_frame(
        slide, 2, "01  工作目标",
        "本周目标：先把坐标系立起来，再谈怎么实现",
        "任务书共 7 项任务、3 项提交物。本周先完成综述调研、理论准备与外文翻译三项基础工作，"
        "并排出可执行的仿真路线。")

    cards = [
        ("01", "读懂领域",
         "精读 Liu 等 2022 年 JSAC 综述（9 节、40 页），回答三个问题：ISAC 为什么现在做、"
         "融合难在哪、性能指标怎么量化。", BLUE),
        ("02", "打通表达",
         "完成任务书第 7 项的外文翻译（≥3000 字），沉淀 48 条中英术语表；"
         "术语先统一，论文才写得快。", BLUE_MID),
        ("03", "对齐课题",
         "把综述的方法学映射到“多节点协作 + 通信感知联合波束成形”，排出五步仿真路线与"
         "实验矩阵（节点数、SNR、方位、相位误差）。", BLUE_LT),
    ]
    cw, gap = 3.72, 0.22
    for i, (num, head, body, accent) in enumerate(cards):
        x = LM + i * (cw + gap)
        rrect(slide, x, 2.48, cw, 2.36, fill=WHITE, line="E1E7F0", radius=0.05)
        rect(slide, x, 2.48, cw, 0.055, fill=accent)
        add_text(slide, x + 0.30, 2.70, 0.9, 0.30, num, size=17, bold=True,
                 color=accent if accent != BLUE_LT else BLUE_MID)
        add_text(slide, x + 0.30, 3.10, cw - 0.6, 0.34, head, size=14.5, bold=True,
                 color=BLUE_DK)
        add_text(slide, x + 0.30, 3.52, cw - 0.58, 1.16, body, size=9.9, color=GRAY,
                 line=1.6)

    # deliverables band
    rrect(slide, LM, 5.12, CW, 1.30, fill=BLUE_TINT, radius=0.04)
    add_text(slide, LM + 0.34, 5.26, 4.0, 0.26, "本周期产出（可直接复用到开题与论文）",
             size=9.5, bold=True, color=BLUE, spc=60)
    outs = [
        ("领域知识库与术语表", "48 条中英对照 + 四篇中文综述要点"),
        ("主文献中英对照翻译", "全文逐段对照，远超 3000 字要求"),
        ("仿真实验矩阵", "6 组变量 · 4 类评价指标"),
        ("本次组会汇报", "框架认知 + 技术路线 + 下阶段计划"),
    ]
    ow = (CW - 0.68) / 4
    for i, (t, d) in enumerate(outs):
        x = LM + 0.34 + i * ow
        add_text(slide, x, 5.62, ow - 0.18, 0.24, t, size=10.5, bold=True, color=BLUE_DK)
        add_text(slide, x, 5.92, ow - 0.18, 0.44, d, size=8.8, color=GRAY_MID, line=1.35)
        if i:
            rect(slide, x - 0.16, 5.60, 0.008, 0.70, fill="CDD9E8")


# ------------------------------------------------------------------ slide 3
def slide_framework(slide):
    set_active_tab(slide, "具体工作")
    page_frame(
        slide, 3, "02  具体工作 · 1/3",
        "读出的骨架：需求 → 折中 → 设计 → 组网",
        "综述 9 节看似分散，其实只有一条因果链：需求牵引折中，折中约束设计，设计再交给网络化放大。")

    blocks = [
        ("01", "应用牵引", "Sec. II",
         "感知即服务、车联网 V2X、智能家居与工业物联网；产业与标准化同步推进。"),
        ("02", "性能折中", "Sec. III",
         "信息论极限（容量–失真）、物理层指标互换、空间自由度与跨层折中。"),
        ("03", "波形与波束", "Sec. IV–V",
         "时/频/空/码分非重叠 → SCD、CCD、JD 三类统一设计；收发联合处理。"),
        ("04", "网络化与互辅助", "Sec. VI–VII",
         "C-RAN 多节点、双基地与分布式感知、信息级/信号级融合；感知辅助通信。"),
    ]
    bw, gap = 2.77, 0.183
    for i, (num, head, sec, body) in enumerate(blocks):
        x = LM + i * (bw + gap)
        rrect(slide, x, 2.42, bw, 1.40, fill=BLUE_TINT, radius=0.05)
        add_text(slide, x + 0.20, 2.54, 0.42, 0.26, num, size=10, bold=True, color=BLUE_MID)
        add_text(slide, x + 0.62, 2.52, bw - 0.78, 0.28, head, size=12.5, bold=True, color=BLUE_DK)
        add_text(slide, x + 0.20, 2.83, bw - 0.38, 0.22, sec, size=8.2, color=GRAY_LT, spc=40)
        add_text(slide, x + 0.20, 3.08, bw - 0.36, 0.66, body, size=9, color=GRAY, line=1.4)
        if i < 3:
            arrow_right(slide, x + bw + 0.035, 2.97, 0.115, 0.22, color="B9CCE3")

    # three understandings
    cards = [
        ("理解 1", "折中绕不开，只能显式建模",
         "通信与感知共享功率、频谱、波形和空间自由度。“多加一个功能”并不能解决问题，"
         "必须把两类指标写进同一个约束与目标里。",
         "所以我的问题要写成带功率约束的 max–min，而不是“先通信、后感知”。"),
        ("理解 2", "偏好相反，恰好给协作留了空间",
         "通信想把多径与空间自由度用尽，感知却要抑杂波、挑观测几何。多节点提供更多“可选”自由度，"
         "让两种偏好各取所需。",
         "所以节点布局与目标方位必须是仿真变量，而不是固定参数。"),
        ("理解 3", "干扰可以变成观测",
         "网络化感知中，一个节点发射、另一个节点接收的回波同样携带目标信息——"
         "节点间干扰因此从“要消除的量”变成“协作增益的来源”。",
         "所以协作带来的不只是 SNR 增益，还改变了感知的观测几何。"),
    ]
    cw = 3.72
    for i, (tag, head, body, so) in enumerate(cards):
        x = LM + i * (cw + gap)
        rrect(slide, x, 3.98, cw, 2.36, fill=WHITE, line="E1E7F0", radius=0.05)
        rect(slide, x, 3.98, 0.055, 2.36, fill=BLUE)
        add_text(slide, x + 0.30, 4.12, 1.6, 0.24, tag, size=9, bold=True, color=BLUE_MID, spc=80)
        add_text(slide, x + 0.30, 4.38, cw - 0.56, 0.30, head, size=12.5, bold=True, color=BLUE_DK)
        add_text(slide, x + 0.30, 4.76, cw - 0.56, 0.86, body, size=9.5, color=GRAY, line=1.5)
        hline(slide, x + 0.30, 5.70, cw - 0.62, color="E1E7F0", width=0.75)
        add_text(slide, x + 0.30, 5.80, cw - 0.58, 0.46, so, size=9, color=BLUE_MID, line=1.4)

    # bottom takeaway
    rrect(slide, LM, 6.44, CW, 0.36, fill=BLUE_DK, radius=0.15)
    add_text(slide, LM + 0.24, 6.49, CW - 0.40, 0.26,
             "融合增益（共享资源、减少重复建设）＋ 协同增益（感知与通信相互辅助）"
             "  →  本课题正站在 ③×④ 的交叉处：多节点条件下的通信感知联合波束设计",
             size=9.8, color=WHITE)


# ------------------------------------------------------------------ slide 4
def slide_tradeoff(slide):
    set_active_tab(slide, "具体工作")
    page_frame(
        slide, 4, "02  具体工作 · 2/3",
        "折中必须量化：通信看速率与误码，感知看检测与估计",
        "综述第 III 节最关键的一句话是：SINR 同时连接两类指标。同一套功率与信道假设下，"
        "通信和感知可以被放进同一个目标函数。",
        lead_h=0.58)

    rows = [
        ("通信侧", BLUE,
         "可达速率 / 频谱效率 · BER、中断概率 · 用户 SINR", "衡量“信息送没送到”"),
        ("感知侧", ORANGE,
         "检测概率 P_D、虚警 P_FA · 测距/测角 RMSE、CRB · 波束增益", "衡量“目标看得清不清”"),
        ("共享资源", "6B7480",
         "发射功率、空域自由度、时频资源、波形 —— 折中的物理来源", "两边的共同预算"),
    ]
    y = 2.46
    for i, (head, col, body, note) in enumerate(rows):
        rrect(slide, LM, y, 5.46, 1.02, fill=BLUE_TINT if i < 2 else "F4F6F9", radius=0.06)
        rect(slide, LM, y, 0.05, 1.02, fill=col)
        add_text(slide, LM + 0.24, y + 0.13, 1.5, 0.26, head, size=11, bold=True, color=col)
        add_text(slide, LM + 1.62, y + 0.13, 1.9, 0.24, note, size=8.6, color=GRAY_LT,
                 align=PP_ALIGN.RIGHT)
        add_text(slide, LM + 0.24, y + 0.46, 5.0, 0.46, body, size=9.8, color=GRAY, line=1.35)
        y += 1.16

    # figure
    fw = 4.80
    fh = fw * 683.0 / 997.0
    fx, fy = 7.02, 2.40
    slide.shapes.add_picture(str(FIG12), Inches(fx), Inches(fy), Inches(fw), Inches(fh))
    rect(slide, fx - 0.04, fy - 0.04, fw + 0.08, fh + 0.08, fill=None, line="E1E7F0", line_w=0.75)
    add_text(slide, fx - 0.06, fy + fh + 0.06, fw + 0.34, 0.40,
             "联合设计（JD）下的折中曲线，每一点是一个可实现的（速率，检测）组合。"
             "Liu 等 2022, Fig. 12（N_t=16，雷达 SNR=−6 dB，P_FA=1e−7）",
             size=8.2, color=GRAY_MID, line=1.3)

    # model band
    rrect(slide, LM, 6.16, CW, 0.64, fill=BLUE_DK, radius=0.10)
    add_text(slide, LM + 0.26, 6.24, 1.30, 0.24, "我的建模", size=9.6, bold=True,
             color="9FC0E6", spc=60)
    box = textbox(slide, LM + 0.26, 6.48, CW - 0.5, 0.26)
    p = para(box.text_frame, first=True, line=1.0)
    it = dict(size=10.5, bold=True, color=WHITE, italic=True)
    sb = dict(size=7.5, bold=True, color=WHITE, italic=True, baseline=-25000)
    run(p, "x", **it)
    run(p, "m", **sb)
    run(p, " = w", **it)
    run(p, "m,c", **sb)
    run(p, "·s", **it)
    run(p, "c", **sb)
    run(p, " + w", **it)
    run(p, "m,s", **sb)
    run(p, "·s", **it)
    run(p, "s", **sb)
    run(p, "        max  min{ 通信满意度 , 感知满意度 }        s.t.  Σ", size=10.5, color=WHITE)
    run(p, "m", size=7.5, color=WHITE, baseline=-25000)
    run(p, "‖w", size=10.5, color=WHITE)
    run(p, "m", size=7.5, color=WHITE, baseline=-25000)
    run(p, "‖", size=10.5, color=WHITE)
    run(p, "2", size=7.5, color=WHITE, baseline=30000)
    run(p, " ≤ P", size=10.5, color=WHITE)
    run(p, "max", size=7.5, color=WHITE, baseline=-25000)
    run(p, "        通信波束与感知波束共用同一功率与信道，一起优化", size=8.6, color="9FC0E6")


# ------------------------------------------------------------------ slide 5
def slide_roadmap(slide):
    set_active_tab(slide, "具体工作")
    page_frame(
        slide, 5, "02  具体工作 · 3/3",
        "把任务书要求翻译成我自己的五步实现路线",
        "综述给方法论、任务书给交付物，中间的“实现顺序”必须自己排——否则一上手就去做联合优化，"
        "很容易连基线都没有。",
        lead_h=0.58)

    cols = [1.62, 2.10, 2.66]
    rows = [
        (None, "综述中的对应", "我的实现方式"),
        ("多节点协同收发建模", "网络化感知 / 分布式 C-RAN", "M 个节点、每节点 ULA、双基地回波"),
        ("通信感知联合波束设计", "联合设计 JD + 空间自由度", "联合设计 w_c 与 w_s，含功率与满意度约束"),
        ("Python 仿真平台", "波形设计 + 接收处理流程", "发射 → 信道 → 解调/回波 → 指标"),
        ("误码率 / 波束 / 测角", "通信指标 ↔ 感知指标（SINR）", "BER、速率、波束增益、测距测角 RMSE"),
        ("单节点与多节点对比", "融合增益 + 协同增益", "4 组变量扫描，与单节点基线对比"),
    ]
    tx, ty = LM, 2.44
    tbl_w = sum(cols)
    tshape = slide.shapes.add_table(len(rows), 3, Inches(tx), Inches(ty),
                                    Inches(tbl_w), Inches(0.44 + 0.72 * 5))
    set_no_style_table(tshape)
    table = tshape.table
    for i, w_ in enumerate(cols):
        table.columns[i].width = Inches(w_)
    table.rows[0].height = Inches(0.44)
    for r in range(1, len(rows)):
        table.rows[r].height = Inches(0.72)
    for r, row in enumerate(rows):
        for c, txt in enumerate(row):
            cell = table.cell(r, c)
            if r == 0:
                fill_cell(cell, BLUE_DK)
                if txt is None:
                    cell_text(cell, [
                        [("任务书要求", dict(size=9.4, bold=True, color=WHITE))],
                        [("第 1–6 项", dict(size=8.2, color="9FC0E6"))],
                    ])
                else:
                    cell_text(cell, [[(txt, dict(size=9.6, bold=True, color=WHITE))]])
            else:
                fill_cell(cell, WHITE if r % 2 else "F5F8FC")
                col = BLUE_DK if c == 0 else (BLUE_MID if c == 1 else GRAY)
                cell_text(cell, [[(txt, dict(size=9.4, color=col, bold=(c == 0)))]])

    add_text(slide, LM, 6.54, tbl_w, 0.26,
             "评价指标：BER、可达速率、波束增益、测距/测角 RMSE；基线为单节点方案",
             size=8.6, color=GRAY_MID)

    # right: five steps
    sx = 7.62
    steps = [
        ("S1", "单节点基线", "导向矢量 → 阵列方向图 → BER–SNR 曲线"),
        ("S2", "波束基线", "MRT / ZF / 零空间投影，先有可比的下界"),
        ("S3", "多节点非相干合并", "观察空间分集与布局带来的增益"),
        ("S4", "相干协作 + 联合优化", "相位对齐、功率分配、通信/感知权重扫描"),
        ("S5", "变量扫描出图", "节点数 1/2/4/8、SNR −5~25 dB、方位、相位误差"),
    ]
    y = 2.44
    for i, (sid, head, body) in enumerate(steps):
        rrect(slide, sx, y, RM - sx, 0.80, fill=BLUE_TINT if i % 2 == 0 else WHITE,
              line="E1E7F0", radius=0.06)
        number_badge(slide, sx + 0.16, y + 0.22, 0.36, sid, fill=BLUE if i < 4 else ORANGE,
                     size=8.5)
        add_text(slide, sx + 0.64, y + 0.10, RM - sx - 0.80, 0.26, head, size=10.5,
                 bold=True, color=BLUE_DK)
        add_text(slide, sx + 0.64, y + 0.40, RM - sx - 0.80, 0.30, body, size=8.6,
                 color=GRAY_MID)
        y += 0.86


# ------------------------------------------------------------------ slide 6
def slide_plan(slide):
    set_active_tab(slide, "后续规划")
    page_frame(
        slide, 6, "03  后续规划",
        "下一阶段：补齐四篇综述，同时让仿真先跑起来",
        "主文献解决“为什么”和“怎么建模”，其余四篇各有分工：两篇补共享与硬件，一篇补协作优化，"
        "一篇用来对齐同类工作的指标口径。",
        lead_h=0.58)

    papers = [
        ("刘凡 等", "雷达学报 2021", "雷达通信频谱共享及一体化：综述与展望",
         "RCC 与 DFRC 两条路径，先把“共存”和“一体化”的概念边界划清"),
        ("李轩 等", "信号处理 2023", "雷达通信一体化资源复用、波形共享和微波光子",
         "时/频/空/码/极化资源与共享波形，补“共享”的具体实现手段"),
        ("林粤伟 等", "电子与信息学报 2025", "通信感知一体化硬件设计——现状与展望",
         "IBFD、自干扰消除、PAPR 与同步误差，写进“模型假设与局限”"),
        ("方志玉 等", "电子与信息学报 2026", "面向 Cell-free 架构的联合通感波束成形与 AP 匹配",
         "满意度最大化 + SOCP，与毕设最接近，重点复现其优化思路"),
    ]
    y = 2.44
    for i, (auth, src, title, note) in enumerate(papers):
        rrect(slide, LM, y, 6.60, 0.82, fill=WHITE, line="E1E7F0", radius=0.05)
        rect(slide, LM, y, 0.05, 0.82, fill=BLUE if i < 3 else ORANGE)
        add_text(slide, LM + 0.24, y + 0.07, 3.9, 0.24,
                 "%s · %s" % (auth, src), size=8.8, bold=True, color=BLUE_MID)
        add_text(slide, LM + 0.24, y + 0.30, 6.1, 0.25, title, size=9.6, bold=True, color=BLUE_DK)
        add_text(slide, LM + 0.24, y + 0.55, 6.1, 0.24, note, size=8.4, color=GRAY_MID)
        y += 0.86

    # right: four phases
    px = 7.86
    phases = [
        ("12.02 – 12.08", "文献收口", "四篇综述各出一页卡片；翻译稿定稿（≥3000 字）"),
        ("12.09 – 12.15", "建模 + 基线", "写出模型章节；跑通单节点基线与 BER–SNR 曲线"),
        ("12.16 – 12.22", "协作 + 首批图", "多节点合并与联合权重，输出单 / 多节点对比图"),
        ("12.23 – 12.29", "小结 + 开题", "整理第二次组会材料；写出开题报告与论文提纲初稿"),
    ]
    y = 2.44
    for i, (date, head, body) in enumerate(phases):
        rrect(slide, px, y, RM - px, 0.82, fill=BLUE_TINT if i == 0 else "F5F8FC", radius=0.06)
        add_text(slide, px + 0.20, y + 0.09, 1.30, 0.24, date, size=8.4, color=BLUE_MID, spc=30)
        add_text(slide, px + 1.50, y + 0.08, RM - px - 1.70, 0.26, head, size=10, bold=True,
                 color=BLUE_DK)
        add_text(slide, px + 1.50, y + 0.35, RM - px - 1.70, 0.44, body, size=8.3, color=GRAY,
                 line=1.35)
        y += 0.86

    # questions band
    rrect(slide, LM, 6.02, CW, 0.74, fill="FFF4E8", line="F0D3B4", radius=0.08)
    add_text(slide, LM + 0.24, 6.11, 1.45, 0.24, "需要讨论 / 确认", size=8.8, bold=True,
             color=ORANGE, spc=40)
    add_text(slide, LM + 1.72, 6.10, CW - 2.0, 0.26,
             "感知指标取“目标方向波束增益”还是 CRLB / RMSE？　·　协作按相干还是非相干建模、相位误差怎么建模？",
             size=8.5, color="7A4A1E")
    add_text(slide, LM + 1.72, 6.40, CW - 2.0, 0.26,
             "优化用凸近似（SOCP / cvxpy）还是启发式？　·　是否把 OFDM 距离–多普勒处理纳入工作量？",
             size=8.5, color="7A4A1E")


NOTES = [
    "开场：本次汇报按“本周目标 — 具体工作 — 后续规划”三部分展开。重点是主文献 Liu 等 2022 年 "
    "IEEE JSAC 综述的研读结论，以及这篇综述和毕设任务书之间的对应关系。",

    "任务书一共 7 项任务、3 项提交物。本周不追求跑出仿真结果，而是先把领域坐标系立起来、把术语统一，"
    "并排出可执行的实现顺序。这一页的四项产出后面都能直接复用到开题报告和论文里。",

    "这是我读完全文后提炼的骨架：综述 9 节其实是一条因果链——需求牵引折中，折中约束设计，"
    "设计再交给网络化放大。下面三条是“理解”，尤其第二条：通信与感知对空间自由度的偏好相反，"
    "这正是多节点协作有价值的原因。",

    "折中必须落到指标上才可优化。综述第 III 节的关键一句是 SINR 同时连接通信与感知指标。"
    "图 12 的曲线说明：每一点速率都对应一个检测概率上限，这些点合起来就是我优化问题的解集。"
    "右下角是我准备采用的信号模型与优化目标形式。",

    "左表把任务书要求、综述概念和我自己的实现方式三列对齐；右侧 S1–S5 是动手顺序——"
    "先把基线跑通，再做相干协作与联合优化，避免一上手就做最难的。",

    "下阶段四周的安排。四篇综述各有分工：刘凡与李轩补“共享”，林粤伟补“硬件与同步”，"
    "方志玉的 Cell-free 工作与毕设最接近，重点复现其优化思路。最后一行是我目前不确定、"
    "需要老师指点的问题，主要是感知指标口径和协作假设。",

    "汇报结束，谢谢各位老师和同学，欢迎批评指正。",
]


# ------------------------------------------------------------------ cover
def fix_time_box(slide):
    for shp in slide.shapes:
        if shp.has_text_frame and "汇报时间" in shp.text_frame.text:
            shp.width = Inches(2.7)
            tf = shp.text_frame
            tf.word_wrap = False
            tf.auto_size = None
            tf.margin_left = 0
            tf.margin_right = 0


def edit_cover(slide):
    fix_time_box(slide)
    add_text(slide, 0.88, 3.68, 11.64, 0.40,
             "协作通感一体化系统通信感知联合波束成形设计", size=17.5, color="E6EEFA",
             align=PP_ALIGN.CENTER, spc=60)
    add_text(slide, 0.88, 4.18, 11.64, 0.28,
             "主文献：Liu et al., Integrated Sensing and Communications: "
             "Toward Dual-Functional Wireless Networks for 6G and Beyond, IEEE JSAC 2022",
             size=9.4, color="9FBEE0", align=PP_ALIGN.CENTER)


# ------------------------------------------------------------------ main
def main():
    prs = Presentation(str(TEMPLATE))

    cover = prs.slides[0]
    nav_src = prs.slides[1]
    closing = prs.slides[4]

    # build the five content pages from the template section page
    pages = []
    for _ in range(5):
        pages.append(clone_slide(prs, nav_src))

    # drop the untouched template pages (indices 1..3 are section/blank pages)
    sldIdLst = prs.slides._sldIdLst
    for idx in (3, 2, 1):
        rId = sldIdLst[idx].get("{http://schemas.openxmlformats.org/officeDocument/2006/relationships}id")
        prs.part.drop_rel(rId)
        sldIdLst.remove(sldIdLst[idx])

    # order: cover, 5 content pages, closing
    order = [0, 1, 2, 3, 4, 5, 6]
    ids = list(sldIdLst)
    closing_id = ids[1]      # after deletion: [cover, closing, p1..p5]
    new_ids = [ids[0]] + ids[2:] + [closing_id]
    for el in ids:
        sldIdLst.remove(el)
    for el in new_ids:
        sldIdLst.append(el)

    edit_cover(cover)
    fix_time_box(closing)
    slide_goals(prs.slides[1])
    slide_framework(prs.slides[2])
    slide_tradeoff(prs.slides[3])
    slide_roadmap(prs.slides[4])
    slide_plan(prs.slides[5])

    for slide, note in zip(prs.slides, NOTES):
        slide.notes_slide.notes_text_frame.text = note

    prs.save(str(OUT))
    print("saved", OUT, len(prs.slides._sldIdLst), "slides")


if __name__ == "__main__":
    main()
