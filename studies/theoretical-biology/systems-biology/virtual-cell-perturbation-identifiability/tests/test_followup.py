"""Recompute model interventions and threshold identities independently."""

import numpy as np
import pytest
import pandas as pd

from src.common import DATA, RESULTS, read_json
from src.module7_threshold import risk_switch
from src.module8_prediction_errors import evaluate, validation_rules
from src.decoder_diagnostics import ridge_path


def test_common_training_law_arbitrary_crossings_and_no_crossing():
    b = np.array([1., 0.])
    for m in [1, 10, 39.5, 1000]:
        c = (1+1/m)/2
        u = np.array([c, np.sqrt(1-c*c)])
        assert np.dot(u, u) == pytest.approx(1)
        gain = np.dot(u, u) - np.dot(b-u, b-u)
        assert risk_switch(gain, 1.) == pytest.approx(m)
        assert 1/(m/2)-gain > 0 and 1/(2*m)-gain < 0
    assert risk_switch(0, 1) is None
    assert risk_switch(-1, 1) is None
    with pytest.raises(ValueError):
        risk_switch(1, 0)
    d = read_json(RESULTS / "module7_threshold.json")
    for record in d["direction_examples"].values():
        for row in record["curve"]:
            expected = 1 + 1/row["m"] - 2*record["cosine"]
            assert row["expected"] == pytest.approx(expected)
            assert abs(row["simulated"]-expected) < 6*row["se"]


def test_uniform_improvement_fails_even_for_randomized_predictors():
    rng = np.random.default_rng(59)
    d = rng.normal(size=(500, 7))
    u = rng.normal(size=7)
    risk = lambda target: ((d-target)**2).sum(axis=1)-np.dot(target, target)
    np.testing.assert_allclose((risk(u)+risk(-u))/2, (d*d).sum(axis=1))


def test_validation_interventions_against_direct_vector_regression():
    rng = np.random.default_rng(500)
    val, test = rng.normal(size=(2, 13, 4, 17))
    val[:, 0] += .8*val[:, 1]+.3*val[:, 2]
    test[:, 0] += .4*test[:, 1]+.1*test[:, 2]
    def moments(x):
        return x @ x.swapaxes(-1, -2)
    mu = np.concatenate([val.mean(axis=0), test.mean(axis=0)])
    centered = [x-x.mean(axis=0) for x in (val, test)]
    result, errors = evaluate(moments(val), moments(test), mu @ mu.T,
                              np.stack([moments(x).mean(axis=0) for x in centered]))
    loss = lambda a: np.sum(a*a, axis=-1)
    y, a, p, contrast = test.transpose(1, 0, 2)
    np.testing.assert_allclose(errors["measured_main_plus_interaction"], loss(y-a-contrast))
    np.testing.assert_allclose(errors["model_main_only"], loss(y-p+contrast))
    x = centered[0][:, 1:3].transpose(0, 2, 1).reshape(-1, 2)
    slopes = np.linalg.lstsq(x, centered[0][:, 0].ravel(), rcond=None)[0]
    intercept = mu[0]-slopes @ mu[1:3]
    pred = slopes[0]*a+slopes[1]*p+intercept
    assert result["with_validation_intercept"]["both"] == pytest.approx(loss(y-pred).mean())
    slope = np.linalg.lstsq(centered[1][:, 2].reshape(-1, 1), centered[1][:, 0].ravel(), rcond=None)[0][0]
    residual = centered[1][:, 0] - slope*centered[1][:, 2]
    assert result["raw"]["residual"] == pytest.approx(loss(residual).mean())
    assert result["excess"]["loss"] == pytest.approx(
        sum(result["excess"][key] for key in ["mean_offset", "scale_cost", "residual"]))


def test_ridge_transport_matches_independent_refits_and_rejects_bad_outputs():
    rng = np.random.default_rng(14)
    x, query = rng.normal(size=(17, 9)), rng.normal(size=(8, 9))
    y = rng.normal(size=(17, 110))
    mu = x.mean(axis=0)
    xc = x-mu
    def train(lam, z):
        weights = np.linalg.solve(xc.T@xc+lam*np.eye(x.shape[1]), xc.T@(y-y.mean(axis=0)))
        return (z-mu) @ weights + y.mean(axis=0)
    ratios = np.array([.01, .5, 1., 10., 1000.])
    fitted = train(2., x)
    checks, path = ridge_path(y, fitted, train(2., query), ratios)
    assert checks["heldout_genes_relative_error"] < 1e-10
    for new_prediction, ratio in zip(path, ratios):
        np.testing.assert_allclose(new_prediction, train(2.*ratio, query), atol=1e-10)
    fitted[0, 5] += .01
    assert ridge_path(y, fitted, train(2., query), ratios)[1] is None


def test_archived_data_checks_and_frozen_validation_slopes():
    out = read_json(RESULTS / "module8_prediction_errors.json")
    assert out["check"]["n_model_scores"] == 2480
    assert out["check"]["max_abs_pearson_error"] < 1e-10
    assert out["check"]["max_abs_l2_error"] < 1e-10
    errors = pd.read_csv(DATA / "norman_output_interventions.csv")
    assert len(errors) == 155*7
    assert not errors.duplicated(["seed", "pair", "model"]).any()
    with np.load(DATA / "norman_prediction_moments.npz") as data:
        for i, seed in enumerate(data["seeds"]):
            assert not set(data["pairs"][i, 0]) & set(data["pairs"][i, 1])
            for j, model in enumerate(data["models"]):
                record = out["primary"]["models"][model]
                assert record["signal_matched"]["n_pairs"] == 93
                assert record["equal_pair"]["n_pairs"] == 97
                val = data["primary_gram"][i, 0, j].mean(axis=0)
                for k, v in validation_rules(val).items():
                    np.testing.assert_allclose(v, record["splits"][i]["coefficients"][k])
                for panel in out["check"]["panels"]:
                    g = data[panel+"_gram"][i, :, j].mean(axis=1)
                    center = data[panel+"_centered"][i, :, j]
                    means = data[panel+"_means"][i, j]
                    np.testing.assert_allclose(g-center, [means[:4, :4], means[4:, 4:]], atol=1e-10)
        for k, rows in errors.groupby("model"):
            record = out["primary"]["models"][k]
            for metric, score in record["squared_l2"].items():
                assert rows[metric].mean() == pytest.approx(score)


def test_archive_penalty_choices_only_use_validation_and_recover_original():
    check = read_json(DATA / "norman_decoder_paths.json")
    report = read_json(RESULTS / "module8_prediction_errors.json")
    decoder = report["decoder_sensitivity"]
    grid = np.asarray(check["penalty_ratios"])
    assert len(grid) == 33 and np.count_nonzero(grid == 1) == 1
    for i, fold in enumerate(check["folds"]):
        for method, rec in fold["methods"].items():
            expected = report["primary"]["models"][method]["splits"][i]["raw"]["loss"]
            assert rec["raw"][1] == pytest.approx(expected)
            if rec["path"] is None:
                assert max(rec["checks"]["heldout_genes_relative_error"],
                           rec["checks"]["asymmetry"]) > 1e-8
                assert "selected_ratios" not in decoder[method]
                continue
            path = np.asarray(rec["path"])
            np.testing.assert_allclose(path[grid == 1][0], rec["raw"], atol=1e-8)
            pick = np.argmin(path[:, 0])
            assert grid[pick] == decoder[method]["selected_ratios"][i]
            assert path[pick, 1] == decoder[method]["test_by_seed"][i]


def test_numerical_invariants_in_supplement():
    d = read_json(RESULTS / "module8_prediction_errors.json")
    for panel in d["check"]["panels"]:
        for method in d[panel]["models"].values():
            assert method["raw"]["residual"] > method["additive"]["loss"]
            assert method["squared_l2"]["raw"] > method["squared_l2"]["measured_main_plus_interaction"]
    assert d["decoder_sensitivity"]["geneformer"]["eligible_splits"] == 5
    assert {d[k]["n_genes"] for k in d["check"]["panels"]} == {993, 1000, 5000}
