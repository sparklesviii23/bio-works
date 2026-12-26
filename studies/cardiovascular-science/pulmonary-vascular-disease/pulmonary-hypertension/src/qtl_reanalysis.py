"""Reconcile releases 7 and 8 of the eQTL Catalogue in identical marker universes."""
from qtl_v8 import raw
from common import np,pd,PR,save,R,stats
from qtlcheck import primaryrows
from genetics import harmonize,gwas,logbf,joint
from pahgen import collect,fieller
import json
a=PR/'p3/data'
groups={
    (271,'BMPR2'):[(849,851)],
    (271,'ACVRL1'):[(168,173)],
    (271,'ACVR2A'):[(833,835)],
    (131,'ACVR2A'):[(743,745)],
    (271,'BIRC3'):[(125,127)],
    (271,'COL1A1'):[(437,442)],
    (131,'LOXL2'):[(1150,1153)],
}
def fetch(n,gene):
    old=pd.read_table(a/'pan'/f'q{n}_{gene}.tsv.gz')
    tss=json.loads((a/f'gene{gene}.json').read_text())['data'][0]['tss']
    d=pd.concat([raw(n,l,r) for l,r in groups[n,gene]],ignore_index=True)
    mask=(d.gene_id==old.gene.iloc[0])&d.position.between(tss-500000,tss+500000)
    s=d[mask].rename(columns={'position':'pos','pvalue':'p'})
    assert len(s)>100 and s.chromosome.astype(str).eq(str(old.chrom.iloc[0])).all(),(n,gene,len(s))
    assert s.pos.min()<tss-480000 and s.pos.max()>tss+480000,(n,gene,s.pos.min(),s.pos.max(),tss)
    assert s.an.median()==(1202 if n==271 else 944)
    use=['variant','pos','alt','ref','beta','p','se']
    def norm(x):
        y=x[(x.ref.str.len()==1)&(x.alt.str.len()==1)&x.beta.notna()&(x.se>0)&(x.p>0)]
        return y[use].sort_values(['p','variant']).drop_duplicates('variant')
    older,newer=norm(old),norm(s)
    z=older.merge(newer,on=['variant','pos','ref','alt'],suffixes=('_7','_8'),validate='1:1')
    report=dict(gene=gene,dataset=n,r7_all=len(old),r8_all=len(s),r7_snv=len(older),r8_snv=len(newer),shared=len(z),r7_n=510 if n==271 else 387,r8_n=s.an.median()/2,
        slope_r=stats.pearsonr(z.beta_7,z.beta_8).statistic,rank_r=stats.spearmanr(z.p_7,z.p_8).statistic,
        median_se7=z.se_7.median(),median_se8=z.se_8.median(),top7=older.variant.iloc[0],top8=newer.variant.iloc[0])
    return older,newer,report

def matches(x,gene,trait,records):
    if trait!='PAH':
        return harmonize(x.rename(columns={'pos':'position'}),gwas('EUR',trait)).merge(x[['variant','p']],on='variant',validate='1:1')
    t=records[gene]
    z=x.merge(t,on='pos')
    same=(z.ref==z.oa)&(z.alt==z.ea)
    flip=(z.ref==z.ea)&(z.alt==z.oa)
    z['by']=np.where(flip,-z.logor,z.logor)
    z['sy']=z.slog
    z=z[(same|flip)&(z.sy>0)&np.isfinite(z.by)].drop_duplicates('variant',keep=False)
    return z
def posterior(z,trait,pr):
    la=logbf(z.beta.values,z.se.values,.15)
    lb=logbf(z.by.values,z.sy.values,.2 if trait=='PAH' else .15)
    h=joint(la,lb,pr)
    top=(la+lb).argmax()
    hit=z.iloc[top].variant
    mass=1/np.exp(la+lb-max(la+lb)).sum()
    k=np.arange(len(z))!=top
    h_no=joint(la[k],lb[k],pr)[4]
    return dict(n=len(z),p12=pr,**dict(zip(['H0','H1','H2','H3','H4'],h)),top=hit,mass=mass,H4_no_top=h_no)
def run(only=False):
    rec=collect();qc=[];rows=[];sensitivity=[]
    for z in primaryrows().itertuples():
        n=271 if z.tissue=='Lung' else 131
        gene=z.gene
        if only and gene not in ['ACVRL1','BMPR2']:continue
        old,new,report=fetch(n,gene)
        qc.append(report)
        for trait in (['PAH','Ht','Hb'] if gene=='ACVRL1' else ['PAH']):
            x,y=[matches(t,gene,trait,rec) for t in (old,new)]
            common=set(x.variant)&set(y.variant)
            assert len(common)>100
            for version,u in [(7,x),(8,y)]:
                selected=u[u.variant==z.variant.removesuffix('_b38')]
                assert len(selected)==1
                k=selected.iloc[0]
                bounds=fieller(k.beta,k.by,k.se,k.sy)
                sensitivity.append(dict(gene=gene,tissue=z.tissue,variant=k.variant,rs=k.get('rsid','rs2277381'),release=version,outcome=trait,beta=k.beta,se=k.se,p=k.p,F=(k.beta/k.se)**2,ratio=k.by/k.beta,low=bounds[0],high=bounds[1]))
                for mode,v in [('all',u),('common',u[u.variant.isin(common)]),('common nonpal',u[u.variant.isin(common)&~(u.ref+u.alt).isin(['CG','GC','AT','TA'])])]:
                    for pr in [1.e-6,1.e-5,1.e-4]:
                        h=posterior(v,trait,pr)
                        rows.append(dict(gene=gene,tissue=z.tissue,release=version,outcome=trait,universe=mode,**h))
            print(n,gene,trait,len(x),len(y),len(common),flush=True)
    if only:return pd.DataFrame(rows)
    out=pd.DataFrame(rows)
    ref=pd.read_csv(R/'pah_overlap.csv')
    for t in out.query("release==7 and outcome=='PAH' and universe=='all'").itertuples():
        comp=ref.query("gene==@t.gene and tissue==@t.tissue and p12==@t.p12 and variants=='all'").iloc[0]
        assert np.isclose(t.H4,comp.H4) and t.n==comp.paired
    save(qc,'qtl_release_qc');save(rows,'qtl_release_overlap');save(sensitivity,'qtl_release_instruments')
if __name__=='__main__':run()
