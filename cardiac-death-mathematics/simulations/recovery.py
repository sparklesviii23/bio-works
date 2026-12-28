"""Research-only synthetic study. Run from repository root."""
import subprocess,tempfile,json,os
from pathlib import Path
from journal import audited,execute
import numpy as np
from scipy.special import logsumexp,softmax
from scipy.stats import norm
from scipy.optimize import brentq
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'results'
labels=['D','R','S','C','M']
def validate(exe):
    log=[]
    def run(f,n=300,dt=.01,solver='mid',s=.5,L=30):
        args=[str(x) for x in [n,dt,solver,f,s,L]]
        r=execute([exe,*args],text=True,capture_output=True)
        y=np.fromstring(r.stdout,sep=' ')
        log.append(dict(inputs=args,exit=r.returncode,output=y.tolist(),reason={0:'ok',3:'stability/domain',4:'range',5:'crossing missing'}.get(r.returncode,'other')))
        (OUT/'cable_runs.json').write_text(json.dumps(log,indent=2))
        if r.returncode: raise ArithmeticError(args)
        return y
    heat=np.array([run('heat',i) for i in (150,300,600)])
    assert np.max(abs(heat[:,1]))<1e-10 and min(heat[:-1,0]/heat[1:,0])>3.9
    a=[];b=[];c=[];errors={}
    for f in labels[:4]:
        coarse=run(f,150)
        base=run(f)
        fine=run(f,600)
        half=run(f,300,.005)
        alt=run(f,300,.01,'heun')
        ref=run(f,600,.005,'heun')
        long=run(f,400,.01,'mid',.5,40)
        a.append(base);b.append(ref);c.append(run(f,600,.005,'heun',.35))
        def gap(u,v):return float(np.max(np.abs(u-v)))
        errors[f]={'mesh_coarse':gap(coarse,base),'mesh_fine':gap(base,fine),'time':gap(base,half),
                   'integrator':gap(base,alt),'extended_boundary':gap(base,long),'train_test':gap(base,ref)}
        assert errors[f]['mesh_fine']<errors[f]['mesh_coarse'] and errors[f]['train_test']<1
    assert np.array_equal(a[0],run('equalS'))
    return np.array(a),np.array(b),np.array(c),errors
def feature(x,kind):
    if kind=='local':return x
    z=np.column_stack([x[:,0]+x[:,1],x[:,2]])
    return z[:,:1] if kind=='transit' else z
def simulate(a,b,kind='local',sd=4,bias=0,prior=1,missing=0):
    # Reuse seeded innovations in paired comparisons across scenarios.
    rng=np.random.default_rng(20261227)
    n=1000; k=8
    truth=np.repeat(np.arange(5),n)
    ids=np.broadcast_to(truth[:,None],(5*n,k)).copy()
    ids[-n:]=rng.integers(0,2,(n,k))
    z=rng.normal(size=(*ids.shape,3))
    keep=rng.uniform(size=z.shape)>=missing
    means=feature(a,kind)
    d=means.shape[-1]
    obs=feature(b,kind)[ids]+z[:,:,:d]*sd+bias
    loglike=-.5*np.sum(np.where(keep[:,:,:d,None],((obs[:,:,:,None]-means.T)/sd)**2,0),axis=2)
    mix=logsumexp(loglike[:,:,:2],axis=2)-np.log(2)
    scores=np.dstack([loglike,mix]).sum(1)
    post=softmax(scores+np.log([1,1,1,prior,1]),axis=1)
    pred=post.argmax(1); ok=pred==truth
    conf=post.max(1); sure=conf>=.95
    truep=post[np.arange(len(truth)),truth]
    above=((post>truep[:,None])*post).sum(1)
    bins=np.minimum(9,(10*conf).astype(int))
    cm=np.array([np.bincount(pred[truth==i],minlength=5) for i in range(5)])
    # Stratified Monte Carlo SE with fixed family allocations.
    se=np.sqrt(np.sum(ok.reshape(5,n).var(1,ddof=1)/n))/5
    return dict(matrix=cm.tolist(),accuracy=ok.mean(),mcse=se,log_loss=-np.log(truep).mean(),
        brier=((post-np.eye(5)[truth])**2).sum(1).mean(),mean_confidence=conf.mean(),
        calibration_error=sum(abs((ok[ bins==i].astype(float)-conf[bins==i]).sum()) for i in range(10))/len(ok),
        wrong_confident=(sure&~ok).mean(),decisive=sure.mean(),coverage95=(above<.95).mean(),
        coverage_by_class=(above<.95).reshape(5,n).mean(1).tolist(),score_vs_uniform=np.log(5)+np.log(truep).mean())
def analytic():
    # Two equal-sum states. Under a second contrast channel with separation delta,
    # n Gaussian repeats have exact minimax testing error Phi(-sqrt(n)*delta/(2*sigma)).
    r=np.random.default_rng(401)
    rows=[]
    for n in [1,4,16]:
        for delta in [0,.25,1]:
            z=r.normal(size=(20000,n)).mean(1)
            rows.append([n,delta,norm.cdf(-np.sqrt(n)*delta/2),float(np.mean(z>delta/2))])
    # Independent repeats in each Monte Carlo sample.
    return rows
def main():
    with tempfile.TemporaryDirectory() as t:
        exe=Path(t)/'cable'
        subprocess.run([os.environ.get('CXX','c++'),'-O3','-std=c++17',ROOT/'simulations/cable.cpp','-o',exe],check=True)
        a,b,c,errors=validate(exe)
    runs={key:simulate(a,c if key=='strength' else b,**kw) for key,kw in
      [('transit',dict(kind='transit')),('paired',dict(kind='paired')),('local',{}),('low_noise',dict(sd=2)),
       ('high_noise',dict(sd=10)),('prior',dict(prior=8)),('missing',dict(missing=.5)),('offset',dict(bias=6)),('strength',{})]}
    report=dict(origin='synthetic',units='ms',classes=labels,templates=a.tolist(),validation=b.tolist(),weak=c.tolist(),errors=errors,
                trials=runs,analytic=analytic(),profiles={})
    # Gaussian profile for sum=1 along [d,1-d] with or without contrast.
    for delta in (0,.25,1):
        ds=np.linspace(0,1,101)
        report['profiles'][str(delta)]=(-.5*16*(delta*(ds-.5))**2).tolist()
    (OUT/'simulation.json').write_text(json.dumps(report,indent=2,allow_nan=False))
    fig,ax=plt.subplots(1,3,figsize=(10.8,3.55),layout='constrained')
    for axis,key,title in zip(ax,['transit','local','strength'],['Total transit only','Two segments and duration','Weaker effects at validation']):
        mat=np.array(runs[key]['matrix'])/10
        axis.imshow(mat,vmin=0,vmax=100,cmap='Blues')
        for (i,j),v in np.ndenumerate(mat):
            axis.text(j,i,f'{v:.1f}' if v else '·',ha='center',va='center',color='white' if v>55 else '#183854',fontsize=9)
        axis.set(xticks=range(5),xticklabels=labels,yticks=range(5),yticklabels=labels,xlabel='Selected family',title=title)
    ax[0].set_ylabel('Generating family')
    fig.suptitle('Synthetic recovery by group (%)',fontweight='bold',color='#17354c')
    fig.savefig(ROOT/'figures/recovery.pdf')
    print(errors)
    for k,v in runs.items(): print(k,{s:round(v[s],4) for s in ['accuracy','mcse','coverage95','wrong_confident','log_loss']})
if __name__=='__main__':audited(main,'simulation.json')
