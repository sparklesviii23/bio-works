#!/usr/bin/env python3
"""Deterministic verification suite for stochastic-cme-feedback-noise-suppression-bounds."""

import json
import math
import os
import re

STUDY = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
RES = os.path.join(STUDY, "results")


def load(fn):
    with open(os.path.join(RES, fn), encoding="utf-8") as fh:
        return json.load(fh)


def test_module1_symbolic_theorems():
    m1 = load("module1_symbolic_theorems.json")
    assert m1["n_theorems"] == 6
    assert m1["total_random_draws"] == 3000
    assert m1["all_symbolic_residuals_zero"] is True
    for t in m1["theorems"]:
        assert t["symbolic_residual"] == 0
        assert t["max_numerical_error"] < 1e-10


def test_module2_dual_lp_and_wonham():
    m2 = load("module2_finite_cme_lp_bounds.json")
    lp = m2["lp_certified_bounds"]
    assert len(lp) >= 8
    assert m2["summary"]["n_lp_cert_exceeds_lvp"] >= 3
    for r in lp:
        assert r["exact_fraction_spot_checks_passed"] is True
        assert r["F_LP_dual_certified_lo"] <= r["F_LP_primal_lo"] + 1e-6
        if r["F_best_step_CME_hi"] is not None:
            assert r["F_LP_dual_certified_lo"] <= r["F_best_step_CME_hi"] + 1e-3
    # Verify exact integer-lattice dominance at N1 = 0.5
    n05 = [r for r in lp if abs(r["N1"] - 0.5) < 1e-9]
    assert all(r["F_LP_dual_certified_lo"] >= 0.499 for r in n05)

    wr = m2["wonham_exact_gillespie"]
    assert all(p["F_Wonham_bang"] > p["F_LVP_Eq2"] for p in wr)
    # High-copy conservation identity within 5% Monte Carlo error
    hi_copy = [p for p in wr if p["N1_target"] >= 5.0]
    assert all(p["conservation_rel_error"] < 0.05 for p in hi_copy)


def test_module3_antithetic_and_dimer():
    m3 = load("module3_antithetic_stoichiometric.json")
    for r in m3["pure_aif_eta_inf"]:
        assert r["Fano"] > 1.0
        assert r["cov_identity_rel_err"] < 1e-6
        assert r["boundary_mass"] < 1e-7
    for r in m3["pure_aif_finite_eta_3d"]:
        assert r["Fano"] > 1.0
        assert r["cov_identity_rel_err"] < 1e-3
        assert r["boundary_mass"] < 1e-4
    # AIF-PI beats F = 1 while keeping exact mean adaptation
    assert any(r["Fano"] < 0.6 and r["adaptation_err_2x_dist"] < 1e-2 for r in m3["aif_pi_sweep"])
    # Dimer factorial vs continuous divergence at low N1
    df = m3["dimer_active_degradation"]["N1_0.8_factorial"][-1]
    dc = m3["dimer_active_degradation"]["N1_0.8_continuous_X2"][-1]
    assert df["Fano"] >= df["F_integer_lattice"] - 1e-6
    assert dc["Fano"] > df["Fano"] * 2.0
    assert df["LVP_eff_corrected"] > df["LVP_basal_apparent"]
    # Monte Carlo ordering probabilities
    op = m3["monte_carlo_ensemble"]["ordering_probabilities"]
    assert op["P_Pure_AIF_gt_1"] == 1.0
    assert op["P_AIF_PI_lt_Pure_AIF"] == 1.0
    assert op["P_Direct_Hill_gt_Diffusion_Bound"] == 1.0


def test_module4_empirical_audit():
    m4 = load("module4_empirical_single_cell.json")
    sm = m4["ecoli_smfish_jones_brewster_2014"]
    assert sm["n_total_cells"] > 80000
    assert sm["n_constitutive_replicates"] >= 40
    assert sm["n_regulated_replicates"] >= 40
    # Partial-identification intervals must contain area-adjusted estimate or bracket properly
    for r in sm["replicates_constitutive"] + sm["replicates_regulated"]:
        assert r["F_int_partial_id_lo"] <= r["F_area_adj"] + 1e-9
        assert r["F_area_adj"] <= r["F_int_partial_id_hi"] + 2.0
    pmc = m4["europe_pmc_audit"]["pmc_records"]
    assert {"PMC2996232", "PMC9214505", "PMC1681513"}.issubset(set(pmc.keys()))


def test_artifacts_and_offline_html():
    pdf = os.path.join(STUDY, "paper", "stochastic_cme_feedback_noise_suppression_bounds.pdf")
    assert os.path.exists(pdf) and os.path.getsize(pdf) > 50000
    html = open(os.path.join(STUDY, "interactive", "explorer.html"), encoding="utf-8").read()
    assert not re.search(r"https?://", html)
    figs = os.listdir(os.path.join(STUDY, "figures"))
    for i in range(1, 7):
        assert any(f.startswith(f"fig{i}_") and f.endswith(".png") for f in figs)
