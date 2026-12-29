"""[OBSERVED HUMAN SINGLE-CELL/TISSUE] Open recount3 GTEx gene and junction coverage via Snaptron."""
from pathlib import Path
import pandas as pd
import subprocess
ROOT=Path(__file__).resolve().parent
cache=ROOT/'.cache'
URL='https://snaptron.cs.jhu.edu/'
GENES='MAPT FYN TYK2 C1QA C1QB C1QC C3 AIF1 GFAP RBFOX3 P2RY12 MARK1 MARK2 MARK3 MARK4 ANO6 ATP8A1 ATP8A2 XKR8 CASP3 PVALB SST TREM2 MERTK GRIN2B ANO3 ITPR1'.split()
AUC='bc_auc.all_reads_all_bases'
INTRONS={
 (45974382,45974384):{'J23':(45971946,45974384)},
 (45978373,45978376):{'J14':(45962471,45978374),'J24':(45971946,45978374),'J34':(45974472,45978374)},
 (45996663,45996666):{'J9_10':(45996665,46010309),'J9_11':(45996665,46014242)}}
def get(q,file,**kw):
    f=cache/('rail_'+str(file))
    if not f.exists():
        tmp=f.with_suffix('.part')
        subprocess.run(['curl','-fsSL','--retry','4',URL+q,'-o',str(tmp)],check=True)
        tmp.rename(f)
    return pd.read_csv(f,sep='\t',quoting=3,**kw)
def attach(m,rows,g):
    assert len(rows)==1
    r=rows.iloc[0]
    v={int(k):int(c) for k,c in (pair.split(':') for pair in r.samples.split(',') if pair)}
    assert len(v)==r.samples_count and sum(v.values())==r.coverage_sum
    assert set(v).issubset(m.index)
    m[g]=m.index.map(v).fillna(0).astype('int64')
def build():
    cache.mkdir(exist_ok=True)
    m=get('data/gtexv2/samples.tsv','samples',usecols=['rail_id','SUBJID','SMRIN','SMTS','SMTSD',AUC]).set_index('rail_id')
    assert m.index.is_unique and len(m)==19214
    for (a,b),targets in INTRONS.items():
        d=get(f'gtexv2/snaptron?regions=chr17:{a}-{b}',a)
        for g,(l,h) in targets.items():
            attach(m,d[(d.start==l)&(d.end==h)&(d.strand=='+')],g)
    for g in GENES:
        d=get('gtexv2/genes?regions='+g,g)
        attach(m,d[d.iloc[:,11].str.split(':').str[1]==g],g)
    m=m[m.SMTS=='Brain'].copy()
    assert m.SUBJID.notna().all() and (m[AUC]>0).all()
    m['donor']=m.SUBJID.map({d:f'T{i:03}' for i,d in enumerate(sorted(set(m.SUBJID)),1)})
    m['region']=m.SMTSD.str.removeprefix('Brain - ')
    m['runs']=1
    m['RIN_area']=m.SMRIN*m[AUC]
    x=m.drop(columns=['SUBJID','SMTS','SMTSD','SMRIN']).rename(columns={AUC:'area'})
    d=x.groupby(['donor','region'],as_index=False).sum(numeric_only=True)
    d['rin']=d.pop('RIN_area')/d.area
    d['evidence']='[OBSERVED HUMAN SINGLE-CELL/TISSUE]'
    d.to_csv(ROOT/'data/gtex_donors.csv.gz',index=False,float_format='%.10g',compression={'method':'gzip','mtime':0})
    print(d.shape,d.donor.nunique(),d.runs.sum())
if __name__=='__main__':build()
