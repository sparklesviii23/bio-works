"""Layers 1 and 2. Run offline from frozen source extracts."""
from pathlib import Path
import math
import numpy as np
import pandas as pd
from scipy import stats
from scipy.spatial.distance import cdist

ROOT=Path(__file__).resolve().parent
DATA=ROOT/'data'
OUT=ROOT/'results'
SIM='[IN-SILICO SIMULATION]'
BOUND='[INFERRED PHYSICAL BOUND]'
BIO='[OBSERVED BIOCHEMISTRY/STRUCTURE]'
LN2=math.log(2)
SEED=18029

def source(name):
    return pd.read_csv(DATA/(name+'.csv'))

def output(name,rows,tag=SIM):
    OUT.mkdir(exist_ok=True)
    t=pd.DataFrame(rows)
    t['evidence']=tag
    t.to_csv(OUT/(name+'.csv'),index=False,float_format='%.10g')
    return t

def side_charges(seq,ph=7.4):
    # Isolated-side-chain estimates, omit termini. Charged side chains only.
    positive={'K':10.5,'R':12.5,'H':6.0}
    negative={'D':3.9,'E':4.1,'C':8.3,'Y':10.1}
    q={a:1/(1+10**(ph-p)) for a,p in positive.items()}
    q.update({a:-1/(1+10**(p-ph)) for a,p in negative.items()})
    return np.array([q.get(a,0.) for a in seq])

def molecular_geometry():
    forms=source('tau').set_index('form').sequence.to_dict()
    ref=forms['2N4R']
    assert ref[:44]+ref[102:]==forms['0N4R'] and ref[:73]+ref[102:]==forms['1N4R']
    panels={f:s[:len(s)-441+150] for f,s in forms.items()}
    panels.update(exon2=ref[44:73],exon3=ref[73:102])
    charges=[]; windows=[]
    for name,s in panels.items():
        for ph in [6.8,7.4,8.0]:
            q=side_charges(s,ph)
            charges.append(dict(fragment=name,pH=ph,length=len(s),DE=s.count('D')+s.count('E'),
                           KR=s.count('K')+s.count('R'),net_e=q.sum(),density_e=q.mean()))
        q=side_charges(s)
        for i,v in enumerate(np.convolve(q,np.ones(11),'valid')):
            windows.append(dict(fragment=name,first_local=i+1,last_local=i+11,net_e=v))
    output('charges',charges,BOUND);output('charge_windows',windows,BOUND)
    # Conditional electrostatic term for the extra insert in a screened planar potential.
    membrane=[]
    for insert in ['exon2','exon3']:
        q=side_charges(panels[insert]).sum()
        for ionic in [.05,.15,.3]:
            debye=.304/math.sqrt(ionic)
            for phi in [-25,0,25]:
                for d in [.5,1,2,4,8]:
                    dg=q*phi/26.72*math.exp(-d/debye)
                    membrane.append(dict(insert=insert,ionic_M=ionic,lambda_nm=debye,surface_mV=phi,
                                    distance_nm=d,energy_kBT=dg,partition_multiplier=math.exp(-dg)))
    output('membrane',membrane)
    # Alternative ideal-chain scenarios, one end indexed at Y29.
    chains=[]
    for n,seq in forms.items():
        for target in [179,216,247]:
            contour=(target-(441-len(seq))-29)*.38
            for kuhn in [.7,1.2,2.0]:
                rms=math.sqrt(contour*kuhn)
                for radius in [1.,2.,4.]:
                    p=stats.maxwell.cdf(radius,scale=rms/math.sqrt(3))
                    chains.append(dict(form=n,tau441_target=target,contour_nm=contour,kuhn_nm=kuhn,
                                       rms_nm=rms,radius_nm=radius,contact=p))
    output('ideal_chain',chains)
    pdb=pd.read_csv(DATA/'atoms.csv.gz')
    names={'THR':'T','PRO':'P','SER':'S','LEU':'L','ARG':'R'}
    contacts=[]
    for code,atoms in pdb.groupby('pdb'):
        for chain,sub in atoms[atoms.protein=='Fyn'].groupby('chain'):
            for r,tau in atoms[atoms.protein=='tau'].groupby('residue'):
                assert ref[int(r)-1]==names[tau.name.iloc[0]]
                for s in forms.values():
                    assert s[int(r)-1-(441-len(s))]==ref[int(r)-1]
                dist=cdist(tau[['x','y','z']],sub[['x','y','z']])
                near=sub.iloc[np.argmin(dist.min(0))]
                contacts.append(dict(pdb=code,chain=chain,tau441=r,letter=ref[int(r)-1],
                            min_A=dist.min(),nearest_fyn=near['name']+str(near.residue),
                            n_pairs_35=(dist<=3.5).sum(),n_pairs_40=(dist<=4.).sum(),
                            n_pairs_45=(dist<=4.5).sum()))
    output('structure',contacts,BOUND)
    bind=[]
    for a in source('affinity').itertuples():
        for free in [.1,1.,10.,100.]:
            for relkd in [.25,.5,1.,2.,4.]:
                # One site at a time. Site labels avoid an unsupported joint avidity model.
                z=free/(a.Kd_uM+free)
                v=free/(a.Kd_uM*relkd+free)
                bind.append(dict(site=a.construct,free_uM=free,relative_Kd=relkd,
                                 first_occupancy=z,second_occupancy=v,ratio=v/z))
    output('binding',bind)

def transfer():
    human=source('cultures').set_index('form')
    fly=source('fly').set_index('form')
    z=fly.join(human.drop(columns='evidence'))
    z['drop']=z.mean_control-z.mean_amyloid
    for i,base in [('learning3','driver3'),('learning6','driver6'),('memory','memory_driver')]:
        z['gap_'+i]=z[base]-z[i]
        z['per_protein_'+i]=z['gap_'+i]/z.protein
    output('cross_species',z.reset_index()[['form','drop','fold','axon_ratio','protein']+
            [k for k in z.columns if k.startswith(('gap_','per_protein_'))]],BOUND)
    rng=np.random.default_rng(SEED)
    transfer_rows=[]
    for repeats in ('3R','4R'):
        a,b=[z.loc[f'{i}N'+repeats] for i in [1,2]]
        for k in ('learning3','learning6','memory'):
            x,y=a['gap_'+k],b['gap_'+k]
            # Learning conditions share one driver reference. Memory controls differ.
            var=a[k+'_sem']**2+b[k+'_sem']**2
            if k=='memory':
                var+=a.memory_driver_sem**2+b.memory_driver_sem**2
            width=1.96*math.sqrt(var)
            for exponent in [0,.5,1]:
                transfer_rows.append(dict(repeats=repeats,task=k,protein_exponent=exponent,
                    gap_difference=x/a.protein**exponent-y/b.protein**exponent,
                    low=x-y-width if exponent==0 else np.nan,
                    high=x-y+width if exponent==0 else np.nan,
                    zero_at_exponent=math.log(x/y)/math.log(a.protein/b.protein) if x*y>0 else np.nan))
    output('fly_abundance_stress',transfer_rows)
    # No pairing across unlinked amyloid and control cultures. Sweep every omission.
    v=source('symbols')
    v=v[v.panel.isin(['5B','5C'])]
    checks=[]
    for omitted in [None]+list(v[(v.form=='2N4R')&(v.condition=='control')].path):
        draws={}
        for form in ['1N4R','2N4R']:
            for c in ['control','amyloid']:
                w=v[(v.form==form)&(v.condition==c)&(v.path!=omitted)].value.to_numpy()
                assert len(w)==4 or (len(w)==5 and omitted is None)
                draws[form,c]=rng.choice(w,(20000,len(w))).mean(1)
        g=draws['1N4R','control']-draws['2N4R','control']
        post=draws['2N4R','amyloid']-draws['1N4R','amyloid']
        for beta in [-1.,-.5,0.,.5,1.]:
            vals=beta*g+post
            checks.append(dict(omitted_path=omitted or 'none',exposed_slope=beta,draws=len(vals),
                 median_pp=np.median(vals),low_pp=np.quantile(vals,.025),high_pp=np.quantile(vals,.975),
                 share_positive=(vals>0).mean()))
    output('human_baseline',checks)
    intervals=[]
    a,b=human.loc['1N4R'],human.loc['2N4R']
    for beta in np.arange(-1,1.01,.1):
        gap=b.mean_amyloid-a.mean_amyloid+beta*(a.mean_control-b.mean_control)
        var=np.array([a.sem_amyloid,b.sem_amyloid,beta*a.sem_control,beta*b.sem_control])**2
        df=3*var.sum()**2/np.sum(var**2)
        width=stats.t.ppf(.975,df)*np.sqrt(var.sum())
        intervals.append(dict(exposed_slope=round(beta,2),gap_pp=gap,df=df,low=gap-width,high=gap+width))
    output('culture_welch',intervals,BOUND)
    # Three structurally different ways to change the same cumulative response.
    rho=z.loc['1N4R','axon_ratio']/z.loc['2N4R','axon_ratio']
    rows=[]
    for scenario,p,k,c in [('inert',1,1,1),('local_availability',rho,1,1),
                            ('kinase',1,rho,1),('downstream',1,1,rho),('reversed',1/rho,1,1)]:
        rel=p*k*c
        rows.append(dict(scenario=scenario,spine_tau=p,site_occupancy_per_tau=k,coupling=c,
                         site_signal=p*k,relative_drive=rel,PS_peak=ps_peak(ca=2*rel)))
    output('molecular_twins',rows)
    allele=source('alleles')
    allelic=[]
    for region,t in allele.groupby('region'):
        a,b=[t[t.form==k].iloc[0] for k in ['2N','1N']]
        for corr in [-.8,0,.8]:
            x,y=a.SD/a.H2_over_H1,b.SD/b.H2_over_H1
            r=a.H2_over_H1/b.H2_over_H1
            width=stats.t.ppf(.975,a.n-1)*math.sqrt((x*x+y*y-2*corr*x*y)/a.n)
            allelic.append(dict(region=region,corr=corr,ratio=r,low=r*math.exp(-width),high=r*math.exp(width)))
    output('haplotypes',allelic,BOUND)
    risk=source('risk')
    risk['log_OR_relative_AD']=np.log(risk.OR)/np.log(risk[risk.disease=='AD'].OR.item())
    output('risk',risk,BOUND)

def advance(x,minutes,k,f):
    """Solve dx/dt = k(1-2x) - f*x with an exact conservative update."""
    rate=2*k+f
    total=np.asarray(rate,dtype=float)
    steady=np.divide(k,total,out=np.zeros_like(total),where=total>0)
    return x+(steady-x)*(-np.expm1(-total*minutes))

def ps_peak(ca=2., minutes=2., scramble=1., flip=1., kmax=1., khalf=1.1, half=4., hill=1., xkr=0.):
    """Effective calcium in µM and time in minutes. Inputs may be arrays."""
    if any(np.any(np.asarray(v)<0) for v in [ca,minutes,scramble,flip,kmax,xkr]):
        raise ValueError('Nonnegative amplitudes, rates and times required')
    if any(np.any(np.asarray(v)<=0) for v in [khalf,half,hill]):
        raise ValueError('Positive scales required')
    k=kmax*scramble*ca**hill/(khalf**hill+ca**hill)+xkr
    return advance(0.,minutes,k,LN2*flip/half)

def crossing(k,f,threshold=.1):
    """First crossing starting at zero. Infinite time means unreachable."""
    if not 0<threshold<.5:
        raise ValueError('Threshold outside the physiological model interval')
    rate=2*k+f
    if k<=threshold*rate:return math.inf
    return -math.log1p(-threshold*rate/k)/rate

def duration_over(x,k,f,minutes,threshold=.1):
    """Time at or above the threshold during a constant-rate segment."""
    if minutes<=0:return 0.
    end=advance(x,minutes,k,f)
    if x>=threshold and end>=threshold:return minutes
    if x<threshold and end<threshold:return 0.
    rate=2*k+f
    steady=k/rate
    t=-math.log((threshold-steady)/(x-steady))/rate
    return t if x>=threshold else minutes-t

def membrane_experiments():
    m=source('kinetics').set_index('id').value
    assert (m.Khalf,m.hill,m.WT)==(1.1,1.,4.)
    c=[]
    for ca in [0,.01,.03,.05,.1,.2,.5,1.,1.1,2.,5.,10.,50.,200.]:
        for mask in [.05,.1,.2]:
            for model,maxrate,delay,recover in [('fast',1.,0.,m.WT),('slow',.1,0.,m.WT),
                    ('latency',1.,m.delay,m.WT),('slow_recovery',1.,0.,m.DKO)]:
                k=maxrate*ca/(m.Khalf+ca)
                f=LN2/recover
                t=crossing(k,f,mask)+delay
                c.append(dict(model=model,calcium_uM=ca,threshold=mask,steady=k/(2*k+f),
                              crossing_min=t,integrated_uM_min=t*ca if math.isfinite(t) else np.nan))
    output('thresholds',c,BOUND)
    rows=[]
    for leg in ['WT','DKO','DKO_alt','TKO1','TKO2','QKO']:
        for ca,minutes in [(.02,60),(.2,20),(2,2),(20,.2),(200,.02),(2,60)]:
            k=ca/(m.Khalf+ca)
            f=LN2/m[leg]
            peak=advance(0,minutes,k,f)
            t=crossing(k,f)
            dwell=max(0,minutes-t)+max(0,math.log(peak/.1)/f)
            rows.append(dict(recovery_proxy=leg,calcium_uM=ca,pulse_min=minutes,peak=peak,
                          outer_10min=advance(peak,10,0,f),outer_60min=advance(peak,60,0,f),
                          outer_24h=advance(peak,1440,0,f),dwell_min=dwell))
    output('pulses',rows)
    # Explicit competing removal clock conditioned on a supra-threshold interval.
    hazard=[]
    for p_event in [1/3020,1e-5,.01]:
        for accessible in [1,.1,.01]:
            for dwell in [1,10,60,720]:
                rate=-math.log1p(-p_event/accessible)*60/dwell if accessible>p_event else math.inf
                hazard.append(dict(loss_per_episode=p_event,eligible_share=accessible,dwell_min=dwell,
                                  required_hazard_per_hour=rate))
    output('loss_clock',hazard,BOUND)
    # Alternative stress state. Reduced ATP and an independent XKR-like residual can outlast calcium.
    branches=[]
    for atp in [3000,704,100,10,0]:
        for residual in [0,.002,.025]:
            f=(LN2/m.WT)*(atp/(atp+m.ATP_Km))/(3000/(3000+m.ATP_Km))
            for lag in [0,m.delay]:
                for ca,minutes in [(0,2),(2,2),(2,60)]:
                    k=ca/(m.Khalf+ca)
                    active=max(0,minutes-lag)
                    peak=advance(0.,active,k,f)
                    x60=advance(peak,60,residual,f)
                    x24=advance(peak,1440,residual,f)
                    dwell=duration_over(0.,k,f,active)+duration_over(peak,residual,f,1440)
                    branches.append(dict(atp_uM=atp,f_min=f,xkr_per_min=residual,lag_min=lag,
                                calcium_uM=ca,pulse_min=minutes,at_offset=peak,outer_60min=x60,
                                outer_24h=x24,persists_24h=int(x24>=.1),dwell_min=dwell,
                                critical_xkr_per_min=f*.1/.8))
    output('persistence',branches)
    # Same total active time split into 120 one-second events, one per minute.
    trains=[]
    for n in [1,4,12,120]:
        active=2/n;gap=118/n
        for half in [4,15,52]:
            f=LN2/half;k=2/(2+m.Khalf)
            x=0.;peak=0.;dwell=0.
            for _ in range(n):
                dwell+=duration_over(x,k,f,active)
                x=advance(x,active,k,f);peak=max(peak,x)
                dwell+=duration_over(x,0,f,gap)
                x=advance(x,gap,0,f)
            trains.append(dict(pulses=n,half_min=half,ca_uM=2.,on_min=active,off_min=gap,
                         peak=peak,terminal=x,dwell_first_120min=dwell))
    output('pulse_trains',trains)

def uncertainty(n=32768):
    """Scenario fractions, explicitly conditional on independent sampling ranges."""
    rng=np.random.default_rng(SEED+1)
    def logdraw(lo,hi):return np.exp(rng.uniform(np.log(lo),np.log(hi),n))
    ca=logdraw(.05,20)
    minutes=logdraw(.02,60)
    kmax=logdraw(.05,2)
    khalf=logdraw(.55,5.5)
    half=logdraw(2,60)
    hill=rng.uniform(1,2.5,n)
    threshold=rng.uniform(.05,.2,n)
    atp=logdraw(50,3000)
    km=source('kinetics').set_index('id').value.ATP_Km
    flip=atp/(atp+km)/(3000/(3000+km))
    xkr=logdraw(.0001,.05)
    predictors=dict(ca=ca,minutes=minutes,kmax=kmax,khalf=khalf,half=half,
                    hill=hill,threshold=threshold,atp=atp,xkr=xkr)
    strategies=[('unmodified',1,1,1,1),('block_recognition',1,1,1,0),
                ('halve_scrambling',1,.5,1,1),('double_flipping',1,1,2,1),
                ('halve_calcium',.5,1,1,1),('zero_scrambling',1,0,1,1)]
    rows=[];sens=[]
    for stress in ['fast','delayed','residual','residual_delayed']:
        delay=8 if 'delayed' in stress else 0
        residual=xkr if 'residual' in stress else np.zeros(n)
        active=np.maximum(minutes-delay,0)
        for label,attenuation,scr,fl,readout in strategies:
            peak=ps_peak(ca*attenuation,active,scr,flip*fl,kmax,khalf,half,hill)
            recover=LN2*flip*fl/half
            post=advance(peak,60,residual,recover)
            late=advance(peak,1440,residual,recover)
            tagged=peak>=threshold
            if label=='unmodified':
                ref=tagged
                for target,signal in [('pulse',peak-threshold),('hour',post-threshold)]:
                    for f,v in predictors.items():
                        sens.append(dict(stress=stress,target=target,parameter=f,rho=stats.spearmanr(signal,v).statistic))
            rows.append(dict(stress=stress,strategy=label,draws=n,tagged_at_offset=tagged.mean(),
                        recognized_at_offset=(tagged*readout).mean(),tagged_at_60min=(post>=threshold).mean(),
                        tagged_at_24h=(late>=threshold).mean(),newly_tagged=((~ref)&tagged).mean(),
                        avoided_tags=(ref&(~tagged)).mean(),median_peak=np.median(peak)))
    output('ps_uncertainty',rows)
    output('ps_sensitivity',sens)

def scramblase_screen():
    """Summarize preprint tables by independent well/mouse ID, never by punctum."""
    mouse=source('shroff_mouse').set_index('gene')
    mouse.index=mouse.index.str.upper()
    pooled=source('shroff_screen').set_index('gene')
    rows=[]
    for gene in ['ANO3','ANO4','ANO5','ANO6','ATP8A1','ATP8A2','ATP11A','XKR8']:
        v=mouse.loc[gene].values[:-1].astype(float)
        assert len(v)==6 and np.all(v>0)
        rows.append(dict(gene=gene,published_FC=pooled.loc[gene,'fold'],published_q=pooled.loc[gene,'q'],
                    median_FC=np.median(v),mean_log_FC=2**np.mean(np.log2(v)),
                    above_one=(v>1).sum(),n=len(v),without_M43=np.median(v[1:]),
                    sign_p=stats.binomtest((v>1).sum(),len(v)).pvalue))
    v=pd.DataFrame(rows)
    v['sign_q']=stats.false_discovery_control(v.sign_p)
    output('screen_comparison',v,BOUND)
    # Construct multiple models matching the three approximate, separately observed relative signals.
    # The unmeasured interaction varies. No conversion to leaflet occupancy or elimination rate.
    rows=[]
    for fraction in np.linspace(0,1,11):
        for amyloid in [0,1]:
            for available in [0,1]:
                y=.5+.5*available+amyloid*((1-fraction)+fraction*available)
                rows.append(dict(ano3_fraction=fraction,amyloid=amyloid,ano3_intact=available,
                                 predicted_signal=y,missing_joint_arm=int(amyloid and not available)))
    output('unmeasured_interaction',rows)
    loc=source('shroff_spatial')
    loc=loc.dropna(subset=['pre','post'])
    rows=[]
    for (sys,protein),d in loc.groupby(['system','target']):
        t=d.groupby('unit')[['pre','post']].mean()
        rows.append(dict(system=sys,protein=protein,n_units=len(t),rows=len(d),
                mean_pre=t.pre.mean(),mean_post=t.post.mean(),post_pre_ratio=t.post.mean()/t.pre.mean(),
                post_gt_pre=(t.post>t.pre).sum()))
    output('localization',rows,BOUND)
    z=source('shroff_annexin')
    # The FLAG rows carry one ID and one mouse label in the source.
    z.loc[z.system.isna()&z.direction.str.contains('FLAG'),'system']='Mouse (FLAG)'
    z.loc[z.system.eq('Mouse'),'system']='Mouse (FLAG)'
    rows=[]
    for (sys,direction),d in z.groupby(['system','direction']):
        t=d.groupby('unit')[['solo','together']].mean()
        diff=t.together-t.solo
        assert t.notna().all().all()
        rows.append(dict(system=sys,direction=direction,n_units=len(t),n_fields=len(d),
                    alone=t.solo.mean(),cluster=t.together.mean(),difference_pp=100*diff.mean(),
                    min_unit_pp=100*diff.min(),max_unit_pp=100*diff.max(),
                    positive_fields=(d.together>d.solo).sum(),positive_units=(diff>0).sum(),
                    sign_p=stats.binomtest((diff>0).sum(),len(t)).pvalue))
    output('annexin_clusters',rows,BOUND)
    d=z[(z.system=='Coculture')&(z.direction=='V5-ITPR1')]
    t=d[~d['stack'].str.startswith('NoANX')].groupby('unit')[['solo','together']].mean()
    output('annexin_label_check',[dict(excluded_unit='NoANX',n_units=len(t),solo=t.solo.mean(),cluster=t.together.mean(),
                 difference_pp=100*(t.together-t.solo).mean())],BOUND)

def run():
    scramblase_screen()
    molecular_geometry()
    transfer()
    membrane_experiments()
    uncertainty()
    print('Molecular data, contact maps, kinetic bounds and sweeps rebuilt.')

if __name__=='__main__':run()
