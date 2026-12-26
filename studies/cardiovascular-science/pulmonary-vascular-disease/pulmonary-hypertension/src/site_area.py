"""Exact interval audit of joint indexing in cardiac MR and right heart catheterization."""
from common import np,pd,save
from imaging import cohorts
from fractions import Fraction as F
import hashlib,math
from pathlib import Path
from itertools import combinations
from functools import lru_cache
from scipy.optimize import linprog

plan="26e4ccce49bf904c03ddf8b3c0408bfc5141e8f985f974e9457fde24ae9bc1ef"
mri="D E V Di Ei Vi L Li EF".split()
rhc="Q I T P Z".split()
edges=dict(Q=(1,0),I=(2,0),T=(3,0),P=(3,1),Z=(3,2))
base=(F(0),None)

def read(x):
    out=[]
    for row in x.itertuples():
        a=[row.cmrirvedv,row.cmrirvesv,row.cmrirvsv,row.cmrirvedvi,row.cmrirvesvi,row.cmrisvi,
            row.cmrilvedv,row.cmrilvedvi,row.ef,row.rhcco,row.rhcci,row.rhcmpap-row.rhcwedge,row.pvr,row.rhcpvri]
        y={k:F(str(round(float(v),10)))for k,v in zip(mri+rhc,a)if pd.notna(v)}
        assert set(y) in [set(mri+rhc),set(mri+["T"])]
        out.append(y)
    return out

def limits(y,scale):
    out={}
    for k,v in y.items():
        h=scale*(F(1,2)if k in mri else 1 if k=="T" else F(1,20))
        assert v>h
        out[k]=(v-h,v+h)
    return out

def cap(a,b):
    if a is None or b is None:return
    l=max(a[0],b[0])
    h=min((v for v in [a[1],b[1]]if v is not None),default=None)
    if h is None or h>l or 0<l==h:return (l,h)

def compare_lp(bounds,M,c,idx,sign=1,logarithm=False):
    for sense in (1,-1):
        obj=np.array(idx,dtype=float)*sense*sign
        fit=linprog(obj,np.array(M,float),np.array(c,float),bounds=(None,None))
        if bounds is None:
            assert fit.status==2
        else:
            report=bounds[int(sense<0)]
            if report is None or (report==0 and logarithm):
                assert fit.status==3
            else:
                assert fit.success
                expected=math.log(float(report)) if logarithm else float(report)
                assert abs(fit.fun*sense-expected)<1.e-7

def circulation(u,check=False):
    # d[i][j] bounds x_i/x_j, with x=(1,Q,I,T).
    d=[[F(1) if i==j else None for j in range(4)]for i in range(4)]
    M=[];c=[]
    for k,(i,j)in edges.items():
        if k not in u:continue
        lo,hi=u[k]
        d[i][j]=hi;d[j][i]=1/lo
        if check:
            w=np.eye(4)[i]-np.eye(4)[j]
            M.extend([w[1:],-w[1:]])
            c.extend([math.log(float(hi)),-math.log(float(lo))])
    for h in range(4):
        for i in range(4):
            for j in range(4):
                if d[i][h] is None or d[h][j] is None:continue
                q=d[i][h]*d[h][j]
                if d[i][j] is None or q<d[i][j]:d[i][j]=q
    if any(d[i][i]<1 for i in range(4)):ans=None
    else:ans=(1/d[2][1] if d[2][1] else F(0),d[1][2])
    if check:compare_lp(ans,M,c,[1,-1,0],logarithm=True)
    return ans

def eliminate(rows):
    # All rows represent affine functions >=0, or >0 if the final bit is true.
    pos,neg,zero=[],[],{}
    def add(a,s):
        k=next((abs(z)for z in a if z),1)
        key=tuple(F(z)/k for z in a)
        zero[key]=zero.get(key,False)or s
    for v,s in rows:
        a=v[0]
        if a==0:add(v[1:],s)
        else:
            (pos if a>0 else neg).append(([F(z)/abs(a)for z in v[1:]],s))
    for v,s in pos:
        for w,t in neg:
            add([x+y for x,y in zip(v,w)],s or t)
    return list(zero.items())

def imaging(u,check=False):
    # Coordinates are (RV end systolic volume, stroke volume, area, constant).
    rows=[([1,0,0,0],True),([0,1,0,0],True),([0,0,1,0],True)]
    for k,x,y in [("D",1,1),("E",1,0),("V",0,1)]:
        if k in u:
            l,h=u[k]
            rows.extend([([x,y,0,-l],False),([-x,-y,0,h],False)])
        if k+"i" in u:
            l,h=u[k+"i"]
            rows.extend([([x,y,-l,0],False),([-x,-y,h,0],False)])
    if "EF"in u:
        l,h=u["EF"]
        rows.extend([([-l,100-l,0,0],False),([h,h-100,0,0],False)])
    if "L" in u and "Li"in u:
        l,h=u["L"]
        a,b=u["Li"]
        rows.extend([([0,0,b,-l],False),([0,0,-a,h],False)])
    lo=F(0);hi=None;closed_l=False;closed_h=False
    bad=False
    for (x,y),strict in eliminate(eliminate(rows)):
        if x==0:bad|=(y<0 or y==0 and strict)
        elif x>0:
            v=-y/x
            if v>lo:lo=v;closed_l=not strict
            if v==lo and strict:closed_l=False
        else:
            v=-y/x
            if hi is None or v<hi:hi=v;closed_h=not strict
            if v==hi and strict:closed_h=False
    if bad or hi is not None and (hi<lo or lo==hi and not(closed_l and closed_h)):ans=None
    else:
        # The observed finite nonzero bounds of interest are closed.
        assert (lo==0 or closed_l)and(hi is None or closed_h)
        ans=(lo,hi)
    if check:
        # Independent LP uses end-diastolic, end-systolic, LV end-diastolic and area.
        M=[];c=[]
        for k,w in dict(D=[1,0,0,0],E=[0,1,0,0],V=[1,-1,0,0],L=[0,0,1,0]).items():
            a=np.array(w);b=np.array([0,0,0,1])
            if k in u:
                l,h=u[k];M.extend([a,-a]);c.extend([h,-l])
            if k+"i"in u:
                l,h=u[k+"i"];M.extend([a-h*b,l*b-a]);c.extend([0,0])
        if "EF"in u:
            l,h=u["EF"];M.extend([[l-100,100,0,0],[100-h,-100,0,0]])
            c.extend([0,0])
        compare_lp(ans,M,c,[0,0,0,1])
    return ans

def repair(u):
    @lru_cache(None)
    def mr(skip):return imaging({k:v for k,v in u.items()if k not in skip})
    @lru_cache(None)
    def hemo(skip):return circulation({k:v for k,v in u.items()if k not in skip})
    def fits(skip):
        a=mr(tuple(k for k in skip if k in mri))
        if a is None:return False
        return cap(a,hemo(tuple(k for k in skip if k in rhc))) is not None
    for n in range(len(u)+1):
        yes=[set(skip)for skip in combinations(u,n) if fits(skip)]
        if yes:
            return dict(cost=n,options=len(yes),forced=set.intersection(*yes),possible=set.union(*yes))

def run():
    assert hashlib.sha256(Path('paper/plans/area.tex').read_bytes()).hexdigest()==plan
    _,b=cohorts()
    rows=read(b)
    v=b.rhcco/b.rhcci
    a=b.dropna(subset=['rhcco'])
    assert len(a)==36
    save([dict(label=k,observed=z.count(),match=(abs(z-b.rhcpvri)<1.e-9).sum(),above_05=(abs(z-b.rhcpvri)>.05).sum(),
           median_difference=abs(z-b.rhcpvri).median(),maximum=abs(z-b.rhcpvri).max())for k,z in
          [("gradient / index",(b.rhcmpap-b.rhcwedge)/b.rhcci),("resistance times area",b.pvr*v),
           ("resistance divided by area",b.pvr/v),("unindexed",b.pvr)]],"area_units")
    summary=[];fix=[];fields=[]
    for scale in [F(1,2),F(1),F(2)]:
        items=[]
        for y in rows:
            u=limits(y,scale)
            m=imaging(u,True)
            h=circulation(u,True)
            both=cap(m,h)
            n="Q"in y
            rec=dict(has_flow=n,mr=m is not None,rhc=h is not None,separate=m is not None and h is not None,common=both is not None)
            if rec["separate"]and n:
                rec["gap"]=float(max(0,m[0]-h[1],h[0]-m[1]))
                rec["factor"]=float(max(1,m[0]/h[1],h[0]/m[1]))
            if n and both:rec["width"]=float(both[1]-both[0])
            items.append(rec)
            if scale==1 and n:
                r=repair(u);assert (r["cost"]==0)==(both is not None)
                fix.append(r)
        p=pd.DataFrame(items)
        for tag,z in [("both",p[p.has_flow]),("no flow",p[~p.has_flow])]:
            summary.append(dict(scale=float(scale),subset=tag,n=len(z),mr_possible=z.mr.sum(),rhc_possible=z.rhc.sum(),
                 separate=z.separate.sum(),joint=z.common.sum(),different_area_only=(z.separate & ~z.common).sum(),
                 largest_gap=z.gap.max(),largest_ratio=z.factor.max(),median_width=z.width.median()))
    for k in mri+rhc:
        fields.append(dict(field=k,always=sum(k in r["forced"]for r in fix),sometimes=sum(k in r["possible"]for r in fix)))
    save(summary,"area_bounds")
    save(fields,"area_fields")
    save([dict(min_omissions=k,n=len(v),alternative_choices=sum(x["options"]>1 for x in v),sets=sum(x["options"] for x in v))
            for k in sorted(set(r['cost']for r in fix))if (v:=[x for x in fix if x["cost"]==k])],"area_minimal")

if __name__=="__main__":
    run()
