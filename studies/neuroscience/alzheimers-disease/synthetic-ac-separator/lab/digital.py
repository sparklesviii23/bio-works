"""An instrument-free ceiling and a long digital-only follow-up experiment.

The event clock and cognitive values are observed. Latent parameters enter
simulation and a separate optimistic ceiling, never the fitted decision rule.
"""
from __future__ import annotations
from dataclasses import dataclass,replace
import numpy as np
from scipy.special import ndtr,ndtri,logsumexp
from scipy.linalg import solve_triangular
from .config import Scenario,Plan,HS,START,GAIN,DIGITAL,ROOT,LABEL,rng,plan,write_csv,write_json
from .biology import people,exposure,response,PK
from .observations import panel,obs
from .metrics import Bank,accuracy

DECAY=16.
PROP=.47
END=546
DAY=-28
RHO=np.sqrt(PROP)
K=len(HS)+1
NAMES=tuple(f'A{h:g}' for h in HS)+('C',)

def repeated(gap,short):
    seq=(gap,)+(14,)*short
    cycles=END//sum(seq)
    return Plan(f'cycles_{gap}_{short}','cross',seq*cycles,END)

def calendar(design,step=1):
    return np.arange(DAY,design.end+1,step,dtype=int)

def nuisance(t):
    return np.stack([np.ones_like(t),t/180,np.exp(-(t+28.)/21)],-1)

def covariance(t):
    return (1-PROP)*np.eye(len(t))+PROP*np.exp(-abs(t[:,None]-t[None,:])/DECAY)

def templates(e,t,half=HS):
    """Noiseless cognitive contributions in point-equivalents."""
    ans=[]
    for h in half:
        s=response(e,h)
        ans.append(obs(s.integralA,t))
    ans.append(obs(s.integralC,t))
    return np.stack(ans,-1)*((1-e.sc.residual)*e.p.response[:,None,None]*GAIN)

def population(e):
    # Compute a schedule-specific feature dictionary at fixed reference
    # clearance, volumes and response times. No latent personal estimates.
    p=people(e.p.n,0,Scenario())
    a,b,c,q,*_=PK['late']
    rate=np.ones(p.n)
    fixed=replace(p,cl=a*rate,v1=b*rate,v2=c*rate,q=q,kg=72.,
        response=rate,potency=75*rate,timefactor=rate)
    return exposure(fixed,e.plan,Scenario(),observed_schedule=e.schedule)

def search():
    # Pilot criterion. Favor the weakest A/C, A/B or C/B contrast using
    # the projected mean profile on a complete daily grid. A second,
    # independent evaluation below adds all timing and attendance errors.
    p=people(2048,138171,Scenario())
    days=calendar(repeated(56,0))
    L=np.linalg.cholesky(covariance(days))
    def whiten(x):return solve_triangular(L,x,lower=True,check_finite=False)
    Q,_=np.linalg.qr(whiten(nuisance(days)))
    rows=[]
    for gap in (28,35,42,49,56,63,70,77,84,90):
        for short in range(4):
            d=repeated(gap,short)
            e=exposure(p,d,Scenario())
            t=np.broadcast_to(days,(p.n,len(days)))
            x=whiten(templates(e,t).mean(0)/DIGITAL)
            x-=Q@(Q.T@x)
            z=np.linalg.norm(np.column_stack([x[:,:-1]-x[:,[-1]],x]),axis=0)
            rows.append(dict(gap=gap,short=short,repeats=END//(gap+short*14),minimum=z.min(),
                **dict(zip([f'AC_{h:g}' for h in HS]+[f'AB_{h:g}' for h in HS]+['CB'],z))))
            del e
    rows.sort(key=lambda r:-r['minimum'])
    write_csv('digital_search',rows)
    print('Digital screen',rows[0],flush=True)
    return rows[0]['gap'],rows[0]['short']

def whitened_gram(t,seen,a):
    """Exact innovation transform of OU plus white noise on any visit grid.

    t, seen and a are person-major. Apply the same transform to all columns
    and skip absent readings entirely. Repeated timestamps retain white error.
    """
    assert np.all(np.diff(t,axis=1)>=0)
    n,m,d=a.shape
    x=np.zeros((n,d))
    v=np.ones(n)
    out=np.empty_like(a)
    for j in range(m):
        if j:
            r=np.exp(-(t[:,j]-t[:,j-1])/DECAY)
            v=1-(1-v)*r*r
            x*=r[:,None]
        s=PROP*v+(1-PROP)
        u=(a[:,j]-RHO*x)*seen[:,j,None]
        out[:,j]=u/np.sqrt(s[:,None])
        factor=RHO*v/s*seen[:,j]
        x+=factor[:,None]*u
        v*=1-RHO*factor
    return out.transpose(0,2,1)@out

def schur(gram):
    """Remove a personal intercept, a straight-line slope and practice gain."""
    b=gram[:,:3,3:]
    return gram[:,3:,3:]-b.transpose(0,2,1)@np.linalg.pinv(gram[:,:3,:3],hermitian=True)@b

def oracle_distance(g,sd):
    j=np.arange(K-1)
    return (g[:,j,j]+g[:,[-1],-1]-2*g[:,j,-1])/sd[:,None]**2

@dataclass
class Block:
    mu:np.ndarray
    var:np.ndarray
    oracle:np.ndarray
    residual:np.ndarray
    visits:np.ndarray
    direct:np.ndarray|None

def generate(n,seed,design,step=1,sc=Scenario(),raw=False):
    p=people(n,seed,sc)
    e=exposure(p,design,sc)
    days=calendar(design,step)
    v=panel(e,days,'digital')
    perm=np.argsort(v.date,kind='stable')
    t=np.take_along_axis(v.date,perm,axis=1)
    seen=np.take_along_axis(v.seen,perm,axis=1)
    actual=templates(e,t)
    predicted=templates(population(e),t)
    a=[nuisance(t+.5),predicted,actual]
    # The optional last column is a raw generated digital chart. It is
    # used only to cross-check the conditional Gaussian implementation.
    if raw:
        y0=np.take_along_axis(v.base+DIGITAL*v.white,perm,axis=1)
        a.append(y0[...,None])
    gram=whitened_gram(t,seen,np.concatenate(a,2))
    q=schur(gram)
    sd=DIGITAL*p.variability
    var=q[:,:K,:K]*sd[:,None,None]**2
    mu=q[:,K:2*K,:K]
    direct=q[:,-1,:K] if raw else None
    ids=slice(3+K,3+2*K)
    oracle=oracle_distance(gram[:,ids,ids],sd)
    profile=oracle_distance(q[:,K:2*K,K:2*K],sd)
    return Block(mu,var,oracle,profile,seen.sum(1),direct)

def pools(blocks):
    return Block(*(np.concatenate([getattr(b,k) for b in blocks]) if getattr(blocks[0],k) is not None
                   else None for k in Block.__annotations__))

def training(arr):
    """Use projected means and the covariance of the observed digital errors."""
    u=arr.mu.mean(0)
    x=arr.mu-u
    covs=x.transpose(1,2,0)@x.transpose(1,0,2)/len(x)
    V=arr.var.mean(0)+(covs[:-1].mean(0)+covs[-1])/3
    scale=np.sqrt(np.diag(V))
    inv=np.linalg.pinv(V/np.outer(scale,scale),rcond=1e-9,hermitian=True)/np.outer(scale,scale)
    mu=np.concatenate([u,np.zeros((1,K))])
    coef=mu@inv
    return Bank(coef,-.5*(coef*mu).sum(1),np.array([0]*(K-1)+[2,1]))


LOCK=(56,0)
TRAIN_SEED=139000
CONFIRM_SEED=141000
GROUPS=100
PRIMARY=20000
SIZES=(128,1024,5000,10000,16000,20000)
DRAWS=512

def fit():
    blocks=[generate(1000,TRAIN_SEED+j,repeated(*LOCK)) for j in range(40)]
    return training(pools(blocks))

def conditional_bound(means,var,rule):
    """Gaussian comparison bounds in one realized cohort. Integrate over
    measurement noise with covariates, attendance and biological paths fixed.
    The input of each prediction is the mean projected digital feature.
    """
    s=rule.predict(means)
    advantage=s.diagonal()[:,None]-s
    w=rule.coef[:,None,:]-rule.coef[None,:,:]
    sd=np.sqrt(np.maximum(0,(w@var*w).sum(-1)))
    assert np.min(sd[~np.eye(len(s),dtype=bool)])>0
    lose=ndtr(-advantage/np.where(sd>0,sd,1))
    # Crossing a rival from the same mechanism cannot cause an error.
    # An A decision may also be rescued by another A speed.
    lose[rule.group[:,None]==rule.group[None,:]]=0.
    lb=np.maximum(0.,1-lose.sum(-1))
    acA=1.-lose[:-2,-2]
    acC=max(0.,1.-lose[-2,:-2].sum())
    return lb,acA,acC

def collapse(full,mode='max'):
    a=full[...,:-2]
    av=a.max(-1) if mode=='max' else logsumexp(a,axis=-1)-np.log(K-1)
    return np.stack([av,full[...,-1],full[...,-2]],-1)

def evaluate(arr,rule,size,seed,draws=DRAWS):
    n=size
    mu=np.concatenate([arr.mu[:n].mean(0),np.zeros((1,K))])
    cov=arr.var[:n].mean(0)/n
    lb,acA,acC=conditional_bound(mu,cov,rule)
    noise=rng(seed,14003).multivariate_normal(np.zeros(K),cov,size=draws,check_valid='raise')
    dist=n*rule.predict(mu[:,None,:]+noise[None,:,:])
    raw=collapse(rule.predict(mu+arr.direct[:n].mean(0)))
    # An observer given every latent covariate and the correct A speed has
    # a simple conditional Gaussian test on the full noisy digital vector.
    upper=ndtr(np.sqrt(arr.oracle[:n].sum(0))/2)
    projected=ndtr(np.sqrt(arr.residual[:n].sum(0))/2)
    return (dist,raw,lb,acA,acC,upper,projected,arr.visits[:n].mean())

def summarize(groups,n,key='reference'):
    result=[]
    samples=[]
    arrays=[np.stack(a) for a in zip(*[b[n] for b in groups])]
    dist,raw,lb,acA,acC,upper,projected,visits=arrays
    draws=dist.shape[2]
    for i,h in enumerate(HS):
        idx=[i,K,K-1]
        sim=dist[:,idx].transpose(1,0,2,3).reshape(3,-1,K+1)
        pp=accuracy(collapse(sim))
        mix=accuracy(collapse(sim,'equal_mass'))
        direct=accuracy(raw[:,idx].transpose(1,0,2))
        part=lb[:,idx]
        ac_lb=(acA[:,i]+acC)/2
        ok=np.all(part>.95,axis=1)
        result.append(dict(scenario=key,N=n,h_days=h,groups=len(groups),conditional_draws=draws,
              mean_visits=visits.mean(),**pp,max_rule_min_bound=part.min(),
              min_mean_bound=part.mean(0).min(),mean_AC_lower=ac_lb.mean(),
              mean_oracle=upper[:,i].mean(),mean_projected_oracle=projected[:,i].mean(),
              minimum_AC_bound=ac_lb.min(),groups_above_95=int(ok.sum()),
              raw_ac=direct['ac_accuracy'],raw_three=direct['three_accuracy'],
              equal_mass_ac=mix['ac_accuracy'],equal_mass_three=mix['three_accuracy']))
        if n==PRIMARY:
            for j in range(len(groups)):
                samples.append(dict(scenario=key,block=j+1,N=n,h_days=h,
                      A_lower=part[j,0],B_lower=part[j,1],C_lower=part[j,2],
                      AC_lower=ac_lb[j],oracle_AC=upper[j,i],projected_AC=projected[j,i],
                      mean_visits=visits[j]))
    return result,samples

def run_group(rule,key,sc,seed,n=PRIMARY,sizes=SIZES,step=1,d=None):
    if d is None:d=repeated(*LOCK)
    assert n%1000==0
    arr=pools([generate(1000,seed+i,d,step=step,sc=sc,raw=True) for i in range(n//1000)])
    return {m:evaluate(arr,rule,m,seed+155000+m) for m in sizes}

def forward():
    rule=fit()
    write_json('digital_rule',dict(coef=rule.coef,offset=rule.offset,group=rule.group,calendar=list(LOCK)))
    g=[]
    for i in range(GROUPS):
        g.append(run_group(rule,'reference',Scenario(),CONFIRM_SEED+20*i))
        if (i+1)%10==0:print('Daily cognitive confirmation',i+1,'of',GROUPS,flush=True)
    records=[];details=[]
    for n in SIZES:
        rows,b=summarize(g,n)
        records.extend(rows);details.extend(b)
        print('Digital',n,'min AC, mean three-way, class bound',*[round(float(min(x[k] for x in rows)),5)
              for k in ('ac_accuracy','three_accuracy','max_rule_min_bound')],flush=True)
    write_csv('digital_confirmation',records)
    write_csv('digital_conditional',details)
    return rule


def changes(x,gain=1.,noise=1.):
    return Block(x.mu*gain,x.var*noise**2,x.oracle*(gain/noise)**2,x.residual*(gain/noise)**2,
                 x.visits,x.direct*noise)

def direction_scores(dist,n,rule):
    """Match direction after profiling a positive common amplitude.
    A fixed cutoff protects the constant case. It is a classification
    threshold. The estimated variance and nonlinear populations are empirical.
    """
    coef=(dist[...,:K]-n*rule.offset[:K])/np.sqrt(-2*n*rule.offset[:K])
    return np.stack([coef[...,:-1].max(-1),np.full(coef.shape[:-1],3.),coef[...,-1]],-1)

def stress(rule=None):
    from .stress import ALL
    if rule is None:rule=fit()
    scenes=['reference','two_speed','four_hill','joint','early_PK','missed']
    rows=[]
    for key in scenes:
        sc=ALL.get(key,(Scenario(),))[0]
        modes={key:(1.,1.)}
        if key=='reference':
            modes.update(half_residual=(.50/.85,1.),high_residual=(.10/.85,1.),no_signal=(0.,1.),
                         double_error=(1.,2.),lower_error=(1.,.75),strong_gain=(1.35,1.))
        if key=='joint':modes.update(joint_half=(.50/.85,1.),joint_double=(1.,2.))
        test={a:[] for a in modes}
        for j in range(6):
            seed=144000+j*20
            arr=pools([generate(1000,seed+i,repeated(*LOCK),sc=sc,raw=True) for i in range(20)])
            for name,(gain,noise) in modes.items():
                sample=changes(arr,gain,noise)
                test[name].append({n:evaluate(sample,rule,n,seed+265000+n,2048) for n in (10000,20000)})
        for name,groups in test.items():
            for n in [10000,20000]:
                scores0=np.stack([g[n][0] for g in groups])
                base,_=summarize(groups,n,name)
                for i,x in enumerate(base):
                    s=scores0[:,[i,K,K-1]].transpose(1,0,2,3).reshape(3,-1,K+1)
                    d=direction_scores(s,n,rule)
                    checks=accuracy(d)
                    x.update({'direction_'+k:v for k,v in checks.items()})
                rows.extend(base)
        print('Digital challenge',key,flush=True)
    write_csv('digital_stress',rows)

def headroom():
    """Equal-prior A/C ceiling for a fixed empirical population.
    Each profile includes timing, all personal parameters and covariance.
    """
    rows=[]
    for d in [plan('gap90'),plan('reverse'),repeated(*LOCK)]:
        for step in (7,1):
            xs=pools([generate(1000,147000+i,d,step=step) for i in range(20)])
            for n in (128,256,1024,10000,16000,20000):
                for i,h in enumerate(HS):
                    a=xs.oracle[:,i]
                    z=xs.residual[:,i]
                    rows.append(dict(protocol=d.name,frequency_days=step,n_dates=len(calendar(d,step)),
                        profiles=len(a),observed=xs.visits.mean(),N=n,h_days=h,mean_oracle_d2=a.mean(),
                        mean_projected_d2=z.mean(),oracle_bound=ndtr(np.sqrt(n*a.mean())/2),
                        projected_bound=ndtr(np.sqrt(n*z.mean())/2),
                        oracle_need_95=int(np.ceil(4*ndtri(.95)**2/a.mean())),
                        projected_need_95=int(np.ceil(4*ndtri(.95)**2/z.mean()))))
            print('Digital ceiling',d.name,step,flush=True)
    write_csv('digital_ceiling',rows)

def run():
    assert search()==LOCK
    rule=forward()
    stress(rule)
    headroom()

if __name__=='__main__':run()
