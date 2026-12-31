"""Resumable full-budget paired Geneformer fine-tuning, one device per job.

An interruption never changes the LR horizon. Only all ten epochs plus the
full control panel can produce an outer test result. See SCALE_METHODS.md.
"""
import argparse
import fcntl
import math
import os
import signal
import time

import numpy as np

from src.common import read_json, write_json, sha256_file
from src.full_inputs import OUTPUT
from src.full_query import read_inputs, query, ARMS, OUT, SCREENS
from src.geneformer_trial import DIR, REV, sources
from src.prepare_readouts import N

EPOCHS, BATCH, SEED = 10, 12, 42
DATASETS = ("norman",*SCREENS)
STOP = OUT/"PAUSE"
interrupted = False


def stop_after_step(*_):
    global interrupted
    interrupted = True


def paused():
    return interrupted or STOP.exists()


def atomic(path, value):
    tmp = path.with_suffix(".tmp"+path.suffix)
    if path.suffix==".json":
        write_json(tmp,value)
    else:
        import torch
        torch.save(value,tmp)
    tmp.replace(path)


def network(nclasses, arm, device, use_checkpoint):
    import torch
    from transformers import BertConfig, BertForSequenceClassification
    from safetensors.torch import load_file
    torch.manual_seed(SEED)
    config = BertConfig.from_json_file(DIR/"config.json")
    config.num_labels = int(nclasses)
    config._attn_implementation = "sdpa"
    model = BertForSequenceClassification(config)
    if arm=="pretrained":
        params = load_file(DIR/"model.safetensors")
        missing,extra = model.bert.load_state_dict(
            {k[5:]:v for k,v in params.items() if k.startswith("bert.")},strict=False)
        if extra or set(missing)!={"pooler.dense.bias","pooler.dense.weight"}:
            raise ValueError("Unexpected checkpoint architecture")
    elif arm!="random":
        raise ValueError(arm)
    for layer in model.bert.encoder.layer[:2]:
        layer.requires_grad_(False)
    if use_checkpoint:
        model.gradient_checkpointing_enable(gradient_checkpointing_kwargs={"use_reentrant":False})
    model.to(device)
    params = [p for p in model.parameters() if p.requires_grad]
    groups = [dict(params=[p for p in params if (p.ndim>1)==weight],
                   weight_decay=.001 if weight else 0.) for weight in (True,False)]
    opt = torch.optim.AdamW(groups,lr=5e-5,foreach=False)
    return model, opt, params


def inputs(a,fold):
    train,valid,hold = (a[f"{k}_{fold}"] for k in ("train","valid","holdout"))
    classes = (a["order"][fold-1,:N] if "order" in a
               else a[f"order_{fold}"][:a[f"lengths_{fold}"][0]])
    union = np.r_[train,valid,hold]
    if (len(union)!=len(np.unique(union)) or set(a["labels"][union])!=set(classes)
        or set(a["labels"][train])!=set(classes) or len(a["controls"])!=150
        or np.bincount(a["labels"][union]).max()>300):
        raise ValueError("Leaked or malformed classifier partition")
    lut = np.full(len(a["conditions"])+1,-1,dtype=np.int64)
    lut[classes] = np.arange(len(classes))
    return train,valid,lut[a["labels"]],len(classes)


def minibatches(a, labels, rows, chunk, device):
    import torch
    ptr = a["ptr"]
    for i in range(0,len(rows),chunk):
        idx = rows[i:i+chunk]
        lens = ptr[idx+1]-ptr[idx]
        x = np.zeros((len(idx),max(lens)),np.int64)
        for k,r in enumerate(idx):
            x[k,:lens[k]] = a["tokens"][ptr[r]:ptr[r+1]]
        X = torch.as_tensor(x,device=device)
        mask = None if len(idx)==1 else (X!=0).long()
        yield X,mask,torch.as_tensor(labels[idx],device=device)


def validate(model,a,y,valid,device,chunk):
    import torch
    model.eval()
    total,correct = 0.,0
    with torch.inference_mode():
        for x,m,target in minibatches(a,y,valid,chunk,device):
            if paused():
                return None
            scores = model(x,attention_mask=m).logits
            total += float(torch.nn.functional.cross_entropy(scores,target,reduction="sum"))
            correct += int((scores.argmax(1)==target).sum())
    if not math.isfinite(total):
        raise ValueError("Nonfinite validation")
    return dict(loss=total/len(valid),accuracy=correct/len(valid))


def fit(a, dataset, fold, arm, folder, digest, opts):
    import torch
    from src.full_scores import score, rows as outcomes
    keys,_,outer,n,v = outcomes(dataset,fold)
    expected = a["order"][fold-1] if dataset=="norman" else a[f"order_{fold}"]
    if (not np.array_equal(a["conditions"],keys) or not np.array_equal(outer,expected) or
        (dataset!="norman" and list(a[f"lengths_{fold}"])!=[n,v,len(keys)-n-v])):
        raise ValueError("Prepared conditions differ from readout split")
    device = opts.device
    rows,valid,y,nclasses = inputs(a,fold)
    epoch_steps = math.ceil(len(rows)/BATCH)
    total = EPOCHS*epoch_steps
    spec = dict(dataset=dataset,fold=fold,arm=arm,source=digest,seed=SEED,revision=REV,
                epochs=EPOCHS,batch=BATCH,microbatch=opts.microbatch,lr=5e-5,weight_decay=.001,
                classes=int(nclasses),train=len(rows),valid=len(valid),steps=total)
    final = folder/"result.json"
    if final.exists():
        if read_json(final)["spec"]!=spec:
            raise ValueError("Result settings changed")
        return True
    latest, progress = folder/"latest.pt",folder/"status.json"
    checkpoint = opts.device!="cuda" and dataset!="norman"
    model,opt,params = network(nclasses,arm,device,checkpoint)
    state = dict(step=0,history=[],running_nll=0.,running_correct=0,active_seconds=0.)
    if latest.exists():
        saved = torch.load(latest,map_location="cpu",weights_only=True)
        if saved["spec"]!=spec:
            raise ValueError("Checkpoint settings changed")
        model.load_state_dict(saved["model"])
        opt.load_state_dict(saved["optimizer"])
        state = saved["state"]
        del saved
    if opts.until is not None and state["step"]>=opts.until and opts.until<total:
        return False
    start = time.monotonic()
    elapsed = state["active_seconds"]
    def save(phase):
        state["active_seconds"] = elapsed+time.monotonic()-start
        atomic(latest,dict(spec=spec,state=state,model=model.state_dict(),optimizer=opt.state_dict()))
        atomic(progress,dict(phase=phase,pid=os.getpid(),device=device,spec=spec,**state))
        print(folder.name,phase,state["step"],"/",total,round(state["active_seconds"],2),"s",flush=True)
    end_step = total if opts.until is None else min(total,opts.until)
    for ep in range(len(state["history"]),EPOCHS):
        model.train()
        order = np.random.default_rng(SEED+ep).permutation(rows)
        for j in range(state["step"]-ep*epoch_steps,epoch_steps):
            if state["step"]>=end_step or paused():
                save("paused")
                return False
            ix = order[j*BATCH:(j+1)*BATCH]
            torch.manual_seed(1000000+state["step"])
            for group in opt.param_groups:
                group["lr"] = spec["lr"]*(1-state["step"]/total)
            opt.zero_grad(set_to_none=True)
            correct,nll = 0,0.
            for x,m,target in minibatches(a,y,ix,opts.microbatch,device):
                out = model(x,attention_mask=m).logits
                loss = torch.nn.functional.cross_entropy(out,target,reduction="sum")
                (loss/len(ix)).backward()
                nll += loss.detach()
                correct += (out.detach().argmax(1)==target).sum()
            torch.nn.utils.clip_grad_norm_(params,1.,error_if_nonfinite=True)
            opt.step()
            state["step"] += 1
            state["running_correct"] += int(correct)
            state["running_nll"] += float(nll)
            if state["step"]%opts.save_every==0 or state["step"]==1:
                save("training")
        save("validating")
        metrics = validate(model,a,y,valid,device,opts.microbatch)
        if metrics is None:
            save("paused")
            return False
        if not state["history"] or metrics["loss"]<min(v["loss"] for v in state["history"]):
            atomic(folder/"best.pt",model.bert.state_dict())
        metrics.update(train_loss=state["running_nll"]/len(rows),train_accuracy=state["running_correct"]/len(rows))
        state["history"].append(metrics)
        state.update(running_nll=0.,running_correct=0)
        save("epoch_complete")
    model.bert.load_state_dict(torch.load(folder/"best.pt",map_location="cpu",weights_only=True))
    save("inference")
    features = query(model.bert,a,dataset!="norman",device,folder,opts.microbatch,paused)
    if features is None:
        save("inference_paused")
        return False
    result = score(dataset,fold,features)
    state["active_seconds"] = elapsed+time.monotonic()-start
    atomic(final,dict(spec=spec,history=state["history"],scores=result))
    atomic(progress,dict(phase="complete",spec=spec,**state))
    return True


def main():
    import torch
    default = "cuda" if torch.cuda.is_available() else "mps" if torch.backends.mps.is_available() else "cpu"
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--datasets",nargs="+",choices=DATASETS,default=DATASETS)
    parser.add_argument("--folds",nargs="+",type=int,choices=range(1,6),default=range(1,6))
    parser.add_argument("--arms",nargs="+",choices=ARMS,default=ARMS)
    parser.add_argument("--device",choices=("mps","cpu","cuda"),default=default)
    parser.add_argument("--microbatch",type=int,choices=[1,2,3,4,6,12],default=1)
    parser.add_argument("--until",type=int,help="Pause each arm after this absolute optimizer step")
    parser.add_argument("--save-every",type=int,default=200)
    opts = parser.parse_args()
    if opts.save_every<=0 or (opts.until is not None and opts.until<1):
        parser.error("Expected positive update counts")
    OUT.mkdir(exist_ok=True,parents=True)
    for s in (signal.SIGINT,signal.SIGTERM):
        signal.signal(s,stop_after_step)
    torch.set_num_threads(2)
    sources()
    for dataset in opts.datasets:
        a = read_inputs(dataset)
        digest = sha256_file(OUTPUT if dataset=="norman" else OUT/(dataset+"_full.npz"))
        for fold in opts.folds:
            for arm in opts.arms:
                if paused():
                    return
                folder = OUT/f"tuned-{dataset}-{fold}-{arm}"
                folder.mkdir(parents=True,exist_ok=True)
                with (folder/"lock").open("a") as lock:
                    fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
                    fit(a,dataset,fold,arm,folder,digest,opts)
                if opts.device=="mps":
                    torch.mps.empty_cache()
        del a


if __name__=="__main__":
    main()
