"""Matched pretrained versus initialized Geneformer runs on the public Norman benchmark.

The compute-intensive stage is optional. Only public safetensors weights and
verified data dictionaries are read. No remote model code is executed.
"""
from pathlib import Path
import pickle
import time

import numpy as np

from src.common import ROOT, sha256_file
from src.prepare_prediction_moments import verified_download
from src.prepare_readouts import BUNDLE, N

DIR = ROOT/".cache/pretraining"
REV = "01d3ea8993c2a49704375d7ee6175210cfa33f11"
URL = f"https://huggingface.co/ctheodoris/Geneformer/resolve/{REV}/"
HASHES = {
    "gf-12L-95M-i4096/config.json": "f56780389d8c89c1b6c4084e2e6ee1f736558e4b3bb8ce7473159e83465de401",
    "gf-12L-95M-i4096/model.safetensors": "4365ba23e393fcfa0e65a94ac64a0983cd788bd23a8d4914f4ab66f85cfe043c",
    "geneformer/token_dictionary_gc95M.pkl": "67c445f4385127adfc48dcc072320cd65d6822829bf27dd38070e6e787bc597f",
    "geneformer/ensembl_mapping_dict_gc95M.pkl": "0819bcbd869cfa14279449b037eb9ed1d09a91310e77bd1a19d927465030e95c",
    "geneformer/gene_median_dictionary_gc95M.pkl": "a51c53f6a771d64508dfaf61529df70e394c53bd20856926117ae5d641a24bf5",
}
SEEDS = (17,47,97)
TRAIN_LEN = 128
EPOCHS = 2
CELLS = 4
BATCH = 32
LR = 5e-5


class Dictionaries(pickle.Unpickler):
    """Only numeric scalar records are allowed beyond builtin dictionary values."""
    def find_class(self, module, name):
        return {("numpy","dtype"):np.dtype,
                ("numpy.core.multiarray","scalar"):np._core.multiarray.scalar}[module,name]


def sources():
    DIR.mkdir(exist_ok=True,parents=True)
    for k,digest in HASHES.items():
        verified_download(URL+k, DIR/Path(k).name, "sha256", digest)
    def lookup(stem):
        with (DIR/(stem+"_gc95M.pkl")).open("rb") as f:
            return Dictionaries(f).load()
    return tuple(lookup(k) for k in ("ensembl_mapping_dict","token_dictionary","gene_median_dictionary"))


def context_data(path, names, dictionaries, seed, length):
    """Only sampled control cells and the training subset of each split enter a forward pass."""
    import h5py
    from src.input_audit import canonical
    mapping, tok, med = dictionaries
    genes = sorted({g for z in names for g in z.split("+") if g!="ctrl"})
    ids = {g:tok[mapping[g]] for g in genes}
    if len(set(ids.values())) != 100:
        raise ValueError("Missing or repeated intervention tokens")
    with h5py.File(path) as f:
        cat = [canonical(z) for z in f["obs/condition/categories"].asstr()[:]]
        codes = f["obs/condition/codes"][:]
        gnames = f["var/gene_name"].asstr()[:]
        # Align the first occurrence of each mapped ID, as in the reference adapter.
        gene_id = [mapping.get(z) for z in gnames]
        ix = np.array([tok.get(g,-1) for g in gene_id])
        denom = np.array([med.get(g,1.) for g in gene_id])
        keep = np.zeros(len(ix),bool)
        keep[np.unique(ix,return_index=True)[1]] = True
        keep &= (ix>=4)&(denom>0)
        x = f['X']
        ptr = x["indptr"][:]
        def rank(row):
            ind = slice(ptr[row],ptr[row+1])
            col = x["indices"][ind]
            # Cell-wide count scaling cancels when ranking within a cell.
            score = np.expm1(x["data"][ind].astype(float))/denom[col]
            use = keep[col]
            order = np.argsort(-score[use],kind="stable")
            return ix[col[use]][order]
        rng = np.random.default_rng(seed)
        training, backgrounds = [], []
        for key in names:
            count = CELLS + (CELLS if key=="ctrl" else 0)
            rows = rng.choice(np.flatnonzero(codes==cat.index(key)),count,replace=False)
            if key=="ctrl":
                backgrounds = [rank(r) for r in rows[CELLS:]]
            def tokens(v):
                if len(v)<length-2:
                    raise ValueError("Sample has too few ranked genes")
                return [tok["<cls>"],*v[:length-2],tok["<eos>"]]
            training.append([tokens(rank(r)) for r in rows[:CELLS]])
    queries, group, sizes = [], [], []
    for j,key in enumerate(names):
        if key=="ctrl":
            continue
        targets = [ids[g] for g in key.split("+")]
        for bg in backgrounds:
            for head in ([targets] if len(targets)==1 else [targets,targets[::-1]]):
                tail = bg[~np.isin(bg,head)]
                queries.append(tokens(np.r_[head,tail]))
                group.append(j)
                sizes.append(len(head))
    return np.asarray(training),np.asarray(queries),np.array(group),np.array(sizes),np.array(list(ids.values()))


def build(arm, seed, target_ids, device):
    import torch
    from transformers import BertConfig, BertModel
    from safetensors.torch import load_file
    torch.manual_seed(seed)
    cfg = BertConfig.from_json_file(DIR/"config.json")
    cfg._attn_implementation = "sdpa"
    model = BertModel(cfg, add_pooling_layer=False)
    if arm in ("pretrained","permuted"):
        params = load_file(DIR/"model.safetensors")
        model.load_state_dict({k[5:]:v for k,v in params.items() if k.startswith("bert.")},strict=True)
        if arm=="permuted":
            perm = np.random.default_rng(seed+800).permutation(target_ids)
            with torch.no_grad():
                w = model.embeddings.word_embeddings.weight
                w[target_ids] = w[perm].clone()
    elif arm!="random":
        raise ValueError(arm)
    for block in model.encoder.layer[:2]:
        block.requires_grad_(False)
    torch.manual_seed(6000+seed)
    head = torch.nn.Linear(cfg.hidden_size,N)
    torch.nn.init.normal_(head.weight,0,cfg.initializer_range)
    torch.nn.init.zeros_(head.bias)
    return model.to(device),head.to(device)


def query(model, data, device):
    import torch
    train, queries, group, sz, _ = data
    model.eval()
    out = []
    with torch.inference_mode():
        for i in range(0,len(group),BATCH if queries.shape[1]<=128 else 16):
            size = BATCH if queries.shape[1]<=128 else 16
            x = torch.as_tensor(queries[i:i+size],device=device)
            h = model(x).last_hidden_state[:,:3].cpu().numpy()
            v = np.where(sz[i:i+size,None]==2,(h[:,1]+h[:,2])/2,h[:,1])
            out.append(np.stack([h[:,0],v],axis=1))
    v = np.concatenate(out).astype(float)
    features = np.zeros((len(train),2,v.shape[-1]))
    np.add.at(features,group,v)
    features /= np.maximum(1,np.bincount(group,minlength=len(train)))[:,None,None]
    if not np.isfinite(features).all():
        raise ValueError("Nonfinite features")
    return features.transpose(1,0,2)


def train(model, head, train_x, seed, device):
    import torch
    model.train()
    head.train()
    torch.manual_seed(13000+seed)
    rng = np.random.default_rng(seed+1000)
    x = torch.as_tensor(train_x.reshape(-1,TRAIN_LEN),device=device)
    y = torch.as_tensor(np.arange(len(train_x)).repeat(CELLS),device=device)
    params = [p for p in [*model.parameters(),*head.parameters()] if p.requires_grad]
    opt = torch.optim.AdamW(params,lr=LR,weight_decay=.01,foreach=False)
    history = []
    for _ in range(EPOCHS):
        order = rng.permutation(len(y))
        losses, correct = [], []
        for j in range(0,len(y),BATCH):
            rows = torch.as_tensor(order[j:j+BATCH],device=device)
            opt.zero_grad(set_to_none=True)
            out = head(model(x[rows]).last_hidden_state[:,0])
            loss = torch.nn.functional.cross_entropy(out,y[rows])
            loss.backward()
            torch.nn.utils.clip_grad_norm_(params,1.)
            opt.step()
            losses.append(loss.detach()*len(rows))
            correct.append((out.detach().argmax(1)==y[rows]).sum())
        history.append([float(torch.stack(losses).sum().cpu())/len(y),
                        float(torch.stack(correct).sum().cpu())/len(y)])
    if not np.isfinite(history).all():
        raise ArithmeticError("Nonfinite training")
    return history


def run(length=TRAIN_LEN, restart=False):
    import torch
    from src.input_audit import CACHE, MEMBER, H5_SHA256
    torch.set_num_threads(2)
    device = "mps" if torch.backends.mps.is_available() else "cuda" if torch.cuda.is_available() else "cpu"
    src = sources()
    h5 = CACHE / Path(MEMBER).name
    if sha256_file(h5) != H5_SHA256:
        raise ValueError("Wrong expression matrix")
    with np.load(BUNDLE) as data:
        names, orders = data["conditions"],data["order"]
    start = time.monotonic()
    for seed in SEEDS:
        print("Tokenizing",seed,length,flush=True)
        data = context_data(h5,names,src,seed,length)
        for arm in ("pretrained","random","permuted"):
            model, head = build(arm,seed,data[-1],device)
            output = DIR/f"frozen-{length}-{seed}-{arm}.npz"
            if restart or not output.exists():
                features = query(model,data,device)
                np.savez(output,x=features)
            print("Frozen",seed,arm,round(time.monotonic()-start,1),flush=True)
            del model,head
        if length!=TRAIN_LEN:
            continue
        for split, order in enumerate(orders):
            for arm in ("pretrained","random"):
                output = DIR/f"tuned-{length}-{seed}-{split}-{arm}.npz"
                if output.exists() and not restart:
                    continue
                model, head = build(arm,seed,data[-1],device)
                history = train(model,head,data[0][order[:N]],seed,device)
                features = query(model,data,device)
                np.savez(output,x=features,history=history)
                del model,head
                print("Tuned",split,seed,arm,history,round(time.monotonic()-start,1),flush=True)


if __name__ == "__main__":
    run()
    run(512)
