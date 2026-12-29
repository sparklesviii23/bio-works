"""Diagnostic of the shape of the *absolute* treatment effect, not a significance test."""

from fractions import Fraction as F

from evidence import save, trial_data
from experiment import dynamics, matched

# Sponsor presentation hosted by FDA, slide CO-20, 144 dpi, pdftoppm. Pixel centers
# visually checked. Tick 0 at y=210.5 and tick 2 at y=847.5. See reproduce_chart.py.
MONTHS = (3, 6, 9, 12, 15, 18)
PLACEBO = (325.5, 410, 473, 582.5, 659, 740.5)
LECANEMAB = (304, 354.5, 399.5, 465.5, 534, 597)
SOURCE = "https://www.fda.gov/media/169338/download#page=20"
HASH = "63082882e9b7542e965ab317c8c07b77c2ffc055882f4168f0ad27a2ee09d823"


def certificate(observed, power):
    """Lower bound by every earlier-later pair. Verify a power curve attains it."""
    x = [F(m, MONTHS[-1]) ** power for m in MONTHS]
    bound, i, j = max(
        ((observed[i] * x[j] - observed[j] * x[i]) / (x[i] + x[j]), i, j)
        for i in range(len(x))
        for j in range(i + 1, len(x))
    )
    bound = max(F(0), bound)
    end = max((y - bound) / u for u, y in zip(x, observed))
    fit = [u * end for u in x]
    attains = all(abs(v - y) <= bound for v, y in zip(fit, observed))
    return {
        "power": power,
        "worst_pair_months": [MONTHS[i], MONTHS[j]],
        "uniform_error_lower_bound": float(bound),
        "exact_bound_for_rounded_gaps": str(bound),
        "candidate_end": str(end),
        "power_curve_attains_bound": attains,
        "candidate_gaps": list(map(float, fit)),
    }


def timing():
    trial = trial_data()["CLARITY_AD"]
    end = -trial["diff"]
    raw = [(p - t) / 318.5 for p, t in zip(PLACEBO, LECANEMAB)]
    gaps = [F(str(round(d, 2))) for d in raw[:-1]] + [F(str(end))]
    models = matched()
    rows = []
    for m, g, p, t in zip(MONTHS, gaps, PLACEBO, LECANEMAB):
        row = {
            "month": m,
            "placebo_graph": round((p - 210.5) / 318.5, 2),
            "lecanemab_graph": round((t - 210.5) / 318.5, 2),
            "benefit": float(g),
            "quadratic_cap": end * (m / 18) ** 2,
            "linear_cap": end * m / 18,
        }
        for name in ["cascade", "direct_plus_cascade"]:
            pars = models[name]["parameters"]
            row[name] = (
                end
                * dynamics(m / 12, **pars)["absolute"]
                / dynamics(1.5, **pars)["absolute"]
            )
        rows.append(row)
    return {
        "label": "APPROXIMATE_GRAPH_MEANS_WITH_PUBLISHED_18_MONTH_ANCHOR",
        "source": SOURCE,
        "sha256": HASH,
        "units": "CDR-SB points, placebo minus treatment",
        "visits": rows,
        "cascade_bound": certificate(gaps, 2),
        "nondecreasing_benefit_rate_bound": certificate(gaps, 1),
    }


if __name__ == "__main__":
    save("timing.json", timing())
