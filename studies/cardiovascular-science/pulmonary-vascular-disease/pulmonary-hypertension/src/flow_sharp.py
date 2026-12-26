"""Tight time constant bound from the order of quiet samples.

All solved parameters are rationals or bounded with integer interval arithmetic.
Numerical root finding and linear programming propose the witness only.
"""
from scipy.optimize import linprog,root,minimize
from flow_segments import parts,steady,U
from common_flow import np,pd,gaps,frac,records,F,test,verify,tryfit,decide,save,solve
from decay import mixture,monotone,poly_upper

def segment_matrix(K,n,m,segments):
    P=np.zeros((n,sum(b for _,_,b,_ in segments)))
    for p,(i,k,_,rem) in enumerate(z for z in segments if z[2]):
        distance=(np.arange(n)-i)%n*m+rem
        P[:,p]=np.exp(-distance/(n*m*K))*np.expm1(-k/(n*m*K))/np.expm1(-1/K)
    return P


def prediction(z,H,K=29.048226,verbose=False):
    m=16;n=len(z);d=n//2
    J=np.array([0,2,7,15])
    direction=np.array([1,-1,1,-1])
    y=np.array(z,float)
    R=np.exp(-1/(n*K))
    def f(t):
        a,b,q,e=t
        return a*q**J+b*R**J-y[J]-direction*e
    s=root(f,[10.,31.,.85,2.],tol=1e-12)
    assert max(abs(f(s.x)))<1e-8
    a,b,q,dist=s.x
    M=-1/(n*np.log(q))
    fast=1/(n*m*6)
    for phase in [.5,.75,.875,.625,.375]:
        segs=parts(n,m,phase)
        lens=np.array([k for _,k,h,_ in segs if h])
        mats=[segment_matrix(t,n,m,segs)*float(H) for t in (fast,M,K)]
        D=len(lens)
        eq=np.vstack([lens/(n*m),mats[1][0],mats[2][0],np.zeros(D)])
        def get(weights,info=False):
            u,v=weights
            w=[1-u-v,u,v]
            if min(w)<=0:return 10000.
            mat=sum(f*B[d:] for f,B in zip(w,mats))
            Aeq=np.c_[eq[:3],np.zeros(3)]
            beq=np.array([.25,a/u,b/v])
            C=np.r_[np.zeros(D),1]
            A=np.c_[np.vstack([mat,-mat]),-np.ones(n)]
            rhs=np.r_[y[d:],-y[d:]]
            sol=linprog(C,A_ub=A,b_ub=rhs,A_eq=Aeq,b_eq=beq,bounds=[(0,1)]*D+[(0,None)],method='highs-ds')
            if not sol.success:return 10000.
            if info:return sol.x[:-1],segs,mats
            return sol.fun
        trials=[]
        # Correct the slow fraction for the time since inflow ceased.
        for u in [.214,.18,.19,.23,.25,.2]:
            for v in np.arange(.645,.652,.00025):
                val=get((u,v))
                if val<9999:
                    trials.append((val,u,v))
                if val<1.8:break
            if len(trials) and min(trials)[0]<1.8:break
        if not trials:continue
        loss,u,v=min(trials)
        guess=np.array([u,v])
        if loss>=1.8:
            sol=minimize(get,guess,method='Nelder-Mead',options={'initial_simplex':np.vstack([guess,guess+[.0002,0],guess+[0,.00001]]),'maxiter':90})
            if sol.fun<loss:loss=sol.fun;guess=sol.x
        if verbose:print('loss',phase,loss,guess,'quiet',dist,flush=True)
        if loss<1.999:
            inp,tt,mat=get(guess,True)
            return inp,tt,mat,(fast,M,K),a,b,dist,phase
    return None



def det3(p):
    (a,b,c),(d,e,f),(g,h,i)=p
    return a*(e*i-f*h)-b*(d*i-f*g)+c*(d*h-e*g)


def lower(z,p):
    # The sign proof only requires a double root at q and a root at r.
    # These are rational abscissae approximated from the primal proposal.
    n=len(z)
    r=F(round(np.exp(-1/(n*29.048221))*10**15),10**15)
    q=F(round(np.exp(-1/(n*p))*10**15),10**15)
    J=[0,2,7,15]
    M=[[v**i for i in J] for v in (r,q)]
    M.append([i*q**(i-1) for i in J])
    co=[(-1)**i*det3([row[:i]+row[i+1:] for row in M]) for i in range(4)]
    co=[a/co[-1] for a in co]
    assert 0<q<r<1 and co[0]<0<co[1] and co[2]<0 and co[-1]==1
    assert all(sum(x*y for x,y in zip(row,co))==0 for row in M)
    margin=sum(z[i]*c-2*abs(c) for i,c in zip(J,co))
    assert margin>0
    a=1-r
    k=1/(n*(a+a*a/2+a**3/(3*r)))
    assert k>F('29.04822')
    return dict(lower=float(k),retention_lower=str(r),root=str(q),dual_gap=float(margin/sum(map(abs,co))))


def certify(y,H):
    n=len(y);d=n//2
    segs=[]
    rejected={'order':0,'moment':0}
    for i in range(n):
        z=y[i:]+y[:i]
        if monotone(z[:d])>2:
            rejected['order']+=1
        elif mixture(z[:d])[0]>2:
            rejected['moment']+=1
        else:segs.append(z)
    assert len(segs)==1
    z=segs[0]
    inp,timeline,_,ks,a,b,dist,phase=prediction(z,H)
    lo=lower(z,ks[1])
    W=10**15
    t=sum(z[1] for z in timeline)
    m=t//n
    assert m==16 and phase==.5
    nonzero=[free for _,k,free,_ in timeline for j in range(k)]
    assert nonzero==[True]*(m//2)+[False]*(n*m//2)+[True]*(n*m//2-m//2)
    I=iter(inp)
    u=[min(U,max(0,int(round(next(I)*W))*(U//W))) if free else 0 for _,_,free,_ in timeline]
    diff=t*U//4-sum(row[1]*a for row,a in zip(timeline,u))
    for j,(_,k,free,_) in enumerate(timeline):
        if k==1 and free:
            delta=min(U-u[j],max(-u[j],diff));u[j]+=delta;diff-=delta
            if not diff:break
    assert not diff
    assert min(u)>=0 and max(u)<=U and 4*sum(row[1]*a for row,a in zip(timeline,u))==t*U
    # All selected per-substep retentions are exact rational numbers.
    r=[int(round(np.exp(-1/(t*k))*W))*(U//W) for k in ks]
    assert 0<r[0]<r[1]<r[2]<U
    pulses=[steady(n,v,timeline,u) for v in r]
    # Choose the weights by the midpoints of the rigorous state intervals.
    w1=F(round(a*10**13),10**13)*2*U/(H*sum(pulses[1][0]))
    w2=F(round(b*10**13),10**13)*2*U/(H*sum(pulses[2][0]))
    weights=[1-w1-w2,w1,w2]
    assert min(weights)>0 and sum(weights)==1
    errors=[];widths=[]
    for i,y0 in enumerate(z):
        l,h=[sum(H*w*F(x[i][j],U) for w,x in zip(weights,pulses)) for j in (0,1)]
        assert h>=l
        errors.append(max(abs(l-y0),abs(h-y0)))
        widths.append(h-l)
    err=max(errors)
    assert err<2, float(err)
    high_retention=F(r[-1],U)**m
    s=1-high_retention
    high=1/(n*(s+s**2/2+s**3/3))
    assert high<F('29.04823')
    return dict(components=3,error=float(err),fast=ks[0],slow=float(high),fraction=float(weights[0]),relative_mean=1.,substeps=m,active_fraction=float(sum(timeline[j][1] for j,a in enumerate(u) if a)/t),max_rounding=float(max(widths)),middle=ks[1],phase=phase),dict(**lo,upper=float(high),excluded_by_order=rejected['order'],excluded_by_moment=rejected['moment'],error_active=float(max(errors[d:])),error_quiet=float(max(errors[:d])),slack=float(2-err),width=float(max(widths)),w_fast=float(weights[0]),w_middle=float(weights[1]),w_slow=float(weights[2]),substep_slow=str(F(r[-1],U)))


