"""Verification suite for Module 1: APOE2 in 3D Motion."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_m1_apoe2_dynamics():
    d = json.loads((ROOT / "results" / "module1_apoe2_dynamics.json").read_text())
    by_l = {e["label"]: e for e in d["ensembles"]}
    assert by_l["APOE2_WT_1LE2"]["psi_lipid_mean_kbt_e"] < by_l["APOE3_WT_1NFN"]["psi_lipid_mean_kbt_e"]
    assert by_l["APOE2_D154A_1NFO"]["psi_lipid_mean_kbt_e"] > by_l["APOE2_WT_1LE2"]["psi_lipid_mean_kbt_e"]
    assert d["boltzmann_kd_fold_weaker_vs_apoe3_q05"]["z=4"]["APOE2_WT_1LE2"] > 1.3
    assert d["boltzmann_kd_fold_weaker_vs_apoe3_q05"]["z=4"]["APOE3ch_R136S_1NFN"] > 1.3
    assert (ROOT / "figures" / "M1_apoe2_dynamics.pdf").exists()
    assert (ROOT / "figures" / "M1_apoe2_dynamics.svg").exists()
