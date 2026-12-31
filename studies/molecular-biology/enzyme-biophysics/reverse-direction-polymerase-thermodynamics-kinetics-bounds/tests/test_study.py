#!/usr/bin/env python3
"""Pytest verification suite for reverse-direction-polymerase-thermodynamics-kinetics-bounds."""

import json
import math
import os
import re

STUDY = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
RES = os.path.join(STUDY, "results")


def _assert_finite(obj, path="root"):
    if isinstance(obj, dict):
        for k, v in obj.items():
            _assert_finite(v, f"{path}.{k}")
    elif isinstance(obj, list):
        for i, v in enumerate(obj):
            _assert_finite(v, f"{path}[{i}]")
    elif isinstance(obj, float):
        assert math.isfinite(obj), f"Non-finite value at {path}: {obj}"


def test_all_results_json_finite():
    for fn in [
        "module1_symbolic_theorems.json",
        "module2_thg1_tlp_vs_5to3_kinetics.json",
        "module3_pdb16_twometal_audit.json",
        "module4_polymerase_dms_landscape.json",
        "module5_four_class_design_blueprint.json",
    ]:
        p = os.path.join(RES, fn)
        assert os.path.exists(p), f"Missing {p}"
        _assert_finite(json.load(open(p, encoding="utf-8")), fn)


def test_symbolic_theorems_exact():
    m1 = json.load(open(os.path.join(RES, "module1_symbolic_theorems.json"), encoding="utf-8"))
    assert m1["num_theorems"] == 10
    assert m1["all_symbolic_residuals_zero"] is True
    assert m1["total_random_numerical_draws"] == 5000


def test_empirical_invariants():
    m2 = json.load(open(os.path.join(RES, "module2_thg1_tlp_vs_5to3_kinetics.json"), encoding="utf-8"))
    assert m2["n_atlas_entries"] == 12
    assert m2["live_parsed_thg1_tlp"]["PMC3985462_switch_fold_mm_over_wc"] > 10.0

    m3 = json.load(open(os.path.join(RES, "module3_pdb16_twometal_audit.json"), encoding="utf-8"))
    assert m3["n_structures"] == 16

    m4 = json.load(open(os.path.join(RES, "module4_polymerase_dms_landscape.json"), encoding="utf-8"))
    assert m4["pb1_mapped_3d_missense_rows"] > 11000
    assert m4["pb1_7nhx_alignment"]["sequence_identity_pct"] > 95.0
    assert m4["site_level_radial_tests"]["perm_null_200x_p_value"] < 0.05

    m5 = json.load(open(os.path.join(RES, "module5_four_class_design_blueprint.json"), encoding="utf-8"))
    assert m5["mc_draws"] == 2000


def test_outputs_and_offline_explorer():
    for i in range(1, 6):
        hits = [f for f in os.listdir(os.path.join(STUDY, "figures")) if f.startswith(f"fig{i}_") and f.endswith(".png")]
        assert hits and os.path.getsize(os.path.join(STUDY, "figures", hits[0])) > 20000
    pdf = os.path.join(STUDY, "paper", "reverse_direction_polymerase_bounds.pdf")
    assert os.path.exists(pdf) and os.path.getsize(pdf) > 100000
    html = open(os.path.join(STUDY, "interactive", "explorer.html"), encoding="utf-8").read()
    assert not re.search(r"https?://", html)
