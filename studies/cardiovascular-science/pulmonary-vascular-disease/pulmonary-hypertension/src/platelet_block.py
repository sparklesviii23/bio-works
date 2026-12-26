"""Conditional rank calculation for the only common block in GSE229083."""
import hashlib
from common import *
from geo import geo,meta
from itertools import combinations
from math import comb

def data():
    assert hashlib.sha256(Path("paper/plans/platelet.tex").read_bytes()).hexdigest()=="c61a47a7eeefe42499b4a638afb8ab243aec34ae2e510b29029b6493a43af30e"
    c=pd.read_csv(geo(229083,"count_matrix.txt.gz"),index_col=0,sep=" ").T
    m=meta(geo(229083))
    t=m.title.str.split(' ').str[1]
    assert list(t+'-'+t)==list(c.index)
    number=t.str.extract(r"TR(\d+)",expand=False).astype(float).to_numpy()
    y=m['classification group'].eq('PreCapillary').to_numpy()
    keep=np.isfinite(number)
    library=np.c_[np.log2(c.sum(axis=1)),(c>0).mean(axis=1)]
    x=np.log2(1+1e6*c.div(c.sum(axis=1),axis=0)).values
    assert sum(keep)==99 and y[~keep].all()
    return number[keep],y[keep],library[keep],x[keep]

def kernel(x,i,j):
    tr=np.ones(len(x),bool)
    tr[[i,j]]=False
    a=x[tr]
    sd=a.std(axis=0,ddof=1)
    sd[sd<1e-10]=1
    z=(a-a.mean(axis=0))/sd
    d=(x[i]-x[j])/sd
    n,p=z.shape
    if n<=p:
        w=np.linalg.solve(z@z.T/p+.1*np.eye(n),z@d/p)
    else:
        w=z@np.linalg.solve(z.T@z+.1*p*np.eye(p),d)
    v=np.zeros(len(x))
    v[tr]=w-w.mean()
    assert abs(v.sum())<1e-10 and v[i]==v[j]==0
    return v

def roles(x,y,permutation):
    n=len(x)
    cases=int(sum(y))
    C=cases*(n-cases)
    pairs=np.array([(i,j) for i in range(n) for j in range(i+1,n) if permutation or y[i]!=y[j]])
    W=np.stack([kernel(x,i,j) for i,j in pairs])
    def rank(Y):
        delta=Y@W.T
        signs=Y[:,pairs[:,0]]-Y[:,pairs[:,1]]
        return (np.sign(delta)*signs).sum(axis=1)
    z=y[None].astype(float)
    obs=rank(z)[0]
    assert -C<=obs<=C
    ans=dict(n=n,first=cases,other=n-cases,pairs=C,auc=.5+.5*obs/C)
    if permutation:
        assert n==22 and n-cases==6
        K=comb(n,n-cases)
        Z=np.ones((K,n))
        Z[np.arange(K)[:,None],np.array(list(combinations(range(n),n-cases)))]=0
        allv=np.concatenate([rank(block) for block in np.array_split(Z,32)])
        assert np.any(np.all(Z==z,axis=1)) and sum(allv==obs)>0
        ans.update(allocations=K,at_least=int(sum(allv>=obs)),p=np.mean(allv>=obs),null_mean=.5+.5*np.mean(allv)/C)
        assert abs(float(ans["null_mean"])-.5)<1e-12
        return ans,allv
    return ans,None

def conditional_auc(a,y):
    # Larger numbers are associated with the second label across the full sample.
    x=a[y][:,None]-a[~y]
    return np.mean(x<0)+.5*np.mean(x==0)

def main():
    a,y,l,x=data()
    h=a//100
    both=set(h[y])&set(h[~y])
    assert len(both)==1
    b=h==next(iter(both))
    w=np.outer(y,~y)
    count=w.sum()
    same=(w&(h[:,None]==h)).sum()
    assert w.sum()==2450 and same==96
    d=np.sign(h[~y][None,:]-h[y,None])
    assert (d>=0).all()
    save([dict(n=len(y),pre=sum(y),post=sum(~y),number_AUC=conditional_auc(a,y),hundred_AUC=conditional_auc(h,y),pairs=count,
               cross_block=count-same,within=same,cross_fraction=1-same/count,within_number=conditional_auc(a[b],y[b]))],"platelet_overlap")
    rows=[]
    for label,idx,g in [('mixed block',b,y),('precapillary only',y,a>=2000),('postcapillary only',~y,a>=3000)]:
        vals=[]
        for name,f in [('number',a[:,None]),('library',l),('transcripts',x)]:
            if idx is not b and name=='number':continue
            u,t=roles(f[idx],g[idx],idx is b)
            rows.append(dict(contrast=label,features=name,**u))
            if t is not None:vals.append(t)
        if label=='mixed block':
            # Secondary family correction for the three prespecified models.
            mx=np.max(vals,axis=0)
            for rec in rows:
                rec['max_adjusted']=np.mean(.5+.5*mx/rec["pairs"]>=rec["auc"]-1e-12)
            null=[]
            for key,arr in zip(['number','library','transcripts','maximum'],vals+[mx]):
                a1,c1=np.unique(arr,return_counts=True)
                for v,c in zip(a1,c1):null.append(dict(features=key,auc=.5+.5*v/same,frequency=c))
            save(null,'platelet_rank_null')
    save(rows,"platelet_block")

if __name__=="__main__":
    main()
