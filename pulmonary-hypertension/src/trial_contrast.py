"""Conditional test of differences in treatment effects across trials."""
from trial_review import data,mortality
from common import np,pd,save
from pathlib import Path
from fractions import Fraction as F
import hashlib,math
from scipy.optimize import brentq
from scipy.special import logsumexp

def trials():
    raw=Path("paper/plans/trial_contrast.tex").read_bytes()
    assert hashlib.sha256(raw).hexdigest()=="1dcc225b81b677b1e907dd51d53b4b8ad0808a6bc1b1e26287cae69973cee380"
    d,_=data(); m=mortality(d)
    current={z.study:(z.reference_first,z.reference_other) for z in m.itertuples() if z.S2_n==z.review_n}
    # Zeng 2012, PMID 22362846. PATENT-1: US label, events in the principal comparison.
    current.update({18:(11,9),20:(3,2)})
    rows=[]
    for j,g in d.groupby('study',sort=True):
        if j==13:continue # CTD subset of study 9
        for name in ['deaths','Y2','Y3','Y4','Y5']:
            a=g.copy()
            if name=='deaths':
                if j not in current:continue
                if j==20:a=a.iloc[:2]
                y0,y1=current[j]
                if j==1:
                    assert a.PVR.iloc[0]==-120
                    a.loc[a.arm==0,'PVR']=120
            else:
                if a[name].isna().any():continue
                y0=int(a[name].iloc[0]);y1=int(a[name].iloc[1:].sum())
            if a.PVR.isna().any():continue
            n0=int(a.n.iloc[0]);n1=int(a.n.iloc[1:].sum())
            v0=F(str(a.PVR.iloc[0]))
            v1=sum(F(str(x.PVR))*int(x.n) for x in a.iloc[1:].itertuples())/n1
            r=dict(column=name,study=int(j),n0=n0,n1=n1,y0=y0,y1=y1,x0=float(v0),x1=float(v1),dx=str(v1-v0))
            rows.append(r)
    return pd.DataFrame(rows)

def law(df):
    # All probabilities have one common normalizer after conditioning.
    x=[F(v)/100 for v in df.dx]
    factor=math.lcm(*[v.denominator for v in x])
    codes=[int(factor*v) for v in x]
    options=[]
    for row,dx in zip(df.itertuples(),codes):
        m=row.y0+row.y1
        options.append([(i-row.y1,dx*(i-row.y1),math.comb(row.n1,i)*math.comb(row.n0,m-i))
            for i in range(max(0,m-row.n0),1+min(m,row.n1))])
    options.sort(key=len)
    lo=[sum(t[0][0] for t in options[i:]) for i in range(len(options))]
    hi=[sum(t[-1][0] for t in options[i:]) for i in range(len(options))]
    hist={};alloc=0;mass=0;pos=0;neg=0
    # Compare every allocation to the observed allocation. A change of one
    # original unit in each contrast moves the centered statistic by at
    # most sum(|k-y|)/100. This bounds the tails over all rounding errors.
    pos0=0;neg0=0;pos1=0;neg1=0
    def emit(key,w,c):
        nonlocal alloc,mass,pos,neg,pos0,neg0,pos1,neg1
        hist[key]=hist.get(key,0)+w
        alloc+=1;mass+=w
        if key>=0:pos+=w
        if key<=0:neg+=w
        if key*100>=factor*c:pos0+=w
        if key*100<=-factor*c:neg0+=w
        if key*100>=-factor*c:pos1+=w
        if key*100<=factor*c:neg1+=w
    def rec(k,q,t,w,c):
        if not lo[k]<=-q<=hi[k]:return
        if k+1==len(options):
            a,b,h=options[k][-q-options[k][0][0]]
            assert q+a==0
            emit(t+b,w*h,c+abs(a))
        else:
            for a,b,h in options[k]:
                rec(k+1,q+a,t+b,w*h,c+abs(a))
    rec(0,0,0,1,0)
    # Independent convolution. Marginalize over the contrast dimension.
    marginal={0:1}
    for terms in options:
        tmp={}
        for i,s in marginal.items():
            for a,_,w in terms:
                tmp[i+a]=tmp.get(i+a,0)+w*s
        marginal=tmp
    assert marginal[0]==mass==sum(hist.values())
    assert neg+pos-mass==hist[0]
    def p(a,b):return F(min(mass,2*a,2*b),mass)
    P=p(neg,pos);a0=p(neg0,pos0);a1=p(neg1,pos1)
    assert a0<=P<=a1
    out=dict(allocations=alloc,scores=len(hist),total=str(mass),low_mass=str(neg),
             high_mass=str(pos),p=float(P),p_fraction=str(P),
             p_min_bound=float(a0),p_max_bound=float(a1))
    return hist,factor,out

def fit(df):
    hist,factor,out=law(df)
    u=np.array(sorted(hist))
    t=u.astype(float)/factor; lw=np.array([math.log(hist[int(j)]) for j in u])
    def moments(b):
        weights=lw+b*t
        pr=np.exp(weights-logsumexp(weights))
        return t@pr,pr[t>=0].sum(),pr[t<=0].sum()
    def root(j,p,sign):
        def g(b):return sign*(moments(b)[j]-p)
        z=1
        while g(-z)>0 or g(z)<0:
            z*=2
            assert z<2**32
        return brentq(g,-z,z,xtol=1e-12)
    out.update(studies=len(df),informative=int(((df.y0+df.y1)>0).sum()),
            participants=df.n0.sum()+df.n1.sum(),comparison_deaths=df.y0.sum(),
            active_deaths=df.y1.sum(),effect_per_100=np.nan,lower=np.nan,upper=np.nan)
    if len(u)>1:
        out['effect_per_100']=root(0,0,1) if min(u)<0<max(u) else np.sign(-u.mean())*np.inf
        out['lower']=root(1,.025,1) if min(u)<0 else -np.inf
        out['upper']=root(2,.025,-1) if max(u)>0 else np.inf
    return out

def main():
    allrows=trials()
    save(allrows,'trial_paired')
    d=allrows.query('column=="deaths"').copy()
    assert d.study.tolist()==[1,2,3,4,5,8,11,12,14,18,20]
    z=d.copy()
    z.loc[z.study==1,'dx']='-152'
    cfg={'reference':d,'sign in S3':z,'omit AIR and APATH':d[~d.study.isin([4,18])]}
    for j in d.study: cfg['omit '+str(j)]=d[d.study!=j]
    for name in ['Y2','Y3','Y4','Y5']:
        cfg[name]=allrows[allrows.column==name]
    rows=[]
    for tag,frame in cfg.items():
        out=fit(frame)
        rows.append(dict(comparison=tag,**out))
        if not tag.startswith('omit '):print(tag,*(out[t] for t in ['informative','participants','allocations','p','effect_per_100','lower','upper']))
    save(rows,'trial_conditional')
if __name__=="__main__":
    main()

