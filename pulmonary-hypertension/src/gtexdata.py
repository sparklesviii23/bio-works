"""Download public GTEx V8 gene expression and technical covariates, retain pairs locally."""
from pathlib import Path
import base64, hashlib, gzip, time
import pandas as pd
import numpy as np
import requests

ROOT=Path("cache/gtex")
BASE='https://storage.googleapis.com/adult-gtex/'
PATHS=[
("annotations/v8/metadata-files/GTEx_Analysis_v8_Annotations_SampleAttributesDS.txt",11512258,"OoY7ANsAoKCKXHkA1E6hGQ=="),
("annotations/v8/metadata-files/GTEx_Analysis_v8_Annotations_SubjectPhenotypesDS.txt",20271,"kCl/wxUSkC9EWcdXGA/ldQ=="),
("bulk-gex/v8/rna-seq/GTEx_Analysis_2017-06-05_v8_RNASeQCv1.1.9_gene_tpm.gct.gz",1625807147,"/2qt4O9bVeOK+f75i612Cw==")]
def acquire(key,size,md5,root=ROOT):
    url=key if key.startswith('https://') else BASE+key;dst=root/Path(key).name
    part=dst.with_suffix(dst.suffix+'.part')
    if not dst.exists():
        with part.open('ab') as h:
            with requests.Session() as session:
                while h.tell()<size:
                    off=h.tell()
                    stop=min(size,off+32*(1024**2))-1
                    for i in range(5):
                        try:
                            r=session.get(url,headers={'Range':f'bytes={off}-{stop}'},timeout=(12,100))
                            r.raise_for_status()
                            assert r.headers.get('Content-Range')==f'bytes {off}-{stop}/{size}',r.headers.get('Content-Range')
                            assert len(r.content)==stop+1-off
                            break
                        except (requests.RequestException,AssertionError):
                            if i==4:raise
                            time.sleep(2**i)
                    h.write(r.content);h.flush()
                    if off==0 or off%(256*1024**2)==0 or h.tell()==size: print(dst.name,h.tell(),size,flush=True)
    file=dst if dst.exists() else part
    m=hashlib.md5();d=hashlib.sha256()
    with file.open('rb') as f:
        for buf in iter(lambda:f.read(2**20),b''):m.update(buf);d.update(buf)
    assert file.stat().st_size==size and m.digest()==base64.b64decode(md5)
    if file==part:part.replace(dst)
    line=f'{dst.name}\t{size}\t{d.hexdigest()}\t{url}\n'
    log=Path('results/downloads.tsv')
    if not log.exists() or line not in log.read_text():
        with log.open('a') as h:h.write(line)
    return dst

def fetch():
    ROOT.mkdir(exist_ok=True,parents=True)
    return [acquire(*e) for e in PATHS]

if __name__=='__main__':fetch()


TISSUES=['Whole Blood','Lung']
def reduce():
    """Only keep sample quality variables and the two tissues of interest."""
    X=ROOT/'paired_tpm.npy'
    if (ROOT/'done.txt').exists() and X.exists():return
    f0,f1,path=fetch()
    use=['SAMPID','SMRIN','SMCENTER','SMTSD','SMTSISCH','SMGEBTCH','SMNABTCH']
    samples=pd.read_csv(f0,sep='\t',usecols=use,low_memory=False).set_index('SAMPID')
    donors=pd.read_csv(f1,sep='\t').set_index('SUBJID')
    with gzip.open(path,'rb') as f:
        version=f.readline().strip()
        n_gene,n_spec=[int(z) for z in f.readline().strip().split()]
        header=f.readline().decode().strip().split('\t')
        print('GTEx format and size',version,n_gene,n_spec,flush=True)
        assert len(header)==n_spec+2 and header[0:2]==['Name','Description']
        rows=samples.loc[header[2:]].copy()
        assert rows.index.is_unique and len(rows)==n_spec
        rows['donor']=['-'.join(q.split('-')[:2]) for q in rows.index]
        rows['pos']=np.arange(n_spec)+2
        subsets=[rows[rows.SMTSD==t] for t in TISSUES]
        both=sorted(set(subsets[0].donor)&set(subsets[1].donor))
        print('Source counts',[len(t) for t in subsets],'pairs',len(both),flush=True)
        pick=[];owner=[];metadata=donors.loc[both].copy()
        summary=[]
        for j,q in enumerate(subsets):
            sub=q[q.donor.isin(both)]
            summary.append(dict(tissue=TISSUES[j],source_n=len(q),source_donors=q.donor.nunique(),paired=len(both),paired_samples=len(sub),matrix_genes=n_gene,matrix_samples=n_spec))
            for var in ['SMRIN','SMTSISCH']:
                metadata[var+str(j)]=sub.groupby('donor')[var].mean()
            for var in ['SMCENTER','SMGEBTCH','SMNABTCH']:
                metadata[var+str(j)]=sub.groupby('donor')[var].agg(lambda v:'|'.join(sorted(v.dropna().astype(str).unique())))
            lookup={v:i+j*len(both) for i,v in enumerate(both)}
            pick.extend(sub.pos.tolist());owner.extend(sub.donor.map(lookup).tolist())
        pick=[int(q) for q in pick]
        owner=np.asarray(owner)
        multiplicity=np.bincount(owner)
        assert np.all(multiplicity>=1) and len(multiplicity)==2*len(both)
        from operator import itemgetter
        choose=itemgetter(*pick)
        arr=np.lib.format.open_memmap(X, mode='w+',dtype='float64',shape=(n_gene,2,len(both)))
        genes=[]
        for i,line in enumerate(f):
            v=line.rstrip(b'\r\n').split(b'\t')
            assert len(v)==n_spec+2
            genes.append((v[0].decode(),v[1].decode()))
            values=np.array(choose(v),dtype=float)
            arr[i]=(np.bincount(owner,weights=values)/multiplicity).reshape(2,-1)
            if (i+1)%10000==0:print(i+1,flush=True)
        assert len(genes)==n_gene and np.isfinite(arr).all() and arr.min()>=0
        arr.flush()
    pd.DataFrame(genes,columns=['feature','symbol']).to_csv(ROOT/'features.csv',index=False)
    metadata.to_csv(ROOT/'covariates.csv',index=False)
    pd.DataFrame(summary).to_csv(ROOT/'shape.csv',index=False)
    (ROOT/'done.txt').write_text('v8-pairs-1')

