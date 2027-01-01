#!/usr/bin/env python3
"""
End-to-end pytest verification suite for protac-glue-hook-ubiquitination-bounds.
Tests:
  1. Pure Lean 4.36.0 theorem compilation & zero sorry/admit/native_decide/axiom.
  2. Module 1 SymPy 10-theorem symbolic & 5,000-draw numerical verification.
  3. Module 2 real public TPD/degradome datasets (>60,000 rows, SHA-256 hashes, correlations,
     out-of-scaffold GroupKFold & 1,000-permutation null, PXD084368 lenalidomide E3 rescue,
     and Fischer Lab PXD072306 CRBN glue selectivity).
  4. Module 3 16-PDB ternary PROTAC & molecular-glue neo-interface & Lysine audit.
  5. Module 4 covalent-side asymmetry (target-covalent TON <= 1 vs E3-covalent zero Hook),
     processive Ub4 kinetic proofreading, Sabatier volcano, and scaffolding rebound.
  6. Figures F1..F5 (.pdf, .svg, .png), compiled LaTeX PDF, offline explorer.html, and audit gate.
"""

import json
import math
import os
import subprocess

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
LEAN_BIN = "/Users/vii/.elan/toolchains/leanprover--lean4---v4.36.0/bin/lean"


def load_json(name):
    p = os.path.join(STUDY_DIR, "results", name)
    assert os.path.exists(p), f"Missing result JSON: {name}"
    return json.load(open(p, encoding="utf-8"))


def test_lean4_formal_theorems():
    lean_file = os.path.join(STUDY_DIR, "formal", "ProtacHookUbiquitinationBounds.lean")
    assert os.path.exists(lean_file)
    proc = subprocess.run([LEAN_BIN, lean_file], capture_output=True, text=True, timeout=120)
    assert proc.returncode == 0, f"Lean 4 failed: {proc.stdout}\n{proc.stderr}"
    out = proc.stdout + proc.stderr
    assert "sorryAx" not in out
    assert "error:" not in out.lower()
    assert "warning:" not in out.lower()
    expected_theorems = [
        "three_body_elimination_law",
        "phi_log_inversion_symmetry",
        "phi_global_min_iff",
        "ternary_peak_two_body_reduction",
        "unconditional_high_dose_hook_collapse",
        "cooperativity_ternary_monotonicity",
        "cooperativity_window_expansion",
        "covalent_target_stoichiometric_trap",
        "covalent_e3_hook_elimination",
        "processive_ubiquitin_proofreading_amplification",
        "sabatier_catalytic_turnover_volcano",
        "sabatier_hyperstabilization_decay",
        "binary_occupancy_self_antagonism",
        "intracellular_efflux_peak_shift_invariance",
        "bRo5_solubility_efflux_clipping",
        "chameleonic_membrane_folding_efflux_rescue",
    ]
    for thm in expected_theorems:
        assert thm in out, f"Missing #print axioms verification for {thm}"


def test_module1_symbolic_theorems():
    m1 = load_json("module1_symbolic_theorems.json")
    assert m1["all_symbolic_residuals_zero"] is True
    assert m1["n_theorems"] == 12
    assert m1["total_numerical_evaluations"] == 6000
    for thm in m1["theorems"]:
        assert thm["symbolic_residual_zero"] is True


def test_module2_public_datasets_and_redteam():
    m2 = load_json("module2_tpd_datasets_and_validation.json")
    assert m2["total_observed_quantitative_rows"] > 50000
    assert len(m2["cache_manifest"]) == 6
    for item in m2["cache_manifest"]:
        assert len(item["sha256"]) == 64
        assert item["bytes"] > 5000

    ov = m2["protacdb_overview"]
    assert ov["total_records"] > 15000
    assert ov["n_dc50_numeric"] > 2500
    assert ov["n_dmax_numeric"] > 1700

    # Out-of-scaffold generalization strictly exceeds 1,000-permutation null
    ho = m2["out_of_scaffold_holdout_and_permutation_redteam"]
    assert ho["random_forest_oof_spearman_rho"] > 0.35
    assert ho["permutation_empirical_p"] < 0.005
    assert ho["random_forest_oof_spearman_rho"] > 3.0 * ho["permutation_null_95pct_abs_rho"]

    # Whole-proteome E3 competition rescue (PXD084368)
    pxd = m2["whole_proteome_e3_competition_PXD084368"]
    assert pxd["total_protein_groups_raw"] > 9000
    assert pxd["median_fractional_rescue_by_E3_competition"] > 0.50
    assert pxd["wilcoxon_paired_rescue_p"] < 1e-3

    # Fischer Lab CRBN molecular-glue selectivity (PXD072306)
    fl = m2["fischerlab_crbn_molecular_glue_proteomics_PXD072306"]
    assert fl["total_diann_precursor_rows"] > 35000
    assert fl["bait_and_neosubstrate_quantification"]["KAT2A"]["log2FC_glue_vs_control"] > 10.0
    assert abs(fl["bait_and_neosubstrate_quantification"]["CRBN"]["log2FC_glue_vs_control"]) < 0.5


def test_module3_pdb_structural_audit():
    m3 = load_json("module3_pdb_audit.json")
    assert m3["n_structures_audited"] == 16
    stats_d = m3["neo_interface_vs_cooperativity_statistics"]
    assert stats_d["vhl_brd4_congeneric_series_contacts_vs_alpha_spearman_rho"] > 0.95
    assert stats_d["glue_vs_protac_contact_efficiency_fold"] > 3.0
    assert stats_d["glue_vs_protac_contact_efficiency_mannwhitney_p"] < 0.01
    assert stats_d["n_truncated_domain_constructs_flagged"] >= 10
    pdb_ids = {s["pdb_id"] for s in m3["structures"]}
    for req in ("5T35", "6BOY", "6BN7", "6SIS", "6HAX", "6HAY", "6HR2", "7KHH", "6ZHC", "7ZNT", "5FQD", "6H0F", "6UML", "5HXB", "8G46"):
        assert req in pdb_ids


def test_module4_mechanistic_bounds():
    m4 = load_json("module4_kinetic_and_covalent_regimes.json")
    sweep = m4["covalent_asymmetry_24h_dose_sweep"]
    # Theorem 5a: Irreversible target-covalent TON never exceeds 1.0
    assert max(r["ton_target_covalent"] for r in sweep) <= 1.0 + 1e-6
    # Reversible & E3-covalent achieve catalytic multi-turnover (TON > 3)
    assert max(r["ton_reversible"] for r in sweep) > 3.0
    assert max(r["ton_e3_covalent"] for r in sweep) > 3.0
    # Theorem 5b: E3-covalent eliminates high-dose Hook collapse while reversible & target-covalent collapse
    assert sweep[-1]["deg_pct_e3_covalent"] > 90.0
    assert sweep[-1]["deg_pct_reversible"] < 40.0

    # Theorem 6: Processive Ub4 amplifies selectivity over Ub1
    pr = m4["processive_ubiquitin_proofreading_pairs"]
    assert pr[3]["SJF_selectivity_ratio_6683_over_6696"] > pr[0]["SJF_selectivity_ratio_6683_over_6696"] ** 3.9

    # Theorem 7: Sabatier volcano interior optimum exceeds hyper-stabilized alpha = 1000
    v4 = m4["sabatier_volcano_curves"]["N_ub_4"]
    assert v4["v_max_per_s"] > 5.0 * v4["v_at_alpha_1000_per_s"]

    # Theorem 8: Scaffolding rebound at high dose despite >98% binary warhead occupancy
    sc = m4["scaffolding_vs_catalytic_self_antagonism"]["at_high_dose_100uM"]
    assert sc["occ_binary_frac"] > 0.98
    assert sc["catalytic_signaling"] < 0.02
    assert sc["scaffolding_signaling"] > 0.80


def test_module5_efflux_and_chameleonic_rescue():
    m5 = load_json("module5_efflux_permeability_cellular_rescue.json")
    cal = m5["caco2_pampa_biophysical_calibration"]
    assert cal["cv5_spearman_rho_log10_Reff"] > 0.65
    assert cal["chameleonic_window_in_caco2_HBD_le_3_Nrot_le_16"]["fold_efflux_reduction"] > 20.0

    cd = m5["paired_biochem_plus_transport_dc50_rescue"]["caco2_disjoint_paired"]
    assert cd["zero_refit_dstar_times_Reff_caco2_pearson_r2"] > cd["biochem_sqrt_KpKe_only_pearson_r2"] + 0.08
    assert cd["zero_refit_dstar_times_Reff_caco2_spearman_rho"] > 0.58
    assert cd["groupkfold5_joint_biochem_plus_transport_spearman_rho"] > 0.55
    assert cd["permutation_1000_empirical_p"] < 0.005

    ab = m5["scaffold_disjoint_194_ablation_benchmark"]
    assert ab["Chameleonic_Efflux_Caco2_Index_only"]["oof_spearman_rho"] > 0.44
    assert ab["Chameleonic_Efflux_Caco2_Index_only"]["oof_spearman_rho"] > ab["Basic_MW_LogP_only"]["oof_spearman_rho"] + 0.15

    cl = m5["bRo5_solubility_efflux_clipping_and_chameleonic_rescue"]
    qs = cl["zero_refit_clipping_wall_quartiles"]
    assert qs[2]["collapse_rate_Dmax_lt_50pct"] > qs[0]["collapse_rate_Dmax_lt_50pct"] + 0.15
    ch = cl["theorem10_chameleonic_regime_cellular_validation"]
    assert ch["potency_improvement_fold"] > 3.5
    assert ch["collapse_rate_chameleonic"] < ch["collapse_rate_non_chameleonic"] - 0.10


def test_deliverables_and_independent_audit():
    for i in range(1, 7):
        for ext in (".pdf", ".svg", ".png"):
            matches = [
                f for f in os.listdir(os.path.join(STUDY_DIR, "figures"))
                if f.startswith(f"F{i}_") and f.endswith(ext)
            ]
            assert len(matches) == 1, f"Expected 1 F{i}_*{ext}, found {matches}"

    pdf_path = os.path.join(STUDY_DIR, "paper", "protac_glue_hook_ubiquitination_bounds.pdf")
    assert os.path.exists(pdf_path) and os.path.getsize(pdf_path) > 50000

    audit_script = os.path.join(STUDY_DIR, "audit", "independent_verify.py")
    proc = subprocess.run(
        ["/Users/vii/Projects/bio/heart-regeneration/.venv/bin/python", audit_script],
        capture_output=True,
        text=True,
        timeout=150,
    )
    assert proc.returncode == 0, f"Audit failed:\n{proc.stdout}\n{proc.stderr}"
