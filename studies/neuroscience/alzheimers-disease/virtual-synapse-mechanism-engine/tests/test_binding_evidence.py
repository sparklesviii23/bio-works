"""Independent checks for one-moment optical constraints and attainability."""
from math import exp, isclose
import random

import pytest

from src.binding_evidence import analyze, one_rate, two_pool, slow_bounds, survival_bounds
from src.io import read
from src.stationary import LOWER, OFF


def test_source_and_rates():
    d=read('binding_evidence')
    # json round trip turns tuples into lists
    import json
    assert d==json.loads(json.dumps(analyze()))
    source=d['published']
    assert source['neurons_G']==5 and source['fixed_n'] is None
    assert (source['synaptic_loss'],source['synaptic_sem'])==(.132,.028)
    assert (source['fixed_loss'],source['fixed_sem'])==(.022,.011)
    assert d['T_h']==.25 and source['time_min']==15
    for name,m in [('raw',.868),('corrected',.868/.978)]:
        row=d[name]
        assert row['retained']==pytest.approx(m)
        assert exp(-row['equivalent_per_h']/4)==pytest.approx(m)
        for k in (OFF,LOWER):
            q=row['mismatch'][f'{k:g}']
            assert q['predicted']==pytest.approx(exp(-k/4))
            assert q['excess_pp']==pytest.approx(100*(m-exp(-k/4)))
            assert q['predicted']<d['sensitivity'][name]['retained'][0]


@pytest.mark.parametrize('m',[.868,.868/.978,.17,.99])
def test_sharp_later_bounds(m):
    assert survival_bounds(m,.25)['upper_attained']
    for t in (2.,24.,336.):
        b=survival_bounds(m,t)
        # No tolerance in absolute units, even for the 14-day power.
        assert isclose(b['infimum'],exp(-t*one_rate(m)),rel_tol=1.e-12)
        assert not b['upper_attained']
        witness=two_pool(m,0.,120.,[t])
        assert witness['at_T']==pytest.approx(m)
        assert 0<=(b['supremum']-witness['later'][str(t)])<1.e-12
    example=two_pool(m)
    assert 0<example['slow_weight']<1 and example['at_T']==pytest.approx(m)
    for k,v in example['later'].items():
        assert survival_bounds(m,float(k))['infimum']<=v<=m


def test_strict_rate_cut_and_extremes():
    for k in (.005,.5,1.,12.,24.):
        boundary=exp(-k/4)
        for m in (.868,.868/.978,boundary):
            b=slow_bounds(m,k)
            if m>boundary:
                assert one_rate(m)<k and b['upper_attained'] and b['supremum']==1
                pair=two_pool(m,0.,k)
                assert pair['slow_weight']==pytest.approx(b['infimum'])
            else:
                assert b['infimum']==0 and not b['upper_attained']
                # Place the slower component just inside the strict threshold.
                pair=two_pool(m,k-1.e-9,200.)
                assert 0<=b['supremum']-pair['slow_weight']<1.e-8
                if m==boundary:assert b['supremum']==1


def test_many_rate_mixtures():
    rng=random.Random(900712)
    for _ in range(100):
        rates=[10.**rng.uniform(-4,2) for _ in range(16)]
        mass=[rng.random() for _ in rates]
        def mean(fun):return sum(w*fun(k) for w,k in zip(mass,rates))/sum(mass)
        m=mean(lambda k:exp(-k/4))
        for t in (2,24,336):
            b=survival_bounds(m,t)
            assert b['infimum']<=mean(lambda k:exp(-k*t))<=b['supremum']
        for k in (.005,.5,12):
            b=slow_bounds(m,k)
            assert b['infimum']<=mean(lambda v:v<k)<=b['supremum']


def test_invalid_moments():
    for m in (0.,1.,-1.,float('nan')):
        with pytest.raises(ValueError):one_rate(m)
    with pytest.raises(ValueError):two_pool(.868,2.,4.)
    with pytest.raises(ValueError):survival_bounds(.868,.1)
    with pytest.raises(ValueError):slow_bounds(.868,0.)

