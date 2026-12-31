"""Matched comparison of published test outcomes by pair, signal group and metric."""

from __future__ import annotations

import io
import subprocess
from typing import Dict

import matplotlib.pyplot as plt
import numpy as np
import openpyxl
import pandas as pd
from scipy import stats

from src.common import DATA, PALETTE, RESULTS, read_json, save_fig, setup_mpl, write_json


def _canon_pair(s: str) -> str:
    t = str(s).strip().upper()
    parts = [p.strip() for p in t.split("+") if p.strip() and p.strip() != "CTRL"]
    if len(parts) == 2:
        return "+".join(sorted(parts))
    return t


def _fetch_xlsx_sheet_df(url: str, sheet: str) -> pd.DataFrame:
    raw = subprocess.check_output(["curl", "-fsSL", "--retry", "3", "--max-time", "45", url])
    wb = openpyxl.load_workbook(io.BytesIO(raw), read_only=True, data_only=True)
    ws = wb[sheet]
    rows = list(ws.iter_rows(values_only=True))
    hdr = [str(c).strip() if c is not None else f"c{i}" for i, c in enumerate(rows[0])]
    return pd.DataFrame(rows[1:], columns=hdr)


MODELS = ("geneformer", "gears", "scbert", "uce", "scfoundation", "scgpt", "cpa")
ADDITIVE = "additive_model"
# Each gain is oriented so a positive number favors the candidate.
METRICS = {"pearson_delta": ("r2_delta", 1), "l2": ("l2", -1)}


def _holm(p_values):
    p = np.asarray(p_values, dtype=float)
    order = np.argsort(p)
    adjusted = np.empty_like(p)
    adjusted[order] = np.minimum(1, np.maximum.accumulate(p[order] * np.arange(len(p), 0, -1)))
    return adjusted


def _stratify(scores, signal):
    """Use a common set of complete pair/seed rows, then weight pairs equally."""
    keys = [ADDITIVE, *MODELS]
    wide = scores.pivot(index=["pair_canon", "seed"], columns="method",
                        values=[col for col, _ in METRICS.values()])
    wide = wide.loc[:, pd.MultiIndex.from_product([["r2_delta", "l2"], keys])]
    wide = wide.replace([np.inf, -np.inf], np.nan).dropna()
    wide = wide.loc[wide.index.get_level_values(0).isin(signal)]
    paired = wide.groupby(level=0).mean()
    snr = pd.Series(signal).reindex(paired.index)
    if not np.isfinite(snr).all() or len(snr) == 0:
        raise ValueError("Invalid pair signal")
    median = float(snr.median())
    high = snr >= median
    if min(high.sum(), (~high).sum()) < 2:
        raise ValueError("Each signal group needs multiple matched pairs")
    rows = pd.DataFrame({"n_seeds": wide.groupby(level=0).size(), "signal": snr, "high": high})
    comparison = {}
    tests = []
    for metric, (col, sign) in METRICS.items():
        scores_by_pair = paired[col]
        base = scores_by_pair[ADDITIVE]
        for name in keys:
            rows[f"{metric}_{name}"] = scores_by_pair[name]
        models = {}
        for name in MODELS:
            gain = sign * (scores_by_pair[name] - base)
            low, hi = gain[~high], gain[high]
            # This tests the group difference directly. The within-high
            # one-sample test answers a distinct question.
            contrast = stats.ttest_ind(hi, low, equal_var=False)
            ci = contrast.confidence_interval()
            model = {
                "mean": scores_by_pair[name].mean(),
                "all_gain": gain.mean(), "low_gain": low.mean(), "high_gain": hi.mean(),
                "low_wins": (low > 0).sum(), "high_wins": (hi > 0).sum(),
                "high_ties": (hi == 0).sum(),
                "high_vs_zero_p": stats.ttest_1samp(hi, 0).pvalue,
                "high_minus_low": hi.mean() - low.mean(),
                "high_minus_low_ci95": [ci.low, ci.high],
                "high_minus_low_p": contrast.pvalue,
            }
            models[name] = model
            tests.append(model)
        comparison[metric] = {"baseline_mean": base.mean(), "models": models}
    for model, p in zip(tests, _holm([m["high_minus_low_p"] for m in tests])):
        model["high_minus_low_holm_p"] = p
    return {
        "n_norman_matched_doubles_with_snr": len(snr),
        "n_matched_pair_seeds": len(wide),
        "n_low": (~high).sum(), "n_high": high.sum(),
        "norman_snr_median_split": median,
        "gain_convention": "Pearson delta: model minus additive. L2: additive minus model.",
        "inference": "Two-sided Welch tests of high minus low gain. Holm across all 14. Exploratory, pairs may share genes.",
        "matched_metrics": comparison,
    }, rows


def main() -> None:
    base_s3 = "https://pmc-oa-opendata.s3.amazonaws.com/PMC12328236.1"
    print("Fetching Ahlmann-Eltze et al. (Nature Methods 2025) MOESM3 & MOESM4...")
    df_n = _fetch_xlsx_sheet_df(f"{base_s3}/41592_2025_2772_MOESM3_ESM.xlsx", "Panel A")
    df_a = _fetch_xlsx_sheet_df(f"{base_s3}/41592_2025_2772_MOESM4_ESM.xlsx", "Panel A")

    print(f"  MOESM3 Panel A shape={df_n.shape}, datasets={df_n['dataset_name'].unique().tolist()}, methods={sorted(df_n['method'].dropna().unique().tolist())}")
    print(f"  MOESM4 Panel A shape={df_a.shape}, datasets={df_a['dataset_name'].unique().tolist()}, methods={sorted(df_a['method'].dropna().unique().tolist())}")

    # Filter strictly to held-out TEST rows
    df_n_te = df_n[df_n["train"].astype(str).str.lower() == "test"].copy()
    df_a_te = df_a[df_a["train"].astype(str).str.lower() == "test"].copy()
    for d in (df_n_te, df_a_te):
        d["r2_delta"] = pd.to_numeric(d["r2_delta"], errors="coerce")
        d["l2"] = pd.to_numeric(d["l2"], errors="coerce")
        d["r2"] = pd.to_numeric(d["r2"], errors="coerce")

    # Summary table per dataset x method
    def _summarize(df_sub: pd.DataFrame) -> Dict[str, Dict[str, float]]:
        res = {}
        for m, grp in df_sub.groupby("method"):
            g = grp.dropna(subset=["r2_delta", "l2"])
            if len(g) == 0:
                continue
            res[str(m)] = {
                "n_rows": int(len(g)),
                "n_perts": int(g["perturbation"].nunique()),
                "mean_r2_delta": float(g["r2_delta"].mean()),
                "median_r2_delta": float(g["r2_delta"].median()),
                "mean_l2": float(g["l2"].mean()),
                "mean_r2": float(g["r2"].mean()) if g["r2"].notna().any() else 0.0,
            }
        return res

    norman_methods = _summarize(df_n_te)
    other_ds = {}
    for ds_name, grp in df_a_te.groupby("dataset_name"):
        other_ds[str(ds_name)] = _summarize(grp)

    # Cross-match Norman 2019 double perturbations against OUR Module 2 per-pair Theorem 2 SNR!
    dn = np.load(DATA / "norman2019_summary.npz", allow_pickle=True)
    perts = [str(x) for x in dn["perts"]]
    p2i = {p: i for i, p in enumerate(perts)}
    lmean = dn["log_mean"].astype(float)
    lvar = dn["log_var"].astype(float)
    counts = dn["counts"].astype(float)
    ci = p2i["ctrl"]
    mu0, v0, m0 = lmean[ci], lvar[ci], counts[ci]

    snr_by_pair: Dict[str, float] = {}
    for p in perts:
        if p.count("+") != 1:
            continue
        a, b = p.split("+")
        if a not in p2i or b not in p2i:
            continue
        ia, ib, iab = p2i[a], p2i[b], p2i[p]
        epi = (lmean[iab] - mu0) - (lmean[ia] - mu0) - (lmean[ib] - mu0)
        vv = lvar[iab] / max(counts[iab], 1.0) + lvar[ia] / max(counts[ia], 1.0) + lvar[ib] / max(counts[ib], 1.0) + v0 / max(m0, 1.0)
        snr_by_pair[_canon_pair(p)] = float(np.sum(epi ** 2) / max(float(np.sum(vv)), 1e-12))

    # Build per-pair average across seeds for each method in Norman test set
    df_n_te["pair_canon"] = df_n_te["perturbation"].map(_canon_pair)
    audit, pair_table = _stratify(df_n_te, snr_by_pair)
    pair_table.to_csv(DATA / "norman_matched_benchmark.csv", float_format="%.15g")

    # Save compact audit JSON
    m5 = read_json(RESULTS / "module5_multimodal_priors.json")
    out = {
        "source": "Ahlmann-Eltze, Huber & Anders (Nature Methods 2025), PMC12328236 MOESM3 & MOESM4",
        "additive_baseline_key": ADDITIVE,
        "norman_methods_summary": norman_methods,
        "other_datasets_summary": other_ds,
        **audit,
    }
    write_json(RESULTS / "module6_foundation_models_audit.json", out)
    # Also save compact reference extract in data/
    write_json(DATA / "ahlmann_eltze_2025_summary.json", {"norman": norman_methods, "other": other_ds})

    # ---------- FIGURE F6: Uniting Module 5 (Multimodal Priors) + Module 6 (Published Deep Models) ----------
    setup_mpl()
    fig, axes = plt.subplots(1, 3, figsize=(13.2, 4.25))

    # Panel A: Module 5 STRING + Reactome LOOCV ceiling vs RNA-only
    ax = axes[0]
    lc = m5["loocv_oracle_comparison"]
    p_labs = ["Priors Only\n(STRING+React.)", "RNA Only\n(Sym² r=6)", "RNA + Priors\n(best λ)"]
    p_vals = [
        lc["priors_only_string_reactome"]["mse_reduction_pct"],
        lc["rna_only_sym2_r6"]["mse_reduction_pct"],
        lc["rna_plus_priors_best"]["mse_reduction_pct"],
    ]
    p_cols = [PALETTE["amber"], PALETTE["teal"], PALETTE["indigo"]]
    ax.bar(np.arange(3), p_vals, width=0.58, color=p_cols, alpha=0.9)
    ax.axhline(0.0, color="#0f172a", linewidth=0.9)
    for i, v in enumerate(p_vals):
        off = 0.8 if v >= 0 else -0.8
        va = "bottom" if v >= 0 else "top"
        ax.text(i, v + off, f"{v:+.1f}%", ha="center", va=va, fontsize=7.0, fontweight="bold")
    ax.set_xticks(np.arange(3))
    ax.set_xticklabels(p_labs, fontsize=7.0)
    ax.set_ylabel("LOOCV epistasis MSE reduction (%)")
    ax.set_ylim(min(min(p_vals), -2) - 4, max(p_vals) + 10)
    ax.set_title("A. Leave-one-pair-out comparison", loc="left")
    ax.text(
        0.5, 0.96,
        f"Δ(RNA+Priors − RNA) = {lc['delta_mse_red_best_pp']:+.2f} pp\nRemaining error: {lc['remaining_off_manifold_pct']:.1f}%",
        transform=ax.transAxes, ha="center", va="top", fontsize=6.0,
        bbox=dict(boxstyle="round,pad=0.22", facecolor="#f8fafc", edgecolor="#cbd5e1"),
    )
    ax.grid(axis="y", alpha=0.22, linestyle="--")

    # Keep the metrics in their own units. Both panels favor the model to the right.
    for ax, metric, title, xlabel in [
        (axes[1], "pearson_delta", "B. Pearson delta", "Model − additive"),
        (axes[2], "l2", "C. L2 distance", "Additive − model"),
    ]:
        results = audit["matched_metrics"][metric]["models"]
        y = np.arange(len(MODELS))
        for key, offset, color in [("low", -0.15, "sky"), ("high", 0.15, "crimson")]:
            ax.scatter([results[name][key + "_gain"] for name in MODELS], y + offset,
                       s=24, color=PALETTE[color], label=key.title() + " signal", zorder=3)
        ax.axvline(0, color=PALETTE["navy"], lw=1)
        ax.set_yticks(y, labels=MODELS)
        ax.invert_yaxis()
        ax.set_title(title, loc="left")
        ax.set_xlabel(xlabel + " (mean gain)")
        ax.grid(axis="x", alpha=0.25)
        ax.legend(loc="upper center", bbox_to_anchor=(0.5, -0.14), ncols=2, fontsize=7)
    fig.suptitle("Norman benchmark     |     Mean gains relative to the additive baseline",
                 fontsize=10.4, fontweight="bold", y=1.03)
    fig.tight_layout()
    save_fig(fig, "F6_multimodal_priors_and_foundation_models")
    print(f"Module 6: {len(pair_table)} matched pairs, {audit['n_high']} high signal.")
    for metric, summary in audit["matched_metrics"].items():
        print(f"  {metric}: matched baseline {summary['baseline_mean']:.4f}")
        for k, v in summary["models"].items():
            print(f"    {k:13} low={v['low_gain']:+.4f} high={v['high_gain']:+.4f} "
                  f"wins={v['high_wins']} contrast p={v['high_minus_low_p']:.4f} "
                  f"Holm={v['high_minus_low_holm_p']:.4f}")


if __name__ == "__main__":
    main()
