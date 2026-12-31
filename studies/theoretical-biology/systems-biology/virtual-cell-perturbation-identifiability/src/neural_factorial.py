"""Paired flag-visibility × cell-loss experiment in a reduced Norman network.

Run python -m src.neural_factorial PATH_TO_NORMAN_H5AD. This is a mechanism
test in a new small model, never a fine-tune or rerun of archived encoders.
"""
import math
from pathlib import Path

import numpy as np
from scipy.sparse import csr_matrix

from src.common import RESULTS, sha256_file, write_json
from src.objective_audit import fourth_shift
from src.prepare_readouts import BUNDLE, N, V

ARMS = ("masked_l2", "retained_l2", "masked_l4", "retained_l4")
SEEDS = (31, 47, 83)
EPOCHS, HIDDEN, BATCH, GROUPS, LR = 15, 32, 64, 8, 0.003
UNIVERSE, KEEP = 19264, 1536
OUTPUT = RESULTS / "module10_factorial.json"


def dataset(path):
    """Match the H5AD condition codes and panel to the published profiles."""
    import h5py
    with np.load(BUNDLE) as data:
        labels, orders = data["conditions"], data["order"]
        genes, truth = data["genes"][:1000], data["truth"][:, :1000].astype(float)
    names = sorted({g for k in labels for g in k.split("+") if g != "ctrl"})
    flags = np.array([[g in k.split("+") for g in names] for k in labels], dtype="f")
    with h5py.File(path, "r") as f:
        x = f["X"]
        gene_id = {g: j for j, g in enumerate(f["var/gene_name"].asstr()[:])}
        if len(gene_id) != UNIVERSE or x.attrs["encoding-type"] != "csr_matrix":
            raise ValueError("Expected the Norman 19,264 gene CSR matrix")
        inputs = np.array([gene_id[g] for g in names])
        outputs = np.array([gene_id[g] for g in genes])
        lut = {k: i for i, k in enumerate(labels)}
        def canonical(k):
            return "+".join(sorted(g for g in k.split("+") if g != "ctrl")) or "ctrl"
        names = f["obs/condition/categories"].asstr()[:]
        ids = np.array([lut.get(canonical(k), -1) for k in names])[f["obs/condition/codes"][:]]
        cells = np.empty((len(ids), len(outputs)), dtype="f")
        ptr = x["indptr"][:]
        for a in range(0, len(ids), 2048):
            b = min(a+2048, len(ids))
            sl = slice(ptr[a], ptr[b])
            block = csr_matrix((x["data"][sl], x["indices"][sl], ptr[a:b+1]-ptr[a]),
                               shape=(b-a, UNIVERSE))
            cells[a:b] = block[:, outputs].toarray()
    def raw_moments(i):
        y = cells[ids == i].astype(float)
        return np.stack([y.mean(0), (y*y).mean(0), (y*y*y).mean(0)])
    moments = np.stack([raw_moments(i) for i in range(len(labels))], axis=1)
    discrepancy = np.max(abs(moments[0]-truth))
    if not discrepancy < 2e-5 or flags.shape != (225, 100):
        raise ValueError("Panel alignment failed")
    return labels, orders, truth, flags, ids, cells, inputs, outputs, discrepancy, fourth_shift(moments)


def masks(rng, n, inputs, outputs):
    """One exact without-replacement draw per 64 cells, shared across arms."""
    picked = np.zeros((n, UNIVERSE), dtype=bool)
    for row in picked:
        row[rng.choice(UNIVERSE, KEEP, replace=False)] = True
    visible, panel = picked[:, inputs], picked[:, outputs]
    # Pad the variable output counts only for batched matrix products.
    counts = panel.sum(1)
    cols = np.full((n, counts.max()), -1, dtype=int)
    keep = np.arange(cols.shape[1])[None, :] < counts[:, None]
    cols[keep] = np.nonzero(panel)[1]
    return visible, cols


def sq(a):
    return np.mean(np.sum(a*a, axis=-1))


def scores(pred, truth):
    err = pred-truth
    centered = lambda a: a-a.mean(0)
    return dict(loss=sq(err), bias_sq=sq(err.mean(0)), centered_sq=sq(centered(err)),
                variance_ratio=sq(centered(pred))/sq(centered(truth)))


def train(seed, training, x, y, inputs, outputs, ctrl, lr):
    """Jointly vectorize four independent optimizers. All randomness is paired."""
    import torch
    rng = np.random.default_rng(seed)
    def parameter(shape, scale):
        raw = torch.from_numpy((rng.normal(size=shape)*scale).astype("f"))
        return torch.nn.Parameter(raw.expand(4, *shape).clone())
    w = parameter((len(inputs), HIDDEN), 0.12)
    b = parameter((1, HIDDEN), 0)
    v = parameter((len(outputs), HIDDEN+1), 0.04)
    with torch.no_grad():
        v[:, :, -1] = 0
    optimizer = torch.optim.Adam([w, b, v], lr=lr)
    # Match the empirical mean second derivative at the common control baseline.
    target = y-ctrl
    scale = 3*np.mean(np.square(target), dtype=float)
    steps = math.ceil(len(training)/(BATCH*GROUPS))
    n = math.ceil(len(training)/BATCH)
    exposed = np.zeros(3, dtype=int)
    observed = np.zeros(3, dtype=int)
    for epoch in range(EPOCHS):
        order = rng.permutation(len(training))
        visible, columns = masks(rng, n, inputs, outputs)
        for t in range(steps):
            block = slice(t*GROUPS, (t+1)*GROUPS)
            rows = order[t*GROUPS*BATCH:(t+1)*GROUPS*BATCH]
            flags, cols = visible[block], columns[block]
            m = len(cols)
            # Zero-weight padding keeps the final incomplete batch in every epoch.
            valid = np.arange(m*BATCH).reshape(m, BATCH) < len(rows)
            r = np.resize(rows, m*BATCH).reshape(m, BATCH)
            full = x[training[r]]
            masked = full*flags[:, None, :]
            is_double = (full.sum(2) == 2) & valid
            surviving = masked.sum(2).astype(int)
            weights = valid[:, :, None] & (cols[:, None, :] >= 0)
            exposed += np.bincount(surviving[is_double], minlength=3)
            observed += np.bincount(surviving[is_double],
                                    weights=weights.sum(2)[is_double], minlength=3).astype(int)
            features = torch.from_numpy(np.stack([masked, full, masked, full])).view(4, -1, x.shape[1])
            hidden = torch.tanh(features @ w + b).view(4, m, BATCH, HIDDEN)
            head = v.index_select(1, torch.from_numpy(cols.clip(0).ravel()))
            head = head.view(4, m, -1, HIDDEN+1).transpose(-1, -2)
            pred = hidden @ head[:, :, :-1] + head[:, :, -1:]
            outcome = torch.from_numpy(target[r[:, :, None], cols[:, None, :]])
            residual2 = (pred-outcome).square()
            obj = residual2[:2].sum(0)/2 + residual2[2:].square().sum(0)/(4*scale)
            loss = (obj * torch.from_numpy(weights)).sum()/weights.sum().item()
            optimizer.zero_grad(set_to_none=True)
            loss.backward()
            step = epoch*steps + t
            optimizer.param_groups[0]["lr"] = lr * (1+math.cos(math.pi*step/(EPOCHS*steps)))/2
            optimizer.step()
    with torch.no_grad():
        h = torch.tanh(torch.from_numpy(x) @ w + b)
        p = h @ v[:, :, :-1].transpose(1, 2) + v[:, None, :, -1]
    return p.numpy().astype(float)+ctrl, dict(training_cells=len(training), steps=steps*EPOCHS,
                quartic_scale=scale, double_flag_counts=exposed, double_output_counts=observed)


def evaluate(data, split, seed, lr=LR):
    labels, orders, truth, x, ids, cells, inputs, outputs, _, shift = data
    order = orders[split-1]
    tr, va, te = order[:N], order[N:N+V], order[-V:]
    if (len(set(order)) != len(labels) or not np.all(x[order[N:]].sum(1) == 2)
            or not np.all(x[tr].sum(0) > 0) or "ctrl" not in labels[tr]):
        raise ValueError("Invalid official split")
    use = np.isin(ids, tr)
    ctrl = truth[list(labels).index("ctrl")].astype("f")
    pred, checks = train(seed, ids[use], x, cells[use], inputs, outputs, ctrl, lr)
    doubles = tr[x[tr].sum(1) == 2]
    panel = ~np.isin(outputs, inputs)
    arms = {}
    for key, p in zip(ARMS, pred):
        arms[key] = dict(test=scores(p[te], truth[te]),
                         non_target=scores(p[te][:, panel], truth[te][:, panel]),
                         train=scores(p[doubles], truth[doubles]),
                         validation_loss=sq(p[va]-truth[va]))
    # Compare the paired L4 minus L2 difference with an independently defined
    # direction from the 62 observed training doubles. These offsets are never fit.
    direction = shift[doubles].mean(0)
    changes = {}
    for i, key in enumerate(("masked", "retained")):
        effect = (pred[i+2, te]-pred[i, te]).mean(0)
        changes[key] = dict(cosine=(effect @ direction)/np.sqrt(sq(effect)*sq(direction)),
                            slope=(effect @ direction)/sq(direction),
                            l4_subtract_train_shift=sq(pred[i+2, te]-direction-truth[te]))
    return dict(split=split, seed=seed, checks=checks, arms=arms, mean_change=changes)


def average(rows):
    if isinstance(rows[0], dict):
        return {k: average([r[k] for r in rows]) for k in rows[0]}
    return np.mean(rows)


def summarize(rows):
    def contrast(x):
        return dict(mean=x.mean(), positive=int((x > 0).sum()), minimum=x.min(), maximum=x.max(),
                    split_means=x.reshape(-1, 5).mean(0))
    effects = {}
    for panel in ("test", "non_target"):
        a, b, c, d = np.array([[r["arms"][arm][panel]["loss"] for arm in ARMS] for r in rows]).T
        effects[panel] = dict(mask_l2=contrast(a-b), mask_l4=contrast(c-d),
                              quartic_masked=contrast(c-a), quartic_retained=contrast(d-b),
                              interaction=contrast((c-d)-(a-b)))
    counts = np.sum([r["checks"]["double_flag_counts"] for r in rows], axis=0)
    weights = np.sum([r["checks"]["double_output_counts"] for r in rows], axis=0)
    return dict(paired_runs=len(rows), arms=average([r["arms"] for r in rows]),
                mean_change=average([r["mean_change"] for r in rows]), contrasts=effects,
                mask_probabilities_cells=counts/counts.sum(),
                mask_probabilities_supervised_outputs=weights/weights.sum())


def save_result(path, data, primary, half, twice):
    import torch

    _, orders, truth, x, ids, _, inputs, outputs, discrepancy, _ = data
    panel = ~np.isin(outputs, inputs)
    if panel.sum() != 993:
        raise ValueError("Unexpected overlap between panel and target genes")
    # Reference scores for the same splits. No information is shared with the optimizer.
    additive = []
    for order in orders:
        tr, te = order[:N], order[-V:]
        singles = tr[x[tr].sum(1) == 1]
        control, = tr[x[tr].sum(1) == 0]
        pred = truth[control] + x[te] @ x[singles].T @ (truth[singles]-truth[control])
        additive.append(sq(pred-truth[te]))
    for row in [*primary, *half, *twice]:
        for model in row["arms"].values():
            for panel_name in ("test", "train", "non_target"):
                s = model[panel_name]
                if abs(s["loss"] - s["bias_sq"] - s["centered_sq"]) > 1e-8:
                    raise ArithmeticError("Error decomposition failed")
    payload = dict(
        scope="Paired interventions in a reduced network trained from scratch on Norman cells. "
              "No archived encoder, transformer context or random control-cell input.",
        files=dict(h5ad=path.name, h5ad_sha256=sha256_file(path), readouts_sha256=sha256_file(BUNDLE)),
        software=dict(torch=str(torch.__version__), numpy=np.__version__, device="cpu", threads=1),
        cells=int((ids >= 0).sum()), max_abs_profile_error=discrepancy,
        splits=dict(train=N, validation=V, test=V, n_splits=5, seeds=SEEDS,
                    protocol="Official splits. All training cells once per epoch. Validation reported "
                             "only. No model selection, tuning, or early stopping."),
        model=dict(inputs=len(inputs), hidden=HIDDEN, outputs=len(outputs), non_targets=panel.sum(),
                   parameters=(len(inputs)+1)*HIDDEN+(HIDDEN+1)*len(outputs),
                   specification="Binary perturbation flags, tanh hidden units, linear change from "
                                 "the fixed training control mean. Both layers have biases.",
                   initialization="Independent normal weights, SD 0.12 then 0.04, zero biases."),
        optimization=dict(epochs=EPOCHS, minibatch=BATCH, groups_per_update=GROUPS, lr=LR,
                          schedule="Adam with cosine decay. One step on pooled observed entries per "
                                   "eight batches, including any smaller final group.",
                          loss="Per cell and observed output, e^2/2 or e^4/(4s), where s is three "
                               "times mean squared deviation from control across all training cells "
                               "and panel genes. Equal mean curvature at the control profile."),
        mask=dict(population=UNIVERSE, selected=KEEP, categories=["neither", "one", "both"],
                  intervention="Uniform without replacement, shared by each 64 cells. All arms use "
                               "the same initialization, cells, order, masks and supervised panel "
                               "entries. Only the masked arms remove input flags absent from the "
                               "mask. All arms see every input flag and output at inference."),
        metrics="Mean squared L2 per pair on 1,000 genes. Non-target removes all seven target genes "
                "in the panel. Bias and centered terms split errors around the per-gene mean across "
                "pairs. Variance ratio compares centered prediction energy to centered truth energy.",
        contrasts="Mask means masked minus retained, quartic means fourth minus second power. "
                  "Interaction is mask cost under quartic minus mask cost under quadratic. "
                  "Replicates and splits overlap. Counts are descriptive, not independent trials.",
        mean_change="Across-pair mean test prediction under L4 minus L2 projected on the average "
                    "empirical fourth-power shift over training doubles. The last metric subtracts "
                    "that unscaled training shift from L4 outputs before evaluating test loss.",
        additive_test_loss=np.mean(additive), summary=summarize(primary), folds=primary,
        sensitivity=dict(seed=SEEDS[0], half_lr=summarize(half), double_lr=summarize(twice)))
    write_json(OUTPUT, payload)
    return payload


def main(path: Path):
    import torch
    torch.set_num_threads(1)
    data = dataset(path)
    def run(lr, seeds):
        rows = []
        for seed in seeds:
            for split in range(1, 6):
                print(f"Norman neural factorial, lr={lr} seed={seed} split={split}", flush=True)
                rows.append(evaluate(data, split, seed, lr))
        return rows
    return save_result(path, data, run(LR, SEEDS), run(LR/2, SEEDS[:1]), run(LR*2, SEEDS[:1]))


if __name__ == "__main__":
    import sys
    main(Path(sys.argv[1]))

