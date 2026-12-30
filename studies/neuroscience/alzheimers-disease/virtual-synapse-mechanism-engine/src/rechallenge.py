"""Adversarial primary tests. Hold the input fixed and change the observation."""
from .experiments import *
from .locked import selected
from .pause import schedule, chart_grid, closed_area
from .io import budget, read

def check_probe(p):
    m=contact()[None,:]
    ref=run(m,p=p,hours=0)
    tag=run(m,controls(50.),p,24.,.01,ref)
    wash=run(m,controls(),p,336.,.025,tag)
    dose=run(m,controls(50.),p,72.,.05,ref)
    first,reverse=pair_check(p,[(7,4),(4,7)],step=.05)
    y=stage_states(p)[1]['late']
    for i in [7,4]:
        advance(y,m,controls(50.,ACTIONS[i]),p,24.)
    advance(y,m,controls(),p,336.,.05)
    assert np.max(abs(outcome(y,ref)[1]-first['end'][1]))<1.e-11 and not reverse['end'][0]
    rows={}
    for name,q in [('reference',ref),('tagged',tag),('after_short_wash',wash),('dual',dose),('rescued_order',y)]:
        row=rows[name]=dict(bulk=q[0,S['ca']],hot=q[0,S['hot']])
        for method in ['reset','carry']:
            row[method]=dict(**functional_probe(q[0],m[0],p,carry=method=='carry'),
                   paired_increment=induction(p,m=m,initial=q)['difference_over_pre'])
            delta={k:v/rows['reference'][method][k]-1. for k,v in row[method].items()}
            row[method+'_relative']=delta
            row[method+'_max']=max(abs(v) for v in delta.values())
    original=read('selected_contact')['relative_change']
    assert all(abs(rows['after_short_wash']['reset_relative'][k]-v)<1.e-10 for k,v in original.items())
    return rows

def spike_check(p):
    # This is an evoked E/PV cell pair. A burst cannot be inferred from
    # either its current threshold or the equilibrium rate approximation.
    m=contact()[None,:]
    ref=run(m,p=p,hours=0)
    results={}
    for name,load in [('control',0.),('exposed',50.)]:
        q=run(m,controls(load),p,72.,.05,ref)[0]
        d=probe_drive(q,m[0],p)
        ini=probe_initial(q,True)
        def trial(stimulus,method='BDF',tol=3e-8):
            t,y=fast.trajectory(d,ini,100.,stimulus,method,tol,sample=.025,pulse_end=90.)
            events=lambda j:t[1:][(y[:-1,F[j]]<0.) & (y[1:,F[j]]>=0.)]
            return dict(drive=stimulus,exc=len(events('vd')),pv=len(events('vp')))
        sweep=[trial(j) for j in np.arange(0.,16.1,1.)]
        i=next(i for i,sample in enumerate(sweep) if sample['exc']>=3)
        assert i>0
        lo=sweep[i-1]['drive']
        hi=sweep[i]['drive']
        # A local transition, checked by Radau on both sides.
        for _ in range(10):
            mid=(lo+hi)/2
            if trial(mid)['exc']>=3:hi=mid
            else:lo=mid
        verify=[trial(h,'Radau',1.e-9) for h in (lo,hi)]
        assert verify[0]['exc']<3<=verify[1]['exc']
        results[name]=dict(pv=q[S['pvSupport']],rate_Hz=q[S['eRate']],
               gain=q[S['viability']]/ref[0,S['viability']],grid=sweep,crossing=verify)
    diff=[a['exc']-b['exc'] for a,b in zip(results['exposed']['grid'],results['control']['grid'])]
    results['coarse_counts']={k:diff.count(k) for k in sorted(set(diff))}
    results['grid_n']=len(diff)
    results['more']=sum(int(k>0) for k in diff)
    return results

def matched(p,step):
    # Compare identical occupancy during the rise and fall. Match the
    # extracellular concentration separately. Event-dense sampling reduces
    # interpolation through the abrupt change in clearance on restart.
    grid=np.unique(np.round(np.r_[chart_grid(),np.arange(0.,90.,.25),
                        90.+np.arange(0.,.03,.00005),90.+np.arange(.03,.20,.0005)],8))
    trial=schedule(p,5.,dt=step,grid=grid)
    t=trial['days']
    z=trial['s'][:,0]
    assert not z[-1,S['lost']]
    alive=t>=0.
    out={}
    for axis,x in [('occ',z[:,S['occ']]),('free_nM',trial['bath'][:,1])]:
        peak=int(np.argmax(x))
        rise=alive&(np.arange(len(t))<=peak)
        fall=np.arange(len(t))>=peak
        assert np.min(np.diff(x[rise]))>=-1.e-10 and np.max(np.diff(x[fall]))<=1.e-10
        xlo=max(x[rise].min(),x[fall].min())
        xhi=x[peak]
        targets=xlo+(xhi-xlo)*np.arange(1,20)/20.
        readouts={}
        for name,y in [('direct',z[:,S['direct']]),('receptors',z[:,S['syn']]/trial['base'][0,S['syn']]),
                       ('function',z[:,S['viability']]/trial['base'][0,S['viability']]),
                       ('tau_bound',z[:,S['tauBound']]),('outer',z[:,S['outer']]),('day',t)]:
            rising=np.interp(targets,x[rise],y[rise])
            falling=np.interp(targets,x[fall][::-1],y[fall][::-1])
            diff=falling-rising
            readouts[name]=dict(difference=diff,maximum_abs=max(abs(diff)),mid_point=[rising[9],falling[9]],
                minimax_error_min=.5*max(abs(diff)),area=closed_area(y[alive],1.-x[alive]))
        out[axis]=dict(x=targets,peak_day=t[peak],rows=readouts)
    return out

def main():
    p=selected()
    a=check_probe(p)
    print('After-wash reset vs carried Ca',a['after_short_wash']['reset_max'],a['after_short_wash']['carry_max'])
    print('Stricter recovered-order probe',a['rescued_order']['reset_max'],a['rescued_order']['carry_max'])
    b=spike_check(p)
    print('Evoked',b['coarse_counts'],b['control']['crossing'],b['exposed']['crossing'])
    pairs=matched(p,.025)
    refine=matched(p,.0125)
    errors={}
    for axis in refine:
        errors[axis]={}
        for readout,row in refine[axis]['rows'].items():
            old=pairs[axis]['rows'][readout]
            errors[axis][readout]=max(abs(old['difference']-row['difference']))
            if readout in ['direct','function']:print(axis,readout,row['maximum_abs'],errors[axis][readout])
    write('rechallenge',dict(tier=2,states=a,evoked=b,matched=refine,step_h=.0125,
          changes_upon_refinement=errors))
    budget()

if __name__=='__main__':main()
