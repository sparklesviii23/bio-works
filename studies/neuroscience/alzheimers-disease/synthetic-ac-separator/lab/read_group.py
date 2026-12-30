"""Read the exported synthetic observations one class and one group at a time.

The scorer accepts a 2D array, dates and event records. No counterfactual,
personal state, speed, population gain or class label enters the decision.
"""
from functools import lru_cache
import argparse
import numpy as np
from .config import ROOT,LABEL,CLASSES,read_csv,write_csv,rng

@lru_cache(None)
def prototypes(mode,n):
    cols=('depth','rebound','pulse') if mode=='full' else ('rebound',)
    pts=read_csv('check',ROOT/'contrast')
    c=np.array([[[float(x[q+'_'+k]) for q in cols] for x in pts] for k in CLASSES])
    cut=next(row for row in read_csv('compact_limits') if row['rule']==mode and int(row['N'])==n)
    edge=np.array([[float(cut.get('declare_'+a+'_over_'+b,0)) for b in CLASSES] for a in CLASSES])
    return c,edge

def read_group(values,days,dates,first,last=None):
    """Use NaN for missed readings and −999 for missing events in the export."""
    values=np.asarray(values,dtype=float)
    dates=np.asarray(dates,dtype=int)
    days=np.asarray(days,dtype=int)
    first=np.asarray(first,dtype=int)[:,None]
    n=len(values)
    if n not in (128,256):raise ValueError('This replay uses groups of 128 or 256.')
    if values.shape!=(n,len(days)) or dates.shape!=values.shape or first.shape!=(n,1):
        raise ValueError('Supply one synthetic record per person.')
    if len(set(days))!=len(days):raise ValueError('Duplicate scheduled visit.')
    mode='full' if n==128 else 'four'
    if mode=='full' and (last is None or np.shape(last)!=(n,)):
        raise ValueError('Final event records required for three comparisons.')
    def side(planned,eligible=True):
        ok=np.isin(days,planned)&np.isfinite(values)&eligible
        count=ok.sum(1)
        return np.where(count>0,np.where(ok,values,0.).sum(1)/np.maximum(count,1),np.nan)
    pairs={}
    if mode=='full':
        last=np.asarray(last,dtype=int)[:,None]
        pairs['depth']=side([-28,-16,0])-side([83,87])
    pairs['rebound']=side([91,94],(first!=-999)&(dates>=first)&(dates<=first+5))-side([17,25])
    if mode=='full':
        pairs['pulse']=side([146],(last!=-999)&(dates>=last)&(dates<=last+1))-side([143],(dates<last)&(dates>=last-4))
    use={name:np.isfinite(v).sum() for name,v in pairs.items()}
    row=dict(N=n,rule=mode,**{name+'_count':int(v) for name,v in use.items()},
             **{name:(float(np.nanmean(v)) if use[name] else None) for name,v in pairs.items()})
    if not all(use.values()):return dict(**row,forced='?',declaration='?')
    vec=np.asarray([row[name] for name in pairs])
    centers,critical=prototypes(mode,n)
    distances=np.sum((centers-vec)**2,axis=-1).min(axis=-1)
    winners=np.flatnonzero(distances==distances.min())
    best=int(winners[0])
    other=np.arange(3)!=best
    passed=(distances[other]-distances[best])>critical[best,other]
    return dict(**row,**{'d2_'+k:float(x) for k,x in zip(CLASSES,distances)},
              forced=CLASSES[best] if len(winners)==1 else '?',
              declaration=CLASSES[best] if passed.all() else '?')

def replay():
    with np.load(ROOT/'charts/charts.npz',allow_pickle=False) as z:
        assert str(z['label'])==LABEL
        values=z['rapid'];days=z['rapid_nominal'];dates=z['rapid_day']
        day=z['planned_pulses'].tolist()
        pulses=z['pulse_days'];first=pulses[:,day.index(90)];last=pulses[:,day.index(146)]
    for n in (128,256):
        total=len(first)//n
        # The explorer shows each 128-person block once, in random class order.
        assignment=rng(98101,n).permutation(np.arange(total)%3)
        idx=np.isin(days,[17,25,91,94]) if n==256 else np.ones(len(days),bool)
        for group in range(total):
            keep=slice(group*n,(group+1)*n)
            for i,k in enumerate(CLASSES):
                result=read_group(values[i,keep][:,idx],days[idx],dates[keep][:,idx],
                                  first[keep],last[keep] if n==128 else None)
                yield dict(label=LABEL,block=group+1,first_id=group*n+1,last_id=(group+1)*n,
                    **result,truth=k,show=int(n==128 and assignment[group]==i))

def run(inspect=None):
    data=list(replay())
    if inspect is not None:
        row=next(t for t in data if t['block']==inspect and t['show'])
        print(LABEL)
        for k in ('N','first_id','last_id','depth','rebound','pulse','depth_count','rebound_count',
                  'pulse_count','d2_A','d2_B','d2_C','declaration','truth'):
            print(k,row[k])
        return
    for mode in ('full','four'):
        rows=[r for r in data if r['rule']==mode]
        write_csv('replay_'+mode,rows)
        a=sum(r['declaration']==r['truth'] for r in rows)
        print(mode,len(rows)//3,'disjoint exported blocks,',a,'/',len(rows),'correct declarations')
if __name__=='__main__':
    args=argparse.ArgumentParser(description='Replay the frozen rule on the exported synthetic group.')
    args.add_argument('--group',type=int,choices=range(1,94),metavar='1..93')
    run(args.parse_args().group)

