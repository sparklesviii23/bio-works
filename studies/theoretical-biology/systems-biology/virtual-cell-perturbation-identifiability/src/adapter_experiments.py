"""Prediction experiments with two transparent, reduced input representations.

These are new ridge predictors, not reruns of pretrained encoders.  The shared
control background drops out of the bin contrasts under an intercept. For UCE
we score both expected token counts and samples projected to all target genes.
Run prepare_trials(vectors_dir) after the archived RDS export, then run this
module to summarize the compact per-pair results.
"""
from pathlib import Path

import h5py
import numpy as np
from scipy.stats import binom

from src.common import DATA, RESULTS, sha256_file, write_json
from src.input_audit import (H5_SHA256, PANEL_SHA256, SOURCE, PANEL, ZIP_SHA256,
                             source_data, read_cells)
from src.prepare_prediction_moments import read_vectors, MD5, PARAMS_MD5

TRIALS = DATA / "adapter_trials.npz"
OUTPUT = RESULTS / "module10_adapters.json"
N, V, REPEATS, SEED = 163, 31, 12, 82147
ARMS = ("single_only", "paired_target_diagnostic")
GRID = np.logspace(-6, 3, 19)
SAMPLES = 1024


def control_mass(f, controls):
    """Sum log1p(integer count) over all genes, before vocabulary filtering."""
    x = f["X"]
    ptr = x["indptr"][:]
    total = np.zeros(len(ptr)-1)
    for start in range(0, len(total), 2048):
        end = min(start + 2048, len(total))
        rows = controls[(controls >= start) & (controls < end)]
        if len(rows) == 0:
            continue
        p = ptr[start:end+1] - ptr[start]
        keep = np.zeros(end-start, dtype=bool)
        keep[rows-start] = True
        sizes = np.diff(p)
        z = x["data"][ptr[start]:ptr[end]][np.repeat(keep, sizes)]
        a = np.expm1(z) / 1e4
        lengths = sizes[keep]
        first = lengths.cumsum() - lengths
        reconstructed = a / np.repeat(np.minimum.reduceat(a, first), lengths)
        total[rows] = np.add.reduceat(np.log1p(reconstructed.astype(np.int64)), first)
    if np.min(total[controls]) <= 0:
        raise ValueError("Invalid control mass")
    return total


def substitutions(keys, rows, targets, arm, rng):
    """Draw replacements with the same number of uniforms in both arms."""
    if arm not in ARMS:
        raise ValueError("Unknown input arm")
    control = rng.choice(rows["ctrl"], size=100)
    idx, columns, sources = [], [], []
    for i, key in enumerate(keys):
        if key == "ctrl":
            continue
        for g in key.split("+"):
            idx.append(i)
            columns.append(targets.index(g))
            sources.append(g if arm == "single_only" else key)
    if arm == "single_only" and not set(sources).issubset(keys[:N]):
        raise ValueError("Single-source arm accessed a held-out condition")
    # Two targets for a paired diagnostic come from the same donor cell.
    # Single-only replacements draw independently for each (condition, gene).
    u = rng.random((len(idx), 100))
    choices = []
    for j, k in enumerate(sources):
        pool = rows[k]
        pick = j-1 if j and idx[j-1] == idx[j] and arm == ARMS[1] else j
        choices.append(pool[(u[pick] * len(pool)).astype(int)])
    return control, np.array(idx), np.array(columns), np.stack(choices)


def bin_features(n, bins, control, idx, cols, sources):
    """Binned changes as one-hot counts, with or without gene tags."""
    eye = np.eye(6)
    delta = eye[bins[sources, cols[:, None]]] - eye[bins[control, cols[:, None]]]
    for size in (3, 100):
        tagged = np.zeros((n, bins.shape[1], 6))
        tagged[idx, cols] = delta[:, :size].mean(1)
        yield f"hist_{size}", tagged.sum(1)
        yield f"tagged_{size}", tagged.reshape(n, -1)


def sampled_tokens(weights, totals, seed):
    """Exact marginal multinomial counts for the 100 named target genes.

    First draw the number of target tokens, then draw their identities.
    Common uniforms couple the mixed-unit and count-consistent arms, while
    each cell and condition has independent randomness.
    """
    rng = np.random.default_rng(seed)
    n, cells, genes = weights.shape
    cdf = weights.reshape(-1, genes).cumsum(axis=1)
    mass = cdf[:, -1]
    if np.any(mass <= 0) or np.any(mass > totals.ravel()):
        raise ValueError("Invalid sampling probabilities")
    p = mass / totals.ravel()
    number = binom.ppf(1-rng.random(len(p)), SAMPLES, p).astype(int)
    # Index a common uniform stream by token number within each cell,
    # preventing a changed draw count from shifting the remaining streams.
    u = rng.random((max(1, number.max()), len(p))).T
    row, col = np.where(np.arange(u.shape[1]) < number[:, None])
    cdf /= mass[:, None]
    cdf[:, -1] = 1.
    offset = 2*np.arange(len(p))
    cdf += offset[:, None]
    query = np.minimum(offset[row] + u[row, col], np.nextafter(offset[row]+1., -np.inf))
    selected = np.searchsorted(cdf.ravel(), query, side="right")
    if np.any(selected // genes != row):
        raise ArithmeticError("Sampling crossed a cell boundary")
    index = (row // cells)*genes + selected % genes
    return np.bincount(index, minlength=n*genes).reshape(n, genes)/cells


def token_features(n, log_expr, counts, mass, control, idx, cols, sources, seed):
    """Project the 1,024-token sampling distribution to all 100 target genes."""
    old = np.log1p(counts[control].astype(np.int64))
    for mode, value in (("mixed", log_expr), ("count", counts)):
        z = value[sources, cols[:, None]]
        replacement = z.astype(np.int64) if mode == "mixed" else np.rint(z).astype(np.int64)
        new = np.log1p(replacement)
        total = np.broadcast_to(mass[control], (n, len(control))).copy()
        np.add.at(total, idx, new-old[:, cols].T)
        weights = np.broadcast_to(old, (n, *old.shape)).copy()
        weights[idx, :, cols] = new
        expected = SAMPLES * (weights/total[:, :, None]).mean(1)
        yield "expected_" + mode, expected
        yield "sampled_" + mode, sampled_tokens(weights, total, seed)


def fit(x, y):
    """Ridge with intercept. Choose penalty using validation outcomes alone."""
    x = x - x[:N].mean(0)
    y = y - y[:N].mean(0)
    train = x[:N]
    gram = x @ train.T
    eig, u = np.linalg.eigh(gram[:N])
    scale = eig.sum()/N
    if scale <= 0:
        raise ValueError("No training variation")
    eig = np.maximum(eig, 0)
    proj = u.T @ y[:N]
    val = slice(N, N+V)
    q = gram[val] @ u
    # Squared validation error minus the constant norm of the outcomes.
    quadratic = (q.T @ q) * (proj @ proj.T)
    linear = np.sum((q.T @ y[val])*proj, axis=1)
    factors = 1/(eig + GRID[:, None]*scale)
    costs = ((factors @ quadratic)*factors).sum(1) - 2*factors @ linear
    chosen = GRID[costs.argmin()]
    query = gram[N+V:] @ u

    def predict(alpha):
        pred = (query/(eig + alpha)) @ proj
        return np.sum((pred - y[N+V:])**2, axis=1)

    floor = GRID >= 1e-3
    return predict, chosen, scale, GRID[floor][costs[floor].argmin()]

def trial(keys, y, cells, mass, arm, seed):
    rows, targets, z, counts, bins = cells
    subs = substitutions(keys, rows, targets, arm, np.random.default_rng(seed))
    tests = y[N+V:]
    losses = {"train_mean": np.sum((tests-y[:N].mean(0))**2, axis=1)}
    penalties = {}
    membership = np.zeros((len(keys), len(targets)))
    membership[subs[1], subs[2]] = 1.
    singles = y[[keys[:N].index(t) for t in targets]]
    ctrl = y[keys[:N].index("ctrl")]
    additive = ctrl + membership[N+V:] @ (singles-ctrl)
    losses["additive"] = np.sum((tests-additive)**2, axis=1)

    def evaluate(name, x):
        predict, ratio, scale, floored = fit(x, y)
        penalties[name] = ratio
        losses[name] = predict(ratio*scale)
        losses[name+"_fixed"] = predict(1.)
        if name.startswith("expected_"):
            # Post-hoc sensitivity to unstable near-interpolation. Preserve
            # all original draws, including outliers, in the primary score.
            penalties[name+"_floor"] = floored
            losses[name+"_floor"] = predict(floored*scale)
        if name in ("hist_3", "tagged_3"):
            # Dividing a three-cell sum by 100 multiplies all features by
            # 0.03. At fixed penalty this is equivalent to alpha/0.03^2.
            losses[name+"_diluted_fixed"] = predict(1/.03**2)

    evaluate("membership", membership)
    for name, x in bin_features(len(keys), bins, *subs):
        evaluate(name, x)
    for name, x in token_features(len(keys), z, counts, mass, *subs, seed+1):
        evaluate(name, x)
    return losses, penalties


def prepare_trials(vectors_dir):
    """Use exactly the original split labels, controls and gene panel for scoring."""
    vectors = Path(vectors_dir)
    h5, panel = source_data()
    with h5py.File(h5, "r") as f:
        alignment, *cells = read_cells(f, panel, vectors)
        mass = control_mass(f, cells[0]["ctrl"])
    results, ratios, pairs = [], [], []
    for split in range(1, 6):
        groups = [(vectors/f"split-{split}-{k}.txt").read_text().splitlines()
                  for k in ("train", "val", "test")]
        keys = sum(groups, [])
        truth = read_vectors(vectors, split, "ground_truth")
        if (list(map(len, groups)) != [N,V,V] or set(keys) != truth.keys()
                or len(set(keys)) != len(keys) or "ctrl" not in groups[0]
                or not all("+" in name for name in keys[N:])):
            raise ValueError("Unexpected partitions")
        y = np.stack([truth[k][:1000] for k in keys])
        pairs.append(groups[2])
        for draw in range(REPEATS):
            for arm in ARMS:
                loss, ratio = trial(keys, y, cells, mass, arm, SEED + 2*(100*split+draw))
                results.append(np.stack(list(loss.values())))
                ratios.append(list(ratio.values()))
        print(f"Adapter experiments completed split {split}", flush=True)
    shape = (5, REPEATS, len(ARMS))
    np.savez_compressed(TRIALS, arms=np.array(ARMS), pairs=np.array(pairs), names=np.array(list(loss)),
                        losses=np.stack(results).reshape(*shape, len(loss), V),
                        tuned=np.array(list(ratio)), ratios=np.array(ratios).reshape(*shape, len(ratio)),
                        max_mean_error=alignment["max_abs_mean_error"], seed=SEED, grid=GRID)


def summarize(names, values, pairs, selected):
    """Paired differences favor the second method when positive."""
    curves = dict(zip(names, values.transpose(2, 0, 1, 3)))
    means = {k: v.mean() for k,v in curves.items()}
    def compare(first, second):
        a = curves[first]-curves[second]
        splits = a.mean(axis=(1, 2))
        return dict(first=first, second=second, gain=a.mean(), split_gains=splits,
                    improved_splits=(splits > 0).sum(),
                    improved_draws=(a.mean(axis=2) > 0).sum(),
                    mc_se=np.sqrt(np.sum(a.mean(axis=2).var(axis=1, ddof=1)/REPEATS))/len(a))
    contrasts = {
        "gene_tags_at_3": ("hist_3", "tagged_3"),
        "gene_tags_at_100": ("hist_100", "tagged_100"),
        "controls_hist": ("hist_3", "hist_100"),
        "controls_tagged": ("tagged_3", "tagged_100"),
        "restore_scale_hist_fixed": ("hist_3_diluted_fixed", "hist_3_fixed"),
        "restore_scale_tagged_fixed": ("tagged_3_diluted_fixed", "tagged_3_fixed"),
        "conversion_expected": ("expected_mixed", "expected_count"),
        "conversion_sampled": ("sampled_mixed", "sampled_count"),
        "conversion_expected_fixed": ("expected_mixed_fixed", "expected_count_fixed"),
        "conversion_sampled_fixed": ("sampled_mixed_fixed", "sampled_count_fixed"),
        "conversion_expected_floor": ("expected_mixed_floor", "expected_count_floor"),
        "remove_sampling_mixed": ("sampled_mixed", "expected_mixed"),
        "remove_sampling_count": ("sampled_count", "expected_count"),
    }
    extreme = {}
    for key in ("expected_mixed", "expected_count"):
        scores = curves[key]
        split, draw, i = np.unravel_index(scores.argmax(), scores.shape)
        extreme[key] = dict(median_draw_loss=np.median(scores.mean(axis=2)),
                            worst_pair=str(pairs[split, i]), worst_pair_loss=scores.max(),
                            split=split+1, draw=draw+1, penalty_ratio=selected[key][split,draw])
    return dict(loss=means, contrasts={key:compare(*c) for key,c in contrasts.items()},
                expected_tail_check=extreme)


def main():
    with np.load(TRIALS, allow_pickle=False) as data:
        values, names = data["losses"], data["names"].tolist()
        if (values.shape != (5, REPEATS, len(ARMS), len(names), V)
                or data["arms"].tolist() != list(ARMS) or not np.isfinite(values).all()
                or not np.array_equal(data["grid"], GRID) or data["seed"] != SEED
                or data["max_mean_error"] > 1e-5 or not np.isin(data["ratios"], GRID).all()):
            raise ValueError("Invalid trial bundle")
        result = dict(
            scope="Reduced ridge predictors. No pretrained encoder, vocabulary filter or checkpoint replay.",
            single_only="Independent single-treatment donors for each condition and targeted gene",
            paired_target_diagnostic="Uses both targets from observed pair cells, including held-out pairs",
            scbert="Mean per-cell change in six bin counts with or without gene tags, on a proxy Panglao panel",
            uce="Target gene counts among 1,024 token draws or conditional expectations over all 19,264 genes",
            conversion="Mixed uses integer-truncated log inputs. Count uses rounded reconstructed target counts.",
            tuning="Ridge grid times training mean centered squared feature norm. Fixed uses alpha 1 in count units.",
            sensitivity="Post-hoc expected-token analysis restricts the relative penalty grid to at least 0.001",
            metric="Mean squared L2 over 1,000 genes. Positive gain favors second. MC SE covers draws only.",
            source=SOURCE, source_sha256=ZIP_SHA256, h5_sha256=H5_SHA256,
            panel=PANEL, panel_sha256=PANEL_SHA256, rds_md5=MD5, params_md5=PARAMS_MD5,
            bundle_sha256=sha256_file(TRIALS), max_mean_error=float(data["max_mean_error"]),
            seed=SEED, repeats=REPEATS, splits=5, train=N, validation=V, test=V, penalty_grid=GRID,
            arms={arm:summarize(names, values[:,:,i], data["pairs"],
                                dict(zip(data["tuned"], data["ratios"][:,:,i].transpose(2,0,1))))
                  for i,arm in enumerate(ARMS)})
    write_json(OUTPUT, result)
    return result


if __name__ == "__main__":
    main()
