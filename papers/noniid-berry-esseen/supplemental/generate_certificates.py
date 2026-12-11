#!/usr/bin/env python3
"""
Certificate Generator for Study 15:
  Sharpening the Universal Non-i.i.d. Berry-Esseen Constant Below 0.5583

Generates `certificates_data.json` containing explicit rational/decimal 1D trigonometric
supporting-hyperplane certificates for:
  1. Stage 1 (Lemma M): 30 continuous v-intervals covering [0.05, 14.0] via Regular 96-gon.
  2. Stage 2 (Lemma E): 34 bounded-s triples (t_cap, alpha, k) covering (0, t_cap^2] via
     analytic small-s Re/Im split on (0, s_min] + Regular 256-gon on [s_min, t_cap^2].
  3. Stage 4 (Prawitz schedule): optimal (gam, u1) parameters on L-intervals covering [0.01, L_max].

IMPORTANT: This generator uses scipy/numpy ONLY to discover candidate certificates, then
verifies EVERY candidate in 35-digit FLINT/Arb before writing it to JSON. The standalone
verifier `verify_bounds.py` has ZERO scipy/numpy dependency and independently re-certifies
every single inequality from scratch in pure 35-digit FLINT/Arb!
"""
import json
import math
import os
import time
import numpy as np
from scipy import optimize, special
from flint import arb, ctx

ctx.dps = 35
PI_A = arb.pi()
PI_F = math.pi
SQRT2 = math.sqrt(2.0)

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
OUT_JSON = os.path.join(SCRIPT_DIR, "certificates_data.json")


def fmt_q(x, digits=10):
    """Format a float cleanly as a fixed-precision decimal string (exact rational)."""
    return f"{x:.{digits}f}"


def exact_psi_2pt(s, lam):
    if s <= 1e-14:
        return (math.sin(0.5 * lam) / (0.5 * lam)) ** 2 if lam > 1e-12 else 1.0
    r = s / (lam * lam)
    if r >= 1.0 - 1e-14:
        return -math.log(max(math.cos(lam) ** 2, 1e-300)) / s
    pq = (2.0 * r) / (4.0 * r + 1.0 + math.sqrt(8.0 * r + 1.0))
    h = lam / (1.0 - 2.0 * pq)
    x = 4.0 * pq * (math.sin(0.5 * h) ** 2)
    return -math.log1p(-min(x, 1.0 - 1e-15)) / s


# ---------------------------------------------------------------------------
# Stage 1: Lemma M (Regular 2*N_M-gon 1D trig certificates)
# ---------------------------------------------------------------------------
def certify_M_angle_arb(va_s, vb_s, M0_s, j, N, c1_s, c2_s):
    va = arb(va_s)
    vb = arb(vb_s)
    th = PI_A * arb(j) / arb(N)
    cos_th = th.cos()
    sin_th = th.sin()
    M0 = arb(M0_s)
    c1 = arb(c1_s)
    c2 = arb(c2_s)

    wa, wb = va * va, vb * vb
    B_upper = None
    n_sub = 8
    dw = (wb - wa) / arb(n_sub)
    for m in range(n_sub):
        w1 = wa + arb(m) * dw
        w2 = wa + arb(m + 1) * dw if m + 1 < n_sub else wb
        wm = (w1 + w2) * arb("0.5")
        hw = (w2 - w1) * arb("0.5")
        wb_i = w1.union(w2)
        fm = cos_th * (arb(1) - (-arb("0.5") * wm).exp()) + c2 * wm
        fp = arb("0.5") * cos_th * (-arb("0.5") * wb_i).exp() + c2
        B_sub = fm + fp * ((-hw).union(hw))
        B_upper = B_sub if B_upper is None else B_upper.max(B_sub)

    C0 = arb(2) + B_upper.max(arb(0))
    ac1 = abs(c1)
    neg_c2 = (-c2).max(arb(0))
    Z_f = max(5.0, 2.0 * (float(neg_c2) / float(M0) + math.sqrt(float(ac1) / float(M0)) + (float(C0) / float(M0)) ** (1.0 / 3.0) + 1.0))
    Z = arb(f"{min(Z_f, 350.0):.4f}")
    P0 = M0 * (Z ** 3) - neg_c2 * (Z ** 2) - ac1 * Z - C0
    P1 = arb(3) * M0 * (Z ** 2) - arb(2) * neg_c2 * Z - ac1
    P2 = arb(6) * M0 * Z - arb(2) * neg_c2
    if not (P0 > arb(0) and P1 > arb(0) and P2 > arb(0)):
        return False, 0

    stack = [(-Z, arb(0)), (arb(0), Z)]
    balls = 0
    while stack:
        za, zb = stack.pop()
        balls += 1
        if balls > 600:
            return False, balls
        z_ball = za.union(zb)
        sgn = arb(1) if za >= arb(0) else arb(-1)
        az3 = (z_ball ** 3) if za >= arb(0) else ((-z_ball) ** 3)
        val = cos_th * (z_ball.cos() - arb(1)) + sin_th * z_ball.sin() - c1 * z_ball - c2 * (z_ball * z_ball) - M0 * az3 + B_upper
        if val < arb(0):
            continue
        zm = arb(((za + zb) * arb("0.5")).mid())
        hz = (zb - za) * arb("0.5")
        azm3 = (zm ** 3) if za >= arb(0) else ((-zm) ** 3)
        gm = cos_th * (zm.cos() - arb(1)) + sin_th * zm.sin() - c1 * zm - c2 * (zm * zm) - M0 * azm3 + B_upper
        gp = -cos_th * z_ball.sin() + sin_th * z_ball.cos() - c1 - arb(2) * c2 * z_ball - arb(3) * M0 * sgn * (z_ball * z_ball)
        if gm + gp * ((-hz).union(hz)) < arb(0):
            continue
        if float(zb - za) < 1e-7:
            return False, balls
        stack.append((za, zm))
        stack.append((zm, zb))
    return True, balls


def find_lp_M_interval(va, vb, th, M0):
    zs = np.concatenate([
        np.linspace(-25.0, -5.0, 80),
        np.linspace(-5.0, -0.01, 200),
        [0.0],
        np.linspace(0.01, 5.0, 200),
        np.linspace(5.0, 25.0, 80),
    ])
    z2, az3 = zs * zs, np.abs(zs) ** 3
    ct, st = math.cos(th), math.sin(th)
    base = ct * (np.cos(zs) - 1.0) + st * np.sin(zs) - M0 * az3
    A_list, b_list = [], []
    for v in (va, 0.5 * (va + vb), vb):
        w = v * v
        req = base + ct * (1.0 - math.exp(-0.5 * w))
        A_list.append(np.column_stack([-zs, -(z2 - w), -np.ones_like(zs)]))
        b_list.append(-req)
    res = optimize.linprog([0.0, 0.0, 1.0], A_ub=np.vstack(A_list), b_ub=np.concatenate(b_list),
                           bounds=[(None, None)] * 3, method="highs")
    if not res.success:
        return None
    return float(res.x[0]), float(res.x[1]), float(res.fun)


def generate_stage1_M():
    print("=" * 78)
    print("STAGE 1: Generating & Arb-Certifying 30 Continuous M_cert(v) Intervals")
    print("=" * 78)
    t0 = time.time()
    N_M = 48  # Regular 96-gon, sec(pi/96) = 1.0005357
    sec_M = 1.0 / math.cos(PI_F / (2.0 * N_M))

    xs = np.concatenate([
        np.linspace(-25.0, -4.0, 160),
        np.linspace(-4.0, -0.005, 260),
        [0.0],
        np.linspace(0.005, 4.0, 260),
        np.linspace(4.0, 25.0, 160),
    ])
    x2m1 = xs * xs - 1.0
    ax3_unit = np.abs(xs) ** 3

    v_grid = [0.05, 0.15, 0.25, 0.35, 0.45, 0.55, 0.65, 0.75, 0.85, 0.95,
              1.05, 1.15, 1.25, 1.40, 1.55, 1.70, 1.85, 2.00, 2.20, 2.40,
              2.65, 2.90, 3.20, 3.55, 3.95, 4.45, 5.10, 6.00, 7.50, 10.0, 14.0]

    # First compute target M_eff on each [v_i, v_{i+1}]
    m_targets = []
    for i in range(len(v_grid) - 1):
        va = v_grid[i]
        ev = math.exp(-0.5 * va * va)
        ax3 = (va ** 3) * ax3_unit
        best_M = 0.0
        for th in np.linspace(0.0, PI_F, 25):
            lhs = np.cos(va * xs - th) - math.cos(th) * ev
            res = optimize.linprog([0.0, 0.0, 1.0], A_ub=np.column_stack([-xs, -x2m1, -ax3]),
                                   b_ub=-lhs, bounds=[(None, None), (None, None), (0.0, None)], method="highs")
            if res.success and res.fun > best_M:
                best_M = res.fun
        pad = 0.0018 if va < 0.2 else (0.0010 if va < 0.5 else 0.0007)
        m_targets.append(round(min((1.0 + ev) / (va ** 3), best_M + pad), 4))
    for i in range(len(m_targets) - 2, -1, -1):
        m_targets[i] = max(m_targets[i], m_targets[i + 1])

    entries = []
    tot_certs = 0
    tot_balls = 0
    for i in range(len(v_grid) - 1):
        va, vb = v_grid[i], v_grid[i + 1]
        M_eff = m_targets[i]
        while True:
            M0 = M_eff / sec_M
            M0_s = fmt_q(M0, 8)
            # Ensure M0_s * sec(pi/(2*N_M)) <= M_eff in Arb!
            M0_a = arb(M0_s)
            if not (M0_a / (PI_A / arb(2 * N_M)).cos() <= arb(f"{M_eff:.4f}")):
                M0 = math.floor(M0 * 1e8) / 1e8 - 1e-8
                M0_s = fmt_q(M0, 8)

            angle_certs = []
            ok_all = True
            b_cnt = 0
            for j in range(N_M + 1):
                th = PI_F * j / N_M
                vstack = [(va, vb)]
                j_pieces = []
                while vstack:
                    v1, v2 = vstack.pop()
                    lp = find_lp_M_interval(v1, v2, th, M0)
                    if lp is not None and lp[2] < 0.0:
                        c1_s, c2_s = fmt_q(lp[0], 9), fmt_q(lp[1], 9)
                        v1_s, v2_s = fmt_q(v1, 6), fmt_q(v2, 6)
                        ok, nb = certify_M_angle_arb(v1_s, v2_s, M0_s, j, N_M, c1_s, c2_s)
                        if ok:
                            j_pieces.append([v1_s, v2_s, c1_s, c2_s])
                            b_cnt += nb
                            continue
                    if v2 - v1 < 0.005:
                        ok_all = False
                        break
                    vm = 0.5 * (v1 + v2)
                    vstack.append((vm, v2))
                    vstack.append((v1, vm))
                if not ok_all:
                    break
                angle_certs.append(j_pieces)
            if ok_all:
                n_c = sum(len(p) for p in angle_certs)
                tot_certs += n_c
                tot_balls += b_cnt
                entries.append({
                    "va": fmt_q(va, 4),
                    "vb": fmt_q(vb, 4),
                    "M_eff": fmt_q(M_eff, 4),
                    "M0": M0_s,
                    "N": N_M,
                    "certs": angle_certs,
                })
                print(f"  [{va:5.2f}, {vb:5.2f}] M_eff={M_eff:.4f} (M0={M0_s}): CERTIFIED ({n_c} certs, {b_cnt} balls)")
                break
            M_eff = round(M_eff + 0.0005, 4)

    # Re-check monotonicity of M_eff
    for i in range(len(entries) - 1):
        assert float(entries[i]["M_eff"]) >= float(entries[i + 1]["M_eff"]) - 1e-12
    print(f"  Stage 1 DONE in {time.time() - t0:.2f}s: {len(entries)} intervals, {tot_certs} certs, {tot_balls} z-balls.")
    return entries


# ---------------------------------------------------------------------------
# Stage 2: Lemma E (Analytic Small-s Re/Im Split + Regular 2*N_E-gon on [s_min, t_cap^2])
# ---------------------------------------------------------------------------
def certify_cos_1d_arb(alpha_p_s, k_s):
    """
    Certifies in 35-digit FLINT/Arb that for ALL z in R:
      cos(z) <= 1 - 0.5*alpha_p*z^2 + 0.5*k*|z|^3  (strictly < for z != 0).
    For small |z| <= z0: 1 - cos(z) >= z^2/2 - z^4/24, so we need
      (1 - alpha_p)/2 * z^2 + 0.5*k*z^3 - z^4/24 >= 0  <=>  (1 - alpha_p)/2 + 0.5*k*z - z^2/24 >= 0!
    For large z >= Z: 0.5*k*z^3 - 0.5*alpha_p*z^2 - 0 > 0 (since cos(z) <= 1) <=> z > alpha_p / k!
    Wait: at z >= Z_tail = alpha_p / k + 0.1, 0.5*k*z^3 - 0.5*alpha_p*z^2 > 0, so
      1 - 0.5*alpha_p*z^2 + 0.5*k*z^3 > 1 >= cos(z) AUTOMATICALLY!!
    """
    ap = arb(alpha_p_s)
    k = arb(k_s)
    # 1) Analytic near-zero: on [0, z0], need (1 - ap)/2 - z0^2/24 > 0
    if not (ap < arb(1)):
        return False
    z0_f = min(0.5, math.sqrt(6.0 * (1.0 - float(ap))))
    z0 = arb(f"{z0_f:.5f}")
    if not (arb("0.5") * (arb(1) - ap) - (z0 * z0) / arb(24) > arb(0)):
        return False
    # 2) Analytic tail: for z >= Z, 0.5*k*z^3 - 0.5*ap*z^2 > 0  <=>  k*Z > ap
    Z = arb(f"{float(ap / k) + 0.05:.4f}")
    if not (k * Z > ap):
        return False
    # 3) Compact [z0, Z]: check cos(z) - 1 + 0.5*ap*z^2 - 0.5*k*z^3 < 0
    stack = [(z0, Z)]
    balls = 0
    while stack:
        za, zb = stack.pop()
        balls += 1
        if balls > 500:
            return False
        zb_i = za.union(zb)
        val = zb_i.cos() - arb(1) + arb("0.5") * ap * (zb_i ** 2) - arb("0.5") * k * (zb_i ** 3)
        if val < arb(0):
            continue
        zm = arb(((za + zb) * arb("0.5")).mid())
        hz = (zb - za) * arb("0.5")
        gm = zm.cos() - arb(1) + arb("0.5") * ap * (zm ** 2) - arb("0.5") * k * (zm ** 3)
        gp = -zb_i.sin() + ap * zb_i - arb("1.5") * k * (zb_i ** 2)
        if gm + gp * ((-hz).union(hz)) < arb(0):
            continue
        if float(zb - za) < 1e-7:
            return False
        stack.append((za, zm))
        stack.append((zm, zb))
    return True


def certify_small_s_arb(alpha_s, k_s, alpha_p_s, s_min_s):
    """
    Given cos(z) <= 1 - 0.5*alpha_p*z^2 + 0.5*k*|z|^3 (for all z in R) and |sin(z) - z| <= 0.22*z^2
    (and <= |z|^3/6), certifies for ALL s in (0, s_min] and ALL lam in [0, alpha/k]:
      (1 - 0.5*s*(alpha_p - k*lam))^2 + s^2 * min(lam/6, 0.22)^2 <= exp(-s*(alpha - k*lam))
    by certifying the s-divided sufficient inequality:
      (alpha_p - alpha) + s*(0.5*y^2 - 0.25*yp^2 - min(lam/6, 0.22)^2) - (s^2/6)*y^3 > 0
    for all s in [0, s_min] and lam in [0, alpha/k], where y = alpha - k*lam, yp = alpha_p - k*lam.
    Also certifies 1 - 0.5*s_min*alpha_p >= 0 (so Re(phi) >= 0 on (0, s_min], since 1 - s/2 >= 0!).
    """
    alpha = arb(alpha_s)
    k = arb(k_s)
    ap = arb(alpha_p_s)
    s_min = arb(s_min_s)
    if not (s_min <= arb(1)):
        return False
    # Check 1 - 0.5*s_min*ap >= 0 (ensuring 1 - 0.5*s*(ap - k*lam) >= 0)
    if not (arb(1) - arb("0.5") * s_min * ap >= arb(0)):
        return False
    s_ball = arb(0).union(s_min)
    lam_max = alpha / k
    c_sin = arb("0.32")

    stack = [(arb(0), lam_max)]
    balls = 0
    while stack:
        la, lb = stack.pop()
        balls += 1
        if balls > 400:
            return False
        l_ball = la.union(lb)
        y = (alpha - k * l_ball).max(arb(0))
        yp = ap - k * l_ball
        im_ub = (l_ball / arb(6)).min(c_sin)
        expr = (ap - alpha) + s_ball * (arb("0.5") * y * y - arb("0.25") * yp * yp - im_ub * im_ub) - (s_ball * s_ball / arb(6)) * (y ** 3)
        if expr > arb(0):
            continue
        if float(lb - la) < 1e-6:
            return False
        lm = arb(((la + lb) * arb("0.5")).mid())
        stack.append((la, lm))
        stack.append((lm, lb))
    return True


def certify_E_angle_arb(sa_s, sb_s, j, N, alpha_s, k_s, beta_s, c1_s, c2_s):
    sa = arb(sa_s)
    sb = arb(sb_s)
    th = PI_A * arb(j) / arb(N)
    sec_inv = (PI_A / arb(2 * N)).cos()
    alpha = arb(alpha_s)
    k = arb(k_s)
    beta = arb(beta_s)
    c1 = arb(c1_s)
    c2 = arb(c2_s)

    r0 = sec_inv * (-arb("0.5") * beta).exp()
    slope_s = arb("0.5") * alpha * r0 + c2
    C_min = r0 * (arb(1) + arb("0.5") * beta) - (slope_s * sa).max(slope_s * sb)
    A3 = arb("0.5") * k * r0

    neg_c2 = (-c2).max(arb(0))
    ac1 = abs(c1)
    C0 = arb(1) + (-C_min).max(arb(0))
    Z_f = max(5.0, 2.0 * (float(neg_c2) / float(A3) + math.sqrt(float(ac1) / float(A3)) + (float(C0) / float(A3)) ** (1.0 / 3.0) + 1.0))
    Z = arb(f"{min(Z_f, 300.0):.4f}")
    P0 = A3 * (Z ** 3) - neg_c2 * (Z ** 2) - ac1 * Z - C0
    P1 = arb(3) * A3 * (Z ** 2) - arb(2) * neg_c2 * Z - ac1
    P2 = arb(6) * A3 * Z - arb(2) * neg_c2
    if not (P0 > arb(0) and P1 > arb(0) and P2 > arb(0)):
        return False, 0

    stack = [(-Z, arb(0)), (arb(0), Z)]
    balls = 0
    while stack:
        za, zb = stack.pop()
        balls += 1
        if balls > 600:
            return False, balls
        z_ball = za.union(zb)
        sgn = arb(1) if za >= arb(0) else arb(-1)
        az3 = (z_ball ** 3) if za >= arb(0) else ((-z_ball) ** 3)
        val = (z_ball - th).cos() - C_min - c1 * z_ball - c2 * (z_ball * z_ball) - A3 * az3
        if val < arb(0):
            continue
        zm = arb(((za + zb) * arb("0.5")).mid())
        hz = (zb - za) * arb("0.5")
        azm3 = (zm ** 3) if za >= arb(0) else ((-zm) ** 3)
        gm = (zm - th).cos() - C_min - c1 * zm - c2 * (zm * zm) - A3 * azm3
        gp = -(z_ball - th).sin() - c1 - arb(2) * c2 * z_ball - arb(3) * A3 * sgn * (z_ball * z_ball)
        if gm + gp * ((-hz).union(hz)) < arb(0):
            continue
        if float(zb - za) < 1e-7:
            return False, balls
        stack.append((za, zm))
        stack.append((zm, zb))
    return True, balls


def find_lp_E_polygon(sa, sb, th, N, alpha, k):
    zs = np.concatenate([np.linspace(-25.0, -7.0, 80), np.linspace(-7.0, 7.0, 301), np.linspace(7.0, 25.0, 80)])
    z2, az3 = zs * zs, np.abs(zs) ** 3
    lhs = np.cos(zs - th)
    sec_inv = math.cos(PI_F / (2.0 * N))
    sm = 0.5 * (sa + sb)
    best = (1e9, None)
    for bf in np.linspace(0.0, 1.0, 15):
        beta = bf * alpha * sm
        r0 = sec_inv * math.exp(-0.5 * beta)
        req_a = lhs - (r0 * (1.0 + 0.5 * beta - 0.5 * alpha * sa) + 0.5 * k * r0 * az3)
        req_b = lhs - (r0 * (1.0 + 0.5 * beta - 0.5 * alpha * sb) + 0.5 * k * r0 * az3)
        A_ub = np.vstack([
            np.column_stack([-zs, -(z2 - sa), -np.ones_like(zs)]),
            np.column_stack([-zs, -(z2 - sb), -np.ones_like(zs)]),
        ])
        b_ub = np.concatenate([-req_a, -req_b])
        res = optimize.linprog([0.0, 0.0, 1.0], A_ub=A_ub, b_ub=b_ub, bounds=[(None, None)] * 3, method="highs")
        if res.success and res.fun < best[0]:
            best = (float(res.fun), (beta, float(res.x[0]), float(res.x[1])))
            if best[0] < -3e-4:
                break
    return best


def generate_stage2_E():
    print("\n" + "=" * 78)
    print("STAGE 2: Generating & Arb-Certifying 34 Bounded-s Triples (t_cap, alpha, k)")
    print("=" * 78)
    t0 = time.time()
    N_E = 128  # Regular 256-gon: cos(pi/256) = 0.9999247, delta_N = 0.0001506!
    s_min = 0.03
    s_min_s = "0.03"

    lams_g = np.linspace(0.005, 2.0 * PI_F, 400)
    fracs = np.linspace(0.0, 1.0, 41)
    specs = [
        (1.0,  [0.10, 0.16, 0.20]),
        (1.4,  [0.14, 0.20, 0.24]),
        (1.8,  [0.18, 0.24, 0.28]),
        (2.1,  [0.22, 0.28, 0.32]),
        (2.4,  [0.24, 0.30, 0.34]),
        (2.7,  [0.28, 0.33, 0.37]),
        (3.0,  [0.32, 0.36, 0.40]),
        (3.3,  [0.30, 0.35, 0.40]),
        (3.7,  [0.26, 0.31, 0.36]),
        (4.3,  [0.22, 0.27, 0.32]),
        (5.2,  [0.18, 0.23]),
        (6.2,  [0.15, 0.20]),
    ]

    entries = []
    tot_certs = 0
    tot_balls = 0
    for tc, ks in specs:
        for k in ks:
            # Find 2-point infimum over (s, lam) and also 1D cos infimum (s = 0+)!
            a_inf = 1.0
            a_cos_inf = 1.0
            for lam in lams_g:
                c_val = 2.0 * (1.0 - math.cos(lam)) / (lam * lam) + k * lam
                if c_val < a_cos_inf:
                    a_cos_inf = c_val
                sc = min(tc * tc, lam * lam)
                for fr in fracs:
                    v = exact_psi_2pt(fr * sc, lam) + k * lam
                    if v < a_inf:
                        a_inf = v

            # Choose alpha_p slightly below a_cos_inf (and < 1), and alpha slightly below min(a_inf, alpha_p - 0.0035)!
            alpha_p = round(min(0.9990, a_cos_inf - 0.0010), 4)
            alpha = round(min(a_inf - 0.0035, alpha_p - 0.0035), 4)
            if alpha <= 0.05:
                continue

            while True:
                alpha_s = fmt_q(alpha, 4)
                k_s = fmt_q(k, 4)
                ap_s = fmt_q(alpha_p, 4)
                # 1) Verify small-s analytic Re/Im split
                if not (certify_cos_1d_arb(ap_s, k_s) and certify_small_s_arb(alpha_s, k_s, ap_s, s_min_s)):
                    alpha = round(alpha - 0.0010, 4)
                    continue
                # 2) Verify [s_min, tc^2] for all j = 0..N_E
                tc2 = round(tc * tc, 6)
                angle_certs = []
                ok_all = True
                b_cnt = 0
                for j in range(N_E + 1):
                    th = PI_F * j / N_E
                    sstack = [(s_min, tc2)]
                    j_pieces = []
                    while sstack:
                        s1, s2 = sstack.pop()
                        defect, params = find_lp_E_polygon(s1, s2, th, N_E, alpha, k)
                        if params is not None and defect < 0.0:
                            b_s, c1_s, c2_s = fmt_q(params[0], 9), fmt_q(params[1], 9), fmt_q(params[2], 9)
                            s1_s, s2_s = fmt_q(s1, 6), fmt_q(s2, 6)
                            ok, nb = certify_E_angle_arb(s1_s, s2_s, j, N_E, alpha_s, k_s, b_s, c1_s, c2_s)
                            if ok:
                                j_pieces.append([s1_s, s2_s, b_s, c1_s, c2_s])
                                b_cnt += nb
                                continue
                        if s2 - s1 < 0.02:
                            ok_all = False
                            break
                        sm = 0.5 * (s1 + s2)
                        sstack.append((sm, s2))
                        sstack.append((s1, sm))
                    if not ok_all:
                        break
                    angle_certs.append(j_pieces)
                if ok_all:
                    n_c = sum(len(p) for p in angle_certs)
                    tot_certs += n_c
                    tot_balls += b_cnt
                    entries.append({
                        "t_cap": fmt_q(tc, 4),
                        "alpha": alpha_s,
                        "k": k_s,
                        "alpha_p": ap_s,
                        "s_min": s_min_s,
                        "N": N_E,
                        "certs": angle_certs,
                    })
                    print(f"  (tc={tc:4.1f}, alpha={alpha_s}, k={k_s}, ap={ap_s}): CERTIFIED ({n_c:3d} certs, {b_cnt:5d} balls)")
                    break
                alpha = round(alpha - 0.0020, 4)
                if alpha <= 0.05:
                    break

    print(f"  Stage 2 DONE in {time.time() - t0:.2f}s: {len(entries)} triples, {tot_certs} certs, {tot_balls} z-balls.")
    return entries


# ---------------------------------------------------------------------------
# Stage 4: Compute Optimal (gam, u1) Schedule Across [0.01, 1.02]
# ---------------------------------------------------------------------------
def build_g_conv_float():
    def f(l):
        return (math.sin(l) / l) ** 2 if l > 1e-12 else 1.0
    def df(l):
        return 2.0 * (math.sin(l) / l) * (l * math.cos(l) - math.sin(l)) / (l * l)
    lam_t = optimize.brentq(lambda l: (f(l) - 1.0) / l - df(l), 1.5, 2.5)
    slope = (f(lam_t) - 1.0) / lam_t

    def g_conv(lam):
        lam = np.asarray(lam, dtype=float)
        out = np.zeros_like(lam)
        m1 = (lam >= 0.0) & (lam <= lam_t)
        m2 = (lam > lam_t) & (lam < PI_F)
        out[m1] = 1.0 + slope * lam[m1]
        out[m2] = (np.sin(lam[m2]) / lam[m2]) ** 2
        return out
    return g_conv


def generate_L_schedule(m_entries, e_entries):
    print("\n" + "=" * 78)
    print("STAGE 4 PREP: Generating Optimal (gam, u1) Schedule on [0.01, 1.02]")
    print("=" * 78)
    g_conv = build_g_conv_float()
    v_nodes = np.array([float(e["va"]) for e in m_entries] + [float(m_entries[-1]["vb"])])
    m_vals = np.array([float(e["M_eff"]) for e in m_entries])
    t_caps = np.array([float(e["t_cap"]) for e in e_entries])
    alphas = np.array([float(e["alpha"]) for e in e_entries])
    ks = np.array([float(e["k"]) for e in e_entries])

    def eval_M_step(v_mat):
        out = np.empty_like(v_mat)
        m_lo = v_mat < 0.05
        m_hi = v_mat >= 14.0
        m_mid = (~m_lo) & (~m_hi)
        out[m_lo] = 1.0 / 6.0 + v_mat[m_lo] / 8.0
        out[m_hi] = (1.0 + np.exp(-0.5 * v_mat[m_hi] ** 2)) / (v_mat[m_hi] ** 3)
        idx = np.clip(np.searchsorted(v_nodes, v_mat[m_mid], side="right") - 1, 0, len(m_vals) - 1)
        out[m_mid] = m_vals[idx]
        return out

    def eval_E_rem(rem_var, rem_L, rem_sd_cap, ts):
        ratio = np.where(rem_var[:, None] > 1e-12, (rem_L[:, None] * ts[None, :]) / np.maximum(rem_var[:, None], 1e-12), 1e9)
        best = rem_var[:, None] * g_conv(ratio)
        teff = rem_sd_cap[:, None] * ts[None, :]
        for r in range(len(t_caps)):
            val = alphas[r] * rem_var[:, None] - ks[r] * rem_L[:, None] * ts[None, :]
            best = np.where(teff <= t_caps[r], np.maximum(best, val), best)
        return np.maximum(0.0, best)

    def eval_E_full(L, full_sd_cap, ts):
        best = g_conv(L * ts)
        teff = full_sd_cap * ts
        for r in range(len(t_caps)):
            val = alphas[r] - ks[r] * L * ts
            best = np.where(teff <= t_caps[r], np.maximum(best, val), best)
        return np.maximum(0.0, best)

    n_pts = 500
    us = (np.arange(n_pts) + 0.5) / n_pts
    du = 1.0 / n_pts
    re_k = 1.0 - us
    im_k = (1.0 - us) / np.tan(PI_F * us) + 1.0 / PI_F
    mod_k = np.sqrt(re_k * re_k + im_k * im_k)
    diff_im = 1.0 / (PI_F * us) - im_k

    # Partition [0.01, 1.02] with finer boxes near the peak [0.40, 0.65]!
    L_knots = (
        [0.01, 0.02, 0.04, 0.07, 0.11, 0.16, 0.22, 0.28, 0.34, 0.38]
        + [round(0.40 + 0.01 * i, 3) for i in range(26)]   # 0.40 .. 0.65 step 0.01
        + [0.68, 0.72, 0.77, 0.83, 0.90, 0.96, 1.02]
    )
    schedule = []
    peak = 0.0
    for i in range(len(L_knots) - 1):
        La, Lb = L_knots[i], L_knots[i + 1]
        Lm = 0.5 * (La + Lb)
        s_max = min(1.0, Lb ** (2.0 / 3.0))
        s_grid = np.linspace(0.0, s_max, 51)
        rem_var = np.maximum(0.0, 1.0 - s_grid)
        rem_L = np.maximum(0.0, Lb - s_grid ** 1.5)
        rem_sd_cap = np.minimum(np.sqrt(rem_var), rem_L ** (1.0 / 3.0))
        full_sd_cap = min(1.0, Lb ** (1.0 / 3.0))

        def eval_gam(gam):
            T = gam / Lm
            ts = us * T
            ge = np.exp(-0.5 * ts * ts)
            tail = 0.5 * special.exp1(0.5 * T * T) / PI_F
            xs_g = np.linspace(-5.0, 5.0, 81)
            arg = np.outer(xs_g, ts)
            gauss_gap = float(np.max(np.dot(np.cos(arg), re_k * ge) * du - np.dot(np.sin(arg), diff_im * ge) * du + tail))
            e_out = eval_E_full(Lb, full_sd_cap, ts)
            cf_outer = np.exp(-0.5 * ts * ts * e_out) + ge
            v_mat = np.outer(np.sqrt(s_grid), ts)
            ve_rem = eval_E_rem(rem_var, rem_L, rem_sd_cap, ts)
            exp_rem = np.exp(-0.5 * (ts[None, :] ** 2) * ve_rem)
            inner_mat = (mod_k * (Lb * (ts ** 3)))[None, :] * eval_M_step(v_mat) * exp_rem * du
            outer_vec = mod_k * cf_outer * du
            pref_in = np.cumsum(inner_mat, axis=1)
            suff_out = np.cumsum(outer_vec[::-1])[::-1]
            suff_out_shift = np.concatenate([suff_out[1:], [0.0]])
            totals = np.max(pref_in, axis=0) + suff_out_shift
            idx = int(np.argmin(totals))
            return (gauss_gap + float(totals[idx])) / La, float(us[idx])

        res = optimize.minimize_scalar(lambda g: eval_gam(g)[0], bounds=(2.6, 3.4), method="bounded")
        c_est, u1_opt = eval_gam(res.x)
        # Choose fixed T = round(res.x / Lm, 4) for the entire box [La, Lb]!
        T_box = round(res.x / Lm, 4)
        u1_box = round(min(0.99, max(0.05, u1_opt)), 4)
        peak = max(peak, c_est)
        schedule.append({
            "La": fmt_q(La, 4),
            "Lb": fmt_q(Lb, 4),
            "T": fmt_q(T_box, 4),
            "u1": fmt_q(u1_box, 4),
            "c_est": round(c_est, 5),
        })
    print(f"  Generated {len(schedule)} L-intervals on [0.01, 1.02]; conservative box-max est = {peak:.5f}")
    return schedule


def main():
    t_all = time.time()
    m_entries = generate_stage1_M()
    e_entries = generate_stage2_E()
    schedule = generate_L_schedule(m_entries, e_entries)

    data = {
        "schema_version": "1.0",
        "description": "Rational/decimal 1D trigonometric supporting-hyperplane certificates for non-i.i.d. Berry-Esseen constant",
        "M_cert": m_entries,
        "E_cert": e_entries,
        "L_schedule": schedule,
    }
    with open(OUT_JSON, "w") as f:
        json.dump(data, f, separators=(",", ":"))
    sz_kb = os.path.getsize(OUT_JSON) / 1024.0
    print(f"\nWrote {OUT_JSON} ({sz_kb:.1f} KB) in {time.time() - t_all:.1f}s!")


if __name__ == "__main__":
    main()
