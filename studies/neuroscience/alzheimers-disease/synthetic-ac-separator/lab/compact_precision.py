"""One-factor-at-a-time tolerances for the two fixed event-aligned rules."""
from .compact import *
from contrast.check import contrast_weights,summarize

def measurements(w,b,n):
    s=w.e.schedule
    def when(t):
        j=np.where(s.planned==t)[0][0]
        return np.where(s.skipped[j],10**6,s.delivered[j])[:,None]
    ww=contrast_weights(b.days,b.date,b.seen,(when(90),when(146)))
    use=[0,1,2] if n==128 else [1]
    ww=ww[:,use,:]
    from .observations import obs
    value=np.stack([obs(x,b.date) if x is not None else np.zeros_like(b.base)
                     for x in w.read_sensor()])
    arr=np.concatenate([b.base[None,:],b.white[None,:],b.sensitivity*value],axis=0)
    mask=(ww>0).any(-1)
    count=mask.reshape(-1,n,len(use)).sum(1)
    assert np.min(count)>0
    z=np.einsum('cnv,nfv->cnf',arr,ww)
    return z.reshape(5,-1,n,len(use)).sum(2)/count

def run():
    source=read_csv('check',ROOT/'contrast')
    centers=np.array([[[float(q[key+'_'+k]) for key in FEATURES] for k in CLASSES] for q in source])
    packets={(k,h):[] for k in TRIAL_SIZES for h in HS}
    for seed in range(95000,95016):
        e,v=setup('D4',Scenario(),16384,seed)
        reduced=panel(e,[-28,17,25,91,94],'marker')
        for h in HS:
            w=response(e,h)
            for k,b in [('full',v[1]),('four',reduced)]:
                packets[k,h].append(measurements(w,b,TRIAL_SIZES[k]))
    output=[];borders=[]
    for mode,n in TRIAL_SIZES.items():
        cp=next(r for r in read_csv('compact_limits') if r['rule']==mode and int(r['N'])==n)
        ct=np.array([[float(cp.get('declare_'+a+'_over_'+b,0)) for b in CLASSES] for a in CLASSES])
        cent=centers if mode=='full' else centers[:,:,1:2]
        for h in HS:
            data=np.concatenate(packets.pop((mode,h)),axis=1)
            for axis,xx in [('sigma',np.arange(161)/40),('residual',np.arange(101)/100)]:
                results=[]
                for x in xx:
                    sd=x if axis=='sigma' else SENSOR
                    r=x if axis=='residual' else RESIDUAL
                    s=-scores(data[0]+sd*data[1]+(1-r)*data[2:],cent)
                    meta=dict(rule=mode,N=n,groups_per_class=s.shape[1],h_days=h,axis=axis,sigma=sd,residual=r)
                    stats=accuracy(s)
                    results.append({**meta,**stats,**assess(s,ct,float(cp['directional_ac']))})
                output.extend(results)
                for k in ('ac_accuracy','three_accuracy','three_power','worst_recall'):
                    for goal in [.80,.90,.95]:
                        good=np.array([q[k]>=goal for q in results])
                        region=xx[good]
                        borders.append(dict(rule=mode,N=n,h_days=h,axis=axis,metric=k,target=goal,
                            lowest=region[0] if len(region) else -1,highest=region[-1] if len(region) else -1,
                            internal_gaps=bool(len(region) and len(region)!=sum((xx>=region[0])&(xx<=region[-1]))),
                            at_cap=bool(good[-1])))
    write_csv('compact_sensitivity',output)
    write_csv('compact_boundaries',borders)
if __name__=='__main__':run()
