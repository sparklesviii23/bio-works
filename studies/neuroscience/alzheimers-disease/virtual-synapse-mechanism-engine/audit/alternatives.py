"""Independent accounting and targeted reruns of alternate mechanisms.

No searches are reused as a scoring oracle. Replays share the compiled
C equations. No measurement or biological confirmation is implied.
"""
from collections import Counter
import math
import numpy as np
from src.io import read,write
from src.engine import run,controls,contact,S,P,advance,library
from src.locked import selected
from src.empirical_constraints import matrix
from src.experiments import stage_states,ACTIONS,induction,functional_probe,outcome
from src.structural_challenge import setup
from src.neptune_discovery import BOUNDS

def eq(a,b,tol=2.e-10):
    assert np.allclose(a,b,rtol=tol,atol=tol),(a,b)

def group(d):
    assert d[0]<0
    return ('tau' if d[1]>0 else 'scaffold') if (d[1]>0)!=(d[2]>0) else 'mixed'

def close_shares(x):
    delta=np.asarray(x['all_reset'])-np.asarray(x['control'])
    assert sorted(x['one_reset'])==sorted(x['attribution'])
    v=np.sum(list(x['attribution'].values()),axis=0)
    eq(v,delta,2.e-12)
    return float(np.max(np.abs(v-delta)))

def verify_times(x,p):
    daily=x['daily']
    assert [v['days'] for v in daily]==list(range(43))
    geo=contact()[None,:]
    ref,before=stage_states(p)
    z=before['late'].copy()
    for j in (7,4):advance(z,geo,controls(50.,ACTIONS[j]),p,24.)
    def measure(state):
        q=functional_probe(state[0],geo[0],p,carry=True)
        return {**q,'paired_increment':induction(p,m=geo,initial=state)['difference_over_pre']}
    base=measure(ref)
    def score(row):
        err=max(map(abs,row['metrics'].values()))
        eq(row['h'],24*row['days'])
        eq(err,row['error'])
        eq(err,abs(row['metrics'][row['worst']]))
        return err if row['proxy'] else math.inf
    for frac,v in x['cutoffs'].items():
        accepted=[i for i,row in enumerate(daily) if score(row)<float(frac)]
        assert accepted==list(range(v['daily_first'],43))
        no,yes=v['last_failed'],v['first_pass']
        assert score(no)>=float(frac)>score(yes)
        eq(yes['h']-no['h'],.05)
        for row in (no,yes):
            state=run(geo,controls(),p,row['h'],.05,z)
            assert outcome(state,ref)[0]==row['proxy']
            check=measure(state)
            for k,raw in check.items():eq(raw/base[k]-1.,row['metrics'][k])

def alternatives():
    from src.separate import SPLIT
    from src.memory import decomposition
    v=read('memory');alt=read('structural_fine');split=read('separate')
    screen=read('structural_screen')
    rows=screen['values']
    assert len({tuple(r[:5]) for r in rows})==screen['screened']
    assert sum(r[6]==12 for r in rows)==screen['coarse_pass']
    assert all(r[6]<0 or r[6]==12-int(r[7]).bit_count() for r in rows)
    passed={tuple(r[:5]) for r in rows if r[6]==12}
    kept=alt['confirmed']
    assert alt['count']==len(kept)==len(split['all'])
    assert all(tuple(r['coeff']) in passed and abs(r['drift'])<=.002 for r in kept)
    ds=[r for r in kept if r['reset_tau']<0<r['reset_structure']]
    assert len(ds)==alt['reversed']
    assert sum(q['structure']>q['tau'] for q in kept)==alt['structure_larger']
    assert min(ds,key=lambda r:abs(r['control']-v['selected']['control'][0][2]))==alt['selected']
    for orig,t in zip(kept,split['all']):
        assert orig['coeff']==t['coeff']
        eq(orig['control'],t['control']);eq(orig['reset_tau'],t['tau'])
        for label in ('scaffold','actin','tau'):eq(t['isolated'][label],t[label])
    assert sum(r['tau']<0<r['scaffold'] for r in split['all'])==split['isolated_reversals']
    mc=v['sensitivity']
    usable=[t for t in mc['draws'] if t is not None]
    assert len(usable)==mc['usable'] and len(mc['draws'])==mc['total']
    for t in usable:
        assert t['negative']==(t['original']<0)
        assert t['tau_flips']==(t['original']<0<t['tau'])
        assert t['receptors_flip']==(t['original']<0<t['resetting_receptors'])
    assert all(sum(r[k] for r in usable)==number for k,number in mc['counts'].items())
    recon=[v['selected'],v['reference'],alt['memory'],alt['refined'],split['selected'],split['variant']]
    err=max(map(close_shares,recon))
    original=library()
    checks=0
    for q,trial,isolated,label,times in [
        ([.78,1.,.66,76.,95.],v['selected'],split['selected'],'tau',v['recovery']),
        (alt['selected']['coeff'],alt['memory'],split['variant'],'scaffold',alt['recovery'])]:
        context,p=setup(q)
        with context:
            assert matrix(p)['count']==12
            verify_times(times,p)
            for target,recalc in [(trial,decomposition(p)),(isolated,decomposition(p,groups=SPLIT))]:
                eq(target['control'],recalc['control'])
                for field in ('one_reset','attribution'):
                    for k,u in target[field].items():eq(u,recalc[field][k])
                pair=recalc['one_reset']
                s='structure' if 'structure' in pair else 'scaffold'
                assert group([recalc['control'][0,2],pair['tau'][0,2],pair[s][0,2]])==label
                checks+=1
        assert library() is original
    assert matrix(selected())['count']==12
    return dict(confirmed=len(kept),screened=len(rows),full_replays=checks,brackets=8,
        worst_shapley_error=err,eligible=len(usable),isolated_reversals=split['isolated_reversals'])

def rescore(values,labels,sign,threshold,saved):
    z=sign*np.asarray(values)-threshold
    lo=z[np.array(labels)=='tau'];hi=z[np.array(labels)=='scaffold']
    m,n=len(lo),len(hi)
    assert (saved['tau'],saved['scaffold'])==(m,n)
    good=int(np.sum(lo<0)),int(np.sum(hi>=0))
    assert good==(saved['tau_correct'],saved['scaffold_correct'])
    eq(.5*(good[0]/m+good[1]/n),saved['balanced'])
    eq(.5*(np.mean(lo<-.01)+np.mean(hi>=.01)),saved['robust'])
    eq(min(min(-lo),min(hi)),saved['worst_margin'])
    ranks=np.sort(lo)
    auc=.5*(np.searchsorted(ranks,hi,side='left')+np.searchsorted(ranks,hi,side='right')).mean()/m
    eq(auc,saved['auc'])
    return m+n-sum(good)

def models():
    train=read('discriminator_plan')
    cases=read('structural_fine')['confirmed']
    labels=[group([c['control'],c['reset_tau'],c['reset_structure']]) for c in cases]
    assert labels==train['classes'] and Counter(labels)==train['training_counts']
    x=np.asarray(train['signals'])
    opts=train['candidates']
    assert len(opts)==x.shape[1]*x.shape[2]
    def rank(r):return r['balanced'],r['robust'],r['worst_margin'],r['auc']
    assert max(opts,key=rank)==train['winner']
    for a in opts:
        vs=x[:,a['time_index'],a['feature_index']]
        rescore(vs,labels,a['sign'],a['threshold'],a)
        # Recompute the best balanced accuracy over all finite training cuts.
        L=np.array(labels)=='tau';R=np.array(labels)=='scaffold'
        u=np.unique(vs[L|R]);q=.5*(u[1:]+u[:-1])
        bal=.5*(1.+(vs[L,None]<q).mean(axis=0)-(vs[R,None]<q).mean(axis=0))
        eq(max(max(bal),1.-min(bal)),a['balanced'])
    d=read('discriminator');b=read('challenge_rule');r=read('rate_challenge')
    threshold=train['winner']['threshold']
    eq(-threshold,b['threshold'])
    for item,key,stats in [(d,'total','statuses'),(b,'count','statuses'),(r,'samples','counts')]:
        assert sum(item[stats].values())==item[key]
        rows=item['accepted']
        assert len(rows)==len(set((q['center'],q['index']) for q in rows))
        assert all(q['status']==group(q['deltas']) for q in rows)
        freq=Counter(q['status'] for q in rows)
        assert freq=={k:item[stats][k] for k in ('tau','scaffold','mixed')}
    xx=np.array([q['signals'] for q in d['accepted']])
    ll=[q['status'] for q in d['accepted']]
    for name,p in train['by_feature'].items():
        assert p==max((w for w in opts if w['name']==name),key=rank)
        rescore(xx[:,p['time_index'],p['feature_index']],ll,p['sign'],p['threshold'],d['by_feature'][name])
    rescore(xx[:,0,0],ll,-1,threshold,d['winner'])
    rescore(xx[:,0,0],b['split_labels'],-1,threshold,b['split_score'])
    assert Counter(b['split_labels'])==b['split_counts']
    for tbl,key,clock in [(b,'broad','broad_control'),(r,'score','control')]:
        rows=tbl['accepted']
        ll=[z['status'] for z in rows]
        errors=rescore([z['value'] for z in rows],ll,-1,threshold,tbl[key])
        rescore([z['clock'] for z in rows],ll,-1,-30,tbl[clock])
    assert errors==r['error_count']
    assert r['samples']==len(b['accepted'])*r['per_parent']
    for lbl,a in r['witnesses'].items():
        data=[v['value'] for v in rows if v['status']==lbl]
        eq([min(data),max(data)],r['intervals'][lbl])
        assert (a['value']<=-threshold)!=(lbl=='scaffold')
        for k in ['split','split_fine']:
            w=a[k];close_shares(w)
            assert group([w['control'][0][2],w['one_reset']['tau'][0][2],
                          w['one_reset']['scaffold'][0][2]])==lbl
        ctx,p=setup(a['coeff'])
        for key,factor in zip(BOUNDS,a['multipliers']):p[P[key]]*=factor
        with ctx:
            assert matrix(p)['count']==12==a['checks']['count']
            base=run(p=p,hours=0.)
            feat=run(p=p,u=controls(50.),hours=24.,dt=.0125,initial=base)
            eq(a['value'],feat[0,S['tauBound']]/base[0,S['tauBound']])
    return dict(training=len(labels),scored_rules=len(opts),rate_errors=errors,independent_draws=b['count'],
       altered_rates=r['samples'],failures_replayed=len(r['witnesses']))

def measurement_panel():
    data=read('two_readings')
    old=read('rate_challenge')['accepted']
    dev=np.array(data['winning_training_features'])
    held=data['heldout']
    assert len(held)==data['accepted']
    assert data['draws']==sum(data['status'].values())
    assert len(old)==data['training']==len(dev)
    ids=data['selected_columns']
    eq(dev[:,ids.index(0)],[q['value'] for q in old])
    chk=np.array([r['values'] for r in held])
    assert len(set(q['index'] for q in held))==len(held)
    assert all(group(t['deltas'])==t['status'] for t in held)
    for k in data['test_labels']:assert sum(q['status']==k for q in held)==data['status'][k]
    def verify_scores(score,rows,expected,cuts):
        names=expected['order']
        mat=np.zeros((len(names),len(names)),dtype=int)
        robust=np.zeros(len(names))
        outside=np.zeros(len(names),dtype=int)
        for value,item in zip(score,rows):
            j=sum(int(value>=z) for z in cuts)
            if item['status'] not in names:
                outside[j]+=1
                continue
            i=names.index(item['status'])
            mat[i,j]+=1
            if (i==0 or value-.01>=cuts[i-1]) and (i==len(cuts) or value+.01<cuts[i]):robust[i]+=1
        eq(mat,expected['confusion']);eq(outside,expected['mixed_calls'])
        assert expected['correct']==mat.trace() and expected['accepted']==mat.sum()
        denom=mat.sum(axis=1)
        eq(np.mean(robust/denom),expected['robust'])
        eq(min(mat.diagonal()/denom),expected['worst_class'])
        eq(np.mean(mat.diagonal()/denom),expected['balanced'])
    for k,v in data['plans'].items():
        assert data['names'][v['column']]==v['other']
        eq(abs(v['weight_tau'])+abs(v['weight_other']),1.)
        assert len(v['thresholds'])==int(k[0])-1
        for array,items,mode in [(dev,old,'training'),(chk,held,'holdout')]:
            scores=v['weight_tau']*array[:,ids.index(0)]+v['weight_other']*array[:,ids.index(v['column'])]
            verify_scores(scores,items,v[mode],v['thresholds'])
    verify_scores(chk[:,ids.index(0)],held,data['controls']['locked'],[read('challenge_rule')['threshold']])
    verify_scores([v['clock'] for v in held],held,data['controls']['clock'],[30.])
    # Regenerate one new design point of each type and its native states.
    from src.two_readings import independent_design
    lookup={next(v['index'] for v in held if v['status']==k):k for k in data['test_labels']}
    for _,index,base,mults in independent_design():
        if index not in lookup:continue
        row=next(v for v in held if v['index']==index)
        context,p=setup(base)
        for name,f in zip(BOUNDS,mults):p[P[name]]*=f
        with context:
            ref=run(p=p,hours=0.)
            exposure=run(u=controls(50.),p=p,hours=24.,dt=.025,initial=ref)
            for column,v in zip(ids,row['values']):
                name,offset=data['names'][column].split(' at +')
                field={'bound_tau':'tauBound','PSD':'psd','synaptic_receptors':'syn',
                       'gain':'viability','outer_PS':'outer','tag':'comp'}[name]
                state=run(p=p,hours=float(offset.split()[0]),dt=.05,initial=exposure)
                divisor=1. if field in ('outer','comp') else ref[0,S[field]]
                eq(v,state[0,S[field]]/divisor)
    return dict(n_training=len(dev),n_held=len(chk),rules=len(data['plans']),native_replays=len(lookup))

def verify():
    from audit.identification import verify as identification
    return dict(resets=alternatives(),one_read=models(),panels=measurement_panel(),**identification())

if __name__=='__main__':
    data=verify()
    print(data)
    write('independent_alternatives',dict(tier=2,**data))
