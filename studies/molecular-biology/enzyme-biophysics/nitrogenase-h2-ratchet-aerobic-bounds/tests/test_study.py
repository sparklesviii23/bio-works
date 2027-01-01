#!/usr/bin/env python3
"""End-to-end pytest verification suite for nitrogenase-h2-ratchet-aerobic-bounds."""

from __future__ import annotations

import json
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LEAN_BIN = Path("/Users/vii/.elan/toolchains/leanprover--lean4---v4.36.0/bin/lean")


def test_lean4_formalization_compiles_cleanly():
    lean_file = ROOT / "formal" / "NitrogenaseRatchetBounds.lean"
    assert lean_file.exists()
    proc = subprocess.run([str(LEAN_BIN), str(lean_file)], cwd=str(ROOT), capture_output=True, text=True, timeout=90)
    assert proc.returncode == 0, f"Lean failed: {proc.stdout}\n{proc.stderr}"
    assert proc.stdout.strip() == "" and proc.stderr.strip() == ""


def test_module1_symbolic_theorems():
    d = json.loads((ROOT / "results" / "module1_symbolic_theorems.json").read_text(encoding="utf-8"))
    assert d["n_theorems"] == 12
    assert d["all_symbolic_residuals_zero"] is True
    assert d["total_mc_violations"] == 0
    assert d["total_mc_evaluations"] == 6000


def test_module2_europepmc_isozyme_stoichiometry():
    d = json.loads((ROOT / "results" / "module2_isozyme_kinetics_stoichiometry.json").read_text(encoding="utf-8"))
    sb = d["simpson_burris_50atm_PMID6585956"]
    assert 1.10 < sb["H2_per_N2_observed"] < 1.20
    assert sb["ATP_per_N2_observed"] > 16.0

    iso = d["isozyme_thorneley_lowe_decomposition"]
    assert iso["MoFe"]["ATP_per_N2_1atm_at_2ATP_e"] < iso["VFe"]["ATP_per_N2_1atm_at_2ATP_e"] < iso["FeFe"]["ATP_per_N2_1atm_at_2ATP_e"]
    assert iso["VFe"]["superadditive_share_of_waste_pct"] > 30.0
    assert iso["FeFe"]["superadditive_share_of_waste_pct"] > 40.0
    assert len(d["temperature_arrhenius_PMC13812686"]["rows"]) == 5


def test_module3_pdb16_active_site_and_fesii_gating():
    d = json.loads((ROOT / "results" / "module3_pdb_audit.json").read_text(encoding="utf-8"))
    assert d["n_pdb_structures"] == 16
    by_iso = d["isozyme_geometry_summary"]
    for iso in ("MoFe", "VFe", "FeFe"):
        assert 2.45 < by_iso[iso]["fe2_fe6_mean_A"] < 2.70
        assert 1.95 < by_iso[iso]["c_to_prism_fe_mean_A"] < 2.06
        assert 12.5 < by_iso[iso]["p_to_m_edge_mean_A"] < 14.2

    r_3u7q = next(s for s in d["structures"] if s["pdb"] == "3U7Q")
    assert r_3u7q["interstitial_atom"] == "CX(ICS)"
    r_5n6y = next(s for s in d["structures"] if s["pdb"] == "5N6Y")
    assert r_5n6y["has_bridging_carbonate_S3A"] is True
    r_8boq = next(s for s in d["structures"] if s["pdb"] == "8BOQ")
    assert r_8boq["has_bridging_carbonate_S3A"] is False and r_8boq["belt_S3A_retained_fraction"] == "2/2"

    r_8rhp = next(s for s in d["structures"] if s["pdb"] == "8RHP")
    assert r_8rhp["sf4_to_p_edge_A"] > 35.0
    assert r_8rhp["marcus_kET_ratio_vs_1N2C"] < 1e-10
    assert r_8rhp["fesii_occlusion"]["fesii_heavy_atoms_within_4p5A_of_NifH"] > 100
    assert r_8rhp["fesii_occlusion"]["fesii_heavy_atoms_within_4p5A_of_NifDK"] > 150


def test_module4_uniprot15k_atlas_and_compartments():
    d = json.loads((ROOT / "results" / "module4_uniprot_diazotroph_atlas.json").read_text(encoding="utf-8"))
    assert d["dataset_totals"]["n_total_nitrogenase_superfamily_proteins"] > 10000
    assert d["dataset_totals"]["n_verified_catalytic_diazotroph_organisms"] >= 1800

    ht = d["hypothesis_tests"]
    assert ht["cydA_bd_oxidase_aerobe_vs_anaerobe"]["fisher_odds_ratio"] > 3.0
    assert ht["cydA_bd_oxidase_aerobe_vs_anaerobe"]["fisher_p_value"] < 1e-25
    assert ht["fesii_shethna_aerobe_restriction"]["anaerobe_pos"] == 0
    assert ht["fesii_shethna_aerobe_restriction"]["pct_fesii_carriers_coencoding_cydA"] > 90.0
    assert ht["alternative_VFe_FeFe_heterocyst_vs_nonheterocyst_cyanobacteria"]["nonheterocyst_pos"] == 0

    comps = {c["compartment"]: c for c in d["bioengineering_compartment_feasibility"]}
    assert comps["Daytime_Chloroplast_Stroma_PSII_Active"]["passes_theorem6_O2_scavenging"] is False
    assert comps["Plant_Mitochondrial_Matrix_Aerobically_Respiring"]["isozyme_feasibility"]["MoFe"]["feasible_O2_and_ATP"] is True
    assert comps["Plant_Mitochondrial_Matrix_Aerobically_Respiring"]["isozyme_feasibility"]["MoFe"]["net_external_ATP_at_avail_Vresp"] == 0.0


def test_module5_nifb_biogenesis_and_mitochondrial_rescue():
    d = json.loads((ROOT / "results" / "module5_nifb_maturation_mitochondrial_rescue.json").read_text(encoding="utf-8"))
    sasa = d["cluster_3d_sasa_audit"]
    assert sasa["NifB_open_3cluster_7JMB_total_SASA_A2"] > 80.0
    assert sasa["exposure_ratio_NifB_7JMB_vs_FeMoco_3U7Q"] > 10.0
    assert sasa["FeSII_locked_NifH_4Fe4S_8RHP_SASA_A2"] == 0.0
    assert sasa["NifB_closed_plug_resting_archaeal_6Y1X_total_SASA_A2"] < 15.0

    ug = d["uniprot_nifb_nifen_genomics"]
    assert ug["n_total_biogenesis_proteins_audited"] == 5840
    assert ug["archaeal_compact_enrichment"]["archaea_compact_pct"] > 90.0
    assert ug["archaeal_compact_enrichment"]["fisher_odds_ratio"] > 100.0
    assert ug["nifen_bypass_genomics"]["fisher_odds_ratio_bypass_in_compact"] > 15.0

    eb = d["europepmc_eukaryotic_mitochondrial_benchmarks"]
    assert eb["yeast_28_ortholog_screen_PMC6911178"]["fisher_p_value_archaeal_vs_bacterial"] < 0.01
    assert eb["tobacco_30_ortholog_organelle_screen_PMC9239050"]["fisher_p_value_archaeal_vs_bacterial"] < 0.001

    pws = d["mitochondrial_biogenesis_feasibility_model"]["pathways"]
    o_meso = pws["Mesophilic_Bacterial_3Stage_NifUS_NifBAv_NifEN"]["exact_max_tolerable_O_in_uM"]
    o_arch3 = pws["Compact_Archaeal_3Stage_NifUS_NifBMt_NifEN"]["exact_max_tolerable_O_in_uM"]
    o_arch2 = pws["Compact_Archaeal_2Stage_NifEN_Bypass"]["exact_max_tolerable_O_in_uM"]
    assert o_meso < 0.5 < o_arch3 < o_arch2


def test_independent_audit_gate_passes():
    proc = subprocess.run(
        ["/Users/vii/Projects/bio/heart-regeneration/.venv/bin/python", str(ROOT / "audit" / "independent_verify.py")],
        cwd=str(ROOT),
        capture_output=True,
        text=True,
        timeout=120,
    )
    assert proc.returncode == 0, f"Audit gate failed:\n{proc.stdout}\n{proc.stderr}"
