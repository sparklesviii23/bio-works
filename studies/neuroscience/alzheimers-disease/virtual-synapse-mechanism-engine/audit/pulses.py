"""Independent checks for stationary exposures and the interrupted challenge."""
from __future__ import annotations
import numpy as np
from scipy.optimize import linprog
from .returns import compare,masks,electrical
from src.io import read

def direct_fit(x,y,e):
    """Minimize a slope using only neighbor inequalities on the ordered data."""
    x,y=map(np.asarray,(x,y))
    i=np.argsort(x)
    slope=np.diff(x[i])
    d=np.diff(np.eye(len(y)),axis=0)
    A=np.vstack([np.column_stack([d,np.zeros(len(d))]),np.column_stack([-d,-slope])])
    bounds=[(max(0.,q-e),q+e) for q in y[i]]+[(0,None)]
    ans=linprog(np.r_[np.zeros(len(y)),1.],A_ub=A,b_ub=np.zeros(len(A)),
        bounds=bounds,method='highs',options={'primal_feasibility_tolerance':1.e-10})
    return float(ans.fun) if ans.success else None

def stationary():
    d=read('stationary')
    p=d['protocol'];times=np.array(p['hours'])
    c=d['conditions'];rate=p['off_h']
    k=read('candidate')['parameters']['kd']
    target=p['clamp_nM']/(k+p['clamp_nM'])
    a,b=p['first_index'],p['last_index']
    assert times[a]==p['early_h'] and times[b]==p['later_day']*24
    for v in ['selected','refined']:
        for name,obj in d[v].items():
            rows=np.array(obj['readings'])
            compare(rows[:,0],times)
            q=obj['wash_nM']
            o=q/(q+k)
            first=o+(obj['original_occ']-o)*np.exp(-rate*(1.+q/k)*obj['wait_min']/60)
            pred=target+(first-target)*np.exp(-rate*(1+p['clamp_nM']/k)*times)
            compare(pred,rows[:,1],1.e-12)
            compare(1.-.28*pred,rows[:,2],1.e-12)
            compare(rows[b,3]-rows[a,3],obj['gain_delta'])
            compare(100*(rows[b,3]-rows[a,3]),obj['points'])
            if name=='exact':compare(first,target,1.e-13)
            if name=='ordered':assert first<target and np.min(np.diff(pred))>=0
            if 'electrical' in obj:electrical(obj['electrical'])
    # Verify the sharp time by bisection on the extremal wash.
    k=c['upper_kd_nM']
    for name,q in [('zero_min',0.),('worst_min',p['wash_nM'])]:
        u=q/(k+q)
        lo=0.;hi=1.
        for _ in range(60):
            mid=(lo+hi)/2
            val=u+(1.-u)*np.exp(-c['min_off_h']*(1+q/k)*mid)
            if val>p['clamp_nM']/(k+p['clamp_nM']):lo=mid
            else:hi=mid
        compare(c[name],60*hi)
        assert c[name]<p['wash_min']
    nu=d['nuisance']
    xx=np.array(nu['occupancy'])
    yy=np.array([np.array(d['selected'][case]['readings'])[:,3] for case in nu['arms']])
    for t in nu['tests']:
        j=np.where(times==t['start_h'])[0][0]
        x=xx[:,j:].ravel()
        y=yy[:,j:].ravel()
        assert len(y)==t['n']
        for field,e in [('at_minimum',t['least_error']),('at_error',p['error'])]:
            obj=t[field]
            fit=direct_fit(x,y,e)
            if obj is None:assert fit is None
            else:
                compare(fit,obj['slope'],2.e-6)
                f=np.array(obj['values'])
                assert max(abs(f-y))<=e+1.e-10
                idx=np.argsort(x)
                delta=-np.diff(f[idx])
                assert delta.min()>=-1.e-10
                assert max(delta-fit*np.diff(x[idx]))<=1.e-8
    masks(d['stress'])
    return len(nu['tests'])*2

def compact():
    d=read('pulse_order');p=d['protocol'];grid=d['grid']
    assert grid['tested']==np.prod([len(grid[k]) for k in ('n','high_s','low_s','read_h')])
    assert grid['top']==max(grid['by_size'],key=lambda x:x['best'])
    assert sorted(x['pattern'][1] for x in grid['by_size'])==grid['n']
    checks=0
    for name,group in d['variants'].items():
        for key in ['main','small','repeat','reverse','prolonged']:
            r=group[key]
            if not r['surviving_end']:
                assert 'electrical' not in r and 'points' not in r
                continue
            t=r['protocol']
            h,tick,gap,N=t['total_h'],t['on_s'],t['gap_s'],t['pulses']
            compare(h,N*tick/3600.)
            compare(t['duration_h'],h+(N-1)*gap/3600.)
            i=p['late_index' if key=='prolonged' else 'early_index']
            a,b=np.array(r['first']),np.array(r['second'])
            assert np.all(a[:,9]==1) and np.all(b[:,9]==1)
            compare(b[:,0]-a[:,0],r['change'])
            compare((b[i,0]-a[i,0])*100,r['points'])
            compare((b[i,0]-p['threshold'])/(a[i,0]+p['threshold']),r['capacity_ratio'])
            compare((a[i,2]/b[i,2]*b[i,0]-a[i,0])*100,r['exchange']['points'])
            for row in ['initial_pools','later_pools']:compare(sum(r['exchange'][row]),1.)
            if key in ['main','small','prolonged']:
                assert min(b[:,1]-a[:,1])>=-1.e-11
            electrical(r['electrical'])
            checks+=1
    # Geometric series of ON segment contributions checks the nuisance pools.
    first=d['variants']['reference']['main']['protocol']
    c=first['level_nM'];k=p['nuisance_kd_nM']
    n=first['pulses']
    for entry in d['nuisance']:
        rate=entry['off_h']
        length=first['on_s']*(1+c/k)*rate/3600
        idle=first['gap_s']*rate/3600
        eq=c/(c+k)
        u=eq*(-np.expm1(-length))*np.exp(-(length+idle)*np.arange(n)).sum()
        v=eq*(-np.expm1(-length*n))+u*np.exp(-rate*p['delay_h']-length*n)
        compare(np.array([u,v])*np.exp(-rate*p['read_min']/60),entry['occupancy'])
        assert v>=u-1.e-13
    masks(d['stress'])
    m=d['stress']
    for k in ['reference','optical']:
        assert m[k+'_order']['count']==m[k+'_order']['tested']
    for a,b,c in zip(*(m[k]['mask'] for k in ['reference_detect','optical_detect','joint'])):
        if c!='-':assert (c=='1')==(a==b=='1')
    return checks

def optical():
    v=read('optical_bridge');z=read('binding_evidence')
    H=v['source']['concentration_nM'];tau=v['source']['tau_min']/60
    m=z['raw']['retained'];T=z['T_h']
    assert v['timepoint']['raw']['retained']==m
    compare(1./tau,v['timepoint']['raw']['association_per_h'])
    r=v['timepoint']['reference']
    compare(r['retention_max'],np.exp(-T/(tau*(1.+H/r['kd_nM']))))
    compare(1.-(1.-m)/(1.-r['retention_max']),v['pooling']['replacement'])
    points=v['design'];times=np.arange(points['grid'][0],points['grid'][1]+1)
    columns=[]
    for name in points['order']+['adjusted']:
        a=v['identical_rise'][name]
        k,x,w=(np.array(a[h]) for h in ['kd_nM','off_h','site'])
        compare((1.+H/k)*x,1./tau)
        compare(w.sum(),1.)
        w0=w/(1.+k/H)
        u=w0/w0.sum()
        compare(u@np.exp(-T*x),m if name!='adjusted' else z['corrected']['retained'])
        columns.append(u@np.exp(-x[:,None]*(times/60)))
        for key in ['main','eight']:
            spec=v['variants'][name][key]
            electrical(spec['electrical'])
            a,b=spec['first'],spec['second']
            for row in (a,b):compare(row['pools']@w,row['bound'])
            assert np.min(np.subtract(b['pools'],a['pools']))>=-1.e-11
            compare(100*(b['gain']-a['gain']),spec['points'])
            # Explicit two-pool sequence from the published simulator settings.
            proto=read('pulse_order')['variants']['reference']['main' if key=='main' else 'small']['protocol']
            c=proto['level_nM'];k_on=proto['on_s']/3600.;gap=proto['gap_s']/3600.
            doses=proto['pulses']
            eq=c/(k+c)
            lam=x*(1+c/k)
            y=np.zeros_like(eq)
            for i in range(doses):
                if i:y*=np.exp(-x*gap)
                y=eq+(y-eq)*np.exp(-lam*k_on)
            compare(a['pools'],y*np.exp(-x*.05))
            y=eq+(y*np.exp(-x*24)-eq)*np.exp(-lam*k_on*doses)
            compare(b['pools'],y*np.exp(-x*.05))
    gap=np.min(np.diff(np.array(columns[:3]),axis=0),axis=0)
    assert times[np.argmax(gap)]==points['winner_min']
    compare(gap.max(),points['min_gap'])
    compare(np.array(columns[:3])[:,np.argmax(gap)],points['values'])
    a=read('optical_search')
    q=a['search'];b=np.array(q['failed_masks'])
    assert len(b)==q['tested'] and (b==0).sum()==q['passed'] and b[q['index']]==0
    assert (b[q['neighbor_indices']]==0).sum()==q['passing_neighbors']
    for i in range(12):assert np.count_nonzero(b&(1<<i))==q['failure_counts']['C'+str(i+1)]
    for row in a['candidate']['checks']:
        assert all(t['residual']==0. for t in row)
    return dict(models=len(columns),predictions=len(times),calibration_cases=len(b))

def verify():
    return dict(optical=optical(),response_programs=stationary(),pulse_pairs=compact(),
        scope='Constant binding, interval slopes, equilibrium, kinetic comparisons and exposure checks')

if __name__=='__main__':print(verify())

