"""Verification suite for Module 4: Real Human Multi-Omics Validation."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def test_m4_human_multiomics():
    d = json.loads((ROOT / "results" / "module4_human_multiomics.json").read_text())
    assert d["n_genes_mapped"] >= 40
    assert d["cohorts"]["GSE5281"]["n_total"] >= 140
    assert d["cohorts"]["GSE48350"]["n_total"] >= 200
    assert d["cohorts"]["GSE5281"]["s1_s5_pca_participation_ratio"] > 2.5
    assert d["cohorts"]["GSE48350"]["s1_s5_pca_participation_ratio"] > 2.5
    assert (ROOT / "data" / "geo_human_brain_panel.csv").exists()
    assert (ROOT / "figures" / "M4_human_multiomics.pdf").exists()
    assert (ROOT / "figures" / "M4_human_multiomics.svg").exists()
