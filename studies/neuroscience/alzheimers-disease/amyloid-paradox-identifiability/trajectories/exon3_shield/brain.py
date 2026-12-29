"""[IN-SILICO SIMULATION] Translate H2:H1 observations into conditional mixtures."""
import numpy as np
import pandas as pd
from model import (DATA,OUT,save,fit,H,NULL,C,A,BOUND)

def regions():
    raw=pd.read_csv(DATA/'junctions.csv')
    m=raw.pivot(index='tissueSiteDetailId',columns='junction',values='median')
    tot=m.J14+m.J24+m.J34
    m['f0']=m.J14/tot
    m['f1']=m.J24/tot
    m['f2']=m.J34/tot
    m['f2_alt']=m.J23/(m.J14+m.J24+m.J23)
    m['conditional']=m.J34/(m.J24+m.J34)
    m['four']=m.J9_10/(m.J9_10+m.J9_11)
    m['four_alt']=m.J10_11/(m.J10_11+m.J9_11)
    return m

def anchors():
    m=regions()
    for name in ['Frontal_Cortex_BA9','Cortex','Hippocampus','Cerebellum']:
        v=m.loc['Brain_'+name]
        f=v[['f0','f1','f2']].to_numpy()
        yield name, np.r_[f*(1-v.four),f*v.four]
        if name=='Frontal_Cortex_BA9':
            yield 'BA9_other_junction',np.r_[f*(1-v.four_alt),f*v.four_alt]
    f=pd.read_csv(DATA/'reference.csv').iloc[0,1:7].to_numpy(float)
    yield 'temporal',f/f.sum()

def mixture(w,r,q=.2,scenario='exchange'):
    """Infer two conditional haplotype profiles. Preserve R margins exactly."""
    w=np.reshape(w,(2,3))
    r=np.asarray(r)[...,None,:]
    u=w/(1-q+q*r)
    v=u*r
    if scenario=='all_ratios':
        return tuple(w.sum(-1,keepdims=True)*z/z.sum(-1,keepdims=True) for z in [u,v])
    def condition(z):
        plus=w[...,1:].sum(-1)
        two=plus*z[...,2]/z[...,1:].sum(-1)
        return np.stack((np.broadcast_to(w[...,0],two.shape),plus-two,two),axis=-1)
    aa,bb=condition(u),condition(v)
    shift=bb[...,2]-aa[...,2]
    if scenario=='from_zero':
        bb=aa+np.stack((-shift,np.zeros_like(shift),shift),axis=-1)
    if scenario in ('4R_only','3R_only'):
        bb=aa.copy()
        col=int(scenario=='4R_only')
        bb[...,col,1]-=shift.sum(-1)
        bb[...,col,2]+=shift.sum(-1)
    if np.min(bb)<0:
        raise ValueError('Insufficient substrate')
    return aa,bb

def standardized(r):
    # Constant control activity and common background isolate composition.
    return (60-r['g'])*r['response'][:6]

def run(best,pars,drops):
    save('regions',regions().reset_index(),BOUND)
    hap=pd.read_csv(DATA/'alleles.csv')
    rng=np.random.default_rng(50129)
    y=(60-pars[:,[2]])*pars[:,3:9]
    models={h:standardized(fit(h)) for h in H+NULL[:2]+['sorting_only','power','shared','no_gate']}
    models['raw_drops']=C[:6]-A[:6]
    shifts=[];effects=[];intervals=[];ratios=[]
    for region,r0 in hap.groupby('region'):
        r=r0.H2_over_H1.to_numpy()
        sigma=r0.SD.to_numpy()/np.sqrt(r0.n.to_numpy())
        z=rng.normal(size=(len(pars),3))
        rx=np.maximum(.01,r+sigma*z)
        odds=rx[:,2]/rx[:,1]
        ratios.append(dict(area=region,ratio=r[2]/r[1],low=np.quantile(odds,.025),high=np.quantile(odds,.975)))
        for anchor,w in anchors():
            for case,q in [('exchange',.2),('exchange',0.),('exchange',.5),('all_ratios',.2),
                           ('from_zero',.2),('3R_only',.2),('4R_only',.2)]:
                aa,bb=mixture(w,r,q,case)
                dw=(bb-aa).flatten()
                meta=dict(area=region,anchor=anchor,case=case,q=q)
                shifts.append(dict(**meta,H1_2N=aa[:,2].sum(),H2_2N=bb[:,2].sum(),
                                   change_2N=dw[2]+dw[5],change_1N4R=dw[4],change_4R=dw[3:].sum()))
                for h,v in models.items():
                    effects.append(dict(**meta,model=h,one_copy_pp=dw@v/2,both_copies_pp=dw@v))
                if q==.2:
                    u,v=mixture(w,rx,q,case)
                    dd=(v-u).reshape(len(pars),6)
                    for h,X in [('raw_drops',drops),('H1_H2_H3',y)]:
                        eff=(dd*X).sum(1)/2.
                        intervals.append(dict(**meta,model=h,low=np.quantile(eff,.025),median=np.median(eff),
                                              high=np.quantile(eff,.975),fraction_negative=np.mean(eff<0)))
    save('haplotype_ratios',ratios,BOUND)
    save('compositions',shifts)
    f=save('brain_effects',effects)
    save('brain_intervals',intervals)
    # Differences in contrasts, not observations of clinical benefit.
    example=f.query("area=='BA46' and anchor=='Frontal_Cortex_BA9' and case=='exchange' and q==0.2")
    risk=pd.read_csv(DATA/'risk.csv')
    risk['log_OR']=np.log(risk.OR)
    risk['log_SE']=(np.log(risk.upper)-np.log(risk.lower))/3.92
    risk['anchored_loss_change_pp']=example.loc[example.model==H[0],'one_copy_pp'].item()
    risk['required_log_OR_per_pp']=risk.log_OR/risk.anchored_loss_change_pp
    risk['relative_to_AD']=risk.log_OR/risk.log_OR.iloc[0]
    save('risk_bridge',risk)
    # Exact feasibility envelope under a fixed switch at fixed 0N and 4R.
    gaps=np.array([(C-A)[1]-(C-A)[2],(C-A)[4]-(C-A)[5]])
    fractions=np.linspace(0,1,101)
    save('exchange_curve',dict(fraction_of_switched_in_4R=fractions,
         loss_reduction_per_1pct_total=.01*(gaps[0]+fractions*(gaps[1]-gaps[0])),
         lower=.01*np.quantile((drops[:,1]-drops[:,2])[:,None]*(1-fractions)+(drops[:,4]-drops[:,5])[:,None]*fractions,.025,axis=0),
         upper=.01*np.quantile((drops[:,1]-drops[:,2])[:,None]*(1-fractions)+(drops[:,4]-drops[:,5])[:,None]*fractions,.975,axis=0)))
