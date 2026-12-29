"""[IN-SILICO SIMULATION] Couple fast challenges to release, graph spread, recoverability and trial responses."""
import numpy as np
import pandas as pd
from scipy.stats import spearmanr
from dataclasses import replace
from observations import DATA,OUT,ROOT,write,BOUND
from memory import GRAPH,graph
from circuit import Gear,simulate,policy,ARMS,ensemble

RATE=-np.log(.928)/2
BASE=simulate()
GAP=.451/1.663
def exposure(z,ref=BASE,weight=.5):
    """Dimensionless ratios. The acute culture loss is never compounded daily."""
    div=lambda a,b:a/np.maximum(b,1e-10)
    r=div(z['drive'],ref['drive'])
    s=div(1-z['healthy'],1-ref['healthy'])
    j=div(1-z['retained'],1-ref['retained'])
    y=div(z['mean_excess']+.10,ref['mean_excess']+.10)
    return .55*r+.45*s,weight*j+(1-weight)*(.5*r+.5*y)

def spread(which,z,initial=.20,months=720,mode='actual',feedback=True,rep=.12,transport=.16,burden=.35,clock=RATE):
    labels,w=graph(which)
    idx=labels.index(dict(human='L_entorhinal',mouse='ENTl',fly='MB_CA_L')[which])
    if mode=='shuffle':
        o=np.random.default_rng(202).permutation(len(w));w=w[o][:,o]
    elif mode=='identity':w=np.eye(len(w))
    # Seed is an index, not a homology assignment. Diffusion conserves transported mass.
    tau=np.full(len(w),.05)
    tau[idx]=.6
    m0=tau.mean()
    survival=np.full(len(w),1-initial)
    release=z['tau_release'] if feedback else 1.
    _,fast=exposure(z)
    steps=[]
    for i in range(months+1):
        steps.append((i,1-survival.mean(),tau.mean(),tau[idx],int((tau>=.20).sum()),1-survival[idx]))
        lag=tau@w-tau
        # The load term saturates. Spread redistributes, replication creates new load.
        hazard=clock*((1-burden)*fast+burden*tau/m0)
        survival=survival*np.exp(-hazard/12)
        tau=tau+release*(rep*tau*(1-tau)+transport*lag)/12
    return np.array(steps)
def first_cross(t,threshold):
    h=np.flatnonzero(t[:,1]>=threshold)
    return t[h[0],0]/12 if len(h) else np.nan
def progression():
    clocks=[]
    for decline in [.06,.072]:
        for occupancy in [.001,.01,.05]:
            for half in [.25,1,6]:
                mu=-.65*np.log(1-decline)/(2*365.25*24*occupancy)
                recovery=np.log(2)/half
                clocks.append(dict(decline=decline,occupancy=occupancy,half_hours=half,
                   exit_probability=mu/(mu+recovery),episodes_per_loss=(mu+recovery)/mu))
    write('episode_clock',clocks)
    curves=[];windows=[]
    m=pd.read_csv(OUT/'memory.csv')
    for sp in GRAPH:
        r=m[(m.species==sp)&(m.lesion=='random')&(m.method=='core')].sort_values('loss')
        for mode,feedback in [('actual',True),('actual',False),('shuffle',True),('identity',True)]:
            for arm in ARMS:
                z=simulate(policy(Gear(),arm))
                traj=spread(sp,z,mode=mode,feedback=feedback)
                t1,t2=[first_cross(traj,u) for u in [.5,.75]]
                cross=np.flatnonzero(traj[:,4]>=len(GRAPH[sp])/2)
                fields=dict(species=sp,topology=mode,feedback=feedback,arm=arm)
                windows.append(dict(**fields,t50=t1,t75=t2,between=t2-t1,
                    half_nodes_tau20=cross[0]/12 if len(cross) else np.nan,loss10=traj[120,1],seed_loss10=traj[120,5]))
                if mode=='actual' and feedback:
                    for month,loss,tau,seed,n,local in traj[::6]:
                        curves.append(dict(**fields,month=month,loss=loss,tau=tau,seed_tau=seed,regions=n,seed_loss=local,
                             core_accuracy=np.interp(loss,r.loss,r.accuracy,left=np.nan,right=np.nan)))
    write('spread',curves);write('windows',windows)
    # Reuse the same 96 draw-specific biological assumptions in both counterfactuals.
    rng=np.random.default_rng(907)
    cases=[]
    for trial in range(96):
        pars=dict(rep=rng.uniform(.04,.25),transport=rng.uniform(.035,.35),clock=RATE*rng.uniform(.5,1.5),
                  burden=rng.uniform(.05,.70),initial=rng.uniform(.05,.42))
        p=replace(Gear(),tau_gain=rng.uniform(0,1.8),hyper=rng.uniform(.15,.55),feedback=rng.uniform(0,.5))
        z=simulate(policy(p,'block'))
        for b in (True,False):
            a=spread('human',z,months=480,feedback=b,**pars)
            cases.append(dict(draw=trial,feedback=b,**pars,release=z['tau_release'],t50=first_cross(a,.5),t75=first_cross(a,.75)))
    write('spread_sweep',cases)

def loadpath(z,ref=BASE,w=.5,acute=.55):
    f,l=exposure(z,ref,w)
    return acute*f+(1-acute)*l

def cap(single,remaining,response,cost=0.):
    return single+(1-single)*remaining*response-cost

def trial():
    obs=pd.read_csv(DATA/'clarity.csv')
    p=Gear()
    a=simulate(policy(p,'clear'))
    # Calibrate only the susceptible share to the final CDR-SB advantage.
    share=GAP/(1-loadpath(a))
    assert 0<share<=1
    rows=[]
    for name in ARMS+['bace','bace_stop53','anti_tau']:
        z=simulate(policy(p,'clear' if name.startswith('bace') else 'untreated' if name=='anti_tau' else name))
        fast,damage=exposure(z)
        for t in obs.itertuples():
            # A common normalized worsening function and an explicit reversible cost.
            slowing=share*(1-(.55*fast+.45*damage))
            slow_tau=(1-share)*.926*.08*(t.week/79) if name=='anti_tau' else 0
            cost=.55*(1-np.exp(-t.week/5)) if name=='bace' else 0
            placebo=t.placebo
            if name=='bace_stop53':
                cost=.55*(1-np.exp(-min(t.week,53)/5))*np.exp(-max(0,t.week-53)/8)
                placebo=min(1.169,t.placebo)
            gap=(slowing+slow_tau)*placebo-cost
            rows.append(dict(arm=name,week=t.week,calibrated_share=share,fast=fast,damage=damage,
                      gap=gap,slowing=gap/t.placebo,residual=gap-t.gap if name=='clear' else np.nan,
                      within=bool(t.lo<=gap<=t.hi) if name=='clear' else None))
    write('linked_trials',rows)
    # Placebo-matched result transported without any new fitting to other antibodies.
    cog=pd.read_csv(ROOT/'clinical/data/cognition.csv')
    other=cog[(cog.scale=='CDR-SB') & cog.drug.isin(['donanemab','aducanumab','gantenerumab'])].copy()
    other['transported']=other.placebo*GAP;other['residual']=other.transported-other.advantage
    other['covered']=other.transported.between(other.low,other.high)
    write('antibody_transfer',other)
    # Kinetic counterexample to a universal slope. Calibration of offset uses last-on only.
    wr=pd.read_csv(ROOT/'clinical/data/washout.csv')
    penalty=wr.iloc[2].placebo-wr.iloc[2].active
    rb=[]
    for half in [.5,1.5,4.,np.inf]:
        for m in [0.,1.,2.,3.5,6.]:
            rb.append(dict(half_months=half,off_months=m,residual_RBANS=-penalty*2**(-m/half),
                      observed_off_RBANS=wr.iloc[3].active-wr.iloc[3].placebo if m==3.5 else np.nan))
    write('withdrawal',rb)
    tau=[]
    for row in pd.read_csv(ROOT/'clinical/data/tau.csv').itertuples():
        for eta in [0.,.08,1.]:
            tau.append(dict(drug=row.drug,assay=row.assay,marker=row.upper_pct/100,causal_fraction=eta,
                         slowing=(1-share)*eta*row.upper_pct/100))
    write('tau_transfer',tau)
    return share

def sensitivity(cases):
    rng=np.random.default_rng(704)
    n=len(cases['untreated']['drive'])
    w=rng.uniform(.05,.95,n);ac=rng.uniform(.05,.95,n)
    # Recalibrate within draw. Implausible fits are counted, never clipped into success.
    ref=cases['untreated']
    gain=lambda name:1-loadpath(cases[name],ref,w,ac)
    s=GAP/gain('clear')
    feasible=(s>=0)&(s<=1)
    raw=s*gain('combo')
    # Unknown fraction of added benefit available from contacts still carrying information.
    reserve=rng.uniform(0,1,n);harm=rng.uniform(0,.08,n)
    eff=GAP+reserve*(raw-GAP)-harm
    d=pd.DataFrame(dict(draw=np.arange(n),weight=w,acute=ac,share=s,feasible=feasible,
        raw_combo=raw,reserve=reserve,cost=harm,net=eff))
    d.loc[~feasible,['raw_combo','net']]=np.nan
    write('combo_sweep',d)
    rows=[]
    for single in [GAP,.289,.36]:
        for rem in [0,.15,.3,.5,1]:
            for effic in [0,.25,.5,.75,1]:
                for cost in [0,.03,.08]:
                    rows.append(dict(single=single,residual_addressable=rem,efficacy=effic,cost=cost,
                        slowing=cap(single,rem,effic,cost),ceiling=cap(single,rem,1,cost),
                        product_for_36=(.36-single+cost)/(1-single)))
    write('conditional_ceiling',rows)
    p=ensemble()
    from dataclasses import asdict
    inputs={k:v for k,v in asdict(p).items() if np.ndim(v)}
    inputs.update(weight=w,acute=ac,reserve=reserve,cost=harm)
    write('combo_sensitivity',[dict(variable=k,rho=spearmanr(v[feasible],eff[feasible]).statistic) for k,v in inputs.items()])
    # Stress intervention. Partial discrimination, impaired useful transmission, collateral targeting.
    s0=rng.random(n);b=rng.uniform(0,.85,n);cost=rng.uniform(0,.28,n)
    stress=simulate(replace(p,shield=s0,brake=b,receptor=rng.uniform(.3,1,n),complement=rng.uniform(.3,1,n)))
    write('off_target',[dict(cost_limit=c,n=n,dual_success=((stress['healthy']*(1-cost*c/.28)>ref['healthy'])&
                 (stress['excess']<=ref['excess'])).mean()) for c in [0,.05,.15,.28,.50]])
    return d

def couple():
    twins=pd.read_csv(ROOT/'molecular/results/molecular_twins.csv')
    y=pd.read_csv(OUT/'memory.csv')
    r=y.query("species=='human' & lesion=='random' & method=='core'").sort_values('loss')
    ratio=pd.read_csv(ROOT/'adult/results/sea_resilience.csv').query("feature=='axis' & model=='pathology'").iloc[0]
    rows=[]
    for m in twins.itertuples():
        for level in ['neutral','low','high']:
            # RNA is not protein activity. This is a deliberately conditional one-to-one sensitivity.
            rho={'neutral':1,'low':ratio.low,'high':ratio.high}[level]
            p=Gear(iso=m.relative_drive,receptor=rho,complement=rho)
            ref=simulate(p)
            share=GAP/(1-loadpath(simulate(policy(Gear(),'clear'))))
            for arm in ['untreated','block','clear','select','gate','combo']:
                z=simulate(policy(p,arm));traj=spread('human',z,months=240)
                L=traj[120,1]
                rows.append(dict(hypothesis=m.scenario,RNA_bound=level,axis_multiplier=rho,arm=arm,drive=m.relative_drive,
                     ps=z['ps_peak'],healthy=z['healthy'],activity=z['excess'],tau_release=z['tau_release'],
                     tau10=traj[120,2],loss10=L,core10=np.interp(L,r.loss,r.accuracy,left=np.nan,right=np.nan),
                     gap79=share*1.663*(loadpath(ref)-loadpath(z))))
    write('end_to_end',rows)
    # MRI as an additional measurement equation. At fixed benefit, unidentified volume contributions can change sign.
    vol=pd.read_csv(ROOT/'clinical/results/volume_witnesses.csv')
    vs=vol[(vol.drug=='lecanemab') & (vol.visit=='week 79')].copy()
    vs['clinical_gap']=share*1.663*(1-loadpath(simulate(policy(Gear(),'clear'))))
    write('identical_endpoints',vs)
    wash=[]
    for bound in [.1,.3,.5,.9]:
        for residual in [0.,.25,.5,1.]:
            effective=1.59*(1-bound*(1-residual))/1.19
            z=simulate(Gear(amyloid=effective))
            wash.append(dict(bound=bound,residual=residual,PF_ratio=1.59/1.19,drive=effective,
                        ps=z['ps_peak'],healthy=z['healthy'],excess=z['excess']))
    write('binding_twins',wash)
    # A different clinical readout law requires recoverable information for incremental benefit.
    # This intentionally uses failed-item rescue, not overall accuracy, as the upper gate.
    memory=y.query("lesion=='random' & eligible>=20")
    projections=[]
    for sp in GRAPH:
        for initial in [.2,.45,.6,.70,.8]:
            z=simulate(policy(Gear(),'combo'))
            net=spread(sp,z,initial=initial,months=18)
            loss=net[-1,1]
            for method in ['core','silent','copies','tags','shuffled','damage']:
                sub=memory[(memory.method==method)&(memory.species==sp)].sort_values('loss')
                # Outside the tested domain provide no estimate.
                rescue=np.interp(loss,sub.loss,sub.fraction,left=np.nan,right=np.nan)
                direct_combo=share*(1-loadpath(z))
                projections.append(dict(graph=sp,start_loss=initial,loss18=loss,substrate=method,
                  rescue=rescue,model_only=direct_combo,conditional=GAP+(direct_combo-GAP)*rescue))
    write('memory_limited_combo',projections)
if __name__=='__main__':
    from circuit import evaluate
    cases=evaluate()
    progression();trial();sensitivity(cases);couple()
