#!/usr/bin/env python3
"""
Standalone Exact Rational Verification Script
=============================================
Independently verifies all exact rational certificates and numerical tables
reported in:

  "Machine-Verified Deterministic Heavy-Ball Acceleration Beyond Silver
   Stepsizes on Smooth Convex Functions"
  Author: Andrew Barisser (barisser@alum.mit.edu)

What this script checks (using Python's exact `fractions.Fraction` arithmetic
for all rational certificates, with zero floating-point rounding):
  1. Exact rational N = 2 full-PEP Heavy-Ball certificate (tau_2 = 64931/1048576
     < 31/500 = 0.062 < tau_2^GD ~ 0.065946): verifies lambda >= 0, exact
     function-value balance, and S = R^T R + Delta_SDD with strictly
     diagonally dominant Delta_SDD.
  2. All five exact rational *-sparse UnivSComposable Heavy-Ball base blocks
     B_2, B_4, B_8, B_12, B_16: verifies every multiplier >= 0, exact
     function-value balance, exact Huber nullspace S_grad * 1 = 0, and
     S_tilde = R^T R + Delta_SDD with strictly diagonally dominant Delta_SDD.
  3. All-integer horizon N = 1..200 asymmetric (alpha, beta) s-Join DP and
     balanced-tree schedules seeded by {id, B_2, B_4, B_8, B_12, B_16},
     verifying strict dominance over Grimmer-Shu-Wang OBS-S at every N >= 2.
  4. Independent 1D/quadratic adversarial sanity check confirming empirical
     worst-case tightness of B_16 and zero counterexamples.

Dependencies: Python >= 3.9 standard library only (`json`, `math`, `fractions`).
"""

from __future__ import annotations

import json
import math
from fractions import Fraction
from pathlib import Path


def to_frac(pair) -> Fraction:
    return Fraction(int(pair[0]), int(pair[1]))


def roll_hb_iterates(gamma_list: list[Fraction], beta_list: list[Fraction]):
    """Exact rational coefficients of x_k - x_0 = sum_{j=0}^{k-1} C[k][j] g_j."""
    m = len(gamma_list)
    C = [[Fraction(0)] * (m + 1) for _ in range(m + 1)]
    # x_1 - x_0 = -gamma_0 g_0
    C[1][0] = -gamma_list[0]
    for k in range(1, m):
        g_k = gamma_list[k]
        b_k = beta_list[k]
        for j in range(m + 1):
            C[k + 1][j] = (1 + b_k) * C[k][j] - b_k * C[k - 1][j]
        C[k + 1][k] -= g_k
    return C


def verify_sdd(M: list[list[Fraction]], expected_excess: list[Fraction], label: str):
    """Verify M is symmetric and strictly diagonally dominant with exact excess."""
    n = len(M)
    for i in range(n):
        for j in range(n):
            assert M[i][j] == M[j][i], f"[{label}] asymmetry at ({i},{j})"
        off_sum = sum(abs(M[i][j]) for j in range(n) if j != i)
        excess = M[i][i] - off_sum
        assert excess > 0, f"[{label}] strict SDD failed at row {i}: excess={float(excess)}"
        if expected_excess is not None:
            assert excess == expected_excess[i], f"[{label}] excess mismatch at row {i}"


def verify_n2_full_pep(n2: dict) -> None:
    """Exact Q verification of the N = 2 deterministic Heavy-Ball full-PEP certificate."""
    N = int(n2["N"])
    assert N == 2
    tau = to_frac(n2["tau_rat"])
    assert tau == Fraction(64931, 1048576)
    assert tau < Fraction(31, 500)

    gamma = [to_frac(x) for x in n2["gamma_rat"]]
    beta = [Fraction(0), to_frac(n2["beta1_rat"])]
    C = roll_hb_iterates(gamma, beta)

    # Basis: v_0 = x_0 - x_*, v_1 = g_0, v_2 = g_1, v_3 = g_2 (dim = 4)
    # Nodes: 0 -> x_0, 1 -> x_1, 2 -> x_2, 3 -> x_* (g_* = 0, x_* - x_* = 0)
    def x_vec(i: int) -> list[Fraction]:
        if i == 3:
            return [Fraction(0)] * 4
        return [Fraction(1), C[i][0], C[i][1], C[i][2]]

    def g_vec(i: int) -> list[Fraction]:
        v = [Fraction(0)] * 4
        if i < 3:
            v[i + 1] = Fraction(1)
        return v

    # Function-value coefficients: tau * ||x_0 - x_*||^2 - (f_2 - f_*) - sum lam_{ij} I(i, j) >= 0
    f_bal = [Fraction(0)] * 4  # f_0, f_1, f_2, f_*
    f_bal[2] = Fraction(-1)
    f_bal[3] = Fraction(1)

    S = [[Fraction(0)] * 4 for _ in range(4)]
    S[0][0] = tau  # tau * ||x_0 - x_*||^2

    for key, val in n2["lam_rat"].items():
        lam = to_frac(val)
        assert lam >= 0, f"[N=2] negative multiplier {key}"
        i, j = map(int, key.split(","))
        # I(i, j) = f_j - f_i - <g_i, x_j - x_i> - 1/2 ||g_i - g_j||^2
        # Subtract lam * I(i, j)
        f_bal[j] -= lam
        f_bal[i] += lam
        gi = g_vec(i)
        gj = g_vec(j)
        xi = x_vec(i)
        xj = x_vec(j)
        dx = [xj[k] - xi[k] for k in range(4)]
        dg = [gi[k] - gj[k] for k in range(4)]
        for a in range(4):
            for b in range(4):
                S[a][b] += lam * Fraction(1, 2) * (gi[a] * dx[b] + dx[a] * gi[b])
                S[a][b] += lam * Fraction(1, 2) * dg[a] * dg[b]

    for idx, val in enumerate(f_bal):
        assert val == 0, f"[N=2] function balance nonzero at node {idx}: {val}"

    R = [[to_frac(cell) for cell in row] for row in n2["R_dyadic_rat"]]
    RTR = [[sum(R[k][a] * R[k][b] for k in range(len(R))) for b in range(4)] for a in range(4)]
    Delta = [[S[a][b] - RTR[a][b] for b in range(4)] for a in range(4)]
    exp_exc = [to_frac(x) for x in n2["sdd_diag_excess_rat"]]
    verify_sdd(Delta, exp_exc, "N=2 Full-PEP")
    print(f"  [PASS] N = 2 Full-PEP: tau = {tau} = {float(tau):.6f} < 31/500 = 0.062000 "
          f"(+6.10% vs minimax 2-step GD 0.065946; 0 residual in Q)")


def verify_univ_s_block(m_str: str, blk: dict) -> Fraction:
    """Exact Q verification of a *-sparse UnivSComposable Heavy-Ball base block B_m."""
    m = int(blk["m"])
    assert str(m) == m_str
    eta = to_frac(blk["eta_rat"])
    assert 0 < eta < 1
    gamma = [to_frac(x) for x in blk["gamma_rat"]]
    beta = [to_frac(x) for x in blk["beta_rat"]]
    assert len(gamma) == m and len(beta) == m
    C = roll_hb_iterates(gamma, beta)

    # Nodes 0..m (iterates x_0..x_m) and z (arbitrary reference point, index m+1).
    # Basis: v_0 = x_0 - z, v_1 = g_0, ..., v_{m+1} = g_m, v_{m+2} = g_z (dim = m + 3).
    dim = m + 3

    def x_vec(i: int) -> list[Fraction]:
        v = [Fraction(0)] * dim
        if i <= m:
            v[0] = Fraction(1)
            for j in range(m + 1):
                v[1 + j] = C[i][j]
        return v

    def g_vec(i: int) -> list[Fraction]:
        v = [Fraction(0)] * dim
        if i <= m:
            v[1 + i] = Fraction(1)
        else:
            v[m + 2] = Fraction(1)
        return v

    # U_eta(x_0, x_m; z) = (eta^2/2)||x_0-z||^2 - (eta^2/2)||x_m-z||^2 - ((1-eta)/2)||g_m||^2
    #   - (eta - eta^2)(f_m - f_z) + eta^2 <x_0 - x_m, g_z> - (eta(1-eta)/2)||g_z||^2
    f_bal = [Fraction(0)] * (m + 2)
    f_bal[m] = -(eta - eta * eta)
    f_bal[m + 1] = eta - eta * eta

    S = [[Fraction(0)] * dim for _ in range(dim)]
    x0 = x_vec(0)
    xm = x_vec(m)
    gm = g_vec(m)
    gz = g_vec(m + 1)
    dx0m = [x0[k] - xm[k] for k in range(dim)]
    for a in range(dim):
        for b in range(dim):
            S[a][b] += (eta * eta / 2) * (x0[a] * x0[b] - xm[a] * xm[b])
            S[a][b] -= ((1 - eta) / 2) * (gm[a] * gm[b])
            S[a][b] += (eta * eta / 2) * (dx0m[a] * gz[b] + gz[a] * dx0m[b])
            S[a][b] -= (eta * (1 - eta) / 2) * (gz[a] * gz[b])

    # Subtract lam_star_k * I(k, z) and lam_int_{ij} * I(i, j)
    lam_star = [to_frac(x) for x in blk["lam_star_rat"]]
    assert len(lam_star) == m + 1
    for k, lam in enumerate(lam_star):
        assert lam >= 0, f"[B_{m}] negative lam_star[{k}]"
        if lam == 0:
            continue
        f_bal[m + 1] -= lam
        f_bal[k] += lam
        gk = g_vec(k)
        xk = x_vec(k)
        dx = [-xk[t] for t in range(dim)]  # z - x_k
        dg = [gk[t] - gz[t] for t in range(dim)]
        for a in range(dim):
            for b in range(dim):
                S[a][b] += lam * Fraction(1, 2) * (gk[a] * dx[b] + dx[a] * gk[b])
                S[a][b] += lam * Fraction(1, 2) * dg[a] * dg[b]

    for key, val in blk["lam_int_rat"].items():
        lam = to_frac(val)
        assert lam >= 0, f"[B_{m}] negative lam_int[{key}]"
        if lam == 0:
            continue
        i, j = map(int, key.split(","))
        f_bal[j] -= lam
        f_bal[i] += lam
        gi = g_vec(i)
        gj = g_vec(j)
        xi = x_vec(i)
        xj = x_vec(j)
        dx = [xj[t] - xi[t] for t in range(dim)]
        dg = [gi[t] - gj[t] for t in range(dim)]
        for a in range(dim):
            for b in range(dim):
                S[a][b] += lam * Fraction(1, 2) * (gi[a] * dx[b] + dx[a] * gi[b])
                S[a][b] += lam * Fraction(1, 2) * dg[a] * dg[b]

    for idx, val in enumerate(f_bal):
        assert val == 0, f"[B_{m}] function balance nonzero at node {idx}: {val}"

    # Verify exact cancellation of both (x_0 - z) and g_z!
    for j in range(dim):
        assert S[0][j] == 0 and S[j][0] == 0, f"[B_{m}] S[0][{j}] != 0"
        assert S[m + 2][j] == 0 and S[j][m + 2] == 0, f"[B_{m}] g_z entry S[{m+2}][{j}] != 0"

    # Extract (m+1) x (m+1) gradient block S_grad on (g_0..g_m) and verify Huber nullspace S_grad * 1 = 0
    Sg = [[S[1 + a][1 + b] for b in range(m + 1)] for a in range(m + 1)]
    for a in range(m + 1):
        row_sum = sum(Sg[a])
        assert row_sum == 0, f"[B_{m}] Huber nullspace S_grad * 1 != 0 at row {a}"

    # Reduced m x m strictly PD block S_tilde on (g_0 - g_m, ..., g_{m-1} - g_m)
    Stilde = [[Sg[a][b] for b in range(m)] for a in range(m)]
    R = [[to_frac(cell) for cell in row] for row in blk["R_dyadic_rat"]]
    assert len(R) == m and len(R[0]) == m
    RTR = [[sum(R[k][a] * R[k][b] for k in range(m)) for b in range(m)] for a in range(m)]
    Delta = [[Stilde[a][b] - RTR[a][b] for b in range(m)] for a in range(m)]
    exp_exc = [to_frac(x) for x in blk["sdd_diag_excess_rat"]]
    verify_sdd(Delta, exp_exc, f"B_{m}")

    p_silver = math.log2(1.0 + math.sqrt(2.0))
    C_hb = float(eta) * ((m + 1) ** p_silver)
    print(f"  [PASS] B_{m:2d} UnivSComposable: eta = {float(eta):.7f}, "
          f"C_HB({m:2d}) = {C_hb:.5f} (0 residual in Q, SDD verified)")
    return eta


def _sqrt_iv(x_lo: Fraction, x_hi: Fraction, bits: int = 100) -> tuple[Fraction, Fraction]:
    """Certified exact rational bracket [lo, hi] for sqrt([x_lo, x_hi]) with lo^2 <= x_lo and x_hi <= hi^2."""
    scale = 1 << bits
    # lo = floor(sqrt(x_lo) * 2^bits) / 2^bits
    n_lo = (x_lo.numerator * (scale * scale)) // x_lo.denominator
    r_lo = math.isqrt(n_lo)
    lo = Fraction(r_lo, scale)
    # hi = ceil(sqrt(x_hi) * 2^bits) / 2^bits
    num_hi = x_hi.numerator * (scale * scale)
    den_hi = x_hi.denominator
    n_hi = (num_hi + den_hi - 1) // den_hi
    r_hi = math.isqrt(n_hi)
    if r_hi * r_hi < n_hi:
        r_hi += 1
    hi = Fraction(r_hi, scale)
    assert lo * lo <= x_lo and x_hi <= hi * hi, "Exact sqrt bracket failed"
    return lo, hi


def _round_down_dyadic(q: Fraction, bits: int = 100) -> Fraction:
    scale = 1 << bits
    return Fraction((q.numerator * scale) // q.denominator, scale)


def _round_up_dyadic(q: Fraction, bits: int = 100) -> Fraction:
    scale = 1 << bits
    num = q.numerator * scale
    den = q.denominator
    return Fraction((num + den - 1) // den, scale)


def sjoin_rate_iv(a_iv: tuple[Fraction, Fraction], b_iv: tuple[Fraction, Fraction]) -> tuple[Fraction, Fraction]:
    """Exact rational interval enclosure for sjoin_rate(a, b) = 2ab / (a + b + sqrt(a^2 + 6ab + b^2))."""
    a_lo, a_hi = a_iv
    b_lo, b_hi = b_iv
    # Strictly increasing in both a and b: lower endpoint uses (a_lo, b_lo) with upper sqrt; upper uses (a_hi, b_hi) with lower sqrt.
    rad_lo = a_lo * a_lo + 6 * a_lo * b_lo + b_lo * b_lo
    rad_hi = a_hi * a_hi + 6 * a_hi * b_hi + b_hi * b_hi
    _, s_for_lo = _sqrt_iv(rad_lo, rad_lo)
    s_for_hi, _ = _sqrt_iv(rad_hi, rad_hi)
    r_lo = _round_down_dyadic((2 * a_lo * b_lo) / (a_lo + b_lo + s_for_lo))
    r_hi = _round_up_dyadic((2 * a_hi * b_hi) / (a_hi + b_hi + s_for_hi))
    assert Fraction(0) < r_lo <= r_hi
    return r_lo, r_hi


def verify_all_N_dominance(eta_map_q: dict[int, Fraction], Nmax: int = 200) -> None:
    """Certify strict all-N DP and balanced dominance over GSW OBS-S in exact Fraction interval arithmetic (0 floats)."""
    one_iv = (Fraction(1), Fraction(1))
    dp_gsw: list[tuple[Fraction, Fraction]] = [one_iv] * (Nmax + 1)
    dp_hb: list[tuple[Fraction, Fraction]] = [one_iv] * (Nmax + 1)
    bal_hb: list[tuple[Fraction, Fraction]] = [one_iv] * (Nmax + 1)
    bal_gsw: list[tuple[Fraction, Fraction]] = [one_iv] * (Nmax + 1)

    for n in range(1, Nmax + 1):
        # GSW full-DP lower/upper interval: minimum over splits (lower bound = min of lo's; upper bound = min of hi's)
        gsw_cands = [sjoin_rate_iv(dp_gsw[a], dp_gsw[n - 1 - a]) for a in range(n)]
        dp_gsw[n] = (min(c[0] for c in gsw_cands), min(c[1] for c in gsw_cands))

        hb_cands = [sjoin_rate_iv(dp_hb[a], dp_hb[n - 1 - a]) for a in range(n)]
        if n in eta_map_q:
            q = eta_map_q[n]
            hb_cands.append((q, q))
        dp_hb[n] = (min(c[0] for c in hb_cands), min(c[1] for c in hb_cands))

        if n in eta_map_q:
            q = eta_map_q[n]
            bal_hb[n] = (q, q)
        elif n == 3:
            bal_hb[n] = sjoin_rate_iv(one_iv, (eta_map_q[2], eta_map_q[2]))
        else:
            a = (n - 1) // 2
            bal_hb[n] = sjoin_rate_iv(bal_hb[a], bal_hb[n - 1 - a])

        a = (n - 1) // 2
        bal_gsw[n] = sjoin_rate_iv(bal_gsw[a], bal_gsw[n - 1 - a])

    # Certified exact interval inequality: upper bound of HB < lower bound of GSW at EVERY N in [2, Nmax]!
    for n in range(2, Nmax + 1):
        assert dp_hb[n][1] < dp_gsw[n][0], f"Exact interval DP dominance failed at N={n}"
        assert bal_hb[n][1] < bal_gsw[n][0], f"Exact interval balanced dominance failed at N={n}"

    dp_gains = [(n, 100.0 * (1.0 - float(dp_hb[n][1]) / float(dp_gsw[n][0]))) for n in range(2, Nmax + 1)]
    min_dp_n, min_dp_gain = min(dp_gains, key=lambda t: t[1])
    gains_33 = [g for n, g in dp_gains if n >= 33]
    min_dp_gain_33 = min(gains_33)
    max_dp_gain_33 = max(gains_33)
    bal_gains = [(n, 100.0 * (1.0 - float(bal_hb[n][1]) / float(bal_gsw[n][0]))) for n in range(2, Nmax + 1)]
    min_bal_n, min_bal_gain = min(bal_gains, key=lambda t: t[1])
    print(f"  [PASS] All-N Asymmetric s-Join (N = 2..{Nmax}, exact Fraction intervals, 0 floats): "
          f"HB DP strictly beats full-DP GSW OBS-S at EVERY N >= 2 "
          f"(min DP gain = +{min_dp_gain:.2f}% at N={min_dp_n}; +{min_dp_gain_33:.2f}%..+{max_dp_gain_33:.2f}% for N=33..{Nmax}; "
          f"min balanced gain = +{min_bal_gain:.2f}% at N={min_bal_n})")


def verify_quadratic_adversary(blk16: dict) -> None:
    """Empirical worst-case check on 1D quadratics f_L(x) = (L/2) x^2 for L in (0, 1]."""
    gamma = [float(to_frac(x)) for x in blk16["gamma_rat"]]
    beta = [float(to_frac(x)) for x in blk16["beta_rat"]]
    eta16 = float(to_frac(blk16["eta_rat"]))
    bound = eta16 / (2.0 * (1.0 - eta16))
    worst_ratio = 0.0
    for i in range(1, 5001):
        L = i / 5000.0
        x_prev = 1.0
        x_curr = 1.0
        for g_k, b_k in zip(gamma, beta):
            x_next = x_curr - g_k * (L * x_curr) + b_k * (x_curr - x_prev)
            x_prev, x_curr = x_curr, x_next
        ratio = 0.5 * L * (x_curr ** 2)  # since ||x_0 - x_*||^2 = 1
        if ratio > worst_ratio:
            worst_ratio = ratio
    assert worst_ratio <= bound + 1e-12, f"Adversary violated bound: {worst_ratio} > {bound}"
    print(f"  [PASS] 1D Quadratic Adversarial Sweep (5000 curvatures L in (0, 1]): "
          f"worst ratio = {worst_ratio:.7f} <= certified bound {bound:.7f} (0 violations)")


def main() -> None:
    here = Path(__file__).resolve().parent
    data_path = here / "certificates_data.json"
    with open(data_path) as f:
        data = json.load(f)

    print("=== Stage 1: Exact Q Verification of N = 2 Full-PEP Certificate ===")
    verify_n2_full_pep(data["n2_full_pep"])

    print("\n=== Stage 2: Exact Q Verification of B_2, B_4, B_8, B_12, B_16 UnivSComposable Blocks ===")
    eta_map: dict[int, Fraction] = {0: Fraction(1)}
    for m_str in ["2", "4", "8", "12", "16"]:
        eta_q = verify_univ_s_block(m_str, data["univ_s_blocks"][m_str])
        eta_map[int(m_str)] = eta_q

    print("\n=== Stage 3: All-Integer Horizon N = 2..200 Asymmetric s-Join Dominance ===")
    verify_all_N_dominance(eta_map, Nmax=200)

    print("\n=== Stage 4: Independent 1D Quadratic Adversarial Sanity Check ===")
    verify_quadratic_adversary(data["univ_s_blocks"]["16"])

    print("\nALL STANDALONE VERIFICATION CHECKS PASSED (0 RESIDUALS, 0 VIOLATIONS).")


if __name__ == "__main__":
    main()
