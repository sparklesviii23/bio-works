"""Independent numerical checks on the final-layer experiments."""

from itertools import combinations, permutations

import numpy as np

from src.common import DATA, RESULTS, read_json
from src.decoder_diagnostics import GRID
from src.input_audit import collision_counts
from src.mask_diagnostic import masked_ols, visible
from src.module9_readout_interventions import (N, V, BUNDLE, ORIGINAL, make_design,
                                              operators, select, shuffle_loss)
from src.objective_audit import fourth_shift
from src.prepare_readouts import recover


def ridge(x, y, query, penalty):
    z = x-x.mean(0)
    w = np.linalg.solve(z.T @ z + np.eye(x.shape[1])*penalty, z.T @ (y-y.mean(0)))
    return y.mean(0)+(query-x.mean(0)) @ w


def test_recovery_changed_labels_and_deleted_rows():
    rng = np.random.default_rng(140)
    n = 14
    x = rng.normal(size=(21, 11))
    y = rng.normal(size=(n, 1100))
    penalty = 1.7
    pred = ridge(x[:n], y, x, penalty)
    recovered, diag = recover(y, pred)
    assert diag["max_absolute_error"] < 1e-10
    labels = rng.normal(size=(n, 13))
    path = operators(recovered, x, x)["geneformer"]
    for i, ratio in enumerate(GRID):
        np.testing.assert_allclose(path[i] @ labels, ridge(x[:n], labels, x[n:], penalty*ratio), atol=1e-8)
    d, keep = np.arange(6), np.arange(6,n)
    h, m = recovered[:n]+1/n, path[ORIGINAL]
    refit = m @ labels - m[:,d] @ np.linalg.solve(np.eye(len(d))-h[np.ix_(d,d)], labels[d]-h[d] @ labels)
    np.testing.assert_allclose(refit, ridge(x[keep], labels[keep], x[n:], penalty), atol=1e-10)


def test_shuffle_matches_enumeration():
    rng = np.random.default_rng(5)
    w, y, test = rng.normal(size=(3,5)), rng.normal(size=(5,4)), rng.normal(size=(3,4))
    exact = np.mean([np.sum((w @ y[list(p)]-test)**2)/3 for p in permutations(range(5))])
    np.testing.assert_allclose(shuffle_loss(w,y,test), exact)


def test_mask_matches_full_enumeration():
    rng = np.random.default_rng(4)
    x = np.vstack([np.eye(5), np.ones((1,5)), np.zeros((1,5))])
    y = rng.normal(size=(len(x),6))
    mass = np.arange(1.,len(x)+1)
    masks = np.array([np.isin(np.arange(5),p) for p in combinations(range(5),3)])
    z = np.vstack([x*v for v in masks])
    full = np.column_stack([np.ones(len(z)),z])
    w = np.sqrt(np.tile(mass,len(masks)))[:,None]
    fit = np.linalg.lstsq(full*w, np.tile(y, (len(masks),1))*w, rcond=None)[0]
    np.testing.assert_allclose(masked_ols(x,y,x,*visible(5,3),mass), fit[0]+x @ fit[1:], atol=1e-11)


def test_quartic_optimum_and_equivalent_inputs():
    y = np.array([[0,1,2], [0,2,2], [4,3,2]], dtype=float)
    delta = fourth_shift([(y**j).mean(0) for j in (1,2,3)])
    assert delta[0] > 0
    np.testing.assert_allclose(delta[1:], 0, atol=1e-12)
    np.testing.assert_allclose(((y-y.mean(0)-delta)**3).sum(0),0,atol=1e-10)
    signatures = np.array([[0,0],[1,2],[1,2],[3,0],[1,2]])
    np.testing.assert_array_equal(collision_counts(signatures), [1,3,3])


def test_real_validation_selection_and_training_anchor():
    with np.load(BUNDLE) as b:
        order = b["order"][0]
        truth = b["truth"][order,:1000].astype(float)
        keys = b["conditions"][order]
        y, val = truth[:N], truth[N:N+V]
        ctrl, x, a, base, d, _ = make_design(keys, y)
        assert len(d) == 62 and np.array_equal(base[:N][x[:N].sum(1)<2],y[x[:N].sum(1)<2])
        for i,k in enumerate(keys[-V:]):
            lhs, rhs = [y[list(keys[:N]).index(g)] for g in k.split("+")]
            np.testing.assert_allclose(a[i-V], lhs+rhs-ctrl)
        paths = operators(b["operators"][0], x, a)
        error = y-base[:N]
        for path in paths.values():
            j = select(path, error, val, base[N:])
            direct = [np.sum((m[:V] @ error+base[N:N+V]-val)**2) for m in path]
            assert j == int(np.argmin(direct))
            np.testing.assert_allclose(path.sum(2),1,atol=1e-7)


def test_consistency_with_independent_prediction_audit():
    study = read_json(RESULTS/"module9_readout_interventions.json")
    old = read_json(RESULTS/"module8_prediction_errors.json")
    obj = read_json(DATA/"norman_objective_checks.json")
    assert study["seen_vs_unseen"]["n_pairs"] == 95
    for panel in ["primary","exclude_targets","top5000"]:
        p = study[panel]
        scores = p["scores"]
        comp = p["components"]
        raw = scores["geneformer_full_original"]["loss"]
        np.testing.assert_allclose(raw, sum(comp[k] for k in ("main","remaining","cross")))
        prev = old[panel]["models"]["geneformer"]["squared_l2"]
        np.testing.assert_allclose(raw, prev["raw"])
        np.testing.assert_allclose(scores["additive"]["loss"],prev["additive"],rtol=1e-6)
    s = study["primary"]["scores"]
    np.testing.assert_allclose(s["geneformer_full"]["loss"],old["decoder_sensitivity"]["geneformer"]["test_loss"])
    for model,r in obj["summary"].items():
        np.testing.assert_allclose(r["test_loss"]["raw"],old["primary"]["models"][model]["raw"]["loss"])
    assert np.all(np.array(s["geneformer_calibrated"]["by_seed"]) < s["calibrated"]["by_seed"])
    assert study["mask"]["n_readouts"] == 993


def test_absolute_shrinkage_bounds_cover_true_noisy_operator():
    from src.prepare_readouts import shrinkage_inputs
    from src.module9_readout_interventions import shrinkage_bounds
    rng = np.random.default_rng(42)
    n = 21
    y, x = rng.normal(size=(n, 64)), rng.normal(size=(n,12))*.07
    fitted = ridge(x,y,x,1.)
    noise = rng.normal(size=y.shape)
    noise *= 1e-4*np.sqrt(n)/np.linalg.norm(noise)
    diag = shrinkage_inputs(y, {"trial": fitted+noise})
    bound = shrinkage_bounds([diag])["trial"]["bounds"][1]
    h = ridge(x,np.eye(n),x,1.)-1/n
    assert bound["trace_lower"] <= np.trace(h) <= bound["trace_upper"]
    assert np.linalg.eigvalsh(h).max() <= bound["largest_eigenvalue_upper"]
