"""Independent aggregate exposure calculation. Historical model inputs only.
The model is not validated for patients or for treatment selection."""
from common import np,pd,save
from safety import d,n,y,q,prev,cop,fitpredict,base
from scipy.linalg import expm
from functools import lru_cache

# Rows and columns follow the archived equilibrium balances. Concentrations in pM.
LT=np.array([30.,15.,12.,25.,30.])
kd=np.array([43.,10.8,67.8,7480.,77.4])
K=np.array([[0,1/43,1/9.2],[0,1/10.8,1/5.1],[0,1/67.8,1/33.4],
            [1/627.6,1/6430,1/21.6],[1/59.2,1/88.6,1/20.7]])
H=np.array([[0,.002,0],[0,.002,0],[0,.002,.002],[1/45.2,0,0],[1/10.3,0,0]])
pools=np.array([[30.,20.,20.,60.,10.,10.],[10.,60.,40.,5.,50.,20.]])
generator=np.array([[-.273,0,0],[.273,-.664/3.6,.487/1.71],[0,.487/3.6,-.487/1.71]])

@lru_cache(None)
def equilibrium(steps):
    xx=np.r_[0,np.geomspace(.01,2e6,steps)]
    c=1+xx[:,None,None]/kd
    r,s=np.split(pools,2,axis=1)
    # Eliminate five ligand coordinates analytically. Alternate receptor
    # updates in positive coordinates. Check all eleven conservation equations.
    v,w=r,s
    for it in range(500):
        f=v@K.T
        g=w@H.T
        lig=LT/(c+f*(1+g))
        a=r/(1+(lig*(1+g))@K)
        b=s/(1+(lig*f)@H)
        err=max(abs(a-v).max(),abs(b-w).max())
        v,w=a,b
        if err<2e-13:break
    else: raise ArithmeticError("Equilibrium")
    f=v@K.T
    g=w@H.T
    residual=max(abs(lig*(c+f*(1+g))/LT-1).max(),
                 abs(v*(1+(lig*(1+g))@K)/r-1).max(),
                 abs(w*(1+(lig*f)@H)/s-1).max())
    assert residual<1e-12
    active=lig*f*g
    yy=np.column_stack((active[:,0,3:].sum(1),active[:,1,:3].sum(1)))
    return xx,yy/yy[0],residual,it

def lag(a,dt,tau,initial):
    prev=initial
    fraction=-np.expm1(-dt/tau)
    out=[]
    for s in a:
        prev=prev+(s-prev)*fraction
        out.append(prev)
    return np.array(out)

@lru_cache(None)
def components(model,dt,steps):
    # The source specifies a fixed nominal participant and three trial inputs.
    grid=np.arange(0,443+dt/2,dt)
    kernel=expm(generator*dt)
    weights=np.zeros((len(grid),3))
    weights[0,0]=1.
    for i in range(1,len(grid)):
        weights[i]=kernel@weights[i-1]
    assert np.min(weights)>=-1e-15
    impulses=np.zeros(len(grid))
    impulses[::round(21/dt)]=[.3,.7,.7][model]
    if model==2:impulses[0]=.3
    conc=np.convolve(impulses,weights[:,1])[:len(grid)]*(.659*70/3.6)
    xx,curves,_,_=equilibrium(steps)
    drug=conc*(.01*1e9/78000)
    assert np.min(drug)>=0 and drug.max()<=xx[-1]
    drivers=np.stack([1-np.interp(drug,xx,b) for b in curves.T],axis=1)
    muc,bm=lag(drivers,dt,.25,0).T
    denom=1-.18*lag(lag(bm,dt,14.,0),dt,8.,0)
    assert denom.min()>0
    return grid,muc,denom

def exposures(dt=.5,steps=240,classes=None):
    out=[]
    for r in d.itertuples():
        total=np.zeros(2)
        ratio=(r.fc34 if classes is None else classes[r.Index])/.51
        source=[(0,32/74),(1,42/74)] if r.trial=="PULSAR" else [(2,1.)]
        for j,w in source:
            x,z,p=components(j,dt,steps)
            sub=x<=r.days
            assert x[sub][-1]==r.days
            v=(1+(.5*(1+ratio)-1)*np.exp(-(1+ratio)*x))/(1+ratio)
            total+=w*np.trapezoid(np.stack((z,z*ratio/(2*p*v)))[:,sub],x[sub],axis=1)
        out.append(total)
    return np.array(out).T

W=d.infusion.values
PG=(16/65)/(20/98)
AT=(32/138)/(4/25)
def independent(x,fold):
    if fold==1:return x
    return x*(1+W*(PG-1))*(1+(138/163)*(AT-1))

def recover():
    m,i=exposures()
    assert np.max(abs(m-base))<2e-9
    rows=[]
    for dt,k in [(.5,240),(.5,960),(.25,960),(.125,1920),(.0625,3840)]:
        a,b=exposures(dt,k)
        _,_,err,it=equilibrium(k)
        for h in range(4):
            rows.append(dict(trial=d.trial[h],dt=dt,knots=k,balance_residual=err,iteration_count=it+1,
                             BMP=a[h],composite=b[h],BMP_change_percent=100*(a[h]/m[h]-1),
                             composite_change_percent=100*(b[h]/i[h]-1)))
    save(rows,"safety_features")
    rows=[]
    for h in range(4):
        for model,x in [("BMP",m[:,None]),("Independent",independent(i,h)[:,None]),
                        ("Copula",cop()*m[:,None]/base[:,None])]:
            fitted,beta=fitpredict(x,np.arange(4)!=h)
            old=prev[(prev.method==model)&(prev.trial==d.trial[h])].iloc[0]
            assert abs(fitted[h]-old.pred)<1e-7
            rows.append(dict(model=model,trial=d.trial[h],events=y[h],n=n[h],beta=beta,
                        archived_beta=old.beta,prediction=fitted[h],archived=old.pred,error=abs(fitted[h]-old.pred),
                        absolute_error_pp=100*abs(fitted[h]-q[h])))
    save(rows,"safety_recovery")
    return pd.DataFrame(rows)

if __name__=="__main__":
    v=recover()
    print(v.groupby("model").agg({"error":"max","absolute_error_pp":"mean"}))
