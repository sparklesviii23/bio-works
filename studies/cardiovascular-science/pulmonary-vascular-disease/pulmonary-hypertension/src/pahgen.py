"""Compare PAH-specific genetic associations, expression instruments and primary summary records."""
from qtlcheck import primaryrows
from common import np,pd,stats,PR,save,R
from genetics import logbf,joint
from pahraw import get
from pathlib import Path
import json,io
from statsmodels.stats.multitest import multipletests

a=PR/'p3/data';controls={'6:33041734':('HLA-DPA1/DPB1','rs2856830','C'),'8:55258127':('SOX17','rs10103692','G')}

def collect():
    records={}
    for gene in primaryrows().gene.unique():
        t=pd.read_table(a/'pan'/f'GCST007228_{gene}.tsv.gz')
        t=t.rename(columns={'base_pair_location':'pos','chr:pos(hg19)':'b37','effect_allele':'ea','other_allele':'oa','p_value':'py','OR_95L':'lower','OR_95U':'upper'})
        t['slog']=np.log(t.upper.where(t.upper>0)/t.lower.where(t.lower>0))/3.92
        t['logor']=np.log(t.OR.where(t.OR>0))
        records[gene]=t
    return records

def fieller(x,y,sx,sy,rho=0):
    # Invert the normal pivot for b_y - theta*b_x. Only bounded intervals handled here.
    t=stats.norm.ppf(.975)
    aa=x*x-t*t*sx*sx
    bb=-2*(x*y-t*t*rho*sx*sy)
    cc=y*y-t*t*sy*sy
    if aa<=0:return np.nan,np.nan
    root=np.sqrt(bb*bb-4*aa*cc)
    lo,hi=(-bb-root)/(2*aa),(-bb+root)/(2*aa)
    for endpoint in [lo,hi]:
        assert np.isclose((y-endpoint*x)**2,t*t*(sy**2+endpoint**2*sx**2-2*rho*endpoint*sx*sy),rtol=1.e-7,atol=1.e-12)
    return lo,hi

def outcomes(records):
    rows=[];ratios=[];regions=[]
    v10=pd.read_csv(R/'qtl_releases.csv')
    prior=pd.read_csv(PR/'p3/results/coloc.csv')
    for r in primaryrows().itertuples():
        t=records[r.gene]
        chrom,pos,ref,alt,_=r.variant.split('_')
        row=t[(t.pos==int(pos))&t.ea.isin([ref,alt])&t.oa.isin([ref,alt])]
        assert len(row)==1
        z=row.iloc[0];sign=1 if z.ea==alt else -1
        assert np.isclose(z.logor*sign,r.by) and np.isclose(z.slog,r.sy)
        low,hi=sorted([u**sign for u in [z.lower,z.upper]])
        rows.append(dict(gene=r.gene,tissue=r.tissue,variant=r.variant,rs=z.rsid,allele=alt,freq=z.eaf if sign>0 else 1-z.eaf,odds_ratio=z.OR**sign,low=low,high=hi,reported_p=z.py,heterogeneity_p=z['q_p.value'],studies=z.n_studies,samples=z.n_samples,archived_F=r.F,archived_strict=r.strict,min_direct_log_or=max(abs(r.by)-stats.norm.ppf(.975)*r.sy,0)))
        e=v10[(v10.gene==r.gene)&(v10.tissue==r.tissue)]
        for x in e.itertuples():
            if pd.isna(x.effect) or not np.isfinite(x.p) or x.p<=0:continue
            se=abs(x.effect)/stats.norm.isf(x.p/2)
            if x.study.startswith('eQTL'):
                q=271 if r.tissue=='Lung' else 131
                ex=pd.read_table(a/'pan'/f'q{q}_{r.gene}.tsv.gz')
                se=float(ex.loc[ex.variant==r.variant.removesuffix('_b38'),'se'].iloc[0])
            if x.study=='GTEx_8':assert np.isclose(se,r.sx)
            for rho in [-.5,0,.5]:
                low,high=fieller(x.effect,r.by,se,r.sy,rho)
                ratios.append(dict(gene=r.gene,tissue=r.tissue,variant=r.variant,study=x.study,bx=x.effect,sx=se,F=(x.effect/se)**2,by=r.by,sy=r.sy,error_correlation=rho,ratio=r.by/x.effect,bounded=np.isfinite(low),fieller_low=low,fieller_high=high))
        center=json.loads((a/f'gene{r.gene}.json').read_text())['data'][0]['tss']
        q=271 if r.tissue=='Lung' else 131
        exp=pd.read_table(a/'pan'/f'q{q}_{r.gene}.tsv.gz')
        exp=exp[(exp.pos.sub(center).abs()<=500000)&(exp.se>0)&(exp.p>0)&exp.beta.notna()&(exp.ref.str.len()==1)&(exp.alt.str.len()==1)]
        exp=exp.sort_values(['p','variant']).drop_duplicates('variant')
        u=exp.merge(t,on='pos')
        same=(u.ref==u.oa)&(u.alt==u.ea)
        rev=(u.ref==u.ea)&(u.alt==u.oa)
        u.loc[rev,'logor']*=-1
        u=u[(same|rev)&(u.slog>0)&np.isfinite(u.logor)].drop_duplicates('variant',keep=False)
        assert len(u)>200
        for filt,v in [('all',u),('no palindromes',u[~(u.ref+u.alt).isin(['CG','GC','AT','TA'])]),('all four studies',u[u.n_studies==4])]:
            for p12 in [1.e-6,1.e-5,1.e-4]:
                A=logbf(v.beta.values,v.se.values,.15);B=logbf(v.logor.values,v.slog.values,.2)
                h=joint(A,B,p12)
                if filt=='all':
                    old=prior[(prior.gene==r.gene)&(prior.tissue==r.tissue)&(prior.p12==p12)&(prior.outcome=='PAH')]
                    if len(old):
                        assert len(old)==1 and old.overlap.iloc[0]==len(v),(r.gene,old.overlap,len(v))
                        assert np.isclose(h[4],old.H4.iloc[0],rtol=.00001)
                regions.append(dict(gene=r.gene,tissue=r.tissue,variants=filt,exposure_candidates=len(exp),paired=len(v),p12=p12,min_outcome_p=v.py.min(),best_outcome=v.loc[v.py.idxmin(),'rsid'],**dict(zip(['H0','H1','H2','H3','H4'],h))))
    d=pd.DataFrame(rows)
    d['holm_7']=multipletests(d.reported_p,method='holm')[1]
    save(d,'pah_instruments');save(ratios,'pah_fieller');save(regions,'pah_overlap')
    return d

def direct(records):
    # Match the original hg19 coordinates without relying on ordinals in the file.
    coords=set(controls)
    for t in records.values():coords.update(t.b37)
    keys={c.replace(':','\t').encode() for c in coords}
    with get().open('rb') as f:
        out=[f.readline()]
        for line in f:
            a,b,_=line.split(b'\t',2)
            if a+b'\t'+b in keys:out.append(line)
    x=pd.read_table(io.BytesIO(b''.join(out)),low_memory=False)
    x=x.rename(columns={'chr:pos(hg19)':'b37','effect_allele':'ea','other_allele':'oa','p_value':'py'})
    assert set(x.b37)==coords,(len(x),len(coords),len(coords-set(x.b37)))
    audit=[];anchors=[]
    for gene,t in records.items():
        xy=t.merge(x[['b37','ea','oa','py','OR','OR_95L','OR_95U','n_samples']],on='b37',suffixes=['','_source'])
        assert len(xy)==len(t)
        for k,r in xy.groupby('hm_code'):
            same=(r.ea==r.ea_source)&(r.oa==r.oa_source)
            flip=(r.ea==r.oa_source)&(r.oa==r.ea_source)
            audit.append(dict(gene=gene,code=k,n=len(r),same=same.sum(),swapped=flip.sum(),different=(~(same|flip)).sum(),max_abs_p_diff=abs(r.py-r.py_source).max(),max_abs_or_diff=abs(r.OR-r.OR_source).max(),sample_count_match=(r.n_samples==r.n_samples_source).sum()))
            assert np.allclose(r.py,r.py_source) and np.allclose(r.OR,r.OR_source)
        for z in primaryrows().query('gene==@gene').itertuples():
            a,b,ref,alt,_=z.variant.split('_')
            entry=xy[xy.pos==int(b)].iloc[0]
            assert entry.ea==entry.ea_source and entry.oa==entry.oa_source
            controls[entry.b37]=(gene,entry.rsid,alt)
        if gene=='ACVRL1':controls['12:52305700']=('ACVRL1 proxy','rs12578436','A')
    for b37,(gene,rs,ea) in controls.items():
        t=x[x.b37==b37].iloc[0]
        assert ea in [t.ea,t.oa],(b37,t.ea,t.oa,ea)
        sign=1 if ea==t.ea else -1
        l,h=sorted([a**sign for a in [t.OR_95L,t.OR_95U]])
        anchors.append(dict(gene=gene,rs=rs,coordinate=b37,effect=ea,odds_ratio=t.OR**sign,low=l,high=h,p=t.py,n=t.n_samples,studies=t.n_studies,source_heterogeneity_p=t['q_p.value']))
    save(audit,'pah_source_qc');save(anchors,'pah_catalogue')

def main():
    records=collect()
    outcomes(records)
    direct(records)
if __name__=='__main__':main()
