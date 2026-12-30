"""Second pass over the evoked-firing challenge and untouched time traces."""
import numpy as np
from src.io import read
from src.spiking import trial,states,selected,DEND,PV,BRANCHES,POINT,draws
from src.engine import run,controls,contact,D,S,F,fast
from src.experiments import probe_drive,probe_initial

def verify():
    doc=read('spiking')
    m=doc['metrics'];cases=doc['grid']
    assert len(cases)==len(PV)*len(DEND)==m['total']
    counts=np.array([v['e'] for v in cases],dtype=int).reshape((len(DEND),len(PV),len(BRANCHES)))
    h=counts[:,:,0];a=counts[:,:,1]
    dual=lambda v:(v>=h+2)&(2*v>=3*h)
    hits=dual(a)
    assert hits.sum()==m['dual'] and hits[:,0].sum()==m['no_drive'] and hits[0,:].sum()==m['no_exc']
    assert (a>h).sum()==m['more'] and (a<h).sum()==m['fewer']
    for j,k in enumerate(BRANCHES[2:],2):
        assert (hits&~dual(counts[:,:,j])).sum()==m['removed_by'][k]
    for k,i in [('changed','changed'),('changed_fine','changed_fine')]:
        assert sum(any(z[k]) for z in cases)==m[i]
    assert max(r['worst'] for r in cases)<1.e-10 and m['adaptive_drift']<1.e-10
    assert m['changed_fine']==0
    fired=read('rechallenge')['evoked']
    for j,k in enumerate(['control','exposed']):
        assert [x['exc'] for x in fired[k]['grid']]==counts[:,0,j].tolist()
    q=doc['sensitivity']
    vals=doc['draws']
    assert len(vals)==q['sampled']
    settings=np.asarray(POINT)*np.random.default_rng(q['jitter_seed']).uniform(.75,1.25,(len(vals),2))
    arr=np.array([v for v in vals if v is not None])
    assert len(arr)==q['eligible']
    assert max(arr[:,7])<1.e-10 and np.max(np.abs(arr[:,8:10]-settings))<1.e-12
    event=lambda u,v:(v-u>=2)&(2*v-3*u>=0)
    ref=event(arr[:,0],arr[:,1])
    jitter=event(arr[:,10],arr[:,11])
    weak=arr[:,5]<=.25
    assert ref.sum()==q['reversal'] and jitter.sum()==q['jittered_dual']
    assert (ref&weak).sum()==q['weak_and_more'] and (jitter&weak).sum()==q['jittered_and_weak']
    assert ((ref&weak)&(arr[:,6]>=1.5)).sum()==q['both_readouts']
    assert (ref&~event(arr[:,0],arr[:,2])).sum()==q['eliminated_by_pv']
    assert event(arr[:,3],arr[:,4]).sum()==q['without_pv_drive']
    for i in [0,47,197,len(vals)-1]:
        models,_=states(draws()[i])
        for j,k in enumerate(['healthy','exposed']):
            assert trial(models[k],*settings[i])['counts'][0]==int(arr[i,10+j])
    for result in doc['controls']:
        for k,r in result['alternatives'].items():
            assert r['counts']==result['fixed']['counts'] and r['drift']<1.e-10
            for cell in ('exc','pv'):
                delta=abs(np.array(r[cell])-result['fixed'][cell])
                assert np.max(delta,initial=0.)<.003
    # Return to the ordinary, unmodified fast equations and solve the
    # entire observation with one pulse. BDF voltage counts are separate
    # from the compensated midpoint and short-block Radau/BDF audit.
    p=selected()
    for k,load in [('healthy',0.),('exposed',50.)]:
        at=run(p=p,u=controls(load),hours=72.)[0]
        d=probe_drive(at,contact(),p)
        d[D['stimPV']]=POINT[1]
        t,x=fast.trajectory(d,probe_initial(at,True),duration=100.,stimulus=POINT[0],
                          method='BDF',tol=1.e-9,step=.05,sample=.05,pulse_end=90.)
        for k2,f in [('exc','vd'),('pv','vp')]:
            ids=np.flatnonzero(np.diff((x[:,F[f]]>=0.).astype(int))>0)
            matches=doc['focal'][k][k2]
            assert len(ids)==len(matches) and max(abs(t[ids]-matches))<.051
    return dict(pairs=m['total'],adaptive=m['checked'],new_drive_cases=q['eligible'],
            new_drive_resampled=4,unmodified_fast_cases=2)

if __name__=='__main__':print(verify())
