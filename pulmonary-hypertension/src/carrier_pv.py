"""Secondary calculations from DOLPHIN-GENESIS summaries, not individual-level data."""

from common import *
from itertools import product


def main():
    # PMC11447285 Table 2, order control (historical), carrier. Mean ± SD rounded to displayed digits.
    a = {
        "historical control": (15, 0.15, 0.06, 0.28, 0.07, 2.24, 1.03),
        "unaffected carrier": (22, 0.27, 0.08, 0.35, 0.10, 1.36, 0.37),
    }

    def infer(n, x, sx, y, sy, z, sz):
        cov = (y - x * z) * n / (n - 1)
        return cov / (sx * sz)

    rows = []
    for group, v in a.items():
        n, x, sx, y, sy, z, sz = v
        corners = [
            infer(n, *(np.array(v[1:]) + d)) for d in product([-0.005, 0.005], repeat=6)
        ]
        rows.append(
            dict(
                group=group,
                n=n,
                mean_Ea=x,
                mean_Ees=y,
                ratio_of_means=y / x,
                mean_of_ratios=z,
                implied_r=infer(*v),
                rounding_min=max(-1, min(corners)),
                rounding_max=min(1, max(corners)),
            )
        )
    save(rows, "carrier_coupling")
    # Evaluate how much a difference of means can depend on the assumed treatment of missing carrier measurements.
    out = []
    for lower, upper in [(0, 2.24), (0, 3), (0, 4), (0, 6), (0, 10)]:
        out.append(
            dict(
                n=28,
                observed=22,
                assumed_low=lower,
                assumed_high=upper,
                carrier_mean_lower=(22 * 1.36 + 6 * lower) / 28,
                carrier_mean_upper=(22 * 1.36 + 6 * upper) / 28,
                unknown_mean_needed=(28 * 2.24 - 22 * 1.36) / 6,
            )
        )
    save(out, "carrier_missing")
    # Use means in Table 1 only as aggregate geometry. Fractions below are ratios of means.
    out = []
    for study, rv_ed, rv_es, lv_ed, lv_es in [
        ("control", 79.5, 34.2, 68.9, 22.4),
        ("carrier", 62.7, 27.1, 58.5, 19.1),
    ]:
        out.append(
            dict(
                group=study,
                RV_ED_index=rv_ed,
                RV_ES_index=rv_es,
                SV_index=rv_ed - rv_es,
                RV_EF_from_means=(rv_ed - rv_es) / rv_ed,
                RV_volume_ratio=(rv_ed - rv_es) / rv_es,
                LV_EF_from_means=(lv_ed - lv_es) / lv_ed,
            )
        )
    save(out, "carrier_geometry")


if __name__ == "__main__":
    main()
