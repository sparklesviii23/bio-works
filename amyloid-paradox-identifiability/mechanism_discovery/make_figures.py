"""Generate 4 publication-grade multi-panel figures for Mechanism Discovery Phase 2."""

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
    "font.size": 8.6,
    "axes.titlesize": 9.5,
    "axes.titleweight": "bold",
    "axes.labelsize": 8.5,
    "legend.fontsize": 7.1,
    "axes.spines.top": False,
    "axes.spines.right": False,
    "savefig.dpi": 300,
})


def make_fig1(dlbs: dict) -> None:
    fig, axes = plt.subplots(1, 3, figsize=(14.5, 4.3))
    fig.suptitle("Figure 1 — Real Human DLBS (ds004856) Held-Out Wave 3 Predictions & ENIGMA HCP Network Test", fontsize=11.0, fontweight="bold", y=1.01)

    # Panel A: Held-out Wave 3 R^2 across 3 real human outcomes
    ax = axes[0]
    tasks = dlbs["heldout_wave3_predictions"]["tasks"]
    tnames = ["Memory\n(LNS, n=34)", "Temporal Tau\n(SUVR, n=9)", "Cortical Thick.\n(MRI, n=31)"]
    tkeys = ["wave3_memory_composite", "wave3_temporal_tau_SUVR", "wave3_cortical_thickness_mm"]
    x = np.arange(3)
    w = 0.25
    m0 = [tasks[k]["models"]["M0_last_value"]["r2"] for k in tkeys]
    m2 = [tasks[k]["models"]["M2_longitudinal_reg"]["r2"] for k in tkeys]
    m3 = [tasks[k]["models"]["M3_cascade_model"]["r2"] for k in tkeys]
    ax.bar(x - w, m0, w, color="#7f7f7f", label="M0: Last value (W2)")
    ax.bar(x, m2, w, color="#1f77b4", label="M2: Longitudinal + A/WMH")
    ax.bar(x + w, m3, w, color="#2ca02c", label="M3: Cascade model")
    ax.set_xticks(x)
    ax.set_xticklabels(tnames)
    ax.set_ylim(0, 1.0)
    ax.set_ylabel("Held-out Wave 3 R²")
    ax.set_title("A. Real Human Held-Out Wave 3 R²\n[OBSERVED DLBS HUMAN]")
    ax.legend(loc="upper left", fontsize=6.8)

    # Panel B: ENIGMA HCP Connectome vs Nulls on DLBS W2->W3 regional tau
    ax = axes[1]
    net = dlbs["enigma_network_propagation"]["leave_one_region_out_r"]
    lbls = ["Local only", "ENIGMA SC", "ENIGMA FC", "Uniform\nglobal", "Rewired SC\nnull (mean)"]
    vals = [net["local_only"], net["ENIGMA_structural_SC"], net["ENIGMA_functional_FC"], net["uniform_global_mean"], net["rewired_SC_null_mean"]]
    cols = ["#555555", "#1f77b4", "#ff7f0e", "#2ca02c", "#d62728"]
    ax.bar(np.arange(len(lbls)), vals, color=cols, width=0.55)
    ax.axhline(net["rewired_SC_null_p95"], color="#d62728", ls="--", lw=1.2, label=f"Rewired 95th pct ({net['rewired_SC_null_p95']:.3f})")
    ax.set_xticks(np.arange(len(lbls)))
    ax.set_xticklabels(lbls, fontsize=7.4)
    ax.set_ylim(0, 0.44)
    ax.set_ylabel("Leave-one-region-out r (30 subj × 31 reg)")
    ax.set_title(f"B. ENIGMA Connectome vs Nulls (p={net['SC_vs_rewired_perm_p']:.3f})\n[OBSERVED DLBS + ENIGMA HCP]")
    ax.legend(loc="upper right", fontsize=6.8)

    # Panel C: DLBS real cohort overlap & A+T+ scarcity audit
    ax = axes[2]
    au = dlbs["audit"]
    cats = ["Total\nDLBS", "Paired\nW2-3 Mem", "Paired\nW2-3 MRI", "Paired\nW2-3 Tau", "W2 A+", "W2 A+T+", "W3 A+T+"]
    cnts = [
        au["n_participants_tsv"],
        au["longitudinal_overlap"]["paired_W2_W3_DMS12_memory"],
        au["longitudinal_overlap"]["paired_W2_W3_structural_MRI"],
        au["longitudinal_overlap"]["paired_W2_W3_tau_PET"],
        au["biomarker_positivity_counts"]["W2_A_plus"],
        au["biomarker_positivity_counts"]["W2_A_plus_T_plus"],
        au["biomarker_positivity_counts"]["W3_A_plus_T_plus"],
    ]
    bars = ax.bar(np.arange(len(cats)), cnts, color="#3b75af", width=0.6)
    for b, c in zip(bars, cnts):
        ax.text(b.get_x() + b.get_width() / 2, c + 8, str(c), ha="center", va="bottom", fontsize=7.5, fontweight="bold")
    ax.set_xticks(np.arange(len(cats)))
    ax.set_xticklabels(cats, fontsize=7.0)
    ax.set_ylim(0, 520)
    ax.set_ylabel("Participants (N)")
    ax.set_title("C. Real DLBS Overlap & A+T+ Scarcity\n[OBSERVED DLBS AUDIT]")

    fig.tight_layout()
    fig.savefig(FIGS / "fig1_dlbs_human_validation.png", bbox_inches="tight")
    fig.savefig(FIGS / "fig1_dlbs_human_validation.pdf", bbox_inches="tight")
    plt.close(fig)


def make_fig2(pa: dict) -> None:
    fig, axes = plt.subplots(1, 3, figsize=(14.5, 4.3))
    fig.suptitle("Figure 2 — Question A: Mayo PET Thresholds, Pathway Ablations & Corrected Model Recovery", fontsize=11.0, fontweight="bold", y=1.01)

    # Panel A: Mayo GAM SUVR by Braak stage (ERC vs SFG)
    ax = axes[0]
    m = pa["mayo_pet_autopsy"]
    erc = m["figure2_mean_gam_suvr_ERC_by_braak"]
    sfg = m["figure2_mean_gam_suvr_SFG_by_braak"]
    bs = sorted(set(erc.keys()) & set(sfg.keys()))
    ax.plot(bs, [erc[b] for b in bs], "o-", color="#d62728", lw=2.0, label="Entorhinal (ERC)")
    ax.plot(bs, [sfg[b] for b in bs], "s--", color="#1f77b4", lw=2.0, label="Superior Frontal (SFG)")
    ax.axhline(1.22, color="#444444", ls=":", lw=1.0, label="Typical positivity (~1.22)")
    ax.set_xlabel("Autopsy Braak Stage")
    ax.set_ylabel("GAM geometric mean Flortaucipir SUVR")
    ax.set_title("A. Mayo PET Floor: Frontal Flat Through Braak IV\n[OBSERVED MAYO GAM, N=248]")
    ax.legend(loc="upper left", fontsize=7.0)

    # Panel B: Paired pathway ablations (fixed vs refit RMSE)
    ax = axes[1]
    rows = pa["paired_pathway_ablations"]["rows"][:4]
    names = ["Sham\n(Full M4)", "No Aβ→Syn\n(M3a)", "No Aβ→Tau\n(M2a)", "Upstream\nOnly (M1)"]
    x = np.arange(len(names))
    w = 0.34
    ax.bar(x - w / 2, [r["fixed_withheld_m15_18_rmse"] for r in rows], w, color="#d62728", label="Fixed params (withheld m15-18)")
    ax.bar(x + w / 2, [r["refit_withheld_m15_18_rmse"] for r in rows], w, color="#1f77b4", label="Refit m3-12 (withheld m15-18)")
    ax.set_xticks(x)
    ax.set_xticklabels(names, fontsize=7.3)
    ax.set_ylabel("Withheld m15–18 RMSE (CDR-SB)")
    ax.set_title("B. Fixed vs Refit Pathway Ablations\n[SYNTHETIC TWIN CLONES]")
    ax.legend(loc="upper left", fontsize=6.8)

    # Panel C: Corrected independent-generator model recovery (separate modality multipliers)
    ax = axes[2]
    des = pa["corrected_model_recovery"]["designs"]
    keys = ["D1_endpoint_only", "D2_0_6_18_mem_regtau", "D3_plus_12m_visit", "D4_plus_synaptic_marker"]
    lbls = ["D1\nEndpt", "D2\n0/6/18m", "D3\n+12m", "D4\n+Syn"]
    acc = [des[k]["mean_accuracy"] * 100 for k in keys]
    und = [des[k]["mean_undecided"] * 100 for k in keys]
    wrg = [des[k]["mean_wrong"] * 100 for k in keys]
    x = np.arange(len(lbls))
    ax.bar(x, acc, 0.52, color="#2ca02c", label="Correct")
    ax.bar(x, und, 0.52, bottom=acc, color="#f0c808", label="Undecided")
    ax.bar(x, wrg, 0.52, bottom=np.array(acc) + np.array(und), color="#d62728", label="Wrong")
    for xi, ai in zip(x, acc):
        if ai >= 8:
            ax.text(xi, ai / 2, f"{ai:.0f}%", ha="center", va="center", color="white", fontweight="bold", fontsize=8)
    ax.set_xticks(x)
    ax.set_xticklabels(lbls)
    ax.set_ylim(0, 108)
    ax.set_ylabel("Simulated trials (%)")
    ax.set_title("C. Corrected Recovery (Separate Multipliers)\n[SYNTHETIC, ISSUE 2 FIXED]")
    ax.legend(loc="upper right", fontsize=6.8)

    fig.tight_layout()
    fig.savefig(FIGS / "fig2_mechanism_ablations_recovery.png", bbox_inches="tight")
    fig.savefig(FIGS / "fig2_mechanism_ablations_recovery.pdf", bbox_inches="tight")
    plt.close(fig)


def make_fig3(pb: dict) -> None:
    fig, axes = plt.subplots(1, 2, figsize=(12.2, 4.3))
    fig.suptitle("Figure 3 — Question B: Competing Vascular Models (Holdout) & Decision Regret", fontsize=11.0, fontweight="bold", y=1.01)

    # Panel A: Held-out arm vs held-out window RMSE across 5 vascular models
    ax = axes[0]
    cm = pb["competing_vascular_analysis"]["competing_models_holdout"]
    mkeys = list(cm.keys())
    mlbls = ["Healing\n(M1)", "CAA Frailty\n(no heal, M2)", "Cumulative\n(M3)", "Peak Rate\n(M4)", "Early Win.\n(M5)"]
    x = np.arange(len(mkeys))
    w = 0.34
    ax.bar(x - w / 2, [cm[k]["heldout_arm_dose_skipping_rmse"] for k in mkeys], w, color="#1f77b4", label="Held-out arm (dose_skipping)")
    ax.bar(x + w / 2, [cm[k]["heldout_w76_window_rmse"] for k in mkeys], w, color="#ff7f0e", label="Held-out window (52→76w)")
    ax.set_xticks(x)
    ax.set_xticklabels(mlbls, fontsize=7.6)
    ax.set_ylabel("Out-of-sample ARIA-E RMSE")
    ax.set_title("A. Five Competing Vascular Hypotheses\n[OBSERVED TRAILBLAZER-ALZ 6 HOLDOUT]")
    ax.legend(loc="upper right", fontsize=7.0)

    # Panel B: Decision regret across 4 true worlds
    ax = axes[1]
    reg = pb["competing_vascular_analysis"]["decision_regret_table"]
    wlbls = ["M1+Heal", "M2a+Heal", "M2b+Frailty", "M1+Cumul"]
    x = np.arange(len(reg))
    w = 0.25
    ax.bar(x - w, [r["regret_if_early"] for r in reg], w, color="#d62728", label="Choose Early front-loaded")
    ax.bar(x, [r["regret_if_constant"] for r in reg], w, color="#7f7f7f", label="Choose Constant")
    ax.bar(x + w, [r["regret_if_gradual"] for r in reg], w, color="#2ca02c", label="Choose Gradual ramp-up")
    ax.set_xticks(x)
    ax.set_xticklabels(wlbls)
    ax.set_ylabel("Utility regret (0 = optimal)")
    ax.set_title("B. Minimax Decision Regret Under Model Uncertainty\n[INFERRED DIMENSIONLESS OPTIMIZATION]")
    ax.legend(loc="upper left", fontsize=7.0)

    fig.tight_layout()
    fig.savefig(FIGS / "fig3_vascular_competing_regret.png", bbox_inches="tight")
    fig.savefig(FIGS / "fig3_vascular_competing_regret.pdf", bbox_inches="tight")
    plt.close(fig)


def make_fig4(pc: dict, pd: dict) -> None:
    fig, axes = plt.subplots(1, 3, figsize=(14.5, 4.3))
    fig.suptitle("Figure 4 — Question C & Synthesis: DLBS Visit-Hiding, Alive-at-Landmark R² & Quantitative VOI", fontsize=11.0, fontweight="bold", y=1.01)

    # Panel A: Real human DLBS visit-hiding vs prior synthetic near-death claim
    ax = axes[0]
    vh = pc["dlbs_real_human_resilience"]["artificial_visit_hiding_check"]
    lbls = ["DLBS All Ages\n(≥0.5 SD drop)", "DLBS Age 70+\n(≥0.5 SD drop)", "DLBS All Ages\n(≥1.0 SD drop)"]
    vals = [vh["pct_flipping_to_ge_0_5SD_decline_at_W3_all_ages"], vh["pct_age_70plus_flipping_ge_0_5SD_at_W3"], vh["pct_flipping_to_ge_1_0SD_decline_at_W3_all_ages"]]
    bars = ax.bar(np.arange(3), vals, color=["#1f77b4", "#d62728", "#ff7f0e"], width=0.52)
    for b, v in zip(bars, vals):
        ax.text(b.get_x() + b.get_width() / 2, v + 1.5, f"{v:.1f}%", ha="center", va="bottom", fontweight="bold", fontsize=8)
    ax.set_xticks(np.arange(3))
    ax.set_xticklabels(lbls, fontsize=7.4)
    ax.set_ylim(0, 65)
    ax.set_ylabel("W1→W2 'stable' flipping to decline at W3 (%)")
    ax.set_title("A. Real Human Visit-Hiding in DLBS\n[OBSERVED DLBS, N=201 3-WAVE]")

    # Panel B: Corrected alive-at-landmark R^2 + reversed-noise check
    ax = axes[1]
    ar = pc["virtual_exchanges_and_corrected_benchmark"]["alive_at_landmark_R2"]
    keys = ["Baseline", "+Delta_SV2A", "+Delta_YWHAG_NPTX2", "+Noisy_YWHAG_reversed_check"]
    lbls = ["Baseline", "+ΔSV2A", "+ΔYWHAG:NP", "+Noisy YWHAG\n(reversed)"]
    x = np.arange(len(keys))
    w = 0.34
    ax.bar(x - w / 2, [ar[k]["age_66_86_alive"] for k in keys], w, color="#1f77b4", label="Age 66–86 (alive t>1.5y)")
    ax.bar(x + w / 2, [ar[k]["age_90plus_alive"] for k in keys], w, color="#ff7f0e", label="Age 90+ (alive t>1.5y)")
    ax.axhline(0.0, color="#444444", lw=0.8)
    ax.set_xticks(x)
    ax.set_xticklabels(lbls, fontsize=7.2)
    ax.set_ylabel("Held-out R² (alive at landmark)")
    ax.set_title("B. Alive-at-Landmark & Reversed Noise\n[SYNTHETIC, ISSUE 4 FIXED]")
    ax.legend(loc="upper right", fontsize=6.8)

    # Panel C: Quantitative Monte Carlo VOI across 6 designs (equal vs B vs C priority)
    ax = axes[2]
    des = pd["quantitative_voi"]["designs"]
    short = ["1. Linked RCT\nrelease", "2. CLARITY\ncovariance", "3. Rand. timing\n+cognition RCT", "4. Early 6m\nreg. tau RCT", "5. Paired SV2A\n+sTREM2 obs", "6. Denser 90+\nautopsy cohort"]
    y = np.arange(len(short))
    eq = [r["weighted_voi"]["equal_ABC"]["mean"] for r in des]
    lo = [r["weighted_voi"]["equal_ABC"]["mean"] - r["weighted_voi"]["equal_ABC"]["ci95"][0] for r in des]
    hi = [r["weighted_voi"]["equal_ABC"]["ci95"][1] - r["weighted_voi"]["equal_ABC"]["mean"] for r in des]
    ax.barh(y, eq, xerr=[lo, hi], color="#2ca02c", alpha=0.85, capsize=3)
    ax.set_yticks(y)
    ax.set_yticklabels(short, fontsize=7.0)
    ax.invert_yaxis()
    ax.set_xlabel("Equal-weight VOI score (95% MC CI)")
    ax.set_title("C. Quantitative Value of Information\n[INFERRED MC VOI, ISSUE 5 FIXED]")

    fig.tight_layout()
    fig.savefig(FIGS / "fig4_resilience_rankings_voi.png", bbox_inches="tight")
    fig.savefig(FIGS / "fig4_resilience_rankings_voi.pdf", bbox_inches="tight")
    plt.close(fig)


def main() -> None:
    FIGS.mkdir(parents=True, exist_ok=True)
    dlbs = json.loads((RESULTS / "dlbs_results.json").read_text())
    pa = json.loads((RESULTS / "part_a_discovery.json").read_text())
    pb = json.loads((RESULTS / "part_b_discovery.json").read_text())
    pc = json.loads((RESULTS / "part_c_discovery.json").read_text())
    pd = json.loads((RESULTS / "part_d_synthesis.json").read_text())
    make_fig1(dlbs)
    make_fig2(pa)
    make_fig3(pb)
    make_fig4(pc, pd)
    print("Generated fig1..fig4 (PNG + PDF) in", FIGS)


if __name__ == "__main__":
    main()
