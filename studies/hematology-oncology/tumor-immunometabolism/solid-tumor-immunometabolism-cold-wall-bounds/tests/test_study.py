#!/usr/bin/env python3
"""Verification tests for Study #36 (solid-tumor-immunometabolism-cold-wall-bounds)."""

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


def test_geo4_cohorts_and_echo301():
    m2 = json.load(open(os.path.join(RES, "module2_geo4_human_ici_cohorts.json"), encoding="utf-8"))
    assert m2["n_cohorts"] == 4
    assert m2["total_pretreatment_patients"] >= 170
    for c in m2["cohorts"]:
        assert c["n_panel_genes_present"] == 35
        assert c["IDO1_vs_IFNG_inducible_feedback"]["spearman_rho"] > 0.40
        assert c["TDO2_parallel_bypass_fraction"]["median_TDO2_fraction"] > 0.25


def test_pdb12_and_kinetics():
    m3 = json.load(open(os.path.join(RES, "module3_pdb12_tme_biochemistry_audit.json"), encoding="utf-8"))
    assert m3["n_structures"] == 12
    m4 = json.load(open(os.path.join(RES, "module4_tme_enzyme_kinetics_and_echo301.json"), encoding="utf-8"))
    c4 = [x for x in m4["mct1_warburg_reversal"]["curves_by_L_in"] if x["L_in_mM"] == 4.0][0]
    assert c4["L_crit_at_pH_6p5"] < c4["L_crit_at_pH_7p4"] / 5.0


def test_artifacts_exist_and_offline():
    for i in range(1, 6):
        hits = [f for f in os.listdir(os.path.join(STUDY, "figures")) if f.startswith(f"fig{i}_") and f.endswith(".png")]
        assert len(hits) == 1
    pdf = os.path.join(STUDY, "paper", "solid_tumor_immunometabolism_cold_wall_bounds.pdf")
    assert os.path.exists(pdf) and os.path.getsize(pdf) > 50000
    html = open(os.path.join(STUDY, "interactive", "explorer.html"), encoding="utf-8").read()
    assert "http://" not in html and "https://" not in html
