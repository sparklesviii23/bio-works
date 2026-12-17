"""Order constraints from published mass and load panels. Aggregate outputs only."""
from loadplot import recover, matches, study
from common import np, pd, save
from scipy import stats
from scipy.optimize import linprog


def axes():
    """Read the printed tick positions. Output linear scale with its offset."""
    a,b=study()
    ims=[np.array(p.images[0].image.convert('RGB')).min(axis=2) for p in (a.pages[11],b.pages[5])]
    def ticks(c):
        return np.array([s.mean()+.5 for s in np.split(c,np.where(np.diff(c)>1)[0]+1)])
    main=ticks(np.where(ims[0][692:701,:750].max(axis=0)<235)[0])
    supp=ticks(np.where(ims[1][516:523].max(axis=0)<235)[0])
    m=ticks(np.where(ims[1][:510,134:140].max(axis=1)<235)[0])
    specs=[(main,[-40,-20,0]),(supp[:7],np.arange(-60,61,20)),(supp[7:],[-60,-40,-20,0,20]),(m,-10*np.arange(8))]
    out=[]
    for nm,(loc,val) in zip(['mPAP','PVR','Ea','mass'],specs):
        slope,origin=np.polyfit(val,loc,1)
        res=loc-origin-slope*np.array(val)
        assert np.max(abs(res))<.7
        out.append(dict(axis=nm,ticks=len(loc),px_per_unit=slope,origin=origin,max_residual_px=abs(res).max()))
    return pd.DataFrame(out)


def order(X,y,L=np.inf,dx=None,dy=0):
    """Minimum uniform residual of a monotone function through the origin.
    With errors, return a universal lower bound from the largest possible costs.
    X is a batch of n-by-3 matrices. y is a common n-vector.
    """
    if dx is None: dx=np.zeros(3)
    # A true load x_i is in X_i plus or minus dx. At the origin there is no error.
    # D_ij is an upper bound on the positive part of x_i - x_j in the max norm.
    def cost(Z):
        d=Z.max(axis=-1)
        if np.isfinite(L): return L*d.clip(min=0)
        return np.where(d>0,np.inf,0.)
    A=cost(X[:,:,None,:]-X[:,None,:,:]+2*dx)
    B=cost(X+dx)
    C=cost(-X+dx)
    pair=(y[:,None]-y[None,:]-A).max(axis=(1,2))/2
    low=(y-B).max(axis=1)
    high=(y+C).min(axis=1)
    z=np.zeros(len(X))
    zero=np.maximum.reduce([low,-high,pair,z])
    anyd=np.maximum.reduce([pair,(low-high)/2,z])
    return pd.DataFrame(dict(fixed=(zero-dy).clip(min=0),free=(anyd-dy).clip(min=0),pair=(pair-dy).clip(min=0),intercept_min=low-dy,intercept_max=high+dy))


def validate(X,y,L):
    # Independent optimization in the function values at the n points and zero.
    N=len(y)
    F=np.vstack((X,np.zeros((1,3))))
    E=np.eye(N+1)
    obj=E[-1].copy()
    E[-1]=0
    d=(F[:,None,:]-F[None,:,:]).max(axis=2).clip(min=0)
    if np.isinf(L):
        i,j=np.where(d==0)
        rhs=np.zeros(len(i))
    else:
        i,j=np.where(d>=0)
        rhs=d[i,j]*L
    A=np.vstack([E[i]-E[j],E[:-1]-obj,-E[:-1]-obj])
    b=np.r_[rhs,y,-y]
    fit=linprog(obj,A_ub=A,b_ub=b,bounds=(None,None))
    assert fit.success
    return abs(fit.fun-order(X[None],y,L).at[0,'fixed'])


def discard(Z, y, dx, dy, delta, anchor):
    """Minimum deletions at zero read error. A lower bound for interval data.
    Comparability gives a transitive strict partial order. Dilworth's theorem
    reduces minimum deletion to maximum matching in its split graph.
    """
    from scipy.sparse import csr_matrix
    from scipy.sparse.csgraph import maximum_bipartite_matching
    n=len(y)
    d=delta+dy
    S=np.zeros(len(Z),int)
    for k in range(0,len(Z),512):
        X=Z[k:k+512]
        forced=np.zeros((len(X),n),bool)
        if anchor:
            forced=((X+dx<=0).all(axis=2)&(y>d))|((X-dx>=0).all(axis=2)&(y<-d))
        E=(X[:,:,None,:]+2*dx<=X[:,None,:,:]).all(axis=3)
        E&=(y[:,None]-y[None,:]>2*d)
        E&=(~forced[:,:,None])&(~forced[:,None,:])
        bits=np.packbits(E.reshape(len(X),-1),axis=1)
        keys,g=np.unique(bits,axis=0,return_inverse=True)
        M=[]
        for key in keys:
            A=np.unpackbits(key)[:n*n].reshape(n,n)
            assert not (A@A>A*len(A)).any()
            m=maximum_bipartite_matching(csr_matrix(A),perm_type='column')
            M.append((m>=0).sum())
        S[k:k+len(X)]=forced.sum(axis=1)+np.array(M)[g]
    return S


def deletion_demo():
    """Independent exhaustive comparison for small instances."""
    out=[]
    rng=np.random.default_rng(8636)
    for n in (6,8):
        masks=(np.arange(2**n)[:,None]>>np.arange(n))%2>0
        for anchor in (False,True):
            for rep in range(12):
                z=rng.integers(-2,3,(n,3)).astype(float)
                y=rng.integers(-4,5,n).astype(float)
                e=rep%3
                d=int(discard(z[None],y,0,0,e,anchor)[0])
                # Enumerate retained sets and use the extension criterion.
                u=(z[:,None,:]<=z[None,:,:]).all(axis=2)&(y[:,None]-y[None,:]>2*e)
                bad=np.einsum('bi,ij,bj->b',masks,u,masks)
                if anchor:
                    bad|=(masks&(((z<=0).all(axis=1)&(y>e))|((z>=0).all(axis=1)&(y<-e)))).any(axis=1)
                exact=n-masks[~bad].sum(axis=1).max()
                assert d==exact
                out.append(dict(n=n,anchor=anchor,repeat_id=rep,match=d,exhaustive=exact))
    save(out,'pv_deletion_check')

def run():
    t=axes()
    save(t,'pv_axis_calibration')
    a=t.origin.to_numpy()
    s=t.px_per_unit.to_numpy()
    x=recover()
    X=(x[:,:,0].T-a[:3])/s[:3]
    y=(x[0,:,1]-a[3])/s[3]
    qc=[]
    for j,key in enumerate(['mPAP','PVR','Ea']):
        sub=X[:,j]>-10
        assert sub.sum()==[7,8,7][j]
        if j==0:assert np.array_equal(sub,np.arange(28)>=21)
        z=(x[j,:,1]-a[3])/s[3]
        p=stats.ttest_1samp(z[sub],0).pvalue
        assert [round(p,3)==.003,p<.001,round(p,2)==.02][j]
        qc.append(dict(group=key,n=sub.sum(),mass_decline=(z[sub]<0).sum(),mean=z[sub].mean(),median=np.median(z[sub]),paired_t_p=p,closest_to_cutoff_px=np.min(abs(X[:,j]+10))*s[j],min_abs_mass=min(abs(z[sub]))))
    save(qc,'pv_threshold_qc')
    rows=[]
    # Restrict to the red group. A calculation for the whole sample would give
    # the same intersection because the green group all passed the mPAP cutoff.
    for eps in [1,5,7,9,10,12,15,20,30]:
        ma,mb=[matches(x[0,-7:,1],x[j,-7:,1],eps) for j in (1,2)]
        ia,ib=np.repeat(ma,len(mb),axis=0),np.tile(mb,(len(ma),1))
        Z=np.stack([np.broadcast_to(X[-7:,0],ia.shape),X[-7:,1][ia],X[-7:,2][ib]],axis=-1)
        for k in [0,1,2,4,8]:
            dx=k/s[:3]
            dy=k/abs(s[3])
            for cut in [-10,0]:
                mask=np.logical_and((Z-dx>=cut).all(axis=2),y[-7:]+dy<0)
                possible=np.logical_and((Z+dx>=cut).all(axis=2),y[-7:]-dy<0)
                if cut==-10:
                    # For a nonresponse the drop must be strictly smaller than 10%.
                    mask=np.logical_and((Z-dx>cut).all(axis=2),y[-7:]+dy<0)
                    possible=np.logical_and((Z+dx>cut).all(axis=2),y[-7:]-dy<0)
                rows.append(dict(match_px=eps,reading_px=k,threshold=cut,maps=len(ia),at_least=mask.sum(axis=1).min(),at_most=possible.sum(axis=1).max(),min_largest_decline_g=np.where(mask,-y[-7:]-dy,0).max(axis=1).min()))
    save(rows,'pv_threshold_intersection')
    rng=np.random.default_rng(12837)
    tests=[]
    for j in range(30):
        u,v=(X,y) if j==0 else (rng.normal(size=(10,3)),rng.normal(size=10))
        for L in [0,.5,1,2,np.inf]:
            err=validate(u,v,L)
            assert err<1e-8
            tests.append(dict(trial=j,L=str(L),error=err))
    save(tests,'pv_order_check')
    rows=[]
    dr=[]
    deletion_demo()
    for e in [1,5]:
        ma,mb=[matches(x[0,:,1],x[j,:,1],e) for j in (1,2)]
        ia,ib=np.repeat(ma,len(mb),axis=0),np.tile(mb,(len(ma),1))
        Z=np.stack([np.broadcast_to(X[:,0],ia.shape),X[ia,1],X[ib,2]],axis=-1)
        for k in [0,2]:
            for delta in [0,2.5,5,10,15,20]:
                for anchored in (False,True):
                    S=discard(Z,y,k/s[:3],k/abs(s[3]),delta,anchored)
                    dr.append(dict(match_px=e,reading_px=k,tolerance_g=delta,anchor=anchored,maps=len(Z),min_deletions=S.min(),max_deletions=S.max()))
        for k in [0,1,2,4]:
            for L in [0,.5,1,2,np.inf]:
                V=pd.concat([order(p,y,L,k/s[:3],k/abs(s[3])) for p in np.array_split(Z,1+len(Z)//192)],ignore_index=True)
                rows.append(dict(match_px=e,reading_px=k,L=str(L),maps=len(V),fixed_min=V.fixed.min(),fixed_max=V.fixed.max(),free_min=V.free.min(),free_max=V.free.max(),pair_min=V.pair.min(),pair_max=V.pair.max()))
    save(rows,'pv_order')
    save(dr,'pv_deletions')


if __name__=='__main__':run()
