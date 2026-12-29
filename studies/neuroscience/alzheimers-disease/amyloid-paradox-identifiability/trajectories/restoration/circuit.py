"""Partial-cue recall in a sparse signed associative memory. All scales are synthetic."""

from dataclasses import dataclass

import numpy as np

N = 128
E = 3840
P = 11
A, B = np.triu_indices(N, 1)
STEPS = 5


def matrix(values):
    w = np.zeros((N, N))
    w[A, B] = w[B, A] = values
    return w


def scores(x):
    return (x @ x.T)[A, B]


def predict(survivors, observed, load, rank=None, steps=12):
    """Complete an approximately low-rank Gram matrix from surviving entries only.
    No access to pre-damage mask, patterns, undamaged weights or test cues.
    """
    if not survivors.any():
        return np.zeros(len(A))
    known = matrix(survivors).astype(bool)
    np.fill_diagonal(known, True)
    work = matrix(np.where(survivors, observed, 0))
    np.fill_diagonal(work, load)
    r = load if rank is None else rank
    for _ in range(steps):
        d, q = np.linalg.eigh(work)
        v = q[:, -r:]
        gram = (v * d[-r:].clip(min=0)) @ v.T
        work = np.where(known, work, gram)
    # Avoid numerical activation of isolated units, which have no evidence.
    barren = known.sum(axis=1) == 1
    work[barren, :] = work[:, barren] = 0.0
    work[np.abs(work) < 1e-10] = 0.0
    return work[A, B]


@dataclass
class Probe:
    truth: np.ndarray
    cue: np.ndarray

    @classmethod
    def draw(cls, rng, items, fraction=0.5):
        truth = np.tile(items, 3)
        idx = np.argsort(rng.random(truth.shape), axis=0)
        cue = np.zeros_like(truth)
        np.put_along_axis(cue, idx[: round(N * fraction)], 1, axis=0)
        return cls(truth, cue.astype(bool))

    def retrieve(self, w):
        """Hold cue fixed. Only unseen components count. Abstentions get half credit."""
        start = np.where(self.cue, self.truth, 0.0)
        state = start
        for _ in range(STEPS):
            field = w @ state
            state = np.where(
                self.cue, start, np.where(field == 0, state, np.sign(field))
            )
        return state

    def test(self, w):
        state = self.retrieve(w)
        unknown = ~self.cue
        score = 0.5 + 0.5 * np.sum(self.truth * state * unknown, axis=0) / unknown.sum(
            axis=0
        )
        return score


class Circuit:
    def __init__(self, seed, load=P, cue=0.5):
        rng = np.random.default_rng(seed)
        self.load = load
        self.old = rng.choice([-1.0, 1.0], size=(N, load))
        self.new = rng.choice([-1.0, 1.0], size=(N, 4))
        self.signal = scores(self.old)
        self.novel = scores(self.new)
        self.probe = Probe.draw(rng, self.old, cue)
        self.fresh = Probe.draw(rng, self.new, cue)
        self.order = rng.permutation(len(A))
        self.base = self.order[:E]
        self.other = self.order[E:]
        self.initial = np.zeros(len(A), bool)
        self.initial[self.base] = True
        self.blind = 2.0 * rng.binomial(load, 0.5, len(A)) - load
        self.key = rng.random(len(A))
        self.shuffle = rng.random(len(A))
        self.loss_key = rng.random(len(A))

    def lesion(self, loss=0.5, mode="uniform"):
        order = self.base
        if mode == "strong":
            order = order[
                np.argsort(-np.abs(self.signal[order]) + self.loss_key[order])
            ]
        elif mode == "area":
            # Remove preferentially from the same subset of units.
            order = order[
                np.argsort(np.minimum(A[order], B[order]) + self.loss_key[order])
            ]
        elif mode != "uniform":
            raise ValueError(mode)
        self.lost = order[: round(E * loss)].copy()
        self.lost = self.lost[np.argsort(self.loss_key[self.lost])]
        self.survive = self.initial.copy()
        self.survive[self.lost] = False
        self.observed = self.signal * self.survive
        return self

    def fill(self, partners=1.0, growth=1.0):
        """Partners = None selects uniformly from all unoccupied pairs."""
        m = round((E - int(self.survive.sum())) * growth)
        if partners is None:
            unoccupied = np.flatnonzero(~self.survive)
            idx = unoccupied[np.argsort(self.key[unoccupied])[:m]]
        else:
            k = round(partners * m)
            idx = np.concatenate((self.lost[:k], self.other[: m - k]))
        mask = self.survive.copy()
        mask[idx] = True
        return idx, mask

    def repair(self, idx, rule, estimate=None, fidelity=1.0):
        w = self.observed.copy()
        if rule == "blind":
            w[idx] = self.blind[idx]
        elif rule in ("infer", "shuffle"):
            v = estimate[idx]
            if rule == "shuffle":
                v = v[np.argsort(self.shuffle[idx])]
            w[idx] = v
        elif rule == "template":
            # Oracle, with controlled substitution at independent sites.
            ordered = idx[np.argsort(self.shuffle[idx])]
            correct = ordered[: round(len(idx) * fidelity)]
            w[idx] = self.blind[idx]
            w[correct] = self.signal[correct]
        elif rule == "permuted":
            w[idx] = self.signal[idx[np.argsort(self.shuffle[idx])]]
        elif rule != "silent":
            raise ValueError(rule)
        return w
