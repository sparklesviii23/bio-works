"""[SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]
Secondary design family after discovering the hour-8 transient.
"""
from design import *

EARLY=(5,32,(8,16))
PRIMARY=(14,6)
SEEDS=(586123,991342)
N=6000


def safety():
    # The 135 grid points times two lipid mechanisms and two probe states.
    q=np.indices((3,5,3,3,2,2)).reshape(6,-1)
    f,r,g,h,tw,sl=q
    for start in (4,5,6,8,12):
        for dt in (1.,.5,.25,.125):
            rows=list(micro(f+1,start=start,twin=tw.astype(bool),slow=sl.astype(bool),reserve=.78+.10*r,
                            gain=.80+.20*g,complement=.72+.28*h,dt=dt))
            at=rows[start+4]
            yield dict(start=start,dt=dt,min_PS=np.min(at['PS']),max_E=np.max(at['E']),
                       peak_X=max(np.max(i['X']) for i in rows),
                       E40=np.min(rows[44]['E'][f==0]),E48=np.min(rows[52]['E'][f==0]),
                       H48=np.max(rows[52]['H'][f==0]),PS48=np.max(rows[52]['PS'][f==0]))


def discovery():
    for offsets in ((8,16),(16,24),(24,32)):
        table0=evaluate((5,32,offsets),717317,800,DONORS,SIZES)
        for d,m in product(DONORS,SIZES):
            cells=[a for a in table0 if a['donors']==d and a['per_donor']==m*2]
            yield dict(start=5,wash=32,post1=32+offsets[0],post2=32+offsets[1],donors=d,per_donor=2*m,
                       total=d*m*2,**worst(cells))


def extra(seed):
    d,m=PRIMARY
    return evaluate(EARLY,seed,N,[d],[m])


def main():
    report('transient',safety())
    rows=list(discovery())
    best=min((r for r in rows if r['lower']>=.95),key=lambda r:(r['total'],r['donors'],-r['lower']))
    assert (best['donors'],best['per_donor']//2)==PRIMARY and best['post1']==40
    print('Secondary winner',best,flush=True)
    report('early_grid',rows)
    for i,seed in enumerate(SEEDS):
        holdout=extra(seed)
        print('Secondary check',i+1,worst(holdout),flush=True)
        report(('early_confirmation','early_replication')[i],holdout)


if __name__=='__main__':
    main()
