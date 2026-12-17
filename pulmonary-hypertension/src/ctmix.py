"""Nonnegative mixture constraints on the residual endothelial-marker CTSS signal."""
from common import *
from scipy.optimize import linprog
from fractions import Fraction as F
import itertools, sympy as sp

def rational(A,b,c):
    # Return an optimal feasible mixture and a dual upper certificate as exact fractions.
    A=np.asarray(A,object);b=np.asarray(b,object);c=np.asarray(c,object)
    res=linprog(-np.array(c,float),np.array(A,float),np.array(b,float),method="highs")
    assert res.success
    # Positive entries of a non-degenerate basis solve the active inequalities.
    # Enumerate any missing basic indices on a degenerate face.
    basic=np.where(res.x>1e-8)[0].tolist()
    dual=np.where(-res.ineqlin.marginals>1e-8)[0].tolist()
    small=np.where(abs(res.ineqlin.residual)<1e-7)[0].tolist()
    for n in range(max(len(basic),len(dual)),len(c)+1):
        for P in itertools.combinations(range(len(c)),n):
            if not set(basic)<=set(P):continue
            for Q in itertools.combinations(small,n):
                if not set(dual)<=set(Q):continue
                x=np.full(c.shape,F(0),object);v=np.full(b.shape,F(0),object)
                if n:
                    B=sp.Matrix(A[np.ix_(Q,P)])
                    if not B.det():continue
                    Z=B.inv()
                    x[list(P)]=[F(j) for j in Z*sp.Matrix(b[list(Q)])]
                    v[list(Q)]=[F(j) for j in Z.T*sp.Matrix(c[list(P)])]
                if min(*x,*v)>=0 and min(b-A@x)>=0 and min(A.T@v-c)>=0 and c@x==b@v:
                    return x,v,c@x
    raise AssertionError('No exact primal and dual pair')

def main():
    ctrl=pd.read_csv(R/'ctss_controls.csv')
    bg=pd.read_csv(R/'ctss_ambient.csv')
    names='CTSS PTPRC CD68 CD14 PECAM1 RAMP2 ESAM'.split()
    out=[]
    certificates=[]
    robust=[]
    for i,d in ctrl.groupby('specimen'):
        m=d.set_index('symbol').loc[names]
        refs=bg[bg.specimen==i]
        cols=[(m.my_counts,int(m.total_my.iloc[0]))]+[(z[names],int(z.total)) for _,z in refs.iterrows()]
        obs=(m.end_counts,int(m.total_end.iloc[0]))
        def probabilities(c):
            x,n=c
            a=np.array([F(int(v),n) for v in x])
            assert sum(a)<1
            return np.r_[a,F(1)-sum(a)]
        y=probabilities(obs)
        a=np.array([probabilities(s) for s in cols]).T
        # No cap for the sensitivity test. When CTSS alone changes by k, absorb
        # the column normalization into the mixture weights. At a given optimum
        # the residual sum implies the simplex constraint automatically.
        x0,v0,u0=rational(a[1:,:],y[1:],a[0])
        tipping=y[0]/u0
        assert tipping>=1
        z=a.copy()
        z[0]*=tipping
        w0=x0*z.sum(axis=0)
        assert sum(w0)<=1 and (z@x0)[0]==y[0]
        # One-sided simultaneous intervals under a conditional molecule model.
        # 5 specimens, 5 profiles, 8 categories. Use only one side per entry.
        alpha=.05/(5*5*8)
        def intervals(p,T):
            h=np.array([int(f*T) for f in p])
            lower=stats.beta.ppf(alpha,h,T-h+1)
            upper=stats.beta.ppf(1-alpha,h+1,T-h)
            lower[h==0]=0
            upper[h==T]=1
            return lower,upper
        yl,yh=intervals(y,obs[1])
        q=[intervals(a[:,j],s[1]) for j,s in enumerate(cols)]
        v_lo=np.column_stack([r[0] for r in q])
        v_hi=np.column_stack([r[1] for r in q])
        # Solve the relaxed problem on outward rounded endpoints.
        T=10**11
        down=lambda z:F(int(np.floor(z*T)),T)
        up=lambda z:F(int(np.ceil(z*T)),T)
        xr,vr,ur=rational(np.vectorize(down,otypes=[object])(v_lo[1:]),np.vectorize(up,otypes=[object])(yh[1:]),
                          np.vectorize(up,otypes=[object])(v_hi[0]))
        robust.append(dict(specimen=i,tip=float(tipping),exact_tip=str(tipping),min_share_at_2=float(max(0,1-2/tipping)),
                   min_share_at_4=float(max(0,1-4/tipping)),conditional_count_lower=float(max(0,1-ur/down(yl[0]))),
                   conditional_tip_lower=float(down(yl[0])/ur),n_total=obs[1],dual=" ".join(map(str,v0)),primal=" ".join(map(str,x0))))
        for cap in [F(0),F(1,10),F(1,5),F(1)]:
            # Together the marker rows and complement give nonnegativity in every category other than CTSS.
            # Add the unit simplex and the sum of all ambient fractions.
            A=np.vstack([a[1:,:],np.full(4,F(1)),[F(0),F(1),F(1),F(1)]])
            b=np.r_[y[1:],F(1),cap]
            c=a[0]
            x,v,u=rational(A,b,c)
            t=min(F(1),y[0]/u) if u else F(1)
            w=x*t
            native=y-a@w
            assert np.min(native)>=0 and sum(native)+sum(w)==1
            residual=native[0]/y[0]
            assert residual==max(F(0),1-u/y[0])
            out.append(dict(specimen=i,cap=float(cap),end_counts=int(obs[0].iloc[0]),required_share=float(residual),explained_share=float(1-residual),
                 my=float(w[0]),ambient=float(sum(w[1:])),native_mass=float(sum(native)),required_CPM=float(native[0]*1000000)))
            certificates.append(dict(specimen=i,cap=str(cap),optimum=str(u),remaining=str(residual),scale=str(t),
                   primal=" ".join(map(str,x)),dual=" ".join(map(str,v))))
    save(out,"ctss_mixture")
    save(robust,"ctss_robust")
    save(certificates,"ctss_mixture_exact")

if __name__=="__main__":
    main()
