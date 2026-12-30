"""Verification suite for Problem 1: Tau Cryo-EM Strain Selection."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_p1_tau_strain_selection():
    d = json.loads((ROOT / "results" / "p1_tau_strain_selection.json").read_text())
    assert len(d["strains"]) == 4
    assert d["competing_hypotheses"]["H1B_electrostatic_frustration_forces_PTM_selection"]["all_4_folds_axially_frustrated"]
    assert d["strains"]["AD_PHF_5O3L"]["ddg_ptm_kbt"] < -1.0
    assert (ROOT / "figures" / "P1_tau_strain_selection.pdf").exists()
    assert (ROOT / "figures" / "P1_tau_strain_selection.svg").exists()
