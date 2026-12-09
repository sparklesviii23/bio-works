import sys
for n in map(int, sys.argv[1:]):
    rows=[l.split() for l in open(f"data/exhaust/turner_{n}.txt")]
    d=lambda r:int(r[1].split('=')[1]); me=lambda r:int(r[4].split('=')[1]); ms=lambda r:int(r[5].split('=')[1])
    feas=[r for r in rows if me(r)<0]
    bad=[r for r in feas if d(r)==0]
    bad2=[r for r in bad if ms(r)>=2]
    good2=[r for r in feas if d(r) and ms(r)>=2]
    print(n,"structures",len(rows),"designable",sum(1 for r in rows if d(r)),"feasible",len(feas),"feasible-undesignable",len(bad),"with stems>=2:",len(bad2),"| designable stems>=2:",len(good2))
    for r in bad2[:40]: print("   UNDES",*r)
    for r in sorted(good2,key=d)[:6]: print("   rarest",*r)
