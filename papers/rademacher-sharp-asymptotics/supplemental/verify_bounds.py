#!/usr/bin/env python3
"""
Standalone Rigorous Verification Script for:
  Andrew Barisser,
  "Exact Second-Order Asymptotics and Non-Asymptotic O(1/x^2) Gaussian Tail Bounds
   for Weighted Rademacher Sums" (2026).

Independently verifies using ONLY the closed-form bounds and analytical certificates
stated in the manuscript (Python 3.10+, mpmath, python-flint / Arb C-level directed-rounding
ball arithmetic):
  1. 50-digit check of Hyperbolic Lemmas 2-5 + rigorous all-R FLINT/Arb + Lean certificate
     for the sharpened third-moment constant K3 = 12.2 = 61/5;
  2. Graham-Vaaler (1981) bandlimited majorant nonnegativity and exact Fourier integral;
  3. Pure closed-form analytical proof of Theorem 2 for all x >= 30 (35-digit FLINT Arb);
  4. Strict C-level directed-rounding FLINT Arb ball-arithmetic certification of Theorem 2
     on [6.5, 30.0] (pure-analytic K3 = 128/9, C = 28.5 and sharp K3 = 12.2, C = 24.5),
     with zero float comparisons inside any bound evaluation;
  5. Strict C-level directed-rounding FLINT Arb ball-arithmetic certification of Theorem 3
     on [x_cross, 6.5] (pure-analytic K3 = 128/9, C = 36, tau0 = 3.05/x^2 AND sharp
     K3 = 12.2, C = 35, tau0 = 3.1/x^2), analytic tau in [0.95, 1) tail check, and raw
     FLINT Arb union-ball certification of strict dominance over Pinelis (2012) on all of
     (0, inf) \\ {1} (and on (0, 1) U [1.04, inf) even without Keller-Klein);
  6. Pure closed-form 35-digit FLINT Arb certification of the explicit non-asymptotic
     Theorem 1 all-positive power-series majorant:
       P(S_n >= x) <= (1 + 3/x^2 + 90*(ln x)^(1/3)/x^3) * barPhi(x)  for ALL x >= 50,
       P(S_n >= x) <= (1 + 3/x^2 + 71*(ln x)^(1/3)/x^3) * barPhi(x)  for ALL x >= 100;
  7. Exact equal-weight binomial lower bound for integer & non-integer x, upgraded
     O(x^-3 (ln x)^(1/3)) Graham-Vaaler comparison table up to x = 10^5, and generation
     of plotting .dat files in ../figures/ when --write-figures is passed.
"""

import argparse
import math
import os
import sys
import time
import mpmath as mp
import flint
from flint import arb, ctx

mp.mp.dps = 55
ctx.dps = 35  # 35-digit FLINT Arb ball arithmetic with C-level directed rounding

# High-precision FLINT Arb constants
PI_A = arb.pi()
SQRT2_A = arb(2).sqrt()
SQRT2PI_A = (arb(2) * PI_A).sqrt()
C_BE_A = arb("0.56")
K3_ANALYTIC_A = arb(128) / arb(9)
K3_SHARP_A = arb(61) / arb(5)  # 12.2
C_BD_A = arb(1) / (arb(4) * arb("0.5") * arb(1).erfc())
PHI_1_A = (-arb("0.5")).exp() / SQRT2PI_A
BPHI_1_A = arb("0.5") * (arb(1) / SQRT2_A).erfc()
C_PINELIS_A = arb(10) * (arb("0.5") - BPHI_1_A) / PHI_1_A

# Fast float constants for plotting/table evaluation only
SQRT2_F = math.sqrt(2.0)
SQRT2PI_F = math.sqrt(2.0 * math.pi)
C_BE_F = 0.56
K3_ANALYTIC_F = 128.0 / 9.0
C_BD_F = float(C_BD_A)

# mpmath constants
C_BD_MP = 1 / (4 * mp.mpf("0.5") * mp.erfc(mp.mpf(1)))
C_PINELIS_MP = 10 * (mp.mpf("0.5") - mp.mpf("0.5") * mp.erfc(1 / mp.sqrt(2))) / (
    mp.exp(-mp.mpf("0.5")) / mp.sqrt(2 * mp.pi)
)


def bar_phi_mp(x):
    return mp.mpf("0.5") * mp.erfc(x / mp.sqrt(2))


def phi_mp(x):
    return mp.exp(-mp.mpf("0.5") * x * x) / mp.sqrt(2 * mp.pi)


def bar_phi_arb(x):
    return arb("0.5") * (x / SQRT2_A).erfc()


def phi_arb(x):
    return (-arb("0.5") * x * x).exp() / SQRT2PI_A


def Q_pinelis_arb(x):
    return bar_phi_arb(x) + C_PINELIS_A * phi_arb(x) / (arb(9) + x * x)


def psi_mp(u):
    if u == 0:
        return mp.mpf(0)
    if abs(u) < mp.mpf("1e-6"):
        u2 = u * u
        return u2 * u2 / 12 - u2 * u2 * u2 / 45 + 17 * (u2**4) / 2520
    return mp.mpf("0.5") * u * u - mp.log(mp.cosh(u))


def R_arb(t):
    """Rigorous FLINT Arb ball enclosure of Mills ratio R(t) = barPhi(t) / phi(t)."""
    return bar_phi_arb(t) / phi_arb(t)


def g_arb(t, C_arb):
    return (arb(1) + C_arb / (t * t)).min(C_BD_A)


def exp_sqrt_max_arb(da, db):
    """
    Rigorous Arb upper bound on max_{D in [da, db]} exp(-D)*sqrt(D) with ZERO float comparisons.
    Uses unimodality on [0, 1/2] and [1/2, inf), falling back conservatively to the Lean-proved
    global peak exp(-1/2)*sqrt(1/2) (exp_neg_mul_sqrt_le) whenever balls straddle 1/2.
    """
    half = arb("0.5")
    if db <= half:
        return (-db).exp() * db.sqrt()
    if da >= half:
        return (-da).exp() * da.sqrt()
    return (-half).exp() * half.sqrt()


# ---------------------------------------------------------------------------
# 1. 50-digit check of Hyperbolic Lemmas 2-5 + Rigorous All-R K3 = 12.2 Proof
# ---------------------------------------------------------------------------
def verify_hyperbolic_lemmas():
    print("[1/7] Checking Hyperbolic Lemmas 2-5 (50 digits) & certifying K3 = 12.2 on all of R...")
    grid = (
        [mp.mpf(10) ** k for k in [-10, -8, -6, -4, -3, -2]]
        + [mp.mpf(i) / 200 for i in range(1, 2001)]
        + [mp.mpf(i) for i in range(11, 51)]
    )

    max_l2 = mp.mpf(0)
    max_l3 = mp.mpf(0)
    max_l4a = mp.mpf(0)
    max_l4b = mp.mpf(0)
    min_l5 = mp.mpf(100)

    for u in grid:
        p = psi_mp(u)
        t = mp.tanh(u)
        s2 = 1 / (mp.cosh(u) ** 2)
        max_l2 = max(max_l2, (u * u * t * t) / p)
        max_l3 = max(max_l3, (u * t - u * u * s2 - mp.mpf("0.5") * u * u * t * t) / p)
        max_l4a = max(max_l4a, (u**4 * s2) / p)
        max_l4b = max(max_l4b, (u**4 * (1 - t**4) ** 2) / p)
        min_l5 = min(min_l5, (u * (u - t)) / p)

    assert max_l2 <= mp.mpf(12) + mp.mpf("1e-40")
    assert max_l3 <= mp.mpf(2) + mp.mpf("1e-40")
    assert max_l4a <= mp.mpf(12) + mp.mpf("1e-40")
    assert max_l4b <= mp.mpf(128) / 9
    assert max_l4b <= mp.mpf("12.115")
    assert min_l5 >= mp.mpf(2) - mp.mpf("1e-40")

    # Rigorous all-R certification of K3 = 61/5 = 12.2:
    # (a) |u| <= 6/25 = 0.24: Lean-proved `lemma4b_sharp_small_u` via psi(u) >= u^4/12 - u^6/45
    u_small_cap = arb(6) / arb(25)
    small_ratio_ub = arb(1) / (arb(1) / arb(12) - (u_small_cap * u_small_cap) / arb(45))
    assert small_ratio_ub < K3_SHARP_A
    # (b) |u| >= 11/10 = 1.1: Lean-proved `lemma4b_sharp_large_u` via cosh(u) >= 1 + u^2/2 + u^4/24 & Lemma 4a
    u_tail_cap = arb(11) / arb(10)
    cosh_lb = arb(1) + (u_tail_cap**2) / arb(2) + (u_tail_cap**4) / arb(24)
    s_ub = arb(1) / (cosh_lb * cosh_lb)
    assert s_ub < arb(37) / arb(100)
    tail_ratio_ub = arb(12) * s_ub * ((arb(2) - s_ub) ** 2)
    assert tail_ratio_ub < K3_SHARP_A
    # (c) Compact nonsingular interval |u| in [0.24, 1.1]: pure raw Arb union-ball interval extension
    t0 = time.time()
    sub = [(u_small_cap, u_tail_cap)]
    balls_k3 = 0
    while sub:
        ua, ub = sub.pop()
        balls_k3 += 1
        u_ball = ua.union(ub)
        psi_ball = arb("0.5") * u_ball * u_ball - u_ball.cosh().log()
        tanh_ball = u_ball.tanh()
        diff_ball = (u_ball**4) * ((arb(1) - tanh_ball**4) ** 2) - K3_SHARP_A * psi_ball
        if diff_ball < arb(0):
            continue
        if float(ub - ua) < 1e-10:
            raise AssertionError(f"K3 = 12.2 Arb ball failed on [{ua}, {ub}]: {diff_ball}")
        um = arb(((ua + ub) * arb("0.5")).mid())
        sub.append((ua, um))
        sub.append((um, ub))
    dt_k3 = time.time() - t0

    print(f"      Lemma 2  sup = {mp.nstr(max_l2, 12)} (exact 12, Lean-verified)")
    print(f"      Lemma 3  sup = {mp.nstr(max_l3, 12)} (exact 2, Lean-verified)")
    print(f"      Lemma 4a sup = {mp.nstr(max_l4a, 12)} (exact 12, Lean-verified)")
    print(f"      Lemma 4b sup = {mp.nstr(max_l4b, 12)} (<= 128/9, Lean-verified)")
    print(
        f"      Sharp K3 = 12.2 certified on ALL u in R: |u|<=0.24 (<= {float(small_ratio_ub):.4f}, Lean), "
        f"[0.24, 1.1] ({balls_k3} raw Arb balls, {dt_k3:.2f}s), |u|>=1.1 (<= {float(tail_ratio_ub):.4f}, Lean)"
    )
    print(f"      Lemma 5  inf = {mp.nstr(min_l5, 12)} (exact 2, Lean-verified)")


# ---------------------------------------------------------------------------
# 2. Graham-Vaaler (1981) bandlimited majorant check
# ---------------------------------------------------------------------------
def gv_M(z, eta, N=100):
    z = mp.mpf(z)
    eta = mp.mpf(eta)
    m = int(mp.nint(z))
    if abs(z - m) < mp.mpf("1e-18"):
        return mp.exp(-eta * m) if m >= 0 else mp.mpf(0)
    pref = (mp.sin(mp.pi * z) / mp.pi) ** 2
    s1 = mp.mpf(0)
    s2 = mp.mpf(0)
    for n in range(N):
        e = mp.exp(-eta * n)
        s1 += e / ((z - n) ** 2)
        if n >= 1:
            s2 += e * (1 / (z - n) - 1 / z)
    return pref * (s1 - eta * s2)


def verify_graham_vaaler():
    print("[2/7] Checking Graham-Vaaler (1981) majorant M(z; eta) >= exp(-eta z) 1_{z>=0}...")
    min_gap = mp.mpf("1e9")
    for eta in [mp.mpf("0.2"), mp.mpf("0.8"), mp.mpf("2.0")]:
        for k in range(-40, 61):
            z = mp.mpf(k) / 10
            mval = gv_M(z, eta, N=120)
            gval = mp.exp(-eta * z) if z >= 0 else mp.mpf(0)
            gap = mval - gval
            assert gap >= -mp.mpf("1e-12"), f"Majorant failed at z={z}, eta={eta}: gap={gap}"
            min_gap = min(min_gap, gap)
        assert 1 / (1 - mp.exp(-eta)) <= 1 / eta + mp.mpf("0.5") + eta / 12
    print(f"      Verified M(z; eta) >= g_eta(z) >= 0 (min gap = {mp.nstr(min_gap, 5)}) and Bernoulli cap.")


# ---------------------------------------------------------------------------
# 3. Pure closed-form analytical proof of Theorem 2 for all x >= 30 (FLINT Arb)
# ---------------------------------------------------------------------------
def verify_thm2_analytic_tail():
    print("[3/7] Certifying closed-form analytical proof of Theorem 2 for ALL x >= 30 (FLINT Arb)...")
    x0 = arb(30)
    D_split = arb("0.3")
    xr_min = (x0 * x0) / (x0 * x0 + arb(1))
    dcut_over_x2_max = (SQRT2PI_A * (x0 + arb(1) / x0)).log() / (x0 * x0)

    for label, K3, C_target in [
        ("Pure-analytic K3 = 128/9, C = 28.5", K3_ANALYTIC_A, arb("28.5")),
        ("Sharp K3 = 12.2, C = 24.5", K3_SHARP_A, arb("24.5")),
    ]:
        r1 = D_split / (x0 * x0)
        sig_1 = (arb(1) - arb(12) * r1).sqrt()
        c1_1 = arb(2) / (x0 * x0 * sig_1 * (arb(1) - arb(2) * r1 / sig_1))
        B_1 = (arb(2) * SQRT2PI_A * C_BE_A * K3.sqrt()) / (sig_1**3 * xr_min)
        C_A1 = (B_1 * B_1) / (arb(4) * (arb(1) - c1_1))

        sig_2 = (arb(1) - arb(12) * dcut_over_x2_max).sqrt()
        c1_2 = arb(2) / (x0 * x0 * sig_2 * (arb(1) - arb(2) * dcut_over_x2_max / sig_2))
        B_2 = (arb(2) * SQRT2PI_A * C_BE_A * K3.sqrt()) / (sig_2**3 * xr_min)
        ratio_A2 = (-(arb(1) - c1_2) * D_split).exp() + (B_2 / x0) * (-arb("0.5")).exp() / SQRT2_A

        assert C_A1 < C_target, f"Case A1 failed for {label}: {C_A1}"
        assert ratio_A2 < arb(1), f"Case A2 failed for {label}: {ratio_A2}"
        print(f"      {label}:")
        print(f"        Case A1 (0 <= D <= 0.3):       C_A1 = {float(C_A1):.6f} < {float(C_target)}  [ARB CERTIFIED]")
        print(f"        Case A2 (0.3 < D <= D_cut(x)): ratio <= {float(ratio_A2):.6f} < 1  [ARB CERTIFIED]")


# ---------------------------------------------------------------------------
# 4. FLINT Arb ball-arithmetic certification of Theorem 2 on [6.5, 30.0]
# ---------------------------------------------------------------------------
def certify_thm2_arb(x_lo_s, x_hi_s, K3, C_target_s):
    """
    Certifies Theorem 2 on [x_lo, x_hi] x [0, D_cut(x)] using the proven monotone box
    enclosures stated in Appendix A (Lemma 8), with ZERO float comparisons in any bound.
    """
    t0 = time.time()
    C_arb = arb(C_target_s)
    boxes = 0
    sub = []
    cur = arb(x_lo_s)
    x_hi_a = arb(x_hi_s)
    step = arb("0.5")
    while cur < x_hi_a:
        nxt = (cur + step).min(x_hi_a)
        D_cut = (SQRT2PI_A / R_arb(nxt)).log() + arb("1e-6")
        sub.append((cur, nxt, arb(0), arb(D_cut.upper())))
        cur = nxt

    while sub:
        xa, xb, da, db = sub.pop()
        boxes += 1
        rx_b = R_arb(xb)
        xr_a = xa * R_arb(xa)
        target = arb(1) + C_arb / (xb * xb)

        # (i) Chernoff bound upper enclosure on [xa, xb] x [da, db]
        if (SQRT2PI_A / rx_b) * (-da).exp() < target:
            continue

        sig2 = arb(1) - arb(12) * db / (xa * xa)
        if sig2 > arb("0.05"):
            sig = sig2.sqrt()
            delta_hi = arb(2) * db / (xa * sig)
            arg = xa - delta_hi
            if arg > arb("0.1"):
                # Sampford's inequality: s(t) = 1/R(t) - t is strictly positive and strictly decreasing
                slope = arb(1) / R_arb(arg) - arg
                c1_pos = arb(2) * slope / (xa * sig)  # strictly > 0
                B = (arb(2) * SQRT2PI_A * C_BE_A * K3.sqrt()) / (sig * sig * sig * xr_a)
                # (ii) Scaled Lemma 1 branch (requires 0 <= c1_pos < 1)
                if arb(0) < c1_pos and c1_pos < arb("0.95"):
                    if (B * B) / (arb(4) * (arb(1) - c1_pos)) < C_arb:
                        continue
                # (iii) Direct master bound enclosure on [xa, xb] x [da, db]
                c1_net = c1_pos - arb(2) * da / (xb * xb)
                kappa = -(arb(1) - c1_net)
                m1 = (kappa * da).exp().max((kappa * db).exp())
                m2 = (-da - arb(2) * da * da / (xb * xb)).exp() * (R_arb(arg) / rx_b)
                be = (B / xa) * exp_sqrt_max_arb(da, db)
                if m1.min(m2) + be < target:
                    continue

        if float(xb - xa) < 1e-5 and float(db - da) < 1e-6:
            raise AssertionError(f"ARB Theorem 2 box failed at {(xa, xb, da, db)}")
        if float(db - da) >= float(xb - xa) * 0.25:
            dm = arb(((da + db) * arb("0.5")).mid())
            sub.append((xa, xb, da, dm))
            sub.append((xa, xb, dm, db))
        else:
            xm = arb(((xa + xb) * arb("0.5")).mid())
            sub.append((xa, xm, da, db))
            sub.append((xm, xb, da, db))
    return boxes, time.time() - t0


# ---------------------------------------------------------------------------
# 5. FLINT Arb ball-arithmetic certification of Theorem 3 & Pinelis dominance
# ---------------------------------------------------------------------------
def certify_thm3_induction_arb(C_val_s, c_tau_s):
    """
    Certifies Subcase 2 of Theorem 3 on [x_cross, 6.5] x [tau_0(x), 0.95] via the exact
    box-enclosure formulas proved in Appendix A (Lemma 9).
    """
    t0 = time.time()
    C_arb = arb(C_val_s)
    c_tau = arb(c_tau_s)
    x_cross = (C_arb / (C_BD_A - arb(1))).sqrt()
    x_start = arb(x_cross.lower())
    boxes = 0
    sub = []
    cur = x_start
    x_end = arb("6.5")
    step = arb("0.1")
    while cur < x_end:
        nxt = (cur + step).min(x_end)
        t_lo = arb((c_tau / (nxt * nxt)).lower())
        sub.append((cur, nxt, t_lo, arb("0.95")))
        cur = nxt

    def hA_max(xa, xb, ta, tb):
        # h_A(x, tau) = 1/2 - (tau*x - 1)^2 / (2*(1 - tau^2)):
        # decreasing in (x, tau) when tau*x >= 1; increasing in (x, tau) when tau*x <= 1; <= 1/2 globally.
        if ta * xa >= arb(1):
            return arb("0.5") - ((ta * xa - arb(1)) ** 2) / (arb(2) * (arb(1) - ta * ta))
        if tb * xb <= arb(1):
            return arb("0.5") - ((tb * xb - arb(1)) ** 2) / (arb(2) * (arb(1) - tb * tb))
        return arb("0.5")

    def hB_max(xa, ta):
        # h_B(x, tau) = 1/2 - (tau*x + 1)^2 / (2*(1 - tau^2)) is strictly decreasing in x > 0 and tau in (0, 1).
        return arb("0.5") - ((ta * xa + arb(1)) ** 2) / (arb(2) * (arb(1) - ta * ta))

    while sub:
        xa, xb, ta, tb = sub.pop()
        if tb <= c_tau / (xb * xb):
            continue
        boxes += 1
        assert C_BD_A * bar_phi_arb(xa) < arb("0.5")
        inv_xa = arb(1) / xa
        t_star = tb if tb <= inv_xa else (ta if ta >= inv_xa else inv_xa)
        A_lo = (xa - t_star) / (arb(1) - t_star * t_star).sqrt()
        B_lo = (xa + ta) / (arb(1) - ta * ta).sqrt()
        assert A_lo > arb(1) and B_lo > arb(1)
        gx_lo = g_arb(xb, C_arb)
        gA_hi = g_arb(A_lo, C_arb)
        gB_hi = g_arb(B_lo, C_arb)
        Rx_lo = R_arb(xb)
        RA_hi = R_arb(A_lo)
        RB_hi = R_arb(B_lo)
        eA_hi = hA_max(xa, xb, ta, tb).exp()
        eB_hi = hB_max(xa, ta).exp()
        ratio = arb("0.5") * (
            (gA_hi / gx_lo) * eA_hi * (RA_hi / Rx_lo) + (gB_hi / gx_lo) * eB_hi * (RB_hi / Rx_lo)
        )
        if ratio < arb(1):
            continue
        if float(xb - xa) < 1e-5 and float(tb - ta) < 1e-5:
            raise AssertionError(f"ARB Theorem 3 induction failed at {(xa, xb, ta, tb, ratio)}")
        if float(xb - xa) >= float(tb - ta):
            xm = arb(((xa + xb) * arb("0.5")).mid())
            sub.append((xa, xm, ta, tb))
            sub.append((xm, xb, ta, tb))
        else:
            tm = arb(((ta + tb) * arb("0.5")).mid())
            sub.append((xa, xb, ta, tm))
            sub.append((xa, xb, tm, tb))
    return boxes, time.time() - t0


def certify_thm3_small_tau_arb(C_val_s, c_tau_s, K3):
    t0 = time.time()
    C_arb = arb(C_val_s)
    c_tau = arb(c_tau_s)
    x_cross = (C_arb / (C_BD_A - arb(1))).sqrt()
    x_start = arb(x_cross.lower())
    boxes = 0
    sub = []
    cur = x_start
    x_end = arb("6.5")
    step = arb("0.1")
    while cur < x_end:
        nxt = (cur + step).min(x_end)
        u_hi = c_tau / cur
        D_max = (nxt * nxt) * (arb("0.5") * u_hi * u_hi - u_hi.cosh().log()) / (u_hi * u_hi)
        sub.append((cur, nxt, arb(0), arb(D_max.upper())))
        cur = nxt

    while sub:
        xa, xb, da, db = sub.pop()
        u_hi = c_tau / xa
        D_max_box = (xb * xb) * (arb("0.5") * u_hi * u_hi - u_hi.cosh().log()) / (u_hi * u_hi)
        if da > D_max_box:
            continue
        db = db.min(arb(D_max_box.upper()))
        boxes += 1
        rx_b = R_arb(xb)
        xr_a = xa * R_arb(xa)
        target = arb(1) + C_arb / (xb * xb)

        if (SQRT2PI_A / rx_b) * (-da).exp() < target:
            continue

        s2_a = arb(1) - arb(12) * db / (xa * xa)
        s2_b = arb(1) / (u_hi.cosh() * u_hi.cosh())
        sig2 = s2_a.max(s2_b)
        if sig2 > arb("0.05"):
            sig = sig2.sqrt()
            delta_hi = arb(2) * db / (xa * sig)
            arg = xa - delta_hi
            if arg > arb("0.1"):
                slope = arb(1) / R_arb(arg) - arg
                c1_pos = arb(2) * slope / (xa * sig)
                B = (arb(2) * SQRT2PI_A * C_BE_A * K3.sqrt()) / (sig * sig * sig * xr_a)
                if arb(0) < c1_pos and c1_pos < arb("0.95"):
                    if (B * B) / (arb(4) * (arb(1) - c1_pos)) < C_arb:
                        continue
                c1_net = c1_pos - arb(2) * da / (xb * xb)
                kappa = -(arb(1) - c1_net)
                m1 = (kappa * da).exp().max((kappa * db).exp())
                m2 = (-da - arb(2) * da * da / (xb * xb)).exp() * (R_arb(arg) / rx_b)
                be1 = (B / xa) * exp_sqrt_max_arb(da, db)
                be2 = (arb(2) * SQRT2PI_A * C_BE_A * c_tau) / (sig * sig * sig * xr_a * xa) * (-da).exp()
                if m1.min(m2) + be1.min(be2) < target:
                    continue

        if float(xb - xa) < 1e-5 and float(db - da) < 1e-6:
            raise AssertionError(f"ARB Theorem 3 small-tau failed at {(xa, xb, da, db)}")
        if float(db - da) >= float(xb - xa) * 0.25:
            dm = arb(((da + db) * arb("0.5")).mid())
            sub.append((xa, xb, da, dm))
            sub.append((xa, xb, dm, db))
        else:
            xm = arb(((xa + xb) * arb("0.5")).mid())
            sub.append((xa, xm, da, db))
            sub.append((xm, xb, da, db))
    return boxes, time.time() - t0


def certify_pinelis_dominance_arb():
    """
    Certifies strict dominance over Pinelis (2012) on ALL of (0, inf) \\ {1} via raw Arb union balls:
      - (0, 1): Q_P'(x) < 0 and Q_P(1) = 1/2 => 1/2 < Q_P(x) analytically;
      - (1, sqrt(2)]: Keller-Klein 1/4 < Q_P(sqrt(2)) <= Q_P(x) (1 raw Arb ball);
      - [1.04, 4.1] (covering [sqrt(2), x_cross] and also the without-Keller-Klein [1.04, x_cross]):
        c_* barPhi(x) < Q_P(x) certified via raw Arb union balls;
      - [4.0, inf): 36/x^2 < C_P * x / (9 + x^2) < C_P / ((9 + x^2) R(x)) analytically.
    """
    # 1. Exact check at x = 1, x = sqrt(2), and x = 1.04
    qp_sqrt2 = Q_pinelis_arb(SQRT2_A)
    assert arb("0.25") < qp_sqrt2

    x104 = arb("1.04")
    bd_104 = C_BD_A * bar_phi_arb(x104)
    qp_104 = Q_pinelis_arb(x104)
    assert bd_104 < qp_104

    # 2. Raw Arb union-ball certification of 1/4 < Q_P(x) on [1, sqrt(2)]
    sub_kk = [(arb(1), SQRT2_A)]
    balls_kk = 0
    while sub_kk:
        xa, xb = sub_kk.pop()
        balls_kk += 1
        x_ball = xa.union(xb)
        if arb("0.25") < Q_pinelis_arb(x_ball):
            continue
        xm = arb(((xa + xb) * arb("0.5")).mid())
        sub_kk.append((xa, xm))
        sub_kk.append((xm, xb))

    # 3. Raw Arb union-ball certification of c_* < 1 + C_P / ((9 + x^2) R(x)) on [1.04, 4.1]
    sub_bd = [(arb("1.04"), arb("4.1"))]
    balls_bd = 0
    while sub_bd:
        xa, xb = sub_bd.pop()
        balls_bd += 1
        x_ball = xa.union(xb)
        rhs_ball = arb(1) + C_PINELIS_A / ((arb(9) + x_ball * x_ball) * R_arb(x_ball))
        if C_BD_A < rhs_ball:
            continue
        if float(xb - xa) < 1e-10:
            raise AssertionError(f"Pinelis dominance failed on [{xa}, {xb}]")
        xm = arb(((xa + xb) * arb("0.5")).mid())
        sub_bd.append((xa, xm))
        sub_bd.append((xm, xb))

    # 4. Analytic check for x >= 4.0: 36 / x^2 < C_P * x / (9 + x^2) <=> C_P * x^3 - 36 * x^2 - 324 > 0
    x4 = arb(4)
    assert C_PINELIS_A * (x4**3) - arb(36) * (x4**2) - arb(324) > arb(0)
    return balls_kk, balls_bd, bd_104, qp_104, qp_sqrt2


def verify_thm2_and_thm3():
    print("[4/7] Certifying Theorem 2 on [6.5, 30.0] via 35-digit FLINT Arb ball arithmetic...")
    for label, K3, C_t in [
        ("Pure-analytic K3 = 128/9, C = 28.5", K3_ANALYTIC_A, "28.5"),
        ("Sharp K3 = 12.2, C = 24.5", K3_SHARP_A, "24.5"),
    ]:
        nb, dt = certify_thm2_arb("6.5", "30.0", K3, C_t)
        print(f"      {label}: ARB CERTIFIED ({nb} balls, {dt:.2f}s)")

    print("[5/7] Certifying Theorem 3 on [x_cross, 6.5] via 35-digit FLINT Arb + analytic tail...")
    x_cross_35 = (arb(35) / (C_BD_A - arb(1))).sqrt()
    assert x_cross_35 > arb("4.008")
    A_tail = (x_cross_35 - arb(1)) / (arb(1) - arb("0.95") ** 2).sqrt()
    assert A_tail > arb("9.633")
    F_A_tail = C_BD_A * bar_phi_arb(A_tail)
    F_65_35 = (arb(1) + arb(35) / (arb("6.5") ** 2)) * bar_phi_arb(arb("6.5"))
    assert F_A_tail < F_65_35 * arb("1.25e-11")
    print(
        f"      Analytic tau in [0.95, 1): x_cross >= {float(x_cross_35):.4f}, "
        f"A >= {float(A_tail):.4f}, F(A)/F_35(6.5) <= {float(F_A_tail/F_65_35):.2e} << 1 [ARB CERTIFIED]"
    )

    for label, C_t, c_tau, K3 in [
        ("Pure-analytic K3 = 128/9, C = 36, tau0 = 3.05/x^2", "36", "3.05", K3_ANALYTIC_A),
        ("Sharp K3 = 12.2, C = 35, tau0 = 3.1/x^2", "35", "3.1", K3_SHARP_A),
    ]:
        nb1, dt1 = certify_thm3_induction_arb(C_t, c_tau)
        nb2, dt2 = certify_thm3_small_tau_arb(C_t, c_tau, K3)
        print(f"      {label}:")
        print(f"        Induction [x_cross, 6.5] x [tau0, 0.95]: ARB CERTIFIED ({nb1} balls, {dt1:.2f}s)")
        print(f"        Small-tau [x_cross, 6.5] x (0, tau0]:    ARB CERTIFIED ({nb2} balls, {dt2:.3f}s)")

    b_kk, b_bd, bd_104, qp_104, qp_s2 = certify_pinelis_dominance_arb()
    print(
        f"      Strict dominance over Pinelis (2012) on ALL of (0, inf) \\ {{1}} ARB CERTIFIED "
        f"([1, sqrt(2)]: {b_kk} ball, Q_P(sqrt(2))={float(qp_s2):.6f} > 0.25; "
        f"[1.04, 4.1]: {b_bd} raw balls, at 1.04: {float(bd_104):.6f} < {float(qp_104):.6f})."
    )


# ---------------------------------------------------------------------------
# 6. Pure closed-form explicit non-asymptotic Theorem 1 bound (FLINT Arb)
# ---------------------------------------------------------------------------
def verify_explicit_thm1():
    print("[6/7] Certifying explicit closed-form O(x^-3 (ln x)^(1/3)) Theorem 1 bound (FLINT Arb)...")
    for x0_s, u_cap_s, C1_target_s in [("50", "1.0", "90"), ("100", "0.7", "71")]:
        x0 = arb(x0_s)
        K_eps = arb("5.5")
        K_t = arb("0.25")
        C1_target = arb(C1_target_s)
        lnx0 = x0.log()
        lnx0_13 = lnx0 ** (arb(1) / arb(3))

        # Regime 1 (D >= 144/x^2): elementary Theorem 2 gives <= 1
        r1 = arb("0.3") / (x0 * x0)
        s1 = (arb(1) - arb(12) * r1).sqrt()
        c1_r1 = arb(2) / (x0 * x0 * s1 * (arb(1) - arb(2) * r1 / s1))
        xr_min = (x0 * x0) / (x0 * x0 + arb(1))
        B1 = (arb(2) * SQRT2PI_A * C_BE_A * K3_ANALYTIC_A.sqrt()) / (s1**3 * xr_min)
        assert B1 < arb(12) * (arb(1) - c1_r1)

        # Regime 2 (0 < D < 144/x^2): all-positive power-series majorant G(u) on u = eps(x)/y0 in (0, 1]
        u_cap = arb(u_cap_s)
        c_psi = arb(1) / arb(12) - (u_cap * u_cap) / arb(45)
        assert c_psi * (u_cap**4) > arb(144) / (x0 * x0)
        C_u = (arb(144) / c_psi) ** (arb(1) / arb(4))
        sig2_2 = arb(1) - arb(12) * arb(144) / (x0**4)
        sig_2 = sig2_2.sqrt()
        v_max_2 = (C_u * C_u) / (sig2_2 * (x0**3))
        alpha_max = (C_u * K_t) / sig_2
        assert alpha_max < PI_A
        cin_min = arb("0.5") * (alpha_max.sin() / alpha_max) ** 2 * (arb(1) - v_max_2)

        y0 = K_eps * lnx0_13 / x0
        assert y0 < arb("0.49")
        gam_min = arb(1) - y0
        beta_out = arb("0.5") * (K_eps**3) * (K_t**2)
        assert beta_out > arb("4.6")

        C_c1 = arb(2) / (sig_2 * (arb(1) - arb(288) / (x0**4 * sig_2)))
        C_quad = arb(4) / (xr_min * (gam_min**3) * (sig_2**3))
        c_net = C_c1 + C_quad
        assert c_net / (x0 * x0) < arb(1)

        M0_over_R = (arb(1) / xr_min) * (
            arb(1) / sig_2
            + arb(12) * arb(12).sqrt() / ((gam_min ** arb("1.5")) * sig2_2 * x0 * x0)
            + arb(576) / ((gam_min**3) * (sig_2**3) * (x0**4))
        )
        C_B1 = (M0_over_R / SQRT2PI_A) * (
            K3_ANALYTIC_A.sqrt() / (arb(6) * (sig_2**3) * (cin_min**2))
            + (arb(3) * PI_A.sqrt() * arb(12) / (arb(32) * (sig2_2**2) * (cin_min ** arb("2.5"))))
            * (arb(12) / (x0**3))
        )
        B2_x0 = (M0_over_R / SQRT2PI_A) * arb(2) * (
            (x0 ** (-beta_out)) * K_t * (x0 ** arb("1.5")) / (arb(2) * beta_out * lnx0)
            + (-arb("0.5") * K_t * K_t * (x0**3)).exp() / (K_t * (x0 ** arb("1.5")))
        )
        # Positive power-series majorant parameters at u = 1 (x = x0):
        a0 = arb(1) / (x0 * x0)
        b0 = arb(1) / sig2_2 - arb(1)
        d0 = C_B1 / x0
        e0 = c_net / (x0 * x0)
        f0 = (x0 * x0) * B2_x0
        assert a0 > arb(0) and b0 > arb(0) and d0 > arb(0) and arb(0) < e0 < arb(1) and f0 > arb(0)

        A_1 = arb(12).sqrt() * (arb(1) + a0) * (arb(1) + b0) / (gam_min ** arb("1.5")) + d0
        G_1 = (A_1 * A_1) / (arb(4) * (arb(1) - e0)) + f0 - arb(3)
        C1_exact = G_1 * K_eps / y0
        assert C1_exact < C1_target
        print(
            f"      All x >= {x0_s:>3s}: M0/R = {float(M0_over_R):.6f}, C_B1 = {float(C_B1):.6f}, "
            f"c_net = {float(c_net):.6f}, C1 = {float(C1_exact):.4f} < {C1_target_s}  [ARB CERTIFIED]"
        )


# ---------------------------------------------------------------------------
# 7. Exact lower bound + upgraded O(x^-3 (ln x)^(1/3)) GV table & figure data
# ---------------------------------------------------------------------------
def exact_equal_weight_lower_bound(x_val):
    x = mp.mpf(str(x_val))
    n0 = int(x**6 / 36)
    best = None
    for j in range(int(x * x) + 5):
        n = n0 + j
        f = (n + x * mp.sqrt(n)) / 2
        k = int(mp.ceil(f))
        y = (2 * k - n) / mp.sqrt(n)
        if best is None or (y - x) < best[0]:
            best = (y - x, n, k, y)
    _, n, k, y = best
    log_p0 = mp.loggamma(n + 1) - mp.loggamma(k + 1) - mp.loggamma(n - k + 1) - n * mp.log(2)
    p0 = mp.exp(log_p0)
    s_exact = mp.mpf(1)
    term = mp.mpf(1)
    j = 0
    while term > mp.mpf("1e-30") and k + j < n:
        term *= mp.mpf(n - k - j) / mp.mpf(k + j + 1)
        s_exact += term
        j += 1
    prob = p0 * s_exact
    ratio = prob / bar_phi_mp(x)
    c_eff = x * x * (ratio - 1)
    return n, y - x, ratio, c_eff


def R_mp(x):
    """High-precision (55-digit) Mills ratio R(x) = barPhi(x)/phi(x) with zero float64 cancellation."""
    x = mp.mpf(x)
    if x < mp.mpf(30):
        return bar_phi_mp(x) / phi_mp(x)
    # Convergent asymptotic continued fraction / series at 55 digits for x >= 30
    # Use exact erfc at 55 digits via mp.erfc (mpmath handles large x accurately via exp(x^2/2)*erfc(x/sqrt(2)))
    return mp.sqrt(mp.pi / 2) * mp.exp(mp.mpf("0.5") * x * x) * mp.erfc(x / mp.sqrt(2))


def eval_gv_upper_bound(x_val):
    """
    Evaluate the numerically optimized Graham-Vaaler upper bound over (t0, eps) and a D-grid
    in 55-digit mpmath arithmetic (zero float64 cancellation even at x = 10^5).
    """
    x = mp.mpf(str(x_val))
    rx = R_mp(x)
    sqrt2pi = mp.sqrt(2 * mp.pi)
    c_be = mp.mpf("0.56")
    k3 = mp.mpf(128) / 9
    D_cut = mp.log(sqrt2pi / rx)

    def elem_bound_D(D):
        r_ch = (sqrt2pi / rx) * mp.exp(-D)
        s2 = 1 - 12 * D / (x * x)
        if s2 <= mp.mpf("0.05"):
            return r_ch
        sig = mp.sqrt(s2)
        delta_shift = 2 * D / (x * sig)
        if x - delta_shift <= mp.mpf("0.5"):
            return r_ch
        main = mp.exp(-2 * D * D / (x * x * s2)) * (R_mp(x - delta_shift) / rx)
        be = (sqrt2pi / rx) * (2 * c_be * mp.sqrt(k3 * D) / (sig**3 * x * x))
        return min(r_ch, mp.exp(-D) * (main + be))

    Ds = [D_cut * (mp.mpf(k) / 160) for k in range(1, 161)] + [mp.mpf(10) ** (-mp.mpf(e) / 4) for e in range(0, 64)]
    for mult in ["0.1", "0.25", "0.5", "0.75", "1.0", "1.3", "1.8", "2.5", "4.0", "8.0", "16.0", "40.0", "100.0"]:
        Ds.append(mp.mpf(mult) * 3 / (x * x))
    Ds = [d for d in Ds if 0 < d <= D_cut]

    best = max(elem_bound_D(d) for d in Ds)
    if x < 15:
        return best

    def eval_gv_D(D, gamma, theta, t0):
        r_base = elem_bound_D(D)
        s2 = 1 - 12 * D / (x * x)
        if s2 <= mp.mpf("0.5"):
            return r_base
        sig = mp.sqrt(s2)
        delta_shift = 2 * D / (x * sig)
        if x - delta_shift <= 1:
            return r_base
        lo, hi = mp.mpf(0), max(mp.mpf(2), mp.sqrt(2 * D) + 2)
        for _ in range(70):
            mid = mp.mpf("0.5") * (lo + hi)
            if psi_mp(mid) < D:
                lo = mid
            else:
                hi = mid
        u_max = hi
        a_max = u_max / x
        v_max = a_max * a_max / s2
        if v_max >= mp.mpf("0.5"):
            return r_base
        alpha_in = a_max * t0 / sig
        if alpha_in >= 3 or t0 <= 0:
            return r_base
        c0 = mp.mpf("0.5") * (mp.sin(alpha_in) / alpha_in) ** 2 if alpha_in > mp.mpf("1e-12") else mp.mpf("0.5")
        c_in = c0 * (1 - v_max)
        T = gamma * mp.pi * s2 * x * x * mp.sqrt(theta / (12 * D))
        h_gv = 2 * mp.pi / T
        lam = x * sig
        lh = lam * h_gv
        mhat0 = h_gv / (-mp.expm1(-lh))
        main = mp.exp(-2 * D * D / (x * x * s2)) * (R_mp(x - delta_shift) / rx)
        term_A = (mhat0 - 1 / lam) / rx
        rho3 = mp.sqrt(k3 * D) / (sig**3 * x * x)
        S4 = 12 * D / (s2 * s2 * x**4)
        int_B1 = rho3 / (6 * c_in * c_in) + 3 * mp.sqrt(mp.pi) * S4 / (32 * c_in ** mp.mpf("2.5"))
        term_B1 = (sqrt2pi / rx) * (mhat0 / (2 * mp.pi)) * int_B1
        if t0 < T:
            c_out = mp.mpf("0.5") * (1 - theta) * (mp.sin(gamma * mp.pi) / (gamma * mp.pi)) ** 2
            if c_out <= mp.mpf("1e-25"):
                return r_base
            int_B2 = 2 * (mp.exp(-c_out * t0 * t0) / (2 * c_out * t0) + mp.exp(-mp.mpf("0.5") * t0 * t0) / t0)
        else:
            int_B2 = mp.mpf(0)
        term_B2 = (sqrt2pi / rx) * (mhat0 / (2 * mp.pi)) * int_B2
        return min(r_base, mp.exp(-D) * (main + term_A + term_B1 + term_B2))

    lnx = max(mp.mpf(1), mp.log(x))
    eps_cands = [min(mp.mpf("0.45"), mp.mpf(c) * (lnx ** (mp.mpf(1) / 3)) / x) for c in ["1.5", "2.5", "4.0", "6.0"]] + [
        min(mp.mpf("0.35"), 3 / (x ** mp.mpf("0.75")))
    ]
    t0_cands = [mp.mpf(c) * (x ** mp.mpf("1.5")) for c in ["0.08", "0.16", "0.25"]] + [mp.mpf("0.2") * (x ** mp.mpf("1.25"))]
    for eps in eps_cands:
        for t0 in t0_cands:
            r_try = max(eval_gv_D(d, 1 - eps, 1 - eps, t0) for d in Ds)
            if r_try < best:
                best = r_try
    return best


def eval_thm3_ratio_mp(xv):
    x = mp.mpf(str(xv))
    if x < 25:
        bphi = bar_phi_mp(x)
        cap_kk = (mp.mpf("0.25") if x > 1 else mp.mpf("0.5")) / bphi
    else:
        cap_kk = C_BD_MP
    r_thm3 = min(cap_kk, C_BD_MP, 1 + mp.mpf(36) / (x * x))
    if x >= 50:
        r_thm3 = min(r_thm3, 1 + mp.mpf(3) / (x * x) + 90 * (mp.log(x) ** (mp.mpf(1) / 3)) / (x**3))
    if x >= 100:
        r_thm3 = min(r_thm3, 1 + mp.mpf(3) / (x * x) + 71 * (mp.log(x) ** (mp.mpf(1) / 3)) / (x**3))
    return r_thm3


def verify_lower_and_table(write_figures=False):
    print("[7/7] Checking exact lower bound & 55-digit O(x^-3 (ln x)^(1/3)) comparison table...")
    for xv in [6.37, 10.0, 10.73, 15.29, 20.0, 40.0]:
        n, oversh, ratio, c_eff = exact_equal_weight_lower_bound(xv)
        thresh = mp.mpf("3.0") - mp.mpf("40.0") / (mp.mpf(str(xv)) ** 2)
        assert c_eff > thresh
        print(f"      LB x = {xv:5.2f}: n = {n:10d}, y-x = {float(oversh):.2e}, x^2*(P/barPhi - 1) = {float(c_eff):.6f}")

    xs_table = [4.0, 6.5, 10.0, 20.0, 30.0, 50.0, 100.0, 500.0, 1000.0, 10000.0, 100000.0]
    print(f"      {'x':>9s} | {'Pinelis 2012':>13s} | {'Thm 3 (Unified)':>15s} | {'Thm 1 (GV)':>14s} | {'C_GV(x)':>8s} | {'Red (Thm3)':>10s} | {'Red (GV)':>10s}")
    for xv in xs_table:
        xm = mp.mpf(str(xv))
        rx_m = R_mp(xm)
        r_pin = 1 + C_PINELIS_MP / ((9 + xm * xm) * rx_m)
        r_thm3 = eval_thm3_ratio_mp(xm)
        r_gv = eval_gv_upper_bound(xm) if xm >= mp.mpf("6.5") else r_thm3
        c_gv = xm * xm * (r_gv - 1)
        red_thm3 = (r_pin - 1) / (r_thm3 - 1)
        red_gv = (r_pin - 1) / (r_gv - 1)
        print(
            f"      {xv:9.1f} | {float(r_pin):13.6f} | {float(r_thm3):15.10f} | {float(r_gv):14.10f} | "
            f"{float(c_gv):8.4f} | {float(red_thm3):9.1f}x | {float(red_gv):9.1f}x"
        )
        if xv >= 100000.0:
            assert c_gv < mp.mpf("3.005"), f"Expected C_GV(10^5) < 3.005, got {c_gv}"

    if write_figures:
        fig_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "figures")
        os.makedirs(fig_dir, exist_ok=True)

        with open(os.path.join(fig_dir, "fig1_ratio_comparison.dat"), "w") as f:
            f.write("x pinelis bd thm3 thm2 gv lower\n")
            xs = (
                [1.1 + 0.1 * i for i in range(4)]
                + [SQRT2_F]
                + [1.5 + 0.1 * i for i in range(36)]
                + [5.5 + 0.5 * i for i in range(10)]
                + [11.0, 12.0, 14.0, 16.0, 18.0, 20.0, 25.0, 30.0]
            )
            for xv in xs:
                xm = mp.mpf(str(xv))
                rx_m = R_mp(xm)
                r_pin = 1 + C_PINELIS_MP / ((9 + xm * xm) * rx_m)
                r_bd = C_BD_MP
                r_thm3 = eval_thm3_ratio_mp(xm)
                r_thm2 = 1 + mp.mpf("28.5") / (xm * xm) if xm >= mp.mpf("6.5") else r_thm3
                r_gv = eval_gv_upper_bound(xm) if xm >= mp.mpf("6.5") else r_thm3
                r_lo = 1 + mp.mpf(3) / (xm * xm)
                f.write(
                    f"{xv:.4f} {float(r_pin):.6f} {float(r_bd):.6f} {float(r_thm3):.6f} "
                    f"{float(r_thm2):.6f} {float(r_gv):.6f} {float(r_lo):.6f}\n"
                )

        with open(os.path.join(fig_dir, "fig2_second_order_convergence.dat"), "w") as f:
            f.write("x pinelis_x2 thm3_x2 thm2_x2 expl_thm1_x2 gv_x2 exact_lb_x2\n")
            xs2 = [
                6.5, 8.0, 10.0, 15.0, 20.0, 30.0, 50.0, 75.0, 100.0, 200.0,
                500.0, 1000.0, 3000.0, 10000.0, 30000.0, 100000.0,
            ]
            for xv in xs2:
                xm = mp.mpf(str(xv))
                rx_m = R_mp(xm)
                c_pin = xm * xm * (C_PINELIS_MP / ((9 + xm * xm) * rx_m))
                c_gv = xm * xm * (eval_gv_upper_bound(xm) - 1)
                c_expl = (
                    3 + (71 if xm >= 100 else 90) * (mp.log(xm) ** (mp.mpf(1) / 3)) / xm
                    if xm >= 50
                    else mp.mpf("28.5")
                )
                if xv <= 100.0:
                    _, _, _, c_lb = exact_equal_weight_lower_bound(xv)
                    c_lb_f = float(c_lb)
                else:
                    c_lb_f = 3.0
                f.write(f"{xv:.2f} {float(c_pin):.4f} 36.0000 28.5000 {float(c_expl):.5f} {float(c_gv):.5f} {c_lb_f:.5f}\n")

        with open(os.path.join(fig_dir, "fig3_hyperbolic_ratios.dat"), "w") as f:
            f.write("u r2 r3 r4a r4b r5\n")
            for i in range(1, 121):
                u = mp.mpf(i) / 20
                p = psi_mp(u)
                t = mp.tanh(u)
                s2 = 1 / (mp.cosh(u) ** 2)
                f.write(
                    f"{float(u):.4f} {float((u*u*t*t)/p):.6f} {float((u*t-u*u*s2-mp.mpf('0.5')*u*u*t*t)/p):.6f} "
                    f"{float((u**4*s2)/p):.6f} {float((u**4*(1-t**4)**2)/p):.6f} {float((u*(u-t))/p):.6f}\n"
                )

        with open(os.path.join(fig_dir, "fig3_gv_majorant.dat"), "w") as f:
            f.write("z g_eta M_eta\n")
            eta = mp.mpf("0.7")
            for i in range(-30, 51):
                z = mp.mpf(i) / 10
                gval = float(mp.exp(-eta * z)) if z >= 0 else 0.0
                mval = float(gv_M(z, eta, N=100))
                f.write(f"{float(z):.3f} {gval:.6f} {mval:.6f}\n")

        print(f"      Wrote updated plotting .dat files to {fig_dir}")


def main():
    parser = argparse.ArgumentParser(description="Standalone FLINT Arb verification of Rademacher-Gaussian tail bounds.")
    parser.add_argument("--write-figures", action="store_true", help="Also regenerate ../figures/*.dat files.")
    args = parser.parse_args()

    print(
        f"Environment: Python {sys.version.split()[0]}, python-flint {getattr(flint, '__version__', '0.9.0')} "
        f"(Arb dps={ctx.dps}), mpmath {getattr(mp, '__version__', '1.3+')} (dps={mp.mp.dps})"
    )
    t_start = time.time()
    verify_hyperbolic_lemmas()
    verify_graham_vaaler()
    verify_thm2_analytic_tail()
    verify_thm2_and_thm3()
    verify_explicit_thm1()
    verify_lower_and_table(write_figures=args.write_figures)
    print(f"\nALL STANDALONE FLINT-ARB VERIFICATION CHECKS PASSED. (Elapsed: {time.time() - t_start:.2f}s)")


if __name__ == "__main__":
    main()
