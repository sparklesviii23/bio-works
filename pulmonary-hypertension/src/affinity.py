"""Tests of scale equivalence in published measurements of natural ligands."""
from common import np, pd, stats, save, R, PR
from fractions import Fraction as Q
from decimal import Decimal
from itertools import permutations
from math import prod, log, exp
from scipy.optimize import linprog

ONE = Q(1)
BASE = 10**8
NAMES = ["ActA", "ActB", "BMP10", "BMP9", "GDF11"]


def kinetics():
    rows = []
    for r in pd.read_csv("input/kinetic.tsv", sep="\t", dtype=str).itertuples():
        def radius(x):
            return Q(10) ** Decimal(x).as_tuple().exponent / 2

        a, b, d = (Q(v) for v in (r.ka, r.kd, r.KD))
        i, j, k = (radius(v) for v in (r.ka, r.kd, r.KD))
        low, high = (b-j)/(a+i), (b+j)/(a-i)
        assert 0 < low < high and low < d+k and d-k < high
        rows.append(dict(ligand=r.ligand,printed_pM=float(10**12*d),rate_pM=float(10**12*b/a),
                         discrepancy_pct=float(100*(b/a/d-1)),
                         min_pM=float(10**12*low),max_pM=float(10**12*high),
                         lower_overlap=float(10**12*max(d-k,low)),
                         upper_overlap=float(10**12*min(d+k,high))))
    assert len(rows)==9
    save(rows,"affinity_rates")


def graph(p,order=(), fixed=False):
    edges=[]
    for r in p.itertuples():
        u,v,w="constant" if fixed else r.study,r.receptor+"-"+r.ligand,Q(r.pM)
        edges.extend([(u,v,w,1),(v,u,1/w,1)])
    edges.extend([("IIA-"+b,"IIA-"+a,ONE,0) for a,b in zip(order,order[1:])])
    return edges


def bound(edges):
    """Approximate with a log LP. Check both ends of a rational interval exactly."""
    nodes=sorted(set(e[0] for e in edges)|set(e[1] for e in edges))
    n=len(nodes)
    j={k:i for i,k in enumerate(nodes)}
    a=np.zeros((len(edges),n+1));b=np.empty(len(edges))
    for k,(u,v,w,s) in enumerate(edges):
        a[k,j[v]]+=1
        a[k,j[u]]-=1
        a[k,n]=-s
        b[k]=log(w)
    r=linprog([0]*n+[1],A_ub=a,b_ub=b,bounds=[(None,None)]*n+[(0,None)],method="highs")
    assert r.success

    def bellman(numerator):
        factor=Q(numerator,BASE)
        weights=[w*factor**s for _,_,w,s in edges]
        dist=[ONE]*n
        pred={}
        for _ in range(n):
            change=None
            for k,(u,v,w,s) in enumerate(edges):
                cand=dist[j[u]]*weights[k]
                if dist[j[v]]>cand:
                    dist[j[v]]=cand
                    pred[v]=k
                    change=v
            if change is None:
                assert all(dist[j[v]]<=dist[j[u]]*w*factor**s for u,v,w,s in edges)
                return True,dict(zip(nodes,dist))
        v=change
        for _ in range(n):
            v=edges[pred[v]][0]
        origin=v; cyc=[]
        for _ in range(n):
            e=edges[pred[v]]
            assert e[1]==v
            v=e[0];cyc.append(e)
            if v==origin:break
        assert origin==v
        size=sum(e[3] for e in cyc);weight=prod(e[2] for e in cyc)
        assert size>0 and weight*factor**size < 1
        return False,cyc[::-1]
    lo=max(BASE,int(BASE*exp(r.fun)))
    while True:
        valid,proof=bellman(lo)
        if not valid or lo==BASE:break
        lo-=1
    while not valid:
        valid,positive=bellman(lo+1)
        if valid:break
        proof=positive
        lo+=1
    if isinstance(proof,dict):
        assert lo==BASE
        return dict(low=1.,high=1.,cycle="",power=0,product="1"),proof
    assert valid
    pr=prod(e[2] for e in proof)
    path=[e[0] for e in proof]+[proof[-1][1]]
    size=sum(e[3] for e in proof)
    assert Q(lo,BASE)**size < 1/pr <= Q(lo+1,BASE)**size
    return dict(low=lo/BASE,high=(lo+1)/BASE,cycle=">".join(path),power=size,product=str(1/pr)),positive


def leave_one(p):
    rows=[]
    for k,r in p.iterrows():
        tr=p.drop(k)
        edges=graph(tr)[::2]
        cols=sorted(set(e[0] for e in edges)|set(e[1] for e in edges))
        def vec(u,v):
            row=np.zeros(len(cols))
            if u not in cols or v not in cols: return row
            row[cols.index(v)]=1
            row[cols.index(u)]=-1
            return row
        x=np.stack([vec(u,v) for u,v,_,_ in edges])
        y=np.array([log(w) for u,v,w,_ in edges])
        z=vec(r.study,r.receptor+"-"+r.ligand)
        estimable=bool(z.any() and np.linalg.matrix_rank(np.vstack([x,z]))==np.linalg.matrix_rank(x))
        pred=exp(z@np.linalg.lstsq(x,y,rcond=None)[0]) if estimable else np.nan
        obs=float(r.pM)
        rows.append(dict(study=r.study,pair=r.receptor+"-"+r.ligand,pM=obs,estimable=int(estimable),
                         fit_pM=pred,error=max(pred/obs,obs/pred)))
    save(rows,"affinity_holdout")


def main():
    kinetics()
    p=pd.read_csv("input/affinity.tsv",sep="\t",dtype=str)
    assert not p.duplicated(["study","receptor","ligand"]).any()
    assert len(p)==77 and set(p.ligand)==set(p[p.study=="F"].ligand)
    aa=p[p.receptor=="IIA"]
    primary=aa[aa.ligand.isin(NAMES)]
    q=p[(p.C=="25")&(p.assay=="SPR")]
    tests=[("all",p),("no_F",p[p.study!="F"]),("25C",p[p.C=="25"]),("25C_SPR",q),
           ("25C_SPR_BMPR2",q[q.receptor=="BMPR2"]),("25C_SPR_IIA",q[q.receptor=="IIA"]),
           ("25C_SPR_IIB",q[q.receptor=="IIB"]),("37C",p[p.C=="37"]),("SM",p[p.study.isin(["S","M"])]),
           ("temperatures",p[p.study.isin(["T25","T37"])]),("IIA",aa),("five",primary),
           ("five_no_F",primary[primary.study!="F"]),("five_F",primary[primary.study=="F"])]
    for k in sorted(p.study.unique()):
        tests.append(("remove_"+k,p[p.study!=k]))
    rows=[];certs=[]
    for name,panel in tests:
        for fix in [True,False]:
            out,d=bound(graph(panel,fixed=fix))
            tag="raw" if fix else "scale"
            rows.append(dict(panel=name,fit=tag,n=len(panel),groups=panel.study.nunique(),**out))
            certs.extend(dict(panel=name,fit=tag,node=k,weight=str(v)) for k,v in sorted(d.items()))
    save(rows,"affinity_fit")
    save(certs,"affinity_certificate")
    leave_one(p)

    g=pd.read_csv(R/"binding_energy.csv").set_index("ligand").loc[NAMES]
    assert np.allclose(g.kd_pm,primary[primary.study=="F"].set_index("ligand").loc[NAMES].pM.astype(float))
    c=pd.read_csv(R/"binding_intervals.csv")
    weights=[.5]+list((c.lower+c.upper)/2)
    copy_ranks=np.stack([stats.rankdata(g.A*w+g.B*(1-w))-3 for w in weights])
    partial=[]
    for tag in ["five","rates_only"]:
        z=g if tag=="five" else g.drop("BMP9")
        for w in weights:
            score=w*z.A+(1-w)*z.B
            for temp in (298.15,310.15):
                apparent=np.log(z.kd_pm*1e-12)*.00198720425864*temp
                partial.append(dict(panel=tag,w=w,temp=temp,rho=stats.spearmanr(score,z.kd_pm).statistic,
                                    offset=float(np.ptp((score-apparent).values))/2))
    save(partial,"affinity_temperature")
    rows=[];certs=[]
    for name,panel in [("primary",primary[primary.study=="F"]),("literature",primary[primary.study!="F"]),("union",primary)]:
        for i,order in enumerate(permutations(NAMES)):
            ranks=[order.index(k)-2 for k in NAMES]
            rho=copy_ranks@ranks/10
            out,d=bound(graph(panel,order))
            rows.append(dict(panel=name,id=i,order=" ".join(order),mean_rho=rho[0],
                             least_rho=min(rho),best_rho=max(rho),**out))
            certs.extend(dict(panel=name,id=i,node=k,weight=str(v)) for k,v in sorted(d.items()))
    save(rows,"affinity_order")
    save(certs,"affinity_order_certificate")


if __name__=="__main__":
    main()
