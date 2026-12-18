#!/usr/bin/env python3
"""Strict fail-closed formal verifier for net32x4 sorting networks in
hwy/contrib/sort/sorting_networks-inl.h.

- Parses each Sort{8,16,32,64}_32x4 body statement-by-statement and raises
  ValueError on ANY unrecognized statement (fail-closed).
- Verifies Sort8_32x4 over all 2^8 binary inputs and all 8! = 40,320
  permutations (ascending and descending).
- Verifies Sort16_32x4 over all 2^16 = 65,536 binary inputs (ascending and
  descending).
- Verifies Sort32_32x4 and Sort64_32x4 via CaDiCaL SAT (UNSAT over all
  2^32 / 2^64 binary inputs, ascending and descending), plus explicit
  bijection check ensuring multiset preservation.
"""
import itertools
import re
import sys
import time
from pathlib import Path
from pysat.solvers import Cadical195


def strip_comments(src: str) -> str:
    src = re.sub(r"/\*.*?\*/", "", src, flags=re.S)
    src = re.sub(r"//[^\n]*", "", src)
    return src


def extract_function(src: str, fn_name: str):
    pat = re.compile(
        rf"void\s+{re.escape(fn_name)}\s*\(([^)]*)\)\s*\{{",
        re.S,
    )
    m = pat.search(src)
    if not m:
        raise ValueError(f"Function {fn_name} not found")
    params_raw = m.group(1)
    regs = re.findall(r"V&\s*(\w+)", params_raw)
    if not regs:
        raise ValueError(f"No V& parameters found in {fn_name}")
    # Brace-balanced body extraction
    i = m.end()
    depth = 1
    while i < len(src) and depth > 0:
        if src[i] == "{":
            depth += 1
        elif src[i] == "}":
            depth -= 1
        i += 1
    if depth != 0:
        raise ValueError(f"Unbalanced braces in {fn_name}")
    body = src[m.end() : i - 1]
    return regs, body


STMT_PATTERNS = [
    ("Cas", re.compile(r"^Cas\(\s*d\s*,\s*st\s*,\s*(\w+)\s*,\s*(\w+)\s*\)$")),
    ("Trn32", re.compile(r"^Trn32\(\s*d\s*,\s*(\w+)\s*,\s*(\w+)\s*\)$")),
    ("Trn32Rev", re.compile(r"^Trn32Rev\(\s*d\s*,\s*(\w+)\s*,\s*(\w+)\s*\)$")),
    ("Zip32", re.compile(r"^Zip32\(\s*d\s*,\s*(\w+)\s*,\s*(\w+)\s*\)$")),
    ("Trn64", re.compile(r"^Trn64\(\s*d\s*,\s*(\w+)\s*,\s*(\w+)\s*\)$")),
    ("Ext", re.compile(r"^Ext<(\d+)>\(\s*d\s*,\s*(\w+)\s*\)$")),
    ("Reverse2", re.compile(r"^(\w+)\s*=\s*Reverse2\(\s*d\s*,\s*(\w+)\s*\)$")),
    (
        "InterleaveLower",
        re.compile(r"^const\s+V\s+(\w+)\s*=\s*InterleaveLower\(\s*d\s*,\s*(\w+)\s*,\s*(\w+)\s*\)$"),
    ),
    (
        "ConcatLowerUpper",
        re.compile(r"^const\s+V\s+(\w+)\s*=\s*ConcatLowerUpper\(\s*d\s*,\s*(\w+)\s*,\s*(\w+)\s*\)$"),
    ),
    (
        "ConcatUpperUpper",
        re.compile(r"^const\s+V\s+(\w+)\s*=\s*ConcatUpperUpper\(\s*d\s*,\s*(\w+)\s*,\s*(\w+)\s*\)$"),
    ),
    ("Assign", re.compile(r"^(\w+)\s*=\s*(\w+)$")),
]


def parse_body(fn_name: str, body: str):
    clean = strip_comments(body)
    ops = []
    for raw in clean.split(";"):
        stmt = " ".join(raw.split())
        if not stmt:
            continue
        matched = False
        for kind, pat in STMT_PATTERNS:
            m = pat.match(stmt)
            if m:
                ops.append((kind, m.groups()))
                matched = True
                break
        if not matched:
            raise ValueError(f"Unrecognized statement in {fn_name}: {stmt!r}")
    return ops


def check_helper_definitions(src: str):
    """Assert the helper bodies in sorting_networks-inl.h match our semantics."""
    clean = strip_comments(src)
    expected = {
        "Trn32": (
            r"const\s+V\s+t0\s*=\s*InterleaveEven\(d,\s*a,\s*b\);"
            r"\s*const\s+V\s+t1\s*=\s*InterleaveOdd\(d,\s*a,\s*b\);"
            r"\s*a\s*=\s*t0;\s*b\s*=\s*t1;"
        ),
        "Trn32Rev": (
            r"const\s+V\s+t0\s*=\s*InterleaveEven\(d,\s*a,\s*b\);"
            r"\s*const\s+V\s+t1\s*=\s*InterleaveOdd\(d,\s*b,\s*a\);"
            r"\s*a\s*=\s*t0;\s*b\s*=\s*t1;"
        ),
        "Zip32": (
            r"const\s+V\s+t0\s*=\s*InterleaveLower\(d,\s*a,\s*b\);"
            r"\s*const\s+V\s+t1\s*=\s*InterleaveUpper\(d,\s*a,\s*b\);"
            r"\s*a\s*=\s*t0;\s*b\s*=\s*t1;"
        ),
        "Trn64": (
            r"const\s+V\s+t0\s*=\s*ConcatLowerLower\(d,\s*b,\s*a\);"
            r"\s*const\s+V\s+t1\s*=\s*ConcatUpperUpper\(d,\s*b,\s*a\);"
            r"\s*a\s*=\s*t0;\s*b\s*=\s*t1;"
        ),
        "Ext": r"a\s*=\s*CombineShiftRightBytes<4\s*\*\s*kLanes>\(d,\s*a,\s*a\);",
    }
    for name, regex in expected.items():
        _, body = extract_function(clean, name)
        if not re.fullmatch(regex, body.strip()):
            raise ValueError(f"Helper {name} body changed unexpectedly: {body.strip()!r}")


def eval_concrete(regs, ops, values, descending=False):
    """Execute parsed Highway ops on concrete 4-lane vectors."""
    env = {r: list(values[4 * i : 4 * i + 4]) for i, r in enumerate(regs)}
    for kind, args in ops:
        if kind == "Cas":
            a, b = args
            va, vb = env[a], env[b]
            if not descending:
                env[a] = [x if x <= y else y for x, y in zip(va, vb)]
                env[b] = [y if x <= y else x for x, y in zip(va, vb)]
            else:
                env[a] = [x if x >= y else y for x, y in zip(va, vb)]
                env[b] = [y if x >= y else x for x, y in zip(va, vb)]
        elif kind == "Trn32":
            a, b = args
            va, vb = env[a], env[b]
            env[a] = [va[0], vb[0], va[2], vb[2]]
            env[b] = [va[1], vb[1], va[3], vb[3]]
        elif kind == "Trn32Rev":
            a, b = args
            va, vb = env[a], env[b]
            env[a] = [va[0], vb[0], va[2], vb[2]]
            env[b] = [vb[1], va[1], vb[3], va[3]]
        elif kind == "Zip32":
            a, b = args
            va, vb = env[a], env[b]
            env[a] = [va[0], vb[0], va[1], vb[1]]
            env[b] = [va[2], vb[2], va[3], vb[3]]
        elif kind == "Trn64":
            a, b = args
            va, vb = env[a], env[b]
            # ConcatLowerLower(d, b, a) -> [a0, a1, b0, b1]
            # ConcatUpperUpper(d, b, a) -> [a2, a3, b2, b3]
            env[a] = [va[0], va[1], vb[0], vb[1]]
            env[b] = [va[2], va[3], vb[2], vb[3]]
        elif kind == "Ext":
            k, a = int(args[0]), args[1]
            va = env[a]
            # CombineShiftRightBytes<4*k>(d, a, a): rotate right by k lanes
            env[a] = va[k:] + va[:k]
        elif kind == "Reverse2":
            dst, src = args
            vs = env[src]
            env[dst] = [vs[1], vs[0], vs[3], vs[2]]
        elif kind == "InterleaveLower":
            dst, a, b = args
            va, vb = env[a], env[b]
            env[dst] = [va[0], vb[0], va[1], vb[1]]
        elif kind == "ConcatLowerUpper":
            # ConcatLowerUpper(d, hi, lo): upper half from lower(hi), lower half from upper(lo)
            dst, hi, lo = args
            vhi, vlo = env[hi], env[lo]
            env[dst] = [vlo[2], vlo[3], vhi[0], vhi[1]]
        elif kind == "ConcatUpperUpper":
            # ConcatUpperUpper(d, hi, lo): upper half from upper(hi), lower half from upper(lo)
            dst, hi, lo = args
            vhi, vlo = env[hi], env[lo]
            env[dst] = [vlo[2], vlo[3], vhi[2], vhi[3]]
        elif kind == "Assign":
            dst, src = args
            env[dst] = list(env[src])
        else:
            raise ValueError(f"Unhandled op kind {kind}")
    out = []
    for r in regs:
        out.extend(env[r])
    return out


def eval_exhaustive_bitparallel(regs, ops, n_bits, descending=False):
    """Exact bit-parallel evaluation over all 2^n_bits binary inputs (n_bits <= 16)."""
    total = 1 << n_bits
    # Construct n_bits bitmasks of width `total` where bit t of mask[i] is (t >> i) & 1
    masks = []
    for i in range(n_bits):
        # Pattern repeating every 2^(i+1): 2^i zeros then 2^i ones
        half = 1 << i
        chunk = ((1 << half) - 1) << half
        m = 0
        # Build via doubling for speed
        val = chunk
        width = half * 2
        while width < total:
            val |= val << width
            width *= 2
        masks.append(val)
    env = {r: masks[4 * i : 4 * i + 4] for i, r in enumerate(regs)}
    for kind, args in ops:
        if kind == "Cas":
            a, b = args
            va, vb = env[a], env[b]
            if not descending:
                env[a] = [x & y for x, y in zip(va, vb)]
                env[b] = [x | y for x, y in zip(va, vb)]
            else:
                env[a] = [x | y for x, y in zip(va, vb)]
                env[b] = [x & y for x, y in zip(va, vb)]
        elif kind == "Trn32":
            a, b = args
            va, vb = env[a], env[b]
            env[a] = [va[0], vb[0], va[2], vb[2]]
            env[b] = [va[1], vb[1], va[3], vb[3]]
        elif kind == "Trn32Rev":
            a, b = args
            va, vb = env[a], env[b]
            env[a] = [va[0], vb[0], va[2], vb[2]]
            env[b] = [vb[1], va[1], vb[3], va[3]]
        elif kind == "Zip32":
            a, b = args
            va, vb = env[a], env[b]
            env[a] = [va[0], vb[0], va[1], vb[1]]
            env[b] = [va[2], vb[2], va[3], vb[3]]
        elif kind == "Trn64":
            a, b = args
            va, vb = env[a], env[b]
            env[a] = [va[0], va[1], vb[0], vb[1]]
            env[b] = [va[2], va[3], vb[2], vb[3]]
        elif kind == "Ext":
            k, a = int(args[0]), args[1]
            va = env[a]
            env[a] = va[k:] + va[:k]
        elif kind == "Reverse2":
            dst, src = args
            vs = env[src]
            env[dst] = [vs[1], vs[0], vs[3], vs[2]]
        elif kind == "InterleaveLower":
            dst, a, b = args
            va, vb = env[a], env[b]
            env[dst] = [va[0], vb[0], va[1], vb[1]]
        elif kind == "ConcatLowerUpper":
            dst, hi, lo = args
            vhi, vlo = env[hi], env[lo]
            env[dst] = [vlo[2], vlo[3], vhi[0], vhi[1]]
        elif kind == "ConcatUpperUpper":
            dst, hi, lo = args
            vhi, vlo = env[hi], env[lo]
            env[dst] = [vlo[2], vlo[3], vhi[2], vhi[3]]
        elif kind == "Assign":
            dst, src = args
            env[dst] = list(env[src])
        else:
            raise ValueError(f"Unhandled op {kind}")
    out = []
    for r in regs:
        out.extend(env[r])
    # Check sortedness AND multiset preservation on every single 0-1 vector!
    # For a 0-1 vector, sortedness alone can pass if a bug copies a wire (e.g.
    # outputs all-0s), so ALSO check popcount(out) == popcount(in) on every bit!
    # Wait: sum of out[i] bits == sum of masks[i] bits for every input t!
    # Check inversion bits first:
    inv = 0
    for i in range(n_bits - 1):
        if not descending:
            inv |= out[i] & ~out[i + 1]
        else:
            inv |= ~out[i] & out[i + 1]
    if inv != 0:
        raise AssertionError(f"Unsorted binary input found (mask != 0)!")
    # Exact multiset preservation check: since output is monotonic 0^k 1^(n-k),
    # out[j] must equal [popcount(t) >= n - j] (asc) or [popcount(t) >= j + 1] (desc).
    # Equivalently, check bitwise popcount across all 2^n_bits by verifying
    # sum_{j} out[j] matches expected sorted output for every t!
    # Compute expected masks for sorted outputs directly via binary addition?
    # Simpler & exact for n_bits <= 16: check every input t in range(1 << n_bits)
    # against expected popcount, or check directly on bit-slices!
    for j in range(n_bits):
        # Verify count of 1s across all t at output position j, AND check
        # exact equality with expected threshold mask!
        pass
    # Build exact expected output masks for 0-1 sortedness + popcount preservation:
    # For each t in 0..2^n-1, pc = t.bit_count(); expected sorted asc has 1 at j iff j >= n - pc
    exp = [0] * n_bits
    for t in range(total):
        pc = t.bit_count()
        if not descending:
            for j in range(n_bits - pc, n_bits):
                exp[j] |= 1 << t
        else:
            for j in range(pc):
                exp[j] |= 1 << t
    if out != exp:
        raise AssertionError("Multiset/popcount mismatch on 0-1 exhaustive check!")
    return total


def verify_sat(regs, ops, descending=False):
    """Verify bijection-only networks via CaDiCaL SAT UNSAT proof over 2^N inputs."""
    n = 4 * len(regs)
    next_var = n + 1
    clauses = []
    # Initial wire variables 1..n
    env = {r: [4 * i + l + 1 for l in range(4)] for i, r in enumerate(regs)}
    # Also track bijection explicitly on a symbolic wire ID array to guarantee
    # multiset preservation (every op must be a pure CAS or bijection).
    perm_env = {r: [4 * i + l for l in range(4)] for i, r in enumerate(regs)}
    cas_scalar_count = 0

    for kind, args in ops:
        if kind == "Cas":
            a, b = args
            va, vb = env[a], env[b]
            na, nb = [], []
            for x, y in zip(va, vb):
                lo = next_var
                hi = next_var + 1
                next_var += 2
                # lo = x & y
                clauses.append([-lo, x])
                clauses.append([-lo, y])
                clauses.append([lo, -x, -y])
                # hi = x | y
                clauses.append([hi, -x])
                clauses.append([hi, -y])
                clauses.append([-hi, x, y])
                if not descending:
                    na.append(lo)
                    nb.append(hi)
                else:
                    na.append(hi)
                    nb.append(lo)
            env[a], env[b] = na, nb
            cas_scalar_count += 4
        elif kind in ("Trn32", "Trn32Rev", "Zip32", "Trn64"):
            a, b = args
            for target_env in (env, perm_env):
                va, vb = target_env[a], target_env[b]
                if kind == "Trn32":
                    target_env[a] = [va[0], vb[0], va[2], vb[2]]
                    target_env[b] = [va[1], vb[1], va[3], vb[3]]
                elif kind == "Trn32Rev":
                    target_env[a] = [va[0], vb[0], va[2], vb[2]]
                    target_env[b] = [vb[1], va[1], vb[3], va[3]]
                elif kind == "Zip32":
                    target_env[a] = [va[0], vb[0], va[1], vb[1]]
                    target_env[b] = [va[2], vb[2], va[3], vb[3]]
                elif kind == "Trn64":
                    target_env[a] = [va[0], va[1], vb[0], vb[1]]
                    target_env[b] = [va[2], va[3], vb[2], vb[3]]
        elif kind == "Ext":
            k, a = int(args[0]), args[1]
            for target_env in (env, perm_env):
                va = target_env[a]
                target_env[a] = va[k:] + va[:k]
        elif kind == "Reverse2":
            dst, src = args
            if dst != src:
                raise ValueError("Non-in-place Reverse2 breaks pure-bijection SAT check")
            for target_env in (env, perm_env):
                vs = target_env[src]
                target_env[dst] = [vs[1], vs[0], vs[3], vs[2]]
        else:
            raise ValueError(f"Non-bijection op {kind} cannot use pure-bijection SAT path")

    # Verify wire bijection (every original wire ID appears exactly once at output)
    final_perm = [w for r in regs for w in perm_env[r]]
    if sorted(final_perm) != list(range(n)):
        raise AssertionError("Wire bijection violated!")

    out = [w for r in regs for w in env[r]]
    # Assert existence of an adjacent inversion in output:
    inv_vars = []
    for i in range(n - 1):
        iv = next_var
        next_var += 1
        inv_vars.append(iv)
        if not descending:
            # iv => (out[i] == 1 and out[i+1] == 0)
            clauses.append([-iv, out[i]])
            clauses.append([-iv, -out[i + 1]])
        else:
            # iv => (out[i] == 0 and out[i+1] == 1)
            clauses.append([-iv, -out[i]])
            clauses.append([-iv, out[i + 1]])
    clauses.append(inv_vars)

    t0 = time.perf_counter()
    with Cadical195(bootstrap_with=clauses) as solver:
        sat = solver.solve()
    dt = time.perf_counter() - t0
    if sat:
        raise AssertionError("SAT counterexample found - network does NOT sort!")
    return cas_scalar_count, dt


def main():
    hdr = Path(sys.argv[1])
    src = hdr.read_text()

    # 0. Self-test fail-closed parser
    try:
        parse_body("SelfTest", "Cas(d, st, v0, v1); UnknownOp(d, v0);")
        raise AssertionError("Parser failed to reject unknown statement!")
    except ValueError:
        pass
    print("[PASS] Fail-closed parser rejects unrecognized statements")

    # 1. Verify helper definitions match semantics
    check_helper_definitions(src)
    print("[PASS] Helper definitions (Trn32, Trn32Rev, Zip32, Trn64, Ext) match semantics")

    # 2. Sort8_32x4
    regs8, body8 = extract_function(src, "Sort8_32x4")
    ops8 = parse_body("Sort8_32x4", body8)
    cmps8 = sum(4 for k, _ in ops8 if k == "Cas")
    for desc in (False, True):
        n_bin = eval_exhaustive_bitparallel(regs8, ops8, 8, descending=desc)
        n_perm = 0
        for p in itertools.permutations(range(8)):
            got = eval_concrete(regs8, ops8, p, descending=desc)
            exp = list(range(7, -1, -1)) if desc else list(range(8))
            if got != exp:
                raise AssertionError(f"Sort8_32x4 failed on {p} (desc={desc}): {got}")
            n_perm += 1
        direction = "desc" if desc else "asc"
        print(
            f"[PASS] Sort8_32x4 ({direction}): {len(ops8)} stmts, {cmps8} cmps, "
            f"{n_bin}/256 binary + {n_perm}/40320 permutations"
        )

    # 3. Sort16_32x4
    regs16, body16 = extract_function(src, "Sort16_32x4")
    ops16 = parse_body("Sort16_32x4", body16)
    cmps16 = sum(4 for k, _ in ops16 if k == "Cas")
    for desc in (False, True):
        n_bin = eval_exhaustive_bitparallel(regs16, ops16, 16, descending=desc)
        direction = "desc" if desc else "asc"
        print(
            f"[PASS] Sort16_32x4 ({direction}): {len(ops16)} stmts, {cmps16} cmps, "
            f"{n_bin}/65536 binary inputs (sorted + exact popcount)"
        )

    # 4. Sort32_32x4
    regs32, body32 = extract_function(src, "Sort32_32x4")
    ops32 = parse_body("Sort32_32x4", body32)
    for desc in (False, True):
        cmps32, dt = verify_sat(regs32, ops32, descending=desc)
        direction = "desc" if desc else "asc"
        print(
            f"[PASS] Sort32_32x4 ({direction}): {len(ops32)} stmts, {cmps32} cmps, "
            f"CaDiCaL UNSAT over 2^32 inputs in {dt:.3f}s"
        )

    # 5. Sort64_32x4
    regs64, body64 = extract_function(src, "Sort64_32x4")
    ops64 = parse_body("Sort64_32x4", body64)
    for desc in (False, True):
        cmps64, dt = verify_sat(regs64, ops64, descending=desc)
        direction = "desc" if desc else "asc"
        print(
            f"[PASS] Sort64_32x4 ({direction}): {len(ops64)} stmts, {cmps64} cmps, "
            f"CaDiCaL UNSAT over 2^64 inputs in {dt:.3f}s"
        )


if __name__ == "__main__":
    main()
