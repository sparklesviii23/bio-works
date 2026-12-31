"""Automated tests across Modules 1-4 of the 13th AD recoverability & acceleration study."""

from __future__ import annotations

import json
import math
from pathlib import Path

from src.module1_flagship_acceleration_discovery import _auroc
from src.module4_memory_access_vs_erasure_and_synthesis import _fano_erasure_curve

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"


def test_source_inventory_and_blind_freeze() -> None:
    inv = json.loads((RESULTS / "source_inventory.json").read_text())
    assert inv["oasis2_audit"]["n_unique_subjects"] == 150
    assert inv["oasis2_audit"]["n_subjects_ge3_visits"] >= 50
    assert inv["gse118553_audit"]["n_unique_donors"] >= 100
    assert inv["gse118553_audit"]["n_genes_found"] >= 35
    assert inv["sea_ad_audit"]["high_adnc_no_dementia"] == 11

    frozen = json.loads((RESULTS / "module1_frozen_dlbs_model.json").read_text())
    assert frozen["frozen_before_oasis2_scoring"] is True
    assert set(frozen["models"].keys()) == {"M0_static", "M1_velocity", "M2_nonlinear_accel"}


def test_flagship_acceleration_metrics() -> None:
    assert abs(_auroc([0, 0, 1, 1], [0.1, 0.2, 0.8, 0.9]) - 1.0) < 1e-12
    assert abs(_auroc([0, 0, 1, 1], [0.5, 0.5, 0.5, 0.5]) - 0.5) < 1e-12
    m1 = json.loads((RESULTS / "module1_flagship_acceleration.json").read_text())
    for k in ("M0_static", "M1_velocity", "M2_nonlinear_accel"):
        v = m1["oasis2_zero_refit_external"]["metrics"][k]["auroc"]
        assert 0.0 <= v <= 1.0


def test_irreversibility_and_5dim_recovery() -> None:
    m2 = json.loads((RESULTS / "module2_irreversibility_synaptic.json").read_text())
    st = m2["stage1_to_5_mc_recovery"]["stages"]
    assert st["Stage_1_Protein"]["overall_recovery"]["median"] > st["Stage_3_Metabolic"]["overall_recovery"]["median"]
    assert st["Stage_3_Metabolic"]["overall_recovery"]["median"] > st["Stage_4_SynLoss"]["overall_recovery"]["median"]
    assert st["Stage_4_SynLoss"]["overall_recovery"]["median"] > st["Stage_5_NeuronLoss"]["overall_recovery"]["median"]


def test_resilience_and_fano_bounds() -> None:
    m3 = json.loads((RESULTS / "module3_resilience_failure_subtypes.json").read_text())
    assert len(m3["area3_resilience"]["gse118553_systems_donor_level"]) == 6
    assert m3["area3_resilience"]["sea_ad_pathology_confound_check"]["n_high_dementia"] == 31

    fano = _fano_erasure_curve(3.0)
    assert abs(fano["f_crit_erasure_threshold"] - 2.0 / 3.0) < 1e-12
    m4 = json.loads((RESULTS / "module4_memory_and_synthesis.json").read_text())
    assert 0.5 <= m4["four_state_classifier"]["overall_4way_accuracy"] <= 1.0
    assert len(m4["seven_area_synthesis_table"]) == 7


def test_all_json_finite() -> None:
    for p in RESULTS.glob("*.json"):
        raw = p.read_text()
        assert "NaN" not in raw and "Infinity" not in raw
        json.loads(raw)
