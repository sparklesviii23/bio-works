"""Independent LP, ordering and mass-balance checks for the follow-up analyses."""
import math
import numpy as np
from scipy.optimize import linprog
from src.io import read

def compare(a,b,tol=1.e-9):
    assert np.max(np.abs(np.asarray(a)-np.asarray(b)))<=tol,(a,b)

def residual_lp(gain,floor=.72,constant=False):
    """Minimize the worst absolute error without pair enumeration."""
    n=len(gain)
    unit=np.eye(n)
    order=unit[1:,:]-unit[:-1,:]
    if constant:order=np.vstack([order,-order])
    mat=np.vstack([np.column_stack([-unit,-np.ones(n)]),
                  np.column_stack([floor*unit,-np.ones(n)]),
                  np.column_stack([order,np.zeros(len(order))])])
    rhs=np.r_[-gain,gain,np.zeros(len(order))]
    q=linprog(np.r_[np.zeros(n),1.],A_ub=mat,b_ub=rhs,bounds=(0,None),method='highs')
    if not q.success:raise RuntimeError(q.message)
    return float(q.fun)

def measured_bisection(gain,direct,constant=False):
    """Monotone propagation on ratio intervals, no closed-form radius."""
    def feasible(e):
        lo=(gain-e)/(direct+e)
        hi=(gain+e)/(direct-e)
        if constant:return max(lo)<=min(hi)
        next_lower=0.
        for a,b in zip(lo[::-1],hi[::-1]):
            next_lower=max(a,next_lower)
            if next_lower>b:return False
        return True
    lower=0.
    upper=.99*min(direct)
    assert feasible(upper)
    for _ in range(70):
        mid=(lower+upper)/2
        if feasible(mid):upper=mid
        else:lower=mid
    return upper

def masks(group):
    for k,item in group.items():
        if 'mask' not in item:continue
        s=item['mask']
        assert set(s)<={'-','1','0'}
        if 'tested' in item:
            assert item['tested']==len(s)-s.count('-') and s.count('1')==item['count']
        else:
            assert s.count('1')==item['above_error'] and len(s)-s.count('-')==item['n']

def residual():
    d=read('residual_bounds')
    assert d['protocol']['floor']==.72
    for level,v in d['selected'].items():
        a=np.array(v['restart'])
        c=np.array(v['continued'],float)
        pre=np.array(v['early'])
        compare(a[0],c[0])
        assert v['mass_error_nM']<1.e-9
        for j,k in enumerate(['direct','receptors','gain']):
            for field,other in [('early_pp',pre[:,j].mean()),('pre_restart_pp',a[0,j]),('continued_pp',c[:,j])]:
                recorded=np.array(v['contrast'][k][field],float)
                valid=np.isfinite(recorded)
                assert np.array_equal(valid,(c[:,-1]>0) if field=='continued_pp' and j!=2 else np.ones(len(a),bool))
                compare(recorded[valid],100*(a[:,j]-other)[valid])
        for k,r in v['windows'].items():
            subset={'all':a,'two_points':a[[0,-1]],'early':a[:6],'missing_trough':a[1:]}[k]
            g,di=subset[:,2],subset[:,0]
            for label,constant in [('constant',True),('declining',False)]:
                compare(r[label]['radius'],residual_lp(g,constant=constant))
                compare(r['paired_'+label]['radius'],measured_bisection(g,di,constant))
                for name in [label,'paired_'+label]:
                    i,j=r[name]["pair"]
                    assert constant or i<=j
                    q=np.array(r[name]['witness'])
                    e=r[name]['radius']
                    if constant:compare(np.diff(q),0.)
                    else:assert np.max(np.diff(q))<=1.e-12
                    lo,hi=(.72,1.) if name==label else (di-e,di+e)
                    assert np.max(lo*q-g-e)<=1.e-12 and np.max(g-hi*q-e)<=1.e-12
        for group in ['events','measures']:
            for key in ['screen','refined_screen']:masks(d[key][level][group])
            for name,count in d['changes'][level][group].items():
                s=[d[key][level][group][name]['mask'] for key in ['screen','refined_screen']]
                assert count==sum(a!=b for a,b in zip(*s))
    sens=read('sensitivity')
    within=d['domain']['in_domain']
    out=d['domain']['outside']
    for k,v in within['passed'].items():
        assert v+out['passed'][k]==sens['tests'][k]['pass_count']
    return len(d['selected'])*4

def electrical(group):
    for entry in group.values():
        u=np.array(entry['values'])
        compare(u/u[0],entry['relative'])
        compare((u[-1]-u[1])/u[0],entry['change'])
        compare((u[-1]-u[1])/u[0]*100,entry['points'])
    compare(group['BDF_carry']['relative'],group['Radau_carry']['relative'],2.e-6)


def return_test():
    d=read('crossing')
    masks(d['stress'])
    q=read('ordinal_challenge')
    for s in q['stress'].values():
        masks(s)
        assert s['early_occ']['maximum']<=q['envelope']['early_max']
        assert s['late_occ']['minimum']>=q['envelope']['late_min']
    env=q['envelope']
    def conditional(k):
        a,b=env['kd_nM']
        B=env['early_ceil_nM']
        C=env['late_floor_nM']
        x=B/(a+B)+(a/(a+B))*math.exp(-k*(1+B/a))
        y=(C/(b+C))*(1-math.exp(-k*(1+C/b)*q['protocol']['pulse_h']))
        return y-x
    compare(conditional(env['rate_floor_h']),env['gap'])
    compare(conditional(env['minimum_rate_for_order_h']),0.)
    compare(conditional(env['minimum_rate_for_margin_h']),2*q['protocol']['noise'])
    for k in ['selected','refined','mobility_challenge']:
        a=d[k]
        early,begin,match,end=[np.array(a[h]) for h in ['early','begin','matched','end']]
        z=a['bound']
        assert begin[0]<early[0]<end[0] and z['crossing']
        compare(early[0],match[0],1.e-12)
        compare(early[2],match[2],1.e-12)
        compare((match[1]-early[1])*100,a['gain_change_pp'])
        # Independent bisection on the continuous occupancy solution.
        x=5./45.
        L,R=0.,3.
        occ=lambda minutes:x+(begin[0]-x)*math.exp(-27.*minutes/60.)
        for _ in range(60):
            mid=(L+R)/2
            if occ(mid)<early[0]:L=mid
            else:R=mid
        compare(L,a['crossing_min'])
        compare(occ(3.),end[0])
        compare(begin[3]*math.exp(-2.75*.05)*(1-.28*x),z['lower_gain'])
        compare(min(early[0]-begin[0],end[0]-early[0],z['lower_gain']-early[1])/2,z['certified_radius'])
        if 'pulse' in a:
            for t,o,g in a['pulse']:
                compare(occ(t),o,1.e-12)
                assert g>=z['lower_gain']
            electrical(a['electrical'])
    electrical(q['selected']['electrical'])
    grid=q['selected']['grid']
    delta=np.asarray(grid['occ_gain_deltas'])
    radii=np.maximum(0.,np.min(delta,axis=2)/2)
    assert radii.size==grid['tested'] and (radii>q['protocol']['noise']).sum()==grid['positive']
    compare(radii,grid['radius'])
    return int(radii.size)

def energy():
    q=read('energy_limits')
    assert q['max_identity_error']<1.e-10 and q['max_drift']<1.e-10
    k=read('kinetic_bound')
    for arm in ['reference','neighbors']:
        group=k[arm]
        for kind,rows in group['certified'].items():
            for field in ['necessary_z','no_loss_before_h']:
                assert group['summary'][kind][field]==min(r[field] for r in rows)
    d=read('energy_bridge')
    p=read('candidate')['parameters']
    assert [a for a in p if p[a]!=d['second_vector'][a]]==['diff']
    assert d['chosen']==max(d['candidates'])==d['second_vector']['diff']
    assert d['passes_narrow']==[r['diff'] for r in d['grid'] if r['passed']==12 and max(r['pump'],r['flip'])<=.75]
    assert all(all(x['residual']==0. for x in group) for group in d['further']['constraints'])
    electrical(d['further']['ordinal']['electrical'])
    for r in d['replays'].values():
        assert r['drift']<1e-10
        for k,m in r['scores'].items():
            narrow,tight,wide,start=r['atp'][k][1::2]
            compare(abs((tight-narrow)/(wide-start)),m['slope_ratio'])
            assert m['passed']==sum(v>=0 for v in m['margins'].values())
    for d,groups in q['flux'].items():
        for row in groups.values():
            compare(row['fast_mM']-row['slow_mM'],row['production']+row['avoided_usage']+row['storage'],1.e-10)
    passes=[]
    for diff,v in q['by_diff'].items():
        rows=[t for t in q['rows'] if t[0]==int(diff)]
        assert v['passed']==sum(t[-1] for t in rows)
        assert len(rows)==len(set(tuple(t[1:3]) for t in rows))==v['n']
        if v['n']==v['passed']:passes.append(int(diff))
    assert sorted(passes)==q['all_pass']
    for _,_,_,pump,flippase,wide,slope,ok in q['rows']+q['verification']:
        assert bool(ok)==(max(pump,flippase)<=.75 and wide>=.90 and slope>=2.)
    assert sum(t[-1] for t in q['verification'])==q['verified']
    return len(q['rows'])+len(q['verification'])

def history():
    data=read('history_limit')
    checks=0
    for model in ['selected','secondary']:
        d=data[model]
        t,y,a,o,_=np.array(d['trace']).T
        compare(a,1.-.28*o)
        for q,g in [(d['direct'],a)]+[(r,y) for r in d['tests']+d['scales']]:
            e=q['epsilon']
            scale=q['scale']
            ii,jj=np.triu_indices(len(t),1)
            gap=g[jj]-g[ii]-2*e
            good=gap>1.e-12
            if good.any():
                compare(max(t[ii[good]]),q['finite']['days'][0])
                assert q['finite']['gap']>0
                impossible=(gap>scale+1.e-12)|((gap>=scale)&(t[ii]>0))
                assert impossible.any()==q['scale_insufficient']
                if not impossible.any():
                    compare(max(t[ii[good]]/np.log(scale/gap[good])),q['tau_days'])
            else:assert q['finite'] is None
            checks+=1
        compare(d['electrical']['Radau']['values'],d['electrical']['BDF']['values'],2.e-6)
    return checks

def second_vector():
    d=read('coherence')
    assert d['chosen']==max(read('energy_limits')['all_pass'])
    assert {k for k,v in read('candidate')['parameters'].items() if d['parameters'][k]!=v}=={'diff'}
    assert d['parameters']['diff']==d['chosen']
    for vec in d['projected'].values():
        assert vec['max_drift']<1.e-10
        for test in vec['scores'].values():
            assert test['passed']==sum(z>=0 for z in test['margins'].values())
    electrical(d['crossing']['electrical'])
    assert d['crossing']['error_occ']<1.e-12
    assert all(all(x['residual']==0. for x in group) for group in d['suite']['constraints'])
    return d['chosen']

def verify():
    return dict(lp_panels=residual(),pulse_grid_cells=return_test(),energy_tests=energy(),
                history_panels=history(),additional_mobility=second_vector(),
                scope='LP, interval and history bounds, clock bisection, pulse and energy aggregates')

if __name__=='__main__':print(verify())
