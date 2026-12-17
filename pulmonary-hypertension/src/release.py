"""Independent scalar equilibrium calculation for two ligands, one receptor and one sink."""
from common import np,pd,save
from scipy.optimize import brentq

def solve(k):
    totals=np.array([1.,4.])
    a=1/np.array([.3,.1])
    b=1/np.array([k,.03])
    def state(d):
        def comp(r):
            fractions=totals/(1+a*r+b*d)
            return fractions,a*r*fractions,b*d*fractions
        r=brentq(lambda v:v+comp(v)[1].sum()-1,0.,1.,xtol=5.e-15)
        x,c,j=comp(r)
        w=totals*a/(1+a*r+b*d)**2
        u=w[::-1]*(b[::-1]-b)-b
        return d+j.sum(),x,c,u,r
    def from_total(t):
        d=brentq(lambda v:state(v)[0]-t,0,t,xtol=2.e-15)
        return state(d)
    row={'relative_K':k}
    _,x0,c0,u0,r=state(0.)
    for i in [0,1]:
        d=brentq(lambda v:state(v)[3][i],0,1.e5,xtol=5.e-15) if u0[i]>0 else 0
        t,x,c,u,r=state(d)
        row.update({name+str(i+1):v for name,v in [('initial_sign_factor',u0[i]),('initial_c',c0[i]),('initial_free',x0[i]),('free_sink_at_max',d),('total_sink_at_max',t),('free_at_max',x[i]),('c_at_max',c[i]),('ratio',c[i]/c0[i])]})
        if d:
            assert x[i]<x0[i] and c[i]>c0[i]
            assert state(.99*d)[3][i]>0>state(1.01*d)[3][i]
    return from_total,row
if __name__=='__main__':
    data=pd.read_csv('results/competition.csv')
    out=[]
    for k,g in data.groupby('relative_K'):
        f,row=solve(k);v=[f(t) for t in g.sink]
        channel=np.stack([r[2] for r in v])
        sign=np.sign(np.stack([r[3] for r in v]))
        x=np.stack([r[1] for r in v])
        assert (np.diff(x,axis=0)<0).all()
        slopes=np.sign(g[['slope1','slope2']].values)
        row['sign_matches']=(slopes==sign).sum()
        row['points']=len(g)
        row['max_error']=abs(channel-g[['channel1','channel2']].values).max()
        assert row['sign_matches']==2*len(g)
        assert row['max_error']<1.e-8
        out.append(row)
    save(out,'competition_release')
