"""Conditional contradictions, competing explanations and input variations."""
from .experiments import *
from .locked import selected
from .units import QIONS,geometry
from .biological_sources import PUBLIC_SPINE_CHECK
from .io import write,read,budget
from .pause import schedule,summarize

def timing(p):
    t,T=24.,p[P['eatHours']]
    n=PUBLIC_SPINE_CHECK
    plus,minus=[1.-n[k]['retained_total'][0]/n[k]['retained_total'][1] for k in ('+','-')]
    independent=(plus-minus)/(1.-minus)
    m=neighbors()
    b=run(m,p=p,hours=0.)
    sweeps=[]
    for h in [48.,24.,16.,12.,8.,6.,4.,2.,1.,.5]:
        q=p.copy();q[P['eatHours']]=h
        for load in [0.,5.,50.,200.]:
            x=run(m,controls(load),q,t,.025,b)
            sweeps.append(dict(hours=h,level_nM=load,loss=int(x[:,S['lost']].sum()),
                    max_progress=x[:,S['progress']].max()))
    return dict(observed_loss=plus,control_loss=minus,difference=plus-minus,
        if_independent_excess_probability=independent,
        constant_hazard_control_per_h=-np.log1p(-minus)/t,
        constant_hazard_extra_per_h=-np.log1p(-independent)/t,
        max_added=t/T,min_initial_for_loss=1.-t/T,starting_z_max=b[:,S['progress']].max(),
        n=len(b),sweeps=sweeps)

def energy(p):
    r=[]
    for radius in [.019,.025,.05,.075]:
        for length in [.5,.85]:
            m=contact(radius=radius,length=length)[None]
            g=geometry(radius,length,.1,p[P['diff']])
            b=run(m,p=p,hours=0.)
            for load in [0.,5.,50.,200.]:
                y=run(m,controls(load),p,72.,.05,b)[0]
                net=(y[S['ATPdemand']]-y[S['ATPmade']])*.1*PARTICLES
                achieved=2.-y[S['atp']]
                pred=net/g['molecules_per_s_per_mM']
                assert abs(pred-achieved)<1.e-10
                r.append(dict(radius_um=radius,length_um=length,abeta_nM=load,drop_mM=achieved,
                    net_sink_molecules_s=net,required_per_mM=g['molecules_per_s_per_mM'],
                    tau_no_buffer_ms=1000./g['exchange_per_s'],atp_mM=y[S['atp']]))
    # Illustrative interpretation as rare finite pores. No channel identity follows.
    g=geometry(diffusion_um2_s=p[P['diff']])
    target=50./(50.+p[P['kd']])
    mean=target*p[P['poreG']]*g['head_area_um2']
    gamma=.25
    dwell=.5
    duty=mean/gamma
    rate=duty/dwell
    turnover=gamma*.52*(55.+65.)*1000.*QIONS/3
    return dict(map=r,mean_nS=mean,unitary_nS=gamma,expected_open=duty,
        illustrative_dwell_s=dwell,rate_per_s=rate,p_no_onset_first_minute=math.exp(-60.*rate),
        Na_restoration_ATP_per_s_if_open=turnover,
        maximum_diffusion_per_s=2.*g['molecules_per_s_per_mM'],
        head_reservoir_molecules=2.*g['molecules_per_mM'],
        instantaneous_gap_if_open=turnover/(2.*g['molecules_per_s_per_mM']),
        equivalent_examples=[
           dict(D=95.,radius=.05,net=100000.),dict(D=190.,radius=.05,net=200000.),
           dict(D=190.,radius=.05/np.sqrt(2.),net=100000.)])

def knockout(p):
    m=contact()[None,:]
    ref=run(m,p=p,hours=0.)
    phase=run(m,controls(50.),p,24.,.025,ref)
    f=p.copy()
    f[P['flip']]=0.
    restored=run(m,controls(),p,48.,.025,phase)
    passive=run(m,controls(),f,48.,.025,phase)
    q=[]
    for a,b in itertools.product([0.,1.],repeat=2):
        u=controls(50.,brakePV=a,blockX=b)
        end=run(m,u,p,72.,.05,ref)
        q.append(dict(pv_clamp=a,extra_block=b,**report(end,('eRate','viability','extSignal','inhibitory'))))
    return dict(initial_PS=phase[0,S['outer']],active_PS=restored[0,S['outer']],
            passive_PS=passive[0,S['outer']],circuit=q)

def hold_out(p):
    rows=[]
    for dose in [2.,4.,5.,6.,8.]:
        for half in [5.,6.,7.,9.]:
            for ratio in [9.,19.,39.]:
                s=summarize(schedule(p,dose,agent_half=half,ratio=ratio,dt=.08))
                r=dict(level_nM=dose,half_days=half,ratio=ratio,alive=s['alive'],
                       receptor_all=False,function_all=False)
                if s['alive']:
                    cut=s['readouts']
                    for key,label in [('receptors','receptor'),('function','function')]:
                        val=min(min(cut['direct']['daily']),-max(cut[key]['daily']))
                        r[label+'_margin']=float(val)
                        r[label+'_all']=bool(val>.0001)
                rows.append(r)
    return dict(conditions=rows,alive=sum(q['alive'] for q in rows),
               receptor_all=sum(q['receptor_all'] for q in rows),function_all=sum(q['function_all'] for q in rows))

def main():
    p=selected()
    summary=dict(tier=2,timing=timing(p),energy=energy(p),ablations=knockout(p),held_out=hold_out(p))
    write('obstructions',summary)
    print(summary['ablations'])
    print('Protocol changes',[(k,v) for k,v in summary['held_out'].items() if k!='conditions'])
    z=summary['timing']
    print('Allowed time grid',[(a['hours'],a['loss']) for a in z['sweeps'] if a['level_nM']==50.])
    budget()

if __name__=='__main__':main()

