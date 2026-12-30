"""Reproduce the ordered test on exported readings without using simulator state."""
from __future__ import annotations
from math import comb,expm1,log
from .config import LABEL,ROOT,HS,write_csv,read_csv

N=1024
WINDOWS=('early_start','early_end','return_start','return_end')
EXAMPLES=tuple(f'A{h:g}' for h in HS)+('C','B')
BANDS=(0.,.10,.25,.75)

def gate(row):
    """Check availability and order using reports only. Errors bounded by 10%."""
    if not all(row[k] for k in (*WINDOWS,'event','early_bound','return_bound')):return False
    t=[float(row[k]) for k in WINDOWS]
    if not (t[0]<t[1]<float(row['event'])<t[2]<t[3]):return False
    return .9*float(row['return_bound'])>=1.1*float(row['early_bound'])

def records(rows,key):
    """Keep the seven simulated channels separate. Only one would be observed."""
    out=[]
    for r in rows:
        if not gate(r):continue
        y=[r[f'{key}_{k}'] for k in WINDOWS]
        if not all(y):continue
        a,b,c,d=(float(r[k]) for k in WINDOWS)
        out.append([b-a,d-c,*map(float,y)])
    return out

def integer_cut(m):
    """Exact tail comparison for alpha = 1/200."""
    k=m+1
    tail=0
    while k>0:
        q=tail+comb(m,k-1)
        if 200*q>2**m:break
        tail=q
        k-=1
    return k

def signed_counts(x,band):
    """Independently derived directly from the two corrected interval means."""
    def corrected(a,b,span,tau):
        if tau==0:return b
        return b+(b-a)/expm1(log(2)*span/tau)
    neg=pos=0
    for de,dr,a,b,c,d in x:
        e=[corrected(a,b,de,tau) for tau in (.75-band,.75+band)]
        r=[corrected(c,d,dr,tau) for tau in (.75-band,.75+band)]
        neg+=int(max(r)<min(e))
        pos+=int(min(r)>max(e))
    k=integer_cut(len(x))
    return dict(eligible=len(x),negative=neg,positive=pos,unclear=len(x)-neg-pos,
                cutoff=k,conclusion='negative' if neg>=k else 'positive' if pos>=k else 'inconclusive')

def export():
    from .ordered import BLOCK,study,records as generate,features,obs,ERR
    import numpy as np
    # Keep the original random array dimensions. This is the first
    # predeclared group of the 1,024-person confirmation, never a best case.
    a=study(130100,BLOCK)
    t,y,b=generate(a)
    seen=a.availability&(t<a.e.schedule.exit[:,None])
    all_y=np.concatenate([y,b[None]])
    observed=obs(a.e.conc[a.e.loc::len(a.e.dt)],t[:,[0,3]])*(1+ERR*a.chemistry)
    event_index=np.flatnonzero(a.e.schedule.planned==90)[0]
    delivered=~a.e.schedule.skipped[event_index]
    out=[]
    for i in range(N):
        r=dict(label=LABEL,record=i+1,event=a.returned[i] if delivered[i] and a.returned[i]<a.e.schedule.exit[i] else '',
               early_bound=observed[i,0] if seen[i,0] else '',return_bound=observed[i,1] if seen[i,3] else '')
        for j,k in enumerate(WINDOWS):r[k]=t[i,j]+.5 if seen[i,j] else ''
        for ch,z in zip(EXAMPLES,all_y,strict=True):
            for j,k in enumerate(WINDOWS):r[f'{ch}_{k}']=z[i,j] if seen[i,j] else ''
        out.append(r)
    write_csv('ordered_example',out,ROOT/'charts')
    raw=read_csv('ordered_example',ROOT/'charts')
    checks=[]
    for band in BANDS:
        signs,keep,_=features(a,lower=.75-band,upper=.75+band)
        for key,z in zip(EXAMPLES,signs[:,:N],strict=True):
            ans=signed_counts(records(raw,key),band)
            assert ans['eligible']==keep[:N].sum()
            assert ans['negative']==np.sum(z==1) and ans['positive']==np.sum(z==-1)
            checks.append(dict(label=LABEL,channel=key,N=N,band=band,**ans))
    write_csv('order_replay',checks)
    print('Ordered intervals replayed from CSV.',len(checks),'decisions,',checks[0]['eligible'],'eligible.',flush=True)

def viewer():
    from .ordered import cuts
    rows=read_csv('ordered_example',ROOT/'charts')
    return dict(data={key:records(rows,key) for key in EXAMPLES},critical=cuts(N).tolist())

if __name__=='__main__':export()
