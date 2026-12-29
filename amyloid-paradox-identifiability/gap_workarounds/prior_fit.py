"""Refit the original B1 generator with deterministic stopping and two-arm restart.
Adapted step and rates from trajectories/flicker_to_pruning/model.py, in monthly units.
"""

from itertools import product
import numpy as np
from dynamics import H, HALF, OFF, CLIN, data, drive, group_cost, schedule, save


def step(A, R, on, off, cut, background, dt):
    # Stable exponential of the transient two-state generator from the original study.
    s = on + off + cut
    diff = np.sqrt((on - cut) ** 2 + off * (off + 2 * (on + cut)))
    fast = (s + diff) * 0.5
    slow = on * cut / np.where(fast == 0, 1, fast)
    w = np.exp(-(slow + background) * dt)
    c = -np.expm1(-diff * dt) / np.where(diff == 0, 1, diff)
    c = np.where(diff == 0, dt, c)
    return w * (A + c * ((slow - on) * A + off * R)), w * (
        R + c * (on * A + (slow - off - cut) * R)
    )


def path(rise, fall, x, f, hours, amp, stop, restart, end, dt=0.125, growth=0.14):
    # Record every three months. Inf marks a change which never occurs.
    g = growth / 12
    j = H * f
    off = np.log(2) * 365.25 * 2 / hours
    cut = j / x
    tau = H * (1 - f) * 0.28 / np.expm1(0.28)
    A, R = 1 - x, x
    states = {}
    rate = np.log(2) / rise
    for i in range(round(end / dt)):
        t = dt * (i + 0.5)
        u = -np.expm1(-rate * min(t, stop)) * np.exp(
            -np.log(2) / fall * max(0, min(t, restart) - stop)
        )
        if t >= restart:
            u = 1 - (1 - u) * np.exp(-rate * (t - restart))
        rem = 1 - amp * u
        on = j * rem + off * x * rem / (1 - x * rem)
        A, R = step(A, R, on, off, cut, tau * np.exp(g * t), dt)
        time = (i + 1) * dt
        if time % 3 == 0:
            states[time] = (A, R)
    return states


def generate(dt):
    q = data()
    k = q[(q.family != "bace") & q.endpoint.isin(CLIN)]
    m = q[(q.family != "bace") & ~q.endpoint.isin(CLIN)]
    b = q[q.family == "bace"]
    on, off = np.array(list(product(HALF, OFF))).T
    serum = drive(schedule(m), on[:, None], off[:, None])
    ac = group_cost(m, serum[1] - serum[2])[0]
    control = drive(schedule(b), on[:, None], off[:, None])
    bc = group_cost(b, -control[1] * np.exp(-H * control[0]))[0].min()
    index, x, f, hours, amp = np.array(
        list(
            product(
                range(len(on)),
                [0.0005, 0.002, 0.01, 0.04, 0.08],
                [0.35, 0.65, 0.95],
                [1, 24],
                [0.3, 0.6, 0.9],
            )
        )
    ).T
    index = index.astype(int)
    rise, fall = on[index], off[index]
    args = (rise, fall, x, f, hours, amp)
    # After restart, both arms tend to the same target, including any persisting difference.
    T = path(*args, 18, 42, 60, dt)
    C = path(*args, 0, 42, 60, dt)
    D = path(*args, 12, np.inf, 36, dt)
    month = np.rint(sum(schedule(k))).astype(int)
    X = np.stack(
        [(D if s == "TB2_early" else T)[t][0] - C[t][0] for s, t in zip(k.study, month)], axis=1
    )
    ext = (k.study == "TB2_early").values
    clinical = group_cost(k, X)[0]
    alt = group_cost(k[~ext], X[:, ~ext])[0]
    shares = {}
    for t in (6, 18):
        A, R = T[t]
        a, r = C[t]
        shares[t] = ((A + R) * (r / (a + r) - R / (A + R))) / (A - a)
    rows = []
    for label, score in [
        ("linked", clinical + ac[index] + bc),
        ("separate", clinical + ac.min() + bc),
        ("no_external", alt + ac.min() + bc),
        ("fast", np.where(fall <= 1, clinical + ac.min() + bc, np.inf)),
    ]:
        j = np.argmin(score)
        keep = score <= score[j] + 3.84
        result = dict(
            model=label,
            step_mo=dt,
            n=len(score),
            admitted=keep.sum(),
            score=score[j],
            rise=rise[j],
            fall=fall[j],
            stalled=x[j],
            removable=f[j],
            hours=hours[j],
            amplitude=amp[j],
        )
        for t, y in shares.items():
            result.update(
                {
                    f"f{t}": y[j],
                    f"f{t}_lo": y[keep].min(),
                    f"f{t}_hi": y[keep].max(),
                    f"f{t}_grid_lo": y.min(),
                    f"f{t}_grid_hi": y.max(),
                }
            )
        rows.append(result)
    return rows


if __name__ == "__main__":
    save("original_generator", generate(0.125) + generate(0.0625))
