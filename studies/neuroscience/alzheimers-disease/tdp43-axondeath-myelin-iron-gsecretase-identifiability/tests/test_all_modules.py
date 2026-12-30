"""Automated verification tests across Modules 1, 2, 3, and 4."""

from __future__ import annotations

import json
import math
from pathlib import Path

from src.module1_gsecretase_out_of_assay import forward_two_pathway
from src.module2_tdp43_cryptic_axon_bridge import _nmnat2_lcrit_mm
from src.module3_myelin_iron_ferroptosis_triad import _simulate_myelin_triad

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"


def test_source_inventory_audits() -> None:
    inv = json.loads((RESULTS / "source_inventory.json").read_text())
    assert inv["elife102274_audit"]["circular_formula_refs_to_fig3"] == []
    assert inv["elife102274_audit"]["label_audit"]["conflict_detected"] in (True, 1)
    assert inv["elife102274_audit"]["E14_audit"]["value_nM"] < -50.0
    assert inv["structure_audits"]["tdp43_fibril_7PY2"]["sequence_mismatches_vs_wt"] == []
    assert inv["ensembl_grch38"]["variants"]["rs12608932"]["seq_region_name"] == "19"
    assert inv["ensembl_grch38"]["variants"]["rs12973192"]["seq_region_name"] == "19"
    assert inv["geo_bulk_audit"]["GSE5281"]["donor_group_collisions"] == 0
    assert inv["geo_bulk_audit"]["GSE48350"]["donor_group_collisions"] == 0
    assert inv["gse138852_audit"]["n_ad_pools"] == 3
    assert inv["gse138852_audit"]["n_ctrl_pools"] == 3


def test_module1_mass_balance_and_frozen_gate() -> None:
    # Conservation test
    out = forward_two_pathway(320.0, 280.0, 0.7, 0.5, 0.6, 0.8, 0.4, 0.15)
    assert abs(out["mass_err_49"]) < 1e-12
    assert abs(out["mass_err_48"]) < 1e-12
    assert all(out[k] >= 0.0 for k in ("Ab49", "Ab46", "Ab43", "Ab40", "Ab48", "Ab45", "Ab42", "Ab38"))

    frozen = json.loads((RESULTS / "module1_frozen_predictions.json").read_text())
    assert frozen["frozen_before_fig3"] is True

    m1 = json.loads((RESULTS / "module1_gsecretase_out_of_assay.json").read_text())
    assert m1["verification_checks"]["rate_scale_invariance_max_err"] < 1e-12
    assert m1["per_variant"]["F386S"]["ModelB_eps_plus_proc"]["fold_err_Ab42_aligned"] > 2.5


def test_module2_axon_physics_and_bounds() -> None:
    l_healthy = _nmnat2_lcrit_mm(0.0, 1.0)
    l_tau = _nmnat2_lcrit_mm(1.3, 1.0)
    l_both = _nmnat2_lcrit_mm(1.3, 0.15)
    assert l_healthy > l_tau > l_both > 0.0

    m2 = json.loads((RESULTS / "module2_tdp43_cryptic_axon_bridge.json").read_text())
    assert m2["mc_hysteresis"]["n_draws"] == 500
    assert m2["mc_hysteresis"]["mc_summary_mm"]["H2_B_rescue_yr12"]["median"] > m2["mc_hysteresis"]["mc_summary_mm"]["H2_B_yr12"]["median"]
    for row in m2["phase3_partial_id_bounds"]["bounds_by_prevalence"]:
        assert 0.0 < row["s_neg_lower"] < row["s_neg_upper"] < 1.0


def test_module3_mass_balance_and_real_dlbs() -> None:
    base = {"k_turn0": 0.011, "k_efflux": 0.14, "k_clear_fe": 0.12, "k_gpx4": 0.36, "k_chol_crit": 0.22, "w_chol": 1.65, "w_iron": 1.55, "w_atp": 1.75}
    sim = _simulate_myelin_triad("H3_B_triad", base)
    assert float(sim["mass_balance_err"][0]) < 1e-12

    m3 = json.loads((RESULTS / "module3_myelin_iron_ferroptosis_triad.json").read_text())
    assert m3["mc_triad"]["max_mass_balance_err"] < 1e-10
    assert m3["dlbs_and_enigma"]["dlbs_ab_neg_cross_sectional"]["n_ab_neg_total"] > 200
    assert m3["dlbs_and_enigma"]["dlbs_ab_neg_cross_sectional"]["rho_age_wm_frac"] < 0.0
    assert m3["dlbs_and_enigma"]["dlbs_ab_neg_cross_sectional"]["rho_age_log_wmh"] > 0.0
    assert math.isfinite(m3["dlbs_and_enigma"]["enigma_spatial_lobe_rival_null"]["partial_spearman_beyond_lobe"])


def test_all_json_finite() -> None:
    for p in RESULTS.glob("*.json"):
        raw = p.read_text()
        assert "NaN" not in raw and "Infinity" not in raw
        json.loads(raw)
