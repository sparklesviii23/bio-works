"""Exploratory adequacy under correlated errors and uncertain strength."""
import numpy as np
from pathlib import Path
import tempfile,subprocess,os,json
from scipy.special import logsumexp
from journal import audited,execute
R=Path(__file__).resolve().parents[1]
def main():
    report=json.loads((R/'results/simulation.json').read_text())
    strengths=[.25,.35,.45,.5]
    with tempfile.TemporaryDirectory() as t:
        exe=Path(t)/'solve'
        subprocess.run([os.environ.get('CXX','c++'),'-O3','-std=c++17',R/'simulations/cable.cpp','-o',exe],check=True)
        def run(f,s):
            p=execute([exe,'300','.01','mid',f,str(s),'30'],text=True,capture_output=True)
            p.check_returncode()
            return np.fromstring(p.stdout,sep=' ')
        bank=np.array([[run(f,s) for f in 'DRSC'] for s in strengths])
    assert np.allclose(bank[-1],report['templates'])
    inv=np.linalg.inv(8*(np.diag([2.,2.,2.])-np.eye(3,k=1)-np.eye(3,k=-1)))
    def trial(means,seed,b,omitted=False):
        rng=np.random.default_rng(seed)
        y=np.repeat(np.arange(5),400)
        ids=np.repeat(y[:,None],8,1)
        ids[-400:]=rng.integers(2,size=(400,8))
        if omitted:
            y=np.repeat(5,2000)
            ids=2*rng.integers(2,size=(len(y),8))
        obs=means[ids]+np.diff(rng.normal(size=(*ids.shape,4)),axis=2)*np.sqrt(8)
        ll=[]
        for v in b:
            e=obs[:,:,None,:]-v
            logs=-.5*np.einsum('...i,ij,...j->...',e,inv,e)
            ll.append(np.dstack((logs,np.logaddexp(logs[:,:,0],logs[:,:,1])-np.log(2))).sum(axis=1))
        score=logsumexp(ll,axis=0)-np.log(len(b))
        return y,score.argmax(1),-score.max(1)
    result={'origin':'synthetic','status':'exploratory','strengths':strengths,'bank':bank.tolist()}
    for name,b in [('fixed',bank[-1:]),('variable',bank)]:
        cutoff=max(np.quantile(trial(m,903+i,b)[2].reshape(5,-1),.95,axis=1).max() for i,m in enumerate(b))
        result[name]={'cutoff':cutoff}
        for i,k in enumerate(['validation','weak','omitted']):
            y,p,s=trial(np.array(report['weak' if i==1 else 'validation']),3145+i,b,i==2)
            result[name][k]=dict(n=len(y),rejected=int(sum(s>cutoff)),wrong_accepted=int(sum((s<=cutoff)&(p!=y))),
                correct_accepted=int(sum((s<=cutoff)&(p==y))))
    print(result['fixed'],result['variable'])
    (R/'results/adequacy.json').write_text(json.dumps(result,indent=2))
if __name__=='__main__':audited(main,'adequacy.json')
