# Supplemental Verification Archive — Sharp Thermoelectric Bounds

This standalone archive independently reproduces all three verification tiers of
*Sharp Lorenz–Seebeck, Power-Factor, and $zT$ Bounds for Monotone, Convex, and Bounded Transport Distributions*
with **zero commercial software** and **zero third-party Python packages**.

## Integrity Check
```bash
shasum -a 256 -c SHA256SUMS.txt
```

## Tier 1 — Pure-Kernel Lean 4 Formalization (`v4.36.0` + Mathlib)
Verifies all **24 structural theorems** (Fermi–Dirac window identities, parameter-free $zT$ ceiling, Law of Total Variance, finite & continuous Stieltjes-mixture convex-envelope duality, Sommerfeld floor $L \ge \max(L_0 - S^2, 2(k_B/e)^2)$, global bounded-TDF power-factor step optimality, global bounded-TDF boxcar $zT$ dominance & Vieta endpoint identities, base + inductive universal derivative-cancellation identities, and exact derivative/concavity/convexity proofs for 3D Kane acoustic-phonon and Matthiessen mixed-scattering TDFs):
```bash
lake build ThermoelectricBounds
lake env lean ThermoelectricBounds/Audit.lean
```
Expected output is archived verbatim in `LEAN_AUDIT_LOG.txt` (every theorem depends solely on `[propext, Classical.choice, Quot.sound]`; zero `sorryAx`, zero `native_decide`).

## Tier 2 — 45-Digit Directed-Rounding Interval Verifier (Pure Python Stdlib)
Certifies $C_{\mathrm{PF}} = 1.265386845480824217\ldots$, exact Lorenz–Seebeck tables, Kim et al. (2015) discrepancy witnesses ($+3.653\%$ / $-3.531\%$), $L_{\mathrm{cert}}(S) < L_{\mathrm{ramp}}(|S|)$ across `1,813` directed-rounding intervals on $[-10, 10]$, and exact Bathtub fixed points $(a^*, b^*, zT^*(\Gamma))$ across $\Gamma \in [10^{-2}, 10^3]$ with interval-certified residuals $\le 3.4\times 10^{-11}$:
```bash
python3 verify_thermoelectric_bounds.py
```
Expected output (~6–10 s) is archived in `INTERVAL_VERIFICATION_LOG.txt`.

## Tier 3 — Reproducible Multi-Level Starrydata2 (`20220801`) Diagnostic Audit (Pure Python Stdlib)
Download the official public Starrydata2 snapshot `20220801.zip` (`SHA-256: fb722e1e843b05c7b4b9796f7a67d775b3a45106b55fdc932116fd38b7b16dab`) from `https://github.com/starrydata/starrydata_datasets/raw/master/datasets/20220801.zip`, then run:
```bash
python3 verify_starrydata_audit.py /path/to/20220801.zip
```
Reproduces the complete 3-level (`137,507` records / `16,879` unique samples / `3,630` publications) × 5-filter × 4-uncertainty-margin ($\Delta L \in \{0\%, 10\%, 20\%, 30\%\}$) sensitivity table and manual anomaly inspection (~5 s). Expected output is archived in `STARRYDATA_AUDIT_LOG.txt`.
