"""[OBSERVED HUMAN SINGLE-CELL/TISSUE] Targeted follow-up of L2/3 IT and two inhibitory subclasses."""
from fetch_sea import cache,data,read,frame,get,COL,E
import pandas as pd
import numpy as np
import h5py
from concurrent.futures import ThreadPoolExecutor


def extract(k):
    f=get(k.key,cache/(k.class_name+'.h5'))
    assert f.stat().st_size==k.bytes
    names=['ANO3','ITPR1','ANO6']
    with h5py.File(f) as z:
        a=frame(z,COL)
        ids=list(read(z['var/index']))
        cols=[ids.index(x) for x in names]
        X=z['X']
        keep=[]
        for start in range(0,len(a),X.chunks[0]*2):
            chunk=X[start:start+X.chunks[0]*2,:]
            counts=chunk.astype('int64')
            assert np.array_equal(chunk,counts)
            keep.append(np.c_[counts.sum(axis=1),counts[:,cols]])
    v=pd.concat([a,pd.DataFrame(np.vstack(keep),columns=['UMI']+names)],axis=1)
    v=v.groupby(['donor','region','method','type'],as_index=False)[['UMI','nuclei']+names].sum()
    assert v.donor.nunique()==84
    v['donor']=v.donor.map({d:'S%03d'%(i+1) for i,d in enumerate(sorted(set(v.donor)))})
    v['evidence']=E
    f.unlink()
    return v


def build():
    k=pd.read_csv(data/'source_objects.csv').query("class_name in ['L23-IT','Pvalb','Sst']")
    with ThreadPoolExecutor(3) as pool:
        v=pd.concat(list(pool.map(extract,k.itertuples())),ignore_index=True)
    v.to_csv(data/'alternate.csv.gz',index=False,compression={'method':'gzip','mtime':0})
if __name__=='__main__':build()
