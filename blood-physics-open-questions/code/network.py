# Linear stability of three-node network (Ben-Ami et al. 2022), pressure BC, Case I & II.
# Parameter v3 = volume (transit-delay) scale of the redundant vessel: v3=1 original, v3=0 no delay in vessel 3.
import numpy as np, sys
from scipy.optimize import brentq
D=20.; ETA=1.
def mu(H,d):
    b=(d/(d-1.1))**2; e45=6*np.exp(-0.085*d)+3.2-2.44*np.exp(-0.06*d**0.645)
    f=1+10*(d/10)**12; f=1/f; C=(0.8+np.exp(-0.075*d))*(f-1)+f
    return b*(1+b*(e45-1)*((1-H)**C-1)/((1-.45)**C-1))
def dmu(H,d,h=1e-6): return (mu(H+h,d)-mu(H-h,d))/(2*h)
def split(psi,Dp,Dd,Do,H0):  # fraction of parent RBC flux to daughter d
    A=-6.96/Dp*np.log(Dd/Do); B=1+6.98*(1-H0)/Dp; p0=0.4/Dp
    if psi<=p0: return 0.,0.
    if psi>=1-p0: return 1.,0.
    x=psi-p0;y=1-psi-p0; g=np.exp(A)*x**B; k=y**B; F=g/(g+k)
    return F, F*(1-F)*B*(1/x+1/y)
# general formulation: unknown flows from network with resistances R1..R6 (P=1 at both inlets)
def flows(R):
    R1,R2,R3,R4,R5,R6=R   # q3 positive: from node b(2-3-5) to node a(1-3-4)
    # unknown pa,pb,pm
    M=np.array([[1/R1+1/R3+1/R4,-1/R3,-1/R4],[-1/R3,1/R2+1/R3+1/R5,-1/R5],[-1/R4,-1/R5,1/R4+1/R5+1/R6]],dtype=complex if np.iscomplexobj(R) else float)
    pa,pb,pm=np.linalg.solve(M,np.array([1/R1,1/R2,0]))
    return np.array([(1-pa)/R1,(1-pb)/R2,(pb-pa)/R3,(pa-pm)/R4,(pb-pm)/R5,pm/R6])
def geom(al): return np.array([al,1,1,al,1,1.])
def inlets(Q,H0,al,H3out):
    """inlet haematocrits h3,h4,h5 for given flows; H3out = outlet haematocrit of vessel 3"""
    Q1,Q2,Q3,Q4,Q5,Q6=Q
    if Q3>=0:
        F,_=split(Q3/Q2,D,D,D,H0); h3=H0*F*Q2/Q3 if Q3>1e-14 else 0.
        h5=H0*(1-F)*Q2/Q5; h4=(H0*Q1+(h3 if H3out is None else H3out)*Q3)/Q4
    else:
        q=-Q3; F,_=split(q/Q1,al*D,D,al*D,H0); h3=H0*F*Q1/q
        h4=H0*(1-F)*Q1/Q4; h5=(H0*Q2+(h3 if H3out is None else H3out)*q)/Q5
    return h3,h4,h5
def steady_res(Q,H0,al):
    h3,h4,h5=inlets(Q,H0,al,None); h6=(h4*Q[3]+h5*Q[4])/Q[5]
    a=geom(al); H=[H0,H0,h3,h4,h5,h6]
    return np.array([mu(H[i],a[i]*D)/a[i]**4 for i in range(6)]),H
def steady(H0,al,sgn):
    """roots of loop closure in x=Q3/Q1 at P=1: find consistent state via scalar residual"""
    a=geom(al); R1=mu(H0,al*D)/al**4; R2=mu(H0,D)
    def res(x,full=False):
        # choose Q1=1,Q3=x ; p at inlets equal: R1Q1 = R2Q2 - ... : 1-pa=R1Q1, 1-pb=R2Q2, pb-pa=R3Q3 -> R1Q1-R2Q2=R3Q3
        Q1=1.;Q3=x
        def f(Q2):
            Q=np.array([Q1,Q2,Q3,Q1+Q3,Q2-Q3,Q1+Q2]); h3,_,_=inlets(Q,H0,al,None)
            return R1*Q1-R2*Q2-mu(h3,D)*Q3
        lo=max(Q3,0)+1e-9
        hi=(R1+abs(x)*mu(.99,D))/R2+1
        try: Q2=brentq(f,lo,hi)
        except ValueError: return (np.nan,None) if full else np.nan
        Q=np.array([Q1,Q2,Q3,Q1+Q3,Q2-Q3,Q1+Q2])
        R,H=steady_res(Q,H0,al); r=R[2]*Q3+R[3]*Q[3]-R[4]*Q[4]
        return (r,(Q,R,H)) if full else r
    xs=sgn*np.geomspace(1e-4,60 if sgn>0 else .98,400); v=np.array([res(x) for x in xs]); out=[]
    for i in range(len(xs)-1):
        if np.isfinite(v[i]*v[i+1]) and v[i]*v[i+1]<0:
            x=brentq(res,xs[i],xs[i+1]); _,S=res(x,True)
            if S: out.append(S)
    return out
def charfun(S,H0,al,v3=1.):
    """returns function det(lambda). Linearise about S. time unit arbitrary (volume/flow)."""
    Q,R,H=S; a=geom(al); vol=a**2*np.array([1,1,v3,1,1,1])
    tau=vol/np.abs(Q); Rp=np.array([dmu(H[i],a[i]*D)/a[i]**4 for i in range(6)])
    # dQ/dR
    P=R[0]*Q[0]+R[3]*Q[3]+R[5]*Q[5]; J=np.zeros((6,6))
    for j in range(6):
        e=1e-6*R[j]; Rp1=R.copy();Rp1[j]+=e;Rm=R.copy();Rm[j]-=e
        J[:,j]=(flows(Rp1)-flows(Rm))*P/(2*e)
    # d inlets/dQ, with H3out separate
    def inl(Q,h3o): return np.array(inlets(Q,H0,al,h3o))
    G=np.zeros((3,6))
    for j in range(6):
        e=1e-7*max(abs(Q[2]),1e-3); Qp=Q.copy();Qp[j]+=e;Qm=Q.copy();Qm[j]-=e
        G[:,j]=(inl(Qp,H[2])-inl(Qm,H[2]))/(2*e)
    if Q[2]>0: c4,c5=Q[2]/Q[3],0.
    else: c4,c5=0.,-Q[2]/Q[4]
    # vessel 6 inlet: (h4o Q4+h5o Q5)/Q6
    g6=np.array([0,0,0,H[3]/Q[5],H[4]/Q[5],-H[5]/Q[5]])
    def det(lam):
        lt=lam*tau; E=np.exp(-lt); W=np.where(np.abs(lt)<1e-7,1-lt/2,(1-E)/np.where(lt==0,1,lt))
        # unknown q(6); h3=G0 q; h4=G1 q + c4 E3 h3; h5=G2 q + c5 E3 h3; h6=g6 q+(Q4/Q6)E4 h4+(Q5/Q6)E5 h5
        h3=G[0].astype(complex); h4=G[1]+c4*E[2]*h3; h5=G[2]+c5*E[2]*h3
        h6=g6+Q[3]/Q[5]*E[3]*h4+Q[4]/Q[5]*E[4]*h5
        X=np.zeros((6,6),complex)
        for i,h in ((2,h3),(3,h4),(4,h5),(5,h6)): X[i]=Rp[i]*W[i]*h
        return np.linalg.det(np.eye(6)-J@X)
    return det,tau
def nroots(det,tau,W=None,n=6000):
    """number of roots with Re>1e-6 by argument principle on imaginary axis (det->1 at infinity in right half plane)"""
    W=W or 400/np.min(tau[np.array([3,4,5])])*0+300/np.max(tau[3:])
    w=np.linspace(0,W,n); v=np.array([det(1e-5+1j*x) for x in w]); ph=np.unwrap(np.angle(v))
    return -(ph[-1]-ph[0])/np.pi, abs(v[-1]-1)
if __name__=='__main__':
    for (al,H0) in [(0.5,0.45),(0.5,0.5),(0.9,0.5),(0.58,0.391),(0.45,0.36)]:
        for s in (1,-1):
            for S in steady(H0,al,s):
                o=[]
                for v3 in (1.,.1,.01,0.):
                    d,t=charfun(S,H0,al,v3); o.append('%.2f(%.2f)'%nroots(d,t))
                print(al,H0,'Q3/Q1=%.4f Q3/Q2=%.4f'%(S[0][2],S[0][2]/S[0][1]),'RHP roots for v3=1,.1,.01,0:',*o)
