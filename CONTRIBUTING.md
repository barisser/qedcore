# Contributing to QEDCore (`qedcore`)

QEDCore is an open-source collaborative archive of machine-verified mathematical theorems (`theorems/`), community extensions (`community/`), and verified scientific papers (`papers/`).

## Ways to Contribute

1. **Community Lean 4 Modules (`community/theorems/`):** Submit PRs adding Mathlib-only Lean 4 theorems (`0 sorry`, `0 native_decide`, standard axioms only). Everything under `community/` is 100% community-owned and never overwritten by automated syncs.
2. **Independent Verification & Audit Reports:** Run `lake build` or `python3 verify_*.py` on any package and open an Issue/PR logging your environment and outcome.
3. **Formal Refutations & Bug Reports:** If you find an error, edge case, missing citation, or prose-to-Lean mismatch, open an Issue immediately.
4. **New Verified Papers (`papers/<slug>/`):** Open a PR containing `manuscript.pdf`, minimal standalone `supplemental/`, and `manifest.toml` (schema at [`qedcore.com/contribute/`](https://qedcore.com/contribute/)).
