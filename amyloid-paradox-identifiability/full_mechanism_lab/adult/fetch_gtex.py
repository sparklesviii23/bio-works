"""Public GTEx Portal v2 medians. Retain the transcript definitions with each estimate."""
from pathlib import Path
import pandas as pd
import json,subprocess
from concurrent.futures import ThreadPoolExecutor

root=Path(__file__).resolve().parent
cache=root/'.cache';data=root/'data'
URL='https://gtexportal.org/api/v2/'
E='[OBSERVED HUMAN SINGLE-CELL/TISSUE]'
def get(path):
    key=cache/path.replace('/','_')
    if not key.exists():
        subprocess.run(['curl','-fsSL','--retry','3','--max-time','90',URL+path,'-o',str(key)],check=True)
    j=json.loads(key.read_bytes())
    assert j['paging_info']['numberOfPages']==1
    return pd.DataFrame(j['data'])
def gene(g,ds,ver):
    ref=get('reference/gene?geneId='+g+'&gencodeVersion='+ver)
    id=ref.loc[ref.geneSymbol==g,'gencodeId'].item()
    d=get('expression/medianGeneExpression?datasetId='+ds+'&gencodeId='+id+'&itemsPerPage=10000')
    return d[d.tissueSiteDetailId.str.startswith('Brain_')]
def build():
    for p in (cache,data):p.mkdir(exist_ok=True)
    genes=[];exons=[];junctions=[];trans=[]
    for ds,ver,v in [('gtex_v8','v26','15'),('gtex_v10','v39','17')]:
        query='?datasetId='+ds+'&gencodeId=ENSG00000186868.'+v+'&itemsPerPage=10000'
        exons.append(get('reference/exon'+query+'&gencodeVersion='+ver).assign(datasetId=ds))
        for kind,basket in [('Transcript',trans),('Junction',junctions)]:
            d=get('expression/median'+kind+'Expression'+query)
            basket.append(d[d.tissueSiteDetailId.str.startswith('Brain_')])
        with ThreadPoolExecutor(5) as pool:
            genes.extend(pool.map(lambda g:gene(g,ds,ver),'MAPT FYN TYK2 C1QA C1QB C1QC C3 MARK1 MARK2 MARK3 MARK4 ANO6 ATP8A1 ATP8A2 XKR8 CASP3 PVALB SST TREM2 MERTK GRIN2B ANO3 ITPR1'.split()))
    for name,lst in [('genes',genes),('exons',exons),('junctions',junctions),('transcripts',trans)]:
        d=pd.concat(lst,ignore_index=True)
        print(name,d.shape)
        d.assign(evidence=E).to_csv(data/('gtex_'+name+'.csv'),index=False,float_format='%.10g')
if __name__=='__main__':build()
