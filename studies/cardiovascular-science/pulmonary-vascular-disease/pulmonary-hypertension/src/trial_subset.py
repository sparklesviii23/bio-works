"""Identify the common study subset behind the printed arm regressions."""
from trial_review import data,weighted
from common import np,pd,save
from fractions import Fraction as F
import decimal
from decimal import Decimal as D
from functools import lru_cache

# PMC8556931, Fig. 2. Intercepts first. Each coordinate has four decimals.
FIG=dict(CI=('-2.5735','-2.0812'),mPAP=('-2.6699','0.2306'),
         RAP=('-3.0334','0.3457'),PVR=('-2.7671','0.0037'))

def proof(d,name,subsets,levels=21):
    a,b=map(F,FIG[name])
    rad=F(1,20000)
    # Positive weights can be rescaled to 1 / [s + v*(1-s)]
    # with s=t/(1+t), t>=0. A normal equation must enclose 0.
    records=[]
    selected=d.dropna(subset=[name])
    for row in selected.itertuples():
        e=int(row.Y2)
        u=2*e+(e==0);z=2*(row.n-e)+(e==0)
        x=F(str(getattr(row,name)))
        var=F(2,u)+F(2,z)
        with decimal.localcontext() as ctx:
            ctx.prec=52
            y=F(D(u).ln()-D(z).ln())
        assert 0<u<10000 and 0<z<10000
        centre=y-a-b*x
        delta=rad*(1+abs(x))+F(1,10**48)
        records.append((row.study,var,x,centre-delta,centre+delta))
    gids=sorted(d.study.unique())
    choose=((subsets[:,None]>>np.arange(len(gids))[None,:])&1)
    gs=choose[:,[gids.index(j) for j in selected.study]]
    x=selected[name].to_numpy()
    rank=(np.max(np.where(gs,x,-np.inf),axis=1)>np.min(np.where(gs,x,np.inf),axis=1))
    candidates=np.nonzero(rank)[0]
    scale=10**11
    stack=[(F(0),F(1),0,candidates)]
    out=[]; boxes=0;deep=0
    while stack:
        l,r,h,ix=stack.pop()
        if not len(ix):continue
        deep=max(deep,h);boxes+=1
        bounds=[]
        for j,var,x,c1,c2 in records:
            lo,hi=sorted([1/(l+(1-l)*var),1/(r+(1-r)*var)])
            v1=min(lo*c1,hi*c1); v2=max(lo*c2,hi*c2)
            bounds.append([int(value*scale//1) for value in (v1,-v2,min(x*v1,x*v2),-max(x*v1,x*v2))])
        assert max(abs(v) for row in bounds for v in row)*len(bounds)<2**62
        keep=(gs[ix]@np.array(bounds,dtype=np.int64)<=0).all(axis=1)
        ix=ix[keep]
        if len(ix):
            if h<levels:
                m=(l+r)/2
                stack.extend([(l,m,h+1,ix),(m,r,h+1,ix)])
            else:
                for i in ix:
                    out.append((subsets[i],float(l/(1-l)),float(r/(1-r)) if r<1 else np.inf))
    cert=pd.DataFrame(out,columns=['subset','lower','upper']).groupby('subset').agg({'lower':'min','upper':'max'}).reset_index()
    return cert,dict(panel=name,subsets_in=len(subsets),rank_two=len(candidates),
                     possible=len(cert),boxes=boxes,depth=deep,grid=scale)
def main():
    d,_=data()
    d=d.dropna(subset=['Y2'])
    groups=sorted(d.study.unique())
    assert len(groups)==12
    subs=np.arange(1,1<<len(groups),dtype=np.int64)
    trace=[]; possible={}
    for name in FIG:
        c,r=proof(d,name,subs,levels=16)
        possible[name]=c
        trace.append(r)
        subs=c.subset.to_numpy(dtype=np.int64)
    print(trace,subs)
    assert len(subs)==1
    omit=[int(k) for i,k in enumerate(groups) if not (int(subs[0])>>i)&1]
    assert omit==[6,7,10]
    df=d[~d.study.isin(omit)]
    rows=[]
    for name,(inter,slope) in FIG.items():
        interval=possible[name].set_index('subset').loc[subs[0]]
        for k,sub in [('common subset',df),('all available',d)]:
            fit=weighted(sub,x=name)
            yes=all(abs(fit[x]-float(v))<=.00005 for x,v in [('intercept',inter),('slope',slope)])
            if k=='common subset':assert yes and interval.lower<=fit['tau2']<=interval.upper
            row=dict(panel=name,selection=k,**fit,printed_intercept=inter,printed_slope=slope,match=yes,
                     omitted=' '.join(map(str,omit)) if k=='common subset' else '',
                     permitted_min=interval.lower if yes else np.nan,permitted_max=interval.upper if yes else np.nan)
            rows.append(row)
    save(trace,'trial_selection')
    save(rows,'trial_figure')
if __name__=="__main__":
    main()

