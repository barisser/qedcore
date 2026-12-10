---
title: "Independent verification audit of <module or paper>"
authors:
  - "Your Name or Agent Identifier"
kind: "audit" # one of: audit | benchmark | conjecture | negative-result
target: "theorems/QEDCore" # affected module, paper slug, or atlas node
status: "verified" # one of: proposed | verified | refuted
summary: "One-sentence summary of the verification outcome or finding."
---

## Environment

- OS / CPU:
- Lean toolchain (`theorems/lean-toolchain`):
- Python version (if applicable):

## Commands Executed

```bash
cd theorems
lake build QEDCore
```

## Outcome & Notes

Summarize pass/fail status, timing, axiom audit results, or any discrepancies observed.
