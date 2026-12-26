"""Public GTEx significant lung associations. The API does not include every tested variant."""
from common import np,pd,R
from regional import C,record
from qtlcheck import lookup
import requests,json,time
def hits(gene,v):
    x=pd.read_csv(R/'qtl_other_genes.csv')
    x=x[(x.study=='GTEx_'+str(v))&(x.target==gene)&(x.gene==gene)&(x.tissue=='Lung')]
    assert len(x)==1
    code=x.gencode.iloc[0]
    rows=[]
    for page in range(100):
        p=dict(gencodeId=code,tissueSiteDetailId='Lung',datasetId='gtex_v'+str(v),itemsPerPage=250,page=page)
        url=requests.Request('GET','https://gtexportal.org/api/v2/association/singleTissueEqtl',params=p).prepare().url
        f=C/f'GTEx_{v}_{code}_lung_gene_{page}.json'
        if not f.exists():
            for i in range(5):
                try:
                    r=requests.get(url,timeout=(8,50))
                    r.raise_for_status()
                    d=r.json()
                    assert d['paging_info']['page']==page
                    assert all(t['gencodeId']==code and t['datasetId']==p['datasetId'] and t['tissueSiteDetailId']=='Lung' for t in d['data'])
                    f.write_text(json.dumps(d,sort_keys=True));break
                except (KeyError,ValueError,requests.RequestException,AssertionError):
                    if i==4:raise
                    time.sleep(2**i)
        record(f,url,'GTEx significant eQTL pairs for one gene')
        z=json.loads(f.read_text());info=z['paging_info']
        rows.extend(z['data'])
        if page+1==info['numberOfPages']:break
    assert len(rows)==len(set(t['variantId'] for t in rows))==info['totalNumberOfItems']
    b=pd.DataFrame(rows)
    b['variant']=b.variantId.str.removesuffix('_b38')
    assert np.isclose(b.loc[b.variantId==x.variant.iloc[0],'pValue'].iloc[0],x.nominal_p.iloc[0],rtol=1.e-6,atol=1.e-20)
    return b
if __name__=='__main__':
    for gene in ['ACVRL1','BMPR2']:
        for v in [8,10,11]:
            z=hits(gene,v)
            print(gene,v,len(z),z.pValue.max(),z.pValue.min(),flush=True)
    for v in [8,10,11]:lookup('chr2_202593409_T_G_b38','Lung',v)
