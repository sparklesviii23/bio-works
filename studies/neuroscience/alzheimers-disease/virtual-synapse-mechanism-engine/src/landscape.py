"""Fate maps and the sharp threshold conditional on a specific future input."""
from .experiments import *
from .pause import schedule,summarize,chart_grid
from .io import budget,write

def reflected_limit(increments):
    """Given future unconstrained signed steps and an absorbing barrier at 1,
    return the threshold for initial progress and the largest upward excursion.
    """
    s=np.r_[0.,np.cumsum(np.asarray(increments))]
    gain=s.max()
    draw=(s-np.minimum.accumulate(s)).max()
    return dict(boundary=float(0. if draw>=1 else 1.-gain),max_excursion=float(draw),max_gain=float(gain),
                index=int(s.argmax()))

def fate_from(state,m,p,u,dt=.05,hours=336.,table=None):
    """The probe starts with z=0. Up to absorption all other dynamics
    are independent of z. An observed crossing at z=0 covers all z>=0.
    """
    assert len(m)==1 and not state[0,S['lost']]
    seed=state.copy()
    seed[0,S['progress']]=0.
    n=int(round(hours/dt))
    if not np.isclose(dt*n,hours):raise ValueError('incompatible horizon')
    # One microstep per saved drive value, streamed through the native code.
    hist=np.empty(n)
    v=links() if table is None else table
    call=library().advance_slice
    args=ptr(seed),ptr(m),ptr(u),ptr(p),ptr(v),1,dt,1
    for i in range(n):
        call(*args)
        hist[i]=seed[0,S['drive']]*dt/p[P['eatHours']]
        if seed[0,S['lost']]:
            hist=hist[:i+1]
            break
    q=reflected_limit(hist)
    if seed[0,S['lost']]:q['boundary']=0.
    q['peak_elapsed_h']=q['index']*dt
    q['actual_progress']=float(state[0,S['progress']])
    q['predicted_loss']=q['actual_progress']>=q['boundary']
    real=run(m,u,p,hours,dt,state)
    q['observed_loss']=bool(real[0,S['lost']])
    assert q['observed_loss']==q['predicted_loss']
    return q

def commitment(p,dt=.05):
    m=contact()[None,:]
    ref=run(m,p=p,hours=0.)
    on=controls(50.)
    end=run(m,on,p,300.,dt,ref)
    death=float(end[0,S['death']])
    if death<0:raise ValueError('No loss on the reference path')
    # Locate the change on the discrete switching-time grid, keeping all
    # earlier step boundaries identical. Also check the full set of times.
    times=dt*np.arange(0,int(np.floor(death/dt))+1)
    states=series(m,on,p,times,ref,dt)
    def is_lost(i):
        y=states[i]
        return bool(run(m,controls(),p,336.,dt,y)[0,S['lost']])
    lo=0;hi=len(times)-1
    assert not is_lost(0)
    if not is_lost(hi):lo=hi
    else:
        while hi-lo>1:
            mid=(lo+hi)//2
            if is_lost(mid):hi=mid
            else:lo=mid
    ids=sorted({*np.arange(0,len(states),max(1,int(round(4/dt)))).tolist(),
                lo,hi,len(states)-1})
    probes=[]
    for i in ids:
        y=states[i]
        if y[0,S['lost']]:continue
        row=fate_from(y,m,p,controls(),dt)
        row.update(stop_h=float(times[i]),PS=float(y[0,S['outer']]),C3=float(y[0,S['comp']]))
        probes.append(row)
    labels=np.array([r['observed_loss'] for r in probes],int)
    assert np.min(np.diff(labels))>=0
    # Exhaustive verification on the main 3-minute switching grid.
    exhaustive=abs(dt-.05)<1.e-12
    if exhaustive:
        results=np.array([is_lost(i) for i in range(len(states))])
        assert (results== (np.arange(len(states))>lo)).all()
    before=states[hi]
    immune=fate_from(before,m,p,controls(action='immune'),dt)
    return dict(step_h=dt,exhaustive=exhaustive,stop_count=len(times),absorption_h=death,last_safe_h=float(times[lo]),first_unsafe_h=float(times[hi]) if hi>lo else None,
                remaining_h=death-times[lo],probes=probes,immune_at_first_unsafe=immune)

def grid_run(p):
    # Rows are distinct experiments, never separate parameter fits.
    doses=np.geomspace(1.,200.,25)
    radii=np.linspace(.019,.085,18)
    brakes=np.linspace(.25,1.50,18)
    energy=[];rates=[]
    for r in radii:
        m=contact(radius=r,length=.85)[None]
        b=run(m,p=p,hours=0)
        row=[]
        for dose in doses:
            x=series(m,controls(dose),p,[72.,336.],b,.10)
            early=x[0,0]
            row.append([early[S['atp']],early[S['outer']],early[S['pump']],early[S['flipDrive']],
                         early[S['progress']],x[-1,0,S['death']]])
        energy.append(row)
    m=contact()[None]
    b=run(m,p=p,hours=0)
    for brake in brakes:
        row=[]
        for dose in doses:
            a=run(m,controls(dose,gaba=brake),p,72.,.1,b)
            row.append([a[0,S['viability']]/b[0,S['viability']],a[0,S['eRate']],
                        a[0,S['iRate']],a[0,S['lost']]])
        rates.append(row)
    r=np.asarray(rates)
    mask=(r[...,0]<.25)&(r[...,1]>b[0,S['eRate']]*1.50)&(r[...,3]==0.)
    return dict(abeta_nM=doses,radius_um=radii,brakes=brakes,
          energy=np.round(energy,7),rates=np.round(r,7),
          energy_fields=['ATP_mM','PS','pump','flip','progress','loss_hour_or_minus_one'],
          rate_fields=['gain','E_Hz','I_Hz','removed'],reference_E_Hz=b[0,S['eRate']],
          dual_cells=int(mask.sum()),cell_count=int(mask.size))

def divergence(p):
    # Only the neck radius changes. The two contacts share one E/I circuit.
    m=np.stack([contact(radius=r,length=.85) for r in [.019,.075]])
    b=run(m,p=p,hours=0.)
    grid=np.arange(0.,1080.1,6.)
    y=series(m,controls(7.),p,grid,b,.05)
    return dict(radii_um=m[:,M['radius']],nM=7.,hours=grid,
        exposed=np.round(y[...,S['outer']],7),loss=y[-1,:,S['death']],
        first_divergence_h=grid[np.flatnonzero(y[:,0,S['lost']]!=y[:,1,S['lost']])[0]],
        progress=np.round(y[...,S['progress']],7),ATP_mM=np.round(y[...,S['atp']],7))

def signature(p):
    # First zero after restart, calculated independently for each measured channel.
    test=schedule(p,5.,dt=.025)
    x=test['s'][:,0]
    t=test['days']
    mask=(t>=90.)&(t<=96.)
    out={}
    for key in ['direct','syn','tauBound','inner','psd','viability']:
        v=x[:,S[key]]
        delta=v[mask]-.5*sum(np.interp([17.5,25.5],t,v))
        lag=t[mask]-90.
        signs=np.flatnonzero((delta[:-1]<=0.)&(delta[1:]>0.))
        if signs.size:
            i=signs[0]
            root=lag[i]-delta[i]*(lag[i+1]-lag[i])/(delta[i+1]-delta[i])
            interval=[float(lag[i]),float(lag[i+1])]
        else:root=None;interval=None
        out[key]=dict(crossing_day=root,bracket=interval)
    return out

def main():
    p=defaults()
    grid=grid_run(p)
    q=divergence(p)
    sig=signature(p)
    print('Geometry alone',q['loss'],'dual grid',grid['dual_cells'],grid['cell_count'],flush=True)
    print('Restart',sig,flush=True)
    sweeps=[]
    for dt in [.1,.05,.025]:
        a=commitment(p,dt)
        print('Withdrawal',dt,a['last_safe_h'],a['first_unsafe_h'],a['absorption_h'],flush=True)
        sweeps.append(a)
    write('landscape',dict(tier=2,grid=grid,pair=q,signatures=sig,boundary=sweeps))
    budget()

if __name__=='__main__':main()

