"""Quadratic-form null model for grouped prediction of reported trial effects."""
from trial_prediction import original,np,pd,stats,save,grouped,fit
from scipy.integrate import quad

def tail(lam):
    # Inversion of the characteristic function at zero. Rescale without
    # changing the event. Remove numerical null directions only.
    v=lam/max(abs(lam))
    v=v[abs(v)>1e-12]
    assert v.min()<0<v.max()
    def f(t):
        theta=.5*np.arctan(2*t*v).sum()
        return np.sin(theta)*np.exp(-.25*np.log1p(4*t*t*v*v).sum())/t
    ans,err=quad(f,0,np.inf,epsrel=1e-12,epsabs=1e-12,limit=400)
    assert err<1e-9
    return .5-ans/np.pi

def main():
    d=original()
    x=d.change.to_numpy();r=d.odds.to_numpy()
    y=np.log(r)
    g=d.study.to_numpy()
    w=d.weight.values
    rng=np.random.default_rng(815230)
    rows=[]
    for unit in ["study","drug"]:
        h=d[unit].to_numpy()
        N=len(g);I=np.eye(N);W=np.diag(w)
        for rho in [0,.25,.5,.75]:
            U,V=np.array([grouped(x,z,w,g,h,rho) for z in I]).transpose(1,2,0)
            A=(I-U).T@W@(I-U)-(I-V).T@W@(I-V)
            # Denominator is the squared prediction error of the intercept-only forecasts.
            B=(I-V).T@W@(I-V)
            assert abs(A@np.ones(N)).max()<1e-12 and abs(B@np.ones(N)).max()<1e-12
            S=((1-rho)*I+rho*(g[:,None]==g[None,:]))/np.sqrt(w[:,None]*w[None,:])
            C=np.linalg.cholesky(S)
            diff=(y@A@y)/(y@B@y)
            L=C.T@(A-diff*B)@C
            lam=np.linalg.eigvalsh(L)
            exact=tail(lam)
            # Simulate the original correlated log odds estimates. No latent
            # Gaussian error is added to the observed walking differences.
            sims=200000;count=0
            for _ in range(20):
                Y=rng.normal(size=(sims//20,N))@C.T
                new=((Y-Y@U.T)**2)@w
                null=((Y-Y@V.T)**2)@w
                count+=np.count_nonzero(new/null-1<=diff)
            assert abs(count/sims-exact)<.005
            rows.append(dict(group=unit,rho=rho,gain_relative=-diff,one_sided=exact,
                             n=sims,simulation=count/sims,nonzero_eigenvalues=(abs(lam)>1e-10).sum(),
                             smallest=lam.min(),largest=lam.max()))
    save(rows,"trial_null")
    print(pd.DataFrame(rows).round(5).to_string(index=False))
if __name__=="__main__":main()
