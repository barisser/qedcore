#!/usr/bin/env python3
"""
Standalone Zero-Solver Exact Rational Verifier for Lorenz-63 Global Stability Certificates
=========================================================================================

Independently verifies all continuous-interval Chebyshev Matrix-Gram SOS certificates
proving that the classical Lorenz-63 system (sigma = 10, beta = 8/3):

    dx/dt = 10 (y - x)
    dy/dt = x (rho - z) - y
    dz/dt = x y - (8/3) z

is globally gradient-like (every global trajectory converges to an equilibrium in
{O, C_+(rho), C_-(rho)}, ruling out periodic orbits and chaos) for every
rho in [1, 13.52] (and by the classical energy functional for 0 <= rho < 1).

ZERO external dependencies: uses only Python's standard library (`fractions.Fraction`,
`gzip`, `json`, `math`, `hashlib`, `os`, `sys`). Zero floating-point arithmetic is used
in any verification assertion.
"""

from fractions import Fraction
import gzip
import hashlib
import json
import os
import sys
import time


# Uniform coordinate scaling shared by all interval certificates:
#   x = S1 * u1,  y = S2 * u2,  z = Z0 + S3 * u3,  rho = rho_mid + rho_half * w  (w in [-1, 1])
S1, S2, S3, Z0 = Fraction(10), Fraction(12), Fraction(12), Fraction(10)


def cheb_mul_1d(a: int, b: int):
    return [(a + b, Fraction(1, 2)), (abs(a - b), Fraction(1, 2))]


def cheb_deriv_1d(n: int):
    if n == 0:
        return []
    return [(k, Fraction(n if k == 0 else 2 * n)) for k in range(n - 1, -1, -2)]


def cheb_add(p1: dict, p2: dict, scale2: Fraction = Fraction(1)) -> dict:
    out = dict(p1)
    for k, v in p2.items():
        nv = out.get(k, Fraction(0)) + scale2 * v
        if nv:
            out[k] = nv
        elif k in out:
            del out[k]
    return out


def cheb_mul(p1: dict, p2: dict) -> dict:
    out = {}
    for k1, v1 in p1.items():
        for k2, v2 in p2.items():
            terms = [((), v1 * v2)]
            for d1, d2 in zip(k1, k2):
                terms = [
                    (tk + (dd,), tv * dc)
                    for tk, tv in terms
                    for dd, dc in cheb_mul_1d(d1, d2)
                ]
            for tk, tv in terms:
                out[tk] = out.get(tk, Fraction(0)) + tv
    return {k: v for k, v in out.items() if v}


def cheb_deriv(p: dict, var: int) -> dict:
    out = {}
    for m, v in p.items():
        for dk, dc in cheb_deriv_1d(m[var]):
            nm = list(m)
            nm[var] = dk
            k = tuple(nm)
            out[k] = out.get(k, Fraction(0)) + v * dc
    return {k: v for k, v in out.items() if v}


def mons_3d(max_deg: int, parity=None):
    return [
        (a, b, d - a - b)
        for d in range(max_deg + 1)
        for a in range(d + 1)
        for b in range(d - a + 1)
        if parity is None or (a + b) % 2 == parity
    ]


def mons_4d(max_du: int, max_dw: int, parity=None):
    return [m + (dw,) for m in mons_3d(max_du, parity) for dw in range(max_dw + 1)]


def build_exact_lorenz_system(rho_min: Fraction, rho_max: Fraction, deg_V: int):
    """Independently reconstruct the exact rescaled Lorenz-63 vector field f = (1/10) du/dt
    and the 4-block sparse Chebyshev Groebner basis of I({O, C_+(w), C_-(w)})."""
    rho_mid = (rho_min + rho_max) / 2
    rho_half = (rho_max - rho_min) / 2

    # du/dt' = (1/10) du/dt in Chebyshev basis
    f1 = {(0, 1, 0, 0): S2 / S1, (1, 0, 0, 0): Fraction(-1)}
    f2 = {
        (1, 0, 0, 0): (S1 / (10 * S2)) * (rho_mid - Z0),
        (1, 0, 1, 0): -(S1 * S3) / (10 * S2),
        (0, 1, 0, 0): Fraction(-1, 10),
        (1, 0, 0, 1): (S1 / (10 * S2)) * rho_half,
    }
    f3 = {
        (1, 1, 0, 0): (S1 * S2) / (10 * S3),
        (0, 0, 1, 0): Fraction(-4, 15),
        (0, 0, 0, 0): Fraction(-4, 15) * (Z0 / S3),
    }
    f = [f1, f2, f3]

    # Exact Groebner generators of the vanishing ideal of {O, C_+(w), C_-(w)}:
    #   G1 = (y - x) / 10
    #   G2 = (x^2 - (8/3) z) / 100
    #   G3 = (z / 12) * ((rho - 1 - z) / 12)
    #   G4 = (x / 10) * ((rho - 1 - z) / 12)
    G1 = {(0, 1, 0, 0): S2 / S1, (1, 0, 0, 0): Fraction(-1)}
    G2 = {
        (0, 0, 0, 0): Fraction(1, 2) - Fraction(8 * Z0, 3 * S1 * S1),
        (2, 0, 0, 0): Fraction(1, 2),
        (0, 0, 1, 0): Fraction(-8 * S3, 3 * S1 * S1),
    }
    x3_s = {(0, 0, 0, 0): Z0 / S3, (0, 0, 1, 0): Fraction(1)}
    rmx3_s = {
        (0, 0, 0, 0): (rho_mid - 1 - Z0) / S3,
        (0, 0, 1, 0): Fraction(-1),
        (0, 0, 0, 1): rho_half / S3,
    }
    G3 = cheb_mul(x3_s, rmx3_s)
    G4 = cheb_mul({(1, 0, 0, 0): Fraction(1)}, rmx3_s)

    gram_du = deg_V // 2
    Be, Bo, Ae, Ao = [], [], [], []
    for a, b, c in mons_3d(gram_du - 1):
        for d in (0, 1):
            (Be if (a + b) % 2 == 1 else Bo).append(cheb_mul(G1, {(a, b, c, d): Fraction(1)}))
        (Ae if (a + b) % 2 == 1 else Ao).append(cheb_mul(G1, {(a, b, c, 0): Fraction(1)}))
    for deg in range(gram_du - 1):
        for a in range(deg + 1):
            c = deg - a
            for d in (0, 1):
                (Be if a % 2 == 0 else Bo).append(cheb_mul(G2, {(a, 0, c, d): Fraction(1)}))
            (Ae if a % 2 == 0 else Ao).append(cheb_mul(G2, {(a, 0, c, 0): Fraction(1)}))
    for c in range(gram_du - 1):
        Be.append(cheb_mul(G3, {(0, 0, c, 0): Fraction(1)}))
        Bo.append(cheb_mul(G4, {(0, 0, c, 0): Fraction(1)}))

    blocks = [Be, Bo, Ae, Ao]
    w_fac = {(0, 0, 0, 0): Fraction(1, 2), (0, 0, 0, 2): Fraction(-1, 2)}  # 1 - w^2
    V_mons = [m for m in mons_4d(deg_V, 1, 0) if m[:3] != (0, 0, 0)]
    dx = {(0, 1, 0, 0): S2 / 10, (1, 0, 0, 0): -S1 / 10}  # (y - x) / 10
    rhs = cheb_mul(dx, dx)  # (y - x)^2 / 100
    return f, blocks, w_fac, V_mons, rhs


def expand_gram_bilinear_exact(B: list, Q_rat: list) -> dict:
    """Factored bilinear expansion: sum_i B_i * (Q_ii B_i + sum_{j>i} 2 Q_ij B_j)."""
    m = len(B)
    acc = {}
    for i in range(m):
        row_poly = {}
        qii = Q_rat[i][i]
        if qii:
            row_poly = cheb_add(row_poly, B[i], qii)
        for j in range(i + 1, m):
            qij = Q_rat[i][j]
            if qij:
                row_poly = cheb_add(row_poly, B[j], 2 * qij)
        if row_poly:
            acc = cheb_add(acc, cheb_mul(B[i], row_poly))
    return acc


def verify_certificate(path: str):
    t0 = time.time()
    with gzip.open(path, "rt", encoding="utf-8") as fh:
        data = json.load(fh)

    rho_min = Fraction(data["rho_min"][0], data["rho_min"][1])
    rho_max = Fraction(data["rho_max"][0], data["rho_max"][1])
    deg_V = int(data["deg_V"])
    B_bits = int(data["B_bits"])
    B_chol = int(data["B_chol"])
    scale = 1 << B_bits
    c_scale_sq = (1 << B_chol) ** 2

    assert rho_min >= 1, f"rho_min={rho_min} < 1"
    assert rho_max > rho_min, f"rho_max={rho_max} <= rho_min={rho_min}"
    assert data["scaling"] == {"s1": 10, "s2": 12, "s3": 12, "z0": 10}, "Unexpected scaling"

    f, blocks, w_fac, V_mons, rhs = build_exact_lorenz_system(rho_min, rho_max, deg_V)
    block_sizes = [len(B) for B in blocks]
    assert block_sizes == data["block_sizes"], "Block size mismatch"
    nV = len(V_mons)
    assert nV == data["nV"], "nV mismatch"

    # Reconstruct exact rational decision vector y_exact
    y_int = [int(s) for s in data["y_int"]]
    expected_vars = nV + sum(m * (m + 1) // 2 for m in block_sizes)
    assert len(y_int) == expected_vars, "Variable count mismatch"
    y_exact = [Fraction(v, scale) for v in y_int]
    for k_str, (p_str, q_str) in data["sparse_corr"].items():
        q_int = int(q_str)
        assert q_int > 0
        y_exact[int(k_str)] += Fraction(int(p_str), q_int * scale)

    # 1. Compute exact Lie derivative L_f V_exact
    V_poly = {m: y_exact[j] for j, m in enumerate(V_mons) if y_exact[j] != 0}
    lie_V = {}
    for var in range(3):
        dV = cheb_deriv(V_poly, var)
        if dV:
            lie_V = cheb_add(lie_V, cheb_mul(f[var], dV))

    # 2. Reconstruct all 4 Gram matrices, verify exact Cholesky + strict DD, and expand SOS sum
    sos_01 = {}
    sos_23 = {}
    off = nV
    min_dd_margin_num = None
    for bi, (B, m) in enumerate(zip(blocks, block_sizes)):
        Q_rat = [[Fraction(0)] * m for _ in range(m)]
        k = 0
        for j in range(m):
            for i in range(j + 1):
                qv = y_exact[off + k]
                Q_rat[i][j] = Q_rat[j][i] = qv
                k += 1
        off += m * (m + 1) // 2

        # Exact Cholesky + strict diagonal dominance check: R = Q - (C C^T)/2^(2*B_chol)
        C_rows = data["C_int"][bi]
        assert len(C_rows) == m, f"Block {bi}: C_rows length mismatch"
        for i, row in enumerate(C_rows):
            assert len(row) == i + 1, f"Block {bi} row {i}: not lower-triangular"

        for i in range(m):
            cc_ii = sum(int(C_rows[i][k]) * int(C_rows[i][k]) for k in range(i + 1))
            r_ii = Q_rat[i][i] - Fraction(cc_ii, c_scale_sq)
            assert r_ii > 0, f"Block {bi} row {i}: R_ii <= 0!"
            off_sum = Fraction(0)
            for j in range(m):
                if j == i:
                    continue
                kmax = min(i, j) + 1
                cc_ij = sum(int(C_rows[i][k]) * int(C_rows[j][k]) for k in range(kmax))
                r_ij = Q_rat[i][j] - Fraction(cc_ij, c_scale_sq)
                off_sum += abs(r_ij)
            assert r_ii > off_sum, f"Block {bi} row {i}: strict DD failed!"
            margin = (r_ii - off_sum) / r_ii
            if min_dd_margin_num is None or margin < min_dd_margin_num:
                min_dd_margin_num = margin

        gram_poly = expand_gram_bilinear_exact(B, Q_rat)
        if bi < 2:
            sos_01 = cheb_add(sos_01, gram_poly)
        else:
            sos_23 = cheb_add(sos_23, gram_poly)

    # 3. Verify EXACT ZERO-RESIDUAL POLYNOMIAL IDENTITY across ALL 4D Chebyshev monomials!
    rhs_total = cheb_add(rhs, sos_01)
    rhs_total = cheb_add(rhs_total, cheb_mul(w_fac, sos_23))
    residual = cheb_add(lie_V, rhs_total, Fraction(-1))
    assert len(residual) == 0, f"NONZERO RESIDUAL on {len(residual)} monomials!"

    dt = time.time() - t0
    return {
        "file": os.path.basename(path),
        "rho_min": rho_min,
        "rho_max": rho_max,
        "deg_V": deg_V,
        "block_sizes": block_sizes,
        "n_lie_terms": len(lie_V),
        "min_dd_margin_pct": float(min_dd_margin_num) * 100.0,
        "elapsed_s": dt,
    }


def main():
    base_dir = os.path.dirname(os.path.abspath(__file__))
    cert_dir = os.path.join(base_dir, "certs")
    cert_files = sorted(f for f in os.listdir(cert_dir) if f.startswith("cert_") and f.endswith(".json.gz"))
    if not cert_files:
        print("ERROR: No certificate files found in", cert_dir, file=sys.stderr)
        sys.exit(1)

    print("=" * 84)
    print("EXACT RATIONAL (ZERO-SOLVER, ZERO-FLOAT) VERIFIER FOR LORENZ-63 GLOBAL STABILITY")
    print("=" * 84)

    # Optional SHA256 verification if SHA256SUMS.txt exists
    sha_path = os.path.join(base_dir, "SHA256SUMS.txt")
    if os.path.exists(sha_path):
        with open(sha_path, "r", encoding="utf-8") as fh:
            for line in fh:
                line = line.strip()
                if not line:
                    continue
                expected, rel = line.split(None, 1)
                target = os.path.join(base_dir, rel)
                if os.path.exists(target):
                    h = hashlib.sha256(open(target, "rb").read()).hexdigest()
                    assert h == expected, f"SHA256 mismatch for {rel}: {h} != {expected}"
        print("[SHA256] All listed files match SHA256SUMS.txt.")

    t_all = time.time()
    intervals = []
    for fname in cert_files:
        path = os.path.join(cert_dir, fname)
        res = verify_certificate(path)
        intervals.append((res["rho_min"], res["rho_max"]))
        print(
            f"[PASS] {res['file']:28s} | rho in [{str(res['rho_min']):>6s}, {str(res['rho_max']):>6s}] "
            f"| dV={res['deg_V']:2d} | blks={str(res['block_sizes']):17s} "
            f"| res=0 ({res['n_lie_terms']:4d} terms) | minDD={res['min_dd_margin_pct']:5.2f}% "
            f"| {res['elapsed_s']:.2f}s"
        )

    # Verify exact gap-free contiguity across all intervals
    intervals.sort()
    assert intervals[0][0] == Fraction(1), f"Coverage does not start at rho=1 (starts at {intervals[0][0]})"
    cur_hi = intervals[0][1]
    for lo, hi in intervals[1:]:
        assert lo <= cur_hi, f"GAP DETECTED between {cur_hi} and {lo}!"
        if hi > cur_hi:
            cur_hi = hi

    print("-" * 84)
    print(
        f"ALL {len(cert_files)} CERTIFICATES VERIFIED WITH EXACT ZERO RESIDUAL & STRICT PSD.\n"
        f"CONTIGUOUS EXACT COVERAGE: rho in [1, {cur_hi}] (= [1, {float(cur_hi):.6f}]).\n"
        f"Combined with the classical Lyapunov functional on [0, 1): rho in [0, {cur_hi}].\n"
        f"Total verification time: {time.time() - t_all:.2f}s."
    )
    print("=" * 84)


if __name__ == "__main__":
    main()
