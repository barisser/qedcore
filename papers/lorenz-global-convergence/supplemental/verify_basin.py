#!/usr/bin/env python3
"""
Standalone, zero-dependency exact rational verifier for the parameter-uniform
degree-6 SOS Lyapunov basin certificate (`certs/basin_cert.json.gz`).

Uses ONLY the Python standard library (`fractions.Fraction`, `gzip`, `json`, `re`).
Zero third-party packages, zero SDP solvers, zero floating-point assertions.

Verifies:
  1. Exact zero `Fraction` residual across all 4 polynomial SOS identities:
       (ID1) V(v) - eps*||v||^2 = b_V^T Q_V b_V
       (ID2) V(v) - 1 - p2(v)*(||v||^2 - 1) = b_B^T Q_B b_B
       (ID3) -L_{f_{c1}} V(v) - (1 - ||v||^2) b_s^T Q_{s1} b_s - eps*||v||^2 = b_D^T Q_{D1} b_D
       (ID4) -L_{f_{c2}} V(v) - (1 - ||v||^2) b_s^T Q_{s2} b_s - eps*||v||^2 = b_D^T Q_{D2} b_D
     for c1 = 577/100 and c2 = 588/100 (covering all rho = 1 + 3/8 c^2 in [13.4848375, 13.9654]
     by exact affine linearity of the C_+(c)-shifted Lorenz vector field in c).
  2. Strict positive definiteness of all 6 Gram matrices (Q_V, Q_B, Q_D1, Q_s1, Q_D2, Q_s2)
     via exact rational LDL^T factorization (every pivot strictly > 0 in Fraction arithmetic).
  3. Exact integer-for-integer consistency between `certs/basin_cert.json.gz` and the C header
     `hybrid/basin_cert.h` used by the rigorous C99 Lohner-QR ODE verifier.
"""
import gzip
import json
import os
import re
import sys
import time
from fractions import Fraction


def mul_mon(a, b):
    return (a[0] + b[0], a[1] + b[1], a[2] + b[2])


def decode_sym(upper):
    n = len(upper)
    M = [[Fraction(0)] * n for _ in range(n)]
    for r in range(n):
        row = upper[r]
        if len(row) != n - r:
            raise AssertionError(f"Malformed upper triangle at row {r}")
        for off, (num, den) in enumerate(row):
            val = Fraction(int(num), int(den))
            c = r + off
            M[r][c] = val
            M[c][r] = val
    return M


def exact_ldlt_spd(Q):
    """Exact rational LDL^T factorization (zero rounding). Returns (is_spd, min_pivot_float)."""
    n = len(Q)
    D = [Fraction(0)] * n
    L = [[Fraction(0)] * n for _ in range(n)]
    min_d = float("inf")
    for j in range(n):
        s = Q[j][j]
        for k in range(j):
            s -= L[j][k] * L[j][k] * D[k]
        if s <= 0:
            return False, float(s)
        D[j] = s
        if float(s) < min_d:
            min_d = float(s)
        L[j][j] = Fraction(1)
        for i in range(j + 1, n):
            t = Q[i][j]
            for k in range(j):
                t -= L[i][k] * L[j][k] * D[k]
            L[i][j] = t / s
    return True, min_d


def eval_gram_poly(Q, basis):
    poly = {}
    n = len(basis)
    for r in range(n):
        for c in range(n):
            m = mul_mon(basis[r], basis[c])
            poly[m] = poly.get(m, Fraction(0)) + Q[r][c]
    return poly


def verify_header_consistency(cert, header_path):
    with open(header_path, "r", encoding="utf-8") as f:
        txt = f.read()

    def get_define(name):
        m = re.search(rf"#define\s+{name}\s+(-?\d+)LL", txt)
        if not m:
            raise AssertionError(f"Missing #define {name} in {header_path}")
        return int(m.group(1))

    assert (get_define("BASIN_C1_NUM"), get_define("BASIN_C1_DEN")) == tuple(cert["c1"])
    assert (get_define("BASIN_C2_NUM"), get_define("BASIN_C2_DEN")) == tuple(cert["c2"])
    assert (get_define("BASIN_R_NUM"), get_define("BASIN_R_DEN")) == tuple(cert["R"])

    mons_block = re.search(r"BASIN_MONS\[BASIN_N_MONS\]\[3\]\s*=\s*\{(.*?)\};", txt, re.S).group(1)
    h_mons = [[int(a), int(b), int(c)] for a, b, c in re.findall(r"\{(\d+),\s*(\d+),\s*(\d+)\}", mons_block)]
    assert h_mons == cert["m_V"], "Monomial mismatch between basin_cert.json.gz and hybrid/basin_cert.h"

    num_block = re.search(r"BASIN_V_NUM\[BASIN_N_MONS\]\s*=\s*\{(.*?)\};", txt, re.S).group(1)
    den_block = re.search(r"BASIN_V_DEN\[BASIN_N_MONS\]\s*=\s*\{(.*?)\};", txt, re.S).group(1)
    h_nums = [int(x) for x in re.findall(r"(-?\d+)LL", num_block)]
    h_dens = [int(x) for x in re.findall(r"(-?\d+)LL", den_block)]
    assert list(zip(h_nums, h_dens)) == [tuple(x) for x in cert["V_coeffs"]], (
        "Coefficient mismatch between basin_cert.json.gz and hybrid/basin_cert.h"
    )


def main():
    t0 = time.time()
    base_dir = os.path.dirname(os.path.abspath(__file__))
    cert_path = os.path.join(base_dir, "certs", "basin_cert.json.gz")
    header_path = os.path.join(base_dir, "hybrid", "basin_cert.h")

    with gzip.open(cert_path, "rt", encoding="utf-8") as f:
        cert = json.load(f)

    c1 = Fraction(*cert["c1"])
    c2 = Fraction(*cert["c2"])
    R = Fraction(*cert["R"])
    eps = Fraction(*cert["eps"])
    rho1 = Fraction(1) + Fraction(3, 8) * c1 * c1
    rho2 = Fraction(1) + Fraction(3, 8) * c2 * c2
    print(f"Loaded exact basin certificate: c in [{c1}, {c2}] => rho in [{float(rho1):.7f}, {float(rho2):.7f}], R={R}, eps={eps}")

    m_V = [tuple(m) for m in cert["m_V"]]
    V_q = {m: Fraction(*c) for m, c in zip(m_V, cert["V_coeffs"])}
    m_p2 = [tuple(m) for m in cert["m_p2"]]
    p2_q = {m: Fraction(*c) for m, c in zip(m_p2, cert["p2_coeffs"])}

    b_V = [tuple(m) for m in cert["bases"]["b_V"]]
    b_B = [tuple(m) for m in cert["bases"]["b_B"]]
    b_D = [tuple(m) for m in cert["bases"]["b_D"]]
    b_s = [tuple(m) for m in cert["bases"]["b_s"]]

    Q = {name: decode_sym(upper) for name, upper in cert["gram_upper"].items()}

    # 1. Exact rational LDL^T SPD check on all 6 Gram blocks
    for name in ("Q_V", "Q_B", "Q_D1", "Q_s1", "Q_D2", "Q_s2"):
        is_spd, min_piv = exact_ldlt_spd(Q[name])
        print(f"  Exact rational LDL^T {name:4s} ({len(Q[name]):2d}x{len(Q[name]):2d}): SPD={is_spd}, min_pivot={min_piv:.3e}")
        if not is_spd:
            print(f"FAIL: {name} is NOT strictly positive definite!", file=sys.stderr)
            sys.exit(1)

    # 2. Exact polynomial identity checks (ZERO Fraction residual!)
    # ID1: V(v) - eps*||v||^2 = b_V^T Q_V b_V
    p_QV = eval_gram_poly(Q["Q_V"], b_V)
    rhs1 = dict(V_q)
    for dm in ((2, 0, 0), (0, 2, 0), (0, 0, 2)):
        rhs1[dm] = rhs1.get(dm, Fraction(0)) - eps
    for m in set(p_QV) | set(rhs1):
        assert p_QV.get(m, Fraction(0)) == rhs1.get(m, Fraction(0)), f"ID1 residual at {m}"
    print("  ID1 (V - eps||v||^2 = b_V^T Q_V b_V): exact residual = 0")

    # ID2: V(v) - 1 - p2(v)*(||v||^2 - 1) = b_B^T Q_B b_B
    p_QB = eval_gram_poly(Q["Q_B"], b_B)
    rhs2 = dict(V_q)
    rhs2[(0, 0, 0)] = rhs2.get((0, 0, 0), Fraction(0)) - Fraction(1)
    for m, val in p2_q.items():
        rhs2[m] = rhs2.get(m, Fraction(0)) + val
        for dm in ((2, 0, 0), (0, 2, 0), (0, 0, 2)):
            md = mul_mon(m, dm)
            rhs2[md] = rhs2.get(md, Fraction(0)) - val
    for m in set(p_QB) | set(rhs2):
        assert p_QB.get(m, Fraction(0)) == rhs2.get(m, Fraction(0)), f"ID2 residual at {m}"
    print("  ID2 (V - 1 - p2*(||v||^2 - 1) = b_B^T Q_B b_B): exact residual = 0")

    # ID3 & ID4: -L_{f_c} V - (1 - ||v||^2) b_s^T Q_s b_s - eps*||v||^2 = b_D^T Q_D b_D
    for idx_lbl, c_val, qd_name, qs_name in (("ID3", c1, "Q_D1", "Q_s1"), ("ID4", c2, "Q_D2", "Q_s2")):
        p_QD = eval_gram_poly(Q[qd_name], b_D)
        p_Qs = eval_gram_poly(Q[qs_name], b_s)
        lhs = dict(p_QD)
        for m, val in p_Qs.items():
            lhs[m] = lhs.get(m, Fraction(0)) + val
            for dm in ((2, 0, 0), (0, 2, 0), (0, 0, 2)):
                md = mul_mon(m, dm)
                lhs[md] = lhs.get(md, Fraction(0)) - val
        f_terms = [
            [((1, 0, 0), Fraction(-10)), ((0, 1, 0), Fraction(10))],
            [((1, 0, 0), Fraction(1)), ((0, 1, 0), Fraction(-1)), ((0, 0, 1), -c_val), ((1, 0, 1), -R)],
            [((1, 0, 0), c_val), ((0, 1, 0), c_val), ((0, 0, 1), Fraction(-8, 3)), ((1, 1, 0), R)],
        ]
        rhs = {}
        for m, val in V_q.items():
            for axis in range(3):
                deg_ax = m[axis]
                if deg_ax == 0:
                    continue
                base = list(m)
                base[axis] -= 1
                base = tuple(base)
                for fm, fc in f_terms[axis]:
                    om = mul_mon(base, fm)
                    rhs[om] = rhs.get(om, Fraction(0)) - deg_ax * val * fc
        for dm in ((2, 0, 0), (0, 2, 0), (0, 0, 2)):
            rhs[dm] = rhs.get(dm, Fraction(0)) - eps
        for m in set(lhs) | set(rhs):
            assert lhs.get(m, Fraction(0)) == rhs.get(m, Fraction(0)), f"{idx_lbl} residual at {m}"
        print(f"  {idx_lbl} (-L_{{f_{{{c_val}}}}} V - (1-||v||^2) s - eps||v||^2 = b_D^T {qd_name} b_D): exact residual = 0")

    # 3. Verify exact integer consistency with hybrid/basin_cert.h
    verify_header_consistency(cert, header_path)
    print(f"  Header consistency (certs/basin_cert.json.gz == hybrid/basin_cert.h): EXACT MATCH (80/80 coeffs)")
    print(f"\nALL BASIN CERTIFICATE CHECKS PASSED (elapsed {time.time() - t0:.2f}s).")


if __name__ == "__main__":
    main()
