# Lemma: G(th)=sin p*(th sin p+cos th-cos p)-p*(cos(th-p)-cos^2 p) >= 0, th>=0, 0<p<pi, equality only th=p.
import numpy as np, sympy as sp
t,p=sp.symbols('t p',positive=True)
G=sp.sin(p)*(t*sp.sin(p)+sp.cos(t)-sp.cos(p))-p*(sp.cos(t-p)-sp.cos(p)**2)
g=(t-p/sp.sin(p)*sp.sin(t)+(sp.sin(p)-p*sp.cos(p))/sp.sin(p)**2*(sp.cos(t)-sp.cos(p)))*sp.sin(p)**2
z=lambda e: sp.simplify(sp.expand_trig(sp.expand(e)))
print('identity G=g',z(G-g),'| G(p)',z(G.subs(t,p)),'| Gt(p)',z(sp.diff(G,t).subs(t,p)),'| Gtt(p)-(p-sin cos)',z(sp.diff(G,t,2).subs(t,p)-(p-sp.sin(p)*sp.cos(p))),
 '| G(0)-(1-cos)(sin-p cos)',z(G.subs(t,0)-(1-sp.cos(p))*(sp.sin(p)-p*sp.cos(p))),'| shift',z(G.subs(t,t+2*sp.pi)-G-2*sp.pi*sp.sin(p)**2))
P=np.linspace(1e-3,np.pi-1e-3,1500)[:,None]; T=np.linspace(0,14,6000)[None,:]
v=np.sin(P)*(T*np.sin(P)+np.cos(T)-np.cos(P))-P*(np.cos(T-P)-np.cos(P)**2); print('grid min',v.min())
# random distributions with heavy tails (finite mean): count RHP zeros of l+a+int e^{-l tau}
rng=np.random.default_rng(1); worst=0;bad=0;N=4000
w=np.concatenate([np.linspace(0,3,1500),np.geomspace(3,300,200)])
for _ in range(N):
    a=rng.uniform(-.98,.98); Ec=np.arccos(-a)/np.sqrt(1-a*a); k=rng.integers(1,7)
    pr=rng.dirichlet(np.full(k,rng.uniform(.2,2))); tau=rng.pareto(1.2,k)*rng.integers(0,2,k)+rng.uniform(0,1,k)*rng.integers(0,2,k)+1e-9
    tau*=Ec*rng.uniform(.9,.999)/(pr@tau)
    d=1j*w+a+np.exp(-1j*np.outer(w,tau))@pr
    ph=np.unwrap(np.angle(d))
    n=0.5-(ph[-1]-ph[0])/np.pi   # zeros in Re>0
    if np.abs(np.diff(ph)).max()<1 and n>.5: bad+=1
print('random subcritical distributions',N,'with unstable roots:',bad)
