"""Numerical maximum of S(t) over all M-state models: L-BFGS with an adjoint gradient, random and structured starts."""
import numpy as np, sys
from scipy.linalg import expm, expm_frechet
from scipy.optimize import minimize
def unpack(x,M):
    A=x[:M*M].reshape(M,M); B=x[M*M:2*M*M].reshape(M,M)
    sm=lambda Z:(lambda E:E/E.sum(1,keepdims=True))(np.exp(Z-Z.max(1,keepdims=True)))
    return sm(A),sm(B),1/(1+np.exp(-x[-1]))
def S(P,D,f,t,w):
    M=len(w); W=f*P+(1-f)*D-np.eye(M)
    A=np.vstack([W.T,np.ones(M)]); p=np.linalg.lstsq(A,np.r_[np.zeros(M),1],rcond=None)[0]
    return 2*f*(1-f)*p@(P-D)@expm(t*W)@w,p,W
def fg(x,M,t,w):
    P,D,f=unpack(x,M); val,p,W=S(P,D,f,t,w); c=2*f*(1-f); n=np.ones(M)
    E=expm(t*W); d=c*p@(P-D); v=E@w
    # adjoint: dS = c dp (P-D) v + c p (dP-dD) v + d dE w
    Z=np.linalg.pinv(np.outer(n,p)-W)      # fundamental matrix; dp = p dW Z (Z here with (1p - W)^-1)
    g1=c*(P-D)@v; GW=np.outer(p,Z@g1)
    G2=expm_frechet(t*W.T,np.outer(d,w),compute_expm=False)*t; GW=GW+G2
    GP=f*GW+c*np.outer(p,v); GD=(1-f)*GW-c*np.outer(p,v)
    gf=np.sum(GW*(P-D))+2*(1-2*f)*p@(P-D)@v
    back=lambda G,Q:Q*(G-(G*Q).sum(1,keepdims=True))
    return -val,-np.r_[back(GP,P).ravel(),back(GD,D).ravel(),gf*f*(1-f)]
def best(M,t,rep,rng):
    b=(-1,)
    for r in range(rep):
        k=rng.integers(1,M) if M>2 else 1
        w=np.r_[-np.ones(k),np.ones(M-k)]
        x=rng.normal(size=2*M*M+1)*rng.choice([.5,2,4]); x[-1]=rng.normal()*.5
        s=minimize(fg,x,args=(M,t,w),jac=True,method='L-BFGS-B',bounds=[(-25,25)]*len(x),options=dict(maxiter=600))
        if -s.fun>b[0]: b=(-s.fun,s.x,w)
    return b
def structured(M,t,rng):
    n=int(rng.integers(1,M//2+1)); N=2*n; cyc=rng.random()<.5
    P=np.full((M,M),1e-4); D=np.full((M,M),1e-4)
    for i in range(M):
        j=i%N; P[i,min(j+1,N-1) if not(cyc and j==n-1) else N-1]=1; D[i,max(j-1,0) if not(cyc and j==n) else 0]=1
    if cyc: P[N-1]=1e-4; P[N-1,N-1]=1; D[0]=1e-4; D[0,0]=1
    w=np.array([1. if i%N>=n else -1. for i in range(M)])
    return np.r_[np.log(P).ravel(),np.log(D).ravel(),0]+rng.normal(size=2*M*M+1)*.3,w
if __name__=='__main__':
    import time
    M=int(sys.argv[1]); budget=float(sys.argv[2]); ts=[float(z) for z in sys.argv[3:]]; rng=np.random.default_rng(M)
    for t in ts:
        b=best(M,t,2,rng)[0]; T=time.time(); k=0
        while time.time()-T<budget/len(ts):
            x,w=structured(M,t,rng); k+=1
            b=max(b,-minimize(fg,x,args=(M,t,w),jac=True,method='L-BFGS-B',bounds=[(-25,25)]*len(x),options=dict(maxiter=300)).fun)
        print(f'M={M} t={t:g} best found={b:.5f} starts={k+2}',flush=True)
