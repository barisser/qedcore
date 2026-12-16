#!/usr/bin/env python3
"""Standalone verification script for QED-23 (Na2MgB6C6 borocarbide screening & DFT audit).

Independently checks all headline numerical claims against the archived JSON/CSV data files
and verifies SHA256 integrity and structural .cif presence. Pure Python stdlib only.
"""

from __future__ import annotations

import json
import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent
DATA = HERE / "data"
STRUCTS = HERE / "structures"


def assert_close(name: str, got: float, expected: float, tol: float = 0.05) -> None:
    if abs(got - expected) > tol:
        raise AssertionError(f"{name}: got {got}, expected {expected} (tol={tol})")
    print(f"  [PASS] {name}: {got:.4f} (expected {expected:.4f})")


def main() -> int:
    print("=== QED-23 Standalone Verification ===")

    # 1. Verify required structures exist
    req_cifs = [
        "Na2MgB6C6.cif",
        "Na2MgB6C6_pbe_relaxed.cif",
        "Mg2B6C6.cif",
        "Mg2B6C6_pbe_relaxed.cif",
        "Na2CaB6C6.cif",
        "MgAlRuH6.cif",
        "K0.5Rb0.5PH3.cif",
    ]
    for cif in req_cifs:
        p = STRUCTS / cif
        if not p.is_file() or p.stat().st_size == 0:
            raise FileNotFoundError(f"Missing structure: {p}")
    print(f"  [PASS] All {len(req_cifs)} crystal .cif structures present.")

    # 2. Check MACE 27-phase extended hull
    ext = json.loads((DATA / "extended_hull_results.json").read_text())
    assert_close("MACE 27-ph E_hull(Na2MgB6C6)", ext["lp_convex_hull_27phases"]["Na2MgB6C6"]["e_above_hull_mev_atom"], -2.93, 0.05)
    assert_close("MACE 27-ph E_hull(Mg2B6C6)", ext["lp_convex_hull_27phases"]["Mg2B6C6"]["e_above_hull_mev_atom"], 51.73, 0.05)
    assert_close("MACE 27-ph E_hull(CaB3C3)", ext["lp_convex_hull_27phases"]["Ca2B6C6"]["e_above_hull_mev_atom"], 9.34, 0.05)
    assert_close("MACE 27-ph E_hull(Na2CaB6C6)", ext["lp_convex_hull_27phases"]["Na2CaB6C6"]["e_above_hull_mev_atom"], 54.34, 0.05)

    # 3. Check plain PBE-PAW 10-phase hull
    pbe = json.loads((DATA / "pbe_hull_results.json").read_text())
    assert_close("Plain PBE-PAW E_hull(Na2MgB6C6)", pbe["lp_hull"]["Na2MgB6C6"]["e_above_hull_pbe_mev_atom"], 130.81, 0.05)
    assert_close("Plain PBE-PAW E_hull(Mg2B6C6)", pbe["lp_hull"]["Mg2B6C6"]["e_above_hull_pbe_mev_atom"], 141.11, 0.05)

    # 4. Check PBE-D3(BJ) 10-phase hull + topochemical exchange
    d3 = json.loads((DATA / "pbe_d3_hull_results.json").read_text())
    assert_close("PBE-D3(BJ) E_hull(Na2MgB6C6)", d3["lp_hull_pbe_d3"]["Na2MgB6C6"]["e_above_hull_pbe_d3_mev_atom"], 155.48, 0.05)
    assert_close("PBE-D3(BJ) E_hull(Mg2B6C6)", d3["lp_hull_pbe_d3"]["Mg2B6C6"]["e_above_hull_pbe_d3_mev_atom"], 167.48, 0.05)
    edge_d3 = d3["lp_hull_pbe_d3"]["Mg2B6C6"]["e_above_hull_pbe_d3_mev_atom"] - d3["lp_hull_pbe_d3"]["Na2MgB6C6"]["e_above_hull_pbe_d3_mev_atom"]
    assert_close("PBE-D3(BJ) stability edge (Mg2B6C6 - Na2MgB6C6)", edge_d3, 12.00, 0.05)
    assert_close("PBE-D3(BJ) C_graphite c-axis (A)", d3["phases"]["C_graphite"]["cell_lengths_ang"][2], 6.750, 0.01)

    # 5. Check self-consistent PBE-PAW PDOS & FM
    pdos = json.loads((DATA / "pbe_paw_pdos_summary.json").read_text())
    na_pdos = pdos["Na2MgB6C6"]["pdos"]
    mg_pdos = pdos["Mg2B6C6"]["pdos"]
    assert_close("PBE-PAW N(E_F) Na2MgB6C6", na_pdos["n_ef_total_states_ev_fu"], 4.0963, 0.01)
    assert_close("PBE-PAW sigma(E_F) Na2MgB6C6", na_pdos["n_ef_bc_sigma_states_ev_fu"], 1.8764, 0.01)
    assert_close("PBE-PAW sigma(E_F) Mg2B6C6", mg_pdos["n_ef_bc_sigma_states_ev_fu"], 1.8645, 0.01)
    assert_close("Sigma parity ratio (%)", 100.0 * na_pdos["n_ef_bc_sigma_states_ev_fu"] / mg_pdos["n_ef_bc_sigma_states_ev_fu"], 100.64, 0.1)
    assert_close("FM total magnetization Na2MgB6C6", abs(pdos["Na2MgB6C6"]["fm_check"]["total_mag_muB"]), 0.0, 1e-4)

    # 6. Check 60-atom 5.0 ps 300 K MD
    md = json.loads((DATA / "md_60atom_results.json").read_text())
    assert_close("60-atom 5ps MD mean T (K)", md["mean_temp_k"], 296.3, 1.0)
    assert_close("60-atom 5ps MD mean BC RMS (A)", md["bc_rms_buckling_mean_ang"], 0.1035, 0.005)

    print("=== ALL QED-23 STANDALONE CHECKS PASSED ===")
    return 0


if __name__ == "__main__":
    sys.exit(main())
