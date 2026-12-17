"""Conditional predictions for every pair of omitted studies."""
from trial_tipping import support,numerator
from common import np,pd,save
from pathlib import Path
from scipy.special import roots_legendre
import hashlib,itertools

def logsum(m):
    mx=np.max(m,axis=1)
    return mx+np.log(np.exp(m-mx[:,None]).sum(axis=1))

def power(t,b,u):
    return logsum(t[:,None]*b[None,:]+u[None,:])

def score(ids,s,L,kk,weights,sd,ngrid,air=-335):
    nodes,gauss=roots_legendre(ngrid)
    z=nodes*12;b=z*sd
    lw=np.log(gauss)-z*z/2
    total=np.zeros(len(weights))
    obs=np.flatnonzero((kk==0).all(axis=1)).item()
    parts=[]
    for i,j in itertools.combinations(range(len(ids)),2):
        mass=kk[:,i]+kk[:,j]
        term=np.zeros(len(kk))
        for q in range(mass.min(),mass.max()+1):
            ix=np.flatnonzero(mass==q)
            if not len(ix):continue
            u=weights[ix]; u=u/u.sum()
            held=kk[ix,i]*s[i]+kk[ix,j]*s[j]
            unique,rev=np.unique(held,return_inverse=True)
            if len(unique)==1:
                if q==0:
                    parts.append(dict(sd=sd,left=ids[i],right=ids[j],allocations=1,common=1.,model=1.,gain=0.))
                continue
            other=kk[ix]@s-held
            tr,ind=np.unique(other,return_inverse=True)
            pw=np.bincount(rev,weights=u);tw=np.bincount(ind,weights=u)
            zn=power(b,tr/L,np.log(tw))
            zh=power(b,unique/L,np.log(pw))
            ln=lw-zn
            post=power(tr/L,b,ln)[ind]
            both=power((other+held)/L,b,ln-zh)
            term[ix]=both-post
            if q==0:
                baseline=pw[unique==0].item()
                # Probability of the observed held-out outcome, conditional on its sum.
                parts.append(dict(sd=sd,left=ids[i],right=ids[j],allocations=len(unique),
                         common=baseline,model=baseline*np.exp(term[obs]),gain=term[obs]))
                verify=power(unique/L,b,ln-zh)-logsum(ln[None,:])[0]
                assert abs(pw@np.exp(verify)-1)<1e-10
        total+=term
    assert len(parts)==28
    gap=np.abs(total-total[obs]);gap[obs]=np.inf
    return total,parts,obs,np.min(gap)

def main():
    key=hashlib.sha256(Path("paper/plans/trial_predict_death.tex").read_bytes()).hexdigest()
    assert key=="8bbaf63f828cda205f309911531c44387bc6f8319381021000ab87f7aed57609"
    ids,x,K,W=support()
    _,L=numerator(x,K)
    s=np.array([int(t*L) for t in x])
    w=np.array(W,dtype=float);w=w/w.sum()
    details=[];out=[]
    for sd in (.5,.25,1.):
        old=None
        for n in (112,224,448,896,1792):
            val,p,obs,gap=score(ids,s,L*100,K,w,sd,n)
            diff=np.inf if old is None else np.max(abs(old-val))
            tail=val>=val[obs]
            print(n,sd,val[obs],diff,gap,w[tail].sum(),flush=True)
            if diff<min(1e-7,gap/8) and n>=224:break
            old=val
        assert diff<min(1e-6,gap/4)
        cred=sum(weight for weight,keep in zip(W,tail) if keep)
        point=val[obs]
        details.extend(p)
        out.append(dict(sd=sd,points=n,gain=point,mean_gain=point/28,win=sum(row['gain']>1e-9 for row in p),
                   p=cred/sum(W),mass=str(cred),total=str(sum(W)),allocations=len(W),at_least_as_high=tail.sum(),
                   nearest_gap=gap,grid_difference=diff,null_mean=w@val))
    save(out,'trial_pair');save(details,'trial_pair_detail')
if __name__=="__main__":
    main()

