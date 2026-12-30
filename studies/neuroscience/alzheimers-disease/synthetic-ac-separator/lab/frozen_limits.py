"""Observed grid tolerances of the speed-blind rule with all calibration frozen."""
from .experiment import *
from scipy.sparse import csr_matrix

def weights(n,size,reps,seed):
    gen=rng(seed,429)
    return [csr_matrix((np.full(size*reps,1./size),gen.integers(0,n,size*reps,dtype=np.int32),
                     np.arange(0,size*(reps+1),size)),shape=(reps,n)) for _ in range(3)]

def score_path(s,bank,boot):
    def group(truth):
        return np.stack([m@x for m,x in zip(boot,truth)])
    if s.raw is not None:
        def score(sd,r):
            return group(bank.predict(s.noisy(sd,r)))
    else:
        intercept=group(bank.predict(s.base+s.fixed+np.zeros_like(s.signal)))
        effect=group(s.signal@bank.coef.T)
        noise=group((s.scaled+np.zeros_like(s.signal))@bank.coef.T)
        def score(sd,r):
            return intercept+(1-r)*effect+sd*noise
    return score

def run():
    full=[];bounds=[]
    reps=3000
    for i,d in enumerate(DESIGNS):
        bank=Bank.from_models(load_model(d),SIGMA[d])
        e,v=setup(d,Scenario(),HELD,6981)
        boot=weights(HELD,NREF,reps,7233+i)
        # One variable at a time. Include low noise for digital-only designs.
        sig=np.unique(np.r_[0,.001,.005,.01,.025,.05,.1,.2,.3,.4,.5,.75,1,1.5,2,3,5,8,12.5,
             np.linspace(.05,4,80) if d=='D4' else np.linspace(.01,.25,13)])*SIGMA[d]
        floors=np.unique(np.r_[np.linspace(0,1,51),.15])
        for h in HS:
            f=score_path(assemble(response(e,h),v),bank,boot)
            for name,xx in [('sigma',sig),('residual',floors)]:
                rows=[]
                for x in xx:
                    sd=x if name=='sigma' else SIGMA[d]
                    r=x if name=='residual' else RESIDUAL
                    results=accuracy(bank.classify(f(sd,r),NREF))
                    rows.append(dict(design=d,h_days=h,axis=name,N=NREF,resamples_per_class=reps,
                                     sigma=sd,residual=r,**results))
                full.extend(rows)
                for k in ['ac_accuracy','three_accuracy','worst_recall']:
                    for target in [.8,.9,.95]:
                        passed=np.array([row[k]>=target for row in rows])
                        good=xx[passed]
                        consecutive=xx[np.logical_and.accumulate(passed)]
                        bounds.append(dict(design=d,h_days=h,axis=name,N=NREF,metric=k,target=target,
                            last_passing=good[-1] if len(good) else -1,from_zero=consecutive[-1] if len(consecutive) else -1,
                            n_passed=len(good),n_tested=len(xx),hits_grid_cap=bool(passed[-1]),
                            reentries=int((~passed[:-1]&passed[1:]).sum())))
        print('Frozen limits',d,flush=True)
    write_csv('frozen_accuracy',full)
    write_csv('frozen_limits',bounds)
if __name__=='__main__':run()
