"""End-to-end pytest verification suite for crispr-zero-atp-rloop-bystander-bounds."""

import glob
import json
import math
import os
import re
import subprocess

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
LEAN_BIN = "/Users/vii/.elan/toolchains/leanprover--lean4---v4.36.0/bin/lean"


def _load_json(name: str) -> dict:
    path = os.path.join(STUDY_DIR, "results", name)
    assert os.path.exists(path), f"Missing result artifact: {name}"
    with open(path, encoding="utf-8") as fh:
        return json.load(fh)


def test_lean4_formal_verification():
    lean_file = os.path.join(STUDY_DIR, "formal", "CrisprZeroAtpBounds.lean")
    assert os.path.exists(lean_file)
    content = open(lean_file, encoding="utf-8").read()
    assert "sorry" not in content
    assert "admit" not in content
    assert "native_decide" not in content
    assert not re.search(r"axiom\s+", content)
    for thm in [
        "rloop_splitting_harmonic",
        "zero_atp_speed_specificity_ceiling",
        "positional_specificity_decomposition",
        "tailWeight_antitone",
        "hnh_checkpoint_unmasking_tradeoff",
        "dual_mismatch_local_submultiplicative",
        "dual_mismatch_tail_epistasis",
        "bystander_purity_ceiling_poly",
        "bystander_purity_ceiling",
        "bystander_purity_attained",
        "pulsing_heterogeneity_invariance",
        "narrow_window_ceiling_strict_gain",
        "nickase_ugi_repair_partition",
        "selective_excision_bystander_shift",
        "atp_chromatin_remodeler_breaks_zero_atp_ceiling",
        "passive_nucleosome_breathing_zero_atp_bound",
    ]:
        assert f"theorem {thm}" in content

    proc = subprocess.run([LEAN_BIN, lean_file], cwd=STUDY_DIR, capture_output=True, text=True, timeout=90)
    assert proc.returncode == 0, f"Lean compilation failed: {proc.stdout}\n{proc.stderr}"
    assert "warning:" not in (proc.stdout + proc.stderr).lower()


def test_module1_symbolic_theorems():
    m1 = _load_json("module1_symbolic_theorems.json")
    assert m1["theorem_count"] == 12
    assert m1["all_symbolic_residuals_zero"] is True
    assert m1["all_monte_carlo_draws_passed"] is True
    assert m1["draws_per_theorem"] == 500
    assert m1["total_random_draws"] == 6000
    ref = {row["B"]: row["deterministic_ceiling_Y_max"] for row in m1["bystander_reference_table_r_eq_1"]}
    assert abs(ref[1] - 0.25) < 1e-6
    assert abs(ref[2] - 4.0 / 27.0) < 1e-5
    assert abs(ref[3] - 27.0 / 256.0) < 1e-5


def test_module2_crispr_rloop_kinetics():
    m2 = _load_json("module2_crispr_rloop_kinetics.json")
    assert m2["data_tag"] == "[OBSERVED DATA]"
    assert m2["total_target_variants_loaded"] > 10000
    vs = m2["variant_summaries"]
    # Theorem 3: Seed specificity strictly exceeds masked PAM-distal specificity in wtCas9
    assert vs["wtCas9"]["seed_1_8_mean_log10_S"] > 1.0
    assert abs(vs["wtCas9"]["distal_17_20_mean_log10_S"]) < 0.10
    assert vs["wtCas9"]["spearman_position_vs_log10_S"] < -0.40
    # Theorem 4: HiFi variants unmask PAM-distal specificity while reducing on-target speed
    for hifi in ["eSpCas9_1_1", "HypaCas9", "SpCas9_HF1"]:
        assert vs[hifi]["distal_17_20_mean_log10_S"] > vs["wtCas9"]["distal_17_20_mean_log10_S"] + 0.5
        assert vs[hifi]["on_target_speed_ratio_vs_wt"] < 1.0


def test_module3_pdb_hygiene_audit():
    m3 = _load_json("module3_pdb_audit.json")
    assert m3["data_tag"] == "[OBSERVED DATA]"
    assert 14 <= m3["structure_count"] <= 16
    assert m3["uniprot_references"]["Q99ZW2"]["spcas9_D10_H840_verified"] is True
    assert m3["catalytic_trap_structures_flagged"] >= 4
    geom = m3["hnh_docking_geometry_comparison"]
    assert geom["docked_mean_His840_to_DNA_P_A"] < geom["undocked_mean_His840_to_DNA_P_A"]
    assert geom["docking_displacement_shift_A"] > 10.0

    abe = [s for s in m3["structures"] if s["pdb_id"] == "6VPC"]
    assert len(abe) == 1
    assert "D10A_RuvC_inactivated" in abe[0]["catalytic_trap_flags"]
    assert abe[0]["tada_base_editor_pocket"] is not None


def test_module4_base_editor_bystander_bounds():
    m4 = _load_json("module4_base_editor_bystanders.json")
    assert m4["data_tag"] == "[OBSERVED DATA]"
    assert m4["total_csv_target_rows_loaded"] > 10000
    assert m4["total_evaluated_window_outcomes_ge50reads"] > 10000
    comp = m4["narrow_vs_wide_window_matched_comparison_HEK293T"]
    assert comp["n_matched_active_loci_B_ge_1"] > 500
    # Theorem 8: Narrow-window eA3A achieves lower bystander-to-target rate ratio and higher pure single-edit yield
    assert comp["eA3A_median_rho"] < comp["BE4_median_rho"] < comp["evoAPOBEC_median_rho"]
    assert comp["eA3A_mean_Y_pure"] > comp["BE4_mean_Y_pure"] > comp["evoAPOBEC_mean_Y_pure"]
    assert comp["eA3A_gt_BE4_wilcoxon_pvalue"] < 1e-10


def test_module5_repair_and_chromatin_rescue():
    m5 = _load_json("module5_repair_and_chromatin_rescue.json")
    assert m5["data_tag"] == "[OBSERVED DATA]"
    ugi = m5["cellular_repair_partitioning"]["causal_ugi_perturbation_HEK293T_eA3A"]
    assert ugi["n_matched_targets"] > 3000
    assert ugi["no_UGI_mean_transversion_share"] > ugi["plus_UGI_mean_transversion_share"] * 2.0
    assert ugi["transversion_surge_wilcoxon_p"] < 1e-50
    snf = m5["chromatin_breathing_and_atp_remodeling"]["snf2h_atp_remodeler_rescue"]
    assert snf["n_biological_replicates"] == 3
    assert snf["atp_remodeler_rate_acceleration_fold"] > 3.0
    assert snf["nucleosome_plus_Snf2h_ATP_120min_cleaved"] > snf["nucleosome_minus_Snf2h_120min_cleaved"] * 2.0
    hor = m5["chromatin_breathing_and_atp_remodeling"]["horlbeck2016_in_vivo_human_chromatin"]
    assert hor["total_human_sgrnas_evaluated"] > 15000
    assert hor["spearman_mnase_vs_activity"] < -0.10


def test_deliverables_and_offline_explorer():
    pdf_p = os.path.join(STUDY_DIR, "paper", "crispr_zero_atp_rloop_bystander_bounds.pdf")
    assert os.path.exists(pdf_p) and os.path.getsize(pdf_p) > 50000

    for idx in range(1, 7):
        for ext in ("pdf", "svg", "png"):
            matches = glob.glob(os.path.join(STUDY_DIR, "figures", f"F{idx}_*.{ext}"))
            assert len(matches) == 1 and os.path.getsize(matches[0]) > 2000

    html_p = os.path.join(STUDY_DIR, "interactive", "explorer.html")
    assert os.path.exists(html_p)
    html = open(html_p, encoding="utf-8").read()
    assert not re.search(r"https?://", html, flags=re.I)

    # All JSON values finite
    for fn in os.listdir(os.path.join(STUDY_DIR, "results")):
        if fn.endswith(".json"):
            obj = _load_json(fn)

            def _walk(x):
                if isinstance(x, dict):
                    for v in x.values():
                        _walk(v)
                elif isinstance(x, list):
                    for v in x:
                        _walk(v)
                elif isinstance(x, float):
                    assert math.isfinite(x)

            _walk(obj)
