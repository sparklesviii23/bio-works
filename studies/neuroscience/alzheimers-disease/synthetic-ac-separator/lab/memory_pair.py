"""Remove arbitrary additive calendar-day errors by exact time matching.

The synthetic pair is assigned before outcomes, with the second chart
starting later. Each pair uses at most one observed score per common day.
"""
from __future__ import annotations
import numpy as np
from . import digital as d
from .config import Scenario,DIGITAL,DAY0,HS,write_csv,rng
from .stress import ALL

SHIFTS=(0,7,14,21,28,35,42,49,56)
BLOCK=1000

def readings(seed,sc=Scenario(),n=BLOCK):
    plan=d.repeated(*d.LOCK)
    p=d.people(n,seed,sc)
    e=d.exposure(p,plan,sc)
    v=d.panel(e,d.calendar(plan),'digital')
    # One value at the first available slot per actual day. Calendar
    # errors are common even in the presence of reordered or duplicate days.
    grid=np.arange(d.DAY-1,d.END+2)
    selected=np.full((n,len(grid)),v.date.shape[1],dtype=int)
    i,j=np.nonzero(v.seen)
    np.minimum.at(selected,(i,v.date[i,j]-grid[0]),j)
    ok=selected<v.date.shape[1]
    obs=np.take_along_axis(v.base+DIGITAL*v.white,np.minimum(selected,v.date.shape[1]-1),axis=1)
    t=np.broadcast_to(grid,selected.shape)
    actual=d.templates(e,t)
    predicted=d.templates(d.population(e),t)
    return t,ok,obs,actual,predicted,p.variability

def compare(data,shift,bias=None):
    tt,seen,obs,y,x,scale=data
    assert len(tt)%2==0 and 0<=shift<tt.shape[1]
    a=(slice(0,None,2),slice(shift,None))
    b=(slice(1,None,2),slice(None,tt.shape[1]-shift))
    t=tt[a]
    assert np.array_equal(t,tt[b]+shift)
    ok=seen[a]&seen[b]
    features=x[a]-x[b]
    signal=y[a]-y[b]
    if bias is None:bias=0.
    raw=(obs[a]+bias)-(obs[b]+bias)
    z=np.concatenate((d.nuisance(t+.5),features,signal,raw[...,None]),axis=2)
    gram=d.whitened_gram(t,ok,z)
    q=d.schur(gram)
    sd=DIGITAL*np.hypot(scale[::2],scale[1::2])
    k=d.K
    var=q[:,:k,:k]*sd[:,None,None]**2
    mu=q[:,k:2*k,:k]
    direct=q[:,-1,:k]
    u=slice(3+k,3+2*k)
    oracle=d.oracle_distance(gram[:,u,u],sd)
    profile=d.oracle_distance(q[:,k:2*k,k:2*k],sd)
    return d.Block(mu,var,oracle,profile,ok.sum(1),direct)

def matched(seed,n,offset,sc=Scenario()):
    return d.pools([compare(readings(i,sc),offset) for i in range(seed,seed+n//BLOCK)])

def screen():
    # Matched pilot populations for all timings. Minimize confusion with
    # both the direct and the constant response at every speed.
    bins={s:[] for s in SHIFTS}
    for seed in range(150000,150016):
        obs=readings(seed)
        for s in SHIFTS:bins[s].append(compare(obs,s))
    rows=[]
    for s,parts in bins.items():
        x=d.pools(parts)
        rule=d.training(x)
        mu=np.concatenate([x.mu.mean(0),np.zeros((1,d.K))])
        v=mu[:,None,:]-mu[None,:,:]
        w=rule.coef[:,None,:]-rule.coef[None,:,:]
        dist=np.sqrt(np.maximum(0,(v*w).sum(-1)))
        j=dist[rule.group[:,None]!=rule.group[None,:]].min()
        rows.append(dict(start_offset=s,pairs=len(x.mu),mean_shared_days=x.visits.mean(),objective=j,
            **{f'AC_{h:g}':dist[i,-2] for i,h in enumerate(HS)},CB=dist[-2,-1]))
    rows.sort(key=lambda t:-t['objective'])
    write_csv('memory_pair_search',rows)
    print('Calendar pairs',rows[0],flush=True)
    return rows[0]['start_offset']


LOCKED=42
PAIR_COUNTS=(10000,20000,32000)

def confirm():
    from .config import write_json
    rule=d.training(matched(150300,40000,LOCKED))
    write_json('memory_pair_rule',dict(coef=rule.coef,offset=rule.offset,group=rule.group))
    out=[]
    for key in ['reference','joint']:
        sc=ALL.get(key,(Scenario(),))[0]
        groups=[]
        for i in range(6):
            seed=151000+64*i
            arr=matched(seed,64000,LOCKED,sc)
            groups.append({n:d.evaluate(arr,rule,n,seed+125000+n,2048) for n in PAIR_COUNTS})
        for n in PAIR_COUNTS:
            result,_=d.summarize(groups,n,key)
            for x in result:
                x['pairs']=x['N']
                x['N']=n*2
                x['mean_matched_days']=x.pop('mean_visits')
                x['offset']=LOCKED
            out.extend(result)
            print('Matched calendar days',key,2*n,*[round(min(t[k] for t in result),4)
                  for k in ('ac_accuracy','three_accuracy','worst_recall')],flush=True)
    write_csv('memory_pair',out)

def run():
    assert screen()==LOCKED
    confirm()
if __name__=='__main__':run()
