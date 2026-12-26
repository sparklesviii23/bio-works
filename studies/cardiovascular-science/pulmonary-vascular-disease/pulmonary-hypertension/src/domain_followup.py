"""Audit of published margins in the Hannover letter. Aggregate results only."""
import re,hashlib
from itertools import product, permutations
from math import comb,prod
from functools import lru_cache
from pypdf import PdfReader
from common import np,pd,save
from sources import sources
from geo import grab
from scipy.stats import fisher_exact
def get():
    file=grab(sources['kamp'][1])
    assert hashlib.sha256(file.read_bytes()).hexdigest()=='ebaf15e825d55ac3cd597254de5f76912c6a72fc0657af905e0826d6b04bc325'
    pages=PdfReader(file).pages
    s=' '.join((' '.join(p.extract_text() for p in pages[5:7])).split()).replace('\uf0b1','±')
    m=re.findall(r'(\d+) / (\d+) / (\d+)',s)
    # Published counts at months 0,3,6,12. Two small groups leave before month 12.
    assert len(m)==52,len(m)
    code=np.array(m,int).reshape(2,26,3)
    main=code[:,:20].reshape(2,5,4,3)
    for fine in code:
        assert np.all(fine[20:].sum(axis=1)==1)
    assert np.all(main[:,1:].sum(axis=3)==np.array([2,4,4,4])[None,:,None])
    v=s[s.index("6MWD (m)"):s.index('Mortality risk')]
    num=re.findall(r'(\d+)\s*[±+]\s*(\d+)',v)
    assert len(num)==51,len(num)
    return main,code[:,20:].reshape(2,2,3,3),[np.array(num[0:25],float),np.array(num[25:],float)]

def audit(main,extra,num):
    times=[0,3,6,12];rows=[]
    for j,key in enumerate(['functional_class','risk_stratum']):
        for i,month in enumerate(times):
            core=main[j,1:,i].sum(axis=0);printed=main[j,0,i]
            allg=core+(extra[j,:,i].sum(axis=0) if i<3 else 0)
            rows.append(dict(outcome=key,month=month,main_n=core.sum(),all_n=allg.sum(),printed_n=printed.sum(),match_core=np.array_equal(core,printed),match_all=np.array_equal(allg,printed),reported=' '.join(map(str,printed)),sum_main=' '.join(map(str,core)),sum_all=' '.join(map(str,allg))))
    save(rows,'domain_totals')
    rows=[]
    for j,key in enumerate(['6MWD','NTproBNP']):
        g=num[j]; data=g[:20].reshape(5,4,2);z=g[20:];tail=[z[:2+j],z[2+j:]]
        assert [len(t) for t in tail]==[2+j,3]
        for i,month in enumerate(times):
            for mode in ['core','all with entries']:
                values=list(data[1:,i,0])
                counts=[2,4,4,4]
                if mode!='core':
                    for f in tail:
                        if i<len(f):values.append(f[i,0]);counts.append(1)
                pop=sum(counts)
                mu,sd=data[0,i]
                avg=np.average(values,weights=counts)
                rows.append(dict(outcome=key,month=month,assumption=mode,n=pop,printed_center=mu,printed_spread=sd,weighted_if_means=avg,abs_gap=abs(avg-mu),possible_with_half_unit_rounding=abs(avg-mu)<=1,nonnegative_sample_sd_possible=sd-.5<=np.sqrt(pop)*(mu+.5)))
    save(rows,'domain_centers')

def transitions(before,after):
    a=tuple(j for j,k in enumerate(before) for _ in range(k))
    b=tuple(j for j,k in enumerate(after) for _ in range(k))
    assert len(a)==len(b)<=4
    states=set()
    for z in set(permutations(b)):
        vals=tuple(sum(f(i,j) for i,j in zip(a,z)) for f in (lambda i,j:j<i,lambda i,j:j>i,lambda i,j:j==0 and i>0))
        states.add(vals)
    return states

@lru_cache(None)
def fisher(x,a,y,b):
    return float(fisher_exact([[x,a-x],[y,b-y]]).pvalue)
W=(2,4,4,4)
def opt(x):
    def score(bits):
        s=sum(z for z,g in zip(x,bits) if g)
        n=sum(z for z,g in zip(W,bits) if g)
        return fisher(s,n,sum(x)-s,sum(W)-n)
    return min(score([1,*bs]) for bs in product([0,1],repeat=3) if not all(bs))

@lru_cache(None)
def exhaustive(x):
    # Search all seven partitions of four named strata into two nonempty groups.
    n=sum(x);p=opt(x)
    mass=0;total=0
    for v in product(*(range(k+1) for k in W)):
        if sum(v)!=n:continue
        ways=prod(comb(k,r) for k,r in zip(W,v))
        if opt(v)<=p+1.e-12:mass+=ways
        total+=ways
    assert total==comb(sum(W),n)
    return p,mass/total

def analysis():
    g,exo,num=get();audit(g,exo,num)
    out=[];bounds=[]
    for j,key in enumerate(['functional_class','risk_stratum']):
        x=g[j,1:]
        # Lower is better for both ordinal outcomes. Endpoint is FC I/II or low risk.
        for i,month in enumerate([0,3,6,12]):
            pos=tuple(int(u) for u in x[:,i,:(2 if j==0 else 1)].sum(axis=1))
            p,q=exhaustive(pos)
            a=sum(pos[:2]);b=sum(pos[2:])
            out.append(dict(outcome=key,month=month,first_group=a,first_n=6,second_group=b,second_n=8,contrast=a/6-b/8,p=fisher(a,6,b,8),best_of_seven=p,global_conditional=q))
            if not i:continue
            u=[transitions(v[0],v[i]) for v in x]
            pairs=np.array(list(product(*u)))
            for k,metric in enumerate(['improved','worse','entered_best']):
                v=pairs[:,:,k]
                r=v[:,:2].sum(axis=1)
                s=v[:,2:].sum(axis=1)
                f=r/6-s/8
                p=[fisher(int(rr),6,int(ss),8) for rr,ss in zip(r,s)]
                bounds.append(dict(outcome=key,month=month,metric=metric,first_min=r.min(),first_max=r.max(),second_min=s.min(),second_max=s.max(),gap_min=f.min(),gap_max=f.max(),fisher_min=min(p),fisher_max=max(p)))
    save(out,'domain_groups');save(bounds,'domain_transitions')
    stress=[]
    for npos in range(3):
        for label,n1,n2,k1,k2 in [('entered low among baseline nonlow',4,6,4,npos),
            ('month 12 status, include both additional groups',6,10,6,2+npos)]:
            stress.append(dict(comparison=label,positive1=k1,n1=n1,positive2=k2,n2=n2,
                difference=k1/n1-k2/n2,fisher_p=fisher(k1,n1,k2,n2)))
    save(stress,'domain_sensitivity')
if __name__=='__main__':analysis()
