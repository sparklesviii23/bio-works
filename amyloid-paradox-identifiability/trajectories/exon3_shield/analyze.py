"""[INFERRED BOUND] Observational contrasts, error sensitivity and model checks."""
from itertools import product, combinations
import numpy as np
import pandas as pd
from scipy import stats
from scipy.optimize import brentq
from model import (D,DATA,OUT,FORMS,C,A,EC,EA,P,AXON,H,NULL,EXTRA,SIM,BOUND,save,
                   fit,trajectory,endpoint,response,factors,pulse,bound,KD)

SEED=2903262
N=2000
SCOPES={'joint':np.arange(8),'rescues':np.arange(6),'with_WT':np.arange(7),
        'with_KO':np.r_[0:6,7]}
def audit():
    p=pd.read_csv(DATA/'symbols.csv')
    tags=[]
    for (form,cond),g in p.groupby(['form','condition']):
        b=D.loc[form]
        v,e=(b.fold,b.se) if cond=='basal' else (b['mean_'+cond],b['sem_'+cond])
        tags.append(dict(form=form,condition=cond,count=len(g),mean=g.value.mean(),
                         sem=g.value.sem(),delta=g.value.mean()-v,se_delta=g.value.sem()-e))
    save('audit',tags,BOUND)
    values=[p.query('form==@f and condition==@u').value.to_numpy()
            for f in ('1N4R','2N4R') for u in ('control','amyloid')]
    masks=[[(x.sum()-v)/(len(x)-1) for v in x] for x in values]
    omit=np.array(list(product(*masks)))@np.array([1,-1,-1,1])
    save('omissions',dict(gap_pp=omit),BOUND)
    # Contrasts in control-minus-exposed activity. Caption N=4 used for small-sample sensitivity.
    E=np.eye(8)
    d3,d4=E[1]-E[2],E[4]-E[5]
    rows=[]
    for name,w in list(zip(FORMS,E))+[('gap_4R',d4),('gap_3R',d3),('interaction',d4-d3),
                                       ('1N4R_minus_0N4R',E[4]-E[3]),('WT_minus_KO',E[6]-E[7])]:
        v=np.r_[(w*EC)**2,(w*EA)**2]
        se=np.sqrt(v.sum())
        df=v.sum()**2 / (v@v/3)
        y=w@(C-A)
        margin=stats.t.ppf(.975,df)*se
        rows.append(dict(contrast=name,pp=y,se=se,df=df,low=y-margin,high=y+margin,
                         p_welch=2*stats.t.sf(abs(y)/se,df),control_pp=w@C,exposed_pp=w@A))
    save('contrasts',rows,BOUND)
    # Uniform between-arm correlation within each form, independence across forms.
    corr=[]
    for r in [-.5,0,.5]:
        for inflation in [1,2]:
            se=np.sqrt(inflation*(EC**2+EA**2-2*r*EA*EC))
            gap=d4@(C-A)
            rng=np.random.default_rng(SEED)
            errors=rng.normal(size=(200000,6))*se[:6]
            i,j=np.array(list(combinations(range(6),2))).T
            m=np.max(np.abs(errors[:,i]-errors[:,j])/np.hypot(se[i],se[j]),axis=1)
            z=gap/np.hypot(se[4],se[5])
            corr.append(dict(rho=r,variance_multiplier=inflation,z=z,nominal=2*stats.norm.sf(z),
                             any_of_15=np.mean(m>=z),gap_se=gap/z))
    save('selection',corr,BOUND)

def comparison():
    fits=[]; predictions=[]; holdouts=[]
    for key,idx in SCOPES.items():
        for h in H+NULL+EXTRA:
            r=fit(h,idx=idx)
            row={f:r[f] for f in ('model','n','params','rss','g','k','s')}
            row.update(scope=key,gap=r['loss'][4]-r['loss'][5],cost=r['rss']+2*r['params'])
            if key=='joint':
                for i,name in enumerate(FORMS):
                    predictions.append(dict(model=h,form=name,loss_pp=r['loss'][i],z=r['z'][i],
                                            latent_C=r['latent_C'][i],suppressed=r['response'][i]))
                for i,name in enumerate(FORMS):
                    # Some post-hoc models give no unique extrapolation for the unique sensitive form.
                    if i==4 and h in ['oneN4R','oneN4R_only','power']:
                        continue
                    v=fit(h,idx=np.delete(idx,i))
                    holdouts.append(dict(model=h,held_out=name,pred_pp=v['loss'][i],z=v['z'][i],
                                         error_pp=v['loss'][i]-(C-A)[i]))
            fits.append(row)
    cv=save('held_out',holdouts)
    f=pd.DataFrame(fits)
    f['cv_rmse']=np.nan
    for name,x in cv.groupby('model'):
        if len(x)==8:
            f.loc[(f.scope=='joint')&(f.model==name),'cv_rmse']=np.sqrt(np.mean(x.error_pp**2))
    save('fits',f)
    save('predictions',predictions)
    r=fit(H[0],idx=SCOPES['with_KO'])
    save('wt',dict(assuming=['WT_basal','0N3R','equal_0N_mix','0N4R'],
                   loss_pp=[r['loss'][6]]+[r['g']+(C[6]-r['g'])*(f*r['response'][0]+(1-f)*r['response'][3])
                                            for f in [1,.5,0]]))
    # Profile criterion conditional on treating SEM as known. Include r=1.
    prof=[]
    for case,h,kw in [('primary',H[0],{}),('sorting','gate_sorting',{}),('flat','no_gate',{}),
                      ('twice_variance',H[0],dict(scale=2.)),('rescues',H[0],dict(idx=np.arange(6))),
                      ('negative_corr',H[0],dict(rho=-.5)),('positive_corr',H[0],dict(rho=.5))]:
        opt=fit(h,**kw)
        for s in np.linspace(0,1,101):
            prof.append(dict(case=case,ratio=s,delta=fit(h,fixed=s,**kw)['rss']-opt['rss']))
    save('profiles',prof)
    return fit(H[0])

def stress(r):
    # Rerun with altered pulse duration, recovery or a later readout.
    clock=[]
    for h,t,end in product([1.,5.,15.],[30.,120.,240.],[60.,80.]):
        curve=response(h,t,end)
        row=fit(H[0],curve=curve)
        clock.append(dict(decay=h,recovery=t,readout=end,gain=row['k'],ratio=row['s'],rss=row['rss']))
    save('timing',clock)
    # Fit a shorter signal to achieve the same endpoint in 2N4R without changing its peak.
    k=r['k']*P[5]/P[4]
    target=endpoint(k*r['s'])
    minimum=trajectory(k,half=.0001,dt=.01)
    s_demo=.25
    short=brentq(lambda h:trajectory(k,half=h)-endpoint(k*s_demo),.001,5.)
    save('duration',[dict(reference_ratio=r['s'],reference_fraction=target,
                          briefest_fraction=minimum,demo_ratio=s_demo,demo_half=short)])
    rows=[];equiv=[]
    for s in (r['s'],s_demo):
        for h in H+['short']:
            if h=='short' and s!=s_demo:
                continue
            a,d,l,b=factors(h,s) if h!='short' else (1.,1.,1.,1.)
            half=short if h=='short' else 5.
            xs=trajectory(k*a*b*d,half=half,trace=True)
            for i in range(0,len(xs),5):
                t=i*.05
                rows.append(dict(model=h,s=s,minute=t,local_tau=l,phospho_per_tau=a*pulse(t,half),
                                 local_phospho=l*a*pulse(t,half),coupling=d,complex_ratio=b,
                                 suppression=xs[i],extra_pp=(C[5]-r['g'])*xs[i]))
            # Equalize one mediator at a time, keeping pS262 and the baseline fixed.
            def added(g):
                return (C[5]-r['g'])*float(trajectory(k*g,half))
            equiv.append(dict(model=h,s=s,base=added(a*d*b),equal_access=added(d*b),
                              equal_coupling=added(a*b),equal_location=added(a*d),equal_pulse=(C[5]-r['g'])*float(trajectory(k*d*b))))
    save('traces',rows);save('clamps',equiv)
    grids=[]
    for kd,t,f in product([1.4,KD,3.6,11.,37.6],[.01,.1,1.,10.],[.01,.1,1.,10.]):
        a,d,l,b=factors(H[2],r['s'],t,f,kd)
        grids.append(dict(kd=kd,tau=t,fyn=f,occupancy=bound(t,f,kd)/t,local_ratio=l,
                          free_gain=r['k']*t/bound(t,f,kd),effective=b,
                          proxy_ratio=bound(t*AXON[4]/AXON[5],f,kd)/bound(t,f,kd)))
    save('binding',grids)
    # Jacobian in log-access, log-coupling and log-local tau. H3 uses a nonlinear binding curve.
    l=.5; eps=1e-5
    el=(np.log(bound(.1*l*np.exp(eps)))-np.log(bound(.1*l*np.exp(-eps))))/(2*eps)
    J=np.array([[1.,1.,el],[1.,0.,0.],[0.,0.,1.],[0.,1.,0.]])
    ranks=[]
    for n in range(1,5):
        ranks.append(dict(through=['activity','pY_per_tau','residence','coupling'][n-1],
                          rank=np.linalg.matrix_rank(J[:n]),elasticity=el))
    save('ranks',ranks,BOUND)

def propagate():
    rng=np.random.default_rng(SEED)
    fits=[]; direct=[]
    for j in range(N):
        a,c=rng.normal(A,EA),rng.normal(C,EC)
        p=np.maximum(rng.normal(P,D.se.fillna(0.).to_numpy()),.01);p[-1]=0.
        r=fit(H[0],a=a,c=c,p=p)
        b=fit('H4_baseline',a=a,c=c)
        fits.append([r['s'],r['k'],r['g'],*r['response'][:6],b['rss']-r['rss']])
        direct.append((c-a)[:6])
    values=np.array(fits)
    cols=['ratio','gain','background']+FORMS[:6]+['delta_H4_rss']
    save('uncertainty',[dict(quantity=col,q025=np.quantile(x,.025),q50=np.median(x),
                             q975=np.quantile(x,.975),near_zero=np.mean(x<1e-5) if col=='ratio' else np.nan,
                             near_one=np.mean(x>1-1e-5) if col=='ratio' else np.nan)
                       for col,x in zip(cols,values.T)])
    return values,np.asarray(direct)

if __name__=='__main__':
    audit()
    best=comparison()
    stress(best)
    pars,drops=propagate()
    from brain import run
    run(best,pars,drops)
