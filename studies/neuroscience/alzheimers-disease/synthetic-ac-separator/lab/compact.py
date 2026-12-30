"""Calibrate the event-aligned rules by ranks and test two new fixed sizes."""
from .ranktest import train,assess
from .experiment import *
from .rebound import features, groups, scores, FEATURES
from .observations import panel
from scipy.special import betaincinv

TRIAL_SIZES={'full':128,'four':256}
SIZES=(32,48,64,80,96,112,128,144,160,192,224,256,320,384)
def sample(seed_range,block):
    a={(k,h):[] for k in TRIAL_SIZES for h in HS}
    for seed in seed_range:
        e,views=setup('D4',Scenario(),block,seed)
        reduced=panel(e,[-28,17,25,91,94],'marker')
        for h in HS:
            w=response(e,h)
            for k,v in [('full',views[1]),('four',reduced)]:
                a[k,h].append(features(w,v,1.))
        if (seed-seed_range.start+1)%10==0:print('Compact rule cohorts',seed+1,flush=True)
    return a
def fit(z,mode,n,centers):
    use=[0,1,2] if mode=='full' else [1]
    result=[];qty=[]
    for h in HS:
        y,q=groups(z[mode,h],n)
        assert np.all(q[:,use]>0)
        result.append(-scores(y[:,:,use],centers[:,:,use]))
        qty.append(q[:,1].mean())
    return np.array(result),float(min(qty))
def run():
    source=read_csv('check',ROOT/'contrast')
    centers=np.array([[[float(q[key+'_'+k]) for key in FEATURES] for k in CLASSES] for q in source])
    training=sample(range(92000,92020),12288)
    fresh=sample(range(93000,93040),12288)
    cutoffs={};surface=[];cut=[]
    def evaluate(n,mode,data):
        t,count=fit(data,mode,n,centers)
        crit,ac=cutoffs[mode,n]
        out=[]
        for h,z in zip(HS,t):
            p=assess(z,crit,ac)
            ntrial=z.shape[1];lowest=round(p['three_power']*ntrial)
            low=betaincinv(lowest,ntrial-lowest+1,.05/30) if lowest else 0
            out.append(dict(h_days=h,N=n,rule=mode,groups_per_class=ntrial,mean_rebound_count=count,
                      simultaneous_min_lower=low,**accuracy(z),**p))
        return out
    for mode in TRIAL_SIZES:
        for n in SIZES:
            q,_=fit(training,mode,n,centers)
            crit,ac=train(q);cutoffs[mode,n]=(crit,ac)
            cut.append(dict(N=n,rule=mode,calibration_groups=q.shape[2],directional_ac=ac,
                **{'declare_'+CLASSES[i]+'_over_'+CLASSES[j]:crit[i,j] for i in range(3) for j in range(3) if i!=j}))
            surface.extend(evaluate(n,mode,fresh))
    write_csv('compact_limits',cut)
    write_csv('compact_grid',surface)
    del training,fresh
    independent=sample(range(94000,94080),16384)
    records=[]
    for mode,n in TRIAL_SIZES.items():records.extend(evaluate(n,mode,independent))
    write_csv('compact_confirmation',records)

if __name__=='__main__':run()
