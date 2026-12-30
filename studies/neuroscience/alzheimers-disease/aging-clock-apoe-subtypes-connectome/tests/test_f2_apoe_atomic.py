"""Verification suite for Frontier 2: 3D Atomic APOE2/APOE3ch Shield & Drug Screen."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_f2_atomic_electrostatics_and_drugs():
    d = json.loads((ROOT / "results" / "frontier2_apoe_atomic.json").read_text())
    el = d["debye_huckel_patch_potential_136_150"]
    # APOE3ch R136S must lower HSPG patch potential strictly more than distal -1 control
    d_ch = el["APOE3_1NFN_WT"]["mean_psi_kbt_e"] - el["APOE3ch_R136S_1NFN"]["mean_psi_kbt_e"]
    d_dist = el["APOE3_1NFN_WT"]["mean_psi_kbt_e"] - el["APOE3_distal_charge_ctrl"]["mean_psi_kbt_e"]
    assert d_ch > 3.0 * abs(d_dist), f"Expected local patch dominance, got {d_ch} vs {d_dist}"
    # Same global net charge!
    assert abs(el["APOE3ch_R136S_1NFN"]["net_global_charge"] - el["APOE3_distal_charge_ctrl"]["net_global_charge"]) < 1e-6
    # Multivalent z=4 collapse stronger for R136S than distal
    kd4 = d["multivalent_kd_fold_weaker_vs_apoe3"]["z=4"]
    assert kd4["APOE3ch_R136S"] > 2.0 * kd4["distal_ctrl"]
    # PubChem real drugs fetched & polyanions excluded by BBB filter
    drugs = d["fda_generic_drug_screen_pubchem"]
    assert len(drugs) == 18
    assert sum(1 for r in drugs if r["fetched_ok"]) >= 16
    assert "pentosan polysulfate" in d["bbb_excluded_controls"]
    assert "suramin" in d["bbb_excluded_controls"]
    assert len(d["top_cns_candidates"]) >= 3
    assert (ROOT / "figures" / "F2_apoe_atomic.pdf").exists()
