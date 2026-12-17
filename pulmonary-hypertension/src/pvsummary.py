"""Conditional covariance bounds. Kremer et al., supplemental Tables S1 and S2."""
from common import np,pd,save
from scipy import stats
from loadplot import study
import re
def table():
    _,p=study()
    s=' '.join(p.pages[2].extract_text().replace('−','-').split())
    arr=np.array([float(i) for i in re.findall(r'%Δ(?:mPAP|PVR|Ea)\s+([+-]\d\.\d+)',s)])
    assert len(arr)==20
    Q=np.array([[.01,.15,.19],[.17,.20,.29],[-.34,-.41,-.65],[-.44,-.44,-.61],[.48,.35,.82],[-.43,-.33,-.31]])
    assert np.allclose(np.r_[arr[:12],arr[14:]],Q.ravel())
    assert np.allclose(arr[12:14],[.63,.49])
    return Q,arr[12:14]
def complete(a,b,c,Q,d):
    R=np.array([[1,a,b],[a,1,c],[b,c,1.]])
    S=np.vstack([Q,np.r_[d,d@np.linalg.solve(R[:2,:2],R[:2,2])]])
    fitted=S@np.linalg.solve(R,S.T)
    joint=np.block([[R,S.T],[S,fitted+np.diag(1-fitted.diagonal())]])
    assert np.min(np.linalg.eigvalsh(R))>0
    assert np.min(np.linalg.eigvalsh(joint)) > -1.e-10
    assert np.max(fitted.diagonal()) < 1+1e-10
    assert np.allclose(joint.diagonal(),1)
    return joint
def gram():
    Q,d=table()
    r=Q[0]
    b,c=.62,.55
    s=1-r**2
    h,l=b-r[0]*r[2],c-r[1]*r[2]
    a=r[0]*r[1]+(h*l+np.sqrt((s[0]*s[2]-h*h)*(s[1]*s[2]-l*l)))/s[2]
    lo=complete(-.16,1/19,15/19,Q,d)
    hi=complete(a,b,c,Q,d)
    names=['mass','edv','sv','ef','ees','ees_by_ea','ea']
    out=[]
    for t in np.linspace(0,1,101):
        A=(1-t)*lo+t*hi
        R=A[:3,:3]
        S=A[3:,:3]
        V=(S@np.linalg.solve(R,S.T)).diagonal()
        assert np.allclose(S[:-1],Q) and np.allclose(S[-1,:2],d)
        # Existence witness in 28-dimensional centered subspace. This is a
        # correlation calculation only. No subject-level data are estimated.
        e,X=np.linalg.eigh(A)
        Z=np.linalg.qr(np.column_stack([np.ones(28),np.eye(28)[:,:10]]))[0][:,1:]@(X*np.sqrt(np.maximum(0,e))).T
        err=np.abs(np.corrcoef(Z.T)-A).max()
        assert err<1e-10
        out.append(dict(t=t,a=R[0,1],b=R[0,2],c=R[1,2],ea_missing=S[-1,-1],min_eig_load=np.linalg.eigvalsh(R).min(),min_eig_full=e.min(),rank=np.linalg.matrix_rank(A,tol=1.e-10),err=err,**{'r2_'+key:v for key,v in zip(names,V)}))
    assert np.allclose([out[0]['r2_mass'],out[-1]['r2_mass']],[.19**2,1.])
    save(out,'pv_gram')
def exact():
    import sympy as sp
    # Certify simultaneously all 20 exact decimals with exact rational and
    # quadratic algebra. The last row has only two specified entries.
    Q, d = table()
    t = sp.Rational
    M = sp.Matrix([[t(str(v)) for v in x] for x in Q])
    v = sp.Matrix([t(str(z)) for z in d])
    r = M[0,:].T
    b,c = t(62,100), t(55,100)
    a = sp.Symbol("a")
    def corr(a,b,c):
        return sp.Matrix([[1,a,b],[a,1,c],[b,c,1]])
    roots=sp.solve((corr(a,b,c)-r*r.T).det(),a)
    A=max(roots,key=float)
    out=[]
    for label,R in [('lower',corr(t(-16,100),t(1,19),t(15,19))),('upper',corr(A,b,c))]:
        for k in (1,2,3):
            assert sp.simplify(R[:k,:k].det()).is_positive
        for i in range(7):
            if i<6:
                q=M[i,:].T
            else:
                q=v.col_join(sp.Matrix([(v.T*R[:2,:2].inv()*R[:2,2])[0]]))
            # Schur complement sign checked by exact determinants.
            J=R.row_join(q).col_join(q.T.row_join(sp.eye(1)))
            gap=sp.radsimp(sp.cancel(J.det()/R.det()))
            assert gap.is_nonnegative
            if i==0:assert sp.simplify(gap-(1-t(19,100)**2 if label=='lower' else 0))==0
            out.append(dict(bound=label,row=i+1,a=str(R[0,1]),b=str(R[0,2]),c=str(R[1,2]),residual_exact=str(gap),residual=float(gap)))
    save(out,'pv_gram_exact')

def signs():
    # Assume nearest-unit rounding (or the explicit strict inequality).
    out=[]
    for pop,n,pup,shown in [('mPAP',7,.0035,'0.003'),('PVR',8,.001,'<0.001'),('Ea',7,.025,'0.02')]:
        t=stats.t.isf(pup/2,n-1)
        z=stats.norm.isf(pup/2)
        out.append(dict(group=pop,n=n,p_print=shown,p_upper=pup,t_min=t,paired_t_at_least=int(np.ceil(n*t*t/(n-1+t*t))),normal_signed_rank_at_least=int(np.ceil(z*z)),exact_signed_rank_at_least=int(np.ceil(1-np.log2(pup))),smallest_exact_p=2.**(1-n)))
    save(out,'pv_sign_limits')
if __name__=='__main__':
    gram()
    exact()
    signs()
