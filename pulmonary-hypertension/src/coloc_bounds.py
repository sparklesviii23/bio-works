"""Sharp posterior ranges over missing expression Bayes factors.
The restricted range requires testing of omitted variants with a common significance filter.
The unrestricted range permits any nonnegative expression Bayes factor at each omitted marker.
"""
from common import np,pd,stats,R,save,PR
from genetics import harmonize,gwas,logbf,joint
from pahgen import collect
from official import hits
from ldref import parse
from itertools import product
import json
a=PR/'p3/data'
def matched(gene,record):
    p=pd.read_table(a/'pan'/f'q271_{gene}.tsv.gz')
    tss=json.loads((a/f'gene{gene}.json').read_text())['data'][0]['tss']
    p=p[(p.pos.sub(tss).abs()<=500000)&(p.se>0)&(p.p>0)&p.beta.notna()&(p.ref.str.len()==1)&(p.alt.str.len()==1)]
    p=p.sort_values(['p','variant']).drop_duplicates('variant')
    q=p.merge(record,on='pos')
    ok=(q.ref==q.oa)&(q.alt==q.ea)
    flip=(q.ref==q.ea)&(q.alt==q.oa)
    q=q[(ok|flip)&(q.slog>0)&np.isfinite(q.logor)].drop_duplicates('variant',keep=False).copy()
    # Bayes factors depend only on absolute z. Use original signed orientation only for validated lead rows.
    q['by']=q.logor;q['sy']=q.slog
    good={'PAH':q}
    if gene=='ACVRL1':
        for trait in ['Ht','Hb']:
            good[trait]=harmonize(p.rename(columns={'pos':'position'}),gwas('EUR',trait))
    return good

def ranges(L,U,Y,pr):
    p=1.e-4
    D=1+p*Y.sum()
    def g(w):
        return pr*w/(D+(pr-p*p)*w)
    assert np.all(L>=0) and np.all(U>=L)
    den=1+p*L.sum();num=L@Y
    free=U>L
    order=np.argsort(Y,kind='stable')
    lo=num/den;hi=num/den
    for maximize in [False,True]:
        j=(order[::-1] if maximize else order)
        v=U[j]-L[j]
        e=(num+np.cumsum(v*Y[j]))/(den+p*np.cumsum(v))
        if maximize:hi=max(hi,e.max())
        else:lo=min(lo,e.min())
    anylo=min(num/den,np.min(Y[free])/p) if free.any() else lo
    anyhi=max(num/den,np.max(Y[free])/p) if free.any() else hi
    return np.array([g(lo),g(hi),g(anylo),g(anyhi)])

def verify():
    rng=np.random.default_rng(433826)
    for n in range(2,9):
        for i in range(9):
            A=rng.lognormal(1,3,n);B=rng.lognormal(1,3,n);Y=rng.lognormal(1,3,n)
            l=np.minimum(A,B);u=np.maximum(A,B);pr=10**rng.uniform(-7,-4)
            m=ranges(l,u,Y,pr)
            vals=[joint(np.log(v),np.log(Y),pr)[4] for v in product(*zip(l,u))]
            assert np.allclose(m[:2],[min(vals),max(vals)],rtol=1.e-8,atol=1.e-12)
            assert m[2]<=m[0]+1.e-10 and m[3]>=m[1]-1.e-10

def solve():
    records=collect()
    summaries=[];bounds=[]
    for gene in ['ACVRL1','BMPR2']:
        pairs=matched(gene,records[gene])
        for version in [8,10,11]:
            z=hits(gene,version)
            cut=z.pValue.max()
            z0=stats.norm.isf(cut/2)
            cap=np.exp((z0**2-1)/2)/z0
            assert np.isfinite(cap) and z0>1
            tag=z.set_index('variant')[['nes','pValue','snpId']].rename(columns={'pValue':'nominal'})
            proof=tag.index[tag.nominal.argmin()]
            for trait,q in pairs.items():
                t=q.join(tag,on='variant')
                assert len(t)==len(q)
                known=t.nominal.notna().values
                s=t.loc[known,'nes'].abs()/stats.norm.isf(t.loc[known,'nominal']/2)
                loga=logbf(t.loc[known,'nes'],s,.15).values
                X=np.zeros(len(t));X[known]=np.exp(loga)
                W=np.where(known,X,cap)
                logy=logbf(t.by.values,t.sy.values,.2 if trait=='PAH' else .15)
                Y=np.exp(logy)
                input0=logbf(t.beta.values,t.se.values,.15)
                base=joint(input0,logy,1.e-5)[4]
                if trait=='PAH':
                    old=pd.read_csv(R/'pah_overlap.csv')
                    row=old[(old.gene==gene)&(old.p12==1.e-5)&(old.variants=='all')].iloc[0]
                    assert row.paired==len(q) and np.isclose(base,row.H4)
                else:
                    old=pd.read_csv(R/'genetic_coloc.csv')
                    row=old[(old.source=='GTEx lung archive')&(old.region=='full')&(old.p12==1.e-5)&(old['pop']=='EUR')&(old.trait==trait)].iloc[0]
                    assert len(q)==row.n and np.isclose(base,row.H4)
                summaries.append(dict(gene=gene,release=version,outcome=trait,public_pairs=len(z),fixed_universe=len(t),reported_here=known.sum(),missing=(~known).sum(),weakest_reported_p=cut,strongest=z.loc[z.pValue.idxmin(),'snpId'],min_p=z.pValue.min(),cap=cap,comparison_H4=base))
                for pr in [1.e-6,1.e-5,1.e-4]:
                    low,high,anylo,anyhi=ranges(X,W,Y,pr)
                    restricted=joint(loga,logy[known],pr)[4]
                    unit=joint(np.log(np.where(known,X,1)),logy,pr)[4]
                    assert low-1.e-10<=unit<=high+1.e-10
                    bounds.append(dict(gene=gene,release=version,outcome=trait,prior=pr,reported_only=restricted,unit_missing=unit,low=low,high=high,unrestricted_low=anylo,unrestricted_high=anyhi))
    save(summaries,'coloc_coverage');save(bounds,'coloc_bounds')

def marker():
    p,x,g=parse(2,202640000,203780000)
    use=p.pos37.isin([203458132,203230742])
    assert p[use].ref.tolist()==['A','T'] and p[use].alt.tolist()==['G','G']
    d=x[use]
    ld=[]
    for j in ('EUR','AFR','EAS','AMR','SAS'):
        v=d[:,g.super_pop==j]
        a,b=v.mean(axis=1)/2
        r=np.corrcoef(v)[0,1]
        ld.append(dict(population=j,n=v.shape[1],freq_rs7576387_G=a,freq_rs1344629_G=b,r=r,r2=r**2))
    save(ld,'bmpr_ld')
    r=ld[0]['r']
    t=matched('BMPR2',collect()['BMPR2'])['PAH'].set_index('rsid').loc[['rs7576387','rs1344629']]
    assert (t.ea=='G').all() and (t.hm_code==10).all() and np.all(t.n_studies==4)
    out=[]
    for label,beta,se,v in [('PAH',t.by,t.sy,t.py),('eQTL Catalogue',t.beta,t.se,t.p)]:
        out.append((label,beta.values,se.values,v.values))
    for release in [8,10,11]:
        z=hits('BMPR2',release).set_index('variant').reindex(t.variant.to_list())
        out.append((f'GTEx_{release}',z.nes.values,np.abs(z.nes.values)/stats.norm.isf(z.pValue.values/2),z.pValue.values))
    rows=[]
    for label,betas,ses,v in out:
        for i,k in enumerate(t.index):
            z=betas/ses
            w=(z[i]-r*z[1-i])/np.sqrt(1-r*r)
            rows.append(dict(study=label,rs=k,allele='G',effect=betas[i],se=ses[i],nominal=v[i],z=z[i],conditional_z_approx=w,conditional_p_approx=2*stats.norm.sf(abs(w))))
    save(rows,'bmpr_pair')

if __name__=='__main__':verify();solve();marker()
