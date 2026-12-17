"""Exact distance to an empirical null and the best one-bit release on the score table."""
from common import np,pd,save
from site_sum import sites,verify_plan
import clinical
import outcomes as surv
from scipy.optimize import linprog
from scipy.sparse import coo_matrix
from fractions import Fraction as F
from itertools import product,combinations_with_replacement
from math import exp,log

def distance(scores,minimum):
    margin=sum(scores)
    if margin<=0:return 0
    assert len(scores)==len(minimum) and all(-1<=l<=s<=1 for l,s in zip(minimum,scores))
    for k,g in enumerate(sorted([z-l for z,l in zip(scores,minimum)],reverse=True),start=1):
        margin-=g
        if margin<=0:return k
    return None

def probability(d,r=F(2),a=F(1,20)):
    if d is None:return F(1)
    p=a
    for _ in range(d):
        p=min(r*p,1-(1-p)/r)
    return p

def linear_check():
    audits=[]
    for n in range(1,7):
        grid=[F(i,2)for i in range(-2,3)]
        states=list(combinations_with_replacement(grid,n))
        ix={s:i for i,s in enumerate(states)}
        null=[sum(x)<=0 for x in states]
        edges=set()
        for i,s in enumerate(states):
            for j,g in product(range(n),grid):
                t=ix[tuple(sorted(s[:j]+(g,)+s[j+1:]))]
                if i!=t:edges.add((i,t))
        dist={i:0 for i in range(len(null))if null[i]}
        for k in range(1,n+1):
            new={v:k for u,v in edges if v not in dist and u in dist}
            dist.update(new)
        assert len(dist)==len(states)
        for i,s in enumerate(states):
            assert distance(s,[-1]*n)==dist[i]
        # Independent maximization over all exchangeable assignments.
        for r in [F(3,2),F(2),F(3)]:
            p=[probability(dist[i],r)for i in range(len(null))]
            a,b,y,z=[],[],[],[]
            for u,v in sorted(edges):
                assert p[u]<=r*p[v] and 1-p[u]<=r*(1-p[v])
                for sg in [1,-1]:
                    a.extend([len(z)]*2);b.extend([u,v])
                    y.extend([sg,-float(r)*sg]);z.append(float(r-1)if sg<0 else 0)
            m=coo_matrix((y,(a,b)),shape=(len(z),len(null))).tocsr()
            sol=linprog(-np.ones(len(null)),m,z,bounds=[(0,.05 if q else 1)for q in null],method="highs")
            assert sol.success
            delta=np.max(abs(sol.x-np.asarray(p,float)))
            assert delta<1.e-10
            audits.append(dict(n=n,states=len(states),null=sum(null),directed_edges=len(edges),
                    privacy_ratio=float(r),max_distance=max(dist.values()),LP_error=delta))
    save(audits,"site_optimality")

def trial():
    tr,te=[surv.pick(surv.data(part)[0],"landmark")for part in ["train","test"]]
    models=[]
    for c in ["walk0","walk1"]:
        features=surv.BASE+[c]
        fit=surv.fit(tr[features].to_numpy(dtype=float),tr["T"].values,tr.D.values,ridge=0.)
        models.append(surv.pred(fit,te[features].to_numpy(dtype=float)))
    u,e=te["T"].values,te.D.values
    known=(u>36)|(e==1)
    labels=((u<=36)&(e==1)).astype(int)
    yield "ASPIRE",models[0],models[1],labels,known
    a,b=sites()
    for tr,te,name in [(a,b,"CTEPH to LVF"),(b,a,"LVF to CTEPH")]:
        p1=clinical.fit(tr,te,["age","female","sPAP"])
        p0=np.full(len(te),tr.CI.mean())
        yield name,np.clip(p0/5,0,1),np.clip(p1/5,0,1),np.clip(te.CI.values/5,0,1),np.ones(len(te),bool)

def run():
    verify_plan()
    out=[]
    for name,p0,p1,y,k in trial():
        assert np.all((0<=p0)&(p0<=1)&(0<=p1)&(p1<=1))
        lo=[F(-1)]*len(k)
        for s in [1,-1]:
            bound=[];knownlabel=[];upper=[]
            for a,b,v,known in zip(p0,p1,y,k):
                a,b,v=map(lambda x:F(float(x)),[a,b,v])
                loss=lambda z:s*((z-a)**2-(z-b)**2)
                l,u=sorted((loss(0),loss(1)))
                bound.append(loss(v) if known else l)
                upper.append(loss(v) if known else u)
                knownlabel.append(l)
            d=distance(bound,lo)
            dn=distance(bound,knownlabel)
            mu=float(sum(bound)/len(k))
            ma=float(sum(upper)/len(k))
            if name=="ASPIRE" and s==1:
                assert d==1 and 7.e-5<mu<7.1e-5 and abs(ma-.02075)<1.e-5
            if name!="ASPIRE":
                assert (s==1 and mu<0)or(s==-1 and mu>0)
            for eps in [log(2),2.,4.,8.]:
                # For the Laplace test only the sum is released with change bounded by two.
                tail=log(10)-eps*float(sum(bound))/2
                lap=exp(-tail)/2 if tail>=0 else 1-exp(tail)/2
                for assumption,steps in [("score",d),("outcome_only",dn)]:
                    ratio=F(2) if eps==log(2) else exp(eps)
                    out.append(dict(comparison=name,new_minus_old=s==1,records=len(k),
                        unknown=sum(~k),worst_gain=mu,best_gain=ma,domain=assumption,
                        distance=steps,epsilon=eps,max_positive=float(probability(steps,r=ratio)),laplace=lap))
    save(out,"site_distance")
    linear_check()
if __name__=="__main__":
    run()
