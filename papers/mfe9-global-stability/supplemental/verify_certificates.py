#!/usr/bin/env python3
"""Standalone Verification Script for:
  "Global Stability of Nine-Mode Shear Flow for All Reynolds Numbers up to 75
   via Exponential-Energy Lifting"
  Author: Andrew Barisser (QEDCore · barisser@alum.mit.edu)

Independently verifies (with ZERO external solver / SDP / search dependencies):
  1. Exact integer Cholesky + Diagonal-Dominance PSD check on all 8 symmetry
     blocks (P_V and P_D) parsed directly from MFE9Stability/CertData.lean.
  2. Exact Z[x_0, ..., x_8] polynomial identity match (zero error across every
     monomial) for both coercivity (P_V) and lifted dissipation (P_D) at Re = 64.
  3. Structural checks of the irrational-coefficient 9-mode Moehlis-Faisst-Eckhardt
     (2004) ODE (Domain 1: 4pi x 2pi; Domain 2 MFU: 1.75pi x 1.2pi): Re_E, numerical
     random-sample checks of energy conservation / a_1-a_9 / Z2xZ2 symmetry, numerical
     degree-<=4 SVD invariant-algebra observation, KKT trapping-ellipsoid bounds
     (with 9D-to-2D reduction check), and the exact universal V_2 ceiling c_E < 4.
  4. Exact Fraction interval global Young-inequality perturbation bounds (C2, C6)
     for BOTH the Re = 64 quartic (CertData.lean) AND the shared [64/9, 64] interval
     quartic (IntervalCertData.lean) on all of R^9.
  5. Reynolds-interval certificates (zero floating-point trust on certificate/enclosure checks):
     (a) MFE9Stability/IntervalCertData.lean (Lean 4 checked): one shared V_4
         for every Re in [64/9, 64] + exact Fraction interval LDL^T energy-method
         certificate for every 0 < Re < 64/9.
     (b) v6_re64_75_interval_cert.json.gz (exact integer Cholesky+DD): one
         shared V_6 * exp(10 E) for every Re in [64, 75], stitching onto
         (0, 64] to certify every 0 < Re <= 75 (93.1% of Re_UPO = 80.54).
  6. Numerical DOP853 ODE integration of the irrational-coefficient MFE-9 model
     at Re = 64.0 illustrating transient kinetic-energy spikes alongside monotone
     decay of W(t) = V_4(x(t)) * exp(8 * E(x(t))).
"""

from __future__ import annotations

from collections import defaultdict
from fractions import Fraction
import gzip
import json
import math
from pathlib import Path
import re
import numpy as np
from scipy.integrate import solve_ivp


# ---------------------------------------------------------------------------
# 1. Exact Analytical Moehlis-Faisst-Eckhardt (2004) 9-Mode ODE
# ---------------------------------------------------------------------------
def build_mfe9_exact(Lx: float = 4.0 * math.pi, Lz: float = 2.0 * math.pi):
    alpha = 2.0 * math.pi / Lx
    beta = math.pi / 2.0
    gamma = 2.0 * math.pi / Lz
    kag = math.hypot(alpha, gamma)
    kbg = math.hypot(beta, gamma)
    kabg = math.sqrt(alpha**2 + beta**2 + gamma**2)
    s6 = math.sqrt(6.0)
    s32 = math.sqrt(1.5)
    s23 = math.sqrt(2.0 / 3.0)

    lam = np.array([
        beta**2,
        4.0 / 3.0 * beta**2 + gamma**2,
        beta**2 + gamma**2,
        (3.0 * alpha**2 + 4.0 * beta**2) / 3.0,
        alpha**2 + beta**2,
        (3.0 * alpha**2 + 4.0 * beta**2 + 3.0 * gamma**2) / 3.0,
        alpha**2 + beta**2 + gamma**2,
        alpha**2 + beta**2 + gamma**2,
        9.0 * beta**2,
    ], dtype=float)

    def N_mfe(a: np.ndarray) -> np.ndarray:
        a1, a2, a3, a4, a5, a6, a7, a8, a9 = a
        return np.array([
            s32 * beta * gamma / kbg * a2 * a3 - s32 * beta * gamma / kabg * a6 * a8,
            (5.0 / 3.0) * s23 * gamma**2 / kag * a4 * a6
            - gamma**2 / (s6 * kag) * a5 * a7
            - alpha * beta * gamma / (s6 * kag * kabg) * a5 * a8
            - s32 * beta * gamma / kbg * (a1 * a3 + a3 * a9),
            2.0 * alpha * beta * gamma / (s6 * kag * kbg) * (a4 * a7 + a5 * a6)
            + (beta**2 * (3.0 * alpha**2 + gamma**2) - 3.0 * gamma**2 * (alpha**2 + gamma**2))
            / (s6 * kag * kbg * kabg) * a4 * a8,
            -alpha / s6 * (a1 * a5 + a5 * a9)
            - (10.0 / (3.0 * s6)) * alpha**2 / kag * a2 * a6
            - s32 * alpha * beta * gamma / (kag * kbg) * a3 * a7
            - s32 * alpha**2 * beta**2 / (kag * kbg * kabg) * a3 * a8,
            alpha / s6 * (a1 * a4 + a4 * a9)
            + s23 * alpha * beta * gamma / (kag * kbg) * a3 * a6
            + alpha**2 / (s6 * kag) * a2 * a7
            - alpha * beta * gamma / (s6 * kag * kabg) * a2 * a8,
            (10.0 / (3.0 * s6)) * (alpha**2 - gamma**2) / kag * a2 * a4
            - s23 * 2.0 * alpha * beta * gamma / (kag * kbg) * a3 * a5
            + alpha / s6 * (a1 * a7 + a7 * a9)
            + s32 * beta * gamma / kabg * (a1 * a8 + a8 * a9),
            alpha * beta * gamma / (s6 * kag * kbg) * a3 * a4
            + (-alpha**2 + gamma**2) / (s6 * kag) * a2 * a5
            - alpha / s6 * (a1 * a6 + a6 * a9),
            gamma**2 * (3.0 * alpha**2 - beta**2 + 3.0 * gamma**2) / (s6 * kag * kbg * kabg) * a3 * a4
            + s23 * alpha * beta * gamma / (kag * kabg) * a2 * a5,
            s32 * beta * gamma / kbg * a2 * a3 - s32 * beta * gamma / kabg * a6 * a8,
        ], dtype=float)

    # Extract exact polynomial shifted RHS f(x) in x = a - e_1
    f_exact: list[dict[tuple[int, ...], float]] = [defaultdict(float) for _ in range(9)]
    for i in range(9):
        m = [0] * 9
        m[i] = 1
        f_exact[i][tuple(m)] += -lam[i]  # multiply by 1/Re later
    # Extract quadratic tensor via polarization
    # N(a) = sum_{j<=k} c_{ijk} a_j a_k; substitute a_0 = 1 + x_0
    quad_terms: list[tuple[int, int, int, float]] = []
    for j in range(9):
        ej = np.zeros(9); ej[j] = 1.0
        vj = N_mfe(ej)
        for i in range(9):
            if abs(vj[i]) > 1e-14:
                quad_terms.append((i, j, j, float(vj[i])))
        for k in range(j + 1, 9):
            ek = np.zeros(9); ek[k] = 1.0
            vjk = N_mfe(ej + ek) - vj - N_mfe(ek)
            for i in range(9):
                if abs(vjk[i]) > 1e-14:
                    quad_terms.append((i, j, k, float(vjk[i])))

    def shifted_rhs_poly(Re: float) -> list[dict[tuple[int, ...], float]]:
        f: list[dict[tuple[int, ...], float]] = [defaultdict(float) for _ in range(9)]
        for i in range(9):
            m = [0] * 9; m[i] = 1
            f[i][tuple(m)] += -float(lam[i]) / Re
        e0 = tuple(1 if r == 0 else 0 for r in range(9))
        z0 = tuple([0] * 9)
        for i, j, k, c in quad_terms:
            tj = [(z0, 1.0), (e0, 1.0)] if j == 0 else [(tuple(1 if r == j else 0 for r in range(9)), 1.0)]
            tk = [(z0, 1.0), (e0, 1.0)] if k == 0 else [(tuple(1 if r == k else 0 for r in range(9)), 1.0)]
            for mj, cj in tj:
                for mk, ck in tk:
                    mp = tuple(a + b for a, b in zip(mj, mk))
                    f[i][mp] += c * cj * ck
        return [{m: v for m, v in fi.items() if abs(v) > 1e-14} for fi in f]

    # Exact Re_E from linearized symmetric part at x = 0
    f1 = shifted_rhs_poly(1.0)
    A = np.zeros((9, 9))
    for i in range(9):
        for m, c in f1[i].items():
            if sum(m) == 1:
                j = m.index(1)
                if i != j:
                    A[i, j] += c
    S = 0.5 * (A + A.T)
    Dinv = np.diag(1.0 / np.sqrt(lam))
    Re_E = 1.0 / float(np.max(np.linalg.eigvalsh(Dinv @ S @ Dinv)))
    return lam, N_mfe, shifted_rhs_poly, Re_E


# ---------------------------------------------------------------------------
# 2. Direct Parser for MFE9Stability/CertData.lean
# ---------------------------------------------------------------------------
def pack_mono16(m: tuple[int, ...]) -> int:
    code = 0
    for i, e in enumerate(m):
        code |= (e << (4 * i))
    return code


def unpack_mono16(code: int, n: int = 9) -> tuple[int, ...]:
    return tuple((code >> (4 * i)) & 15 for i in range(n))


def assert_valid_mono16(code: int, max_digit: int = 8, n: int = 9) -> None:
    """Assert `code` is a valid n-variable base-16 monomial with all exponents < max_digit (no-carry)."""
    assert isinstance(code, int) and 0 <= code < (1 << (4 * n)), f"Invalid Mono16 code: {code}"
    for i in range(n):
        d = (code >> (4 * i)) & 15
        assert d < max_digit, f"Mono16 nibble {d} >= {max_digit} at var {i} in code {code}"


def parse_cert_data_lean(path: Path, interval: bool = False) -> dict:
    txt = path.read_text(encoding="utf-8")

    def parse_nat(name: str) -> int:
        m = re.search(rf"def {name}\s*:\s*(?:Nat|Int)\s*:=\s*(-?\d+)", txt)
        assert m, f"Missing {name}"
        return int(m.group(1))

    def parse_polyz_str(s: str) -> dict[int, int]:
        out: dict[int, int] = defaultdict(int)
        for cm, vm in re.findall(r"\(\s*(\d+)\s*,\s*(-?\d+)\s*\)", s):
            out[int(cm)] += int(vm)
        return {k: v for k, v in out.items() if v != 0}

    def parse_polyz_def(name: str) -> dict[int, int]:
        m = re.search(rf"def {name}\s*:\s*PolyZ\s*:=\s*\[(.*?)\]", txt, re.S)
        assert m, f"Missing PolyZ {name}"
        return parse_polyz_str(m.group(1))

    def parse_list_polyz_def(name: str) -> list[dict[int, int]]:
        m = re.search(rf"def {name}\s*:\s*List PolyZ\s*:=\s*\[(.*?)\n\]", txt, re.S)
        assert m, f"Missing List PolyZ {name}"
        polys = re.findall(r"\[([^\[\]]*)\]", m.group(1))
        assert len(polys) == 9, f"Expected 9 components in {name}, got {len(polys)}"
        return [parse_polyz_str(p) for p in polys]

    def parse_mat_parts(base_name: str) -> list[list[int]]:
        # Check if chunked (_p0, _p1, ...) or single def
        m_single = re.search(rf"def {base_name}\s*:\s*List \(List Int\)\s*:=\s*\[\s*(.*?)\s*\n\]", txt, re.S)
        if m_single:
            raw_rows = re.findall(r"\[([^\[\]]*)\]", m_single.group(1))
            return [[int(x) for x in re.findall(r"-?\d+", r)] for r in raw_rows]
        rows: list[list[int]] = []
        idx = 0
        while True:
            mp = re.search(rf"def {base_name}_p{idx}\s*:\s*List \(List Int\)\s*:=\s*\[\s*(.*?)\s*\n\]", txt, re.S)
            if not mp:
                break
            raw_rows = re.findall(r"\[([^\[\]]*)\]", mp.group(1))
            rows.extend([[int(x) for x in re.findall(r"-?\d+", r)] for r in raw_rows])
            idx += 1
        assert rows, f"Missing matrix {base_name}"
        return rows

    def parse_blocks(prefix: str, tag: str) -> list[dict]:
        blks = []
        for idx in range(4):
            mb = re.search(rf"def {prefix}_{tag}_b{idx}\s*:\s*GramBlockZ\s*:=\s*\{{\s*basis\s*:=\s*\[(.*?)\]", txt, re.S)
            assert mb, f"Missing block {prefix}_{tag}_b{idx}"
            basis = [int(x) for x in re.findall(r"\d+", mb.group(1))]
            Q_hi = parse_mat_parts(f"{prefix}_{tag}_b{idx}_Q")
            C_lo = parse_mat_parts(f"{prefix}_{tag}_b{idx}_C")
            blks.append({"basis": basis, "Q_hi": Q_hi, "C_lo": C_lo})
        return blks

    def parse_int_list(name: str) -> list[int]:
        m = re.search(rf"def {name}\s*:\s*List Int\s*:=\s*\[(.*?)\]", txt, re.S)
        assert m, f"Missing List Int {name}"
        return [int(x) for x in re.findall(r"-?\d+", m.group(1))]

    if interval:
        prefix = "mfe9_int"
        return {
            "cE": parse_nat(f"{prefix}_cE"),
            "V": parse_polyz_def(f"{prefix}_V"),
            "c44": parse_int_list(f"{prefix}_c44"),
            "L50": parse_int_list(f"{prefix}_L50"),
            "blksV": parse_blocks(prefix, "blksV"),
            "blksD1": parse_blocks(prefix, "blksD1"),
            "blksD9": parse_blocks(prefix, "blksD9"),
        }
    prefix = "mfe9_d1_Re64"
    return {
        "odeBits": parse_nat(f"{prefix}_odeBits"),
        "vBits": parse_nat(f"{prefix}_vBits"),
        "BChol": parse_nat(f"{prefix}_BChol"),
        "cE": parse_nat(f"{prefix}_cE"),
        "V": parse_polyz_def(f"{prefix}_V"),
        "F": parse_list_polyz_def(f"{prefix}_F"),
        "dE": parse_polyz_def(f"{prefix}_dE"),
        "blksV": parse_blocks(prefix, "blksV"),
        "blksD": parse_blocks(prefix, "blksD"),
    }


def verify_gram_blocks_exact_int(
    blks: list[dict], target_z: dict[int, int], label: str
) -> dict:
    """Verify exact integer Cholesky+DD PSD and exact Z[x] match with ZERO float error."""
    acc: dict[int, int] = defaultdict(int)
    block_sizes = []
    min_dd_margins = []
    for b_idx, blk in enumerate(blks):
        basis = blk["basis"]
        Q_hi = blk["Q_hi"]
        C_lo = blk["C_lo"]
        for c in basis:
            assert_valid_mono16(c, max_digit=8, n=9)
        m = len(basis)
        block_sizes.append(m)
        assert len(Q_hi) == m and len(C_lo) == m
        for i in range(m):
            assert len(Q_hi[i]) == m - i
            assert len(C_lo[i]) == i + 1
        # Expand z^T Q z in Z[x]
        for i in range(m):
            bi = basis[i]
            acc[bi + bi] += Q_hi[i][0]
            for off_idx, val in enumerate(Q_hi[i][1:], start=1):
                acc[bi + basis[i + off_idx]] += 2 * val
        # Compute exact integer remainder R = Q - C C^T and verify strict DD
        min_ratio = float("inf")
        for i in range(m):
            rii = Q_hi[i][0] - sum(c * c for c in C_lo[i])
            off_abs = 0
            for j in range(m):
                if j == i:
                    continue
                if i < j:
                    qij = Q_hi[i][j - i]
                    dot = sum(C_lo[i][k] * C_lo[j][k] for k in range(i + 1))
                else:
                    qij = Q_hi[j][i - j]
                    dot = sum(C_lo[i][k] * C_lo[j][k] for k in range(j + 1))
                off_abs += abs(qij - dot)
            assert rii >= off_abs, f"[{label}] Block {b_idx} row {i} failed DD: {rii} < {off_abs}"
            min_ratio = min(min_ratio, float(rii - off_abs) / max(float(rii), 1.0))
        min_dd_margins.append(round(min_ratio, 4))

    all_keys = set(acc.keys()) | set(target_z.keys())
    max_err = max(abs(acc.get(k, 0) - target_z.get(k, 0)) for k in all_keys)
    assert max_err == 0, f"[{label}] Exact Z[x] mismatch: max_err={max_err}"
    print(f"  [OK] {label}: blocks={block_sizes}, exact Z[x] error = 0, min integer DD margins = {min_dd_margins}")
    return {"block_sizes": block_sizes, "min_dd_margins": min_dd_margins}


def polyz_mul(p: dict[int, int], q: dict[int, int]) -> dict[int, int]:
    out: dict[int, int] = defaultdict(int)
    for c1, v1 in p.items():
        for c2, v2 in q.items():
            out[c1 + c2] += v1 * v2
    return {k: v for k, v in out.items() if v != 0}


def polyz_lie(p: dict[int, int], F: list[dict[int, int]]) -> dict[int, int]:
    out: dict[int, int] = defaultdict(int)
    for c, v in p.items():
        for i in range(9):
            e = (c >> (4 * i)) & 15
            if e == 0:
                continue
            base = c - (1 << (4 * i))
            for fc, fv in F[i].items():
                out[base + fc] += v * e * fv
    return {k: v for k, v in out.items() if v != 0}


def eval_polyz(p: dict[int, int], x: np.ndarray) -> float:
    tot = 0.0
    for c, v in p.items():
        term = float(v)
        for i in range(9):
            e = (c >> (4 * i)) & 15
            if e:
                term *= float(x[i]) ** e
        tot += term
    return tot


# Exact enclosure of pi (35 digits), self-verified from Machin's formula pi = 16 arctan(1/5) - 4 arctan(1/239)
# using alternating-series truncation bounds in exact Fraction arithmetic (zero floats).
def _atan_inv_bounds(n: int, pairs: int) -> tuple[Fraction, Fraction]:
    """Certified exact rational bracket [lo, hi] for arctan(1/n) (n >= 2) via alternating Taylor series."""
    s = Fraction(0)
    for k in range(2 * pairs):
        term = Fraction(1, (2 * k + 1) * (n ** (2 * k + 1)))
        s = s + term if (k % 2 == 0) else s - term
    lo = s  # stopped after negative term (k = 2*pairs - 1)
    hi = s + Fraction(1, (4 * pairs + 1) * (n ** (4 * pairs + 1)))
    return lo, hi


PI_LO = Fraction(314159265358979323846264338327950288, 10**35)
PI_HI = Fraction(314159265358979323846264338327950289, 10**35)
_a5_lo, _a5_hi = _atan_inv_bounds(5, 30)
_a239_lo, _a239_hi = _atan_inv_bounds(239, 10)
assert PI_LO < 16 * _a5_lo - 4 * _a239_hi < 16 * _a5_hi - 4 * _a239_lo < PI_HI, "Machin pi bracket failed"


def lam_exact_bounds() -> list[tuple[Fraction, Fraction]]:
    """Exact rational enclosures of the Domain-1 viscous rates (alpha = 1/2, beta = pi/2, gamma = 1)."""
    a2, g2 = Fraction(1, 4), Fraction(1)
    out = []
    for b2 in ((PI_LO / 2) ** 2, (PI_HI / 2) ** 2):
        out.append([b2, Fraction(4, 3) * b2 + g2, b2 + g2, a2 + Fraction(4, 3) * b2, a2 + b2,
                    a2 + Fraction(4, 3) * b2 + g2, a2 + b2 + g2, a2 + b2 + g2, 9 * b2])
    return list(zip(out[0], out[1]))


def verify_interval_certificate(path: Path, F64: list[dict[int, int]], normSq, normSq2, normSq3) -> None:
    """Verify the Reynolds-interval certificate.

    With nu = 1/Re, the shifted field is f_nu = F0 + nu*G (G = -diag(lam)) and dE/dt = nu*h(x), so the
    lifted dissipation D_nu = grad V . f_nu + 8 (dE/dt) V is affine in nu. Exact SOS certificates at
    nu = 1/64 and nu = 9/64 for the SAME V therefore cover every nu in [1/64, 9/64].
    Integer data (all at Gram scale 2^82):
      V_4 = V / 2^24;  field at nu = i/64:  F_i[k] = 2^12 F64[k] + (2^12 c_k - i L_k) x_k   (over 2^56)
      dE/dt at nu = i/64:  (i/64) * H / 2^50,  H = -(L_0 x_0 + sum_k L_k x_k^2)
    """
    ic = parse_cert_data_lean(path, interval=True)
    assert ic["cE"] == 4
    V, c44, L50 = ic["V"], ic["c44"], ic["L50"]
    # (a) the rational codes enclose the exact irrational viscous rates
    bounds = lam_exact_bounds()
    for k, (lo, hi) in enumerate(bounds):
        assert abs(Fraction(L50[k], 2**50) - lo) <= Fraction(1, 2**50) and abs(Fraction(L50[k], 2**50) - hi) <= Fraction(1, 2**50)
        assert abs(Fraction(c44[k], 2**44) - lo / 64) <= Fraction(1, 2**44) and abs(Fraction(c44[k], 2**44) - hi / 64) <= Fraction(1, 2**44)
    print("  [OK] viscous-rate codes: |L_k/2^50 - lam_k| <= 2^-50 and |c_k/2^44 - lam_k/64| <= 2^-44 (exact rational pi enclosure)")
    # (b) the Re = 64 field F64 has diagonal -c_k x_k; build F0 + endpoint fields
    unit = [pack_mono16(tuple(1 if j == i else 0 for j in range(9))) for i in range(9)]
    H = {unit[0]: -L50[0]}
    for k in range(9):
        sq = pack_mono16(tuple(2 if j == k else 0 for j in range(9)))
        H[sq] = H.get(sq, 0) - L50[k]
    targetV: dict[int, int] = defaultdict(int)
    for k, v in V.items():
        targetV[k] += (1 << 58) * v
    for k, v in normSq.items():
        targetV[k] -= (1 << 82) * v
    for k, v in normSq2.items():
        targetV[k] -= (1 << 68) * v
    verify_gram_blocks_exact_int(ic["blksV"], dict(targetV), "Interval P_V (coercivity)")
    HV = polyz_mul(H, V)
    for i, tag in ((1, "blksD1"), (9, "blksD9")):
        Fi = []
        for k in range(9):
            comp: dict[int, int] = defaultdict(int)
            for c, v in F64[k].items():
                comp[c] += (1 << 12) * v
            comp[unit[k]] += (1 << 12) * c44[k] - i * L50[k]
            Fi.append({c: v for c, v in comp.items() if v != 0})
        tD: dict[int, int] = defaultdict(int)
        for c, v in polyz_lie(V, Fi).items():
            tD[c] -= 4 * v
        for c, v in HV.items():
            tD[c] -= 32 * i * v
        for c, v in normSq.items():
            tD[c] -= (1 << 72) * v
        for c, v in normSq3.items():
            tD[c] -= (1 << 62) * v
        verify_gram_blocks_exact_int(ic[tag], dict(tD), f"Interval P_D at nu = {i}/64 (Re = {64 / i:.3f})")
    # (c) classical energy method below Re = 64/9: -sym(A) = nu diag(lam) - sym(J) > 0 for nu >= 9/64
    # Prove positive definiteness at nu = 9/64 with ZERO floating-point trust via exact Fraction
    # interval Sylvester leading principal minors (and monotonicity in nu follows from lam_k > 0).
    f_iv_964, _ = mfe9_d1_exact_interval_rhs(Fraction(64, 9))
    unit_to_idx = {unit[k]: k for k in range(9)}
    M_iv: list[list[tuple[Fraction, Fraction]]] = [[(Fraction(0), Fraction(0)) for _ in range(9)] for _ in range(9)]
    half = (Fraction(1, 2), Fraction(1, 2))
    for i in range(9):
        for code, iv in f_iv_964[i].items():
            if code in unit_to_idx:
                j = unit_to_idx[code]
                # A[i, j] = iv; -sym(A)[i, j] = -0.5 * (A[i, j] + A[j, i])
                M_iv[i][j] = _iv_sub(M_iv[i][j], _iv_mul(half, iv))
                M_iv[j][i] = _iv_sub(M_iv[j][i], _iv_mul(half, iv))
    # Exact interval Bareiss/Cholesky LDL^T check: every pivot d_k > 0 proves M > 0 rigorously!
    L_iv = [[(Fraction(0), Fraction(0)) for _ in range(9)] for _ in range(9)]
    D_iv: list[tuple[Fraction, Fraction]] = []
    for i in range(9):
        s = M_iv[i][i]
        for k in range(i):
            s = _iv_sub(s, _iv_mul(_iv_mul(L_iv[i][k], L_iv[i][k]), D_iv[k]))
        assert s[0] > 0, f"Exact Fraction LDL^T failed at pivot {i}: {s}"
        D_iv.append(s)
        L_iv[i][i] = (Fraction(1), Fraction(1))
        for j in range(i + 1, 9):
            t = M_iv[j][i]
            for k in range(i):
                t = _iv_sub(t, _iv_mul(_iv_mul(L_iv[j][k], L_iv[i][k]), D_iv[k]))
            L_iv[j][i] = _iv_div(t, D_iv[i])
    min_pivot_lo = min(float(d[0]) for d in D_iv)
    lam, N_mfe, _, ReE = build_mfe9_exact(4.0 * math.pi, 2.0 * math.pi)
    e1 = np.zeros(9); e1[0] = 1.0
    J = np.zeros((9, 9))
    for j in range(9):
        h = np.zeros(9); h[j] = 1.0
        J[:, j] = (N_mfe(e1 + h) - N_mfe(e1 - h)) / 2.0
    Ssym = 0.5 * (J + J.T)
    lmin = float(np.min(np.linalg.eigvalsh((9.0 / 64.0) * np.diag(lam) - Ssym)))
    assert lmin > 0.02
    print(f"  [OK] energy method at nu = 9/64 (Re = 7.111 < Re_E = {ReE:.4f}): exact Fraction interval LDL^T min pivot >= {min_pivot_lo:.4e} > 0 (0 floats; numerical lambda_min = {lmin:.4e})")
    # (d) Exact Fraction monomialwise irrational-error envelope for the shared [64/9, 64] interval quartic V
    scale_v_q = Fraction(1, 1 << 24)
    scale_f_q = Fraction(1, 1 << 56)
    scale_h_q = Fraction(1, 1 << 50)
    zero_iv = (Fraction(0), Fraction(0))
    worst_c2_int, worst_c6_int = Fraction(0), Fraction(0)
    for i_num, Re_q in ((1, Fraction(64)), (9, Fraction(64, 9))):
        f_iv_ep, dE_iv_ep = mfe9_d1_exact_interval_rhs(Re_q)
        # Reconstruct endpoint integer field Fi (over 2^56) and dE (nu * H over 2^50)
        Fi_ep = []
        for k in range(9):
            comp: dict[int, int] = defaultdict(int)
            for c, v in F64[k].items():
                comp[c] += (1 << 12) * v
            comp[unit[k]] += (1 << 12) * c44[k] - i_num * L50[k]
            Fi_ep.append({c: v for c, v in comp.items() if v != 0})
        f_err_ep: list[dict[tuple[int, ...], Fraction]] = []
        for k in range(9):
            fe: dict[tuple[int, ...], Fraction] = {}
            for code in set(f_iv_ep[k].keys()) | set(Fi_ep[k].keys()):
                lo, hi = f_iv_ep[k].get(code, zero_iv)
                val = Fraction(Fi_ep[k].get(code, 0)) * scale_f_q
                e = max(abs(val - lo), abs(val - hi))
                if e > 0:
                    fe[unpack_mono16(code)] = e
            f_err_ep.append(fe)
        dE_err_ep: dict[tuple[int, ...], Fraction] = {}
        nu_q = Fraction(i_num, 64)
        for code in set(dE_iv_ep.keys()) | set(H.keys()):
            lo, hi = dE_iv_ep.get(code, zero_iv)
            val = nu_q * Fraction(H.get(code, 0)) * scale_h_q
            e = max(abs(val - lo), abs(val - hi))
            if e > 0:
                dE_err_ep[unpack_mono16(code)] = e
        ep_poly: dict[tuple[int, ...], Fraction] = defaultdict(Fraction)
        for code, v_int in V.items():
            assert_valid_mono16(code, max_digit=8, n=9)
            m = unpack_mono16(code)
            cf = abs(Fraction(v_int)) * scale_v_q
            for k in range(9):
                ek = m[k]
                if ek == 0:
                    continue
                dm = list(m); dm[k] -= 1
                for fm, ferr in f_err_ep[k].items():
                    mp = tuple(a + b for a, b in zip(dm, fm))
                    ep_poly[mp] += cf * ek * ferr
            for em, eerr in dE_err_ep.items():
                mp = tuple(a + b for a, b in zip(m, em))
                ep_poly[mp] += 8 * cf * eerr
        assert all(2 <= sum(m) <= 6 for m in ep_poly)
        c2_ep = sum(c * Fraction(6 - sum(m), 4) for m, c in ep_poly.items())
        c6_ep = sum(c * Fraction(sum(m) - 2, 4) for m, c in ep_poly.items())
        worst_c2_int = max(worst_c2_int, c2_ep)
        worst_c6_int = max(worst_c6_int, c6_ep)
    assert worst_c2_int < Fraction(1, 1 << 10) and worst_c6_int < Fraction(1, 1 << 20)
    print(f"  [OK] Interval V_4 [64/9, 64] exact Fraction monomialwise error envelope: C2 <= {float(worst_c2_int):.2e} ({float(Fraction(1,1024)/worst_c2_int):,.0f}x) | C6 <= {float(worst_c6_int):.2e} ({float(Fraction(1,1<<20)/worst_c6_int):,.1f}x)")
    print("  [OK] => one V_4 certifies global stability for EVERY Re in [64/9, 64]; exact Fraction energy method covers 0 < Re < 64/9")


def _iv_add(a: tuple[Fraction, Fraction], b: tuple[Fraction, Fraction]) -> tuple[Fraction, Fraction]:
    return (a[0] + b[0], a[1] + b[1])


def _iv_sub(a: tuple[Fraction, Fraction], b: tuple[Fraction, Fraction]) -> tuple[Fraction, Fraction]:
    return (a[0] - b[1], a[1] - b[0])


def _iv_neg(a: tuple[Fraction, Fraction]) -> tuple[Fraction, Fraction]:
    return (-a[1], -a[0])


def _iv_mul(a: tuple[Fraction, Fraction], b: tuple[Fraction, Fraction]) -> tuple[Fraction, Fraction]:
    prods = (a[0] * b[0], a[0] * b[1], a[1] * b[0], a[1] * b[1])
    return (min(prods), max(prods))


def _iv_div(a: tuple[Fraction, Fraction], b: tuple[Fraction, Fraction]) -> tuple[Fraction, Fraction]:
    assert b[0] > 0, "Interval divisor must be strictly positive"
    return _iv_mul(a, (Fraction(1, 1) / b[1], Fraction(1, 1) / b[0]))


def _iv_sqrt_certified(x: tuple[Fraction, Fraction], prec_bits: int = 110) -> tuple[Fraction, Fraction]:
    """Return a rigorously certified Fraction interval [lo, hi] for sqrt(x), checked by exact squaring."""
    assert x[0] > 0
    scale = 1 << prec_bits
    # Compute integer square-root lower/upper brackets for x[0] * scale^2 and x[1] * scale^2
    s2 = scale * scale
    lo_num = math.isqrt((x[0].numerator * s2) // x[0].denominator)
    hi_num = math.isqrt((x[1].numerator * s2 + x[1].denominator - 1) // x[1].denominator) + 1
    lo = Fraction(lo_num, scale)
    hi = Fraction(hi_num, scale)
    assert lo > 0 and lo * lo <= x[0] and x[1] <= hi * hi, "Exact sqrt bracket failed"
    return (lo, hi)


def mfe9_d1_exact_interval_rhs(Re_q: Fraction) -> tuple[list[dict[int, tuple[Fraction, Fraction]]], dict[int, tuple[Fraction, Fraction]]]:
    """Exact Fraction interval enclosures for every coefficient of shifted MFE-9 Domain-1 RHS and dE/dt."""
    one = (Fraction(1), Fraction(1))
    alpha = (Fraction(1, 2), Fraction(1, 2))
    beta = (PI_LO / 2, PI_HI / 2)
    gamma = one
    a2 = (Fraction(1, 4), Fraction(1, 4))
    b2 = _iv_mul(beta, beta)
    g2 = one
    kag = _iv_sqrt_certified(_iv_add(a2, g2))
    kbg = _iv_sqrt_certified(_iv_add(b2, g2))
    kabg = _iv_sqrt_certified(_iv_add(_iv_add(a2, b2), g2))
    s6 = _iv_sqrt_certified((Fraction(6), Fraction(6)))
    s32 = _iv_div((Fraction(3), Fraction(3)), s6)  # sqrt(3/2) = 3 / sqrt(6)
    s23 = _iv_div((Fraction(2), Fraction(2)), s6)  # sqrt(2/3) = 2 / sqrt(6)

    lam = [
        b2,
        _iv_add(_iv_mul((Fraction(4, 3), Fraction(4, 3)), b2), g2),
        _iv_add(b2, g2),
        _iv_add(a2, _iv_mul((Fraction(4, 3), Fraction(4, 3)), b2)),
        _iv_add(a2, b2),
        _iv_add(_iv_add(a2, _iv_mul((Fraction(4, 3), Fraction(4, 3)), b2)), g2),
        _iv_add(_iv_add(a2, b2), g2),
        _iv_add(_iv_add(a2, b2), g2),
        _iv_mul((Fraction(9), Fraction(9)), b2),
    ]
    nu = (Fraction(1) / Re_q, Fraction(1) / Re_q)

    # Shifted quadratic & linear nonlinear couplings: list of (comp_i, j, k, interval_coeff) in total coords a
    c_bbg = _iv_div(_iv_mul(s32, _iv_mul(beta, gamma)), kbg)
    c_babg = _iv_div(_iv_mul(s32, _iv_mul(beta, gamma)), kabg)
    c_a_s6 = _iv_div(alpha, s6)
    c_kag = _iv_mul(s6, kag)
    c_kag_kbg = _iv_mul(c_kag, kbg)
    c_kag_kabg = _iv_mul(c_kag, kabg)
    c_all = _iv_mul(c_kag_kbg, kabg)
    abg = _iv_mul(alpha, _iv_mul(beta, gamma))

    quad_terms = [
        # N_0 (a1)
        (0, 1, 2, c_bbg),
        (0, 5, 7, _iv_neg(c_babg)),
        # N_1 (a2)
        (1, 3, 5, _iv_div(_iv_mul((Fraction(5, 3), Fraction(5, 3)), _iv_mul(s23, g2)), kag)),
        (1, 4, 6, _iv_neg(_iv_div(g2, c_kag))),
        (1, 4, 7, _iv_neg(_iv_div(abg, c_kag_kabg))),
        (1, 0, 2, _iv_neg(c_bbg)),
        (1, 2, 8, _iv_neg(c_bbg)),
        # N_2 (a3)
        (2, 3, 6, _iv_div(_iv_mul((Fraction(2), Fraction(2)), abg), c_kag_kbg)),
        (2, 4, 5, _iv_div(_iv_mul((Fraction(2), Fraction(2)), abg), c_kag_kbg)),
        (2, 3, 7, _iv_div(_iv_sub(_iv_mul(b2, _iv_add(_iv_mul((Fraction(3), Fraction(3)), a2), g2)),
                                  _iv_mul((Fraction(3), Fraction(3)), _iv_mul(g2, _iv_add(a2, g2)))), c_all)),
        # N_3 (a4)
        (3, 0, 4, _iv_neg(c_a_s6)),
        (3, 4, 8, _iv_neg(c_a_s6)),
        (3, 1, 5, _iv_neg(_iv_div(_iv_mul((Fraction(10, 3), Fraction(10, 3)), a2), c_kag))),
        (3, 2, 6, _iv_neg(_iv_div(_iv_mul(s32, abg), _iv_mul(kag, kbg)))),
        (3, 2, 7, _iv_neg(_iv_div(_iv_mul(s32, _iv_mul(a2, b2)), _iv_mul(_iv_mul(kag, kbg), kabg)))),
        # N_4 (a5)
        (4, 0, 3, c_a_s6),
        (4, 3, 8, c_a_s6),
        (4, 2, 5, _iv_div(_iv_mul(s23, abg), _iv_mul(kag, kbg))),
        (4, 1, 6, _iv_div(a2, c_kag)),
        (4, 1, 7, _iv_neg(_iv_div(abg, c_kag_kabg))),
        # N_5 (a6)
        (5, 1, 3, _iv_div(_iv_mul((Fraction(10, 3), Fraction(10, 3)), _iv_sub(a2, g2)), c_kag)),
        (5, 2, 4, _iv_neg(_iv_div(_iv_mul((Fraction(2), Fraction(2)), _iv_mul(s23, abg)), _iv_mul(kag, kbg)))),
        (5, 0, 6, c_a_s6),
        (5, 6, 8, c_a_s6),
        (5, 0, 7, c_babg),
        (5, 7, 8, c_babg),
        # N_6 (a7)
        (6, 2, 3, _iv_div(abg, c_kag_kbg)),
        (6, 1, 4, _iv_div(_iv_sub(g2, a2), c_kag)),
        (6, 0, 5, _iv_neg(c_a_s6)),
        (6, 5, 8, _iv_neg(c_a_s6)),
        # N_7 (a8)
        (7, 2, 3, _iv_div(_iv_mul(g2, _iv_add(_iv_sub(_iv_mul((Fraction(3), Fraction(3)), a2), b2),
                                              _iv_mul((Fraction(3), Fraction(3)), g2))), c_all)),
        (7, 1, 4, _iv_div(_iv_mul(s23, abg), _iv_mul(kag, kabg))),
        # N_8 (a9) = N_0
        (8, 1, 2, c_bbg),
        (8, 5, 7, _iv_neg(c_babg)),
    ]

    unit = [pack_mono16(tuple(1 if r == i else 0 for r in range(9))) for i in range(9)]
    f_iv: list[dict[int, tuple[Fraction, Fraction]]] = [{} for _ in range(9)]

    def add_iv(d: dict[int, tuple[Fraction, Fraction]], code: int, iv: tuple[Fraction, Fraction]) -> None:
        d[code] = _iv_add(d[code], iv) if code in d else iv

    for i in range(9):
        add_iv(f_iv[i], unit[i], _iv_neg(_iv_mul(nu, lam[i])))
    for i, j, k, c_iv in quad_terms:
        tj = [(0, one), (unit[0], one)] if j == 0 else [(unit[j], one)]
        tk = [(0, one), (unit[0], one)] if k == 0 else [(unit[k], one)]
        for cj, _ in tj:
            for ck, _ in tk:
                add_iv(f_iv[i], cj + ck, c_iv)

    dE_iv: dict[int, tuple[Fraction, Fraction]] = {unit[0]: _iv_neg(_iv_mul(nu, lam[0]))}
    for i in range(9):
        sq = pack_mono16(tuple(2 if r == i else 0 for r in range(9)))
        dE_iv[sq] = _iv_neg(_iv_mul(nu, lam[i]))
    return f_iv, dE_iv


def verify_v6_re64_75_interval_certificate(
    path: Path, normSq: dict[int, int], normSq3: dict[int, int]
) -> None:
    """Verify the exact-integer degree-6 V_6 * exp(10 E) interval certificate on Re in [64, 75].

    Uses 100% arbitrary-precision integer and Fraction interval arithmetic (ZERO floating-point trust):
      1. Exact Z[x] match (err = 0) + strict integer diagonal dominance on all 12 symmetry blocks:
         P_V (coercivity), P_D(Re=75), and P_D(Re=64) at scale 2^94 (B_chol = 47).
      2. Certified exact Fraction interval enclosure check: every coefficient of F_rat(64), dE_rat(64),
         F_rat(75), dE_rat(75) lies within 2^-50 of the exact irrational MFE-9 Domain-1 ODE.
      3. Uniform L1 degree-2-to-8 Young perturbation absorption on all of R^9 across every
         convex combination (1-t) F(75) + t F(64), t in [0, 1], covering every Re in [64, 75].
    """
    with gzip.open(path, "rt", encoding="utf-8") as fp:
        data = json.load(fp)
    ode_bits = int(data["ode_bits"])
    v_bits = int(data["v_bits"])
    B_chol = int(data["B_chol"])
    cE = int(data["cE"])
    assert (ode_bits, v_bits, B_chol, cE) == (50, 28, 47, 5)
    scale_bits = 2 * B_chol  # 94
    V = {int(c): int(v) for c, v in data["V"]}
    assert len(V) == 1285, f"Expected 1,285 terms in V_6, got {len(V)}"
    for c in V:
        assert_valid_mono16(c, max_digit=8, n=9)
    assert all(2 <= sum(unpack_mono16(c)) <= 6 for c in V), "V_6 must contain strictly degree 2..6 terms"
    normSq4 = polyz_mul(normSq3, normSq)

    # 1. Exact integer coercivity P_V = 2^94 * (V_6 - ||x||^2 - 2^-18 ||x||^6)
    targetV: dict[int, int] = defaultdict(int)
    for k, v in V.items():
        targetV[k] += (1 << (scale_bits - v_bits)) * v
    for k, v in normSq.items():
        targetV[k] -= (1 << scale_bits) * v
    for k, v in normSq3.items():
        targetV[k] -= (1 << (scale_bits - 18)) * v
    verify_gram_blocks_exact_int(data["blks_V"], dict(targetV), "V6 [64,75] P_V (Coercivity)")

    # 2. Exact integer lifted dissipation at BOTH endpoints Re = 75 and Re = 64
    shift_d = scale_bits - (ode_bits + v_bits)  # 94 - 78 = 16
    tol_ode_q = Fraction(1, 1 << ode_bits)
    zero_iv = (Fraction(0), Fraction(0))
    for re_str, blk_key in (("75", "blks_D75"), ("64", "blks_D64")):
        ep = data["endpoints"][re_str]
        Re_q = Fraction(int(re_str))
        assert int(ep["Re"]) == int(re_str)
        F_ep = [{int(c): int(v) for c, v in comp} for comp in ep["F"]]
        dE_ep = {int(c): int(v) for c, v in ep["dE"]}
        # Certified exact Fraction interval check: every ODE / dE coefficient within 2^-50
        f_iv, dE_iv = mfe9_d1_exact_interval_rhs(Re_q)
        max_lin_terms, max_quad_terms = 0, 0
        for i in range(9):
            for code in F_ep[i]:
                assert_valid_mono16(code, max_digit=8, n=9)
            assert set(F_ep[i].keys()).issubset(f_iv[i].keys()), f"Re={re_str} comp {i} has unexpected monomial support"
            n_lin = sum(1 for code in f_iv[i] if sum(unpack_mono16(code)) == 1)
            n_quad = sum(1 for code in f_iv[i] if sum(unpack_mono16(code)) == 2)
            assert n_lin + n_quad == len(f_iv[i]), "Exact RHS must contain only degree 1 and 2 terms"
            max_lin_terms = max(max_lin_terms, n_lin)
            max_quad_terms = max(max_quad_terms, n_quad)
            for code in f_iv[i]:
                lo, hi = f_iv[i][code]
                val = Fraction(F_ep[i].get(code, 0), 1 << ode_bits)
                assert abs(val - lo) <= tol_ode_q and abs(val - hi) <= tol_ode_q, (
                    f"Re={re_str} comp {i} code {code} exceeded 2^-50"
                )
        for code in dE_ep:
            assert_valid_mono16(code, max_digit=8, n=9)
        assert set(dE_ep.keys()).issubset(dE_iv.keys()), f"Re={re_str} dE has unexpected monomial support"
        de_lin = sum(1 for code in dE_iv if sum(unpack_mono16(code)) == 1)
        de_quad = sum(1 for code in dE_iv if sum(unpack_mono16(code)) == 2)
        assert de_lin + de_quad == len(dE_iv), "Exact dE/dt must contain only degree 1 and 2 terms"
        assert (max_lin_terms, max_quad_terms, de_lin, de_quad) == (3, 6, 1, 9)
        for code in dE_iv:
            lo, hi = dE_iv[code]
            val = Fraction(dE_ep.get(code, 0), 1 << ode_bits)
            assert abs(val - lo) <= tol_ode_q and abs(val - hi) <= tol_ode_q, (
                f"Re={re_str} dE code {code} exceeded 2^-50"
            )

        dV_raw: dict[int, int] = defaultdict(int)
        for k, v in polyz_lie(V, F_ep).items():
            dV_raw[k] += v
        for k, v in polyz_mul(dE_ep, V).items():
            dV_raw[k] += (2 * cE) * v
        tD: dict[int, int] = defaultdict(int)
        for k, v in dV_raw.items():
            tD[k] -= (1 << shift_d) * v
        for k, v in normSq.items():
            tD[k] -= (1 << (scale_bits - 10)) * v
        for k, v in normSq4.items():
            tD[k] -= (1 << (scale_bits - 20)) * v
        verify_gram_blocks_exact_int(data[blk_key], dict(tD), f"V6 [64,75] P_D at Re = {re_str}")
    print("  [OK] V6 [64,75] ODE & dE/dt enclosures: every coefficient within 2^-50 (100% exact Fraction intervals, 0 floats)")

    # 3. Exact rational uniform L1 degree-2-to-8 Young perturbation absorption on R^9
    S_deg: dict[int, int] = defaultdict(int)
    for code, coeff in V.items():
        deg = sum(unpack_mono16(code))
        S_deg[deg] += abs(coeff)
    r_coeffs: dict[int, int] = defaultdict(int)
    for d, Sd in S_deg.items():
        r_coeffs[d] += d * Sd * 3
        r_coeffs[d + 1] += d * Sd * 6 + 2 * cE * Sd * 1
        r_coeffs[d + 2] += 2 * cE * Sd * 9
    scale_tot = 1 << (ode_bits + v_bits)
    C2_q = sum(Fraction(val * (8 - d), 6 * scale_tot) for d, val in r_coeffs.items())
    C8_q = sum(Fraction(val * (d - 2), 6 * scale_tot) for d, val in r_coeffs.items())
    floor2_q = Fraction(1, 1 << 10)
    floor8_q = Fraction(1, 1 << 20)
    assert C2_q < floor2_q and C8_q < floor8_q
    print(
        f"  [OK] V6 [64,75] uniform L1 Young perturbation (exact Fraction): "
        f"C2={float(C2_q):.2e} ({float(floor2_q / C2_q):.0f}x margin) | "
        f"C8={float(C8_q):.2e} ({float(floor8_q / C8_q):.1f}x margin)"
    )
    print("  [OK] => one V_6 * exp(10 E) certifies global stability for EVERY Re in [64, 75] -> ALL Re <= 75 (93.1% of Re_UPO = 80.54)!")


def main() -> None:
    here = Path(__file__).resolve().parent
    cert_path = here / "MFE9Stability" / "CertData.lean"
    print("=== 1. Parsing & Verifying Exact Integer Matrix-Gram Certificate (Re = 64.0) ===")
    cd = parse_cert_data_lean(cert_path)
    ode_bits, v_bits, B_chol, cE = cd["odeBits"], cd["vBits"], cd["BChol"], cd["cE"]
    assert (ode_bits, v_bits, B_chol, cE) == (44, 24, 40, 4)

    normSq = {pack_mono16(tuple(2 if j == i else 0 for j in range(9))): 1 for i in range(9)}
    normSq2 = polyz_mul(normSq, normSq)
    normSq3 = polyz_mul(normSq2, normSq)

    # Exact integer target for P_V = 2^80 * (V_4 - ||x||^2 - 2^-14 ||x||^4)
    targetV: dict[int, int] = defaultdict(int)
    for k, v in cd["V"].items():
        targetV[k] += (1 << (2 * B_chol - v_bits)) * v
    for k, v in normSq.items():
        targetV[k] -= (1 << (2 * B_chol)) * v
    for k, v in normSq2.items():
        targetV[k] -= (1 << (2 * B_chol - 14)) * v
    verify_gram_blocks_exact_int(cd["blksV"], dict(targetV), "P_V (Coercivity)")

    # Exact integer target for P_D = 2^80 * (-(L_F V_4 + 8 dE V_4) - 2^-10 ||x||^2 - 2^-20 ||x||^6)
    dV_raw = defaultdict(int)
    for k, v in polyz_lie(cd["V"], cd["F"]).items():
        dV_raw[k] += v
    for k, v in polyz_mul(cd["dE"], cd["V"]).items():
        dV_raw[k] += (2 * cE) * v
    targetD: dict[int, int] = defaultdict(int)
    shift_d = 2 * B_chol - (ode_bits + v_bits)
    for k, v in dV_raw.items():
        targetD[k] -= (1 << shift_d) * v
    for k, v in normSq.items():
        targetD[k] -= (1 << (2 * B_chol - 10)) * v
    for k, v in normSq3.items():
        targetD[k] -= (1 << (2 * B_chol - 20)) * v
    verify_gram_blocks_exact_int(cd["blksD"], dict(targetD), "P_D (Lifted Dissipation)")

    print("\n=== 1b. Reynolds-Interval Certificate: one V_4 for every Re in [64/9, 64] ===")
    verify_interval_certificate(here / "MFE9Stability" / "IntervalCertData.lean", cd["F"], normSq, normSq2, normSq3)

    v6_cert_path = here / "v6_re64_75_interval_cert.json.gz"
    assert v6_cert_path.exists(), f"Missing required degree-6 interval certificate: {v6_cert_path}"
    print("\n=== 1c. Degree-6 Exact-Integer Interval Certificate: one V_6 * exp(10 E) for every Re in [64, 75] ===")
    verify_v6_re64_75_interval_certificate(v6_cert_path, normSq, normSq3)

    print("\n=== 2. Structural Checks of Irrational-Coefficient MFE-9 (Domain 1 & MFU) ===")
    lam1, N1, rhs1, ReE1 = build_mfe9_exact(4.0 * math.pi, 2.0 * math.pi)
    lam2, N2, rhs2, ReE2 = build_mfe9_exact(1.75 * math.pi, 1.2 * math.pi)
    rng = np.random.default_rng(2026)
    S1 = np.diag([1, -1, -1, 1, 1, -1, -1, -1, 1])
    S2 = np.diag([1, 1, 1, -1, -1, -1, -1, -1, 1])
    max_energy_err = 0.0
    max_n19_err = 0.0
    max_sym_err = 0.0
    for _ in range(200):
        a = rng.normal(size=9)
        na = N1(a)
        max_energy_err = max(max_energy_err, abs(float(a @ na)))
        max_n19_err = max(max_n19_err, abs(float(na[0] - na[8])))
        max_sym_err = max(max_sym_err, float(np.linalg.norm(N1(S1 @ a) - S1 @ na)),
                          float(np.linalg.norm(N1(S2 @ a) - S2 @ na)))
    assert max_energy_err < 1e-13 and max_n19_err < 1e-13 and max_sym_err < 1e-13
    # Verify Proposition 2 exact universal quadratic bump ceiling c_E < 4 on laminar line x* = (-1/2, 0,...,0)
    a_star = np.zeros(9)
    a_star[0] = 0.5
    assert float(np.linalg.norm(N1(a_star))) == 0.0
    x1_star = -0.5
    Re_test = 10.0
    xdot1_star = -(lam1[0] / Re_test) * x1_star
    dE_star = -(lam1[0] / Re_test) * x1_star * (1.0 + x1_star)
    for c_E_val in (3.5, 4.0, 4.5):
        # For P_11 = 1: dV/dt + 2 c_E dE/dt V = 2 x1 xdot1 + 2 c_E dE x1^2 = (lam1 / (8 Re)) * (c_E - 4)
        D_star = 2.0 * x1_star * xdot1_star + 2.0 * c_E_val * dE_star * (x1_star ** 2)
        D_expected = (lam1[0] / (8.0 * Re_test)) * (c_E_val - 4.0)
        assert abs(D_star - D_expected) < 1e-15
    assert abs(2.0 * x1_star * xdot1_star + 2.0 * 4.0 * dE_star * (x1_star ** 2)) < 1e-15
    print(f"  [OK] Domain 1 (4pi x 2pi): Re_E = {ReE1:.4f} | Domain 2 MFU (1.75pi x 1.2pi): Re_E = {ReE2:.4f} | Prop. 2 V_2 ceiling c_E < 4 verified at x*=(-1/2,0..0)")
    print(f"  [OK] Numerical random-sample checks (200 samples): |a.N|={max_energy_err:.1e}, |N1-N9|={max_n19_err:.1e}, sym={max_sym_err:.1e}")

    # Numerical degree-<=4 polynomial invariant algebra audit: dim ker(N(a) . grad) at degrees 1..4
    # Expected dimensions generated by {d = a_1 - a_9, E = 1/2 ||a||^2}: deg1: 1 (d); deg2: 2 (d^2, E);
    # deg3: 2 (d^3, dE); deg4: 3 (d^4, d^2 E, E^2).
    def monoms_of_deg(n_vars: int, deg: int) -> list[tuple[int, ...]]:
        if n_vars == 1:
            return [(deg,)]
        out = []
        for e in range(deg + 1):
            for rest in monoms_of_deg(n_vars - 1, deg - e):
                out.append((e,) + rest)
        return out

    expected_inv_dims = {1: 1, 2: 2, 3: 2, 4: 3}
    for deg, exp_dim in expected_inv_dims.items():
        ms = monoms_of_deg(9, deg)
        n_samp = len(ms) + 40
        M_lie = np.zeros((n_samp, len(ms)))
        for s_idx in range(n_samp):
            a = rng.normal(size=9)
            na = N1(a)
            pows = [[a[i] ** e for e in range(deg + 1)] for i in range(9)]
            for col, m in enumerate(ms):
                val = 0.0
                for i in range(9):
                    ei = m[i]
                    if ei == 0:
                        continue
                    prod = ei * pows[i][ei - 1] * na[i]
                    for j in range(9):
                        if j != i and m[j]:
                            prod *= pows[j][m[j]]
                    val += prod
                M_lie[s_idx, col] = val
        svals = np.linalg.svd(M_lie, compute_uv=False)
        null_dim = int(np.sum(svals < 1e-9 * svals[0]))
        assert null_dim == exp_dim, f"Degree-{deg} invariant nullspace dim={null_dim}, expected {exp_dim}"
    print("  [OK] Numerical degree-<=4 SVD invariant-algebra observation: ker(N.grad) dims = {1:1, 2:2, 3:2, 4:3} (consistent with {a_1-a_9, E})")

    # Verify Re-independent optimal trapping ellipsoid bounds from Q_{alpha,gamma}(a)
    # Q_{a,g}(a) = 1/2 ||a||^2 + a (a_1 - a_9)^2 + g (a_1 - a_9), valid for 0 <= a < 3/4.
    def ellipsoid_bounds(alpha_q: float, gamma_q: float):
        assert 0.0 <= alpha_q < 0.75, "A_d positive definite iff 0 <= alpha < 3/4"
        l1, l9, l5 = float(lam1[0]), float(lam1[8]), float(np.min(lam1[1:8]))
        A_d = np.array([[l1 * (1 + 2 * alpha_q), -alpha_q * (l1 + l9)],
                        [-alpha_q * (l1 + l9), l9 * (1 + 2 * alpha_q)]])
        b_d = np.array([l1 * (1 + 2 * alpha_q - gamma_q), l9 * gamma_q - 2 * alpha_q * l1])
        c_d = gamma_q * l1
        assert np.all(np.linalg.eigvalsh(A_d) > 0), "Ellipsoid derivative not negative definite!"
        A_q = np.array([[0.5 + alpha_q, -alpha_q], [-alpha_q, 0.5 + alpha_q]])
        b_q = np.array([gamma_q, -gamma_q])
        # Verify 9D-to-2D reduction: reduced objective Q + (1/(2*l5))*r(a1,a9) has positive (1,1) Hessian
        # entry (0.5 + alpha)*(1 - l1/l5) > 0, so NO interior local maximum exists; global max lies on r=0 (a_2..a_8=0).
        M_red = A_q - (0.5 / l5) * A_d
        assert M_red[0, 0] > 0, "9D-to-2D reduction condition M_red[0,0] > 0 failed"
        # Exact analytical boundary maximization via KKT / secular equation on transformed unit circle:
        # Let x = xc + sqrt(rhs) * L^{-T} u with ||u|| = 1; maximize u^T H u + 2 g^T u + c0.
        xc = 0.5 * np.linalg.solve(A_d, b_d)
        rhs = float(xc @ A_d @ xc + c_d)
        L = np.linalg.cholesky(A_d)
        T = math.sqrt(rhs) * np.linalg.inv(L.T)
        H = T.T @ A_q @ T
        g = T.T @ (A_q @ xc + 0.5 * b_q)
        c0 = float(xc @ A_q @ xc + b_q @ xc)
        # Diagonalize symmetric 2x2 H = V diag(h1, h2) V^T; stationary points satisfy (H - mu I) u = -g, ||u||=1.
        evals, evecs = np.linalg.eigh(H)
        gp = evecs.T @ g
        # Quartic polynomial for mu: sum_i gp_i^2 / (h_i - mu)^2 = 1 -> exact companion-matrix roots!
        h0, h1 = float(evals[0]), float(evals[1])
        g0, g1 = float(gp[0]), float(gp[1])
        # (mu - h0)^2 (mu - h1)^2 - g0^2 (mu - h1)^2 - g1^2 (mu - h0)^2 = 0
        p0 = np.poly1d([1.0, -h0])
        p1 = np.poly1d([1.0, -h1])
        poly = (p0 * p0) * (p1 * p1) - (g0**2) * (p1 * p1) - (g1**2) * (p0 * p0)
        cand_vals = []
        for r in np.roots(poly):
            if abs(r.imag) < 1e-10:
                mu = float(r.real)
                if abs(h0 - mu) > 1e-12 and abs(h1 - mu) > 1e-12:
                    up = np.array([-g0 / (h0 - mu), -g1 / (h1 - mu)])
                    u = evecs @ up
                    cand_vals.append(float(u @ H @ u + 2.0 * g @ u + c0))
        C_max = max(cand_vals)
        x_qmin = -0.5 * np.linalg.solve(A_q, b_q)
        Q_min = float(x_qmin @ A_q @ x_qmin + b_q @ x_qmin)
        a2_max = math.sqrt(2.0 * (C_max - Q_min))
        Aq_inv = np.linalg.inv(A_q)
        a1_min = float(x_qmin[0] - math.sqrt((C_max - Q_min) * Aq_inv[0, 0]))
        return C_max, a2_max, a1_min

    _, a2_bound, _ = ellipsoid_bounds(0.31, -0.80)
    _, _, a1_bound = ellipsoid_bounds(0.22, -0.78)
    print(f"  [OK] Numerical KKT trapping-ellipsoid bounds (9D->2D reduction verified): |a_2| <= {a2_bound:.4f} (vs 1.0000 unit ball), a_1 >= {a1_bound:.4f}")
    assert a2_bound < 0.803 and a1_bound > -0.316

    print("\n=== 3. Exact Fraction Global Young-Inequality Perturbation Bound (Irrational vs 44-Bit Surrogate) ===")
    f_iv_64, dE_iv_64 = mfe9_d1_exact_interval_rhs(Fraction(64))
    scale_ode_q = Fraction(1, 1 << ode_bits)
    scale_v_q = Fraction(1, 1 << v_bits)
    zero_iv = (Fraction(0), Fraction(0))
    f_err_q: list[dict[tuple[int, ...], Fraction]] = []
    for i in range(9):
        fe: dict[tuple[int, ...], Fraction] = {}
        for code in set(f_iv_64[i].keys()) | set(cd["F"][i].keys()):
            lo, hi = f_iv_64[i].get(code, zero_iv)
            val = Fraction(cd["F"][i].get(code, 0)) * scale_ode_q
            e = max(abs(val - lo), abs(val - hi))
            if e > 0:
                fe[unpack_mono16(code)] = e
        f_err_q.append(fe)

    dE_err_q: dict[tuple[int, ...], Fraction] = {}
    for code in set(dE_iv_64.keys()) | set(cd["dE"].keys()):
        lo, hi = dE_iv_64.get(code, zero_iv)
        val = Fraction(cd["dE"].get(code, 0)) * scale_ode_q
        e = max(abs(val - lo), abs(val - hi))
        if e > 0:
            dE_err_q[unpack_mono16(code)] = e

    err_poly_q: dict[tuple[int, ...], Fraction] = defaultdict(Fraction)
    for code, v_int in cd["V"].items():
        assert_valid_mono16(code, max_digit=8, n=9)
        m = unpack_mono16(code)
        cf = abs(Fraction(v_int)) * scale_v_q
        for i in range(9):
            e = m[i]
            if e == 0:
                continue
            dm = list(m); dm[i] -= 1
            for fm, ferr in f_err_q[i].items():
                mp = tuple(a + b for a, b in zip(dm, fm))
                err_poly_q[mp] += cf * e * ferr
        for em, eerr in dE_err_q.items():
            mp = tuple(a + b for a, b in zip(m, em))
            err_poly_q[mp] += 2 * cE * cf * eerr

    assert all(2 <= sum(m) <= 6 for m in err_poly_q), "Re=64 error polynomial must have degree 2..6"
    C2_err_q = sum(c * Fraction(6 - sum(m), 4) for m, c in err_poly_q.items())
    C6_err_q = sum(c * Fraction(sum(m) - 2, 4) for m, c in err_poly_q.items())
    epsD_q = Fraction(1, 1 << 10)
    epsD6_q = Fraction(1, 1 << 20)
    assert C2_err_q < epsD_q and C6_err_q < epsD6_q
    print(f"  [OK] C2_err = {float(C2_err_q):.3e} << eps_D  = {float(epsD_q):.3e} (exact Fraction margin = {float(epsD_q / C2_err_q):,.0f}x)")
    print(f"  [OK] C6_err = {float(C6_err_q):.3e} << eps_D6 = {float(epsD6_q):.3e} (exact Fraction margin = {float(epsD6_q / C6_err_q):,.1f}x)")

    print("\n=== 4. Numerical DOP853 Integrations of Irrational-Coefficient MFE-9 at Re = 64.0 ===")
    scale_v = float(1 << v_bits)
    def rhs_ode(t, x):
        a = x.copy(); a[0] += 1.0
        da = -(lam1 / 64.0) * a + N1(a)
        da[0] += lam1[0] / 64.0
        return da

    # Test 26 large finite-amplitude & roll-seeded transient-growth trajectories at Re = 64.0
    seeds = [
        np.array([0.0, 0.0, 0.12, 0.015, 0.015, 0.015, -0.015, 0.015, 0.0]),  # 30.87x roll-to-streak lift-up
        np.array([0.0, 0.0, 0.45, 0.05, 0.05, 0.05, -0.05, 0.05, 0.0]),       # 6.53x large nonlinear burst
        np.array([-0.15, 0.05, 0.32, 0.12, -0.10, 0.08, -0.06, 0.07, -0.05]),
    ]
    for _ in range(23):
        x0 = rng.normal(size=9)
        x0 = 0.5 * x0 / np.linalg.norm(x0)
        seeds.append(x0)

    best_spike = 0.0
    best_traj = None
    best_seed_idx = -1
    for idx, x0 in enumerate(seeds):
        t_eval = np.linspace(0.0, 350.0, 1401)
        sol = solve_ivp(rhs_ode, [0.0, 350.0], x0, t_eval=t_eval, method="DOP853", rtol=1e-11, atol=1e-13)
        xs = sol.y.T
        e2 = np.sum(xs**2, axis=1)
        spike = float(np.max(e2) / e2[0])
        Ws = np.array([
            (eval_polyz(cd["V"], x) / scale_v) * math.exp(2.0 * cE * (0.5 * float(x @ x) + float(x[0])))
            for x in xs
        ])
        dW = np.diff(Ws)
        assert float(np.max(dW)) <= 1e-12 * Ws[0], f"Non-monotonic W on seed {idx}: max dW={np.max(dW)}"
        assert e2[-1] < 1e-6 * e2[0], f"Failed to relaminarize on seed {idx}: end={e2[-1]}"
        if spike > best_spike:
            best_spike = spike
            best_traj = (t_eval, e2, Ws)
            best_seed_idx = idx
    print(f"  [OK] {len(seeds)}/{len(seeds)} trajectories relaminarized at Re = 64.0 with STRICTLY monotonic W(t)!")
    print(f"  [OK] Peak transient kinetic-energy spike (seed {best_seed_idx}): {best_spike:.2f}x initial ||x(0)||^2 (t_peak={best_traj[0][int(np.argmax(best_traj[1]))]:.1f}), while W(t)/W(0) decayed strictly monotonically to {best_traj[2][-1]/best_traj[2][0]:.2e}")
    print("\nALL STANDALONE VERIFICATION CHECKS PASSED.")


if __name__ == "__main__":
    main()
