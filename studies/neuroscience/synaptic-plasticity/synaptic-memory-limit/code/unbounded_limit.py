"""Limit for unbounded M: Phi_t(f)=E|sum a_k (xi_k-mu)|, a_k Poisson(t) weights, enumerated over the 16 largest weights."""
import numpy as np
from math import exp,factorial
from scipy.special import ive
def Phi(t,f,K=18):
    a=np.array([exp(-t)*t**k/factorial(k) for k in range(60)]); idx=np.argsort(-a)[:K]; a=a[idx]
    v=np.zeros(1);pr=np.ones(1)
    for x in a: v=np.r_[v+x*2*(1-f),v-x*2*f]; pr=np.r_[pr*f,pr*(1-f)]
    return (pr*abs(v)).sum()
fs=np.linspace(.02,.5,97)
for t in [.1,.3,.4,.5,.55,.6,.65,.693,.8,1,1.5,2,3,5,8]:
    q=[Phi(t,f,16) for f in fs]; i=int(np.argmax(q)); print(t,'e^-t %.5f'%exp(-t),'Phi(1/2) %.5f'%q[-1],'max_f %.5f at f=%.3f'%(q[i],fs[i]),'l2 %.5f'%np.sqrt(ive(0,2*t)))
