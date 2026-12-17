"""Sharp relation between flow mismatch and aggregate oxygen uptake."""
from common import np,pd,save
from scipy.optimize import brentq,minimize_scalar,minimize
from math import exp,expm1


def deficit(t,a,d):
    assert d<=t<=1.
    return (t*exp(-a*(1-d/t)) if t else 0)+((1-t)*exp(-a*(1+d/(1-t))) if t<1 else 0)-exp(-a)


def least(a,d):
    if d==0:return 0.,.5
    if d==1:return -expm1(-a),1.
    def slope(t):
        plus=(1-a*d/t)*exp(-a*(1-d/t))
        neg=(1+a*d/(1-t))*exp(-a*(1+d/(1-t))) if t<1 else 0
        return plus-neg
    if slope(d)>=0:t=d
    elif slope(1)<=0:t=1.
    else:t=brentq(slope,d,1,xtol=1.e-14)
    return deficit(t,a,d),t


def gap(a,p,g):
    v=p>0
    return (p[v]@np.exp(-a*g[v]/p[v]))-exp(-a)


def interval(a,loss):
    size=-expm1(-a)
    assert 0<=loss<=size+1e-14
    if loss>=size:return 1.,1.
    return loss/size,brentq(lambda d:least(a,d)[0]-loss,0.,1.)


def main():
    rows=[]
    for a in [.25,.5,1,1.26,2,4,8]:
        for d in np.arange(0,21)/20:
            low,t=least(a,d)
            high=-d*expm1(-a)
            if d<1:
                result=minimize_scalar(lambda t0:deficit(t0,a,d),bounds=(d,1.),method='bounded',options={'xatol':1.e-13})
                assert abs(min(result.fun,deficit(d,a,d),deficit(1,a,d))-low)<1.e-8
            for w in [0.,.5,1.]:
                # Join the lower and upper witnesses on disjoint regions.
                p=np.r_[w*t,w*(1-t),0.,(1-w)*d,(1-w)*(1-d)]
                g=np.r_[w*(t-d),w*(1-t+d),(1-w)*d,0.,(1-w)*(1-d)]
                assert np.isclose(.5*np.abs(p-g).sum(),d)
                test=gap(a,p,g)
                assert abs(test-w*low-(1-w)*high)<1e-12
            rows.append(dict(a=a,d=d,loss_min=low,loss_max=high,flow_excess=t))
    save(rows,'gas_frontier')
    # Randomized tests include structural shunt and unperfused capacity.
    rng=np.random.default_rng(763189)
    z=[]
    for n in [2,3,7,30]:
        err=[]
        for i in range(1500):
            p,g=rng.dirichlet(np.ones(n),2)
            if i%2==0:p[0]=0;p/=p.sum()
            if i%3==0:g[-1]=0;g/=g.sum()
            a=rng.uniform(.15,8.5)
            d=min(1.,np.abs(p-g).sum()/2)
            loss=gap(a,p,g)
            err.append(max(0,least(a,d)[0]-loss,loss+d*expm1(-a)))
        assert max(err)<1.e-12
        z.append(dict(regions=n,checks=len(err),max_violation=max(err)))
    save(z,'gas_frontier_test')
    ref=pd.read_csv('results/gas_exchange.csv')
    a=[]
    for v in ref.itertuples():
        p=np.array([v.flow_fraction_low,1-v.flow_fraction_low])
        G=v.G_low+v.G_high
        g=np.array([v.G_low,v.G_high])/G
        loss=gap(G/v.Q,p,g)
        L,H=interval(G/v.Q,max(0.,loss))
        tv=abs(p[0]-g[0])
        assert L-1.e-9<=tv<=H+1.e-9
        a.append(dict(G1=v.G_low,G2=v.G_high,Q=v.Q,f=p[0],loss=loss,lower=L,true=tv,upper=H))
    save(a,'gas_inverse')


if __name__=='__main__':main()
