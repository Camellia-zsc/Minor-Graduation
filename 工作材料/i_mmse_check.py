# -*- coding: utf-8 -*-
"""数值验证 I-MMSE 关系：dI/dsnr = (1/2) * MMSE（实信道）/ = MMSE（复信道，nats）

实信道： Y = sqrt(snr) X + N,  X = ±1 (BPSK),  N ~ N(0,1)
复信道： Y = sqrt(snr) X + N,  X = QPSK (|X|=1), N ~ CN(0,1)
"""
import numpy as np
from math import log, pi, sqrt


def real_bpsk(snr):
    a = sqrt(snr)
    y = np.linspace(-(a + 6), a + 6, 400001)
    gauss = lambda m: np.exp(-0.5 * (y - m) ** 2) / np.sqrt(2 * np.pi)
    p = 0.5 * gauss(a) + 0.5 * gauss(-a)
    info = np.trapezoid(-p * np.log(p + 1e-300), y) - 0.5 * log(2 * np.pi * np.e)
    mmse = 1 - np.trapezoid(p * np.tanh(a * y) ** 2, y)
    return info, mmse


def complex_qpsk(snr):
    a = sqrt(snr)
    lim = a + 5
    x = np.linspace(-lim, lim, 1201)
    X, Yg = np.meshgrid(x, x)
    pts = [(1, 1), (-1, 1), (-1, -1), (1, -1)]
    pts = [(px / sqrt(2), py / sqrt(2)) for px, py in pts]
    dens = np.zeros_like(X)
    num_x = np.zeros_like(X)
    num_y = np.zeros_like(X)
    den = np.zeros_like(X)
    for px, py in pts:
        w = np.exp(-((X - a * px) ** 2 + (Yg - a * py) ** 2))
        dens += w
        den += w
        num_x += w * px
        num_y += w * py
    p = dens / (4 * np.pi)
    dx = x[1] - x[0]
    h = -np.sum(p * np.log(p + 1e-300)) * dx * dx
    info = h - log(np.pi * np.e)
    ex, ey = num_x / den, num_y / den
    mmse = 1 - np.sum(p * (ex ** 2 + ey ** 2)) * dx * dx
    return info, mmse


def main():
    print("== 实信道 BPSK: dI/dsnr vs 0.5*MMSE ==")
    print(" snr(dB)   I(nats)   dI/dsnr  0.5*MMSE   ratio")
    for sdb in (0, 5, 10, 15, 20):
        snr = 10 ** (sdb / 10)
        h = snr * 1e-3
        i1, _ = real_bpsk(snr - h)
        i2, _ = real_bpsk(snr + h)
        _, mmse = real_bpsk(snr)
        d = (i2 - i1) / (2 * h)
        print(f"{sdb:7.0f} {i2:10.5f} {d:10.6f} {0.5*mmse:10.6f} {d/(0.5*mmse):8.4f}")

    print("\n== 复信道 QPSK (nats/复符号): dI/dsnr vs MMSE ==")
    print(" snr(dB)   I(nats)   dI/dsnr     MMSE    ratio")
    for sdb in (0, 5, 10, 15, 20):
        snr = 10 ** (sdb / 10)
        h = snr * 2e-3
        i1, _ = complex_qpsk(snr - h)
        i2, _ = complex_qpsk(snr + h)
        _, mmse = complex_qpsk(snr)
        d = (i2 - i1) / (2 * h)
        print(f"{sdb:7.0f} {i2:10.5f} {d:10.6f} {mmse:10.6f} {d/mmse:8.4f}")

    print("\n== 高斯信源手验（闭式）==")
    for sdb in (0, 10, 20):
        snr = 10 ** (sdb / 10)
        info = 0.5 * log(1 + snr)
        mmse = 1 / (1 + snr)
        print(f" snr={snr:6.1f}: I={info:.5f} nats, MMSE={mmse:.5f}, dI/dsnr={1/(2*(1+snr)):.5f} = 0.5*MMSE")


if __name__ == "__main__":
    main()
