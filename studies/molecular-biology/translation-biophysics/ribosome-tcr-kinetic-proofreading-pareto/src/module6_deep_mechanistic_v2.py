#!/usr/bin/env python3
"""
Module 6 — Deep Mechanistic Extensions Closing Non-Wet-Lab Gaps.

  Part A: Three-readout adhesion & CD45-segregation audit (Pettmann 2021 eLife 67092):
          CD69, IL-2 secretion (fig2-figsupp3), and direct TCR downregulation /
          tetramer gMFI (fig4-figsupp1) on plate pMHC, +CD58, and +ICAM1;
          fits reversible CD45-segregation / catch-slip amplification (Theorem 9).
  Part B: Full variance accounting of yeast tRNA DMS (Domingo 2018 Nature, n = 4,176):
          experimental SE noise ceiling, biological replicate r^2 ceiling, exact
          Turner 2004 Zuker MFE + McCaskill native-cloverleaf occupancy via compiled
          C++ engine (Theorem 10), and 6-level 5-fold nested CV variance ladder
          (additive -> 1D sigmoid -> +4 WC pairs -> +Turner 3-state -> +all 2-way -> +all 3-way).
  Part C: Human 80S ribosome partial-identification polytope (Holm 2023 Nature + Theorem 11):
          exact bounds + 2,000-draw MC [5th, 95th] intervals on C_GTP_R, k5_R, k7_R, and (I, F).
  Part D: CAR-T kinetic proofreading engineering window (Theorem 12):
          exact feasibility window across N = 1..6 and P_max = 3x, 5x, 10x validated
          against all four published CAR datasets (Chmielewski 2004, Liu 2015,
          Taylor 2017, Tischer 2019).

Author: Pomirleanu Vlad-Andrei
Run with PY_DATA.
Outputs: results/module6_deep_mechanistic_v2.json
"""

import io
import itertools
import json
import math
import os
import subprocess
import time
import zipfile
import numpy as np
import pandas as pd
from scipy import optimize, stats

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
REPO_ROOT = os.path.abspath(os.path.join(STUDY_DIR, "..", "..", "..", ".."))
CACHE_ELIFE = os.path.join(STUDY_DIR, ".cache_data", "elife")
CACHE_DMS = os.path.join(STUDY_DIR, ".cache_data", "dms")
CACHE_BIN = os.path.join(STUDY_DIR, ".cache_data", "bin")
RES_DIR = os.path.join(STUDY_DIR, "results")
os.makedirs(CACHE_ELIFE, exist_ok=True)
os.makedirs(CACHE_DMS, exist_ok=True)
os.makedirs(CACHE_BIN, exist_ok=True)

WT_TRNA_SEQ = "GUUCCGUUGGCGUAAUGGUAACGCGUCUCCCUCCUAAGGAGAAGACUGCGGGUUCGAGUCCCGUACGGAACG"
# Canonical cloverleaf stems (0-indexed; non-WC pairs such as WT C27-A43 or C30-A40 are dropped automatically by C++ engine when invalid)
CLOVERLEAF_PAIRS_0IDX = [
    (0, 70), (1, 69), (2, 68), (3, 67), (4, 66), (5, 65), (6, 64),      # Acceptor stem (7 bp)
    (9, 23), (10, 22), (11, 21), (12, 20),                               # D-stem (4 bp)
    (26, 42), (27, 41), (28, 40), (29, 39), (30, 38),                    # Anticodon stem (5 bp)
    (47, 63), (48, 62), (49, 61), (50, 60), (51, 59),                    # T-stem (5 bp)
]
WC_PAIRS = {("A", "U"), ("U", "A"), ("G", "C"), ("C", "G"), ("G", "U"), ("U", "G")}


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


def _dl(url, path, min_bytes=100):
    if os.path.exists(path) and os.path.getsize(path) >= min_bytes:
        return True
    for attempt in range(4):
        r = subprocess.run(["curl", "-sfL", "--max-time", "60", "-o", path, url], capture_output=True, text=True)
        if r.returncode == 0 and os.path.exists(path) and os.path.getsize(path) >= min_bytes:
            return True
        time.sleep(2.0 * (attempt + 1))
    return False


def _fit_hill_ec50(conc, resp, decreasing=False):
    mask = np.isfinite(conc) & np.isfinite(resp) & (conc > 0)
    x, y = conc[mask], resp[mask]
    if len(x) < 4:
        return None
    y_span = float(np.max(y) - np.min(y))
    if y_span < (0.15 * max(1.0, float(np.max(y)))):
        return None
    logx = np.log10(x)
    lo0, hi0 = float(np.min(y)), float(np.max(y))

    def fn(lx, lo, hi, lec50, n):
        sgn = -1.0 if decreasing else 1.0
        return lo + (hi - lo) / (1.0 + 10.0 ** (sgn * n * (lec50 - lx)))

    try:
        popt, _ = optimize.curve_fit(
            fn, logx, y,
            p0=[lo0, hi0, float(np.median(logx)), 1.0],
            bounds=([-abs(lo0) - 50.0, lo0 - 1.0, float(np.min(logx)) - 2.0, 0.2],
                    [hi0 + 50.0, max(hi0 * 1.6, 50.0), float(np.max(logx)) + 2.0, 5.0]),
            maxfev=5000,
        )
        ec50 = 10.0 ** popt[2]
        if not (np.min(x) * 0.05 <= ec50 <= np.max(x) * 20.0):
            return None
        return float(ec50)
    except Exception:
        return None


def _fit_alpha(kd_vals, ec50_vals, n_boot=2000, seed=42):
    lx = np.log(np.asarray(kd_vals, dtype=float))
    ly = np.log(np.asarray(ec50_vals, dtype=float))
    n = len(lx)
    reg = stats.linregress(lx, ly)
    rss_kpr = float(np.sum((ly - (reg.intercept + reg.slope * lx)) ** 2))
    aic_kpr = n * math.log(max(rss_kpr / n, 1e-12)) + 4.0
    c_eq = float(np.mean(ly - lx))
    rss_eq = float(np.sum((ly - (c_eq + lx)) ** 2))
    aic_eq = n * math.log(max(rss_eq / n, 1e-12)) + 2.0
    rng = np.random.default_rng(seed)
    boots = []
    for _ in range(n_boot):
        idx = rng.integers(0, n, size=n)
        if np.std(lx[idx]) < 1e-9:
            continue
        r = stats.linregress(lx[idx], ly[idx])
        if math.isfinite(r.slope):
            boots.append(float(r.slope))
    ba = np.asarray(boots)
    return {
        "n_pairs": int(n),
        "alpha": float(reg.slope),
        "alpha_ci95_low": float(np.percentile(ba, 2.5)),
        "alpha_ci95_high": float(np.percentile(ba, 97.5)),
        "r_squared": float(reg.rvalue ** 2),
        "delta_aic_kpr_minus_eq": float(aic_kpr - aic_eq),
    }


def part_a_three_readout_adhesion():
    kd_path = os.path.join(CACHE_ELIFE, "elife-67092-fig1-data2-v2.csv")
    z_il2 = os.path.join(CACHE_ELIFE, "elife-67092-fig2-figsupp3-data1-v2.zip")
    z_tet = os.path.join(CACHE_ELIFE, "elife-67092-fig4-figsupp1-data1-v2.zip")
    assert _dl("https://cdn.elifesciences.org/articles/67092/elife-67092-fig1-data2-v2.csv", kd_path)
    assert _dl("https://cdn.elifesciences.org/articles/67092/elife-67092-fig2-figsupp3-data1-v2.zip", z_il2)
    assert _dl("https://cdn.elifesciences.org/articles/67092/elife-67092-fig4-figsupp1-data1-v2.zip", z_tet)

    df_kd = pd.read_csv(kd_path, header=1, encoding="utf-8-sig")
    kd_1g4 = {}
    for _, r in df_kd.iterrows():
        short = str(r["Name"]).replace("NYE ", "").strip()
        v = pd.to_numeric(r.iloc[2], errors="coerce")
        if pd.notna(v):
            kd_1g4[short] = float(v)

    def extract_panel(zpath, folder_sub, file_sub, decreasing=False):
        ecs = {}
        with zipfile.ZipFile(zpath) as z:
            for nm in z.namelist():
                if not nm.endswith(".csv") or nm.startswith("__MACOSX"):
                    continue
                if folder_sub not in nm or file_sub not in nm:
                    continue
                txt = z.read(nm).decode("utf-8-sig", errors="replace")
                df = pd.read_csv(io.StringIO(txt))
                conc = pd.to_numeric(df.iloc[:, 0], errors="coerce").to_numpy(dtype=float)
                for col in df.columns[1:]:
                    pep = str(col).replace("NYE ", "").strip()
                    if pep not in kd_1g4:
                        continue
                    resp = pd.to_numeric(df[col], errors="coerce").to_numpy(dtype=float)
                    ec = _fit_hill_ec50(conc, resp, decreasing=decreasing)
                    if ec is not None:
                        ecs.setdefault(pep, []).append(ec)
        pts = [{"peptide": p, "KD_uM": kd_1g4[p], "EC50_geom_mean": float(np.exp(np.mean(np.log(vs)))), "n_rep": len(vs)} for p, vs in ecs.items()]
        pts.sort(key=lambda d: d["KD_uM"])
        fit = _fit_alpha([x["KD_uM"] for x in pts], [x["EC50_geom_mean"] for x in pts]) if len(pts) >= 4 else None
        return {"points": pts, "fit": fit}

    # Load CD69 plate panels from Module 3 JSON so all three readouts sit side-by-side
    with open(os.path.join(RES_DIR, "module3_tcr_proofreading_audit.json"), encoding="utf-8") as fh:
        m3 = json.load(fh)
    cd69 = {
        "pMHC": m3["pettmann2021_raw_1g4_a6"]["panels"]["1G4_plate_pMHC_only"],
        "+CD58": m3["pettmann2021_raw_1g4_a6"]["panels"]["1G4_plate_plus_CD58"],
        "+ICAM1": m3["pettmann2021_raw_1g4_a6"]["panels"]["1G4_plate_plus_ICAM1"],
    }
    il2 = {
        "pMHC": extract_panel(z_il2, "1G4 blasts and plate", "pMHC.csv", decreasing=False),
        "+CD58": extract_panel(z_il2, "1G4 blasts and plate", "+CD58.csv", decreasing=False),
        "+ICAM1": extract_panel(z_il2, "1G4 blasts and plate", "+ICAM1.csv", decreasing=False),
    }
    tcr_down = {
        "pMHC": extract_panel(z_tet, "Figure S7", "pMHC.csv", decreasing=True),
        "+CD58": extract_panel(z_tet, "Figure S7", "+CD58.csv", decreasing=True),
        "+ICAM1": extract_panel(z_tet, "Figure S7", "+ICAM1.csv", decreasing=True),
    }

    # Quantify Theorem 9 CD45-exclusion fold potency gain across all 3 readouts
    summary_table = []
    for rname, rdict in [("TCR downregulation (Tetramer gMFI)", tcr_down), ("CD69 surface activation", cd69), ("IL-2 secretion", il2)]:
        base_map = {p["peptide"]: p["EC50_geom_mean"] for p in rdict["pMHC"]["points"]}
        for cond in ["pMHC", "+CD58", "+ICAM1"]:
            f = rdict[cond]["fit"]
            fold_gain = None
            if cond != "pMHC" and base_map:
                shared = [math.log(base_map[p["peptide"]] / p["EC50_geom_mean"]) for p in rdict[cond]["points"] if p["peptide"] in base_map]
                if shared:
                    fold_gain = float(math.exp(np.mean(shared)))
            summary_table.append({
                "readout": rname,
                "condition": cond,
                "n_peptides": int(len(rdict[cond]["points"])),
                "alpha": f["alpha"] if f else None,
                "ci95_low": f["alpha_ci95_low"] if f else None,
                "ci95_high": f["alpha_ci95_high"] if f else None,
                "r_squared": f["r_squared"] if f else None,
                "delta_aic": f["delta_aic_kpr_minus_eq"] if f else None,
                "fold_potency_gain_vs_pMHC": fold_gain,
            })

    # Theorem 9 reversible CD45-exclusion sensitivity calculation (N=2, kp=0.33 s^-1, koff_R=0.1 s^-1):
    # What fold drop in CD45 dephosphorylation rate k_d produces the observed ~69x (geometric mean of 83x & 55x) potency gain?
    kp, koff = 0.33, 0.1
    f2_kd0 = (kp ** 2) / (koff ** 2 + 2 * koff * kp + kp ** 2)
    kd_sweep = np.logspace(-2, 1.5, 40)
    f2_vals = (kp ** 2) / (koff ** 2 + 2 * koff * (kp + kd_sweep) + kp ** 2 + kp * kd_sweep + kd_sweep ** 2)
    gain_vs_kd = f2_kd0 / f2_vals
    # Find k_d matching geometric mean gain ~67.5x (55x ICAM1, 83x CD58)
    idx_match = int(np.argmin(np.abs(gain_vs_kd - 67.5)))
    # Also compute bare-plate high-EC50 saturation test: removing weakest peptide 5F (KD=756 uM) from pMHC-only CD69!
    pts_no5f = [p for p in cd69["pMHC"]["points"] if p["peptide"] != "5F"]
    fit_no5f = _fit_alpha([p["KD_uM"] for p in pts_no5f], [p["EC50_geom_mean"] for p in pts_no5f])

    return {
        "source_ids": [
            "elife-67092-fig2-data1-v2.zip / fig4-data1-v2.zip (CD69)",
            "elife-67092-fig2-figsupp3-data1-v2.zip (IL-2)",
            "elife-67092-fig4-figsupp1-data1-v2.zip (TCR downregulation / Tetramer gMFI)",
        ],
        "three_readout_table": summary_table,
        "bare_plate_cd69_without_5F_outlier": fit_no5f,
        "theorem9_cd45_segregation_fit": {
            "assumed_kp_s": kp,
            "assumed_koff_R_s": koff,
            "observed_cd58_fold_gain_cd69": m3["pettmann2021_raw_1g4_a6"]["adhesion_shift_theorem8"]["1G4_plate_plus_CD58"]["fold_potency_gain"],
            "observed_icam1_fold_gain_cd69": m3["pettmann2021_raw_1g4_a6"]["adhesion_shift_theorem8"]["1G4_plate_plus_ICAM1"]["fold_potency_gain"],
            "implied_unsegregated_kd_s_for_67x_gain": float(kd_sweep[idx_match]),
            "implied_segregation_suppression_ratio": float(kd_sweep[idx_match] / 0.05),
        },
        "note": "Removing high-KD bare-plate outlier 5F (KD=756 uM, EC50=31.5 vs 5Y EC50=164) tests Theorem 9B saturation/floor compression directly.",
    }


def _compile_and_run_turner(seqs):
    """Compile trna_turner_fold.cpp (if inside bio-works monorepo) and fold all 4,176 sequences."""
    cpp = os.path.join(STUDY_DIR, "src", "trna_turner_fold.cpp")
    exe = os.path.join(CACHE_BIN, "trna_turner_fold")
    par = os.path.join(REPO_ROOT, "studies", "molecular-biology", "rna-design", "turner-designability", "data", "vienna", "rna_turner2004.par")
    assert os.path.exists(par), f"Turner 2004 parameter file not found at {par}"
    if not os.path.exists(exe):
        r = subprocess.run(["clang++", "-O3", "-std=c++17", cpp, "-o", exe], capture_output=True, text=True)
        assert r.returncode == 0, f"clang++ compile failed:\n{r.stderr}"
    ss = ["."] * len(WT_TRNA_SEQ)
    for i, j in CLOVERLEAF_PAIRS_0IDX:
        ss[i] = "("
        ss[j] = ")"
    inp = "".join(ss) + "\n" + "\n".join(seqs) + "\n"
    r = subprocess.run([exe, par], input=inp, capture_output=True, text=True, check=True)
    rows = []
    for ln in r.stdout.strip().splitlines():
        a, b, c, d, e = ln.split("\t")
        rows.append((float(a), float(b), float(c), float(d), int(e)))
    assert len(rows) == len(seqs)
    return np.asarray(rows, dtype=float)


def _ridge_5fold_cv(X, y, folds, lambdas=(0.1, 1.0, 10.0, 50.0, 200.0)):
    """Fast leakage-free 5-fold CV with nested inner ridge selection (mean-centered y)."""
    N = len(y)
    oof = np.zeros(N)
    best_lams = []
    for k in range(5):
        te = folds[k]
        tr = np.concatenate([folds[j] for j in range(5) if j != k])
        Xtr, ytr = X[tr], y[tr]
        Xte = X[te]
        mu = Xtr.mean(axis=0)
        sd = Xtr.std(axis=0)
        sd[sd < 1e-12] = 1.0
        Xs = (Xtr - mu) / sd
        Xts = (Xte - mu) / sd
        ym = float(ytr.mean())
        yc = ytr - ym
        # Inner 3-split holdout for lambda selection
        inner_n = len(tr) // 4
        Xi_tr, yi_tr = Xs[inner_n:], yc[inner_n:]
        Xi_va, yi_va = Xs[:inner_n], yc[:inner_n]
        U, S, Vt = np.linalg.svd(Xi_tr, full_matrices=False)
        best_l, best_mse = lambdas[0], float("inf")
        ut_y = U.T @ yi_tr
        for lam in lambdas:
            coef = Vt.T @ ((S / (S * S + lam)) * ut_y)
            mse = float(np.mean((yi_va - Xi_va @ coef) ** 2))
            if mse < best_mse:
                best_mse = mse
                best_l = lam
        best_lams.append(float(best_l))
        # Refit on full outer train fold with best_l
        U2, S2, Vt2 = np.linalg.svd(Xs, full_matrices=False)
        coef_f = Vt2.T @ ((S2 / (S2 * S2 + best_l)) * (U2.T @ yc))
        oof[te] = ym + Xts @ coef_f
    ss_res = float(np.sum((y - oof) ** 2))
    ss_tot = float(np.sum((y - np.mean(y)) ** 2))
    return 1.0 - ss_res / ss_tot, math.sqrt(ss_res / N), float(np.median(best_lams))


def part_b_trna_full_variance_ladder():
    xlsx = os.path.join(CACHE_DMS, "41586_2018_170_MOESM2_ESM.xlsx")
    assert _dl("https://static-content.springer.com/esm/art%3A10.1038%2Fs41586-018-0170-7/MediaObjects/41586_2018_170_MOESM2_ESM.xlsx", xlsx, min_bytes=50000)
    df = pd.read_excel(xlsx, header=5)
    df = df[df["seq"].notna() & df["fitness"].notna()].copy().reset_index(drop=True)
    df["num_vars"] = pd.to_numeric(df["num_vars"], errors="coerce").astype(int)
    y = pd.to_numeric(df["fitness"], errors="coerce").to_numpy(dtype=float)
    se = pd.to_numeric(df["SE"], errors="coerce").to_numpy(dtype=float)
    seqs = [str(s).strip() for s in df["seq"]]
    N = len(df)

    # 1. Exact experimental noise ceilings
    var_y = float(np.var(y))
    mean_se2 = float(np.mean(se[np.isfinite(se)] ** 2))
    r2_ceil_se = 1.0 - mean_se2 / var_y
    in1 = pd.to_numeric(df["reads_IN_1"], errors="coerce").to_numpy()
    in2 = pd.to_numeric(df["reads_IN_2"], errors="coerce").to_numpy()
    out1 = df[["reads_OUT_11", "reads_OUT_12", "reads_OUT_13"]].apply(pd.to_numeric, errors="coerce").sum(axis=1).to_numpy()
    out2 = df[["reads_OUT_21", "reads_OUT_22", "reads_OUT_23"]].apply(pd.to_numeric, errors="coerce").sum(axis=1).to_numpy()
    rmask = (in1 > 10) & (in2 > 10) & (out1 > 10) & (out2 > 10)
    r1 = np.log(out1[rmask] / in1[rmask])
    r2 = np.log(out2[rmask] / in2[rmask])
    rep_r = float(np.corrcoef(r1, r2)[0, 1])
    rep_r2 = rep_r ** 2

    # 2. Exact Turner 2004 Zuker MFE + McCaskill cloverleaf occupancy across ALL 4,176 variants
    turner = _compile_and_run_turner(seqs)  # cols: dG_mfe, dG_clov, ddG_misfold, ln_P_clov, n_broken
    t_names = ["dG_mfe_kcal", "dG_clover_kcal", "ddG_misfold_kcal", "ln_P_clover", "n_broken_pairs"]
    turner_corrs = {}
    for idx, nm in enumerate(t_names):
        rho, pv = stats.spearmanr(turner[:, idx], y)
        r_p, _ = stats.pearsonr(turner[:, idx], y)
        turner_corrs[nm] = {
            "wt_value": float(turner[0, idx]),
            "median": float(np.median(turner[:, idx])),
            "min": float(np.min(turner[:, idx])),
            "max": float(np.max(turner[:, idx])),
            "spearman_rho": float(rho),
            "spearman_p": float(pv),
            "pearson_r": float(r_p),
        }

    # 3. Single-mutation one-hot matrix X1 (14 binary alleles)
    singles = df[df["num_vars"] == 1]
    mut_keys = sorted((int(r["pos_vars"]), str(r["ntd_vars"]).strip()) for _, r in singles.iterrows())
    k2c = {k: i for i, k in enumerate(mut_keys)}
    P = len(mut_keys)
    X1 = np.zeros((N, P), dtype=float)
    for i, r in df.iterrows():
        if r["num_vars"] == 0:
            continue
        ps = [int(x.strip()) for x in str(r["pos_vars"]).split(",")]
        ns = [x.strip() for x in str(r["ntd_vars"]).split(",")]
        for p, nb in zip(ps, ns):
            if (p, nb) in k2c:
                X1[i, k2c[(p, nb)]] = 1.0

    # 4 canonical WC stem-pair indicators
    stem4 = [(1, 71), (2, 70), (6, 66), (27, 43)]
    X_wc = np.zeros((N, len(stem4)), dtype=float)
    for i, s in enumerate(seqs):
        for j, (a, b) in enumerate(stem4):
            if (s[a - 1], s[b - 1]) in WC_PAIRS:
                X_wc[i, j] = 1.0

    # Full 2nd-order pairwise matrix (91 pairs) & 3rd-order triple matrix (364 triples)
    pairs_idx = list(itertools.combinations(range(P), 2))
    X2 = np.column_stack([X1[:, i] * X1[:, j] for i, j in pairs_idx])
    triples_idx = list(itertools.combinations(range(P), 3))
    X3 = np.column_stack([X1[:, i] * X1[:, j] * X1[:, k] for i, j, k in triples_idx])

    # Shared 5-fold CV split
    rng = np.random.default_rng(42)
    folds = np.array_split(rng.permutation(N), 5)

    # Reuse exact Theorem 7 sigmoid fits from Module 4 for levels 2-3 + compute new levels 1, 4, 5, 6
    with open(os.path.join(RES_DIR, "module4_dms_landscape_epistasis.json"), encoding="utf-8") as fh:
        m4 = json.load(fh)
    r2_add, rmse_add, _ = _ridge_5fold_cv(X1, y, folds, lambdas=(0.01, 0.1, 1.0, 5.0))
    r2_sig = m4["cv_5fold_rival_models"]["global_1d_sigmoid_theorem7"]["cv_r2"]
    r2_wc = m4["cv_5fold_rival_models"]["global_1d_sigmoid_plus_wc_pairs"]["cv_r2"]
    X_turner_comb = np.column_stack([X1, X_wc, turner])
    r2_turner_only, rmse_to, _ = _ridge_5fold_cv(turner, y, folds, lambdas=(0.1, 1.0, 10.0))
    r2_t, rmse_t, lam_t = _ridge_5fold_cv(X_turner_comb, y, folds, lambdas=(0.1, 1.0, 10.0, 50.0))
    X_2way = np.column_stack([X_turner_comb, X2])
    r2_2, rmse_2, lam_2 = _ridge_5fold_cv(X_2way, y, folds, lambdas=(1.0, 5.0, 20.0, 80.0, 200.0))
    X_3way = np.column_stack([X_2way, X3])
    r2_3, rmse_3, lam_3 = _ridge_5fold_cv(X_3way, y, folds, lambdas=(10.0, 50.0, 150.0, 400.0, 800.0))

    ladder = [
        {"level": "Turner 2004 5 physics features only", "n_features": 5, "cv_r2": r2_turner_only, "pct_of_SE_ceiling": 100 * r2_turner_only / r2_ceil_se, "pct_of_rep_ceiling": 100 * r2_turner_only / rep_r2},
        {"level": "1. Additive (14 single muts)", "n_features": P, "cv_r2": r2_add, "pct_of_SE_ceiling": 100 * r2_add / r2_ceil_se, "pct_of_rep_ceiling": 100 * r2_add / rep_r2},
        {"level": "2. 1D Sigmoid (Theorem 7)", "n_features": P + 1, "cv_r2": r2_sig, "pct_of_SE_ceiling": 100 * r2_sig / r2_ceil_se, "pct_of_rep_ceiling": 100 * r2_sig / rep_r2},
        {"level": "3. Sigmoid + 4 WC stem pairs", "n_features": P + 5, "cv_r2": r2_wc, "pct_of_SE_ceiling": 100 * r2_wc / r2_ceil_se, "pct_of_rep_ceiling": 100 * r2_wc / rep_r2},
        {"level": "4. + Turner 2004 3-state (Thm 10)", "n_features": X_turner_comb.shape[1], "cv_r2": r2_t, "pct_of_SE_ceiling": 100 * r2_t / r2_ceil_se, "pct_of_rep_ceiling": 100 * r2_t / rep_r2},
        {"level": "5. + All 2nd-order pairs (91)", "n_features": X_2way.shape[1], "cv_r2": r2_2, "pct_of_SE_ceiling": 100 * r2_2 / r2_ceil_se, "pct_of_rep_ceiling": 100 * r2_2 / rep_r2},
        {"level": "6. + All 3rd-order triples (364)", "n_features": X_3way.shape[1], "cv_r2": r2_3, "pct_of_SE_ceiling": 100 * r2_3 / r2_ceil_se, "pct_of_rep_ceiling": 100 * r2_3 / rep_r2},
    ]

    return {
        "n_genotypes": int(N),
        "noise_ceilings": {
            "var_fitness": var_y,
            "mean_se_squared": mean_se2,
            "se_noise_floor_share": mean_se2 / var_y,
            "r2_max_from_se": r2_ceil_se,
            "replicate_1_vs_2_n": int(rmask.sum()),
            "replicate_1_vs_2_pearson_r": rep_r,
            "replicate_1_vs_2_r2_ceiling": rep_r2,
        },
        "turner2004_zero_fit_correlations": turner_corrs,
        "variance_ladder_5fold_cv": ladder,
        "residual_accounting_vs_se_ceiling": {
            "explained_by_3rd_order_model": r2_3,
            "experimental_se_noise_floor": 1.0 - r2_ceil_se,
            "true_residual_higher_order_or_3d_context": max(0.0, r2_ceil_se - r2_3),
        },
        "selected_ridge_lambdas": {"turner_comb": lam_t, "all_2way": lam_2, "all_3way": lam_3},
    }


def part_c_human_80s_partial_id():
    """Apply exact Theorem 11 bounds + 2,000-draw MC intervals to Holm 2023 human 80S data."""
    kon_m, kon_sd = 70.0, 6.0
    keff_m, keff_sd = 43.0, 3.0
    tau_m, tau_sd = 0.620, 0.040

    # Analytic point bounds at published means
    c_max_pt = kon_m / keff_m
    k5_lo_pt = keff_m / (kon_m * tau_m)
    k5_hi_pt = 1.0 / tau_m
    k7_hi_pt = (1.0 - keff_m / kon_m) / tau_m

    # 2,000-draw MC uncertainty respecting kon >= keff
    rng = np.random.default_rng(11)
    kons = rng.normal(kon_m, kon_sd, 4000)
    keffs = rng.normal(keff_m, keff_sd, 4000)
    taus = rng.normal(tau_m, tau_sd, 4000)
    ok = (kons > keffs) & (keffs > 0) & (taus > 0.1)
    kons, keffs, taus = kons[ok][:2000], keffs[ok][:2000], taus[ok][:2000]
    c_max = kons / keffs
    k5_lo = keffs / (kons * taus)
    k5_hi = 1.0 / taus
    k7_hi = (1.0 - keffs / kons) / taus

    # Feasible (I, F, E_KPR) polytope across total mammalian fidelity A in [1e3, 1e4, 1e5]
    poly = []
    for A in [1000.0, 10000.0, 100000.0]:
        poly.append({
            "assumed_A_total_fidelity": A,
            "F_lower_bound": 1.0,
            "F_upper_bound_at_Cmax_dmu20": float(min(A, math.exp(20.0))),
            "I_at_F1": A,
            "I_at_F100": A / 100.0,
            "E_KPR_if_F100_at_CR_1p0_to_1p63": [
                float(math.log(100.0) / (c_max_pt * 20.0)),
                float(math.log(100.0) / (1.0 * 20.0)),
            ],
        })

    return {
        "source_id": "Holm et al. 2023 Nature (MOESM1 Table 1, 25 °C)",
        "inputs": {"kon_uM_s": kon_m, "keff_uM_s": keff_m, "tau_GA_s": tau_m},
        "point_bounds_theorem11": {
            "C_GTP_R_range": [1.0, c_max_pt],
            "k5_R_25C_s_range": [k5_lo_pt, k5_hi_pt],
            "k7_R_25C_s_range": [0.0, k7_hi_pt],
        },
        "mc_2000_intervals": {
            "C_GTP_R_upper_median": float(np.median(c_max)),
            "C_GTP_R_upper_p05": float(np.percentile(c_max, 5)),
            "C_GTP_R_upper_p95": float(np.percentile(c_max, 95)),
            "k5_R_lower_median": float(np.median(k5_lo)),
            "k5_R_upper_median": float(np.median(k5_hi)),
            "k7_R_upper_median": float(np.median(k7_hi)),
            "k7_R_upper_p95": float(np.percentile(k7_hi, 95)),
        },
        "ecoli_37C_comparison_C_GTP_R": 1.070,
        "fidelity_polytope": poly,
        "single_missing_observable": "Near-cognate GTP/aa stoichiometry C_GTP_W on human 80S collapses F = C_W/C_R and I = A*C_R/C_W exactly (Theorem 3).",
    }


def part_d_cart_engineering_blueprint():
    """Apply Theorem 12 feasibility window and overlay all 4 published CAR benchmarks."""
    kp_ref = 0.33  # s^-1 (3 s phosphorylation step time, Pettmann 2021)
    kon_ref = 0.1  # uM^-1 s^-1 typical surface/SPR association scale
    alpha_target = 2.0

    windows = []
    for Pmax in [3.0, 5.0, 10.0]:
        for N in [1, 2, 3, 4, 5, 6]:
            if N <= alpha_target - 1.0:
                feasible = False
                xmin, xmax, kd_lo, kd_hi = None, None, None, None
            else:
                xmin = (alpha_target - 1.0) / (N - (alpha_target - 1.0))
                xmax = Pmax ** (1.0 / N) - 1.0
                feasible = bool(xmin <= xmax)
                kd_lo = xmin * kp_ref / kon_ref
                kd_hi = xmax * kp_ref / kon_ref
            windows.append({
                "P_max": Pmax,
                "N_steps": N,
                "x_min_for_alpha2": xmin,
                "x_max_for_Pmax": xmax,
                "feasible": feasible,
                "koff_min_s": xmin * kp_ref if xmin is not None else None,
                "koff_max_s": xmax * kp_ref if xmax is not None else None,
                "KD_min_uM_at_kon0p1": kd_lo,
                "KD_max_uM_at_kon0p1": kd_hi,
            })

    # Published CAR benchmarks (Pettmann 2021 fig6 + Tischer 2019 eLife 42498)
    with open(os.path.join(RES_DIR, "module3_tcr_proofreading_audit.json"), encoding="utf-8") as fh:
        m3 = json.load(fh)
    car_benchmarks = [
        {"name": "Chmielewski 2004 (ErbB2 C6.5 scFv, plate)", "alpha": 0.525, "source": "eLife 67092 Fig 6 ID 25", "gap_to_alpha2": 1.475},
        {"name": "Liu 2015 (ErbB2 CAR, CD107)", "alpha": 1.058, "source": "eLife 67092 Fig 6 ID 26", "gap_to_alpha2": 0.942},
        {"name": "Taylor 2017 (DNA-CAR, pERK)", "alpha": 1.222, "source": "eLife 67092 Fig 6 ID 28", "gap_to_alpha2": 0.778},
        {"name": "Tischer 2019 (LOV2-CAR, n=4,134 cells)", "alpha": float(m3["tischer2019_optogenetic"]["hill_fit_N_opto"]), "source": "eLife 42498 Fig 4", "gap_to_alpha2": float(2.0 - m3["tischer2019_optogenetic"]["hill_fit_N_opto"])},
    ]

    return {
        "alpha_target": alpha_target,
        "assumed_kp_s": kp_ref,
        "assumed_kon_uM_s": kon_ref,
        "engineering_windows": windows,
        "published_car_benchmarks": car_benchmarks,
        "design_recipe_summary": (
            "At P_max=3x and alpha_target=2.0, N=1..5 are mathematically infeasible and only N=6 touches "
            "feasibility (x=0.20, KD=0.66 uM at kon=0.1 uM^-1 s^-1). At P_max=5x, wide windows open for "
            "N=2 (KD=3.30-4.08 uM), N=3 (1.65-2.34 uM), and N=4 (1.10-1.63 uM), whereas nM-affinity scFvs "
            "collapse alpha toward 1 regardless of ITAM count."
        ),
    }


def main():
    pa = part_a_three_readout_adhesion()
    pb = part_b_trna_full_variance_ladder()
    pc = part_c_human_80s_partial_id()
    pd_res = part_d_cart_engineering_blueprint()

    out = {
        "module": "module6_deep_mechanistic_v2",
        "author": "Pomirleanu Vlad-Andrei",
        "epistemic_tier": "[OBSERVED DATA] + [CONDITIONAL MATH]",
        "part_a_three_readout_adhesion": pa,
        "part_b_trna_variance_ladder": pb,
        "part_c_human_80s_partial_id": pc,
        "part_d_cart_engineering_blueprint": pd_res,
    }
    clean = _clean_nan(out)
    out_path = os.path.join(RES_DIR, "module6_deep_mechanistic_v2.json")
    with open(out_path, "w", encoding="utf-8") as fh:
        json.dump(clean, fh, indent=2, allow_nan=False)
    print(f"OK: Module 6 saved -> {out_path}")
    print("\n--- Part A: 3-readout 1G4 plate adhesion ---")
    for row in pa["three_readout_table"]:
        print(f"  {row['readout'][:18]:18s} | {row['condition']:6s} | n={row['n_peptides']} | alpha={row['alpha']} | gain={row['fold_potency_gain_vs_pMHC']}")
    print(f"  CD69 pMHC without 5F outlier: {pa['bare_plate_cd69_without_5F_outlier']}")
    print(f"  Theorem 9 implied k_d (for ~67x gain): {pa['theorem9_cd45_segregation_fit']['implied_unsegregated_kd_s_for_67x_gain']:.2f} s^-1")
    print("\n--- Part B: tRNA 4,176 variance ladder ---")
    print(f"  Noise ceilings: SE R2_max={pb['noise_ceilings']['r2_max_from_se']:.4f}, BioRep1v2 r2={pb['noise_ceilings']['replicate_1_vs_2_r2_ceiling']:.4f}")
    for nm, tc in pb["turner2004_zero_fit_correlations"].items():
        print(f"  Turner {nm:18s}: wt={tc['wt_value']:7.2f}, rho={tc['spearman_rho']:+.4f} (p={tc['spearman_p']:.2e})")
    for row in pb["variance_ladder_5fold_cv"]:
        print(f"  {row['level']:36s} | p={row['n_features']:3d} | CV R2={row['cv_r2']:.4f} | %SE={row['pct_of_SE_ceiling']:.1f}% | %Rep={row['pct_of_rep_ceiling']:.1f}%")
    print("\n--- Part C: Human 80S partial-ID bounds (25 C) ---")
    print(f"  C_GTP_R in {pc['point_bounds_theorem11']['C_GTP_R_range']}, k5_R in {pc['point_bounds_theorem11']['k5_R_25C_s_range']}, k7_R in {pc['point_bounds_theorem11']['k7_R_25C_s_range']}")
    print("\n--- Part D: CAR-T engineering feasibility (alpha_target=2.0) ---")
    for w in pd_res["engineering_windows"]:
        if w["feasible"]:
            print(f"  P_max={w['P_max']:4.1f}, N={w['N_steps']}: x=[{w['x_min_for_alpha2']:.2f}, {w['x_max_for_Pmax']:.2f}], KD=[{w['KD_min_uM_at_kon0p1']:.2f}, {w['KD_max_uM_at_kon0p1']:.2f}] uM")


if __name__ == "__main__":
    main()
