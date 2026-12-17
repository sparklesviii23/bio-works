"""Exact integer certificates for overlapping image margins. Observed counts only."""
import re
import xml.etree.ElementTree as ET
from itertools import product
from math import ceil
import numpy as np
from scipy.optimize import linprog, milp, Bounds, LinearConstraint
from scipy.sparse import csr_matrix
from common import save
from geo import grab

IM = "FGR"
TYPES = ["F","G","R","FG","FR","GR","FGR"]
DEATH = [247,204,177]
GAPS = [[1,6,16],[1,5,15],[1,5,19]]
TOTAL = [872,707,685]
POP = [96,347,353,136,172,57,32]
PREV = [0,0,305,84,91,46,24]
LIMIT, SCALE = 1193, 10**7


def read_source():
    def xml(pmc):
        x=f"PMC{pmc}.1"
        return ET.parse(grab(f"https://pmc-oa-opendata.s3.amazonaws.com/{x}/{x}.xml"))
    def clean(q):
        return " ".join("".join(q.itertext()).split())
    def table(doc):
        return [[clean(c) for c in r] for r in doc.find(".//table-wrap").findall(".//tr")]
    p=xml(13240081)
    t=table(p)
    body=clean(p.find(".//body"))
    for s in ["1,108 participants","979 participants","479 participants","247 participants",
              "204 participants","177 participants","6 [1, 16]","5 [1, 15]","5 [1, 19]"]:
        assert s in body
    assert [int(re.search(r"n = (\d+)",c)[1]) for c in t[0][1:4]]==TOTAL
    vals={row[0]:row[1:4] for row in t if row}
    labels=["Control","Disease Comparator","Pulmonary Hypertension",*[f"Group {i}" for i in range(1,6)],"Prevalent PH"]
    counts={k:[int(x.split()[0]) for x in vals[k]] for k in labels}
    records=[]
    for k,j in product(labels,range(3)):
        raw=counts[k][j]
        percent=int(re.search(r"\((\d+\.\d)%",vals[k][j])[1].replace(".",""))
        choices=[n for n in range(TOTAL[j]+1) if abs(n*2000-2*percent*TOTAL[j])<=TOTAL[j]]
        assert len(choices)==1
        records.append(dict(row=k,measure=IM[j],printed=raw,printed_percent=percent/10,
                            from_percent=choices[0],exact_percent=100*raw/TOTAL[j]))
    assert [r["row"] for r in records if r["printed"]!=r["from_percent"]]==["Group 1"]
    for j in range(3):
        assert sum(counts[k][j] for k in labels[:3])==TOTAL[j]
        assert counts[labels[2]][j]-sum(counts[k][j] for k in labels[4:8])==[295,255,230][j]
    save(records,"pvd_margins")
    u=table(xml(9897285))
    assert [int(re.search(r"n = (\d+)",c)[1]) for c in u[0][2:7]]==POP[2:]
    v=next(r for r in u if r[0]=="Prevalent PH, n")
    assert [int(x.split()[0]) for x in v[2:7]]==PREV[2:]
    assert sum(POP)==1193
    return [counts[k] for k in labels[:2]+labels[3:8]],counts["Prevalent PH"]


class Model:
    """All variables are counts from zero through LIMIT. All matrix entries are integers."""
    def __init__(self):
        self.var=[]
        self.rows=[]
    def new(self,key):
        self.var.append(key)
        return len(self.var)-1
    def add(self,plus,minus=(),lo=None,hi=None):
        d={}
        for s,q in [(1,plus),(-1,minus)]:
            for i in q:
                d[i]=d.get(i,0)+s
        self.rows.append((d,-10**6 if lo is None else lo,10**6 if hi is None else hi))
    def eq(self,plus,n,minus=()):
        self.add(plus,minus,n,n)
    def finish(self):
        self.A=np.zeros((len(self.rows),len(self.var)),dtype=np.int64)
        for i,(d,_,_) in enumerate(self.rows):
            for j,k in d.items():
                self.A[i,j]=k
        self.lo=np.array([a for _,a,b in self.rows],dtype=np.int64)
        self.hi=np.array([b for _,a,b in self.rows],dtype=np.int64)
        self.B=np.vstack([self.A,-self.A])
        self.h=np.r_[self.hi,-self.lo]
        self.sparse=csr_matrix(self.B)
    def edge(self,plus,sign,minus=()):
        cost=np.zeros(len(self.var),dtype=np.int64)
        for v in plus: cost[v]+=sign
        for v in minus:cost[v]-=sign
        # A multiplier vector y <= 0 proves h'y + min((cost-B'y)'x) is a lower bound.
        ans=linprog(cost,A_ub=self.sparse,b_ub=self.h,bounds=(0,LIMIT),method="highs")
        assert ans.success,ans.message
        y=np.rint(np.minimum(ans.ineqlin.marginals,0)*SCALE).astype(np.int64)
        assert np.max(abs(y))<10**11
        rem=cost*SCALE-self.B.T@y
        proof=sum(int(a)*int(b) for a,b in zip(y,self.h))+LIMIT*sum(min(int(x),0) for x in rem)
        bound=-((-proof)//SCALE)
        def valid(x):
            return (min(x)>=0 and max(x)<=LIMIT and all(self.B@x<=self.h) and int(cost@x)==bound)
        x=np.rint(ans.x).astype(np.int64)
        if not valid(x):
            ans=milp(cost,integrality=1,bounds=Bounds(0,LIMIT),
                     constraints=LinearConstraint(self.sparse,-np.inf,self.h),options={"mip_rel_gap":0})
            assert ans.success,ans.message
            x=np.rint(ans.x).astype(np.int64)
        assert valid(x),(cost@x,bound,proof)
        return int(cost@x)*sign,proof,x,y


class Record:
    def __init__(self):
        self.stats=[];self.cert=[]
    def test(self,m,description,target,plus,minus=()):
        row=dict(model=description,quantity=target)
        for code,sign in [("min",1),("max",-1)]:
            v,b,x,y=m.edge(plus,sign,minus)
            row[code]=v
            self.cert.append(dict(model=description,quantity=target,side=code,value=v,
                lower_scaled=b,scale=SCALE,primal=" ".join(f"{i}={x[i]}" for i in np.flatnonzero(x)),
                dual=" ".join(f"{i}={y[i]}" for i in np.flatnonzero(y))))
        self.stats.append(row)
        return row


def build(model,counts,prev):
    m=Model()
    mask={k:m.new("all:"+k) for k in TYPES}
    def subset(which):
        return [v for k,v in mask.items() if all(l in k for l in which)]
    m.eq(mask.values(),979); m.eq([mask["FGR"]],479)
    for k,n in zip(IM,TOTAL): m.eq(subset(k),n)
    for size,n in [(1,173),(2,327)]:m.eq([v for k,v in mask.items() if len(k)==size],n)
    target={"both "+k:subset(k) for k in TYPES[3:6]}
    # Death or transplant has one status per person for these calculations.
    ev={k:m.new("event:"+k) for k in TYPES}
    for k in TYPES: m.add([ev[k]],[mask[k]],hi=0)
    for k,n in zip(IM,DEATH):
        m.eq([v for t,v in ev.items() if k in t],n)
    target.update({"union events":list(ev.values()),"triple events":[ev["FGR"]]})
    for k in TYPES[3:6]:
        target["events both "+k]=[ev[t] for t in TYPES if all(l in t for l in k)]
    if model=="all":
        return m,mask,target
    case={(g,p,k):m.new(f"{g-1}:{p}:{k}") for k in TYPES for g in range(7)
          for p in ([0,1] if g>1 else [0])}
    def select(group=range(7),state=(0,1),letter=""):
        return [v for (g,p,k),v in case.items() if g in group and p in state and all(c in k for c in letter)]
    for k in TYPES:
        m.eq([v for (g,p,t),v in case.items() if k==t],0,[mask[k]])
    for g in range(7):
        m.add(select([g],[1]),hi=PREV[g]);m.add(select([g],[0]),hi=POP[g]-PREV[g])
        for j,c in enumerate(IM):
            q=select([g],letter=c)
            if j==1 and g>=2:
                if model=="reconciled":
                    m.eq(q,255 if g==2 else counts[g][j])
                elif model=="printed" and g==2:
                    m.eq(q,225)
                elif model=="unassigned" or model=="printed":
                    m.add(q,lo=counts[g][j])
                else:raise ValueError(model)
            else:
                m.eq(q,counts[g][j])
    for j,c in enumerate(IM): m.eq(select(state=[1],letter=c),prev[j])
    one=select([2],letter="FGR")
    target.update({"Group 1 union":select([2]),"Group 1 triple":one,
        "prevalent 1 triple":select([2],[1],"FGR"),"incident 1 triple":select([2],[0],"FGR"),
        "any PH triple":select(range(2,7),letter="FGR"),"prevalent PH triple":select(state=[1],letter="FGR")})
    for g in [0,1,3,4,5,6]:
        k=["control","comparator","1","2","3","4","5"][g]
        target["triple "+k]=select([g],letter="FGR")
    z=m.new("co_event")
    m.add([z],one,hi=0);m.add([z],[ev["FGR"]],hi=0)
    m.add(one+[ev["FGR"]],[z],hi=479)
    target["Group 1 triple event"]=[z]
    return m,mask,target


def run():
    counts,prev=read_source()
    rec=Record()
    for model in ["all","reconciled","printed","unassigned"]:
        m,mask,targets=build(model,counts,prev)
        m.finish()
        for k,plus in targets.items():rec.test(m,model,k,plus)
    save(rec.stats,"pvd_overlap")
    save(rec.cert,"pvd_proof")


if __name__=="__main__":
    run()
