# Supplemental Raw-Log Verification Package — QED-23 v2

Standalone raw Quantum ESPRESSO output logs, crystal structures, multi-uMLIP datasets, and raw-log verification code accompanying:

> **Machine-Learned Stability and First-Principles Metastability in Hole-Doped Layered Borocarbides**  
> Andrew Barisser — QEDCore (`qedcore.com`)

## Contents
- `verify_from_raw_qe.py` — Independent verifier that parses all archived raw Quantum ESPRESSO `.out` and `ph.out` logs directly from `./raw_qe_logs/` (never trusting pre-computed summary JSONs) and recomputes every LP convex hull, matched reaction (`R1`), $2\times 2$ fixed-geometry disentanglement, stacking/ordering energy, constrained layered hull (`MgB2C2 + 4 Na0.5BC`), static $0\text{ K}$ exchange energy, and DFPT $\Gamma$-point optical phonon bound from scratch.
- `raw_qe_logs/` — Complete text `.in` and `.out` logs for all 36 `vc-relax` runs, 20 fixed-geometry single-point runs, and 2 DFPT `ph.x` $\Gamma$-phonon runs, plus `pseudopotential_manifest.json` (SHA256 checksums of all PSLibrary 1.0.0 PBE-PAW UPFs).
- `structures/` — All 26 layered borocarbide `.cif` structures (`dataset_26/`) and PBE-D3(BJ)/PBE-PAW-relaxed `.cif`s (`pbe_d3_relaxed/`).
- `data/` — Multi-uMLIP (`MACE-MP-0`, `CHGNet`, `MACE-MPA-0`) benchmark JSONs and self-consistent PSLibrary 1.0.0 PBE-PAW PDOS CSV curves.
- `scripts/` — Figure-generation script (`make_phase9_figures.py`).
- `SHA256SUMS.txt` — Cryptographic checksums of all package files.

## Quick Verification
```bash
shasum -a 256 -c SHA256SUMS.txt
python3 verify_from_raw_qe.py
```
