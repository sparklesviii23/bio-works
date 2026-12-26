"""Partial identification of crossings at the current PVR threshold.

No patient values are reconstructed. The endpoint witnesses are synthetic
margins and artificial pairings that satisfy selected published constraints.
"""
from common import np,pd,save
from geo import grab
import xml.etree.ElementTree as ET
from fractions import Fraction as F
import re
from scipy import stats

def reported():
    z=ET.parse(grab('https://pmc-oa-opendata.s3.amazonaws.com/PMC10271598.1/PMC10271598.1.xml'))
    def label(t):return ' '.join(''.join(t.itertext()).split())
    out=[]
    for j,t in enumerate(z.findall('.//table-wrap')[1:5],2):
        tags=[[label(v) for v in x.findall('td')] for x in t.iter('tr')]
        row=next(row for row in tags if row and row[0].startswith('PVR'))
        out.append((j,row[0],*[list(map(float,re.findall(r'\d+\.\d+',v))) for v in row[1:3]],row[3]))
    assert [r[2] for r in out]==[[1.90,1.17,2.28],[1.82,1.42,2.41],[1.99,1.63,2.41],[1.90,1.17,2.28]]
    assert [r[3] for r in out]==[[1.99,1.63,2.41],[3.88,3.49,4.72],[3.88,3.49,4.72],[1.82,1.42,2.41]]
    assert out[0][4]=='0.14' and out[-1][4]=='0.31'
    return out


def bounds():
    # x persistent below 2 at baseline, y converters below 2 at baseline,
    # z persistent below 2 at repeat. All values include equality at 2.
    rows=[]
    for x in range(52,78):
        for y in range(25,38):
            for z in range(52,78):
                for endpoint,j in [('low',max(0,x-z)),('high',min(x,103-z))]:
                    rows.append((x,y,z,endpoint,x+y,y+j,F(y+j,x+y)))
    out=[]
    for t,op in [('low',min),('high',max)]:
        opt=op(rows,key=lambda a:a[-1])
        x,y,z,_,base,n,q=opt
        out.append(dict(endpoint=t,patterns=len(rows)//2,x=x,y=y,z=z,baseline=base,converted=n,fraction=str(q),rate=float(q),count_min=min(j[-2] for j in rows),count_max=max(j[-2] for j in rows),base_min=min(j[-3] for j in rows),base_max=max(j[-3] for j in rows)))
    save(out,'transition_reclassification')


def generate(rng,n,points):
    q=np.zeros(n)
    for k,v in points.items():q[k-1]=v
    a=sorted(points)
    for i,j in zip([0]+a,a+[n+1]):
        left=points.get(i,.25)
        right=points.get(j,2.99)
        if j>i+1:
            power=np.exp(rng.uniform(-1.3,1.3))
            val=(np.arange(1,j-i)+rng.uniform(-.48,.48,j-i-1))/(j-i)
            q[i:j-1]=left+(right-left)*val**power
    assert (np.diff(q)>0).all()
    return q


def series(rng,high,before):
    l=.01771 if before else .01432
    u=.01057 if before else .01286
    lower=1.17 if before else 1.42
    med=1.90 if before else 1.82
    top=2.28 if before else 2.41
    p={26:lower-l,27:lower+l,52:med}
    if high:p.update({53:2+rng.uniform(.001,.12),77:top-u,78:top+u})
    else:
        z=rng.uniform(1.934,1.9998)
        p.update({77:z,78:2*top-z})
    return generate(rng,103,p)


def progressed(rng,high):
    p={13:1.6251,14:1.6447}
    if high:
        z=rng.uniform(1.9951,1.9998)
        p.update({25:1.9887,26:1.9913,37:z,38:(4*2.41-z)/3})
    else:
        z=rng.uniform(1.915,1.978)
        p.update({25:z,26:3.98-z,37:2.38,38:2.42})
    return generate(rng,50,p)


def follow(rng):
    return generate(rng,50,{1:3.11,13:3.48,14:3.52,25:3.87,26:3.89,37:4.69,38:4.73,50:6.6})


def try_example(high):
    # For the upper endpoint pair as many low baseline values as possible with
    # high final ones. For the lower, keep the same sides of the threshold.
    rng=np.random.default_rng(128834+int(high))
    s=np.sqrt(103*50*154/12)
    zsd=np.sqrt(103*104*207/24)
    tested=0;paired=0
    for _ in range(80000):
        x=series(rng,high,True)
        y=progressed(rng,high)
        U=np.searchsorted(y,x).sum()
        tested+=1
        if not 1.44<abs(U-2575)/s<1.53:continue
        pu=stats.mannwhitneyu(x,y,method='asymptotic',use_continuity=True).pvalue
        if not .135<=pu<.145:continue
        for _ in range(200):
            z=series(rng,high,False)
            if high:
                zz=np.r_[rng.permutation(np.r_[z[52:],z[51]]),rng.permutation(z[:51])]
            else:
                zz=np.r_[rng.permutation(z[:77]),rng.permutation(z[77:])]
            e=zz-x
            W=(np.argsort(np.argsort(abs(e)))+1)[e>0].sum()
            paired+=1
            if not 1.0<abs(W-2678)/zsd<1.04:continue
            if min(abs(e))<1e-10 or min(np.diff(np.sort(abs(e))))<1e-10:continue
            pv=stats.wilcoxon(x,zz,correction=True,method='asymptotic').pvalue
            if not .305<=pv<.315:continue
            b=rng.permutation(follow(rng))
            assert all(len(np.unique(u))==len(u) for u in (x,y,z,b,np.r_[x,y],np.r_[z,b]))
            assert np.allclose([np.quantile(v,[.25,.5,.75]) for v in (x,y,z,b)],[[1.17,1.90,2.28],[1.63,1.99,2.41],[1.42,1.82,2.41],[3.49,3.88,4.72]],atol=1.e-12,rtol=0.)
            before=np.r_[x,y];after=np.r_[zz,b]
            assert ((before<3)&(after>=3)).sum()==50
            n=(before<=2).sum()
            k=((before<=2)&(after>2)).sum()
            assert (k,n)==((88,89) if high else (25,102))
            if not np.all(np.diff(np.sort(abs(y-b)))>1e-7):continue
            other=stats.wilcoxon(y,b,correction=True,method='asymptotic').pvalue
            repeat=stats.mannwhitneyu(z,b,method='asymptotic',use_continuity=True).pvalue
            assert max(other,repeat)<.001
            v=dict(endpoint='high' if high else 'low',tested=tested,pairings=paired,converted=k,baseline=n,rate=k/n,baseline_U=U,p_baseline=pu,paired_persistent_W= W,p_persistent=pv,p_cross=other,p_repeat=repeat)
            return v,pd.DataFrame(dict(synthetic_case=np.arange(1,154),synthetic_before=before,synthetic_after=after,original_threshold_group=['below']*103+['crossed']*50,endpoint=v['endpoint']))
    raise ValueError((high,tested,paired))


def main():
    reported()
    bounds()
    rows=[]
    examples=[]
    for f in [False,True]:
        v,t=try_example(f)
        rows.append(v);examples.append(t)
    save(rows,'transition_witness_tests')
    save(pd.concat(examples,ignore_index=True),'transition_synthetic')


if __name__=='__main__':main()
