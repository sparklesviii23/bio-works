"""Independent elimination of all scale factors in the mixed-receptor comparison."""
import csv
from fractions import Fraction as Q
from itertools import product
from pathlib import Path


def feasible(group,shared_scale,sd,factor,bits):
    def box(p,x,y):
        m,s=Q(p[x]),Q(p[y])
        return max(0,m-s*sd)/factor,(m+s*sd)*factor
    a,b=box(group[0]["single"],"a","sd1")
    for g,i in zip(group,bits):
        z,w=box(g["single"],"b","sd2")
        (u,v),(s,t)=[box(g["dual"],x,y) for x,y in [("a","sd1"),("b","sd2")]][::1-2*i]
        if shared_scale:
            if max(z,s)>min(w,t):
                return False
            a,b=max(a,u),min(b,v)
        else:
            a=max(a,z*u/t)
            if s>0:b=min(b,w*v/s)
    return 0<b and a<=b


def check():
    def rows(name):
        with Path("results",name+".csv").open() as f:
            yield from csv.DictReader(f)
    data=list(rows("binding_poles"))
    groups={}
    for r in data:
        groups.setdefault(r["ligand"],{}).setdefault(r["partner"],{})[r["source"]]=r
    checks=0
    for r in rows("binding_enumeration"):
        g=groups[r["ligand"]]
        group=list(g.values()) if r["partner"]=="all" else [g[r["partner"]]]
        args=(group,r["freedom"]=="0",Q(r["sd"]))
        bits=list(map(int,r["assignment"][1:]))
        assert feasible(*args,Q(r["high"]),bits)
        assert Q(r["high"])==1 or not feasible(*args,Q(r["low"]),bits)
        checks+=1
    assert checks==252
    out=[]
    for ligand,g in groups.items():
        for key in list(g)+["all"]:
            group=list(g.values()) if key=="all" else [g[key]]
            for free in [0,1]:
                def ok(d):
                    return any(feasible(group,free==0,Q(d,10**8),1,b)
                        for b in product((0,1),repeat=len(group)))
                left,right=0,64*10**8
                assert not ok(left) and ok(right)
                while right-left>1:
                    mid=(left+right)//2
                    if ok(mid):right=mid
                    else:left=mid
                out.append((ligand,key,free,left/1e8,right/1e8))
    return out


if __name__=="__main__":
    with Path("results/mixed_check.csv").open("w",newline="") as stream:
        w=csv.writer(stream,lineterminator="\n")
        w.writerow(["ligand","partner","free_scale","min_sd_low","min_sd_high"])
        w.writerows(check())

