"""Recomputations from source transcriptions, independent of cohort and workbook pipelines."""
from pathlib import Path
from fractions import Fraction as F
import hashlib, json, zipfile, re, math, sys
from xml.etree import ElementTree as ET
import numpy as np
from scipy.special import expit
from scipy.stats import beta
R=Path(__file__).resolve().parents[1]
def area(a,b,m,e,lo,hi):
    if min(a,b,m,e,lo,hi)<0 or not lo<=hi<=m:raise ValueError('invalid bounds')
    return max(0,a-e)+lo,a+min(b,e)+hi
def stats(a,b,m):
    n=a+b+m
    need=n//2+1-a
    # one-sided 97.5% exact lower limits on the two recorded disjoint proportions
    def lcb(x):return float(beta.ppf(.025,x,n-x+1)) if x else 0
    return dict(observed=a/(a+b),eligible_if_all=n,missing=m,above=[a/n,1-b/n],
                simultaneous=[lcb(a),1-lcb(b)],missing_above_min=need,fraction=need/m,
                robust_if_five_errors=need+5,minimum_missed_below_for_no_majority=m-need+1,
                worst_share_error=m/(2*n),identified_if_audit_95pct_above=area(a,b,m,5,math.ceil(.95*m),m))
def profid():
    H,L=25058,107603
    report={'crude':dict(H=1193/H,L=1567/L,rr=float(F(1193,H)/F(1567,L)),share=1567/2760)}
    for t,h,l,hlo,hhi,llo,lhi in [(12,184,38,168,201,34,41),(36,341,87,318,363,81,92)]:
        def share(x,y):return float(F(L*y,L*y+H*x))
        logits=math.log(L*l/(H*h))
        se=[(x-y)/3.92 for x,y in [(math.log(hhi),math.log(hlo)),(math.log(lhi),math.log(llo))]]
        scenarios={}
        for rho in [-1,0,1]:
            z=math.sqrt(max(0,se[0]**2+se[1]**2-2*rho*se[0]*se[1]))
            scenarios[str(rho)]=list(expit(np.array([logits-1.96*z,logits+1.96*z])))
        report[str(t)]=dict(H=h/1e4,L=l/1e4,ratio=h/l,standardized=share(h,l),
          marginal_box=[share(hhi,llo),share(hlo,lhi)],rounding_box=[share(2*h+1,2*l-1),share(2*h-1,2*l+1)],
          log_delta=scenarios,pi_tie=l/(h+l),equal_sizes=share(L*h,H*l),
          low_risk_stratum_relative_retention_at_tie=H*h/(L*l))
    return report
def dl():
    x=[85,606,1567];y=[36,110,1193]; logits=np.log(np.divide(x,y));v=1/np.array(x)+1/np.array(y)
    w=1/v; q=sum(w[i]*w[j]*(logits[i]-logits[j])**2 for i in range(3) for j in range(i))/sum(w)
    tau=(q-2)*sum(w)/(sum(w)**2-w@w)
    weights=1/(v+tau)
    return dict(estimate=expit(np.average(logits,weights=weights)),I2=1-2/q,
        interval=list(expit(np.average(logits,weights=weights)+np.array([-1,1])*1.96/sum(weights)**.5)))
def workbook():
    # Raw worksheet XML + normal equations with a separate train/test implementation.
    path=R/'data/zenodo/raw/Brugada ECG Database.xlsx'
    assert hashlib.sha256(path.read_bytes()).hexdigest()=='f71b578239b5f37040b2afb946625413cb037d5057d4cf6d0ae649ad604ec4b9'
    with zipfile.ZipFile(path) as book: rows=ET.fromstring(book.read('xl/worksheets/sheet1.xml')).findall('.//{*}row')
    pairs={}
    for row in rows:
        if not 3<=int(row.get('r'))<=132:continue
        d={re.sub(r'\d','',c.get('r')):c.findtext('{*}v') for c in row.findall('{*}c')}
        if not d.get('A'):continue
        key=hashlib.sha256(('cardiac-Z-v2/'+str(int(d['A']))).encode()).hexdigest()
        assert key not in pairs
        pairs[key]=[1,float(d['I'])-float(d['K']),float(d['AO'])-float(d['AQ']),float(d['D'])-float(d['F'])]
    z=np.array([pairs[k] for k in sorted(pairs)])
    assert len(z)==87
    res={}
    for label,idx in [('mean',[0]),('Q',[0,1]),('T',[0,2]),('QTogether',[0,1,2])]:
        x=z[:58,idx]; y=z[:58,-1]
        co=np.linalg.solve(x.T@x,x.T@y)
        res[label]=float(np.mean(abs(z[58:,-1]-z[58:,idx]@co)))
    ref=json.loads((R/'results/zenodo_analysis.json').read_text())['heldout_ST_V1_minus_V3_workbook_units']
    assert all(abs(ref[k]['mae']['estimate']-v)<1e-12 for k,v in res.items())
    return res
if __name__=='__main__':
    data=dict(oregon=stats(85,36,593),finland=stats(606,110,5153),profid=profid(),dl=dl(),PPV=float(F(9*54,9*54+99946)))
    if '--research' in sys.argv:
        (R/'results/xml_recheck.json').write_text(json.dumps(workbook(),indent=2))
    (R/'results/independent.json').write_text(json.dumps(data,indent=2))
