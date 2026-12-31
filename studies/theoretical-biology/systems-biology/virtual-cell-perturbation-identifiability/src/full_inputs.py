"""Reconstruct the Norman Geneformer inputs and historical cell partitions.

Use the original H5AD indices for all rows, with empty token slices for the
two excluded conditions. Each sequence includes CLS and EOS, capped only at
the checkpoint's native limit. No neural network is instantiated here.
"""
from collections import defaultdict
import math
from pathlib import Path
import random

import h5py
import numpy as np
import pandas as pd
from scipy import sparse

from src.common import ROOT, sha256_file, read_json, write_json
from src.geneformer_trial import sources, HASHES, REV
from src.input_audit import canonical, CACHE as CELL_CACHE, MEMBER, H5_SHA256
from src.prepare_prediction_moments import MD5, PARAMS_MD5
from src.prepare_readouts import BUNDLE, MANIFEST, N

CACHE = ROOT/".cache/scalereview"
OUTPUT = CACHE/"norman_full.npz"
META = CACHE/"norman_full.json"
MAX_LENGTH = 4096
MAX_PER_CLASS = 300
SEED = 42


def shuffled(rows):
    # Hugging Face Datasets 3.1.0 uses a fresh generator for each seeded call.
    return rows[np.random.default_rng(SEED).permutation(len(rows))]


def partition(rows, fraction):
    n = math.ceil(fraction*len(rows))
    indices = shuffled(rows)
    return indices[n:], indices[:n]


def split_cells(labels, classes, cap=MAX_PER_CLASS):
    """Jan 2025 Classifier.prepare_data followed by Classifier.validate."""
    population = np.flatnonzero(np.isin(labels, classes))
    groups = defaultdict(list)
    for row in shuffled(population):
        groups[labels[row]].append(row)
    rng = random.Random(SEED)
    selected = np.array([i for g in groups.values()
                         for i in (rng.sample(g,cap) if len(g)>cap else g)])
    remain, holdout = partition(selected,.1)
    # validate() reshuffles before making its own train_test_split.
    train, valid = partition(shuffled(remain), .1/(.8+.1))
    if (len(np.unique(selected)) != len(selected)
            or not np.array_equal(np.sort(np.r_[train,valid,holdout]), np.sort(selected))
            or set(labels[train]) != set(classes)):
        raise ValueError("Invalid classifier partition")
    return population, train, valid, holdout


def match_symbols(genes, conditions, dictionaries):
    mapping, vocab, medians = dictionaries
    # run_geneformer.py de-duplicates the *dictionary* before its left join.
    # This differs from de-duplicating the mapped genes present in the panel.
    lookup = pd.DataFrame.from_dict(mapping,orient="index",columns=["ensembl_id"])
    lookup = lookup.drop_duplicates(subset="ensembl_id",keep="first")
    matched = pd.DataFrame(index=genes).join(lookup,how="left",validate="one_to_one")
    mapped = matched.ensembl_id.str.upper().map(mapping)
    usable = mapped.isin(vocab)
    ids = mapped[usable].tolist()
    if len(set(ids)) != len(ids):
        raise ValueError("Geneformer requires collapsing duplicate IDs")
    columns = np.flatnonzero(usable)
    token_ids = np.array([vocab[g] for g in ids], dtype=np.int32)
    denominators = np.array([medians[g] for g in ids])
    if not np.all(np.isfinite(denominators)&(denominators>0)):
        raise ValueError("Invalid gene normalization")
    target_ids = np.full((len(conditions),2),-1,dtype=np.int32)
    for i,k in enumerate(conditions):
        if k != "ctrl":
            targets = [vocab[mapping[g]] for g in k.split("+")]
            target_ids[i,:len(targets)] = targets
    direct = {vocab[mapping[g]] for g in genes if mapping.get(g) in vocab}
    absent = [str(g) for g in conditions if g != "ctrl" and "+" not in g
              and vocab[mapping[g]] not in token_ids]
    diagnostics = dict(panel=len(genes), matched_names=int(matched.ensembl_id.notna().sum()),
                       background_tokens=len(ids), unique_tokens_before_alias_filter=len(direct),
                       injectible_targets=len(set(target_ids.ravel())-{-1}),
                       targets_lost_from_background=len(absent), lost_symbols=absent)
    if len(ids)!=7834 or diagnostics["injectible_targets"]!=100:
        raise ValueError("Unexpected gene alignment")
    return columns,token_ids,denominators,target_ids,diagnostics


def encode(x, labels, cols, ids, medians, vocab):
    if x.attrs["encoding-type"]!="csr_matrix":
        raise ValueError("Expected sparse Norman expression matrix")
    raw = x["indptr"][:]
    ptr = np.zeros(len(raw), dtype=np.int64)
    body = np.empty(int(raw[-1])+2*len(labels),dtype=np.int32)
    uncropped = np.zeros(len(labels),dtype=np.int32)
    for start in range(0,len(labels),512):
        end = min(start+512,len(labels))
        sl = slice(raw[start],raw[end])
        p = raw[start:end+1]-raw[start]
        z = sparse.csr_matrix((x["data"][sl],x["indices"][sl],p),shape=(end-start,int(x.attrs["shape"][1])))
        # Original count reconstruction and median-scaled rank tokenizer.
        counts = np.expm1(z)/1e4
        unit = np.minimum.reduceat(counts.data, counts.indptr[:-1])
        counts = (counts/unit[:,None]).tocsr()
        library = np.round(np.asarray(counts.sum(1)))
        norm = (counts[:,cols]/library*1e4/medians).tocsr()
        for i,row in enumerate(range(start,end)):
            j = ptr[row]
            if labels[row]>=0:
                segment = slice(norm.indptr[i],norm.indptr[i+1])
                ranked = np.argsort(-norm.data[segment])
                uncropped[row] = len(ranked)+2
                head = ranked[:MAX_LENGTH-2]
                body[j] = vocab["<cls>"]
                body[j+1:j+1+len(head)] = ids[norm.indices[segment][head]]
                body[j+1+len(head)] = vocab["<eos>"]
                j += len(head)+2
            ptr[row+1] = j
    if np.min(uncropped[labels>=0])<=2:
        raise ValueError("Cell without usable genes")
    return body[:ptr[-1]],ptr,uncropped


def lengths(v):
    q = np.quantile(v,[0,.05,.25,.5,.75,.95,1])
    return dict(n=len(v),tokens=v.sum(),mean=v.mean(),minimum=q[0],p05=q[1],p25=q[2],
                median=q[3],p75=q[4],p95=q[5],maximum=q[6])


def prepare():
    CACHE.mkdir(parents=True,exist_ok=True)
    metadata = read_json(MANIFEST)
    if (metadata["sha256"] != sha256_file(BUNDLE) or metadata["archive_md5"] != MD5
            or metadata["params_md5"] != PARAMS_MD5):
        raise ValueError("Unexpected benchmark inputs")
    path = CELL_CACHE/Path(MEMBER).name
    if not path.exists():
        from src.input_audit import source_data
        path,_ = source_data()
    if sha256_file(path)!=H5_SHA256:
        raise ValueError("Unexpected expression matrix")
    dictionaries = sources()
    with np.load(BUNDLE,allow_pickle=False) as data:
        names,order = data["conditions"],data["order"]
    with h5py.File(path) as f:
        genes = f["var/_index"].asstr()[:]
        if not np.array_equal(genes,f["var/gene_name"].asstr()[:]) or "filter_pass" in f["obs"]:
            raise ValueError("Unexpected H5AD schema")
        categories = [canonical(k) for k in f["obs/condition/categories"].asstr()[:]]
        lookup = {name:i for i,name in enumerate(names)}
        labels = np.array([lookup.get(c,-1) for c in categories],dtype=np.int32)[f["obs/condition/codes"][:]]
        if (labels>=0).sum()!=84143 or len(lookup)!=225:
            raise ValueError("Unmatched cells")
        cols, ids, medians, target_ids, mapping = match_symbols(genes,names,dictionaries)
        tokens,ptr,uncropped = encode(f["X"],labels,cols,ids,medians,dictionaries[1])
    size = np.diff(ptr)
    controls = shuffled(np.flatnonzero(labels==lookup["ctrl"]))[:150]
    controls = controls[np.argsort(-size[controls],kind="stable")]
    arrays = dict(tokens=tokens,ptr=ptr,labels=labels,conditions=names,order=order,
                  target_ids=target_ids,controls=controls)
    folds = []
    for split,ix in enumerate(order,1):
        pool,train,valid,holdout = split_cells(labels,ix[:N])
        for tag,group in (("train",train),("valid",valid),("holdout",holdout)):
            arrays[f"{tag}_{split}"] = group
        folds.append(dict(split=split, population=len(pool), retained=len(train)+len(valid)+len(holdout),
                          train=lengths(size[train]), valid=lengths(size[valid]), holdout=lengths(size[holdout]),
                          nominal_steps=10*math.ceil(len(train)/12)))
    tmp = OUTPUT.with_suffix(".partial.npz")
    np.savez(tmp,**arrays)
    tmp.replace(OUTPUT)
    record = dict(revision=REV,dictionaries={k:h for k,h in HASHES.items() if k.endswith(".pkl")},
                  h5ad_sha256=H5_SHA256,benchmark_sha256=metadata["sha256"],output_sha256=sha256_file(OUTPUT),
                  mapping=mapping,processed=lengths(size[labels>=0]),uncropped=lengths(uncropped[labels>=0]),
                  clipped=int((uncropped>MAX_LENGTH).sum()),controls=lengths(size[controls]),
                  max_per_class=MAX_PER_CLASS,shuffle_seed=SEED,folds=folds)
    write_json(META,record)
    return record


if __name__=="__main__":
    print(prepare()["processed"])
