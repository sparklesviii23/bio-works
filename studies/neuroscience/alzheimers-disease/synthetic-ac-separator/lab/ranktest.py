"""Abstaining, speed-blind identification with finite-sample rank control."""
from .audit import BATCH,trial_block,disjoint,wilson
from .experiment import *
from math import ceil

SIZES=(16,24,32,48,64,96,128,160,192,224,256,288,320,352,384,416,448,480,512)

def cutoff(x,alpha):
    # Exchangeable test and calibration group scores, continuous or tied.
    n=len(x);k=ceil((n+1)*(1-alpha))
    return np.inf if k>n else float(np.partition(x,k-1)[k-1])

def train(q,alpha=.05):
    # q[half time, truth, trial, candidate]. Identity is unknown at test.
    # Require evidence against each wrong identity, uniform over the five speeds.
    crit=np.zeros((3,3))
    for i in range(3):
        for j in range(3):
            if i==j:continue
            crit[i,j]=max(0.,max(cutoff(t[:,i]-t[:,j],alpha/2) for t in q[:,j]))
    ac=max(cutoff(s[:,0]-s[:,2],alpha) for s in q[:,2])
    return crit,ac

def assess(scores,crit,ac):
    t=scores.shape[1]
    declared=np.zeros((3,t,3),bool)
    for i in range(3):
        other=[j for j in range(3) if j!=i]
        declared[:,:,i]=((scores[:,:,i,None]-scores[:,:,other])>crit[i,other]).all(-1)
    assert np.max(declared.sum(-1))<=1
    cm=declared.mean(axis=1)
    good=cm.diagonal()
    wrong=cm.sum(axis=1)-good
    unknown=1-cm.sum(axis=1)
    pos=(scores[:,:,0]-scores[:,:,2]>ac).mean(axis=1)
    return dict(ac_power=pos[0],ac_size=pos[2],three_power=good.min(),three_lower=wilson(good.min(),t)[0],
                mean_correct_declaration=good.mean(),worst_false_declaration=wrong.max(),mean_abstain=unknown.mean(),
                **{'correct_'+k:v for k,v in zip(CLASSES,good)},
                **{'incorrect_'+k:v for k,v in zip(CLASSES,wrong)})

def generate(bank,seeds):
    raw={h:[] for h in HS}
    for seed in seeds:
        e,v=setup('D4',Scenario(),BATCH,seed)
        for h in HS:raw[h].append(trial_block(e,v,h,bank))
        if (seed+1)%10==0:print('Rank calibration / validation seed',seed,flush=True)
    return [np.concatenate(raw.pop(h),axis=1) for h in HS]

def run():
    bank=Bank.from_models(load_model('D4'),SENSOR)
    calibration=generate(bank,range(6000,6020))
    evaluation=generate(bank,range(6100,6140))
    metrics=[];cut=[]
    for n in SIZES:
        q=np.stack([bank.classify(disjoint(v,n),n) for v in calibration])
        critical,ac=train(q)
        cut.append(dict(N=n,calibration_groups=q.shape[2],directional_ac=ac,
            **{'declare_'+CLASSES[i]+'_over_'+CLASSES[j]:critical[i,j] for i in range(3) for j in range(3) if i!=j}))
        for h,x in zip(HS,evaluation):
            scores=bank.classify(disjoint(x,n),n)
            v=accuracy(scores)
            metrics.append(dict(N=n,h_days=h,groups_per_class=scores.shape[1],calibration_groups=q.shape[2],
                    forced_accuracy=v['three_accuracy'],lowest_recall=v['worst_recall'],
                    **assess(scores,critical,ac)))
    write_csv('rank_tests',metrics)
    write_csv('rank_cutoffs',cut)

if __name__=='__main__':run()
