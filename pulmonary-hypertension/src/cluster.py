"""Reconcile protein transition diagrams, the risk tables and the displayed survival curves."""
from collections import Counter
from fractions import Fraction as Q
from functools import lru_cache
from itertools import product,combinations
from math import comb,lcm
from zipfile import ZipFile
from xml.etree import ElementTree as ET
from pypdf import PdfReader
from common import np,pd,stats,save
from geo import grab

SRC="https://pmc-oa-opendata.s3.amazonaws.com/PMC12369885.1/"
MATS={
 "UK":[[21,7,1,0],[8,29,4,4],[0,9,7,5],[0,5,2,23]],
 "France":[[7,1,4,0],[3,6,10,6],[1,6,21,6],[0,1,0,7]]}
N={"UK":([29,45,21,30],[29,50,14,32],36),"France":([12,25,34,8],[11,14,35,19],38)}
PANELS={"C":("worsening","stable_or_improved"),"D":("improved","stable")}
RISKS={"worsening":[8,7,5,5],"stable_or_improved":[58,56,53,53],
       "improved":[8,8,8,7],"stable":[21,18,13,7]}
POINTS={"worsening":[105,165,245,310,465],"stable_or_improved":[151,200,248,269,290,324,475],
        "improved":[903,1099,1165],"stable":[781,818,859,911,948,961,981,1017,1067,1098,1112,1127,1171]}


def figure():
    paper=PdfReader(grab(SRC+"PMC12369885.1.pdf"))
    f=paper.pages[7].images[0].image
    assert f.size==(1333,984)
    doc=ET.fromstring(ZipFile(grab(SRC+"rccm.202408-1574OCS1.docx")).read("word/document.xml"))
    words="".join(t.text or "" for t in doc.iter() if t.tag.endswith("}t"))
    for s in ["12.1 (11.0","4.6 (3.9","17 treatment","December 31, 2022"]:
        assert s in words
    r,g,b=np.asarray(f.convert("RGB"),int).transpose(2,0,1)
    weights=[r-np.maximum(g,b),b-r,np.minimum(b-r,g-r),np.minimum(r-g,b-g)]
    out=[];coords=[]
    for (name,ns),w in zip(RISKS.items(),weights):
        n=ns[0];k=ns[-1]
        top,span=(554,270) if name in PANELS["C"] else (554.75,270)
        for x in POINTS[name]:
            q=np.maximum(w[547:798,x-2:x+3]-19,0).sum(axis=1)
            y=q@np.arange(547,798)/q.sum()
            e=(y-top)/span*n
            coords.append(dict(curve=name,x=x,y=y,top=top,height=span,
                               equivalent_deaths=e,nearest=round(e)))
        # With one or more censors and k remaining, survival is >= k/(n-1).
        y_no=top+span*(1-k/n)
        y_cens=top+span*(1-k/(n-1))
        assert abs(y_no-y)<=2 and y-y_cens>2
        out.append(dict(curve=name,n0=n,n1=ns[1],n2=ns[2],n3=k,
                    terminal_y=y,all_deaths_y=y_no,max_y_if_censored=y_cens,
                    pixel_exclusion=y-y_cens,implied_deaths=n-k))
    save(coords,"cluster_pixels");save(out,"cluster_survival")


def exchange(m):
    # Under exchange of the two visits for each person, condition on unordered pairs.
    pairs=[(i,j,int(m[i,j]+m[j,i])) for i,j in combinations(range(4),2) if m[i,j]+m[j,i]]
    d=lcm(*(n for i,j,n in pairs))
    total=2**sum(n for i,j,n in pairs)
    def score(choices):
        md=[0]*4
        value=0
        for (i,j,n),x in zip(pairs,choices):
            delta=2*x-n
            md[i]+=delta;md[j]-=delta
            value+=delta*delta*(d//n)
        return sum(x*x for x in md),value
    a,b=score([int(m[i,j]) for i,j,n in pairs])
    mass=tail_a=tail_b=0
    for v in product(*(range(n+1) for i,j,n in pairs)):
        w=1
        for (i,j,n),x in zip(pairs,v): w*=comb(n,x)
        u,t=score(v)
        tail_a+=w*(u>=a);tail_b+=w*(t>=b);mass+=w
    assert mass==total
    return dict(p_margin=tail_a/mass,p_symmetry=tail_b/mass,
                margin_extreme=tail_a,symmetry_extreme=tail_b,total=mass)


def transitions():
    out=[];cells=[];mcn=[]
    for group,mat in MATS.items():
        m=np.asarray(mat);a,b,display=N[group]
        assert m.sum(0).tolist()==b and m.sum(1).tolist()==a
        n=sum(a);k=int(n-np.trace(m))
        for i,j in product(range(4),repeat=2):
            cells.append(dict(cohort=group,first=i+1,next=j+1,people=m[i,j]))
        for i in range(4):
            u,v=a[i]-m[i,i],b[i]-m[i,i]
            p=stats.binomtest(u,u+v,.5).pvalue
            mcn.append(dict(cohort=group,cluster=i+1,enter=v,leave=u,
                       p=p,bonferroni=min(1.,p*8)))
        out.append(dict(cohort=group,n=n,stable=n-k,changed=k,rate=k/n,display_percent=display,
                    change_to_match=k-round(n*display/100),
                    min_changed_if_five_errors_per_visit=max(0,k-10),
                    max_changed_if_five_errors_per_visit=min(n,k+10),**exchange(m)))
    save(cells,"cluster_cells");save(out,"cluster_switch");save(mcn,"cluster_flows")


@lru_cache(None)
def schedules(a,b):
    if not(a+b):return ((),)
    return tuple(((i,j),)+s for i,j in product(range(a+1),range(b+1))
                 if i+j for s in schedules(a-i,b-j))


@lru_cache(None)
def component(a,b,i,j):
    d=i+j;n=a+b
    assert 0<d<=n and 0<=i<=a and 0<=j<=b
    return Q(i*n-d*a,n),Q(d*a*b*(n-d),n*n*(n-1)) if n>1 else Q(0)


def U(a,b,sequence):
    u=Q(0);v=Q(0)
    for i,j in sequence:
        h,w=component(a,b,i,j)
        u+=h;v+=w;a-=i;b-=j
    return u,v


def score(a,b,t):
    u,v=U(a,b,t)
    return u*u/v


def logrank():
    ranges=[];extension=[]
    for panel,(i,j) in PANELS.items():
        a,b=RISKS[i],RISKS[j]
        options=[]
        for year in range(3):
            block=schedules(a[year]-a[year+1],b[year]-b[year+1])
            options.append([U(a[year],b[year],s) for s in block])
        values=[]
        for seq in product(*options):
            u=sum(z[0] for z in seq);v=sum(z[1] for z in seq)
            values.append(u*u/v)
        few=min(values);many=max(values)
        exact=stats.fisher_exact([[a[0]-a[-1],a[-1]],[b[0]-b[-1],b[-1]]]).pvalue
        if panel=="C":
            seen=[(1,0),(0,2),(1,0),(0,1),(1,0),(0,1),(0,1)]
        else:
            seen=[(0,1)]*12+[(1,0)]+[(0,1)]*2
        s=score(a[0],b[0],seen)
        assert few<=s<=many
        ranges.append(dict(panel=panel,orders=len(values),min_chisq=str(few),max_chisq=str(many),
            p_min=stats.chi2.sf(float(many),1),p_max=stats.chi2.sf(float(few),1),
            example_chisq=float(s),example_p=stats.chi2.sf(float(s),1),fisher_3y=exact))
        # One possible extension. The figure need not show the analysis cutoff.
        u,v=U(a[0],b[0],seen)
        found=[]
        for d in range(1,6):
            for x,y in product(range(1,a[-1]+1),range(1,b[-1]+1)):
                if d>(x if panel=="C" else y):continue
                tail=[(1,0) if panel=="C" else (0,1)]*d
                h,w=U(x,y,tuple(tail))
                z=(u+h)**2/(v+w)
                p=stats.chi2.sf(float(z),1)
                if (panel=="C" and p<.001) or (panel=="D" and .0055<=p<.0065):
                    found.append((d,a[-1]+b[-1]-x-y,x,y,p))
            if found:break
        d,c,x,y,p=min(found)
        extension.append(dict(panel=panel,extra_events=d,extra_censored=c,at_risk_first=x,
                         at_risk_second=y,p=p))
    save(ranges,"cluster_rank");save(extension,"cluster_extension")


def reclass():
    # If both panels share a three-year outcome clock and the same index sample.
    # Initial cluster 4 contains no transitions into 1. Its survival is unspecified.
    uk=np.asarray(MATS["UK"])
    assert uk[0,0]==21 and uk[0,1:].sum()==8 and uk[1:3,0].sum()==8 and uk[1:3,1:].sum()==58
    assert uk[3,0]==0 and uk[3].sum()==30
    out=[]
    for j in range(31):
        n=125;d=23+j
        def auc(tp):
            return .5*(tp/d+1-(29-tp)/(n-d))
        out.append(dict(unknown_deaths=j,death_total=d,first=auc(15),second=auc(17),
                    gain=auc(17)-auc(15),hard_error_gain=4/n))
    save(out,"cluster_reclass")


def run():
    figure()
    transitions()
    logrank()
    reclass()


if __name__=="__main__":
    run()
