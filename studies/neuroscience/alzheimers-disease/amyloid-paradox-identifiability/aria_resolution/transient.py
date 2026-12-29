"""[IN-SILICO SIMULATION] Falsification attempt with a short-lived first-exposure component."""

import numpy as np

from common import save
from dynamics import (
    ARMS,
    SHAPES,
    C,
    detection,
    dev,
    fit_pet,
    ix,
    optimize,
    prob,
    serial,
    t,
    upstream,
)


def conduct():
    rows = []
    curve = []
    for name, want in [("baseline", [0]), ("transient", [0, 1, 3, 7])]:
        for order in ["M2", "M3"]:
            for test in ["all", "pair"] + ARMS:
                keep = np.ones(4, bool)
                if test == "pair":
                    keep[:2] = False
                if test in ARMS:
                    keep[ARMS.index(test)] = False
                _, k = fit_pet(keep)
                ki, kd, ri, rd, s, l = np.array(SHAPES).T
                a = np.stack([upstream(k, v)[0] for v in [0.5, 2]])[(s > 1).astype(int)]
                x = l[:, None, None] * a + (1 - l[:, None, None]) * upstream(k)[1]
                fits = []
                for mult in want:
                    # A transient preceding either pathway. No claimed measured change in susceptibility.
                    for half in [2, 6] if mult else [2]:
                        z = x * (1 + mult * 2.0 ** (-t / half))
                        w = serial(
                            z, ki[:, None, None], kd[:, None, None], ri[:, None], rd[:, None], order
                        )[1]
                        d = np.diff((w @ detection()).cumsum(-1)[:, :, ix], axis=2, prepend=0.0)
                        scales = optimize(d[:, keep], C[keep])
                        pr = prob(d, scales)
                        loss = dev(C[keep], pr[:, keep])
                        j = loss.argmin()
                        fits.append((loss[j], mult, half, j, pr[j]))
                        if test == "all":
                            curve.append(
                                dict(
                                    family=name,
                                    order=order,
                                    mult=mult,
                                    half=half,
                                    deviance=loss[j],
                                    std_minus_mod=pr[j, 0, 0] - pr[j, 1, 0],
                                )
                            )
                loss, mult, half, j, p = min(fits, key=lambda a: a[0])
                rows.append(
                    dict(
                        family=name,
                        order=order,
                        training=test,
                        mult=mult,
                        half=half,
                        shape=j,
                        loss=loss,
                        heldout=dev(C[~keep], p[~keep]) if test != "all" else "",
                        difference=p[0, 0] - p[1, 0],
                        **{a: p[j, 0] for j, a in enumerate(ARMS)},
                    )
                )
    save("transient", rows)
    save("transient_grid", curve)


if __name__ == "__main__":
    conduct()
