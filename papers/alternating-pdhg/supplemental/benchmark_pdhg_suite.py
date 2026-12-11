#!/usr/bin/env python3
"""
Reproducible Real-World Benchmark Suite for 2-Step Alternating PDHG (Study 16)
=============================================================================
Compares:
  1. Chambolle-Pock (2011) Algorithm 3 (exact textbook strongly convex parameters)
  2. Standard PDHG (h = 1/L, theta = 1)
  3. Optimal Constant 1-Step PDHG (h = 1 + 2*mu, theta = 1/h^2)
  4. Arrow-Hurwicz (h = 2/L, theta = 0) — fast on smooth instances, DIVERGENT on worst-case non-smooth!
  5. 2-Step Alternating PDHG (OURS):
       h_0 = (mu + sqrt(1 + mu^2)) / L,  h_1 = 2 h_0,  theta_0 = 1 / (L^2 h_0^2),  theta_1 = 0
     (and at mu = 0: h = [1/L, 2/L], theta = [1, 0], ergodic weights [2, 1]).

Benchmarks (NumPy only, deterministic seeds, exact operator norms):
  B1. Elastic-Net Regression (non-smooth L1+L2 primal, mu in {0.20, 0.10, 0.05, 0.02})
  B2. Asymmetric Strongly Convex Elastic-Net (mu_f = 0.02, mu_g = 0.20; tests Theorem 2e rescaling!)
  B3. 2D Huber-TV Image Denoising (64x64 phantom, mu in {0.10, 0.05})
  B4. Strongly Convex Box-Constrained Saddle-Point Game (non-smooth primal & dual, mu = 0.05)
  B5. Linear Programming (mu = 0, PDLP-style adaptive restarts: dense k=50, sparse random, transport)
  B6. Explicit 2D 8-15-17 Half-Space Counterexample (mu = 0.05): Arrow-Hurwicz explodes, Alt-PDHG converges!
"""
from __future__ import annotations

import math
import time
import numpy as np


def cp2011_alg3_params(mu: float) -> tuple[float, float]:
    """Exact Chambolle-Pock (2011) Alg 3 fixed point: tau^2 * (1 + 2*mu*tau) = 1, th = 1/(1 + 2*mu*tau)."""
    tau = 1.0
    for _ in range(40):
        tau = (1.0 / (1.0 + 2.0 * mu * tau)) ** 0.5
    th = 1.0 / (1.0 + 2.0 * mu * tau)
    return tau, th


def alt_pdhg_params(mu: float) -> tuple[list[float], list[float]]:
    """Exact 2-Step Alternating PDHG parameters (clamped at s = 2 for mu > 1/(2*sqrt(2)))."""
    if 8.0 * mu * mu <= 1.0:
        h0 = mu + math.sqrt(1.0 + mu * mu)
    else:
        h0 = math.sqrt(2.0)
    return [h0, 2.0 * h0], [1.0 / (h0 * h0), 0.0]


def bench_elastic_net():
    print("=" * 88)
    print("B1. ELASTIC-NET REGRESSION (non-smooth L1 + L2 primal, L2 dual; n=160, m=100, ||K||=1)")
    print("    Target: ||z_k - z*||_2 <= 1e-8  (exact Euclidean distance to high-precision optimum)")
    print("=" * 88)
    rng = np.random.default_rng(42)
    m, n = 100, 160
    K = rng.standard_normal((m, n))
    U, s, Vt = np.linalg.svd(K, full_matrices=False)
    K = (U * np.geomspace(1.0, 0.05, len(s))) @ Vt  # ||K||_2 = 1.0 exactly
    x_true = np.zeros(n)
    x_true[:20] = rng.standard_normal(20)
    b = K @ x_true + 0.1 * rng.standard_normal(m)
    lam = 0.05

    for mu in [0.20, 0.10, 0.05, 0.02]:
        # High-precision reference solution
        xr, yr = np.zeros(n), np.zeros(m)
        for _ in range(25000):
            v = xr - 0.95 * (K.T @ yr)
            xn = np.sign(v) * np.maximum(0.0, np.abs(v) - 0.95 * lam) / (1.0 + 0.95 * mu)
            yr = (yr + 0.95 * (K @ (2.0 * xn - xr) - b)) / (1.0 + 0.95 * mu)
            xr = xn

        tau_cp, th_cp = cp2011_alg3_params(mu)
        hs_alt, ths_alt = alt_pdhg_params(mu)
        h_c1 = 1.0 + 2.0 * mu
        th_c1 = 1.0 / (h_c1 * h_c1)

        print(f"\n--- mu_f = mu_g = {mu:.2f} (kappa = {1.0/mu:.0f}) ---")
        cp_it = None
        configs = [
            (f"CP-2011 Alg 3 (h={tau_cp:.3f}, th={th_cp:.3f})", [tau_cp], [th_cp]),
            ("Std PDHG (h=1.000, th=1.000)", [1.0], [1.0]),
            (f"Opt-Const N=1 (h={h_c1:.3f}, th={th_c1:.3f})", [h_c1], [th_c1]),
        ]
        if abs(mu - 0.05) < 1e-12:
            configs.extend([
                ("He-Ma-Xu-Yuan / Li-Yan (h=sqrt(4/3), th=1)", [math.sqrt(4.0 / 3.0)], [1.0]),
                ("Banert-Upadhyaya-Giselsson (h=1.35, th=0.55)", [1.35], [0.55]),
            ])
        configs.append(("Alt-PDHG [h0,2h0]/[1/h0^2,0] (OURS)", hs_alt, ths_alt))
        for name, hs, ths in configs:
            x, y = np.zeros(n), np.zeros(m)
            hit = None
            for k in range(8000):
                h = hs[k % len(hs)]
                th = ths[k % len(ths)]
                v = x - h * (K.T @ y)
                xn = np.sign(v) * np.maximum(0.0, np.abs(v) - h * lam) / (1.0 + h * mu)
                xb = xn + th * (xn - x)
                yn = (y + h * (K @ xb - b)) / (1.0 + h * mu)
                x, y = xn, yn
                err = math.sqrt(float(np.sum((x - xr)**2) + np.sum((y - yr)**2)))
                if err <= 1e-8:
                    hit = k + 1
                    break
            if cp_it is None:
                cp_it = hit
            sp = f" ({cp_it / hit:.2f}x vs CP-2011)" if (cp_it and hit) else ""
            print(f"  {name:46s}: {str(hit):>5s} iters{sp}")
        if abs(mu - 0.05) < 1e-12:
            psi = 0.5 * (1.0 + math.sqrt(5.0))
            hg = math.sqrt(psi)
            x, z, y = np.zeros(n), np.zeros(n), np.zeros(m)
            hit = None
            for k in range(8000):
                z = ((psi - 1.0) / psi) * x + (1.0 / psi) * z
                v = z - hg * (K.T @ y)
                x = np.sign(v) * np.maximum(0.0, np.abs(v) - hg * lam) / (1.0 + hg * mu)
                y = (y + hg * (K @ x - b)) / (1.0 + hg * mu)
                err = math.sqrt(float(np.sum((x - xr)**2) + np.sum((y - yr)**2)))
                if err <= 1e-8:
                    hit = k + 1
                    break
            sp = f" ({cp_it / hit:.2f}x vs CP-2011)" if (cp_it and hit) else ""
            print(f"  {'GRPDA Chang-Yang (psi=phi, h=sqrt(phi))':46s}: {str(hit):>5s} iters{sp}")


def bench_asymmetric_sc():
    print("\n" + "=" * 88)
    print("B2. ASYMMETRIC STRONGLY CONVEX ELASTIC-NET (mu_f=0.02, mu_g=0.20, L=2.5; Theorem 2e)")
    print("=" * 88)
    rng = np.random.default_rng(99)
    m, n = 80, 120
    K = rng.standard_normal((m, n))
    K = K * (2.5 / np.linalg.norm(K, 2))  # ||K||_2 = L = 2.5
    L = 2.5
    mu_f, mu_g = 0.02, 0.20
    mu_t = math.sqrt(mu_f * mu_g) / L
    ratio = math.sqrt(mu_g / mu_f)  # sqrt(10)
    x_true = np.zeros(n); x_true[:15] = rng.standard_normal(15)
    b = K @ x_true + 0.1 * rng.standard_normal(m)
    lam = 0.05

    # Reference
    tau_r = 0.9 / L * ratio
    sig_r = 0.9 / L / ratio
    xr, yr = np.zeros(n), np.zeros(m)
    for _ in range(25000):
        v = xr - tau_r * (K.T @ yr)
        xn = np.sign(v) * np.maximum(0.0, np.abs(v) - tau_r * lam) / (1.0 + tau_r * mu_f)
        yr = (yr + sig_r * (K @ (2.0 * xn - xr) - b)) / (1.0 + sig_r * mu_g)
        xr = xn

    tau_cp_u, th_cp = cp2011_alg3_params(mu_t)
    hs_alt, ths_alt = alt_pdhg_params(mu_t)
    cp_it = None
    for name, hs, ths in [
        ("CP-2011 Alg 3 (rescaled)", [tau_cp_u], [th_cp]),
        ("Std PDHG (rescaled, h=1, th=1)", [1.0], [1.0]),
        ("Alt-PDHG (Theorem 2e rescaled, OURS)", hs_alt, ths_alt),
    ]:
        x, y = np.zeros(n), np.zeros(m)
        hit = None
        for k in range(10000):
            h = hs[k % len(hs)]
            th = ths[k % len(ths)]
            tau = (h / L) * ratio
            sig = (h / L) / ratio
            v = x - tau * (K.T @ y)
            xn = np.sign(v) * np.maximum(0.0, np.abs(v) - tau * lam) / (1.0 + tau * mu_f)
            xb = xn + th * (xn - x)
            yn = (y + sig * (K @ xb - b)) / (1.0 + sig * mu_g)
            x, y = xn, yn
            err = math.sqrt(float(np.sum((x - xr)**2) + np.sum((y - yr)**2)))
            if err <= 1e-8:
                hit = k + 1
                break
        if cp_it is None:
            cp_it = hit
        sp = f" ({cp_it / hit:.2f}x vs CP-2011)" if (cp_it and hit) else ""
        print(f"  {name:42s}: {str(hit):>5s} iters{sp}")


def bench_huber_tv_2d():
    print("\n" + "=" * 88)
    print("B3. 2D HUBER-TV IMAGE DENOISING (64x64 phantom, ||D||_2 = sqrt(8), normalized to L=1)")
    print("=" * 88)
    rng = np.random.default_rng(7)
    H, W = 64, 64
    img = np.zeros((H, W))
    img[10:54, 10:54] = 1.0
    img[22:42, 22:42] = 0.35
    noisy = img + 0.15 * rng.standard_normal((H, W))
    L = math.sqrt(8.0)

    def grad_op(x):
        gx = np.zeros_like(x); gy = np.zeros_like(x)
        gx[:-1, :] = (x[1:, :] - x[:-1, :]) / L
        gy[:, :-1] = (x[:, 1:] - x[:, :-1]) / L
        return gx, gy

    def div_op(px, py):
        out = np.zeros_like(px)
        out[:-1, :] -= px[:-1, :] / L
        out[1:, :] += px[:-1, :] / L
        out[:, :-1] -= py[:, :-1] / L
        out[:, 1:] += py[:, :-1] / L
        return out

    for mu in [0.10, 0.05]:
        lam = 0.15 / L
        xr = noisy.copy(); pxr = np.zeros((H, W)); pyr = np.zeros((H, W))
        for _ in range(8000):
            xn = (xr + 0.95 * mu * noisy - 0.95 * div_op(pxr, pyr)) / (1.0 + 0.95 * mu)
            gx, gy = grad_op(2.0 * xn - xr)
            tx = (pxr + 0.95 * gx) / (1.0 + 0.95 * mu)
            ty = (pyr + 0.95 * gy) / (1.0 + 0.95 * mu)
            nrm = np.maximum(1.0, np.sqrt(tx**2 + ty**2) / lam)
            pxr, pyr = tx / nrm, ty / nrm
            xr = xn

        tau_cp, th_cp = cp2011_alg3_params(mu)
        hs_alt, ths_alt = alt_pdhg_params(mu)
        h_c1 = 1.0 + 2.0 * mu
        th_c1 = 1.0 / (h_c1 * h_c1)

        print(f"\n--- 2D Huber-TV (64x64, mu_f = mu_g = {mu:.2f}; target ||z - z*|| <= 1e-8) ---")
        cp_it = None
        for name, hs, ths in [
            ("CP-2011 Alg 3", [tau_cp], [th_cp]),
            ("Std PDHG (h=1, th=1)", [1.0], [1.0]),
            ("Opt-Const N=1 (h=1+2mu, th=1/h^2)", [h_c1], [th_c1]),
            ("Alt-PDHG [h0,2h0]/[1/h0^2,0] (OURS)", hs_alt, ths_alt),
        ]:
            x = noisy.copy(); px = np.zeros((H, W)); py = np.zeros((H, W))
            hit = None
            for k in range(3000):
                h = hs[k % len(hs)]; th = ths[k % len(ths)]
                xn = (x + h * mu * noisy - h * div_op(px, py)) / (1.0 + h * mu)
                gx, gy = grad_op(xn + th * (xn - x))
                tx = (px + h * gx) / (1.0 + h * mu)
                ty = (py + h * gy) / (1.0 + h * mu)
                nrm = np.maximum(1.0, np.sqrt(tx**2 + ty**2) / lam)
                px, py = tx / nrm, ty / nrm
                x = xn
                err = math.sqrt(float(np.sum((x - xr)**2) + np.sum((px - pxr)**2) + np.sum((py - pyr)**2)))
                if err <= 1e-8:
                    hit = k + 1
                    break
            if cp_it is None:
                cp_it = hit
            sp = f" ({cp_it / hit:.2f}x vs CP-2011)" if (cp_it and hit) else ""
            print(f"  {name:42s}: {str(hit):>5s} iters{sp}")


def bench_box_game_and_counterexample():
    print("\n" + "=" * 88)
    print("B4. STRONGLY CONVEX BOX-CONSTRAINED BILINEAR GAME (mu=0.05, n=80, m=80, ||K||=1)")
    print("=" * 88)
    rng = np.random.default_rng(11)
    mu = 0.05
    m, n = 80, 80
    K = rng.standard_normal((m, n))
    K /= np.linalg.norm(K, 2)
    xc = rng.uniform(-2.0, 2.0, n)
    yc = rng.uniform(-2.0, 2.0, m)
    xr, yr = np.zeros(n), np.zeros(m)
    for _ in range(20000):
        xn = np.clip((xr + 0.95 * mu * xc - 0.95 * (K.T @ yr)) / (1.0 + 0.95 * mu), -1.0, 1.0)
        yr = np.clip((yr + 0.95 * mu * yc + 0.95 * (K @ (2.0 * xn - xr))) / (1.0 + 0.95 * mu), -1.0, 1.0)
        xr = xn

    tau_cp, th_cp = cp2011_alg3_params(mu)
    hs_alt, ths_alt = alt_pdhg_params(mu)
    cp_it = None
    for name, hs, ths in [
        ("CP-2011 Alg 3", [tau_cp], [th_cp]),
        ("Std PDHG (h=1, th=1)", [1.0], [1.0]),
        ("Alt-PDHG [h0,2h0]/[1/h0^2,0] (OURS)", hs_alt, ths_alt),
        ("Arrow-Hurwicz (h=2.2, th=0.0)", [2.2], [0.0]),
    ]:
        x, y = np.zeros(n), np.zeros(m)
        hit = None
        for k in range(3000):
            h = hs[k % len(hs)]; th = ths[k % len(ths)]
            xn = np.clip((x + h * mu * xc - h * (K.T @ y)) / (1.0 + h * mu), -1.0, 1.0)
            xb = xn + th * (xn - x)
            yn = np.clip((y + h * mu * yc + h * (K @ xb)) / (1.0 + h * mu), -1.0, 1.0)
            x, y = xn, yn
            err = math.sqrt(float(np.sum((x - xr)**2) + np.sum((y - yr)**2)))
            if err <= 1e-8:
                hit = k + 1; break
        if cp_it is None:
            cp_it = hit
        st = f"{hit:5d} iters ({cp_it/hit:.2f}x vs CP-2011)" if hit else f"FAILED (err={err:.2e})"
        print(f"  {name:42s}: {st}")

    print("\n" + "=" * 88)
    print("B5. EXPLICIT 2D 8-15-17 HALF-SPACE COUNTEREXAMPLE (mu = 0.05, ||K|| = 1; Theorem 4)")
    print("    f(x) = (mu/2)||x||^2 + I_{x1>=0},  g*(y) = (mu/2)||y||^2 + I_{y1>=0},  z0 = (0,1,0,1)")
    print("=" * 88)
    K2 = np.array([[8.0, -15.0], [15.0, 8.0]]) / 17.0
    for name, hs, ths in [
        ("CP-2011 Alg 3", [tau_cp], [th_cp]),
        ("Std PDHG (h=1, th=1)", [1.0], [1.0]),
        ("He-Ma-Xu-Yuan / Li-Yan (h=sqrt(4/3), th=1)", [math.sqrt(4.0 / 3.0)], [1.0]),
        ("Banert-Upadhyaya-Giselsson (h=1.35, th=0.55)", [1.35], [0.55]),
        ("Banert limit (h=1.41, th=0.505)", [1.41], [0.505]),
        ("Alt-PDHG [h0,2h0]/[1/h0^2,0] (OURS)", hs_alt, ths_alt),
        ("Arrow-Hurwicz (h=2.0, th=0.0)", [2.0], [0.0]),
    ]:
        x = np.array([0.0, 1.0]); y = np.array([0.0, 1.0])
        vals = {}
        for k in range(1, 301):
            h = hs[(k - 1) % len(hs)]; th = ths[(k - 1) % len(ths)]
            xn = (x - h * (K2.T @ y)) / (1.0 + h * mu); xn[0] = max(0.0, xn[0])
            xb = xn + th * (xn - x)
            yn = (y + h * (K2 @ xb)) / (1.0 + h * mu); yn[0] = max(0.0, yn[0])
            x, y = xn, yn
            if k in (60, 150, 300):
                vals[k] = math.sqrt(float(np.dot(x, x) + np.dot(y, y)))
        print(f"  {name:46s}: ||z_60||={vals[60]:.2e}  ||z_150||={vals[150]:.2e}  ||z_300||={vals[300]:.2e}")
    psi = 0.5 * (1.0 + math.sqrt(5.0)); hg = math.sqrt(psi)
    x = np.array([0.0, 1.0]); z = np.array([0.0, 1.0]); y = np.array([0.0, 1.0])
    vals = {}
    for k in range(1, 301):
        z = ((psi - 1.0) / psi) * x + (1.0 / psi) * z
        x = (z - hg * (K2.T @ y)) / (1.0 + hg * mu); x[0] = max(0.0, x[0])
        y = (y + hg * (K2 @ x)) / (1.0 + hg * mu); y[0] = max(0.0, y[0])
        if k in (60, 150, 300):
            vals[k] = math.sqrt(float(np.dot(x, x) + np.dot(y, y)))
    print(f"  {'GRPDA Chang-Yang (psi=phi, h=sqrt(phi))':46s}: ||z_60||={vals[60]:.2e}  ||z_150||={vals[150]:.2e}  ||z_300||={vals[300]:.2e}")


def bench_lps_mu0():
    print("\n" + "=" * 88)
    print("B6. REAL CONSTRAINED LINEAR PROGRAMS (mu = 0, Theorem 1: h=[1,2], th=[1,0], w=[2,1])")
    print("=" * 88)

    def make_lp(kind, seed=42):
        rng = np.random.default_rng(seed)
        if kind == "dense_k50":
            n, m = 120, 60
            A = rng.standard_normal((m, n))
            U, s, Vt = np.linalg.svd(A, full_matrices=False)
            A = (U * np.geomspace(1.0, 1.0 / 50.0, len(s))) @ Vt
        elif kind == "sparse_random":
            n, m = 200, 80
            A = rng.standard_normal((m, n)) * (rng.random((m, n)) < 0.15)
            A /= np.linalg.norm(A, 2)
        elif kind == "transport_lp":
            p, q = 10, 12
            n, m = p * q, p + q - 1
            A = np.zeros((m, n))
            for i in range(p):
                for j in range(q):
                    A[i, i * q + j] = 1.0
                    if j < q - 1:
                        A[p + j, i * q + j] = 1.0
            A /= np.linalg.norm(A, 2)
        x_star = np.zeros(n); x_star[:m] = rng.uniform(0.3, 2.0, m)
        y_star = rng.standard_normal(m)
        slack = np.zeros(n); slack[m:] = rng.uniform(0.1, 1.5, n - m)
        return A, A @ x_star, A.T @ y_star + slack

    def run_lp(A, b, c, hs, ths, ws, max_it=20000, tol=1e-6):
        m, n = A.shape
        x = np.zeros(n); y = np.zeros(m)
        xa = np.zeros(n); ya = np.zeros(m); wsum = 0.0
        best_r = 1e30; since = 0; K = len(hs)

        def kkt(xv, yv):
            pr = np.linalg.norm(A @ xv - b) / (1.0 + np.linalg.norm(b))
            dr = np.linalg.norm(np.minimum(0.0, c - A.T @ yv)) / (1.0 + np.linalg.norm(c))
            gap = abs(c @ xv - b @ yv) / (1.0 + abs(c @ xv) + abs(b @ yv))
            return max(pr, dr, gap)

        for k in range(max_it):
            h = hs[k % K]; th = ths[k % K]; w = ws[k % K]
            xn = np.maximum(0.0, x - h * (c - A.T @ y))
            xb = xn + th * (xn - x)
            yn = y + h * (b - A @ xb)
            x, y = xn, yn
            xa += w * x; ya += w * y; wsum += w
            since += 1
            if (k + 1) % 40 == 0:
                xavg, yavg = xa / wsum, ya / wsum
                rl = kkt(x, y); ra = kkt(xavg, yavg)
                rc = min(rl, ra)
                if rc <= tol:
                    return k + 1, rc
                if rc <= 0.2 * best_r or since >= 400:
                    if ra < rl:
                        x, y = xavg, yavg
                    best_r = rc; xa.fill(0.0); ya.fill(0.0); wsum = 0.0; since = 0
        return max_it, min(kkt(x, y), kkt(xa / wsum, ya / wsum))

    for kind in ["dense_k50", "sparse_random", "transport_lp"]:
        A, b, c = make_lp(kind, seed=42)
        it_std, r_std = run_lp(A, b, c, [0.99], [1.0], [1.0])
        it_alt, r_alt = run_lp(A, b, c, [0.99, 1.98], [1.0, 0.0], [2.0, 1.0])
        print(f"  {kind:15s} | Std PDLP: {it_std:5d} iters (KKT={r_std:.2e}) | "
              f"Alt-PDHG [1,2]/[1,0] w=[2,1]: {it_alt:5d} iters (KKT={r_alt:.2e})")


if __name__ == "__main__":
    t0 = time.time()
    bench_elastic_net()
    bench_asymmetric_sc()
    bench_huber_tv_2d()
    bench_box_game_and_counterexample()
    bench_lps_mu0()
    print(f"\nAll 6 benchmarks completed in {time.time() - t0:.2f}s.")
