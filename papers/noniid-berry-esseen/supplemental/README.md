# Supplemental Verification Materials — Universal Non-i.i.d. Berry–Esseen Constant Below 0.544

Standalone verification artifacts for:

> **Certifying the Universal Non-i.i.d. Berry–Esseen Constant Strictly Below 0.544 via Trigonometric Supporting-Hyperplane Duality**  
> Andrew Barisser (`barisser@alum.mit.edu`), December 2026

## Contents

- **Standalone Lean 4 Formalization (`leanprover/lean4:v4.36.0` + Mathlib `v4.36.0`):**
  - `lakefile.toml`, `lean-toolchain`, `NonIIDBerryEsseen.lean`
  - `NonIIDBerryEsseen/Lemmas.lean` — 28 public verified theorems (`0 sorry`, `0 native_decide`, standard axioms `[propext, Classical.choice, Quot.sound]` only) covering the Regular $2N$-gon Complex Modulus Lemma, conjugation symmetry, cubic-tail dominance, supporting-hyperplane reductions (Lemmas M & E), mean-zero symmetrization $\mathbb{E}|X - X'|^3 \le 4\mathbb{E}|X|^3$, analytic small/large-$v$ bounds, exact CF product telescoping, variance–Lyapunov coupling, Cantelli's inequality, and Prawitz kernel identities.
  - `NonIIDBerryEsseen/Audit.lean` & `LEAN_AUDIT_LOG.txt` — machine-checked axiom audit log.
- **Pure 35-Digit FLINT/Arb Verifier (`python-flint 0.9.0`, zero `scipy`/`numpy`/LP solver):**
  - `certificates_data.json` — compact rational/decimal supporting-hyperplane certificates ($30$ `M_cert` intervals on $[0.05, 14.0]$, $34$ bounded-$s$ `E_cert` triples on $(0, t_{\mathrm{cap}}^2]$, and $74$-interval `L_schedule`).
  - `verify_bounds.py` — independently re-certifies all 5 stages from scratch in 35-digit C-level directed-rounding FLINT/Arb ball arithmetic (`python3 verify_bounds.py --target 0.544`).
  - `generate_certificates.py` — optional script that regenerates `certificates_data.json` (uses `scipy`/`numpy` LP discovery followed by 35-digit FLINT/Arb verification).
- **Independent Zero-Dependency Cross-Check:**
  - `independent_crosscheck.py` — pure Python 3 standard-library 50-digit `Decimal` re-checker (zero external packages) + 20,000 adversarial random $2/3/4/5$-point mean-zero distributions (`0` violations).
- **Figure Data & Checksums:**
  - `fig_certified_profile.dat`, `fig_M_cert.dat`, `SHA256SUMS.txt`.

## Reproducing All Checks from a Clean Environment

### 1. Lean 4 Formal Proof & Axiom Audit
```bash
lake build NonIIDBerryEsseen && lake env lean NonIIDBerryEsseen/Audit.lean
```
Verify every line reports only `[propext, Classical.choice, Quot.sound]`.

### 2. Pure 35-Digit FLINT/Arb Certification (`python-flint 0.9.0`)
```bash
python3 verify_bounds.py --target 0.544
```
Pass `--write-figures` to regenerate `fig_certified_profile.dat`.

### 3. Zero-Dependency 50-Digit `Decimal` Independent Cross-Check
```bash
python3 independent_crosscheck.py
```

### 4. Integrity Verification
```bash
shasum -a 256 -c SHA256SUMS.txt
```
