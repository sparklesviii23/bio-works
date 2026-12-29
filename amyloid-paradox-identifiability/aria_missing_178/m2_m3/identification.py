"""[INFERRED BOUND] Consequences of explicit surrogate restrictions."""

from itertools import product

import numpy as np
from scipy.optimize import nnls
from scipy.signal import lfilter
from scipy.stats import beta

from common import BOUND, OUT, read, write


def bounds(e, r, x, c, s):
    # Decompose e_i = I_i + k_i*x_i. s I_i <= r_i, k_i/k_0 in [c,1/c].
    left = np.maximum(0, e - r / s) / x
    right = e / x
    lo = max(left[0], c * max(left[1:]))
    hi = min(right[0], min(right[1:]) / c)
    if lo > hi:
        raise ValueError("inconsistent surrogate model")
    return max(0.0, 1 - hi / right[0]), min(1.0, 1 - lo / right[0])


def main():
    trial = read("alz6_primary")

    def col(k):
        return np.array([float(i[k]) for i in trial])

    n, irr, x = map(col, ["n", "irr", "cl_reduction"])
    r = irr / n
    obs = read("landmarks")
    diagnostics = []
    sets = []
    for name in ["mri24", "teae_e", "composite24"]:
        events = col(name) if name == "teae_e" else np.array([int(i[name]) for i in obs])
        e = events / n
        # Diagnostic only. Centering is equivalent to an unconstrained common intercept.
        m = np.c_[r - r.mean(), x - x.mean()]
        u, v, rank, _ = np.linalg.lstsq(m, e - e.mean(), rcond=None)
        a, b = nnls(m, e - e.mean())
        sig = np.linalg.svd(m / np.linalg.norm(m, axis=0), compute_uv=False)
        diagnostics.append(
            dict(
                endpoint=name,
                rank=rank,
                singular_min=sig[-1],
                singular_max=sig[0],
                slope_irr=u[0],
                slope_pet=u[1],
                residual_norm=np.sqrt(v.item()),
                nnls_irr=a[0],
                nnls_pet=a[1],
                nnls_residual=b,
                observed_std_minus_mod=e[0] - e[1],
                projected_std_minus_mod=(m[0] - m[1]) @ a,
            )
        )
        for c, s in product([1.0, 0.9, 0.8, 0.7, 0.6, 0.5], [1.0, 0.9, 0.8, 0.7, 0.6, 0.5]):
            lo, hi = bounds(e, r, x, c, s)
            sets.append(
                dict(
                    endpoint=name,
                    relative_gain_floor=c,
                    reaction_sensitivity_floor=s,
                    lower=lo,
                    upper=hi,
                )
            )
    write("proxy_projection", diagnostics, BOUND)
    write("proxy_sets", sets, BOUND)
    # A simultaneous outward envelope using only standard and modified, fixed PET.
    # No assumption of independence between endpoints within an arm.
    a = 0.05 / 3
    k, j = [int(z["mri24"]) for z in obs[:2]]
    low = beta.ppf(a, k, n[0] - k + 1)
    high = beta.ppf(1 - a, j + 1, n[1] - j)
    r_hi = beta.ppf(1 - a, irr[0] + 1, n[0] - irr[0])
    write(
        "proxy_uncertainty",
        [
            dict(
                e_std_lo=low,
                e_mod_hi=high,
                r_std_hi=r_hi,
                lower=max(0, 1 - high * x[0] / (low * x[1])),
                upper=min(1.0, r_hi / low),
            )
        ],
        BOUND,
    )
    point = next(z for z in read("pet_gain", OUT) if z["day"] == "168" and z["reading"] == "center")
    g = float(point["required_gain_ratio"])
    write(
        "component_cap",
        [
            dict(relative_gain_floor=c, upper_fraction_in_aducanumab=min(1, g / c))
            for c in [1, 0.75, 0.5, 0.25, 0.2, 0.1]
        ],
        BOUND,
    )
    # Order reversal in a cascade. The two intermediate signals differ, the endpoint agrees.
    path = []
    for row in read("schedules", OUT.parents[1] / "data"):
        u = np.array([float(row[f"w{t}"]) for t in range(0, 24, 2)])

        def filt(z, rho):
            return lfilter([1 - rho], [1, -rho], z)

        i, d = filt(u, 0.15), filt(u, 0.8)
        for t, (a, b, c, h) in enumerate(zip(i, d, filt(i, 0.8), filt(d, 0.15))):
            path.append(
                dict(
                    arm=row["arm"],
                    week=2 * t,
                    immune_first_intermediate=a,
                    drainage_first_intermediate=b,
                    immune_first_endpoint=c,
                    drainage_first_endpoint=h,
                )
            )
    write("order_reversal", path)


if __name__ == "__main__":
    main()
