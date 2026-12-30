"""Automated verification tests across Problems 1-8 and real data integrity."""

from __future__ import annotations

import json
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"
DATA = ROOT / "data"


def _load(name: str):
    p = RESULTS / name
    assert p.exists(), f"Missing {name}"
    raw = p.read_text()
    assert "NaN" not in raw and "Infinity" not in raw, f"Non-finite token in {name}"
    return json.loads(raw)


def test_problem1_apoe_audit_and_r61t_control():
    d = _load("problem1_fl_apoe_domain.json")
    assert d["anchor_residue_verification"]["61"]["wt_AF_P02649"] == "R"
    assert d["anchor_residue_verification"]["112"]["wt_AF_P02649"] == "C"
    assert d["anchor_residue_verification"]["158"]["wt_AF_P02649"] == "R"
    assert d["anchor_residue_verification"]["255"]["wt_AF_P02649"] == "E"
    # 2L7B must detect the 5 known engineered solubilizing mutations
    pos_set = {m["pos"] for m in d["nmr_2l7b_engineered_mutations"]}
    assert {257, 264, 269, 279, 287}.issubset(pos_set), f"Missing 2L7B mutations: {pos_set}"
    # R61T control should reduce E4-E3 magnitude relative to full-length APOE4
    kc = d["key_contrasts_eps12"]
    assert abs(kc["full_R61T_minus_E3_kbt"]) < abs(kc["full_E4_minus_E3_kbt"])


def test_problem2_sex_longevity_bounds():
    d = _load("problem2_sex_biology.json")
    h2a = d["demographic_longevity_H2A"]
    assert 50.0 < h2a["h2a_expected_female_case_share_pct"] < 70.0
    assert h2a["residual_female_to_male_bio_RR_needed"] > 0.8
    assert d["dlbs_real_imaging"]["n_total"] == 464
    assert d["dlbs_real_imaging"]["n_female"] + d["dlbs_real_imaging"]["n_male"] == 464


def test_problem3_axon_critical_length_monotonic():
    d = _load("problem3_axon_transport_death.json")
    lc = d["critical_lengths_mm"]
    assert lc["tau_0.0"] > lc["tau_0.5"] > lc["tau_1.0"] > lc["tau_1.5"] > 0.0
    # Short interneuron (1 mm) should not trigger SARM1 before long cholinergic axon (60 mm)
    short = d["archetype_neurons"][0]
    long_a = d["archetype_neurons"][-1]
    assert short["steady_state"]["nmnat2_distal_frac"] > long_a["steady_state"]["nmnat2_distal_frac"]


def test_problem4_cryoem_rung_spacing_and_fits():
    d = _load("problem4_copathology_crossseeding.json")
    assert len(d["cryoem_fibril_features"]) == 5
    for f in d["cryoem_fibril_features"]:
        assert 4.4 <= f["rung_spacing_A"] <= 5.2, f"Bad rung spacing for {f['pdb_id']}: {f['rung_spacing_A']}"
    fits = d["model_fits"]
    assert fits["H4B_pure_proteostasis"]["rmse"] < fits["H4A_pure_epitaxy"]["rmse"]


def test_problem5_brain_body_directional_physics():
    d = _load("problem5_brain_body_axis.json")
    assert d["sub5a_tcell_infiltration"]["atrophy_rescue_by_tcell_depletion_pct"] > 10.0
    assert d["sub5b_insulin_gsk3b"]["tau_phosphorylation_fold_jump_ir_02_vs_10"] > 1.2
    assert d["sub5c_vascular_pulsatility"]["bbb_leak_reduction_at_80_pct"] > 5.0


def test_problem6_epigenetic_clock_curvature():
    d = _load("problem6_epigenetic_dna_clock.json")
    assert 4.5 <= d["observed_gompertz_curvature"]["gompertz_doubling_yr"] <= 6.5
    assert d["H6A_armitage_doll"]["k_hits_fitted"] > 5.0
    assert d["H6A_armitage_doll"]["predicted_curvature_c_at_84p5"] < 0.0


def test_problem7_gse138852_real_data_integrity():
    d = _load("problem7_singlecell_validation.json")
    cs = d["cohort_summary"]
    assert cs["accession"] == "GSE138852"
    assert cs["n_cells_total"] == 13214
    assert cs["n_pooled_libraries"] == 6
    assert cs["n_panel_matched"] >= 55
    pa = d["pseudoreplication_audit"]
    assert 0 <= pa["n_surviving_pool_pseudobulk_p05"] <= pa["n_singlecell_hits_p01_d015"]


def test_problem8_chembl_mpo_and_tfr_bell_curve():
    d = _load("problem8_multitarget_pkpd.json")
    assert d["chembl_summary"]["n_scored"] >= 15
    for m in d["scored_molecules"]:
        assert 0.0 <= m["cns_mpo_total"] <= 6.0
    tfr = d["tfr_shuttle_model"]
    # Bell-shaped optimum: moderate affinity beats ultra-high affinity (2 nM)
    assert tfr["peak_brain_fold_vs_IgG"] > tfr["high_affinity_2nM_fold"]
    assert 25.0 <= tfr["optimal_kd_nM"] <= 600.0
    # Monotherapy GSI fails 70% suppression below 25% tox; combo beats GSI
    pk = d["pkpd_tradeoff"]
    assert pk["Combo_GSM_ABCA1"]["window"]["max_eff_below_tox25"] > pk["GSI"]["window"]["max_eff_below_tox25"]


def test_synthesis_completeness():
    d = _load("synthesis_verdicts.json")
    assert d["n_problems"] == 8
    assert len(d["scorecard"]) == 8
    assert len(d["key_falsifications"]) >= 4
