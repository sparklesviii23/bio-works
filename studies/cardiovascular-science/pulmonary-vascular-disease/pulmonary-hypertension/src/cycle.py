"""Feasibility of periodic bounded inflow from interval measurements. Time is in beats."""
from common import np,pd,save
from scipy.optimize import linprog

def unconstrained_frequency(L,U):
    """Minimum inverse time constant lambda=T/(RC), for a cap normalized to one."""
    assert len(L)==len(U) and np.all(L>=0) and np.all(U<=1)
    if np.any(L>U):return np.inf
    if np.all(L<=0) or np.all(U>=1):return 0.
    if np.any(U<=0) or np.any(L>=1):return np.inf
    n=len(L)
    dist=(np.arange(n)[None,:]-np.arange(n)[:,None])%n/n
    np.fill_diagonal(dist,1)
    with np.errstate(divide='ignore'):
        fall=(np.log(L)[:,None]-np.log(U)[None,:])/dist
        rise=(np.log1p(-U)[:,None]-np.log1p(-L)[None,:])/dist
    return max(0.,fall.max(),rise.max())

def rotation(L,U,phase,D):
    # Put the start of the off period at time zero. Observations run forward from it.
    t=(np.arange(len(L))/len(L)-phase)%1
    t[np.isclose(t,1,rtol=0,atol=1.e-13)]=0.
    ind=np.argsort(t)
    return t[ind],L[ind],U[ind],ind

def off_interval(t,l,u,D,minimum):
    # Pressure is c exp(-lambda t) for t<=D. Necessary pair constraints give an upper bound on lambda.
    off=t<=D+1.e-13
    idx=np.flatnonzero(off)
    if len(idx)==0:return minimum,np.inf
    i,j=np.triu_indices(len(idx),k=1)
    with np.errstate(divide='ignore'):
        m=(np.log(u[i])-np.log(l[j]))/(t[j]-t[i])
        b0=-np.log(l[off & (t>0.)])/t[off & (t>0.)]
    return minimum,min(np.min(m,initial=np.inf),np.min(b0,initial=np.inf))

def terms(t,l,u,D,w):
    """Lower and upper bounds on c = pressure at start of prescribed zero-flow interval."""
    quiet=t<=D+1e-13
    ta=t[~quiet];la=l[~quiet];ua=u[~quiet]
    power=np.exp(w*t)
    lower=(l[quiet]*power[quiet]).max(initial=0)
    # Continuous at w=0. Enforce periodicity at c.
    upper=-np.expm1(-(1-D)*w)/(-np.expm1(-w)) if w>0 else 1-D
    end_weight=np.exp(-(1-ta)*w)
    upper=min(upper,np.min(u*power),np.min(1-(1-ua)*end_weight,initial=1.))
    # Stable form of exp(wD) - (1-l_i) exp(w t_i). Truncate negative values.
    active=np.maximum(0.,1-(1-la)*np.exp(w*(ta-D)))*np.exp(w*D)
    ending=(la*end_weight).max(initial=0.)
    return lower,active,ending,upper

def build(t,l,u,D,w,c):
    """Independent forward reach and backward reconstruction of a piecewise constant witness."""
    if w<=0:return None
    off=t<=D+1e-13
    y=c*np.exp(-w*t)
    if (y[off]<l[off]-1.e-9).any() or (y[off]>u[off]+1.e-9).any():return None
    ts=np.r_[D,t[~off],1.]
    start=c*np.exp(-D*w)
    aa=np.r_[start,l[~off],c]
    bb=np.r_[start,u[~off],c]
    decay=np.exp(-np.diff(ts)*w)
    if (decay<1.e-15).any():return None
    for j,d in enumerate(decay):
        aa[j+1]=max(aa[j+1],d*aa[j])
        bb[j+1]=min(bb[j+1],d*bb[j]+1-d)
        if aa[j+1]>bb[j+1]+1.e-10:return None
    x=np.zeros(len(ts));x[-1]=c
    for j in reversed(range(len(decay))):
        d=decay[j]
        lower=max(aa[j],(x[j+1]-(1-d))/d)
        upper=min(bb[j],x[j+1]/d)
        if lower>upper+1.e-8:return None
        x[j]=(lower+upper)/2
    x[0]=start
    # Construct the exact normalized drive on each active interval.
    drive=(x[1:]-decay*x[:-1])/(1-decay)
    if (drive< -1.e-6).any() or (drive>1.+1.e-6).any():return None
    check=start
    error=0.
    for j,d in enumerate(decay):
        check=check*d+(1-d)*np.clip(drive[j],0,1)
        error=max(error,abs(check-x[j+1]))
    y[~off]=x[1:-1]
    error=max(error,float(max((l-y).max(),(y-u).max())))
    if error>1e-8:return None
    return dict(c=c,frequency=w,k=1/w,error=error,drive_max=drive.max(),height=y)

def fixed_phase(L,U,D,phase,minimum,limit=250):
    """Search w>0 by conservative interval exclusion. Leave undecided cases explicit."""
    t,l,u,ind=rotation(L,U,phase,D)
    low,high=off_interval(t,l,u,D,minimum)
    if high<low-1.e-10 or high<=0:return 'excluded',None
    # Avoid extreme exponential arguments. An unsearched tail is never used for exclusion.
    cap=400.
    if low>cap:return 'unresolved',None
    ambiguous=high>cap
    bound=min(high,cap)
    stack=[(low,bound,terms(t,l,u,D,low),terms(t,l,u,D,bound))]
    n=0
    while stack:
        a,b,left,right=stack.pop()
        n+=1
        if n>limit:return 'unresolved',None
        # The first lower bound increases, the third decreases, and each middle term has no interior minimum.
        lb=max(left[0],right[2],np.minimum(left[1],right[1]).max(initial=0.))
        if lb>right[3]+1.e-10:continue
        mid=(a+b)/2
        center=terms(t,l,u,D,mid)
        for w,obj in [(a,left),(mid,center),(b,right)]:
            if w<=1e-9:continue
            mini=max(obj[0],obj[2],obj[1].max(initial=0.))
            if mini<=obj[3]+1.e-11:
                c=(mini+obj[3])/2
                witness=build(t,l,u,D,w,c)
                if witness is not None:
                    witness.update(phase=phase,off=D,height=witness['height'][np.argsort(ind)])
                    return 'feasible',witness
        if b-a<=1.e-8:
            ambiguous=True
        else:
            stack.append((mid,b,center,right));stack.append((a,mid,left,center))
    return ('unresolved' if ambiguous else 'excluded'),None

def solve(p,H,D,error,refinement=16):
    """Find a witness or prove exclusion, including off periods starting between samples."""
    p=np.asarray(p,dtype=float);n=len(p)
    assert np.isfinite(p).all() and error>=0 and 0<D<1
    if H<=0:return dict(status='boundary',reason='nonpositive observed mean gradient')
    L=np.maximum(0.,(p-error)/H);U=np.minimum(1.,(p+error)/H)
    if np.any(U<0):return dict(status='boundary',reason='point below wedge even with tolerance')
    if np.any(L>1):return dict(status='boundary',reason='point above cap even with tolerance')
    minimum=unconstrained_frequency(L,U)
    if not np.isfinite(minimum):return dict(status='boundary',reason='cannot reach boundary in finite time')
    if np.all(L<=0):return dict(status='unresolved',reason='zero curve inside all ranges')
    base=dict(unrestricted_lambda=minimum,unrestricted_k_max=1/minimum if minimum>0 else np.inf)
    # At successive meshes of width delta, any unobserved continuous quiet interval of
    # length D contains a grid-aligned subinterval of length D-delta.
    candidate=np.arange(n,dtype=int)
    for K in [1,2,4,8,16,32,64]:
        if K>refinement:break
        cells=n*K
        possible=[]
        for i in candidate:
            # ceil of start on this mesh. Exact mesh-aligned phases certify existence.
            phase=float(i)/cells
            test,w=fixed_phase(L,U,D,phase,minimum)
            if test=='feasible':
                err=np.max(abs(w['height']*H-p))
                assert err<=error+1e-5
                return dict(**base,status='feasible',reason='constructed',mesh=K,phase=phase,
                    k_witness=w['k'],max_fit_error=err,return_residual=w['error']*H,
                    drive_fraction=w['drive_max'])
            test,_=fixed_phase(L,U,D-1/cells,phase,minimum)
            if test!='excluded':possible.append(i)
        if not possible:
            return dict(**base,status='excluded',reason='no admissible off interval',mesh=K)
        # Each retained cell ((i-1)/m, i/m] splits into two cells ending at 2i-1 and 2i.
        candidate=np.array([(2*i-j)%(2*cells) for i in possible for j in (0,1)],int)
    return dict(**base,status='unresolved',reason='mesh or numerical limit',mesh=K)

def grid_lp(L,U,w,D,phase):
    # Direct cyclic interval constraints. Used solely as an independent numerical check.
    n=len(L)
    a=np.eye(n);r=np.exp(-w/n)
    diff=np.roll(a,-1,axis=0)-a*r
    if D==0:cap=np.full(n,1-r)
    else:
        cap=[]
        for i in range(n):
            start=(i/n-phase)%1
            total=0.
            for j in (0,1):
                lo=max(start,D+j);hi=min(start+1/n,1+j)
                if hi>lo:total+=np.exp(-w*(start+1/n-hi))-np.exp(-w*(start+1/n-lo))
            cap.append(total)
    z=linprog(np.zeros(n),A_ub=np.vstack([diff,-diff]),b_ub=np.r_[cap,np.zeros(n)],bounds=np.column_stack([L,U]),method='highs')
    return z.success

def test():
    rng=np.random.default_rng(5392)
    rows=[]
    for j in range(160):
        n=int(rng.integers(10,38))
        w=float(rng.uniform(.25,7));D=float(rng.uniform(.25,.62));phase=float(rng.random())
        centers=.31+.135*np.cos((np.arange(n)/n-phase+D*.23)*2*np.pi)+rng.normal(0,.026,n)
        tol=rng.uniform(.015,.31)
        L=np.maximum(0.,centers-tol);U=np.minimum(1.,centers+tol)
        low=unconstrained_frequency(L,U)
        a=grid_lp(L,U,w,0,0)
        assert a==(w>=low-1.e-10)
        t,l,u,_=rotation(L,U,phase,D)
        o=terms(t,l,u,D,w)
        feasible=a and max(o[0],o[1].max(initial=0),o[2])<=o[3]+1.e-10
        b=grid_lp(L,U,w,D,phase)
        assert b==feasible, (j,b,feasible,low,w)
        if b:
            status,_=fixed_phase(L,U,D,phase,low)
            assert status=='feasible'
        rows.append(dict(test='fixed rate and arbitrary phase',n=n,unrestricted=int(a),quiet=int(b),agreement=True))
    for j in range(50):
        from wave import pulse
        n=32;D=.5;fraction=1-D
        k=float(rng.uniform(.08,1.8));w=1/k
        shift=rng.random()
        tt=(np.arange(n)/n-shift)%1
        peak=-np.expm1(-w*fraction)/(-np.expm1(-w));trough=peak*np.exp(-D*w)
        p=np.where(tt<D,peak*np.exp(-tt*w),1-(1-trough)*np.exp(-(tt-D)*w))
        sol=solve(p,1,D,.01,refinement=32)
        assert sol['status']=='feasible',sol
        rows.append(dict(test='simulated off-grid start',n=n,unrestricted=1,quiet=1,agreement=True))
    save(pd.DataFrame(rows).groupby('test').agg(tests=('n','size'),quiet_feasible=('quiet','sum'),cap_feasible=('unrestricted','sum'),all_pass=('agreement','all')).reset_index(),'cycle_verification')
if __name__=='__main__':test()
