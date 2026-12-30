"""Forward replication on disjoint groups, plus a separate calibration for null SDs."""
from .experiment import *
from .metrics import test_power
from scipy.special import ndtri

BATCH=12288
COUNT=40
OUTSIDE=(3.,5.,10.,21.,45.,60.,120.,182.,270.,365.)

def wilson(p,n,z=ndtri(1-.05/6)):
    a=p+z*z/(2*n)
    b=z*np.sqrt(p*(1-p)/n+z*z/(4*n*n))
    c=1+z*z/n
    return max(0,(a-b)/c),min(1,(a+b)/c)

def disjoint(y,n):
    t=y.shape[1]//n
    return y[:,:t*n].reshape(3,t,n,-1).mean(2)

def trial_block(e,v,h,bank,rule=None):
    obs=assemble(response(e,h),v).noisy(SENSOR,RESIDUAL)
    a=bank.predict(obs)
    if rule is not None:a=np.concatenate([rule.scores(obs),a],axis=-1)
    return a

def points(y,n,bank):
    scores=bank.classify(y,n)
    results=accuracy(scores)
    t=scores.shape[1]
    # Simultaneous approximate binomial intervals for three class recalls.
    # Average interval endpoints remain valid with shared latent profiles.
    v=[wilson(results['recall_'+k],t) for k in CLASSES]
    lo,hi=np.mean(v,axis=0)
    return {**results,'lower':lo,'upper':hi,'worst_lower':min(a for a,b in v)}
    
def validate(s,t,N,d):
    """Fixed-reference and separately scaled tests. Candidate must also win."""
    delta=np.zeros((3,3))
    for (i,j),v in zip(PAIRS,d):delta[i,j]=delta[j,i]=v
    num=s.shape[1]
    result={}
    for choice in ['original','scaled']:
        claims=np.zeros((3,num,3),bool)
        for i in range(3):
            keeps=np.ones((3,num),bool)
            for j in range(3):
                if i==j:continue
                raw=s[:,:,i]-s[:,:,j]
                if choice=='original':
                    null=-delta[i,j]**2/2;sd=delta[i,j]
                else:
                    ref=t[j,:,i]-t[j,:,j]
                    null=ref.mean();sd=ref.std(ddof=1)
                z=(raw-null)*(np.sqrt(N)/sd)
                keeps&=(z>ndtri(.975))&(raw>0)
                if i==0 and j==2:
                    result[choice+'_directional_ac_power']=(z[i]>ndtri(.95)).mean()
                    result[choice+'_directional_ac_size']=(z[j]>ndtri(.95)).mean()
            claims[:,:,i]=keeps
        assert np.all(claims.sum(axis=-1)<=1)
        prob=claims.mean(1)
        rec=prob.diagonal()
        result[choice+'_power']=rec.min()
        result[choice+'_power_lower']=wilson(rec.min(),num)[0]
        result[choice+'_max_false_declaration']=(prob.sum(axis=1)-rec).max()
        result[choice+'_mean_inconclusive']=1-prob.sum()/3
        result.update({choice+'_power_'+k:r for k,r in zip(CLASSES,rec)})
    assert abs(result['original_power']-test_power(s,N,d)['three_power'])<1.e-10
    return result

def run():
    ms=load_model('D4')
    rules={h:Rule.fit(m,SENSOR) for h,m in zip(HS,ms)}
    bank=Bank.from_models(ms,SENSOR)
    null={h:[] for h in HS}
    for seed in range(5040,5044):
        e,v=setup('D4',Scenario(),BATCH,seed)
        for h in HS:
            null[h].append(trial_block(e,v,h,bank,rules[h])[:,:,:3].copy())
    null={h:np.concatenate(vals,axis=1) for h,vals in null.items()}
    y={h:[] for h in HS}
    ext={h:[] for h in OUTSIDE}
    for i in range(COUNT):
        e,v=setup('D4',Scenario(),BATCH,5200+i)
        for h in HS:y[h].append(trial_block(e,v,h,bank,rules[h]))
        if i%4==0:
            for h in OUTSIDE:ext[h].append(disjoint(trial_block(e,v,h,bank),NREF))
        if (i+1)%5==0:print('Forward cohorts',i+1,'/',COUNT,flush=True)
    rep=[];off=[]
    for h in HS:
        T=np.concatenate(y.pop(h),axis=1)
        d=rules[h].d
        n95=need(d,.95,'three_power')
        for n in sorted(set([n95,32,64,96,128,192,256,288,320,384,512])):
            s=disjoint(T,n)
            fixed=s[:,:,:3]
            a=accuracy(fixed)
            b=points(s[:,:,3:],n,bank)
            stats=validate(fixed,null[h],n,d)
            rep.append(dict(h_days=h,N=n,groups_per_class=s.shape[1],people_per_class=s.shape[1]*n,
                      reference_n95=n95,reference_power=reference(d,n)['three_power'],
                      fixed_accuracy=a['three_accuracy'],**{'blind_'+k:u for k,u in b.items()},**stats))
            if n==NREF:
                off.append(dict(h_days=h,N=n,groups_per_class=s.shape[1],on_grid=1,**b))
    for h,vals in ext.items():
        s=np.concatenate(vals,axis=1)
        off.append(dict(h_days=h,N=NREF,groups_per_class=s.shape[1],on_grid=0,**points(s,NREF,bank)))
    write_csv('independent_groups',rep)
    write_csv('between_speeds',sorted(off,key=lambda a:a['h_days']))

if __name__=='__main__':run()
