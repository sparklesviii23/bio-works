"""Two-recipient addition in a single process. No network or operational key store."""
from common import np,pd,sm,save
from clinical import datasets,dsgn
from fractions import Fraction as F
import hashlib, secrets, random, math
from pathlib import Path
from collections import Counter

bits=128
ring=1<<bits
plan='911c1fe4eb999098de43f4e935359ca8f4169604a8d728cc6aee9a02931bfdb5'
def verify_plan():
    assert hashlib.sha256(Path('paper/plans/federated.tex').read_bytes()).hexdigest()==plan

def sites():
    verify_plan()
    out=[]
    for j,d in enumerate(datasets()):
        v=d[['age','female','sPAP','CI']].dropna().copy()
        assert np.isfinite(v.values).all() and set(v.female)=={0.,1.}
        v["center"]=j
        out.append(v.reset_index(drop=True))
    assert [len(t) for t in out]==[69,112]
    return out

def split(vector,draw=secrets.randbits):
    a=tuple(draw(bits) for _ in vector)
    b=tuple((int(x)-q)%ring for x,q in zip(vector,a))
    return a,b

def side_total(shares):
    assert len(shares)>0 and len(set(map(len,shares)))==1
    return tuple(sum(v)%ring for v in zip(*shares))

def combine(a,b):
    if len(a)!=len(b):raise ValueError("Share dimensions differ")
    return tuple((x+y+ring//2)%ring-ring//2 for x,y in zip(a,b))

def emulate(values,draw=secrets.randbits):
    # This process has both views for a reproducibility check only.
    a,b=zip(*(split(v,draw) for v in values))
    return combine(side_total(a),side_total(b))

def gram_local(arr,scale):
    assert np.isfinite(arr).all() and np.abs(arr).max()<1.e6
    v=np.rint(arr*scale).astype(np.int64).astype(object)
    return (v.T@v)[np.triu_indices(arr.shape[1])].tolist()

def gram(matrices,scale):
    size=matrices[0].shape[1]
    values=[gram_local(t,scale)for t in matrices]
    assert len(matrices)*max(abs(h) for v in values for h in v)<ring//2
    total=emulate(values)
    assert total==tuple(map(sum,zip(*values)))
    out=np.zeros((size,size))
    out[np.triu_indices(size)]=np.array(total,dtype=float)/(scale**2)
    return out+np.triu(out,1).T

def two_round(data):
    x=[dsgn(v,['center','age','female','sPAP']) for v in data]
    y=[v.CI.to_numpy()for v in data]
    ref=sm.OLS(np.hstack(y),np.vstack(x)).fit(cov_type='HC3')
    out=[]
    for precision in [3,6,9,12]:
        scale=10**precision
        # The last column is the outcome. The calculation does not need its square.
        m=gram([np.column_stack((u,t))for u,t in zip(x,y)],scale)
        A=m[:-1,:-1]
        assert np.linalg.matrix_rank(A)==5
        G=np.linalg.inv(A)
        beta=np.linalg.solve(A,m[:-1,-1])
        def second(t,v):
            h=np.einsum("ij,ij->i",t@G,t)
            assert h.max()<1
            return t*((v-t@beta)/(1-h))[:,None],h.max()
        parts,hmax=zip(*(second(t,v) for t,v in zip(x,y)))
        cov=G@gram(parts,scale)@G
        out.append(dict(site_count=len(x),records=len(np.hstack(y)),decimals=precision,
                    first_entries=21,second_entries=15,payload_bytes=(21+15)*2*len(x)*bits//8,
                    max_leverage=max(hmax),coef_error=np.max(abs(beta-ref.params)),
                    hc3_error=np.max(abs(cov-ref.cov_params())),gram_condition=np.linalg.cond(A)))
    assert out[-1]["coef_error"]<1.e-9 and out[-1]["hc3_error"]<1.e-9
    save(out,"site_shares")

def partial_noise(h,draw=secrets.randbits):
    """Exact negative binomial shape 1/h and success probability 1/2 by lazy bits.

    The k-th cumulative probability is 2^(-1/h) times a rational number.
    Compare the h-th powers of both endpoints of a binary interval.
    """
    if type(h)!=int or h<1:raise ValueError("Positive integer required")
    k=0
    mass=F(1)
    cdf=F(1)
    length=16
    u=draw(length)
    while True:
        den=2*cdf.denominator**h
        num=cdf.numerator**h<<(length*h)
        if (u+1)**h*den<=num:return k
        if u**h*den>=num:
            mass*=F(k*h+1,2*(k+1)*h)
            cdf+=mass
            k+=1
        else:
            u=(u<<16)+draw(16)
            length+=16

def count_share(value,h,draw=secrets.randbits):
    noise=partial_noise(h,draw)-partial_noise(h,draw)
    return split([int(value)+noise],draw=draw)

def count_emulator(counts,h,draw=secrets.randbits):
    if h>len(counts):raise ValueError("Too few sites")
    a,b=zip(*(count_share(c,h,draw)for c in counts))
    return combine(side_total(a),side_total(b))[0]

def law(k,h,limit=210):
    # For the release tests k is a multiple of h. The unwrapped masses are rational.
    m=k//h
    assert k==m*h and m>=1
    seq=[F(1,2**m)]
    for j in range(limit):
        seq.append(seq[-1]*F(m+j,2*(j+1)))
    missing=1-sum(seq)**2
    assert 0<missing<F(1,10**43)
    cdf=F(0);closest=None
    for j in range(50):
        pmf=sum(a*b for a,b in zip(seq,seq[j:]))
        if j==0:at0=pmf
        if j==1:at1=pmf
        nxt=cdf+pmf*(1 if j==0 else 2)
        if nxt>=F(19,20):
            assert cdf+missing<F(19,20)
            closest=j
            break
        cdf=nxt
    assert closest is not None
    return dict(sites=k,minimum_honest=h,variance=4*m,p_zero=float(at0),radius95=closest,
                    cover95=float(nxt),prior_cover=float(cdf),mass_error=float(missing),
                    zero_one_ratio=float(at0/at1),epsilon=math.log(2))

def tests(data):
    # Only the analytical utility of a noisy count is saved.
    counts=[int((z.CI<2.).sum()) for z in data]
    n=sum(map(len,data))
    assert 1<sum(counts)<n-1
    # Fresh independent masks and noise, with no release of any sample or key.
    assert type(count_emulator(counts,2))==int
    assert emulate([[x] for x in counts])==(sum(counts),)
    rows=[]
    for k in [2,4,8]:
        for h in [1,2,4,8]:
            if k<h:continue
            u=law(k,h)
            rows.append(dict(**u,points_at_181=100*u["radius95"]/n))
    save(rows,"site_noise")
    # Repeatable calibration diagnostics only. A fixed seed is not private.
    rows=[]
    for h in [1,2,4,8]:
        repeats=32768
        rng=random.Random(813117+h)
        s=np.bincount([partial_noise(h,rng.getrandbits) for _ in range(repeats)])
        A=2**(-1/h)
        expected=[A]
        for j in range(30):expected.append(expected[-1]*(j+1/h)/(2*j+2))
        err=np.max(abs(np.cumsum(s/repeats)-np.cumsum(expected)[:len(s)]))
        assert err<.015
        rows.append(dict(h=h,repeats=repeats,variance=float((s@np.arange(len(s))**2)/repeats-(s@np.arange(len(s))/repeats)**2),
                        theory=2/h,max_cdf_error=err,mean=s@np.arange(len(s))/repeats))
    save(rows,"site_sampler")
    # Exhaustion of the two bit cases for each mask and a small signed ring.
    counts=[]
    for mod in [4,7,16,19]:
        for x in range(mod):
            view=Counter((x-v)%mod for v in range(mod))
            assert view==Counter(range(mod))
            assert all((u+(x-u)%mod)%mod==x for u in range(mod))
        counts.append(dict(modulus=mod,values=mod,masks_per_input=mod,checks=mod**2))
    save(counts,"site_check")

if __name__=="__main__":
    d=sites()
    two_round(d)
    tests(d)
