"""Unit tests for Millennium Problem #08 programmable-protease study.

Author: Pomirleanu Vlad-Andrei
"""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_all_results_json_finite() -> None:
    expected = [
        "module0_millennium12_scout.json",
        "module1_symbolic_theorems.json",
        "source_inventory.json",
        "module3_pdb_geometry_and_zeroshot.json",
        "module4_specificity_epistasis_holdouts.json",
        "module5_human_proteome_and_blueprint.json",
    ]
    for fn in expected:
        raw = (ROOT / "results" / fn).read_text(encoding="utf-8")
        assert "NaN" not in raw and "Infinity" not in raw, fn
        json.loads(raw)


def test_scout_and_symbolic_residuals_zero() -> None:
    m0 = json.loads((ROOT / "results" / "module0_millennium12_scout.json").read_text())
    m1 = json.loads((ROOT / "results" / "module1_symbolic_theorems.json").read_text())
    assert m0["n_problems"] == 12
    assert m0["selected_problem_id"] == "08"
    assert m1["all_symbolic_residuals_zero"] is True
    assert m1["n_symbolic_checks"] >= 14
    assert m1["theorems"]["T1"]["numeric_jensen_violations_500"] == 0
    assert m1["theorems"]["T5"]["numeric_violations_500"] == 0


def test_source_counts_and_zero_refit() -> None:
    inv = json.loads((ROOT / "results" / "source_inventory.json").read_text())
    m3 = json.loads((ROOT / "results" / "module3_pdb_geometry_and_zeroshot.json").read_text())
    m4 = json.loads((ROOT / "results" / "module4_specificity_epistasis_holdouts.json").read_text())
    assert inv["hcv_landscape_audit"]["raw_rows"] == 39252
    assert inv["tev_landscape_audit"]["raw_rows"] == 5425
    assert inv["tev_19_designs_n"] == 19
    assert len(inv["pdb_14_uniprot_audit"]) == 14
    assert inv["human_swissprot_proteome"]["n_proteins"] > 20000
    assert m3["table_s8_prospective_19_audit"]["unresolved_sites_total"] == 0
    assert m4["Holdout_4A_HCV_NS3_4A"]["zero_refit_on_triple_mutant"] is True
    assert m4["Holdout_4B_TEV_LOGO"]["zero_refit_logo"] is True


def test_mc_intervals_ordered() -> None:
    m1 = json.loads((ROOT / "results" / "module1_symbolic_theorems.json").read_text())
    m5 = json.loads((ROOT / "results" / "module5_human_proteome_and_blueprint.json").read_text())
    c1 = m1["theorems"]["T1"]["mc_500_37C"]
    assert c1["ddG_min_kJ_mol_p05"] <= c1["ddG_min_kJ_mol_p50"] <= c1["ddG_min_kJ_mol_p95"]
    for k, s in m5["futurehouse_20target_simulation"]["strategies"].items():
        assert s["hits_of_20_p05"] <= s["hits_of_20_p50"] <= s["hits_of_20_p95"], k
        assert s["p1_eff_p05"] <= s["p1_eff_p50"] <= s["p1_eff_p95"], k
