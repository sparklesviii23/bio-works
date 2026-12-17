"""Reconcile pressure summaries from Table S2. No replacement values leave this calculation."""
from common import np,pd,save,standard
from clinical import datasets
from itertools import product
from fractions import Fraction as F
import sympy as sy
from scipy.optimize import linprog

def val(x):
    return F(str(round(float(x),9))) if pd.notna(x) else None

def feasible(row,h,mask,positive,check=False):
    a,d,s,m,w,i,z,r=row
    keep_m,keep_z,keep_r=mask
    mm,ci,pv,ra=h
    assert min(a,d,s,r)>=0 and w>mm and (i is None or i>ci)
    ml,mh=d-mm,s+mm
    if keep_m and m is not None:
        ml,mh=max(ml,m-mm),min(mh,m+mm)
    wl,wh=w-mm,w+mm
    # Project onto the two variables (mean, wedge).
    A=[[-1,0],[1,0],[0,-1],[0,1]]
    b=[-ml,mh,-wl,wh]
    if keep_r:
        A.extend([[0,-r-ra],[0,r-ra]])
        b.extend([-a+mm,a+mm])
        if r+ra>0:wl=max(wl,(a-mm)/(r+ra))
        elif a>mm:wl=wh+1
        if r>ra:wh=min(wh,(a+mm)/(r-ra))
    invalid=wl>wh
    if keep_z:
        il,ih=(i-ci,i+ci)if i is not None else (F(1,100),F(100))
        zl,zh=z-pv,z+pv
        if positive:zl=max(F(0),zl)
        if zl>zh:return None
        values=[x*y for x,y in product([il,ih],[zl,zh])]
        low,high=min(values),max(values)
        ml,mh=max(ml,wl+low),min(mh,wh+high)
        A.extend([[-1,1],[1,-1]])
        b.extend([-low,high])
    elif positive:
        ml=max(ml,wl)
        A.append([-1,1])
        b.append(0)
    invalid=invalid or ml>mh
    if check:
        for j,k in [(1,ml),(-1,mh)]:
            v=linprog([j,0],np.array(A,float),np.array(b,float),bounds=(None,None))
            assert (invalid and v.status==2) or (not invalid and v.success and abs(v.x[0]-float(k))<1.e-7)
    if not invalid:return ml,mh

def reconcile(row,h,positive,check):
    cases=[]
    for mask in product(*([[True],[True,False],[True,False]] if row[3] is None else [[True,False]]*3)):
        u=feasible(row,h,mask,positive,check)
        if u:cases.append((mask,u))
    cost=min(3-sum(mask)for mask,u in cases)
    best=[(k,v) for k,v in cases if 3-sum(k)==cost]
    forced=[int(not any(k[i]for k,v in best))for i in range(3)]
    possible=[int(not all(k[i]for k,v in best))for i in range(3)]
    return dict(cost=cost,ambiguous=int(len(best)>1),
                Ml=min(v[0]for k,v in best),Mh=max(v[1] for k,v in best),
                mean_forced=forced[0],mean_possible=possible[0],
                index_forced=forced[1],index_possible=possible[1],
                ratio_forced=forced[2],ratio_possible=possible[2])

def weights(x):
    # The binary64 design is fixed. Solve each linear system over the rationals.
    p=sy.Matrix([[sy.Rational(float(q))for q in row]for row in x])
    c=sy.zeros(x.shape[1],1)
    c[1]=1
    w=p*((p.T*p).inv()*c)
    assert p.T*w==c
    v=[F(int(z.p),int(z.q)) for z in w]
    np.testing.assert_allclose(np.array(v,float),np.linalg.pinv(x)[1],rtol=0,atol=1.e-13)
    return v

def bound(info,records,spec,v):
    terms=[sorted((w*l,w*u)) for w,(l,u) in zip(v,spec)]
    low=sum(a for a,b in terms);high=sum(b for a,b in terms)
    widths=sorted([b-a for a,b in terms],reverse=True)
    total=high-low
    assert total==sum(widths)
    needed=[next(i for i in range(1,len(v)+1)if sum(widths[:i])>=q*total)for q in [F(1,2),F(9,10)]]
    records.append(dict(**info,n=len(v),lower=float(low),upper=float(high),
                    crossing=low<=0<=high,min_half=needed[0],min_nine_tenths=needed[1],
                    width_after_5=float(sum(widths[5:])),width_after_10=float(sum(widths[10:])),
                    fixed=sum(l==h for l,h in spec),positive_contributions=sum(s>0 for s in widths)))
    return low,high

def run():
    _,a=datasets()
    cols="RAP PA_diastolic_mmHg sPAP PA_mean_mmHg PCWP_mmHg CI PVRI RAP_PCWP_ratio".split()
    data=[tuple(val(v)for v in row)for row in a[cols].values]
    assert len(data)==113
    ratio=a.RAP/a.PCWP_mmHg
    for v in [a.RAP_PCWP_ratio,ratio]:
        assert ((a.RAP.le(8)&v.le(.37))==a.group.eq("pRV")).all()
        assert ((a.RAP.ge(9)&v.ge(.63))==a.group.eq("RVF")).all()
    run=a['sequencing run']
    X=np.column_stack([np.ones(len(a)),standard(a.score),a['library prep_pool'].eq("B"),run.ne(run.mode()[0]),a.age,
                       a.female,a.etiology.eq("ICM"),a.RIN])
    W=weights(X)
    valid=a.PA_mean_mmHg.between(a.PA_diastolic_mmHg,a.sPAP)
    simple=[(m,m) if good else (d,s)for (_,d,s,m,*_),good in zip(data,valid)]
    summary=[];coefs=[]
    observed=np.linalg.lstsq(X[valid],a.loc[valid,'PA_mean_mmHg'],rcond=None)[0][1]
    ref=pd.read_csv("results/rv_hemo.csv")
    np.testing.assert_allclose(observed,ref.loc[ref.y=="m_valid","beta"].iat[0],rtol=1.e-7)
    save([dict(n=len(a),observed=valid.sum(),beta=observed,ratio_gap_over_005=(abs(ratio-a.RAP_PCWP_ratio)>.005).sum(),
          labels_as_recorded=len(a),labels_using_pressure_ratio=len(a),mean_gap_missing=a.PA_mean_mmHg.isna().sum(),
          mean_below_diastolic=(a.PA_mean_mmHg<a.PA_diastolic_mmHg).sum(),
          mean_above_systolic=(a.PA_mean_mmHg>a.sPAP).sum())],"site_consistency")
    bound(dict(rule="order",positive=False),coefs,simple,W)
    # Half-widths are assumptions only. The spreadsheet has general cell formats.
    for scale,h in [("narrow",[".5",".005",".005",".0005"]),("wide",[".5",".05",".005",".005"]),
                    ("one_mm",["1",".05",".005",".005"]),("point",["0","0",".005",".0005"])]:
        h=list(map(F,h))
        for positive in [False,True]:
            info=dict(rule=scale,positive=positive)
            out=[reconcile(row,h,positive,scale=="narrow") for row in data]
            spec=[(q["Ml"],q["Mh"])for q in out]
            summary.append(dict(**info,records=len(out),affected=sum(q["cost"]>0 for q in out),
                           mean_above20_min=sum(x>20 for x,y in spec),mean_above20_max=sum(y>20 for x,y in spec),
                           **{key:sum(v[key]for v in out) for key in out[0] if key[0]!="M"}))
            bound(info,coefs,spec,W)
    save(summary,"site_constraints")
    save(coefs,"site_pressure")

if __name__=="__main__":
    run()
