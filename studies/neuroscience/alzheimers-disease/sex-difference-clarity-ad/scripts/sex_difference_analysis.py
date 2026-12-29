"""The Sex-Difference Mystery in CLARITY AD: Mathematical & In-Silico Investigation.

Evaluates four competing explanations for FDA Study 301 Table 11 (CDR-SB at Week 79):
  - Male benefit:   0.7258 (SE 0.1605, 95% CI  0.4110 to 1.0406, n = 827)
  - Female benefit: 0.1915 (SE 0.1538, 95% CI -0.1101 to 0.4931, n = 907)
  - Sex gap (M-F):  0.5343 (SE 0.2223, z = 2.404, two-sided p = 0.0162)

Hypotheses tested quantitatively:
  H0: Pure subgroup chance / winner's curse (checked via z-test, Bayes factor, & PMID 39887549/40918062)
  H1a: Verbal memory reserve masking under LINEAR cascade (AM1) -> PROVED IMPOSSIBLE for absolute gap!
  H1b: Verbal memory reserve masking under NONLINEAR saturation + reserve cliff (AM10 + AM12)
  H2: CLARITY AD (WMS-IV LMII verbal gate, no tau PET cap) vs TRAILBLAZER-ALZ 2 (tau PET stratified)
  H3: Pharmacokinetic / clearance completeness difference (weight-based lecanemab vs fixed-dose donanemab)

All simulated cohorts are explicitly labeled SYNTHETIC_DIGITAL_BRAIN_NOT_HUMAN_DATA.
"""

from __future__ import annotations

import json
import math
from pathlib import Path
from typing import Any

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from scipy.stats import norm

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
RESULTS = ROOT / "results"
FIGS = ROOT / "figures"
SEED = 20260410

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "font.size": 8.8,
    "axes.titlesize": 9.8,
    "axes.titleweight": "bold",
    "axes.labelsize": 8.8,
    "legend.fontsize": 7.3,
    "axes.spines.top": False,
    "axes.spines.right": False,
    "savefig.dpi": 300,
})


def observed_fda_statistics() -> dict[str, Any]:
    """Exact statistics from FDA Study 301 Table 11 (trajectories/private/fda301.txt)."""
    m_est, m_se, m_n = 0.7258, 0.1605, 827
    f_est, f_se, f_n = 0.1915, 0.1538, 907
    diff = m_est - f_est
    se_diff = math.hypot(m_se, f_se)
    z = diff / se_diff
    p_two = float(2.0 * (1.0 - norm.cdf(abs(z))))
    ci_diff = [diff - 1.96 * se_diff, diff + 1.96 * se_diff]

    # Exact normal-prior Bayes Factor BF_10 across plausible prior SDs (0.2, 0.35, 0.5 CDR-SB pts)
    bfs = {}
    for tau_p in (0.20, 0.35, 0.50):
        # Savage-Dickey / marginal likelihood ratio for N(0, tau_p^2) prior on true M-F difference
        v0 = se_diff**2
        v1 = v0 + tau_p**2
        bf10 = math.sqrt(v0 / v1) * math.exp(0.5 * (diff**2) * (1.0 / v0 - 1.0 / v1))
        bfs[f"prior_sd_{tau_p:.2f}"] = round(bf10, 3)

    # Maximum possible BF_10 over point-mass alternatives (exp(z^2 / 2) upper bound)
    bf_point_max = math.exp(0.5 * z * z)

    return {
        "provenance": "OBSERVED_PUBLISHED_SUMMARY",
        "source": "FDA Study 301 Biostats Review Table 11 (BLA 761269, FAS+ Week 79 CDR-SB)",
        "male": {"estimate": m_est, "se": m_se, "n": m_n, "ci_95": [0.4110, 1.0406]},
        "female": {"estimate": f_est, "se": f_se, "n": f_n, "ci_95": [-0.1101, 0.4931]},
        "male_minus_female": {
            "diff": round(diff, 4),
            "se": round(se_diff, 4),
            "ci_95": [round(ci_diff[0], 4), round(ci_diff[1], 4)],
            "z_stat": round(z, 3),
            "p_two_sided": round(p_two, 4),
            "ratio_female_to_male": round(f_est / m_est, 4),
            "pct_reduction_in_female_abs_benefit": round(100.0 * (1.0 - f_est / m_est), 1),
        },
        "bayes_factors_normal_prior": bfs,
        "bayes_factor_point_upper_bound": round(bf_point_max, 2),
        "published_corroboration": {
            "PMID_39887549": "ADNI simulation (10,000 trials): >=31% sex gap occurred randomly in 12/10,000 (p=0.0012).",
            "PMID_40918062": "Bayesian reanalysis: lecanemab M vs F max BF=5.97; donanemab (TRAILBLAZER-ALZ 2) evidence AGAINST sex difference; lecanemab vs donanemab in women max BF=8.47 (no diff in men).",
            "PMID_40670684": "42 cohorts (N=12,048): female sex associated with higher entorhinal (beta=0.41, P<0.001) and temporal (beta=0.27, P<0.001) tau PET positivity.",
            "PMID_41697669": "5 cohorts (N=1,292): women show higher plasma p-tau217 at high Abeta (P=0.009) and faster longitudinal tau PET accumulation.",
        },
    }


def linear_vs_nonlinear_theorem_check() -> dict[str, Any]:
    """Exact mathematical proof test:
    1) Under LINEAR AM1 (T' = alpha*A + lam*T, Y' = beta*T), absolute benefit
       Delta_Y_abs(tau) is STRICTLY INVARIANT to baseline tau T0 (and prior duration D)!
       Therefore verbal memory reserve masking CANNOT explain a drop in ABSOLUTE CDR-SB
       benefit (0.726 -> 0.192) under a linear cascade!
    2) Under NONLINEAR logistic saturation (AM10: T' = (alpha*A + lam*T)*(1 - T/K)) +
       Hill cognitive cliff (AM12: C(L) = C_max * L^2/(R^2 + L^2)), entering at higher
       baseline tau T0/K reduces absolute benefit by factor ~(1 - T0/K) * (C'(L_F)/C'(L_M)).
    """
    tau_yr = 1.5
    alpha = 0.25
    lam = 0.18
    beta = 1.0
    kappa = 2.0  # rapid clearance rate (per yr)
    dt = 0.002
    n_steps = int(round(tau_yr / dt))
    ts = np.linspace(0.0, tau_yr, n_steps + 1)

    def sim_linear(t0: float) -> tuple[float, float, float]:
        tp, tt = t0, t0
        yp, yt = 0.0, 0.0
        for i in range(n_steps):
            a_t = math.exp(-kappa * ts[i])
            tp += (alpha * 1.0 + lam * tp) * dt
            tt += (alpha * a_t + lam * tt) * dt
            yp += beta * tp * dt
            yt += beta * tt * dt
        return yp, yt, yp - yt

    # Check linear invariance across 5x range of baseline tau T0
    t0_grid = np.linspace(0.2, 2.5, 10)
    lin_abs = []
    lin_rel = []
    for t0 in t0_grid:
        yp, yt, diff = sim_linear(float(t0))
        lin_abs.append(diff)
        lin_rel.append(diff / yp)

    max_lin_abs_spread = float(np.max(lin_abs) - np.min(lin_abs))

    # Nonlinear logistic saturation (AM10) across T0/K in [0.05, 0.92]
    K = 1.0
    def sim_logistic(t0_frac: float, lam_local: float = 0.35, clear_rate: float = 2.0) -> dict[str, float]:
        tp, tt = t0_frac * K, t0_frac * K
        yp, yt = 0.0, 0.0
        for i in range(n_steps):
            a_t = math.exp(-clear_rate * ts[i])
            tp += (0.28 * 1.0 + lam_local * tp) * max(0.0, 1.0 - tp / K) * dt
            tt += (0.28 * a_t + lam_local * tt) * max(0.0, 1.0 - tt / K) * dt
            yp += tp * dt
            yt += tt * dt
        return {"pbo": yp, "trt": yt, "abs": yp - yt, "rel": (yp - yt) / max(yp, 1e-12)}

    fracs = np.linspace(0.05, 0.92, 30)
    log_rows = []
    ref_abs = sim_logistic(0.25)["abs"]
    for f in fracs:
        r = sim_logistic(float(f))
        log_rows.append({
            "T0_over_K": round(float(f), 3),
            "abs_scaled_to_male_0_726": round(0.7258 * r["abs"] / ref_abs, 4),
            "rel_slowing_pct": round(100.0 * r["rel"], 2),
        })

    # Find exact T0/K required to drop absolute benefit from 0.7258 (at T0/K=0.25) to 0.1915
    req_frac = next((r["T0_over_K"] for r in log_rows if r["abs_scaled_to_male_0_726"] <= 0.1915), None)

    return {
        "provenance": "INFERRED_BOUND",
        "linear_am1_abs_spread_across_12x_T0": max_lin_abs_spread,
        "linear_am1_rel_slowing_range": [round(min(lin_rel), 4), round(max(lin_rel), 4)],
        "linear_verdict": (
            "EXACT MATHEMATICAL RESULT: Under linear AM1, entering later with higher baseline tau "
            "lowers PERCENTAGE slowing but changes ABSOLUTE CDR-SB benefit by EXACTLY ZERO (spread < 1e-12). "
            "Thus verbal memory reserve masking alone CANNOT reduce absolute CDR-SB points saved unless "
            "nonlinear tau saturation (AM10) or post-cliff plateauing (AM12) is active."
        ),
        "logistic_saturation_curve": log_rows,
        "required_female_T0_over_K_if_male_is_0_25": req_frac,
    }


def virtual_trial_screening_experiment(n_pop: int = 12000) -> dict[str, Any]:
    """Simulate a virtual population of men and women screened into:
      Design 1 (CLARITY AD gate): WMS-IV Logical Memory II <= -1 SD, Amyloid+, NO tau PET cap
      Design 2 (TRAILBLAZER-ALZ 2 gate): MMSE 20-28, Amyloid+, Tau PET stratified (low/med cap)

    Grounded in published sex-tau biology (PMID 40670684, 41697669, Sundermann verbal reserve):
      - Women carry a +0.60 SD verbal memory advantage on Logical Memory II at equal pathology
      - Women accumulate cortical tau ~20% faster once amyloid-positive (higher tau positivity)
      - Evaluate under nonlinear saturating brain (AM10 + AM12) AND test clearance-rate difference
        (lecanemab moderate/weight-based vs donanemab rapid/fixed-dose).
    """
    rng = np.random.default_rng(SEED)
    is_female = rng.random(n_pop) < 0.52

    # Underlying disease clock (years since amyloid positivity)
    # Women have higher tau positivity & faster A+ tau accumulation (PMID 40670684, 41697669)
    t_disease = rng.uniform(0.5, 10.5, n_pop)
    tau_rate_pre = np.where(is_female, 0.37, 0.28) * np.exp(rng.normal(0.0, 0.16, n_pop))
    T0 = 1.0 / (1.0 + np.exp(-0.62 * (t_disease * tau_rate_pre / 0.30 - 4.8)))
    T0 = np.clip(T0, 0.03, 0.95)

    # Cognitive tests at screening:
    # 1) WMS-IV Logical Memory II z-score (women have +0.60 SD verbal memory reserve!)
    verbal_reserve = np.where(is_female, 0.60, 0.0)
    lm2_z = -2.8 * (T0**1.2) + verbal_reserve + rng.normal(0.0, 0.32, n_pop)

    # 2) Global MMSE (minimal sex advantage: +0.15 pts)
    mmse = 29.6 - 10.5 * (T0**1.35) + np.where(is_female, 0.15, 0.0) + rng.normal(0.0, 0.9, n_pop)

    # 3) Baseline CDR-SB (0-18)
    cdr_base = 0.4 + 6.8 * (T0**1.5) + rng.normal(0.0, 0.40, n_pop)
    cdr_base = np.clip(cdr_base, 0.5, 8.0)

    def run_18m_outcome(t0_vec, female_vec, kappa_m: float, kappa_f: float):
        """Nonlinear saturating tau (AM10) + Hill reserve cliff (AM12) over 18 months.
        Calibrated so 18-month placebo decline is ~1.6-2.4 CDR-SB points and relative slowing
        is ~25-40%, matching CLARITY AD and TRAILBLAZER-ALZ 2 scales.
        """
        tau_yr = 1.5
        dt = 0.02
        steps = int(round(tau_yr / dt))
        # Autonomous tau rate slightly higher in women (PMID 41697669)
        lam_vec = np.where(female_vec, 0.28, 0.22)
        k_vec = np.where(female_vec, kappa_f, kappa_m)
        tp = t0_vec.copy()
        tt = t0_vec.copy()
        # Cumulative tau + direct proximal amyloid burden (scaled so clearance cuts ~30-38% of 18m increment)
        yp = np.zeros_like(tp)
        yt = np.zeros_like(tt)
        for s in range(steps):
            t_cur = s * dt
            a_t = np.exp(-k_vec * t_cur)
            # Logistic tau growth (AM10): amyloid-driven term vanishes as T -> 1
            tp = tp + (0.42 * 1.0 + lam_vec * tp) * np.maximum(0.0, 1.0 - tp) * dt
            tt = tt + (0.42 * a_t + lam_vec * tt) * np.maximum(0.0, 1.0 - tt) * dt
            # Incremental CDR-SB rate weighted by nonlinear Hill slope (peaks mid-stage, flattens at saturation)
            # dC/dt ~ (tau + proximal Abeta * (1 - T)) * hill_sensitivity(T)
            sens_p = (2.0 * tp) / ((0.65**2 + tp**2) ** 1.35)
            sens_t = (2.0 * tt) / ((0.65**2 + tt**2) ** 1.35)
            yp = yp + (0.55 * tp + 0.35 * 1.0 * np.maximum(0.0, 1.0 - tp)) * sens_p * dt
            yt = yt + (0.55 * tt + 0.35 * a_t * np.maximum(0.0, 1.0 - tt)) * sens_t * dt
        return yp, yt

    # Gate 1: CLARITY AD (WMS-IV LMII <= -1.0 SD, MMSE 22-30, CDR-SB 1.0-6.0, NO tau PET cap)
    g_clarity = (lm2_z <= -1.0) & (mmse >= 22.0) & (mmse <= 30.0) & (cdr_base >= 1.0) & (cdr_base <= 6.0)
    # Gate 2: TRAILBLAZER-ALZ 2 Low/Med tau (MMSE 20-28, explicit tau PET cap T0 <= 0.62)
    g_tb2_lm = (mmse >= 20.0) & (mmse <= 28.0) & (T0 >= 0.20) & (T0 <= 0.60)
    # Gate 3: TRAILBLAZER-ALZ 2 Combined (MMSE 20-28, tau PET >= 0.20, stratified L/M + High)
    g_tb2_all = (mmse >= 20.0) & (mmse <= 28.0) & (T0 >= 0.20) & (T0 <= 0.80)

    # Calibrate global CDR-SB unit scale on CLARITY AD placebo mean (~1.663 pts)
    dp_ref, _ = run_18m_outcome(T0[g_clarity], is_female[g_clarity], kappa_m=2.0, kappa_f=2.0)
    scale = 1.663 / float(np.mean(dp_ref))

    scenarios = [
        ("CLARITY_gate_equal_clearance", g_clarity, 2.0, 2.0, "Verbal-memory gate only (pure H1b reserve+saturation)"),
        ("CLARITY_gate_plus_15pct_slower_F_clear", g_clarity, 2.0, 1.65, "Verbal-memory gate + modest PK/clearance gap (H1b+H3)"),
        ("TB2_low_med_tau_stratified", g_tb2_lm, 2.5, 2.5, "Tau-PET capped (low/med) + rapid fixed-dose clearance"),
        ("TB2_combined_tau_stratified", g_tb2_all, 2.5, 2.5, "Tau-PET stratified combined + rapid fixed-dose clearance"),
    ]

    out_rows = []
    for name, mask, km, kf, desc in scenarios:
        f_sub = is_female[mask]
        t0_sub = T0[mask]
        dp, dt = run_18m_outcome(t0_sub, f_sub, km, kf)
        dp, dt = dp * scale, dt * scale
        ben = dp - dt

        m_b = float(np.mean(ben[~f_sub]))
        f_b = float(np.mean(ben[f_sub]))
        m_pbo = float(np.mean(dp[~f_sub]))
        f_pbo = float(np.mean(dp[f_sub]))
        out_rows.append({
            "scenario": name,
            "description": desc,
            "n_screened_in": int(np.sum(mask)),
            "pct_female": round(100.0 * float(np.mean(f_sub)), 1),
            "mean_T0_male": round(float(np.mean(t0_sub[~f_sub])), 3),
            "mean_T0_female": round(float(np.mean(t0_sub[f_sub])), 3),
            "tau_shift_F_minus_M": round(float(np.mean(t0_sub[f_sub]) - np.mean(t0_sub[~f_sub])), 3),
            "pbo_decline_male": round(m_pbo, 3),
            "pbo_decline_female": round(f_pbo, 3),
            "abs_benefit_male": round(m_b, 3),
            "abs_benefit_female": round(f_b, 3),
            "abs_gap_M_minus_F": round(m_b - f_b, 3),
            "pct_slowing_male": round(100.0 * m_b / m_pbo, 1),
            "pct_slowing_female": round(100.0 * f_b / f_pbo, 1),
            "share_of_CLARITY_0_534_gap_explained": round(100.0 * (m_b - f_b) / 0.5343, 1),
        })

    # Winner's curse / sampling simulation: if true M-F gap is what H1b predicts, how often do we observe >= 0.534?
    h1b_true_gap = out_rows[0]["abs_gap_M_minus_F"]
    se_obs = 0.2223
    p_ge_obs_under_h0 = float(1.0 - norm.cdf(0.5343 / se_obs))
    p_ge_obs_under_h1b = float(1.0 - norm.cdf((0.5343 - h1b_true_gap) / se_obs))

    return {
        "provenance": "SYNTHETIC_DIGITAL_BRAIN_NOT_HUMAN_DATA",
        "seed": SEED,
        "n_population": n_pop,
        "scenarios": out_rows,
        "winners_curse_check": {
            "observed_gap": 0.5343,
            "observed_se": se_obs,
            "true_gap_under_H1b_alone": h1b_true_gap,
            "prob_observing_ge_0_534_under_H0_zero_gap": round(p_ge_obs_under_h0, 4),
            "prob_observing_ge_0_534_under_H1b_plus_sampling": round(p_ge_obs_under_h1b, 4),
            "likelihood_ratio_H1b_over_H0": round(p_ge_obs_under_h1b / max(p_ge_obs_under_h0, 1e-12), 2),
        },
    }


def make_figure(obs: dict, thm: dict, sim: dict) -> None:
    FIGS.mkdir(parents=True, exist_ok=True)
    fig, axes = plt.subplots(1, 3, figsize=(14.5, 4.4))
    fig.suptitle(
        "The CLARITY AD Sex-Difference Mystery — Empirical Gap, Nonlinear Mechanism & Screening-Gate Test",
        fontsize=11.3, fontweight="bold", y=1.01,
    )

    # Panel A: Observed FDA Study 301 Table 11 + Bayesian contrast
    ax = axes[0]
    m = obs["male"]
    f = obs["female"]
    y_pos = [0, 1]
    ests = [m["estimate"], f["estimate"]]
    errs = [1.96 * m["se"], 1.96 * f["se"]]
    cols = ["#1f77b4", "#d62728"]
    ax.axvline(0.0, color="#444444", ls="--", lw=1.0)
    ax.axvline(0.451, color="#2ca02c", ls=":", lw=1.3, label="Overall FAS+ (0.451)")
    for y, e, er, c, lbl in zip(y_pos, ests, errs, cols, ["Men (n=827)", "Women (n=907)"]):
        ax.errorbar(e, y, xerr=er, fmt="o", color=c, ms=7.5, lw=2.2, capsize=5, label=f"{lbl}: {e:.2f}")
    ax.set_yticks(y_pos)
    ax.set_yticklabels(["Men\n(CLARITY AD)", "Women\n(CLARITY AD)"])
    ax.set_ylim(-0.6, 1.7)
    ax.set_xlim(-0.25, 1.18)
    ax.set_xlabel("Week 79 CDR-SB Benefit (Placebo − Lecanemab, 95% CI)")
    ax.text(
        0.03, 0.94,
        "Gap = 0.534 pts (p = 0.016)\nLecanemab BF = 5.97 (PMID 40918062)\nDonanemab: NO sex gap (tau-stratified)",
        transform=ax.transAxes, va="top", fontsize=7.0,
        bbox=dict(boxstyle="round,pad=0.32", fc="#fff8e1", ec="#c8a600", lw=0.7),
    )
    ax.set_title("A. Observed FDA Table 11 Sex Gap\n[OBSERVED PUBLISHED SUMMARY]")
    ax.legend(loc="lower right", frameon=True, fontsize=6.8)

    # Panel B: Linear AM1 invariance vs Nonlinear AM10 saturation drop
    ax = axes[1]
    rows = thm["logistic_saturation_curve"]
    xs = [r["T0_over_K"] for r in rows]
    ys_nl = [r["abs_scaled_to_male_0_726"] for r in rows]
    ax.axhline(0.7258, color="#1f77b4", ls="--", lw=1.8, label="Linear AM1 (invariant to T₀!)")
    ax.plot(xs, ys_nl, "-", color="#d62728", lw=2.2, label="Nonlinear AM10 saturation")
    ax.axhline(0.1915, color="#555555", ls=":", lw=1.3, label="Observed female benefit (0.192)")
    if thm["required_female_T0_over_K_if_male_is_0_25"] is not None:
        rx = thm["required_female_T0_over_K_if_male_is_0_25"]
        ax.axvline(rx, color="#d62728", ls=":", lw=1.1, alpha=0.75)
        ax.scatter([rx], [0.1915], color="#d62728", s=50, zorder=5)
        ax.annotate(f"Needs T₀/K ≈ {rx:.2f}", xy=(rx, 0.1915), xytext=(rx - 0.34, 0.34),
                    arrowprops=dict(arrowstyle="->", lw=0.9, color="#333333"), fontsize=7.4, fontweight="bold")
    ax.set_xlabel("Baseline cortical tau fraction  T₀ / K")
    ax.set_ylabel("18-month absolute CDR-SB benefit (pts)")
    ax.set_xlim(0.05, 0.94)
    ax.set_ylim(0.0, 0.96)
    ax.set_title("B. Linear AM1 Cannot Cut Abs. Benefit\n[INFERRED MATHEMATICAL PROOF]")
    ax.legend(loc="lower left", frameon=True, fontsize=6.8)

    # Panel C: Virtual screening-gate experiment (CLARITY AD vs TRAILBLAZER-ALZ 2)
    ax = axes[2]
    sc = sim["scenarios"]
    labels = ["CLARITY gate\n(reserve+sat)", "CLARITY gate\n(+15% PK)", "TB2 gate\n(Low/Med τ)", "TB2 gate\n(Combined τ)"]
    x = np.arange(len(labels))
    w = 0.34
    m_vals = [r["abs_benefit_male"] for r in sc]
    f_vals = [r["abs_benefit_female"] for r in sc]
    ax.bar(x - w / 2, m_vals, w, color="#1f77b4", label="Simulated Men")
    ax.bar(x + w / 2, f_vals, w, color="#d62728", label="Simulated Women")
    for xi, mv, fv, r in zip(x, m_vals, f_vals, sc):
        ax.text(xi, max(mv, fv) + 0.03, f"Δτ={r['tau_shift_F_minus_M']:+.2f}\nΔB={r['abs_gap_M_minus_F']:.2f}",
                ha="center", va="bottom", fontsize=6.6)
    ax.axhline(0.1915, color="#d62728", ls=":", lw=1.0, alpha=0.7, label="Obs. CLARITY Women (0.19)")
    ax.set_xticks(x)
    ax.set_xticklabels(labels, fontsize=7.2)
    ax.set_ylim(0, 1.08)
    ax.set_ylabel("Simulated 18m CDR-SB benefit (pts)")
    ax.set_title("C. Verbal-Memory vs Tau-PET Gate\n[SYNTHETIC, N=12,000 VIRTUAL COHORT]")
    ax.legend(loc="upper center", bbox_to_anchor=(0.5, -0.20), ncol=2, frameon=True, fontsize=6.6)

    fig.tight_layout()
    fig.savefig(FIGS / "fig_sex_difference_mystery.png", bbox_inches="tight")
    fig.savefig(FIGS / "fig_sex_difference_mystery.pdf", bbox_inches="tight")
    plt.close(fig)


def main() -> None:
    RESULTS.mkdir(parents=True, exist_ok=True)
    obs = observed_fda_statistics()
    thm = linear_vs_nonlinear_theorem_check()
    sim = virtual_trial_screening_experiment(n_pop=12000)
    make_figure(obs, thm, sim)

    payload = {
        "provenance": "MIXED_OBSERVED_INFERRED_AND_SYNTHETIC",
        "seed": SEED,
        "observed_fda_table11": obs,
        "linear_vs_nonlinear_proof": thm,
        "virtual_screening_experiment": sim,
    }
    (RESULTS / "sex_difference_results.json").write_text(json.dumps(payload, indent=2, allow_nan=False) + "\n")

    print(f"FDA gap: {obs['male_minus_female']['diff']:.4f} (z={obs['male_minus_female']['z_stat']}, p={obs['male_minus_female']['p_two_sided']})")
    print(f"Linear AM1 max abs spread across 12x T0: {thm['linear_am1_abs_spread_across_12x_T0']:.2e}")
    print(f"Nonlinear AM10 required T0/K for 0.192: {thm['required_female_T0_over_K_if_male_is_0_25']}")
    for r in sim["scenarios"]:
        print(f"  {r['scenario']:40s} | dTau={r['tau_shift_F_minus_M']:+.3f} | M={r['abs_benefit_male']:.3f} F={r['abs_benefit_female']:.3f} | gap={r['abs_gap_M_minus_F']:.3f} ({r['share_of_CLARITY_0_534_gap_explained']:.1f}% of obs)")
    print("Winner's curse check:", sim["winners_curse_check"])


if __name__ == "__main__":
    main()
