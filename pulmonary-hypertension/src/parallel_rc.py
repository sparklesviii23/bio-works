"""Whole-cycle pressure model with independent passive branches.

Every branch has a positive rate and a bounded nonnegative input. All branches
share the same continuous no-input interval of exactly half a cycle. The sum of
the branch caps is bounded. An infeasibility test allows a different position
inside the same sample gap for each branch. Measurements stay local.
"""
from decay import records,monotone,frac,single
from cycle_exact import decide
from common import np,pd,save
from fractions import Fraction as F
from functools import lru_cache
from scipy.optimize import linprog
from scipy.sparse import hstack,vstack,csr_matrix,kron,eye
from math import comb,lcm


def ratio(q,a,k):
    # r=q**k, no flow on [a/k, n/2 + a/k] in units of one sample.
    return (q**(k-a)-q**k)/(1-q**k)


@lru_cache(maxsize=24)
def structure(n,phase,N,extra=()):
    d=n//2
    # Vector order t=1,2,...,n, with sample n the preceding sample at zero.
    # Free segments end at indices d+1,..,n-1 in zero-based array coordinates.
    k=4 if phase is None else phase.denominator
    grid=sorted(set([F(1,1000),F(999999,1000000)]+[1-F(i,N)**2 for i in range(1,N)]+list(extra)))
    r=np.array([float(q**k) for q in grid])
    M=len(r)
    allowed=[0,d]+list(range(d+1,n))
    m=len(allowed)
    coef=np.zeros((M,m))
    coef[:]=1.
    if phase is not None:
        coef[:,0]=[float(ratio(q,phase.numerator,k)) for q in grid]
        coef[:,1]=1-coef[:,0]
    # Response at time t of input ending at j with unit normalized cap.
    powers=np.arange(n)
    vector=r[:,None]**powers[None,:]
    vector=vector/vector.sum(axis=1,keepdims=True)
    A=vector[:,(powers[:,None]-np.array(allowed)[None,:])%n]
    A=csr_matrix((A*coef[:,None,:]).transpose(1,0,2).reshape(n,M*m))
    # Variables (scaled segment inputs per rate, cap per rate, uniform error).
    if phase is None:
        T=np.eye(m)
        T[1,0]=1
        T=T[1:]
        C=kron(eye(M),T,format='csr')
        B=kron(eye(M),-np.ones((m-1,1)),format='csr')
    else:
        C=eye(M*m,format='csr')
        B=kron(eye(M),-np.ones((m,1)),format='csr')
    mat=vstack([hstack([A,csr_matrix((n,M)),-np.ones((n,1))]),
                hstack([-A,csr_matrix((n,M)),-np.ones((n,1))]),
                hstack([C,B,csr_matrix((C.shape[0],1))]),
                hstack([csr_matrix((1,M*m)),np.ones((1,M)),csr_matrix((1,1))])],format='csr')
    return mat,grid,allowed


def propose(Y,H,phase=None,N=40,extra=()):
    n=len(Y);mat,grid,active=structure(n,phase,N,extra)
    a=np.asarray(Y,dtype=float)
    b=np.zeros(mat.shape[0])
    b[:n]=a;b[n:n+n]=-a;b[-1]=float(H)
    c=np.zeros(mat.shape[1]);c[-1]=1
    v=linprog(c,A_ub=mat,b_ub=b,method='highs-ds')
    assert v.success
    p=v.ineqlin.marginals[:n]-v.ineqlin.marginals[n:2*n]
    return v.fun,p,grid,active,v.x[:len(grid)*len(active)].reshape(len(grid),-1)


def primal(y,H,phase,prop):
    """Round inputs to rationals. Check the cap and every cyclic recurrence."""
    n=len(y);d=n//2
    _,_,grid,indices,vals=prop
    k=phase.denominator;a=phase.numerator
    tmp=[];cap=F(0);count=0
    for q,row in zip(grid,vals):
        if max(row)<1.e-10:continue
        u=[F(0)]*n
        for i,v in zip(indices,row):
            u[i]=max(F(0),F(round(float(v)*1e10),10**10))
        cap+=max(u)
        r=q**k
        g=ratio(q,a,k)
        u[0]*=g;u[d]*=1-g
        tmp.append((r,u))
    pred=[F(0)]*n
    scale=min(F(1),H/cap) if cap else F(1)
    for r,u in tmp:
        assert 0<r<1
        count+=1
        x=F(0)
        for t in u:x=r*x+(1-r)*t*scale
        initial=x=x/(1-r**n)
        for j,t in enumerate(u):
            x=r*x+(1-r)*t*scale
            pred[j]+=x
        assert x==initial
    assert scale*cap<=H
    return max(abs(v-w) for v,w in zip(pred,y)),count


@lru_cache(None)
def matrices(n):
    D=n-1
    scale=lcm(*(comb(D,j) for j in range(n)))
    T=np.array([[(comb(i,j)*scale//comb(D,j) if j<=i else 0) for i in range(n)] for j in range(n)],object)
    L=np.array([[((1<<(D-i))*comb(i,j) if j<=i else 0) for i in range(n)] for j in range(n)],object)
    return T,L


def dual(y,H,p,eps):
    """Prove that every r and start within this gap fail at error eps."""
    n=len(y);d=n//2
    c=[round(float(t)*10**9) for t in p]
    K=(sum(a*b for a,b in zip(c,y))-eps*sum(map(abs,c)))/H
    if K<=0:return False,0
    # For fixed r, support is maximized at either neighboring sample phase.
    # S(r) = 1+...+r^(n-1). The positive parts of P_j give the numerator.
    B,L=matrices(n)
    poly=np.array([c[i:]+c[:i] for i in [0,d,*range(d+1,n)]]+[[1]*n],dtype=object)
    calls=0
    def check(v,depth):
        nonlocal calls
        calls+=1
        vals=np.maximum(v[:-1],0)
        lhs=vals[2:].sum(axis=0)+np.maximum(vals[0],vals[1])
        diff=lhs*K.denominator-v[-1]*K.numerator
        if max(diff)<0:return True
        if diff[0]>=0 or diff[-1]>=0 or depth>=10:return False
        return check(v@L,depth+1) and check((v[:,::-1]@L)[:,::-1],depth+1)
    ok=check(poly@B,0)
    return ok,calls


def solve(Y,H,eps=F(2),limit=60):
    n=len(Y)
    assert n%2==0 and H>0
    if min(Y)<-eps or max(Y)>H+eps:return 'cap',0,0,0,None
    d=n//2
    gaps=sorted((monotone((Y[i:]+Y[:i])[:d]),i) for i in range(n))
    ngap=0;unknown=0;calls=0
    for lower,i in gaps:
        if lower>eps:break
        y=Y[i:]+Y[:i]
        ngap+=1
        answer=False
        for N in [32,96]:
            sol=propose(y,H,None,N)
            if sol[0]>float(eps):
                answer,num=dual(y,H,sol[1],eps)
                calls+=num
                if answer:break
            else:
                for phase in [F(0),F(1),F(1,2),F(1,4),F(3,4),F(1,8),F(7,8)]:
                    v=propose(y,H,phase,N)
                    if v[0]<=float(eps):
                        err,k=primal(y,H,phase,v)
                        if err<=eps:return 'fit',ngap,calls,k,float(err)
        if not answer:unknown+=1
    return ('unresolved' if unknown else 'excluded'),ngap,calls,0,None


def main():
    rows=[]
    for pop,Y,w in records():
        y=[frac(t)-frac(w) for t in Y]
        H=4*sum(y)/len(y)
        state=decide(Y,w,2,4,.5)[0]
        if state=='feasible':mode,ngap,calls,k,err='one',0,0,1,None
        else:mode,ngap,calls,k,err=solve(y,H)
        rows.append(dict(group=pop,single=state,outcome=mode,considered=ngap,subdivisions=calls,branches=k,error=err))
    data=pd.DataFrame(rows)
    out=[]
    for (pop,st,mode),g in data.groupby(['group','single','outcome']):
        out.append(dict(group=pop,single=st,mixture=mode,n=len(g),total_gaps=g.considered.sum(),total_checks=g.subdivisions.sum(),max_branches=g.branches.max(),largest_error=g.error.max()))
    save(out,'parallel_test')

if __name__=='__main__':main()
