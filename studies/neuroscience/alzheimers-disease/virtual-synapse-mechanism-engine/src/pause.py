"""Input turnover, pause and restart. Every readout comes from the same contacts."""
from .engine import *
from .io import write
from .experiments import report

def physical_block(s,m,u,p,bath,level,on,hours,dt,agent_half=7.,bath_half=2.,ratio=19.):
    if hours<=0.:return
    ticks=int(math.ceil(hours/dt-1.e-10))
    library().bath_block(ptr(s),ptr(m),ptr(u),ptr(p),ptr(links()),len(m),hours/ticks,ptr(bath),
                         float(level),float(on),float(agent_half),float(bath_half),float(ratio),ticks)

def chart_grid():
    # Resolve the steep post-return bath transient independently of the
    # broader sampling grid for the surrounding months.
    return np.unique(np.round(np.r_[np.arange(-28,146.1,.5),np.arange(89.5,92,.05),
        90.+np.geomspace(.0001,.05,30),np.arange(90.,96.01,.025)],8))

def schedule(p,level=5.,m=None,dt=.08,agent_half=7.,bath_half=2.,ratio=19.,grid=None,mode='pause'):
    if m is None:m=contact()[None,:]
    if grid is None:grid=chart_grid()
    grid=np.round(grid,8)
    assert grid[0]>=-28 and grid[-1]>=90 and 0 in grid and 90 in grid
    base=run(m,p=p,hours=0)
    s=base.copy()
    initial=level/(1.+ratio) if mode!='unprotected' else level
    bath=np.array([1. if mode!='unprotected' else 0.,initial,0.,0.,0.,0.])
    u=controls()
    states=[];signal=[]
    prev=-28.
    for day in grid:
        on=(prev<0 or prev>=90) if mode=='pause' else mode=='protected'
        physical_block(s,m,u,p,bath,level,on,24.*(day-prev),dt,agent_half,bath_half,ratio)
        states.append(s.copy())
        signal.append(bath.copy())
        prev=day
    b=np.asarray(signal)
    return dict(days=grid,s=np.stack(states),bath=b,base=base,
                mass_error=float(np.max(abs(b[:,1]-initial-b[:,2]+b[:,3]))))

def closed_area(y,u):
    # Explicit end-to-start chord, including the case of unmatched endpoints.
    return float(-.5*np.sum((y+np.roll(y,-1))*(np.roll(u,-1)-u)))

def contrast(y,t):
    at=lambda d:float(np.interp(d,t,y))
    early=.5*(at(17.5)+at(25.5))
    late=.5*(at(91.5)+at(94.5))
    return dict(early=early,after=late,difference=late-early,
                daily=[at(90.+k+.5)-early for k in range(1,6)])

def summarize(test,idx=0):
    t=test['days']
    x=test['s'][:,idx]
    initial=test['base'][idx]
    w=lambda k:x[:,S[k]]
    ok=w('lost')[-1]==0.
    post=(t>=0)
    y={'direct':w('direct'),'receptors':w('syn')/initial[S['syn']],
       'bound_tau':w('tauBound'),'ps_in':w('inner'),'psd':w('psd'),
       'function':w('viability')/initial[S['viability']],'retained':w('locked')}
    # Receptor and direct coordinates of an already removed contact are
    # archived. Never use archived values to make a post-return statement.
    q=dict(alive=bool(ok),mass_error=test['mass_error'],
           death_day=None if ok else float(w('death')[-1]/24.-28.))
    if ok:
        u=1.-w('occ')[post]
        q['readouts']={key:{**contrast(v,t),'signed_area':closed_area(v[post],u)}
                         for key,v in y.items()}
    return q

def sparse_grid():
    return np.unique(np.r_[[-28.,0.,17.5,25.5,90.,146.],np.arange(91.5,96.)])

def same_history(p,level=50.):
    # Structural, trafficking and immediate contributions sum to total loss.
    m=contact()[None,:]
    base=run(m,p=p,hours=0)
    times=np.unique(np.r_[np.arange(0.,2.01,.025),np.arange(2.,240.01,.25)])
    y=series(m,controls(level),p,times,base,dt=.0125)[:,0]
    D=y[:,S['direct']]
    alive=y[:,S['locked']]
    F=y[:,S['viability']]/base[0,S['viability']]
    receptor=F/D
    parts=np.stack([receptor*(1.-D),alive-receptor,1.-alive],axis=1)
    assert np.max(abs(F+parts.sum(1)-1))<1.e-12
    first={}
    for i,k in enumerate(['instantaneous','lagged','removed']):
        a=np.flatnonzero((parts.argmax(1)==i)&(parts[:,i]>.025))
        first[k]=float(times[a[0]]) if len(a) else None
    ids=[np.argmin(abs(times-t)) for t in (0.,.025,.10,.25,.5,1.,2.,6.,12.,24.,72.,120.,166.,168.,240.)]
    return dict(level_nM=level,first_dominant_h=first,components='time_h, direct, slow, lost, remaining function',
                trace=np.column_stack([times[ids],parts[ids],F[ids]]))

def run_pause(p,name="pause"):
    doses=(2.,4.,5.,6.,8.,10.,20.,50.)
    tests={str(d):summarize(schedule(p,d)) for d in doses}
    m=neighbors()
    grid=np.arange(-28.,146.1,.5)
    arms={}
    for mode in ('protected','pause','unprotected'):
        data=schedule(p,10.,m,grid=grid,mode=mode)
        s=data['s']
        arms[mode]=dict(surviving=list(map(int,s[:,:,S['locked']].sum(1))),
                        mean_gain=s[:,:,S['viability']].mean(1),mass_error=data['mass_error'])
    arms['day']=grid
    result=dict(tier=2,protocol=dict(agent_half_days=7.,bath_half_hours=2.,extra_clearance_ratio=19.,
                first_day=-28.,restart_day=90.,end_day=146.,ensemble_nM=10.),
                loads=tests,ensemble=arms,same_contact=same_history(p))
    write(name,result)
    return result

