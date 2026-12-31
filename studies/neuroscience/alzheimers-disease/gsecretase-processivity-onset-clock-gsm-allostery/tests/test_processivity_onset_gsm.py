"""Unit and integrity tests for Study 14."""

from __future__ import annotations

import json
import math
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parent.parent


def test_json_finiteness() -> None:
    for fn in (
        "source_inventory.json",
        "module1_frozen_psen1_clock.json",
        "module1_discovery_diagnostics.json",
        "module2_blind_holdouts.json",
        "module3_gsm_allostery_rg6289.json",
    ):
        raw = (ROOT / "results" / fn).read_text(encoding="utf-8")
        assert "NaN" not in raw and "Infinity" not in raw
        json.loads(raw)


def test_zero_refit_freezing_and_csf_counts() -> None:
    inv = json.loads((ROOT / "results" / "source_inventory.json").read_text())
    m1 = json.loads((ROOT / "results" / "module1_frozen_psen1_clock.json").read_text())
    m2 = json.loads((ROOT / "results" / "module2_blind_holdouts.json").read_text())
    assert inv["liu2023_discovery_and_csf"]["csf_group_counts"] == {"CN": 38, "MCI": 25, "AD": 16}
    assert inv["cryoem_7d8x_6iyc_audit"]["structure_audits"]["7D8X"]["wt_mismatches"] == []
    assert "Q112C" in inv["cryoem_7d8x_6iyc_audit"]["structure_audits"]["6IYC"]["wt_mismatches"]
    assert m1["n_mut_calibrated"] == 131
    assert m2["zero_refit_verified"] is True
    assert m2["H4_human_csf"]["physical_sign_flip_confirmed"] is True


def test_psen2_dilution_boundary_and_mwc_identity() -> None:
    # As w -> 0, effective normalized ratio r_eff = (1 - w) + w * r_mut -> 1.0
    r_mut = 0.25
    assert math.isclose((1.0 - 0.0) + 0.0 * r_mut, 1.0)
    m3 = json.loads((ROOT / "results" / "module3_gsm_allostery_rg6289.json").read_text())
    mwc = m3["mwc_allosteric_decomposition"]
    # RT * ln(fold) identity check at 310.15 K
    rt = 0.00198720425864083 * 310.15
    assert math.isclose(
        mwc["psen2_n141i_vs_wt_ko"]["ddg_kcal_mol"],
        rt * math.log(mwc["psen2_n141i_vs_wt_ko"]["ic50_fold_shift"]),
        rel_tol=1e-6,
    )


def test_monte_carlo_percentile_ordering() -> None:
    m3 = json.loads((ROOT / "results" / "module3_gsm_allostery_rg6289.json").read_text())
    scens = m3["rg6289_monte_carlo"]["onset_shift_scenarios"]
    for gname, doses in scens.items():
        for dname, dinfo in doses.items():
            for tname, tinfo in dinfo["by_start_fraction"].items():
                for mk in ("T2a_delta_aao_yr", "T0_delta_aao_yr"):
                    q = tinfo[mk]
                    assert q["p05"] <= q["p50"] <= q["p95"], f"{gname}/{dname}/{tname}/{mk}"


def test_atlas_and_csf_csv_schemas() -> None:
    atlas = pd.read_csv(ROOT / "data" / "cryoem_7d8x_6iyc_pocket_atlas.csv")
    assert len(atlas) == 467
    csf = pd.read_csv(ROOT / "data" / "human_csf_liu2023_holdout.csv")
    assert len(csf) == 79
