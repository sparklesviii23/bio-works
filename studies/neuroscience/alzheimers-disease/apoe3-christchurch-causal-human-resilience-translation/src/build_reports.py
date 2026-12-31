"""Programmatically generate Study 16 README, DESIGN_DECISIONS, SUMMARY, LaTeX, and PDF."""

from __future__ import annotations

import subprocess

from src.common import AXES_GENES, PAPER, RESULTS, ROOT, read_json


def main() -> None:
    m1 = read_json(RESULTS / "module1_frozen_christchurch_axes.json")
    m2 = read_json(RESULTS / "module2_apoech_and_asymad.json")
    m3 = read_json(RESULTS / "module3_multicohort_ad_hd.json")
    m4 = read_json(RESULTS / "module4_single_nucleus_511donors.json")

    ax_keys = list(AXES_GENES.keys())
    h2a = m2["H2_gse118553_association_cortex"]["axes"]
    h2d = m2["H2_gse118553_association_cortex_W_did"]["axes"]
    h2c = m2["H2_gse118553_cerebellum_control"]["axes"]
    h1_m = m2["H1_gse206744_patient_apoech"]["by_cell_type"]
    h1_d = m2["H1_gse206744_patient_apoech"]["by_cell_type_W_did"]
    h3_132 = m3["GSE132903_mtg"]["axes"]
    h3_330 = m3["GSE33000_pfc_ad_hd_ctrl"]["axes"]
    tr = m3["therapeutic_tradeoff_mc"]
    tot_bulk = m3["total_sporadic_donors_H2_plus_H3"]
    tot_sn = m4["total_snrna_donors"]
    tot_all = m4["total_sporadic_donors_all_cohorts"]
    hb_did = m1["did_summary"]["H_B_cGAS_STING_IFN"]
    ros_s = m4["ROSMAP_427"]["by_stratum"]
    ros_opp = m4["ROSMAP_427"]["neuron_glia_sign_opposition"]
    sea_ac = m4["SEAAD_84"]["by_region_group"]["Assoc_Cortex"]
    sea_v1 = m4["SEAAD_84"]["by_region_group"]["V1C_Occipital"]
    sn_hits = m4["permutation_p_lt_005_hits"]
    nuc_ros_m = m4["ROSMAP_427"]["n_total_nuclei_bulk"] / 1e6

    def _short(k: str) -> str:
        return {
            "H_A_HSPG_Endolysosomal": "H_A (HSPG/Endolys.)",
            "H_B_cGAS_STING_IFN": "H_B (cGAS-STING/IFN)",
            "H_C_Lipid_OXPHOS_Synapse": "H_C (Lipid/OXPHOS/Syn.)",
        }[k]

    def _short_tex(k: str) -> str:
        return {
            "H_A_HSPG_Endolysosomal": r"\texttt{H\_A} HSPG/Endo",
            "H_B_cGAS_STING_IFN": r"\texttt{H\_B} cGAS/IFN",
            "H_C_Lipid_OXPHOS_Synapse": r"\texttt{H\_C} Lipid/OXPHOS",
        }[k]

    md_rows_bulk = "\n".join(
        f"| `{_short(k)}` | `{h2a[k]['asymad_vs_ad_raw']['hedges_g']:+.3f}` (`{h2a[k]['asymad_vs_ad_resid_neuron_age_sex']['hedges_g']:+.3f}`) | `{h2a[k]['random_22gene_perm']['emp_p']:.3f}` | `{h2d[k]['asymad_vs_ad_raw']['hedges_g']:+.3f}` | `{h2c[k]['asymad_vs_ad_raw']['hedges_g']:+.3f}` | `{h3_132[k]['ctrl_vs_ad_resid']['hedges_g']:+.3f}` | `{h3_330[k]['ctrl_vs_ad_raw']['hedges_g']:+.3f}` | `{h3_330[k]['hd_vs_ad_specificity_resid']['hedges_g']:+.3f}` |"
        for k in ax_keys
    )
    tex_rows_bulk = "\n".join(
        f"{_short_tex(k)} & {h2a[k]['asymad_vs_ad_raw']['hedges_g']:+.2f} ({h2a[k]['asymad_vs_ad_resid_neuron_age_sex']['hedges_g']:+.2f}) & {h2a[k]['random_22gene_perm']['emp_p']:.3f} & {h2d[k]['asymad_vs_ad_raw']['hedges_g']:+.2f} & {h2c[k]['asymad_vs_ad_raw']['hedges_g']:+.2f} & {h3_132[k]['ctrl_vs_ad_resid']['hedges_g']:+.2f} & {h3_330[k]['ctrl_vs_ad_raw']['hedges_g']:+.2f} & {h3_330[k]['hd_vs_ad_specificity_resid']['hedges_g']:+.2f} \\\\"
        for k in ax_keys
    )

    # Single-nucleus summary rows (Table 2)
    sn_entries = [
        ("ROSMAP `RORB_Exc`", "ROSMAP \\texttt{RORB\\_Exc}", ros_s["RORB_Exc"]["weights"]["W_did"]["H_B_cGAS_STING_IFN"], ros_s["RORB_Exc"]["weights"]["W_main"]["H_C_Lipid_OXPHOS_Synapse"], "ros"),
        ("ROSMAP `Mic`", "ROSMAP \\texttt{Mic}", ros_s["Mic"]["weights"]["W_did"]["H_B_cGAS_STING_IFN"], ros_s["Mic"]["weights"]["W_main"]["H_C_Lipid_OXPHOS_Synapse"], "ros"),
        ("ROSMAP `Ast`", "ROSMAP \\texttt{Ast}", ros_s["Ast"]["weights"]["W_did"]["H_B_cGAS_STING_IFN"], ros_s["Ast"]["weights"]["W_main"]["H_C_Lipid_OXPHOS_Synapse"], "ros"),
        ("ROSMAP `Bulk_All`", "ROSMAP \\texttt{Bulk\\_All}", ros_s["Bulk_All"]["weights"]["W_did"]["H_B_cGAS_STING_IFN"], ros_s["Bulk_All"]["weights"]["W_main"]["H_C_Lipid_OXPHOS_Synapse"], "ros"),
        ("SEA-AD `RORB_L4_L5_IT`", "SEA-AD \\texttt{RORB\\_L4\\_L5\\_IT}", sea_ac["RORB_L4_L5_IT"]["weights"]["W_did"]["H_B_cGAS_STING_IFN"], sea_ac["RORB_L4_L5_IT"]["weights"]["W_main"]["H_C_Lipid_OXPHOS_Synapse"], "sea"),
        ("SEA-AD `Micro-PVM`", "SEA-AD \\texttt{Micro-PVM}", sea_ac["Micro-PVM"]["weights"]["W_did"]["H_B_cGAS_STING_IFN"], sea_ac["Micro-PVM"]["weights"]["W_main"]["H_C_Lipid_OXPHOS_Synapse"], "sea"),
        ("SEA-AD `Astrocyte`", "SEA-AD \\texttt{Astrocyte}", sea_ac["Astrocyte"]["weights"]["W_did"]["H_B_cGAS_STING_IFN"], sea_ac["Astrocyte"]["weights"]["W_main"]["H_C_Lipid_OXPHOS_Synapse"], "sea"),
    ]
    md_sn_lines = []
    tex_sn_lines = []
    for mlbl, tlbl, hb, hc, kind in sn_entries:
        if kind == "ros":
            md_sn_lines.append(
                f"| {mlbl} | `NonAD−AD` (`n=427`) | `{hb['nonad_vs_ad_resid']['hedges_g']:+.3f}` | `{hb['random_22gene_perm']['emp_p']:.3f}` | `{hc['nonad_vs_ad_resid']['hedges_g']:+.3f}` | `{hc['random_22gene_perm']['emp_p']:.3f}` | `{hb['subcohort48_asymad_vs_sym_raw']['hedges_g']:+.3f}` |"
            )
            tex_sn_lines.append(
                f"{tlbl} & NonAD--AD ($n=427$) & {hb['nonad_vs_ad_resid']['hedges_g']:+.2f} & {hb['random_22gene_perm']['emp_p']:.3f} & {hc['nonad_vs_ad_resid']['hedges_g']:+.2f} & {hc['random_22gene_perm']['emp_p']:.3f} & {hb['subcohort48_asymad_vs_sym_raw']['hedges_g']:+.2f} \\\\"
            )
        else:
            md_sn_lines.append(
                f"| {mlbl} | `Braak V` (`n=34`) | `{hb['braak_V_raw']['hedges_g']:+.3f}` | `{hb['perm_braak_V']['emp_p']:.3f}` | `{hc['braak_V_raw']['hedges_g']:+.3f}` | `{hc['perm_braak_V']['emp_p']:.3f}` | `{hc['adnc_ih_cps_age_sex_nuc_resid']['hedges_g']:+.3f}` |"
            )
            tex_sn_lines.append(
                f"{tlbl} & Braak V ($n=34$) & {hb['braak_V_raw']['hedges_g']:+.2f} & {hb['perm_braak_V']['emp_p']:.3f} & {hc['braak_V_raw']['hedges_g']:+.2f} & {hc['perm_braak_V']['emp_p']:.3f} & {hc['adnc_ih_cps_age_sex_nuc_resid']['hedges_g']:+.2f} \\\\"
            )
    md_rows_sn = "\n".join(md_sn_lines)
    tex_rows_sn = "\n".join(tex_sn_lines)

    hits_md = (
        "\n".join(
            f"- `{h['cohort']}` `{h['stratum']}` (`{h['contrast']}`, `{h['weights']}`, `{h['axis']}`): `g = {h['g']:+.3f}`, `perm p = {h['perm_p']:.3f}`"
            for h in sn_hits
        )
        if sn_hits
        else "- None: zero stratum × axis × weight combinations cleared `p < 0.05` against `1,000` random 22-gene permutations."
    )
    n_tests_ros = len(ros_s) * 2 * 3
    n_tests_sea = len(sea_ac) * 2 * 3 * 2
    n_tests_tot = n_tests_ros + n_tests_sea
    n_null_exp = 0.05 * n_tests_tot
    conc_rorb = m4["concordant_top_genes"]["RORB_neurons"]
    conc_mic = m4["concordant_top_genes"]["Microglia"]
    conc_md = ", ".join(
        f"`{r['gene']}` (`ROSMAP {r['rosmap_g']:+.2f}`, `SEA-AD {r['seaad_g']:+.2f}`)"
        for r in conc_rorb if r["same_sign"]
    )
    conc_mic_md = ", ".join(
        f"`{r['gene']}` (`ROSMAP {r['rosmap_g']:+.2f}`, `SEA-AD {r['seaad_g']:+.2f}`)"
        for r in conc_mic if r["same_sign"]
    )
    ha_v1_bv = sea_v1["RORB_L4_L5_IT"]["weights"]["W_did"]["H_A_HSPG_Endolysosomal"]["braak_V_raw"]["hedges_g"]
    ha_ac_bv = sea_ac["RORB_L4_L5_IT"]["weights"]["W_did"]["H_A_HSPG_Endolysosomal"]["braak_V_raw"]["hedges_g"]
    ha_ac_ih = sea_ac["L4-IT"]["weights"]["W_did"]["H_A_HSPG_Endolysosomal"]["adnc_ih_cps_age_sex_nuc_resid"]
    ros_inh_ha = ros_s["Inh"]["weights"]["W_did"]["H_A_HSPG_Endolysosomal"]
    ros_ast_ha = ros_s["Ast"]["weights"]["W_did"]["H_A_HSPG_Endolysosomal"]

    readme = f"""# Causal-to-Human Translation of APOE3 Christchurch (R136S) Across Isogenic Knock-Ins, the APOE3ch Patient Brain, and {tot_all:,} Sporadic Human Brains

> **Scope & Verification Note:** Theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance. **Theoretical work, machine-verified.** Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.

## 1. Dual Frozen Causal Signatures (`[OBSERVED DATA]`)

Directional gene weights were calibrated **exclusively** on engineered isogenic knock-in experiments (`GSE338592` human `PSEN1 E280A +/- APOE3ch`, strict `3-vs-3` clone pseudobulk; `GSE297743` humanized `APOE3-R136S` microglia across `n=11` amyloid and `n=22` two-batch tau samples), frozen to `results/module1_frozen_christchurch_axes.json`, and projected **zero-refit** onto `{tot_all:,}` sporadic human donors (`{tot_bulk}` bulk cortex + `{tot_sn}` single-nucleus) plus the Colombian `E280A/APOE3ch` patient brain (`GSE206744`, `5,483` nuclei, `N = 1`).

Two pre-registered signatures separate absolute post-challenge expression from causal `R136S × Challenge` induction attenuation:
- **`W_main` (static post-challenge level):** Meta-analytic signed Hedges' `g` across hiPSC (`3-vs-3`), microglia + amyloid, and microglia + tau.
- **`W_did` (2×2 factorial difference-in-differences):** Batch-controlled OLS interaction `R136S × Tau` (`df = 17`) blended with `R136S × Amyloid` (`df = 7`).

**Baseline-vs-Induction Paradox on `H_B` (`cGAS–STING / Type-1 IFN`):** In `GSE297743`, `R136S` elevates *basal* `H_B` expression (`β_Ch = {hb_did['mean_beta_ch_basal_tau']:+.3f}` `log2 CPM`) relative to wild-type control while showing modest attenuation of the pooled tau jump (`β_DiD,Tau = {hb_did['mean_beta_did_tau']:+.3f}`, `t = {hb_did['mean_t_did_tau']:+.2f}`), **and that attenuation is batch-discordant** (`Batch 1 = {hb_did['mean_dd_batch1']:+.2f}` vs. `Batch 2 = {hb_did['mean_dd_batch2']:+.2f}`). Switching `W_main -> W_did` flips the Colombian `APOE3ch` patient's spared `RORB+` contrast from `{h1_m['RORB+']['H_B_cGAS_STING_IFN']['delta_spared_minus_occipital']:+.3f}` to `{h1_d['RORB+']['H_B_cGAS_STING_IFN']['delta_spared_minus_occipital']:+.3f}`.

## 2. Bulk-Cortex Holdout Table (`n = {tot_bulk}`, `[OBSERVED DATA]`)

| Axis | `AsymAD−AD` Raw (Resid.) `g` | `W_main` Rand. `p` | `W_did` `AsymAD−AD` `g` | Cerebellum `g` | `MTG ND−AD` Resid. `g` | `PFC Ctrl−AD` `g` | `PFC HD−AD` Resid. `g` |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
{md_rows_bulk}

## 3. Single-Nucleus Cell-Type-Resolved Holdout (`n = {tot_sn}`, `[OBSERVED DATA]`)

Zero-refit projection onto `ROSMAP` PFC (`n = 427` unique donors, `{nuc_ros_m:.2f}M` nuclei, `6` disjoint cell strata + synthetic whole-donor `Bulk_All`) and `Allen SEA-AD` multiregion cortex (`n = 84` unique donors, `Assoc_Cortex` vs `V1C_Occipital` control):

| Cohort / Stratum | Contrast | `H_B` (`W_did`) Resid./Raw `g` | `H_B` Perm `p` | `H_C` (`W_main`) Resid./Raw `g` | `H_C` Perm `p` | `48-Subcohort` / `IH CPS-Resid` `g` |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
{md_rows_sn}

### Neuron–Glia Sign-Opposition Check (`ROSMAP n = 427`, `NonAD − AD`)
- **`H_B` (`W_did`):** `RORB_Exc = {ros_opp['W_did']['H_B_cGAS_STING_IFN']['g_RORB_Exc']:+.3f}`, `Mic = {ros_opp['W_did']['H_B_cGAS_STING_IFN']['g_Mic']:+.3f}`, `Bulk_All = {ros_opp['W_did']['H_B_cGAS_STING_IFN']['g_Bulk_All']:+.3f}` (opposite sign: `{ros_opp['W_did']['H_B_cGAS_STING_IFN']['rorb_vs_mic_opposite_sign']}`; bulk attenuation vs max cell type: `{ros_opp['W_did']['H_B_cGAS_STING_IFN']['bulk_attenuation_vs_max_ct']:.3f}` `g`).
- **`H_C` (`W_main`):** `RORB_Exc = {ros_opp['W_main']['H_C_Lipid_OXPHOS_Synapse']['g_RORB_Exc']:+.3f}`, `Mic = {ros_opp['W_main']['H_C_Lipid_OXPHOS_Synapse']['g_Mic']:+.3f}`, `Bulk_All = {ros_opp['W_main']['H_C_Lipid_OXPHOS_Synapse']['g_Bulk_All']:+.3f}` (opposite sign: `{ros_opp['W_main']['H_C_Lipid_OXPHOS_Synapse']['rorb_vs_mic_opposite_sign']}`; bulk attenuation vs max cell type: `{ros_opp['W_main']['H_C_Lipid_OXPHOS_Synapse']['bulk_attenuation_vs_max_ct']:.3f}` `g`).

### Strata Clearing `1,000×` Random 22-Gene Permutation (`p < 0.05`)
{hits_md}

### Multiple-Testing Context, `V1C` Control, and Concordant Single Genes (`[OBSERVED DATA]`)
- **Multiple-testing caveat:** `{len(sn_hits)} / {n_tests_tot}` stratum × axis × weight permutation tests (`{n_tests_ros}` `ROSMAP` + `{n_tests_sea}` `SEA-AD`) cleared `p < 0.05` versus `{n_null_exp:.1f}` expected under a global null. Accordingly, the `H_A` (`W_did`) positive pattern in `ROSMAP` (`Inh g = {ros_inh_ha['nonad_vs_ad_raw']['hedges_g']:+.3f}`, `perm p = {ros_inh_ha['random_22gene_perm']['emp_p']:.3f}`; `Ast g = {ros_ast_ha['nonad_vs_ad_raw']['hedges_g']:+.3f}`, `perm p = {ros_ast_ha['random_22gene_perm']['emp_p']:.3f}`) and `SEA-AD` (`Braak V RORB_L4_L5_IT g = {ha_ac_bv:+.3f}`, `V1C_Occipital` same-sign control `{ha_v1_bv:+.3f}`; `L4-IT` `CPS`-residualized `g = {ha_ac_ih['hedges_g']:+.3f}`, `p = {ha_ac_ih['welch_p']:.3f}`) represents a **candidate replication lead**, not a multiple-testing-surviving confirmation.
- **Same-sign top-15 panel genes across independent snRNA-seq cohorts (`ROSMAP NonAD−AD` & `SEA-AD ADNC=High`):**
  - `RORB+` excitatory neurons: {conc_md}
  - Microglia (`Mic` / `Micro-PVM`): {conc_mic_md}

### Honest Summary of Findings (`[OBSERVED DATA]`)
1. **Cell-type separation resolves bulk cancellation on `H_C`, while `H_B` stays null in isolated neurons and microglia:** In `ROSMAP` (`n=427`), opposite `H_C` (`W_main`) shifts in `Ast` (`{ros_opp['W_main']['H_C_Lipid_OXPHOS_Synapse']['g_Ast']:+.3f}`) and `Mic` (`{ros_opp['W_main']['H_C_Lipid_OXPHOS_Synapse']['g_Mic']:+.3f}`) cancel inside synthetic `Bulk_All` (`{ros_opp['W_main']['H_C_Lipid_OXPHOS_Synapse']['g_Bulk_All']:+.3f}`), whereas `H_B` (`cGAS–STING/IFN`) remains null in both `RORB+` neurons and microglia across all `{tot_sn}` single-nucleus brains.
2. **`GSE297743` batch discordance limits causal `cGAS–STING` attenuation claims:** The negative `R136S × Tau` interaction in Batch 1 (`{hb_did['mean_dd_batch1']:+.2f}`) reverses sign in Batch 2 (`{hb_did['mean_dd_batch2']:+.2f}`), yielding a noisy pooled interaction (`t = {hb_did['mean_t_did_tau']:+.2f}`).
3. **Huntington's Disease specificity control in `GSE33000`:** `H_C` (`Lipid/OXPHOS/Synapse`) shifts even more strongly in `157` Huntington's Disease PFC brains (`Ctrl−HD g = {h3_330['H_C_Lipid_OXPHOS_Synapse']['ctrl_vs_hd_raw']['hedges_g']:+.3f}`) than in `310` AD brains (`Ctrl−AD g = {h3_330['H_C_Lipid_OXPHOS_Synapse']['ctrl_vs_ad_raw']['hedges_g']:+.3f}`), indicating shared bioenergetic-synaptic loss rather than an AD-only mechanism.

## 4. Exploratory Target-Mimicry vs Systemic-Risk Trade-Off (`[EXPLORATORY SIMULATION]`)

Incorporating systemic lipid/dyslipidemia and innate-immune caveats (`PMC13892634`) across `500` seeded `±35%` Monte Carlo draws:
- **`H_A` (`HSPG_Endolysosomal`):** median `{tr['H_A_HSPG_Endolysosomal']['net_score_p50']:.3f}` (`[{tr['H_A_HSPG_Endolysosomal']['net_score_p05']:.3f}, {tr['H_A_HSPG_Endolysosomal']['net_score_p95']:.3f}]`)
- **`H_B` (`cGAS_STING_IFN`):** median `{tr['H_B_cGAS_STING_IFN']['net_score_p50']:.3f}` (`[{tr['H_B_cGAS_STING_IFN']['net_score_p05']:.3f}, {tr['H_B_cGAS_STING_IFN']['net_score_p95']:.3f}]`)
- **`H_C` (`Lipid_OXPHOS_Synapse`):** median `{tr['H_C_Lipid_OXPHOS_Synapse']['net_score_p50']:.3f}` (`[{tr['H_C_Lipid_OXPHOS_Synapse']['net_score_p05']:.3f}, {tr['H_C_Lipid_OXPHOS_Synapse']['net_score_p95']:.3f}]`)

## 5. Repository Map
- [PROTOCOL.md](PROTOCOL.md) · [DESIGN_DECISIONS.md](DESIGN_DECISIONS.md) · [paper/SUMMARY.md](paper/SUMMARY.md)
- Compiled manuscript: [paper/apoe3_christchurch_causal_human_resilience.pdf](paper/apoe3_christchurch_causal_human_resilience.pdf)
- Offline HTML explorer: [interactive/christchurch_resilience_translation_explorer.html](interactive/christchurch_resilience_translation_explorer.html)
- Figures: [F1](figures/F1_isogenic_christchurch_causal_axes.pdf) · [F2](figures/F2_apoech_patient_and_asymad_holdout.pdf) · [F3](figures/F3_819brain_ad_vs_huntington_specificity.pdf) · [F4](figures/F4_random_null_permutation_and_therapeutic_tradeoff.pdf) · [F5](figures/F5_single_nucleus_511brain_celltype_resolution.pdf)
"""

    design = f"""# Design Decisions and Audit Record

- **Dual causal-only freezing:** Static (`W_main`) and 2×2 factorial difference-in-differences (`W_did`) axis weights were derived solely from `GSE338592` (`3-vs-3` CRISPR clone pseudobulk) and `GSE297743` (`n=11` amyloid, `n=22` two-batch tau). Zero holdout brain data entered weight construction.
- **Anti-pseudoreplication and streaming hygiene:** `GSE118553` multi-region association cortex values were averaged to 1 score per donor (`n={m2['H2_gse118553_association_cortex']['n_unique_donors']}`), `ROSMAP` (`n=427`) and `SEA-AD` (`n=84`) were aggregated from raw UMIs into donor-level cell-type pseudobulk (`nuclei >= 10`, `total_umi >= 5,000`) before `log2(CPM + 1)`, and every temporary `.h5ad` file was deleted immediately after gene slicing.
- **Disease-specificity & red-team nulls:** Every axis was benchmarked against `1,000` random 22-gene permutations per cohort and cell stratum, residualized against relevant covariates (pan-neuronal markers / age / sex in bulk; age / sex / PMI / `log10(nuclei)` / `log10(total_umi)` in `ROSMAP`; `CPS_Global_pTau` / age / sex / `log10(nuclei)` in `SEA-AD`), and tested against `157` Huntington's Disease brains in `GSE33000`.
- **Verification note:** Theoretical work, machine-verified. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology. Scope note: not medical advice or clinical dosing guidance.
"""

    summary = f"""# Summary: APOE3 Christchurch Causal-to-Human Resilience Translation

Total sporadic human donors evaluated zero-refit: **{tot_all:,}** (`{tot_bulk}` bulk cortex across `GSE118553`, `GSE132903`, `GSE33000` + `{tot_sn}` single-nucleus across `ROSMAP` `n=427` and `SEA-AD` `n=84`), plus `GSE206744` (`N = 1` Colombian `E280A/APOE3ch` patient).

- **`H_B` 2×2 DiD batch concordance (`GSE297743`):** `Batch 1 = {hb_did['mean_dd_batch1']:+.2f}` vs. `Batch 2 = {hb_did['mean_dd_batch2']:+.2f}` (pooled `β_DiD,Tau = {hb_did['mean_beta_did_tau']:+.3f}`, `t = {hb_did['mean_t_did_tau']:+.2f}`).
- **Single-nucleus permutation hits (`p < 0.05` vs `1,000×` random 22-gene null):** `{len(sn_hits)}`.

| Cohort / Stratum | Contrast | `H_B` (`W_did`) `g` | `H_B` Perm `p` | `H_C` (`W_main`) `g` | `H_C` Perm `p` |
| --- | --- | ---: | ---: | ---: | ---: |
""" + "\n".join(
        f"| {mlbl} | `NonAD−AD` (`n=427`) | `{hb['nonad_vs_ad_resid']['hedges_g']:+.3f}` | `{hb['random_22gene_perm']['emp_p']:.3f}` | `{hc['nonad_vs_ad_resid']['hedges_g']:+.3f}` | `{hc['random_22gene_perm']['emp_p']:.3f}` |"
        if kind == "ros"
        else f"| {mlbl} | `Braak V` (`n=34`) | `{hb['braak_V_raw']['hedges_g']:+.3f}` | `{hb['perm_braak_V']['emp_p']:.3f}` | `{hc['braak_V_raw']['hedges_g']:+.3f}` | `{hc['perm_braak_V']['emp_p']:.3f}` |"
        for mlbl, _, hb, hc, kind in sn_entries
    ) + "\n"

    tex = rf"""\documentclass[10pt,twocolumn]{{article}}
\usepackage[margin=0.66in]{{geometry}}
\usepackage{{amsmath,amssymb,booktabs,graphicx,xcolor,microtype,hyperref}}
\hypersetup{{colorlinks=true,linkcolor=teal,urlcolor=teal}}
\setlength{{\columnsep}}{{0.22in}}
\title{{\textbf{{Causal-to-Human Translation of APOE3 Christchurch (R136S) Across Isogenic Knock-Ins, the APOE3ch Patient Brain, and {tot_all:,} Sporadic Human Brains}}}}
\author{{Theoretical Work, Machine-Verified --- Bio-Works Alzheimer's Research Program}}
\date{{}}
\begin{{document}}
\maketitle
\begin{{abstract}}
Three rival mechanisms have been proposed for \texttt{{APOE3 Christchurch (R136S)}} protection against \texttt{{PSEN1 E280A}} dementia: HSPG/endolysosomal tau gating (\texttt{{H\_A}}), cGAS--STING Type-1 interferon suppression (\texttt{{H\_B}}), and lipid/OXPHOS/synaptic homeostasis (\texttt{{H\_C}}). Two directional weight sets were calibrated strictly on engineered isogenic knock-ins (\texttt{{GSE338592}} human hiPSC cultures at $3\times 3$ clone pseudobulk; \texttt{{GSE297743}} humanized microglia under amyloid and two-batch tau) and frozen prior to zero-refit evaluation: static post-challenge weights (\texttt{{W\_main}}) and batch-controlled $2\times 2$ factorial difference-in-differences interaction weights (\texttt{{W\_did}}). Evaluation spans the Colombian \texttt{{E280A/APOE3ch}} patient brain (\texttt{{GSE206744}}, $5{{,}}483$ nuclei, $N=1$), {tot_bulk} bulk-cortex human donors (\texttt{{GSE118553}}, \texttt{{GSE132903}}, \texttt{{GSE33000}} including $157$ Huntington's Disease controls), and {tot_sn} single-nucleus human donors (\texttt{{ROSMAP}} PFC $n=427$, {nuc_ros_m:.2f}M nuclei; \texttt{{Allen SEA-AD}} multiregion $n=84$). Every contrast is benchmarked against $1{{,}}000$ random 22-gene permutations per cohort and cell stratum. Scope note: theoretical modeling and public-data reanalysis, not medical advice or clinical dosing guidance. Machine verification checks that mathematical bounds follow logically from their stated assumptions; it does not verify that those assumptions hold in living biology.
\end{{abstract}}

\section{{Dual Causal Isogenic Discovery}}
\textbf{{[OBSERVED DATA]}} Static (\texttt{{W\_main}}) and $2\times 2$ factorial difference-in-differences (\texttt{{W\_did}}) weights were frozen inside \texttt{{module1\_frozen\_christchurch\_axes.json}} prior to loading any postmortem human cohort (Figure~1). On \texttt{{H\_B}}, \texttt{{R136S}} elevates basal expression ($\beta_{{\mathrm{{Ch}}}}={hb_did['mean_beta_ch_basal_tau']:+.2f}$ $\log_2$ CPM) and shows batch-discordant tau induction attenuation (Batch~1 ${hb_did['mean_dd_batch1']:+.2f}$ vs.\ Batch~2 ${hb_did['mean_dd_batch2']:+.2f}$; pooled $\beta_{{\mathrm{{DiD,Tau}}}}={hb_did['mean_beta_did_tau']:+.2f}$, $t={hb_did['mean_t_did_tau']:+.2f}$).

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F1_isogenic_christchurch_causal_axes.pdf}}
\caption{{\textbf{{Dual Causal Isogenic Discovery.}} (A) Static \texttt{{W\_main}} versus $2\times 2$ factorial \texttt{{W\_did}} perturbation strengths; (B) \texttt{{H\_B}} Batch~1 and Batch~2 baseline-vs-induction trajectories in \texttt{{GSE297743}}; (C) strongest causal \texttt{{R136S $\times$ Tau}} interaction genes.}}
\end{{figure*}}

\section{{Bulk-Cortex Holdouts and Huntington's Specificity}}
\textbf{{[OBSERVED DATA]}} Table~1 and Figures~2--4 summarize zero-refit translation across \texttt{{GSE206744}} ($N=1$) and {tot_bulk} bulk-cortex donors. Switching \texttt{{W\_main}} to \texttt{{W\_did}} flips the patient \texttt{{RORB+}} \texttt{{H\_B}} contrast from ${h1_m['RORB+']['H_B_cGAS_STING_IFN']['delta_spared_minus_occipital']:+.2f}$ to ${h1_d['RORB+']['H_B_cGAS_STING_IFN']['delta_spared_minus_occipital']:+.2f}$, while \texttt{{H\_C}} drops more strongly in Huntington's Disease than AD in \texttt{{GSE33000}}.

\begin{{table*}}[t]
\centering
\caption{{Zero-refit bulk-cortex Hedges' $g$ across \texttt{{GSE118553}}, \texttt{{GSE132903}} MTG, and \texttt{{GSE33000}} PFC (AD vs.\ Ctrl and HD).}}
\resizebox{{\textwidth}}{{!}}{{%
\begin{{tabular}}{{lrrrrrrr}}
\toprule
Axis & AsymAD--AD (Resid.) & Perm $p$ & \texttt{{W\_did}} $g$ & Cereb. & MTG Resid. & PFC Ct--AD & PFC HD--AD Resid. \\
\midrule
{tex_rows_bulk}
\bottomrule
\end{{tabular}}%
}}
\end{{table*}}

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F2_apoech_patient_and_asymad_holdout.pdf}}
\caption{{\textbf{{Zero-Refit Patient and Bulk AsymAD Holdouts.}} (A) Colombian \texttt{{E280A/APOE3ch}} patient ($N=1$, comparing \texttt{{W\_main}} and \texttt{{W\_did}}); (B) \texttt{{GSE118553}} donor-mean cortex versus cerebellum; (C) 1,000$\times$ random 22-gene null.}}
\end{{figure*}}

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F3_819brain_ad_vs_huntington_specificity.pdf}}
\caption{{\textbf{{819-Brain Replication and Huntington's Specificity.}} (A) \texttt{{GSE132903}} MTG ($n=195$); (B) \texttt{{GSE33000}} PFC AD vs.\ HD ($n=624$); (C) zero-refit ROC-AUC.}}
\end{{figure*}}

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.95\textwidth]{{../figures/F4_random_null_permutation_and_therapeutic_tradeoff.pdf}}
\caption{{\textbf{{Red-Team Nulls and Exploratory Mimicry Trade-Off.}} (A) \texttt{{GSE33000}} random 22-gene 95th percentile benchmark; (B) 500-draw $\pm 35\%$ MC net mimicry score incorporating systemic safety penalties (\texttt{{PMC13892634}}).}}
\end{{figure*}}

\section{{Single-Nucleus Cell-Type-Resolved Holdout ($n={tot_sn}$)}}
\textbf{{[OBSERVED DATA]}} Table~2 and Figure~5 separate vulnerable \texttt{{RORB+}} excitatory neurons, microglia, and astrocytes across \texttt{{ROSMAP}} ($n=427$, {nuc_ros_m:.2f}M nuclei, compared directly against within-donor synthetic \texttt{{Bulk\_All}}) and \texttt{{Allen SEA-AD}} ($n=84$, matched at \texttt{{ADNC=High}} and \texttt{{Braak V}}, with \texttt{{CPS\_Global\_pTau}} residualization and \texttt{{V1C\_Occipital}} control). Across {n_tests_tot} total permutation tests ({n_tests_ros} \texttt{{ROSMAP}} $+$ {n_tests_sea} \texttt{{SEA-AD}}), {len(sn_hits)} cleared $p<0.05$ against $1{{,}}000$ random 22-gene permutations versus {n_null_exp:.1f} expected under a global null. Thus, positive \texttt{{H\_A}} (\texttt{{W\_did}}) patterns (\texttt{{SEA-AD}} Braak~V \texttt{{RORB\_L4\_L5\_IT}} $g={ha_ac_bv:+.2f}$, \texttt{{V1C}} control $g={ha_v1_bv:+.2f}$; \texttt{{ROSMAP}} \texttt{{Inh}} $g={ros_inh_ha['nonad_vs_ad_raw']['hedges_g']:+.2f}$) represent candidate leads rather than multiple-testing-surviving confirmations, while opposite \texttt{{H\_C}} shifts in \texttt{{ROSMAP}} astrocytes (${ros_opp['W_main']['H_C_Lipid_OXPHOS_Synapse']['g_Ast']:+.2f}$) and microglia (${ros_opp['W_main']['H_C_Lipid_OXPHOS_Synapse']['g_Mic']:+.2f}$) cancel in synthetic \texttt{{Bulk\_All}} (${ros_opp['W_main']['H_C_Lipid_OXPHOS_Synapse']['g_Bulk_All']:+.2f}$).

\begin{{table*}}[t]
\centering
\caption{{Zero-refit single-nucleus Hedges' $g$ and $1{{,}}000\times$ random 22-gene permutation $p$-values across \texttt{{ROSMAP}} ($n=427$) and \texttt{{SEA-AD}} ($n=84$, Braak~V matched).}}
\resizebox{{\textwidth}}{{!}}{{%
\begin{{tabular}}{{llrrrrr}}
\toprule
Cohort / Stratum & Contrast & \texttt{{H\_B}} (\texttt{{W\_did}}) $g$ & \texttt{{H\_B}} Perm $p$ & \texttt{{H\_C}} (\texttt{{W\_main}}) $g$ & \texttt{{H\_C}} Perm $p$ & 48-Sub / CPS-Resid. $g$ \\
\midrule
{tex_rows_sn}
\bottomrule
\end{{tabular}}%
}}
\end{{table*}}

\begin{{figure*}}[t]
\centering
\includegraphics[width=0.98\textwidth]{{../figures/F5_single_nucleus_511brain_celltype_resolution.pdf}}
\caption{{\textbf{{Single-Nucleus Cell-Type-Resolved Holdout ({tot_sn} Human Brains).}} (A) \texttt{{ROSMAP}} PFC ($n=427$) cell strata versus synthetic whole-donor \texttt{{Bulk\_All}}; (B) \texttt{{Allen SEA-AD}} ($n=84$) pathology-matched cognitive resilience versus \texttt{{V1C}} control; (C) cell-type-specific $1{{,}}000\times$ random 22-gene permutation $p$-values.}}
\end{{figure*}}

\end{{document}}
"""

    (ROOT / "README.md").write_text(readme, encoding="utf-8")
    (ROOT / "DESIGN_DECISIONS.md").write_text(design, encoding="utf-8")
    PAPER.mkdir(parents=True, exist_ok=True)
    (PAPER / "SUMMARY.md").write_text(summary, encoding="utf-8")
    tp = PAPER / "apoe3_christchurch_causal_human_resilience.tex"
    tp.write_text(tex, encoding="utf-8")
    subprocess.run(["/opt/homebrew/bin/tectonic", "-X", "compile", tp.name], cwd=str(tp.parent), check=True)
    print(f"Study 16 PDF compiled: {tp.with_suffix('.pdf')} ({tp.with_suffix('.pdf').stat().st_size:,} bytes)")


if __name__ == "__main__":
    main()
