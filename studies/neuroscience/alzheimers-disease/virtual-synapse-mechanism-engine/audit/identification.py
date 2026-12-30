"""Adversarial pair and redesigned-input audit. No optimizer calls."""
import numpy as np
from src.io import read
from src.engine import run,series,controls,contact,S,P
from src.matched_readings import configuration,AXES,RATES
from src.separate import SPLIT
from src.memory import decomposition
from src.empirical_constraints import evaluate
from src.experiments import functional_probe

def eq(a,b):np.testing.assert_allclose(a,b,rtol=3.e-10,atol=2.e-10)

def collisions():
    data=read('matched_readings')
    m=contact()[None,:]
    count=0
    for name,pair in data['cases'].items():
        a,b=[pair[k]['axes'] for k in ('tau','scaffold')]
        assert a['tau_h']==b['tau_h']
        if name!='same_clock':assert all(a[k]==b[k] for k in RATES)
        if name=='slope_only':assert [k for k in AXES if a[k]!=b[k]]==['slope']
        check=[('gap','tau','signals'),('fixed_fine','tau','signals_fine')]
        if 'refit_tau' in pair:check.append(('refit_gap','refit_tau','signals_fine'))
        for gap,arm,attr in check:
            u=np.array(pair[arm][attr]);v=np.array(pair['scaffold'][attr])
            error=abs(u-v)
            eq(error[0].max(),pair[gap]['pulse_max'])
            eq(error.max(),pair[gap]['panel_max'])
            eq(abs(.5*(u+v)-u).max(),pair[gap]['midpoint_radius'])
            eq(u[:,0]-u[:,1],u[:,6]);eq(v[:,0]-v[:,1],v[:,6])
        for key in ('tau','scaffold','refit_tau'):
            if key not in pair:continue
            arm=pair[key]
            context,p=configuration(np.array([arm['axes'][k] for k in AXES]))
            with context:
                count+=1
                deficits,_,_=evaluate(p)
                assert np.all(deficits==0)
                base=run(p=p,hours=0.)
                for dt,field in [(.025,'signals'),(.0125,'signals_fine')]:
                    x=run(p=p,u=controls(50.),hours=24.,dt=dt,initial=base)
                    z=series(m,controls(),p,data['wash_h'],x,2.*dt)[:,0]
                    vals=np.array(arm[field])
                    for j,k in enumerate(['tauBound','psd','syn','viability','outer','comp']):
                        eq(z[:,S[k]]/(base[0,S[k]] if j<4 else 1.),vals[:,j])
                check=decomposition(p,.025,groups=SPLIT)
                saved=arm['restart_fine']['scaffold']
                eq(saved['control'],check['control'][0,2])
                assert saved['control']<0
                for block,v in check['one_reset'].items():
                    eq(v[0,2],saved['one_reset'][block])
                    assert (v[0,2]>0)==(block==arm['label'])
    return dict(pairs=len(data['cases']),replays=count,panels=2*count)

def redesign():
    out=read('redesign')
    cases=read('matched_readings')['cases']
    grid=out['design']
    valid=np.array(grid['survive'])
    assert valid.sum()==grid['eligible'] and valid.size==grid['candidates']
    held=read('two_readings')['heldout']
    assert [(v['index'],v['status']) for v in held]==[(v['index'],v['status']) for v in out['heldout']]
    for name in ['psd','viability']:
        h=grid['winners'][name]
        mx=np.max(np.array(h['valid_signed_gaps'])[valid])
        eq(mx,h['uniform_gap'])
        eq(mx,h['min_tau']-h['max_scaffold'])
        eq(h['threshold'],(h['min_tau']+h['max_scaffold'])/2)
        scores=out['scores'][name]
        for k,r in scores['groups'].items():
            items=[v[name] for v in out['heldout'] if v['status']==k]
            assert len(items)==r['n']
            assert items.count(None)==r['removed']
            vals=[v for v in items if v is not None]
            assert len(vals)==r['live']
            assert sum(v>=h['threshold'] for v in vals)==r['high']
            assert sum(v<h['threshold'] for v in vals)==r['low']
        for field,n in (('conditional','live'),('with_losses','n')):
            a,b=[scores['groups'][k] for k in ('tau','scaffold')]
            eq(scores[field],.5*(a['high']/a[n]+b['low']/b[n]))
        new=out['refined_gap'][name]
        pos,neg=[[pair[k][name]['refined'] for pair in out['challenge'].values()]
                    for k in ['tau','scaffold']]
        eq(new['refined'],min(v[name] for v in pos)-max(v[name] for v in neg))
        for label,metric in [('voltage','peak_EPSP_mV'),('current','early_AMPA_fC')]:
            eq(new['min_'+label],min(v['evoked'][metric] for v in pos))
            eq(new['max_'+label],max(v['evoked'][metric] for v in neg))
    checked=0
    for key in cases:
        for label in ('tau','scaffold'):
            x=cases[key][label]
            ctx,p=configuration(np.array([x['axes'][k] for k in AXES]))
            protocols=out['challenge'][key][label]
            eq(protocols['pulse']['refined']['occupied_h'],protocols['equal_occupancy']['refined']['occupied_h'])
            with ctx:
                b=run(p=p,hours=0.)
                for name,r in protocols.items():
                    record=r['refined'];t,load=record['h'],record['level']
                    k=p[P['kd']]
                    # Exact occupied integral from final occupancy and endpoint loss.
                    z=run(p=p,u=controls(load),hours=t,dt=.0125,initial=b)[0]
                    ref=run(p=p,hours=t,dt=.0125,initial=b)[0]
                    eq(record['occupied_h'],(t*load-k*z[S['occ']]/24.)/(load+k))
                    assert z[S['lost']]==ref[S['lost']]==0
                    for feature in ['psd','viability','syn','tauBound']:
                        eq(record[feature],z[S[feature]]/ref[S[feature]])
                    if name in ('psd','viability') and key=='same_rates':
                        m=contact()
                        e=functional_probe(z,m,p,carry=True)
                        u=functional_probe(ref,m,p,carry=True)
                        for field in e:eq(e[field]/u[field],record['evoked'][field])
                    checked+=1
    return dict(input_grid=valid.size,replays=checked,heldout=len(held))

def verify():
    return dict(collision=collisions(),redesign=redesign())

if __name__=='__main__':print(verify())
