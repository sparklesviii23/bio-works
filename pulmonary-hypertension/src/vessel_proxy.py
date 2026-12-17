"""Exact interval for target prevalence under differential capture and contamination."""
from common import np,save

def interval(q,eps,G):
    a=max(0,(q-eps)/(1-eps))
    b=min(1,q/(1-eps))
    out=[]
    for s,r in [(a,G),(b,1/G)]:
        p=s/(r*(1-s)+s)
        contaminant=(q-(1-eps)*s)/eps if eps else 0
        assert -1.e-12<=contaminant<=1+1.e-12
        assert abs((1-eps)*r*p/(1-p+r*p)+eps*contaminant-q)<1.e-12
        out.append(p)
    return out

if __name__=='__main__':
    rows=[]
    for eps in [0,.05,.1,.25,.5]:
        for G in [1,1.5,2,4,10]:
            for q in np.arange(21)/20:
                lower,upper=interval(q,eps,G)
                assert abs(upper+interval(1-q,eps,G)[0]-1)<1.e-12
                rows.append(dict(source='illustration',observed=q,contaminant_bound=eps,max_recovery_ratio=G,low=lower,high=upper))
    save(rows,'vessel_proxy')
