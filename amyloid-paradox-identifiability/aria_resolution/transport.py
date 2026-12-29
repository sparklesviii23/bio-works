"""[IN-SILICO SIMULATION] Fit on measured inputs, then invert the risk map for missing inputs."""

from itertools import product

import numpy as np
from scipy.optimize import brentq
from scipy.stats import beta

from common import BOUND, read, save
from routes import (
    PET,
    bg,
    bin_dev,
    binding,
    drive,
    fit,
    hill,
    jam,
    n,
    names,
    predict,
    scenario,
    y,
)


def gated(w, p, ki, kd, order):
    if order == "M2":
        return jam(hill(w, ki) * p, kd)
    return hill(jam(p, kd) * w, ki)


def limit(f, target, hi=1.0):
    if f(0) > target:
        return -1.0
    if f(hi) <= target:
        return hi
    return brentq(lambda z: f(z) - target, 0, hi)


def contrast():
    profiles = []
    front = []
    missing = []
    splits = []
    for order in ["M2", "M3"]:
        stats, _, _, _ = scenario("mixed", order, np.arange(4))
        ki, kd, s = [stats[z] for z in ("kI", "kD", "scale")]

        def projected(x, b=0):
            return predict(drive(x, order, ki, kd), s, b)

        for j in [4, 5]:
            w = binding()[j] / binding()[2]
            for fc in [1.0] if j == 4 else [0.05, 0.15, 0.5, 1.0]:

                def f(c):
                    x = 0.5 * (w + c / 60)
                    z = jam(hill(x, ki) * fc, kd) if order == "M2" else hill(jam(x, kd), ki) * fc
                    return predict(z, s, bg[j])

                rate = y[j] / n[j]
                match = f(0) <= rate <= f(100)
                missing.append(
                    dict(
                        order=order,
                        drug=names[j],
                        fc=fc,
                        minimum=f(0),
                        maximum=f(100),
                        target=rate,
                        required_CL=brentq(lambda c: f(c) - rate, 0, 100) if match else "outside",
                    )
                )
        for rho in [0, 0.05, 0.1, 0.2, 0.4, 0.6, 0.8, 1.0]:
            for i, v in enumerate(read("shuttle")):
                all_e = int(v["events_including_placebo"])
                na = int(v["n_active_baseline"])
                for bound, target in [
                    ("point", all_e / na),
                    ("CP_upper", beta.ppf(0.975, all_e + 1, na - all_e)),
                ]:
                    p = PET[6 + i] / 60
                    cap = limit(lambda d: projected(0.5 * (rho + d * p)), target)
                    front.append(
                        dict(
                            order=order,
                            wall_relative=rho,
                            cohort=v["cohort"],
                            risk_limit=bound,
                            target=target,
                            max_tissue_transmission=cap,
                            full=projected(0.5 * (rho + p)),
                            local=projected(0.5 * (rho + 0.1 * p)),
                            wall_only=projected(0.5 * rho),
                        )
                    )
        for omit, ret, weight in product(
            [None, "AD009", "AD062", "AD090", "AD021"], [True, False], [0, 0.25, 0.5, 0.75, 1]
        ):
            w = binding(ret, omit)
            w = w[:4] / w[2]
            p = PET[:4] / 60
            a, b = np.array(list(product([0.1, 0.3, 1.0, 3.0, 10.0], repeat=2))).T
            for kind in ["sum", "gate"] if weight == 0.5 else ["sum"]:
                h = (
                    drive(weight * w + (1 - weight) * p, order, a[:, None], b[:, None])
                    if kind == "sum"
                    else gated(w, p, a[:, None], b[:, None], order)
                )
                # Fitting function expects six possible columns. Only the four measured ones are scored.
                z = np.pad(h, ((0, 0), (0, 2)))
                ix = np.arange(4)
                j, sc, loss, pp = fit(z, ix)
                pv = np.array([fit(z, ix[ix != i])[3][i] for i in ix])
                profiles.append(
                    dict(
                        order=order,
                        form=kind,
                        retained=ret,
                        omit=omit or "none",
                        weight=weight if kind == "sum" else "",
                        fitted=loss,
                        heldout=bin_dev(y[:4], n[:4], pv).sum(),
                        mae=abs(pv - y[:4] / n[:4]).mean(),
                    )
                )
    save("missing_pet", missing)
    save("transmission", front)
    save("cross_sensitivity", profiles)
    for row in read("genotype"):
        risk = np.array([int(row[f"e{j}"]) / int(row[f"n{j}"]) for j in range(3)])
        h = -np.log1p(-risk)
        splits.append(
            dict(
                drug=row["antibody"],
                risk0=risk[0],
                risk1=risk[1],
                risk2=risk[2],
                required_gain_1=h[1] / h[0],
                required_gain_2=h[2] / h[0],
            )
        )
    save("genotype_gains", splits, BOUND)


def external():
    from common import OUT

    row = read("alz4", OUT)[0]
    risk_a = float(row["aducanumab"])
    risk_d = float(row["donanemab"])
    xd, xa = [float(r["cl24"]) / 60 for r in read("natural_alz4")]
    held = []
    for m in ["M2", "M3"]:
        fitrow, _, _, _ = scenario("mixed", m, np.arange(4))
        ki, kd = [fitrow[k] for k in ["kI", "kD"]]
        for donor, ret in product([None, "AD009", "AD062", "AD090", "AD021"], [True, False]):
            b = binding(ret, donor)
            a, d = b[0] / b[2], b[1] / b[2]

            # Solve for the relative wall coefficient required by the observed ratio.
            def ratio(w):
                return drive((w * d + xd) / 2, m, ki, kd) / drive((w * a + xa) / 2, m, ki, kd)

            def pred(w):
                return -np.expm1(np.log1p(-risk_a) * ratio(w))

            root = brentq(lambda w: pred(w) - risk_d, 0, 2) if pred(2) < risk_d < pred(0) else None
            held.append(
                dict(
                    order=m,
                    omit=donor or "none",
                    assay="retained" if ret else "raw",
                    parity_weight=(xd - xa) / (a - d),
                    required_coefficient=root,
                    reference_prediction=pred(1),
                    observed_D=risk_d,
                    anchor_A=risk_a,
                )
            )
    save("alz4_transport", held)
    # Sensitivity of the shuttle stress test to endpoint PET readings and calendar exposure.
    tests = []
    for m, shape, plaque in product(["M2", "M3"], [0.0, 1.0], [80, 90, 99, 110]):
        x = PET.copy()
        x[-1] = plaque
        row, _, _, h = scenario("mixed", m, np.arange(4), shape=shape, cl=x)
        tests.append(
            dict(
                order=m,
                duration_exponent=shape,
                cl=plaque,
                wall=0.2,
                transmission=1.0,
                predicted=-np.expm1(-h[-1]),
                heldout_loss=row["heldout"],
            )
        )
    save("shuttle_stress", tests)


if __name__ == "__main__":
    contrast()
    external()
