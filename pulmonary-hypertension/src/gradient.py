"""Infer the GDF2 paired-difference scale and check physical counterexamples."""
import xml.etree.ElementTree as ET
from fractions import Fraction as Q
from math import ceil,floor
from scipy.stats import t
from scipy.optimize import brentq
import numpy as np
from geo import grab
from common import save
from gradmarks import marks,colors,VOL

N=40
SA=10**8
SB=10**10
P=10**8


def source():
    p=ET.parse(grab("https://pmc-oa-opendata.s3.amazonaws.com/PMC12784310.1/PMC12784310.1.xml"))
    tables=p.findall(".//table-wrap")
    def table(i):
        return [[" ".join("".join(c.itertext()).split()).replace("−","-") for c in r]
                for r in tables[i-1].findall(".//tr")]
    z=table(2)
    for k,item in [("PA mean pressure","40.4 ± 9.1"),("PA wedge pressure","23.3 ± 6.7"),
                ("Cardiac output","3.0 ± 0.7"),("PVR,","5.86 ± 1.87"),("Cardiac index","1.5 ± 0.3")]:
        assert next(row for row in z if row[0].startswith(k))[5]==item
    rows=table(3)
    idx=next(i for i,row in enumerate(rows) if "with high PVR" in row[0])
    data=[row for row in rows[idx+1:] if len(row)>4 and row[3]]
    data.sort(key=lambda r:float(r[4]))
    assert len(data)==24 and sum(float(r[3])<0 for r in data)==18
    assert len({r[2] for r in data})==22
    a=data[8]
    assert a[:1]==["GDF2 (BMP9)"] and a[2:5]==["Q9UK05","-0.15676","0.003769"]
    assert float(data[7][4])<float(a[4])<float(data[9][4])
    # Locate the negative markers in panel C using the plotted axes, not the table values alone.
    r,g,b=colors(VOL)
    yy,xx=np.mgrid[:r.shape[0],:r.shape[1]]
    from scipy import ndimage as ndi
    regions,c=ndi.label((b-r>65)&(xx>1347)&(xx<1562)&(yy>49)&(yy<250))
    pts=[]
    for j in range(1,c+1):
        m=regions==j
        if m.sum()>=12:pts.append((xx[m].mean(),yy[m].mean()))
    check=[]
    for k,display in [("GDF2",.004),("OSM",.008),("BNP",.003)]:
        row=next(row for row in data if row[0].startswith(k))
        delta,adjusted=[float(q) for q in row[3:5]]
        x=1564+552.5*delta
        y=350+49.1*np.log10(adjusted)
        xp,yp=min(pts,key=lambda v:np.hypot(v[0]-x,v[1]-y))
        q=10**((yp-350)/49.1)
        assert np.hypot(x-xp,y-yp)<2.4
        check.append(dict(marker=k,table=adjusted,volcano=q,second_plot=display,
                ratio=display/adjusted,estimate_from_X=(xp-1564)/552.5,
                displayed_to_3_decimals=abs(adjusted-display)<.0005))
    save(check,"gradient_display")
    return float(a[3]),float(a[4])


def groups():
    # The gray and black summary bars in Figure 2F, in ordinate pixels.
    from gradmarks import FIG
    r,g,b=colors(FIG)
    rows=[]
    for name,x,n,y in [("control",588,21,[848,888,928]),
                       ("low",698,40,[854,898,943]),("high",808,40,[871,909,948])]:
        z=(255-g[:,x-16:x+17]).mean(1)
        def peak(q):
            ix=np.arange(q-2,q+3)
            mag=np.maximum(z[ix]-100,0)
            assert max(mag)>60
            return float(mag@ix/mag.sum())
        a,m,h=map(peak,y)
        sd=(h-a)/2
        rows.append(dict(group=name,n=n,mean_pixel=m,sd_pixel=sd,
                         mean=(883.55-m)/165,sd=sd/165))
    save(rows,"gradient_groups")
    comparisons=[]
    for other in rows[:2]:
        high=rows[2]
        n=other["n"]
        u,v=other["sd_pixel"],high["sd_pixel"]
        d=high["mean_pixel"]-other["mean_pixel"]
        se=np.sqrt(u*u/n+v*v/40)
        df=se**4/((u*u/n)**2/(n-1)+(v*v/40)**2/39)
        for radius in [0,1,2,3]:
            upper=(abs(d)+2*radius)/np.sqrt((u-radius)**2/n+(v-radius)**2/40)
            lower=max(0,abs(d)-2*radius)/np.sqrt((u+radius)**2/n+(v+radius)**2/40)
            comparisons.append(dict(other=other["group"],pixels=radius,high_minus_other=-d/165,
                welch_t=-d/se,df=df,p=2*t.sf(abs(d)/se,df),
                max_abs_t=upper,p_lower=2*t.sf(upper,n+38),p_upper=2*t.sf(lower,n-1)))
    save(comparisons,"gradient_comparison")

def calibrated():
    value,q=source()
    v,rows=marks()
    d=v["F"]; a=v["B"]
    info=[];options=[]
    for m in [275,276]:
        p=q*9/m
        sd=abs(value)*np.sqrt(N)/t.isf(p/2,N-1)
        diff=(d-d.mean())*(sd/d.std(ddof=1))+value
        moved=abs(diff-d)*rows[1]["pixels_per_unit"]
        assert max(moved)<.2 and abs(diff.mean()-value)<1e-12
        h=2*t.sf(abs(value)*np.sqrt(N)/diff.std(ddof=1),N-1)
        assert abs(h*m/9-q)<1e-12
        info.append(dict(assays=m,rank=9,adjacent_ties=0,raw_p=p,sd=sd,shift_pixels=max(moved),
                          log_mean=value,geometric=np.exp2(value),mean_ratio=np.exp2(diff).mean(),
                          sd_from_dots=d.std(ddof=1),raw_log_mean=d.mean(),
                          mean_from_negative=sum(diff<0),fdr_recovered=h*m/9))
        # Rationalized empirical intensity proxies.
        x=[round(float(t)*SA) for t in np.exp2(a)]
        b=[round(float(t)*SB)-SB for t in np.exp2(diff)]
        assert x==sorted(x) and b==sorted(b)
        options.append((m,x,b))
    save(info,"gradient_calibration")
    return v,rows,options


def dual(U,h):
    """Integer upper bound from a feasible assignment dual with the diagonal as primal."""
    n=len(U)
    C=[[max(0,t-h)**2 for t in row] for row in U]
    w=[0]*n
    for _ in range(n-1):
        same=True
        for i in range(n):
            start=w[i]-C[i][i]
            for j in range(n):
                if start+C[i][j]>w[j]:
                    w[j]=start+C[i][j]
                    same=False
        if same:break
    z=[C[i][i]-w[i] for i in range(n)]
    assert all(z[i]+w[j]>=C[i][j] for i in range(n) for j in range(n))
    bound=sum(z)+sum(w)
    assert bound==sum(C[i][i] for i in range(n))
    return bound,z,w


def matrix(x,b,sg,z):
    return [[sg*i*(v*z.denominator-z.numerator*SB) for v in b] for i in x[::sg]]


def prove_upper(U,sd):
    w=np.array([U[i][i] for i in range(N)],float)
    h=int(w.mean()-3*w.std(ddof=1)/float(sd))
    assert h<0
    val,xx,yy=dual(U,h)
    diff=(3*N*h)**2-(9*N+sd*sd*(N-1))*val
    assert diff>0,diff
    return h,xx,yy,diff


def prove_lower(U,sd):
    w=[U[i][i] for i in range(N)]
    mu=Q(sum(w),N)
    v=sum((x-mu)**2 for x in w)
    assert 9*v>sd**2*(N-1)*(mu-min(w))**2
    assert mu>=0 or sd**2*(N-1)*v>(3*sum(w))**2
    q=3+float(sd)*(np.asarray(w,float)-float(mu))/np.sqrt(float(v)/(N-1))
    assert min(q)>0 and abs(q.std(ddof=1)-float(sd))<1e-12
    return q


def endpoints(m,x,b):
    rows=[];coeff=[];values=[]
    s=Q(7,10)
    for sign in [1,-1]:
        a=np.array(x[::sign])/SA
        d=np.array(b)/SB
        def objective(r):
            w=sign*a*(d-r)
            return 3*w.mean()+float(s)*(N-1)/N*w.std(ddof=1)
        z=brentq(objective,-.4,.4,xtol=1e-14)
        low=Q(floor(z*P),P);high=Q(ceil(z*P),P)
        assert high-low==Q(1,P)
        primal=low if sign>0 else high
        outer=high if sign>0 else low
        q=prove_lower(matrix(x,b,sign,primal),s)
        tau,u,v,margin=prove_upper(matrix(x,b,sign,outer),s)
        actual=q@(a*d)/(q@a)
        assert float(low)<=actual<=float(high)
        values.append(("maximum" if sign>0 else "minimum",sign,q,a,d))
        rows.append(dict(assays=m,metric="weighted ratio",side=values[-1][0],lower=float(low),
                   upper=float(high),inside=str(primal),outside=str(outer),valid_sd=str(s),
                   shift=tau,squared_margin=str(margin),equal_flow=a@d/a.sum()))
        coeff.extend(dict(assays=m,metric="weighted ratio",side=values[-1][0],i=i,
            alpha=u[i],beta=v[i]) for i in range(N))
    a=np.array(x)/SA;w=a*(np.array(b)/SB)
    critical=-3*N*w.mean()/((N-1)*w.std(ddof=1))
    lo=Q(floor(critical*P),P);hi=Q(ceil(critical*P),P)
    U=matrix(x,b,1,Q(0))
    tau,u,v,margin=prove_upper(U,lo)
    cq=prove_lower(U,hi)
    rows.append(dict(assays=m,metric="minimum SD for zero",side="infimum",
              lower=float(lo),upper=float(hi),inside=str(hi),outside=str(lo),
              valid_sd=str(lo),shift=tau,squared_margin=str(margin),equal_flow=w.sum()/a.sum()))
    coeff.extend(dict(assays=m,metric="minimum SD for zero",side="infimum",i=i,
            alpha=u[i],beta=v[i]) for i in range(N))
    return rows,coeff,values


def profile(q,name,sign,lab):
    # Recreate selected pressure moments without attributing values to actual people.
    # A centered unit vector is chosen in the orthogonal complement of a specified direction.
    rng=np.random.default_rng(74661)
    def companion(u,rho,mu,sd,low,high,gate):
        assert abs(rho)<1
        for k in range(1,8001):
            t=rng.exponential(1,size=N)**2
            t=t-t.mean()-(t@u)*u/(N-1)
            t/=t.std(ddof=1)
            x=mu+sd*(rho*u+np.sqrt(1-rho*rho)*t)
            if min(x)>low and max(x)<high and gate(x):return x,k
        raise RuntimeError("no compatible moment witness")
    u=(q-3)/.7
    rho=(40.4-23.3-3*5.86)*40/39/(.7*1.87)
    r,t=companion(u,rho,5.86,1.87,3.92,16,lambda a:True)
    h=q*r
    dev=h.std(ddof=1)
    lam=(9.1**2-6.7**2-dev**2)/(2*dev*6.7)
    w,j=companion((h-h.mean())/dev,lam,23.3,6.7,6,47,
              lambda a: min(a+h)>20 and max(a+h)<75)
    p=w+h
    ci=1.5+.3*u
    info=dict(assays=lab,endpoint=name,seed=74661,resistance_candidate=t,wedge_candidate=j)
    for k,v,m,sd in [("CO",q,3.,.7),("PVR",r,5.86,1.87),("Wedge",w,23.3,6.7),
                   ("pressure",p,40.4,9.1),("CI",ci,1.5,.3)]:
        for h,value,target in [("mean",v.mean(),m),("sd",v.std(ddof=1),sd)]:
            assert abs(value-target)<1e-10
            info[k+"_"+h]=value
        info[k+"_min"]=min(v)
        info[k+"_max"]=max(v)
    info.update(BSA_min=min(q/ci),BSA_max=max(q/ci),max_residual=max(abs((p-w)/q-r)))
    return info


def sensitivity(raw,spec,q,sign):
    # Independent perturbations around each detected point. Sign certificate, not a ratio bound.
    x=raw["B"][::sign]
    d=raw["F"]
    def safe(t):
        rate=sign*(np.exp2(d-sign*t/spec[1]["pixels_per_unit"])-1)
        amount=np.exp2(x-np.sign(rate)*t/spec[0]["pixels_per_unit"])
        return q@(amount*rate)
    radius=brentq(safe,0,45)
    return dict(boundary="upper" if sign==1 else "lower",
             signed_margin_at_0=safe(0),signed_margin_at_1=safe(1),signed_margin_at_2=safe(2),
             first_loss_pixels=radius)


def run():
    groups()
    raw,spec,opts=calibrated()
    proofs=[];coef=[];rates=[];examples=[];rob=[]
    for m,x,b in opts:
        r,c,v=endpoints(m,x,b)
        proofs+=r;coef+=c
        rates.extend(dict(assays=m,rank=i,PA_scaled=x[i],contrast_scaled=b[i],
                          PA_scale=SA,contrast_scale=SB) for i in range(N))
        for name,sign,q,a,d in v:
            w=profile(q,name,sign,m)
            w["relative_change"]=q@(a*d)/(q@a)
            examples.append(w)
            rob.append(dict(assays=m,**sensitivity(raw,spec,q,sign)))
    save(rates,"gradient_ranks")
    save(proofs,"gradient_bounds")
    save(coef,"gradient_dual")
    save(examples,"gradient_feasibility")
    save(rob,"gradient_pixels")


if __name__=="__main__":
    run()
