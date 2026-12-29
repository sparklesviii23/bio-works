"""Associative memory experiment. Simulated bit recall has no clinical units."""

import numpy as np

from recovery_paths import load, save

N = 128
TRAIN = 48
TEST = 192
TARGET = 0.10
ITER = 5


class Memory:
    def __init__(self, seed, flip=0.20, count=11):
        rng = np.random.default_rng(seed)
        self.old = rng.choice([-1.0, 1.0], size=(N, count))
        self.new = rng.choice([-1.0, 1.0], size=(N, 4))
        self.w = self.old @ self.old.T
        self.v = self.new @ self.new.T
        np.fill_diagonal(self.w, 0)
        np.fill_diagonal(self.v, 0)
        self.i, self.j = np.triu_indices(N, k=1)
        self.rank = rng.permutation(len(self.i))
        self.neuron = rng.permutation(N)
        self.other = rng.permutation(len(self.i))
        self.cues = []
        for x in (self.old, self.new):
            t = np.tile(x, 4)
            self.cues.append((t, t * np.where(rng.random(t.shape) < flip, -1.0, 1.0)))
        self.normal = [
            self.recall(self.w, None, 0),
            self.recall(self.w + self.v, None, 1),
        ]

    def recall(self, w, dead, item):
        truth, state = self.cues[item]
        if dead is not None:
            state = state.copy()
            state[dead] = 0
        for _ in range(ITER):
            nxt = w @ state
            state = np.where(nxt == 0, state, np.sign(nxt))
            if dead is not None:
                state[dead] = 0
        return float(0.5 + 0.5 * np.mean(state * truth))

    def measure(self, mechanism, f, novel=False):
        # After the episode, try storing four additional patterns. Compare
        # each outcome to that same test in its own uninjured network.
        f = np.clip(f, 0.0, 1.0)
        w = (self.w + self.v if novel else self.w).copy()
        dead = None
        if mechanism == "tau":
            dead = self.neuron[: round(N * f)]
        else:
            ids = self.rank[: round(len(self.i) * f)]
            i, j = self.i[ids], self.j[ids]
            if mechanism in ("loss", "silent"):
                w[i, j] = 0.0
            elif mechanism in ("network", "ongoing"):
                src = self.other[ids]
                ii, jj = self.i[src], self.j[src]
                # Disordered old weights. If encoding recovered, the new
                # associative update is intact. Otherwise it too is scrambled.
                w[i, j] = self.w[ii, jj]
                if novel:
                    w[i, j] += (
                        self.v[ii, jj] if mechanism == "ongoing" else self.v[i, j]
                    )
            else:
                raise KeyError(mechanism)
            w[j, i] = w[i, j]
        return self.normal[int(novel)] - self.recall(w, dead, int(novel))


def calibrate(bank, mechanism):
    lo, hi = 0.0, 1.0
    for _ in range(11):
        f = (lo + hi) / 2
        loss = np.mean([b.measure(mechanism, f) for b in bank])
        if loss < TARGET:
            lo = f
        else:
            hi = f
    return (lo + hi) / 2


def stats(v):
    return {
        "mean": np.mean(v),
        "sd": np.std(v, ddof=1),
        "se": np.std(v, ddof=1) / np.sqrt(len(v)),
        "p05_med_p95": np.percentile(v, [5, 50, 95]),
    }


def encoding_only(seed):
    # Same circuit, independent sets of patterns learned before, during and
    # after the episode. Only the middle four receive a weaker encoding update.
    rng = np.random.default_rng(seed)
    obj = Memory(seed)
    x = rng.choice([-1.0, 1.0], size=(N, 15))
    labels = np.repeat([0, 1, 2], [7, 4, 4])
    obj.cues = []
    for group in range(3):
        truth = np.tile(x[:, labels == group], 4)
        obj.cues.append(
            (truth, truth * np.where(rng.random(truth.shape) < 0.2, -1.0, 1.0))
        )

    def accuracy(f):
        scale = np.where(labels == 1, f, 1.0)
        w = (x * scale) @ x.T
        np.fill_diagonal(w, 0)
        return np.array([obj.recall(w, None, i) for i in range(3)])

    return accuracy(1.0) - accuracy(0.50)


def run():
    train = [Memory(5000 + i) for i in range(TRAIN)]
    bank = [Memory(9000 + i) for i in range(TEST)]
    base = load("paths")["scenarios"]["single"]
    times = [12, 18, 24, 36, 60]
    fns = {
        "loss": base["structure"],
        "network": base["network"]["24"],
        "tau": base["cases"]["tau"][1],
    }
    levels = {m: calibrate(train, m) for m in fns}
    rows = {}
    for m in ["loss", "network", "tau", "ongoing", "silent"]:
        key = {"ongoing": "network", "silent": "loss"}.get(m, m)
        level = levels[key]
        old = np.array(
            [[b.measure(m, level * fns[key][t]) for b in bank] for t in times]
        )
        new = np.array([b.measure(m, level, True) for b in bank])
        rows[m] = {
            "level": level,
            "old": [stats(x) for x in old],
            "new": stats(new),
            "differential": stats(old[1] - new),
        }
    sensitivity = []
    for count, flip in [(7, 0.20), (15, 0.20), (11, 0.10), (11, 0.30)]:
        other = [Memory(19000 + i, flip, count) for i in range(96)]
        sensitivity.append(
            {
                "count": count,
                "flip": flip,
                "means": {
                    m: [
                        np.mean([b.measure(m, f, new) for b in other])
                        for new in [False, True]
                    ]
                    for m, f in levels.items()
                },
            }
        )
    encoding = np.stack([encoding_only(25000 + i) for i in range(TEST)])
    save(
        "memory",
        {
            "encoding_only": {
                k: stats(encoding[:, j])
                for j, k in enumerate(["before", "during", "after"])
            },
            "train": TRAIN,
            "test": TEST,
            "target": TARGET,
            "times": times,
            "baseline": np.mean([b.normal for b in bank], axis=0),
            "cases": rows,
            "sensitivity": sensitivity,
        },
    )


if __name__ == "__main__":
    run()
