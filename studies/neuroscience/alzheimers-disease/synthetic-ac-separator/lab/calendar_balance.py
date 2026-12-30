"""Remove arbitrary additive calendar-day shifts and personal trends together."""
from __future__ import annotations
import numpy as np
from . import digital as d
from .calendar_error import sensitivity,TIMES
from .config import Scenario,DIGITAL,HS,rng,write_csv
from .stress import ALL

def add_by_day(idx,values,total):
    return np.stack([np.bincount(idx.ravel(),weights=v.ravel(),minlength=total)
                     for v in values.transpose(2,0,1)],axis=1)

def residual_basis(t,mask):
    U=d.nuisance(t+.5)*mask[:,:,None]
    a,b=np.linalg.eigh(U.transpose(0,2,1)@U)
    assert np.min(a)>1.e-10
    return U@(b/np.sqrt(a[:,None,:]))

def balance(t,mask,index,total,weights):
    """Minimum squared change to each column with both nuisance sets removed."""
    n,m=t.shape
    V=residual_basis(t,mask)
    # Project out personal columns before solving for the common day vector.
    g=np.zeros((n,total,3))
    np.add.at(g,(np.arange(n)[:,None],index),V)
    g=g.transpose(0,2,1).reshape(3*n,total)
    A=np.diag(np.bincount(index[mask],minlength=total).astype(float))-g.T@g
    del g
    target=add_by_day(index,weights,total)
    s,b=np.linalg.eigh(A)
    use=s>1e-10*s.max()
    inv=b[:,use]@((b[:,use].T@target)/s[use,None])
    adj=inv[index]*mask[:,:,None]
    out=weights-adj+V@(V.transpose(0,2,1)@adj)
    assert np.max(abs(out[~mask]),initial=0.)<1.e-9
    assert np.max(abs(add_by_day(index,out,total)))<1.e-7
    assert np.max(abs(V.transpose(0,2,1)@out))<1.e-7
    return out

def exact_covariance(t,w):
    """Include the full exponential covariance of the observed errors."""
    n,m,k=w.shape
    v=np.zeros((n,k))
    prev=np.zeros_like(w)
    for j in range(1,m):
        r=np.exp(-(t[:,j]-t[:,j-1])/d.DECAY)
        v=r[:,None]*(w[:,j-1]+v)
        prev[:,j]=v
    cross=w.transpose(0,2,1)@prev
    return (w.transpose(0,2,1)@w)+d.PROP*(cross+cross.transpose(0,2,1))

def block(seed,spread,sc=Scenario(),n=1000):
    plan=d.repeated(*d.LOCK)
    p=d.people(n,seed,sc)
    e=d.exposure(p,plan,sc)
    v=d.panel(e,d.calendar(plan),'digital')
    perm=np.argsort(v.date,kind='stable')
    t=np.take_along_axis(v.date,perm,axis=1)
    seen=np.take_along_axis(v.seen,perm,axis=1)
    actual=d.templates(e,t)
    predicted=d.templates(d.population(e),t)
    W=sensitivity(t,seen,predicted)
    offset=rng(seed,14731).integers(0,spread,size=(n,1))
    idx=t-d.DAY+1+offset
    q=balance(t,seen,idx,TIMES+spread-1,W)
    mu=actual.transpose(0,2,1)@q
    cov=exact_covariance(t,q)*(DIGITAL*p.variability[:,None,None])**2
    raw=np.take_along_axis(v.base+DIGITAL*v.white,perm,axis=1)
    feature=np.einsum('nt,ntk->nk',raw,q)
    # Deliberately contaminate every calendar date by an arbitrary shared
    # value of order 100 times a unit. Cancellation applies to the group.
    shock=rng(seed,15391).standard_t(4,TIMES+spread-1)*100
    residual=np.einsum('nt,ntk->k',shock[idx],q)/n
    assert max(abs(residual))<1.e-7
    return mu,cov,feature,seen.sum(1),float(np.max(abs(residual)))

def summary(data):
    u,v,f,z=[np.concatenate(col) for col in list(zip(*data))[:4]]
    n=len(u)
    means=np.concatenate([u.mean(0),np.zeros((1,d.K))])
    return means,v.mean(0)/n,f.mean(0),z.mean(),max(x[4] for x in data)


LOCKED=196
N_BLOCKS=20
NPEOPLE=1000*N_BLOCKS
TRIALS=12
DRAWS=4096

def screen():
    rows=[]
    for days in (1,28,56,112,196):
        mu,v,_,_,_=summary([block(153000+i,days) for i in range(3)])
        gram=np.linalg.pinv(v*3000)
        q=mu[:,None,:]-mu[None,:,:]
        dist=np.sqrt(np.maximum(0,((q@gram)*q).sum(-1)))
        vals={**{f'AC_{h:g}':dist[i,-2] for i,h in enumerate(HS)},
              **{f'AB_{h:g}':dist[i,-1] for i,h in enumerate(HS)},'CB':dist[-1,-2]}
        rows.append(dict(start_days=days,n=3000,objective=min(vals.values()),**vals))
    rows.sort(key=lambda t:-t['objective'])
    write_csv('balanced_search',rows)
    return rows[0]['start_days']

def training(days=LOCKED):
    mu,v,_,_,_=summary([block(153100+i,days) for i in range(N_BLOCKS)])
    coef=mu@np.linalg.pinv(v*NPEOPLE,hermitian=True)
    return d.Bank(coef,-.5*(coef*mu).sum(1),np.array([0]*len(HS)+[2,1]))

def check(rule,days,key,count):
    stats=[];direct=[];lows=[];errors=[];coverage=[]
    sc=ALL.get(key,(Scenario(),))[0]
    for j in range(count):
        seed=154000+j*N_BLOCKS
        mu,v,x,m,err=summary([block(seed+i,days,sc) for i in range(N_BLOCKS)])
        g=rng(seed,15450)
        noise=g.normal(size=(DRAWS,d.K))@np.linalg.cholesky(v).T
        stats.append(d.collapse(rule.predict(mu[:,None,:]+noise[None,:,:])))
        direct.append(d.collapse(rule.predict(mu+x)))
        lows.append(d.conditional_bound(mu,v,rule)[0])
        errors.append(err)
        coverage.append(m)
        if j%4==3:print('Calendar balance',days,key,j+1,'/',count,flush=True)
    dist=np.concatenate(stats,axis=1)
    raw=np.stack(direct,axis=1)
    lb=np.stack(lows)
    rows=[]
    for i,h in enumerate(HS):
        idx=[i,d.K,d.K-1]
        a=d.accuracy(dist[idx])
        empirical=d.accuracy(raw[idx])
        rows.append(dict(start_days=days,scenario=key,N=NPEOPLE,groups=count,conditional_draws=DRAWS,
              h_days=h,mean_visits=np.mean(coverage),maximum_shift_residual=max(errors),
              **a,min_conditional_bound=lb[:,idx].min(),raw_three=empirical['three_accuracy']))
    print(days,key,'min AC, three, class, bound',*[round(float(min(x[k] for x in rows)),5) for k in
            ('ac_accuracy','three_accuracy','worst_recall','min_conditional_bound')],flush=True)
    return rows

def run():
    from .config import write_json
    assert screen()==LOCKED
    rule=training()
    write_json('balanced_rule',dict(coef=rule.coef,offset=rule.offset,group=rule.group))
    rows=check(rule,LOCKED,'reference',TRIALS)
    rows+=check(rule,LOCKED,'joint',TRIALS)
    # A separate matched calibration for the aligned-start control.
    rows+=check(training(1),1,'reference',4)
    write_csv('balanced_confirmation',rows)

if __name__=='__main__':run()
