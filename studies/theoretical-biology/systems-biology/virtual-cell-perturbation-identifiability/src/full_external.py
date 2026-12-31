"""Aligned full-length Geneformer inputs for two independent human screens."""
import gzip
from src.full_inputs import split_cells

import numpy as np
import pandas as pd

from src.common import ROOT, sha256_file
from src.external_static import CACHE, HASHES, labels, splits
from src.geneformer_trial import sources

OUT = ROOT/".cache/scale"
SCREENS = ("replogle20","wessels23")


def read_lane(prefix, stem, groups, tok, med):
    def path(suffix):
        return CACHE/(stem+"."+suffix+".gz")
    bars = [prefix+b for b in pd.read_csv(path("barcodes.tsv"),header=None)[0]]
    refs = np.array([groups.get(b,-1) for b in bars])
    features = pd.read_csv(path("features.tsv"),header=None,sep="\t",keep_default_na=False)
    ids = np.array([tok.get(g,-1) if r=="Gene Expression" else -1
                    for g,r in zip(features[0],features[2])])
    if len(set(ids[ids>=4])) != (ids>=4).sum():
        raise ValueError("Duplicated RNA feature")
    den = np.array([med.get(g,1.) for g in features[0]])
    with gzip.open(path("matrix.mtx"),"rb") as f:
        line = f.readline()
        while line.startswith(b"%"):
            line = f.readline()
        ng,nb,nnz = map(int,line.split())
        if (ng,nb)!=(len(ids),len(refs)):
            raise ValueError("Matrix dimensions")
        remaining = np.empty((0,3),np.int32)
        seen,last = 0,-1
        for data in pd.read_csv(f,sep=" ",header=None,dtype=np.int32,chunksize=2000000):
            seen += len(data)
            a = np.vstack([remaining,data.to_numpy()])
            cut = len(a) if seen==nnz else np.searchsorted(a[:,1],a[-1,1])
            remaining = a[cut:].copy()
            col,row,counts = a[:cut].T
            col,row = col-1,row-1
            if not len(row) or row[0]<=last or np.any(np.diff(row)<0) or counts.min()<=0:
                raise ValueError("Unexpected 10x coordinate order or counts")
            last = row[-1]
            keep = (refs[row]>=0)&(ids[col]>=4)
            col,row = col[keep],row[keep]
            values = counts[keep]/den[col]
            p = np.r_[0,np.flatnonzero(np.diff(row))+1,len(row)]
            for i,j in zip(p[:-1],p[1:]):
                if i==j:
                    continue
                rank = np.argsort(-values[i:j],kind="stable")[:4094]
                seq = np.empty(len(rank)+2,np.int32)
                seq[0],seq[-1],seq[1:-1] = 2,3,ids[col[i:j][rank]]
                yield seq,refs[row[i]],bars[row[i]]
        if seen!=nnz:
            raise ValueError("Incomplete matrix")


def prepare(dataset, unpack=True):
    from src.external_static import parts
    if dataset not in SCREENS:
        raise ValueError(dataset)
    for fname,digest in HASHES.items():
        if fname.startswith("rep" if dataset=="replogle20" else "thp") and sha256_file(CACHE/fname)!=digest:
            raise ValueError(fname)
    if unpack and dataset=="wessels23":
        list(parts(dataset))
    OUT.mkdir(exist_ok=True,parents=True)
    mapping,tok,med = sources()
    groups,keys,sizes,*_ = labels(dataset)
    ids = np.full((len(keys),2),-1,dtype=np.int32)
    for i,k in enumerate(keys[1:],1):
        ids[i,:len(k.split("+"))] = [tok[mapping[g]] for g in k.split("+")]
    seqs,lab,seen = [],[],set()
    for prefix,stem in ([("","rep")] if dataset=="replogle20" else [(f"L{i}_",f"lane{i}") for i in range(1,5)]):
        for seq,group,barcode in read_lane(prefix,stem,groups,tok,med):
            seqs.append(seq)
            lab.append(group)
            seen.add(barcode)
        print(dataset,stem,len(seqs),flush=True)
    lab = np.asarray(lab,dtype=np.int32)
    if set(groups)!=seen or not np.array_equal(np.bincount(lab),sizes):
        raise ValueError("Mismatched RNA inputs")
    lens = np.array(list(map(len,seqs)))
    ctrls = np.random.default_rng(42).permutation(np.flatnonzero(lab==0))[:150]
    ctrls = ctrls[np.argsort(-lens[ctrls],kind="stable")]
    if len(ctrls)!=150:
        raise ValueError("Insufficient controls")
    arrays = dict(tokens=np.concatenate(seqs),ptr=np.r_[0,lens.cumsum()],labels=lab,conditions=keys,
                  target_ids=ids,controls=ctrls)
    for fold,(train,val,test) in enumerate(splits(keys),1):
        arrays[f"order_{fold}"] = np.r_[train,val,test]
        arrays[f"lengths_{fold}"] = [len(train),len(val),len(test)]
        for label,idx in zip(("train","valid","holdout"),split_cells(lab,train)[1:]):
            arrays[f"{label}_{fold}"] = idx
    queries = sum(len({tuple(x for x in t if x in known) for t in ids}) for known in
                  (set(seqs[i]) for i in ctrls))
    print(dataset,np.percentile(lens,[5,50,95]),"forwards",queries,"ntrain",
          [len(arrays[f"train_{i}"]) for i in range(1,6)],flush=True)
    file = OUT/(dataset+"_full.npz")
    np.savez(file.with_suffix(".tmp.npz"),**arrays)
    file.with_suffix(".tmp.npz").replace(file)


if __name__=="__main__":
    for screen in SCREENS:
        prepare(screen)
