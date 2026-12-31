#!/usr/bin/env python3
"""Verification tests for Study #35 (urate-redox-transport-nucleation-gout-bounds)."""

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
    assert len(fns) == 5
    for fn in fns:
        _assert_finite(json.load(open(os.path.join(RES, fn), encoding="utf-8")))
    m1 = json.load(open(os.path.join(RES, "module1_symbolic_theorems.json"), encoding="utf-8"))
    assert m1["num_theorems"] == 10
    assert m1["all_symbolic_residuals_zero"] is True
    assert m1["total_random_numerical_draws"] == 5000


def test_pmc5451470_sign_reversal_invariants():
    m2 = json.load(open(os.path.join(RES, "module2_adh1b_aldh2_genetics_kinetics.json"), encoding="utf-8"))
    adh = m2["live_pmc5451470"]["table3_drinking_stratified"]["ADH1B_His_vs_ArgArg"]["all"]
    assert adh["reported_adjusted_OR"] > 1.5
    assert adh["fisher_p_H1_OR_gt_1"] < 0.01
    assert adh["fisher_p_H0_OR_lt_1"] > 0.99


def test_nhanes_and_pdb_invariants():
    m3 = json.load(open(os.path.join(RES, "module3_nhanes_paradox_and_alcohol_cohort.json"), encoding="utf-8"))
    pb = m3["pooled_paradox_and_ult_bounds"]
    assert pb["n_adults"] >= 8000
    assert pb["asymptomatic_frac_observed_weighted"] > 0.70
    assert pb["ult_adjusted_asymptomatic_frac_weighted"] > 0.70
    th = m3["temporal_holdout_1516_to_1718"]["all_gout"]
    assert th["M2_multifactor_renal_metabolic"]["auroc"] > th["M1_continuous_SUA"]["auroc"] > th["M0_threshold_gt6p8"]["auroc"]

    m4 = json.load(open(os.path.join(RES, "module4_pdb12_urat1_redox_structural_audit.json"), encoding="utf-8"))
    assert m4["n_structures"] == 12
    ac = m4["adh1b_arg47_vs_his47_comparison"]
    assert ac["Arg47_contacts_le_3p5A"] > ac["His47_contacts_le_3p5A"]


def test_artifacts_exist_and_offline():
    for i in range(1, 6):
        hits = [f for f in os.listdir(os.path.join(STUDY, "figures")) if f.startswith(f"fig{i}_") and f.endswith(".png")]
        assert len(hits) == 1
    pdf = os.path.join(STUDY, "paper", "urate_redox_transport_nucleation_gout_bounds.pdf")
    assert os.path.exists(pdf) and os.path.getsize(pdf) > 50000
    html = open(os.path.join(STUDY, "interactive", "explorer.html"), encoding="utf-8").read()
    assert "http://" not in html and "https://" not in html
