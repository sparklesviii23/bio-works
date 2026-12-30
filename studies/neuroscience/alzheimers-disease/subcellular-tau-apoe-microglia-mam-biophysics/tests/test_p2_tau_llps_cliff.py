"""Verification suite for Problem 2: Tau LLPS & Droplet-to-Fibril Cliff."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_p2_tau_llps_cliff():
    d = json.loads((ROOT / "results" / "p2_tau_llps_cliff.json").read_text())
    hs = d["high_salt_300mM_test"]
    assert hs["H2A_dissolves_at_300mM"]
    assert hs["H2B_persists_at_300mM"]
    j2 = d["atp_nucleation_cliff_by_nc"]["nc=2"]["fold_jump_5mM_to_0p5mM"]
    j3 = d["atp_nucleation_cliff_by_nc"]["nc=3"]["fold_jump_5mM_to_0p5mM"]
    j4 = d["atp_nucleation_cliff_by_nc"]["nc=4"]["fold_jump_5mM_to_0p5mM"]
    assert j2 > 10.0 and j3 > j2 and j4 > j3
    assert (ROOT / "figures" / "P2_tau_llps_cliff.pdf").exists()
    assert (ROOT / "figures" / "P2_tau_llps_cliff.svg").exists()
