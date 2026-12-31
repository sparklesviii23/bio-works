"""Full-length CLS inference, with exact reuse for identical deletion queries."""
import time
import hashlib
import fcntl
import numpy as np

from src.common import RESULTS, write_json
from src.full_external import OUT, SCREENS
from src.full_inputs import OUTPUT
from src.geneformer_trial import build

ARMS = ("pretrained","random")


def read_inputs(dataset):
    if dataset not in (*SCREENS,"norman"):
        raise ValueError(dataset)
    path = OUTPUT if dataset=="norman" else OUT/(dataset+"_full.npz")
    with np.load(path) as a:
        return {k:a[k] for k in a.files}


def query_groups(seq, targets, delete):
    """Collapse all identical sequences within a control without using labels."""
    available = set(seq)
    groups = {}
    for i,ids in enumerate(targets):
        if ids[0]<0:
            continue
        key = tuple(x for x in ids if x>=4 and (not delete or x in available))
        groups.setdefault(key,[]).append(i)
    for key,indices in groups.items():
        tail = seq[1:-1]
        for x in key:
            tail = tail[tail!=x]
        if not delete:
            tail = np.concatenate((np.asarray(key,np.int32),tail))[:4094]
        yield np.r_[seq[:1],tail,seq[-1:]], indices


def fingerprint(encoder,a,delete):
    """Tie cumulative sums to the exact encoder, sequences and affected targets."""
    h = hashlib.sha256(b"native-query-v1" + bytes([delete]))
    for k,t in sorted(encoder.state_dict().items()):
        h.update(k.encode())
        h.update(t.detach().cpu().contiguous().numpy().tobytes())
    for k in ("conditions","target_ids","controls"):
        h.update(a[k].tobytes())
    for row in a["controls"]:
        h.update(a["tokens"][a["ptr"][row]:a["ptr"][row+1]].tobytes())
    return h.hexdigest()


def query(encoder, a, delete, device, folder, batch, pause=lambda:False):
    import torch
    encoder.eval()
    folder.mkdir(exist_ok=True,parents=True)
    file = folder/"inference.npz"
    signature = fingerprint(encoder,a,delete)
    completed,nseq = 0,0
    sums = np.zeros((len(a["conditions"]),512))
    if file.exists():
        with np.load(file) as r:
            if "signature" not in r or str(r["signature"])!=signature:
                raise ValueError(f"Stale query cache at {file}")
            completed,nseq,sums = int(r["completed"]),int(r["nseq"]),r["sums"]
            if (not 0<=completed<=len(a["controls"]) or nseq<completed or
                sums.shape!=(len(a["conditions"]),512) or not np.isfinite(sums).all()):
                raise ValueError("Malformed query cache")
    begin = time.monotonic()
    start = nseq
    with torch.inference_mode():
        for i in range(completed,len(a["controls"])):
            if pause():
                return None
            row = a["controls"][i]
            seq = a["tokens"][a["ptr"][row]:a["ptr"][row+1]]
            by_length = {}
            for x,indices in query_groups(seq,a["target_ids"],delete):
                by_length.setdefault(len(x),[]).append((x,indices))
            for length,views in by_length.items():
                for j in range(0,len(views),batch):
                    subset = views[j:j+batch]
                    mat = np.stack([x for x,_ in subset])
                    inputs = torch.as_tensor(mat,dtype=torch.long,device=device)
                    out = encoder(inputs).last_hidden_state[:,0].float().cpu().numpy()
                    if not np.isfinite(out).all():
                        raise ValueError("Nonfinite features")
                    for v,(_,indices) in zip(out,subset):
                        sums[indices] += v
                    nseq += len(out)
            tmp = folder/"inference.tmp.npz"
            np.savez(tmp,completed=i+1,nseq=nseq,sums=sums,signature=signature)
            tmp.replace(file)
            if i==completed or (i+1)%10==0:
                print(folder.name,i+1,"controls",nseq,"unique forward passes",
                      round((time.monotonic()-begin)/(nseq-start),4),"seconds/sequence",flush=True)
    return sums/len(a["controls"])


def frozen(pilot=False):
    import torch
    from src.geneformer_trial import sources
    torch.set_num_threads(2)
    device = "cuda" if torch.cuda.is_available() else "mps" if torch.backends.mps.is_available() else "cpu"
    from src.full_scores import score, rows
    sources()
    result = {}
    for dataset in SCREENS:
        a = read_inputs(dataset)
        if len(a["controls"])!=150 or not np.array_equal(a["conditions"], rows(dataset,1)[0]):
            raise ValueError("Unexpected control panel or outcome order")
        if pilot:
            # One control from the center of each block of ten ranked by native length.
            a["controls"] = a["controls"][5::10]
        result[dataset] = {}
        for arm in ARMS:
            encoder,_ = build(arm,42,None,device)
            folder = OUT/(("pilot-" if pilot else "frozen-")+f"{dataset}-{arm}")
            folder.mkdir(exist_ok=True,parents=True)
            with (folder/"lock").open("a") as lock:
                fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
                features = query(encoder,a,True,device,folder,4 if device=="mps" else 8)
            with np.load(folder/"inference.npz") as f:
                passes = int(f["nseq"])
            folds = [score(dataset,fold,features) for fold in range(1,6)]
            losses = {k:np.concatenate([z["losses"][k] for z in folds]).mean() for k in folds[0]["losses"]}
            result[dataset][arm] = dict(controls=len(a["controls"]),passes=passes,loss=losses,folds=folds)
            print(arm,losses,flush=True)
            del encoder
    dest = RESULTS/("module11_frozen_pilot.json" if pilot else "module11_frozen_full.json")
    tmp = dest.with_suffix(".partial")
    write_json(tmp,result)
    tmp.replace(dest)


if __name__=="__main__":
    import argparse
    parser = argparse.ArgumentParser()
    parser.add_argument('--pilot',action='store_true')
    frozen(parser.parse_args().pilot)
