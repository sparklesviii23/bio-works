"""Refit after allowing recovery of earlier synaptic injury in Model A."""

import numpy as np
from scipy.integrate import simpson

from common_study import ROOT, save, spread
from contrast import IDS, LEVEL, deficit, ode, original, search, simulate, weights


def memory(t, s, visits, half):
    # Reweight the complete simulated synaptic trajectory up to each visit.
    k = np.log(2) / half
    values = []
    for end in visits:
        keep = t <= end
        u = t[keep]
        values.append(
            simpson(s[keep] * np.exp(k * (u - end))[:, None], x=u, axis=0) / 18
        )
    return np.array(values)


def design(z, visits, half):
    i = np.searchsorted(z["time"], visits)
    mid = memory(z["time"], z["S"], visits, half)
    return np.stack((z["S"][i], mid, z["IT"][i]), axis=2).transpose(1, 0, 2)


def run(dt=1 / 16):
    prior = np.genfromtxt(
        ROOT.parent / "dual/results/screen.csv", names=True, delimiter=","
    )
    selected = np.flatnonzero(
        (prior["eligible"] == 1) & (prior["marker_ratio_error"] <= 0.20)
    )
    b_ok = np.logical_and.reduce(
        [
            prior["stress_tau_" + k][selected] <= value
            for k, value in [
                ("loo", 0.05),
                ("extension", 0.10),
                ("switch_arms", 0.06),
                ("switch_long", 0.25),
            ]
        ]
    )
    p = original(selected)
    b18 = simulate(p, weights(p), "tau_fixed", "pulse")["B"][18]
    e = ode.run(p, end=60, dt=dt, save_every=dt)
    d = ode.run(p, start=18, end=36, dt=dt, save_every=dt)
    t = d["time"]
    s = LEVEL * deficit(t, "pulse")[:, None]
    rows = []
    for half in [1, 3, 6, 12, 24, 36, 60, 120, np.inf]:
        x = design(e, ode.ALL, half)
        lag = design(d, ode.ALL[:9], half)
        metric = search.profile(x, lag, x[:, 5])
        passes = (
            (metric["loo"] <= 0.05)
            & (metric["extension"] <= 0.10)
            & (metric["switch_arms"] <= 0.06)
            & (metric["switch_long"] <= 0.25)
        )
        paired = passes & b_ok
        coef = search.solve(x[:, :6], ode.V["gap"])
        pulse = memory(t, s, [18], half)[0, 0]
        if np.isinf(half):
            assert np.array_equal(selected[paired], IDS)
        # Compare over the original 14 settings (even when refits fail) as
        # well as settings that still meet the original screen after refitting.
        rows.append(
            {
                "half": str(half),
                "a_pass": passes.sum(),
                "shared": paired.sum(),
                "indices": selected[paired],
                "area": pulse,
                "B18": spread(b18[paired]) if paired.any() else None,
                "paired_delta": spread((coef[paired, 1] * pulse) - b18[paired])
                if paired.any()
                else None,
                "tau_contribution_A": spread(metric["tau18"][paired])
                if paired.any()
                else None,
                "refit_original": spread(coef[np.isin(selected, IDS), 1] * pulse),
                "refit_shared": spread(coef[paired, 1] * pulse)
                if paired.any()
                else None,
            }
        )
    return {"eligible": len(selected), "B_pass": b_ok.sum(), "results": rows}


if __name__ == "__main__":
    save("persistence", run())
