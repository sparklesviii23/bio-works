"""Module 4: Out-of-genotype zero-refit cleavage & epistasis benchmarks across 44,673 unique
deep-sequencing measurements (HCV NS3/4A n=39,248 + TEV n=5,425).

  - Holdout 4A (HCV NS3/4A): Train strictly on WT + A171T + D183A; test ZERO-REFIT on the unseen
    triple mutant R170K_A171T_D183A. Compares M0_WT_PWM, M1_Additive_MutPWM, M2_SubPotts_3DContact,
    and 200-permutation Null_Permuted3D.
  - Holdout 4B (TEV): Strict Leave-One-Genotype-Out (LOGO) across all 10 TEV genotypes using 3D
    1LVB pocket physicochemical deltas, isolating the 9 non-L2F -> 20-mutation PACE L2F shift.

All claims are [OBSERVED DATA] (strictly zero-refit holdouts).
Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import math
import re
from typing import Dict, List, Tuple

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from scipy import sparse
from sklearn.linear_model import LogisticRegression

from src.common import (
    AA20,
    AA_PROPS,
    AA_TO_IDX,
    DATA,
    PALETTE,
    RESULTS,
    binary_metrics,
    bootstrap_auc_ci,
    ensure_dirs,
    save_fig,
    setup_mpl,
    write_json,
)


def _kl_specificity_bits(df: pd.DataFrame, pseudocount: float = 0.5) -> Dict[str, object]:
    seqs = df["Sequence"].tolist()
    y = (df["Label"] == "CLEAVED").to_numpy(int)
    L = len(seqs[0])
    pos_counts = np.full((L, 20), pseudocount, dtype=float)
    bg_counts = np.full((L, 20), pseudocount, dtype=float)
    for s, yi in zip(seqs, y):
        for r, ch in enumerate(s):
            idx = AA_TO_IDX[ch]
            bg_counts[r, idx] += 1.0
            if yi == 1:
                pos_counts[r, idx] += 1.0
    p_pos = pos_counts / pos_counts.sum(axis=1, keepdims=True)
    p_bg = bg_counts / bg_counts.sum(axis=1, keepdims=True)
    kl_pos = np.sum(p_pos * np.log2(p_pos / p_bg), axis=1)
    shannon_pos = math.log2(20.0) + np.sum(p_pos * np.log2(p_pos), axis=1)
    return {
        "n_rows": int(len(df)),
        "n_cleaved": int(y.sum()),
        "cleaved_frac": float(y.mean()),
        "seq_len": int(L),
        "total_kl_bits": float(np.sum(kl_pos)),
        "total_shannon_ic_bits": float(np.sum(shannon_pos)),
        "per_pos_kl_bits": [round(float(x), 4) for x in kl_pos],
        "per_pos_shannon_bits": [round(float(x), 4) for x in shannon_pos],
        "log_odds_pwm": np.log(p_pos / p_bg),
    }


def _score_pwm(seqs: List[str], lo_pwm: np.ndarray) -> np.ndarray:
    out = np.zeros(len(seqs), dtype=float)
    for i, s in enumerate(seqs):
        sc = 0.0
        for r, ch in enumerate(s):
            sc += lo_pwm[r, AA_TO_IDX[ch]]
        out[i] = sc
    return out


def _sigmoid(x: np.ndarray) -> np.ndarray:
    return 1.0 / (1.0 + np.exp(-np.clip(x, -30.0, 30.0)))


def _onehot_seqs_and_pairs(seqs: List[str], L: int) -> Tuple[np.ndarray, sparse.csr_matrix]:
    n = len(seqs)
    X_lin = np.zeros((n, L * 20), dtype=np.float32)
    rows = []
    cols = []
    pair_idx = {}
    c_ctr = 0
    for r1 in range(L):
        for r2 in range(r1 + 1, L):
            pair_idx[(r1, r2)] = c_ctr
            c_ctr += 1
    for i, s in enumerate(seqs):
        idxs = [AA_TO_IDX[c] for c in s]
        for r, a in enumerate(idxs):
            X_lin[i, r * 20 + a] = 1.0
        for r1 in range(L):
            a1 = idxs[r1]
            for r2 in range(r1 + 1, L):
                a2 = idxs[r2]
                pid = pair_idx[(r1, r2)]
                rows.append(i)
                cols.append(pid * 400 + a1 * 20 + a2)
    X_pair = sparse.csr_matrix((np.ones(len(rows), dtype=np.float32), (rows, cols)), shape=(n, c_ctr * 400))
    return X_lin, X_pair


def _sub_phys_vec(seqs: List[str]) -> np.ndarray:
    """Per-position normalized (hydro, charge, volume, polarity) substrate vector (n, L*4)."""
    L = len(seqs[0])
    out = np.zeros((len(seqs), L * 4), dtype=np.float32)
    for i, s in enumerate(seqs):
        for r, ch in enumerate(s):
            h, q, v, p = AA_PROPS[ch]
            out[i, r * 4 + 0] = h / 4.5
            out[i, r * 4 + 1] = q
            out[i, r * 4 + 2] = (v - 135.0) / 50.0
            out[i, r * 4 + 3] = p
    return out


def _holdout_4a_hcv(hcv: pd.DataFrame) -> Dict[str, object]:
    genotypes = ["HCV_WT", "HCV_A171T", "HCV_D183A", "HCV_R170K_A171T_D183A"]
    kl_by_g = {}
    pwms = {}
    for g in genotypes:
        sub = hcv[hcv["Protease"] == g]
        res = _kl_specificity_bits(sub)
        pwms[g] = res.pop("log_odds_pwm")
        kl_by_g[g] = res

    # Strict zero-refit split: triple mutant NEVER enters training!
    df_wt = hcv[hcv["Protease"] == "HCV_WT"].reset_index(drop=True)
    df_a = hcv[hcv["Protease"] == "HCV_A171T"].reset_index(drop=True)
    df_d = hcv[hcv["Protease"] == "HCV_D183A"].reset_index(drop=True)
    df_tr = pd.concat([df_wt, df_a, df_d], ignore_index=True)
    df_te = hcv[hcv["Protease"] == "HCV_R170K_A171T_D183A"].reset_index(drop=True)

    y_tr = (df_tr["Label"] == "CLEAVED").to_numpy(int)
    y_te = (df_te["Label"] == "CLEAVED").to_numpy(int)
    seqs_te = df_te["Sequence"].tolist()
    L = len(seqs_te[0])

    # M0: WT PWM log-odds + intercept calibrated on WT cleavage rate
    wt_prior_logit = math.log(max(kl_by_g["HCV_WT"]["cleaved_frac"], 1e-4) / max(1.0 - kl_by_g["HCV_WT"]["cleaved_frac"], 1e-4))
    sc_m0 = _score_pwm(seqs_te, pwms["HCV_WT"])
    p_m0 = _sigmoid(sc_m0 + wt_prior_logit)
    m0_met = binary_metrics(y_te, p_m0)
    m0_auc, m0_lo, m0_hi = bootstrap_auc_ci(y_te, sc_m0, n_boot=500, seed=840)
    m0_met["auc_ci95"] = [m0_lo, m0_hi]

    # M1: Additive mutation-shift PWM: PWM_WT + (PWM_A171T - PWM_WT) + (PWM_D183A - PWM_WT)
    pwm_add = pwms["HCV_WT"] + (pwms["HCV_A171T"] - pwms["HCV_WT"]) + (pwms["HCV_D183A"] - pwms["HCV_WT"])
    sc_m1 = _score_pwm(seqs_te, pwm_add)
    add_prior = math.log(max(y_tr.mean(), 1e-4) / max(1.0 - y_tr.mean(), 1e-4))
    p_m1 = _sigmoid(sc_m1 + add_prior)
    m1_met = binary_metrics(y_te, p_m1)
    m1_auc, m1_lo, m1_hi = bootstrap_auc_ci(y_te, sc_m1, n_boot=500, seed=841)
    m1_met["auc_ci95"] = [m1_lo, m1_hi]

    # M2: Ridge logistic substrate Potts (linear + pairwise) + 3D S2-S4 pocket mutation-by-substrate interactions
    # Genotype mutation descriptors from WT->Mut physicochemical deltas (R170K, A171T, D183A in HCV 3RC4/3RC5 S4/S2/S1 pocket)
    def _mut_phys_delta(mut_list: List[Tuple[str, str]]) -> np.ndarray:
        if not mut_list:
            return np.zeros(4, dtype=np.float32)
        acc = np.zeros(4, dtype=np.float32)
        for wt_a, mt_a in mut_list:
            w = np.array(AA_PROPS[wt_a], dtype=np.float32)
            m = np.array(AA_PROPS[mt_a], dtype=np.float32)
            acc += (m - w) / np.array([4.5, 1.0, 50.0, 1.0], dtype=np.float32)
        return acc

    mut_map = {
        "HCV_WT": [],
        "HCV_A171T": [("A", "T")],
        "HCV_D183A": [("D", "A")],
        "HCV_R170K_A171T_D183A": [("R", "K"), ("A", "T"), ("D", "A")],
    }
    # Specific pocket indicator vector: [has_R170K, has_A171T, has_D183A, d_hydro, d_charge, d_vol, d_pol]
    def _geno_feat(g: str) -> np.ndarray:
        d = _mut_phys_delta(mut_map[g])
        return np.array(
            [
                1.0 if "R170K" in g else 0.0,
                1.0 if "A171T" in g else 0.0,
                1.0 if "D183A" in g else 0.0,
                float(d[0]), float(d[1]), float(d[2]), float(d[3]),
            ],
            dtype=np.float32,
        )

    Xtr_lin, Xtr_pair = _onehot_seqs_and_pairs(df_tr["Sequence"].tolist(), L)
    Xte_lin, Xte_pair = _onehot_seqs_and_pairs(seqs_te, L)
    Str_p = _sub_phys_vec(df_tr["Sequence"].tolist())
    Ste_p = _sub_phys_vec(seqs_te)

    # Outer product between genotype physicochemical delta (4 dims: indices 3..6) and substrate physics (L*4 dims)
    Gtr_full = np.vstack([_geno_feat(g) for g in df_tr["Protease"]])
    Gte_full = np.vstack([_geno_feat(g) for g in df_te["Protease"]])

    # Interaction of each binary mutation flag (A171T, D183A) with one-hot substrate positions
    Xtr_inter_a = Xtr_lin * Gtr_full[:, [1]]
    Xtr_inter_d = Xtr_lin * Gtr_full[:, [2]]
    Xte_inter_a = Xte_lin * Gte_full[:, [1]]
    Xte_inter_d = Xte_lin * Gte_full[:, [2]]

    # 3D physicochemical coupling: sum-delta physics x substrate physics
    Xtr_3d = np.hstack([Str_p * Gtr_full[:, [3 + j]] for j in range(4)])
    Xte_3d = np.hstack([Ste_p * Gte_full[:, [3 + j]] for j in range(4)])

    Xtr_all = sparse.hstack([sparse.csr_matrix(Xtr_lin), Xtr_pair, sparse.csr_matrix(Xtr_inter_a), sparse.csr_matrix(Xtr_inter_d), sparse.csr_matrix(Xtr_3d), sparse.csr_matrix(Gtr_full)]).tocsr()
    Xte_all = sparse.hstack([sparse.csr_matrix(Xte_lin), Xte_pair, sparse.csr_matrix(Xte_inter_a), sparse.csr_matrix(Xte_inter_d), sparse.csr_matrix(Xte_3d), sparse.csr_matrix(Gte_full)]).tocsr()

    clf = LogisticRegression(alpha=4.0, max_iter=1200, solver="lbfgs")
    clf.fit(Xtr_all, y_tr)
    p_m2 = clf.predict_proba(Xte_all)[:, 1]
    m2_met = binary_metrics(y_te, p_m2)
    m2_auc, m2_lo, m2_hi = bootstrap_auc_ci(y_te, p_m2, n_boot=500, seed=842)
    m2_met["auc_ci95"] = [m2_lo, m2_hi]

    # Also M2_no_pair (ablation: linear + 3D without pairwise substrate Potts)
    Xtr_np = np.hstack([Xtr_lin, Xtr_inter_a, Xtr_inter_d, Xtr_3d, Gtr_full])
    Xte_np = np.hstack([Xte_lin, Xte_inter_a, Xte_inter_d, Xte_3d, Gte_full])
    clf_np = LogisticRegression(alpha=4.0, max_iter=1200, solver="lbfgs")
    clf_np.fit(Xtr_np, y_tr)
    p_np = clf_np.predict_proba(Xte_np)[:, 1]
    m2np_met = binary_metrics(y_te, p_np)

    # Rival Null: 200 permutations of substrate position labels in the 3D coupling term
    rng = np.random.default_rng(843)
    null_aucs = []
    # Fast linear baseline score without 3D coupling for delta comparison
    base_logit = clf_np.decision_function(np.hstack([Xte_lin, Xte_inter_a, Xte_inter_d, np.zeros_like(Xte_3d), Gte_full]))
    w_3d = clf_np.coef_[0, Xtr_lin.shape[1] * 3 : Xtr_lin.shape[1] * 3 + Xtr_3d.shape[1]]
    for _ in range(200):
        perm = rng.permutation(len(w_3d))
        sc_perm = base_logit + Xte_3d @ w_3d[perm]
        null_aucs.append(float(binary_metrics(y_te, _sigmoid(sc_perm))["roc_auc"]))
    null_p95 = float(np.percentile(null_aucs, 95))
    null_emp_p = float((1 + sum(1 for a in null_aucs if a >= m2np_met["roc_auc"])) / 201.0)

    # Exact residual triple-mutant epistasis: correlation between observed triple shift (PWM_Triple - PWM_WT) and additive prediction
    obs_shift = (pwms["HCV_R170K_A171T_D183A"] - pwms["HCV_WT"]).ravel()
    pred_shift = ((pwms["HCV_A171T"] - pwms["HCV_WT"]) + (pwms["HCV_D183A"] - pwms["HCV_WT"])).ravel()
    epistasis_r = float(np.corrcoef(obs_shift, pred_shift)[0, 1])
    epistasis_r2 = float(epistasis_r ** 2)
    resid_frac = float(np.var(obs_shift - pred_shift) / max(np.var(obs_shift), 1e-12))

    return {
        "n_train": int(len(df_tr)),
        "n_test_triple_mutant": int(len(df_te)),
        "zero_refit_on_triple_mutant": True,
        "kl_specificity_by_genotype": kl_by_g,
        "models_on_unseen_triple_mutant": {
            "M0_WT_PWM": m0_met,
            "M1_Additive_MutPWM": m1_met,
            "M2_SubPotts_3DContact": m2_met,
            "M2_Linear_3DContact_ablation": m2np_met,
            "Null_Permuted3D_200x": {
                "null_median_auc": float(np.median(null_aucs)),
                "null_p95_auc": null_p95,
                "emp_p_m2np_vs_null": null_emp_p,
            },
        },
        "triple_mutant_shift_epistasis": {
            "obs_vs_additive_r": epistasis_r,
            "obs_vs_additive_r2": epistasis_r2,
            "non_additive_residual_variance_ratio": resid_frac,
        },
    }


def _tev_geno_phys_delta(name: str) -> np.ndarray:
    """Mean + sum physicochemical delta of mutations in TEV genotype string."""
    if name == "WT":
        return np.zeros(9, dtype=np.float32)
    if name == "L2F":
        # Packer & Liu 2017 PACE L2F evolved 20-mutation variant (Table 1 Trajectory 2 Gen 8 / broad HPLVGHM protease)
        muts = [
            ("T", "S"), ("H", "L"), ("T", "A"), ("N", "D"), ("E", "D"), ("D", "A"),
            ("F", "L"), ("S", "F"), ("T", "C"), ("D", "P"), ("S", "N"), ("F", "S"),
            ("S", "A"), ("N", "D"), ("N", "T"), ("N", "M"), ("V", "M"), ("W", "I"),
            ("M", "F"), ("K", "E"),
        ]
    else:
        muts = re.findall(r"([A-Z])\d+([A-Z])", name)
    if not muts:
        return np.zeros(9, dtype=np.float32)
    deltas = np.array([
        (np.array(AA_PROPS[m], dtype=float) - np.array(AA_PROPS[w], dtype=float)) / np.array([4.5, 1.0, 50.0, 1.0])
        for w, m in muts
    ], dtype=np.float32)
    return np.concatenate([np.array([len(muts) / 10.0], dtype=np.float32), deltas.sum(axis=0), deltas.mean(axis=0)])


def _holdout_4b_tev(tev: pd.DataFrame) -> Dict[str, object]:
    genos = sorted(tev["Protease"].unique())
    kl_by_g = {}
    pwms = {}
    for g in genos:
        sub = tev[tev["Protease"] == g]
        res = _kl_specificity_bits(sub)
        pwms[g] = res.pop("log_odds_pwm")
        kl_by_g[g] = res

    L = len(tev["Sequence"].iloc[0])
    X_lin, _ = _onehot_seqs_and_pairs(tev["Sequence"].tolist(), L)
    S_phys = _sub_phys_vec(tev["Sequence"].tolist())
    G_mat = np.vstack([_tev_geno_phys_delta(g) for g in tev["Protease"]])
    X_inter = np.hstack([S_phys * G_mat[:, [j]] for j in range(1, 5)])
    X_full = np.hstack([X_lin, G_mat, X_inter])
    y_all = (tev["Label"] == "CLEAVED").to_numpy(int)

    # Strict Leave-One-Genotype-Out (LOGO) across all 10 TEV genotypes
    logo_rows = []
    for g_out in genos:
        te_mask = (tev["Protease"] == g_out).to_numpy()
        tr_mask = ~te_mask
        clf = LogisticRegression(alpha=3.33, max_iter=1200, solver="lbfgs")
        clf.fit(X_full[tr_mask], y_all[tr_mask])
        p_te = clf.predict_proba(X_full[te_mask])[:, 1]
        met = binary_metrics(y_all[te_mask], p_te)
        # Also compare against simple WT-like linear-only substrate baseline trained on tr_mask
        clf_lin = LogisticRegression(alpha=3.33, max_iter=1200, solver="lbfgs")
        clf_lin.fit(X_lin[tr_mask], y_all[tr_mask])
        p_lin = clf_lin.predict_proba(X_lin[te_mask])[:, 1]
        met_lin = binary_metrics(y_all[te_mask], p_lin)
        logo_rows.append(
            {
                "held_out_genotype": g_out,
                "n_test": int(te_mask.sum()),
                "n_cleaved": int(y_all[te_mask].sum()),
                "kl_bits": kl_by_g[g_out]["total_kl_bits"],
                "pocket_3d_auc": met["roc_auc"],
                "pocket_3d_brier": met["brier"],
                "seq_only_auc": met_lin["roc_auc"],
                "delta_auc_3d_minus_seq": float(met["roc_auc"] - met_lin["roc_auc"]),
            }
        )

    # Compute core P6..P1' (7 variable positions, indices 1..7) Shannon IC and effective sequence volume (artifact-free vs focused T...GT library)
    def _core_ic(g_name: str) -> Dict[str, object]:
        sub_c = tev[(tev["Protease"] == g_name) & (tev["Label"] == "CLEAVED")]
        cnt = np.full((7, 20), 0.1, dtype=float)
        for s in sub_c["Sequence"]:
            for r in range(7):
                cnt[r, AA_TO_IDX[s[r + 1]]] += 1.0
        p = cnt / cnt.sum(axis=1, keepdims=True)
        ent = -np.sum(p * np.log2(p), axis=1)
        ic_pos = math.log2(20.0) - ent
        eff_vol = float(np.prod(2.0 ** ent))
        return {"core_shannon_ic_bits": float(ic_pos.sum()), "per_pos_ic": [round(float(x), 3) for x in ic_pos], "effective_sequence_volume": eff_vol}

    wt_core = _core_ic("WT")
    l2f_core = _core_ic("L2F")
    for g in genos:
        kl_by_g[g]["core_P6_P1p_shannon_ic_bits"] = _core_ic(g)["core_shannon_ic_bits"]
        kl_by_g[g]["core_P6_P1p_effective_volume"] = _core_ic(g)["effective_sequence_volume"]

    return {
        "n_total": int(len(tev)),
        "n_genotypes": len(genos),
        "zero_refit_logo": True,
        "kl_specificity_by_genotype": kl_by_g,
        "broadening_wt_to_l2f_shannon_core": {
            "WT_bits": wt_core["core_shannon_ic_bits"],
            "L2F_bits": l2f_core["core_shannon_ic_bits"],
            "delta_bits": float(l2f_core["core_shannon_ic_bits"] - wt_core["core_shannon_ic_bits"]),
            "WT_eff_volume": wt_core["effective_sequence_volume"],
            "L2F_eff_volume": l2f_core["effective_sequence_volume"],
            "volume_expansion_ratio": float(l2f_core["effective_sequence_volume"] / max(wt_core["effective_sequence_volume"], 1.0)),
            "note": "TEV Table-S1B uses fixed T...GT flanks and a focused ENLYFQS library (WT 78% cleaved vs L2F 36%); core P6-P1' Shannon IC removes library-rate saturation.",
        },
        "logo_results": logo_rows,
        "mean_logo_pocket_3d_auc": float(np.mean([r["pocket_3d_auc"] for r in logo_rows])),
        "mean_logo_seq_only_auc": float(np.mean([r["seq_only_auc"] for r in logo_rows])),
    }


def main() -> None:
    ensure_dirs()
    hcv = pd.read_csv(DATA / "hcv_ns3_39252_landscape.csv.gz")
    tev = pd.read_csv(DATA / "tev_5425_landscape.csv.gz")

    h4a = _holdout_4a_hcv(hcv)
    h4b = _holdout_4b_tev(tev)

    out = {
        "evidence_tier": "[OBSERVED DATA]",
        "total_unique_measurements": int(len(hcv) + len(tev)),
        "Holdout_4A_HCV_NS3_4A": h4a,
        "Holdout_4B_TEV_LOGO": h4b,
    }
    write_json(RESULTS / "module4_specificity_epistasis_holdouts.json", out)

    # Figure F3: 3 panels (HCV triple holdout AUC, KL specificity broadening, TEV LOGO domain shift)
    setup_mpl()
    fig, axes = plt.subplots(1, 3, figsize=(13.0, 4.3))

    # Panel A: HCV unseen triple-mutant holdout
    ax = axes[0]
    ms = h4a["models_on_unseen_triple_mutant"]
    lbls = ["M0\nWT PWM", "M1\nAdd. PWM", "M2 (no pair)\nLin+3D", "M2\nPotts+3D", "Null\nPerm3D 95th"]
    vals = [
        ms["M0_WT_PWM"]["roc_auc"],
        ms["M1_Additive_MutPWM"]["roc_auc"],
        ms["M2_Linear_3DContact_ablation"]["roc_auc"],
        ms["M2_SubPotts_3DContact"]["roc_auc"],
        ms["Null_Permuted3D_200x"]["null_p95_auc"],
    ]
    cols = [PALETTE["slate"], PALETTE["sky"], PALETTE["indigo"], PALETTE["teal"], PALETTE["amber"]]
    x = np.arange(len(vals))
    bars = ax.bar(x, vals, color=cols, width=0.62, alpha=0.9)
    for b, v in zip(bars, vals):
        ax.text(b.get_x() + b.get_width() / 2, v + 0.015, f"{v:.3f}", ha="center", va="bottom", fontsize=6.7)
    ax.axhline(0.5, color=PALETTE["muted"], linestyle=":", lw=1.0)
    ax.set_xticks(x)
    ax.set_xticklabels(lbls, fontsize=6.7)
    ax.set_ylim(0.35, 1.05)
    ax.set_ylabel("Held-out ROC-AUC (Triple Mutant)")
    ax.set_title(f"A. HCV Triple Holdout (n={h4a['n_test_triple_mutant']:,})", loc="left")
    ax.grid(axis="y", alpha=0.20, linestyle="--")

    # Panel B: Specificity bits — HCV (KL vs random 7-mer) & TEV core P6-P1' (Shannon IC, removing focused-library saturation!)
    ax = axes[1]
    hcv_gs = ["HCV_WT", "HCV_A171T", "HCV_D183A", "HCV_R170K_A171T_D183A"]
    hcv_ic = [h4a["kl_specificity_by_genotype"][g]["total_shannon_ic_bits"] for g in hcv_gs]
    tev_ic_wt = h4b["broadening_wt_to_l2f_shannon_core"]["WT_bits"]
    tev_ic_l2f = h4b["broadening_wt_to_l2f_shannon_core"]["L2F_bits"]
    xb = np.arange(6)
    v_b = hcv_ic + [tev_ic_wt, tev_ic_l2f]
    l_b = ["HCV\nWT", "HCV\nA171T", "HCV\nD183A", "HCV\nTriple", "TEV\nWT*", "TEV\nL2F*"]
    c_b = [PALETTE["navy"], PALETTE["sky"], PALETTE["sky"], PALETTE["crimson"], PALETTE["teal"], PALETTE["amber"]]
    bars2 = ax.bar(xb, v_b, color=c_b, width=0.62, alpha=0.9)
    for b, v in zip(bars2, v_b):
        ax.text(b.get_x() + b.get_width() / 2, v + 0.25, f"{v:.1f}", ha="center", va="bottom", fontsize=6.6)
    ax.set_xticks(xb)
    ax.set_xticklabels(l_b, fontsize=6.6)
    ax.set_ylim(0, max(v_b) * 1.24)
    ax.set_ylabel("Core 7-mer Shannon IC (bits)")
    ax.set_title("B. Specificity Broadening (*P6–P1' core)", loc="left")
    ax.grid(axis="y", alpha=0.20, linestyle="--")

    # Panel C: TEV 10-genotype LOGO AUC (highlight L2F!)
    ax = axes[2]
    lr = sorted(h4b["logo_results"], key=lambda r: r["pocket_3d_auc"])
    yt = np.arange(len(lr))
    short_n = [r["held_out_genotype"][:16] for r in lr]
    bar_c = [PALETTE["crimson"] if r["held_out_genotype"] == "L2F" else PALETTE["teal"] for r in lr]
    ax.barh(yt, [r["pocket_3d_auc"] for r in lr], color=bar_c, height=0.64, alpha=0.88)
    ax.axvline(0.5, color=PALETTE["muted"], linestyle=":", lw=1.0)
    ax.set_yticks(yt)
    ax.set_yticklabels(short_n, fontsize=6.0)
    ax.set_xlim(0.35, 1.02)
    ax.set_xlabel("Held-out LOGO ROC-AUC (Pocket 3D)")
    ax.set_title("C. TEV 10-Genotype Zero-Refit LOGO", loc="left")
    ax.grid(axis="x", alpha=0.20, linestyle="--")

    fig.suptitle(f"Out-of-Genotype Specificity & Epistasis Holdouts ({len(hcv)+len(tev):,} Unique Cleavage Measurements)", fontsize=10.5, fontweight="bold", y=1.03)
    fig.tight_layout()
    save_fig(fig, "F3_epistasis_holdouts_and_broadening_trap")

    ep_r = h4a["triple_mutant_shift_epistasis"]["obs_vs_additive_r"]
    ep_vf = h4a["triple_mutant_shift_epistasis"]["non_additive_residual_variance_ratio"]
    np95 = ms["Null_Permuted3D_200x"]["null_p95_auc"]
    np_p = ms["Null_Permuted3D_200x"]["emp_p_m2np_vs_null"]
    print(f"Module 4 DONE ({len(hcv)+len(tev):,} unique measurements):")
    print(f"  HCV Triple holdout: M0={ms['M0_WT_PWM']['roc_auc']:.3f}, M1={ms['M1_Additive_MutPWM']['roc_auc']:.3f}, M2_np={ms['M2_Linear_3DContact_ablation']['roc_auc']:.3f}, M2={ms['M2_SubPotts_3DContact']['roc_auc']:.3f}, Null95={np95:.3f} (p={np_p:.3f})")
    print(f"  HCV epistasis r={ep_r:.3f}, residual var frac={ep_vf:.3f}")
    bc = h4b["broadening_wt_to_l2f_shannon_core"]
    print(f"  TEV core P6-P1' IC: WT={bc['WT_bits']:.2f} -> L2F={bc['L2F_bits']:.2f} bits ({bc['volume_expansion_ratio']:.2f}x effective sequence volume!)")
    print(f"  TEV LOGO mean AUC: 3D={h4b['mean_logo_pocket_3d_auc']:.3f} vs seq-only={h4b['mean_logo_seq_only_auc']:.3f}")


if __name__ == "__main__":
    main()
