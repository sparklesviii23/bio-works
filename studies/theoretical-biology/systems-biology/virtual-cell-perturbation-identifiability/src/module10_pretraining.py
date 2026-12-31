"""Estimate the effect of replacing all Geneformer weights under a fixed training budget."""
import numpy as np

from src.common import DATA, RESULTS, read_json, write_json, sha256_file
from src.decoder_diagnostics import GRID
from src.geneformer_trial import DIR, REV, HASHES, SEEDS, TRAIN_LEN, EPOCHS, CELLS, BATCH, LR
from src.module9_readout_interventions import center, make_design, sq
from src.prepare_readouts import BUNDLE, N, V

PATHS = DATA/"norman_pretraining_paths.npz"
MANIFEST = DATA/"norman_pretraining_sources.json"
RESULT = RESULTS/"module10_pretraining.json"
REGIMES = {"tuned_128":("pretrained","random"), "frozen_128":("pretrained","random","permuted"),
           "frozen_512":("pretrained","random","permuted")}
# The zero control feature may dominate the trace. Keep the primary grid fixed.
# Include a separate sensitivity grid extending only the low end.
WIDE = np.r_[np.logspace(-9,-3,25)[:-1],GRID]
FIRST = len(WIDE)-len(GRID)


def features_path(features):
    centered = features-features[:N].mean(0)
    k = centered @ centered[:N].T
    trace = np.trace(k[:N])
    if not np.isfinite(trace) or trace <= 0:
        raise ArithmeticError("Empty kernel")
    k *= N/trace
    e, u = np.linalg.eigh(k[:N])
    w = ((k[N:] @ u)[None,:,:]/(np.maximum(e,0)[None,None,:]+WIDE[:,None,None])) @ u.T
    return w+1/N


def path_rows(keys, obs, features):
    """Validation and test scores for every prespecified regularization value."""
    train, held = obs[:N], obs[N:]
    ctrl, _, _, base, _, _ = make_design(keys,train)
    delta = center((held[-V:]-ctrl).T).T
    truth_spread = sq(center(held[-V:])).sum()
    table = []
    for z in features:
        if np.count_nonzero(z[keys=="ctrl"]):
            raise ValueError("This experiment uses the zero control embedding")
        weights = features_path(z)
        for offset in (np.zeros_like(base),base):
            # Score training-label mappings; never fit a coefficient on test data.
            prediction = weights @ (train-offset[:N]) + offset[N:]
            loss = np.sum((prediction-held)**2,axis=2)
            test = prediction[:,-V:]
            dev = test-ctrl
            dev -= dev.mean(2,keepdims=True)
            corr = np.mean(np.sum(dev*delta,2)/np.sqrt(np.sum(dev*dev,2)*sq(delta)),axis=1)
            spread = np.sum((test-test.mean(1,keepdims=True))**2,axis=(1,2))/truth_spread
            table.append(np.column_stack([loss[:,:V].mean(1),loss[:,V:].mean(1),
                                          np.sqrt(loss[:,V:]).mean(1),corr,spread,loss[:,V:]]))
    return np.stack(table)


def pack(regimes=REGIMES, seeds=SEEDS):
    """Reduce unversioned checkpoint outputs to validation/test paths for audit."""
    import torch, transformers
    from src.input_audit import H5_SHA256
    arrays = {}
    with np.load(BUNDLE) as b:
        orders, names, obs = b["order"], b["conditions"], b["truth"][:,:1000].astype(float)
    hist = []
    for regime, arms in regimes.items():
        group, length = regime.split("_")
        records = []
        for seed in seeds:
            for i, order in enumerate(orders):
                for arm in arms:
                    tag = f"-{i}" if group=="tuned" else ""
                    with np.load(DIR/f"{group}-{length}-{seed}{tag}-{arm}.npz") as r:
                        rows = path_rows(names[order],obs[order],r["x"][:,order])
                        records.append(rows)
                        if group=="tuned":
                            hist.append(r["history"])
        arrays[regime] = np.stack(records).reshape(len(seeds),5,len(arms),4,len(WIDE),5+V)
    arrays.update(pairs=names[orders[:,-V:]], penalties=WIDE, seeds=seeds,
                  training=np.array(hist).reshape(len(seeds),5,2,EPOCHS,2))
    if not all(np.isfinite(v).all() for k,v in arrays.items() if k!="pairs"):
        raise ValueError("Nonfinite trial scores")
    np.savez_compressed(PATHS,**arrays)
    write_json(MANIFEST,dict(sha256=sha256_file(PATHS), h5ad_sha256=H5_SHA256,
                             readout_sha256=sha256_file(BUNDLE), source_revision=REV, files=HASHES,
                             torch=str(torch.__version__), transformers=transformers.__version__,
                             device="mps" if torch.backends.mps.is_available() else
                             ("cuda" if torch.cuda.is_available() else "cpu"), regimes=regimes,
                             train_len=TRAIN_LEN, batch=BATCH, lr=LR, cells_per_condition=CELLS,
                             dimensions="seed, split, arm, readout, penalty, score",
                             training="seed, split, arm, epoch, online cross-entropy and accuracy",
                             columns=["validation_mse","test_squared_l2","test_l2","pearson_change",
                                      "variance_ratio","31 per-pair test squared L2 values"],
                             seeds=seeds, epochs=EPOCHS,
                             readouts=["cls_full","cls_calibrated","target_full","target_calibrated"]))


def pick(table, start=FIRST, common=False):
    """First column is the only selection criterion. Axes are seed, split, arm, penalty, metric."""
    validation = table[...,start:,0]
    if common:
        # A common setting for pretrained and random, excluding the permutation arm.
        validation = np.broadcast_to(validation[:,:,:2].mean(2,keepdims=True),validation.shape)
    idx = np.argmin(validation,axis=3)+start
    return np.take_along_axis(table,idx[...,None,None],axis=3).squeeze(3), WIDE[idx]


def pair_means(rows, pairs):
    flat = pairs.ravel()
    return np.array([rows.mean(0).ravel()[flat==k].mean() for k in np.unique(flat)])


def summarize(table, arms, pairs):
    chosen, penalties = pick(table)
    common, _ = pick(table,common=True)
    wider, high_res = pick(table,start=0)
    scores = {}
    for i, arm in enumerate(arms):
        values = chosen[:,:,i]
        individual = values[...,5:]
        if not np.allclose(individual.mean(-1),values[...,1]):
            raise ValueError("Mismatched test means")
        scores[arm] = dict(loss=values[...,1].mean(), split_loss=values[...,1].mean(0),
                           seed_loss=values[...,1].mean(1), trials=values[...,1],
                           mean_l2=values[...,2].mean(), pearson=values[...,3].mean(),
                           variance_ratio=values[...,4].mean(), equal_pair=pair_means(individual,pairs).mean(),
                           common_loss=common[:,:,i,1].mean(), extended_loss=wider[:,:,i,1].mean(),
                           penalties=penalties[:,:,i], extended_penalties=high_res[:,:,i],
                           n_at_grid_floor=(penalties[:,:,i]==GRID[0]).sum())
    comparisons = {}
    for j in range(1,len(arms)):
        delta = chosen[:,:,0,1]-chosen[:,:,j,1]
        grouped = pair_means(chosen[:,:,0,5:]-chosen[:,:,j,5:],pairs)
        comparisons[arms[j]] = dict(pretrained_minus_control=delta.mean(), by_split=delta.mean(0),
                by_seed=delta.mean(1), pretrained_lower_runs=(delta<0).sum(),
                pretrained_lower_splits=(delta.mean(0)<0).sum(), pretrained_lower_pairs=(grouped<0).sum(),
                equal_pair_difference=grouped.mean(),
                common_difference=(common[:,:,0,1]-common[:,:,j,1]).mean(),
                extended_difference=(wider[:,:,0,1]-wider[:,:,j,1]).mean())
    return dict(arms=scores,comparisons=comparisons)


def main():
    source = read_json(MANIFEST)
    if sha256_file(PATHS)!=source["sha256"] or sha256_file(BUNDLE)!=source["readout_sha256"]:
        raise ValueError("Trial archive mismatch")
    with np.load(PATHS) as d, np.load(BUNDLE) as b:
        if (not np.array_equal(d["penalties"],WIDE) or not np.array_equal(d["seeds"],SEEDS)
                or not np.array_equal(d["pairs"],b["conditions"][b["order"][:,-V:]])):
            raise ValueError("Trial settings or pair order changed")
        history = d["training"]
        out = dict(primary="tuned_128 / cls_full", scope="Reduced condition classification and frozen "
                   "inference. The 12-layer backbone is the historical public release. The original "
                   "classification checkpoints are unavailable. Splits and seeds reuse pairs.",
                   metric="Mean squared L2 across 31 test pairs. Negative difference favors pretrained.",
                   selection="Separate validation choices. Common penalty minimizes average validation "
                   "loss of the pretrained and initialized models. Extension changes the low endpoint.",
                   penalty_grid=GRID, extended_grid=WIDE, distinct_pairs=len(np.unique(d["pairs"])),
                   online_training={k:dict(loss=h[...,0].mean((0,1)),accuracy=h[...,1].mean((0,1)))
                                    for k,h in zip(REGIMES["tuned_128"],history.transpose(2,0,1,3,4))})
        for regime,arms in REGIMES.items():
            table = d[regime]
            if table.shape!=(len(SEEDS),5,len(arms),4,len(WIDE),5+V):
                raise ValueError("Trial table incomplete")
            out[regime]={tag:summarize(table[:,:,:,j],arms,d["pairs"])
                         for j,tag in enumerate(source["readouts"])}
    write_json(RESULT,out)


if __name__=="__main__":
    main()
