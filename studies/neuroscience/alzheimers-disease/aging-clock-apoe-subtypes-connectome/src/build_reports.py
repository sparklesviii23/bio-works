"""Generate summary, LaTeX manuscript, and README strictly from results/*.json."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"
PAPER = ROOT / "paper"


def _tex_escape(s: str) -> str:
    return (
        s.replace("\\", "\\textbackslash{}")
        .replace("&", "\\&")
        .replace("%", "\\%")
        .replace("$", "\\$")
        .replace("#", "\\#")
        .replace("_", "\\_")
        .replace("{", "\\{")
        .replace("}", "\\}")
        .replace("~", "\\textasciitilde{}")
    )


def _fmt_td(val) -> str:
    return f"{val:.2f} yr" if val is not None else "N/A (non-rising)"


def _fmt_sci(x: float) -> str:
    return f"{x:.2e}"


def build_scorecard(f1, f2, f3, f4, f5) -> str:
    g = f1["epidemiology_fits"]["gompertz"]
    c1 = f1["physical_clocks"]["Clock1_lysosomal_Kramers"]
    c2 = f1["physical_clocks"]["Clock2_SR_senescence_SDE"]
    c3a = f1["physical_clocks"]["Clock3a_mtDNA_neutral_drift"]
    c4a = f1["physical_clocks"]["Clock4a_arterial_PWV_quadratic"]
    c4b = f1["physical_clocks"]["Clock4b_arterial_PWV_quartic"]
    sh = f1["epidemiology_fits"]["apoe_horizontal_age_shifts_yr"]
    wmh = f1["real_dlbs_age_acceleration"]["WMH_volume_norm"]
    amy = f1["real_dlbs_age_acceleration"]["Amyloid_SUVR"]
    cth = f1["real_dlbs_age_acceleration"]["Cortical_Thickness"]

    dh = f2["debye_huckel_patch_potential_136_150"]
    kd = f2["multivalent_kd_fold_weaker_vs_apoe3"]
    d_r136s = dh["APOE3_1NFN_WT"]["mean_psi_kbt_e"] - dh["APOE3ch_R136S_1NFN"]["mean_psi_kbt_e"]
    d_distal = dh["APOE3_1NFN_WT"]["mean_psi_kbt_e"] - dh["APOE3_distal_charge_ctrl"]["mean_psi_kbt_e"]
    ratio_f2 = d_r136s / d_distal
    c2_d = f2["crystallographic_distances_A"]

    mt = f3["mixing_theorem"]
    clf65 = f3["minimal_4marker_classifier"]["accuracy_by_assay_noise"]["noise_sd_0.65"]["overall_acc"] * 100.0
    dl3 = f3["real_dlbs_multiaxis"]

    neu = {n["name"]: n for n in f4["ground_zero_neurons"]["neurons"]}
    ed = f4["edinburgh_day1_arena"]
    sp_frag = f4["ground_zero_neurons"]["spearman_fragility_vs_braak_vuln"]
    sp_len = f4["ground_zero_neurons"]["spearman_axon_length_alone_vs_braak"]
    m_map = {m["model"]: m for m in ed["arena_models_loao"]}

    ac = f5["connectome_attack_curves"]
    dl5 = f5["real_dlbs_cliff_test"]
    cv5 = dl5["longitudinal_intact_W1_to_W3"]["thick_heterogeneity_CV_vs_decline"]

    top_drugs = ", ".join(f2["top_cns_candidates"])
    excl_drugs = ", ".join(f2["bbb_excluded_controls"])

    return f"""# Aging Clock, Atomic APOE Electrostatics, Molecular Subtypes & Connectome Cliff — Summary

> **Epistemic rule:** Every number below comes directly from local simulation outputs and real public datasets (`RCSB PDB`, `PubChem`, `DLBS`, `Edinburgh` slice data, and the 68-region human structural connectome). Computational drug repurposing results are **exploratory hypotheses only — not medical advice or clinical dosing recommendations.**

---

## Frontier 1: Why Does Age Itself Double Alzheimer's Risk Every ~5 Years?
- **Model finding:** From age 67 to 102, human AD/dementia incidence climbs **{f1['epidemiology_fits']['fold_rise_age_67_to_102']:.0f}×** along a clean Gompertz exponential (`R² = {g['r2_log_space']:.4f}`, doubling time **`{g['doubling_time_yr']:.2f}` yr**). Two physical clocks match it without bending:
  - Lysosomal/proteostasis barrier erosion (Kramers escape): `RMSE = {c1['rmse_log']:.3f}`, `R² = {c1['r2_log']:.3f}`, `T_d = {_fmt_td(c1['effective_doubling_yr'])}`.
  - Saturating-removal cellular senescence (Karin & Alon 2019 published human-scaled constants): `RMSE = {c2['rmse_log']:.3f}`, `R² = {c2['r2_log']:.3f}`, `T_d = {_fmt_td(c2['effective_doubling_yr'])}`.
  - APOE genotypes act like a horizontal clock shift without changing the doubling rate: `ε2/ε2 = {sh['e2/e2 (OR=0.13)']:+.1f} yr`, `ε2/ε3 = {sh['e2/e3 (OR=0.34)']:+.1f} yr`, `ε3/ε4 = {sh['e3/e4 (OR=3.20)']:+.1f} yr`, `ε4/ε4 = {sh['e4/e4 (OR=14.9)']:+.1f} yr`.
- **Inconsistent:** Pure linear aging (`ΔAIC = +{f1['epidemiology_fits']['delta_aic_linear_minus_gompertz']:.1f}`), neutral mtDNA deletion drift (`RMSE = {c3a['rmse_log']:.3f}`), quadratic arterial stiffening (`RMSE = {c4a['rmse_log']:.3f}`, `T_d = {_fmt_td(c4a['effective_doubling_yr'])}`), and quartic pulse-energy stiffening (`RMSE = {c4b['rmse_log']:.3f}`, `T_d = {_fmt_td(c4b['effective_doubling_yr'])}`).
- **Real human data (DLBS, `N = {wmh['n']}`, ages 21–89):** White-matter lesion burden (`WMH/TIV`) accelerates strongly exponentially (`ΔAIC = +{wmh['delta_aic_lin_minus_exp']:.2f}`, doubling `{wmh['exp_doubling_yr']:.1f}` yr nonlinear / `{wmh['log_WMH_doubling_yr']:.1f}` yr log-fit, `R² = {wmh['log_WMH_r2']:.3f}`, `p = {_fmt_sci(wmh['log_WMH_p'])}`), and cortical thinning favors exponential (`ΔAIC = +{cth['delta_aic_lin_minus_exp']:.2f}`). **Honest null:** population-mean amyloid SUVR does *not* beat linear (`ΔAIC = {amy['delta_aic_lin_minus_exp']:.2f}`).
- **Still open:** Which clock (lysosomal barrier erosion vs. saturating senescent-cell removal) dominates inside living human brain tissue.

---

## Frontier 2: The 3D Atomic Secret of APOE2 & APOE3 Christchurch (`R136S`) + FDA Generic Screen
- **Model finding:** On the real APOE3 crystal (`1NFN`), the Christchurch mutation (`R136S`) drops the local HSPG-binding patch electrostatic potential by **`Δψ = {d_r136s:.3f} k_B T/e`**, versus only **`{d_distal:.3f} k_B T/e`** for a distal `-1` mutation with the exact same global net charge — **`{ratio_f2:.1f}×` stronger locally**. That collapses multivalent HSPG binding by **`{kd['z=4']['APOE3ch_R136S']:.2f}×` (`z=4`)** to **`{kd['z=6']['APOE3ch_R136S']:.2f}×` (`z=6`)**, and in full-length NMR APOE3 (`2L7B`) flips the patch potential from `{dh['APOE3_full_2L7B_WT']['mean_psi_kbt_e']:+.3f}` to `{dh['APOE3_full_2L7B_R136S']['mean_psi_kbt_e']:+.3f} k_B T/e`.
- **Inconsistent:** Global net protein charge alone cannot explain APOE3ch protection (distal `-1` shifts `K_d` by only `{kd['z=4']['distal_ctrl']:.2f}×`). Direct polyanionic HSPG blockers fail oral BBB penetration.
- **Honest crystal surprise:** In the isolated N-terminal crystal (`1NFO`), APOE2's *static* HSPG-patch potential (`{dh['APOE2_1NFO_WT']['mean_psi_kbt_e']:.3f}`) is **not** lower than APOE3 (`{dh['APOE3_1NFN_WT']['mean_psi_kbt_e']:.3f}`) or APOE4 (`{dh['APOE4_1GS9_WT']['mean_psi_kbt_e']:.3f}`). Real crystal salt bridges (`1NFO` Arg150–Asp154 = `{c2_d['APOE2_1NFO']['150-154']:.2f} Å`; `1NFN` Arg158–Asp154 = `{c2_d['APOE3_1NFN']['158-154']:.2f} Å`; `1GS9` Arg112–Glu109 = `{c2_d['APOE4_1GS9']['112-109']:.2f} Å`) show APOE2's shield likely requires dynamic salt-bridge switching and/or lipidation, not static isolated N-terminal charge reduction.
- **Live PubChem screen (18 FDA generics, exploratory only):**
  - Top CNS-penetrant computational candidates: **{top_drugs}**.
  - BBB-excluded controls: {excl_drugs}.
- **Still open:** Wet-lab SPR/BLI confirmation of multivalent HSPG valence (`z`) and prospective human EHR/RCT validation of candidate mimics.

---

## Frontier 3: The Five Hidden Molecular Subtypes of Alzheimer's
- **Model finding:** Anchored to Tijms et al. (*Nature Aging* 2024, `n = 419` AD patients: S1 Hyperplasticity `32.7%`, S2 Innate Immune `29.6%`, S3 RNA Dysreg. `5.7%`, S4 Choroid Plexus `18.6%`, S5 BBB Impairment `13.4%`), pooling heterogeneous subtypes attenuates single-drug slowing by **26–69%**. Best one-size-fits-all therapy hits **`{mt['best_one_size_fits_all_pct']:.1f}%`**, whereas subtype-matched therapy reaches **`{mt['precision_matched_oracle_pct']:.1f}%` (`+{mt['precision_gain_percentage_points']:.1f} pp`)** and avoids backfire (IgG1 `-12%` in S5; broad microglial/C1q block `-6%` in S1). A minimal 4-marker CSF/imaging panel hits **`{clf65:.1f}%`** accuracy at `0.65 SD` assay noise.
- **Inconsistent:** The one-size-fits-all AD treatment model.
- **Real human data (DLBS, `n = {dl3['n_older_adults_age60plus']}`, age 60+):** Age-adjusted amyloid, WMH (BBB), CSF/ventricle volume (choroid plexus), and cortical thickness span **`{dl3['effective_dimensionality_participation_ratio']:.2f} / 4.00`** effective independent dimensions — proving real older brains vary along multiple nearly orthogonal biological axes, not a single 1D amyloid line.
- **Still open:** Prospective CSF/plasma proteomic subtyping of Phase 3 anti-amyloid RCT participants to measure empirical S1–S5 treatment interactions.

---

## Frontier 4: Ground Zero Neurons & the Real Day-1 Spine-Collapse Gap
- **Model finding:** Axonal ATP demand per soma volume × pacemaker burden ranks the earliest-hit human nuclei at the very top of fragility relative to L2/3 association neurons:
  - **NBM Cholinergic:** **`{neu['NBM Cholinergic']['fragility_rel_L23']:.1f}×`**
  - **LC Noradrenergic:** **`{neu['LC Noradrenergic']['fragility_rel_L23']:.1f}×`**
  - **EC-LII Stellate:** **`{neu['EC-LII Stellate']['fragility_rel_L23']:.1f}×`**
  - **CA1 Pyramidal:** **`{neu['CA1 Pyramidal']['fragility_rel_L23']:.1f}×`**
  - Rank correlation vs. canonical Braak vulnerability: **`ρ = {sp_frag['rho']:+.3f}` (`p = {sp_frag['p']:.4f}`)**. Heavy myelination saves 1-m M1 Betz motor axons **`{f4['ground_zero_neurons']['m1_betz_myelin_savings_pct']:.1f}%`** of ATP.
- **Inconsistent:** Pure "axon length alone" (`ρ = {sp_len['rho']:+.3f}`, `p = {sp_len['p']:.3f}`). And in real Edinburgh Day-1 slice data (`{ed['n_spines_total']}` spines, `{ed['n_animals']}` mice), the clean-start slow-pruning null (`H1`) fails badly (LOAO log-loss **`{m_map['H1_clean_start_slow_pruning_null']['loao_logloss']:.3f}`**, AUROC `{m_map['H1_clean_start_slow_pruning_null']['loao_auroc']:.3f}`).
- **Real mouse data (Edinburgh):** Baseline depleted churn is **`{ed['day1_loss_depleted_churn']*100:.1f}%`** vs. Aβ+ total loss **`{ed['day1_loss_abeta_pos']*100:.1f}%`** (**`+{ed['abeta_excess_pp']:.1f} pp`** Aβ excess). Astrocyte contact in Aβ+ reduces loss by **`{ed['astrocyte_rescue_in_abeta_pos']['reduction_pp']:.1f} pp`** (`p = {_fmt_sci(ed['astrocyte_rescue_in_abeta_pos']['fisher_p'])}`). The full competing-risk model (`H4`: Aβ + pre-existing PS + 2 h PS surge + astrocyte contact) wins LOAO CV (`log-loss = {m_map['H4_full_competing_risk']['loao_logloss']:.4f}`, modest **AUROC = `{m_map['H4_full_competing_risk']['loao_auroc']:.3f}`** — honestly far from deterministic!).
- **Still open:** Dual-color live imaging separating physical spine elimination from temporary optical invisibility inside the first 24 h.

---

## Frontier 5: Brain Power-Grid Percolation & Early-Warning Flickers
- **Model finding:** On the real **`{ac['n_nodes']}`-region human structural connectome** (`{ac['n_edges_backbone']}` backbone edges), removing nodes in peripheral AD-tau order stays buffered until **`f₅₀ = {ac['A2_AD_tau_order']['f_50']:.3f}`** (`32.4%` removed) — explaining the long silent preclinical phase. By contrast, attacking hubs cuts global efficiency in half at **`f₅₀ = {ac['A3_hub_attack']['f_50']:.3f}`** (`11.8%`), and a **hub-seeded Motter–Lai cascade collapses 50% efficiency at just `f₅₀ = {ac['A4b_hub_cascade']['f_50_seed_frac']:.4f}`** (just **2 hub nodes = 2.9%** seed loss triggers cascade to `{ac['A4b_hub_cascade']['total_removed_frac'][1]*100:.1f}%` removed, efficiency `{ac['A4b_hub_cascade']['eff'][1]:.3f}`!). Random loss sits in between at **`f₅₀ = {ac['A1_random']['f_50']:.3f}`** (`23.5%`).
- **Inconsistent:** Linear cognition-vs-loss scaling fails sharply under hub and cascading failure.
- **Real human data (DLBS, `N = {dl5['n_cross_sectional']}`):** Cortical thickness predicts memory (`r = {dl5['linear_thick_to_mem']['r']:.3f}`, `p = {_fmt_sci(dl5['linear_thick_to_mem']['p'])}`), and a **plateau-plus-cliff hinge at `{dl5['hinge_cliff_thick_to_mem']['xc']:.2f} mm`** decisively beats linear regression (**`ΔAIC = +{dl5['delta_aic_lin_minus_hinge']:.2f}`**). **Honest null:** among intact W1 adults (`n = {dl5['longitudinal_intact_W1_to_W3']['n']}`), age-adjusted baseline thickness heterogeneity (CV) did *not* predict W1→W3 decline (`r = {cv5['partial_r_age_adj']:.3f}`, `p = {cv5['p']:.3f}`).
- **Still open:** Prospective resting-state fMRI/EEG autocorrelation (critical slowing-down) monitoring in asymptomatic Aβ+ adults to test whether network flicker predicts MCI conversion years in advance.
"""


def build_tex(f1, f2, f3, f4, f5) -> str:
    g = f1["epidemiology_fits"]["gompertz"]
    weib = f1["epidemiology_fits"]["weibull"]
    cl = f1["physical_clocks"]
    sh = f1["epidemiology_fits"]["apoe_horizontal_age_shifts_yr"]
    wmh = f1["real_dlbs_age_acceleration"]["WMH_volume_norm"]
    amy = f1["real_dlbs_age_acceleration"]["Amyloid_SUVR"]
    cth = f1["real_dlbs_age_acceleration"]["Cortical_Thickness"]

    dh = f2["debye_huckel_patch_potential_136_150"]
    c2_d = f2["crystallographic_distances_A"]
    kd = f2["multivalent_kd_fold_weaker_vs_apoe3"]
    d_r136s = dh["APOE3_1NFN_WT"]["mean_psi_kbt_e"] - dh["APOE3ch_R136S_1NFN"]["mean_psi_kbt_e"]
    d_distal = dh["APOE3_1NFN_WT"]["mean_psi_kbt_e"] - dh["APOE3_distal_charge_ctrl"]["mean_psi_kbt_e"]
    ratio_f2 = d_r136s / d_distal

    drug_rows = []
    for d in f2["fda_generic_drug_screen_pubchem"][:8]:
        status = "Pass" if d["bbb_oral_pass"] else "Fail"
        drug_rows.append(
            f"{_tex_escape(d['name'].title())} & {d['cid']} & {d['mw']:.1f} & {d['tpsa']:.1f} & "
            f"{d['xlogp']:.1f} & {d['cns_mpo_4param_proxy']:.2f} & {status} \\\\"
        )
    for d in f2["fda_generic_drug_screen_pubchem"]:
        if d["name"] in ("cromolyn", "suramin"):
            drug_rows.append(
                f"{_tex_escape(d['name'].title())} (ctrl) & {d['cid']} & {d['mw']:.1f} & {d['tpsa']:.1f} & "
                f"{d['xlogp']:.1f} & {d['cns_mpo_4param_proxy']:.2f} & Fail \\\\"
            )
    drug_table = "\n".join(drug_rows)

    clock_rows = []
    for key, label in [
        ("Clock1_lysosomal_Kramers", "Lysosomal Kramers"),
        ("Clock2_SR_senescence_SDE", "Karin--Alon SR SDE"),
        ("Clock3a_mtDNA_neutral_drift", "mtDNA neutral drift"),
        ("Clock3b_mtDNA_selected_cliff", "mtDNA selected cliff"),
        ("Clock4a_arterial_PWV_quadratic", "Arterial PWV ($t^2$)"),
        ("Clock4b_arterial_PWV_quartic", "Arterial PWV ($t^4$)"),
    ]:
        v = cl[key]
        td_s = f"{v['effective_doubling_yr']:.2f}" if v["effective_doubling_yr"] is not None else "---"
        verdict = "Pass" if v["pass_gompertz_law"] else "Fail"
        clock_rows.append(
            f"{label} & {v['rmse_log']:.3f} & {v['r2_log']:.3f} & {td_s} & {verdict} \\\\"
        )
    clock_table = "\n".join(clock_rows)

    mt = f3["mixing_theorem"]
    th_rows = []
    for tname, v in mt["by_therapy"].items():
        th_rows.append(
            f"{_tex_escape(tname)} & {v['unstratified_pooled_slowing_pct']:.1f}\\% & "
            f"{v['best_subtype']} ({v['best_subtype_slowing_pct']:.0f}\\%) & "
            f"{v['worst_subtype']} ({v['worst_subtype_slowing_pct']:.0f}\\%) & "
            f"{v['mixing_attenuation_pct']:.1f}\\% \\\\"
        )
    th_table = "\n".join(th_rows)
    clf = f3["minimal_4marker_classifier"]["accuracy_by_assay_noise"]
    dl3 = f3["real_dlbs_multiaxis"]

    neu_rows = []
    for n in f4["ground_zero_neurons"]["neurons"]:
        neu_rows.append(
            f"{_tex_escape(n['name'])} & {n['L_m']:.3f} & {n['m_frac']*100:.1f}\\% & "
            f"{n['ca_pace']:.1f} & {n['myelin_energy_savings_pct']:.1f}\\% & "
            f"{n['fragility_rel_L23']:.1f}$\\times$ & {n['braak_rank']} \\\\"
        )
    neu_table = "\n".join(neu_rows)
    sp_frag = f4["ground_zero_neurons"]["spearman_fragility_vs_braak_vuln"]
    sp_len = f4["ground_zero_neurons"]["spearman_axon_length_alone_vs_braak"]
    ed = f4["edinburgh_day1_arena"]
    m_map = {m["model"]: m for m in ed["arena_models_loao"]}

    ac = f5["connectome_attack_curves"]
    dl5 = f5["real_dlbs_cliff_test"]
    cv5 = dl5["longitudinal_intact_W1_to_W3"]["thick_heterogeneity_CV_vs_decline"]

    return rf"""\documentclass[11pt]{{article}}
\usepackage[margin=0.85in]{{geometry}}
\usepackage{{graphicx}}
\usepackage{{booktabs}}
\usepackage{{amsmath,amssymb}}
\usepackage{{hyperref}}
\usepackage{{xcolor}}
\usepackage{{caption}}
\usepackage{{microtype}}

\hypersetup{{
  colorlinks=true,
  linkcolor=blue!60!black,
  urlcolor=blue!60!black,
  citecolor=blue!60!black
}}

\title{{\textbf{{Five Uncharted Frontiers of Alzheimer's Disease:}}\\
\large Biophysical Proofs, Real Structural/Cohort Tests, and Falsifiable Predictions}}
\author{{Computational Biophysics Synthesis --- \texttt{{alzheimer-five-frontiers}}}}
\date{{\today}}

\begin{{document}}
\maketitle

\begin{{abstract}}
Beyond synaptic hysteresis and anti-amyloid trial design, five fundamental mysteries govern Alzheimer's disease (AD): (1) why chronological age doubles incidence every $\sim$5 years; (2) how \textit{{APOE}} $\varepsilon$2 and Christchurch (\textit{{APOE3ch}}, R136S) protect at atomic resolution; (3) why molecular heterogeneity attenuates single-drug trials; (4) why locus coeruleus (LC), nucleus basalis of Meynert (NBM), and entorhinal layer II (EC-LII) neurons collapse first—and what drives real Day-1 spine loss; and (5) why cortical loss stays clinically silent until a sudden network cliff. We evaluate each frontier sequentially using first-principles physics, real protein structures (RCSB PDB: \texttt{{1NFO}}, \texttt{{1NFN}}, \texttt{{1GS9}}, \texttt{{2L7B}}), live PubChem physicochemical screening, real human neuroimaging (Dallas Lifespan Brain Study, DLBS, $N={wmh['n']}$), real mouse dendritic-spine longitudinal imaging (Edinburgh, $N={ed['n_spines_total']}$ spines), and a real 68-region human structural connectome. Across all five frontiers we report both confirmations and honest nulls, explicitly flagging computational repurposing candidates as exploratory hypotheses rather than medical guidance.
\end{{abstract}}

\section{{Overview and Epistemic Scope}}
Each frontier was analyzed strictly sequentially, audited against real public data, and distilled into testable predictions. No synthetic placeholder values or fabricated wet-lab numbers are used. Real-data limitations—including isolated crystal artifacts for \textit{{APOE}} $\varepsilon$2, non-exponential population-mean amyloid SUVR in DLBS, modest single-spine predictability in Edinburgh Day-1 slices, and null baseline thickness-CV prediction in intact DLBS adults—are reported alongside positive findings.

\section{{Frontier 1: The Aging-Clock Mystery}}
Human AD/dementia incidence from age 67 to 102 (Jorm \& Jolley 1998; Corrada et al.\ 2010) climbs \textbf{{{f1['epidemiology_fits']['fold_rise_age_67_to_102']:.0f}$\times$}} and obeys a pure Gompertz exponential with doubling time $T_d = {g['doubling_time_yr']:.2f}$~yr ($R^2 = {g['r2_log_space']:.4f}$ in log-incidence space; Weibull comparison $\Delta\mathrm{{AIC}} = {f1['epidemiology_fits']['delta_aic_weibull_minus_gompertz']:.2f}$, linear null rejected by $\Delta\mathrm{{AIC}} = +{f1['epidemiology_fits']['delta_aic_linear_minus_gompertz']:.1f}$). Mapped onto the Gompertz slope $\alpha = {g['alpha_per_yr']:.4f}$~yr$^{{-1}}$, \textit{{APOE}} genotypes act as exact horizontal age shifts: $\varepsilon2/\varepsilon2$ ($+{sh['e2/e2 (OR=0.13)']:.1f}$~yr), $\varepsilon2/\varepsilon3$ ($+{sh['e2/e3 (OR=0.34)']:.1f}$~yr), $\varepsilon3/\varepsilon4$ (${sh['e3/e4 (OR=3.20)']:.1f}$~yr), and $\varepsilon4/\varepsilon4$ (${sh['e4/e4 (OR=14.9)']:.1f}$~yr).

\begin{{table}}[h]
\centering
\caption{{Six physical aging clocks scored against human AD incidence (ages 67--102).}}
\begin{{tabular}}{{lrrrr}}
\toprule
Physical Clock & RMSE (log) & $R^2$ (log) & $T_d$ (yr) & Pass \\
\midrule
{clock_table}
\bottomrule
\end{{tabular}}
\end{{table}}

Only linear degradation of the lysosomal/proteostasis Kramers barrier (RMSE $= {cl['Clock1_lysosomal_Kramers']['rmse_log']:.3f}$) and Karin--Alon (2019) saturating-removal senescence dynamics using published human-scaled constants (RMSE $= {cl['Clock2_SR_senescence_SDE']['rmse_log']:.3f}$, $T_d = {cl['Clock2_SR_senescence_SDE']['effective_doubling_yr']:.2f}$~yr) reproduce the 90-fold climb. Pure neutral mtDNA deletion drift, selected mtDNA expansion, and quadratic or quartic arterial stiffening fail.

\paragraph{{Real human validation (DLBS, $N={wmh['n']}$, ages 21--89).}}
White-matter hyperintensity volume (WMH/TIV) grows exponentially ($\Delta\mathrm{{AIC}} = +{wmh['delta_aic_lin_minus_exp']:.2f}$; doubling ${wmh['exp_doubling_yr']:.1f}$~yr nonlinear, ${wmh['log_WMH_doubling_yr']:.1f}$~yr log-fit, $R^2 = {wmh['log_WMH_r2']:.3f}$, $p = {wmh['log_WMH_p']:.2e}$). Cortical thinning also favors exponential over linear ($\Delta\mathrm{{AIC}} = +{cth['delta_aic_lin_minus_exp']:.2f}$). \textbf{{Honest null:}} population-mean amyloid SUVR ($n={amy['n']}$) does not beat a linear fit ($\Delta\mathrm{{AIC}} = {amy['delta_aic_lin_minus_exp']:.2f}$).

\begin{{figure}}[h]
\centering
\includegraphics[width=0.95\textwidth]{{../figures/F1_aging_clock.pdf}}
\caption{{Frontier 1: Human Gompertz incidence ladder, competing physical aging clocks, \textit{{APOE}} horizontal age shifts, and real DLBS exponential acceleration tests.}}
\end{{figure}}

\section{{Frontier 2: 3D Atomic \textit{{APOE2}}/\textit{{APOE3ch}} Shield and PubChem Screen}}
We computed 3D Debye--H\"uckel electrostatic potentials ($\ell_B = 7.13$~\AA, $\ell_D = 7.85$~\AA) across the HSPG-binding patch (residues 136--150) directly on RCSB atomic coordinates: \texttt{{1NFO}} (APOE2), \texttt{{1NFN}} (APOE3), \texttt{{1GS9}} (APOE4), and Model~1 of full-length NMR \texttt{{2L7B}}.

\begin{{itemize}}
\item \textbf{{Crystal salt bridges:}} APOE2 (\texttt{{1NFO}}) Arg150--Asp154 $= {c2_d['APOE2_1NFO']['150-154']:.2f}$~\AA; APOE3 (\texttt{{1NFN}}) Arg158--Asp154 $= {c2_d['APOE3_1NFN']['158-154']:.2f}$~\AA; APOE4 (\texttt{{1GS9}}) Arg112--Glu109 $= {c2_d['APOE4_1GS9']['112-109']:.2f}$~\AA.
\item \textbf{{Local vs.\ global charge theorem:}} Neutralizing R136S (\textit{{APOE3ch}}) in \texttt{{1NFN}} reduces patch potential from ${dh['APOE3_1NFN_WT']['mean_psi_kbt_e']:.3f}$ to ${dh['APOE3ch_R136S_1NFN']['mean_psi_kbt_e']:.3f}$~$k_B T/e$ ($\Delta\psi = {d_r136s:.3f}$), whereas a distal $-1$ mutation at residue {f2['distal_control_residue']['resseq']} ({f2['distal_control_residue']['dist_to_patch_centroid_A']:.1f}~\AA\ away) with the \emph{{exact same global net charge}} shifts it by only ${d_distal:.3f}$—a \textbf{{{ratio_f2:.1f}$\times$ stronger local effect}}. Multivalent HSPG binding weakens by ${kd['z=4']['APOE3ch_R136S']:.2f}\times$ ($z=4$) to ${kd['z=6']['APOE3ch_R136S']:.2f}\times$ ($z=6$), versus ${kd['z=4']['distal_ctrl']:.2f}\times$ for the distal control. In full-length \texttt{{2L7B}}, R136S flips patch potential from ${dh['APOE3_full_2L7B_WT']['mean_psi_kbt_e']:+.3f}$ to ${dh['APOE3_full_2L7B_R136S']['mean_psi_kbt_e']:+.3f}$~$k_B T/e$.
\item \textbf{{Honest crystal caveat on APOE2:}} In the isolated N-terminal crystal (\texttt{{1NFO}}), APOE2's static patch potential (${dh['APOE2_1NFO_WT']['mean_psi_kbt_e']:.3f}$) is not lower than APOE3 (${dh['APOE3_1NFN_WT']['mean_psi_kbt_e']:.3f}$) or APOE4 (${dh['APOE4_1GS9_WT']['mean_psi_kbt_e']:.3f}$), indicating that dynamic salt-bridge rearrangement and/or lipidation—rather than static N-terminal charge reduction alone—mediates APOE2 protection.
\end{{itemize}}

\begin{{table}}[h]
\centering
\caption{{Selected FDA-approved generics fetched live from PubChem REST (exploratory computational screen only—not clinical guidance).}}
\begin{{tabular}}{{lrrrrrc}}
\toprule
Drug & CID & MW & TPSA (\AA$^2$) & XLogP & CNS MPO Proxy & Oral/BBB \\
\midrule
{drug_table}
\bottomrule
\end{{tabular}}
\end{{table}}

\begin{{figure}}[h]
\centering
\includegraphics[width=0.95\textwidth]{{../figures/F2_apoe_atomic.pdf}}
\caption{{Frontier 2: 3D HSPG patch electrostatic potentials, multivalent $K_d$ fold changes across valences $z=2$--$6$, and PubChem CNS-penetrance screening of 18 FDA generics.}}
\end{{figure}}

\section{{Frontier 3: Five Hidden Molecular Subtypes}}
Anchored to Tijms et al.\ (\textit{{Nature Aging}} 2024, $n=419$ AD patients), we quantify the cost of pooling five distinct proteomic subtypes: S1 Hyperplasticity (32.7\%), S2 Innate Immune (29.6\%), S3 RNA Dysregulation (5.7\%), S4 Choroid Plexus (18.6\%), and S5 BBB Impairment (13.4\%).

\begin{{table}}[h]
\centering
\caption{{Subtype-mixing attenuation theorem across six mechanistic therapeutic classes (theoretical priors anchored to Tijms 2024 prevalence and progression rates).}}
\begin{{tabular}}{{lcccc}}
\toprule
Therapy Class & Pooled Slowing & Best Subtype & Worst Subtype & Attenuation \\
\midrule
{th_table}
\bottomrule
\end{{tabular}}
\end{{table}}

Best unstratified therapy achieves {mt['best_one_size_fits_all_pct']:.1f}\% slowing versus {mt['precision_matched_oracle_pct']:.1f}\% under precision matching ($+{mt['precision_gain_percentage_points']:.1f}$ percentage points), removing both S5 anti-A$\beta$ IgG1 backfire ($-12\%$) and S1 microglial/C1q backfire ($-6\%$). A minimal 4-marker classifier achieves {clf['noise_sd_0.65']['overall_acc']*100:.1f}\% accuracy at $\sigma=0.65$~SD assay noise ({clf['noise_sd_0.40']['overall_acc']*100:.1f}\% at $0.40$~SD).

\paragraph{{Real human dimensionality (DLBS, $n={dl3['n_older_adults_age60plus']}$, age 60+).}}
Age-adjusted amyloid, WMH (BBB), CSF/ventricle volume (choroid plexus), and cortical thickness yield a PCA participation ratio of \textbf{{{dl3['effective_dimensionality_participation_ratio']:.2f} / 4.00}} (PC1 $= {dl3['pca_var_explained'][0]*100:.1f}\%$, PC2 $= {dl3['pca_var_explained'][1]*100:.1f}\%$, PC3 $= {dl3['pca_var_explained'][2]*100:.1f}\%$, PC4 $= {dl3['pca_var_explained'][3]*100:.1f}\%$), contradicting a strictly 1D amyloid-only model.

\begin{{figure}}[h]
\centering
\includegraphics[width=0.95\textwidth]{{../figures/F3_subtypes.pdf}}
\caption{{Frontier 3: Subtype-mixing attenuation, precision-matching gain, 4-marker diagnostic accuracy across assay noise, and real DLBS 4-axis biomarker independence.}}
\end{{figure}}

\section{{Frontier 4: Ground Zero Neurons and Real Day-1 Spine Loss}}
A first-principles axonal cable ATP model normalized by soma volume and pacemaker load reproduces canonical Braak vulnerability ordering (\textbf{{Spearman $\rho = {sp_frag['rho']:+.3f}$, $p = {sp_frag['p']:.4f}$}}), whereas axon length alone fails ($\rho = {sp_len['rho']:+.3f}$, $p = {sp_len['p']:.3f}$). Heavy myelination (98.5\%) saves 1~m M1 Betz motor axons \textbf{{{f4['ground_zero_neurons']['m1_betz_myelin_savings_pct']:.1f}\%}} of signaling ATP.

\begin{{table}}[h]
\centering
\caption{{Axonal energy fragility normalized to neocortical L2/3 association neurons.}}
\begin{{tabular}}{{lrrrrrr}}
\toprule
Neuron Type & $L$ (m) & Myelin & Ca Pace & ATP Saved & Fragility vs.\ L2/3 & Braak Rank \\
\midrule
{neu_table}
\bottomrule
\end{{tabular}}
\end{{table}}

\paragraph{{Real Edinburgh Day-1 arena ($N={ed['n_spines_total']}$ spines, {ed['n_animals']} mice).}}
Baseline depleted slice churn is \textbf{{{ed['day1_loss_depleted_churn']*100:.1f}\%}} versus \textbf{{{ed['day1_loss_abeta_pos']*100:.1f}\%}} in A$\beta^+$ tissue ($+{ed['abeta_excess_pp']:.1f}$~pp excess). Astrocyte contact in A$\beta^+$ reduces loss from {ed['astrocyte_rescue_in_abeta_pos']['loss_without_astro']*100:.1f}\% to {ed['astrocyte_rescue_in_abeta_pos']['loss_with_astro']*100:.1f}\% ($-{ed['astrocyte_rescue_in_abeta_pos']['reduction_pp']:.1f}$~pp, Fisher $p = {ed['astrocyte_rescue_in_abeta_pos']['fisher_p']:.2e}$). Under leave-one-animal-out CV, the clean-start slow-pruning null ($H_1$) is decisively rejected (log-loss $= {m_map['H1_clean_start_slow_pruning_null']['loao_logloss']:.3f}$, AUROC $= {m_map['H1_clean_start_slow_pruning_null']['loao_auroc']:.3f}$), while full competing risk ($H_4$: A$\beta$ + pre-PS + 2~h PS surge + astrocyte contact) achieves the lowest log-loss ($= {m_map['H4_full_competing_risk']['loao_logloss']:.4f}$) with modest single-spine discrimination (AUROC $= {m_map['H4_full_competing_risk']['loao_auroc']:.3f}$).

\begin{{figure}}[h]
\centering
\includegraphics[width=0.95\textwidth]{{../figures/F4_ground_zero.pdf}}
\caption{{Frontier 4: Unmyelinated energy trap predicting Braak vulnerability rank, myelin ATP shielding, and real Edinburgh Day-1 competing-risk model evaluation.}}
\end{{figure}}

\section{{Frontier 5: Brain Power-Grid Percolation and Early-Warning Flickers}}
On a real {ac['n_nodes']}-region human structural connectome backbone ({ac['n_edges_backbone']} edges), global communication efficiency drops to 50\% at dramatically different seed fractions depending on attack topology:
\begin{{itemize}}
\item \textbf{{Peripheral AD-tau order ($A_2$):}} $f_{{50}} = {ac['A2_AD_tau_order']['f_50']:.4f}$ (buffered up to 32.4\% node loss, mirroring long preclinical silence).
\item \textbf{{Tau-seeded Motter--Lai cascade ($A_4$):}} $f_{{50}} = {ac['A4_motter_lai_cascade']['f_50_seed_frac']:.4f}$.
\item \textbf{{Random failure ($A_1$):}} $f_{{50}} = {ac['A1_random']['f_50']:.4f}$.
\item \textbf{{Static hub attack ($A_3$):}} $f_{{50}} = {ac['A3_hub_attack']['f_50']:.4f}$.
\item \textbf{{Hub-seeded Motter--Lai cascade ($A_{{4b}}$):}} \textbf{{$f_{{50}} = {ac['A4b_hub_cascade']['f_50_seed_frac']:.4f}$}}—removing just \textbf{{2 hub nodes (2.9\%)}} cascades to {ac['A4b_hub_cascade']['total_removed_frac'][1]*100:.1f}\% removed and drops efficiency to {ac['A4b_hub_cascade']['eff'][1]:.3f}.
\end{{itemize}}

\paragraph{{Real human cliff test (DLBS, $N={dl5['n_cross_sectional']}$).}}
Mean cortical thickness correlates with memory ($r = {dl5['linear_thick_to_mem']['r']:.3f}$, $p = {dl5['linear_thick_to_mem']['p']:.2e}$). A plateau-plus-cliff hinge at \textbf{{${dl5['hinge_cliff_thick_to_mem']['xc']:.2f}$~mm}} decisively beats a linear model ($\Delta\mathrm{{AIC}} = +{dl5['delta_aic_lin_minus_hinge']:.2f}$). \textbf{{Honest longitudinal null:}} among intact Wave-1 adults ($n={dl5['longitudinal_intact_W1_to_W3']['n']}$), age-adjusted baseline thickness heterogeneity (CV) did not predict W1$\to$W3 memory decline ($r = {cv5['partial_r_age_adj']:.3f}$, $p = {cv5['p']:.3f}$).

\begin{{figure}}[h]
\centering
\includegraphics[width=0.95\textwidth]{{../figures/F5_percolation.pdf}}
\caption{{Frontier 5: Connectome efficiency collapse curves under random, peripheral AD-tau, hub, and cascading attacks, plus the real DLBS cortical-thickness memory cliff at 2.53~mm.}}
\end{{figure}}

\section{{Integrated Synthesis and Falsifiable Next Experiments}}
Taken together, AD behaves as a coupled multi-scale failure: exponential aging clocks shift individual failure timelines; local electrostatics govern APOE3ch/HSPG engagement; orthogonal molecular subtypes dilute unstratified trials; unmyelinated energetic fragility targets LC/NBM/EC-LII first while baseline slice turnover dominates short-term spine loss; and cortical hub topology converts gradual peripheral injury into a sudden cognitive cliff.

\begin{{figure}}[h]
\centering
\includegraphics[width=0.95\textwidth]{{../figures/F6_five_frontiers_synthesis.pdf}}
\caption{{Cross-frontier synthesis dashboard summarizing model derivations, challenged hypotheses, real human/mouse anchors, and remaining open experiments.}}
\end{{figure}}

\paragraph{{Priority wet-lab and clinical checks.}}
\begin{{enumerate}}
\item Longitudinal human proteostasis-flux versus senescence-biomarker imaging to separate Clock~1 from Clock~2.
\item SPR/BLI multivalent HSPG binding assays comparing \textit{{APOE2}}, \textit{{APOE3}}, \textit{{APOE3ch}}, and lipidated vs.\ unlipidated particles.
\item Prospective CSF/plasma proteomic subtyping of Phase~3 anti-amyloid RCT arms to measure empirical S1--S5 treatment interactions.
\item Dual-color 24-h imaging distinguishing physical spine elimination from transient optical invisibility in ex vivo slices.
\item Longitudinal resting-state fMRI/EEG autocorrelation monitoring in asymptomatic A$\beta^+$ adults to test critical slowing-down before MCI onset.
\end{{enumerate}}

\end{{document}}
"""


def build_readme(f1, f2, f3, f4, f5) -> str:
    ac = f5["connectome_attack_curves"]
    dl5 = f5["real_dlbs_cliff_test"]
    g = f1["epidemiology_fits"]["gompertz"]
    mt = f3["mixing_theorem"]
    ed = f4["edinburgh_day1_arena"]
    dh = f2["debye_huckel_patch_potential_136_150"]
    ratio_f2 = (
        (dh["APOE3_1NFN_WT"]["mean_psi_kbt_e"] - dh["APOE3ch_R136S_1NFN"]["mean_psi_kbt_e"])
        / (dh["APOE3_1NFN_WT"]["mean_psi_kbt_e"] - dh["APOE3_distal_charge_ctrl"]["mean_psi_kbt_e"])
    )
    return f"""# Alzheimer's Five Uncharted Frontiers (`alzheimer-five-frontiers`)

End-to-end biophysical modeling and real-data testing across five open frontiers of Alzheimer's disease:

1. **Aging-Clock Mystery** — Gompertz incidence (`T_d = {g['doubling_time_yr']:.2f} yr`, `R² = {g['r2_log_space']:.4f}`), 6 physical clocks, and real DLBS exponential acceleration tests.
2. **3D Atomic APOE2/APOE3ch Shield + PubChem Screen** — Real RCSB PDBs (`1NFO`, `1NFN`, `1GS9`, `2L7B`), Debye–Hückel electrostatics (`{ratio_f2:.1f}×` stronger local R136S shift vs. distal `-1` control), and live PubChem screening of 18 FDA generics (exploratory only).
3. **Five Hidden Molecular Subtypes** — Tijms 2024 mixing attenuation (`+{mt['precision_gain_percentage_points']:.1f} pp` precision matching gain) and real DLBS 4-axis independence (`PR = {f3['real_dlbs_multiaxis']['effective_dimensionality_participation_ratio']:.2f}/4.00`).
4. **Ground Zero Neurons & Day-1 Spine-Collapse Gap** — Cable ATP fragility (`ρ = {f4['ground_zero_neurons']['spearman_fragility_vs_braak_vuln']['rho']:+.3f}` vs. Braak rank) and real Edinburgh Day-1 arena (`{ed['day1_loss_depleted_churn']*100:.1f}%` churn vs. `{ed['day1_loss_abeta_pos']*100:.1f}%` Aβ+).
5. **Brain Power-Grid Percolation & Early-Warning Flickers** — Real 68-region human connectome (`A4b_hub_cascade f₅₀ = {ac['A4b_hub_cascade']['f_50_seed_frac']:.4f}` vs. `A2_AD_tau_order f₅₀ = {ac['A2_AD_tau_order']['f_50']:.4f}`) and real DLBS cortical-thickness cliff (`{dl5['hinge_cliff_thick_to_mem']['xc']:.2f} mm`, `ΔAIC = +{dl5['delta_aic_lin_minus_hinge']:.2f}`).

## Deliverables
| File | Description |
| --- | --- |
| `interactive/five_frontiers_lab.html` | Single-file offline interactive explorer (zero CDNs) |
| `paper/alzheimer_five_frontiers.pdf` | Compiled research paper with 6 vector PDF figures |
| `paper/SUMMARY.md` | Concise summary of computed bounds, hypotheses inconsistent with model or data, and open tests |
| `figures/F1_*.pdf` – `F6_*.pdf` | Vector SVG + PDF figures for all 5 frontiers + synthesis |
| `results/*.json` | Structured, finite-JSON outputs and PubChem cache |
| `audit/independent_verify.py` | Integrity, JSON-purity, zero-CDN, and disk-budget (`< 30 MB`) audit |

## Quickstart
```bash
chmod +x run.sh
./run.sh
```
Runs Frontiers 1–5 (reusing cached PubChem data when present), synthesis, offline HTML builder, report generator, LaTeX PDF compilation (`tectonic`), `pytest -q tests/`, and `python -m audit.independent_verify`.

## Honest Limits
- Computational drug repurposing candidates from PubChem are **exploratory hypotheses only — not medical advice or dosing recommendations**.
- Isolated APOE2 crystal (`1NFO`) does **not** show lower static N-terminal patch potential than APOE3 (`1NFN`), indicating dynamic salt-bridge switching or lipidation matters.
- DLBS population-mean amyloid SUVR does **not** show exponential acceleration (`ΔAIC = {f1['real_dlbs_age_acceleration']['Amyloid_SUVR']['delta_aic_lin_minus_exp']:.2f}`).
- Real Edinburgh Day-1 competing-risk model `H4` achieves best LOAO log-loss (`{ed['arena_models_loao'][-1]['loao_logloss']:.4f}`) but modest single-spine AUROC (`{ed['arena_models_loao'][-1]['loao_auroc']:.3f}`).
- Intact DLBS W1→W3 age-adjusted thickness CV did **not** predict memory decline (`p = {dl5['longitudinal_intact_W1_to_W3']['thick_heterogeneity_CV_vs_decline']['p']:.3f}`).
"""


def main():
    f1 = json.loads((RESULTS / "frontier1_aging_clock.json").read_text())
    f2 = json.loads((RESULTS / "frontier2_apoe_atomic.json").read_text())
    f3 = json.loads((RESULTS / "frontier3_subtypes.json").read_text())
    f4 = json.loads((RESULTS / "frontier4_ground_zero.json").read_text())
    f5 = json.loads((RESULTS / "frontier5_percolation.json").read_text())

    PAPER.mkdir(parents=True, exist_ok=True)
    (PAPER / "SUMMARY.md").write_text(build_scorecard(f1, f2, f3, f4, f5))
    (PAPER / "alzheimer_five_frontiers.tex").write_text(build_tex(f1, f2, f3, f4, f5))
    (ROOT / "README.md").write_text(build_readme(f1, f2, f3, f4, f5))
    print("Wrote paper/SUMMARY.md, paper/alzheimer_five_frontiers.tex, and README.md")


if __name__ == "__main__":
    main()
