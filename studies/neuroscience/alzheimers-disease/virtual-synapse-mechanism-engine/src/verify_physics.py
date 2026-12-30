"""Stage 1. Independent integration, book-keeping and relaxation checks."""
from .engine import *
from . import units
from .io import write,budget
from .schema import SCHEMAS
from .fast import trajectory,invariants,initial,drive

def pool_errors(y,tau=1.):
    return {name:float(np.max(abs(sum(y[...,S[k]] for k in keys)-tot))) for name,tot,keys in [
        ('receptors',1.,('syn','extra','endo')),('lipids',1.,('inner','outer')),
        ('tau',tau,('tauBound','tauP','tauD')),('actin',1.,('actin','monomer')),
        ('PSD',1.,('psd','scaffold')),('adenylate_mM',3.,('atp','adp')),('creatine_mM',5.,('pcr','cr'))]}

def fast_checks():
    r=[]
    d=drive()
    for method,tol,step in [('BDF',1e-10,.20),('BDF',2e-11,.06),('Radau',1e-9,.10),('Radau',1e-10,.06)]:
        t,x=trajectory(d,method=method,tol=tol,step=step,sample=.02)
        inv=invariants(x,d)
        if not r:base=x
        group={'voltage_mV':['vh','vd','vp'],'calcium_uM':['bulk','nano','matrix','er','mam'],
               'energy_mM':['atp','adp','pcr','cr']}
        diff={k:float(np.max(abs((x-base)[:,[F[n] for n in names]]))) for k,names in group.items()}
        r.append(dict(method=method,tol=tol,step_ms=step,drift=inv,max_drift=max(inv.values()),
                    errors=diff,peak_head_mV=np.max(x[:,F['vh']]),peak_pv_mV=np.max(x[:,F['vp']]),
                    peak_head_Ca_uM=np.max(x[:,F['bulk']]),atp_min_mM=np.min(x[:,F['atp']])))
        assert max(inv.values())<1.e-10 and diff['voltage_mV']<1.e-4
        assert diff['calcium_uM']<1.e-4 and diff['energy_mM']<1.e-6
    t,x=trajectory(d,init=initial(0.),sample=.01)
    a=x[:,F['bulk']]-.07
    peak=int(a.argmax())
    decay=t[np.flatnonzero(a[peak:]<a[peak]/np.e)[0]]
    ap=dict(peak_delta_uM=a.max(),time_to_e_ms=decay,peak_nano_uM=x[:,F['nano']].max())
    assert .6<ap['peak_delta_uM']<8.2 and 12<decay<20
    q=links()[-1]
    estimated=q[L['naA']]+q[L['naN']]+q[L['naX']]
    ap['estimated_ion_ATP_per_event']=estimated*units.QIONS/3+(q[L['caN']]+q[L['caX']])*units.PARTICLES/1000
    return r,ap

def healthy():
    p=defaults()
    m=contact()[None,:]
    ref=run(m,hours=0.)
    rest=ref[0,S['viability']]
    out={}
    for rate,k in [(0.,'rest'),(1.,'LTD'),(20.,'LTP')]:
        u=controls(induce=rate)
        tr=run(m,u,p,1/12,.0005,ref)
        path=series(m,controls(),p,[.5,6.,24.,96.],tr,.01)[:,0]
        out[k]=dict(drive_Hz=rate,ratio_half_hour=path[0,S['viability']]/rest,
            ratio_6h=path[1,S['viability']]/rest,ratio_24h=path[2,S['viability']]/rest,
            ratio_96h=path[-1,S['viability']]/rest,max_mass_drift=max(pool_errors(path).values()))
        assert abs(out[k]['ratio_96h']-1)<.001 and out[k]['max_mass_drift']<1.e-10
    assert out['LTP']['ratio_half_hour']>1.10 and out['LTD']['ratio_half_hour']<.96
    m=neighbors(12)
    start=run(m,hours=0.)
    final=run(m,hours=2160.,dt=.10,initial=start)
    assert not final[:,S['lost']].any()
    out['months']=dict(contacts=len(m),lost=int(final[:,S['lost']].sum()),
        max_absolute_function_drift=np.max(abs(final[:,S['viability']]-start[:,S['viability']])))
    return out

def refinement():
    m=contact()[None,:]
    p=defaults()
    ref=run(m,hours=0.)
    trials=[]
    for step in [.1,.05,.025,.01,.005]:
        path=series(m,controls(40.),p,[1/3,1.,2.,24.,72.,240.],ref,step)
        trials.append(dict(step_h=step,absorption_h=path[-1,0,S['death']],
                  gain_20min=path[0,0,S['viability']],gain_24h=path[3,0,S['viability']]))
    assert 0<abs(trials[-1]['absorption_h']-trials[0]['absorption_h'])<.2
    m=neighbors()
    path=series(m,controls(20.),p,np.arange(1.,361.),run(m,hours=0),.05)
    drift=pool_errors(path)
    drift['ATP_residual_mM_s']=np.max(abs(path[...,S['balance']]))
    assert max(drift.values())<1.e-10
    for name in ['syn','extra','endo','inner','outer','comp','progress','tauD','actin','psd']:
        assert np.min(path[...,S[name]])>=-1.e-12 and np.max(path[...,S[name]])<=1.+1.e-12
    return trials,drift

def audit():
    kernels,spike=fast_checks()
    summary=healthy()
    estimates,drift=refinement()
    q=units.geometry()
    result=dict(tier=2,scope='Model and numerical checks only',units=units.checks(),schema=SCHEMAS,
          fast=kernels,isolated=spike,reference_neck=q,control=summary,step_check=estimates,slow_errors=drift,
          event_response=links(),max_drift=max(max(drift.values()),max(r['max_drift'] for r in kernels)))
    write('physics',result)
    print('Worst balance residual',result['max_drift'],'Spike',spike)
    print('Half-hour LTP, LTD and control drift',summary['LTP']['ratio_half_hour'],
        summary['LTD']['ratio_half_hour'],summary['months']['max_absolute_function_drift'])
    budget()
    return result

if __name__=='__main__':audit()

