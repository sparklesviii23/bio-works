"""Three within-person differences from the rapid channel of the D4 schedule.

Run from the project root using python -B -m contrast.check. No fitted covariance
matrices, clinical trends or participant-specific biological states enter the rule.
"""
from pathlib import Path
import io
import csv
from lab.config import publish

import numpy as np
from scipy.special import betaincinv

from lab.config import HS, NREF, SENSOR, RESIDUAL, Scenario, read_json, plan
from lab.biology import people, exposure, response
from lab.observations import panels, assemble

HERE = Path(__file__).resolve().parent
DAYS = (-28, -16, 0, 17, 25, 83, 87, 91, 94, 103, 143, 146)
FEATURES = ('depth', 'rebound', 'pulse')
BLOCK = 4096
TRAIN_SEEDS = range(41031, 41034)
TEST_SEEDS = range(99031, 99095)
LABELS = 'ABC'


def contrast_weights(days, dates, seen, intervals):
    """weights[n, feature, visit]. A missed side removes that pair only."""
    def window(indices, eligible=True):
        m = np.isin(days, indices) & seen & eligible
        count = m.sum(axis=-1, keepdims=True)
        return m / np.maximum(count, 1), count > 0

    def pair(lhs, rhs):
        return (lhs[0] - rhs[0]) * (lhs[1] & rhs[1])

    first, last = intervals
    depth = pair(window([-28, -16, 0]), window([83, 87]))
    rebound = pair(window([91, 94], (dates >= first) & (dates <= first + 5)),
                   window([17, 25]))
    pulse = pair(window([146], (dates >= last) & (dates <= last + 1)),
                 window([143], (dates < last) & (dates >= last - 4)))
    w = np.stack((depth, rebound, pulse), axis=1)
    assert np.abs(w.sum(axis=-1)).max() < 1e-12
    assert not np.any(w * (~seen[:, None, :]))
    return w


def summarize(chart, w, n):
    """Average available person-level paired contrasts in each trial of size n."""
    valid = (w > 0).any(axis=-1)
    count = valid.reshape(-1, n, len(FEATURES)).sum(axis=1)
    if np.any(count == 0):
        raise ValueError('Trial without any paired measurements for a feature')
    values = np.einsum('cnv,nfv->cnf', chart, w)
    total = values.reshape(3, -1, n, len(FEATURES)).sum(axis=2)
    return total / count[None, :, :], count


def simulate(seed, days):
    sc = Scenario()
    e = exposure(people(BLOCK, seed, sc), plan('gap90'), sc)
    view = panels(e, days, 'D4')
    marker = view[-1]
    assert marker.name == 'marker'
    schedule = e.schedule

    def event(target):
        j, = np.flatnonzero(schedule.planned == target)
        # A skipped event has no valid post-event observations.
        return np.where(schedule.skipped[j], 10**6, schedule.delivered[j])[:, None]

    w = contrast_weights(days, marker.date, marker.seen, (event(90), event(146)))
    data = []
    for h in HS:
        sample = assemble(response(e, h), view)
        # Only the noisy rapid channel is used, expressed relative to visit one.
        z = sample.noisy(SENSOR, RESIDUAL)[:, :, -(len(days)-1):]
        chart = np.concatenate((np.zeros_like(z[:, :, :1]), z), axis=2)
        result, count = summarize(chart, w, NREF)
        data.append(result)
    return np.asarray(data), count


def collect(seeds, days):
    values, counts = zip(*(simulate(seed, days) for seed in seeds))
    return np.concatenate(values, axis=2), np.concatenate(counts, axis=0)


def scores(means, centers):
    """Squared distances to the closest training prototype in each class."""
    return ((means[..., None, None, :] - centers)**2).sum(axis=-1).min(axis=-2)


def recalls(predictions, labels):
    truth = np.arange(len(labels))[:, None]
    chosen = predictions[list(labels)][:, :, list(labels)].argmin(axis=-1)
    return (chosen == truth).mean(axis=-1)


def simultaneous_lower(recalls_by_class, n_trials):
    # Bonferroni over three classes and five half-times for nominal three-way recalls.
    k = np.rint(n_trials * recalls_by_class).astype(int)
    return np.array([betaincinv(j, n_trials - j + 1, .05 / (3 * len(HS))) if j else 0
                     for j in k])


def main():
    cfg = read_json('designs')['D4']
    assert cfg['waveform'] == 'gap90' and tuple(cfg['days']) == DAYS
    assert not set(TEST_SEEDS).intersection(TRAIN_SEEDS) and NREF == 256
    days = np.asarray(DAYS)
    train, count = collect(TRAIN_SEEDS, days)
    # Pooled paired observations, not the unweighted average of trial means.
    centers = (train * count[None, None, :, :]).sum(axis=2) / count.sum(axis=0)
    # Only A depends on the response half-time under these assumptions.
    assert np.allclose(centers[:, 1:, :], centers[0, 1:, :])
    test, count = collect(TEST_SEEDS, days)
    n = test.shape[2]
    output = []
    for i, h in enumerate(HS):
        results = scores(test[i], centers)
        tri = recalls(results, (0, 1, 2))
        ac = recalls(results, (0, 2))
        # Exploratory, one-dimensional rule using only the early rebound contrast.
        one = scores(test[i, :, :, 1:2], centers[:, :, 1:2])
        one_tri = recalls(one, (0, 1, 2))
        one_ac = recalls(one, (0, 2))
        # Equal realized charts under A, B and C for an exposure-only reporter.
        # The nominal C channel is exactly that common signal when coupling=0.
        shared = results[[2, 2, 2]]
        # Hidden dynamics in the readout can also make C reproduce A.
        alias = results[[0, 1, 0]]
        common_tri = recalls(shared, (0, 1, 2)).mean()
        common_ac = recalls(shared, (0, 2)).mean()
        alias_ac = recalls(alias, (0, 2)).mean()
        assert np.isclose(common_tri, 1/3) and np.isclose(common_ac, .5)
        assert np.isclose(alias_ac, .5)
        lower = simultaneous_lower(tri, n)
        row = dict(h_days=h, N=NREF, trials_per_class=n,
                   AC_accuracy=ac.mean(), ABC_accuracy=tri.mean(),
                   recall_A=tri[0], recall_B=tri[1], recall_C=tri[2],
                   min_recall_lower95=lower.min(),
                   rebound_only_AC=one_ac.mean(), rebound_only_ABC=one_tri.mean(),
                   exposure_only_AC=common_ac, exposure_only_ABC=common_tri,
                   hidden_delay_AC=alias_ac, hidden_delay_ABC=recalls(alias, (0,1,2)).mean())
        for j, name in enumerate(FEATURES):
            row[name + '_mean_n'] = count[:, j].mean()
            for k, label in enumerate(LABELS):
                row[name + '_' + label] = centers[i,k,j]
        output.append(row)
        print(f'h={h:4.1f} days   AC={ac.mean():.6f}   ABC={tri.mean():.6f}'
              f'   recalls={tri.round(3)}   minimum lower bound={lower.min():.3f}')
    with io.StringIO(newline='') as f:
        out = csv.DictWriter(f, fieldnames=output[0], lineterminator='\n')
        out.writeheader()
        for row in output:
            out.writerow({k: f'{v:.9g}' if isinstance(v, (float, np.floating)) else v
                          for k, v in row.items()})
        publish(HERE/'check.csv',f.getvalue().encode('utf-8'))


if __name__ == '__main__':
    main()
