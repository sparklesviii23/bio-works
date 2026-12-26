"""Sharp ANCOVA range when only a subset has a follow-up measurement."""
from met_trial import *
import scipy.optimize as so

def vectors(n):
    k=np.arange(n)*2*np.pi/n
    v=np.sqrt(2/n)*np.cos(k)
    w=np.sqrt(2/n)*np.sin(k)
    assert np.allclose([v.sum(),w.sum(),v@v,w@w,v@w],[0,0,1,1,0],atol=1.e-11)
    return v,w

def witness(N,n,x,sx,y,sy,h,w,sign,rho):
    # h is the retained share of each centered baseline sum of squares.
    d=N-n
    S=(N-1)*sx**2
    g=np.sqrt(S*d/(N*n))
    q=sign*np.sqrt(1-h)*g
    A=(n-1)*sy**2
    rows=[]
    xmin=9999
    xmax=-9999
    for i in range(len(n)):
        v,r=vectors(n[i])
        baseline=x[i]+q[i]+np.sqrt(h*S[i])*v
        full=np.r_[baseline,np.full(d[i],x[i]-n[i]*q[i]/d[i])]
        post=y[i]+np.sqrt(A[i])*(rho*v+np.sqrt(1-rho*rho)*r)
        assert np.isclose(full.std(ddof=1),sx[i],atol=1e-8,rtol=0) and np.isclose(full.mean(),x[i])
        assert np.isclose(post.std(ddof=1),sy[i],atol=1e-8,rtol=0) and np.isclose(post.mean(),y[i])
        xmin=min(xmin,full.min(),post.min())
        xmax=max(xmax,full.max(),post.max())
        rows.append(np.column_stack((np.eye(4)[[i]*n[i]],baseline,post)))
    a=np.vstack(rows)
    coef,*_=np.linalg.lstsq(a[:,:-1],a[:,-1],rcond=None)
    diff=w@coef[:-1]
    slope=rho*np.sqrt(S*A).sum()/(np.sqrt(h)*S.sum())
    prediction=w@y-slope*(w@(x+q))
    assert np.isclose(diff,prediction,rtol=2e-8,atol=1e-7)
    return diff,xmin,xmax

def run():
    N,n,x,sx,a,sa,b,sb,_=parse()
    S=(N-1)*sx**2
    g=np.sqrt(S*(N-n)/(N*n))
    rows=[]
    tipping=[]
    diverge=[]
    for src,y,sy in [('primary',a,sa),('secondary',b,sb)]:
        T=(n-1)*sy**2
        R=np.sqrt(S*T).sum()/S.sum()
        ratios=np.sqrt(T/S)
        assert ratios.max()<2*R
        for label,w in contrasts.items():
            w=np.array(w)
            sign=np.sign(w)*np.sign(w@x)
            sign[sign==0]=1
            X,Y=abs(w@x),w@y
            G=np.abs(w)@g
            def width(h):
                return R*(X+np.sqrt(1-h)*G)/np.sqrt(h)
            if abs(Y)<=width(1):threshold=1.
            else:
                threshold=so.brentq(lambda h:abs(Y)-width(h),1.e-10,1,xtol=1e-14)
                assert abs(abs(Y)-width(threshold))<1e-8
            tipping.append(dict(source=src,contrast=label,baseline=X,followup=Y,G=G,R=R,
                       max_ratio=ratios.max(),highest_share_allowing_zero=threshold,
                       zero_possible_at_one=abs(Y)<=width(1)))
            for h in [1.,.99,.95,.9,.8,.5,.25,.01]:
                vals=[witness(N,n,x,sx,y,sy,h,w,sign,rho) for rho in (-1,1)]
                low,high=Y-width(h),Y+width(h)
                d=np.sort([v[0] for v in vals])
                assert np.allclose(d,[low,high],rtol=1.e-9,atol=1.e-8)
                rows.append(dict(source=src,contrast=label,share=h,slope_cap=R/np.sqrt(h),
                              low=low,high=high,fit_error=max(abs(d-np.array([low,high]))),
                              min_input=min(v[1] for v in vals),max_input=max(v[2] for v in vals)))
            if label=="drug_main":
                assert np.array_equal(sign,[-1.,1.,-1.,1.])
                for h in [1.e-2,1.e-4,1.e-6,1.e-8]:
                    for rho in [-1,1]:
                        v,lo,hi=witness(N,n,x,sx,y,sy,h,w,sign,rho)
                        assert lo>=0 and hi<=800
                        diverge.append(dict(source=src,share=h,correlation=rho,adjusted_contrast=v,
                                           min_input=lo,max_input=hi))
                # All h in (0,1] for this sign pattern. Bound each interval directly.
                centers=x-n*sign*g/(N-n)
                assert min(centers.min(),x.min())>=0 and max(centers.max(),x.max())<=800
                mx=g+np.sqrt(S*2/n)
                assert np.min(x-mx)>0 and np.max(x+mx)<800
                assert np.min(y-np.sqrt(T*2/n))>=0 and np.max(y+np.sqrt(T*2/n))<=800
    save(rows,"met_retention")
    save(tipping,"met_tipping")
    save(diverge,"met_witness")

if __name__=="__main__":run()
