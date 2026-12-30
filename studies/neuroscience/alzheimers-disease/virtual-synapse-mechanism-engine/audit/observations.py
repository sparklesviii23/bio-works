"""Independent counts, cutoffs, experiment replays and falsification checks."""
from __future__ import annotations
from collections import Counter
import itertools, math
import numpy as np
from scipy.stats import binomtest
from src.io import read, write
from src.engine import run, advance, S, P, F, ACTIONS, contact, controls, defaults
from src.experiments import outcome, functional_probe, induction
from src.biological_sources import PUBLIC_SPINE_CHECK
from src.locked import selected

def mc(replay=True):
    s=read('sensitivity')
    n=s['draws']
    assert n==512 and (s['lower_factor'],s['upper_factor'])==(.75,1.25)
    masks={key:np.asarray([c=='1' for c in value]) for key,value in s['events'].items()}
    assert set(masks)==set(s['tests'])
    assert all(set(v)<={'0','1'} for v in s['events'].values())
    for k,row in s['tests'].items():
        count=int(masks[k].sum())
        assert len(masks[k])==row['n'] and count==row['pass_count']
        assert row['fraction']==count/row['n']
        interval=binomtest(count,row['n']).proportion_ci(confidence_level=.95,method='exact')
        assert np.allclose(interval,row['interval'],rtol=0,atol=2.e-11)
    assert np.array_equal(masks['all_12'],np.logical_and.reduce([masks['C'+str(i)] for i in range(1,13)]))
    assert np.all(sum(masks[k].astype(int) for k in masks if k.startswith('clock_'))==1)
    assert np.array_equal(masks['tag_and_recovery'],masks['C2']&masks['C8'])
    raw=s['continuous']
    assert np.array_equal(masks['C3'],(np.array(raw['dual_E'])>=1.5)&(np.array(raw['dual_F'])<=.25))
    assert np.array_equal(masks['C10'],(np.array(raw['opposing_margin'])>=.0001)&
                 (np.array(raw['retention'])>=1.)&(np.array(raw['loop_direct'])<=1.e-10)&
                 (np.array(raw['loop_delayed'])>=.001))
    q=np.array(raw['probe_max'][:s['full_probe_draws']])
    assert np.array_equal(masks['all_six'],q<.05)
    for k,z in s['stats'].items():
        v=sorted(x for x in raw[k] if x is not None)
        assert len(v)==z['n']
        def percentile(p):
            x=(len(v)-1)*p
            a,b=math.floor(x),math.ceil(x)
            return v[a]+(x-a)*(v[b]-v[a])
        assert abs(z['median']-percentile(.5))<1e-10
        assert np.allclose([percentile(.05),percentile(.95)],z['range_05_95'],atol=1.e-10,rtol=0.)
    win=read('order_window')
    labels=win['reversal_codes']
    assert len(labels)==n and win['seed']==s['seed']
    assert np.array_equal([v is not None for v in labels],masks['late_reachable'])
    assert np.array_equal([v is not None and '74' in v for v in labels],masks['C12'])
    hist=Counter(k for v in labels if v for k in v)
    assert all(hist[k]==v for k,v in win['pair_success'].items())
    assert sum(map(bool,labels))==win['distribution']['any_reversal']['pass_count']
    assert sum(win['has_74_interval'])==win['distribution']['any_74_interval']['pass_count']
    for v in labels:
        if v:
            assert len(v)==len(set(v)) and all(k[::-1] not in v for k in v)
    for day in ['14','28']:
        k='strict_reversal_'+day
        vals=raw['reversal_probe_'+day]
        assert np.array_equal([a is not None for a in vals],masks['C12'])
        assert np.array_equal([a is not None and a<.05 for a in vals],masks[k])
    replayed=[]
    if replay:
        from src.sensitivity import record
        # Independently recreate the stream and re-run dispersed draws.
        rng=np.random.Generator(np.random.PCG64(s['seed']))
        pert=.75+.5*rng.random((n,len(s['parameters'])))
        geom=.75+.5*rng.random((n,7))
        # A reversal after 28 d requires verifying the reverse order too.
        # All reverse contacts in this subset were already gone by day 14.
        from src.experiments import pair_check
        for i in np.flatnonzero(masks['C12']):
            p=selected()
            for k,f in zip(s['parameters'],pert[i]):
                p[P[k]]*=f
            reverse=pair_check(p,[(4,7)],step=.05)[0]['end']
            assert reverse[-1]==1. and reverse[1]==0.
        for i in (0,7,37,63,64,127,144,195,257,336,443,n-1):
            p=selected()
            for k,f in zip(s['parameters'],pert[i]):
                p[P[k]]*=f
            truth,obs=record(p,i<s['full_probe_draws'],geom[i])
            assert all(masks[k][i]==v for k,v in truth.items()),i
            assert all(abs(raw[k][i]-v)<1.e-8 for k,v in obs.items())
            replayed.append(i)
    return dict(draws=n,tests=len(masks),continuous=len(raw),replayed=replayed,
        jittered_axes=len(s['parameters']),all_twelve=int(masks['all_12'].sum()),
        all_pairs=len(win['pair_success']),directional_reversals=sum(map(bool,labels)))

def order_boundaries():
    p=selected()
    m=contact()[None,:]
    ref=run(m,p=p,hours=0)
    saved=read('order_window')['main']
    y=run(m,controls(50.),p,saved['hour'],.05,ref)
    assert abs(y[0,S['progress']]-saved['initial'])<2.e-11
    trials=0
    worst=0.
    for key,q in saved['orders'].items():
        for level in sorted({.0,saved['initial'],.999999,*[q[k]+d for k in ('function','structure') for d in (-1.e-6,1.e-6)]}):
            if not (0<=level<1):continue
            state=y.copy()
            state[0,S['progress']]=level
            for event in key:
                advance(state,m,controls(50.,ACTIONS[int(event)]),p,24.)
            advance(state,m,controls(),p,336.)
            assert (level<q['structure'])==bool(state[0,S['locked']]),(key,level)
            assert (level<q['function'])==outcome(state,ref)[0]
            if level<q['structure']:
                expected=q['total']+max(level,-q['nadir'])
                worst=max(worst,abs(expected-state[0,S['progress']]))
            trials+=1
    assert worst<1.e-10
    return dict(pairs=len(saved['orders']),trials=trials,terminal_error=worst)

def all_orders():
    order=read('selected_orders')
    strict=read('strict_orders')
    p=selected()
    contact0=contact()[None,:]
    reference=run(contact0,p=p,hours=0)
    replayed=0
    tested=0
    for stage,values in order['stages'].items():
        for size,v in values['lengths'].items():
            codes={i[0]:i[1] for i in v['records']}
            assert set(codes)=={''.join(k) for k in itertools.product('01234567',repeat=int(size))}
            tested+=len(codes)
            assert v['passed']==sum(codes.values())
            assert sorted(k for k in codes if codes[k] and not codes[k[::-1]])==v['reversed_pairs']
            assert v['gained_over_sham']==(0 if v['sham'][0] else v['passed'])
            d=strict['stages'][stage][size]
            for day in ['14','28']:
                stat=d['days'][day]
                rows=d['trials'].get(day,{})
                live={k:r for k,r in rows.items() if '-' not in k}
                passes={k for k,q in live.items() if q[0] and max(map(abs,q[2:]))<.05}
                assert len(live)==stat['live'] and len(passes)==stat['strict']
                assert all(bool(r[1])==(k in passes) for k,r in live.items())
                assert sorted(k for k in passes if k[::-1] not in passes)==stat['reversed_pairs']
                if day=='14':
                    assert set(live)=={k for k in codes if codes[k]}
                for k in (['74','21'] if size=='2' else ['0','7'] if size=='1' else ['777']):
                    if k not in live:continue
                    y=run(contact0,controls(50.),p,values['hour'],.05,reference)
                    for ch in k:advance(y,contact0,controls(50.,ACTIONS[int(ch)]),p,24.)
                    advance(y,contact0,controls(),p,int(day)*24.)
                    measures=functional_probe(y[0],contact0[0],p,carry=True)
                    measures['paired_increment']=induction(p,m=contact0,initial=y)['difference_over_pre']
                    delta=[measures[what]/strict['reference'][what]-1. for what in strict['measures']]
                    assert np.allclose(live[k][2:],delta,atol=2.e-7,rtol=0.)
                    replayed+=1
    return dict(ordered_arms=tested,strict_replayed=replayed)

def matrix():
    candidate=read('candidate')
    for name in ['constraints','candidate','two_axis']:
        data=read(name)
        for q in data['rows']:
            deficits=[]
            for item in q['checks']:
                val=q['metrics'][item['name']]
                assert val==item['value']
                margin=(val-item['threshold'])*(1 if item['direction']=='>=' else -1)
                assert abs(margin-item['margin'])<1e-13
                deficits.append(max(0.,-margin/item['scale']))
            assert q['pass_model']==(max(deficits)==0.) and max(deficits)==q['deficit']
        assert sum(q['pass_model'] for q in data['rows'])==data['count']
    assert candidate['count']==12
    n=read('neptune')
    a=read('theoretical_atlas')
    assert n['optimal']['params']==candidate['parameters']
    assert n['global_total']==n['axis_total']+n['latin']+n['population']*n['generations']
    assert not a['accepted_tier3']
    assert all(t['removed']['passed']==12 for t in n['grammar']['operations'])
    assert all(not t['qualifies_for_tier_3'] and len(t['tests'])==3 for t in a['tested'])
    cases=n['grammar']['factorial']
    for i in [0,1]:
        subset=[q for q in cases if q['anchor']==i]
        assert {k['mask'] for k in subset}=={format(k,'06b') for k in range(64)}
    best=min(cases,key=lambda q:q['cost'])
    assert best['mask']=='000000' and best['cost']==0. and best['passed']==12
    x=read('selected_landscape')
    g=x['grid']
    r=np.asarray(g['rates'])
    count=int(((r[:,:,0]<.25)&(r[:,:,1]>g['reference_E_Hz']*1.5)&(r[:,:,3]==0)).sum())
    assert count==g['dual_cells']
    b=x['boundary'][1]
    assert b['exhaustive'] and b['last_safe_h']<b['first_unsafe_h']<b['absorption_h']
    assert not b['immune_at_first_unsafe']['observed_loss']
    assert all(q['observed_loss']==(q['actual_progress']>=q['boundary']) for q in b['probes'])
    table=candidate['external']['public']
    assert table==PUBLIC_SPINE_CHECK['+']
    raw=read('public_holdout')['amyloid']
    assert raw['records']==table['retained_total'][1] and raw['lost']==raw['records']-table['retained_total'][0]
    assert (table['signal_rise']['1']==[224,413] and PUBLIC_SPINE_CHECK['common_slices']==0)
    return dict(search_cases=n['global_total'],constraints=candidate['count'],load_brake_dual=count,
          variants=len(cases),additional_required=best['mask'].count('1'),public_rows=raw['records'])

def matched():
    q=read('rechallenge')
    for axis,values in q['matched'].items():
        for name,d in values['rows'].items():
            assert abs(d['mid_point'][1]-d['mid_point'][0]-d['difference'][9])<2.e-10
            assert abs(d['minimax_error_min']*2-max(map(abs,d['difference'])))<1.e-10
    assert q['matched']['occ']['rows']['direct']['maximum_abs']<1.e-12
    assert q['matched']['free_nM']['rows']['direct']['maximum_abs']>.001
    assert q['states']['after_short_wash']['carry_max']<.05<q['states']['rescued_order']['carry_max']
    ev=q['evoked']
    assert ev['grid_n']==len(ev['control']['grid'])==len(ev['exposed']['grid'])
    assert all(i['drive']==j['drive'] and i['exc']==j['exc'] for i,j in zip(ev['control']['grid'],ev['exposed']['grid']))
    assert ev['exposed']['crossing'][1]['drive']<ev['control']['crossing'][0]['drive']
    return dict(matched_axes=len(q['matched']),evoked_pairs=ev['grid_n'],rechallenge_milestones=len(q['states']))

def verify():
    return dict(matrix=matrix(),matched=matched(),sensitivity=mc(),cutoffs=order_boundaries(),strict=all_orders())

if __name__=='__main__':
    data=verify()
    print(data)
    write('independent_results',dict(tier=2,**data))

