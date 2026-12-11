# Supplemental Verification Materials

Accompanies:  
**Andrew Barisser**, *"Exact Second-Order Asymptotics and Non-Asymptotic $O(1/x^2)$ Gaussian Tail Bounds for Weighted Rademacher Sums"* (2026)  
Email: `barisser@alum.mit.edu` · ORCID: [0009-0000-5614-7894](https://orcid.org/0009-0000-5614-7894)

---

## Pinned Verification Environment

- **Lean 4 / Mathlib:** `leanprover/lean4:v4.36.0` with Mathlib pinned to `v4.36.0` (see `lean-toolchain` and `lakefile.toml`).
- **FLINT/Arb & High-Precision Python (`verify_bounds.py`):** Python 3.12+, `python-flint 0.9.0` (FLINT/Arb C-level directed-rounding ball arithmetic at `ctx.dps = 35`), and `mpmath 1.4.1` (`mp.mp.dps = 55`).
- **Independent Second Implementation (`independent_crosscheck.py`):** Python 3.10+ standard library only (`decimal` at 50 digits of precision, `math` — zero third-party dependencies, zero shared code with `verify_bounds.py`).

---

## File Inventory (Hand-Authored vs. Generated)

| File | Provenance | Role |
| :--- | :--- | :--- |
| `RademacherTail.lean` | Hand-authored | Root Lean 4 library module (`import RademacherTail.Lemmas`). |
| `RademacherTail/Lemmas.lean` | Hand-authored | Standalone Lean 4 formalization of **48 public theorems** (+ 1 private helper `lemma4a_num_nonneg` + 1 public definition `psi`): real-variable hyperbolic Lemmas 1–5 & 7, exterior $K_3 = 12.2$ certificates, Graham–Vaaler Bernoulli & outer variance-split bounds, finite-sum Esscher aggregate moment bounds, and lower-bound kernel convexity. Zero `sorry`, zero `native_decide`. |
| `RademacherTail/Audit.lean` | Hand-authored | Standalone `#print axioms` audit script covering all 48 public theorems in `RademacherTail`. |
| `LEAN_AUDIT_LOG.txt` | Generated (`lake env lean RademacherTail/Audit.lean`) | Recorded axiom audit output confirming all 48 public theorems depend strictly on `[propext, Classical.choice, Quot.sound]`. |
| `lakefile.toml`, `lean-toolchain` | Hand-authored | Pinned standalone Lean 4 / Mathlib build specification (`v4.36.0`). |
| `verify_bounds.py` | Hand-authored | Standalone 35-digit FLINT/Arb ball-arithmetic certification of Lemma 4(c) on $[0.24, 1.1]$, Theorem 2 ($x \ge 30$ analytic + $[6.5, 30]$ Arb balls), Theorem 3 ($[x_{\mathrm{cross}}, 6.5]$ Arb balls + Pinelis dominance), Theorem 1 explicit constants ($89.2243 < 90$, $70.0909 < 71$), and 55-digit `mpmath` Table 1 / Figure `.dat` evaluation (`--write-figures`). |
| `independent_crosscheck.py` | Hand-authored | Independent second implementation (Python stdlib 50-digit `Decimal` only) verifying Theorem 1 constants, the explicit non-asymptotic lower bound $1 + 3/x^2 - 71/x^4$ for all $x \ge 20$, Esscher aggregate uniformity across 8 inhomogeneous weight profiles, and finite-sample $V_n$ / $T_n$ examples. |
| `SHA256SUMS.txt` | Generated (`shasum -a 256`) | SHA-256 integrity manifest for all files in this archive. |

---

## Clean-Environment Verification Commands

### 1. Verify Archive Integrity
```bash
shasum -a 256 -c SHA256SUMS.txt
```

### 2. Independently Build and Axiom-Audit All Lean 4 Proofs
Requires [Lean 4 / elan](https://lean-lang.org/) (`leanprover/lean4:v4.36.0`):
```bash
lake exe cache get   # optional: fetch prebuilt Mathlib oleans
lake build RademacherTail
lake env lean RademacherTail/Audit.lean
```
Expected result: builds cleanly with **0 errors**, **0 `sorry`s**, **0 `native_decide`**, and every one of the 48 public theorems prints only standard axioms `[propext, Classical.choice, Quot.sound]`.

### 3. Run the Independent Stdlib Cross-Check (Zero External Dependencies)
```bash
python3 independent_crosscheck.py
```
Expected result: `ALL INDEPENDENT SECOND-IMPLEMENTATION CROSS-CHECKS PASSED.` (runs in `< 2 s`).

### 4. Run the Full 35-Digit FLINT/Arb Certification Suite
Requires Python 3.10+, `python-flint` (`0.9.0` tested), and `mpmath` (`1.4.1` tested) (`pip install python-flint mpmath`):
```bash
python3 verify_bounds.py
```
Expected result: `ALL STANDALONE FLINT-ARB VERIFICATION CHECKS PASSED.` (pass `--write-figures` to regenerate `../figures/*.dat`).
