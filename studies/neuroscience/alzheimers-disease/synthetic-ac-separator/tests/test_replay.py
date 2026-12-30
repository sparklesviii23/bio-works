"""Independent, single-world check from stored observations."""
from lab.config import *
from lab.read_group import replay,read_group
from contrast.check import contrast_weights
import re
import pytest

def test_chart_reader_agrees_with_weights_and_has_no_latent_inputs():
    with np.load(ROOT/'charts/charts.npz',allow_pickle=False) as data:
        days=data['rapid_nominal']
        dates=data['rapid_day'][:128]
        events=data['pulse_days'][:128]
        planned=data['planned_pulses'].tolist()
        first=events[:,planned.index(90)]
        last=events[:,planned.index(146)]
        values=data['rapid'][1,:128].astype(float)
    one=read_group(values,days,dates,first,last)
    w=contrast_weights(days,dates,np.isfinite(values),tuple(np.where(t==-999,10**6,t.astype(int))[:,None] for t in (first,last)))
    ref=np.einsum('nv,nkv->nk',np.nan_to_num(values),w).sum(axis=0)/(w>0).any(-1).sum(axis=0)
    gen=rng(98102,2)
    order=gen.permutation(len(days))
    # Shuffling visits and adding arbitrary person offsets leave all differences intact.
    u=values+gen.normal(0,100,(128,1))
    alt=read_group(u[:,order],days[order],dates[:,order],first,last)
    for k,target in zip(('depth','rebound','pulse'),ref):
        assert np.isclose(one[k],target,atol=1.e-12)
        assert np.isclose(alt[k],target,atol=1.e-12)
    assert one['declaration']==alt['declaration']=='B'
    none=read_group(values,days,dates,np.full_like(first,-999),last)
    assert none['rebound_count']==0 and none['declaration']=='?'
    with pytest.raises(ValueError):read_group(values[:1],days,dates[:1],first[:1],last[:1])

def test_group_replay_complete_and_balanced():
    scores=list(replay())
    select=[r for r in scores if r['show']]
    assert len(set(q['block'] for q in select))==len(select)==93
    assert all(sum(x['truth']==k for x in select)==31 for k in CLASSES)
    for mode,n in [('full',93),('four',46)]:
        rows=[r for r in scores if r['rule']==mode]
        assert len(rows)==3*n==len(read_csv('replay_'+mode))
        assert all(r['label']==LABEL for r in rows)
        assert all(1<=r['rebound_count']<=r['N'] for r in rows)
        assert all('depth' not in r and 'pulse' not in r for r in rows if mode=='four')
    errors=[(r['rule'],r['block'],r['truth'],r['declaration']) for r in scores if r['truth']!=r['declaration']]
    assert errors==[('full',36,'B','A')]

def test_links_resolve_in_release_directory():
    for path in ROOT.rglob('*.md'):
        if any(x.startswith('.') for x in path.relative_to(ROOT).parts):continue
        for link in re.findall(r'\]\(([^)]+)\)',path.read_text()):
            if link.startswith(('https://','http://','#')):continue
            base=link.split('#')[0]
            target=(path.parent/base).resolve()
            assert target.is_relative_to(ROOT),(path,link)
            # Produced after pytest finishes. Inventory verifies all three.
            if target in (ROOT/'SHA256SUMS',ROOT/'docs/scorecard.md',ROOT/'results/tests.txt'):continue
            assert target.exists(),(path,link)
