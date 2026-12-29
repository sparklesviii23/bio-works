"""[INFERRED BOUND] Comparative PET, systemic reactions and paired immune phenotypes."""

from itertools import product

import numpy as np
from scipy.stats import norm, ttest_rel

from common import BOUND, OBS, plotted, read, write


def clog(p):
    return -np.log1p(-np.asarray(p))


def gw_log_se_cap(p, at_risk):
    # Greenwood variance of log survival <= p/r_final. See METHODS.
    return np.sqrt(np.sum(np.asarray(p) / (np.asarray(at_risk) * clog(p) ** 2)))


def paired_signflip(d):
    """Two-sided test stat is the absolute mean difference. Conditional symmetry assumed."""
    signs = np.array(list(product([-1, 1], repeat=len(d))))
    return np.mean(np.abs(signs @ d) >= abs(d.sum()) - 1e-10)


def immune():
    cd = read("cd8")
    results = []
    for group, rows in [("all", cd), ("edema_pairs", [r for r in cd if r["case_type"] != "H"])]:
        for feature, denominator in product(
            ["tem", "temra", "both"], ["cells", "all_t", "cd8_subsets"]
        ):

            def metric(row):
                numerator = (
                    int(row[feature]) if feature != "both" else int(row["tem"]) + int(row["temra"])
                )
                return numerator if denominator == "cells" else numerator / int(row[denominator])

            control, case = np.array([metric(r) for r in rows]).reshape(-1, 2).T
            d = case - control
            results.append(
                dict(
                    group=group,
                    feature=feature,
                    denominator=denominator,
                    n_pairs=len(d),
                    control_mean=control.mean(),
                    aria_mean=case.mean(),
                    paired_difference=d.mean(),
                    higher_in_aria=int((d > 0).sum()),
                    paired_t_p=ttest_rel(case, control).pvalue,
                    exact_two_sided=paired_signflip(d),
                )
            )
    write("cd8_paired", results, BOUND)


def pet():
    alz4 = read("natural_alz4")
    assert [r["antibody"] for r in alz4] == ["Donanemab", "Aducanumab"]
    cl = np.array([float(r["cl24"]) for r in alz4])
    se = np.array([float(r["se24"]) for r in alz4])
    se_diff = float(
        read("natural_alz4_contrasts")[0]["se"]
    )  # [OBSERVED HUMAN TRIAL] registry adjusted difference, week 24
    cov = (se @ se - se_diff**2) / 2
    pet_ratio = cl[0] / cl[1]
    sigma_x = np.sqrt(np.sum((se / cl) ** 2) - 2 * cov / np.prod(cl))
    rows = []
    sens = []
    for day in [154, 168, 196]:
        rr = [r for r in read("curve_readings") if r["study"] == "ALZ4" and int(r["day"]) == day]
        assert [r["antibody"] for r in alz4] == [r["arm"] for r in rr]
        at_risk = np.array([int(r["at_risk_lower"]) for r in rr])
        mid = np.array([plotted(r) for r in rr])
        err = np.array([float(r["reading_error"]) for r in rr])
        for name, offset in [("center", [0, 0]), ("high", [1, -1]), ("low", [-1, 1])]:
            p = mid + err * offset
            hazard = clog(p)
            h_ratio = hazard[0] / hazard[1]
            sigma_y = gw_log_se_cap(p, at_risk)
            g = h_ratio / pet_ratio

            # Delta-method propagation. Unknown PET/ARIA covariance bounded by Cauchy-Schwarz.
            def high_mult(sd):
                return np.exp(norm.ppf(0.975) * sd)

            worst = high_mult(sigma_x + sigma_y)
            rows.append(
                dict(
                    day=day,
                    reading=name,
                    donanemab=p[0],
                    aducanumab=p[1],
                    pet_ratio=pet_ratio,
                    hazard_ratio_cumulative=h_ratio,
                    required_gain_ratio=g,
                    power=np.log(h_ratio) / np.log(pet_ratio),
                    equal_gain_predicted_d=-np.expm1(-hazard[1] * pet_ratio),
                    log_pet_se=sigma_x,
                    log_h_ratio_se_ceiling=sigma_y,
                    gain_lo_worst=g / worst,
                    gain_hi_worst=g * worst,
                    gain_hi_independent=g * high_mult(np.hypot(sigma_x, sigma_y)),
                )
            )
            if day == 168 and name == "center":
                for exponent, background in product(
                    [0, 0.25, 0.5, 0.75, 1, 1.5, 2], [0, 0.02, 0.05, 0.1]
                ):
                    h = hazard - clog(background)
                    sens.append(
                        dict(
                            power=exponent,
                            background=background,
                            required_gain_ratio=(h[0] / h[1]) / pet_ratio**exponent,
                            predicted_d_if_gain_equal=-np.expm1(
                                -clog(background) - h[1] * pet_ratio**exponent
                            ),
                        )
                    )
    write("pet_gain", rows, BOUND)
    write("pet_power", sens)


def reactions():
    a = read("fda_aaci")[:3]
    e = sum(int(r["first_aria_e_mri"]) for r in a)
    irr = sum(int(r["first_irr_teae"]) for r in a)
    d = []
    for q in [0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0]:
        d.append(
            dict(
                early_e=e,
                early_reactions=irr,
                counts_label=OBS,
                sensitivity_floor=q,
                upper_share=min(1.0, irr / (q * e)),
            )
        )
    write("reaction_cap", d, BOUND)
    # For the difference in two correlated binary outcomes, the variance is largest at minimum overlap.
    contrast = var = 0.0
    for sign, r in zip([-1, 1], read("fda_alz6")):
        n = int(r["n"])
        p, h = int(r["irr"]) / n, int(r["aria_e"]) / n
        contrast += sign * (p - h)
        var += (p + h - 2 * max(0, p + h - 1) - (p - h) ** 2) / (n - 1)
    write(
        "systemic_contrast",
        [
            dict(
                difference=contrast,
                se_max=np.sqrt(var),
                lo=contrast - 1.96 * np.sqrt(var),
                hi=contrast + 1.96 * np.sqrt(var),
            )
        ],
        BOUND,
    )


if __name__ == "__main__":
    immune()
    pet()
    reactions()
