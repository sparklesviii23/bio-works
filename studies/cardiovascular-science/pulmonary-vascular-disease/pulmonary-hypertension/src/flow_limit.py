"""A three-mode construction with a common bounded flow.

The short and long time constants approach zero and infinity. A strict solution
of the finite-dimensional inequalities extends to finite positive constants.
"""
from common_flow import column,gaps,frac,records,decide,solve,linprog,F,pd,np,save
from functools import lru_cache


def profile(v,n,phase):
    # Regular sample gap. First and last nonzero intervals can be fractions.
    # phase is s rational, v is the one-subinterval retention. q=v^k.
    a,k=phase.numerator,phase.denominator
    q=v**k
    g=(v**(k-a)-q)/(1-q)
    intervals=[0,*list(range(n//2,n))]
    weights=[g,1-g]+[1]*(n//2-1)
    duration=[phase,1-phase]+[1]*(n//2-1)
    return q,intervals,weights,duration


def run_lp(y,H,phase,v,mean=F(1,4),noslow=False):
    # Normalize upper input bound to one.
    n=len(y);d=n//2
    q,intervals,weights,duration=profile(v,n,phase)
    m=len(intervals)
    # Variables: input times central coefficient on active steps,
    # fast term at each active sample, central and slow fractions, error.
    # The fast fraction equals one minus the other two fractions.
    B=column(float(q),n,1)[:,intervals]*np.asarray(weights,dtype=float)
    V=np.eye(n)[:,d:]
    P=np.c_[B,V,np.zeros(n),np.full(n,float(mean))]
    A=np.vstack([np.c_[P,-np.ones(n)],np.c_[-P,-np.ones(n)],
                 np.c_[np.eye(m),np.zeros((m,d)),-np.ones(m),np.zeros((m,2))],
                 np.c_[np.zeros((d,m)),np.eye(d),np.ones((d,2)),np.zeros(d)]])
    b=np.r_[y,-y,np.zeros(m),np.ones(d)]
    c=np.zeros(P.shape[1]+1);c[-1]=1.
    eq=np.r_[np.array(duration,float),np.zeros(d),-float(mean)*n,0,0]
    if noslow:
        A=np.vstack([A,np.eye(len(c))[-2]])
        b=np.r_[b,0]
    res=linprog(c,A_ub=A,b_ub=b,A_eq=eq[None,:],b_eq=[0],method='highs-ds')
    assert res.success
    return res.fun*float(H),res.x


def certify(y,H,phase,v,mean,x):
    n=len(y);d=n//2
    q,I,W,T=profile(v,n,phase)
    m=len(I)
    num=10**11
    c,l=[F(round(t*num),num) for t in x[-3:-1]]
    f=1-c-l
    assert min(c,l,f)>=0
    values=[min(c,max(F(0),F(round(t*num),num))) for t in x[:m]]
    diff=n*c*mean-sum(i*j for i,j in zip(T,values))
    for j in range(len(T)):
        y0=values[j]
        values[j]=max(F(0),min(c,y0+diff/T[j]))
        diff-=(values[j]-y0)*T[j]
        if not diff:break
    assert diff==0
    inst=[F(0)]*d+[max(F(0),min(f,F(round(t*num),num))) for t in x[m:m+d]]
    u=[F(0)]*n
    for i,b,h in zip(I,W,values):
        u[i]=b*h
    state=F(0)
    for t in u:state=q*state+(1-q)*t
    state=initial=state/(1-q**n)
    pred=[]
    for t,a in zip(u,inst):
        state=q*state+(1-q)*t
        pred.append(H*(state+a+l*mean))
    assert state==initial
    err=max(abs(i-j) for i,j in zip(pred,y))
    assert abs(sum(T[j]*values[j] for j in range(m))-c*mean*n)==0
    assert all(0<=a<=f for a in inst)
    assert all(0<=a<=c for a in values)
    return dict(bound=float(err),fast=float(f),middle=float(c),slow=float(l),mean=float(mean),middle_k=-1/(n*np.log(float(q))),phase=float(phase))


def search(Y,H,G,means=(F(1,4),),N=90,noslow=False,detail=False):
    best=1.e10; key=None
    for fracmean in means:
        for i in [k for _,k in G][:4]:
            z=Y[i:]+Y[:i]
            y0=np.array(z,float)/float(H)
            for phase in [F(1,2),F(1,4),F(3,4),F(1,8),F(7,8)]:
                for kappa in np.geomspace(.04,1.3,N):
                    v=np.exp(-1/(32*phase.denominator*kappa))
                    val,pro=run_lp(y0,H,phase,v,fracmean,noslow)
                    if val<best:
                        best=val;key=(z,phase,kappa,fracmean)
    z,phase,kappa,fracmean=key
    y0=np.array(z,float)/float(H)
    from scipy.optimize import minimize_scalar
    def objective(t):
        v=np.exp(-1/(32*phase.denominator*t))
        return run_lp(y0,H,phase,v,fracmean,noslow)[0]
    v0=minimize_scalar(objective,bounds=(kappa*.85,kappa*1.15),method='bounded',options={'xatol':1e-10})
    if v0.fun<best:kappa=v0.x
    v=F(round(np.exp(-1/(32*phase.denominator*kappa))*10**10),10**10)
    val,x=run_lp(y0,H,phase,v,fracmean,noslow)
    out=certify(z,H,phase,v,fracmean,x)
    if detail:return out,z
    return out


