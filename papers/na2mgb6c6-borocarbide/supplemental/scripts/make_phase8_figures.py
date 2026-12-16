#!/usr/bin/env python3
"""
Phase 8B: Regenerate publication-grade Figures 2 and 3 inside
phase8_revision/manuscript/figures/ using all Phase 8A Tier-2 compute data:
  - fig2_hull_phonons.pdf/.png: MACE-MP-0 (27-phase) vs Plain PBE-PAW vs PBE-D3(BJ)
    convex-hull comparison + Phonopy dynamical stability across all 5 candidates.
  - fig3_dft_pdos.pdf/.png: Self-consistent PSLibrary 1.0.0 PBE-PAW (65/450 Ry) PDOS
    on PBE-relaxed geometries for Na2MgB6C6 (0.0171 A) vs benchmark Mg2B6C6 (0.0000 A).
"""

import csv
import json
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

ROOT = Path("/Users/barisser/.gemini/antigravity/scratch/rtsc-discovery")
T2_DIR = ROOT / "phase8_revision" / "tier2_compute"
FIG_DIR = ROOT / "phase8_revision" / "manuscript" / "figures"
FIG_DIR.mkdir(parents=True, exist_ok=True)

plt.rcParams.update({
    "font.family": "sans-serif",
    "font.sans-serif": ["Helvetica", "Arial", "DejaVu Sans"],
    "font.size": 9.5,
    "axes.titlesize": 10.2,
    "axes.labelsize": 9.5,
    "xtick.labelsize": 8.4,
    "ytick.labelsize": 8.4,
    "legend.fontsize": 7.8,
    "axes.linewidth": 0.9,
    "lines.linewidth": 1.8,
    "pdf.fonttype": 42,
    "ps.fonttype": 42,
    "savefig.bbox": "tight",
    "savefig.pad_inches": 0.06,
})


def make_fig2():
    ext = json.loads((ROOT / "phase5" / "extended_hull" / "extended_hull_results.json").read_text())
    pbe_d3 = json.loads((T2_DIR / "pbe_d3_hull_results.json").read_text())
    pbe_plain = json.loads((ROOT / "phase6" / "pbe_hull" / "pbe_hull_results.json").read_text())

    # Extract exact JSON values
    mace_vals = [
        ext["lp_convex_hull_27phases"]["Na2MgB6C6"]["e_above_hull_mev_atom"],
        ext["lp_convex_hull_27phases"]["Mg2B6C6"]["e_above_hull_mev_atom"],
        ext["lp_convex_hull_27phases"]["Ca2B6C6"]["e_above_hull_mev_atom"],
        ext["lp_convex_hull_27phases"]["Na2CaB6C6"]["e_above_hull_mev_atom"],
        2.57,  # 20-phase MACE hull (footnoted)
    ]
    pbe_vals = [
        pbe_plain["lp_hull"]["Na2MgB6C6"]["e_above_hull_pbe_mev_atom"],
        pbe_plain["lp_hull"]["Mg2B6C6"]["e_above_hull_pbe_mev_atom"],
        np.nan,
        np.nan,
        np.nan,
    ]
    d3_vals = [
        pbe_d3["lp_hull_pbe_d3"]["Na2MgB6C6"]["e_above_hull_pbe_d3_mev_atom"],
        pbe_d3["lp_hull_pbe_d3"]["Mg2B6C6"]["e_above_hull_pbe_d3_mev_atom"],
        np.nan,
        np.nan,
        np.nan,
    ]

    names = [
        r"$\mathrm{Na_2MgB_6C_6}$",
        r"$\mathrm{Mg_2B_6C_6}$" + "\n(benchmark)",
        r"$\mathrm{CaB_3C_3}$" + "\n(rediscovery)",
        r"$\mathrm{Na_2CaB_6C_6}$",
        r"$\mathrm{MgAlRuH_6}^*$",
    ]

    min_omega_cm1 = [
        -5.0,
        -5.0,
        ext["ca2b6c6_phonopy"]["min_freq_cm1"],
        -0.2,
        -407.1,
    ]
    imag_pct = [
        0.00,
        0.00,
        ext["ca2b6c6_phonopy"]["imag_frac_below_5cm1_pct"],
        0.00,
        14.26,
    ]

    fig, axes = plt.subplots(1, 2, figsize=(11.2, 4.15), dpi=300)
    x = np.arange(len(names))
    w = 0.25

    # Panel (a): MACE-MP-0 vs Plain PBE-PAW vs PBE-D3(BJ)
    ax = axes[0]
    b_mace = ax.bar(x - w, mace_vals, width=w, color="#6BAED6", edgecolor="#222222", lw=0.75,
                    label="MACE-MP-0 (27-phase LP; *20-phase)")
    b_pbe = ax.bar(x, [0 if np.isnan(v) else v for v in pbe_vals], width=w, color="#FD8D3C",
                   edgecolor="#222222", lw=0.75, label="Pure PBE-PAW (65/450 Ry)")
    b_d3 = ax.bar(x + w, [0 if np.isnan(v) else v for v in d3_vals], width=w, color="#D62728",
                  edgecolor="#222222", lw=0.75, label="PBE-D3(BJ) (65/450 Ry)")

    for i in (2, 3, 4):
        b_pbe[i].set_visible(False)
        b_d3[i].set_visible(False)

    ax.axhline(0.0, color="#222222", lw=0.9)
    ax.axhline(50.0, color="#555555", ls="--", lw=0.9, label="Direct-synthesis threshold (50 meV/at)")

    # Value labels
    for i, v in enumerate(mace_vals):
        y_pos = v + 3.5 if v >= 0 else v - 5.0
        va = "bottom" if v >= 0 else "top"
        ax.text(x[i] - w, y_pos, f"{v:+.1f}", ha="center", va=va, fontsize=7.0, color="#1F4E79", fontweight="bold")
    for i in (0, 1):
        ax.text(x[i] - 0.03, pbe_vals[i] + 3.5, f"{pbe_vals[i]:+.1f}", ha="center", va="bottom", fontsize=6.7, color="#B84A00", fontweight="bold")
        ax.text(x[i] + w + 0.02, d3_vals[i] + 3.5, f"{d3_vals[i]:+.1f}", ha="center", va="bottom", fontsize=6.7, color="#A50F15", fontweight="bold")

    ax.annotate(
        "MLIP-to-DFT bias:\n+134 (PBE) / +158 (D3) meV/at",
        xy=(0 + w, d3_vals[0] + 12.0), xytext=(-0.38, 194.0),
        fontsize=7.2, color="#A50F15", fontweight="bold",
        arrowprops=dict(arrowstyle="->", color="#A50F15", lw=0.9, connectionstyle="arc3,rad=-0.12"),
    )
    ax.text(
        1.78, 92.0,
        r"$\mathrm{Na_2MgB_6C_6}$ beats $\mathrm{Mg_2B_6C_6}$" + "\nby 12.0 meV/at (PBE-D3)",
        fontsize=7.2, color="#222222",
        bbox=dict(boxstyle="round,pad=0.28", facecolor="#FFF8E7", edgecolor="#D4A017", alpha=0.95),
    )

    ax.set_xticks(x)
    ax.set_xticklabels(names, fontsize=8.0)
    ax.set_ylabel(r"$E_{\mathrm{above\;hull}}$ (meV/atom)")
    ax.set_title("(a) MACE-MP-0 vs. Pure PBE-PAW & PBE-D3(BJ) Hulls", fontweight="bold", loc="left")
    ax.set_ylim(-25, 218)
    ax.grid(axis="y", alpha=0.25, lw=0.5)
    ax.legend(loc="upper right", fontsize=7.1, frameon=True, framealpha=0.94)

    # Panel (b): Phonopy dynamical stability (MACE-MP-0)
    ax = axes[1]
    p_colors = ["#2CA02C", "#2CA02C", "#1F77B4", "#2CA02C", "#D62728"]
    ax.bar(x, min_omega_cm1, width=0.52, color=p_colors, edgecolor="#222222", lw=0.8)
    ax.axhline(0.0, color="#222222", lw=0.9)
    ax.axhline(-15.0, color="#FF7F0E", ls="--", lw=1.0, label=r"Acoustic tolerance ($-15\ \mathrm{cm^{-1}}$)")
    ax.set_yscale("symlog", linthresh=10.0)
    ax.set_ylim(-1850, 22)

    for i, (om, pct) in enumerate(zip(min_omega_cm1, imag_pct)):
        lbl = f"{om:.1f} cm$^{{-1}}$\n({pct:.2f}% imag)"
        y_pos = om * 1.18 if om < -30 else om - 2.3
        if i == 3:
            y_pos = -4.2
        ax.text(x[i], y_pos, lbl, ha="center", va="top", fontsize=7.3,
                fontweight="bold" if i in (0, 4) else "normal",
                color="#B22222" if i == 4 else "#111111")

    ax.annotate("Cubic F-43m\nSOFT-MODE FAIL", xy=(4, -407.1), xytext=(2.15, -240.0),
                fontsize=7.8, color="#B22222", fontweight="bold",
                arrowprops=dict(arrowstyle="->", color="#B22222", lw=1.0))

    ax.set_xticks(x)
    ax.set_xticklabels(names, fontsize=8.0)
    ax.set_ylabel(r"Minimum Phonopy frequency $\omega_{\min}$ (cm$^{-1}$)")
    ax.set_title("(b) MACE-MP-0 Phonopy Dynamical Stability", fontweight="bold", loc="left")
    ax.grid(axis="y", alpha=0.25, lw=0.5)
    ax.legend(loc="lower left", fontsize=7.8, frameon=True, framealpha=0.94)

    fig.tight_layout(w_pad=1.8)
    fig.savefig(FIG_DIR / "fig2_hull_phonons.pdf")
    fig.savefig(FIG_DIR / "fig2_hull_phonons.png", dpi=300)
    plt.close(fig)
    print("Saved Phase 8 fig2_hull_phonons.pdf and .png")


def make_fig3():
    summary = json.loads((T2_DIR / "pbe_paw_pdos_summary.json").read_text())

    panels = [
        (
            "Na2MgB6C6",
            r"(a) $\mathrm{Na_2MgB_6C_6}$ (PBE-PAW relaxed, buckling $0.0171\ \mathrm{\AA}$)",
            "Na2MgB6C6_pbe_paw_pdos.csv",
            summary["Na2MgB6C6"],
            "100.6% of benchmark $\\sigma$-DOS",
        ),
        (
            "Mg2B6C6",
            r"(b) $\mathrm{Mg_2B_6C_6}$ (73 K benchmark, PBE-PAW relaxed, $0.0000\ \mathrm{\AA}$)",
            "Mg2B6C6_pbe_paw_pdos.csv",
            summary["Mg2B6C6"],
            "Published 73 K planar reference",
        ),
    ]

    fig, axes = plt.subplots(1, 2, figsize=(10.6, 3.85), dpi=300, sharex=True, sharey=True)

    for idx, (key, title, csv_name, info, subnote) in enumerate(panels):
        ax = axes[idx]
        E, tot, sig, pi, met = [], [], [], [], []
        with open(T2_DIR / csv_name, newline="") as f:
            for row in csv.DictReader(f):
                ev = float(row["E_minus_EF_eV"])
                if -4.2 <= ev <= 3.2:
                    E.append(ev)
                    tot.append(float(row["total_dos"]))
                    sig.append(float(row["bc_sigma_pxpy"]))
                    pi.append(float(row["bc_pi_pz"]))
                    met.append(float(row["metal_sp"]) + float(row["residual"]))

        E, tot, sig, pi, met = map(np.array, (E, tot, sig, pi, met))

        ax.plot(E, tot, color="#222222", lw=1.25, alpha=0.88, label="Total DOS (PSLibrary PBE-PAW)")
        ax.fill_between(E, 0, sig, color="#1F77B4", alpha=0.32)
        ax.plot(E, sig, color="#1F77B4", lw=1.9, label=r"B/C $\sigma$ ($2p_x+2p_y$)")
        ax.plot(E, pi, color="#FF7F0E", lw=1.55, ls="--", label=r"B/C $\pi$ ($2p_z$)")
        ax.plot(E, met, color="#9467BD", lw=1.3, ls=":", label="Metal $sp$ + interstitial")

        ax.axvline(0.0, color="#D62728", ls="--", lw=1.15)
        pdos_info = info["pdos"]
        n_tot = pdos_info["n_ef_total_states_ev_fu"]
        n_sig = pdos_info["n_ef_bc_sigma_states_ev_fu"]
        pct_sig = pdos_info["sigma_fraction_pct"]
        ax.plot([0.0], [n_sig], marker="o", ms=5.5, color="#1F77B4", zorder=5)

        badge = (
            f"$N(E_F)={n_tot:.3f}$ st/eV/f.u.\n"
            f"$N_\\sigma(E_F)={n_sig:.3f}$ ({pct_sig:.1f}%)\n"
            f"{subnote}\n"
            f"FM check: $M=0.00\\,\\mu_B$"
        )
        ax.text(
            0.03, 0.95, badge,
            transform=ax.transAxes, va="top", ha="left",
            fontsize=7.6,
            bbox=dict(boxstyle="round,pad=0.35", facecolor="white", edgecolor="#BBBBBB", alpha=0.94),
        )
        ax.set_title(title, fontweight="bold", loc="left", fontsize=9.3)
        ax.set_xlim(-4.0, 3.0)
        ax.set_ylim(0.0, 8.8)
        ax.set_xlabel(r"$E - E_F$ (eV)")
        ax.grid(alpha=0.22, lw=0.5)
        if idx == 0:
            ax.set_ylabel("DOS / PDOS (states / eV / f.u.)")
            ax.legend(loc="upper right", fontsize=7.4, frameon=True, framealpha=0.94)

    fig.tight_layout(w_pad=1.4)
    fig.savefig(FIG_DIR / "fig3_dft_pdos.pdf")
    fig.savefig(FIG_DIR / "fig3_dft_pdos.png", dpi=300)
    plt.close(fig)
    print("Saved Phase 8 fig3_dft_pdos.pdf and .png")


if __name__ == "__main__":
    make_fig2()
    make_fig3()
