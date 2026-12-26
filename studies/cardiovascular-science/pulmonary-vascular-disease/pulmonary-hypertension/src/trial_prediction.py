"""Grouped predictions from published trial estimates. No access to participant data."""
from common import np,pd,stats,save
from geo import grab
from pathlib import Path
import xml.etree.ElementTree as ET
import re,hashlib
from scipy.optimize import brentq

def original():
    plan=Path('paper/plans/trial_prediction.tex')
    assert hashlib.sha256(plan.read_bytes()).hexdigest()=="0d169e0fdc1d1fa698887ab2678fb050e22386b1e183acdd45863ce69726d28a"
    doc=ET.parse(grab("https://pmc-oa-opendata.s3.amazonaws.com/PMC4237273.1/PMC4237273.1.xml"))
    norm=lambda z:" ".join("".join(z.itertext()).split()).replace("−","-")
    rows=[]
    for tr in doc.find(".//table-wrap[@id='T4']").findall(".//tr")[1:-1]:
        k,walk,odds,w=[norm(x) for x in tr]
        if not walk:
            study=k
            continue
        def numbers(v):
            a=re.findall(r"-?\d+(?:\.\d+)?",v)
            assert len(a)==3
            return list(map(float,a))
        x,a,b=numbers(walk)
        r,c,e=numbers(odds)
        assert a<x<b and c<r<e
        rows.append(dict(study=study,drug=k.split()[0],change=x,low=a,high=b,odds=r,lo=c,hi=e,
                         censored=w.startswith("<"),weight=.05 if w.startswith("<") else float(w)))
    d=pd.DataFrame(rows)
    assert len(d)==21 and d.study.nunique()==10 and d.drug.nunique()==7 and d.censored.sum()==2
    return d

def fit(x,y,w,studies,rho):
    design=np.column_stack([np.ones(len(x)),x])
    cov=np.where(studies[:,None]==studies[None,:],rho,0.)+(1-rho)*np.eye(len(x))
    prec=np.linalg.inv(cov)*np.sqrt(w[:,None]*w[None,:])
    inverse=np.linalg.inv(design.T@prec@design)
    b=inverse@design.T@prec@y
    err=y-design@b
    s2=err@prec@err/(len(y)-2)
    y0=prec.sum(0)@y/prec.sum()
    return b,inverse,s2,y0

def grouped(x,y,w,studies,g,rho):
    pred=np.full_like(x,np.nan)
    mean=pred.copy()
    for block in np.unique(g):
        select=g!=block
        b,_,_,m=fit(x[select],y[select],w[select],studies[select],rho)
        pred[~select]=b[0]+x[~select]*b[1]
        mean[~select]=m
    assert np.isfinite(pred).all() and np.isfinite(mean).all()
    return pred,mean

def crossings(b,V,s2,w,df,config):
    out=[]
    for label,scale in [("WLS residual",s2),("inverse variance",1.)]:
        for labelw,future in [("mean only",0.),("unit weight",1.),("average precision",1/w.mean()),
                             ("median precision",1/np.median(w)),("mean variance",np.mean(1/w))]:
            for test,quantile in [("t",stats.t.ppf(.975,df)),("normal",stats.norm.ppf(.975))]:
                # A concave improvement cannot be inferred by looking only at
                # a distant endpoint of the band. Solve the squared quadratic
                # and require the original, unsquared upper bound to vanish.
                z=quantile**2*scale
                coeff=[b[1]**2-z*V[1,1],2*(b[0]*b[1]-z*V[0,1]),b[0]**2-z*(V[0,0]+future)]
                def upper(x):
                    return b[0]+b[1]*x+quantile*np.sqrt(scale*(future+np.array([1,x])@V@[1,x]))
                roots=[float(v.real) for v in np.roots(coeff) if abs(v.imag)<1e-8 and abs(upper(v.real))<1e-7]
                roots=sorted(v for v in roots if -40<=v<=120)
                out.append(dict(config=config,scale=label,future=labelw,quantile=test,
                           root1=roots[0] if roots else np.nan,root2=roots[-1] if len(roots)>1 else np.nan,
                           roots=len(roots),upper_at_41_8=upper(41.8),upper_at_25_7=upper(25.7)))
    return out

def main():
    d=original()
    cases=[];sensitivity=[];bands=[];predictions=[]
    for name in ['as printed','lower','upper','equal row','equal trial','no PHIRST','no STRIDE-4']:
        a=d.copy()
        if name.startswith('no '):a=a[a.study!=name[3:]]
        if name=='lower':a.loc[a.censored,'weight']=.00001
        if name=='upper':a.loc[a.censored,'weight']=.09999
        if name=='equal row':a.weight=1.
        if name=='equal trial':a.weight=1./a.groupby('study').study.transform('size')
        x=a.change.to_numpy();r=a.odds.to_numpy()
        y=np.log(r)
        g=a.study.to_numpy()
        w=a.weight.values
        for rho in [0,.25,.5,.75]:
            b,V,s2,y0=fit(x,y,w,g,rho)
            config=name+' '+str(rho)
            bands.extend(crossings(b,V,s2,w,len(y)-2,config))
            for unit in ["study","drug"]:
                group=a[unit].to_numpy()
                p,m=grouped(x,y,w,g,group,rho)
                avg=lambda v:np.average(v,weights=w)
                mse=avg((p-y)**2)
                null=avg((m-y)**2)
                gain=(p-y)**2-(m-y)**2
                nbetter=sum(np.average(gain[group==k],weights=w[group==k])<0 for k in np.unique(group))
                cases.append(dict(method=name,rho=rho,unit=unit,blocks=len(np.unique(group)),
                       n=len(r),intercept=b[0],slope=b[1],residual_scale=s2,se=np.sqrt(V[1,1]*s2),
                       weighted_R2=1-avg((y-b[0]-b[1]*x)**2)/avg((y-y0)**2),MSE=mse,intercept_MSE=null,
                       difference=mse-null,predictive_R2=1-mse/null,MAE=avg(abs(p-y)),base_MAE=avg(abs(m-y)),
                       blocks_better=nbetter))
                if name=="as printed" and rho==0:
                    for k in range(len(x)):
                        predictions.append(dict(row=k+1,unit=unit,trial=g[k],drug=a.drug.iloc[k],distance=x[k],weight=w[k],
                                 observed_log_OR=y[k],predicted=p[k],intercept=m[k],squared_difference=gain[k]))
    v=pd.DataFrame(cases)
    save(v,"trial_walk")
    save(bands,"trial_bands")
    save(predictions,"trial_validation")
    print(v[v.method=="as printed"].iloc[:4].round(5).to_string(index=False))
    cols=['scale','future','quantile','root1','root2','upper_at_41_8']
    z=pd.DataFrame(bands)
    print(z[(z.config=='as printed 0')&(z['quantile']=='t')][cols].round(4).to_string(index=False))
if __name__=="__main__":main()
