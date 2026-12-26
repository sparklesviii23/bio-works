"""Integer diagnostic accuracy constraints at a single cutoff and an endpoint check."""
import itertools,xml.etree.ElementTree as ET
from common import *
from fractions import Fraction as F
from geo import grab

# Table 1, Figure 2 and Results, order is sensitivity, specificity, precision, recall and F1.
arms=[('San Diego',100,200,[93,91,84,93,88]),('Phoenix',140,125,[92,94,95,92,93]),
      ('Boston',101,51,[84,97,100,84,91]),('combined',341,376,[90,93,92,90,91])]
def check():
    a=ET.parse(grab('https://pmc-oa-opendata.s3.amazonaws.com/PMC12823441.1/PMC12823441.1.xml'))
    s=lambda x:" ".join("".join(x.itertext()).split())
    header=" ".join(s(t) for t in a.findall('.//table-wrap')[0].findall('.//tr')[1])
    for name,p,n,_ in arms:
        assert f"(n = {p})" in header and f"(n = {n})" in header
    text=" ".join(s(p) for p in a.findall('.//body//p'))
    for t in ["13.0 ng","sensitivity: 84%; specificity: 97%","sensitivity 88%, specificity 92%, precision 1.0, recall 0.84","AUC, F1 score, precision and recall at the defined cutoff"]:
        assert t in text
    assert (sum(a[1] for a in arms[:3]),sum(a[2] for a in arms[:3]))==arms[-1][1:3]

def evaluate(arm,t,f):
    name,p,n,z=arm
    observed=[F(t,p),F(n-f,n),F(t,t+f),F(t,p),F(2*t,p+t+f)]
    # Allow either endpoint at a rounding tie. Precision in Boston has one decimal place.
    error=max(abs(100*u-v)-(F(5) if v==100 else F(1,2)) for u,v in zip(observed,z))
    return max(0,error),list(map(float,observed))

def main():
    check()
    rows=[]
    choices=[]
    for arm in arms:
        name,p,n,z=arm
        # A true count outside the marginal two point window has discrepancy over 1.5 points.
        possibilities=[]
        for t in range(1,p+1):
            if abs(100*t-z[0]*p)>2*p:continue
            for f in range(n+1):
                if abs(100*(n-f)-z[1]*n)>2*n:continue
                delta,measures=evaluate(arm,t,f)
                possibilities.append((t,f,delta))
        q=min(j[2] for j in possibilities)
        assert q<=1
        choices.append(possibilities)
        rows.append(dict(group=name,case=p,control=n,rounded_tables=sum(v==0 for t,f,v in possibilities),
             min_extra_pp=float(q),nearest_specificity_under=(z[1]*n//100)/n,nearest_specificity_over=-( (-z[1]*n)//100)/n))
    save(rows,"notch_tables")
    best=F(100)
    ans=[]
    for trio in itertools.product(*choices[:3]):
        t=sum(z[0] for z in trio)
        f=sum(z[1] for z in trio)
        q=max(v for _,_,v in trio)
        err,_=evaluate(arms[-1],t,f)
        m=max(q,err)
        if m<best:best=m;ans=[]
        if m==best:ans.append(trio+((t,f,err),))
    assert 0<best<1
    out=[]
    for i,solution in enumerate(ans):
        for arm,(t,f,z) in zip(arms,solution):
            err,values=evaluate(arm,t,f)
            out.append(dict(example=i,group=arm[0],max_extra_pp=float(best),own_extra_pp=float(err),TP=t,FP=f,
                   **dict(zip(['sensitivity','specificity','precision','recall','F1'],values))))
    save(out,'notch_joint')
    # Crude probabilities from published extremes only. This is not a time-to-event model.
    tab=[[35,19],[14,40]]
    ci=stats.contingency.relative_risk(35,54,14,54).confidence_interval()
    save([dict(top=35/54,middle=23/53,bottom=14/54,crude_RR=35/14,lo=ci.low,hi=ci.high,p=stats.fisher_exact(tab).pvalue)],'cfdna_counts')

if __name__=="__main__":main()
