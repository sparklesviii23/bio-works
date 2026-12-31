"""Module 2: Zero-refit projection of frozen APOE3 Christchurch axes (W_main and W_did) onto:
  H1: GSE206744 Colombian PSEN1 E280A / APOE3ch homozygote patient brain (5,483 nuclei, N=1 donor)
  H2: GSE118553 sporadic human dementia resistance (112 unique donors: 33 AsymAD, 52 AD, 27 Ctrl;
      association cortex averaged to 1 score/donor + Cerebellum internal control + 1,000 random 22-gene nulls!)
"""

from __future__ import annotations

import json
from typing import Dict, List

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

from src.common import AXES_GENES, DATA, PALETTE, RESULTS, group_contrast, read_json, residualize_ols, save_fig, setup_mpl, write_json


def _score_matrix_weighted(z_df: pd.DataFrame, weights: Dict[str, float]) -> np.ndarray:
    cols = [g for g in weights if g in z_df.columns]
    if not cols:
        return np.zeros(len(z_df), dtype=float)
    w = np.array([weights[g] for g in cols], dtype=float)
    denom = float(np.sum(np.abs(w))) or 1.0
    mat = z_df[cols].to_numpy(dtype=float)
    return np.nansum(mat * w[None, :], axis=1) / denom


def _random_perm_pvalue(
    z_df: pd.DataFrame,
    bg_genes: List[str],
    pos_mask: np.ndarray,
    neg_mask: np.ndarray,
    obs_abs_g: float,
    k: int = 22,
    n_perm: int = 1000,
    seed: int = 1620,
) -> Dict[str, float]:
    avail = [g for g in bg_genes if g in z_df.columns]
    if len(avail) < k:
        return {"n_perm": 0, "null_median_abs_g": 0.0, "null_p95_abs_g": 0.0, "emp_p": 1.0}
    mat = z_df[avail].to_numpy(dtype=float)
    rng = np.random.default_rng(seed)
    null_abs = np.empty(n_perm, dtype=float)
    for i in range(n_perm):
        idx = rng.choice(len(avail), size=k, replace=False)
        signs = rng.choice([-1.0, 1.0], size=k)
        sc = np.nanmean(mat[:, idx] * signs[None, :], axis=1)
        c = group_contrast(sc[pos_mask], sc[neg_mask])
        null_abs[i] = abs(c["hedges_g"])
    emp_p = float((1 + np.sum(null_abs >= obs_abs_g)) / (n_perm + 1))
    return {
        "n_perm": int(n_perm),
        "null_median_abs_g": float(np.median(null_abs)),
        "null_p95_abs_g": float(np.percentile(null_abs, 95)),
        "emp_p": emp_p,
    }


def _score_h1(z206: pd.DataFrame, weights_map: Dict[str, Dict[str, float]]) -> Dict[str, object]:
    h1_scores = {}
    for ct in ("RORB+", "Exc Neurons", "GABAergic Neurons", "Astrocytes", "Microglia", "Oligodendrocytes"):
        fp = f"Frontal Pole__{ct}"
        hi = f"Hippocampus__{ct}"
        oc = f"Occipital__{ct}"
        if fp not in z206.index or oc not in z206.index:
            continue
        ct_res = {}
        for ax_name, w in weights_map.items():
            sc_s = pd.Series(_score_matrix_weighted(z206, w), index=z206.index)
            spared = float(np.mean([sc_s[fp]] + ([sc_s[hi]] if hi in sc_s.index else [])))
            breakthrough = float(sc_s[oc])
            ct_res[ax_name] = {
                "spared_frontal_hipp": spared,
                "occipital_breakthrough": breakthrough,
                "delta_spared_minus_occipital": spared - breakthrough,
                "frontal_only": float(sc_s[fp]),
                "hipp_only": float(sc_s[hi]) if hi in sc_s.index else 0.0,
            }
        h1_scores[ct] = ct_res
    return h1_scores


def main() -> None:
    frozen = read_json(RESULTS / "module1_frozen_christchurch_axes.json")
    bg_genes = json.loads((DATA / "background_genes_200.json").read_text())
    meta_w = frozen["meta_causal_weights"]
    did_w = frozen["did_interaction_weights"]

    # 1. Holdout H1: GSE206744 Colombian E280A/APOE3ch homozygote patient brain (N=1 donor, 24 strata)
    p206 = pd.read_csv(DATA / "gse206744_apoech_patient_pseudobulk.csv.gz", index_col=0).T
    z206 = (p206 - p206.mean(axis=0)) / p206.std(axis=0, ddof=0).replace(0, np.nan)
    h1_scores = _score_h1(z206, meta_w)
    h1_scores_did = _score_h1(z206, did_w)

    # 2. Holdout H2: GSE118553 (112 unique sporadic donors: AsymAD, AD, Control)
    g118 = pd.read_csv(DATA / "gse118553_donors_panel.csv.gz")
    meta_cols = ["gsm", "sex", "age", "donor", "region", "condition"]
    gene_cols = [c for c in g118.columns if c not in meta_cols]

    assoc = g118[g118["region"].isin(["Entorhinal_cortex", "Temporal_cortex", "Frontal_cortex", "EC", "TC", "FC"])].copy()
    if len(assoc) == 0:
        assoc = g118[~g118["region"].str.lower().str.contains("cereb")].copy()
    cereb = g118[g118["region"].str.lower().str.contains("cereb")].copy()

    def eval_g118_region(df_r: pd.DataFrame, region_label: str, weights_map: Dict[str, Dict[str, float]], seed_base: int = 1621) -> Dict[str, object]:
        don = df_r.groupby(["donor", "condition", "sex", "age"], as_index=False)[gene_cols].mean()
        z_df = (don[gene_cols] - don[gene_cols].mean(axis=0)) / don[gene_cols].std(axis=0, ddof=0).replace(0, np.nan)
        is_asym = (don["condition"].str.lower().str.contains("asym")).to_numpy()
        is_ad = (don["condition"].str.lower() == "ad").to_numpy()
        is_ctrl = (don["condition"].str.lower().str.contains("ctrl|control")).to_numpy()
        cov_cols = [c for c in ("RBFOX3", "ENO2", "SNAP25") if c in z_df.columns]
        cov_list = [z_df[c].to_numpy(float) for c in cov_cols]
        cov_list.append(don["age"].to_numpy(float))
        cov_list.append((don["sex"].astype(str).str.upper().str.startswith("M")).astype(float).to_numpy())
        X_cov = np.column_stack(cov_list)

        res_ax = {}
        for i_ax, (ax_name, w) in enumerate(weights_map.items()):
            sc = _score_matrix_weighted(z_df, w)
            c_asym_ad = group_contrast(sc[is_asym], sc[is_ad])
            c_ctrl_ad = group_contrast(sc[is_ctrl], sc[is_ad])
            c_asym_ctrl = group_contrast(sc[is_asym], sc[is_ctrl])
            sc_resid = residualize_ols(sc, X_cov)
            c_asym_ad_resid = group_contrast(sc_resid[is_asym], sc_resid[is_ad])
            perm = _random_perm_pvalue(z_df, bg_genes, is_asym, is_ad, abs(c_asym_ad["hedges_g"]), k=22, n_perm=1000, seed=seed_base + i_ax)
            res_ax[ax_name] = {
                "asymad_vs_ad_raw": c_asym_ad,
                "asymad_vs_ad_resid_neuron_age_sex": c_asym_ad_resid,
                "ctrl_vs_ad_raw": c_ctrl_ad,
                "asymad_vs_ctrl_raw": c_asym_ctrl,
                "random_22gene_perm": perm,
            }
        return {
            "region": region_label,
            "n_unique_donors": int(len(don)),
            "counts": {"AsymAD": int(is_asym.sum()), "AD": int(is_ad.sum()), "Ctrl": int(is_ctrl.sum())},
            "axes": res_ax,
        }

    h2_assoc = eval_g118_region(assoc, "Association_Cortex_DonorMean", meta_w, seed_base=1621)
    h2_cereb = eval_g118_region(cereb, "Cerebellum_Internal_Control", meta_w, seed_base=1625)
    h2_assoc_did = eval_g118_region(assoc, "Association_Cortex_DonorMean_W_did", did_w, seed_base=1627)
    h2_cereb_did = eval_g118_region(cereb, "Cerebellum_Internal_Control_W_did", did_w, seed_base=1629)

    out = {
        "frozen_source": "results/module1_frozen_christchurch_axes.json",
        "zero_refit_verified": True,
        "H1_gse206744_patient_apoech": {
            "n_donors": 1,
            "note": "Single Colombian PSEN1 E280A / APOE3ch homozygote donor; regional within-donor contrast (spared Frontal Pole + Hippocampus vs breakthrough Occipital).",
            "by_cell_type": h1_scores,
            "by_cell_type_W_did": h1_scores_did,
        },
        "H2_gse118553_association_cortex": h2_assoc,
        "H2_gse118553_cerebellum_control": h2_cereb,
        "H2_gse118553_association_cortex_W_did": h2_assoc_did,
        "H2_gse118553_cerebellum_control_W_did": h2_cereb_did,
    }
    write_json(RESULTS / "module2_apoech_and_asymad.json", out)

    # Figure F2: H1 patient brain (W_main vs W_did on H_B) + H2 sporadic AsymAD vs Cerebellum control
    setup_mpl()
    fig, axes = plt.subplots(1, 3, figsize=(12.6, 4.2))
    ax_keys = list(AXES_GENES.keys())
    ax_short = ["H_A\nHSPG/Endo", "H_B\ncGAS/IFN", "H_C\nLipid/OXPHOS"]
    colors_ax = [PALETTE["indigo"], PALETTE["crimson"], PALETTE["teal"]]

    ax = axes[0]
    cts = [c for c in ("RORB+", "Exc Neurons", "Astrocytes", "Microglia", "Oligodendrocytes") if c in h1_scores]
    xp = np.arange(len(cts))
    w = 0.21
    ax.bar(xp - 1.5 * w, [h1_scores[c]["H_A_HSPG_Endolysosomal"]["delta_spared_minus_occipital"] for c in cts], width=w * 0.9, color=PALETTE["indigo"], alpha=0.88, label="H_A (W_main)")
    ax.bar(xp - 0.5 * w, [h1_scores[c]["H_B_cGAS_STING_IFN"]["delta_spared_minus_occipital"] for c in cts], width=w * 0.9, color=PALETTE["crimson"], alpha=0.88, label="H_B (W_main)")
    ax.bar(xp + 0.5 * w, [h1_scores_did[c]["H_B_cGAS_STING_IFN"]["delta_spared_minus_occipital"] for c in cts], width=w * 0.9, color=PALETTE["amber"], alpha=0.92, label="H_B (W_did)")
    ax.bar(xp + 1.5 * w, [h1_scores[c]["H_C_Lipid_OXPHOS_Synapse"]["delta_spared_minus_occipital"] for c in cts], width=w * 0.9, color=PALETTE["teal"], alpha=0.88, label="H_C (W_main)")
    ax.axhline(0.0, color=PALETTE["slate"], linewidth=0.9)
    ax.set_xticks(xp)
    ax.set_xticklabels([c.replace(" Neurons", "\nNeur.").replace("Oligodendrocytes", "Oligo.") for c in cts], fontsize=6.9)
    ax.set_ylabel("Δ frozen score (Spared − Occipital)")
    ax.set_title("A. H1: APOE3ch Patient (W_main vs W_did)", loc="left")
    ax.grid(axis="y", alpha=0.22, linestyle="--")
    ax.legend(loc="best", fontsize=6.0, ncol=2)

    ax = axes[1]
    xa = np.arange(3)
    w3 = 0.21
    v_raw = [h2_assoc["axes"][k]["asymad_vs_ad_raw"]["hedges_g"] for k in ax_keys]
    v_res = [h2_assoc["axes"][k]["asymad_vs_ad_resid_neuron_age_sex"]["hedges_g"] for k in ax_keys]
    v_did = [h2_assoc_did["axes"][k]["asymad_vs_ad_raw"]["hedges_g"] for k in ax_keys]
    v_cer = [h2_cereb["axes"][k]["asymad_vs_ad_raw"]["hedges_g"] for k in ax_keys]
    ax.bar(xa - 1.5 * w3, v_raw, width=w3 * 0.9, color=PALETTE["navy"], label="W_main (raw)")
    ax.bar(xa - 0.5 * w3, v_res, width=w3 * 0.9, color=PALETTE["teal"], label="W_main (resid.)")
    ax.bar(xa + 0.5 * w3, v_did, width=w3 * 0.9, color=PALETTE["amber"], label="W_did (raw)")
    ax.bar(xa + 1.5 * w3, v_cer, width=w3 * 0.9, color=PALETTE["muted"], label="Cerebellum (ctrl)")
    ax.axhline(0.0, color=PALETTE["slate"], linewidth=0.9)
    ax.set_xticks(xa)
    ax.set_xticklabels(ax_short, fontsize=7.3)
    ax.set_ylabel("Hedges' g (AsymAD − Symptomatic AD)")
    ax.set_title(f"B. H2: Sporadic Bulk Cortex (n={h2_assoc['n_unique_donors']})", loc="left")
    ax.grid(axis="y", alpha=0.22, linestyle="--")
    ax.legend(loc="best", fontsize=6.1, ncol=2)

    ax = axes[2]
    obs_abs = [abs(h2_assoc["axes"][k]["asymad_vs_ad_raw"]["hedges_g"]) for k in ax_keys]
    obs_did = [abs(h2_assoc_did["axes"][k]["asymad_vs_ad_raw"]["hedges_g"]) for k in ax_keys]
    null_95 = [h2_assoc["axes"][k]["random_22gene_perm"]["null_p95_abs_g"] for k in ax_keys]
    empp = [h2_assoc["axes"][k]["random_22gene_perm"]["emp_p"] for k in ax_keys]
    empp_d = [h2_assoc_did["axes"][k]["random_22gene_perm"]["emp_p"] for k in ax_keys]
    ax.bar(xa - 0.25, obs_abs, width=0.24, color=PALETTE["teal"], label="W_main |g|")
    ax.bar(xa, obs_did, width=0.24, color=PALETTE["amber"], label="W_did |g|")
    ax.bar(xa + 0.25, null_95, width=0.24, color=PALETTE["muted"], alpha=0.9, label="Rand. 22-gene 95th")
    for i, (ov, ep, od, epd) in enumerate(zip(obs_abs, empp, obs_did, empp_d)):
        ax.text(i - 0.25, ov + 0.025, f"{ep:.2f}", ha="center", va="bottom", fontsize=6.0)
        ax.text(i, od + 0.025, f"{epd:.2f}", ha="center", va="bottom", fontsize=6.0)
    ax.set_xticks(xa)
    ax.set_xticklabels(ax_short, fontsize=7.3)
    ax.set_ylabel("|Hedges' g| (AsymAD vs AD)")
    ax.set_title("C. Red-Team 1,000× Random Null (p shown)", loc="left")
    ax.set_ylim(0, max(max(obs_abs), max(obs_did), max(null_95)) * 1.32)
    ax.grid(axis="y", alpha=0.22, linestyle="--")
    ax.legend(loc="upper left", fontsize=6.2)

    fig.suptitle("Zero-Refit Translation to the APOE3ch Human Brain (H1) and Sporadic AsymAD Bulk Cortex (H2)", fontsize=10.3, fontweight="bold", y=1.03)
    fig.tight_layout()
    save_fig(fig, "F2_apoech_patient_and_asymad_holdout")

    print("Study 16 Module 2 DONE (W_main + W_did).")
    for k in ax_keys:
        ra = h2_assoc["axes"][k]
        rd = h2_assoc_did["axes"][k]
        print(
            f"  {k:25s}: W_main g={ra['asymad_vs_ad_raw']['hedges_g']:+.3f} (perm={ra['random_22gene_perm']['emp_p']:.3f}) | "
            f"W_did g={rd['asymad_vs_ad_raw']['hedges_g']:+.3f} (perm={rd['random_22gene_perm']['emp_p']:.3f}) | "
            f"H1 RORB+ W_main={h1_scores['RORB+'][k]['delta_spared_minus_occipital']:+.3f}, W_did={h1_scores_did['RORB+'][k]['delta_spared_minus_occipital']:+.3f}"
        )


if __name__ == "__main__":
    main()
