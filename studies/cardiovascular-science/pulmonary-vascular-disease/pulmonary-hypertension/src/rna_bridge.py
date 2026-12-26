"""Audit published peak scores and overlap with a second observational assay. No raw sequences."""
from common import np,pd,save
from geo import geo,meta
from pseudouridine import read

def cover(intervals,points,margin=0):
    left=intervals.start.to_numpy()-margin
    right=intervals.end.to_numpy()+margin
    pos=points.pos.to_numpy()
    # Number of left endpoints <= pos less number of right endpoints < pos.
    return np.searchsorted(np.sort(left),pos,side='right')>np.searchsorted(np.sort(right),pos,side='left')

def main():
    for s in [334990,335339]:
        a=meta(geo(s));assert len(a)==(2 if s==334990 else 20)
        assert any('GRCh38' in str(a[name].iloc[0]) for name in a.columns)
    p=pd.read_table(geo(334990,"HPAEC_PUS7_peaks_gene.txt.gz"),dtype={'chr':str})
    assert p.name.is_unique and (p.end>=p.start).all()
    assert p['-log10(qvalue)'].ge(0.).all()
    m,_=read()
    p['chr']='chr'+p.chr.astype(str).str.removeprefix('chr')
    m=m.copy();m['chr']=m.chr.astype(str)
    scores=p['-log10(qvalue)']
    sig=scores> -np.log10(.05)
    t=p.symbol.eq('TGFBI').fillna(False);u=m.SYMBOL.eq('TGFBI').fillna(False)
    stats=[]
    for group,g in [('all',np.ones(len(p),bool)),('TGFBI',t)]:
        a=p.loc[g]
        stats.append(dict(group=group,rows=len(a),named=a.symbol.notna().sum(),distinct_genes=a.symbol.nunique(),above_threshold=int((sig&g).sum()),distinct_above=p.loc[sig&g].symbol.nunique(),max_score=scores[g].max(),min_q=10.**(-scores[g].max()),intron=(a.annoType=='Intron').sum(),promoter=a.annoType.str.contains('Promoter').sum(),unknown_strand=a.strand.eq('*').sum(),width_match=(a.end+1-a.start==a.width).sum()))
    save(stats,'rna_peak_qc')
    rows=[]
    for name,q in [('all_rows',p),('reported_q_under_05',p.loc[sig])]:
        for margin in [0,1,25,100,500,1000]:
            hits=pd.Series(False,index=m.index);same=hits.copy()
            for chrom,sites in m.groupby('chr'):
                spans=q[q.chr==chrom]
                hits.loc[sites.index]=cover(spans,sites,margin)
            same.loc[m[u].index]=cover(q[q.symbol.eq('TGFBI')&q.chr.eq('chr5')],m[u],margin)
            rows.append(dict(input=name,slack_bases=margin,intervals=len(q),sites=len(m),any_cover=hits.sum(),TGFBI_sites=int(u.sum()),TGFBI_covered_by_any=int(hits[u].sum()),TGFBI_same_gene_cover=int(same.sum())))
    save(rows,'rna_peak_overlap')
    assert all(r['TGFBI_same_gene_cover']==0 for r in rows if r['input']=='reported_q_under_05')
if __name__=='__main__':main()
