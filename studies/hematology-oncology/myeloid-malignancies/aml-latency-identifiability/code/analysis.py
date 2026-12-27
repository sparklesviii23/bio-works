"""Aggregate-only analysis. Run with python analysis.py, no network or private records needed."""
from pathlib import Path
import numpy as np
import pandas as pd
from scipy.special import gammainc, expit
from scipy.optimize import least_squares, brentq
from scipy.stats import binom,chi2

ROOT = Path(__file__).resolve().parent
D,R = ROOT/'data', ROOT/'results'
R.mkdir(exist_ok=True)
inc=pd.read_csv(D/'incidence.csv')
ages=pd.read_csv(D/'diagnosis_ages.csv')
T=np.repeat(ages.age.to_numpy(),ages.n.to_numpy())
paired=pd.read_csv(D/'ukctocs_paired.csv').set_index('feature')
times=pd.read_csv(D/'ukctocs_times.csv').set_index('measure')
msk=pd.read_csv(D/'msk_followup.csv')
lo=np.arange(20,85,5)
# Equal exposure across each bin. Midpoint quadrature stays inside the bin.
GRID=lo[:,None]+(np.arange(50)+.5)/10
MODELS=['single_wait','gamma','weibull','gamma_step65','gamma_double65',
        'gamma_soft65','gamma_broad65','gamma_gate65','smooth_loglinear','linear_gamma',
        'gamma_step55','gamma_step60','gamma_step70','gamma_step75',
        'linear_gamma_step65','linear_gamma_soft65','linear_gamma_double65','linear_gamma_gate65']


def save(name, rows):
    pd.DataFrame(rows).to_csv(R/(name+'.csv'), index=False, float_format='%.10g')


def observed(pop,sex):
    return inc[inc.population==pop].set_index('lo').loc[lo,sex].to_numpy()


def F(t,k,scale):
    return gammainc(k,np.maximum(t,0)/scale)


def rate(t,p,model):
    """AML diagnoses per 100,000 person-years, conditional on being at risk."""
    b,A,k,scale,extra=p
    if model=='smooth_loglinear':
        return b+A*np.exp(k*(t-70))
    if model.startswith('linear_gamma'):
        # Here b is the uniform-delay intensity through age 100.
        if model=='linear_gamma_gate65':
            modifier=(t>=65).astype(float)
        elif model=='linear_gamma_soft65':
            modifier=1+extra*expit((t-65)/2)
        else:
            modifier=1+extra*(t>=65)
        return b*t/100+A*F(t,k,scale)*modifier
    cdf = -np.expm1(-(t/scale)**k) if model=='weibull' else F(t,k,scale)
    if model=='gamma_gate65':
        gate=(t>=65).astype(float)
    elif model=='gamma_soft65':
        gate=1+extra*expit((t-65)/2)
    elif model=='gamma_broad65':
        gate=1+extra*expit((t-65)/10)
    else:
        age=int(model[-2:]) if model.startswith('gamma_step') else 65
        gate=1+extra*(t>=age)
    return b+A*cdf*gate


def fit(y,model,include=None):
    if include is None:
        include=np.ones(len(lo),dtype=bool)
    def expand(v):
        b,A=v[:2]
        if model=='smooth_loglinear': return np.array([b,A,v[2],0,0])
        if model=='single_wait': return np.array([b,A,1,v[2],0])
        return np.array([b,A,v[2],v[3],v[4] if len(v)>4 else float(model.endswith('double65'))])
    if model=='single_wait':
        starts=[[.1,50,80]]
        lower,upper=[0,.001,.1],[10,5000,10000]
    elif model=='smooth_loglinear':
        starts=[[1,10,.07]]
        lower,upper=[0,.001,0],[10,5000,.5]
    else:
        starts=[[1,40,12,7],[.6,200,7,18],[1,30,30,2.4]]
        if model=='weibull': starts=[[1,35,6,75],[.5,120,4,125]]
        lower,upper=[0,.001,1,.1],[10,5000,150,500]
        if model.startswith('linear_gamma'):
            starts=[[4,30,45,1.7],[3,40,15,5],[2,150,9,16]]
            upper[0]=50
        if model.startswith('gamma_step') or model in ['gamma_soft65','gamma_broad65',
                                                    'linear_gamma_soft65','linear_gamma_step65']:
            starts=[v+[.25] for v in starts]
            lower.append(0)
            upper.append(10)
    def residual(v):
        return np.log(rate(GRID,expand(v),model).mean(1)[include]/y[include])
    fits=[least_squares(residual,v,bounds=(lower,upper),x_scale='jac',max_nfev=3000) for v in starts]
    best=min(fits,key=lambda f:f.cost)
    if not best.success:
        raise RuntimeError(best.message)
    return expand(best.x),len(best.x)


def err(x,y):
    return np.sqrt(np.mean(np.log(x/y)**2))


def incidence_test():
    models,curves,flanks=[],[],[]
    fits={}
    for sex in ['both','female','male']:
        train=observed('SEER12',sex)
        test=observed('SEER17',sex)
        for pop in ['SEER07','SEER12','SEER17']+(['UK_Fabre'] if sex!='both' else []):
            z=observed(pop,sex)
            for age in [55,60,65,70,75]:
                j=list(lo).index(age)
                flanks.append(dict(population=pop,sex=sex,lo=age,rate=z[j],
                                   fold_from_previous=z[j]/z[j-1],
                                   vs_log_interpolation=z[j]/np.sqrt(z[j-1]*z[j+1])))
        for model in MODELS:
            p,n=fit(train,model)
            fits[sex,model]=p
            pred=rate(GRID,p,model).mean(1)
            uk=err(pred,observed('UK_Fabre',sex)) if sex!='both' else np.nan
            models.append(dict(sex=sex,model=model,npar=n,b=p[0],A=p[1],shape_or_slope=p[2],
                               scale=p[3],extra=p[4],train_log_rmse=err(pred,train),
                               earlier_log_rmse=err(pred,observed('SEER07',sex)),
                               test_log_rmse=err(pred,test),uk_log_rmse=uk,
                               test_60plus_log_rmse=err(pred[lo>=60],test[lo>=60])))
            for a,x,y,z in zip(lo,train,test,pred):
                curves.append(dict(sex=sex,model=model,lo=a,train=x,test=y,pred=z))
    save('models',models)
    save('predictions',curves)
    save('local_changes',flanks)
    return fits


def concavity_check():
    """Even adversarial within-bin exposure weights and 0.1 rounding.

    For a nonnegative concave h with h(0)>=0, h(t)/t is nonincreasing.
    All older/younger pairs satisfy the bound so positive averages do too.
    """
    rows=[]
    for pop in ['SEER07','SEER12','SEER17']:
        for sex in ['both','female','male']:
            rates=observed(pop,sex)
            for start in [20,30,40]:
                young=rates[lo==start].item()
                old=rates[lo==60].item()
                low=(old-.05)/(young+.05)
                bound=65/start
                rows.append(dict(population=pop,sex=sex,start=start,rate_young=young,
                                 rate_60_64=old,ratio=old/young,rounding_lower=low,
                                 concave_upper=bound,exceeds=low>bound))
    save('concavity',rows)


def poisson_binomial(prob):
    pmf=np.array([1.])
    for x in prob:
        pmf=np.convolve(pmf,[1-x,x])
    return pmf


def prediction(prob):
    pmf=poisson_binomial(prob)
    l,u=np.searchsorted(np.cumsum(pmf),[.025,.975])
    return dict(expected=prob.sum(),pred_lo=l,pred_hi=u)


def mixture(t,p):
    b,A,k,s,_=p
    return (b*np.clip(t/100,0,1)+A*F(t,k,s))/(b+A)


def timing_prob(t,p,q,cutoff):
    """Conditional on age at diagnosis, probability of an origin by cutoff."""
    return 1-(mixture(t-cutoff,p)/mixture(t,p))**q


def clocks(p):
    # Identical age-incidence under F^q waiting and F^(1-q) age-specific acceptance.
    b,A,k,s,_=p
    qset=[.25,.5,.75,1.]
    qs=[]
    for feature in ['any','branch']:
        count=paired.loc[feature+'_by_20','case']
        q=brentq(lambda q:timing_prob(T,p,q,20).sum()-count,.001,1.)
        qs.append((feature+'_anchored',q))
    table=[]
    for label,q in [('fixed',i) for i in qset]+qs:
        for a in [2,5,10,15,20,25,30,40,50]:
            if a==50:
                cut=T-50
                ac,bc=times.loc[['lag','branch_lag'],'ge50']
                event='lag_ge50'
            else:
                cut=a
                ac,bc=[paired.loc[f'{u}_by_{a}','case'] for u in ['any','branch']]
                event=f'by_{a}'
            prob=timing_prob(T,p,q,cut)
            table.append(dict(calibration=label,q=q,measure=event,any_cases=ac,branch_cases=bc,
                              **prediction(prob)))
    save('clock_predictions',table)
    # Independent of the gamma fit. Interpolate reported rates to rounded UKCTOCS ages.
    raw=[]
    for pop in ['SEER07','SEER12','SEER17','UK_Fabre']:
        for sex in (['female','both','male'] if pop!='UK_Fabre' else ['female','male']):
            for interp in ['log','linear']:
                rates=observed(pop,sex)
                def h(t):
                    if interp=='linear':
                        return np.interp(t,lo+2.5,rates)
                    return np.exp(np.interp(t,lo+2.5,np.log(rates)))
                for a in [5,10,20,30,50]:
                    start=T-a if a!=50 else np.full_like(T,50)
                    prob=1-h(start)/h(T)
                    raw.append(dict(population=pop,sex=sex,interp=interp,
                                    measure='lag_ge50' if a==50 else f'by_{a}',**prediction(prob)))
    save('empirical_identity',raw)
    # Conditional simulation. Invert the continuous mixture CDF on a fine mesh.
    rng=np.random.default_rng(20261227)
    grid=np.linspace(0,100,100001)
    checks=[]
    for q in qset:
        t=T[:,None]
        ft=mixture(t,p)
        z=rng.random((len(T),25000))
        lag=np.interp(ft*z**(1/q),mixture(grid,p),grid)
        pred=timing_prob(T,p,q,20)
        sample=((t-lag)<=20).sum(0)
        obs=(b+A)*mixture(GRID,p)**q*mixture(GRID,p)**(1-q)
        checks.append(dict(q=q,analytic=pred.sum(),mc=sample.mean(),mc_sd=sample.std(),
                           max_rate_diff=np.abs(obs-rate(GRID,p,'linear_gamma')).max()))
    save('simulation_check',checks)


def conditional_rr(groups,k):
    """Common rate ratio given total events in each age stratum and person-time."""
    def distribution(logrr):
        p=np.array([expit(logrr+np.log(ex/un)) for ev,ex,un in groups for _ in range(ev)])
        return p,poisson_binomial(p)
    n=sum(ev for ev,_,_ in groups)
    def root(fn):
        return np.exp(brentq(lambda z:fn(*distribution(z)),-35,35))
    estimate=root(lambda p,m:p.sum()-k) if 0<k<n else (0 if k==0 else np.inf)
    lower=root(lambda p,m:m[k:].sum()-.025) if k else 0
    upper=root(lambda p,m:m[:k+1].sum()-.025) if k<n else np.inf
    return dict(n_events=n,exposed_events=k,rr=estimate,low=lower,high=upper)


def followup():
    contrasts=[]
    for strict in [False,True]:
        prefix='strict_' if strict else ''
        for minimum in [0,20,40,60]:
            for cutoff in [1,2]:
                d=msk[msk.lo>=minimum]
                groups=[]
                k=0
                for _,part in d.groupby('lo'):
                    events=part[prefix+'aml']
                    years=part[prefix+'years']
                    flag=part.standard_capped>=cutoff
                    if events.sum() and years[flag].sum()>0 and years[~flag].sum()>0:
                        groups.append((events.sum(),years[flag].sum(),years[~flag].sum()))
                        k+=events[flag].sum()
                contrasts.append(dict(strict=strict,minimum=minimum,threshold=cutoff,
                                      **conditional_rr(groups,k)))
    save('msk_contrasts',contrasts)
    table=[]
    for (group,k),g in msk.groupby([pd.cut(msk.lo,[-1,19,39,64,99],
                                              labels=['0-19','20-39','40-64','65+']),
                                     'standard_capped'],observed=True):
        n=g.aml.sum()
        denom=g.years.sum()/100000
        table.append(dict(age=group,standard_capped=k,n=g.n.sum(),events=n,years=g.years.sum(),
                          incidence=n/denom,low=chi2.ppf(.025,2*n)/(2*denom) if n else 0,
                          high=chi2.ppf(.975,2*(n+1))/(2*denom)))
    save('msk_rates',table)
    # A model transfer check. Condition on event totals so overall cohort risk cancels.
    transport=[]
    for minage in [20,40,50]:
        d=msk[(msk.lo>=minage)&(msk.lo<85)].groupby('lo').sum()
        for source in ['SEER17','linear_gamma','linear_gamma_gate65','linear_gamma_double65']:
            if source=='SEER17':
                rates=observed('SEER17','both')
            else:
                rates=rate(GRID,fit(observed('SEER12','both'),source)[0],source).mean(1)
            for strict in [False,True]:
                prefix='strict_' if strict else ''
                ex=d[prefix+'years']*rates[lo>=minage]
                frac=ex[d.index>=65].sum()/ex.sum()
                events=d[prefix+'aml']
                n=int(events.sum())
                l,h=binom.interval(.95,n,frac)
                transport.append(dict(source=source,minimum=minage,strict=strict,n=n,
                                      observed_old=events[d.index>=65].sum(),expected_old=n*frac,
                                      lower=l,upper=h))
    save('msk_transfer',transport)


def prevalence_checks():
    # Decade averages of adjacent five-year SEER rates, exposure weights unavailable.
    d=pd.read_csv(D/'ch_prevalence.csv').set_index('lo').loc[30:70]
    d['msk20']=d.msk20_positive/d.msk20_n
    for a in d.index:
        g=msk[(msk.lo>=a)&(msk.lo<a+10)]
        d.loc[a,'msk23']=g.n[g.standard_capped>=1].sum()/g.n.sum()
        d.loc[a,'msk23_multiple']=g.n[g.standard_capped>=2].sum()/g.n.sum()
        for pop in ['SEER07','SEER12','SEER17']:
            d.loc[a,pop]=observed(pop,'both')[(lo>=a)&(lo<a+10)].mean()
    save('age_gradients',d.reset_index())
    out=[]
    for study in ['aou_approx','msk20','msk23','msk23_multiple']:
        for pop in ['SEER07','SEER12','SEER17']:
            ch=d.loc[70,study]/d.loc[50,study]
            ratio=d.loc[70,pop]/d.loc[50,pop]
            out.append(dict(study=study,population=pop,ch_ratio=ch,aml_ratio=ratio,
                            implied_residual=ratio/ch,
                            predicted_70s_if_proportional=d.loc[50,pop]*ch,observed_70s=d.loc[70,pop]))
    save('proportionality',out)
    brogan=pd.read_csv(D/'brogan.csv').set_index('chip')
    risk=brogan.aml/brogan.n
    save('brogan_comparison',[dict(with_chip=risk[1],without_chip=risk[0],crude_rr=risk[1]/risk[0])])


if __name__=='__main__':
    fits=incidence_test()
    concavity_check()
    clocks(fits['female','linear_gamma'])
    followup()
    prevalence_checks()
    print('Wrote aggregate results to',R)

