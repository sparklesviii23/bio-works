#!/usr/bin/env python3
"""
generate_figures.py
Generates 3 publication-quality vector PDF + 300-DPI PNG figures for Papers A & B.
"""
import json
from pathlib import Path
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parent.parent
FIGS = ROOT / "figures"
FIGS.mkdir(exist_ok=True)
RES = json.loads((ROOT / "results" / "cardiac_analysis_results.json").read_text())

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "font.size": 10,
    "axes.titlesize": 10.5,
    "axes.labelsize": 10,
    "axes.spines.top": False,
    "axes.spines.right": False,
})


def make_fig1():
    fig, axes = plt.subplots(1, 2, figsize=(10.5, 4.2))
    # Panel A: Theorem A1 majority boundary (1-pi)/pi > RR
    ax = axes[0]
    pis = np.linspace(0.02, 0.45, 300)
    rr_crit = (1.0 - pis) / pis
    ax.plot(pis * 100, rr_crit, "k-", linewidth=2.0, label=r"Theorem A1 boundary $\mathrm{RR} = (1-\pi)/\pi$")
    ax.fill_between(pis * 100, 0, rr_crit, color="#d6eaf8", alpha=0.65, label="Preserved-LVEF majority (>50% of SCDs)")
    ax.fill_between(pis * 100, rr_crit, 25, color="#fadbd8", alpha=0.55, label="Low-LVEF majority (>50% of SCDs)")
    p_prof = RES["empirical_cohorts_and_meta"]["PROFID_non_ICD"]
    ax.scatter([p_prof["low_LVEF_prevalence"] * 100], [p_prof["RR"]], color="#c0392b", s=85, zorder=5, edgecolor="black")
    ax.annotate("PROFID non-ICD\n(N=132,661; 56.8% in >35%)",
                xy=(p_prof["low_LVEF_prevalence"] * 100, p_prof["RR"]),
                xytext=(24, 8.5), fontsize=8.5, arrowprops=dict(arrowstyle="->", lw=1.0))
    ax.set_xlim(0, 45)
    ax.set_ylim(0, 20)
    ax.set_xlabel(r"Low-LVEF ($\leq 35\%$) prevalence $\pi$ (%)")
    ax.set_ylabel("Relative Risk RR = r_H / r_L")
    ax.set_title("A. Theorem A1: Population Burden Majority Boundary")
    ax.legend(loc="upper right", fontsize=8, frameon=False)
    ax.grid(alpha=0.25)

    # Panel B: Theorem A5 Manski sharp partial-identification bounds
    ax = axes[1]
    or_d = RES["empirical_cohorts_and_meta"]["Oregon_SUDS_Manski"]
    fin_d = RES["empirical_cohorts_and_meta"]["Fingesture_Manski"]
    y_pos = [0, 1]
    labels = ["Oregon SUDS\n(83.0% missing)", "Fingesture\n(87.8% missing)"]
    for y, d in zip(y_pos, [or_d, fin_d]):
        lo, hi = d["manski_bounds_pct"]
        obs = d["obs_low_LVEF_pct"]
        ax.plot([lo, hi], [y, y], color="#7f8c8d", linewidth=6, solid_capstyle="round", label="Manski no-assumption bound" if y == 0 else "")
        ax.plot([lo, obs], [y, y], color="#2b5c8f", linewidth=6, solid_capstyle="round", label="Monotone-selection bound" if y == 0 else "")
        ax.scatter([obs], [y], color="#c0392b", s=70, zorder=5, label="Observed assessed %" if y == 0 else "")
        ax.text(obs, y + 0.14, f"{obs:.1f}%", ha="center", fontsize=8.5, fontweight="bold")
    ax.set_yticks(y_pos)
    ax.set_yticklabels(labels)
    ax.set_xlim(0, 100)
    ax.set_ylim(-0.5, 1.55)
    ax.set_xlabel(r"True proportion of all SCDs with LVEF $\leq 35\%$ (%)")
    ax.set_title("B. Theorem A5: Sharp Missing-Data Identification Bounds")
    ax.legend(loc="lower right", fontsize=8, frameon=False)
    ax.grid(axis="x", alpha=0.25)

    fig.tight_layout()
    fig.savefig(FIGS / "fig1_lvef_paradox_and_manski_bounds.pdf", bbox_inches="tight")
    fig.savefig(FIGS / "fig1_lvef_paradox_and_manski_bounds.png", dpi=300, bbox_inches="tight")
    plt.close(fig)


def make_fig2():
    fig, axes = plt.subplots(1, 2, figsize=(10.5, 4.0))
    # Panel A: Theorem A3 PPV ceiling vs base rate
    ax = axes[0]
    ps = np.logspace(-4, -0.7, 200)
    for sp, col in [(0.90, "#c0392b"), (0.95, "#2b5c8f"), (0.99, "#16a085")]:
        ceil = ps / (ps + (1 - sp) * (1 - ps))
        ax.semilogx(ps, ceil * 100, color=col, linewidth=2.0, label=f"Ceiling at Sp = {int(sp*100)}% (Se = 100%)")
    ax.axvline(0.00054, color="gray", linestyle=":", linewidth=1.2)
    ax.text(0.00062, 72, "General pop.\n(54/100k/yr)", fontsize=8)
    ax.set_xlabel("Event base rate p (log scale)")
    ax.set_ylabel("Maximum achievable PPV (%)")
    ax.set_title("A. Theorem A3: Rare-Event Base-Rate PPV Ceiling")
    ax.legend(loc="upper left", fontsize=8, frameon=False)
    ax.grid(True, which="both", alpha=0.25)

    # Panel B: Theorem A6 competing-risk CIF reversal
    ax = axes[1]
    t = np.linspace(0, 2.0, 200)
    cif_A = (2.0 / 10.0) * (1.0 - np.exp(-10.0 * t))
    cif_B = (1.0 / 2.0) * (1.0 - np.exp(-2.0 * t))
    ax.plot(t, cif_A * 100, color="#c0392b", linewidth=2.2, label=r"Patient A: $\lambda_1=2, \lambda_2=8$ (CIF $\to 20\%$)")
    ax.plot(t, cif_B * 100, color="#2b5c8f", linewidth=2.2, linestyle="--", label=r"Patient B: $\lambda_1=1, \lambda_2=1$ (CIF $\to 50\%$)")
    ax.set_xlabel("Time horizon t (synthetic abstract units)")
    ax.set_ylabel("Arrhythmic Cumulative Incidence CIF_1(t) (%)")
    ax.set_title("B. Theorem A6: Competing-Risk Ranking Reversal (Synthetic)")
    ax.legend(loc="center right", fontsize=8, frameon=False)
    ax.grid(alpha=0.25)

    fig.tight_layout()
    fig.savefig(FIGS / "fig2_rare_event_ppv_and_competing_risks.pdf", bbox_inches="tight")
    fig.savefig(FIGS / "fig2_rare_event_ppv_and_competing_risks.png", dpi=300, bbox_inches="tight")
    plt.close(fig)


def make_fig3():
    fig, axes = plt.subplots(1, 2, figsize=(10.5, 4.0))
    # Panel A: Theorems B2, B3, B5 geometric identifiability
    ax = axes[0]
    td = np.linspace(0, 1, 100)
    tr_line1 = 1.0 - td  # Y1 = theta_d + theta_r = 1
    tr_line2 = np.clip((0.7 - 0.3 * td) / 0.9, 0, 1.2)  # Independent modality Y2 = 0.3*td + 0.9*tr = 0.7
    ax.plot(td, tr_line1, color="#c0392b", linewidth=2.4, label=r"Surface ECG $Y_1 = \theta_{\mathrm{dep}} + \theta_{\mathrm{rep}} = 1$")
    ax.plot(td, tr_line2, color="#2b5c8f", linewidth=2.0, linestyle="--", label=r"2nd modality $Y_2$ ($\det \neq 0$, Thm. B5)")
    # Intersection: 0.3*td + 0.9*(1-td) = 0.7 => 0.6*td = 0.2 => td = 1/3, tr = 2/3
    ax.scatter([1/3], [2/3], color="#16a085", s=90, zorder=5, edgecolor="black", label="Unique identified state (1/3, 2/3)")
    ax.scatter([1, 0, 0.5], [0, 1, 0.5], color="#c0392b", s=50, zorder=4)
    ax.text(0.82, 0.08, "Pure H2", fontsize=8)
    ax.text(0.04, 0.93, "Pure H1", fontsize=8)
    ax.set_xlim(-0.05, 1.08)
    ax.set_ylim(-0.05, 1.08)
    ax.set_xlabel(r"Latent depolarization component $\theta_{\mathrm{dep}}$")
    ax.set_ylabel(r"Latent repolarization component $\theta_{\mathrm{rep}}$")
    ax.set_title("A. Theorems B2–B5: Non-Identifiability vs. Rank-2 Recovery")
    ax.legend(loc="upper right", fontsize=7.8, frameon=False)
    ax.grid(alpha=0.25)

    # Panel B: Verified Brugada genetic architecture
    ax = axes[1]
    cats = ["ClinGen Definitive\n(1/21 genes)", "UZ Brussel SCN5A+\n(104/500 BrS)", "ECGi RVOT Cliff\n(19/21 BrS)", "UVM Cond. Slowing\n(8/10 LGE-neg BrS)"]
    vals = [100 * 1 / 21, 20.8, 90.5, 80.0]
    cols = ["#7f8c8d", "#2b5c8f", "#c0392b", "#16a085"]
    bars = ax.bar(cats, vals, color=cols, width=0.55, edgecolor="black", linewidth=0.7)
    for b, v in zip(bars, vals):
        ax.text(b.get_x() + b.get_width() / 2, v + 2.0, f"{v:.1f}%", ha="center", fontsize=8.5, fontweight="bold")
    ax.set_ylim(0, 108)
    ax.set_ylabel("Reported proportion (%)")
    ax.set_title("B. Verified Human Brugada Evidence Across Modalities")
    ax.tick_params(axis="x", labelsize=8)
    ax.grid(axis="y", alpha=0.25)

    fig.tight_layout()
    fig.savefig(FIGS / "fig3_brugada_identifiability_and_genetics.pdf", bbox_inches="tight")
    fig.savefig(FIGS / "fig3_brugada_identifiability_and_genetics.png", dpi=300, bbox_inches="tight")
    plt.close(fig)


if __name__ == "__main__":
    make_fig1()
    make_fig2()
    make_fig3()
    print("Generated 3 publication-quality vector PDF + PNG figures.")
