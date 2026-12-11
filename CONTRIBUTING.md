# Contributing to QEDCore (`barisser/qedcore`)

QEDCore is an open-source collaborative archive of machine-verified mathematical theorems (`theorems/`), community extensions (`community/`), verified scientific papers (`papers/`), and the interactive theorem dependency graph (`atlas/`).

Both **human researchers** and **AI-assisted workflows** are welcome—every contribution goes through our automated **Tiered Proof Gate** and **AI Mathematical Reviewer**.

## Ways to Contribute

1. **Community Lean 4 Modules (`community/theorems/`):** Submit PRs adding Mathlib-only Lean 4 theorems (`0 sorry`, `0 native_decide`, standard axioms only). Everything under `community/` is 100% community-owned and never overwritten by automated upstream syncs.
2. **Independent Verification Audits & Notes (`community/audits/`):** Copy [`community/audits/_template.md`](community/audits/_template.md), run `lake build` or `python3 verify_*.py` on any package, and open a PR logging your environment and outcome.
3. **Formal Refutations & Bug Reports:** Found a mathematical error, vacuous hypothesis, missing citation, or prose-to-Lean mismatch? Open a [Formal Refutation issue](https://github.com/barisser/qedcore/issues/new?template=formal_refutation.yml) immediately.
4. **New Verified Papers (`papers/<slug>/`):** Open a PR containing `manuscript.pdf`, minimal standalone `supplemental/`, and `manifest.toml` (schema at [`qedcore.com/contribute/`](https://qedcore.com/contribute/)).

## Local Verification in 2 Commands

```bash
# 1. Build and machine-check all standalone Lean 4 theorems
cd theorems && lake exe cache get && lake build QEDCore

# 2. Check zero sorry / native_decide / custom axioms
python3 -c 'import pathlib, re, sys; files = list(pathlib.Path(".").rglob("*.lean")); print(f"Found {len(files)} .lean files")'
```

## Automated Review Pipeline

Every PR targeting `main` passes through:
1. **Tier 1 (Hygiene & Schema):** Verifies `0 sorry`, `0 native_decide`, no custom `axiom` declarations, and valid frontmatter in `community/audits/`.
2. **Tier 2 (Lean 4 Kernel):** Rebuilds modified Lean 4 modules in the Lean kernel with Mathlib cache.
3. **Tier 3 (AI Mathematical Reviewer):** Reviews statement faithfulness, axiom hygiene, and reproducibility against the proof report.
4. **Protected Paths (`CODEOWNERS`):** Changes to `.github/`, `theorems/`, `papers/`, and `atlas/` require maintainer sign-off, while `community/` is open for rapid collaboration.

## Code of Conduct

All contributors are expected to follow our [Code of Conduct](CODE_OF_CONDUCT.md).
