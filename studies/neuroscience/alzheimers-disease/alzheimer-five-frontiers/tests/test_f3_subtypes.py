"""Verification suite for Frontier 3: Five Molecular Subtypes of Alzheimer's."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_f3_subtypes_and_mixing():
    d = json.loads((ROOT / "results" / "frontier3_subtypes.json").read_text())
    m = d["mixing_theorem"]
    assert abs(sum(s["prev"] for s in d["anchors"]["subtypes"]) - 1.0) < 1e-3
    assert m["precision_matched_oracle_pct"] > m["best_one_size_fits_all_pct"] + 12.0
    assert m["by_therapy"]["Anti-Abeta IgG1"]["has_backfire_subtype"]
    assert m["by_therapy"]["Microglial / C1q Mod."]["has_backfire_subtype"]
    assert d["minimal_4marker_classifier"]["accuracy_by_assay_noise"]["noise_sd_0.65"]["overall_acc"] > 0.80
    assert d["real_dlbs_multiaxis"]["effective_dimensionality_participation_ratio"] > 2.8
    assert (ROOT / "figures" / "F3_subtypes.pdf").exists()
