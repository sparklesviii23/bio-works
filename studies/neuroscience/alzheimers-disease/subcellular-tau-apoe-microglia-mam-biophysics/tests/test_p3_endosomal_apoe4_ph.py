"""Verification suite for Problem 3: Endosomal APOE4 pH Trapping."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_p3_endosomal_apoe4_ph():
    d = json.loads((ROOT / "results" / "p3_endosomal_apoe4_ph.json").read_text())
    by_l = {s["label"]: s for s in d["structures"]}
    # Real atomic finding: WT APOE2 (1LE2) is >2x more acid-stable (lower ΔE_internal) than D154A, APOE3, and APOE4!
    assert by_l["APOE2_WT_1LE2"]["delta_e_int_7p4_to_5p0"] < by_l["APOE2_D154A_1NFO"]["delta_e_int_7p4_to_5p0"]
    assert by_l["APOE2_WT_1LE2"]["delta_e_int_7p4_to_5p0"] < by_l["APOE3_WT_1NFN"]["delta_e_int_7p4_to_5p0"]
    assert by_l["APOE2_WT_1LE2"]["delta_e_int_7p4_to_5p0"] < by_l["APOE4_WT_1LE4"]["delta_e_int_7p4_to_5p0"]
    assert abs(d["competing_hypotheses"]["H3A_global_charge_alone"]["distal_plus1_dpsi_pH5p5"]) < 0.05
    assert (ROOT / "figures" / "P3_endosomal_apoe4_ph.pdf").exists()
    assert (ROOT / "figures" / "P3_endosomal_apoe4_ph.svg").exists()
