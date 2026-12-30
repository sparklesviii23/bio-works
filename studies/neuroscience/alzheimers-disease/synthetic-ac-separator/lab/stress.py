"""Falsification suite. None of these cohorts is used to train the main rule."""
from dataclasses import replace
from .experiment import *

# (scenario, new sigma / reference). Unlisted fields stay fixed.
BASIC=[
 (Scenario(name='two_speed',mixture=True),1.),
 (Scenario(name='four_hill',nonlinear=True),1.),
 *((Scenario(name=('up_' if sign>0 else 'down_')+str(int(1000*d)),drift=sign*d),1.)
   for d in [.005,.010,.020] for sign in [1,-1]),
 (Scenario(name='informative',informative=True,dropout=.13),1.),
 (Scenario(name='wide_windows',jitter=8),1.),
 (Scenario(name='missed',skip=.18,delay=.25,miss=.18,dropout=.2),1.),
 (Scenario(name='early_PK',serum='early'),1.),
 (Scenario(name='calendar',calendar=True),1.),
 (Scenario(name='joint',mixture=True,nonlinear=True,drift=.02,informative=True,dropout=.13),1.),
 (Scenario(name='joint_brutal',mixture=True,nonlinear=True,drift=-.02,informative=True,dropout=.2,
    jitter=8,skip=.15,delay=.25,miss=.12,sensor_lag=5.,coupling=.5),2.),
 (Scenario(name='half_residual',residual=.50),1.),
 (Scenario(name='high_residual',residual=.90),1.),
 (Scenario(name='unit_residual',residual=1.),1.),
 (Scenario(name='noise_x2'),2.),
 (Scenario(name='noise_x5'),5.),
 (Scenario(name='nonrestart',nonrestart=True,dropout=.13),1.)]
RAPID=[
 (Scenario(name='sensor3',sensor_lag=3.),1.),
 (Scenario(name='sensor14',sensor_lag=14.),1.),
 (Scenario(name='sensor45',sensor_lag=45.),1.),
 (Scenario(name='alias',hidden_delay=True),1.),
 (Scenario(name='input_only',coupling=0.),1.),
 (Scenario(name='half_coupling',coupling=.50),1.),
 (Scenario(name='joint_noise',mixture=True,nonlinear=True,informative=True,dropout=.13,drift=.020),2.),
 (Scenario(name='sensor_trend',marker_drift=.30),1.),
 (Scenario(name='noise_x10'),10.)]
ALL={s.name:(s,fac) for s,fac in BASIC+RAPID}
def run():
    out=[];extra=[];drop=[]
    write_json('attacks',{key:{**asdict(s),'noise_multiplier':factor} for key,(s,factor) in ALL.items()})
    for i,design in enumerate(DESIGNS):
        reference_models=load_model(design)
        sigma=SIGMA[design]
        bank=Bank.from_models(reference_models,sigma)
        tests=BASIC+(RAPID if design=='D4' else [])
        for j,(sc,mult) in enumerate(tests):
            e,view=setup(design,sc,HELD,1621)
            p=e.p;early=e.schedule.early
            if sc.informative or sc.nonrestart:
                drop.append(dict(design=design,scenario=sc.name,n=p.n,n_early=early.sum(),
                    skip_index_among_early=e.schedule.skipped[e.schedule.planned==0][:,early].mean(),
                    gain_early=p.response[early].mean(),gain_other=p.response[~early].mean(),
                    fraction_lost_at_end=np.mean(e.schedule.exit<=e.plan.end),observed=view[0].seen.mean()))
            for k,(h,m) in enumerate(zip(HS,reference_models,strict=True)):
                sample=assemble(response(e,h),view)
                fixed=Rule.fit(m,sigma)
                key=70000+500*i+10*j+k
                target=sigma*mult
                draws=1800 if design!='D4' else 3000
                a,b=paired_test(sample,fixed,bank,target,sc.residual,NREF,draws,key)
                # Theoretical ceiling with the new calibration learned: supplied
                # only as a diagnostic, never used to score the held-out trials.
                d=design_d(Theory.from_sample(sample),target,sc.residual)
                refit=reference(d)
                out.append(dict(design=design,scenario=sc.name,h_days=h,N=NREF,sigma=target,residual=sc.residual,
                    resamples_per_class=draws,**{'fixed_'+z:u for z,u in a.items() if 'power' not in z},
                    **{'blind_'+z:u for z,u in b.items()},refit_reference_ac=refit['ac_accuracy'],
                    refit_reference_three=refit['three_accuracy']))
                if design=='D4' and sc.name in ['two_speed','four_hill','joint','joint_brutal','input_only','alias',
                                                 'sensor14','noise_x5','high_residual','wide_windows','informative']:
                    y=sample.noisy(target,sc.residual)
                    scores=bank.predict(y)
                    for n,t in [(1,p.n),(64,1500),(1024,1200)]:
                        u=bank.classify(resample_scores(scores,n,t,key+5000+n),n)
                        extra.append(dict(scenario=sc.name,h_days=h,N=n,draws=t,**accuracy(u)))
                del sample
            print(design,sc.name,'blind three-way floor',round(min(r['blind_three_accuracy'] for r in out[-5:]),4),flush=True)
            del e,view
        write_csv('adversarial',out)
    write_csv('stress_scaling',extra);write_csv('selection',drop)
if __name__=='__main__':run()

