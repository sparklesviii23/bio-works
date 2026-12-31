"""Unit and invariance tests for Study 17."""

from __future__ import annotations

import json
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"


def _walk_finite(obj):
    if isinstance(obj, float):
        assert math.isfinite(obj), f"Non-finite float: {obj}"
    elif isinstance(obj, dict):
        for v in obj.values():
            _walk_finite(v)
    elif isinstance(obj, list):
        for v in obj:
            _walk_finite(v)


def test_all_results_finite_and_present():
    for fn in (
        "input_audit.json",
        "module1_frozen_tardbp_regulon.json",
        "module2_multicohort_ad_hd.json",
        "module3_csf_and_trial_ceiling.json",
    ):
        p = RESULTS / fn
        assert p.exists(), f"Missing {fn}"
        data = json.loads(p.read_text(encoding="utf-8"))
        _walk_finite(data)


def test_frozen_provenance_and_banner_deduplication():
    aud = json.loads((RESULTS / "input_audit.json").read_text(encoding="utf-8"))
    m1 = json.loads((RESULTS / "module1_frozen_tardbp_regulon.json").read_text(encoding="utf-8"))
    m2 = json.loads((RESULTS / "module2_multicohort_ad_hd.json").read_text(encoding="utf-8"))
    assert m1["frozen_before_ad_hd_holdouts"] is True
    assert m2["zero_refit_verified"] is True
    assert aud["total_brain_profiles"] == 1225
    assert aud["banner_shared_caseids_gse125583_gse95587"] == 89
    assert aud["unique_human_donors"] == 1136
    assert m2["unique_donors_dedup"] == 1136
    assert m1["positive_control_gse126542_facs_nuclei"]["S_core"]["n_correct_direction"] == 5


def test_two_tier_permutations_and_algebraic_ceiling():
    m2 = json.loads((RESULTS / "module2_multicohort_ad_hd.json").read_text(encoding="utf-8"))
    for cname in ("GSE33000", "GSE125583", "GSE132903", "GSE95587"):
        pm = m2["cohorts"][cname]["permutations_S_core_depleted"]
        assert pm["random_bg_perm"]["n_perm"] == 1000
        assert pm["neuron_enriched_bg_perm"]["n_perm"] == 1000
        assert 0.0 < pm["random_bg_perm"]["emp_p"] <= 1.0
        assert 0.0 < pm["neuron_enriched_bg_perm"]["emp_p"] <= 1.0
    m3 = json.loads((RESULTS / "module3_csf_and_trial_ceiling.json").read_text(encoding="utf-8"))
    tc = m3["trial_ceiling_model"]
    assert tc["n_mc_draws"] == 500
    lo_e = tc["scenarios"]["late_neuropath_upper_40pct"]["unscreened_eff_p05_p50_p95"][1]
    hi_e = tc["scenarios"]["bulk_rna_excess_bound"]["unscreened_eff_p05_p50_p95"][1]
    assert lo_e < hi_e
