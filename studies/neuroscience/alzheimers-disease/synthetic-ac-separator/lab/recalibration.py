"""What independent knowledge of the altered measurement model could rescue."""
from .stress import ALL
from .experiment import *
from .audit import disjoint
from .metrics import precision

def family(ms,sigma,r):
    # Uniform speed prior within every mechanism. Redundant templates are
    # harmless and allow a delay in C that depends on the chosen speed.
    means,vv=zip(*(m.moments(sigma,r) for m in ms))
    M=np.concatenate(means)
    ref=M[1]
    P=precision(np.mean(vv,axis=0),ms[0].days,ms[0].nchan)
    coeff=(M-ref)@P
    offset=-(coeff*(M+ref)).sum(1)/2.
    return Bank(coeff,offset,np.tile(np.arange(3),len(ms)))

def run():
    reference_bank=Bank.from_models(load_model('D4'),SENSOR)
    rows=[]
    for name in ['reference','sensor3','sensor14','half_coupling','sensor_trend','wide_windows',
                 'half_residual','high_residual','input_only','alias','joint_brutal']:
        sc,fac=ALL.get(name,(Scenario(),1.))
        sigma=SENSOR*fac
        training=calibrate('D4',sc,TRAIN,97000)
        known=family(training,sigma,sc.residual)
        by_h={h:[] for h in HS}
        for seed in range(97100,97108):
            e,v=setup('D4',sc,16384,seed)
            for h in HS:
                obs=assemble(response(e,h),v).noisy(sigma,sc.residual)
                y=np.concatenate([reference_bank.predict(obs),known.predict(obs)],axis=-1)
                by_h[h].append(disjoint(y,256))
        for h in HS:
            y=np.concatenate(by_h[h],axis=1)
            p=reference_bank.coef.shape[0]
            for n in (256,512,1024):
                z=disjoint(y,n//256)
                a=accuracy(reference_bank.classify(z[:,:,:p],n))
                b=accuracy(known.classify(z[:,:,p:],n))
                rows.append(dict(scenario=name,h_days=h,N=n,groups_per_class=z.shape[1],
                        **{'frozen_'+k:x for k,x in a.items()},**{'informed_'+k:x for k,x in b.items()}))
        print('Independent sensor model',name,flush=True)
    write_csv('recalibrated',rows)
if __name__=='__main__':run()
