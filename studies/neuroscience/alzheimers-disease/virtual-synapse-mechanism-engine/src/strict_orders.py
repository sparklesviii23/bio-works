"""Re-challenge every surviving contact at day 14 and day 28 after stopping.

New fast integrations at each horizon. Do not feed the first measurement
into the second. Dead contacts are scored as failures and never stimulated.
"""
from concurrent.futures import ProcessPoolExecutor
from multiprocessing import get_context
from .experiments import *
from .locked import selected
from .io import budget, read
import os

def measure(y,p,m):
    return dict(**functional_probe(y[0],m[0],p,carry=True),
                paired_increment=induction(p,m=m,initial=y)['difference_over_pre'])

def dose(state,code,p,m):
    y=state.copy()
    for c in code:
        u=controls(50.,None if c=='-' else ACTIONS[int(c)])
        advance(y,m,u,p,24.,.05)
    return y

def one(job):
    key,stage,init,ref,reference,p=job
    m=contact()[None,:]
    y=dose(init,key,p,m)
    out={}
    for day in (14,28):
        advance(y,m,controls(),p,336.,.05)
        if y[0,S['lost']]:
            out[day]=None
        else:
            vals=measure(y,p,m)
            changes=[v/reference[k]-1. for k,v in vals.items()]
            good=outcome(y,ref)[0]
            out[day]=dict(delta=changes,coarse=good,strict=bool(good and max(map(abs,changes))<.05))
    return key,stage,out

def main():
    p=selected()
    order=read('selected_orders')
    m=contact()[None,:]
    ref,st=stage_states(p)
    reference=measure(ref,p,m)
    jobs=[]
    totals={}
    skipped=0
    for stage,y in st.items():
        phases=order['stages'][stage]['lengths']
        totals[stage]={}
        for size,v in phases.items():
            n=int(size)
            group=totals[stage][size]=dict(total=len(v['records']),trials={},days={})
            for code,ok,*_ in v['records']+[['-'*n,int(v['sham'][0])]]:
                t=dose(y,code,p,m)
                advance(t,m,controls(),p,336.,.05)
                assert outcome(t,ref)[0]==bool(ok),(stage,code,'wash step disagreement')
                if t[0,S['lost']]:
                    skipped+=1
                    continue
                jobs.append((code,stage,y,ref,reference,p))
    print(len(jobs),'survivors including sham,',skipped,'removed',flush=True)
    jobs.sort(key=lambda t:(t[1]!='late',len(t[0]),t[0]))
    workers=max(1,int(os.environ.get('SLICE_JOBS','6')))
    with ProcessPoolExecutor(max_workers=workers,mp_context=get_context('spawn')) as pool:
        for i,(code,stage,days) in enumerate(pool.map(one,jobs,chunksize=1)):
            for day,record in days.items():
                if record is None:continue
                trials=totals[stage][str(len(code))]['trials'].setdefault(str(day),{})
                trials[code]=[int(record['coarse']),int(record['strict']),*record['delta']]
            if (i+1)%32==0:print('Two-horizon rechallenges',i+1,'of',len(jobs),flush=True)
    for stage,d in totals.items():
        for size,v in d.items():
            for day in [14,28]:
                rows=v['trials'].get(str(day),{})
                used={k:q for k,q in rows.items() if '-' not in k}
                passes=[k for k,q in used.items() if q[1]]
                failed=[sum(abs(q[j])>=.05 for q in used.values()) for j in range(2,8)]
                result=dict(sham=bool(rows.get('-'*int(size),[0,0])[1]),strict=len(passes),
                    live=len(used),coarse=sum(q[0] for q in used.values()),failed_by_measure=failed,
                    maximum=max((abs(x) for q in used.values() for x in q[2:]),default=None),
                    reversed_pairs=[k for k in passes if k[::-1] not in passes])
                print(stage,size,day,len(passes),result['live'],result['sham'],failed,flush=True)
                v['days'][str(day)]=result
    write('strict_orders',dict(tier=2,measures=list(reference),reference=reference,
        step_h=.05,days=[14,28],stages=totals,survivors_with_shams=len(jobs),dead_with_shams=skipped,
        record='proxy pass, strict pass, then relative differences in measures order. Absorbed arms omitted.'))
    budget()

if __name__=='__main__':main()
