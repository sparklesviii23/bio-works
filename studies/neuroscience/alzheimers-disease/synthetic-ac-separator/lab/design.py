"""Fisher-information search with schedule constraints, followed by cohort holdout."""
from __future__ import annotations
import numpy as np
from .config import *
from .biology import people,exposure,response
from .observations import assemble,panels
from .metrics import Theory,nuisance,design_d,reference,need

GAPS=[f'{kind}{L}' for kind in ['gap','step'] for L in [28,42,56,70,84,90]]
CROSS=['short-first','long-first','alternate','reverse']
PROGRAMS=GAPS+CROSS+['chirp','monthly','continuation']
N_SPARSE=12

def grid(name,gap):
    """Fixed cadence up to the nearest budgeted day on each side of zero."""
    last=plan(name).end
    return np.arange(DAY0,last+1,gap,dtype=int)

def dates(name):
    return np.arange(DAY0,plan(name).end+1,dtype=int)

def info(m:Theory,sigma):
    X,V=m.moments(sigma)
    # Tiny diagonal stabilizer, also used in the full reference inverse.
    V+=1.e-10*np.diag(np.maximum(1.e-20,np.diag(V)))
    U=(X[[0,0,1]]-X[[2,1,2]]).T
    return (U,V,nuisance(m.days,m.nchan),np.arange(len(V)).reshape(m.nchan,-1).T)

def add_information(component,chosen):
    """Exact Schur increment for adding a day with one or two measurements.
    All candidate days at once. The nuisance trend is re-estimated on each set.
    No outcome from the validation cohort enters this calculation.
    """
    U,V,D,lookup=component
    ix=lookup[np.array(chosen)-1].ravel()
    us=U[ix];ds=D[ix]
    inv=np.linalg.inv(V[np.ix_(ix,ix)])
    C=np.linalg.inv(ds.T@inv@ds)
    slope=C@(ds.T@inv@us)
    fitted=inv@(us-ds@slope)
    base=np.sum(fitted*us,axis=0)
    cross=V[:,ix]
    vv=cross@inv
    J=D-vv@ds
    q=U-D@slope-cross@fitted
    score=np.full((len(lookup)+1,3),-np.inf)
    r=np.setdiff1d(np.arange(len(lookup))+1,chosen)
    z=lookup[r-1]
    innovation=V[z[:,:,None],z[:,None,:]]-vv[z]@cross[z].transpose(0,2,1)
    innovation+=J[z]@C@J[z].transpose(0,2,1)
    extra=np.sum(q[z]*np.linalg.solve(innovation,q[z]),axis=1)
    score[r]=base+extra
    return score,base

def criterion(d2):
    # Maximin discriminability across response speeds and three class pairs.
    return np.min(d2,axis=(0,-1))

def greedy(models,all_days,spacing,budgets,required,iterate=True):
    """Constrained forward search. One-exchange local improvements at each
    requested budget. No claim of global optimality over arbitrary waveforms.
    """
    fixed=[int(np.where(all_days==t)[0][0]) for t in required[1:]]
    keep=sorted(fixed)
    def search(base):
        score=[]
        for m in models:
            inc,d0=add_information(m,base)
            score.append(inc)
        out=criterion(np.stack(score))
        near=np.min(abs(all_days[:,None]-all_days[[0]+base][None,:]),axis=1)
        out[near<spacing]=-np.inf
        return out
    def add(remaining):
        s=search(remaining)
        j=int(np.argmax(s))
        assert np.isfinite(s[j]),(remaining,spacing)
        return sorted(remaining+[j]),s[j]
    picked={}
    while len(keep)+1<max(budgets):
        keep,value=add(keep)
        if len(keep)+1 in budgets:
            swaps=0
            if iterate:
                for _ in range(4):
                    old=swaps
                    for j in list(keep):
                        if j in fixed:continue
                        candidate,val=add([k for k in keep if k!=j])
                        if val>value+1.e-10*max(1.e-7,value):
                            keep,value=candidate,val;swaps+=1
                    if old==swaps:break
            picked[len(keep)+1]=([0]+keep.copy(),value,swaps)
    return picked

def search_seed():
    p=people(DISC,91,Scenario())
    rows=[];best={};by_h={}
    def submit(mats,design,name,method,days,idx,swaps=0,expected=None):
        actual=days[idx]
        ds=np.stack([design_d(m.select(idx),SIGMA[design]) for m in mats])
        f=ds.min()
        if expected is not None:
            assert np.isclose(f*f,expected,rtol=1.e-5,atol=1.e-12),(f*f,expected)
        cell=dict(design=design,waveform=name,method=method,visits=len(idx),
                    days=' '.join(map(str,actual)),swaps=swaps,worst_d=f,
                    worst_N95_upper=int(np.ceil((3.92/max(1.e-16,f))**2)))
        for h,d in zip(HS,ds):
            rows.append({**cell,'h_days':h,'d_AC':d[0],'d_AB':d[1],'d_BC':d[2],
                    'ac_N256':reference(d)['ac_accuracy'],'three_N256':reference(d)['three_accuracy']})
        return f
    for name in PROGRAMS:
        pl=plan(name)
        e=exposure(p,pl,Scenario())
        cases=[]
        if name in GAPS:cases.append('D2')
        if name in CROSS:cases.append('D3')
        cases.append('D4')
        for design in cases:
            full=dates(name) if design=='D4' else grid(name,7)
            view=panels(e,full,design)
            mats=[Theory.from_sample(assemble(response(e,h),view)) for h in HS]
            for gap in (7,14):
                idx=np.where((full-DAY0)%gap==0)[0].tolist()
                f=submit(mats,design,name,'every_'+str(gap),full,idx)
                if design!='D4':
                    if design not in best or best[design]['worst_d']<f:
                        best[design]=dict(waveform=name,days=full[idx].tolist(),method='every_'+str(gap),worst_d=f)
            search=[info(m,SIGMA[design]) for m in mats]
            if design=='D4':
                required=[DAY0,-16,0,full[-1]]
                optim=greedy(search,full,3,[8,12,16,20],required)
            else:
                required=[DAY0,-14,0,full[-1]]
                optim=greedy(search,full,7,[12],required)
            for budget,(idx,v,swaps) in optim.items():
                f=submit(mats,design,name,'optimized_'+str(budget),full,idx,swaps,v)
                key=design+'_'+str(budget) if design!='D4' else ('D4' if budget==N_SPARSE else 'D4_'+str(budget))
                if key not in best or best[key]['worst_d']<f:
                    best[key]=dict(waveform=name,days=full[idx].tolist(),method='optimized_'+str(budget),worst_d=f)
        print('Screened',name,'| current 12-visit winner',best['D4']['waveform'],round(best['D4']['worst_d'],4),flush=True)
    best['D1']=dict(waveform='coarse',days=[0,182,364,546],method='fixed_182')
    write_csv('screen',rows)
    write_json('designs',best)
    print('Locked schedules saved.',flush=True)
    return best
if __name__=='__main__':search_seed()

