"""Calibrate on one cohort. Score new synthetic participants after schedules lock."""
from __future__ import annotations
from dataclasses import replace
from .config import *
from .biology import people,exposure,response
from .observations import panels,assemble
from .metrics import (Theory,Rule,Bank,reference,need,thresholds,paired_test,
                      gaussian_mismatch,locked_normal,design_d,accuracy,resample_scores)
from .design import grid

def settings(design,config=None):
    if config is None:config=read_json('designs')
    x=config[design]
    return plan(x['waveform']),np.asarray(x['days'],int)
def setup(design,sc,n,seed,config=None):
    pl,days=settings(design,config)
    p=people(n,seed,sc)
    e=exposure(p,pl,sc)
    return e,panels(e,days,design.split('_')[0])
def calibrate(design,sc=Scenario(),n=TRAIN,seed=217,hs=HS,config=None):
    e,v=setup(design,sc,n,seed,config)
    return [Theory.from_sample(assemble(response(e,h),v)) for h in hs]

def save_model(design,models):
    out={}
    for h,m in zip(HS,models,strict=True):
        for k,x in vars(m).items():out[str(h)+'_'+k]=x
    write_arrays(OUT/('theory_'+design+'.npz'),**out)

def load_model(design):
    with np.load(OUT/('theory_'+design+'.npz'),allow_pickle=False) as t:
        all_m=[]
        for h in HS:
            item={k:t[str(h)+'_'+k] for k in Theory.__dataclass_fields__}
            item['nchan']=int(item['nchan'])
            all_m.append(Theory(**item))
    return all_m

def power_table():
    designs=read_json('designs')
    main=[];sensitivity=[];border=[];powers=[];valid=[];summ=[]
    for i,design in enumerate(DESIGNS):
        s0=SIGMA[design]
        models=calibrate(design)
        save_model(design,models)
        blind=Bank.from_models(models,s0)
        e,v=setup(design,Scenario(),HELD,709)
        j=e.schedule
        allowed=(j.planned>=0)&(j.planned<=e.plan.end)
        sk=j.skipped[allowed]
        delay=j.delivered[allowed]>j.planned[allowed,None]
        summ.append(dict(design=design,people=HELD,pulse_slots=int(len(sk)),skip_pct=100*sk.mean(),
            delayed_among_received_pct=100*(delay&~sk).sum()/(~sk).sum(),dropouts=int(np.sum(j.exit<=e.plan.end)),
            visit_observed_fraction=v[0].seen.mean(),min_offset=np.min(v[0].date-v[0].days),
            max_offset=np.max(v[0].date-v[0].days),measurements=len(v[0].days),modalities=len(v)))
        for j,(h,m) in enumerate(zip(HS,models,strict=True)):
            rule=Rule.fit(m,s0)
            d=rule.d
            x=assemble(response(e,h),v)
            name=dict(design=design,waveform=e.plan.name,h_days=h,visits=len(m.days))
            meta={**name,'unit':UNITS[design],'nominal_sigma':s0,'residual':RESIDUAL}
            for N in [1,16,32,64,128,NREF,512,1024,4096,10000]:
                p=reference(d,N)
                main.append({**meta,'N':N,'d_AC':d[0],'d_AB':d[1],'d_BC':d[2],**p})
                if N in [1,64,NREF,1024,10000]:
                    count={1:HELD,64:3000,NREF:5000,1024:1800,10000:500}[N]
                    a,b=paired_test(x,rule,blind,s0,RESIDUAL,N,count,100000*i+1000*j+N)
                    valid.append({**meta,'N':N,'resamples_per_class':count,**a,
                                  **{'blind_'+k:u for k,u in b.items()}})
            for goal in [.8,.9,.95]:
                minima={k:need(d,goal,k) for k in ['ac_accuracy','three_accuracy','worst_recall','ac_power','three_power']}
                powers.append({**meta,'target':goal,**{'N_'+k:z for k,z in minima.items()}})
                for N in [NREF,10000]:
                    limits={}
                    for metric in ('ac_accuracy','three_accuracy','worst_recall'):
                        a,b=thresholds(m,s0,N,metric,goal)
                        limits['sigma_'+metric]=a
                        limits['residual_'+metric]=b
                    border.append({**meta,'N':N,'target':goal,**limits})
            for factor in [.125,.25,.5,1.,2.,4.,8.,12.5]:
                for r in [0.,.15,.5,.75,.9,.97,.99,1.]:
                    sd=s0*factor
                    dt=design_d(m,sd,r)
                    p=reference(dt)
                    a,w=gaussian_mismatch(rule,m,sd,r)
                    b=locked_normal(a,w,NREF)
                    sensitivity.append({**name,'sigma':sd,'factor':factor,'residual':r,'N':NREF,
                        **p,**{'frozen_'+k:t for k,t in b.items()}})
            print('Holdout',design,h,'reference',np.round([reference(d)[k] for k in ('ac_accuracy','three_accuracy')],4),
                  'blind N256',round(valid[-3]['blind_three_accuracy'],4),flush=True)
        del e,v
    for name,q in [('reference',main),('holdout',valid),('requirements',powers),('tolerance',border),
                   ('noise_residual',sensitivity),('realized',summ)]:write_csv(name,q)

if __name__=='__main__':power_table()

