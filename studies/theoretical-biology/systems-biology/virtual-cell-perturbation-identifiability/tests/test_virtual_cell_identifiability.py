"""Unit, symbolic, and empirical invariance tests for Virtual-Cell Perturbation Identifiability."""

from __future__ import annotations

import hashlib
import json
import math
from pathlib import Path

import numpy as np
import pandas as pd
import pytest
from scipy import stats

from src.common import stable_partner
from src.fetch_and_audit_perturbseq import _pair_holdout
from src.module6_foundation_model_benchmark_audit import _stratify, ADDITIVE, MODELS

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
        "module1_theorems_verified.json",
        "module2_empirical_wall.json",
        "module3_optimal_design.json",
        "module4_cross_lineage_and_timeseries.json",
        "module5_multimodal_priors.json",
        "module6_foundation_models_audit.json",
    ):
        p = RESULTS / fn
        assert p.exists(), f"Missing {fn}"
        _walk_finite(json.loads(p.read_text(encoding="utf-8")))


def test_symbolic_and_numerical_checks():
    m1 = json.loads((RESULTS / "module1_theorems_verified.json").read_text(encoding="utf-8"))
    m4 = json.loads((RESULTS / "module4_cross_lineage_and_timeseries.json").read_text(encoding="utf-8"))
    assert "Post hoc" in m1["analysis_status"]
    assert m1["theorem_1_rank_and_gauge"]["max_single_response_diff"] < 1e-12
    assert m1["theorem_2_bursty_crlb_fano"]["variance_inflation_2way_epistasis"] == 3
    assert m1["theorem_2_bursty_crlb_fano"]["variance_inflation_3way_epistasis"] == 7
    assert m1["theorem_4_d_optimal_submodular"]["violations"] == 0
    assert m4["theorem_5_krylov_verified"]["verified"] is True
    assert m4["theorem_5_krylov_verified"]["krylov_full_rank_at_ceil_p_over_n"] == 50


def test_empirical_priors_and_foundation_model_invariants():
    aud = json.loads((RESULTS / "input_audit.json").read_text(encoding="utf-8"))
    m4 = json.loads((RESULTS / "module4_cross_lineage_and_timeseries.json").read_text(encoding="utf-8"))
    m5 = json.loads((RESULTS / "module5_multimodal_priors.json").read_text(encoding="utf-8"))
    m6 = json.loads((RESULTS / "module6_foundation_models_audit.json").read_text(encoding="utf-8"))
    assert aud["total_qc_cells"] + m4["total_dixit_qc_cells"] > 230000
    assert m4["longitudinal_krylov_real"]["mouse_dc_0h_to_3h"]["n_shared_perts"] >= 20
    assert m5["priors_inventory"]["n_string_edges_score150"] >= 500
    assert m6["n_norman_matched_doubles_with_snr"] >= 80
    assert m6["matched_metrics"]["pearson_delta"]["models"]["scgpt"]["high_gain"] < 0.0


def _module(n):
    return json.loads(next(RESULTS.glob(f"module{n}_*.json")).read_text())


def test_each_jacobian_passes_stability_and_is_distinct():
    one = _module(1)["theorem_1_rank_and_gauge"]
    five = _module(4)["theorem_5_krylov_verified"]
    assert one["initial_unstable"] == sum(t["alpha_2_initial"] >= 0 for t in one["trials"]) == 15
    assert one["min_off_diagonal_double_divergence"] == pytest.approx(1.5)
    for result in (one, five):
        assert len(result["trials"]) == 50
        for t in result["trials"]:
            assert max(t["alpha_1"], t["alpha_2"]) < -one["stability_margin"]
            assert t["jacobian_distance"] > 1e-8
            assert t["step"] == pytest.approx(0.45 * 0.5**t["halvings"])
            if t["alpha_2_initial"] >= 0:
                assert t["halvings"] > 0
    assert max(t["single_error"] for t in one["trials"]) < 1e-12
    assert five["max_steady_state_diff"] < 1e-12
    assert five["min_transient_div_t025"] > 0


def test_stability_guard_on_known_inputs():
    with pytest.raises(ValueError, match="Reference"):
        stable_partner(np.eye(2), np.eye(2))
    with pytest.raises(ValueError, match="Degenerate"):
        stable_partner(-np.eye(2), np.zeros((2, 2)))
    g2, j2, log = stable_partner(-np.eye(2), np.diag([0, 3]))
    assert log["alpha_2_initial"] > 0 and log["halvings"] == 1
    assert np.linalg.eigvals(j2).real.max() < -0.1
    np.testing.assert_allclose(j2 @ g2, np.eye(2))
    np.testing.assert_allclose(g2[:, 0], [-1, 0])


def test_simulation_matches_both_risks_and_changes_sign():
    d = _module(1)["theorem_3_conditional_crossover"]["numeric_check"]
    grid = np.array(d["m_grid"])
    for model, bias in (("lin", "E_epi_sq"), ("nl", "B_ood_sq")):
        expected = d[bias] + d["d_" + model] * d["sigma2"] / grid
        errors = np.abs(d["empirical_mse_" + model] - expected)
        assert np.all(errors < 5 * np.asarray(d["mc_standard_error_" + model]))
    delta = np.array(d["empirical_mse_nl"]) - np.array(d["empirical_mse_lin"])
    np.testing.assert_allclose(delta, d["paired_mse_difference"])
    cutoff = (d["d_nl"] - d["d_lin"]) * d["sigma2"] / (d["E_epi_sq"] - d["B_ood_sq"])
    assert cutoff == pytest.approx(d["analytic_m_star"])
    assert np.all(delta[grid < cutoff] > 0) and np.all(delta[grid > cutoff] < 0)
    lo, hi = d["crossover_bracket"]
    assert lo < cutoff < hi and lo < d["empirical_m_star_inverse_m_interpolation"] < hi


def test_held_out_outcomes_cannot_influence_own_predictions():
    rng = np.random.default_rng(42)
    singles = rng.normal(size=(4, 8))
    pairs = np.array([[0, 1], [1, 2], [1, 3], [0, 3]])
    sampled, target = rng.normal(size=(2, 4, 8))
    folds = [np.array([0, 2]), np.array([1, 3])]
    def losses():
        return _pair_holdout(singles, pairs, sampled, target, folds, 3, 2.0)
    before = losses()
    np.testing.assert_allclose(before[0], ((singles[pairs].sum(axis=1) - target)**2).mean(axis=1))
    sampled[folds[0]] += 1000
    after = losses()
    np.testing.assert_allclose(before[:, folds[0]], after[:, folds[0]])
    assert not np.allclose(before[1, folds[1]], after[1, folds[1]])
    with pytest.raises(ValueError, match="exactly once"):
        _pair_holdout(singles, pairs, sampled, target, [folds[0], folds[0]], 3, 2.0)


def test_same_panel_and_repeated_losses_reconcile():
    d = _module(2)["norman2019"]["subsampling_curves"]
    assert d == json.loads((ROOT / "data/norman2019_subsampling_curves.json").read_text())
    assert d["n_doubles_evaluated"] == 83 and d["n_folds"] == 5
    assert d["n_readouts"] == 1500
    assert d["feature_train_test_control_sizes"] == [3234] * 3
    assert [r["m_cells_per_arm"] for r in d["curves"]] == [10, 25, 36, 37, 50, 100, 200]
    for row in d["curves"]:
        assert row["n_pairs"] == d["n_doubles_evaluated"]
        a, b = np.asarray(row["draw_losses_additive_bilinear"]).T
        assert len(a) == row["n_draws"] == 10
        assert np.mean(a) == pytest.approx(row["lin_mse_mean"])
        assert np.mean(b) == pytest.approx(row["bilinear_mse_mean"])
        assert (b-a).mean() == pytest.approx(row["paired_difference_mean"])
        assert (b-a).std(ddof=1) == pytest.approx(row["paired_difference_sd"])
        assert (b < a).sum() == row["bilinear_wins_draws"]


def test_complete_seed_matching_excludes_partial_results():
    signal = {str(i): i+1 for i in range(6)}
    records = []
    rng = np.random.default_rng(6)
    for pair in signal:
        for model in [ADDITIVE, *MODELS]:
            records.append((pair, 0, model, rng.random(), rng.random()))
            # Extreme values in an incomplete seed must be excluded for every model.
            records.append((pair, 1, model, 999, 999 if model != MODELS[-1] else np.nan))
    df = pd.DataFrame(records, columns=["pair_canon", "seed", "method", "r2_delta", "l2"])
    d, rows = _stratify(df, signal)
    assert d["n_matched_pair_seeds"] == 6 and (rows.n_seeds == 1).all()
    assert rows.pearson_delta_additive_model.max() < 1 and rows.l2_additive_model.max() < 1


def test_published_scores_and_holm_family_recomputed_from_pair_rows():
    d = _module(6)
    pairs = pd.read_csv(ROOT / "data/norman_matched_benchmark.csv")
    assert pairs.pair_canon.is_unique
    assert len(pairs) == d["n_norman_matched_doubles_with_snr"] == 93
    assert pairs.n_seeds.sum() == d["n_matched_pair_seeds"]
    high = pairs.signal >= pairs.signal.median()
    assert (pairs.high == high).all() and high.sum() == d["n_high"] == 47
    tests = []
    for metric, direction in (("pearson_delta", 1), ("l2", -1)):
        tab = d["matched_metrics"][metric]
        base = pairs[metric + "_additive_model"]
        assert base.mean() == pytest.approx(tab["baseline_mean"])
        for name, result in tab["models"].items():
            gains = direction * (pairs[metric + "_" + name] - base)
            hi, lo = gains[high], gains[~high]
            assert result["high_wins"] == (hi > 0).sum()
            assert result["low_wins"] == (lo > 0).sum()
            assert result["all_gain"] == pytest.approx(gains.mean())
            assert result["high_minus_low"] == pytest.approx(hi.mean() - lo.mean())
            a, b = hi.var()/len(hi), lo.var()/len(lo)
            df = (a+b)**2 / (a*a/(len(hi)-1) + b*b/(len(lo)-1))
            p = 2 * stats.t.sf(abs(hi.mean()-lo.mean()) / math.sqrt(a+b), df)
            assert result["high_minus_low_p"] == pytest.approx(p)
            ci = hi.mean()-lo.mean() + stats.t.ppf([0.025, 0.975], df) * math.sqrt(a+b)
            np.testing.assert_allclose(result["high_minus_low_ci95"], ci)
            tests.append((p, result["high_minus_low_holm_p"]))
    assert len(tests) == 14
    running = 0
    for i, (p, adjusted) in enumerate(sorted(tests)):
        running = max(running, (len(tests)-i)*p)
        assert adjusted == pytest.approx(min(1, running))
    assert d["matched_metrics"]["pearson_delta"]["models"]["scgpt"]["high_wins"] == 0
    assert d["matched_metrics"]["l2"]["models"]["scgpt"]["high_wins"] == 9


def test_audited_data_and_cell_count():
    audit = json.loads((RESULTS / "input_audit.json").read_text())
    for name, record in audit["datasets"].items():
        raw = (ROOT / f"data/{name}_summary.npz").read_bytes()
        assert hashlib.sha256(raw).hexdigest() == record["npz_sha256"]
    four = _module(4)
    retained = sum(c["n_cells"] for c in four["cross_lineage_summary"])
    assert retained + audit["datasets"]["adamson2016_epistasis"]["n_cells_retained"] == 232532
