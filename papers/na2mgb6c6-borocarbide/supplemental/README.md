# Supplemental Verification Package — QED-23 (`Na2MgB6C6` Layered Borocarbide)

Standalone data, structures, and verification scripts accompanying:

> **Falsification-First Screening of Ambient-Pressure Layered Borocarbide Superconductor Candidate $\mathrm{Na_2MgB_6C_6}$: Dispersion-Corrected DFT Hulls, Self-Consistent $\sigma$-Band Electronic Structure, and Systematic MLIP-to-DFT Shifts**  
> Andrew Barisser — QEDCore (`qedcore.com`)

## Contents
- `verify_results.py` — Pure-Python (stdlib-only) verifier checking every headline number in Table I and Eqs. (1)–(2) against the archived Quantum ESPRESSO v7.6 and MACE-MP-0 JSON outputs.
- `structures/` — Initial and PBE-PAW-relaxed `.cif` crystal structures (`Na2MgB6C6_pbe_relaxed.cif`, `Mg2B6C6_pbe_relaxed.cif`, `Na2CaB6C6.cif`, `MgAlRuH6.cif`, `K0.5Rb0.5PH3.cif`).
- `data/` — Raw JSON outputs for the 27-phase MACE-MP-0 LP hull, 10-phase plain PBE-PAW and `PBE-D3(BJ)` `vc-relax` LP hulls, self-consistent PSLibrary 1.0.0 PBE-PAW PDOS/FM checks, 60-atom 5.0 ps 300 K MD, `DiffSC-Lab` optimization trajectories, and plot-ready PDOS CSV curves.
- `scripts/` — Reproducible `DiffSC-Lab` (`run_diffsc.py`) and figure-generation (`make_phase8_figures.py`) scripts.
- `SHA256SUMS.txt` — Cryptographic checksums of all package artifacts.

## Quick Verification
```bash
shasum -a 256 -c SHA256SUMS.txt
python3 verify_results.py
```
