"""Transparent reference theory for trial-level Gaussian discrimination.

The reference is exact for a common-covariance normal mean vector with
given means. It is an approximation to the synthetic individual charts.
"""
from __future__ import annotations
from dataclasses import dataclass
from math import sqrt,pi,inf
import numpy as np
from scipy.special import ndtr,ndtri,logsumexp
from scipy.optimize import brentq
from scipy.stats import rankdata
from .config import NREF,PAIRS,HS,CLASSES,RESIDUAL,rng
from .observations import Sample

def covariance(x):
    v=x-x.mean(0)
    return (v.T@v)/(len(v)-1)

@dataclass
class Theory:
    days:np.ndarray
    nchan:int
    center:np.ndarray
    signal:np.ndarray
    v0:np.ndarray
    v1:np.ndarray
    v2:np.ndarray
    error:np.ndarray

    @staticmethod
    def from_sample(s:Sample):
        b=s.base
        v0=covariance(b)+covariance(s.fixed)
        v2=sum(covariance(x) for x in s.signal)/3
        v1=sum(covariance(b+x) for x in s.signal)/3-covariance(b)-v2
        return Theory(s.days,s.nchan,b.mean(0),s.signal.mean(1),v0,v1,v2,covariance(s.scaled))

    def moments(self,sigma,residual=RESIDUAL):
        q=1-residual
        V=self.v0+q*self.v1+q*q*self.v2+sigma**2*self.error
        return self.center+q*self.signal,V

    def select(self,index):
        assert index[0]==0
        j=np.r_[tuple(np.asarray(index[1:])-1+q*(len(self.days)-1) for q in range(self.nchan))]
        mats=[M[np.ix_(j,j)] for M in (self.v0,self.v1,self.v2,self.error)]
        return Theory(self.days[index],self.nchan,self.center[j],self.signal[:,j],*mats)

    def json(self):
        return {k:v.tolist() if isinstance(v,np.ndarray) else v for k,v in vars(self).items()}

def nuisance(days,nchan):
    delta=np.asarray(days[1:],float)-days[0]
    return np.kron(np.eye(nchan),delta[:,None]/delta[-1])

def precision(V,days,nchan,orthogonal=True):
    # Work in the quotient by one unknown linear trend per modality.
    # A numerical floor only controls almost noise-free degeneracies.
    d=np.sqrt(np.maximum(np.diag(V),1.e-20))
    R=V/np.outer(d,d)
    P=np.linalg.inv(R+1.e-10*np.eye(len(V)))/np.outer(d,d)
    if orthogonal:
        D=nuisance(days,nchan)
        Z=P@D
        P=P-Z@np.linalg.solve(D.T@Z,Z.T)
    return .5*(P+P.T)

def distances(means,P):
    v=means[[0,0,1]]-means[[2,1,2]]
    return np.sqrt(np.maximum(0,(v*(v@P)).sum(1)))

def design_d(m:Theory,sigma,residual=RESIDUAL):
    x,v=m.moments(sigma,residual)
    return distances(x,precision(v,m.days,m.nchan))

@dataclass
class Rule:
    mu:np.ndarray
    V:np.ndarray
    P:np.ndarray
    coef:np.ndarray
    scores0:np.ndarray
    d:np.ndarray
    @classmethod
    def fit(cls,m:Theory,sigma,residual=RESIDUAL,orthogonal=True):
        x,v=m.moments(sigma,residual)
        P=precision(v,m.days,m.nchan,orthogonal)
        w=(x-x[1])@P
        offset=-(w*(x+x[1])).sum(1)/2.
        return Rule(x,v,P,w,offset,distances(x,P))
    def scores(self,results):
        return results@self.coef.T+self.scores0

# Deterministic Plackett integral, substituting rho=sin(theta).
# Three classes involve only a bivariate normal integral per true model.
_nodes,_weights=np.polynomial.legendre.leggauss(64)
def bvn(a,b,r):
    a,b,r=np.broadcast_arrays(np.asarray(a,float),np.asarray(b,float),np.asarray(r,float))
    r=np.clip(r,-1,1)
    theta=np.arcsin(r)/2
    z=theta[...,None]*(1+_nodes)
    arg=-.5*((a-b)[...,None]**2+2*(a*b)[...,None]*(1-np.sin(z)))/np.cos(z)**2
    q=ndtr(a)*ndtr(b)+theta*np.sum(_weights*np.exp(np.minimum(arg,0.)),axis=-1)/(2*pi)
    # Almost collinear cases. Exactly identical hypotheses are handled separately.
    q=np.where(r>=1-1.e-14,ndtr(np.minimum(a,b)),
               np.where(r<=-1+1.e-14,np.maximum(0,ndtr(a)+ndtr(b)-1),q))
    return np.clip(q,0.,1.)

def corners(d):
    ac,ab,bc=np.moveaxis(np.asarray(d),-1,0)
    x=np.stack((ab,ab,ac),-1);y=np.stack((ac,bc,bc),-1);z=np.stack((bc,ac,ab),-1)
    r=np.clip((x*x+y*y-z*z)/np.maximum(2*x*y,1.e-60),-1,1)
    return x,y,r

def reference(d,N=NREF):
    d=np.asarray(d,float)
    effective=d*np.sqrt(N)
    p=ndtr(effective/2)
    auc=ndtr(effective/np.sqrt(2))
    x,y,r=corners(effective)
    prob=bvn(x/2,y/2,r)
    # Require BOTH pairwise rejections AND the largest likelihood. Without
    # a winner constraint, sufficiently separated hypotheses can both reject.
    pwr=bvn(np.minimum(x/2,x-ndtri(.975)),np.minimum(y/2,y-ndtri(.975)),r)
    ties=np.min(d)<1.e-13
    if ties:
        # Exact ties are broken uniformly, no reliable rejection is possible.
        prob=np.ones(3)/3 if np.max(d)<1.e-13 else np.where(
            np.minimum(x,y)<1.e-13,.5*ndtr(np.maximum(x,y)/2),ndtr(np.minimum(x,y)/2))
        pwr=np.zeros(3)
    return dict(ac_accuracy=float(p[0]),ac_auc=float(auc[0]),three_accuracy=float(prob.mean()),
                hand_till_auc=float(np.mean(auc)),worst_recall=float(prob.min()),
                ac_power=float(ndtr(effective[0]-ndtri(.95))) if d[0]>1.e-13 else 0.,
                three_power=float(pwr.min()),
                **{'recall_'+k:float(v) for k,v in zip(CLASSES,prob)})


def need(d,goal,metric):
    """Minimum integer N. Both threshold crossings are checked."""
    d=np.asarray(d,float)
    if metric.startswith('ac_'):
        if d[0]<1.e-13:return inf
        root=2*ndtri(goal) if metric=='ac_accuracy' else ndtri(goal)+ndtri(.95)
        return int(max(1,np.ceil((root/d[0])**2)))
    if d.min()<1.e-13:return inf
    if metric not in ('three_accuracy','three_power','worst_recall'):raise KeyError(metric)
    x,y,r=corners(d)
    z=ndtri(.975) if metric=='three_power' else 0
    fac=1. if z>0 else .5
    def objective(t):
        result=bvn(np.minimum(x*t/2,x*fac*t-z),np.minimum(y*t/2,y*fac*t-z),r)
        return (np.mean(result) if metric=='three_accuracy' else np.min(result))-goal
    upper=(ndtri((1+goal)/2)+z)/(min(d)*fac)+1.
    estimate=brentq(objective,0,upper,xtol=1.e-11,rtol=1.e-14)
    n=max(1,int(np.ceil(estimate**2)))
    for _ in range(10):
        if objective(np.sqrt(n))<0:n+=1
        elif n>1 and objective(np.sqrt(n-1))>=0:n-=1
        else:return n
    raise ArithmeticError((d,goal,metric,n))

def thresholds(m,sigma,N,metric,goal,residual=RESIDUAL):
    """Boundary of the feasible region with a newly calibrated classifier.
    Values below zero label 'unattainable', +infinity is 'no finite ceiling'.
    """
    def f(s,r):
        return reference(design_d(m,s,r),N)[metric]-goal
    if f(1.e-7,residual)<0:max_sigma=-1.
    else:
        hi=max(1,sigma)
        while f(hi,residual)>=0 and hi<1.e5:hi*=2
        max_sigma=inf if hi>=1.e5 else brentq(lambda x:f(x,residual),1.e-7,hi)
    # Verify a single crossing for the residual constraint. When a design is
    # already indistinguishable no positive residual amount is admissible.
    vals=[f(sigma,r) for r in np.linspace(0,1,13)]
    if any(a < -1.e-8 and b>1.e-8 for a,b in zip(vals,vals[1:])):
        raise ValueError(('nonmonotone residual sweep',metric,vals))
    max_r=-1. if vals[0]<0 else brentq(lambda x:f(sigma,x),0,1)
    return max_sigma,max_r

def auc_pos(pos,neg):
    """Mann-Whitney AUROC with half credit for ties."""
    n,m=len(pos),len(neg)
    return (rankdata(np.r_[pos,neg])[:n].sum()-n*(n+1)/2)/(n*m)

def accuracy(scores):
    """Scores have shape (truth, independent trial, model)."""
    scores=np.asarray(scores)
    assert scores.shape[0]==scores.shape[-1]==3
    best=scores==np.max(scores,axis=2,keepdims=True)
    allocation=best/best.sum(axis=2,keepdims=True)
    conf=allocation.mean(axis=1)
    auc=[];correct=[]
    for i,j in PAIRS:
        a=scores[i,:,i]-scores[i,:,j];b=scores[j,:,i]-scores[j,:,j]
        auc.append(auc_pos(a,b))
        correct.append(((a>0).mean()+(b<0).mean()+.5*((a==0).mean()+(b==0).mean()))/2)
    return dict(ac_accuracy=float(correct[0]),ac_auc=float(auc[0]),three_accuracy=float(np.trace(conf)/3),
                hand_till_auc=float(np.mean(auc)),worst_recall=float(conf.diagonal().min()),
                **{'recall_'+k:float(v) for k,v in zip(CLASSES,conf.diagonal())})

def resample_scores(scores,N,draws,seed):
    """Resample subjects (not visits) independently by trial and truth."""
    if N==1:return scores
    n=scores.shape[1];gen=rng(seed,405)
    out=[]
    for x in scores:
        z=np.empty((draws,x.shape[1]))
        batch=max(1,175000//N)
        for i in range(0,draws,batch):
            a=slice(i,min(draws,i+batch))
            j=gen.integers(0,n,(a.stop-i,N),dtype=np.int32)
            z[a]=x[j].mean(1)
        out.append(z)
    return np.stack(out)

def test_power(scores,N,d):
    """Empirical power for directional A-v-C and simultaneous class declarations."""
    delta=np.zeros((3,3))
    for (i,j),v in zip(PAIRS,d):delta[i,j]=delta[j,i]=v
    ok=[]
    for i in range(3):
        others=[j for j in range(3) if j!=i]
        Z=(scores[i,:,i,None]-scores[i][:,others]+.5*delta[i,others]**2)
        Z*=np.sqrt(N)/np.maximum(1.e-15,delta[i,others])
        win=scores[i,:,i,None]>scores[i][:,others]
        ok.append(np.mean(((Z>ndtri(.975)) & win).all(axis=1)))
    A=(scores[0,:,0]-scores[0,:,2]+.5*d[0]**2)*np.sqrt(N)/max(d[0],1.e-15)
    return {'ac_power':float((A>ndtri(.95)).mean()),'three_power':min(ok)}


@dataclass
class Bank:
    """A mixture of A speeds, single B and C templates, fixed before testing.
    All templates use the same nuisance-adjusted reference precision. Prior
    mass is equal between mechanisms, uniform within each mechanism.
    """
    coef:np.ndarray
    offset:np.ndarray
    group:np.ndarray
    @classmethod
    def from_models(cls,models,sigma,residuals=(RESIDUAL,)):
        base=models[0]
        M=np.stack([m.moments(sigma,RESIDUAL)[1] for m in models]).mean(0)
        P=precision(M,base.days,base.nchan)
        means=[];labels=[]
        for r in residuals:
            for j,m in enumerate(models):
                z=m.moments(sigma,r)[0]
                if j==0:
                    means.append(z[2]);labels.append(2)
                means.append(z[0]);labels.append(0)
        ref=base.moments(sigma,RESIDUAL)[0][1]
        means.append(ref);labels.append(1)
        means=np.stack(means)
        coef=(means-ref)@P
        offset=-(coef*(means+ref)).sum(1)/2
        return cls(coef,offset,np.asarray(labels))

    def predict(self,x):
        return x@self.coef.T+self.offset

    def classify(self,values,N):
        return np.stack([logsumexp(N*values[:,:,self.group==k],axis=-1)-np.log((self.group==k).sum())
                         for k in range(3)],axis=-1)

def paired_test(sample,rule,bank,sigma,residual,N,draws,seed):
    """The two algorithms see the exact same resampled patients."""
    obs=sample.noisy(sigma,residual)
    scores=np.concatenate([rule.scores(obs),bank.predict(obs)],axis=-1)
    raw=resample_scores(scores,N,draws,seed)
    fixed=raw[:,:,:3]
    blinded=bank.classify(raw[:,:,3:],N)
    return {**accuracy(fixed),**test_power(fixed,N,rule.d)},accuracy(blinded)

def gaussian_mismatch(rule,m,sigma,residual):
    """Population moments on the two-dimensional frozen score plane.
    Centered on B, coordinates are log-density scores A-B and C-B per
    subject. Valid also for a mean shift or a different test covariance.
    """
    x,v=m.moments(sigma,residual)
    ids=[0,2]
    w=rule.coef[ids]
    return (x@w.T+rule.scores0[ids]),w@v@w.T

def locked_normal(mu,V,N):
    vals=np.stack([mu[:,0],np.zeros(3),mu[:,1]],axis=1)
    T=np.array([[1.,0.],[0.,0.],[0.,1.]])
    recall=[];pairacc=[];auc=[]
    for i in range(3):
        others=[j for j in range(3) if j!=i]
        P=T[i]-T[others]
        Q=P@V@P.T
        s=np.sqrt(np.maximum(np.diag(Q),1.e-50))
        z=(vals[i,i]-vals[i,others])/s*np.sqrt(N)
        recall.append(float(bvn(z[0],z[1],Q[0,1]/np.prod(s))))
    for i,j in PAIRS:
        e=T[i]-T[j]
        sd=np.sqrt(max(e@V@e,1.e-50)/N)
        lo=vals[i,i]-vals[i,j];hi=vals[j,i]-vals[j,j]
        pairacc.append((ndtr(lo/sd)+ndtr(-hi/sd))/2)
        auc.append(ndtr((lo-hi)/(sd*np.sqrt(2))))
    return dict(ac_accuracy=float(pairacc[0]),ac_auc=float(auc[0]),three_accuracy=float(np.mean(recall)),
                hand_till_auc=float(np.mean(auc)),worst_recall=min(recall),
                **{'recall_'+k:v for k,v in zip(CLASSES,recall)})

