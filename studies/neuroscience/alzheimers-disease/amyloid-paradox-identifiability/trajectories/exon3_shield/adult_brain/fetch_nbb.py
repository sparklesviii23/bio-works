"""Rebuild independent frontal cortex expression checks from GEO and article Table S1."""
from pathlib import Path
import pandas as pd,numpy as np,subprocess,csv,gzip,openpyxl
ROOT=Path(__file__).resolve().parent
cache=ROOT/'.cache';data=ROOT/'data'
E='[OBSERVED HUMAN BRAIN]'
def get(url,name):
    f=cache/name
    if not f.exists():
        subprocess.run(['curl','-fsSL','--retry','3',url,'-o',str(f)],check=True)
    return f
def build():
    cache.mkdir(exist_ok=True);data.mkdir(exist_ok=True)
    url='https://ftp.ncbi.nlm.nih.gov/geo/series/GSE261nnn/GSE261817/'
    x='GSE261817_countmatrix.txt.gz';z='GSE261817_series_matrix.txt.gz'
    d=pd.read_csv(get(url+'suppl/'+x,x),sep='\t',index_col=0)
    meta={}
    with gzip.open(get(url+'matrix/'+z,z),'rt') as f:
        for k,*v in filter(bool,csv.reader(f,delimiter='\t')):
            if k=='!Sample_description':meta['sample']=v
            if k=='!Sample_geo_accession':meta['gsm']=v
            if k=='!Sample_characteristics_ch1':
                field=v[0].split(':')[0].lower()
                if field in ('condition','sex','batch'):meta[field]=[a.split(': ')[1] for a in v]
    m=pd.DataFrame(meta).set_index('sample')
    assert set(d.columns)==set(m.index) and len(m)==35 and not m.index.duplicated().any()
    ref=pd.read_csv(data/'gtex_genes.csv').drop_duplicates('geneSymbol')
    ids={i.gencodeId.split('.')[0]:i.geneSymbol for _,i in ref.iterrows()}
    g=d.loc[list(ids)].T.rename(columns=ids)
    g['library']=d.sum()
    pos=d.loc[(d>0).all(axis=1)]
    gm=np.exp(np.log(pos).mean(axis=1))
    g['median_ratio']=pos.div(gm,axis=0).median()
    m.join(g,validate='1:1').assign(evidence=E).to_csv(data/'nbb.csv',float_format='%.10g')
    file=get('https://pmc-oa-opendata.s3.amazonaws.com/PMC11046840.1/40478_2024_1760_MOESM1_ESM.xlsx','m1.xlsx')
    book=openpyxl.load_workbook(file,read_only=True,data_only=True)
    r=book['DEA Resilience vs AD'].values;head=next(r)
    top=pd.DataFrame([a for a in r if a[0] in ids],columns=head)
    assert set(top.symbol)==set(ids.values())
    top.assign(evidence='[INFERRED BOUND]').to_csv(data/'nbb_published.csv',index=False,float_format='%.10g')
if __name__=='__main__':build()
