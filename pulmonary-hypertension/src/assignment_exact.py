"""Exact conditional two-sided probabilities for log abundances and five strata."""
from collections import Counter,defaultdict
from fractions import Fraction as Q
from itertools import product,combinations
from math import comb,lcm,prod,floor,ceil
from pathlib import Path
import os,subprocess
from common import np,pd,save

ENGINE=Path("tmp/assignment_count")
M=1<<53
FINE=1<<105


def compile_engine():
    ENGINE.parent.mkdir(exist_ok=True,parents=True)
    subprocess.run([os.environ.get("CXX","c++"),"-std=c++17","-O3","src/assignment_count.cpp",
                    "-o",str(ENGINE)],check=True)


def series(t):
    assert 0<=t<=Q(1,3)
    v=Q(0);w=t
    for j in range(40):
        v+=2*w/(2*j+1)
        w*=t*t
    return v,v+2*w/(81*(1-t*t))


TWO=series(Q(1,3))


def enclosing(q):
    n=q.numerator
    m=q.denominator
    assert n>=m
    e=n.bit_length()-m.bit_length()
    if n<m<<e:e-=1
    assert m<<e<=n<m<<(e+1)
    lo,hi=series(Q(n-(m<<e),n+(m<<e)))
    return floor((e*TWO[0]+lo)*FINE),ceil((e*TWO[1]+hi)*FINE)


def expand(values,scores,strata,targets):
    """Expand only sums within a rounding interval, as exact products with multiplicity."""
    out=defaultdict(Counter)
    if not targets:return out
    (main,k),*smaller=strata
    wanted=defaultdict(list)
    for choices in product(*(combinations(g,h) for g,h in smaller)):
        offset=sum(scores[i] for point in choices for i in point)
        base=prod(values[i] for point in choices for i in point)
        for t in targets:wanted[t-offset].append((t,base))
    for ix in combinations(main,k):
        s=sum(scores[i] for i in ix)
        if s not in wanted:continue
        u=prod(values[i] for i in ix)
        for t,p in wanted[s]:out[t][p*u]+=1
    return out


def exact(values,strata,observed):
    assert len(strata)==5 and len(values)==sum(len(g) for g,k in strata)
    assert sorted(i for g,k in strata for i in g)==list(range(len(values)))
    assert all(len(set(g)&set(observed))==k for g,k in strata)
    total=prod(comb(len(g),k) for g,k in strata)
    prec=[enclosing(x) for x in values]
    score=[(a*M)//FINE for a,b in prec]
    assert len(observed)<=35 and max(score)<=130000000000000000
    assert all(s*FINE<=a*M and b*M<=(s+1)*FINE for s,(a,b) in zip(score,prec))
    # Sum of selected scores; reflection about the conditional mean.
    h=[Q() for i in values]
    for g,k in strata:
        for i in g:h[i]=Q(k,len(g))
    ref=[int(j in observed) for j in range(len(values))]
    mirror=[2*q-a for q,a in zip(h,ref)]
    power=lcm(*(x.denominator for x in mirror))
    standard=prod(values[i] for i in observed)
    reflected=prod(q**int(power*r) for q,r in zip(values,mirror))
    if standard**power==reflected:
        return dict(total=total,extreme=total,p=1.,power=power,sign=0,ambiguous=0,
                    observed_tail=None,opposite_tail=None,ties=None,opposite_ties=None)
    positive=standard**power>reflected
    lines=[f"{len(g)} {k} "+" ".join(str(score[i]) for i in g) for g,k in strata]
    for weights in [ref,mirror]:
        left=sum(min(x*a,x*b) for x,(a,b) in zip(weights,prec))
        right=sum(max(x*a,x*b) for x,(a,b) in zip(weights,prec))
        a=floor(Q(left*M,FINE))-len(observed)
        b=ceil(Q(right*M,FINE))
        lines.append(f"{a} {b}")
    data=subprocess.check_output([str(ENGINE)],input="\n".join(lines)+"\n",text=True)
    hist={};near=[Counter(),Counter()]
    for row in data.splitlines():
        label,g,a,b,c=row.split()
        if label=="count":hist[int(g)]=int(a),int(b),int(c)
        else:
            assert label=="pair"
            near[int(g)][int(a),int(b)]+=int(c)
    left=expand(values,score,[strata[j] for j in (1,4,0)],{a for z in near for a,b in z})
    right=expand(values,score,[strata[j] for j in (2,3)],{b for z in near for a,b in z})
    tails=[];ties=[]
    for j,z in enumerate(near):
        a,b,c=hist[j]
        assert a+b+c==total and b==sum(z.values())
        upper=positive if j==0 else not positive
        selected=c if upper else a
        tie=0
        for (u,v),cnt in z.items():
            assert cnt==sum(left[u].values())*sum(right[v].values())
            for (p,i),(q,k) in product(left[u].items(),right[v].items()):
                r=p*q if j==0 else (p*q)**power
                bound=standard if j==0 else reflected
                if r==bound:tie+=i*k
                if (r>=bound if upper else r<=bound):selected+=i*k
        tails.append(selected)
        ties.append(tie)
    assert 1<=ties[0]<=tails[0] and 1<=sum(tails)<=total
    return dict(total=total,extreme=sum(tails),p=sum(tails)/total,power=power,sign=1 if positive else -1,
        ambiguous=hist[0][1]+hist[1][1],observed_tail=tails[0],opposite_tail=tails[1],
        ties=ties[0],opposite_ties=ties[1])


def small():
    rng=np.random.default_rng(4111)
    out=[]
    for seed in range(14):
        groups=[];obs=[];rat=[]
        for n in (2,3,4,3,2):
            k=int(rng.integers(1,n));ix=list(range(len(rat),len(rat)+n))
            groups.append((ix,k))
            obs.extend(ix[:k])
            mode=seed%4
            if mode==0:rat.extend([Q(2)]*n)
            elif mode==1:rat.extend(Q(2)**int(r) for r in rng.integers(0,7,n))
            elif mode==2:rat.extend(Q(10**18+int(r),10**18) for r in rng.integers(0,10,n))
            else:rat.extend(Q(int(r)+19,19) for r in rng.integers(1,500,n))
        y=exact(rat,groups,obs)
        exp=lcm(*(len(g) for g,k in groups))
        base=prod(prod(rat[i] for i in g)**(exp*k//len(g)) for g,k in groups)
        val=lambda r:max(r,1/r)
        cutoff=val(prod(rat[i] for i in obs)**exp/base)
        hit=sum(val(prod(rat[i] for t in l for i in t)**exp/base)>=cutoff
            for l in product(*(combinations(g,k) for g,k in groups)))
        assert hit==y["extreme"]
        out.append(dict(example=seed,brute=hit,**y))
    save(out,"mirna_assignment_test")


def calc(name,m,num,denom):
    v=m[m.groupby(["male","batch"]).case.transform("nunique")==2]
    g=[(a.tolist(),int(v.case.iloc[a].sum())) for a in v.groupby(["male","batch"]).indices.values()]
    assert [(len(a),k) for a,k in g]==[(3,1),(18,11),(21,12),(10,7),(12,4)]
    values=[]
    for a,b in zip(num.loc[v.index],denom.loc[v.index]):
        assert int(a)==a>=0 and int(b)==b>0
        values.append(1+Q(10**6*int(a),int(b)))
    ans=exact(values,g,list(np.flatnonzero(v.case)))
    assert ans["total"]==1666887846624000
    return dict(measure=name,**ans)


def initial():
    from valve import sample,source
    from mirna_reads import acquire
    m=sample(325416,"cell type")
    c=pd.read_csv(source(325416),sep=";",index_col=0)
    q=acquire().set_index("alias")
    k=c["hsa-miR-550a-3p"]
    return [("prefix / reads",m,q.A22_start,q.n),("supplied / reads",m,k,q.read_count),
            ("supplied / matrix",m,k,c.sum(axis=1))]


def run():
    compile_engine()
    small()
    rows=[]
    for args in initial():
        v=calc(*args)
        rows.append(v)
        print(v,flush=True)
    save(rows,"mirna_assignment")


if __name__=="__main__":
    run()
