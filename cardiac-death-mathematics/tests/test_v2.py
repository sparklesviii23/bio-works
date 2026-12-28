import json,itertools
from fractions import Fraction as F
from pathlib import Path
import numpy as np
import pytest
from scripts.evidence import comparable
from scripts.independent import area,profid
from scripts.zenodo_huca import auc
from statistical_analysis.aggregate import share,ppv
R=Path(__file__).resolve().parents[1]
def report(p):return json.loads((R/'results'/(p+'.json')).read_text())
def test_no_cross_origin_or_endpoint_pooling():
    row=dict(origin='human',endpoint='fatal SCD',horizon=36,population='HF')
    assert comparable([row,row])
    for key,v in [('origin','synthetic'),('endpoint','arrest'),('horizon',12),('horizon',None),('population','post-MI')]:
        with pytest.raises(ValueError):comparable([row,dict(row,**{key:v})])
def test_time_support():
    p=profid()
    assert p['crude']['rr']==pytest.approx(3.26926,abs=1e-5)
    assert p['12']['standardized']<.5<p['36']['standardized']<p['crude']['share']
    for t in ['12','36']:assert p[t]['marginal_box'][0]<.5<p[t]['marginal_box'][1]
def test_no_events_or_empty_rows():
    assert share(.4,0,0) is None and ppv(0,1,1) is None
    assert (share(1,.2,.3),share(0,.2,.3),share(.5,.2,.2))==(0,1,.5)
    for v in [-1,2,float('nan')]:
        with pytest.raises(ValueError):share(v,.2,.3)
def test_all_counts_attained():
    for a,b,m,e in itertools.product(range(4),repeat=4):
        for l in range(m+1):
            for h in range(l,m+1):
                got={a-i+j+k for i in range(a+1) for j in range(b+1) if i+j<=e for k in range(l,h+1)}
                x,y=area(a,b,m,e,l,h)
                assert got==set(range(x,y+1))
def test_robust_full_census():
    d=report('zenodo_music_audit')
    for t in ['12m','36m']:
        g=d[t]['counts'];a,b=g['L']['S'],g['H']['S']
        p,q,u=[g[k]['C'] for k in 'LHU']
        vals=[F(a+x+i,a+b+x+y+i+j) for x in range(p+1) for y in range(q+1) for i in range(u+1) for j in range(u+1-i)]
        assert [min(vals),max(vals)]==list(map(F,d[t]['full_992_unrestricted_completion']))
        assert max(vals)<F(1,2)
def test_same_mean_different_law_and_auc():
    pure=np.array([0.,1.]);mixed=np.array([.5,.5])
    assert pure.mean()==mixed.mean() and pure.var()!=mixed.var()
    y=np.array([0,1]);assert auc(mixed,y)==auc(mixed/2,y)==.5
    assert mixed.mean()==y.mean()!=np.mean(mixed/2)
def test_unstable_and_rank_deficient():
    h=np.ones((2,2))
    assert np.linalg.matrix_rank(h)==1
    h[1,1]+=1e-8
    assert np.linalg.matrix_rank(h)==2 and np.linalg.cond(h)>1e8
    assert np.linalg.norm(np.linalg.solve(h,[0,1e-8]))>1
def test_refinement_and_misspecification():
    z=report('simulation')
    for row in z['errors'].values():assert row['mesh_fine']<row['mesh_coarse'] and row['train_test']<1
    assert z['trials']['strength']['coverage95']<.95
    assert z['trials']['strength']['wrong_confident']>.1
    assert report('challenge')['total']['coarse_rule_error']>report('challenge')['local']['coarse_rule_error']
