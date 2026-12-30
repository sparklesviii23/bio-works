"""Offline checks for the compact public tables and fold implementation."""
from itertools import permutations
import json

import numpy as np
import pytest
from scipy.optimize import minimize
from scipy.special import expit

from src import public_holdout as ph
from src.biological_sources import PUBLIC_SPINE_CHECK

SUMMARY = json.loads(ph.OUT.read_text(encoding="utf-8"))


def miniature():
    """Generated unit-test fixture with unequal clusters and no real IDs."""
    rng = np.random.default_rng(1285)
    sizes = [8, 7, 9, 6, 8, 10]
    sections = np.repeat(np.arange(len(sizes)), sizes)
    animal = sections // 2
    n = len(sections)
    pre = np.exp(rng.normal(4, .45, n))
    early = pre * np.exp(rng.normal(.22, .65, n))
    near = rng.integers(0, 2, n).astype(float)
    y = np.concatenate([np.arange(k) % 2 for k in sizes]).astype(float)
    return ph.Readings(animal, sections, animal % 2, pre, early, near, y)


def test_same_public_at_risk_sets_and_contingency():
    assert SUMMARY["tier"] == 2
    assert SUMMARY["model_order"] == list(ph.FEATURES)
    assert SUMMARY["metric_order"] == list(ph.METRICS)
    for arm, status in (("amyloid", "+"), ("depleted", "-")):
        d = SUMMARY[arm]
        source = PUBLIC_SPINE_CHECK[status]
        assert [d["records"] - d["lost"], d["records"]] == source["retained_total"]
        assert d["mice"] == source["animals"] == len(d["per_mouse"])
        assert d["slices"] == source["slices"] == len(d["section"]["records"])
        ct = d["counts"]
        for pos, k in (("near", "Y"), ("far", "N")):
            lost, n, _ = ct["all_" + pos]
            assert [n-lost,n] == source["astrocyte_contact"][k]
            assert [lost,n] == [ct["lower_"+pos][i] + ct["doubled_"+pos][i] for i in (0,1)]
        a, b = ct["doubled_near"],ct["doubled_far"]
        assert [a[1]+b[1]-a[0]-b[0], a[1]+b[1]] == source["signal_rise"]["1"]
        assert sum(row[2] for row in d["full_calibration"]) == d["records"]
        assert sum(row[4] for row in d["full_calibration"]) == pytest.approx(1.,abs=1.e-6)


def test_all_aggregates_derive_from_mouse_or_slice_scores():
    order = SUMMARY["model_order"]
    for arm in ("amyloid","depleted"):
        data = SUMMARY[arm]
        rows = list(data["section"]["records"].values())
        assert sum(r[2] for r in rows) == data["records"]
        assert sum(r[3] for r in rows) == data["lost"]
        scores = np.array(list(data["per_mouse"].values()))
        assert np.allclose(scores.mean(axis=0), data["averages"], atol=1.e-7)
        by_mouse = [np.mean([r[7:] for r in rows if r[0] == k],axis=0)
                    for k in data["per_mouse"]]
        assert np.allclose(np.mean(by_mouse, axis=0), data["section"]["macro_auc"], atol=1.e-7)
        assert np.allclose(scores[:,0,:2],.5)
        for key,(a,b) in ph.COMPARISONS.items():
            raw = scores[:,order.index(a),:] - scores[:,order.index(b),:]
            gains = raw.mean(axis=0)*np.array([1,1,-1,-1])
            assert np.allclose(gains,data["model_gains"][key]["mean_gain"],atol=2.e-7)
        check = data["pairwise"]
        assert np.allclose(np.mean(list(check["per_mouse"].values()),axis=0),
                           check["mouse_mean"], atol=1.e-7)


def test_whole_animal_split_no_label_or_test_feature_leakage():
    x = miniature()
    test = x.animal == 2
    original = ph.fold_predictions(x,~test,test,ph.FEATURES)
    # Mutating a held-out label and an unrelated test feature cannot change
    # a fitted predictor, its cutoff or any other held-out prediction.
    x.lost[test] = 1 - x.lost[test]
    x.pre[-1] *= 1e4
    x.early[-1] *= 7e4
    for name,(p,cut,b,_) in ph.fold_predictions(x,~test,test,ph.FEATURES).items():
        ref = original[name]
        assert np.array_equal(b,ref[2])
        assert cut == ref[1]
        assert np.allclose(p[:-1],ref[0][:-1])
    half = x.section == 4
    with pytest.raises(ValueError,match="crossed"):
        ph.fold_predictions(x,~half,half,("full",))


def test_logistic_probabilities_against_separate_objective():
    x = miniature()
    w = ph.weights(x.animal)
    for k in np.unique(x.animal):
        assert np.isclose(w[x.animal==k].sum(),1/3)
    X = np.column_stack([np.log(x.pre),np.log(x.early/x.pre),x.near])
    b,cut = ph.fit(X,x.lost,w)
    assert cut == pytest.approx(np.mean([x.lost[x.animal==k].mean() for k in range(3)]))
    center = np.average(X,axis=0,weights=w)
    sd = np.sqrt(np.average((X-center)**2,axis=0,weights=w))
    Z = (X-center)/sd
    def objective(a):
        score = a[0]+Z@a[1:]
        return np.sum(w*np.logaddexp(0.,(1.-2.*x.lost)*score))+.5*ph.RIDGE*np.sum(a[1:]**2)
    fit = minimize(objective,np.zeros(4),method="BFGS",options={"gtol":1.e-8})
    assert np.allclose(expit(X@b[1:]+b[0]),expit(Z@fit.x[1:]+fit.x[0]),atol=3.e-6)


def test_pairwise_model_cancels_slice_offsets():
    x = miniature()
    terms = ph.FEATURES["full"]
    base = ph.pair_training(x,terms)
    # Independent shifts in both log-intensity features cancel within each slice.
    x.pre[:] *= np.exp(x.section-1.)
    x.early[:] *= np.exp(2.-x.section)
    assert np.allclose(base,ph.pair_training(x,terms),atol=1.e-10)
    p = np.array([3.,3.,1.,1.,2.,2.,2.,1.])
    y = np.array([0,1,1,0,1,1,0,0])
    dif = p[y==1,None]-p[None,y==0]
    assert ph.auc(y,p)==pytest.approx(((dif>0)+.5*(dif==0)).mean())


def test_caliper_matching_maximizes_count_then_minimizes_distance():
    # Complete enumeration of a small collision case with invalid edges.
    pre = np.array([1.,1.18,1.66,2.,.84,1.04,1.7,3.8])
    ratio = np.array([1.,1.03,1.,1.4,1.,1.01,1.,1.4])
    close = np.arange(8)<4
    a,b = ph.stratum_pairs(np.zeros(8),pre,pre*ratio,close)
    def loss(i,j):
        d = np.log([pre[i]/pre[j],ratio[i]/ratio[j]]) / np.log(1.25)
        return None if np.max(abs(d))>1 else np.sum(d*d)
    candidates=[]
    for q in permutations(range(4,8)):
        cost=[loss(i,j) for i,j in enumerate(q)]
        good=[c for c in cost if c is not None]
        candidates.append((-len(good),sum(good)))
    target=min(candidates)
    assert -len(a)==target[0]
    assert sum(loss(i,j) for i,j in zip(a,b))==pytest.approx(target[1])


def test_strata_no_replacement_or_crossing():
    x=miniature()
    high = x.early >= 2*x.pre
    for focus in ("near","doubled"):
        a,b = ph.stratum_pairs(x.section,x.pre,x.early,x.near,focus,1.50)
        assert len(a)>0 and len(set(np.r_[a,b]))==2*len(a)
        assert np.array_equal(x.section[a],x.section[b])
        assert np.all(np.abs(np.log(x.pre[a]/x.pre[b]))<=np.log(1.5))
        if focus=="near":
            assert np.array_equal(high[a],high[b])
            assert np.all((x.near[a]==1)&(x.near[b]==0))
        else:
            assert np.array_equal(x.near[a],x.near[b])
            assert np.all(high[a]&~high[b])


def test_matched_event_accounting_in_both_arms():
    for key in ("amyloid","depleted"):
        for analysis in SUMMARY[key]["matched"].values():
            assert analysis["lost_left"]-analysis["lost_right"] == (
                analysis["only_left_lost"]-analysis["only_right_lost"])
            assert analysis["pooled_gap"] == pytest.approx(
                (analysis["lost_left"]-analysis["lost_right"])/analysis["pairs"],abs=1.e-7)
            if "per_mouse" in analysis:
                rows = np.array(list(analysis["per_mouse"].values()))
                assert int(rows[:,0].sum())==analysis["pairs"]
                gaps = (rows[:,1]-rows[:,2])/rows[:,0]
                assert gaps.mean()==pytest.approx(analysis["mean_mouse_gap"],abs=1.e-7)
                ends=[np.delete(gaps,i).mean() for i in range(len(gaps))]
                assert np.allclose([min(ends),max(ends)],analysis["delete_mouse_range"],atol=1.e-7)


def test_source_scope_direction_and_instability():
    d=SUMMARY["amyloid"]
    assert d["matched"]["near_25"]["delete_mouse_range"][1]<0
    assert d["matched"]["near_25_high"]["delete_mouse_range"][1]>0
    assert d["matched"]["doubled_25"]["delete_mouse_range"][0]>0
    assert all(v[3]<0<v[2] for v in d["full_fold_slopes"].values())
    assert all(v[2]<0<v[1] for v in d["pairwise"]["full_slopes"].values())
    gain = d["delete_one"]["contrasts"]["proximity_after_ps"]
    assert gain["minimum"][0]<0<gain["maximum"][0]
    assert gain["minimum"][2]>0
    assert d["model_gains"]["interaction_after_full"]["mean_gain"][0]<0

