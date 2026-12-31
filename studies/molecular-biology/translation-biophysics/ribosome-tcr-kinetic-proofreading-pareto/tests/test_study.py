#!/usr/bin/env python3
"""Pytest verification suite for ribosome-tcr-kinetic-proofreading-pareto."""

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
    expected = [
        "module1_symbolic_theorems.json",
        "module2_ribosome_kinetics_pareto.json",
        "module3_tcr_proofreading_audit.json",
        "module4_dms_landscape_epistasis.json",
        "module5_structural_decoding_audit.json",
        "module6_deep_mechanistic_v2.json",
    ]
    for fn in expected:
        p = os.path.join(RES, fn)
        assert os.path.exists(p), f"Missing {p}"
        with open(p, encoding="utf-8") as fh:
            data = json.load(fh)
        _assert_finite(data, fn)


def test_symbolic_theorems_exact():
    with open(os.path.join(RES, "module1_symbolic_theorems.json"), encoding="utf-8") as fh:
        m1 = json.load(fh)
    assert m1["num_theorems"] == 12
    assert m1["all_symbolic_residuals_zero"] is True
    assert m1["total_random_numerical_draws"] == 6000


def test_empirical_invariants():
    with open(os.path.join(RES, "module2_ribosome_kinetics_pareto.json"), encoding="utf-8") as fh:
        m2 = json.load(fh)
    assert m2["n_entries"] == 10
    assert m2["monte_carlo_uncertainty"]["n_draws"] == 2000
    ord_r = m2["monte_carlo_uncertainty"]["robust_orderings"]
    assert ord_r["P(A_SmP > A_WT_HiFi)"] > 0.99
    assert ord_r["P(v_WT_HiFi > v_SmP)"] > 0.99

    with open(os.path.join(RES, "module3_tcr_proofreading_audit.json"), encoding="utf-8") as fh:
        m3 = json.load(fh)
    assert m3["pettmann2021_multireceptor"]["fig3_total_rows"] == 70
    assert m3["pettmann2021_multireceptor"]["fig6_total_rows"] == 30
    assert m3["tischer2019_optogenetic"]["n_single_cells"] == 4134

    with open(os.path.join(RES, "module4_dms_landscape_epistasis.json"), encoding="utf-8") as fh:
        m4 = json.load(fh)
    assert m4["n_genotypes"] == 4176

    with open(os.path.join(RES, "module5_structural_decoding_audit.json"), encoding="utf-8") as fh:
        m5 = json.load(fh)
    assert len(m5["tcr_pmhc_interface_audit"]) == 3
    for t in m5["tcr_pmhc_interface_audit"]:
        assert len(t["chains_selected"]["tcr_ab"]) == 2
        assert t["tcr_pmhc_contacts_4A"] > 100


def test_outputs_and_offline_explorer():
    figs = [
        "fig1_thermodynamic_pareto_wall.png",
        "fig2_ribosome_cross_kingdom_pareto.png",
        "fig3_tcr_multireceptor_proofreading.png",
        "fig4_trna_dms_epistasis_landscape.png",
        "fig5_unified_ribosome_tcr_scaling_and_structure.png",
        "fig6_deep_mechanistic_v2.png",
    ]
    for fn in figs:
        p = os.path.join(STUDY, "figures", fn)
        assert os.path.exists(p) and os.path.getsize(p) > 20000, f"Invalid figure: {p}"

    pdf = os.path.join(STUDY, "paper", "ribosome_tcr_kinetic_proofreading_pareto.pdf")
    assert os.path.exists(pdf) and os.path.getsize(pdf) > 100000, f"Invalid PDF: {pdf}"

    html_path = os.path.join(STUDY, "interactive", "explorer.html")
    assert os.path.exists(html_path)
    html = open(html_path, encoding="utf-8").read()
    assert not re.search(r"https?://", html), "External URL detected in offline explorer.html!"
