# Coagulation system (1.1)-(1.2) of Ratto-Marion-Volpert, nondimensional test parameters (bistable), half line, Neumann.
import numpy as np
from scipy.optimize import brentq
from scipy.linalg import solve_banded
k=np.array([5,5,1.5,1.5,.6,.5,1.,.5]);k6b,k8b=5.,8.;h=np.array([1,1,1,1,1,1,1,1.]);rho=np.ones(9)
Dc=np.array([.6,.8,1,1.2,.9,1.1,1,.7])
def F(v):
    v1,v2,v3,v4,v5,v6,v7,v8=v
    return np.array([k[0]*v3*v6-h[0]*v1,k[1]*v4*v5-h[1]*v2,k[2]*v8*(1-v3)-h[2]*v3,k[3]*v8*(1-v4)-h[3]*v4,k[4]*v7*(1-v5)-h[4]*v5,
      (k[5]*v5+k6b*v2)*(1-v6)-h[5]*v6,k[6]*v8*(1-v7)-h[6]*v7,(k[7]*v6+k8b*v1)*(1-v8)-h[7]*v8])
def phi(T):
    v3=k[2]*T/(h[2]+k[2]*T);v4=k[3]*T/(h[3]+k[3]*T);v7=k[6]*T/(h[6]+k[6]*T);v5=k[4]*v7/(h[4]+k[4]*v7);v2=k[1]*v4*v5/h[1]
    s=k[5]*v5+k6b*v2;v6=s/(h[5]+s);v1=k[0]*v3*v6/h[0];return np.array([v1,v2,v3,v4,v5,v6,v7,T])
P=lambda T:F(phi(T))[7]
Ts=np.linspace(1e-4,1,4000);p=np.array([P(t) for t in Ts]);z=[brentq(P,Ts[i],Ts[i+1]) for i in range(len(Ts)-1) if p[i]*p[i+1]<0];print('positive equilibria T:',z,"P'(0)~",P(1e-6)/1e-6)
L=120.;n=1201;x=np.linspace(0,L,n);dx=x[1]-x[0];dt=.02;wm=phi(z[-1])
B=[]
for D in Dc:
    r=D*dt/dx**2;ab=np.zeros((3,n));ab[1]=1+2*r;ab[0,1:]=-r;ab[2,:-1]=-r;ab[0,1]=-2*r;ab[2,-2]=-2*r;B.append(ab)
def run(u,T,rec=None):
    out=[]
    for s in range(int(T/dt)):
        f=u+dt*F(u);u=np.array([solve_banded((1,1),B[i],f[i]) for i in range(8)])
        if rec and s%rec==0: out.append((s*dt,u.copy()))
    return u,out
def ini(A,w=6.): return wm[:,None]*A*np.exp(-(x/w)**2)
def grows(A):
    u=ini(A)
    for _ in range(12):
        u,_=run(u,12.); 
        if u[7,0]>.97*z[-1]: return True
        if u[7].max()<.1*z[0]: return False
    return u[7,0]>z[0]
lo,hi=0.,1.
for _ in range(11):
    m=(lo+hi)/2
    if grows(m): hi=m
    else: lo=m
print('threshold amplitude in',lo,hi)
u=ini(hi+.05);u,o=run(u,140.,250)
pos=lambda U:np.interp(-z[0],-U[7],x)
fr=[(t,pos(U)) for t,U in o if U[7,0]>.9*z[-1] and pos(U)<L-25]; c=np.diff([q for _,q in fr])/np.diff([t for t,_ in fr]); print('front speed over time',np.round(c[-6:],4))
prof=[np.array([np.interp(np.linspace(-15,15,61)+q,x,U[i]) for i in range(8)]) for (t,q),U in zip(fr,[U for t,U in o if U[7,0]>.9*z[-1] and pos(U)<L-25]) if q>16]
print('sup change of recentred profile between records',['%.1e'%abs(a-b).max() for a,b in zip(prof[:-1],prof[1:])][-6:])
