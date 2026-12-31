"""Audit full input sizes and summarize completed, matched training only."""
import argparse
import math
import numpy as np

from src.common import RESULTS, read_json
from src.full_train import DATASETS, ARMS, OUT, EPOCHS, BATCH, SEED, inputs, atomic, read_inputs
from src.full_inputs import META, lengths
from src.full_scores import rows


def inventory():
    info = {}
    for dataset in DATASETS:
        a = read_inputs(dataset)
        sizes = np.diff(a["ptr"])
        eligible = a["labels"]>=0
        if not np.all((sizes[eligible]>2)&(sizes[eligible]<=4096)):
            raise ValueError("Invalid native sequence lengths")
        if not np.all(a["conditions"][a["labels"][a["controls"]]]=="ctrl"):
            raise ValueError("Invalid control panel")
        folds = []
        for f in range(1,6):
            keys,_,order,n,v = rows(dataset,f)
            if not np.array_equal(keys,a["conditions"]):
                raise ValueError("Classifier and output labels differ")
            train,valid,lab,nclasses = inputs(a,f)
            if nclasses!=n or np.any(lab[np.isin(a["labels"],order[n:])]>=0):
                raise ValueError("Outer validation or test leak")
            folds.append(dict(fold=f,training_classes=nclasses,training_cells=len(train),
                              validation_cells=len(valid),reserved_cells=len(a[f"holdout_{f}"]),
                              validation_pairs=v,test_pairs=len(order)-n-v,
                              train_ctrl_overlap=len(np.intersect1d(a["controls"],train)),
                              updates=math.ceil(len(train)/BATCH)*EPOCHS))
        info[dataset] = dict(processed=lengths(sizes[eligible]),controls=len(a["controls"]),
                             n_conditions=len(a["conditions"]),folds=folds,
                             paired_steps=2*sum(k["updates"] for k in folds))
        if dataset=="norman":
            info[dataset]["mapping"] = read_json(META)["mapping"]
        del a
    return dict(scope="Input and schedule audit only. Excludes all performance claims.",
                arms=ARMS,seed=SEED,epochs=EPOCHS,batch=BATCH,datasets=info,
                total_steps=sum(r["paired_steps"] for r in info.values()))


def check(records, dataset, arm, metadata):
    from src.geneformer_trial import REV
    all_pairs = []
    by_method = {}
    expected = metadata["datasets"][dataset]["folds"]
    if len(records)!=len(expected):
        raise ValueError("Incomplete folds")
    for record,target in zip(records,expected):
        f = target["fold"]
        d = record["spec"]
        result = record["scores"]
        keys,_,order,n,v = rows(dataset,f)
        if (d["arm"]!=arm or d["fold"]!=f or d["steps"]!=target["updates"] or
            d["dataset"]!=dataset or d["revision"]!=REV or d["seed"]!=SEED
            or d["epochs"]!=EPOCHS or d["batch"]!=BATCH or len(record["history"])!=EPOCHS
            or result["dataset"]!=dataset or result["fold"]!=f
            or result["pairs"]!=list(keys[order[n+v:]])):
            raise ValueError("Mismatched or partial fit")
        for key,z in result["losses"].items():
            if len(z)!=len(result["pairs"]) or not np.isclose(np.mean(z),result["loss"][key]):
                raise ValueError("Bad pair losses")
            by_method.setdefault(key,[]).extend(z)
        all_pairs.extend(result["pairs"])
    if dataset!="norman" and len(set(all_pairs))!=len(all_pairs):
        raise ValueError("Test assignment reused")
    return dict(n_pairs=len(set(all_pairs)),mean_loss={k:np.mean(x) for k,x in by_method.items()},
                equal_pair={k:np.mean([np.mean(np.asarray(x)[np.array(all_pairs)==p])
                              for p in sorted(set(all_pairs))]) for k,x in by_method.items()})


def completed(metadata):
    out = {}
    for ds in DATASETS:
        data = {arm:[read_json(OUT/f"tuned-{ds}-{i}-{arm}"/"result.json")
                         for i in range(1,6)] for arm in ARMS}
        for p,r in zip(*data.values()):
            if ({k:v for k,v in p["spec"].items() if k!="arm"} !=
                   {k:v for k,v in r["spec"].items() if k!="arm"}):
                raise ValueError("Unmatched fit settings")
        scores = {a:check(data[a],ds,a,metadata) for a in ARMS}
        delta = {k:scores["pretrained"]["mean_loss"][k]-scores["random"]["mean_loss"][k]
                 for k in scores["pretrained"]["mean_loss"]}
        out[ds] = dict(arms=scores,pretrained_minus_random=delta,records=data)
    return dict(scope="Full-budget reconstructions. Negative differences favor pretraining.",datasets=out)


if __name__=="__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--completed",action="store_true")
    args = p.parse_args()
    meta = inventory()
    if args.completed:
        atomic(RESULTS/"module11_full_training.json",completed(meta))
    else:
        atomic(RESULTS/"module11_inputs.json",meta)
        print({k:v["paired_steps"] for k,v in meta["datasets"].items()},meta["total_steps"])
