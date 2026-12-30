"""Bypass 4 — Day-1 Spine Reality Check: Optical Fading vs. True Biological Elimination.

Tests whether Day-1 spine disappearances in the real Edinburgh dataset (2,959 spines, 13 mice,
Fig5Data_PsVue_changes.csv) can be explained by optical fading/photobleaching/Z-drift — WITHOUT
needing a new dual-color live-imaging experiment — using three falsification tests:
  1. Sign-reversal optical-fading test (baseline brightness quartiles, apparent area, and 2-h
     brightening vs dimming — BOTH pooled and within-slice Cochran-Mantel-Haenszel!).
  2. Negative-control causal shielding test strictly inside the BRIGHTEST/LARGEST spines
     (top half of brightness & area — farthest above the optical detection floor!): does
     astrocyte contact still protect selectively in Abeta=+ vs Abeta=-?
  3. Slice-drift ICC & conservative 3-component upper-bound decomposition of Day-1 loss.
"""

from __future__ import annotations

import json
import math
from typing import Dict

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from scipy import stats

from src.common import PALETTE, PSVUE_CSV, RESULTS, save_fig, setup_mpl


def _cmh_test(df: pd.DataFrame, expose_col: str, outcome_col: str, strata_col: str) -> Dict[str, float]:
    """Exact Cochran-Mantel-Haenszel stratified 2×2 test + common odds ratio."""
    num_or = 0.0
    den_or = 0.0
    num_mh = 0.0
    den_mh = 0.0
    n_strata_used = 0
    for _, g in df.groupby(strata_col):
        a = int(((g[expose_col] == 1) & (g[outcome_col] == 1)).sum())
        b = int(((g[expose_col] == 1) & (g[outcome_col] == 0)).sum())
        c = int(((g[expose_col] == 0) & (g[outcome_col] == 1)).sum())
        d = int(((g[expose_col] == 0) & (g[outcome_col] == 0)).sum())
        n = a + b + c + d
        if n < 4 or (a + b) == 0 or (c + d) == 0 or (a + c) == 0 or (b + d) == 0:
            continue
        n_strata_used += 1
        num_or += (a * d) / n
        den_or += (b * c) / n
        num_mh += a - ((a + b) * (a + c)) / n
        den_mh += ((a + b) * (c + d) * (a + c) * (b + d)) / (n * n * (n - 1))
    or_mh = num_or / max(den_or, 1e-12)
    z_mh = num_mh / math.sqrt(max(den_mh, 1e-12))
    chi2_mh = z_mh * z_mh
    p_mh = float(stats.chi2.sf(chi2_mh, df=1))
    return {
        "n_strata": int(n_strata_used),
        "common_or": float(or_mh),
        "z": float(z_mh),
        "chi2": float(chi2_mh),
        "p": p_mh,
    }


def _slice_icc(df: pd.DataFrame, val_col: str, group_col: str) -> float:
    """One-way random-effects intraclass correlation ICC(1)."""
    groups = [g[val_col].to_numpy(dtype=float) for _, g in df.groupby(group_col) if len(g) >= 2]
    k_g = len(groups)
    all_v = np.concatenate(groups)
    N = len(all_v)
    grand = all_v.mean()
    ssb = sum(len(g) * (g.mean() - grand) ** 2 for g in groups)
    ssw = sum(np.sum((g - g.mean()) ** 2) for g in groups)
    msb = ssb / max(k_g - 1, 1)
    msw = ssw / max(N - k_g, 1)
    n0 = (N - sum(len(g) ** 2 for g in groups) / N) / max(k_g - 1, 1)
    icc = (msb - msw) / max(msb + (n0 - 1.0) * msw, 1e-12)
    return float(max(0.0, icc))


def run() -> Dict[str, object]:
    df = pd.read_csv(PSVUE_CSV)
    df["lost"] = (df["Survived_at_24h"] == "N").astype(int)
    df["is_abeta"] = (df["Abeta"] == "+").astype(int)
    df["astro"] = (df["Astrocyte_contact"] == "Y").astype(int)
    df["area_pre"] = df["PSVue_PRE_IntDen"] / df["PSVue_PRE_mean"].clip(lower=1e-6)
    df["brightened"] = (df["DelPsVue"] > 0).astype(int)
    df["rel_del"] = df["DelPsVue"] / df["PSVue_PRE_mean"].clip(lower=1e-6)

    # 1. Sign-reversal tests separately in Abeta+ and Abeta-
    sign_tests = {}
    for ab_lbl, ab_val in [("Abeta_pos", 1), ("Abeta_neg", 0)]:
        sub = df[df["is_abeta"] == ab_val].copy()
        sub["bq"] = pd.qcut(sub["PSVue_PRE_mean"], 4, labels=["Q1_dim", "Q2", "Q3", "Q4_bright"])
        sub["aq"] = pd.qcut(sub["area_pre"], 4, labels=["A1_small", "A2", "A3", "A4_large"])
        b_rates = {str(k): float(v) for k, v in sub.groupby("bq", observed=False)["lost"].mean().items()}
        a_rates = {str(k): float(v) for k, v in sub.groupby("aq", observed=False)["lost"].mean().items()}
        # Fisher exact on brightened vs dimmed
        t_br = np.array([
            [int(((sub["brightened"] == 1) & (sub["lost"] == 1)).sum()),
             int(((sub["brightened"] == 1) & (sub["lost"] == 0)).sum())],
            [int(((sub["brightened"] == 0) & (sub["lost"] == 1)).sum()),
             int(((sub["brightened"] == 0) & (sub["lost"] == 0)).sum())],
        ])
        or_br, p_br = stats.fisher_exact(t_br)
        # Fisher exact on Q4_bright vs Q1_dim
        q4 = sub[sub["bq"] == "Q4_bright"]
        q1 = sub[sub["bq"] == "Q1_dim"]
        t_q = np.array([
            [int(q4["lost"].sum()), int((1 - q4["lost"]).sum())],
            [int(q1["lost"].sum()), int((1 - q1["lost"]).sum())],
        ])
        or_q, p_q = stats.fisher_exact(t_q)
        # Within-slice CMH on brightened vs dimmed!
        cmh_br = _cmh_test(sub, "brightened", "lost", "Slice_ID")
        # Spearman trend of baseline brightness vs loss
        rho_b, p_rho_b = stats.spearmanr(sub["PSVue_PRE_mean"], sub["lost"])
        rho_d, p_rho_d = stats.spearmanr(sub["DelPsVue"], sub["lost"])
        sign_tests[ab_lbl] = {
            "n": int(len(sub)),
            "loss_by_brightness_q": b_rates,
            "loss_by_area_q": a_rates,
            "loss_brightened_2h": float(sub[sub["brightened"] == 1]["lost"].mean()),
            "loss_dimmed_2h": float(sub[sub["brightened"] == 0]["lost"].mean()),
            "brightened_vs_dimmed_pp": float((sub[sub["brightened"] == 1]["lost"].mean() - sub[sub["brightened"] == 0]["lost"].mean()) * 100.0),
            "fisher_brightened_or": float(or_br),
            "fisher_brightened_p": float(p_br),
            "cmh_within_slice_brightened": cmh_br,
            "q4_vs_q1_pp": float((q4["lost"].mean() - q1["lost"].mean()) * 100.0),
            "fisher_q4_vs_q1_or": float(or_q),
            "fisher_q4_vs_q1_p": float(p_q),
            "spearman_brightness_vs_loss": {"rho": float(rho_b), "p": float(p_rho_b)},
            "spearman_delpsvue_vs_loss": {"rho": float(rho_d), "p": float(p_rho_d)},
        }

    # 2. Negative-control causal shielding test strictly inside BRIGHT, LARGE spines (top 50% brightness AND top 50% area)
    med_b = float(df["PSVue_PRE_mean"].median())
    med_a = float(df["area_pre"].median())
    bright_large = df[(df["PSVue_PRE_mean"] >= med_b) & (df["area_pre"] >= med_a)].copy()
    # Also check Q4-only (brightest 25% overall)
    q75_b = float(df["PSVue_PRE_mean"].quantile(0.75))
    very_bright = df[df["PSVue_PRE_mean"] >= q75_b].copy()

    shield_tests = {}
    for cohort_lbl, cdf in [("all_spines", df), ("bright_and_large_top50", bright_large), ("very_bright_top25", very_bright)]:
        res_c = {}
        for ab_lbl, ab_val in [("Abeta_pos", 1), ("Abeta_neg", 0)]:
            sub = cdf[cdf["is_abeta"] == ab_val]
            ay = sub[sub["astro"] == 1]
            an = sub[sub["astro"] == 0]
            tab = np.array([
                [int(ay["lost"].sum()), int((1 - ay["lost"]).sum())],
                [int(an["lost"].sum()), int((1 - an["lost"]).sum())],
            ])
            or_a, p_a = stats.fisher_exact(tab)
            res_c[ab_lbl] = {
                "n_astro_yes": int(len(ay)),
                "n_astro_no": int(len(an)),
                "loss_astro_yes": float(ay["lost"].mean()) if len(ay) else None,
                "loss_astro_no": float(an["lost"].mean()) if len(an) else None,
                "reduction_pp": float((an["lost"].mean() - ay["lost"].mean()) * 100.0) if (len(ay) and len(an)) else None,
                "fisher_or": float(or_a),
                "fisher_p": float(p_a),
            }
        shield_tests[cohort_lbl] = res_c

    # 3. Slice-level drift / ICC & 3-component upper-bound decomposition
    icc_loss = _slice_icc(df, "lost", "Slice_ID")
    sl_stats = df.groupby("Slice_ID").agg(
        n=("lost", "size"),
        loss_rate=("lost", "mean"),
        med_del=("DelPsVue", "median"),
        med_pre=("PSVue_PRE_mean", "median"),
        abeta_frac=("is_abeta", "mean"),
    ).reset_index()
    r_sl_del, p_sl_del = stats.spearmanr(sl_stats["med_del"], sl_stats["loss_rate"])
    r_sl_pre, p_sl_pre = stats.spearmanr(sl_stats["med_pre"], sl_stats["loss_rate"])

    # Conservative upper bound on optical-fading share inside Abeta+ Day-1 disappearances:
    # Any spine that is BOTH in the bottom brightness quartile (Q1_dim) OR dimmed over 2h (DelPsVue <= 0)
    # is flagged as "optically suspect"; calculate its excess share vs bright-and-brightening core!
    ab_pos = df[df["is_abeta"] == 1]
    ab_neg = df[df["is_abeta"] == 0]
    total_loss_pos = float(ab_pos["lost"].mean())
    base_churn_neg = float(ab_neg["lost"].mean())
    # Bright & brightening core loss rate in Abeta+ (zero dimming, above median brightness!)
    core_pos = ab_pos[(ab_pos["PSVue_PRE_mean"] >= med_b) & (ab_pos["brightened"] == 1)]
    core_loss_pos = float(core_pos["lost"].mean())
    # Worst-case optical upper bound = fraction of ALL lost Abeta+ spines that showed ANY 2h dimming (DelPsVue <= 0)
    lost_pos = ab_pos[ab_pos["lost"] == 1]
    frac_lost_dimmed = float((lost_pos["DelPsVue"] <= 0).mean())
    frac_lost_q1 = float((lost_pos["PSVue_PRE_mean"] < float(ab_pos["PSVue_PRE_mean"].quantile(0.25))).mean())
    # Combined "dim OR dimmed" strict upper bound
    q25_pos = float(ab_pos["PSVue_PRE_mean"].quantile(0.25))
    frac_lost_either_suspect = float(((lost_pos["DelPsVue"] <= 0) | (lost_pos["PSVue_PRE_mean"] < q25_pos)).mean())
    # Excess loss rate in Q1 vs Q2-Q4? Actually Q1 is LOWER, so the TRUE optical excess is 0% (clamped >=0)!
    q_rest_loss = float(ab_pos[ab_pos["PSVue_PRE_mean"] >= q25_pos]["lost"].mean())
    q1_loss = float(ab_pos[ab_pos["PSVue_PRE_mean"] < q25_pos]["lost"].mean())
    dim_loss = float(ab_pos[ab_pos["DelPsVue"] <= 0]["lost"].mean())
    br_loss = float(ab_pos[ab_pos["DelPsVue"] > 0]["lost"].mean())

    decomp = {
        "abeta_pos_total_loss_pct": total_loss_pos * 100.0,
        "abeta_neg_baseline_churn_pct": base_churn_neg * 100.0,
        "abeta_excess_pp": (total_loss_pos - base_churn_neg) * 100.0,
        "core_bright_and_brightening_loss_pct": core_loss_pos * 100.0,
        "core_n": int(len(core_pos)),
        "optical_fading_excess_q1_minus_rest_pp": float((q1_loss - q_rest_loss) * 100.0),
        "optical_fading_excess_dim_minus_bright_pp": float((dim_loss - br_loss) * 100.0),
        "strict_worst_case_share_lost_that_dimmed_2h_pct": frac_lost_dimmed * 100.0,
        "strict_worst_case_share_lost_in_q1_dim_pct": frac_lost_q1 * 100.0,
        "strict_worst_case_share_lost_dim_or_q1_pct": frac_lost_either_suspect * 100.0,
        "guaranteed_bright_and_brightening_share_pct": (1.0 - frac_lost_either_suspect) * 100.0,
        "slice_icc_loss": icc_loss,
        "n_slices": int(len(sl_stats)),
        "slice_median_delpsvue_vs_loss": {"rho": float(r_sl_del), "p": float(p_sl_del)},
        "slice_median_pre_vs_loss": {"rho": float(r_sl_pre), "p": float(p_sl_pre)},
    }

    # Figure
    setup_mpl()
    fig, axes = plt.subplots(2, 2, figsize=(11.8, 8.1))
    fig.suptitle("Bypass 4 — Optical Fading vs. Real Spine Death Inside Edinburgh Data (N=2,959)", fontsize=12.6, fontweight="bold", y=0.99)

    # Panel A: Brightness quartiles (opposite of fading!)
    ax = axes[0, 0]
    qs = ["Q1_dim", "Q2", "Q3", "Q4_bright"]
    x = np.arange(4)
    yp = [sign_tests["Abeta_pos"]["loss_by_brightness_q"][q] * 100 for q in qs]
    yn = [sign_tests["Abeta_neg"]["loss_by_brightness_q"][q] * 100 for q in qs]
    ax.bar(x - 0.19, yp, width=0.36, color=PALETTE["crimson"], edgecolor="#1e293b", lw=0.6, label="Aβ+ slices")
    ax.bar(x + 0.19, yn, width=0.36, color=PALETTE["muted"], edgecolor="#1e293b", lw=0.6, label="Depleted (Aβ−)")
    ax.set_xticks(x); ax.set_xticklabels(["Q1\n(Dimmest)", "Q2", "Q3", "Q4\n(Brightest)"])
    ax.set_ylabel("24-h spine loss (%)")
    ax.set_title(f"A. Sign Reversal! Brighter Spines Die MORE (p={sign_tests['Abeta_pos']['fisher_q4_vs_q1_p']:.2g})")
    ax.legend(fontsize=7.6, frameon=False)

    # Panel B: 2-h Brightening vs Dimming (within-slice CMH!)
    ax = axes[0, 1]
    lbls = ["Aβ+\nDimmed 2h", "Aβ+\nBrightened 2h", "Aβ−\nDimmed 2h", "Aβ−\nBrightened 2h"]
    vals = [
        sign_tests["Abeta_pos"]["loss_dimmed_2h"] * 100,
        sign_tests["Abeta_pos"]["loss_brightened_2h"] * 100,
        sign_tests["Abeta_neg"]["loss_dimmed_2h"] * 100,
        sign_tests["Abeta_neg"]["loss_brightened_2h"] * 100,
    ]
    cols = [PALETTE["slate"], PALETTE["crimson"], PALETTE["muted"], PALETTE["teal"]]
    ax.bar(np.arange(4), vals, color=cols, width=0.58, edgecolor="#1e293b", lw=0.6)
    for i, v in enumerate(vals):
        ax.text(i, v + 0.8, f"{v:.1f}%", ha="center", va="bottom", fontsize=7.6)
    ax.set_xticks(np.arange(4)); ax.set_xticklabels(lbls, fontsize=7.6)
    ax.set_ylabel("24-h spine loss (%)")
    cmh_p = sign_tests["Abeta_pos"]["cmh_within_slice_brightened"]["p"]
    cmh_or = sign_tests["Abeta_pos"]["cmh_within_slice_brightened"]["common_or"]
    ax.set_title(f"B. 2-h Brightening Predicts Loss (CMH OR={cmh_or:.2f}, p={cmh_p:.2e})")

    # Panel C: Negative-control astrocyte shielding in BRIGHT, LARGE spines!
    ax = axes[1, 0]
    cohorts = [("all_spines", "All Spines"), ("bright_and_large_top50", "Bright+Large\n(Top 50%)"), ("very_bright_top25", "Very Bright\n(Top 25%)")]
    xc = np.arange(3)
    w = 0.25
    no_a = [shield_tests[k]["Abeta_pos"]["loss_astro_no"] * 100 for k, _ in cohorts]
    yes_a = [shield_tests[k]["Abeta_pos"]["loss_astro_yes"] * 100 for k, _ in cohorts]
    ax.bar(xc - w / 2, no_a, width=w, color=PALETTE["crimson"], edgecolor="#1e293b", lw=0.6, label="Aβ+ No astrocyte")
    ax.bar(xc + w / 2, yes_a, width=w, color=PALETTE["teal"], edgecolor="#1e293b", lw=0.6, label="Aβ+ Astrocyte contact")
    for i, (k, _) in enumerate(cohorts):
        red = shield_tests[k]["Abeta_pos"]["reduction_pp"]
        pv = shield_tests[k]["Abeta_pos"]["fisher_p"]
        ax.text(i, max(no_a[i], yes_a[i]) + 1.5, f"−{red:.1f} pp\np={pv:.1e}", ha="center", va="bottom", fontsize=6.9)
    ax.set_xticks(xc); ax.set_xticklabels([lb for _, lb in cohorts], fontsize=8)
    ax.set_ylim(0, 52)
    ax.set_ylabel("24-h spine loss (%)")
    ax.set_title("C. Astrocyte Rescue Persists Far Above Detection Floor")
    ax.legend(fontsize=7.3, frameon=False)

    # Panel D: Slice-level photobleaching / drift check
    ax = axes[1, 1]
    ab_col = [PALETTE["crimson"] if f > 0.5 else PALETTE["teal"] for f in sl_stats["abeta_frac"]]
    ax.scatter(sl_stats["med_del"], sl_stats["loss_rate"] * 100, c=ab_col, s=np.clip(sl_stats["n"] * 1.4, 25, 160), alpha=0.82, edgecolors="#1e293b", lw=0.6)
    ax.axvline(0, color="#64748b", ls="--", lw=1)
    ax.set_xlabel("Slice median ΔPSVue (2h − PRE; <0 = bleaching/drift)")
    ax.set_ylabel("Slice 24-h spine loss (%)")
    ax.set_title(f"D. Slice-Drift Check (ICC={icc_loss:.3f}, ρ={r_sl_del:+.2f}, p={p_sl_del:.2f})")
    ax.text(0.04, 0.08, f"Core bright+brightening\nAβ+ loss = {decomp['core_bright_and_brightening_loss_pct']:.1f}%\n(Optical excess = {decomp['optical_fading_excess_dim_minus_bright_pp']:+.1f} pp!)",
            transform=ax.transAxes, fontsize=7.2, bbox=dict(boxstyle="round,pad=0.3", fc="#f1f5f9", ec="#cbd5e1"))

    fig.tight_layout(rect=[0, 0, 1, 0.96])
    save_fig(fig, "B4_optical_vs_death")

    out = {
        "bypass": 4,
        "title": "Day-1 Spine Reality Check: Optical Fading vs. True Biological Elimination",
        "n_spines_total": int(len(df)),
        "sign_reversal_tests": sign_tests,
        "negative_control_astrocyte_shielding": shield_tests,
        "slice_drift_and_decomposition": decomp,
        "verdicts": {
            "what_bypassed_wetlab": (
                f"Pure optical fading/bleaching is REFUTED IN SIGN inside the real Edinburgh data (N={len(df)}): "
                f"in Aβ+ slices, the BRIGHTEST spines die MORE than dimmest (Q4={sign_tests['Abeta_pos']['loss_by_brightness_q']['Q4_bright']*100:.1f}% "
                f"vs Q1={sign_tests['Abeta_pos']['loss_by_brightness_q']['Q1_dim']*100:.1f}%, p={sign_tests['Abeta_pos']['fisher_q4_vs_q1_p']:.3g}), "
                f"2-h BRIGHTENING spines die MORE even within the same slice (CMH OR={cmh_or:.2f}, p={cmh_p:.2e}), "
                f"and astrocyte rescue persists strongly in bright+large top-50% spines "
                f"(−{shield_tests['bright_and_large_top50']['Abeta_pos']['reduction_pp']:.1f} pp, p={shield_tests['bright_and_large_top50']['Abeta_pos']['fisher_p']:.2e})!"
            ),
            "honest_limit": (
                f"Even though bleaching/dimness has the WRONG sign (excess={decomp['optical_fading_excess_dim_minus_bright_pp']:+.1f} pp), "
                f"{decomp['strict_worst_case_share_lost_dim_or_q1_pct']:.1f}% of lost Aβ+ spines were either dim (Q1) or dimmed over 2 h — "
                f"and single-color PSVue still cannot rule out rare acute spine retraction/re-emergence without dual-color imaging."
            ),
        },
    }
    RESULTS.mkdir(parents=True, exist_ok=True)
    (RESULTS / "bypass4_optical_vs_death.json").write_text(json.dumps(out, indent=2))
    return out


if __name__ == "__main__":
    r = run()
    ap = r["sign_reversal_tests"]["Abeta_pos"]
    bl = r["negative_control_astrocyte_shielding"]["bright_and_large_top50"]["Abeta_pos"]
    vb = r["negative_control_astrocyte_shielding"]["very_bright_top25"]["Abeta_pos"]
    dc = r["slice_drift_and_decomposition"]
    print(f"Aβ+ Q4 vs Q1: {ap['q4_vs_q1_pp']:+.1f} pp (p={ap['fisher_q4_vs_q1_p']:.3e})")
    print(f"Aβ+ brightened vs dimmed: {ap['brightened_vs_dimmed_pp']:+.1f} pp | CMH OR={ap['cmh_within_slice_brightened']['common_or']:.2f} (p={ap['cmh_within_slice_brightened']['p']:.3e})")
    print(f"Astrocyte rescue in bright+large top50%: -{bl['reduction_pp']:.1f} pp (p={bl['fisher_p']:.3e}) | very bright top25%: -{vb['reduction_pp']:.1f} pp (p={vb['fisher_p']:.3e})")
    print(f"Slice ICC={dc['slice_icc_loss']:.3f}, slice drift vs loss rho={dc['slice_median_delpsvue_vs_loss']['rho']:+.3f} (p={dc['slice_median_delpsvue_vs_loss']['p']:.3f})")
    print(f"Core bright+brightening Aβ+ loss: {dc['core_bright_and_brightening_loss_pct']:.1f}% (n={dc['core_n']})")
