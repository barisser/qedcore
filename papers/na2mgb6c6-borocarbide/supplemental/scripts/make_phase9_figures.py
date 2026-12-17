#!/usr/bin/env python3
"""Generate publication-grade vector PDF + PNG figures for Phase 9 methodology manuscript."""
import csv
import json
from pathlib import Path
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = Path("/Users/barisser/.gemini/antigravity/scratch/rtsc-discovery")
OUT = ROOT / "phase9_methodology/manuscript/figures"
OUT.mkdir(parents=True, exist_ok=True)

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "font.size": 8.5,
    "axes.labelsize": 9,
    "axes.titlesize": 9.5,
    "legend.fontsize": 7.5,
    "xtick.labelsize": 8,
    "ytick.labelsize": 8,
    "axes.linewidth": 0.8,
})

# Load JSONs
with open(ROOT / "phase9_methodology/dft_checks/dft_vs_3umlip_12na_mg_bc.json") as f:
    d12 = json.load(f)
with open(ROOT / "phase9_methodology/mlip_bench/fixed_geom_disentanglement.json") as f:
    dfix = json.load(f)

# ------------------------------------------------------------------
# FIG 1: 12-Structure Parity & Individual Phase Error Attribution
# ------------------------------------------------------------------
fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(7.4, 3.3), dpi=300)

rows = d12["rows"]
dft_y = np.array([r["dft_pbe_d3_ehull"] for r in rows])
m0 = np.array([r["MACE-MP-0"] for r in rows])
mpa = np.array([r["MACE-MPA-0"] for r in rows])
chg = np.array([r["CHGNet"] for r in rows])

ax1.plot([-20, 220], [-20, 220], "k--", lw=0.9, alpha=0.6, label="Parity ($y=x$)")
ax1.axhline(0, color="gray", lw=0.6, ls=":")
ax1.scatter(dft_y, m0, s=36, marker="o", color="#d62728", edgecolor="k", lw=0.4,
            label=f"MACE-MP-0 (MPtrj; MAE {d12['hole_doped_stats']['MACE-MP-0']['mae_mev_at']:.1f})")
ax1.scatter(dft_y, chg, s=36, marker="s", color="#ff7f0e", edgecolor="k", lw=0.4,
            label=f"CHGNet (MPtrj; MAE {d12['hole_doped_stats']['CHGNet']['mae_mev_at']:.1f})")
ax1.scatter(dft_y, mpa, s=42, marker="^", color="#1f77b4", edgecolor="k", lw=0.4,
            label=f"MACE-MPA-0 (MPtrj+sAlex; MAE {d12['hole_doped_stats']['MACE-MPA-0']['mae_mev_at']:.1f})")

ax1.set_xlabel(r"Pure PBE-D3(BJ) $E_{\mathrm{hull}}$ (meV/atom)")
ax1.set_ylabel(r"uMLIP $E_{\mathrm{hull}}$ (meV/atom)")
ax1.set_title("(a) 12 Na–Mg–B–C Layered Borocarbides")
ax1.set_xlim(-10, 215)
ax1.set_ylim(-130, 225)
ax1.legend(loc="upper left", frameon=True, framealpha=0.92, fontsize=6.8)
ax1.grid(alpha=0.25, lw=0.5)

# Panel (b): Individual phase error attribution at fixed PBE-D3 geometry
phases = ["NaBC", "B4C", "MgB2C2", "NaB6", "Mg2B6C6", "Na2MgB6C6"]
labels_b = [r"$\mathrm{NaBC}$", r"$\mathrm{B_4C}$", r"$\mathrm{MgB_2C_2}$",
            r"$\mathrm{NaB_6}$", r"$\mathrm{Mg_2B_6C_6}$", r"$\mathrm{Na_2MgB_6C_6}$"]
# Exact values from multi_mlip_report.md Section 2 (fixed PBE-D3 geometry)
err_m0 = [4.18, -25.82, -43.90, -144.49, -155.77, -175.89]
err_chg = [40.62, 0.34, -37.01, -157.27, -163.71, -143.03]
err_mpa = [37.39, 10.28, -24.51, -99.97, -79.91, -45.50]

x = np.arange(len(phases))
w = 0.25
ax2.axhline(0, color="k", lw=0.8)
ax2.bar(x - w, err_m0, width=w, color="#d62728", edgecolor="k", lw=0.4, label="MACE-MP-0")
ax2.bar(x, err_chg, width=w, color="#ff7f0e", edgecolor="k", lw=0.4, label="CHGNet")
ax2.bar(x + w, err_mpa, width=w, color="#1f77b4", edgecolor="k", lw=0.4, label="MACE-MPA-0")
ax2.axvline(2.5, color="gray", ls="--", lw=0.8, alpha=0.7)
ax2.text(1.0, -90, "Closed-shell /\n3D refs", ha="center", fontsize=7.2, color="#444")
ax2.text(4.1, 22, "Hole-doped /\nboride sinks", ha="center", fontsize=7.2, color="#444")
ax2.set_xticks(x)
ax2.set_xticklabels(labels_b, rotation=22, ha="right")
ax2.set_ylabel(r"$\Delta\Delta H_f$ vs. PBE-D3 (meV/atom)")
ax2.set_title("(b) Phase Formation-Energy Error (@ PBE-D3 geom)")
ax2.set_ylim(-195, 55)
ax2.legend(loc="lower left", frameon=True, framealpha=0.9)
ax2.grid(axis="y", alpha=0.25, lw=0.5)

fig.tight_layout()
fig.savefig(OUT / "fig1_umlip_parity.pdf", bbox_inches="tight")
fig.savefig(OUT / "fig1_umlip_parity.png", bbox_inches="tight")
plt.close(fig)

# ------------------------------------------------------------------
# FIG 2: Matched R1 Disentanglement + Orderings / Constrained Hull
# ------------------------------------------------------------------
fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(7.4, 3.3), dpi=300)

methods = ["MACE-MP-0", "CHGNet", "MACE-MPA-0", "Plain PBE", "PBE-D3(BJ)"]
r1_self = [-2.93, 21.16, 99.87, 106.08, 133.77]
r1_fixed = [-1.86, 19.43, 103.13, 116.37, 136.56]  # uMLIP@D3 geom; DFT@MACE geom
x = np.arange(len(methods))
w = 0.34
ax1.axhline(0, color="k", lw=0.8)
ax1.bar(x - w/2, r1_self, width=w, color="#2b5c8f", edgecolor="k", lw=0.4, label="Self-relaxed geom.")
ax1.bar(x + w/2, r1_fixed, width=w, color="#8ecae6", edgecolor="k", lw=0.4, label="Cross-fixed geom.")
for i, (v1, v2) in enumerate(zip(r1_self, r1_fixed)):
    ax1.text(i - w/2 - 0.04, v1 + (4 if v1 >= 0 else -11), f"{v1:+.1f}", ha="center", fontsize=5.8)
    ax1.text(i + w/2 + 0.04, v2 + (4 if v2 >= 0 else -11), f"{v2:+.1f}", ha="center", fontsize=5.8)
ax1.set_xticks(x)
ax1.set_xticklabels(methods, rotation=18, ha="right")
ax1.set_ylabel(r"Matched $R_1$ $\Delta E$ (meV/atom)")
ax1.set_title("(a) 2×2 Geometry vs. Energy Disentanglement ($R_1$)")
ax1.set_ylim(-25, 162)
ax1.legend(loc="upper left", frameon=True, framealpha=0.92, fontsize=7.2)
ax1.grid(axis="y", alpha=0.25, lw=0.5)

# Panel (b): Orderings + Stacking (Global PBE-D3 vs Constrained Layered)
ords = ["ord2\n(seg.)", "ord4\n(AA)", "ord3\n(stripe)", "ord1\n(P312)", "Mg$_2$B$_6$C$_6$\n($hP7$)", "Mg$_2$B$_6$C$_6$\n($hP14$)"]
glob_d3 = [121.78, 122.22, 143.16, 155.48, 153.24, 167.48]
lay_d3 = [21.73, 22.17, 43.11, 55.42, np.nan, np.nan]
x2 = np.arange(len(ords))
w2 = 0.36
ax2.bar(x2 - w2/2, glob_d3, width=w2, color="#c1121f", alpha=0.85, edgecolor="k", lw=0.4, label="Global PBE-D3 $E_{\\mathrm{hull}}$")
ax2.bar(x2[:4] + w2/2, lay_d3[:4], width=w2, color="#2a9d8f", alpha=0.9, edgecolor="k", lw=0.4, label="Constrained layered $\\Delta E$")
for i, v in enumerate(glob_d3):
    ax2.text(i - w2/2, v + 3.5, f"{v:.1f}", ha="center", fontsize=6.2)
for i in range(4):
    ax2.text(i + w2/2, lay_d3[i] + 3.5, f"{lay_d3[i]:.1f}", ha="center", fontsize=6.2)
ax2.set_xticks(x2)
ax2.set_xticklabels(ords, fontsize=6.5)
ax2.set_ylabel("Decomposition Energy (meV/atom)")
ax2.set_title("(b) Orderings, Stacking & Constrained Layered Hull")
ax2.set_ylim(0, 215)
ax2.legend(loc="upper left", frameon=True, framealpha=0.92, fontsize=7.0)
ax2.grid(axis="y", alpha=0.25, lw=0.5)

fig.tight_layout()
fig.savefig(OUT / "fig2_disentanglement_orderings.pdf", bbox_inches="tight")
fig.savefig(OUT / "fig2_disentanglement_orderings.png", bbox_inches="tight")
plt.close(fig)

# ------------------------------------------------------------------
# FIG 3: DFT Gamma-Point Phonons + Self-Consistent PBE-PAW PDOS
# ------------------------------------------------------------------
fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(7.4, 3.2), dpi=300)

# Panel (a): DFT ph.x vs MACE-MP-0 Gamma-point min/max optical frequencies
cats = [r"$\mathrm{Mg_2B_6C_6}$" + "\n($hP7$)\nmin opt.", r"$\mathrm{Na_2MgB_6C_6}$" + "\n(ord2)\nmin opt.",
        r"$\mathrm{Mg_2B_6C_6}$" + "\n($hP7$)\nmax opt.", r"$\mathrm{Na_2MgB_6C_6}$" + "\n(ord2)\nmax opt."]
dft_freq = [240.14, 126.50, 1171.45, 1114.02]
mace_freq = [177.11, 68.48, 1193.91, 1137.19]
x3 = np.arange(len(cats))
w3 = 0.34
ax1.bar(x3 - w3/2, dft_freq, width=w3, color="#1d3557", edgecolor="k", lw=0.4, label=r"QE $\mathrm{ph.x}$ (DFT)")
ax1.bar(x3 + w3/2, mace_freq, width=w3, color="#e63946", alpha=0.85, edgecolor="k", lw=0.4, label="MACE-MP-0")
for i, (vd, vm) in enumerate(zip(dft_freq, mace_freq)):
    diff = vm - vd
    ax1.text(i, max(vd, vm) + 32, f"{diff:+.0f}", ha="center", fontsize=7, fontweight="bold",
             color="#b00" if diff < 0 else "#1d3557")
ax1.set_xticks(x3)
ax1.set_xticklabels(cats, fontsize=6.7)
ax1.set_ylabel(r"$\Gamma$-Point Frequency ($\mathrm{cm}^{-1}$)")
ax1.set_title(r"(a) Ab-Initio $\Gamma$-Phonons (0 imag.) vs. MACE")
ax1.set_ylim(0, 1340)
ax1.legend(loc="upper left", frameon=True, framealpha=0.9)
ax1.grid(axis="y", alpha=0.25, lw=0.5)

# Panel (b): Self-consistent PSLibrary PBE-PAW PDOS near E_F
def load_pdos(path):
    e, tot, sig, pi = [], [], [], []
    with open(path) as f:
        r = csv.DictReader(f)
        for row in r:
            ev = float(row["E_minus_EF_eV"])
            if -3.5 <= ev <= 2.5:
                e.append(ev)
                tot.append(float(row["total_dos"]))
                sig.append(float(row["bc_sigma_pxpy"]))
                pi.append(float(row["bc_pi_pz"]))
    return np.array(e), np.array(tot), np.array(sig), np.array(pi)

e1, tot1, sig1, pi1 = load_pdos(ROOT / "phase8_revision/tier2_compute/Na2MgB6C6_pbe_paw_pdos.csv")
e2, tot2, sig2, pi2 = load_pdos(ROOT / "phase8_revision/tier2_compute/Mg2B6C6_pbe_paw_pdos.csv")

ax2.axvline(0.0, color="k", ls="--", lw=0.8)
ax2.plot(e1, tot1, color="#1d3557", lw=1.2, label=r"$\mathrm{Na_2MgB_6C_6}$ total")
ax2.plot(e1, sig1, color="#e63946", lw=1.3, label=r"$\mathrm{Na_2MgB_6C_6}$ B/C $\sigma$ (45.8%)")
ax2.plot(e2, tot2, color="#457b9d", lw=1.0, ls=":", label=r"$\mathrm{Mg_2B_6C_6}$ total")
ax2.plot(e2, sig2, color="#f4a261", lw=1.2, ls="--", label=r"$\mathrm{Mg_2B_6C_6}$ B/C $\sigma$ (46.3%)")
ax2.set_xlim(-3.0, 2.2)
ax2.set_ylim(0, 7.2)
ax2.set_xlabel(r"$E - E_F$ (eV)")
ax2.set_ylabel("DOS (states / eV / f.u.)")
ax2.set_title("(b) Self-Consistent PBE-PAW PDOS")
ax2.legend(loc="upper right", frameon=True, framealpha=0.9, fontsize=6.8)
ax2.grid(alpha=0.25, lw=0.5)

fig.tight_layout()
fig.savefig(OUT / "fig3_phonons_pdos.pdf", bbox_inches="tight")
fig.savefig(OUT / "fig3_phonons_pdos.png", bbox_inches="tight")
plt.close(fig)

print("Generated all 3 Phase 9 figures in", OUT)
