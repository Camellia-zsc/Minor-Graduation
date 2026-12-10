# -*- coding: utf-8 -*-
"""数值校验：直接构造复高斯观测的 FIM 并求逆，与 03_CRB推导 中的闭式逐项比对。

运行： python crb_verify.py
输出： 各情形下 闭式 / 数值 的比值（应当 ≈ 1）
"""
import numpy as np

C0 = 299_792_458.0


# ---------------------------------------------------------------- 闭式
def crb_angle_closed(N, theta, snr, L=1, d_lambda=0.5):
    n = np.arange(N)
    k2 = (2 * np.pi * d_lambda * np.cos(theta)) ** 2
    proj = (n ** 2).sum() - (n.sum() ** 2) / N
    return 1.0 / (2.0 * snr * L * k2 * proj)


def crb_tau_closed(beta_rms, snr_energy):
    return 1.0 / (8 * np.pi ** 2 * beta_rms ** 2 * snr_energy)


# ---------------------------------------------------------------- 数值 FIM
def crb_angle_fim(N, theta, snr, L=1, d_lambda=0.5, phase=0.0):
    n = np.arange(N)
    a = np.exp(1j * 2 * np.pi * d_lambda * n * np.sin(theta))
    da = 1j * 2 * np.pi * d_lambda * n * np.cos(theta) * a
    beta = np.sqrt(snr) * np.exp(1j * phase)
    D = np.zeros((N * L, 3), dtype=complex)
    D[:, 0] = beta * np.tile(da, L)          # dtheta
    D[:, 1] = np.tile(a, L)                  # d Re(beta)
    D[:, 2] = 1j * np.tile(a, L)             # d Im(beta)
    F = 2 * np.real(D.conj().T @ D)          # sigma^2 = 1
    return np.linalg.inv(F)[0, 0]


def crb_tau_fim(s, sdot, snr):
    """s, sdot: 采样后的波形及其导数；snr=|beta|^2/sigma^2 (sigma^2=1)."""
    beta = np.sqrt(snr)
    D = np.column_stack([beta * sdot, s, 1j * s])
    F = 2 * np.real(D.conj().T @ D)
    return np.linalg.inv(F)[0, 0]


def main():
    print("== 1 测角 CRB：闭式 vs FIM 反演 ==")
    print(f"{'N':>3} {'theta':>6} {'d/lam':>6} {'L':>3} {'闭式':>12} {'数值':>12} {'ratio':>8}")
    for N in (4, 8, 16, 32):
        for th_deg in (0.0, 15.0, 40.0):
            for d_lam in (0.5, 0.4):
                for L in (1, 16):
                    th = np.deg2rad(th_deg)
                    snr = 10.0
                    cl = crb_angle_closed(N, th, snr, L=L, d_lambda=d_lam)
                    nu = crb_angle_fim(N, th, snr, L=L, d_lambda=d_lam, phase=0.9)
                    print(f"{N:3d} {th_deg:6.1f} {d_lam:6.2f} {L:3d} "
                          f"{cl:12.4e} {nu:12.4e} {nu/cl:8.5f}")

    print("\n== 2 测距 CRB：闭式 vs FIM 反演（高斯脉冲，未知复幅度） ==")
    K, fs = 1024, 8e6
    t = (np.arange(K) - K // 2) / fs
    sig_t = 40e-6
    s = np.exp(-t ** 2 / (2 * sig_t ** 2))
    sdot = -(t / sig_t ** 2) * s
    S = np.abs(np.fft.fft(s)) ** 2
    f = np.fft.fftfreq(K, 1 / fs)
    b2 = (S * f ** 2).sum() / S.sum()
    snr = 10.0
    snr_E = snr * np.sum(np.abs(s) ** 2)
    cl = crb_tau_closed(np.sqrt(b2), snr_E)
    nu = crb_tau_fim(s, sdot, snr)
    print(f"beta_rms={np.sqrt(b2)/1e3:.3f} kHz  闭式={cl:.5e}  数值={nu:.5e}  ratio={nu/cl:.5f}")

    print("\n== 3 多节点定位 CRB（目标在圆心，M 个节点均匀分布） ==")
    R, sig_th = 50.0, np.deg2rad(0.1)
    for M in (3, 4, 6, 8):
        F = np.zeros((2, 2))
        for m in range(M):
            ang = 2 * np.pi * m / M
            u = -np.array([np.cos(ang), np.sin(ang)])       # 节点 -> 目标
            J = np.array([-u[1], u[0]]) / R
            F += np.outer(J, J) / sig_th ** 2
        C = np.linalg.inv(F)
        print(f"M={M}: rms={np.sqrt(np.trace(C))*100:.2f} cm "
              f"(理论 2R sigma/sqrt(M) = {2*R*sig_th/np.sqrt(M)*100:.2f} cm)")

    # 单节点：FIM 秩亏 -> 只能定横向
    ang = 0.0
    u = -np.array([1.0, 0.0])
    J = np.array([-u[1], u[0]]) / R
    F1 = np.outer(J, J) / sig_th ** 2
    print(f"M=1: rank={np.linalg.matrix_rank(F1)} (秩亏，沿视线方向不可辨) "
          f"横向 sigma={np.sqrt(1/F1[1,1])*100:.2f} cm")


if __name__ == "__main__":
    main()
