# grid scan: right-half-plane roots with bridge delay on (v3=1) and off (v3=0); signs of the two feedback channels
import sys; sys.path.insert(0,__import__('os').path.dirname(__import__('os').path.abspath(__file__)))
from network import *
from multiprocessing import Pool
def signs(S,H0,al):
    # one-parameter family u=Q3/Q1 with instantaneous R3(u): signs of dH4in/du, dH5in/du, and dPhi/du
    Q,R,H=S; u0=Q[2]/Q[0]; R1=R[0];R2=R[1]
    def st(u):
        def f(q2):
            h3,_,_=inlets(np.array([1,q2,u,1+u,q2-u,1+q2]),H0,al,None); return R1-R2*q2-mu(h3,D)*u
        q=brentq(f,max(u,0)+1e-9,(R1+abs(u)*mu(.99,D))/R2+1)
        QQ=np.array([1,q,u,1+u,q-u,1+q]); h=inlets(QQ,H0,al,None)
        return h[1],h[2],mu(h[0],D)*u+R[3]*(1+u)-R[4]*(q-u)
    e=1e-5*abs(u0); a=st(u0+e);b=st(u0-e); return [(x-y)/(2*e) for x,y in zip(a,b)]
def job(p):
    al,H0=p; out=[]
    for s in (1,-1):
        for S in steady(H0,al,s):
            n=[]
            for v3 in (1.,0.):
                d,t=charfun(S,H0,al,v3); n.append(round(nroots(d,t,n=1500)[0]))
            out.append((al,H0,S[0][2]/S[0][0],n[0],n[1],*signs(S,H0,al)))
    return out
if __name__=='__main__':
    P=[(round(a,3),round(h,3)) for a in np.linspace(.3,2.2,24) for h in np.linspace(.3,.8,16)]
    with Pool(8) as p: r=[x for o in p.map(job,P,chunksize=4) for x in o]
    r=np.array(r); pass
    print('steady states',len(r),'unstable v3=1:',(r[:,3]>0).sum(),'unstable v3=0:',(r[:,4]>0).sum())
    for c,nm in ((3,'original bridge'),(4,'zero bridge volume')): print(nm,'number of states by count of unstable eigenvalues:',{int(k):int((r[:,c]==k).sum()) for k in np.unique(r[:,c])})
    same=(r[:,5]*r[:,6]<=0); print('channels same sign of feedback:',same.sum(),'mixed:',(~same).sum(),'dPhi/du<=0:',(r[:,7]<=0).sum())
    print('v3=0 unstable list:'); 
    for x in r[r[:,4]>0][:25]: print(np.round(x,4))
    m=r[(~same)]; print('mixed examples'); 
    for x in m[:8]: print(np.round(x,4))
