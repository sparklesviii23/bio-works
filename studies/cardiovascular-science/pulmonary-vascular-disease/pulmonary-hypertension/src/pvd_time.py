"""Sharp feasibility limits for rounded day margins with no patient time links."""
from itertools import product
from common import save
from pvd_overlap import read_source, build, Record, IM, TYPES, TOTAL, GAPS


def problem(counts,prev,mode,joint,t):
    m,mask,target=build("reconciled",counts,prev)
    # A bin keeps its first integer day. Each rank condition tests < q or <= q.
    days=sorted({0,t+1,*[i+j for row in GAPS+[[7,25]] for i in row for j in (0,1)]})
    tab={}
    for k in TYPES:
        for index in ("FG","R") if joint else IM:
            block="".join(x for x in index if x in k)
            if not block:continue
            entries=[]
            for d in days:
                v=m.new(f"{k}:{block}:{d}")
                tab[k,block,d]=v
                entries.append(v)
            m.eq(entries,0,[mask[k]])
    for im,n,summary in zip(IM,TOTAL,GAPS):
        for j,q in enumerate(summary,1):
            # Type 7 uses rank r=1+(n-1)j/4. Ranks start at 1.
            left=1+(n-1)*j//4
            right=1+((n-1)*j+3)//4
            if mode=="endpoint" and ((im=="F" and j==2 and t==5) or (im=="G" and j==3 and 19<=t<25)):
                # Feasible interpolated rank pairs that attain the outer limit.
                a,c=(5,7) if im=="F" else (5,25)
                assert a+c==2*q and right==left+1 and (n-1)*j%4==2
                for rank,day in [(left,a),(right,c)]:
                    m.add([v for (_,b,d),v in tab.items() if im in b and d<=day],lo=rank)
                    m.add([v for (_,b,d),v in tab.items() if im in b and d<day],hi=rank-1)
                continue
            if mode=="nearest_rank":
                left=right=(n*j+3)//4
            elif mode in ("tied_type7","endpoint"):
                left,right=right,left
            else:
                assert mode=="outer_type7"
                if im=="G" and j==3:
                    # G_(530) >= G_(354) = 5 implies G_(531) <= 25.
                    m.add([v for (_,b,d),v in tab.items() if im in b and d<=25],lo=531)
            m.add([v for (_,b,d),v in tab.items() if im in b and d<=q],lo=left)
            m.add([v for (_,b,d),v in tab.items() if im in b and d<q],hi=right-1)
    sets=[]
    for block in (("FG","R") if joint else IM):
        sets.append([v for (k,b,d),v in tab.items() if k=="FGR" and b==block and d<=t])
    def common(subs):
        v=m.new("coincidence")
        for idx in subs:m.add([v],idx,hi=0)
        m.add(sum(subs,[]),[v],hi=479*(len(subs)-1))
        return [v]
    allok=common(sets)
    one=common([allok,target["Group 1 triple"]])
    m.finish()
    return m,{"triple":allok,"Group 1 triple":one}


def run():
    counts,prev=read_source()
    rec=Record()
    for joint,t,mode in product((False,True),(0,1,5,7,14,15,16,19,24,25,30,90),
                                ("outer_type7","tied_type7","nearest_rank")):
        m,targets=problem(counts,prev,mode,joint,t)
        for k,plus in targets.items():
            r=rec.test(m,f"{mode};{int(joint)};{t}",k,plus)
            r.update(shared_echo=joint,estimator=mode,days=t)
    for joint,t in product((False,True),(5,19,24)):
        m,targets=problem(counts,prev,"endpoint",joint,t)
        r=rec.test(m,f"endpoint;{int(joint)};{t}","triple",targets["triple"])
        r.update(shared_echo=joint,estimator="endpoint",days=t)
    for r in rec.stats:
        if r["estimator"]!="outer_type7":continue
        matches=[a for a in rec.stats if a["quantity"]==r["quantity"] and a["shared_echo"]==r["shared_echo"] and
                 r["days"]==a["days"] and a["estimator"] in ("endpoint","tied_type7")]
        assert r["min"]==min(a["min"] for a in matches) and r["max"]==max(a["max"] for a in matches),r
    save(rec.stats,"pvd_time")
    save(rec.cert,"pvd_time_proof")


if __name__=="__main__":
    run()
