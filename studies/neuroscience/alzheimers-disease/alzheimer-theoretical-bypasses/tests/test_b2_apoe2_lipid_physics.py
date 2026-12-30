"""Verification suite for Bypass 2: Lipidated APOE2 vs APOE3/3ch/4."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_b2_apoe2_lipid_physics():
    d = json.loads((ROOT / "results" / "bypass2_apoe2_lipid_physics.json").read_text())
    by_lbl = {s["label"]: s for s in d["structures"]}
    assert by_lbl["APOE2_WT_1LE2"]["verified_identity"] == {"112": "CYS", "154": "ASP", "158": "CYS"}
    assert by_lbl["APOE2_D154A_1NFO"]["verified_identity"] == {"112": "CYS", "154": "ALA", "158": "CYS"}
    assert by_lbl["APOE3_WT_1NFN"]["verified_identity"] == {"112": "CYS", "154": "ASP", "158": "ARG"}
    assert by_lbl["APOE4_WT_1LE4"]["verified_identity"] == {"112": "ARG", "154": "ASP", "158": "ARG"}
    # Paradox solved: TRUE WT APOE2 (1LE2) has lower patch potential than BOTH 1NFO (D154A) AND WT APOE3 (1NFN)!
    assert by_lbl["APOE2_WT_1LE2"]["psi_lipid_mean_kbt_e"] < by_lbl["APOE3_WT_1NFN"]["psi_lipid_mean_kbt_e"]
    assert by_lbl["APOE2_D154A_1NFO"]["psi_lipid_mean_kbt_e"] > by_lbl["APOE2_WT_1LE2"]["psi_lipid_mean_kbt_e"]
    assert not by_lbl["APOE2_D154A_1NFO"]["arg150_asp154_salt_bridge_intact"]
    assert d["causal_double_mutant_proof"]["lipid_gap_widening_ratio_e2_vs_e3"] > 1.2
    assert d["multivalent_kd_fold_weaker_lipid_q05"]["z=4"]["APOE2_WT_1LE2"] > 1.4
    assert d["multivalent_kd_fold_weaker_lipid_q05"]["z=4"]["APOE3ch_R136S_1NFN"] > 1.4
    assert (ROOT / "figures" / "B2_apoe2_lipid_physics.pdf").exists()
    assert (ROOT / "figures" / "B2_apoe2_lipid_physics.svg").exists()
