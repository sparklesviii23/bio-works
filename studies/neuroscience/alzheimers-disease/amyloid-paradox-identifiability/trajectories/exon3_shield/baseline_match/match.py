"""[INFERRED BOUND] Baseline sensitivity analysis with unlinked activity arms."""
from pathlib import Path
import sys
sys.dont_write_bytecode=True
from itertools import permutations,combinations,product
import numpy as np
import pandas as pd
from scipy import stats
from scipy.optimize import brentq
from tau_model import A,C,EA,EC,FORMS,DATA,OUT,BOUND,H,NULL,save,fit,mapping

F1,F2=4,5
X=C[F1]-C[F2]
Y=A[F2]-A[F1]
NAMES=FORMS[4:6]
symbols=pd.read_csv(DATA/'symbols.csv')
def points(form,panel):
    return symbols.loc[(symbols.form==form)&(symbols.panel==panel),'value'].to_numpy()

def welch(d,terms):
    v=np.asarray(terms)**2
    se=v.sum()**.5
    df=3*v.sum()**2/(v@v)
    half=stats.t.ppf(.975,df)*se
    return dict(estimate=d,se=se,df=df,low=d-half,high=d+half,p2=2*stats.t.sf(abs(d)/se,df))

def adjusted(beta):
    # Exposed slopes relative to untreated activity, with a possible residual form effect.
    return welch(Y+beta*X,np.r_[EA[4:6],beta*EC[4:6]])

def sensitivity():
    threshold=brentq(lambda b:adjusted(b)['low'],0,1)
    save('slope_summary',[dict(control_gap=X,exposed_reverse_gap=Y,loss_gap=Y+X,
                               point_zero_slope=-Y/X,lower_zero_slope=threshold,
                               slope_for_5pp=(5-Y)/X)],BOUND)
    save('slopes',[dict(beta=b,**adjusted(b)) for b in np.linspace(-1.5,1.5,601)],BOUND)
    save('contrasts',[dict(contrast='control',**welch(X,EC[4:6])),
                       *[dict(contrast=f'beta_{b}',**adjusted(b)) for b in [-Y/X,-.5,0,.25,.5,.75,1]]],BOUND)
    # Unknown arm covariance, no covariance assumed between isoforms.
    cov=[]
    for b,rho,inflation in product([0.,.25,.5,1.],[-.5,0.,.5],[1.,2.]):
        se=np.sqrt(((EA[4:6]**2+(b*EC[4:6])**2-2*b*rho*EA[4:6]*EC[4:6])*inflation).sum())
        cov.append(dict(beta=b,rho=rho,variance_factor=inflation,se=se,gap=Y+b*X))
    save('covariance',cov,BOUND)

def exposure():
    a,b=[points(n,'5C') for n in NAMES]
    stack=np.r_[a,b]
    dif=b.mean()-a.mean()
    tests=[]
    for ix in combinations(range(8),4):
        subset=np.zeros(8,bool);subset[list(ix)]=True
        d=stack[subset].mean()-stack[~subset].mean()
        tests.append(dict(allocation='-'.join(map(str,ix)),gap=d,extreme=abs(d)>=abs(dif)-1e-10))
    save('label_test',tests,BOUND)
    keep=[]
    for i,j in product([-1,0,1,2,3],repeat=2):
        ca=np.delete(a,i) if i>=0 else a
        cb=np.delete(b,j) if j>=0 else b
        keep.append(dict(omit1=i,omit2=j,omitted_1N_value=a[i] if i>=0 else np.nan,
                         omitted_2N_value=b[j] if j>=0 else np.nan,gap=cb.mean()-ca.mean()))
    save('leverage',keep,BOUND)
    save('exposed_summary',[dict(gap=dif,lower_1N_comparisons=int((a[:,None]<b).sum()),
                            total_comparisons=len(a)*len(b),p_perm=np.mean([t['extreme'] for t in tests]),
                            p_welch=stats.ttest_ind(a,b,equal_var=False).pvalue)],BOUND)
    # Negative controls for generic baseline convergence using other, biologically different groups.
    rows=[]
    for i in [F1,F2]:
        for j in [0,1,2,3,6,7]:
            rows.append(dict(focal=FORMS[i],comparison=FORMS[j],C_difference=C[i]-C[j],
                             A_difference=A[i]-A[j],**welch(C[i]-C[j]-A[i]+A[j],
                                                          [EC[i],EC[j],EA[i],EA[j]])))
    save('neighbors',rows,BOUND)

def weights(x,t):
    """Minimum squared weights for a nonnegative exact match to the control mean t."""
    x=np.asarray(x);n=len(x)
    if t<min(x)-1.e-10 or t>max(x)+1.e-10:
        return None
    best=None
    for m in range(2,n+1):
        for subset in combinations(range(n),m):
            i=list(subset);z=x[i]-np.mean(x[i])
            w=np.zeros(n);w[i]=1/m+z*(t-np.mean(x[i]))/(z@z)
            if np.min(w)>=-1e-10 and (best is None or w@w<best@best):
                best=w
    if best is None:
        raise ValueError('No feasible control weights')
    return best

def extremes(x,t):
    """Enumerate vertices of the balancing polytope to bound each linear objective."""
    for i,j in combinations(range(len(x)),2):
        w=np.zeros(len(x));w[i]=(x[j]-t)/(x[j]-x[i]);w[j]=1.-w[i]
        if min(w)>=-1.e-10:
            yield w

def proxies():
    # The control symbols are NOT measured pre-exposure values. Linkage is hypothetical.
    c1,c2=[points(n,'5B') for n in NAMES]
    a1,a2=[points(n,'5C') for n in NAMES]
    orders=np.array(list(permutations(range(4))))
    aa=a1[orders];bb=a2[orders]
    out=[];details=[];links=[];witness=[];matched_weights=[]
    for target in np.arange(57,64.1,.25):
        w1=weights(c1,target)
        for omit in range(5):
            x2=np.delete(c2,omit)
            w2=weights(x2,target)
            if w2 is None:
                continue
            for name,xx,ww in [('1N4R',c1,w1),('2N4R',x2,w2)]:
                for cx,weight in zip(xx,ww):
                    matched_weights.append(dict(target=target,omitted_2N=c2[omit],form=name,control=cx,weight=weight))
            # All possible one-to-one maps of each set of four outcomes to four control proxies.
            grid=(bb@w2)[None,:]-(aa@w1)[:,None]
            v1=np.array(list(extremes(c1,target)));v2=np.array(list(extremes(x2,target)))
            obj1=v1@aa.T;obj2=v2@bb.T
            meta=dict(target=target,omitted_2N=c2[omit],n_links=grid.size,
                      ess1=1/(w1@w1),ess2=1/(w2@w2))
            details.append(dict(**meta,min_gap=grid.min(),max_gap=grid.max(),
                          any_weights_min=obj2.min()-obj1.max(),any_weights_max=obj2.max()-obj1.min()))
            if target in (59.,59.5,60.):
                for i,j in np.ndindex(grid.shape):
                    links.append(dict(target=target,omitted_2N=c2[omit],map1='-'.join(map(str,orders[i])),
                                      map2='-'.join(map(str,orders[j])),gap=grid[i,j]))
                for sign,fn1,fn2 in [('minimum',np.argmax,np.argmin),('maximum',np.argmin,np.argmax)]:
                    k,i=np.unravel_index(fn1(obj1),obj1.shape);l,j=np.unravel_index(fn2(obj2),obj2.shape)
                    for name,xx,yy,ww in [('1N4R',c1,aa[i],v1[k]),('2N4R',x2,bb[j],v2[l])]:
                        for cx,ax,w in zip(xx,yy,ww):
                            witness.append(dict(target=target,omitted_2N=c2[omit],case=sign,form=name,
                                                hypothetical_proxy=cx,assigned_outcome=ax,weight=w,
                                                contrast=obj2[l,j]-obj1[k,i]))
    z=save('proxy_details',details)
    save('hypothetical_links',links)
    save('extreme_examples',witness)
    save('control_weights',matched_weights)
    for t,g in z.groupby('target'):
        out.append(dict(target=t,feasible_omissions=len(g),proposed_links=g.n_links.sum(),
                        min_ess=min(g.ess1.min(),g.ess2.min()),min_gap=g.min_gap.min(),max_gap=g.max_gap.max(),
                        unrestricted_low=g.any_weights_min.min(),unrestricted_high=g.any_weights_max.max()))
    save('proxy_ranges',out)

def simulator():
    out=[]
    for rule,idx in [('all',np.arange(8)),('WT_rescues',np.arange(7)),('rescues',np.arange(6))]:
        for hold in [False,True]:
            train=np.setdiff1d(idx,[4,5]) if hold else idx
            for name in H+NULL+['shared','sorting_only','gate_sorting']:
                f=fit(name,idx=train)
                m,q,_=mapping(name,f['g'],f['k'],f['s'])
                for target in [57.,59.,60.,63.]:
                    equal=m*target+q
                    obs_adjusted=A+m*(target-C)
                    out.append(dict(rule=rule,held_pair=hold,model=name,n_fit=len(train),
                                target=target,score=f['rss'],gate=f['s'],beta1=m[4],beta2=m[5],
                                simulated_gap=equal[5]-equal[4],
                                standardized_observed_gap=obs_adjusted[5]-obs_adjusted[4]))
    save('simulator',out)

def slope_search(c,a,ind,slopes):
    """Vectorized profile with a separately fitted latent control for each training group."""
    c,a=np.atleast_2d(c)[:,ind],np.atleast_2d(a)[:,ind]
    best=np.full(len(c),np.inf);out=np.zeros(len(c))
    for b in slopes:
        v=EA[ind]**2+b*b*EC[ind]**2
        y=a-b*c;alpha=(y/v).sum(1)/(1/v).sum()
        score=((y-alpha[:,None])**2/v).sum(1)
        improve=score<best
        out[improve]=b;best[improve]=score[improve]
    return out,best

def heldout_resampling(law):
    # Uncertainty propagation conditional on the published means and reported SEMs.
    rng=np.random.default_rng(20251214)
    draws=10000
    c=rng.normal(C,EC,(draws,8));a=rng.normal(A,EA,(draws,8))
    if law=='t3':
        # Heavy-tailed sensitivity for four independent repeats per arm.
        a=A+EA*rng.standard_t(3,(draws,8))
        c=C+EC*rng.standard_t(3,(draws,8))
    # Draw row 0 is separate, providing the unperturbed estimate.
    c=np.vstack([C,c]);a=np.vstack([A,a])
    rows=[]
    for rule,ind in [('other_four',[0,1,2,3]),('plus_WT',[0,1,2,3,6]),('plus_WT_KO',[0,1,2,3,6,7])]:
        beta,_=slope_search(c,a,ind,np.linspace(0,1,201))
        adj=a[:,5]-a[:,4]+beta*(c[:,4]-c[:,5])
        rows.append(dict(training=rule,law=law,draws=draws,beta=beta[0],gap=adj[0],
                         frac_flat=np.mean(beta[1:]==0),frac_unit=np.mean(beta[1:]==1),
                         low=np.quantile(adj[1:],.025),median=np.median(adj[1:]),high=np.quantile(adj[1:],.975)))
    return rows

def run():
    sensitivity()
    exposure()
    proxies()
    simulator()
    save('heldout_uncertainty',heldout_resampling('normal')+heldout_resampling('t3'))
if __name__=='__main__':
    run()
