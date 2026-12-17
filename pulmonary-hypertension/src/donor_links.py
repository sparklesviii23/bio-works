"""Minimum changes in hypothetical links that can pass a rank target. No identities exported."""
from fractions import Fraction as Q
from math import isqrt,ceil
from itertools import combinations
from scipy.optimize import linear_sum_assignment
from scipy.stats import rankdata
from common import np,pd,save
from gtex import values,score


def certify(L,p):
    # For D_ij = L_i,p(j)-L_i,p(i), find v_j-v_i >= D_ij over all i,j.
    n=len(p)
    s=L[:,p];d=s-np.diag(s)[:,None]
    v=np.zeros(n,dtype=np.int64)
    for k in range(n):
        t=np.max(v[:,None]+d,axis=0)
        if np.array_equal(t,v):break
        v=t
    assert (v[None,:]-v[:,None]>=d).all()
    return int(np.trace(s)),k+1,v[None,:]-v[:,None]-d


class Plan:
    def __init__(self,z,group,direction):
        self.n=len(group)
        ranks=np.rint(rankdata(z,axis=1)*2-self.n-1).astype(np.int64)
        self.x,self.y=ranks
        self.sign=direction
        self.observed=int(self.x@self.y)
        self.S=int(self.x@self.x)*int(self.y@self.y)
        self.legal=group[:,None]==group[None,:]
        self.matrix=direction*self.x[:,None]*(self.y[None,:]-self.y[:,None])
        self.identity=np.arange(self.n)
        self.allowed=(~np.eye(self.n,dtype=bool))
        self.searches=0
        self.last=()
    def assign(self,penalty,legal=None,verify=False):
        self.searches+=1
        g=self.matrix*penalty.denominator-self.allowed.astype(np.int64)*penalty.numerator
        ok=self.legal if legal is None else legal
        g[~ok]=-10**13
        x,p=linear_sum_assignment(g,maximize=True)
        if not ok[x,p].all():return None
        h=int(np.count_nonzero(x!=p));v=int(self.matrix[x,p].sum())
        if verify:
            val,n,self.reduced=certify(g,p)
            assert v*penalty.denominator-h*penalty.numerator==val
            self.last=penalty,val,n
        return h,v,p
    def objective(self,p):
        assert np.all(self.legal[self.identity,p]) and np.all(np.sort(p)==self.identity)
        return int(self.matrix[self.identity,p].sum()),int(np.count_nonzero(self.identity!=p))
    def threshold(self,target):
        h=isqrt((target.numerator**2*self.S)//target.denominator**2)
        h+=int(h*h*target.denominator**2<target.numerator**2*self.S)
        assert self.sign==1 or target==0
        return h-self.observed*self.sign
    def delete(self,p,step):
        # Re-optimize by sorting on each selected subpopulation after a deletion.
        best=(-1,None)
        subset=np.flatnonzero(p!=self.identity)
        if step==0:return self.objective(p)[0],p
        if step>len(subset) or step>3:return best
        if step==3 and len(subset)>52:return best
        for drop in combinations(subset,step):
            v=self.identity.copy()
            keep=np.setdiff1d(subset,drop)
            while len(keep):
                u=self.legal[keep[0],keep]
                idx=keep[u];keep=keep[~u]
                v[idx[self.x[idx].argsort()]]=idx[(self.sign*self.y[idx]).argsort()]
            val,sz=self.objective(v)
            if val>best[0]:best=val,v
        return best
    def edge(self,target):
        need=self.threshold(target)
        assert need>0
        low=(0,0,self.identity)
        high=self.assign(Q(0),verify=True)
        if high[1]<need:
            return dict(status="impossible",best_rho=(self.observed+self.sign*high[1])/self.S**.5,
                        searches=self.searches,certified_gain=high[1],required_gain=need)
        for k in range(self.n):
            slope=Q(high[1]-low[1],high[0]-low[0])
            m,v,p=self.assign(slope)
            gap=v-slope*m-(low[1]-slope*low[0])
            assert gap>=0
            if gap==0:break
            if v<need:low=m,v,p
            else:high=m,v,p
        assert gap==0
        certified=self.assign(slope,verify=True)
        bound=ceil(Q(need-low[1],slope)+low[0])
        base=Q(self.last[1],slope.denominator)
        assert base+(bound-1)*slope<need
        for h in range(bound,high[0]+1):
            v,p=self.delete(high[2],high[0]-h)
            if v>=need:
                gain,changed=self.objective(p)
                assert gain==v and changed==h
                break
        assert gain>=need
        lower0=bound;slack=None;cap=None
        if h>bound:
            assert h==bound+1 and bound%2
            budget=int((base+slope*bound-need)*slope.denominator)
            slack,cap=odd_cycle(self,certified,slope,budget)
            if slack>budget:
                bound+=1
        return dict(relaxation=lower0,parity_limit=slack,parity_budget=cap,status="sharp" if bound==h else "gap",lower=bound,upper=h,
            below_upper_bound=str(base+(lower0-1)*slope),slope=str(slope),max_at_penalty=str(base),required_gain=need,
            certified_gain=gain,best_rho=(self.observed+self.sign*gain)/self.S**.5,
            left_size=low[0],right_size=high[0],searches=self.searches)


def odd_cycle(plan,solution,penalty,limit):
    from scipy.sparse import csr_matrix
    from scipy.sparse.csgraph import connected_components
    m,_,p=solution
    assert m%2==0
    z=plan.reduced
    assert z.min()>=0 and 0<=limit<10**13
    mobile=p!=plan.identity
    change=(p[None,:]!=plan.identity[:,None])^mobile[:,None]
    legal=plan.legal[:,p]&(z<=limit)
    n,comp=connected_components(csr_matrix(legal),directed=True,connection="strong")
    bound=limit+1
    for j in np.flatnonzero(np.bincount(comp)>=2):
        ii=np.flatnonzero(comp==j)
        sel=np.ix_(ii,ii)
        good=legal[sel]
        odd=change[sel]
        if not (good&odd).any():continue
        loss=z[sel]
        a=np.where(good&~odd,loss,bound)
        b=np.where(good&odd,loss,bound)
        for k in range(len(ii)):
            col=a[:,k,None].copy()
            row=a[None,k,:].copy()
            q=b[:,k,None].copy()
            s=b[None,k,:].copy()
            np.minimum(a,col+row,out=a)
            np.minimum(a,q+s,out=a)
            np.minimum(b,col+s,out=b)
            np.minimum(b,q+row,out=b)
        bound=min(bound,int(np.diag(b).min()))
    return bound,limit

def exhaustive():
    from itertools import permutations
    rng=np.random.default_rng(4130)
    out=[]
    for n in range(3,9):
        pool=np.array(list(permutations(range(n))))
        counts=(pool!=np.arange(n)).sum(1)
        for rep in range(20):
            z=rng.integers(0,n+2,size=(2,n));cost=Q(int(rng.integers(0,4*n)),int(rng.integers(1,8)))
            group=rng.integers(0,1+(rep%2),size=n)
            plan=Plan(z,group,1 if rep%3 else -1)
            opt=plan.assign(cost,verify=True)
            allow=plan.legal[np.arange(n),pool].all(1)
            scores=plan.matrix[np.arange(n),pool].sum(1)*cost.denominator-counts*cost.numerator
            top=int(scores[allow].max())
            assert plan.last[1]==top
            if opt[0]%2:continue
            odd=scores[allow&(counts%2==1)]
            for limit in [1000000,int(rng.integers(1,n*n))]:
                bound,_=odd_cycle(plan,opt,cost,limit)
                expected=min(limit+1,top-int(odd.max())) if len(odd) else limit+1
                assert bound==expected,(n,rep,bound,expected)
                out.append(dict(n=n,rep=rep,allowed=int(allow.sum()),limit=limit,
                    exact_clipped=expected,algorithm=bound))
    save(out,"gtex_parity_check")

def run():
    _,c,genes,idx,a,x=values()
    pairs={"seven":score(x[:7]),"matrix":score(x[2:5]),"erythroid":score(x[10:14]),"XIST":x[17]}
    out=[]
    for tag,group in [("any",np.zeros(len(c))),("site and sex",c.groupby(["SMCENTER0","SEX"]).ngroup().to_numpy()),
                     ("site sex age",c.groupby(["SMCENTER0","SEX","AGE"]).ngroup().to_numpy())]:
        for name,v in pairs.items():
            for value in (["0","0.25","0.50"] if name in ("seven","matrix") else ["0"]):
                plan=Plan(v,group,-1 if value=="0" else 1)
                target=Q(value)
                row=plan.edge(target)
                print(tag,name,value,row["status"],row.get("lower"),row.get("upper"),flush=True)
                out.append(dict(panel=name,restriction=tag,boundary=value,n=plan.n,observed=plan.observed/plan.S**.5,
                                rank_dot=plan.observed,squared_scale=plan.S,**row))
    assert not any(v["status"]=="gap" for v in out)
    save(out,"gtex_link_changes")
    exhaustive()


if __name__=="__main__":
    run()
