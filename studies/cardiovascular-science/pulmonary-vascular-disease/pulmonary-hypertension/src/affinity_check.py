"""Verify every solution and every cycle inequality with exact fractions."""
import csv
from collections import defaultdict, Counter
from fractions import Fraction as Q
from itertools import permutations
from pathlib import Path


def data(path):
    with open(path, newline="") as stream:
        return list(csv.DictReader(stream,delimiter="\t" if str(path).endswith(".tsv") else ","))


def check():
    raw=data("input/affinity.tsv")
    passed=0
    endpoints=[]
    for base,key in [("fit","fit"),("order","id")]:
        tab=data("results/affinity_"+base+".csv")
        assignments=defaultdict(dict)
        for c in data("results/affinity_"+("" if base=="fit" else "order_")+"certificate.csv"):
            assignments[c["panel"],c[key]][c["node"]]=Q(c["weight"])
        assert len(assignments)==len(tab)
        five=sorted(row["ligand"] for row in data("results/binding_energy.csv"))
        if base=="order":
            assert len(tab)==360
            assert Counter(c["order"] for c in tab)==Counter({" ".join(s):3 for s in permutations(five)})
        for c in tab:
            panel=c["panel"]
            def use(r):
                temp=r["C"]
                spr25=temp=="25" and r["assay"]=="SPR"
                f=r["study"]=="F"
                a=r["receptor"]=="IIA"
                if panel.startswith("remove_"):return r["study"]!=panel[7:]
                if panel.startswith("25C_SPR_"):
                    return spr25 and r["receptor"]==panel[8:]
                if panel in ("primary","five_F","five_no_F","literature","union","five"):
                    return (a and r["ligand"] in five and
                       (f if panel in ("primary","five_F") else not f if panel in ("literature","five_no_F") else True))
                return {"all":True,"no_F":not f,"25C":temp=="25","25C_SPR":spr25,
                        "37C":temp=="37","SM":r["study"] in ["S","M"],
                        "temperatures":r["source"]=="townson","IIA":a}[panel]
            f,g=Q(c["low"]),Q(c["high"])
            assert 0< f <= g and g-f<=Q(1,10**8)
            values=assignments[panel,c[key]]
            assert min(values.values())>0
            edges=defaultdict(list)
            for r in filter(use,raw):
                a="constant" if c.get("fit")=="raw" else r["study"]
                b=r["receptor"]+"-"+r["ligand"]
                v=Q(r["pM"])
                assert v/g<=values[b]/values[a]<=v*g
                edges[a,b].append(v)
                edges[b,a].append(1/v)
            if "order" in c:
                names=["IIA-"+t for t in c["order"].split()]
                for x,y in zip(names,names[1:]):
                    assert values[x]<=values[y]
                    edges[y,x].append(Q(1))
            if c["cycle"]:
                loop=c["cycle"].split(">")
                assert loop[0]==loop[-1]
                k=0
                o=Q(1)
                for x,y in zip(loop,loop[1:]):
                    o*=min(edges[x,y])
                    if not (x.startswith("IIA-") and y.startswith("IIA-")):k+=1
                assert (k>0 and k==int(c["power"]) and 1/o==Q(c["product"])
                        and f**k*o<1<=g**k*o)
            else:
                assert f==g==1
            passed+=1
            endpoints.append((panel,key,c[key],len(edges),int(c["power"])))
    assert passed==408
    return endpoints


if __name__=="__main__":
    with Path("results/affinity_check.csv").open("w",newline="") as stream:
        t=csv.writer(stream,lineterminator="\n")
        t.writerow(["panel","key","value","edges","cycle_power"])
        t.writerows(check())

