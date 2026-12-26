"""Check display consistency under an explicitly conditional beta quantile convention."""
from common import *
from ratio_audit import numerators
from scipy.special import betaincinv

def interval(n,a):
    a=np.asarray(a)
    return betaincinv(n*a,n*(1-a)+1,.025),betaincinv(n*a+1,n*(1-a),.975)

def main():
    rows=[];ranges=[]
    for r in pd.read_csv(R/'ratio_grid.csv').itertuples():
        k=round(r.reported*1000)
        W=numerators(r.m,r.n,k)
        n=r.m+r.n
        a=np.array(W)/(2*r.m*r.n)
        ll,hh=interval(n,a)
        good=(abs(ll-r.reported_lo)<=.0005)&(abs(hh-r.reported_hi)<=.0005)
        rows.append(dict(study=r.study,table=r.table,population=r.population,measure=r.measure,N=n,
              n_areas=len(W),adequate=sum(good),W=' '.join(map(str,np.array(W)[good])),
              compatible=bool(good.any()),min_error=max(abs(ll[0]-r.reported_lo),abs(hh[0]-r.reported_hi)) if len(W)==1 else
              np.min(np.maximum(abs(ll-r.reported_lo),abs(hh-r.reported_hi))) if len(W)>1 else np.nan))
        if r.study=='CTEPH' and r.population=="all" and r.table==6 and r.measure=='NTAR':
            for t in range(5,401):
                # For fixed N, both beta limits strictly increase with AUC by likelihood ratio ordering.
                from scipy.optimize import brentq
                l=r.reported-.0005;h=r.reported+.0005
                for idx,z in enumerate([r.reported_lo,r.reported_hi]):
                    def coord(x):
                        return interval(t,x)[idx]
                    if coord(l)>z+.0005 or coord(h)<z-.0005:
                        l=1;h=0;break
                    if coord(l)<z-.0005:l=brentq(lambda p:coord(p)-z+.0005,l,h)
                    if coord(h)>z+.0005:h=brentq(lambda p:coord(p)-z-.0005,l,h)
                if h>=l:
                    for m in [3,4,7]:
                        match=[i for i in numerators(m,t-m,k) if l<=i/(2*m*(t-m))<=h]
                        ranges.append(dict(N=t,lo=l,hi=h,events=m,n_others=t-m,empirical_numerators=' '.join(map(str,match))))
    u=pd.DataFrame(rows)
    assert u[u.population.eq("all")].compatible.sum()==41
    assert {q['N'] for q in ranges}==set(range(146,150))
    save(rows,"ratio_intervals")
    save(ranges,"ratio_effective_size")

if __name__=="__main__":main()
