"""Generate three publication-quality multi-panel figures for the Three Questions study.

Every panel visibly labels provenance:
  - OBSERVED (published summary)
  - DIGITIZED (FDA graph)
  - INFERRED (analytical bound)
  - SYNTHETIC (in silico digital brain model, not human data)
"""

from __future__ import annotations

import json
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

HERE = Path(__file__).resolve().parent
RESULTS = HERE / "results"
FIGS = HERE / "figures"

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "font.size": 8.8,
    "axes.titlesize": 9.8,
    "axes.titleweight": "bold",
    "axes.labelsize": 8.8,
    "legend.fontsize": 7.4,
    "axes.spines.top": False,
    "axes.spines.right": False,
    "savefig.dpi": 300,
})


def make_fig1(pa: dict) -> None:
    fig, axes = plt.subplots(1, 3, figsize=(14.5, 4.4))
    fig.suptitle(
        "Question A — Joint Memory–Tau Predictions, Equivalence Breaking & Model Recovery",
        fontsize=11.5, fontweight="bold", y=1.01,
    )

    # Panel A: fast / pulse / turnover equivalence during treatment vs post-withdrawal split
    ax = axes[0]
    puz = pa["fast_pulse_turnover_puzzle"]["series"]
    ms = np.array(puz["months"])
    ax.axvspan(18, 36, color="#f0f0f0", alpha=0.8, label="Post-withdrawal")
    ax.plot(ms, puz["fast_B"], lw=2.2, color="#1f77b4", label="Clinical B(t): fast")
    ax.plot(ms, puz["pulse_B"], lw=1.6, ls="--", color="#d62728", label="Clinical B(t): pulse")
    ax.plot(ms, puz["turnover_B"], lw=1.6, ls=":", color="#2ca02c", label="Clinical B(t): turnover")
    ax.plot(ms, puz["pulse_tau"], lw=1.5, ls="-.", color="#ff7f0e", label="Tau gap: pulse (persists)")
    ax.plot(ms, puz["turnover_tau"], lw=1.5, ls="-.", color="#9467bd", label="State gap: turnover (decays)")
    ax.plot(ms, puz["fast_tau"], lw=1.3, color="#555555", alpha=0.8, label="Tau gap: fast (zero)")
    ax.axvline(18, color="#444444", lw=0.9, ls="--")
    ax.set_title("A. Same Clinical Curve, Different States\n[SYNTHETIC]")
    ax.set_xlabel("Months (treatment 0–18, off 18–36)")
    ax.set_ylabel("Normalized gap (units of B(18) / state)")
    ax.legend(loc="upper left", frameon=True, framealpha=0.9, ncol=1, fontsize=6.6)
    ax.set_ylim(-0.08, 2.05)

    # Panel B: CLARITY AD observed timing vs pure-cascade quadratic & linear caps
    ax = axes[1]
    tr = pa["timing_reconciliation"]
    vs = tr["nominal_vs_actual_week_bounds"]["FAS_plus_actual_week"]["visits"]
    ws = np.array([v["week"] for v in vs] + [79.0])
    fas = np.array([v["gap"] for v in vs] + [0.451])
    fda_v = tr["nominal_vs_actual_week_bounds"]["FDA_FAS_actual_week"]["visits"]
    fda = np.array([v["gap"] for v in fda_v] + [0.394])
    adas_norm = np.array(tr["adas_cog14_normalized"]) * 0.451
    grid = np.linspace(0, 79, 80)
    ax.fill_between(grid, 0, 0.451 * (grid / 79.0) ** 2, color="#d9ead3", alpha=0.65, label="Pure-cascade region (≤(w/79)²)")
    ax.plot(grid, 0.451 * (grid / 79.0) ** 2, color="#2ca02c", lw=1.8, ls="--", label="Cascade cap (w/79)²·B(79)")
    ax.plot(grid, 0.451 * (grid / 79.0), color="#7f7f7f", lw=1.3, ls=":", label="Linear rate cap (w/79)·B(79)")
    ax.plot(ws, fas, "o-", color="#1f77b4", lw=2.0, ms=5.5, label="CLARITY AD CDR-SB (FAS+)")
    ax.plot(ws, fda, "s--", color="#17becf", lw=1.5, ms=4.5, label="CLARITY AD CDR-SB (FDA FAS)")
    ax.plot(ws, adas_norm, "^-.", color="#d62728", lw=1.5, ms=4.8, label="ADAS-Cog14 (scaled to 0.451)")
    ax.set_title("B. CLARITY AD Timing vs Pure Cascade\n[OBSERVED + INFERRED BOUND]")
    ax.set_xlabel("Trial week")
    ax.set_ylabel("Placebo − Treatment gap (CDR-SB eq.)")
    ax.legend(loc="upper left", frameon=True, framealpha=0.9, fontsize=6.6)
    ax.set_xlim(0, 82)
    ax.set_ylim(-0.02, 0.52)

    # Panel C: Frozen-rule model-recovery accuracy across designs D1..D4
    ax = axes[2]
    cm = pa["confusion_matrix"]["designs"]
    labels = ["D1\n0/18m\nendpt", "D2\n0/6/18m\nmem+τ", "D3\nD2 +\n12m visit", "D4\nD2 +\nsyn. mark"]
    keys = ["D1_endpoint_only", "D2_0_6_18_mem_regtau", "D3_plus_extra_visit_12m", "D4_plus_synaptic_biomarker"]
    acc = [cm[k]["mean_in_class_accuracy"] * 100 for k in keys]
    und = [cm[k]["mean_in_class_undecided"] * 100 for k in keys]
    wrg = [cm[k]["mean_in_class_wrong"] * 100 for k in keys]
    chal = [cm[k]["mean_challenger_false_local_rate"] * 100 for k in keys]

    x = np.arange(len(labels))
    w = 0.54
    ax.bar(x, acc, w, color="#2ca02c", label="Correct mechanism")
    ax.bar(x, und, w, bottom=acc, color="#f0c808", label="Undecided (ΔBIC < 4)")
    ax.bar(x, wrg, w, bottom=np.array(acc) + np.array(und), color="#d62728", label="Wrong mechanism")
    ax.plot(x, chal, "ko--", lw=1.5, ms=5.5, label="Out-of-class false local (%)")
    for xi, ai in zip(x, acc):
        if ai >= 12:
            ax.text(xi, ai / 2, f"{ai:.0f}%", ha="center", va="center", color="white", fontweight="bold", fontsize=8)
        else:
            ax.text(xi, ai + 2.0, f"{ai:.0f}%", ha="center", va="bottom", color="#222222", fontweight="bold", fontsize=7.5)
    ax.set_xticks(x)
    ax.set_xticklabels(labels)
    ax.set_ylim(0, 108)
    ax.set_ylabel("Share of simulated trials (%)")
    ax.set_title("C. Recovery Accuracy (+Visit vs +Biomarker)\n[SYNTHETIC, 400 reps/model]")
    ax.legend(loc="upper center", bbox_to_anchor=(0.5, -0.22), ncol=2, frameon=True, fontsize=6.8)

    fig.tight_layout()
    fig.savefig(FIGS / "fig1_joint_memory_tau.png", bbox_inches="tight")
    fig.savefig(FIGS / "fig1_joint_memory_tau.pdf", bbox_inches="tight")
    plt.close(fig)


def make_fig2(pb: dict) -> None:
    fig, axes = plt.subplots(1, 3, figsize=(14.5, 4.4))
    fig.suptitle(
        "Question B — Clearance Timing, Benefit–Risk Trade-Off & TRAILBLAZER-ALZ 6 Check",
        fontsize=11.5, fontweight="bold", y=1.01,
    )

    # Panel A: Analytical static int u^2 Pareto frontier vs canonical curves
    ax = axes[0]
    p_rows = [r for r in pb["static_pareto_linear"] if r["feasible"]]
    rs = np.array([r["R_limit"] for r in p_rows])
    js = np.array([r["analytical_J"] for r in p_rows])
    j_num = np.array([r["numerical_J"] for r in p_rows])
    ax.axvspan(0.8, 1.0, color="#fddcdc", alpha=0.65, label="Infeasible (R < Q²)")
    ax.plot(rs, js, "-", color="#1f77b4", lw=2.2, label="Exact Euler–Lagrange J*(R)")
    ax.scatter(rs, j_num, s=28, color="#d62728", zorder=5, label="SLSQP numerical check")
    cc = pb["canonical_curves"]
    c_styles = [
        ("constant", "Constant", "o", "#555555"),
        ("early_front_loaded", "Early front-loaded", "D", "#ff7f0e"),
        ("gradual_ramp_up", "Gradual ramp-up", "^", "#2ca02c"),
        ("delayed_back_loaded", "Delayed back-loaded", "v", "#9467bd"),
    ]
    for k, lbl, mk, col in c_styles:
        ax.scatter([cc[k]["static_int_u2"]], [cc[k]["benefits"]["raw_linear_J"]],
                   s=55, marker=mk, color=col, edgecolor="black", linewidth=0.5, zorder=6, label=lbl)
    ax.set_xlim(0.8, 3.15)
    ax.set_ylim(0.15, 0.92)
    ax.set_xlabel("Static risk cost  ∫u(t)² dt  (normalized)")
    ax.set_ylabel("Linear benefit  ∫(1−t)u(t) dt")
    ax.set_title("A. Static Risk Favors Front-Loading\n[INFERRED ANALYTICAL + NUMERICAL]")
    ax.legend(loc="upper center", bbox_to_anchor=(0.5, -0.22), ncol=2, frameon=True, fontsize=6.4)

    # Panel B: Dynamic vascular-amyloid depletion + healing REVERSES optimum
    ax = axes[1]
    dp = pb["dynamic_profiles_for_plot"]
    cols = {
        "early_front_loaded": ("#d62728", "Early front-loaded"),
        "constant": ("#555555", "Constant"),
        "gradual_ramp_up": ("#2ca02c", "Gradual ramp-up"),
        "delayed_back_loaded": ("#9467bd", "Delayed back-loaded"),
    }
    for k, (col, lbl) in cols.items():
        d = dp[k]
        ax.plot(d["t"], d["V"], lw=2.1, color=col, label=f"{lbl} (peak={d['peak_V']:.3f})")
    ax.axhline(0.22, color="#222222", ls="--", lw=1.1, label="Hypothetical V_crit (0.22)")
    ax.set_xlabel("Normalized time t (0 → 1, equal total Q=1)")
    ax.set_ylabel("Vascular wall stress V(t)")
    ax.set_title("B. Vascular Healing Reverses Early Risk\n[SYNTHETIC BIOPHYSICAL MODEL]")
    ax.legend(loc="upper right", frameon=True, framealpha=0.9, fontsize=6.6)
    ax.set_ylim(0, 0.34)

    # Panel C: Observed TRAILBLAZER-ALZ 6 randomized arms (ARIA-E vs amyloid CL change)
    ax = axes[2]
    tb6 = pb["trailblazer_alz6_test"]["arms"]
    names = [a["arm"].replace("_", "\n") for a in tb6]
    x = np.arange(len(names))
    w = 0.25
    aria24 = [a["observed_ARIA_E_24w"] * 100 for a in tb6]
    aria76 = [a["observed_ARIA_E_76w"] * 100 for a in tb6]
    symp76 = [a["observed_symptomatic_ARIA_E_76w"] * 100 for a in tb6]
    ax.bar(x - w, aria24, w, color="#aec7e8", label="ARIA-E 24w (%)")
    ax.bar(x, aria76, w, color="#1f77b4", label="ARIA-E 76w (%)")
    ax.bar(x + w, symp76, w, color="#d62728", label="Sympt. ARIA-E 76w (%)")
    ax.set_xticks(x)
    ax.set_xticklabels(names, fontsize=7.6)
    ax.set_ylabel("Event frequency (%)")
    ax.set_ylim(0, 32)
    ax2 = ax.twinx()
    ax2.spines["top"].set_visible(False)
    cl24 = [abs(a["observed_amyloid_change_24w_CL"]) for a in tb6]
    cl76 = [abs(a["observed_amyloid_change_76w_CL"]) for a in tb6]
    ax2.plot(x, cl24, "o--", color="#ff7f0e", lw=1.6, ms=5, label="|ΔAmyloid| 24w (CL)")
    ax2.plot(x, cl76, "s-", color="#2ca02c", lw=1.6, ms=5, label="|ΔAmyloid| 76w (CL)")
    ax2.set_ylabel("Mean plaque reduction (CL)")
    ax2.set_ylim(30, 88)
    ax.set_title("C. TRAILBLAZER-ALZ 6 (N=843, no cog. data)\n[OBSERVED PUBLISHED SUMMARY]")
    lines1, labs1 = ax.get_legend_handles_labels()
    lines2, labs2 = ax2.get_legend_handles_labels()
    ax.legend(lines1 + lines2, labs1 + labs2, loc="upper center", bbox_to_anchor=(0.5, -0.22), ncol=2, fontsize=6.6)

    fig.tight_layout()
    fig.savefig(FIGS / "fig2_benefit_risk_tradeoff.png", bbox_inches="tight")
    fig.savefig(FIGS / "fig2_benefit_risk_tradeoff.pdf", bbox_inches="tight")
    plt.close(fig)


def make_fig3(pc: dict) -> None:
    fig, axes = plt.subplots(1, 3, figsize=(14.5, 4.4))
    fig.suptitle(
        "Question C — Matched A+T+ Brains Before Decline, Competing Mortality & Predictive Benchmarks",
        fontsize=11.5, fontweight="bold", y=1.01,
    )

    # Panel A: Three matched virtual brains (+ Typical + Confounder) showing pre-decline divergence
    ax = axes[0]
    mb = pc["matched_brains"]
    t = np.array(mb["t_years"])
    profs = mb["profiles"]
    pstyles = [
        ("Typical", "#7f7f7f", ":", "Typical A+T+ progressor"),
        ("Person_R", "#d62728", "-", "Person R: High reserve"),
        ("Person_G", "#2ca02c", "-", "Person G: Microglial resp."),
        ("Person_S", "#1f77b4", "--", "Person S: Slow syn. loss"),
        ("Person_D", "#9467bd", "-.", "Person D: Low co-path."),
    ]
    for key, col, ls, lbl in pstyles:
        ax.plot(t, profs[key]["cognition_PACC"], color=col, ls=ls, lw=1.9, label=lbl)
    ax.axhline(-0.5, color="#333333", lw=0.8, ls=":")
    ax.axvspan(0, 1.5, color="#e8f4f8", alpha=0.6, label="Pre-decline window")
    # Inset showing SV2A synaptic integrity diverging EARLY (before cognition!)
    ins = ax.inset_axes([0.08, 0.08, 0.44, 0.36])
    for key, col, ls, _ in pstyles[:4]:
        ins.plot(t, profs[key]["synaptic_integrity_SV2A"], color=col, ls=ls, lw=1.3)
    ins.set_xlim(0, 3.0)
    ins.set_ylim(0.55, 1.03)
    ins.set_title("SV2A (0–3 yr)", fontsize=6.8, pad=2)
    ins.tick_params(labelsize=6)
    ax.set_xlabel("Years from matched A+T+ baseline")
    ax.set_ylabel("Cognition (PACC z-score)")
    ax.set_title("A. Matched Brains Diverge in Synapses First\n[SYNTHETIC VIRTUAL BRAINS]")
    ax.legend(loc="upper center", bbox_to_anchor=(0.5, -0.22), ncol=2, fontsize=6.4)

    # Panel B: Competing mortality & naive KM bias (General cohort vs Age 90+)
    ax = axes[1]
    cr = pc["competing_risk_and_tipping_point"]
    gen = cr["general_cohort_cr"]
    old = cr["age_90plus_cr"]
    ax.plot(gen["grid"], gen["aj_imp"], color="#1f77b4", lw=2.0, label="Age 66–86: AJ impairment")
    ax.plot(gen["km_bins"], gen["naive_km_imp"], color="#1f77b4", ls="--", lw=1.3, label="Age 66–86: naive KM")
    ax.plot(old["grid"], old["aj_imp"], color="#d62728", lw=2.0, label="Age 90+: AJ impairment")
    ax.plot(old["km_bins"], old["naive_km_imp"], color="#d62728", ls="--", lw=1.5, label="Age 90+: naive KM (biased)")
    ax.plot(old["grid"], old["aj_death"], color="#333333", ls=":", lw=1.8, label="Age 90+: AJ death (competing)")
    ax.text(
        0.04, 0.92,
        f"Age 90+ gap>1.5y false\nresilience: {old['false_resilience_if_gap_gt_1_5yr']*100:.1f}%",
        transform=ax.transAxes, va="top", fontsize=7.0,
        bbox=dict(boxstyle="round,pad=0.3", fc="#fff8e1", ec="#c8a600", lw=0.7),
    )
    ax.set_xlabel("Follow-up years")
    ax.set_ylabel("Cumulative probability")
    ax.set_ylim(0, 0.85)
    ax.set_title("B. Competing Mortality & KM Bias\n[SYNTHETIC, NACC 90+ ANCHORED]")
    ax.legend(loc="upper center", bbox_to_anchor=(0.5, -0.22), ncol=2, fontsize=6.4)

    # Panel C: Strictly causal held-out R^2 benchmark (general vs age 90+)
    ax = axes[2]
    tbl = pc["biomarker_benchmark"]["table"]
    pick = [0, 1, 2, 4, 5, 8, 9, 12]
    rows = [tbl[i] for i in pick]
    short_names = [
        "Baseline", "+SV2A", "+YWHAG:NPTX2", "+Neurogranin",
        "+sTREM2", "+ΔSV2A", "+ΔYWHAG:NP", "+Dual Δ",
    ]
    y_pos = np.arange(len(short_names))
    r2_int = [r["held_out_internal"]["r2"] for r in rows]
    r2_90 = [r["age_90_plus"]["r2"] for r in rows]
    h = 0.36
    ax.barh(y_pos + h / 2, r2_int, h, color="#1f77b4", label="Held-out (66–86 yr)")
    ax.barh(y_pos - h / 2, r2_90, h, color="#ff7f0e", label="Age 90+ (co-pathology)")
    ax.set_yticks(y_pos)
    ax.set_yticklabels(short_names, fontsize=7.4)
    ax.set_xlabel("Out-of-sample R² (landmark t ≤ 1.5 yr; clipped ≥ −0.35)")
    ax.set_xlim(-0.35, 0.88)
    ax.axvline(0.0, color="#444444", lw=0.8)
    ax.invert_yaxis()
    ax.set_title("C. Causal Prediction Gain (Single vs Δ)\n[SYNTHETIC HELD-OUT BENCHMARK]")
    ax.legend(loc="upper center", bbox_to_anchor=(0.5, -0.22), ncol=2, frameon=True, fontsize=6.6)

    fig.tight_layout()
    fig.savefig(FIGS / "fig3_matched_brains_before_decline.png", bbox_inches="tight")
    fig.savefig(FIGS / "fig3_matched_brains_before_decline.pdf", bbox_inches="tight")
    plt.close(fig)


def main() -> None:
    FIGS.mkdir(parents=True, exist_ok=True)
    pa = json.loads((RESULTS / "part_a.json").read_text())
    pb = json.loads((RESULTS / "part_b.json").read_text())
    pc = json.loads((RESULTS / "part_c.json").read_text())
    make_fig1(pa)
    make_fig2(pb)
    make_fig3(pc)
    print("Generated fig1, fig2, fig3 (PNG + PDF) in", FIGS)


if __name__ == "__main__":
    main()
