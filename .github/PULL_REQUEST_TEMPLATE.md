## Summary

<!-- Briefly describe the theorem(s), verification audit, paper, or fix in this PR. -->

Fixes #<!-- issue number, if applicable -->

## Contribution Type

- [ ] Community Lean 4 module (`community/theorems/`)
- [ ] Independent verification audit / negative result (`community/audits/`)
- [ ] New verified paper (`papers/<slug>/`)
- [ ] Core theorem / documentation / maintenance

## Verification Checklist

- [ ] Zero `sorry` and zero `native_decide` across all `.lean` files
- [ ] Only standard Lean/Mathlib axioms used (no custom `axiom` declarations)
- [ ] `lake build` passes locally (if Lean files were added or modified)
- [ ] Python verification scripts pass locally (if `papers/` supplementals were modified)
- [ ] Frontmatter schema filled out (if adding a post under `community/audits/`)
- [ ] AI involvement disclosed (if applicable)
