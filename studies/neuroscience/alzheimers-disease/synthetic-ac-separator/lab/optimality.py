"""Dual certificates for the selected 12-visit design on the discrete screen.

Only the slow A vs B contrast is needed to upper-bound a maximin optimum.
Bounds apply to the finite discovery moments and fixed waveform library.
"""
from .design import *
from scipy.optimize import minimize
from scipy.linalg import solve,eigvalsh

def reduce_design(m):
    # Condition on the mandatory visits while estimating the nuisance terms.
    U,V,D,lookup=info(m,SENSOR)
    days=m.days
    fixed=np.flatnonzero(np.isin(days[1:],[-16,0,days[-1]]))
    ix=lookup[fixed].ravel()
    inv=np.linalg.inv(V[np.ix_(ix,ix)])
    C=np.linalg.inv(D[ix].T@inv@D[ix])
    a=C@(D[ix].T@inv@U[ix,1])
    fitted=inv@(U[ix,1]-D[ix]@a)
    base=fitted@U[ix,1]
    admissible=np.min(abs(days[1:,None]-np.array([DAY0,-16,0,days[-1]])[None,:]),axis=1)>=3
    remain=days[1:][admissible]
    j=lookup[admissible].ravel()
    b=V[np.ix_(j,ix)]
    Z=D[j]-b@inv@D[ix]
    K=V[np.ix_(j,j)]-b@inv@b.T+Z@C@Z.T
    x=U[j,1]-D[j]@a-b@fitted
    std=np.sqrt(K.diagonal())
    K=K/np.outer(std,std)
    return remain,float(base),x/std,(K+K.T)/2

def select_linear(t,g,k):
    # Maximum-weight k-day subset with three-day minimum spacing.
    n=len(t)
    pred=np.searchsorted(t,t-3,side='right')
    m=np.full((k+1,n+1),-np.inf)
    m[0]=0
    for j in range(1,k+1):
        m[j,1:]=np.maximum.accumulate(g+m[j-1,pred])
    best=m[k,n]
    idx=[];i=n
    while k>0:
        if m[k,i]==m[k,i-1]:i-=1
        else:
            idx.append(i-1);i=pred[i-1];k-=1
    return best,np.array(idx[::-1])

def score(K,b,cols):
    i=np.stack([2*cols,2*cols+1],axis=1).ravel()
    return float(b[i]@solve(K[np.ix_(i,i)],b[i],assume_a='pos'))

class Bound:
    def __init__(self,K,b):
        self.b=b
        self.d=eigvalsh(K,subset_by_index=[0,0])[0]*.9999
        assert self.d>0
        self.L=K-self.d*np.eye(len(b))
    def eval(self,w):
        v=np.repeat(w,2)
        m=self.L*v[None,:]
        m.flat[::len(m)+1]+=self.d
        z=solve(m,self.b,assume_a='gen',check_finite=False)
        return self.b@(z*v),self.d*(z.reshape(-1,2)**2).sum(1)
    def upper(self,t,k,w):
        v,g=self.eval(w)
        s,ix=select_linear(t,g,k)
        return v+(s-w@g),ix

def certify(name,model,entry):
    t,base,b,K=reduce_design(model)
    k=8
    original=np.flatnonzero(np.isin(t,[int(v) for v in entry['days'].split()]))
    d2=base+score(K,b,original)
    assert np.isclose(d2,float(entry['d_AB'])**2,rtol=3e-7,atol=1.e-12)
    bd=Bound(K,b)
    # A numerical optimizer only selects a dual witness. The upper bound
    # follows from evaluating that witness, including the final DP term.
    scale=max(d2,1.e-16)
    def obj(w):
        v,g=bd.eval(w)
        return -v/scale,-g/scale
    A=((t[None,:]>=t[:,None])&(t[None,:]<t[:,None]+3)).astype(float)
    one=np.ones(len(t))
    con=[dict(type='eq',fun=lambda w:w.sum()-k,jac=lambda w:one),
         dict(type='ineq',fun=lambda w:1-A@w,jac=lambda w:-A)]
    res=minimize(obj,one*k/len(t),jac=True,method='SLSQP',constraints=con,
                 bounds=[(0.,1.)]*len(t),options=dict(ftol=5.e-10,maxiter=110))
    w=res.x.clip(0,1)
    u,candidate=bd.upper(t,k,w)
    _,rnd=select_linear(t,w,k)
    best=max(score(K,b,rnd),score(K,b,candidate),score(K,b,original))+base
    upper=base+u+1.e-10
    assert upper>=best-1.e-9
    return dict(waveform=name,screen_d=float(entry['worst_d']),slow_AB_d=np.sqrt(d2),upper_d=np.sqrt(upper),
                relative_floor=float(entry['worst_d'])/np.sqrt(upper),minimum_eigenvalue_floor=bd.d,
                dual_solver_converged=bool(res.success),iterations=res.nit,
                relaxed_AB_d=np.sqrt(base+bd.eval(w)[0]),rounded_AB_d=np.sqrt(best),
                rounded_days=' '.join(map(str,sorted([DAY0,-16,0,model.days[-1],*t[rnd]]))))

def restrict(t,s,b,K,inc,ex):
    i=np.array([q for y in inc for q in [2*np.where(t==y)[0][0],2*np.where(t==y)[0][0]+1]],int)
    ok=np.array([y not in ex and all(abs(y-x)>=3 for x in inc) for y in t])
    j=np.ravel(np.array([2*np.flatnonzero(ok),2*np.flatnonzero(ok)+1]).T)
    z=np.linalg.inv(K[np.ix_(i,i)])
    C=K[np.ix_(j,i)]
    D=K[np.ix_(j,j)]-C@z@C.T
    std=np.sqrt(D.diagonal())
    return t[ok],s+b[i]@z@b[i],(b[j]-C@z@b[i])/std,D/np.outer(std,std)

def tighten(name,reduced):
    out=[]
    middle=int(name[3:])
    block=[middle-1,middle,middle+1]
    for v in [None,*block]:
        inc=[] if v is None else [v]
        t,base,b,K=restrict(*reduced,inc,block)
        k=8-len(inc)
        d=np.full_like(b,.18);d[1::2]=.44
        A=((t[None,:]>=t[:,None])&(t[None,:]<t[:,None]+3)).astype(float)
        one=np.ones(len(t))
        con=[dict(type='eq',fun=lambda w:w.sum()-k,jac=lambda w:one),
             dict(type='ineq',fun=lambda w:1-A@w,jac=lambda w:-A)]
        best=1.e6
        for rep in range(2):
            bd=Bound(K/np.sqrt(np.outer(d,d)),b/np.sqrt(d))
            def obj(w):
                value,g=bd.eval(w)
                return -value/.06,-g/.06
            res=minimize(obj,one*k/len(t),jac=True,method='SLSQP',constraints=con,
                         bounds=[(0.,1.)]*len(t),options=dict(ftol=5.e-9,maxiter=96))
            w=res.x.clip(0,1)
            u,_=bd.upper(t,k,w)
            best=min(best,np.sqrt(base+u+1.e-10))
            d[1::2]=.27+np.minimum(w*5,1)*.10
        out.append(dict(waveform=name,block=' '.join(map(str,block)),included=v if inc else 'none',
                        remaining=k,base_information=base,upper_d=best))
    return out

def run():
    data=[t for t in read_csv('screen') if t['design']=='D4' and t['method']=='optimized_12' and t['h_days']=='90']
    p=people(DISC,91,Scenario())
    rows=[];branches=[]
    for r in data:
        name=r['waveform']
        e=exposure(p,plan(name),Scenario())
        m=Theory.from_sample(assemble(response(e,90.),panels(e,dates(name),'D4')))
        out=certify(name,m,r)
        if name in ('gap84','gap90'):
            branch=tighten(name,reduce_design(m))
            branches.extend(branch)
            out['upper_d']=min(out['upper_d'],max(z['upper_d'] for z in branch))
            out['relative_floor']=out['screen_d']/out['upper_d']
        rows.append(out)
        print(name,round(out['screen_d'],6),round(out['upper_d'],6),out['iterations'],flush=True)
    write_csv('optimality',rows)
    write_csv('branches',branches)
if __name__=='__main__':run()
