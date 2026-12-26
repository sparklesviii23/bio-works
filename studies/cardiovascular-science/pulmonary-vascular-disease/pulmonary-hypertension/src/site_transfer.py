"""Transfer to a single chart and an empirical bound for a common linear fit."""
from common import np,pd,S,A,B,save,PR
from clinical import datasets,errors
from scipy.optimize import brentq
import sympy as sy
from pathlib import Path
import hashlib

HASH="0e344be1810d2df559e6d51b48628cc2b64fb51ec6e2bd3be46619698c365808"
modes=["clinical","standard mean","mean","matrix contrast","separate"]
names=["CTEPH","LVF"]

def design(z,training,mode):
    f=z[["age","female","sPAP"]].to_numpy(float)
    if mode=="standard mean":
        col=(z[S]-training[S].mean())/training[S].std()
        u=col.mean(axis=1)
    elif mode=="mean":u=z[S].mean(axis=1)
    elif mode=="matrix contrast":u=z[A].mean(axis=1)-z[B].mean(axis=1)
    elif mode=="separate":u=z[S].values
    else:
        assert mode=="clinical"
        return np.c_[np.ones(len(z)),f]
    return np.c_[np.ones(len(z)),f,u]

def prepared():
    assert hashlib.sha256(Path('paper/plans/transfer.tex').read_bytes()).hexdigest()==HASH
    a,b=datasets()
    # Read the deposited table independently from the archive and check all 497 values.
    f=next((PR/"p4/data").glob("GSE249696*txt.gz"))
    v=pd.read_csv(f,sep="\t",low_memory=False)
    cols=[c for c in v.columns[8:] if "BL" in c]
    c=v[cols].T
    assert (c>=0).all().all() and c.notna().all().all()
    z=np.log2(c.div(c.sum(axis=1),axis=0)*1.e6+1)
    z.columns=v.iloc[:,1].replace({"CTGF":"CCN2","CYR61":"CCN1"})
    z=z.T.groupby(level=0).mean().T
    z.index=z.index.str.extract(r"(\d+)",expand=False).astype(int)
    assert z.index.is_unique and set(z.index)==set(a["Patient ID"])
    np.testing.assert_allclose(z.loc[a["Patient ID"],S],a[S],rtol=0,atol=1.e-12)
    out=[]
    for j,d in enumerate([a,b]):
        t=d[["age","female","sPAP","CI"]+S].dropna().copy()
        t["site"]=j
        out.append(t)
    z=pd.concat(out,ignore_index=True)
    assert z.site.value_counts().to_dict()=={1:112,0:69}
    return z

def stats(x,y,s):
    t=[]
    for j in (0,1):
        a,b=x[s==j],y[s==j]
        assert np.linalg.matrix_rank(a)==x.shape[1]
        f=np.c_[a,b]
        t.append(f.T@f/np.sum((b-b.mean())**2))
    return t

def joint(m):
    # Minimize the maximum of the two residual sums normalized by their source totals.
    def at(v):
        h=v*m[0]+(1-v)*m[1]
        b=np.r_[np.linalg.solve(h[:-1,:-1],h[:-1,-1]),-1.]
        e=[b@u@b for u in m]
        return e[0]-e[1],b[:-1]
    if at(0)[0]<=0:v=0.
    elif at(1)[0]>=0:v=1.
    else:v=brentq(lambda p:at(p)[0],0.,1.,xtol=1.e-13)
    return v,at(v)[1]

def check(x,y,s,v,b):
    # Exact calculation conditional on the floating-point design and response.
    u=[]
    rational=lambda a:sy.Rational(float(a))
    for j in (0,1):
        a=sy.Matrix([[rational(v)for v in row] for row in np.c_[x[s==j],y[s==j]]])
        total=sum(v*v for v in a[:,-1])-sum(a[:,-1])**2/a.rows
        u.append(a.T*a/total)
    lam=rational(v)
    t=lam*u[0]+(1-lam)*u[1]
    fit=t[:-1,:-1].inv()*t[:-1,-1]
    h=fit.col_join(sy.Matrix([-1]))
    lower=(h.T*t*h)[0]
    upper=max((h.T*w*h)[0]for w in u)
    assert sy.Integer(0)<=upper-lower<sy.Rational(1,10**9)
    assert np.max(abs(np.array(fit,float).ravel()-b))<1.e-8
    floor=lambda q: float(sy.floor(10**9*q)/10**9)
    ceil=lambda q:float(sy.ceiling(10**9*q)/10**9)
    return dict(training_weight=v,R2_lower=floor(1-upper),R2_upper=ceil(1-lower),duality_gap=float(upper-lower))

def transfer(d):
    out=[]
    for i,source in enumerate(names):
        tr=d[d.site==i];te=d[d.site!=i]
        y=te.CI.to_numpy()
        for mode in modes:
            x=design(tr,tr,mode)
            b=np.linalg.lstsq(x,tr.CI,rcond=None)[0]
            p=design(te,tr,mode)@b
            one=te.iloc[[0]]
            np.testing.assert_allclose((design(one,tr,mode)@b)[0],p[0],rtol=1.e-13)
            error=p-y
            mx=1-np.var(error)/np.var(y)
            out.append(dict(training=source,**errors(names[1-i],mode,y,p),
                        best_additive_R2=mx,oracle_slope_R2=np.corrcoef(p,y)[0,1]**2,
                        mean_fit_RMSE=np.sqrt(np.mean((y-tr.CI.mean())**2))))
    save(out,"site_single")

def test(d):
    out=[];fit=[];qc=[]
    y=d.CI.to_numpy()
    s=d.site.to_numpy()
    z=np.arange(len(d))
    for mode in modes:
        x=design(d,d,mode)
        v,b=joint(stats(x,y,s))
        fit.append(dict(mode=mode,features=len(b),**check(x,y,s,v,b)))
        predictions=dict(empirical=x@b,joint=[],pooled=[],mean=[],local=[])
        # Standardization depends only on the training rows.
        for j in z:
            ix=z!=j
            if mode=="standard mean":x=design(d,d[ix],mode)
            m=stats(x[ix],y[ix],s[ix])
            lam,w=joint(m)
            pooled=np.linalg.lstsq(x[ix],y[ix],rcond=None)[0]
            local=np.linalg.lstsq(x[ix&(s==s[j])],y[ix&(s==s[j])],rcond=None)[0]
            predictions["joint"].append(x[j]@w)
            predictions["pooled"].append(x[j]@pooled)
            predictions["local"].append(x[j]@local)
            predictions["mean"].append(y[ix].mean())
            h=np.r_[w,-1]
            val=[h@k@h for k in m]
            gap=max(val)-(val[0]*lam+val[1]*(1-lam))
            assert abs(gap)<1.e-8
            qc.append(dict(mode=mode,lambda0=lam,gap=abs(gap)))
        for j,name in enumerate(names):
            ix=s==j
            for key,values in predictions.items():
                p=np.asarray(values)[ix]
                out.append(dict(design=mode,**errors(name,key,y[ix],p)))
    save(out,"site_loo")
    save(fit,"site_oracle")
    checks=pd.DataFrame(qc).groupby("mode",as_index=False).agg(
        fits=("gap","size"),max_gap=("gap","max"),min_weight=("lambda0","min"),max_weight=("lambda0","max"))
    save(checks,"site_fit_check")
if __name__=="__main__":
    d=prepared()
    transfer(d)
    test(d)
