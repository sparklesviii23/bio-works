"""Unit tests for Study 15."""

from __future__ import annotations

import json
import math
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parent.parent


def test_json_finiteness() -> None:
    for fn in ("source_inventory.json", "module1_frozen_mwc_kernel.json", "module2_blind_multiscaffold.json", "module3_heterozygote_rescue.json"):
        raw = (ROOT / "results" / fn).read_text(encoding="utf-8")
        assert "NaN" not in raw and "Infinity" not in raw
        json.loads(raw)


def test_kabsch_and_wt_audit() -> None:
    inv = json.loads((ROOT / "results" / "source_inventory.json").read_text())
    at = inv["unified_cryoem_atlas"]
    assert at["kabsch_rmsd_A"] < 1.5
    assert at["wt_mismatches_7d8x"] == []
    assert "Q112C" in at["wt_mismatches_6iyc"]
    assert at["app_closest_to_gzr"]["dist_A"] < 1.0


def test_mc_ordering_and_variant_count() -> None:
    m3 = json.loads((ROOT / "results" / "module3_heterozygote_rescue.json").read_text())
    rows = m3["mc_3gene_decision_map"]["all_compact"]
    assert len(rows) == 239
    for r in rows:
        assert r["hom_ab42_drop_p05"] <= r["hom_ab42_drop_p50"] <= r["hom_ab42_drop_p95"]
        assert r["het_ab42_drop_p05"] <= r["het_ab42_drop_p50"] <= r["het_ab42_drop_p95"]


def test_subunit_competition_sanity() -> None:
    m3 = json.loads((ROOT / "results" / "module3_heterozygote_rescue.json").read_text())
    sc = m3["subunit_competition_theorem"]
    assert sc["physiological_het_n141i_ab42_pct_lowering"] > 50.0
    assert sc["ko_n141i_ab42_pct_remaining"] > 90.0
