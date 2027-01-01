#!/usr/bin/env python3
"""Comprehensive pytest suite for allostery-folding-epistasis-identifiability.

Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import json
import math
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LEAN_BIN = Path("/Users/vii/.elan/toolchains/leanprover--lean4---v4.36.0/bin/lean")


def test_lean_formalization_compiles_cleanly() -> None:
    lean_file = ROOT / "formal" / "AllosteryEpistasisIdentifiability.lean"
    assert lean_file.exists()
    src = lean_file.read_text(encoding="utf-8")
    assert "import Mathlib" not in src
    for banned_tok in ("sorry", "admit", "native_decide", "axiom "):
        assert banned_tok not in src, f"Forbidden token {banned_tok!r} in Lean formalization"

    proc = subprocess.run(
        [str(LEAN_BIN), str(lean_file)],
        cwd=str(ROOT),
        capture_output=True,
        text=True,
        timeout=60,
    )
    assert proc.returncode == 0, f"Lean compile failed:\n{proc.stdout}\n{proc.stderr}"
    assert proc.stdout.strip() == "" and proc.stderr.strip() == "", (
        f"Lean emitted unexpected warnings/output:\n{proc.stdout}\n{proc.stderr}"
    )


def test_module1_symbolic_theorems() -> None:
    p = ROOT / "results" / "module1_symbolic_theorems.json"
    assert p.exists()
    d = json.loads(p.read_text(encoding="utf-8"))
    assert d["n_theorems"] == 12
    assert d["all_symbolic_residuals_zero"] is True
    assert d["total_numerical_draws"] == 6000
    assert d["max_numerical_error_overall"] < 1e-8
    for th in d["theorems"]:
        assert th["residual_is_zero"] is True
        assert th["n_random_draws"] == 500


def test_module2_dms_deconvolution() -> None:
    p = ROOT / "results" / "module2_dms_allostery_deconvolution.json"
    assert p.exists()
    d = json.loads(p.read_text(encoding="utf-8"))
    assert d["total_experimental_observations_audited"] > 500_000
    assert len(d["cache_manifest_sha256"]) == 8
    for item in d["cache_manifest_sha256"]:
        assert len(item["sha256"]) == 64 and item["size_bytes"] > 1000

    grb2 = d["ddpca_double_mutant_deconvolution"]["GRB2_SH3"]
    pdz3 = d["ddpca_double_mutant_deconvolution"]["PSD95_PDZ3"]
    assert grb2["zero_refit_double_mutant_holdout"]["r2_3state_thermodynamic_zero_refit"] > 0.80
    assert pdz3["zero_refit_double_mutant_holdout"]["r2_3state_thermodynamic_zero_refit"] > 0.85
    assert grb2["adversarial_200x_permuted_3d_distance_null"]["empirical_p_value"] < 0.01

    gb1 = d["gb1_multi_background_thermometer_holdout"]
    assert gb1["n_holdout_nham_ge_3"] == 147_193
    h3 = gb1["holdout_triples_nham3"]
    assert h3["rung4_two_bg_global_boltzmann_plus_contact_r2"] > 0.70
    assert h3["rung3_cross_study_3state_zero_coupling_r2"] > h3["rung1_wt_single_bg_multiplicative_r2"]
    assert h3["rung2_linear_pairwise_no_sigmoid_r2"] < 0.0

    tsu = d["tsuboyama_cell_free_proteolysis_double_mutants"]
    assert tsu["n_double_mutant_proteolysis_measurements"] > 250_000
    assert tsu["r2_additive_dG_fold"] > 0.94


def test_module3_pdb_audit() -> None:
    p = ROOT / "results" / "module3_pdb_audit.json"
    assert p.exists()
    d = json.loads(p.read_text(encoding="utf-8"))
    assert 14 <= d["n_structures_audited"] <= 16
    assert d["n_paired_conformational_systems"] == 8
    for sys_rec in d["paired_conformational_systems"]:
        assert sys_rec["n_shared_ca_residues"] >= 50
        assert math.isfinite(sys_rec["global_ca_rmsd_A"])
        assert sys_rec["max_delta_ca_A"] > sys_rec["core_ca_rmsd_A"]


def test_module5_contact_network_strain() -> None:
    p = ROOT / "results" / "module5_contact_network_strain_allostery.json"
    assert p.exists()
    d = json.loads(p.read_text(encoding="utf-8"))
    assert d["model_free_parameters"] == 0
    s9 = d["summary_across_9_tracks"]
    assert s9["tracks_with_negative_static_dca_correlation"] == 9
    assert s9["tracks_with_positive_laplacian_geff_correlation"] == 9
    assert s9["tracks_where_laplacian_geff_beats_euclidean"] >= 8
    assert s9["mean_spearman_laplacian_geff"] > 0.48
    raf1 = next(t for t in d["kras_6partner_distal_gt10A_tracks"] if t["partner"] == "RAF1")
    assert raf1["spearman_rho_laplacian_effective_conductance_6GOD"] > 0.58
    assert raf1["hotspot_top25pct_auroc_laplacian_geff"] > 0.80
    assert raf1["degree_preserving_rewire_200x_p_value"] < 0.01


def test_artifacts_and_offline_explorer() -> None:
    pdf = ROOT / "paper" / "allostery_folding_epistasis_identifiability.pdf"
    assert pdf.exists() and pdf.stat().st_size > 50_000

    html_p = ROOT / "interactive" / "explorer.html"
    assert html_p.exists()
    htxt = html_p.read_text(encoding="utf-8")
    assert "http://" not in htxt and "https://" not in htxt

    for i in range(1, 7):
        for ext in ("pdf", "svg", "png"):
            matches = list((ROOT / "figures").glob(f"F{i}_*.{ext}"))
            assert len(matches) == 1 and matches[0].stat().st_size > 5_000
