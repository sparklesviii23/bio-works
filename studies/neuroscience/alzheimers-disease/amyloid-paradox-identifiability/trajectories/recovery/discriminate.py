"""Blind classification under assumed observation noise and mechanism errors."""

import numpy as np

from recovery_paths import load, save

SCHEDULES = {
    "two": [18, 36],
    "late": [18, 36, 60],
    "recovery": [12, 15, 18, 24, 36],
    "extended": [12, 15, 18, 24, 36, 60],
    "later_five": [18, 24, 30, 36, 42],
    "early_three": [12, 18, 60],
}
REPS = 300


def closest(y, templates, rng):
    # Optimize one arbitrary nonnegative scale for each trajectory, no intercept
    # because scores represent differences from a common baseline.
    def projection(t):
        t = t / np.linalg.norm(t, axis=1, keepdims=True)
        return np.maximum(0, (y @ t.T).max(1))

    scores = np.column_stack([projection(t) for t in templates])
    wins = np.isclose(scores, scores.max(1, keepdims=True), rtol=0.0, atol=1e-12)
    return (wins * rng.random(wins.shape)).argmax(1)


def trial(z, times, sd, reps=REPS, seed=9617):
    rng = np.random.default_rng(seed)
    t = np.array(times)
    tau = np.array(z["tau_by_draw"])[:, t]
    n = len(tau)
    # Additional truth classes deliberately violate the three fitted templates.
    extra = np.array(z["delayed"][1])[t]
    net_grid = 2 ** ((18 - t)[None, :] / np.geomspace(6, 240, 20)[:, None])
    result = np.zeros((6, 3))
    for j in range(n):
        bank = [np.ones((1, len(t))), net_grid, np.delete(tau, j, axis=0)]
        h = np.exp(rng.uniform(np.log(6), np.log(240), (reps, 1)))
        true_net = 2 ** ((18 - t) / h)
        slow = 2 ** ((18 - t) / 480.0)
        hybrid = 0.5 + 0.5 * tau[j]
        truth = [np.ones(len(t)), true_net, tau[j], extra, slow, hybrid]
        for k, signal in enumerate(truth):
            y = signal + rng.normal(0, sd, (reps, len(t)))
            yhat = closest(y, bank, rng)
            result[k] += np.bincount(yhat, minlength=3)
    cm = result / (n * reps)
    return {"matrix": cm, "mean_accuracy": np.trace(cm[:3]) / 3}


def run():
    z = load("paths")["scenarios"]["single"]
    data = {}
    for key, times in SCHEDULES.items():
        data[key] = {
            str(s): trial(z, times, s) for s in [0.05, 0.1, 0.25, 0.5, 1.0, 3.0]
        }
    save(
        "discrimination",
        {
            "rows": [
                "loss",
                "network",
                "tau",
                "delayed_loss",
                "slow_network",
                "mixture",
            ],
            "columns": ["loss", "network", "tau"],
            "schedules": SCHEDULES,
            "per_class": REPS * len(z["tau_by_draw"]),
            "results": data,
        },
    )


if __name__ == "__main__":
    run()
