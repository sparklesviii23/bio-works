"""Simulated identifiability and transfer checks. No clinical disease classifications."""

from itertools import combinations
import numpy as np
from scipy.stats import rankdata
from common import anchors, V, write, data


def errors():
    # Changes across two visits, in percentage units except standardized EEG, ratio and network scores.
    n = {
        k: float(np.hypot(V[k], anchors.loc[k, "error"]) * np.sqrt(2))
        for k in ["nfl", "gfap", "ptau"]
    }
    return dict(
        n,
        iso=V["iso"] * np.sqrt(2),
        ndi=V["ndi"] * np.sqrt(2),
        sv=V["sv2a"],
        ratio=0.85,
        eeg=0.95,
        fc=0.8,
    )


# F water, G plaque/glia, S synapse, N other neural injury. Total shrinkage is held fixed.
# B: D density, E excess, Y synaptic stress, C coarse connectivity, M item-specific information.
MAPS = {
    "A": {
        "dMRI": {"iso": [6, 0, -1, -1], "ndi": [0.15, 0, 0.9, 0.45]},
        "PET": {"sv": [0, 0, 9, 0]},
        "NfL": {"nfl": [0, 0, 0, 17]},
        "ratio": {"ratio": [0, 0.2, 0.9, 0.3]},
        "GFAP": {"gfap": [0, 9, 0, 1]},
    },
    "B": {
        "PET": {"sv": [9, 0, 0, 0, 0]},
        "EEG": {"eeg": [0, 1, 0, 0, 0]},
        "ratio": {"ratio": [0, 0, 1, 0, 0]},
        "FC": {"fc": [0, 0, 0, 1, 0]},
    },
}


def panels(task):
    keys = list(MAPS[task])
    for n in range(1, len(keys) + 1):
        for subset in combinations(keys, n):
            yield subset


def rank_test():
    rows = []
    for task in MAPS:
        for panel in panels(task):
            A = np.array([v for key in panel for v in MAPS[task][key].values()], float)
            target = [0, 0, 1, 1] if task == "A" else [0, 0, 0, 0, 1]
            if task == "A":
                A = np.vstack((np.ones(4), A))
            rank = np.linalg.matrix_rank(A)
            er = np.linalg.norm(target - np.asarray(target) @ np.linalg.pinv(A) @ A)
            rows.append(
                dict(
                    task=task,
                    panel="+".join(panel),
                    size=len(panel),
                    rank=rank,
                    target_error=er,
                    identified=er < 1e-8,
                )
            )
    return write("rank", rows)


def draw(task, scenario, n, seed):
    """Balanced case–control draws. All features share latent variability across panels."""
    g = np.random.default_rng(seed)
    y = np.tile([0, 1], n // 2)
    # In twins a separate nuisance state substitutes for the true classes on every measurement.
    pos = y.copy() if scenario != "twins" else g.integers(2, size=n)
    if task == "A":
        neural = pos * g.uniform(0.22, 0.85, n)
        syn = neural * g.uniform(0.20, 0.90, n)
        water = (1 - neural) * g.uniform(0.20, 0.94, n)
        latent = np.c_[water, 1 - neural - water, syn, neural - syn]
    else:
        z = pos - 0.5
        # Class 1 is erased. Density and coarse redundancy are associated with it by construction.
        latent = g.normal(size=(n, 5)) * 0.46
        latent += np.outer(z, [0.76, 0.36, 0.78, -0.92, -1.0])
        if scenario == "reverse":
            latent[:, 3] += 1.7 * z
        latent[:, -1] = 0.5 - y
    nuisance = g.normal(size=n)
    x = {}
    for measures in MAPS[task].values():
        for key, row in measures.items():
            value = latent @ row
            if scenario == "weak":
                value *= 0.35
            if scenario == "reverse" and task == "A" and key in ("iso", "ndi"):
                value += pos * (4 if key == "iso" else -0.6)
            sd = errors()[key] * (2 if scenario == "noisy" else 1)
            value += sd * (0.35 * nuisance + np.sqrt(1 - 0.35**2) * g.normal(size=n))
            if scenario == "occupancy" and key == "sv":
                value += g.binomial(1, 0.4, n) * 22
            x[key] = value
    if scenario == "shuffled":
        g.shuffle(y)
    return y, x


def auc(y, v):
    n = y.sum()
    return float((rankdata(v)[y == 1].sum() - n * (n + 1) / 2) / (n * (len(y) - n)))


def evaluate():
    rank_test()
    rows = []
    curves = []
    development = {}
    write(
        "noise",
        [
            dict(
                marker=k,
                paired_sd=x,
                origin="assumption" if k in ["ratio", "eeg", "fc"] else "transferred",
            )
            for k, x in errors().items()
        ],
    )
    for task in MAPS:
        scenarios = ["reference", "weak", "noisy", "occupancy", "reverse", "twins", "shuffled"]
        cases = {s: draw(task, s, 12000, 3410 + i) for i, s in enumerate(scenarios)}
        train = draw(task, "reference", 12000, 5900)
        validation = draw(task, "reference", 8000, 9023)
        for subset in panels(task):
            panel = "+".join(subset)
            names = [k for m in subset for k in MAPS[task][m]]

            def design(pair):
                y, x = pair
                return y, np.column_stack([x[k] for k in names])

            y, X = design(train)
            delta = X[y == 1].mean(0) - X[y == 0].mean(0)
            W = np.linalg.solve(
                (np.atleast_2d(np.cov(X[y == 1].T)) + np.atleast_2d(np.cov(X[y == 0].T))) / 2, delta
            )
            y, X = design(validation)
            cut = np.quantile(X[y == 0] @ W, 0.90)
            development[task, panel] = auc(y, X @ W)
            for s, pair in cases.items():
                y, X = design(pair)
                v = X @ W
                # Disjoint blocks estimate Monte Carlo variation conditional on trained weights.
                a = auc(y, v)
                se = np.std(
                    [auc(yy, vv) for yy, vv in zip(np.split(y, 12), np.split(v, 12))], ddof=1
                ) / np.sqrt(12)
                rows.append(
                    dict(
                        task=task,
                        panel=panel,
                        size=len(subset),
                        scenario=s,
                        n=len(y),
                        auc=a,
                        mc_se=se,
                        cut=cut,
                        tpr=(v[y == 1] >= cut).mean(),
                        fpr=(v[y == 0] >= cut).mean(),
                    )
                )
                if s in ("reference", "twins") and len(subset) <= 3:
                    neg = np.sort(v[y == 0])
                    pos = np.sort(v[y == 1])
                    for q in np.linspace(0, 1, 51):
                        t = np.quantile(neg, 1 - q)
                        curves.append(
                            dict(
                                task=task,
                                panel=panel,
                                scenario=s,
                                fpr=q,
                                tpr=1 - np.searchsorted(pos, t) / len(pos),
                            )
                        )
    d = write("roc", rows)
    write("curves", curves)
    # Choose the best pair/triple using independent development draws. No test-set tuning.
    selected = []
    for task in MAPS:
        for size in (1, 2, 3, 4):
            scores = {
                name: score
                for (t, name), score in development.items()
                if t == task and name.count("+") + 1 == size
            }
            name = max(scores, key=scores.get)
            selected.append(
                d[(d.task == task) & (d.panel == name)].assign(development_auc=scores[name])
            )
    import pandas as pd

    write("chosen", pd.concat(selected))
    vol = []
    for r in data("volume").dropna(subset=["excess_loss"]).itertuples():
        for frac in [0, 0.5, 1]:
            vol.append(
                dict(
                    drug=r.drug,
                    study=r.study,
                    visit=r.visit,
                    unit=r.unit,
                    observed=r.excess_loss,
                    neural_fraction=frac,
                    fluid=0.65 * (1 - frac) * r.excess_loss,
                    glia_plaque=0.35 * (1 - frac) * r.excess_loss,
                    synaptic=0.7 * frac * r.excess_loss,
                    other_neural=0.3 * frac * r.excess_loss,
                )
            )
    write("volume_twins", vol)


if __name__ == "__main__":
    evaluate()
