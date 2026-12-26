"""Independent score and calibration audit from aggregate graphics, without clinical records."""
from common import *
import io,zipfile,xml.etree.ElementTree as ET
from pypdf import PdfReader
from geo import grab
from scipy.special import expit
from scipy.optimize import minimize
from math import ceil,log

base="https://pmc-oa-opendata.s3.amazonaws.com/PMC13519332.1/"
sites=['Amsterdam','Madrid','Stanford']
groups=[(0,'HPAH',31),(0,'IPAH+',8),(0,'PVOD',14),(1,'IPAH+',9),(1,'PVOD',17),
        (2,'secondary1',6),(2,'secondary2',6),(2,'HPAH',5),(2,'secondary3',6),(2,'IPAH+',7),(2,'PVOD',6)]

def study():
    paper=ET.parse(grab(base+'PMC13519332.1.xml'))
    txt=" ".join("".join(paper.getroot().itertext()).split())
    for s in ["37 PVOD, 24 IPAH+", "95.1%","4.9%","5.78","5.18","0.97"]:
        assert s in txt,s
    with zipfile.ZipFile(grab(base+'aamag289_supplementary_data.zip')) as f:
        doc=zipfile.ZipFile(io.BytesIO(f.read('Group1.5LAS_AJRCCM_Online_Supplement.docx')))
        xml=ET.fromstring(doc.read('word/document.xml'))
        t="".join(q.text or '' for q in xml.findall('.//{*}t'))
        assert "0.558 + (0.0656 * Score)" in t
        return PdfReader(io.BytesIO(f.read('Group1.5LAS_Supplemental_Figures.pdf')))

def recover(p):
    # Figure S6B. A point has a two-curve fill, plus a separate black outline.
    c=p.pages[10].get_contents().operations
    u=np.array([[(float(a[0])+float(c[i+1][0][4]))/2,float(a[1])] for i,(a,o) in enumerate(c[:-3])
                if o==b'm' and [r[1] for r in c[i+1:i+4]]==[b'c',b'c',b'f']])
    assert len(u)==232 and sum(u[:,1]<200)==2
    a=u[u[:,1]>200]
    # Two legend keys are outside the plot. A gap of five units separates categories.
    v=np.split(a[np.argsort(a[:,0])],np.flatnonzero(np.diff(np.sort(a[:,0]))>5)+1)
    assert len(v)==2*len(groups)
    y0=326.777
    step=8.3884
    rows=[]
    for j,w in enumerate(v):
        site,label,n=groups[j//2]
        s=(w[:,1]-y0)/step
        assert np.max(abs(s-np.rint(s)))<.001 and len(w)==n
        levels,counts=np.unique(np.rint(s).astype(int),return_counts=True)
        for y,m in zip(levels,counts):
            rows.append(dict(site=sites[site],group=label,method=['zero','matching'][j%2],score=y,count=m))
    d=pd.DataFrame(rows)
    d=d[~d.group.str.startswith("secondary")].copy()
    assert d['count'].sum()==194
    save(d,"pvod_histogram")
    return d

def expand(h):
    x=h.score.to_numpy().repeat(h['count'])
    y=(h.group=='PVOD').to_numpy().repeat(h['count']).astype(int)
    return x,y

def threshold_check(p,t):
    # Figure S9. Use the full path of each line, including straight segments with omitted points.
    c=p.pages[14].get_contents().operations
    x,y=expand(t)
    curves=[(148,389.516,48.410,True,True),(171,389.516,48.410,False,False),
            (629,802.477,479.504,False,False),(649,802.477,479.504,True,True)]
    rows=[]
    for k,(i,lo,hi,case,below) in enumerate(curves):
        xy=[]
        for a,b in c[i:i+37]:
            if b not in (b'm',b'l'):break
            xy.append([float(a[0]),float(a[1])])
        s,z=np.array(xy).T
        ts=np.rint((s-154.273)/29.1521).astype(int)-15
        assert ts[0]==-15 and ts[-1]==15 and np.all(np.diff(ts)>0)
        obs=x[y==int(case)]
        frac=(z-lo)/(hi-lo)
        for cut in range(-15,16):
            expected=(obs<=cut if k<2 else obs<cut)
            if not below:expected=~expected
            digitized=np.interp(cut,ts,frac)
            rows.append(dict(curve=k,threshold=cut,n=len(obs),figure=digitized,from_points=expected.mean(),
                             abs_count_error=abs(digitized*len(obs)-expected.sum())))
    save(rows,"pvod_curves")
    return max(r['abs_count_error'] for r in rows)

def rates(d):
    rows=[]
    for (method,site),t in list(d.groupby(["method","site"]))+[((k,"pooled"),v) for k,v in d.groupby("method")]:
        x,y=expand(t)
        a,b=x[y==1],x[y==0]
        u=(np.sign(a[:,None]-b)+1)/2.
        auc=u.mean()
        v=u.mean(axis=0).var(ddof=1)/len(b)+u.mean(axis=1).var(ddof=1)/len(a)
        for cut in [-2,1]:
            tp=sum(a>=cut);fp=sum(b>=cut)
            rows.append(dict(method=method,site=site,cut=cut,cases=len(a),controls=len(b),TP=tp,FN=len(a)-tp,TN=len(b)-fp,FP=fp,
             sensitivity=tp/len(a),specificity=1-fp/len(b),auc=auc,delong_se=np.sqrt(v),
             low=max(0.,auc-1.959964*np.sqrt(v)),high=min(1.,auc+1.959964*np.sqrt(v))))
    save(rows,"pvod_discrimination")

def grouped(y,q):
    # Diagnostic calculation only. Negative expected frequencies invalidate the reference law.
    cuts=np.unique(np.quantile(q,np.linspace(0,1,11)))
    who=np.searchsorted(cuts[1:-1],q,side="left")
    n=np.bincount(who)
    o=np.bincount(who,y)
    e=np.bincount(who,q)
    z=(o-e)**2*(1/e+1/(n-e))
    return dict(statistic=z.sum(),df=len(z)-2,nominal_tail=stats.chi2.sf(z.sum(),len(z)-2),below_zero_groups=sum(e<0),above_one_groups=sum(e>n),
                smallest_expected=min(*e,*(n-e)),invalid=sum((q<0)|(q>1)),lower=q.min(),upper=q.max()),pd.DataFrame(dict(n=n,events=o,expected=e,expected_other=n-e,term=z))

def linear(x,y,fixed=False):
    a=np.c_[np.ones(len(x)),x]
    b=np.array([.558,.0656]) if fixed else np.linalg.lstsq(a,y,rcond=None)[0]
    f,v=grouped(y,a@b)
    return dict(intercept=b[0],slope=b[1],**f),v

def calibration(t):
    x,y=expand(t)
    u,v=linear(x,y)
    assert round(u['statistic'],2)==5.18 and round(u['nominal_tail'],4)==.7378
    save(v,"pvod_expected")
    rows=[]
    for s in [None]+list(range(-12,13)):
        a,b=(x,y) if s is None else (np.r_[x,s],np.r_[y,0])
        k,_=linear(a,b)
        combined=(round(k["intercept"],3)==.558 and round(k["slope"],4)==.0656 and round(k["statistic"],2)==5.78
                   and round(k['nominal_tail'],3)==.672 and round(100*np.mean(a[b==0]<=-3),1)==95.1)
        rows.append(dict(added_control=s,n=len(b),text_match=combined,**k))
    save(rows,"pvod_perturbation")
    z,_=linear(x,y,True)
    save([dict(fit="printed",**z),dict(fit="refit",**u)],"pvod_calibration")
    assert [k['added_control'] for k in rows if k['text_match']]==[-7] and z["invalid"]==33

def logistic(t,z,penalty):
    x,y=expand(t)
    if penalty==0 and min(x[y==1])==max(x[y==0]):
        cut=min(x[y==1])
        mid=y[x==cut].mean()
        return np.select([z<cut,z>cut],[0.,1.],default=mid),[np.nan,np.inf]
    d=np.c_[np.ones(len(x)),x/5]
    def objective(b):
        a=d@b
        return np.sum(np.logaddexp(0,a)-a*y)+.5*penalty*b[1]**2,d.T@(expit(a)-y)+np.r_[0,penalty*b[1]]
    fit=minimize(objective,[0.,1.],method="BFGS",jac=True,tol=1e-10)
    assert abs(fit.jac).max()<2e-6
    b=fit.x/[1.,5.]
    p=expit(b[0]+b[1]*z)
    return p,b

def transport(d):
    rows=[]
    for name,t in d.groupby('method'):
        groups=[]
        for s in sites:
            train=t[t.site!=s]
            x,y=expand(t[t.site==s])
            for role,fit in [('leave site out',train),('apparent',t)]:
                rate=fit.loc[fit.group=='PVOD','count'].sum()/fit['count'].sum()
                for k,penalty in [('unpenalized',0.),('ridge',1/2.5**2),('intercept',None)]:
                    if penalty is None:q,b=np.full(len(y),rate),[np.nan,np.nan]
                    else:q,b=logistic(fit,x,penalty)
                    assert 0<=q.min() and q.max()<=1
                    with np.errstate(divide='ignore'):
                        ll=-np.log(np.where(y==1,q,1-q))
                    if np.isinf(ll).any():
                        assert name=="zero" and s=="Madrid" and k=="unpenalized" and role=="leave site out"
                    rec=dict(method=name,site=s,model=k,assessment=role,n=len(y),cases=y.sum(),intercept=b[0],slope=b[1],
                          brier=np.mean((q-y)**2),log_loss=ll.mean(),expected=q.sum(),mean_predicted=q.mean(),mean_observed=y.mean(),largest_loss=ll.max())
                    rows.append(rec)
                    groups.append(rec)
        for (k,v),b in pd.DataFrame(groups).groupby(['model','assessment']):
            mean=lambda col:np.average(b[col],weights=b.n)
            rows.append(dict(site="pooled",method=name,model=k,assessment=v,n=b.n.sum(),cases=b.cases.sum(),brier=mean("brier"),log_loss=mean("log_loss"),
             expected=b.expected.sum(),mean_predicted=mean("mean_predicted"),mean_observed=mean("mean_observed"),largest_loss=b.largest_loss.max()))
    save(rows,"pvod_transfer")

def predictive(t):
    x,y=expand(t)
    rows=[]
    for cut in [-2,1]:
        a,b=x[y==1],x[y==0]
        tp=sum(a>=cut);fp=sum(b>=cut)
        s=tp/len(a);f=fp/len(b)
        smin=stats.beta.ppf(.025,tp,len(a)-tp+1)
        fmax=stats.beta.ppf(.975,fp+1,len(b)-fp)
        for prev in [.01,.05,.1,.2]:
            ppv=lambda s,f:s*prev/(s*prev+f*(1-prev))
            npv=lambda s,f:(1-prev)*(1-f)/((1-prev)*(1-f)+prev*(1-s))
            target=.8
            f_limit=prev*smin*(1-target)/((1-prev)*target)
            n=ceil(log(.025)/np.log1p(-f_limit))
            assert 1-.025**(1/n)<=f_limit<=1-.025**(1/(n-1))
            rows.append(dict(cut=cut,prevalence=prev,ppv=ppv(s,f),npv=npv(s,f),s_min=smin,f_max=fmax,lower_ppv=ppv(smin,fmax),
                         lower_npv=npv(smin,fmax),n_controls_zero_fp_for_lower_ppv_80=n,
                         min_s_plus_8=tp/(len(a)+8),max_s_plus_8=(tp+8)/(len(a)+8)))
    save(rows,"pvod_predictive")

if __name__=="__main__":
    p=study()
    d=recover(p)
    t=d[d.method=="zero"]
    assert threshold_check(p,t)<.001
    rates(d)
    calibration(t)
    transport(d)
    predictive(t)
