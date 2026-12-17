"""Compare archived expression instruments across official and reprocessed GTEx analysis releases."""
from common import *
from gtexdata import acquire
from regional import C,record
import time, requests, json,io,gzip,tarfile,hashlib
TARS={
10:("bulk-qtl/v10/susie-qtl/GTEx_v10_SuSiE_eQTL.tar",174469120,"/DTlZ0trMCakMtxrlWk7ow=="),
11:("bulk-qtl/v11/susie-qtl/GTEx_Analysis_v11_eQTL_SuSiE.tar",182558720,"/Qusjc6wBnBLv+bhEnieKA==")
}
def archives():
    return {k:acquire(*v,root=C) for k,v in TARS.items()}

def primaryrows():
    mr=pd.read_csv(PR/'p3/results/mr.csv')
    return mr[(mr.outcome=='PAH')&mr.primary].copy()

def lookup(v,tissue,release):
    params=dict(variantId=v,tissueSiteDetailId=tissue,datasetId='gtex_v'+str(release),itemsPerPage=250)
    url=requests.Request('GET','https://gtexportal.org/api/v2/association/singleTissueEqtl',params=params).prepare().url
    f=C/f'GTEx{release}_{v}_{tissue}.json'
    if not f.exists():
        for i in range(4):
            try:
                r=requests.get(url,timeout=(7,45))
                r.raise_for_status()
                z=r.json()
                assert len(z['data'])<250
                assert all(row['datasetId']==params['datasetId'] and row['tissueSiteDetailId']==tissue and row['variantId']==v for row in z['data'])
                f.write_text(json.dumps(z,sort_keys=True,ensure_ascii=False))
                break
            except (ValueError,requests.RequestException):
                if i==3:raise
                time.sleep(2**i)
    record(f,url,'GTEx precomputed significant associations only')
    return json.loads(f.read_text())['data']

def official():
    hits=[];out=[]
    for row in primaryrows().itertuples():
        gene=row.gene;tissue=row.tissue;v=row.variant
        for release in [8,10,11]:
            data=lookup(v,tissue,release)
            for x in data:
                hits.append(dict(target=gene,variant=v,study='GTEx_'+str(release),tissue=tissue,gene=x['geneSymbol'],gencode=x['gencodeId'],NES=x['nes'],nominal_p=x['pValue']))
            target=[x for x in data if x['geneSymbol']==gene]
            assert len(target)<=1
            r=target[0] if target else {}
            if release==8:
                assert np.isclose(r['nes'],row.bx)
            out.append(dict(gene=gene,tissue=tissue,variant=v,study='GTEx_'+str(release),available_significant=bool(target),other_significant=len(data)-len(target),effect=r.get('nes'),p=r.get('pValue'),rs=r.get('snpId',data[0]['snpId'] if data else None)))
        n=271 if tissue=='Lung' else 131
        q=pd.read_table(PR/'p3/data/pan'/f'q{n}_{gene}.tsv.gz')
        z=q[q.variant==v.removesuffix('_b38')]
        assert len(z)==1
        z=z.iloc[0]
        out.append(dict(gene=gene,tissue=tissue,variant=v,study='eQTL_Catalogue_QTD'+str(n).zfill(6),available_significant=None,other_significant=None,effect=z.beta,p=z.p,rs=out[-3]['rs']))
    save(out,'qtl_releases');save(hits,'qtl_other_genes')
    print('Official records',len(hits),flush=True)




def credible():
    idx=primaryrows()
    genes=set(idx.gene)
    leadidx=set(idx.variant)
    leadidx.add('chr12_51911916_G_A_b38')
    frames=[]
    other=[]
    for version,p in archives().items():
        with tarfile.open(p) as t:
            files=[m for m in t if m.name.endswith('.parquet')]
            assert len(files)==50
            for m in files:
                tissue=Path(m.name).name.split('.')[0]
                z=pd.read_parquet(io.BytesIO(t.extractfile(m).read()),columns=['phenotype_id','gene_name','variant_id','pip','af','cs_id','cs_size'])
                z['pip']=z.pip.astype(float)
                tab=z[z.gene_name.isin(genes)].copy()
                tab['tissue']=tissue;tab['release']=version
                frames.append(tab)
                hit=z[z.variant_id.isin(leadidx)].copy()
                hit['tissue']=tissue;hit['release']=version
                other.append(hit)
    q=pd.concat(frames,ignore_index=True);alt=pd.concat(other,ignore_index=True)
    save(alt.sort_values(['release','variant_id','tissue','gene_name']),'gtex_susie_tissues')
    candidates=[];summ=[]
    for row in idx.itertuples():
        for version in [10,11]:
            d=q[(q.gene_name==row.gene)&(q.release==version)&(q.tissue==row.tissue)].copy()
            e=d[d.variant_id==row.variant]
            d=d.sort_values(['pip','variant_id'],ascending=[False,True])
            summ.append(dict(release=version,gene=row.gene,tissue=row.tissue,variant=row.variant,reported_sets=d.cs_id.nunique(),rows=len(d),in_set=not e.empty,instrument_pip=e.pip.max(),top=d.variant_id.iloc[0] if len(d) else None,top_pip=d.pip.max(),proxy_pip=d.loc[d.variant_id=='chr12_51911916_G_A_b38','pip'].max() if row.gene=='ACVRL1' else None))
            if len(d):candidates.append(d)
    m=pd.DataFrame(summ)
    save(m,'gtex_susie_summary');save(pd.concat(candidates,ignore_index=True),'gtex_susie_sets')
    assert set(m[m.gene=='ACVRL1'].rows)=={16,17}
    print('Credible rows in all tissue data',len(q),len(alt),flush=True)

if __name__=='__main__':
    official()
    credible()

