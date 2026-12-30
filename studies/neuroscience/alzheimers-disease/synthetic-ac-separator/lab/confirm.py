"""Fixed-size confirmations after the exploratory size grid. No refitting."""
from .ranktest import *
from contrast.check import DAYS, contrast_weights, summarize, scores, FEATURES
from .audit import trial_block
from scipy.special import betaincinv

BATCH_GROUPS=32

def run(size=352,repeats=160,start=88000):
    rule=Bank.from_models(load_model('D4'),SENSOR)
    cut=next(q for q in read_csv('rank_cutoffs') if q['N']==str(size))
    crit=np.array([[float(cut.get('declare_'+i+'_over_'+j,0)) for j in CLASSES] for i in CLASSES])
    source=read_csv('check',ROOT/'contrast')
    centers=np.array([[[float(q[key+'_'+k]) for key in FEATURES] for k in CLASSES] for q in source])
    packets={h:[] for h in HS}
    for b in range(repeats):
        e,v=setup('D4',Scenario(),BATCH_GROUPS*size,start+b)
        p=v[1];s=e.schedule
        def event(target):
            j=np.flatnonzero(s.planned==target)[0]
            return np.where(s.skipped[j],10**6,s.delivered[j])[:,None]
        assert tuple(p.days)==DAYS
        weights=contrast_weights(p.days,p.date,p.seen,(event(90),event(146)))
        for h in HS:
            z=assemble(response(e,h),v).noisy(SENSOR,RESIDUAL)
            full=rule.classify(disjoint(rule.predict(z),size),size)
            raw=z[:,:,-(len(p.days)-1):]
            y=np.concatenate((np.zeros_like(raw[:,:,:1]),raw),axis=2)
            x,qty=summarize(y,weights,size)
            packets[h].append(np.concatenate([full,-scores(x,centers)],axis=2))
        if (b+1)%20==0:print('Fixed-size confirmation',b+1,'/',repeats,flush=True)
    total=BATCH_GROUPS*repeats
    out=[]
    for h in HS:
        s=np.concatenate(packets.pop(h),axis=1)
        for label,z,limit in [('rank',s[:,:,:3],crit),('three_contrasts',s[:,:,3:],np.zeros((3,3)))]:
            p=assess(z,limit,float(cut['directional_ac']) if label=='rank' else 0.)
            worst=int(round(p['three_power']*total))
            lower=betaincinv(worst,total-worst+1,.05/(2*len(HS)*3)) if worst else 0.
            if label!='rank':
                p['ac_power']=p['ac_size']=''
                p['three_power']=p['three_lower']=''
            out.append(dict(h_days=h,N=size,rule=label,groups_per_class=total,
                simultaneous_min_lower=lower,**accuracy(z),**p))
    write_csv('confirmation' if size==352 else 'confirmation_'+str(size),out)

if __name__=='__main__':
    run()
    # Second confirmation after the nominal worst-class bound at 352 fell below .95.
    run(416,160,90000)
