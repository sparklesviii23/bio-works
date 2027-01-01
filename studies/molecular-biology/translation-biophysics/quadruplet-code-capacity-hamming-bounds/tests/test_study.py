#!/usr/bin/env python3
"""Pytest verification suite for quadruplet-code-capacity-hamming-bounds."""

from __future__ import annotations

import json
import os
import re
import subprocess

STUDY_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
RESULTS_DIR = os.path.join(STUDY_DIR, "results")
LEAN_BIN = os.environ.get(
    "LEAN_BIN",
    "/Users/vii/.elan/toolchains/leanprover--lean4---v4.36.0/bin/lean",
)


def load_res(name: str):
    p = os.path.join(RESULTS_DIR, name)
    assert os.path.exists(p), f"Missing {p}"
    return json.load(open(p, encoding="utf-8"))


def test_lean_formalization_clean_and_complete():
    tc = open(os.path.join(STUDY_DIR, "formal", "lean-toolchain"), encoding="utf-8").read().strip()
    assert tc == "leanprover/lean4:v4.36.0"

    lean_file = os.path.join(STUDY_DIR, "formal", "QuadrupletHammingCodeBounds.lean")
    raw = open(lean_file, encoding="utf-8").read()
    stripped = re.sub(r"/-.*?-/", " ", raw, flags=re.S)
    stripped = re.sub(r"--[^\n]*", " ", stripped)

    for forbidden in (r"\bsorry\b", r"\badmit\b", r"\bnative_decide\b", r"\baxiom\s+", r"\bimport\s+Mathlib"):
        assert not re.search(forbidden, stripped), f"Forbidden pattern {forbidden} in Lean file"

    required_theorems = [
        "kraft_mcmillan_mixed_codon_bound",
        "codon_blanking_capacity_bound",
        "unblanked_yield_survival_wall",
        "survival_strict_decreasing_in_M",
        "dual_survival_yield_cap",
        "orthogonal_ribosome_ideal_decoupling",
        "orthogonal_ribosome_leak_dominance",
        "frameshift_retention_reciprocal_bound",
        "max_viable_orf_length_bound",
        "internalEdges3_isoperimetric_bound",
        "universal_sgc_sense_synonymous_ceiling",
        "universal_sgc_all21_ceiling",
        "sgc_exact_synonymous_counts",
        "heterogeneous_slippery_motif_recoding_rescue",
        "efg_pawl_twostage_translocation_slippage_bound",
        "efg_pawl_sub_5e4_certification",
    ]
    for thm in required_theorems:
        assert f"theorem {thm}" in stripped, f"Missing Lean theorem {thm}"

    proc = subprocess.run([LEAN_BIN, lean_file], cwd=STUDY_DIR, capture_output=True, text=True, timeout=120)
    assert proc.returncode == 0, proc.stderr + proc.stdout
    assert (proc.stdout + proc.stderr).strip() == ""


def test_module1_symbolic_theorems():
    m1 = load_res("module1_symbolic_theorems.json")
    assert m1["n_theorems"] == 12
    assert m1["all_symbolic_residuals_zero"] is True
    assert m1["max_numerical_error_overall"] < 1e-11
    f3 = m1["isoperimetric_F3_0_to_16"]
    assert [f3[str(s)] for s in range(7)] == [0, 0, 2, 6, 12, 14, 18]
    t7 = next(t for t in m1["theorems"] if t["id"] == "Theorem 7")
    assert t7["universal_sense_synonymous_ceiling"] == 138
    assert t7["sgc_sense_synonymous_edges"] == 134
    assert t7["universal_all21_synonymous_ceiling"] == 144
    assert t7["sgc_all21_synonymous_edges"] == 138


def test_module2_real_ecoli_genome_collisions():
    m2 = load_res("module2_ecoli_proteome_collisions.json")
    gs = m2["genome_summary"]
    assert gs["valid_protein_coding_orfs"] >= 4200
    assert gs["total_inframe_codon_tokens_genome"] > 1_300_000
    assert 270 <= gs["essential_protein_coding_orfs"] <= 315
    syn = m2["syn61_recoding_impact"]
    assert syn["genome_wide_codons_removed"] > 18_000
    assert syn["essential_proteome_codons_removed"] > 900
    assert len(m2["triplet_table_64"]) == 64
    assert len(m2["quadruplet_table_256"]) == 256


def test_module3_16pdb_ribosome_audit():
    m3 = load_res("module3_pdb_audit.json")
    s = m3["summary"]
    assert s["n_structures_total"] == 16
    assert s["n_quadruplet_frameshift"] == 10
    assert s["n_triplet_controls"] == 6
    assert s["n_paromomycin_trapped"] >= 6
    assert s["n_8nt_extended_loop_detected"] >= 5
    # 8-nt SufA6 loop max P-P span exceeds canonical 7-nt triplet mean
    assert s["max_loop_P_span_A_full_loops"]["quadruplet_mean"] > s["max_loop_P_span_A_full_loops"]["triplet_mean"]


def test_module4_trna_dms_qtrna_and_27_natural_codes():
    m4 = load_res("module4_trna_dms_and_natural_codes.json")
    assert m4["total_real_sequence_fitness_and_codon_observations"] > 25_000
    assert m4["domingo_2018_trna_dms"]["n_genotypes"] == 4176
    assert m4["debenedictis_2022_qtrna_atlas"]["als_library_screen"]["n_total_observations"] > 2000
    nb = m4["ncbi_natural_codes_and_hamming_benchmarks"]
    assert nb["n_ncbi_natural_codes"] >= 25
    assert nb["natural_codes_isoperimetric_optimality_summary"]["min_pct"] >= 89.0
    pb = nb["permutation_benchmark_64codon_10000"]
    assert pb["sgc_sense_synonymous_edges"] == 134
    assert pb["random_max_sense_edges_in_10k"] < 134
    assert pb["sgc_rayleigh_quotient"] < 6.0


def test_module5_slippery_recoding_and_efg_pawl():
    m5 = load_res("module5_translocation_pawl_and_slippery_recoding.json")
    rec = m5["ecoli_synonymous_slippery_recoding"]
    assert rec["aa_sequence_100pct_preserved_verified"] is True
    assert rec["essential_inframe_slippery_windows_wt"] > 3000
    assert rec["essential_inframe_slippery_windows_recoded"] == 0
    assert rec["genome_wide_inframe_slippery_windows_recoded"] == 0
    ab = rec["ablation_2x2_essential_proteome_retention"]
    assert ab["4_combined_theorem7_recoding_plus_theorem8_pawl"]["essential_orfs_ge_50pct_yield_count"] == 290
    pawl = m5["pdb16_translocation_pawl_and_neck_geometry"]
    assert pawl["n_structures_with_16S_C1397_A1503_pawl"] == 16
    assert pawl["n_structures_with_EFG_bound"] == 2


def test_figures_pdf_explorer_and_audit_gate():
    for idx in range(1, 7):
        for ext in (".pdf", ".svg", ".png"):
            matches = [
                f for f in os.listdir(os.path.join(STUDY_DIR, "figures"))
                if f.startswith(f"F{idx}_") and f.endswith(ext)
            ]
            assert len(matches) == 1, f"Expected 1 F{idx}_*{ext}, found {matches}"

    html_p = os.path.join(STUDY_DIR, "interactive", "explorer.html")
    assert os.path.exists(html_p)
    html = open(html_p, encoding="utf-8").read()
    assert not re.search(r"https?://", html, flags=re.I)

    pdf_p = os.path.join(STUDY_DIR, "paper", "quadruplet_code_capacity_hamming_bounds.pdf")
    assert os.path.exists(pdf_p) and os.path.getsize(pdf_p) > 50_000
