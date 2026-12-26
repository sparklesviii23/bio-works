"""Sharp rank comparisons under independent intervals for coupling corrections."""
from imaging import cohorts
from common import np, pd, save
from scipy.optimize import linprog
from scipy.sparse import coo_matrix,vstack
from itertools import combinations,permutations
from functools import lru_cache


@lru_cache(None)
def constraints(n):
    J,K=np.triu_indices(n,1)
    pairs={(i,j):p for p,(i,j) in enumerate(zip(J,K))}
    row=[]; col=[]; val=[]
    for r,(i,j,k) in enumerate(combinations(range(n),3)):
        for t,sign in [((i,j),1),((j,k),1),((i,k),-1)]:
            row.append(r)
            col.append(pairs[t])
            val.append(sign)
    A=coo_matrix((val,(row,col)),shape=(r+1,len(J)),dtype=np.int64).tocsr()
    return J,K,vstack([A,-A]).tocsr(), np.r_[np.ones(A.shape[0],np.int64),np.zeros(A.shape[0],np.int64)]


def solve(lo,hi,sign):
    n=len(lo)
    I,J,A,b=constraints(n)
    # x_ij = 1 if i is above j in the new order. Strict order is required.
    l=(lo[I]>=hi[J]).astype(np.int64)
    u=1-(hi[I]<=lo[J]).astype(np.int64)
    assert (l<=u).all()
    c=np.full(len(l),sign,dtype=np.int64)
    dual=[]
    def visit(l,u):
        # LP relaxation with an integer lower-bound certificate, including
        # reduced-cost remainder on box constraints. For an infeasible node the
        # parent solution always permits at least one branch.
        R=linprog(c,A_ub=A,b_ub=b,bounds=np.c_[l,u],method='highs-ds')
        assert R.success
        den=1000000
        y=np.rint(np.minimum(R.ineqlin.marginals,0)*den).astype(np.int64)
        residual=c*den-A.T@y
        num=int(y@b+np.minimum(l*residual,u*residual).sum())
        lower=-((-num)//den)
        dual.append(lower)
        if max(abs(R.x-R.x.round()))<1e-8:
            w=R.x.round().astype(np.int64)
            assert lower==int(w@c) and (A@w<=b).all() and (w>=l).all() and (w<=u).all()
            return w
        # A non-integral comparison is between two incomparable elements.
        # Either orientation extends the existing partial order.
        p=np.argmax(abs(R.x-R.x.round()))
        v=u.copy();v[p]=0
        a=visit(l,v)
        if a@c==lower:return a
        z=l.copy();z[p]=1
        d=visit(z,u)
        return a if a@c<d@c else d
    w=visit(l,u)
    M=np.zeros((n,n),int)
    M[I,J]=w
    M[J,I]=1-w
    rank=M.sum(axis=1)
    order=np.argsort(rank)
    assert np.array_equal(rank[order],np.arange(n))
    # Verify a realization with a strict positive separation.
    lsort,hsort=lo[order],hi[order]
    gap=hsort[None,:]-lsort[:,None]
    ii,jj=np.triu_indices(n,1)
    eps=(gap[ii,jj]/(jj-ii)).min()*.25
    assert eps>0
    z=np.maximum.accumulate(lsort-np.arange(n)*eps)+np.arange(n)*eps
    assert (np.diff(z)>0).all() and (z>=lsort-1e-11).all() and (z<=hsort+1e-11).all()
    return int(w.sum()),len(dual)


def results(x,rmax,vlow,vhigh):
    n=len(x)
    lower=(1-rmax)/(1-vlow)
    upper=1/(1-vhigh)
    a=x*lower;b=x*upper
    i,j=np.triu_indices(n,1)
    margin=np.minimum(abs(a[i]-b[j]),abs(b[i]-a[j])).min()
    assert margin>1e-10
    base=(x[i]>x[j]).sum()
    assert not (x[i]==x[j]).any()
    low,ns=solve(a,b,1)
    high,nt=solve(a,b,-1)
    assert low<=base<=high
    q=max(x[i]/x[j])
    return dict(n=n,pairs=len(i),rmax=rmax,vlow=vlow,vhigh=vhigh,multiplier_min=lower,multiplier_max=upper,observed=base,mandatory=int((a[i]>=b[j]).sum()),possible=int((b[i]>a[j]).sum()),sharp_min=low,sharp_max=high,dual_nodes=ns+nt,min_margin=margin,spread_for_exact_order=q,symmetric_limit=np.sqrt(q))


def run():
    _,d=cohorts()
    d=d.dropna(subset=['ratio','sv_esv']).sort_values('ratio')
    assert d.ratio.is_unique
    geometric=(d.cmrirvedv-d.cmrirvesv)/d.cmrirvesv
    err=abs(d.cmrirvedv-d.cmrirvesv-d.cmrirvsv)
    rows=[]
    for nm,x in [('reported',d.sv_esv),('geometric',geometric),('reported_consistent',d.sv_esv[err<=2]),('geometric_consistent',geometric[err<=2])]:
        for spec in [(0,0,0),(.1,0,0),(.2,0,0),(0,-.1,.1),(.2,-.1,.1),(.4,-.25,.25),(.4,-.25,.5)]:
            v=results(x.to_numpy(),*spec)
            rows.append(dict(group=nm,**v))
    save(rows,'coupling_order')
    # Full enumeration at seven observations. Include irregular intervals
    # to check the ordering formulation independently.
    n=7
    z=np.array(list(permutations(range(n))))
    i,j=np.triu_indices(n,1)
    inv=(z[:,i]>z[:,j]).sum(axis=1)
    rng=np.random.default_rng(43392)
    rows=[]
    for k in range(20):
        a=rng.uniform(-1,1,n);b=a+rng.uniform(.1,2,n)
        possible=(np.maximum.accumulate(a[z],axis=1)<b[z]).all(axis=1)
        low,_=solve(a,b,1)
        high,_=solve(a,b,-1)
        assert low==inv[possible].min() and high==inv[possible].max()
        rows.append(dict(trial=k,total=len(z),possible=int(possible.sum()),minimum=low,maximum=high))
    save(rows,'coupling_order_test')


if __name__=='__main__':run()
