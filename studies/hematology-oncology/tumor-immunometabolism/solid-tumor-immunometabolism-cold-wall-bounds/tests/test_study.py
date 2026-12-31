#!/usr/bin/env python3
"""Verification tests for Study #36 v2 (solid-tumor-immunometabolism-cold-wall-bounds)."""

import json
import math
import os

STUDY = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
RES = os.path.join(STUDY, "results")


def _assert_finite(obj):
    if isinstance(obj, dict):
        for v in obj.values():
            _assert_finite(v)
    elif isinstance(obj, list):
        for v in obj:
            _assert_finite(v)
    elif isinstance(obj, float):
        assert math.isfinite(obj), f"Non-finite value: {obj}"


def test_json_finiteness_and_theorems():
    fns = sorted(f for f in os.listdir(RES) if f.endswith(".json"))
    assert len(fns) == 6
    for fn in fns:
        _assert_finite(json.load(open(os.path.join(RES, fn), encoding="utf-8")))
    m1 = json.load(open(os.path.join(RES, "module1_symbolic_theorems.json"), encoding="utf-8"))
    assert m1["num_theorems"] == 14
    assert m1["all_symbolic_residuals_zero"] is True
    assert m1["total_random_numerical_draws"] == 7000


def test_geo7_cohorts_survival_and_echo301():
    m2 = json.load(open(os.path.join(RES, "module2_geo7_human_ici_cohorts.json"), encoding="utf-8"))
    assert m2["n_cohorts"] == 7
    assert m2["total_pretreatment_patients"] >= 250
    for c in m2["cohorts"]:
        assert c["n_panel_genes_present"] == 35
        assert c["IDO1_vs_IFNG_inducible_feedback"]["spearman_rho"] > 0.40
        assert c["TDO2_parallel_bypass_fraction"]["median_TDO2_fraction"] > 0.15
    g176 = next(c for c in m2["cohorts"] if c["cohort"] == "GSE176307")["extra"]
    assert g176["PFS_Cox_multi_Barrier_TMB_Cyto"]["converged"] is True
    g135 = next(c for c in m2["cohorts"] if c["cohort"] == "GSE135222")["extra"]
    assert g135["PFS_KM_MERI_high_vs_low"]["n_total"] == 27


def test_sc_tif_spatial_module6():
    m6 = json.load(open(os.path.join(RES, "module6_sc_tif_spatial_validation.json"), encoding="utf-8"))
    pa = m6["part_a_scrna_gse120575"]
    assert pa["biopsies_with_ge10_cd8"] == 48
    assert pa["donor_level_all_biopsies_NR_vs_R"]["tex_minus_tpex_mean"]["auroc"] > 0.75
    cc = m6["part_b_tif_metabolomics"]["human_ccRCC_eLife_95652"]
    assert cc["n_tif"] >= 40
    assert cc["theorem1_mct1_reversal_vs_measured_TIF"][0]["frac_human_ccRCC_TIF_exceeding_L_crit"] > 0.90
    pc = m6["part_c_spatial_gse240531"]
    assert pc["n_aois"] == 112
    assert pc["stroma_vs_panck_roi_level"]["Stroma_TGFB"]["auroc"] > 0.90


def test_pdb12_ensemble_and_artifacts():
    m3 = json.load(open(os.path.join(RES, "module3_pdb12_tme_biochemistry_audit.json"), encoding="utf-8"))
    assert m3["n_structures"] == 12
    m5 = json.load(open(os.path.join(RES, "module5_combination_reprogramming_ensemble.json"), encoding="utf-8"))
    assert m5["n_regimens"] == 9
    for i in range(1, 7):
        hits = [f for f in os.listdir(os.path.join(STUDY, "figures")) if f.startswith(f"fig{i}_") and f.endswith(".png")]
        assert len(hits) == 1
    pdf = os.path.join(STUDY, "paper", "solid_tumor_immunometabolism_cold_wall_bounds.pdf")
    assert os.path.exists(pdf) and os.path.getsize(pdf) > 50000
    html = open(os.path.join(STUDY, "interactive", "explorer.html"), encoding="utf-8").read()
    assert "http://" not in html and "https://" not in html
