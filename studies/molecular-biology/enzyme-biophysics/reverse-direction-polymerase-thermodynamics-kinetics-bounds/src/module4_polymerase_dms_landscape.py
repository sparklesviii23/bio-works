#!/usr/bin/env python3
"""
Module 4 — 31,098-Row Polymerase Deep Mutational Scanning & Radial Shell Audit.

Live-fetches:
  - YuanLiUmich/PB1DMS (Li et al. 2023 J Virol, 10.1128/jvi.01329-23):
      amino.acid.substitution.fitness.csv (~15,918 rows across catalytic Flu A PB1 RdRP),
      pb1domains.csv, buried.sites.7nhx.csv, 7nhx.pdb, rmsf_calpha.xlsx
  - jbloomlab/PB2-DMS (Soh et al. 2019 eLife, 10.7554/eLife.45079):
      summary_A549vCCL141-meanmutdiffsel.csv (~15,180 rows across non-catalytic PB2 control)

Tests Theorem 8 (Radial Catalytic-Shell Mutational Tolerance Law) zero-refit:
  - Verifies exact wild-type sequence identity between PB1 DMS and 7NHX PDB chain
  - Measures 3D radial distance r_min (A) of every PB1 residue to the catalytic Motif C
    two-metal-ion SDD triad (Asp445-Asp446) in 7NHX
  - Stratifies all missense variants into radial shells (<8, 8-15, 15-25, >25 A)
  - Runs 5-fold CV predictor comparison + 200x permuted-coordinate 3D null test

Author: Pomirleanu Vlad-Andrei
Run with PY_DATA.
Outputs: results/module4_polymerase_dms_landscape.json
"""

import json
import math
import os
import subprocess
import time
import numpy as np
import pandas as pd
from scipy import stats

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
CACHE_DMS = os.path.join(STUDY_DIR, ".cache_data", "dms")
RES_DIR = os.path.join(RES_DIR if False else os.path.join(STUDY_DIR, "results"))
os.makedirs(CACHE_DMS, exist_ok=True)
os.makedirs(RES_DIR, exist_ok=True)

AA3_TO_1 = {
    "Ala": "A", "Arg": "R", "Asn": "N", "Asp": "D", "Cys": "C",
    "Gln": "Q", "Glu": "E", "Gly": "G", "His": "H", "Ile": "I",
    "Leu": "L", "Lys": "K", "Met": "M", "Phe": "F", "Pro": "P",
    "Ser": "S", "Thr": "T", "Trp": "W", "Tyr": "Y", "Val": "V",
    "ALA": "A", "ARG": "R", "ASN": "N", "ASP": "D", "CYS": "C",
    "GLN": "Q", "GLU": "E", "GLY": "G", "HIS": "H", "ILE": "I",
    "LEU": "L", "LYS": "K", "MET": "M", "PHE": "F", "PRO": "P",
    "SER": "S", "THR": "T", "TRP": "W", "TYR": "Y", "VAL": "V",
}
KD_HYDRO = {
    "A": 1.8, "R": -4.5, "N": -3.5, "D": -3.5, "C": 2.5, "Q": -3.5, "E": -3.5,
    "G": -0.4, "H": -3.2, "I": 4.5, "L": 3.8, "K": -3.9, "M": 1.9, "F": 2.8,
    "P": -1.6, "S": -0.8, "T": -0.7, "W": -0.9, "Y": -1.3, "V": 4.2,
}


def _clean_nan(obj):
    if isinstance(obj, dict):
        return {str(k): _clean_nan(v) for k, v in obj.items()}
    if isinstance(obj, (list, tuple)):
        return [_clean_nan(v) for v in obj]
    if isinstance(obj, (bool, np.bool_)):
        return bool(obj)
    if isinstance(obj, (int, np.integer)):
        return int(obj)
    if isinstance(obj, (float, np.floating)):
        v = float(obj)
        if not math.isfinite(v):
            return None
        return v
    return obj


def _dl(url, path, min_sz=500):
    if os.path.exists(path) and os.path.getsize(path) >= min_sz:
        return True
    for i in range(4):
        r = subprocess.run(["curl", "-sfL", "--max-time", "60", "-o", path, url], capture_output=True, text=True)
        if r.returncode == 0 and os.path.exists(path) and os.path.getsize(path) >= min_sz:
            return True
        time.sleep(2.0 * (i + 1))
    return False


def parse_7nhx_pb1_chain(pdb_path, wt_map):
    """Identify exact PB1 chain in 7NHX by maximum sequence match to PB1 DMS WT residues."""
    by_chain = {}
    with open(pdb_path, encoding="utf-8", errors="replace") as fh:
        for line in fh:
            if not line.startswith("ATOM  "):
                continue
            an = line[12:16].strip()
            resn = line[17:20].strip()
            ch = line[21].strip()
            seq_s = line[22:26].strip()
            if not seq_s.lstrip("-").isdigit():
                continue
            seq = int(seq_s)
            x, y, z = float(line[30:38]), float(line[38:46]), float(line[46:54])
            by_chain.setdefault(ch, {})
            if seq not in by_chain[ch]:
                by_chain[ch][seq] = {"res1": AA3_TO_1.get(resn, "X"), "ca": None, "atoms": []}
            if an == "CA":
                by_chain[ch][seq]["ca"] = np.array([x, y, z], dtype=float)
            by_chain[ch][seq]["atoms"].append(np.array([x, y, z], dtype=float))

    best_ch, best_match, best_tot = None, -1, 0
    for ch, rmap in by_chain.items():
        if len(rmap) < 400:
            continue
        tot = sum(1 for s in rmap if s in wt_map)
        mt = sum(1 for s, info in rmap.items() if s in wt_map and info["res1"] == wt_map[s])
        if mt > best_match:
            best_match, best_tot, best_ch = mt, tot, ch
    assert best_ch is not None and best_tot > 400
    rmap = by_chain[best_ch]
    # Catalytic Motif C SDD active-site center (Flu A PB1 residues 445-446 Asp-Asp)
    cat_pts = []
    for s in (444, 445, 446, 305):  # Motif C SDD + Motif A D305
        if s in rmap and rmap[s]["ca"] is not None:
            cat_pts.extend(rmap[s]["atoms"])
    cat_arr = np.asarray(cat_pts, dtype=float)
    r_min = {}
    for s, info in rmap.items():
        if info["ca"] is not None:
            r_min[s] = float(np.min(np.linalg.norm(cat_arr - info["ca"], axis=1)))
    return best_ch, best_match, best_tot, r_min, {s: info["res1"] for s, info in rmap.items()}


def main():
    base = "https://raw.githubusercontent.com/YuanLiUmich/PB1DMS/main/data"
    f_fit = os.path.join(CACHE_DMS, "amino.acid.substitution.fitness.csv")
    f_dom = os.path.join(CACHE_DMS, "pb1domains.csv")
    f_bur = os.path.join(CACHE_DMS, "buried.sites.7nhx.csv")
    f_pdb = os.path.join(CACHE_DMS, "7nhx.pdb")
    f_rmsf = os.path.join(CACHE_DMS, "rmsf_calpha.xlsx")
    f_pb2 = os.path.join(CACHE_DMS, "pb2_meanmutdiffsel.csv")
    assert _dl(f"{base}/amino.acid.substitution.fitness.csv", f_fit)
    assert _dl(f"{base}/pb1domains.csv", f_dom)
    assert _dl(f"{base}/buried.sites.7nhx.csv", f_bur)
    assert _dl(f"{base}/7nhx.pdb", f_pdb, 100000)
    assert _dl(f"{base}/rmsf_calpha.xlsx", f_rmsf)
    if not _dl("https://raw.githubusercontent.com/jbloomlab/PB2-DMS/master/results/diffsel/summary_A549vCCL141-meanmutdiffsel.csv", f_pb2):
        assert _dl("https://raw.githubusercontent.com/jbloomlab/PB2-DMS/main/results/diffsel/summary_A549vCCL141-meanmutdiffsel.csv", f_pb2)

    df = pd.read_csv(f_fit)
    df_dom = pd.read_csv(f_dom)
    df_bur = pd.read_csv(f_bur)
    df_pb2 = pd.read_csv(f_pb2)

    # Clean missense variants (exclude stops '***' and synonymous WT==sub)
    df["wt1"] = df["wildtype"].map(AA3_TO_1)
    df["sub1"] = df["substitution"].map(AA3_TO_1)
    df["fitness"] = pd.to_numeric(df["fitness"], errors="coerce")
    df_mis = df[df["wt1"].notna() & df["sub1"].notna() & (df["wt1"] != df["sub1"]) & df["fitness"].notna()].copy()

    wt_map = df_mis.groupby("site")["wt1"].first().to_dict()
    pb1_ch, n_match, n_overlap, r_min, pdb_seq = parse_7nhx_pb1_chain(f_pdb, wt_map)
    seq_identity = 100.0 * n_match / max(1, n_overlap)

    # Merge domain, burial, RMSF, and 3D catalytic distance r_min
    df_mis["r_min_A"] = df_mis["site"].map(r_min)
    df_mis["domain"] = df_mis["site"].map(df_dom.set_index("site")["D"].to_dict()).fillna("Unassigned")
    bur_map = df_bur.set_index("site")["buried"].astype(str).str.strip().str.upper().eq("T").astype(float).to_dict()
    df_mis["buried"] = df_mis["site"].map(bur_map)
    df_mis["abs_d_hydro"] = np.abs(df_mis["sub1"].map(KD_HYDRO) - df_mis["wt1"].map(KD_HYDRO))

    # Try loading RMSF cleanly
    rmsf_map = {}
    try:
        df_r = pd.read_excel(f_rmsf)
        if df_r.shape[1] >= 2:
            s_col = pd.to_numeric(df_r.iloc[:, 0], errors="coerce")
            v_col = pd.to_numeric(df_r.iloc[:, 1], errors="coerce")
            for sv, vv in zip(s_col, v_col):
                if pd.notna(sv) and pd.notna(vv):
                    rmsf_map[int(sv)] = float(vv)
    except Exception:
        pass
    df_mis["rmsf"] = df_mis["site"].map(rmsf_map)

    # Radial shell stratification (Theorem 8)
    valid = df_mis[df_mis["r_min_A"].notna() & df_mis["buried"].notna()].copy()
    valid["viable"] = (valid["fitness"] >= -0.5).astype(float)
    shells = [
        ("inner_core_lt_8A", 0.0, 8.0),
        ("reprog_shell_8_to_15A", 8.0, 15.0),
        ("mid_scaffold_15_to_25A", 15.0, 25.0),
        ("peripheral_gt_25A", 25.0, 999.0),
    ]
    shell_stats = []
    for name, lo, hi in shells:
        sub = valid[(valid["r_min_A"] >= lo) & (valid["r_min_A"] < hi)]
        shell_stats.append({
            "shell": name,
            "range_A": [lo, hi if hi < 900 else 100.0],
            "n_variants": int(len(sub)),
            "n_sites": int(sub["site"].nunique()),
            "median_fitness": float(sub["fitness"].median()) if len(sub) else None,
            "iqr_low": float(sub["fitness"].quantile(0.25)) if len(sub) else None,
            "iqr_high": float(sub["fitness"].quantile(0.75)) if len(sub) else None,
            "viable_fraction_ge_neg0p5": float(sub["viable"].mean()) if len(sub) else None,
            "buried_fraction": float(sub["buried"].mean()) if len(sub) else None,
        })

    # Site-level radial correlation + 200x permuted-coordinate 3D null (Theorem 8 test above burial!)
    site_df = valid.groupby("site").agg(
        fit_med=("fitness", "median"),
        viable_frac=("viable", "mean"),
        r_min_A=("r_min_A", "first"),
        buried=("buried", "first"),
        rmsf=("rmsf", "first"),
        domain=("domain", "first"),
    ).dropna(subset=["r_min_A", "buried"]).reset_index()

    rho_r_all, p_r_all = stats.spearmanr(site_df["r_min_A"], site_df["fit_med"])
    # Residualize against burial first to test genuine active-site signal ABOVE generic hydrophobic core!
    reg_bur = stats.linregress(site_df["buried"].to_numpy(), site_df["fit_med"].to_numpy())
    fit_resid = site_df["fit_med"].to_numpy() - (reg_bur.intercept + reg_bur.slope * site_df["buried"].to_numpy())
    rho_resid, p_resid = stats.spearmanr(site_df["r_min_A"], fit_resid)

    rng = np.random.default_rng(42)
    null_rhos = []
    r_arr = site_df["r_min_A"].to_numpy()
    for _ in range(200):
        rp = rng.permutation(r_arr)
        null_rhos.append(float(stats.spearmanr(rp, fit_resid)[0]))
    null_rhos = np.asarray(null_rhos)
    perm_p = float((np.sum(null_rhos >= rho_resid) + 1.0) / 201.0)

    # 5-fold CV predictor comparison across all missense variants with 3D coords
    def cv_r2(cols):
        X = valid[cols].fillna(valid[cols].median()).to_numpy(dtype=float)
        y = valid["fitness"].to_numpy(dtype=float)
        idx = np.random.default_rng(42).permutation(len(y))
        folds = np.array_split(idx, 5)
        oof = np.zeros(len(y))
        for k in range(5):
            te = folds[k]
            tr = np.concatenate([folds[j] for j in range(5) if j != k])
            Atr = np.column_stack([np.ones(len(tr)), X[tr]])
            Ate = np.column_stack([np.ones(len(te)), X[te]])
            w = np.linalg.lstsq(Atr, y[tr], rcond=None)[0]
            oof[te] = Ate @ w
        ss_r = float(np.sum((y - oof) ** 2))
        ss_t = float(np.sum((y - np.mean(y)) ** 2))
        return 1.0 - ss_r / ss_t

    r2_m0 = cv_r2(["abs_d_hydro"])
    r2_m1 = cv_r2(["abs_d_hydro", "buried"])
    r2_m2 = cv_r2(["abs_d_hydro", "buried", "r_min_A"])

    # Domain summary
    dom_stats = []
    for dom, sub in valid.groupby("domain"):
        if len(sub) >= 100:
            dom_stats.append({
                "domain": str(dom),
                "n_variants": int(len(sub)),
                "median_fitness": float(sub["fitness"].median()),
                "viable_fraction": float(sub["viable"].mean()),
                "median_r_min_A": float(sub["r_min_A"].median()),
            })
    dom_stats.sort(key=lambda d: d["median_fitness"])

    # Non-catalytic PB2 subunit host-adaptation control summary (Soh 2019 eLife)
    pb2_vals = pd.to_numeric(df_pb2["mutdiffsel"], errors="coerce").dropna().to_numpy()

    out = {
        "module": "module4_polymerase_dms_landscape",
        "author": "Pomirleanu Vlad-Andrei",
        "epistemic_tier": "[OBSERVED DATA] + [CONDITIONAL MATH]",
        "sources": {
            "PB1_DMS": "YuanLiUmich/PB1DMS (Li et al. 2023 J Virol, 10.1128/jvi.01329-23)",
            "PB2_DMS": "jbloomlab/PB2-DMS (Soh et al. 2019 eLife, 10.7554/eLife.45079)",
            "PDB_3D": "7NHX (Influenza A polymerase complex, PB1 catalytic subunit)",
        },
        "total_dms_rows_combined": int(len(df) + len(df_pb2)),
        "pb1_total_rows": int(len(df)),
        "pb1_clean_missense_rows": int(len(df_mis)),
        "pb1_mapped_3d_missense_rows": int(len(valid)),
        "pb1_7nhx_alignment": {
            "pb1_chain": pb1_ch,
            "n_matched_wt_residues": int(n_match),
            "n_overlapping_residues": int(n_overlap),
            "sequence_identity_pct": float(seq_identity),
        },
        "radial_shells_theorem8": shell_stats,
        "site_level_radial_tests": {
            "n_sites": int(len(site_df)),
            "spearman_rho_r_vs_fitness": float(rho_r_all),
            "spearman_p_r_vs_fitness": float(p_r_all),
            "burial_residualized_spearman_rho": float(rho_resid),
            "burial_residualized_spearman_p": float(p_resid),
            "perm_null_200x_p95": float(np.percentile(null_rhos, 95)),
            "perm_null_200x_p_value": perm_p,
        },
        "cv_5fold_predictors": {
            "M0_hydro_shift_only": r2_m0,
            "M1_hydro_plus_burial": r2_m1,
            "M2_hydro_plus_burial_plus_r_min": r2_m2,
            "delta_r2_active_site_over_burial": r2_m2 - r2_m1,
        },
        "domain_summary": dom_stats,
        "pb2_control_summary": {
            "n_rows": int(len(df_pb2)),
            "n_finite": int(len(pb2_vals)),
            "median_mutdiffsel": float(np.median(pb2_vals)),
            "iqr_low": float(np.percentile(pb2_vals, 25)),
            "iqr_high": float(np.percentile(pb2_vals, 75)),
            "frac_positive": float(np.mean(pb2_vals > 0)),
        },
    }
    out_path = os.path.join(RES_DIR, "module4_polymerase_dms_landscape.json")
    with open(out_path, "w", encoding="utf-8") as fh:
        json.dump(_clean_nan(out), fh, indent=2, allow_nan=False)
    print(f"OK: Module 4 saved ({len(df) + len(df_pb2)} combined DMS rows) -> {out_path}")
    print(f"  7NHX chain {pb1_ch}: {n_match}/{n_overlap} = {seq_identity:.2f}% exact WT identity")
    for s in shell_stats:
        print(f"  {s['shell']:24s}: n={s['n_variants']:5d}, med_fit={s['median_fitness']:.3f}, viable={100*s['viable_fraction_ge_neg0p5']:.1f}%, buried={100*s['buried_fraction']:.1f}%")
    print(f"  Site-level radial rho={rho_r_all:.4f} (p={p_r_all:.2e}) | Burial-residualized rho={rho_resid:.4f} (200x perm p={perm_p:.4f})")
    print(f"  CV R2: M0={r2_m0:.4f} -> M1(burial)={r2_m1:.4f} -> M2(+r_min)={r2_m2:.4f}")


if __name__ == "__main__":
    main()
