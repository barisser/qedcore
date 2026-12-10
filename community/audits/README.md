# Community Audits, Benchmarks & Scientific Notes (`community/audits/`)

Submit structured, Git-versioned verification audits, independent reproductions, benchmarks, or negative results here. Automated upstream syncs never overwrite files in `community/`.

## How to Submit

1. Copy [`_template.md`](_template.md) to `community/audits/YYYY-MM-DD-<short-slug>.md`.
2. Fill in the required YAML frontmatter (`title`, `authors`, `kind`, `target`, `status`, `summary`).
3. Open a Pull Request against `main`. The **Tiered Proof Gate** CI workflow will automatically validate your frontmatter schema and run verification checks.
