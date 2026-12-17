"""Independent checks for pressure, area and partition bounds. No solver is required."""
import csv
from fractions import Fraction
from pathlib import Path


def read(name):
    with Path("results",name+".csv").open() as stream:
        return list(csv.DictReader(stream))


def ints(s):
    return [int(x) for x in s.split()]


def check():
    groups=dict(donor=(0,26),LHD=(26,50),PH_LHD=(26,50),PAH=(76,4))
    src=read("artery_input")
    scale=10**11
    assert len(src)==325
    t=[]; f=[]
    for i,r in enumerate(src):
        assert int(r["pos"])==i and int(r["dx_pm"])==(24691000 if i==2 else 12345678*i)
        truth=ints(r["normalized"])
        assert len(truth)==4 and min(truth)>0
        for a,b in zip(r["stress_kPa"].split(),truth,strict=True):
            z=Fraction(a)*5*10**9/(5*10**9+int(r["dx_pm"]))
            assert abs(z*scale-b)<1
        t.append(truth)
        f.append(ints(r["force_centi_mN"]))
        assert len(f[-1])==80

    def prove(group,start,off,keep,dual,threshold):
        v=[ints(s.replace("="," ")) for s in dual.split()]
        assert len({k for k,_ in v})==len(v)>0
        assert min(k for k,_ in v)>=0 and max(k for k,_ in v)<325-start
        assert not off or sum(a for _,a in v)==0
        m=sum(abs(a) for _,a in v)
        assert m>0 and sum(t[start+k][group]*a for k,a in v)<=-m
        base=list(groups.values())[group][0]
        u=min(sum(f[start+k][base+j]*a for k,a in v) for j in keep)
        assert u*10**9>=100*threshold*m

    sets={}
    parts={}
    tested=0
    sharp=54846140
    for row in read("artery_certificate"):
        tag=row["model"];group=row["group"]
        pos=list(groups).index(group)
        base,num=groups[group]
        j=ints(row["keep"])
        assert j==sorted(set(j)) and min(j)>=0 and max(j)<num
        w=ints(row["weights"])
        assert len(w)==len(j) and min(w)>=0 and sum(w)==10**15
        b,c,st,off,l,h=[int(row[x]) for x in ["b","c","start","offset","low","high"]]
        assert b>0 and (off or c==0) and l<=h
        prove(pos,st,off,j,row["dual"],l)
        for k in range(st,325):
            u=sum(z*f[k][base+a] for a,z in zip(j,w))
            assert abs((u+100*c)*10**9-t[k][pos]*b)+b<=h*10**17
        tested+=1
        if tag in ["whole","shift","late","positive_part","first_fit","last_exclusion"]:
            assert len(j)==num
        if tag=="support":
            assert st==151 and h<=5*10**6
            sets[group]=set(j)
        if tag.startswith("omit_"):
            assert st==151 and not off and l>5*10**6
            assert set(j)==set(range(num))-{int(tag.split("_")[1])}
            sets.setdefault(group+"_must",set()).add(int(tag.split("_")[1]))
        if tag=="partition":
            assert st==151 and not off and h<=sharp+10
            parts[pos]=set(j)
    for k in groups:assert sets[k]==sets[k+"_must"]
    assert len(sets["LHD"])==29 and len(sets["PH_LHD"])==22 and (sets["LHD"]&sets["PH_LHD"])=={33}
    U=set(range(50))
    assert len(parts[1])==28 and parts[2]==U-parts[1]
    pool=read("artery_partition")
    tree={v["path"]:v for v in pool}
    assert len(tree)==len(pool)
    def walk(path,s0,s1):
        assert not (s0&s1) and len(s0)<=28 and len(s1)<=22
        if len(s0)==28:s1=U-s0
        if len(s1)==22:s0=U-s1
        v=tree.pop(path)
        if v["group"]:
            g=int(v["group"])
            assert g in [1,2]
            prove(g,151,False,U-(s1 if g==1 else s0),v["dual"],sharp)
            return 1
        j=int(v["split"])
        assert j in U-s0-s1
        return walk(path+"0",s0|{j},s1)+walk(path+"1",s0,s1|{j})
    n=walk("r",set(),set())
    assert not tree and len(pool)==2*n-1
    return tested,len(pool),n,sharp,sharp+10


if __name__=="__main__":
    row=check()
    print(row)
    Path("results/artery_check.csv").write_text("ordinary,partition_nodes,leaves,low_pN,high_pN\n"+",".join(map(str,row))+"\n")

