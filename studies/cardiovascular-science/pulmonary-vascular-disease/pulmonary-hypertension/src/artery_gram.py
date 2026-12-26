"""What the printed pointwise standard errors imply for mean stiffness over strain."""
from artery import workbook,np,pd,save,GROUPS
from numpy.polynomial import chebyshev as cheb
from scipy.optimize import least_squares
from cvxopt import matrix,solvers
from fractions import Fraction as Q
import csv
from pathlib import Path

J=10**13
PRECISION=10**9
# Coefficients of T_i T_j = (T_{i+j}+T_|i-j|)/2.
P=np.zeros((11,6,6))
for i in range(6):
    for j in range(6):
        P[i+j,i,j]+=.5
        P[abs(i-j),i,j]+=.5

h=np.array([1.,0,-1/3,0,-1/15,0])
C=h[:,None]*h[None,:]


def curves():
    w=workbook()
    for i,tab in enumerate([w(1)[43:],w("S9")[4:]]):
        for j in range(4):
            k=12+(2 if i else 1)*j
            u,v=tab[:,k].astype(float),tab[:,k+(1 if i else 4)].astype(float)
            z=tab[:,11].astype(float)
            label=GROUPS[j] if not i else ["control","PGG","elastase","PGG_first"][j]
            y=tab[:,2+2*j if i else j+1].astype(float)
            err=tab[:,3+2*j if i else j+5].astype(float)
            n=([26,28,22,4] if not i else [5,5,4,4])[j]
            yield label,n,z,y,err,u,v


def solve(p,d):
    solvers.options.update({"show_progress":False,"abstol":1e-11,"reltol":1e-11,"feastol":1e-10,"maxiters":180,"refinement":3})
    r=solvers.sdp(matrix(-p),Gs=[matrix(P.reshape(11,36).T)],hs=[matrix(d*C)])
    a=np.asarray(r["x"]).ravel()
    G=np.asarray(r["zs"][0])
    S=d*C-np.tensordot(a,P,axes=1)
    t,V=np.linalg.eigh(G)
    return r["status"],a,G,S,t,(V[:,-3:]*np.sqrt(np.maximum(0,t[-3:]))).T



def coefficients(z,v):
    x=2*z/z[-1]-1
    fit=cheb.chebfit(x,v*v,10)
    p=[round(float(t)*J)for t in fit]
    q=np.array(p)/J
    assert np.max(abs(cheb.chebval(x,q)-v*v))<1e-11
    return p


def psd(dual,d):
    # Positive definiteness by exact Gaussian elimination.
    m=[Q(k,15) for k in (15,0,-5,0,-1,0)]
    R=[[d*a*b-Q(dual[i+j]+dual[abs(i-j)],2*J) for j,b in enumerate(m)]
        for i,a in enumerate(m)]
    for k in range(6):
        if R[k][k]<=0:return False
        for i in range(k+1,6):
            w=R[i][k]/R[k][k]
            for j in range(k+1,6):R[i][j]-=w*R[k][j]
    return True


def verify(p,d,dual,w):
    assert len(p)==len(dual)==11 and len(w)==18
    assert d in [-1,1] and psd(dual,d)
    q=[0]*11; value=0
    for start in range(0,18,6):
        v=w[start:start+6]
        for i in range(6):
            for j in range(6):
                q[i+j]+=v[i]*v[j]
                q[abs(i-j)]+=v[i]*v[j]
        value+=(15*v[0]-5*v[2]-v[4])**2
    error=max(abs(a-2*J*b) for a,b in zip(q,p))
    assert error*PRECISION<=2*J**2,error/(2*J**2)
    inner=Q(value,225*J**2)
    cost=Q(sum(a*b for a,b in zip(p,dual)),J**2)-Q(sum(map(abs,dual)),J*PRECISION)
    outer=d*cost
    assert outer>0 and 0<=d*(inner-outer)<Q(1,100000)
    return inner,outer,Q(error,2*J**2)


def generate(path):
    def asints(a):return [int(round(float(t)*J))for t in a.ravel()]
    rows=[]
    for name,n,z,y,err,u,v in curves():
        p=coefficients(z,v)
        for d in [1,-1]:
            # Use an interior approximation near the coefficient boundary.
            target=np.array(p)/J
            if name=="donor" and d==1:target=target+.99/PRECISION
            status,a,G,S,t,M=solve(target,d)
            assert np.isfinite(a).all() and max(abs(a))<1e5
            dual=asints(a)
            if not psd(dual,d):
                step=1
                while not psd(dual,d):
                    dual[0]-=step;step*=2
                    assert step<10**8
            def residue(m):
                q=m.reshape(3,6)
                return np.einsum("aij,bi,bj->a",P,q,q)-target
            if np.linalg.norm(residue(M.ravel()),np.inf)>2e-12:
                result=least_squares(residue,M.ravel(),gtol=1e-15,ftol=1e-15,xtol=1e-15,max_nfev=500)
                M=result.x.reshape(3,6)
            weight=asints(M)
            inner,outer,e=verify(p,d,dual,weight)
            print(name,d,status,float(inner),float(outer),float(e),flush=True)
            rows.append([name,d,*(" ".join(map(str,vv))for vv in (p,dual,weight))])
    with path.open("w",newline="")as f:
        writer=csv.writer(f,delimiter="\t",lineterminator="\n")
        writer.writerow(["group","sign","target","dual","factors"])
        writer.writerows(rows)


def run():
    path=Path("input/artery_gram.tsv")
    tab={(r["group"],int(r["sign"])):r for r in csv.DictReader(path.open(),delimiter="\t")}
    assert len(tab)==16
    out=[]
    for name,n,z,y,err,u,v in curves():
        p=coefficients(z,v)
        mean=h@cheb.chebfit(2*z/z[-1]-1,u,5)
        for d in [1,-1]:
            r=tab[name,d]
            a,dual,w=[[int(t)for t in r[k].split()]for k in ["target","dual","factors"]]
            assert max(abs(i-j) for i,j in zip(p,a))<=1
            inner,outer,error=verify(a,d,dual,w)
            out.append(dict(group=name,n=n,bound="min" if d==1 else "max",mean=mean,attained_variance=float(inner),
                limit_variance=float(outer),attained_se=float(inner)**.5,limit_se=float(outer)**.5,
                coefficient_error=float(error),se_gap=abs(float(inner)**.5-float(outer)**.5),
                mean_se_quadrature=np.trapezoid(v,z)/z[-1]))
    save(out,"artery_gram")


if __name__=="__main__":
    import sys
    if len(sys.argv)>1:
        assert len(sys.argv)==3 and sys.argv[1]=="--fit"
        generate(Path(sys.argv[2]))
    else:run()
