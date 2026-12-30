"""Forward challenges of the readable rules, including a four-reading reduction."""
from .stress import ALL
from .ranktest import assess
from .experiment import *
from .observations import obs,panel
from contrast.check import DAYS,contrast_weights,summarize,scores,FEATURES

def features(w,b,factor):
    # No forced visit at time zero in the four-reading comparator. The earlier
    # virtual panel column creates independent ordinary misses on all four dates.
    e=w.e
    d=b.days
    def when(t):
        j=np.where(e.schedule.planned==t)[0][0]
        return np.where(e.schedule.skipped[j],10**6,e.schedule.delivered[j])[:,None]
    ww=contrast_weights(d,b.date,b.seen,(when(90),when(146)))
    value=np.stack([obs(x,b.date) if x is not None else np.zeros_like(b.base)
                     for x in w.read_sensor()])
    y=b.base+b.white*SENSOR*factor+(1-e.sc.residual)*b.sensitivity*value
    return np.einsum('cnv,nfv->cnf',y,ww),(ww>0).any(-1)

def groups(items,n):
    x=np.concatenate([q for q,m in items],1)
    m=np.concatenate([m for q,m in items])
    k=len(m)//n
    valid=m[:k*n].reshape(k,n,3).sum(1)
    total=x[:,:k*n].reshape(3,k,n,3).sum(2)
    return total/np.maximum(valid,1),valid

def run():
    source=read_csv('check',ROOT/'contrast')
    centers=np.array([[[float(q[key+'_'+k]) for key in FEATURES] for k in CLASSES] for q in source])
    output=[];decisions=[]
    frozen={(q["rule"],int(q["N"])):q for q in read_csv("compact_limits")}
    names=['reference','two_speed','four_hill','informative','nonrestart','joint','wide_windows','missed',
           'half_residual','high_residual','sensor3','sensor14','alias','input_only','joint_brutal','sensor_trend',
           'half_coupling','noise_x2','noise_x5']
    drift=[f'{sign}_{k}' for sign in ['up','down'] for k in [5,10,20]]
    names.extend(drift)
    for name in names:
        sc,fac=ALL.get(name,(Scenario(),1.))
        rows={(mode,h):[] for mode in ('full','four') for h in HS}
        for seed in range(7600,7600+(12 if name=='reference' else 4)):
            e,v=setup('D4',sc,12288,seed)
            four=panel(e,[-28,17,25,91,94],'marker')
            for h in HS:
                w=response(e,h)
                for mode,b in [('full',v[-1]),('four',four)]:
                    a,mask=features(w,b,fac)
                    rows[mode,h].append((a,mask))
        for h in HS:
            for mode in ('full','four'):
                for n in ((32,64,96,128,160,192,224,256,320,384,512) if name=='reference' else (128,256)):
                    y,count=groups(rows[mode,h],n)
                    use=[0,1,2] if mode=='full' else [1]
                    assert np.all(count[:,use]>0)
                    z=-scores(y[:,:,use],centers[:,:,use])
                    out=accuracy(z)
                    if n in (128,256):
                        f=frozen[mode,n]
                        ct=np.array([[float(f.get('declare_'+a+'_over_'+b,0)) for b in CLASSES] for a in CLASSES])
                        decisions.append(dict(scenario=name,method=mode,N=n,groups_per_class=z.shape[1],
                              h_days=h,**out,**assess(z,ct,float(f['directional_ac']))))
                    output.append(dict(scenario=name,method=mode,N=n,groups_per_class=z.shape[1],h_days=h,
                      contributing_rebound=count[:,1].mean(),**out,
                      **{'rebound_'+k:u for k,u in zip(CLASSES,y[:,:,1].mean(1))}))
        print('Readable comparison',name,flush=True)
    write_csv('readable_rules',output)
    write_csv('compact_stress',decisions)

if __name__=='__main__':run()
