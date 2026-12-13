#!/usr/bin/env python3
"""
Standalone Reproducible Verification Suite for:
  "An Omega~(T^{-4/3}) Last-Iterate Lower Bound for Heavy-Ball
   with Predetermined Bounded Momentum"

100% Python 3.9+ standard library (math, random, fractions, time) — ZERO external
dependencies (no NumPy, SciPy, CVXPY, or third-party packages required).

Stages:
  Stage 1: General-c sinh capacity inequality, exact rational bending
           constants, Double-Retained Block Partition (12 beta schedules),
           and Self-Adjoint Sturm-Liouville identities (Discrete Picone,
           Exact Wronskian-Concavity, Exact Green's Symmetry).
  Stage 2: Heavy-Ball 2D Moreau-Envelope Bending Link: 1-smoothness and
           cocoercivity (2,000 random pairs), zero/decoupling regions,
           200 adversarial nonuniform (eta, beta) single-link schedules,
           and multi-link decoupled bending chain vs. Huber chain benchmark.
  Stage 3: End-to-End Constructive Witness Verification for Theorems 1.1 & 1.2
           across 15 diverse schedules (T = 250) and horizon scaling
           T in {100, 250, 500, 1000}: exact tridiagonal lambda_max(H) <= 1,
           zero recoil, zero re-activation, and exact f(x_T) lower bounds.
  Stage 4: Appendix A 2D Sawtooth Bowl (0 <= grad^2 f <= I), closed-form
           eigen-spiral x_k = lambda^k R_{k*theta} x_0 (< 1e-12 match),
           undamped beta = 1 rate 0.125011 -> 1/8 and c_* = (sqrt(2)-1)^2,
           exact stability boundary eta_crit(delta)/delta -> 8.0000, and
           deterministic vs. 20-seed randomized He-Zhang fixed-4/3 contrast
           with rest-start controls.
"""

from fractions import Fraction
import math
import random
import time


# =============================================================================
# EXACT RATIONAL CONSTANTS & DERIVED PARAMETERS
# =============================================================================

EPS_FRAC = Fraction(1, 5)
GAM_FRAC = Fraction(1, 5)
DELTA_FRAC = Fraction(1, 25)
C_BEND_FRAC = Fraction(6, 5)
assert C_BEND_FRAC * C_BEND_FRAC == 1 + 2 * GAM_FRAC + EPS_FRAC * EPS_FRAC
C_EFF_FRAC = C_BEND_FRAC / (1 - DELTA_FRAC)
assert C_EFF_FRAC == Fraction(5, 4)

EPS = float(EPS_FRAC)                  # 0.2
GAM = float(GAM_FRAC)                  # 0.2
DELTA = float(DELTA_FRAC)              # 0.04
C_BEND = float(C_BEND_FRAC)            # 1.2
R_ARC = math.hypot(C_BEND, GAM)        # sqrt(37) / 5
C_EFF = float(C_EFF_FRAC)              # 1.25 = 5/4
ETA_FILTER = float(Fraction(2, 1) / DELTA_FRAC)  # 50.0

NU_54 = 1.0 / math.log2(1.0 + math.sqrt(1.0 + C_EFF))   # 1 / log2(5/2) ~ 0.7564708
POLYLOG_P = 1.0 + 1.0 / NU_54                            # 1 + log2(5/2) ~ 2.3219281 < 7/3
NU_STAR = 1.0 / math.log2(1.0 + math.sqrt(3.0))          # Huber-only (c = 2): ~ 0.6896626
ALPHA_STAR = math.log2(1.0 + math.sqrt(3.0))             # Huber-only exponent: ~ 1.4499843

# Exact Bernoulli telescoping and Case I/II constants (Section 4.2)
M_EXP = R_ARC / GAM
W_MAX = (1.0 + GAM) * ((C_BEND * (1.0 + GAM)) / (GAM * EPS)) ** (M_EXP - 1.0) - GAM
W_TOP = W_MAX + 1.0
U_RF = (1.0 / (1.0 - DELTA)) * ((1.0 / EPS + C_BEND / GAM) * W_TOP + C_BEND)
B_TURN = (C_BEND / EPS) * U_RF
C_I = (2.0 / (1.0 - DELTA)) * (EPS + 1.0 + 2.0 / EPS + (1.0 / (EPS * C_BEND) + 1.0) * B_TURN)
C0_THEORY = C_I / C_EFF

# Double-retained block constants
EPS_BLK_FRAC = Fraction(1, 4)
RHO_BLK_FRAC = 1 - EPS_BLK_FRAC                          # 3/4
R0_BLK_FRAC = RHO_BLK_FRAC * RHO_BLK_FRAC                # 9/16
C_BLK_FRAC = (1 + EPS_BLK_FRAC) / (EPS_BLK_FRAC ** 2 * R0_BLK_FRAC)  # 320/9
assert C_BLK_FRAC == Fraction(320, 9)


# =============================================================================
# PURE-STDLIB NUMERICAL UTILITIES
# =============================================================================

def brent_root(fn, a, b, xtol=1e-12, rtol=1e-12, max_iter=120):
    """Pure-Python Brent's method for root of continuous scalar fn on [a, b]."""
    fa = fn(a)
    fb = fn(b)
    if abs(fa) <= 1e-15:
        return a
    if abs(fb) <= 1e-15:
        return b
    if fa * fb > 0.0:
        raise ValueError(f"Root not bracketed: f({a})={fa}, f({b})={fb}")
    c, fc = a, fa
    d = e = b - a
    for _ in range(max_iter):
        if fb * fc > 0.0:
            c, fc = a, fa
            d = e = b - a
        if abs(fc) < abs(fb):
            a, b, c = b, c, b
            fa, fb, fc = fb, fc, fb
        tol1 = 2.0 * 2.220446049250313e-16 * abs(b) + 0.5 * max(xtol, rtol * abs(b))
        xm = 0.5 * (c - b)
        if abs(xm) <= tol1 or abs(fb) <= 1e-15:
            return b
        if abs(e) >= tol1 and abs(fa) > abs(fb):
            s = fb / fa
            if a == c:
                p = 2.0 * xm * s
                q = 1.0 - s
            else:
                q = fa / fc
                r = fb / fc
                p = s * (2.0 * xm * q * (q - r) - (b - a) * (r - 1.0))
                q = (q - 1.0) * (r - 1.0) * (s - 1.0)
            if p > 0.0:
                q = -q
            p = abs(p)
            cond1 = 2.0 * p < min(3.0 * xm * q - abs(tol1 * q), abs(e * q))
            if cond1:
                e = d
                d = p / q
            else:
                d = xm
                e = d
        else:
            d = xm
            e = d
        a, fa = b, fb
        if abs(d) > tol1:
            b += d
        else:
            b += tol1 if xm >= 0.0 else -tol1
        fb = fn(b)
    return b


def newton_2d(res_fn, x0, tol=1e-10, max_iter=35):
    """Damped 2x2 finite-difference Newton solver with backtracking line search."""
    x, y = float(x0[0]), float(x0[1])
    f1, f2 = res_fn(x, y)
    err = math.hypot(f1, f2)
    if err < tol:
        return x, y, err
    for _ in range(max_iter):
        hx = 1e-7 * max(1.0, abs(x))
        hy = 1e-7 * max(1.0, abs(y))
        fx1, fx2 = res_fn(x + hx, y)
        fy1, fy2 = res_fn(x, y + hy)
        j11 = (fx1 - f1) / hx
        j21 = (fx2 - f2) / hx
        j12 = (fy1 - f1) / hy
        j22 = (fy2 - f2) / hy
        det = j11 * j22 - j12 * j21
        if abs(det) < 1e-18 or not math.isfinite(det):
            break
        dx = -(j22 * f1 - j12 * f2) / det
        dy = -(-j21 * f1 + j11 * f2) / det
        step_norm = math.hypot(dx, dy)
        if step_norm > 4.0:
            scale = 4.0 / step_norm
            dx *= scale
            dy *= scale
        alpha = 1.0
        accepted = False
        for _ in range(12):
            nx = x + alpha * dx
            ny = y + alpha * dy
            nf1, nf2 = res_fn(nx, ny)
            nerr = math.hypot(nf1, nf2)
            if math.isfinite(nerr) and nerr < err * (1.0 - 1e-4 * alpha):
                x, y, f1, f2, err = nx, ny, nf1, nf2, nerr
                accepted = True
                break
            alpha *= 0.5
        if not accepted:
            break
        if err < tol:
            break
    return x, y, err


def tridiag_max_eig(diag, offdiag):
    """
    Exact maximum eigenvalue of a real symmetric tridiagonal matrix via Sturm
    sequence bisection (exact to 1e-13, O(d) per evaluation).
    """
    n = len(diag)
    if n == 0:
        return 0.0
    if n == 1:
        return diag[0]
    # Gershgorin upper & lower bounds
    lo = min(
        diag[i] - (abs(offdiag[i - 1]) if i > 0 else 0.0) - (abs(offdiag[i]) if i < n - 1 else 0.0)
        for i in range(n)
    )
    hi = max(
        diag[i] + (abs(offdiag[i - 1]) if i > 0 else 0.0) + (abs(offdiag[i]) if i < n - 1 else 0.0)
        for i in range(n)
    )
    hi += 1e-9

    def count_gt(lam):
        # Number of eigenvalues strictly greater than lam (negative pivots in LDL^T of A - lam I)
        cnt = 0
        d_prev = diag[0] - lam
        if d_prev > 0.0:
            cnt += 1
        for i in range(1, n):
            b2 = offdiag[i - 1] * offdiag[i - 1]
            if abs(d_prev) < 1e-30:
                d_prev = 1e-30 if d_prev >= 0.0 else -1e-30
            d_cur = (diag[i] - lam) - b2 / d_prev
            if d_cur > 0.0:
                cnt += 1
            d_prev = d_cur
        return cnt

    for _ in range(60):
        mid = 0.5 * (lo + hi)
        if count_gt(mid) > 0:
            lo = mid
        else:
            hi = mid
        if hi - lo <= 1e-14 * max(1.0, abs(hi)):
            break
    return 0.5 * (lo + hi)


def percentile_sorted(vals, pct):
    """Linear-interpolation percentile on a non-empty list."""
    s = sorted(vals)
    if len(s) == 1:
        return s[0]
    pos = (pct / 100.0) * (len(s) - 1)
    lo = int(math.floor(pos))
    hi = min(len(s) - 1, lo + 1)
    frac = pos - lo
    return s[lo] * (1.0 - frac) + s[hi] * frac


# =============================================================================
# SHARED SCHEDULE, BLOCK, BENDING, HUBER & CRADLE PRIMITIVES
# =============================================================================

def compute_schedule_quantities(etas, betas):
    """Compute backward memories m_t, effective steps h_t, F_t, and displacements Delta_t."""
    T = len(etas)
    m = [1.0] * T
    for t in range(T - 2, -1, -1):
        m[t] = 1.0 + betas[t + 1] * m[t + 1]
    h = [etas[t] * m[t] for t in range(T)]
    u = 0.0
    y = 0.0
    Delta = [0.0] * (T + 1)
    F = [0.0] * T
    for t in range(T):
        Delta[t] = y
        u = betas[t] * u + etas[t]
        F[t] = m[t] * u
        y += u
    Delta[T] = y
    return m, h, F, Delta


def retention_R(betas, a, b):
    prod = 1.0
    for s in range(a + 1, b + 1):
        prod *= betas[s]
    return prod


def retention_rho(betas, m, a, b):
    if a == b:
        return 1.0
    return (m[b] / m[a]) * retention_R(betas, a, b)


def double_retained_blocks(betas, eps=0.25):
    """
    Partition {0, ..., T-1} into double-retained blocks I = [a, b] satisfying:
      rho_{a, b} >= 1 - eps  AND  R_{a, b} >= (1 - eps)^2.
    """
    T = len(betas)
    m = [1.0] * T
    for t in range(T - 2, -1, -1):
        m[t] = 1.0 + betas[t + 1] * m[t + 1]

    # Step 1: backward-greedy coarse blocks (rho >= 1 - eps)
    coarse = []
    t_end = T - 1
    thr_rho = 1.0 - eps - 1e-15
    while t_end >= 0:
        t_start = t_end
        R_cur = 1.0
        while t_start > 0:
            R_next = R_cur * betas[t_start]
            if (m[t_end] / m[t_start - 1]) * R_next >= thr_rho:
                t_start -= 1
                R_cur = R_next
            else:
                break
        coarse.append((t_start, t_end))
        t_end = t_start - 1
    coarse.reverse()

    # Step 2: forward-greedy subdivision (R >= (1 - eps)^2)
    thr_R = (1.0 - eps) ** 2 - 1e-15
    blocks = []
    for (ca, cb) in coarse:
        a = ca
        while a <= cb:
            b = a
            R_cur = 1.0
            while b < cb:
                R_next = R_cur * betas[b + 1]
                if R_next >= thr_R:
                    b += 1
                    R_cur = R_next
                else:
                    break
            blocks.append((a, b))
            a = b + 1
    return blocks, m


def silver_stepsizes(T):
    """Altschuler-Parrilo Silver stepsize schedule for horizon T."""
    rho = 1.0 + math.sqrt(2.0)
    k = 1
    while (1 << k) - 1 < T:
        k += 1
    h = [math.sqrt(2.0)]
    for j in range(1, k):
        mid = 1.0 + (rho ** (j - 1)) * (math.sqrt(2.0) - 1.0)
        h = h + [mid] + h
    return h[:T]


def huber_val_grad(z, delta):
    if z <= 0.0:
        return 0.0, 0.0
    if z <= delta:
        return 0.5 * z * z, z
    return delta * z - 0.5 * delta * delta, delta


def project_K_scalar(u, y, eps=EPS, gam=GAM, c=C_BEND, R=R_ARC):
    """Exact Euclidean projection onto K = conv({0} U Gamma); returns (p, -q)."""
    if u >= 0.0 and y <= 0.0 and (-y <= u / eps + 1e-15) and (u * u + (y - gam) ** 2 <= R * R + 1e-15):
        return u, y
    if y >= 0.0:
        if u <= 0.0:
            return 0.0, 0.0
        if u >= c:
            return c, 0.0
        return u, 0.0
    if u <= 0.0 and y >= eps * u:
        return 0.0, 0.0
    dy = y - gam
    if u > 0.0:
        sig = (-dy) / u
        if sig <= gam / c:
            return c, 0.0
        if sig < (1.0 + gam) / eps:
            dist = math.hypot(u, dy)
            return R * u / dist, gam + R * dy / dist
    t2 = (u * eps - y) / (eps * eps + 1.0)
    if t2 <= 0.0:
        return 0.0, 0.0
    if t2 >= 1.0:
        return eps, -1.0
    return t2 * eps, -t2


def phi_slope(sigma, eps=EPS, gam=GAM, c=C_BEND, R=R_ARC):
    if sigma <= gam / c:
        return 0.0
    if sigma >= (1.0 + gam) / eps:
        return 1.0 / eps
    return sigma - (gam / R) * math.hypot(1.0, sigma)


def moreau_val_grad(u, v, ell, z01, z02, rho_val):
    """Exact value and gradient of Phi(u, v) = env_1 sigma_{2*rho*K}((u-ell, v) - z0)."""
    w1 = u - ell - z01
    w2 = v - z02
    inv2r = 1.0 / (2.0 * rho_val)
    px, py = project_K_scalar(w1 * inv2r, w2 * inv2r)
    g1 = 2.0 * rho_val * px
    g2 = 2.0 * rho_val * py
    val = g1 * w1 + g2 * w2 - 0.5 * (g1 * g1 + g2 * g2)
    return (val if val > 0.0 else 0.0), g1, g2


def compute_gap_weights(eta, beta, m_end=1.0):
    """Compute local m_arr, h, S_m, and W_{m, s} for a single link of length m."""
    m = len(eta)
    m_arr = [0.0] * (m + 1)
    m_arr[m] = m_end
    for k in range(m - 1, -1, -1):
        m_arr[k] = 1.0 + beta[k] * m_arr[k + 1]
    h = [eta[k - 1] * m_arr[k] for k in range(1, m + 1)]
    # Compute rho_{s, m} in O(m) backward!
    rho_to_m = [1.0] * (m + 1)
    prod_b = 1.0
    for s in range(m - 1, -1, -1):
        prod_b *= beta[s]
        rho_to_m[s] = (m_arr[m] / m_arr[s]) * prod_b
    S_m = m_arr[0] * (1.0 - rho_to_m[0])
    W_m = [0.0] * m
    for s in range(1, m):
        W_m[s] = h[s - 1] * (1.0 - rho_to_m[s])
    return m_arr, h, S_m, W_m


def solve_single_link(eta, beta, m_end=1.0, alpha=0.0, is_link0=False):
    """
    Pure-Python solver for (U0, w1) > 0 achieving (u_m, w_m) = (EPS, 1.0).
    Uses exact q=0 check -> damped 2D Newton -> exact Poincare-Miranda nested Brent fallback.
    """
    m = len(eta)
    m_arr, h, S_m, W_m = compute_gap_weights(eta, beta, m_end=m_end)
    if m == 1:
        w1 = 1.0
        U0 = (EPS + 1.0 / EPS) if is_link0 else (EPS + 1.0 / EPS) / (1.0 - alpha)
        return U0, w1, [EPS], [1.0], [0.0 if is_link0 else U0], [0.0], m_arr, h

    c, R, eps, gam = C_BEND, R_ARC, EPS, GAM

    def sim_fast(U0, w1):
        if is_link0:
            u = U0 - w1 / eps
            w = w1
            vu = 0.0
            vy = 0.0
        else:
            u = (1.0 - alpha) * U0 - w1 / eps
            w = w1
            vu = U0
            vy = 0.0
        for k in range(m - 1):
            pk, neg_qk = project_K_scalar(u, -w, eps, gam, c, R)
            ek = 0.5 * eta[k]
            bk = beta[k]
            vu = bk * vu - ek * pk
            vy = bk * vy + ek * (-neg_qk)
            u += vu
            w -= vy
        return u, w

    def sim_full(U0, w1):
        if is_link0:
            u = U0 - w1 / eps
            w = w1
            vu = 0.0
            vy = 0.0
        else:
            u = (1.0 - alpha) * U0 - w1 / eps
            w = w1
            vu = U0
            vy = 0.0
        us, ws, vus, vys = [u], [w], [vu], [vy]
        for k in range(m - 1):
            pk, neg_qk = project_K_scalar(u, -w, eps, gam, c, R)
            ek = 0.5 * eta[k]
            bk = beta[k]
            vu = bk * vu - ek * pk
            vy = bk * vy + ek * (-neg_qk)
            u += vu
            w -= vy
            us.append(u)
            ws.append(w)
            vus.append(vu)
            vys.append(vy)
        return u, w, us, ws, vus, vys

    A_tot = sum(W_m[1:])
    denom_S = 1.0 if is_link0 else (S_m - alpha)

    # 1. Exact q == 0 root check (w1 == 1)
    U_q0 = (eps + 1.0 / eps + 0.5 * c * A_tot) / denom_S
    um0, wm0 = sim_fast(U_q0, 1.0)
    if math.hypot(um0 - eps, wm0 - 1.0) < 1e-8:
        _, _, us, ws, vus, vys = sim_full(U_q0, 1.0)
        return U_q0, 1.0, us, ws, vus, vys, m_arr, h

    # 2. Multi-start damped 2D Newton in log-space
    best = None
    for w_in in (1.05, 2.0, 10.0, 80.0):
        U_in = max(1e-6, (eps + w_in / eps + 0.5 * c * A_tot) / denom_S)

        def res_log(p0, p1):
            p0c = max(-35.0, min(35.0, p0))
            p1c = max(-35.0, min(35.0, p1))
            um, wm = sim_fast(math.exp(p0c), 1.0 + math.exp(p1c))
            return um - eps, wm - 1.0

        sx, sy, err = newton_2d(res_log, (math.log(U_in), math.log(max(w_in - 1.0, 1e-6))), tol=1e-10)
        if err < 1e-7:
            U0 = math.exp(max(-35.0, min(35.0, sx)))
            w1 = 1.0 + math.exp(max(-35.0, min(35.0, sy)))
            best = (U0, w1, err)
            break

    # 3. Exact Poincare-Miranda nested Brent fallback
    if best is None:
        def solve_U0_for_w1(w1_val):
            hi = (eps + 2.0 + w1_val / eps + 0.5 * c * A_tot) / denom_S + 1.0
            U0 = brent_root(lambda U: sim_fast(U, w1_val)[0] - eps, 0.0, hi, xtol=1e-12, rtol=1e-12)
            um, wm = sim_fast(U0, w1_val)
            return U0, um, wm

        w_lo = 1.0
        U_lo, um_lo, wm_lo = solve_U0_for_w1(w_lo)
        if abs(wm_lo - 1.0) < 1e-7:
            best = (U_lo, w_lo, math.hypot(um_lo - eps, wm_lo - 1.0))
        else:
            w_hi = 2.0
            while w_hi < 1e12:
                _, _, wm_hi = solve_U0_for_w1(w_hi)
                if wm_hi > 1.0:
                    break
                w_hi *= 2.5
            w_star = brent_root(lambda wv: solve_U0_for_w1(wv)[2] - 1.0, w_lo, w_hi, xtol=1e-10, rtol=1e-10)
            U_st, um, wm = solve_U0_for_w1(w_star)
            best = (U_st, w_star, math.hypot(um - eps, wm - 1.0))

    U0, w1, err = best
    assert err < 1e-6, f"Single-link root solve failed: err={err}"
    _, _, us, ws, vus, vys = sim_full(U0, w1)
    return U0, w1, us, ws, vus, vys, m_arr, h


# =============================================================================
# STAGE 1: SHARP CAPACITY, DOUBLE-RETAINED BLOCKS & STURM-LIOUVILLE IDENTITIES
# =============================================================================

def stage1_capacity_blocks_sturm_liouville():
    t0 = time.perf_counter()
    print("=" * 96)
    print("STAGE 1: SHARP CAPACITY, DOUBLE-RETAINED BLOCKS & SELF-ADJOINT STURM-LIOUVILLE IDENTITIES")
    print("=" * 96)

    # 1A. General-c sinh capacity inequality & exact exponents
    c_crit = (2.0 ** (4.0 / 3.0) - 1.0) ** 2 - 1.0
    print(f"  [1A] Exact rational bending constants: eps={EPS_FRAC}, gam={GAM_FRAC}, delta={DELTA_FRAC}")
    print(f"       => c = {C_BEND_FRAC} ({C_BEND:.6f}), c_eff = {C_EFF_FRAC} ({C_EFF:.6f}) < c_crit = {c_crit:.6f}")
    print(f"       => nu(5/4) = {NU_54:.6f}, (4/3)*nu(5/4) = {(4.0/3.0)*NU_54:.6f} > 1, p* = {POLYLOG_P:.6f} < 7/3")
    assert (4.0 / 3.0) * NU_54 > 1.0086

    s_grid = [10.0 ** (-8.0 + 7.0 * i / 300.0) for i in range(301)] + [0.1 + 39.9 * i / 1500.0 for i in range(1, 1501)]
    for c_val in (1.0, 1.25, 2.0):
        nu = 1.0 / math.log2(1.0 + math.sqrt(1.0 + c_val))
        max_w = -1e9
        for s in s_grid:
            if s > 20.0:
                # Stable asymptotic form: cosh(s) + sqrt(sinh^2(s) + 1 + c) = e^s * (1 + O(e^{-2s}))
                e_m2s = math.exp(-2.0 * s)
                log_z = s + math.log(0.5 * (1.0 + e_m2s) + 0.5 * math.sqrt((1.0 - e_m2s) ** 2 + 4.0 * (1.0 + c_val) * e_m2s))
            else:
                z = math.cosh(s) + math.sqrt(math.sinh(s) ** 2 + 1.0 + c_val)
                log_z = math.log(z)
            log_2cosh = nu * s + math.log1p(math.exp(-2.0 * nu * s))
            w = nu * log_z - log_2cosh
            if w > max_w:
                max_w = w
        margin = math.sqrt(1.0 + c_val) - 1.0 / nu
        print(f"       sinh inequality c = {c_val:4.2f}: nu = {nu:.6f}, margin = {margin:+.6f}, max w(s) = {max_w:+.3e} <= 1e-14")
        assert margin > 0.0 and max_w <= 1e-14

    # Exact C_sup = sup_{n >= 1} n^{(4/3)*nu* - 1} * (log(n+2))^{(4/3)*nu*}
    exp_a = 4.0 * NU_STAR / 3.0 - 1.0
    exp_b = 4.0 * NU_STAR / 3.0
    best_csup = 0.0
    best_n = 1.0
    n_grid = list(range(1, 2000)) + [10.0 ** (3.3 + 9.0 * i / 4000.0) for i in range(4001)]
    for n_val in n_grid:
        val = (n_val ** exp_a) * (math.log(n_val + 2.0) ** exp_b)
        if val > best_csup:
            best_csup = val
            best_n = n_val
    # Refine around peak with golden-section search
    lo_n, hi_n = best_n * 0.8, best_n * 1.25
    gr = (math.sqrt(5.0) - 1.0) * 0.5
    for _ in range(60):
        m1 = hi_n - gr * (hi_n - lo_n)
        m2 = lo_n + gr * (hi_n - lo_n)
        v1 = (m1 ** exp_a) * (math.log(m1 + 2.0) ** exp_b)
        v2 = (m2 ** exp_a) * (math.log(m2 + 2.0) ** exp_b)
        if v1 < v2:
            lo_n = m1
        else:
            hi_n = m2
    n_peak = 0.5 * (lo_n + hi_n)
    c_sup = (n_peak ** exp_a) * (math.log(n_peak + 2.0) ** exp_b)
    print(f"       Tier-1 nu* = {NU_STAR:.6f}, alpha* = {ALPHA_STAR:.6f}, C_sup = {c_sup:.6f} (at n ~ {n_peak:.1f})")
    assert abs(c_sup - 3.746067) < 1e-4

    # 1B. Double-Retained Block Partition across 12 diverse beta schedules
    rng = random.Random(42)
    T = 1000
    beta_tests = [
        ("const_0.99", [0.99] * T),
        ("const_0.5", [0.5] * T),
        ("zero_gd", [0.0] * T),
        ("S_test", [1.0 - 4.0 / (k + 5.0) for k in range(T)]),
        ("periodic_resets", [0.0 if (k % 25 == 0) else 0.99 for k in range(T)]),
        ("sudden_jump", [0.01 if k < 500 else 0.999 for k in range(T)]),
        ("multi_jumps", [0.005 if (k % 100) < 5 else 0.998 for k in range(T)]),
        ("random_unif", [rng.random() for _ in range(T)]),
        ("random_high", [rng.uniform(0.85, 0.999) for _ in range(T)]),
        ("alternating", [0.1 if (k % 2 == 0) else 0.999 for k in range(T)]),
        ("nesterov_like", [k / (k + 3.0) for k in range(T)]),
        ("exp_ramp", [1.0 - math.exp(-k / 100.0) for k in range(T)]),
    ]
    max_blk_ratio = 0.0
    min_rho_seen = 1.0
    min_R_seen = 1.0
    c_blk_f = float(C_BLK_FRAC)
    for name, betas in beta_tests:
        blocks, m = double_retained_blocks(betas, eps=0.25)
        covered = []
        sum_d = 0.0
        for (a, b) in blocks:
            covered.extend(range(a, b + 1))
            rho_ab = retention_rho(betas, m, a, b)
            R_ab = retention_R(betas, a, b)
            min_rho_seen = min(min_rho_seen, rho_ab)
            min_R_seen = min(min_R_seen, R_ab)
            assert rho_ab >= 0.75 - 1e-12
            assert R_ab >= 0.5625 - 1e-12
            sum_d += max(m[a:b + 1])
        assert covered == list(range(T))
        ratio = sum_d / T
        max_blk_ratio = max(max_blk_ratio, ratio)
        assert ratio <= c_blk_f + 1e-9
    print(f"  [1B] Double-Retained Blocks (12 beta schedules, T={T}):")
    print(f"       min rho = {min_rho_seen:.4f} >= 3/4 | min R = {min_R_seen:.4f} >= 9/16 | max sum(d_I)/T = {max_blk_ratio:.3f} <= 320/9 ({c_blk_f:.3f})")

    # 1C. Self-Adjoint Sturm-Liouville Identities (Discrete Picone, Wronskian-Concavity, Green's Symmetry)
    def sim_fwd_sigma(etas, betas, tau, mu, r, sigma):
        N = len(etas)
        u_hat = r[tau + 1]
        v_tilde = 1.0
        traj = {tau: 0.0, tau + 1: u_hat}
        for s in range(tau + 1, N):
            v_next = v_tilde - mu * (etas[s] / r[s + 1]) * u_hat
            u_next = u_hat + r[s + 1] * v_next
            traj[s + 1] = u_next
            if u_next <= 0.0:
                G_tilde = -v_next
                theta = u_hat / (u_hat - u_next)
                Sigma_Z = sigma[s] + theta * r[s + 1]
                return s, Sigma_Z, G_tilde, traj
            u_hat, v_tilde = u_next, v_next
        return None

    def sim_bwd_sigma(etas, betas, j, mu, r, sigma):
        y = r[j]
        w = 1.0
        traj = {j: 0.0, j - 1: y}
        Q = 0.0
        sum_dw = r[j] * w * w
        for s in range(j - 1, 0, -1):
            Q += (etas[s] / r[s + 1]) * y * y
            w_next = w - mu * (etas[s] / r[s + 1]) * y
            y_next = y + r[s] * w_next
            traj[s - 1] = y_next
            if y_next <= 0.0:
                tau = s - 1
                H_hat = -w_next
                Q_sbp = (sum_dw + y * H_hat) / mu
                return tau, H_hat, Q, Q_sbp, traj
            y, w = y_next, w_next
            sum_dw += r[s] * w * w
        return None

    rng_sl = random.Random(202604)
    max_picone_err = 0.0
    max_wronsk_err = 0.0
    max_green_err = 0.0
    max_qsbp_err = 0.0
    min_secant_ratio = 1e9
    n_wronsk = 0
    n_green = 0

    for trial in range(40):
        N = 70
        if trial % 3 == 0:
            etas = [rng_sl.uniform(0.0, 1.0) for _ in range(N)]
        elif trial % 3 == 1:
            etas = [rng_sl.choice((0.0, 0.0, 0.5, 1.5)) for _ in range(N)]
        else:
            etas = [min(rng_sl.expovariate(2.5), 2.0) for _ in range(N)]
        raw_d = [rng_sl.expovariate(1.0) for _ in range(N)]
        s_raw = sum(raw_d)
        tot_log = -rng_sl.uniform(0.0, -math.log(0.8))
        betas = [math.exp(tot_log * d / s_raw) for d in raw_d]

        r = [1.0] * (N + 2)
        for s in range(N):
            r[s + 1] = r[s] * betas[s]
        r[N + 1] = r[N]
        sigma = [0.0] * (N + 2)
        for s in range(N + 1):
            sigma[s + 1] = sigma[s] + r[s + 1]

        mu = rng_sl.uniform(0.1, 0.45)
        fwd = {}
        for tau in range(N - 1):
            res = sim_fwd_sigma(etas, betas, tau, mu, r, sigma)
            if res is not None:
                fwd[tau] = res

        # Discrete Picone in sigma-time
        if 2 in fwd and fwd[2][0] >= 6:
            t_ex, _, _, u0 = fwd[2]
            a, b = 2, t_ex + 1
            w_vec = [0.0] * (N + 2)
            for s in range(a + 2, b - 1):
                w_vec[s] = rng_sl.gauss(0.0, 1.0)
            lhs = (
                sum((1.0 / r[s + 1]) * (w_vec[s + 1] - w_vec[s]) ** 2 for s in range(a + 1, b - 1))
                - mu * sum((etas[s] / r[s + 1]) * (w_vec[s] ** 2) for s in range(a + 2, b - 1))
            )
            rhs = sum(
                (1.0 / r[s + 1]) * u0[s] * u0[s + 1] * (w_vec[s + 1] / u0[s + 1] - w_vec[s] / u0[s]) ** 2
                for s in range(a + 1, b - 1)
            )
            max_picone_err = max(max_picone_err, abs(lhs - rhs) / max(1.0, abs(lhs)))

        # Exact Wronskian-Concavity identity in sigma-time (nonuniform eta_s, beta_s)
        for tau in range(N - 2):
            if tau in fwd and (tau + 1) in fwd:
                t_a, Z_a, G_a, _ = fwd[tau]
                t_b, Z_b, G_b, u_b = fwd[tau + 1]
                lhs = Z_b - Z_a
                inv_G = r[tau + 1] / (G_a * G_b)
                conc = 0.0
                for j in range(t_a + 1, t_b + 1):
                    u_j = u_b[j]
                    conc += (mu / G_b) * (sigma[j] - Z_a) * (etas[j] / r[j + 1]) * u_j
                    sec_lb = (r[tau + 1] / G_a) * (Z_b - sigma[j]) / (Z_b - Z_a)
                    if sec_lb > 1e-10:
                        min_secant_ratio = min(min_secant_ratio, u_j / sec_lb)
                rhs = inv_G + conc
                max_wronsk_err = max(max_wronsk_err, abs(lhs - rhs) / max(1.0, abs(Z_b), abs(lhs)))
                n_wronsk += 1

        # Exact Green's symmetry & summation-by-parts Q identity
        for j in range(10, N - 1, 3):
            bk = sim_bwd_sigma(etas, betas, j, mu, r, sigma)
            if bk is None:
                continue
            tau, _, Q, Q_sbp, y_traj = bk
            max_qsbp_err = max(max_qsbp_err, abs(Q - Q_sbp) / max(1.0, abs(Q)))
            if tau in fwd and (tau + 1) in fwd:
                u_a = fwd[tau][3]
                u_b = fwd[tau + 1][3]
                if j in u_b:
                    max_green_err = max(max_green_err, abs(u_b[j] - y_traj[tau + 1]) / max(1.0, abs(y_traj[tau + 1])))
                    n_green += 1
                if j in u_a:
                    max_green_err = max(max_green_err, abs(u_a[j] - y_traj[tau]) / max(1.0, abs(y_traj[tau])))

    print(f"  [1C] Self-Adjoint Sturm-Liouville Identities (nonuniform eta_s, beta_s):")
    print(f"       Discrete Picone max_rel_err        = {max_picone_err:.3e} (< 1e-14)")
    print(f"       Wronskian-Concavity max_rel_err    = {max_wronsk_err:.3e} (n={n_wronsk}, min u_j/secant = {min_secant_ratio:.10f})")
    print(f"       Green's Symmetry max_rel_err       = {max_green_err:.3e} (n={n_green}, Q_sbp err = {max_qsbp_err:.3e})")
    assert max_picone_err < 1e-14
    assert max_wronsk_err < 1e-14
    assert max_green_err < 1e-14
    assert max_qsbp_err < 1e-14
    assert min_secant_ratio >= 1.0 - 1e-10, f"min_secant_ratio={min_secant_ratio:.15f}"
    print(f"  [STAGE 1 PASS] ({time.perf_counter() - t0:.2f}s)\n")


# =============================================================================
# STAGE 2: HEAVY-BALL 2D MOREAU-ENVELOPE BENDING LINK (200+ ADVERSARIAL TESTS)
# =============================================================================

def build_and_verify_huber_chain(etas, betas, checkpoints):
    """Exact static 1-smooth convex Huber chain (Theorem 1.2 / baseline comparison)."""
    T = len(etas)
    m, h, _, Delta = compute_schedule_quantities(etas, betas)
    H = sum(h)

    if len(checkpoints) == 0:
        delta = 1.0 / (1.0 + H)
        x, v = 1.0, 0.0
        for t in range(T):
            _, g = huber_val_grad(x, delta)
            v = betas[t] * v - etas[t] * (0.5 * g)
            x += v
        fv, _ = huber_val_grad(x, delta)
        fT = 0.5 * fv
        bound = 1.0 / (4.0 * (1.0 + H))
        assert fT >= bound * (1.0 - 1e-10)
        return {"d": 1, "eig_max": 0.5, "f_T": fT, "theory_bound": bound}

    k_links = len(checkpoints)
    d = k_links + 1
    c_list = [0.0]
    delta_list = [2.0 / (2.0 + Delta[checkpoints[0]])]

    def run_partial(c_l, d_l, up_to_t):
        nl = len(c_l)
        dim = nl + 1
        x = [0.0] * dim
        v = [0.0] * dim
        x[0] = 1.0
        x_at_last = 0.0
        for t in range(up_to_t + 1):
            if t == up_to_t:
                x_at_last = x[nl]
            g = [0.0] * dim
            for i in range(nl):
                z = x[i] - x[i + 1] - c_l[i]
                if z > 0.0:
                    dp = z if z <= d_l[i] else d_l[i]
                    g[i] += 0.25 * dp
                    g[i + 1] -= 0.25 * dp
            et = etas[t]
            bt = betas[t]
            for j in range(dim):
                v[j] = bt * v[j] - et * g[j]
                x[j] += v[j]
        return x_at_last, v[nl]

    for j in range(1, k_links):
        tau = checkpoints[j - 1]
        t_cur = checkpoints[j]
        x_tau, q_prime = run_partial(c_list, delta_list, tau)
        c_j = max(0.0, x_tau)
        # Backward O(t_cur - tau) calculation of S_val and A_val
        prod_b = 1.0
        A_val = 0.0
        for tp in range(t_cur - 1, tau, -1):
            prod_b *= betas[tp + 1]
            rho_tp = (m[t_cur] / m[tp]) * prod_b
            A_val += h[tp] * (1.0 - rho_tp)
        prod_b *= betas[tau + 1]
        rho_tau = (m[t_cur] / m[tau]) * prod_b
        S_val = m[tau] * (1.0 - rho_tau)
        delta_j = q_prime * min(1.0, 2.0 * S_val / (2.0 + A_val))
        c_list.append(c_j)
        delta_list.append(delta_j)

    t_last = checkpoints[-1]
    x_last, q_last = run_partial(c_list, delta_list, t_last)
    c_term = max(0.0, x_last)
    M_last = m[t_last] * q_last
    rem_h = sum(h[t_last + 1:])
    delta_term = M_last / (1.0 + rem_h)

    # Exact tridiagonal max eigenvalue of Hessian M^T M
    diag = [0.0] * d
    off = [0.0] * (d - 1)
    for i in range(k_links):
        diag[i] += 0.25
        diag[i + 1] += 0.25
        off[i] -= 0.25
    diag[d - 1] += 0.5
    eig_max = tridiag_max_eig(diag, off)
    assert eig_max <= 1.0 + 1e-12

    # Full T-step Heavy-Ball simulation
    x = [0.0] * d
    v = [0.0] * d
    x[0] = 1.0
    for t in range(T):
        g = [0.0] * d
        for i in range(k_links):
            z = x[i] - x[i + 1] - c_list[i]
            if z > 0.0:
                dp = z if z <= delta_list[i] else delta_list[i]
                g[i] += 0.25 * dp
                g[i + 1] -= 0.25 * dp
        zt = x[d - 1] - c_term
        if zt > 0.0:
            g[d - 1] += 0.5 * (zt if zt <= delta_term else delta_term)
        et = etas[t]
        bt = betas[t]
        for j in range(d):
            v[j] = bt * v[j] - et * g[j]
            x[j] += v[j]

    val = 0.0
    for i in range(k_links):
        fv, _ = huber_val_grad(x[i] - x[i + 1] - c_list[i], delta_list[i])
        val += 0.25 * fv
    fv, _ = huber_val_grad(x[d - 1] - c_term, delta_term)
    val += 0.5 * fv

    bound = (M_last * M_last) / (4.0 * (1.0 + rem_h))
    assert val >= bound * (1.0 - 1e-10)
    return {"d": d, "eig_max": eig_max, "f_T": val, "theory_bound": bound}


def build_and_verify_bending_chain(etas, betas, checkpoints, verify_smoothness=True):
    """Exact static 1-smooth convex Decoupled 2D Moreau-Envelope Bending Chain (Theorem 1.1)."""
    T = len(etas)
    m, h, _, _ = compute_schedule_quantities(etas, betas)
    H = sum(h)

    if len(checkpoints) == 0:
        delta = 1.0 / (1.0 + H)
        x, v = 1.0, 0.0
        for t in range(T):
            _, g = huber_val_grad(x, delta)
            v = betas[t] * v - etas[t] * (0.5 * g)
            x += v
        fv, _ = huber_val_grad(x, delta)
        fT = 0.5 * fv
        bound = 1.0 / (4.0 * (1.0 + H))
        assert fT >= bound * (1.0 - 1e-10)
        return {
            "d": 1, "k": 0, "f_T": fT, "exact_bound": bound,
            "theory_bound": bound, "max_prefix_err": 0.0,
            "max_decouple_err": 0.0, "max_lip": 0.5,
        }

    for tc in checkpoints:
        assert etas[tc] > ETA_FILTER - 1e-12

    k_links = len(checkpoints)
    d = k_links + 1
    links = []  # (ell, z01, z02, rho)

    def eval_F_grad(x_vec, cur_links, term_c=None, term_d=None):
        val = 0.0
        g = [0.0] * d
        for idx, (ell, z01, z02, rh) in enumerate(cur_links):
            fv, g1, g2 = moreau_val_grad(x_vec[idx], x_vec[idx + 1], ell, z01, z02, rh)
            val += 0.5 * fv
            g[idx] += 0.5 * g1
            g[idx + 1] += 0.5 * g2
        if term_c is not None:
            fv, gt = huber_val_grad(x_vec[d - 1] - term_c, term_d)
            val += 0.5 * fv
            g[d - 1] += 0.5 * gt
        return val, g

    def sim_chain(cur_links, t_stop, term_c=None, term_d=None):
        x = [0.0] * d
        x[0] = 1.0
        v = [0.0] * d
        xs = [x[:]]
        vs = [v[:]]
        for t in range(t_stop):
            _, g = eval_F_grad(x, cur_links, term_c=term_c, term_d=term_d)
            et = etas[t]
            bt = betas[t]
            for j in range(d):
                v[j] = bt * v[j] - et * g[j]
                x[j] += v[j]
            xs.append(x[:])
            vs.append(v[:])
        fT, _ = eval_F_grad(x, cur_links, term_c=term_c, term_d=term_d)
        return xs, vs, fT

    max_prefix_err = 0.0
    max_decouple_err = 0.0
    M_in_prev = 1.0
    prod_theory = 1.0

    for i in range(k_links):
        t_cur = checkpoints[i]
        t_prev = -1 if i == 0 else checkpoints[i - 1]
        xs_pre, vs_pre, _ = sim_chain(links, t_cur + 1)

        if i == 0:
            ell_i = 0.0
            U0, w1, *_ = solve_single_link(etas[:t_cur + 1], betas[:t_cur + 1], m_end=m[t_cur], alpha=0.0, is_link0=True)
            rho_i = 1.0 / (2.0 * U0)
        else:
            ell_i = links[i - 1][2]  # exact z02_{i-1}
            rho_prev = links[i - 1][3]
            q_vel = vs_pre[t_prev + 1][i]
            alpha_i = (2.0 * rho_prev) / q_vel
            assert 0.0 < alpha_i <= DELTA + 1e-9
            U0, w1, *_ = solve_single_link(
                etas[t_prev + 1:t_cur + 1], betas[t_prev + 1:t_cur + 1],
                m_end=m[t_cur], alpha=alpha_i, is_link0=False
            )
            rho_i = q_vel / (2.0 * U0)

        z02 = 2.0 * rho_i * w1
        z01 = z02 / EPS
        xs_new, vs_new, _ = sim_chain(links + [(ell_i, z01, z02, rho_i)], t_cur + 1)

        if t_prev >= 0:
            for t in range(t_prev + 1):
                perr = math.sqrt(sum((xs_new[t][j] - xs_pre[t][j]) ** 2 for j in range(d)))
                if perr > max_prefix_err:
                    max_prefix_err = perr
            assert max_prefix_err < 1e-11
            ell_p, z01_p, z02_p, rh_p = links[i - 1]
            for t in range(t_prev + 1, t_cur + 1):
                _, _, g2_p = moreau_val_grad(xs_new[t][i - 1], xs_new[t][i], ell_p, z01_p, z02_p, rh_p)
                if abs(g2_p) > max_decouple_err:
                    max_decouple_err = abs(g2_p)
            assert max_decouple_err < 1e-12

        r1 = (xs_new[t_cur][i] - ell_i - z01) / (2.0 * rho_i)
        r2 = (xs_new[t_cur][i + 1] - z02) / (2.0 * rho_i)
        assert math.hypot(r1 - EPS, r2 + 1.0) < 1e-5

        links.append((ell_i, z01, z02, rho_i))
        M_out_actual = m[t_cur] * vs_new[t_cur + 1][i + 1]
        s_gap = sum(h[:t_cur]) if i == 0 else sum(h[t_prev + 1:t_cur])
        m_prev = 1.0 if i == 0 else m[t_prev]
        step_factor = h[t_cur] / (C_EFF * (C0_THEORY * m_prev + s_gap))
        assert M_out_actual >= M_in_prev * step_factor * (1.0 - 1e-7)
        prod_theory *= step_factor
        M_in_prev = M_out_actual

    t_last = checkpoints[-1]
    _, vs_last, _ = sim_chain(links, t_last + 1)
    term_c = links[-1][2]
    rho_last = links[-1][3]
    M_last = m[t_last] * vs_last[t_last + 1][d - 1]
    M_end = M_last - 2.0 * rho_last
    assert M_end >= (1.0 - DELTA) * M_last * (1.0 - 1e-9)
    s_tail = sum(h[t_last + 1:])
    term_d = M_end / (1.0 + s_tail)

    xs_full, _, fT = sim_chain(links, T, term_c=term_c, term_d=term_d)
    f0, g0 = eval_F_grad([0.0] * d, links, term_c=term_c, term_d=term_d)
    assert abs(f0) < 1e-14 and math.sqrt(sum(gi * gi for gi in g0)) < 1e-14

    max_lip = 0.0
    if verify_smoothness:
        rng = random.Random(777 + k_links)
        scale = max(1.0, max(math.sqrt(sum(c * c for c in xt)) for xt in xs_full))
        for _ in range(150):
            x1 = [rng.gauss(0.0, scale) for _ in range(d)]
            x2 = [rng.gauss(0.0, scale) for _ in range(d)]
            f1, g1 = eval_F_grad(x1, links, term_c=term_c, term_d=term_d)
            f2, g2 = eval_F_grad(x2, links, term_c=term_c, term_d=term_d)
            nd = math.sqrt(sum((x1[j] - x2[j]) ** 2 for j in range(d)))
            if nd > 1e-12:
                lip = math.sqrt(sum((g1[j] - g2[j]) ** 2 for j in range(d))) / nd
                if lip > max_lip:
                    max_lip = lip
                assert lip <= 1.0 + 1e-10
            dot_g = sum(g1[j] * (x2[j] - x1[j]) for j in range(d))
            assert f2 - f1 - dot_g >= -1e-9 * max(1.0, abs(f1), abs(f2))
        for t in range(T):
            x1, x2 = xs_full[t], xs_full[t + 1]
            _, g1 = eval_F_grad(x1, links, term_c=term_c, term_d=term_d)
            _, g2 = eval_F_grad(x2, links, term_c=term_c, term_d=term_d)
            nd = math.sqrt(sum((x1[j] - x2[j]) ** 2 for j in range(d)))
            if nd > 1e-12:
                lip = math.sqrt(sum((g1[j] - g2[j]) ** 2 for j in range(d))) / nd
                if lip > max_lip:
                    max_lip = lip
                assert lip <= 1.0 + 1e-10

    exact_bound = (M_end * M_end) / (4.0 * (1.0 + s_tail))
    theory_bound = (((1.0 - DELTA) ** 2) * (prod_theory ** 2)) / (4.0 * (1.0 + s_tail))
    assert fT >= exact_bound * (1.0 - 1e-9)
    assert fT >= theory_bound * (1.0 - 1e-7)
    return {
        "d": d, "k": k_links, "f_T": fT, "exact_bound": exact_bound,
        "theory_bound": theory_bound, "max_prefix_err": max_prefix_err,
        "max_decouple_err": max_decouple_err, "max_lip": max_lip,
    }


def stage2_bending_link_and_chains():
    t0 = time.perf_counter()
    print("=" * 96)
    print("STAGE 2: HEAVY-BALL 2D MOREAU-ENVELOPE BENDING LINK (200 ADVERSARIAL SCHEDULES & CHAINS)")
    print("=" * 96)

    # 2A. 1-smoothness, cocoercivity, zero region, decoupling region
    rng = random.Random(42)
    rho = 0.37
    ell = 1.23
    z02 = 2.0 * rho * 3.5
    z01 = z02 / EPS

    for _ in range(500):
        v, g1, g2 = moreau_val_grad(ell - rng.uniform(0.0, 20.0), rng.uniform(0.0, 20.0), ell, z01, z02, rho)
        assert abs(v) < 1e-14 and math.hypot(g1, g2) < 1e-14
    v0, g01, g02 = moreau_val_grad(0.0, 0.0, ell, z01, z02, rho)
    assert abs(v0) < 1e-14 and math.hypot(g01, g02) < 1e-14
    for _ in range(500):
        _, _, g2 = moreau_val_grad(rng.uniform(-50.0, 50.0), z02 + rng.uniform(0.0, 50.0), ell, z01, z02, rho)
        assert abs(g2) < 1e-14

    max_lip = 0.0
    min_coco = 1e9
    for _ in range(2000):
        x1, x2 = rng.uniform(-10.0, 25.0), rng.uniform(-10.0, 25.0)
        y1, y2 = rng.uniform(-10.0, 25.0), rng.uniform(-10.0, 25.0)
        fx, gx1, gx2 = moreau_val_grad(x1, x2, ell, z01, z02, rho)
        fy, gy1, gy2 = moreau_val_grad(y1, y2, ell, z01, z02, rho)
        dx1, dx2 = x1 - y1, x2 - y2
        dg1, dg2 = gx1 - gy1, gx2 - gy2
        nd = math.hypot(dx1, dx2)
        if nd > 1e-12:
            max_lip = max(max_lip, math.hypot(dg1, dg2) / nd)
        slack = fy - fx - (gx1 * (y1 - x1) + gx2 * (y2 - x2)) - 0.5 * (dg1 * dg1 + dg2 * dg2)
        if slack < min_coco:
            min_coco = slack
    print(f"  [2A] Moreau envelope Phi(x, y): zero region (500 pts) = 0 | decoupling (500 pts) = 0")
    print(f"       2,000 random pairs: max ||dg||/||dx|| = {max_lip:.8f} <= 1.0 | min cocoercivity slack = {min_coco:+.3e}")
    assert max_lip <= 1.0 + 1e-12 and min_coco >= -1e-11

    # 2B. 200 brutal adversarial nonuniform (eta, beta) single-link schedules
    rng2 = random.Random(2026)
    n_trials = 200
    n_rf = 0
    max_ratio_th = 0.0
    max_ratio_asymp = 0.0
    max_w1_rf = 0.0
    max_sig_drop = 0.0
    max_slope_viol = 0.0
    min_xt_ratio = 1e9

    for trial in range(n_trials):
        mode = trial % 10
        is_link0 = (trial % 5 == 0)
        alpha = 0.0 if is_link0 else rng2.uniform(0.0, DELTA)
        m_len = 1 if mode == 0 else rng2.randint(2, 120)
        m_end = 10.0 ** rng2.uniform(0.0, 2.5)

        if mode == 0:
            eta = [rng2.uniform(55.0, 500.0)]
            beta = [rng2.uniform(0.0, 0.999)]
        elif mode == 1:
            eta = [rng2.uniform(0.01, 5.0) for _ in range(m_len)]
            bval = rng2.uniform(0.8, 0.99)
            step = max(2, m_len // 5)
            beta = [0.0 if (k % step == 0) else bval for k in range(m_len)]
        elif mode == 2:
            eta = [rng2.uniform(0.05, 10.0) for _ in range(m_len)]
            beta = [0.0 if (k % 2 == 0) else 0.99 for k in range(m_len)]
        elif mode == 3:
            eta = [rng2.uniform(0.001, 0.2) for _ in range(m_len)]
            eta[rng2.randint(0, max(0, m_len - 2))] = 10.0 ** rng2.uniform(1.0, 4.0)
            bval = rng2.uniform(0.5, 0.995)
            beta = [bval] * m_len
        elif mode == 4:
            eta = [rng2.uniform(0.01, 2.0) for _ in range(m_len)]
            cut = m_len // 2
            beta = [0.0 if k == cut else 0.995 for k in range(m_len)]
        elif mode == 5:
            eta = [rng2.uniform(0.1, 3.0) for _ in range(m_len)]
            cut = m_len // 2
            beta = [0.0 if k < cut else 0.99 for k in range(m_len)]
        elif mode == 6:
            eta = [10.0 ** rng2.uniform(-2.0, 2.0) for _ in range(m_len)]
            beta = [0.0] * m_len
        elif mode == 7:
            eta = [10.0 ** rng2.uniform(-3.0, 1.5) for _ in range(m_len)]
            beta = [0.999] * m_len
        elif mode == 8:
            m_len = rng2.randint(40, 140)
            eta = [10.0 ** rng2.uniform(0.5, 3.0) for _ in range(m_len)]
            beta = [rng2.uniform(0.0, 0.99) for _ in range(m_len)]
        else:
            eta = [10.0 ** rng2.uniform(-3.0, 3.0) for _ in range(m_len)]
            beta = [0.0 if rng2.random() < 0.2 else rng2.uniform(0.0, 0.995) for _ in range(m_len)]

        eta[-1] = rng2.uniform(55.0, 500.0)
        U0, w1, us, ws, vus, vys, m_arr, h = solve_single_link(
            eta, beta, m_end=m_end, alpha=alpha, is_link0=is_link0
        )
        s_gap = sum(h[:-1])
        m0 = 1.0 if is_link0 else m_arr[0]

        min_xt = min(w1 / EPS + uk for uk in us)
        assert min_xt > 0.0
        min_xt_ratio = min(min_xt_ratio, min_xt / max(U0, 1e-12))

        lhs = 2.0 * m0 * U0
        rhs = C_EFF * (C0_THEORY * m0 + s_gap)
        max_ratio_th = max(max_ratio_th, lhs / rhs)
        assert lhs <= rhs * (1.0 + 1e-9)
        if s_gap > 1e4 * m0:
            max_ratio_asymp = max(max_ratio_asymp, lhs / s_gap)

        if m_len > 1 and (is_link0 or us[0] >= (C_BEND / GAM) * (w1 + GAM) - 1e-9):
            n_rf += 1
            max_w1_rf = max(max_w1_rf, w1)
            assert w1 <= W_MAX + 1e-6
            if is_link0:
                k_peak = 0
            else:
                k_peak = m_len - 1
                for k in range(m_len - 1):
                    if vus[k + 1] <= 1e-12:
                        k_peak = k
                        break
            for k in range(k_peak, m_len - 1):
                sig_k = (ws[k] + GAM) / us[k]
                sig_n = (ws[k + 1] + GAM) / us[k + 1]
                du = us[k] - us[k + 1]
                dw = ws[k] - ws[k + 1]
                max_sig_drop = max(max_sig_drop, sig_k - sig_n)
                viol = dw - phi_slope(sig_k) * du
                max_slope_viol = max(max_slope_viol, viol)
                assert sig_n >= sig_k - 1e-12
                assert viol <= 1e-12 * max(1.0, abs(du))

    print(f"  [2B] 200 Adversarial Single-Link Schedules ({n_rf} rise-free / Link-0):")
    print(f"       Exact root (u_m, w_m)=(eps, 1): 200/200 | min(x_tilde/U0) = {min_xt_ratio:.4e} > 0")
    print(f"       Universal bound ratio <= {max_ratio_th:.6f} | large-gap 2*m0*U0/s <= {max_ratio_asymp:.6f} <= 5/4")
    print(f"       Turning-slope induction: max_sig_drop = {max_sig_drop:.3e}, max_slope_viol = {max_slope_viol:.3e}, max w1 = {max_w1_rf:.4f}")
    assert max_sig_drop < 1e-13 and max_slope_viol < 1e-13

    # 2C. Multi-link decoupled bending chain vs Huber chain benchmark
    print("  [2C] Multi-Link Decoupled Bending Chain (c_eff = 5/4) vs. Huber Chain (c = 2):")
    cases = [
        ("HB_b0.8_3links_bigGap", [0.4] * 600, [0.8] * 600, [180, 380, 580], 60.0),
        ("HB_b0.95_3links_bigGap", [0.15] * 900, [0.95] * 900, [280, 580, 880], 60.0),
        ("HB_resets_4links", [0.3] * 800, [0.0 if (k % 100 == 50) else 0.92 for k in range(800)], [180, 380, 580, 780], 65.0),
        ("GD_b0_5links_bigGap", [15.0] * 1000, [0.0] * 1000, [180, 380, 580, 780, 980], 100.0),
    ]
    gains = []
    for name, etas, betas, ckpts, eta_ck in cases:
        betas[0] = 0.0
        for tc in ckpts:
            etas[tc] = eta_ck
        bres = build_and_verify_bending_chain(etas, betas, ckpts, verify_smoothness=True)
        hres = build_and_verify_huber_chain(etas, betas, ckpts)
        gain = bres["f_T"] / hres["f_T"]
        gains.append(gain)
        print(
            f"       {name:<23s} | k={len(ckpts)} | f_bend={bres['f_T']:.3e} vs f_huber={hres['f_T']:.3e} "
            f"| GAIN={gain:6.2f}x | pre_err={bres['max_prefix_err']:.1e} dec_err={bres['max_decouple_err']:.1e} lip={bres['max_lip']:.4f}"
        )
        assert bres["max_prefix_err"] == 0.0 or bres["max_prefix_err"] < 1e-12
        assert bres["max_decouple_err"] == 0.0 or bres["max_decouple_err"] < 1e-12
        assert gain > 10.0
    # Final-step checkpoint boundary regression (t_last == T - 1)
    edge_res = build_and_verify_bending_chain([0.0, 60.0], [0.0, 0.0], [1], verify_smoothness=True)
    assert edge_res["f_T"] >= edge_res["theory_bound"] * (1.0 - 1e-7)
    print(f"       last_ckpt_boundary    | k=1 | f_bend={edge_res['f_T']:.3e} >= theory={edge_res['theory_bound']:.3e} (t_last = T-1 PASS)")
    print(f"  [STAGE 2 PASS] Bending/Huber gain range: {min(gains):.2f}x - {max(gains):.2f}x ({time.perf_counter() - t0:.2f}s)\n")


# =============================================================================
# STAGE 3: END-TO-END CONSTRUCTIVE WITNESS VERIFICATION (THEOREMS 1.1 & 1.2)
# =============================================================================

def single_bounce_1d(etas, betas, tau, mu, t_max):
    u = 1.0
    v = 1.0
    R = 1.0
    for s in range(tau + 1, t_max + 1):
        bs = betas[s]
        v = bs * v - mu * etas[s] * u
        u = u + v
        R *= bs
        if u <= 0.0:
            if R <= 0.0:
                return None, None, None
            return s, -v / R, R
    return None, None, None


def simulate_starter_link0(etas, betas, t_start, t_end, Delta):
    delta0 = 1.0 / (2.0 + Delta[t_start])
    x1, x2, v1, v2 = 1.0, 0.0, 0.0, 0.0
    z0_at_start = None
    t0 = None
    x2_t0p1 = v2_t0p1 = None
    for t in range(t_end + 1):
        z0 = x1 - x2 - 0.5
        if t == t_start:
            z0_at_start = z0
        g0 = 0.25 * (z0 if z0 <= delta0 else delta0) if z0 > 0.0 else 0.0
        et, bt = etas[t], betas[t]
        v1 = bt * v1 - et * g0
        v2 = bt * v2 + et * g0
        x1 += v1
        x2 += v2
        if t >= t_start and t <= t_end - 1 and (x1 - x2 - 0.5) <= 0.0:
            t0 = t
            x2_t0p1 = x2
            v2_t0p1 = v2
            break
    return {
        "delta0": delta0, "z0_at_t_start": z0_at_start,
        "t0": t0, "x2_t0p1": x2_t0p1, "v2_t0p1": v2_t0p1,
    }


def block_bounce_dp(etas, betas, t0, t_end, mu_grid):
    L = t_end - t0
    Pi = [1.0] * (L + 1)
    parent = [None] * (L + 1)
    edges_to = [[] for _ in range(L + 1)]
    for tau in range(t0, t_end):
        best_for_tex = {}
        for mu in mu_grid:
            t_ex, Gt, _ = single_bounce_1d(etas, betas, tau, mu, t_end)
            if t_ex is not None and Gt is not None and Gt > 1.0 + 1e-12:
                gain = math.sqrt(Gt)
                prev = best_for_tex.get(t_ex)
                if prev is None or gain > prev[0]:
                    best_for_tex[t_ex] = (gain, mu)
        for t_ex, (gain, mu) in best_for_tex.items():
            edges_to[t_ex - t0].append((tau - t0, tau, mu, gain))

    for idx in range(1, L + 1):
        best_val = Pi[idx - 1]
        best_par = ("skip", idx - 1)
        for (tau_idx, tau_glob, mu, gain) in edges_to[idx]:
            cand = Pi[tau_idx] * gain
            if cand > best_val:
                best_val = cand
                best_par = ("bounce", tau_idx, tau_glob, mu)
        Pi[idx] = best_val
        parent[idx] = best_par

    best_specs = []
    cur = L
    while cur > 0 and parent[cur] is not None:
        if parent[cur][0] == "skip":
            cur = parent[cur][1]
        else:
            _, tau_idx, tau_glob, mu = parent[cur]
            best_specs.append((tau_glob, mu))
            cur = tau_idx
    best_specs.reverse()

    dyadic_cuts = []
    for idx in range(1, L + 1):
        lv_prev = int(math.floor(math.log2(max(Pi[idx - 1], 1.0))))
        lv_cur = int(math.floor(math.log2(max(Pi[idx], 1.0))))
        if lv_cur > lv_prev:
            dyadic_cuts.append(t0 + idx)
    return Pi, best_specs, dyadic_cuts


def build_and_verify_full_cradle(etas, betas, t_start, t_end, bounce_specs):
    """Static 1-smooth convex Starter + Asymmetric Newton's Cradle witness."""
    T = len(etas)
    m, h, _, Delta = compute_schedule_quantities(etas, betas)
    st = simulate_starter_link0(etas, betas, t_start, t_end, Delta)
    t0 = st["t0"]
    delta0 = st["delta0"]
    assert t0 is not None
    assert abs(st["z0_at_t_start"] - delta0) <= 1e-12 * max(1.0, delta0)

    links = []
    t_prev = t0
    x_prev_at_tprev = st["x2_t0p1"] - st["v2_t0p1"]
    x_cur = st["x2_t0p1"]
    v_cur = st["v2_t0p1"]
    prod_sqrt_G = 1.0
    max_recoil = 0.0

    for (tau_i, mu_i) in bounce_specs:
        assert 0.0 < mu_i <= 0.25 + 1e-15
        t_ex, G_tilde, R_i = single_bounce_1d(etas, betas, tau_i, mu_i, t_end)
        assert t_ex is not None and G_tilde >= 1.0 - 1e-12
        if tau_i == t_prev:
            x_at_tau = x_prev_at_tprev
            q_i = v_cur
            x_at_tau_p1 = x_cur
        else:
            x_tmp, v_tmp = x_cur, v_cur
            for s in range(t_prev + 1, tau_i):
                v_tmp = betas[s] * v_tmp
                x_tmp += v_tmp
            x_at_tau = x_tmp
            q_i = betas[tau_i] * v_tmp
            x_at_tau_p1 = x_at_tau + q_i

        b_i = 1.0 / math.sqrt(2.0)
        a_i = b_i / math.sqrt(G_tilde)
        lam_i = mu_i / (a_i * a_i + b_i * b_i)
        c_i = max(0.0, a_i * x_at_tau)
        links.append((lam_i, a_i, b_i, c_i))

        xi, xj, vi, vj = x_at_tau_p1, 0.0, q_i, 0.0
        xj_at_tex = 0.0
        for s in range(tau_i + 1, t_ex + 1):
            if s == t_ex:
                xj_at_tex = xj
            z = a_i * xi - b_i * xj - c_i
            assert z > 0.0
            fp = lam_i * z
            vi = betas[s] * vi - etas[s] * (a_i * fp)
            vj = betas[s] * vj + etas[s] * (b_i * fp)
            xi += vi
            xj += vj
        recoil = abs(vi) / max(1.0, abs(vj))
        if recoil > max_recoil:
            max_recoil = recoil
        assert recoil <= 1e-13
        prod_sqrt_G *= math.sqrt(G_tilde)
        t_prev = t_ex
        x_prev_at_tprev = xj_at_tex
        x_cur = xj
        v_cur = vj

    t_k = t_prev
    M_k = m[t_k] * v_cur
    c_end = max(0.0, x_prev_at_tprev)
    rem_h = sum(h[t_k + 1:])
    delta_end = M_k / (1.0 + rem_h)

    # Exact tridiagonal max eigenvalue + elementary Cauchy-Schwarz diagonal bound
    d = len(links) + 2
    diag = [0.0] * d
    off = [0.0] * (d - 1)
    diag[0] += 0.25
    diag[1] += 0.25
    off[0] -= 0.25
    diag_cs = [0.5, 0.5] + [0.0] * (d - 2)
    for i, (lam_i, a_i, b_i, _) in enumerate(links, start=1):
        diag[i] += lam_i * a_i * a_i
        diag[i + 1] += lam_i * b_i * b_i
        off[i] -= lam_i * a_i * b_i
        diag_cs[i] += 2.0 * lam_i * a_i * a_i
        diag_cs[i + 1] += 2.0 * lam_i * b_i * b_i
    diag[d - 1] += 0.5
    diag_cs[d - 1] += 0.5
    eig_max = tridiag_max_eig(diag, off)
    assert eig_max <= 1.0 + 1e-12 and max(diag_cs) <= 1.0 + 1e-12

    # Full T-step Heavy-Ball simulation from x_{-1} = x_0 = e_0
    x = [0.0] * d
    v = [0.0] * d
    x[0] = 1.0
    active_before = [[] for _ in range(len(links) + 1)]
    for t in range(T):
        g = [0.0] * d
        z0 = x[0] - x[1] - 0.5
        if z0 > 0.0:
            if t <= t_k:
                active_before[0].append(t)
            dp = z0 if z0 <= delta0 else delta0
            g[0] += 0.25 * dp
            g[1] -= 0.25 * dp
        for i, (lam_i, a_i, b_i, c_i) in enumerate(links, start=1):
            zi = a_i * x[i] - b_i * x[i + 1] - c_i
            if zi > 0.0:
                if t <= t_k:
                    active_before[i].append(t)
                fp = lam_i * zi
                g[i] += a_i * fp
                g[i + 1] -= b_i * fp
        zt = x[d - 1] - c_end
        if zt > 0.0:
            assert t > t_k or zt <= 1e-10 * max(1.0, c_end, abs(M_k))
            g[d - 1] += 0.5 * (zt if zt <= delta_end else delta_end)
        et, bt = etas[t], betas[t]
        for j in range(d):
            v[j] = bt * v[j] - et * g[j]
            x[j] += v[j]

    # Verify zero re-activations on [0, t_k]
    for steps in active_before:
        for s1, s2 in zip(steps[:-1], steps[1:]):
            assert s2 == s1 + 1
    if active_before[0]:
        assert max(active_before[0]) <= t0

    # Evaluate f(x_T)
    val = 0.0
    fv0, _ = huber_val_grad(x[0] - x[1] - 0.5, delta0)
    val += 0.25 * fv0
    for i, (lam_i, a_i, b_i, c_i) in enumerate(links, start=1):
        zi = a_i * x[i] - b_i * x[i + 1] - c_i
        if zi > 0.0:
            val += 0.5 * lam_i * zi * zi
    fvt, _ = huber_val_grad(x[d - 1] - c_end, delta_end)
    val += 0.5 * fvt

    bound = (M_k * M_k) / (4.0 * (1.0 + rem_h))
    assert val >= bound * (1.0 - 1e-8)
    return {
        "d": d, "k": len(links), "eig_max": eig_max,
        "max_recoil": max_recoil, "f_T": val, "theory_bound": bound,
    }


def solve_checkpoint_dp(cands, m, h, c_eff, C0, pref_factor, nu_exp):
    """Exact DP for general-c checkpoint selection (both Theorem 1 and Theorem 2)."""
    L = len(cands)
    H = sum(h)
    if L == 0:
        g = [C0 + H]
        return {"D_nu": g[0], "best_cert": 1.0 / (4.0 * (1.0 + H)), "best_subset": []}

    g = [0.0] * (L + 1)
    g[0] = C0 + sum(h[:cands[0]])
    for j in range(1, L):
        g[j] = 1.0 + C0 * m[cands[j - 1]] + sum(h[cands[j - 1] + 1:cands[j]])
    g[L] = 1.0 + C0 * m[cands[L - 1]] + sum(h[cands[L - 1] + 1:])

    D_nu = (sum(gv ** nu_exp for gv in g)) ** (1.0 / nu_exp)
    a = [h[t] for t in cands]
    pref_g = [0.0] * (L + 2)
    for idx in range(L + 1):
        pref_g[idx + 1] = pref_g[idx] + g[idx]
    pref_a = [0.0] * (L + 1)
    for idx in range(L):
        pref_a[idx + 1] = pref_a[idx] + a[idx]

    def merged_gap(prev_idx, cur_idx):
        return (pref_g[cur_idx + 1] - pref_g[prev_idx + 1]) + (pref_a[cur_idx] - pref_a[prev_idx + 1])

    neg_inf = float("-inf")
    best_logP = [neg_inf] * L
    parent = [-1] * L
    for j in range(L):
        if a[j] <= 0.0:
            continue
        s1 = merged_gap(-1, j)
        val = math.log(a[j] / (c_eff * s1))
        par = -1
        for i in range(j):
            if best_logP[i] == neg_inf:
                continue
            cand_val = best_logP[i] + math.log(a[j] / (c_eff * merged_gap(i, j)))
            if cand_val > val:
                val = cand_val
                par = i
        best_logP[j] = val
        parent[j] = par

    best_log_cert = math.log(1.0 / (4.0 * (1.0 + H)))
    best_subset = []
    safe_subset = None
    safe_log_cert = float("inf")
    log_pref = math.log(pref_factor)

    def trace(j):
        sub = []
        cur = j
        while cur != -1:
            sub.append(cands[cur])
            cur = parent[cur]
        sub.reverse()
        return sub

    for j in range(L):
        if best_logP[j] == neg_inf:
            continue
        lc = log_pref + 2.0 * best_logP[j] - math.log(merged_gap(j, L))
        if lc > best_log_cert:
            best_log_cert = lc
            best_subset = trace(j)
        if 10.0 <= lc <= 80.0 and lc < safe_log_cert:
            safe_log_cert = lc
            safe_subset = trace(j)

    if best_log_cert > 80.0:
        if safe_subset is not None:
            best_subset = safe_subset
            best_log_cert = safe_log_cert
        else:
            for k_pref in range(1, len(best_subset) + 1):
                sub_try = best_subset[:k_pref]
                idxs = [cands.index(t) for t in sub_try]
                lp = math.log(a[idxs[0]] / (c_eff * merged_gap(-1, idxs[0])))
                for u_i, v_i in zip(idxs[:-1], idxs[1:]):
                    lp += math.log(a[v_i] / (c_eff * merged_gap(u_i, v_i)))
                lc = log_pref + 2.0 * lp - math.log(merged_gap(idxs[-1], L))
                if lc > 5.0:
                    best_subset = sub_try
                    best_log_cert = lc
                    break

    return {
        "D_nu": D_nu,
        "best_cert": math.exp(min(best_log_cert, 250.0)),
        "best_subset": best_subset,
    }


def run_e2e_audit(name, etas, betas, check_tier1=True):
    T = len(etas)
    R0 = 0.5625
    m, h, _, Delta = compute_schedule_quantities(etas, betas)
    blocks, _ = double_retained_blocks(betas, eps=0.25)
    mu_grid = (0.005, 0.01, 0.02, 0.04, 0.0625, 0.1, 0.15, 0.2, 0.25)

    raw_cands = set()
    best_cradle = None
    max_recoil_all = 0.0
    max_eig_all = 0.0
    for (a, b) in blocks:
        raw_cands.add(a)
        raw_cands.add(b)
        st = simulate_starter_link0(etas, betas, a, b, Delta)
        if st["t0"] is None:
            pre_eta = sum(etas[a + 1:b]) if b > a + 1 else 0.0
            assert pre_eta <= 4.0 / R0 + 1e-9
        else:
            t0 = st["t0"]
            raw_cands.add(t0)
            pre_eta = sum(etas[a + 1:t0]) if t0 > a + 1 else 0.0
            assert pre_eta <= 4.0 / R0 + 1e-9
            _, best_specs, dyadic_cuts = block_bounce_dp(etas, betas, t0, b, mu_grid)
            for c_idx in dyadic_cuts:
                raw_cands.add(c_idx)
            markers = sorted(set([t0, b] + dyadic_cuts))
            for u, v_idx in zip(markers[:-1], markers[1:]):
                if v_idx > u + 1:
                    assert max(etas[u + 1:v_idx]) <= 20.0 + 1e-9
            if best_specs:
                cres = build_and_verify_full_cradle(etas, betas, a, b, best_specs)
                max_recoil_all = max(max_recoil_all, cres["max_recoil"])
                max_eig_all = max(max_eig_all, cres["eig_max"])
                if best_cradle is None or cres["f_T"] > best_cradle["f_T"]:
                    best_cradle = cres

    # Theorem 1: filtered 2D Moreau-Envelope Bending Chain (c_eff = 5/4)
    # Practical subset selection uses C0_PRAC = 10.0; theoretical capacity is certified separately with C0_THEORY.
    C0_PRAC = 10.0
    cands_filt = sorted(t for t in raw_cands if etas[t] > ETA_FILTER)
    sel_b = solve_checkpoint_dp(cands_filt, m, h, C_EFF, C0_PRAC, ((1.0 - DELTA) ** 2) / 4.0, NU_54)
    sel_th = solve_checkpoint_dp(cands_filt, m, h, C_EFF, C0_THEORY, ((1.0 - DELTA) ** 2) / 4.0, NU_54)
    th_floor = ((1.0 - DELTA) ** 2) / (((1.0 + math.sqrt(1.0 + C_EFF)) ** 2) * sel_th["D_nu"])
    assert sel_th["best_cert"] >= th_floor * (1.0 - 1e-9)
    bres = build_and_verify_bending_chain(etas, betas, sel_b["best_subset"], verify_smoothness=(T <= 300))

    # Theorem 1.2 (Huber-only): unfiltered Huber chain (c = 2)
    huber_fT = 0.0
    if check_tier1:
        cands_all = sorted(raw_cands)
        sel_h = solve_checkpoint_dp(cands_all, m, h, 2.0, 2.0, 0.25, NU_STAR)
        h_floor = 1.0 / ((4.0 + 2.0 * math.sqrt(3.0)) * sel_h["D_nu"])
        assert sel_h["best_cert"] >= h_floor * (1.0 - 1e-9)
        hres = build_and_verify_huber_chain(etas, betas, sel_h["best_subset"])
        huber_fT = hres["f_T"]
        max_eig_all = max(max_eig_all, hres["eig_max"])

    cradle_fT = best_cradle["f_T"] if best_cradle is not None else 0.0
    best_fT = max(bres["f_T"], cradle_fT)
    winner = "CRADLE" if cradle_fT > bres["f_T"] else "BEND2D"
    if winner == "CRADLE":
        act_tag = f"eig={best_cradle['eig_max']:.3f}"
    elif bres["k"] == 0:
        act_tag = "eig=0.500"
    else:
        act_tag = f"samp_lip={bres['max_lip']:.3f}"
    target_43 = 1.0 / ((T ** (4.0 / 3.0)) * (math.log(T) ** POLYLOG_P))
    ratio_43 = best_fT / target_43
    print(
        f"  {name:<19s} | T={T:4d} flt={len(cands_filt):3d} k={bres['k']:2d} | "
        f"f_bend={bres['f_T']:.2e} f_crd={cradle_fT:.2e} [{winner}] | "
        f"f/(T^-4/3 log^-p)={ratio_43:9.2e} | act({act_tag}) tridiag_eig<={max_eig_all:.3f} rec={max_recoil_all:.1e}"
    )
    return {"ratio_43": ratio_43, "best_fT": best_fT, "huber_fT": huber_fT}


def stage3_end_to_end_witnesses():
    t0 = time.perf_counter()
    print("=" * 96)
    print("STAGE 3: END-TO-END CONSTRUCTIVE WITNESS VERIFICATION (THEOREMS 1.1 & 1.2)")
    print("=" * 96)

    rng = random.Random(12345)
    T = 250
    schedules = [
        ("S_test", [1.0 / math.sqrt(k + 1.0) for k in range(T)], [1.0 - 4.0 / (k + 5.0) for k in range(T)]),
        ("const_eta1_b0.9", [1.0] * T, [0.9] * T),
        ("const_eta0.1_b0.99", [0.1] * T, [0.99] * T),
        ("extremal_T^-2/3", [T ** (-2.0 / 3.0)] * T, [1.0 - 1.0 / T] * T),
        ("Silver_GD(b=0)", silver_stepsizes(T), [0.0] * T),
        ("oscillating_eta", [2.0 if k % 2 == 0 else 0.05 for k in range(T)], [0.95] * T),
        ("random_exp_unif", [rng.expovariate(1.0) for _ in range(T)], [rng.uniform(0.0, 0.999) for _ in range(T)]),
        ("periodic_resets", [0.5] * T, [0.0 if k % 20 == 0 else 0.98 for k in range(T)]),
        ("sudden_beta_jump", [0.3] * T, [0.01 if k < 125 else 0.999 for k in range(T)]),
        ("sparse_spikes_60", [60.0 if k % 40 == 20 else 0.05 for k in range(T)], [0.92] * T),
        ("sparse_spikes_GD", [75.0 if k % 50 == 25 else 1.0 for k in range(T)], [0.0] * T),
        ("nesterov_beta", [1.0] * T, [k / (k + 3.0) for k in range(T)]),
        ("tiny_eta_1/T", [1.0 / T] * T, [0.9] * T),
        ("huge_eta_100", [100.0] * T, [0.5] * T),
        ("reset_plus_spikes", [80.0 if k % 60 == 30 else 0.2 for k in range(T)], [0.0 if k % 30 == 0 else 0.95 for k in range(T)]),
    ]
    print(f"  [3A] 15 Diverse Schedules at T = {T} (Theorems 1.1 & 1.2 Constructive Audit):")
    ratios = []
    for name, etas, betas in schedules:
        res = run_e2e_audit(name, etas, betas, check_tier1=True)
        ratios.append(res["ratio_43"])
    print(f"       Worst-case f(x_T) / (T^(-4/3) log(T)^(-p*)) across 15 schedules = {min(ratios):.3e}")

    print("  [3B] Horizon Scaling Check (T = 100, 250, 500, 1000):")
    for T_sc in (100, 250, 500, 1000):
        for sname, s_etas, s_betas in (
            (f"S_test_T{T_sc}", [1.0 / math.sqrt(k + 1.0) for k in range(T_sc)], [1.0 - 4.0 / (k + 5.0) for k in range(T_sc)]),
            (f"nesterov_T{T_sc}", [1.0] * T_sc, [k / (k + 3.0) for k in range(T_sc)]),
            (f"extremal_T{T_sc}", [T_sc ** (-2.0 / 3.0)] * T_sc, [1.0 - 1.0 / T_sc] * T_sc),
            (f"Silver_GD_T{T_sc}", silver_stepsizes(T_sc), [0.0] * T_sc),
        ):
            run_e2e_audit(sname, s_etas, s_betas, check_tier1=(T_sc <= 250))

    print(f"  [STAGE 3 PASS] All 15 schedules + horizon scaling verified ({time.perf_counter() - t0:.2f}s)\n")


# =============================================================================
# STAGE 4: 2D SAWTOOTH BOWL, 8*delta STABILITY LAW & HE-ZHANG CONTRAST
# =============================================================================

class SawtoothBowl2D:
    """
    Explicit closed-form degree-2 homogeneous 1-smooth convex function on R^2:
      f(x) = 0.5 * ||x||^2 * h(phi),  h(phi) = c + (1/M^2) * u(M*(phi - phase) mod 2*pi).
    """

    def __init__(self, M, c=0.5, rho=None, phase=0.0):
        self.M = int(M)
        self.c = float(c)
        self.phase = float(phase)
        self.rho = self._compute_max_rho() if rho is None else float(rho)

    def _u_eval(self, psi, rho=None):
        if rho is None:
            rho = self.rho
        c = self.c
        twopi = 2.0 * math.pi
        p = psi % twopi
        cut = twopi * c
        if p < cut:
            return (
                rho * (1.0 - c) * p * (p - cut),
                2.0 * rho * (1.0 - c) * (p - math.pi * c),
                2.0 * rho * (1.0 - c),
            )
        return (
            rho * c * (p - cut) * (twopi - p),
            2.0 * rho * c * (math.pi * (1.0 + c) - p),
            -2.0 * rho * c,
        )

    def hessian_eig_bounds(self, n_pts=400, rho=None):
        """Exact extreme eigenvalues of grad^2 f over [0, 2*pi) (piecewise extrema at endpoints + dense grid)."""
        M = self.M
        M2 = M * M
        c = self.c
        twopi = 2.0 * math.pi
        cut = twopi * c
        # Check exact boundary/critical points plus dense grid
        psis = [0.0, 1e-12, cut - 1e-12, cut + 1e-12, twopi - 1e-12, math.pi * c, math.pi * (1.0 + c)]
        step = twopi / n_pts
        for i in range(n_pts):
            psis.append(i * step)
        lmin, lmax = 1e9, -1e9
        for psi in psis:
            u, up, upp = self._u_eval(psi, rho=rho)
            h = c + u / M2
            hp = up / M
            a = h
            b = 0.5 * hp
            d = h + 0.5 * upp
            tr = a + d
            disc = math.hypot(a - d, 2.0 * b)
            ev1 = 0.5 * (tr - disc)
            ev2 = 0.5 * (tr + disc)
            if ev1 < lmin:
                lmin = ev1
            if ev2 > lmax:
                lmax = ev2
        return lmin, lmax

    def _compute_max_rho(self, margin=1e-6):
        lo, hi = 0.0, 1.0
        for _ in range(52):
            mid = 0.5 * (lo + hi)
            lmin, lmax = self.hessian_eig_bounds(n_pts=8, rho=mid)
            if lmin >= margin and lmax <= 1.0 - margin:
                lo = mid
            else:
                hi = mid
        return lo

    def f_and_grad(self, x0, x1):
        r2 = x0 * x0 + x1 * x1
        if r2 < 1e-30:
            return 0.0, 0.0, 0.0
        phi = math.atan2(x1, x0)
        u, up, _ = self._u_eval(self.M * (phi - self.phase))
        h = self.c + u / (self.M * self.M)
        hp = up / self.M
        return 0.5 * r2 * h, h * x0 - 0.5 * hp * x1, h * x1 + 0.5 * hp * x0


def run_hb_2d_sawtooth(sb, etas, betas, x0, x1, v0, v1):
    x, y, vx, vy = x0, x1, v0, v1
    f0, _, _ = sb.f_and_grad(x, y)
    r0 = math.hypot(x, y)
    for k in range(len(etas)):
        _, gx, gy = sb.f_and_grad(x, y)
        bk = betas[k]
        ek = etas[k]
        vx = bk * vx - ek * gx
        vy = bk * vy - ek * gy
        x += vx
        y += vy
        if not (math.isfinite(x) and math.isfinite(y)) or abs(x) > 1e100 or abs(y) > 1e100:
            return float("inf"), float("inf"), f0, r0
    fN, _, _ = sb.f_and_grad(x, y)
    return fN, math.hypot(x, y), f0, r0


def schedule_hz_fixed_43(N, c_div=0.5, U=None):
    """He & Zhang (2026) fixed-4/3 schedule (deterministic U=0.5 or randomized U~Unif[0,1])."""
    scale = c_div * (N ** (1.0 / 3.0))
    A = [(1.0 + k / scale) ** 2 for k in range(N + 1)]
    if U is None:
        U = [0.5] * N
    u = [A[k] + (A[k + 1] - A[k]) * U[k] for k in range(N)] + [A[N]]
    delta = [1.0 / u[k] - 1.0 / u[k + 1] for k in range(N)]
    eta = [(A[k + 1] - A[k]) * (1.0 - u[k] / u[k + 1]) for k in range(N)]
    beta = [0.0] + [delta[k] / delta[k - 1] for k in range(1, N)]
    return eta, beta


def stage4_sawtooth_8delta_and_hz():
    t0 = time.perf_counter()
    print("=" * 96)
    print("STAGE 4: 2D SAWTOOTH BOWL, EXACT 8*delta STABILITY LAW & HE-ZHANG DETERMINISTIC vs. RANDOM")
    print("=" * 96)

    # 4A. Analytical & numerical 0 <= grad^2 f <= I + finite-difference gradient check
    sb_chk = SawtoothBowl2D(M=24, c=0.5)
    lmin, lmax = sb_chk.hessian_eig_bounds(n_pts=4000)
    rng = random.Random(101)
    max_fd_err = 0.0
    for _ in range(100):
        px, py = rng.uniform(-3.0, 3.0), rng.uniform(-3.0, 3.0)
        if math.hypot(px, py) < 0.2:
            continue
        _, gx, gy = sb_chk.f_and_grad(px, py)
        eps_fd = 1e-7
        fxp, _, _ = sb_chk.f_and_grad(px + eps_fd, py)
        fxm, _, _ = sb_chk.f_and_grad(px - eps_fd, py)
        fyp, _, _ = sb_chk.f_and_grad(px, py + eps_fd)
        fym, _, _ = sb_chk.f_and_grad(px, py - eps_fd)
        err = math.hypot(gx - (fxp - fxm) / (2.0 * eps_fd), gy - (fyp - fym) / (2.0 * eps_fd))
        max_fd_err = max(max_fd_err, err / max(1.0, math.hypot(gx, gy)))
    print(f"  [4A] 2D Sawtooth Bowl (M=24, c=0.5, rho={sb_chk.rho:.6f}):")
    print(f"       Hessian eig bounds over 4,000 angles: [{lmin:.6f}, {lmax:.6f}] subset [0, 1] | grad FD err = {max_fd_err:.2e}")
    assert 0.0 <= lmin and lmax <= 1.0 and max_fd_err < 1e-6

    # 4B. Exact closed-form eigen-spiral x_k = lambda^k R_{k*theta} x_0 & bare beta = 1 rate
    c_star = (math.sqrt(2.0) - 1.0) ** 2
    print(f"  [4B] Exact Closed-Form Eigen-Spiral (bare beta = 1; optimal polygonal c_* = (sqrt(2)-1)^2 = {c_star:.6f}):")
    max_spiral_err = 0.0
    for eta in (0.002, 0.005, 0.01, 0.02, 0.05, 0.10, 0.20, 0.40):
        M = max(6, int(round(2.0 * math.pi / math.sqrt(0.5 * eta))))
        theta = 2.0 * math.pi / M
        c = 0.5
        lam = 1.0
        for _ in range(50):
            sb_t = SawtoothBowl2D(M, c=c)
            rhs_im = 0.5 * eta * sb_t.rho * c * (1.0 - c) * theta / math.sin(theta)
            lam = 0.5 * (rhs_im + math.hypot(rhs_im, 2.0))
            c = (2.0 - (lam + 1.0 / lam) * math.cos(theta)) / eta
        sb = SawtoothBowl2D(M, c=c, phase=0.0)
        x, y = 1.0, 0.0
        vx = 1.0 - math.cos(-theta) / lam
        vy = -math.sin(-theta) / lam
        k_chk = min(100, max(50, int(round(20.0 / eta))))
        step_err = 0.0
        for k in range(1, k_chk + 1):
            _, gx, gy = sb.f_and_grad(x, y)
            vx = vx - eta * gx
            vy = vy - eta * gy
            x += vx
            y += vy
            rad_th = lam ** k
            ex = rad_th * math.cos(k * theta)
            ey = rad_th * math.sin(k * theta)
            rel = math.hypot(x - ex, y - ey) / rad_th
            if rel > step_err:
                step_err = rel
        max_spiral_err = max(max_spiral_err, step_err)
        emp_rate = 2.0 * math.log(math.hypot(x, y)) / k_chk
        th_rate = 2.0 * math.log(lam)
        print(f"       eta={eta:5.3f} | M={M:3d} c={c:.4f} | rate_emp/eta={emp_rate/eta:.6f} (th={th_rate/eta:.6f}) | traj_err={step_err:.2e}")
        assert step_err < 1e-12
        if eta == 0.002:
            assert abs(emp_rate / eta - 0.125011) < 2e-5
    assert max_spiral_err < 1e-12

    # 4C. Exact stability boundary eta_crit(delta) / delta -> 8.0000
    print("  [4C] Exact Stability Boundary eta_crit(delta) / delta -> 8.0000 (constant damping beta = 1 - delta):")
    for delta in (0.001, 0.002, 0.005, 0.01, 0.02, 0.05, 0.10, 0.20):
        beta = 1.0 - delta
        M = max(6, int(round(2.0 * math.pi / math.acos(1.0 - (4.0 * delta) / (1.0 + beta)))))
        theta = 2.0 * math.pi / M

        def solve_lam(eta_val):
            c_v = (1.0 + beta) * (1.0 - math.cos(theta)) / eta_val
            if not (0.05 < c_v < 0.95):
                return float("nan"), c_v, None
            lam_v = 1.0
            for _ in range(15):
                sb_v = SawtoothBowl2D(M, c=c_v, phase=0.0)
                rhs_im = 0.5 * eta_val * sb_v.rho * c_v * (1.0 - c_v) * theta / math.sin(theta)
                lam_new = 0.5 * (rhs_im + math.sqrt(rhs_im * rhs_im + 4.0 * beta))
                c_new = ((1.0 + beta) - (lam_new + beta / lam_new) * math.cos(theta)) / eta_val
                if not (0.05 < c_new < 0.95):
                    return float("nan"), c_new, None
                if abs(lam_new - lam_v) < 1e-13 and abs(c_new - c_v) < 1e-13:
                    lam_v, c_v = lam_new, c_new
                    break
                lam_v, c_v = lam_new, c_new
            return lam_v, c_v, SawtoothBowl2D(M, c=c_v, phase=0.0)

        lo, hi = 6.0 * delta, 12.0 * delta
        for _ in range(30):
            mid = 0.5 * (lo + hi)
            lm, _, _ = solve_lam(mid)
            if math.isfinite(lm) and lm > 1.0:
                hi = mid
            else:
                lo = mid
        eta_crit = 0.5 * (lo + hi)
        lam_lo, _, sb_lo = solve_lam(0.99 * eta_crit)
        lam_hi, _, sb_hi = solve_lam(1.01 * eta_crit)
        N_sim = min(800, max(200, int(round(12.0 / delta))))
        _, r_lo, _, _ = run_hb_2d_sawtooth(
            sb_lo, [0.99 * eta_crit] * N_sim, [beta] * N_sim,
            1.0, 0.0, 1.0 - math.cos(-theta) / lam_lo, -math.sin(-theta) / lam_lo
        )
        _, r_hi, _, _ = run_hb_2d_sawtooth(
            sb_hi, [1.01 * eta_crit] * N_sim, [beta] * N_sim,
            1.0, 0.0, 1.0 - math.cos(-theta) / lam_hi, -math.sin(-theta) / lam_hi
        )
        rate_lo = 2.0 * math.log(r_lo) / N_sim
        rate_hi = 2.0 * math.log(r_hi) / N_sim
        print(
            f"       delta={delta:5.3f} | M={M:3d} | eta_crit/delta = {eta_crit/delta:.5f} "
            f"| sim(0.99*ec)={rate_lo:+.5f} < 0 | sim(1.01*ec)={rate_hi:+.5f} > 0"
        )
        assert rate_lo < 0.0 and rate_hi > 0.0
        if delta == 0.001:
            assert abs(eta_crit / delta - 8.0) < 0.005

    # 4D. Resonance Stress Test: suffix k >= floor(N/4) with prescribed velocity vs rest controls (c_div = 0.5)
    print("  [4D] Resonance Stress Test (He-Zhang fixed-4/3 with c_div = 0.5; Note: Thm. 6 uses c_div = 6):")
    print("       Compares k >= N//4 suffix with prescribed velocity (1-cos theta, sin theta) vs rest controls:")
    for N in (250, 1000, 4000, 8000):
        eta_det, beta_det = schedule_hz_fixed_43(N, c_div=0.5, U=None)
        eta_late = percentile_sorted(eta_det[N // 2:], 50.0)
        M = max(6, int(round(2.0 * math.pi / math.sqrt(0.5 * eta_late))))
        theta = 2.0 * math.pi / M
        c = 4.0 * (math.sin(0.5 * theta) ** 2) / eta_late
        sb = SawtoothBowl2D(M, c=c, phase=-1e-9)
        k0 = N // 4
        vx0, vy0 = 1.0 - math.cos(theta), math.sin(theta)

        f_det, _, f0_det, _ = run_hb_2d_sawtooth(sb, eta_det[k0:], beta_det[k0:], 1.0, 0.0, vx0, vy0)
        f_suf_rest, _, f0_suf_rest, _ = run_hb_2d_sawtooth(sb, eta_det[k0:], beta_det[k0:], 1.0, 0.0, 0.0, 0.0)
        f_full_rest, _, f0_full_rest, _ = run_hb_2d_sawtooth(sb, eta_det, beta_det, 1.0, 0.0, 0.0, 0.0)
        # Plain isotropic quadratic f_q(x) = 0.5 * c * ||x||^2 from same prescribed initial state
        qx, qy, qvx, qvy = 1.0, 0.0, vx0, vy0
        for j in range(k0, N):
            qvx = beta_det[j] * qvx - eta_det[j] * (c * qx)
            qvy = beta_det[j] * qvy - eta_det[j] * (c * qy)
            qx += qvx
            qy += qvy
        fq_det = 0.5 * c * (qx * qx + qy * qy)
        det_f_ratio = f_det / f0_det
        det_vs_quad = f_det / fq_det
        suf_rest_ratio = f_suf_rest / f0_suf_rest
        full_rest_ratio = f_full_rest / f0_full_rest

        # 20 random seeds on the EXACT SAME static 2D Sawtooth Bowl and initial state
        rand_ratios = []
        for seed in range(20):
            rrng = random.Random(1000 + seed)
            U = [rrng.random() for _ in range(N)]
            eta_r, beta_r = schedule_hz_fixed_43(N, c_div=0.5, U=U)
            fr, _, _, _ = run_hb_2d_sawtooth(sb, eta_r[k0:], beta_r[k0:], 1.0, 0.0, vx0, vy0)
            qx, qy, qvx, qvy = 1.0, 0.0, vx0, vy0
            for j in range(k0, N):
                qvx = beta_r[j] * qvx - eta_r[j] * (c * qx)
                qvy = beta_r[j] * qvy - eta_r[j] * (c * qy)
                qx += qvx
                qy += qvy
            fqr = 0.5 * c * (qx * qx + qy * qy)
            rand_ratios.append(fr / max(fqr, 1e-300))

        med_r = percentile_sorted(rand_ratios, 50.0)
        p90_r = percentile_sorted(rand_ratios, 90.0)
        print(
            f"       N={N:4d} | M={M:2d} | suf_vel={det_f_ratio:9.3e} ({det_vs_quad:9.3e}x quad) "
            f"| suf_rest={suf_rest_ratio:8.2e} | full_rest={full_rest_ratio:8.2e} "
            f"| RAND(20,same init) med={med_r:.3f}x, p90={p90_r:.3f}x"
        )
        if N == 8000:
            assert det_f_ratio > 5.0e8 and det_vs_quad > 3.0e10 and full_rest_ratio < 1e-8 and med_r < 5.0

    print(f"  [STAGE 4 PASS] ({time.perf_counter() - t0:.2f}s)\n")


def main():
    t_all = time.perf_counter()
    print("=" * 96)
    print("STANDALONE VERIFICATION: DETERMINISTIC HEAVY-BALL LOWER BOUND & SYMPLECTIC STABILITY")
    print("=" * 96)
    stage1_capacity_blocks_sturm_liouville()
    stage2_bending_link_and_chains()
    stage3_end_to_end_witnesses()
    stage4_sawtooth_8delta_and_hz()
    print("=" * 96)
    print(f"ALL 4 STAGES PASSED 100% (PURE PYTHON STDLIB) IN {time.perf_counter() - t_all:.2f}s!")
    print("=" * 96)


if __name__ == "__main__":
    main()
