"""Cross-check representation changes, blinded labels and matched selections."""
import numpy as np
from src.common import DATA, RESULTS, read_json
from src.composition_trial import substitution, contrast
from src.module10_pretraining import FIRST, WIDE, features_path, pick, PATHS
from src.module9_readout_interventions import center
from src.prepare_readouts import BUNDLE, N, V
from src.static_gene_trial import pair_gram
from src.neural_factorial import masks


def test_training_only_substitution_and_composition():
    rng = np.random.default_rng(625)
    with np.load(BUNDLE) as b:
        order = b["order"][0]
        names = b["conditions"][order]
        truth = b["truth"][order,:42].astype(float)
    x = rng.normal(size=(len(names),32))
    x -= x[:N].mean(0)
    k = x[:N]@x[:N].T
    q = x[N:]@x[:N].T
    matrix, scale, share = substitution(names,k)
    ix = [i for i,z in enumerate(names[:N]) if "+" in z]
    u = np.stack([sum(x[list(names).index(g)] for g in z.split("+")) if "+" in z else x[i]
                  for i,z in enumerate(names)])
    slope = np.sum(center(u[ix])*center(x[ix])) / np.sum(center(u[ix])**2)
    assert np.isclose(slope,scale)
    e = x[ix].mean(0)+slope*(u-u[ix].mean(0))
    np.testing.assert_allclose(matrix[N:]@x[:N],e[N:],atol=1e-10)
    np.testing.assert_allclose(share,np.sum((x[ix]-e[ix])**2)/np.sum(center(x[ix])**2))
    w = np.linalg.solve(x[:N].T@x[:N]+np.eye(x.shape[1]),x[:N].T@center(truth[:N]))
    errors = e[-V:]@w+truth[:N].mean(0)-truth[-V:]
    got = contrast(names,k,q,truth)
    np.testing.assert_allclose(got["fixed_penalty"]["recombined"],np.sum(errors**2,1))


def test_penalty_generalization_and_test_isolation():
    rng = np.random.default_rng(46)
    table = rng.normal(size=(3,5,3,len(WIDE),12))
    for shared in (True,False):
        _, old = pick(table,common=shared)
        table[...,1:] = rng.normal(size=table[...,1:].shape)*100.
        _, new = pick(table,common=shared)
        np.testing.assert_array_equal(old,new)
        assert np.min(new)>=WIDE[FIRST]
        if shared:
            np.testing.assert_array_equal(old[:,:,0],old[:,:,1])
    z = rng.normal(size=(N+2*V,14))
    w = features_path(z)
    a = z-z[:N].mean(0)
    a *= np.sqrt(N/np.sum(a[:N]**2))
    for i in [FIRST, FIRST+5, -1]:
        direct = a[N:]@np.linalg.solve(a[:N].T@a[:N]+WIDE[i]*np.eye(a.shape[1]),a[:N].T)+1/N
        np.testing.assert_allclose(w[i],direct,atol=1e-9)


def test_tensor_and_paired_masks():
    rng = np.random.default_rng(24)
    z = rng.normal(size=(9,7))
    pairs = np.array([[0,1],[1,0],[4,2],[5,4]])
    actual = pair_gram(z@z.T,pairs)
    explicit = np.stack([(np.outer(z[i],z[j])+np.outer(z[j],z[i])).ravel() for i,j in pairs])
    np.testing.assert_allclose(actual,explicit@explicit.T/2)
    inputs, outputs = np.arange(100), np.arange(93,1093)
    visible, cols = masks(rng, 64, inputs, outputs)
    for i in range(len(cols)):
        np.testing.assert_array_equal(visible[i,-7:],np.isin(np.arange(7),cols[i]))


def test_official_pairs_controls_and_blinding():
    with np.load(BUNDLE) as b, np.load(PATHS) as paths, np.load(DATA/"adapter_trials.npz") as a:
        np.testing.assert_array_equal(paths["pairs"],a["pairs"])
        assert len(np.unique(paths["pairs"]))==97
        assert paths["training"].shape==(3,5,2,2,2)
        assert np.isfinite(paths["training"]).all()
        for order in b["order"]:
            targets = set(b["conditions"][order[:N]])
            assert all(set(k.split("+"))<=targets for k in b["conditions"][order[N:]])
    ref = read_json(RESULTS/"module9_readout_interventions.json")["primary"]["scores"]
    comp = read_json(RESULTS/"module10_composition.json")["results"]
    np.testing.assert_allclose(comp["archived"]["fixed_penalty"]["direct"],
                               ref["geneformer_full_original"]["loss"],atol=1e-8)
    block = read_json(RESULTS/"module10_pretraining.json")
    for mode in ("tuned_128","frozen_128","frozen_512"):
        for arm,s in block[mode]["cls_full"]["arms"].items():
            c = comp[mode+"_"+arm]
            np.testing.assert_allclose([s["loss"],s["extended_loss"]],
                  [c["primary"]["loss"]["unchanged"],c["extended"]["loss"]["unchanged"]],rtol=1e-6)
    static = read_json(RESULTS/"module10_static.json")
    np.testing.assert_allclose(static["scores"]["sum_calibrated"]["measured"]["loss"],
                               ref["measured_calibrated"]["loss"])
    factorial = read_json(RESULTS/"module10_factorial.json")
    assert len(factorial["folds"])==15
    for fold in factorial["folds"]:
        for arm in fold["arms"].values():
            m = arm["test"]
            assert np.isclose(m["loss"],m["bias_sq"]+m["centered_sq"])


def test_stored_archive_counterfactual_without_embedding_files():
    from src.composition_trial import DATAFILE
    rows = read_json(DATAFILE)["runs"]["archived"]
    with np.load(BUNDLE) as b:
        for i, order in enumerate(b["order"]):
            mat = b["operators"][i]
            gram = np.linalg.solve((np.eye(N)-mat[:N]).T,mat[:N].T).T
            keys = b["conditions"][order]
            transform,_,_ = substitution(keys,gram)
            labels = b["truth"][order,:1000].astype(float)
            fitted = labels[:N].mean(0)+mat[:N]@center(labels[:N])
            predicted = transform[-V:]@fitted
            expected = np.sum((predicted-labels[-V:])**2,axis=1)
            np.testing.assert_allclose(rows[i]["fixed_penalty"]["recombined"],expected,atol=1e-8)
            assert np.isclose(rows[i]["control_trace_share"],
                            (N/(N-1))*gram[list(keys).index("ctrl"),list(keys).index("ctrl")]/np.trace(gram))
