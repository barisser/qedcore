#!/usr/bin/env python3
"""Standalone Reproducible Multi-Level, Filter-Sensitivity & Uncertainty-Aware Audit
of Starrydata2 (20220801 Snapshot) Against Exact Universal Lorenz-Seebeck & zT Bounds.

Pure Python standard library (zero third-party packages).
Usage:
    python3 verify_starrydata_audit.py /path/to/20220801.zip

Official dataset source:
    https://github.com/starrydata/starrydata_datasets/raw/master/datasets/20220801.zip
"""

from __future__ import annotations

import bisect
import csv
import hashlib
import io
import math
import pathlib
import sys
import time
import zipfile

KB_E = 1.380649e-23 / 1.602176634e-19
KB_E2 = KB_E * KB_E
PI2_6 = math.pi * math.pi / 6.0
PI2_3 = 2.0 * PI2_6
L0_SOMM = PI2_3 * KB_E2


def _pos_Li_neg(k: int, u: float) -> float:
    if u == 0.0:
        return 0.0
    if u <= 0.5:
        s = 0.0
        p = u
        for n in range(1, 80):
            term = p / (n ** k)
            s += term if (n % 2 == 1) else -term
            if term < 1e-17:
                break
            p *= u
        return s
    N = 50
    diff = [(u ** (n + 1)) / ((n + 1) ** k) for n in range(N)]
    tot = 0.0
    pow2 = 0.5
    for _ in range(N):
        tot += pow2 * diff[0]
        if abs(pow2 * diff[0]) < 1e-17:
            break
        diff = [diff[j] - diff[j + 1] for j in range(len(diff) - 1)]
        pow2 *= 0.5
    return tot


def _L123(t: float) -> tuple[float, float, float]:
    if t >= 0.0:
        u = math.exp(-t)
        return math.log1p(u), _pos_Li_neg(2, u), _pos_Li_neg(3, u)
    v = math.exp(t)
    return (
        -t + math.log1p(v),
        0.5 * t * t + PI2_6 - _pos_Li_neg(2, v),
        -(t ** 3) / 6.0 - PI2_6 * t + _pos_Li_neg(3, v),
    )


def build_exact_tables() -> tuple[list[float], list[float], list[float], list[float]]:
    s_step, L_step, s_ramp, L_ramp = [], [], [], []
    for k in range(-300, 401):
        t = k / 10.0
        L1, L2, L3 = _L123(t)
        if t > 25.0:
            u = math.exp(-t)
            c0 = 1.0 / (1.0 + u)
            l1u, l2u, l3u = L1 / u, L2 / u, L3 / u
            ss = t + l1u / c0
            es = (t * t + 2 * t * l1u / c0 + 2 * l2u / c0) - ss * ss
            sr = t + 2 * l2u / l1u
            er = 6 * (l3u / l1u) - 4 * ((l2u / l1u) ** 2)
        else:
            I0 = 1.0 / (1.0 + math.exp(t))
            I1 = t * I0 + L1
            I2 = t * t * I0 + 2 * t * L1 + 2 * L2
            ss = I1 / I0
            es = I2 / I0 - ss * ss
            r21 = L2 / L1
            r31 = L3 / L1
            sr = t + 2 * r21
            er = 6 * r31 - 4 * r21 * r21
        s_step.append(ss)
        L_step.append(es * KB_E2)
        s_ramp.append(sr)
        L_ramp.append(er * KB_E2)
    return s_step, L_step, s_ramp, L_ramp


def interp_L(s_abs: float, s_arr: list[float], L_arr: list[float], L_asymp: float) -> float:
    if s_abs <= s_arr[0]:
        return L_arr[0]
    if s_abs >= s_arr[-1]:
        return L_asymp
    idx = bisect.bisect_left(s_arr, s_abs)
    w = (s_abs - s_arr[idx - 1]) / (s_arr[idx] - s_arr[idx - 1])
    return L_arr[idx - 1] + w * (L_arr[idx] - L_arr[idx - 1])


def classify_material(comp: str) -> str:
    c = (comp or "").lower()
    if any(k in c for k in ("polyaniline", "pani", "pedot", "p3ht", "polypyrrole", "polymer", "cnt", "swcnt", "mwcnt", "graphene")):
        return "Conducting polymers / carbon"
    if any(k in c for k in ("cu2se", "cu2-xse", "cu1.", "cu2te", "cu1.25te", "cu2s", "ag2se", "ag1.9", "ag2te", "ag8gete6", "cuagse", "cu2", "cu55")):
        return "Superionic Cu/Ag chalcogenides"
    if any(k in c for k in ("bi2te3", "sb2te3", "bite", "bisb", "snse", "pbte", "gete", "tags", "agsn")):
        return "Layered / narrow-gap chalcogenides"
    if any(k in c for k in ("co2o", "co4o", "ruo3", "sro", "wo2", "zno", "tio", "mnox", "oxide")):
        return "Correlated / transition-metal oxides"
    return "Other intermetallics / skutterudites / misc"


def main() -> None:
    if len(sys.argv) < 2:
        print("Usage: python3 verify_starrydata_audit.py /path/to/20220801.zip", file=sys.stderr)
        sys.exit(1)
    zip_path = pathlib.Path(sys.argv[1])
    t0 = time.time()

    h = hashlib.sha256()
    with open(zip_path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    zip_sha = h.hexdigest()

    s_step, L_step, s_ramp, L_ramp = build_exact_tables()

    tiers = ["all_valid", "zt_le_4", "cons_20pct", "cons_10pct", "cons_5pct"]
    stats = {
        tr: {
            "rec": 0, "samples": set(), "pubs": set(),
            "ramp": {m: [0, set(), set()] for m in (0, 10, 20, 30)},
            "step": {m: [0, set(), set()] for m in (0, 10, 20, 30)},
        }
        for tr in tiers
    }

    n_total = 0
    kim_false_pos_cons = 0
    kim_false_neg_cons = 0
    cons_step20_pubs: dict[str, tuple] = {}
    stealth_pubs: dict[str, tuple] = {}
    bins_max_zt: dict[int, float] = {}

    with zipfile.ZipFile(zip_path) as zf:
        with zf.open("20220801/20220801_interpolated_data.csv") as f:
            reader = csv.DictReader(io.TextIOWrapper(f, encoding="utf-8", errors="replace"))
            for row in reader:
                n_total += 1
                try:
                    T = float(row.get("Temperature", "") or "nan")
                    S = float(row.get("Seebeck coefficient", "") or "nan")
                    sig_str = row.get("Electrical conductivity", "")
                    res_str = row.get("Electrical resistivity", "")
                    sig = float(sig_str) if sig_str else ((1.0 / float(res_str)) if (res_str and float(res_str) > 0) else float("nan"))
                    kap = float(row.get("Thermal conductivity", "") or "nan")
                except ValueError:
                    continue
                if not (math.isfinite(T) and math.isfinite(S) and math.isfinite(sig) and math.isfinite(kap)):
                    continue
                if T <= 10.0 or sig <= 0.0 or kap <= 0.0:
                    continue

                sid = row.get("sid", "")
                sampleid = row.get("sampleid", "")
                samp_key = (sid, sampleid)
                doi = (row.get("DOI", "") or "").strip().lower() or f"sid:{sid}"
                comp = row.get("composition", "")

                L_eff = kap / (sig * T)
                s_abs = abs(S) / KB_E
                Lr = interp_L(s_abs, s_ramp, L_ramp, 2.0 * KB_E2)
                Ls = interp_L(s_abs, s_step, L_step, 1.0 * KB_E2)
                L_kim = (1.5 + math.exp(-abs(S) * 1e6 / 116.0)) * 1e-8
                dL_r = (Lr - L_eff) / Lr * 100.0
                dL_s = (Ls - L_eff) / Ls * 100.0
                zT_calc = (S * S * sig * T) / kap

                zt_str = row.get("ZT", "")
                zT_rep = float("nan")
                if zt_str:
                    try:
                        zT_rep = float(zt_str)
                    except ValueError:
                        pass

                active = ["all_valid"]
                if zT_calc <= 4.0:
                    active.append("zt_le_4")
                if math.isfinite(zT_rep) and 0.0 < zT_rep <= 4.0:
                    rel_zt = abs(zT_calc - zT_rep) / max(zT_rep, 0.05)
                    if rel_zt <= 0.20:
                        active.append("cons_20pct")
                    if rel_zt <= 0.10:
                        active.append("cons_10pct")
                    if rel_zt <= 0.05:
                        active.append("cons_5pct")

                for tr in active:
                    st = stats[tr]
                    st["rec"] += 1
                    st["samples"].add(samp_key)
                    st["pubs"].add(doi)
                    for m in (0, 10, 20, 30):
                        if dL_r > m:
                            st["ramp"][m][0] += 1
                            st["ramp"][m][1].add(samp_key)
                            st["ramp"][m][2].add(doi)
                        if dL_s > m:
                            st["step"][m][0] += 1
                            st["step"][m][1].add(samp_key)
                            st["step"][m][2].add(doi)

                if "cons_10pct" in active:
                    if L_eff >= Lr and L_eff < L_kim:
                        kim_false_pos_cons += 1
                    if L_eff < Lr and L_eff >= L_kim:
                        kim_false_neg_cons += 1
                    S_uV = abs(S) * 1e6
                    if S_uV <= 500.0:
                        b = int(S_uV // 25) * 25
                        bins_max_zt[b] = max(bins_max_zt.get(b, 0.0), zT_rep)
                    if dL_s > 20.0:
                        if doi not in cons_step20_pubs or dL_s > cons_step20_pubs[doi][0]:
                            cons_step20_pubs[doi] = (dL_s, sid, comp, T, S * 1e6, L_eff * 1e8, Ls * 1e8, zT_rep)
                elif dL_s > 20.0 and zT_calc <= 3.0:
                    if doi not in stealth_pubs or dL_s > stealth_pubs[doi][0]:
                        stealth_pubs[doi] = (dL_s, sid, comp, T, S * 1e6, sig, kap, zT_calc, zT_rep)

    print("=" * 92)
    print("STARRYDATA2 (20220801) MULTI-LEVEL, FILTER-SENSITIVITY & UNCERTAINTY-AWARE AUDIT")
    print("=" * 92)
    print(f"Dataset archive: {zip_path.name}")
    print(f"SHA-256:         {zip_sha}")
    print(f"Total interpolated rows: {n_total:,}")

    for tr in tiers:
        st = stats[tr]
        nr, ns, nd = st["rec"], len(st["samples"]), len(st["pubs"])
        print(f"\nFilter: {tr:10s} | Records={nr:7,} | Unique Samples={ns:6,} | Unique Publications(DOI)={nd:4,}")
        for kind in ("ramp", "step"):
            for m in (0, 10, 20, 30):
                r, s, d = st[kind][m][0], len(st[kind][m][1]), len(st[kind][m][2])
                print(
                    f"  {kind.upper()} dL>{m:2d}%: rec={r:4,} ({100*r/nr:5.2f}%) | "
                    f"samples={s:4,} ({100*s/ns:5.2f}%) | pubs={d:3,} ({100*d/nd:5.2f}%)"
                )

    print(f"\nKim et al. (2015) vs exact L_ramp(|S|) on cons_10pct (98,141 records):")
    print(f"  False negative-kappa_L (L_ramp <= L_eff < L_Kim): {kim_false_pos_cons}")
    print(f"  Missed convex violations (L_Kim <= L_eff < L_ramp): {kim_false_neg_cons}")

    # Material-family breakdown of the 14 cons_10pct publications with dL_step > 20%
    cls_counts: dict[str, int] = {}
    for _, v in cons_step20_pubs.items():
        c = classify_material(v[2])
        cls_counts[c] = cls_counts.get(c, 0) + 1
    print(f"\nSelf-Consistent (cons_10pct) Publications Flagged at dL_step > 20% (N = {len(cons_step20_pubs)} DOIs):")
    for cls, cnt in sorted(cls_counts.items(), key=lambda x: -x[1]):
        print(f"  {cls:45s}: {cnt:2d} ({100*cnt/len(cons_step20_pubs):5.1f}%)")
    for doi, (dL, sid, comp, T, SuV, Leff, Ls, zTr) in sorted(cons_step20_pubs.items(), key=lambda kv: -kv[1][0]):
        print(f"  SID={sid:6s} | dL={dL:5.1f}% | Leff={Leff:.2f} vs Ls={Ls:.2f} | S={SuV:6.1f} uV/K | T={T:4.0f}K | ZT={zTr:.2f} | {comp[:24]:24s} | {doi}")

    print(f"\nTop 10 Unfiltered 'Stealth' Publications (zT_calc <= 3, dL_step > 20%, outside cons_10pct; total={len(stealth_pubs)} DOIs):")
    for doi, (dL, sid, comp, T, SuV, sig, kap, zTc, zTr) in sorted(stealth_pubs.items(), key=lambda kv: -kv[1][0])[:10]:
        ztr_s = f"{zTr:.4f}" if math.isfinite(zTr) else "N/A"
        print(f"  SID={sid:6s} | dL={dL:5.1f}% | sig={sig:8.1e} kap={kap:6.3f} | zTc={zTc:.2f} zTr={ztr_s:>7s} | {comp[:22]:22s} | {doi}")

    print(f"\nAUDIT COMPLETED (elapsed {time.time() - t0:.2f}s).")


if __name__ == "__main__":
    main()
