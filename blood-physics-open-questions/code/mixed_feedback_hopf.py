# genuine Hopf without bridge delay: 1 = s*(a E(l)+b E(c l)), a*b<0; need stable for s<1, a complex pair crossing at s=1
import numpy as np
from scipy.optimize import fsolve
def E(z):
    z=np.asarray(z,complex); return np.where(abs(z)<1e-8,1-z/2,(1-np.exp(-z))/np.where(z==0,1,z))
W=np.linspace(0,400,8000)
def n(a,b,c):
    d=1-a*E(1e-6+1j*W)-b*E(c*(1e-6+1j*W)); ph=np.unwrap(np.angle(d)); return -(ph[-1]-ph[0])/np.pi
c_=[]
for c in np.linspace(.05,1,39):
    for w in np.linspace(.2,15,297):
        M=np.array([[E(1j*w).real,E(1j*c*w).real],[E(1j*w).imag,E(1j*c*w).imag]])
        if abs(np.linalg.det(M))<1e-6: continue
        a,b=np.linalg.solve(M,[1,0])
        if a*b<0 and a+b<.9: c_.append((abs(a)+abs(b),a,b,c,w))
c_.sort(); print(len(c_),'candidates')
for q in c_[:400]:
    _,a,b,c,w=q; lo,hi=n(.97*a,.97*b,c),n(1.03*a,1.03*b,c)
    if abs(lo)<.1 and abs(hi-2)<.1:
        f=lambda v,s:(lambda z:[z.real,z.imag])(complex(1-s*a*E(complex(*v))-s*b*E(c*complex(*v))))
        print('a=%.4f b=%.4f c=%.3f omega=%.3f'%(a,b,c,w),'RHP roots below/above:',round(lo,2),round(hi,2),[np.round(fsolve(f,[0,w],args=(s,)),4) for s in (.97,1,1.03)]); break
else: print('no genuine Hopf among the 400 smallest-gain candidates')
