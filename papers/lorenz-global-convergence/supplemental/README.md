# Supplemental Verification Archive — Global Convergence in the Lorenz System for $0 \le \rho \le 13.922$

Companion verification package for:

> **Global Convergence in the Lorenz System for $0 \le \rho \le 13.922$**  
> Andrew Barisser (QEDCore, `barisser@alum.mit.edu`, ORCID `0009-0000-5614-7894`)

---

## Contents (Three Explicit Verification Tiers)

1. **Tier 1 — Standalone Pure-Kernel Lean 4 / Mathlib Package (`LorenzGradientLike/`, `LorenzGradientLike.lean`, `lakefile.toml`, `lean-toolchain`, `LEAN_AUDIT_LOG.txt`):**
   - Depends solely on Mathlib (`leanprover/lean4:v4.36.0`).
   - Formalizes:
     - The integral-free Mean Value Theorem Barbalat convergence proof (`Dynamics.lean`), classical $[0, 1)$ stability, the packed base-32 4D Chebyshev Matrix-Gram kernel (`ChebIntGram.lean`), the interval-certificate soundness bridge (`IntervalCert.lean`), four pure-kernel verified interval certificates covering `[1, 6]`, `[6, 10]`, `[10, 12]`, `[12, 13]` (`Cert01.lean`–`Cert04.lean`, discharged via modular per-block `rfl`), and the headline theorems `lorenz_globally_stable_0_to_13` and `lorenz_no_periodic_orbits_0_to_13` (`MainTheorems.lean`).
     - The complete analytical and algebraic foundation of the hybrid near-homoclinic extension (`HybridReduction.lean`): tight absorbing cylinder `K_ρ`, upper half-space nonlinear-cancellation descent and convergence, lower half-space monotone and exponential-decay identities, exact affine linearity of the $C_+(c)$-shifted vector field in $c$, the general tall-chimney convergence and first-exit theorems, and pure-kernel verification of all three hybrid chimney bands covering `[13.52, 13.922]`.
   - Zero `sorry`, zero `native_decide`, zero `Lean.ofReduceBool`, zero `Lean.trustCompiler`; all 28 core theorems depend exclusively on `[propext, Classical.choice, Quot.sound]`.
   - Run:
     ```bash
     lake exe cache get
     lake build LorenzGradientLike
     lake env lean LorenzGradientLike/Audit.lean
     ```

2. **Tier 2 — Zero-Solver Exact Rational Verifiers (`verify_certificates.py`, `verify_basin.py`, `certs/cert_01..07.json.gz`, `certs/basin_cert.json.gz`):**
   - Pure Python standard library only (`fractions.Fraction`; zero third-party packages, zero SDP solvers, zero floating-point assertions).
   - `verify_certificates.py` independently reconstructs the rescaled Lorenz-63 vector field and equilibrium-vanishing Chebyshev bases, checks identically zero exact rational residual across all original 4D Chebyshev monomials, verifies strict rational two-scale Cholesky + Gershgorin diagonal dominance (`91.73%`–`99.96%` margins) across all 28 Gram blocks, and verifies gap-free contiguity across `[1, 338/25] = [1, 13.52]` (`< 15s`).
   - `verify_basin.py` independently verifies the single degree-6 affine-endpoint SOS basin certificate `certs/basin_cert.json.gz` covering $c \in [577/100, 147/25]$ ($\rho \in [13.4848375, 13.9654]$) with identically zero exact `Fraction` residual across all 4 polynomial identities, strict positive definiteness of all 6 Gram blocks via exact rational $LDL^\top$, and exact 80/80 integer equality with `hybrid/basin_cert.h` (`< 4s`).
   - Run:
     ```bash
     python3 verify_certificates.py
     python3 verify_basin.py
     ```

3. **Tier 3 — Zero-Dependency C99 Rigorous Ball-Arithmetic Hybrid ODE Verifier (`hybrid/lorenz_hybrid_verifier.c`, `hybrid/basin_cert.h`, `hybrid/verify_hybrid.sh`, `HYBRID_VERIFICATION_LOG.txt`):**
   - Self-contained C99 + pthreads verifier compiled with `-O2 -ffp-contract=off -fno-fast-math -Wall -Wextra -Werror` (no external libraries).
   - Uses conservative outward-rounded IEEE-754 midpoint–radius ball arithmetic (cross-validated over 100,000 randomized operations against 128-bit FLINT/Arb exact endpoints with 0 failures), order-12 Picard–Lindelöf Taylor remainders, True-Doubleton Coherent Lohner-QR integration ($u_k \in \hat{u}_k + C_k r_0 + Q_k q_k + S_k \Delta\rho$), rigorous 3×3 Cramer ball inverses, and centered-form basin/chimney predicates in $(C, Q)$-coordinates.
   - Certifies $E_+ \to \mathcal{B}_+$ and $\Sigma_{\mathrm{down}} \to \mathcal{B}_+ \cup \mathcal{B}_- \cup \mathrm{int}(U_O)$ across all 23 contiguous exact-rational slices covering `[1352/100, 6961/500] = [13.52, 13.922]` in ~6 minutes on 12 cores.
   - Run:
     ```bash
     ./hybrid/verify_hybrid.sh
     ```

4. **`SHA256SUMS.txt`:**
   - Cryptographic checksums for all certificates, verifier scripts, C99 sources, and Lean 4 source files.
