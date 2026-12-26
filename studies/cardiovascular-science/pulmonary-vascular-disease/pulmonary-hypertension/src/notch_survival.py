"""Exact maximum log-rank statistic under annual risk sets, any tie schedule and censor order."""
from functools import lru_cache
from fractions import Fraction as Q
from math import lcm,sqrt,log,ceil
from itertools import product, permutations
from statistics import NormalDist
from scipy.stats import chi2
from common import np,pd,save
from notch import check
from geo import grab
from xml.etree import ElementTree as ET

J=lcm(*range(1,342))**2
risk=(341,296,253,199)
low=(34,34,32,30)
deaths=(36,29,37)
tr=(2,3,5)
loss=(7,11,12)

def source():
    check()
    xml=ET.parse(grab('https://pmc-oa-opendata.s3.amazonaws.com/PMC12823441.1/PMC12823441.1.xml'))
    s=' '.join(''.join(xml.getroot().itertext()).split())
    for test in ['36, 29 and 37 deaths','Seven, 11 and 12 patients','33, 219, 496, 539, 672, 775, 943, 971, 982 and 1,028',
                 '3.32, 95% CI, 1.8–6.0','3.67, 95% CI, 2.1–6.5','date of lung or heart–lung transplantation']:
        assert test in s,test
    assert all(risk[i]-risk[i+1]==deaths[i]+loss[i]+tr[i] for i in range(3))

def block(a,b,k,l):
    n=a+b
    assert n>k>0 and n<=341 and (J%(n*n*(n-1)))==0
    return (J//n)*(a*k-n*l),J//(n*n*(n-1))*k*a*b*(n-k)

def setup(a,b,A,B,d,l,need,cap,high=False):
    # low exits a-A; l low events; c high censors. Other censors occur at the end.
    c=b-B-d+l
    assert 0<=l<=a-A and c>=0 and d>=need>=0
    steps=[]
    for j in range(d):
        nest=[]
        for count in range(need+1):
            # Reserve one high event for each required high block still to come.
            remaining=max(0,need-count) if high else 0
            r=min(j,d-l-remaining)
            x=a-j+r;y=b-c-r
            opts=[]
            for k in range(1,min(cap,d-j)+1):
                if d-j-k<max(0,need-count-1):continue
                t=min(d-l-max(0,remaining-1),j+k)-r
                u,v=block(x,y,k,k-t)
                opts.append((u,v,j+k,k,t))
            nest.append(opts)
        steps.append(nest)
    return (steps,d,need,l)

def march(cfg,num,den):
    steps,d,need,l=cfg
    paths=[[None]*(need+1) for i in range(d+1)]
    paths[0][0]=(0,0,0,())
    for j,nest in enumerate(steps):
        for c,h in enumerate(paths[j]):
            if h is None:continue
            cost=[(den*u-num*v,u,v,i,k) for u,v,i,k,t in nest[c]]
            base,U,V,path=h
            level=min(need,c+1)
            for benefit,u,v,i,k in cost:
                z=paths[i][level]
                if z is None or base+benefit>z[0]:
                    paths[i][level]=(base+benefit,U+u,V+v,path+(k,))
    o,u,v,path=paths[d][need]
    assert o==den*u-num*v and len(path)>=need
    return u,v,path

def maximum(config):
    # exact upper hull on 0<=t<=1. A point is the line U - t V.
    def optimize(t):
        opt=[march(q,t.numerator,t.denominator)for q in config]
        return sum(x[0]for x in opt),sum(x[1]for x in opt),tuple(x[2]for x in opt)
    left,right=optimize(Q(0)),optimize(Q(1))
    seen=[left,right]
    edges=[(left,right)]
    while edges:
        p,q=edges.pop()
        if p[:2]==q[:2]:continue
        assert p[1]>q[1]
        r=Q(p[0]-q[0],p[1]-q[1])
        assert 0<=r<=1
        z=optimize(r)
        gap=(z[0]-p[0])*r.denominator-(z[1]-p[1])*r.numerator
        assert gap>=0
        if gap>0:
            seen.append(z)
            edges.extend([(p,z),(z,q)])
    best=max(seen,key=lambda k:Q(k[0]**2,k[1]))
    u,v,seqs=best
    assert 0<=u<=2*v
    return Q(u**2,v*J),u,v,seqs,len(set(p[:2]for p in seen))

def parse_steps(path,d,l,required=0):
    left=d-l
    for step,k in enumerate(path,1):
        h=min(k,left-max(0,required-step))
        yield k-h,h
        left-=h
    assert left==0

def test_counts(L=low,combined=False,cap=100,fixed=True,high=False):
    label="composite" if combined else "death"
    event=tuple(x+int(combined)*y for x,y in zip(deaths,tr))
    trans=tr if combined else (0,0,0)
    H=[n-k for n,k in zip(risk,L)]
    out=[];sequences=[]
    for alloc in product(*(range(L[i]-L[i+1]+1)for i in range(3))):
        if fixed and sum(alloc)!=4:continue
        configs=[setup(L[i],H[i],L[i+1],H[i+1],event[i],alloc[i],trans[i],cap,high) for i in range(3)]
        f,u,v,paths,num=maximum(configs)
        assert f>0
        assignment='-'.join(map(str,alloc))
        label2='published' if L==low else 'first year shift'
        desc=dict(endpoint=label,risk=label2,cap=cap,low=sum(alloc),distribution=assignment,require_high=high)
        effective=True
        for year,path in enumerate(paths):
            groups=list(parse_steps(path,event[year],alloc[year],trans[year] if high else 0))
            assert sum(l for l,h in groups)==alloc[year] and all(min(l,h)>=0 for l,h in groups)
            n=sum(h>0 for l,h in groups)
            if n<trans[year]:effective=False
            sequences.append(dict(**desc,year=year+1,blocks=len(groups),high_blocks=n,low_events=alloc[year],
               high_events=event[year]-alloc[year],early_high_censors=H[year]-H[year+1]-event[year]+alloc[year],
               late_low_censors=L[year]-L[year+1]-alloc[year],sizes=' '.join(map(str,path)),
               low_by_block=' '.join(str(l) for l,h in groups)))
        if high:assert effective
        out.append(dict(**desc,vertices=num,all_transplants_can_be_high=effective,
            U=u/J,V=v/J,z2=float(f),p_min=chi2.sf(float(f),1),exact_n=f.numerator,exact_d=f.denominator))
    return out,sequences

def benchmark():
    # Exhaustive schedules for small tests, including any censor positions and any tie partitions.
    def visit(a,b,h,l,c,g):
        # events high, low and remaining censor counts high, low.
        if h+l==0:
            yield 0,0,0
            return
        if c:yield from visit(a,b-1,h,l,c-1,g)
        if g:yield from visit(a-1,b,h,l,c,g-1)
        for i,j in product(range(l+1),range(h+1)):
            if not i+j:continue
            u,v=block(a,b,i+j,i)
            for X,Y,k in visit(a-i,b-j,h-j,l-i,c,g):
                yield u+X,v+Y,k+1
    rows=[]
    for a,b,h,l,c,g in product((4,5),(11,14),(3,4,5),(0,1),(0,1),(0,1)):
        if a/(a+b-h-c)<=.01:continue
        values=list(visit(a,b,h,l,c,g))
        for t in (0,1,2):
            ok=[(u,v) for u,v,k in values if k>=t]
            check=True
            cfg=setup(a,b,a-g-l,b-h-c,h+l,l,t,99)
            for r in [Q(0),Q(1,3),Q(2,3),Q(1)]:
                x,y,_=march(cfg,r.numerator,r.denominator)
                score=lambda u,v:u*r.denominator-v*r.numerator
                assert score(x,y)==max(score(u,v)for u,v in ok)
            if all(0<u<=2*v for u,v in ok):
                f=maximum([cfg])[0]
                assert max(Q(u*u,v*J)for u,v in ok)==f
            else:check=False
            rows.append(dict(start_low=a,start_high=b,events_high=h,events_low=l,censor_high=c,censor_low=g,
                         minimum_blocks=t,schedules=len(ok),directions=4,ratio_checked=check))
    save(rows,"notch_small")

def run():
    source()
    rows=[];seq=[]
    for c in [False,True]:
        for L in [low,(34,33,32,30)]:
            for cap in [1,100]:
                r,w=test_counts(L,c,cap,fixed=cap==1 or L!=low)
                rows.extend(r);seq.extend(w)
                if c and cap>1:
                    r,w=test_counts(L,c,cap,fixed=True,high=True)
                    rows.extend(r);seq.extend(w)
    tab=pd.DataFrame(rows)
    save(rows,"notch_logrank")
    save(seq,"notch_steps")
    print(tab[tab.low==4][['endpoint','risk','cap','vertices','all_transplants_can_be_high','z2','p_min']].to_string(index=False),flush=True)
    benchmark()

if __name__=="__main__":run()
