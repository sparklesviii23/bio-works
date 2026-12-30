"""Comprehensive pytest suite verifying all 7 Alzheimer's Mysteries theorems,
disproofs, numerical stability, and real human dataset integrity."""

from __future__ import annotations

import json
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"


def _load(name: str):
    return json.loads((RESULTS / name).read_text())


def test_m1_saddle_node_ghost_and_real_dlbs():
    d = _load("mystery1_trigger.json")
    assert abs(d["saddle_node_theorem"]["g_prime_at_Ac"]) < 1e-6
    assert abs(d["saddle_node_theorem"]["g_peak_at_Vc"] - 1.0) < 1e-6
    slope = d["ghost_scaling_and_arena"]["loglog_slope_small_eps"]
    assert -0.53 <= slope <= -0.47, f"Ghost slope {slope} deviated from -0.5"
    assert not d["ghost_scaling_and_arena"]["trigger_arena"]["infection_pulse_healthy_young"]["tipped_to_high"]
    assert d["ghost_scaling_and_arena"]["trigger_arena"]["infection_pulse_supercritical"]["tipped_to_high"]
    assert d["real_dlbs_test"]["n_cross_sectional_w1"] >= 250
    assert d["real_dlbs_test"]["bifurcation_variance_surge"]["var_ratio_65plus_vs_under55"] > 5.0


def test_m2_apoe4_disproof_and_e2_shield():
    d = _load("mystery2_apoe4.json")
    assert d["summary_passes"]["single_arm"] == "0/4"
    assert d["summary_passes"]["two_arm"] == "0/6"
    assert d["summary_passes"]["three_arm"] == "0/4"
    assert not d["summary_passes"]["four_arm_synergy"]
    assert d["summary_passes"]["four_arm_asymmetric_e2"]
    sh = d["stage_shapley_attribution"]
    assert sh["pre_plaque_age45_55"]["dominant_arm"] == "amyloid_clearance"
    assert sh["clinical_dementia_A+T+"]["dominant_arm"] == "microglial_ldam"
    assert d["real_human_aria_e4_gradient"]["ratio_hom_vs_noncarrier"] > 2.5


def test_m3_selective_vulnerability_real_dlbs():
    d = _load("mystery3_vulnerability.json")
    assert d["n_regions"] == 68
    rho_tau = d["law_evaluation_real_dlbs"]["V5_unified_tau_law"]["DLBS_tau_W3_raw_suvr"]["rho"]
    rho_tex = d["law_evaluation_real_dlbs"]["V5_unified_tau_law"]["DLBS_tau_excess_Apos_minus_Aneg"]["rho"]
    assert rho_tau > 0.45
    assert rho_tex > 0.30
    ortho = d["spatial_orthogonality"]["real_dlbs_amy_excess_vs_tau_excess"]["rho"]
    assert abs(ortho) < 0.35


def test_m4_spectral_radius_part_vs_ad():
    d = _load("mystery4_tau_spread.json")
    assert d["part_vs_ad_simulation"]["PART_rho_M0"] < 1.0
    assert d["part_vs_ad_simulation"]["AD_rho_M085"] > 1.0
    assert d["part_vs_ad_simulation"]["PART_neocortex_mean"][-1] < 0.02
    assert d["part_vs_ad_simulation"]["AD_neocortex_mean"][-1] > 0.20
    mayo = d["real_mayo_part_vs_ad"]
    assert mayo["frac_neocortical_braak_ge5_high_amyloid"] > 5.0 * mayo["frac_neocortical_braak_ge5_low_amyloid"]
    assert d["blind_identifiability"]["longitudinal_low_noise_0.005"]["T1_vs_rest_acc"] > 0.90


def test_m5_resilience_ceiling_and_dlbs_masking():
    d = _load("mystery5_resilience.json")
    ex = d["mortality_and_reserve_theory"]["extreme_genetic_resilience_proof"]
    assert ex["APOE3ch_homozygote"]["required_pure_reserve_SD_if_no_shield"] > 6.0
    assert not ex["APOE3ch_homozygote"]["biologically_possible_by_reserve_alone"]
    assert ex["APOE3ch_homozygote"]["minimum_required_slope_shield_sigma"] > 0.70
    assert 0.15 < d["real_dlbs_resilience"]["masked_decline_fraction"] < 0.60


def test_m6_dual_trial_ceiling():
    d = _load("mystery6_copathology.json")
    sp = d["clarity_ad_72_9pct_unslowed_decomposition"]
    total = sp["slowed_by_drug_pct"] + sp["unslowed_ad_tau_lag_pct"] + sp["unslowed_non_ad_copathology_pct"]
    assert abs(total - 100.0) < 1e-6
    assert d["symptomatic_amyloid_monotherapy_ceiling_D1yr"]["independent_copath_pct"] < 40.0
    assert d["symptomatic_amyloid_monotherapy_ceiling_D1yr"]["cross_seed_25pct_pct"] < 45.0


def test_m7_temporal_lead_trap_and_dlbs_aneg():
    d = _load("mystery7_wildcards.json")
    assert d["temporal_lead_inversion_trap"]["trap_confirmed"]
    rec = d["temporal_lead_inversion_trap"]["post_clearance_W_reduction_frac_10yr"]
    assert rec["C3_pure_bystander"] > rec["C2_bidirectional_amplifier"] > rec["C1_upstream_driver"]
    dw = d["real_dlbs_abeta_negative"]["abeta_neg_age_progression"]
    assert dw["log_WMH_vs_age"]["rho"] > 0.45 and dw["log_WMH_vs_age"]["p"] < 1e-10
    assert dw["CortWM_vs_age"]["rho"] < -0.25 and dw["CortWM_vs_age"]["p"] < 1e-4


def test_unified_synthesis_ordering_and_monotone_timing():
    syn = _load("unified_synthesis.json")
    gt = syn["genotype_trajectories"]
    assert gt["e4/e4"]["age_dementia_15SD"] < gt["e3/e4"]["age_dementia_15SD"] < gt["e3/e3"]["age_dementia_15SD"]
    assert gt["e2/e2"]["age_dementia_15SD"] > gt["e3/e3"]["age_dementia_15SD"]
    assert gt["APOE3ch_hom"]["age_dementia_15SD"] > gt["e3/e3"]["age_dementia_15SD"]
    mv = _load("master_verdicts.json")
    assert len(mv["mysteries"]) == 7
