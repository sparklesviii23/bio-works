"""Prediction of held-out single-cell panel counts. See paper/plans/counts.tex."""
from common import np,pd,stats,S,PR,save
from pathlib import Path
import hashlib
from scipy.special import betainc,betaincc,gammaln
from scipy.linalg import solve
from scipy.optimize import minimize

PLAN="e5f3e840397b6c4ca3d2325296d9b5d9654d0d9d101a57eed0a10e0f93c630c7"
EDGE=np.r_[0.,2**np.arange(-15.,-4.9,.5),1.]
WIDTH=np.diff(EDGE)
K=len(WIDTH)
def matrix(y,n):
    """Average of the binomial mass over each bin. Select the stable tail."""
    a=(1+y)[:,None]
    b=(1+n-y)[:,None]
    L=betainc(a,b,EDGE)
    H=betaincc(a,b,EDGE)
    P=np.where(L[:,:-1]<.5,np.diff(L),-np.diff(H))
    assert np.min(P)>=-1.e-13
    P=np.maximum(P,0.)/((1+n[:,None])*WIDTH)
    assert np.allclose((P@WIDTH)*(1+n),1.,rtol=1.e-11,atol=1.e-12)
    return P

def reduced(y,n):
    # For each target depth average over subsampling without replacement.
    # Normalize in log space before summing. The index ranges include all possible successes.
    levels=500*2**np.floor(np.log2(n/500.)).astype(int)
    accum={}
    for d in np.unique(levels):
        inds=levels==d
        N=n[inds,None];Y=y[inds,None]
        total=np.zeros(Y.max()+1)
        for start in range(0,len(N),1000):
            a=slice(start,start+1000)
            yy=Y[a];nn=N[a]
            xx=np.arange(yy.max()+1)[None,:]
            prob=stats.hypergeom.pmf(xx,nn,yy,d)
            assert np.max(abs(prob.sum(axis=1)-1.))<1.e-8
            total[:prob.shape[1]]+=prob.sum(axis=0)
        for j in np.flatnonzero(total>0):accum[(int(d),int(j))]=total[j]/len(n)
    assert abs(sum(accum.values())-1)<1.e-9
    return accum

def constraints(mode):
    # Restrict mass by density order. The rows of D express nonnegative differences.
    if mode is None:return np.eye(K)
    base=np.diag(1./WIDTH)
    D=np.vstack([base[0],np.diff(base,axis=0)[:mode],-np.diff(base,axis=0)[mode:],base[-1]])
    D=D/np.max(abs(D),axis=1)[:,None]
    return D

def rays(mode):
    # Every feasible histogram is a mixture of intervals containing the mode.
    if mode is None:return np.eye(K)
    ids=np.arange(K)
    h=np.array([WIDTH*((ids>=i)&(ids<=j)) for i in range(mode+1) for j in range(mode,K)])
    return h/h.sum(axis=1,keepdims=True)
MODELS=[(m,constraints(m),rays(m)) for m in [None]+list(range(K))]

def optimize(A,f,D,Q,goal=5.e-7):
    """Log barrier path. No mass constraint is necessary for the penalized objective.
    Its unconstrained minimizer for any density ordering has sum 1+m*tau.
    Use an independent upper bound from the convex hull of uniform intervals."""
    v=Q.mean(axis=0)
    assert np.min(D@v)>0
    m=D.shape[0]
    nit=0
    # maximize f log(A v) - sum(v) + tau sum(log(D v))
    for tau in [1.e-2,1.e-3,1.e-4,1.e-5,1.e-6,1.e-7,1.e-8,1.e-9,1.e-10]:
        for _ in range(60):
            nit+=1
            L=A@v
            t=D@v
            g=1-A.T@(f/L)-tau*(D.T@(1/t))
            H=A.T@((f/L**2)[:,None]*A)+tau*D.T@((1/t**2)[:,None]*D)
            z=np.sqrt(H.diagonal())
            B=H/z[None,:]/z[:,None]
            try:
                du=np.linalg.solve(B,-g/z)/z
            except np.linalg.LinAlgError:
                du=np.linalg.lstsq(B,-g/z,rcond=1.e-14)[0]/z
            decrease=-du@g
            if decrease<max(2.e-15,tau*1.e-6):break
            dx=(D@du)/t
            dy=(A@du)/L
            a=min(1.,-.995/dx.min()) if dx.min()<0 else 1.
            for j in range(32):
                if (f@np.log1p(a*dy)+tau*np.log1p(a*dx).sum()-a*du.sum())>=.05*a*decrease:break
                a*=.5
            v+=a*du
        w=v/v.sum()
        mlik=A@w
        assert np.min(D@w)>=-2.e-14
        gap=np.max(Q@(A.T@(f/mlik)))-1.
        if gap<goal:break
    return w, f@np.log(mlik),gap,nit

def fit(A,f):
    good=f>0
    A=A[good];f=f[good];f=f/f.sum()
    # Row scaling gives the same optimum and keeps small binomial probabilities safe.
    scale=A.max(axis=1)
    A=A/scale[:,None]
    results=[]
    for mode,D,Q in MODELS:
        w,val,gap,nit=optimize(A,f,D,Q)
        results.append((val,mode,w,gap,nit))
    single=max(results[1:],key=lambda t:t[0])
    flex=results[0]
    maxgap=max(t[3] for t in results)
    assert maxgap<5.e-6 and flex[0]>=single[0]-maxgap and maxgap>=-1.e-12,(maxgap,flex[0],single[0])
    return single,flex,maxgap,sum(t[-1] for t in results)

def build_groups():
    c=pd.read_csv(PR/'uni/data/cells.csv.gz')
    c['count']=c[S].sum(axis=1)
    out={}
    for (study,cell,i),part in c.groupby(['study','type','id']):
        if len(part)<50 or part['count'].sum()<=0:continue
        y,n=part['count'].to_numpy(),part.total.to_numpy()
        assert np.all(n>=500) and np.all(y<=n) and np.all(n%1==0) and np.all(y%1==0)
        out.setdefault((study,cell),[]).append((y.astype(int),n.astype(int)))
    assert sum(map(len,out.values()))==47
    return {k:v for k,v in out.items() if len(v)>=3}

def evaluate(study,cell,groups):
    a=[reduced(y,n) for y,n in groups]
    bins=sorted(set(k for d in a for k in d))
    N,Y=np.array(bins).T
    A=matrix(Y,N)
    F=np.array([[d.get(k,0) for k in bins] for d in a])
    rows=[]
    for held,(y,n) in enumerate(groups):
        train=np.mean(np.delete(F,held,0),axis=0)
        single,flex,maxgap,nit=fit(A,train)
        D=matrix(y,n)
        test=F[held]
        W=np.stack([single[2],flex[2]],axis=1)
        unthinned=np.log(D@W).mean(axis=0)
        thinned=test@np.log(A@W)
        # Detection calibration is a separate count diagnostic.
        obs=(y==0).mean()
        zero=matrix(y*0,n).mean(axis=0)@W
        rows.append(dict(study=study,cell=cell,omitted=held+1,folds=len(groups),n=len(y),train_gain=flex[0]-single[0],mode_bin=single[1],max_gap=maxgap,iterations=nit,log_single=unthinned[0],log_free=unthinned[1],gain=unthinned[1]-unthinned[0],reduced_gain=thinned[1]-thinned[0],obs_zero=obs,single_zero=zero[0],free_zero=zero[1]))
    return rows

if __name__=='__main__':
    assert hashlib.sha256(Path('paper/plans/counts.tex').read_bytes()).hexdigest()==PLAN
    allrows=[]
    for (study,cell),g in build_groups().items():
        rows=evaluate(study,cell,g)
        allrows+=rows
        print(study,cell,len(rows),pd.DataFrame(rows).gain.mean(),max(x['max_gap'] for x in rows),flush=True)
    p=pd.DataFrame(allrows)
    assert len(p)==45
    save(p,'count_prediction')
    blocks=p.groupby(['study','cell']).agg(n=('gain','size'),cells=('n','sum'),gain=('gain','mean'),median=('gain','median'),positive=('gain',lambda x:(x>0).sum()),reduced_gain=('reduced_gain','mean'),train_gain=('train_gain','mean'),max_gap=('max_gap','max')).reset_index()
    save(blocks,'count_prediction_blocks')
    print('overall',p.gain.mean(),p.gain.median(),(p.gain>0).sum(),p.reduced_gain.mean(),blocks.gain.mean(),p.n.sum(),flush=True)
