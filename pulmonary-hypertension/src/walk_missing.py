"""Partial identification of 36-month risk by repeat shuttle performance."""
from fractions import Fraction as Q
from itertools import product
from common import np,pd,save
from fetch_outcomes import file


def cohort(part,low,threshold,inclusive=False):
    a=pd.read_csv(file("aspire_"+part+".csv"))
    assert (a.time<=a.EvTime).all() and (a.y>=0).all()
    g=a.groupby("id")
    assert g.EvTime.nunique().max()==g.event.nunique().max()==1
    df=g.first()[["EvTime","event"]]
    e=a.groupby(["id","time"]).y.mean().reset_index()
    x=e.loc[e.time==0].set_index("id").y
    z=e.loc[e.time.between(low,12)].groupby("id").last()
    df["baseline"]=x
    df["repeat"]=z.y
    b=df[df.baseline.notna()]
    w=b[b.EvTime>12]
    end=(w.EvTime<36) if inclusive else (w.EvTime<=36)
    death=(w.EvTime<=36)&(w.event==1)
    y=np.where(death,1,np.where(end,-1,0))
    dx=w.repeat-w.baseline
    cls=np.where(dx.isna(),-1,np.where(dx>0 if threshold==0 else dx>=threshold,1,0))
    out=[int(((cls==i)&(y==j)).sum()) for i,j in product((1,0,-1),(1,0,-1))]
    assert sum(out)==len(w)
    return dict(part=part,start=low,threshold=threshold,censor_at36_observed=inclusive,
         participants=len(df),baseline=len(b),early_death=sum((b.EvTime<=12)&(b.event==1)),
         early_censor=sum((b.EvTime<=12)&(b.event==0)),eligible=len(w)),out


def edge(known,other,miss,k1,k0):
    """Fixed outcome totals among censored retests. Maximize risk(known)-risk(other)."""
    a,b,c=known
    d,e,f=other
    u,v,w=miss
    r=a+b+c+u
    s=d+e+f+v+w
    return max((Q(a+k1+u+j,r+j)-Q(d+k0,s-j),j) for j in range(w+1))


def odds(d,h,c,g,adverse):
    if not c:return Q(0)
    if g is None:return Q(c if adverse else 0)
    assert d+h
    return Q(c*d*g,d*g+h) if adverse else Q(c*d,d+h*g)


def sensitivity(one,zero,miss,g):
    def maximum(x,y):
        return edge(x,y,miss,odds(*x,g,True),odds(*y,g,False))
    plus,j=maximum(one,zero)
    minus,k=maximum(zero,one)
    return -minus,plus,k,j


def tipping(one,zero,miss):
    # This is an expected risk difference. Conditional death counts can be fractional.
    f=lambda g:sensitivity(one,zero,miss,g)[1]
    if f(Q(1))>=0:return "at one",1.,1.
    hi=2
    while f(Q(hi))<0:
        hi*=2
        if hi>=2**14:return "no finite bracket",None,None
    lo=10**7
    hi=hi*lo
    while hi-lo>1:
        m=(lo+hi)//2
        if f(Q(m,10**7))>=0:hi=m
        else:lo=m
    assert f(Q(lo,10**7))<0<=f(Q(hi,10**7))
    return "finite",lo/1e7,hi/1e7


def finite(one,zero,miss):
    # Enumerate each finite multiplier at which a class allows a new death count.
    def options(x):
        d,h,c=x
        if not c:return [(Q(1),0)]
        if d==0 or h==0:return [(Q(1),c*int(h==0))]
        return sorted((max(z,1/z),i) for i in range(1,c) for z in [Q(i*h,d*(c-i))])
    first,second=options(one),options(zero)
    for g in sorted({p for p,i in first+second}):
        k=max([i for p,i in first if p<=g],default=None)
        h=min([i for p,i in second if p<=g],default=None)
        if k is None or h is None:continue
        hi,j=edge(one,zero,miss,k,h)
        if hi>=0:return str(g),k,h,j,float(hi)
    return "none",None,None,None,None


def run():
    out=[];ext=[];tips=[]
    for part,low,th,include in product(("train","test"),(1,6,9,12),(0,30,50),(False,True)):
        row,c=cohort(part,low,th,include)
        one,zero,miss=c[:3],c[3:6],c[6:]
        assert all(sum(x[:2]) for x in (one,zero))
        a,b,d,e=one[0],one[1],zero[0],zero[1]
        crude=Q(a,a+b)-Q(d,d+e)
        out.append(dict(**row,**dict(zip("d1 a1 c1 d0 a0 c0 dU aU cU".split(),c)),observed_gap=float(crude)))
        for pool in ["retested","eligible"]:
            m=miss if pool=="eligible" else [0]*3
            for g in [1,2,3,5,None]:
                lo,hi,k,j=sensitivity(one,zero,m,g)
                ext.append(dict(**{key:row[key] for key in list(row)[:4]},population=pool,
                         odds_limit="free" if g is None else str(g),
                         lower=float(lo),upper=float(hi),min_j=k,max_j=j))
            status,low_g,high_g=tipping(one,zero,m)
            exact,k1,k0,j,hi=finite(one,zero,m)
            tips.append(dict(**{key:row[key] for key in list(row)[:4]},population=pool,
                    expected=status,lo_gamma=low_g,hi_gamma=high_g,
                    integer_gamma=exact,k1=k1,k0=k0,assigned_to_improved_deaths=j,gap=hi))
    save(out,"walk_missing")
    save(ext,"walk_bounds")
    save(tips,"walk_tipping")
    check()


def check():
    # Exhaustive verification when at most two records of each type have missing entries.
    total=tables=0
    for a,h,d,b,c,f,u,v,w in product(range(2),range(2),range(2),range(2),range(3),range(3),range(3),range(3),range(3)):
        one=[a,h,c];zero=[d,b,f];miss=[u,v,w]
        if a+h==0 or d+b==0:continue
        z=[]
        for i,j,k,r in product(range(c+1),range(f+1),range(u+1),range(v+1)):
            for states in product(range(4),repeat=w):
                dp=a+i+k+states.count(0)
                hp=h+c-i+r+states.count(1)
                dn=d+j+u-k+states.count(2)
                hn=b+f-j+v-r+states.count(3)
                z.append(Q(dp,dp+hp)-Q(dn,dn+hn))
        assert (min(z),max(z))==sensitivity(one,zero,miss,None)[:2]
        total+=len(z);tables+=1
    save([dict(small_tables=tables,completions=total)],"walk_extreme_check")


if __name__=="__main__":
    run()
