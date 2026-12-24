# Nonlinear model, cell-free bridge (F=0). Resistances of vessels 4,5 are window averages in cumulative volume.
# Vessel 6 resistance is an arbitrary oscillating function of time: the theorem says it only changes the clock.
import sys; sys.path.insert(0,__import__('os').path.dirname(__import__('os').path.abspath(__file__)))
from network import *
from bisect import bisect_right
from multiprocessing import Pool
def win(S,I,V):          # (I(S_now)-I(S_now-V))/V, linear interpolation
    s=S[-1]-V; k=bisect_right(S,s)-1; k=min(max(k,0),len(S)-2)
    return (I[-1]-(I[k]+(I[k+1]-I[k])*(s-S[k])/(S[k+1]-S[k])))/V
def sim(p):
    al,H0,seed=p; rng=np.random.default_rng(seed); a=geom(al)
    r4=lambda H:float(mu(H,al*D)/al**4); r5=lambda H:float(mu(H,D))
    R1,R2,R3=r4(H0),r5(H0),float(mu(0.,D)); V4,V5=al**2,1.
    def init(V,r):
        x=np.linspace(-V,0,401); H=np.clip(H0*(1+.5*rng.uniform(.4,1)*np.sin(2*np.pi*rng.integers(1,4)*x/V+rng.uniform(0,6.3))),.01,.95)
        f=np.array([r(h) for h in H]); return list(x),list(np.concatenate([[0],np.cumsum((f[1:]+f[:-1])/2*np.diff(x))]))
    S4,I4=init(V4,r4);S5,I5=init(V5,r5); us=[];ts=[];t=0.;turn=0.
    while turn<900 and len(us)<120000:
        A,B=win(S4,I4,V4),win(S5,I5,V5); R6=1.5+np.sin(7*t)
        Q=flows(np.array([R1,R2,R3,A,B,R6])); h4=H0*Q[0]/Q[3]; h5=H0*Q[1]/Q[4]
        if min(Q[0],Q[1],Q[3],Q[4])<=0 or max(h4,h5)>.97: return al,H0,seed,'left model range',float(Q[2]/Q[0])
        dt=.02*min(V4/Q[3],V5/Q[4]); us.append(Q[2]/Q[0]);ts.append(t);t+=dt;turn+=dt*min(Q[3]/V4,Q[4]/V5)
        S4.append(S4[-1]+Q[3]*dt);I4.append(I4[-1]+Q[3]*dt*r4(h4));S5.append(S5[-1]+Q[4]*dt);I5.append(I5[-1]+Q[4]*dt*r5(h5))
    us=np.array(us)
    return al,H0,seed,us
def steady_roots(al,H0):
    # cell-free-bridge steady states: Phi(u)=R3 u + r4(h4)(1+u) - r5(h5)(q2-u)
    R1=mu(H0,al*D)/al**4;R2=mu(H0,D);R3=mu(0.,D)
    def Ph(u):
        q=(R1-R3*u)/R2; 
        if q<=max(u,0) or 1+u<=0: return np.nan
        h4=H0/(1+u);h5=H0*q/(q-u)
        if max(h4,h5)>.985: return np.nan
        return R3*u+mu(h4,al*D)/al**4*(1+u)-mu(h5,D)*(q-u)
    x=np.linspace(-.9,8,40001)+1.234e-6; v=np.array([Ph(a) for a in x]); return [round(brentq(Ph,x[i],x[i+1]),6) for i in range(len(x)-1) if v[i]*v[i+1]<0]
def job(p):
    r=sim(p)
    if len(r)==5: return p,None,steady_roots(p[0],p[1]),r[4]
    u=r[3]; n=len(u); ch=np.array_split(u,12); return p,[float(np.ptp(c)) for c in ch],steady_roots(p[0],p[1]),float(u[-1]),int((np.diff(np.sign(np.diff(u[n//4:])))!=0).sum())
if __name__=='__main__':
    P=[(al,H,s) for al,H in ((.45,.33),(.45,.35),(.45,.36),(.45,.42),(.7,.42),(1.,.42),(1.4,.42)) for s in (1,2,3)]
    with Pool(8) as p:
        for r in p.imap(job,P):
            print(r[0],'steady u:',r[2],'final u: %.6f'%r[3],'LEFT RANGE' if r[1] is None else 'range by 12ths: '+' '.join('%.0e'%c for c in r[1][::2]+[r[1][-1]])+' turning pts: %d'%r[4])
