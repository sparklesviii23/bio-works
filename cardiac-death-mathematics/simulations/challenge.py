"""Exploratory post-lock challenge. No human observations used."""
from pathlib import Path
from journal import audited,execute
import tempfile,subprocess,json,os
import numpy as np
from scipy.optimize import brentq
from scipy.integrate import solve_ivp
from scipy.stats import norm
root=Path(__file__).resolve().parents[1]
def independent():
    # Adaptive Dormand-Prince, Python nodal voltage/gate vector with reflected ghosts.
    n=150; dx=30/n; x=(np.arange(n)+.5)*dx
    def rhs(t,u):
        v,h=u.reshape(2,n)
        lap=np.diff(np.pad(v,1,mode='edge'),2)*.05/dx**2
        return np.r_[lap+h*v*v*(1-v)/.3-v/6,np.where(v<.13,(1-h)/120,-h/150)]
    def event(i):
        def at(t,u):return .5*(u[i-1]+u[i])-.5
        return at
    sol=solve_ivp(rhs,(0,420),np.r_[np.clip((3-x)/1.5,0,1),np.ones(n)],
          rtol=2e-6,atol=1e-8,events=[event(i) for i in (25,75,125)],max_step=.2)
    assert sol.success and all(len(ts)==2 for ts in sol.t_events)
    times=np.array(sol.t_events)
    return np.r_[np.diff(times[:,0]),np.diff(times[2])]
def main():
    report={'origin':'synthetic','status':'exploratory','runs':[]}
    with tempfile.TemporaryDirectory() as t:
        exe=Path(t)/'check'
        subprocess.run([os.environ.get('CXX','c++'),'-O3','-std=c++17',root/'simulations/cable.cpp','-o',exe],check=True)
        def run(f,s,n=300):
            args=[exe,str(n),'.005' if n==600 else '.01','heun' if n==600 else 'mid',f,str(s),'30']
            p=execute(args,capture_output=True,text=True)
            report['runs'].append([f,s,n,p.returncode])
            p.check_returncode()
            return np.fromstring(p.stdout,sep=' ')
        reference=run('D',.5,150); other=independent()
        report.update(adaptive=other.tolist(),fixed=reference.tolist(),max_deviation_ms=float(max(abs(other-reference))))
        assert report['max_deviation_ms']<.1
        target=run('S',.5)
        strength=brentq(lambda s:sum(run('D',s)[:2])-sum(target[:2]),.1,.6,xtol=1e-8)
        d=run('D',strength); report.update(fitted_D_strength=strength,training_gap_ms=float(sum(d[:2]-target[:2])))
        ds=run('D',strength,600); ss=run('S',.5,600)
        report.update(heldout_D=ds.tolist(),heldout_S=ss.tolist())
        for name,feat in [('total',lambda x:np.array([sum(x[:2])])),('local',lambda x:x[:2])]:
            # Approximated oracle error with fine-grid means. Test predictions use fixed coarse templates.
            gap=np.linalg.norm(feat(ss)-feat(ds))
            err=norm.cdf(-gap/8)
            rng=np.random.default_rng(20261227)
            actual=np.repeat([0,1],10000)
            y=np.stack([feat(ds),feat(ss)])[actual]+4*rng.normal(size=(len(actual),len(feat(ss))))
            pred=((y-feat(target))**2).sum(1)<((y-feat(d))**2).sum(1)
            report[name]=dict(distance_ms=gap,oracle_error=err,coarse_rule_error=float((pred!=actual).mean()))
        (root/'results/challenge.json').write_text(json.dumps(report,indent=2))
        print({k:v for k,v in report.items() if k!='runs'})
if __name__=='__main__':audited(main,'challenge.json')
