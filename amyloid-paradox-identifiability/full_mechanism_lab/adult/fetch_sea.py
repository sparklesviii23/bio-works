"""Rebuild minimal donor-region extracts from public SEA-AD pseudobulk matrices."""
from pathlib import Path
import numpy as np
import pandas as pd
import hashlib,subprocess,xml.etree.ElementTree as ET,concurrent.futures as cf
import h5py
root=Path(__file__).resolve().parent
cache=root/'.cache'
data=root/'data'
for p in (cache,data):p.mkdir(exist_ok=True)
URL='https://sea-ad-single-cell-profiling.s3.amazonaws.com/'
F='Multiregion_2026/pseudobulk_objects/'
CPS='Multiregion_2026/model_outputs/continuous_pseudo-progression_score/Global_and_Local_CPS.20260105.csv'
GENES='MAPT FYN TYK2 C1QA C1QB C1QC C3 TREM2 P2RY12 CSF1R CD68 C3AR1 ITGAM ITGB2 CX3CR1 SYP SNAP25 DLG4 SYT1 C4A C4B GFAP LAMP1 GAPDH ACTB APOE GAD1 SLC17A7 MARK1 MARK2 MARK3 MARK4 ANO6 ATP8A1 ATP8A2 XKR8 CASP3 PVALB SST MERTK GRIN2B'.split()
COL={'Donor ID':'donor','Brain Region':'region','method':'method','Supertype':'type','Number of nuclei':'nuclei','RIN':'rin'}
META={'Donor ID':'donor','Overall AD neuropathological Change':'ADNC','Cognitive Status':'cognition','Primary Study Name':'cohort','Braak':'braak','Thal':'thal','Sex':'sex','Age at Death':'age','PMI':'pmi','LATE':'late','Highest Lewy Body Disease':'lewy','APOE Genotype':'apoe','Last CASI Score':'casi','Interval from last CASI in months':'months','Severely Affected Donor':'severe','Years of education':'education','CERAD score':'cerad'}
E='[OBSERVED HUMAN SINGLE-CELL/TISSUE]'
def get(endpoint,f):
    if not f.exists():
        tmp=f.with_suffix(f.suffix+'.part')
        subprocess.run(['curl','-fsSL','--retry','4','--max-time','420',URL+endpoint,'-o',str(tmp)],check=True)
        tmp.rename(f)
    return f
def read(z):
    if isinstance(z,h5py.Dataset):return z.asstr()[:] if z.dtype.kind=='O' else z[:]
    c=z['categories']
    return np.array(pd.Categorical.from_codes(z['codes'][:],categories=c.asstr()[:] if c.dtype.kind=='O' else c[:]))
def frame(f,fields):
    return pd.DataFrame({nm:read(f['obs'][key]) for key,nm in fields.items()})
def process(details):
    name,url,size,etag=details
    outfile=cache/(name+'.csv.gz')
    if outfile.exists():return
    file=get(url,cache/(name+'.h5'))
    assert file.stat().st_size==size
    with h5py.File(file) as f:
        raw=frame(f,COL)
        obs=frame(f,META).drop_duplicates()
        assert not obs.donor.duplicated().any()
        if name=='Immune':
            obs.to_csv(cache/'donors.csv',index=False)
        idx=list(read(f['var/index']))
        assert len(idx)==36601
        sel=[idx.index(x) for x in GENES]
        X=f['X']
        keep=[]
        for start in range(0,len(raw),X.chunks[0]*2):
            chunk=X[start:start+X.chunks[0]*2,:]
            counts=chunk.astype('int64')
            assert np.array_equal(chunk,counts) and counts.min()>=0
            keep.append(np.c_[counts.sum(axis=1),counts[:,sel]])
        df=pd.concat([raw,pd.DataFrame(np.vstack(keep),columns=['UMI']+GENES)],axis=1)
        assert df.UMI.min()>0 and df.nuclei.min()>0
        df['class_name']=name
        if name=='Immune':
            df=df[df.type.str.startswith('Micro-PVM')].copy()
        elif name not in {'Sst','Pvalb','L23-IT'}:
            df['type']=name
        df['RIN_sum']=df.rin.fillna(0)*df.nuclei
        df['RIN_n']=df.rin.notna()*df.nuclei
        df=df.drop(columns='rin').groupby(['donor','region','method','class_name','type'],as_index=False).sum(numeric_only=True)
        df.to_csv(outfile,index=False)
        print(name,len(df),int(df.nuclei.sum()),flush=True)
    file.unlink()
def build():
    raw=get('?list-type=2&prefix='+F,cache/'pseudo')
    objects=[]
    for o in ET.parse(raw).findall('.//{*}Contents'):
        k=o.findtext('{*}Key');n=k.split('SEAAD_')[1].split('_HIP_')[0]
        if n in ['Endothelial','Ependymal','OPC','Oligodendrocyte','VLMC-Perivascular']:continue
        assert '2026-06-22.h5ad' in k
        objects.append((n,k,int(o.findtext('{*}Size')),o.findtext('{*}ETag').strip('"')))
    assert len(objects)==24
    objects.sort(key=lambda t:(t[0] not in ['Immune','Astrocyte','Sst','Pvalb'],t[2]))
    pd.DataFrame(objects,columns=['class_name','key','bytes','etag']).assign(evidence=E).to_csv(data/'source_objects.csv',index=False)
    cps=pd.read_csv(get(CPS,cache/'cps'),index_col=0).rename(columns=COL)
    with cf.ThreadPoolExecutor(3) as pool:
        list(pool.map(process,objects))
    raw=pd.concat([pd.read_csv(cache/(n+'.csv.gz')) for n,*_ in objects],ignore_index=True)
    donors=pd.read_csv(cache/'donors.csv')
    key={d:'S%03d'%(i+1) for i,d in enumerate(sorted(donors.donor))}
    for df,target in [(raw,'counts'),(donors,'donors'),(cps,'pathology')]:
        df['donor']=df.donor.map(key)
        assert not df.donor.isna().any()
        df['evidence']=E
        df.to_csv(data/(target+'.csv.gz'),index=False,float_format='%.10g',compression={'method':'gzip','mtime':0})
if __name__=='__main__':build()
