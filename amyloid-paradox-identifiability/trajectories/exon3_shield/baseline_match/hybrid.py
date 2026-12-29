"""[IN-SILICO SIMULATION] Fit a common baseline response and optional tau-dependent loss."""
from itertools import product
import numpy as np
from scipy.optimize import least_squares
from tau_model import A,C,EA,EC,P,H,pred,save

def hybrid(idx,kind='free',obs=A,ctrl=C):
    """Residual with both arm errors profiled out, with or without a free exon multiplier."""
    n={'baseline':2,'common':3,'free':4}[kind]
    def parse(p):
        a,b=p[:2]
        k=p[2] if n>=3 else 0.
        s=p[3] if n==4 else 1.
        return a,b,k,s
    def objective(p,ret=False):
        a,b,k,s=parse(p)
        x=pred(H[0],k,s)
        e=(a+b*(ctrl-60))*(1-x)
        m=b*(1-x)
        z=(e-obs)/np.hypot(m*EC,EA)
        if ret:
            return z,x,e
        return z[idx]
    lo=[20.,0.,0.,0.][:n];hi=[90.,1.,1.,1.][:n]
    starts=[[56.,.05,.001,.1],[60.,.5,.04,.5],[64.,.98,.08,.98]]
    opt=min([least_squares(objective,x[:n],bounds=(lo,hi),ftol=1.e-11,xtol=1.e-11,gtol=1.e-11) for x in starts],
            key=lambda r:r.cost)
    assert opt.success
    a,b,k,s=parse(opt.x)
    z,x,e=objective(opt.x,True)
    return dict(model=kind,params=n,intercept=a,slope=b,k=k,s=(s if k>1e-8 else np.nan),
                rss=z[idx]@z[idx],gap60=a*(x[4]-x[5]),gap_observed_controls=(ctrl[4]-e[4])-(ctrl[5]-e[5]))
def run():
    rows=[]
    for rule,n in [('all',8),('WT_rescues',7),('rescues',6)]:
        for hold,kind in product([False,True],['baseline','common','free']):
            i=np.arange(n)
            if hold:i=i[(i!=4)&(i!=5)]
            row=hybrid(i,kind)
            rows.append(dict(rule=rule,held_pair=hold,n_fit=len(i),**row))
    save('hybrid',rows)
if __name__=='__main__':
    run()
