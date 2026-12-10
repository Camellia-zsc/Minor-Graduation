# -*- coding: utf-8 -*-
"""为什么 beta = alpha * a^T(theta) * w ？——按物理过程逐阵元仿真来验证。

流程：阵元 n 发射 -> 各自按真实距离传播到目标 -> 目标散射（复系数 kappa）
      -> 各自按真实距离传播回阵元 m -> 匹配滤波（对齐到公共时延）-> 得到接收向量 r

若远场 + 窄带假设成立，应有 r = beta * a(theta) + n，beta = kappa/(4pi R)^2 * e^{-j4pi R/lambda} * (a^T w)。

运行： python beta_model_check.py
"""
import numpy as np

C = 299_792_458.0


def steering(N, theta, d_lambda=0.5):
    return np.exp(1j * 2 * np.pi * d_lambda * np.arange(N) * np.sin(theta))


def physical_echo(N, theta, R, fc=3e9, B=100e6, kappa=1.0, seed=1):
    """按真实几何逐阵元传播，返回匹配滤波后的接收向量 r（不含噪声）。"""
    lam = C / fc
    d = lam / 2
    a = steering(N, theta, d / lam)
    w = np.sqrt(1.0 / N) * np.conj(a)                 # 匹配发射，总功率 1
    pos = np.stack([np.arange(N) * d, np.zeros(N)], axis=1)
    P = np.array([R * np.sin(theta), R * np.cos(theta)])
    dist = np.linalg.norm(P - pos, axis=1)            # 阵元 -> 目标（单基地，往返相同）
    dsum = dist[:, None] + dist[None, :]              # 双程距离矩阵

    # 波形：带宽 B 的平坦谱（随机相位，便于看出只是包络对齐问题）
    fs, K = 4 * B, 16384
    f = np.fft.fftfreq(K, 1 / fs)
    Wf = np.zeros(K)
    Wf[np.abs(f) <= B / 2] = 1.0
    Es = Wf.sum()

    t0 = dsum.mean() / C                              # 公共匹配滤波对齐时刻
    D = dsum / C - t0                                 # 各 (k,m) 相对对齐时刻的残差
    acf = np.array([[np.sum(Wf * np.exp(-1j * 2 * np.pi * f * D[k, m]))
                     for m in range(N)] for k in range(N)])

    r = np.zeros(N, dtype=complex)
    for m in range(N):
        acc = 0.0
        for k in range(N):
            acc += (w[k]
                    / (4 * np.pi * dist[k]) / (4 * np.pi * dist[m])
                    * acf[k, m]
                    * np.exp(-1j * 2 * np.pi * fc * dsum[k, m] / C))
        r[m] = acc
    return r, Es, a, w, dist


def main():
    N, theta = 8, np.deg2rad(20.0)

    # ---- 1) 转置 vs 共轭转置：只有 a^T w 才是发射相干增益 ----
    a = steering(N, theta)
    w = np.sqrt(1.0 / N) * np.conj(a)
    print("== 1 发射增益：a^T w（发射）与 a^H w（接收匹配）不是一回事 ==")
    print(f"  |a^T w|^2 = {abs(a @ w)**2:8.4f}   <-- 应等于 N*P = {N}（Cauchy-Schwarz 上界）")
    print(f"  |a^H w|^2 = {abs(np.vdot(a, w))**2:8.4f}   <-- 若误用这个，比真实发射增益低 {10*np.log10(N/abs(np.vdot(a,w))**2):.1f} dB")

    # ---- 2) 物理仿真 -> 远场极限下 r 应正比于 a(theta) ----
    print("\n== 2 逐阵元物理仿真 vs 窄带远场模型 beta*a(theta) ==")
    print(f"{'R (m)':>8} {'残差 ||r-beta*a||/||beta*a||':>30} {'|beta|/|beta_pred|':>20} {'近场曲率相位 (rad)':>20}")
    for R in (50.0, 500.0, 5e3, 5e4):
        r, Es, a, w, dist = physical_echo(N, theta, R)
        beta_fit = np.vdot(a, r) / np.vdot(a, a)
        beta_pred = Es * (a @ w) / (4 * np.pi * dist.mean()) ** 2
        err = np.linalg.norm(r - beta_fit * a) / np.linalg.norm(beta_fit * a)
        lam = C / 3e9
        fresnel = 2 * np.pi / lam * ((N - 1) * lam / 2) ** 2 * np.cos(theta) ** 2 / (2 * R)
        print(f"{R:8.0f} {err:30.3e} {abs(beta_fit)/abs(beta_pred):20.6f} {fresnel:20.5f}")

    # ---- 3) beta 里的双程相位：目标移动 lambda/8 换半个相位周期 ----
    print("\n== 3 beta 的双程相位随目标位置快速变化（所以它必然未知） ==")
    lam = C / 3e9
    base = None
    for dR in (0, lam / 8, lam / 4, lam / 2):
        r, *_ = physical_echo(N, theta, 50.0 + dR)
        a2 = steering(N, theta)
        beta = np.vdot(a2, r) / np.vdot(a2, a2)
        if base is None:
            base = beta
        print(f"  Delta R = {dR*100:6.2f} cm  ->  angle(beta) - angle(beta0) = {np.degrees(np.angle(beta/base)):8.2f} deg"
              f"   （理论 4pi dR/lambda = {np.degrees(4*np.pi*dR/lam):8.2f} deg）")


if __name__ == "__main__":
    main()
