"""MILP sharp empirical sampling bounds, conditional on specified summaries."""

from pathlib import Path
import pandas as pd
import numpy as np
from scipy.optimize import milp, Bounds, LinearConstraint
from scipy.stats import fisher_exact, norm

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "results"
DATA = ROOT / "data"
BOUND = "[INFERRED PHYSICAL BOUND]"
TRIAL = "[OBSERVED HUMAN TRIAL]"
N = 14
D = np.arange(31)


def constraints():
    # Reported mean of 11.2 (one decimal), sample SD 8.7 and median 11.5.
    (S,) = range(int(np.ceil(N * 11.15)), int(np.ceil(N * 11.25)))
    Q0 = np.ceil((N - 1) * 8.65**2 + S**2 / N)
    Q1 = np.ceil((N - 1) * 8.75**2 + S**2 / N) - 1
    for a in range(12):
        b = 23 - a
        yield LinearConstraint(
            np.vstack([D**0, D, D**2, D < a, D <= a, D < b, D <= b]),
            [N, S, Q0, 0, 7, 0, 8],
            [N, S, Q1, 6, N, 7, N],
        )


def solve(days, lag=0):
    # Inclusive integer days before MRI. Lag is the delay between pulse end and MRI.
    hit = ((D >= lag) & (D <= lag + days)).astype(int)
    best = []
    for sign in [1, -1]:
        candidates = []
        for c in constraints():
            result = milp(
                sign * hit,
                integrality=1,
                bounds=Bounds(0, N),
                constraints=c,
                options={"mip_rel_gap": 0},
            )
            if result.status == 2:
                continue
            if not result.success:
                raise RuntimeError(result.message)
            w = np.rint(result.x).astype(int)
            assert np.all(c.A @ w >= c.lb) and np.all(c.A @ w <= c.ub) and (w >= 0).all()
            candidates.append((sign * hit @ w, tuple(np.repeat(D, w))))
        objective, witness = min(candidates)
        best.append((sign * objective, " ".join(map(str, witness))))
    (a, wa), (b, wb) = best
    return dict(
        days=days,
        n_min=a,
        n_max=b,
        n=N,
        pct_min=a * 100 / N,
        pct_max=b * 100 / N,
        lag=lag,
        witness_min=wa,
        witness_max=wb,
        evidence=BOUND,
    )


def grouped():
    records = []
    for _, r in pd.read_csv(DATA / "tron.csv").iterrows():
        scale = r.top / (r.y0 - r.ytop)
        for day in [22, 78, 134, 183]:
            v = (r.y0 - r["y" + str(day)]) * scale
            records.append(
                dict(
                    study="Trontinemab",
                    source="Klein slide " + str(r.slide),
                    endpoint=r.endpoint,
                    day=day,
                    n=r["n" + str(day)],
                    measure="within active median change",
                    unit="%",
                    value=v if day < 183 else r.printed183,
                    from_pixels=v,
                    one_pixel=scale,
                    aligned_to_ARIA=False,
                    evidence=TRIAL,
                )
            )
    obs = pd.read_csv(ROOT.parent / "pauses/results/observations.csv")
    for r in obs[
        obs.study.isin(["TB1_all", "CLARITY"]) & obs.endpoint.isin(["GFAP", "NfL", "Ab42/40"])
    ].itertuples():
        sign = 1 if r.endpoint == "Ab42/40" else -1
        records.append(
            dict(
                study=r.study,
                source=r.source,
                endpoint=r.endpoint,
                week=r.week,
                n=r.n_treated,
                n_control=r.n_placebo,
                measure="active minus placebo change",
                unit=r.unit,
                value=sign * r.gap,
                se=r.se,
                aligned_to_ARIA=False,
                evidence=TRIAL,
            )
        )
    for r in pd.read_csv(DATA / "tb4.csv").itertuples():
        records.append(
            dict(
                study="TB4",
                source="Salloway Fig. 4",
                endpoint=r.endpoint,
                week=r.week,
                n=r.n_don,
                n_control=r.n_adu,
                measure="donanemab minus aducanumab change",
                unit="log10 pg/mL",
                value=r.difference,
                se=(r.hi - r.lo) / (2 * norm.ppf(0.975)),
                aligned_to_ARIA=False,
                evidence=TRIAL,
            )
        )
    return pd.DataFrame(records)


def stratification():
    # Conditional Fisher probabilities for three strata, summed exactly.
    from math import comb

    w = [comb(6, a) * comb(12, b) * comb(13, 4 - a - b) for a in range(5) for b in range(5 - a)]
    assert sum(w) == comb(31, 4)
    return pd.DataFrame(
        [
            dict(test="three groups", p=sum(x for x in w if x <= comb(13, 4)) / sum(w)),
            dict(test="collapsed", p=fisher_exact([[4, 9], [0, 18]]).pvalue),
            dict(
                test="collapsed excluding two courses of same person",
                p=fisher_exact([[4, 7], [0, 18]]).pvalue,
            ),
        ]
    ).assign(evidence=BOUND)


def sensitivity(schedule):
    """Model of a known-variance, all-case change test with a pulse in k of N observations."""
    critical = norm.ppf(0.975)
    records = []
    for r in schedule.itertuples():
        for size in (0.0, 0.5, 1.0, 2.0):

            def power(k):
                mean = k * size / np.sqrt(N)
                return norm.cdf(-critical - mean) + norm.sf(critical - mean)

            records.append(
                dict(
                    days=r.days,
                    lag=r.lag,
                    shift_sd=size,
                    power_min=power(r.n_min),
                    power_max=power(r.n_max),
                    evidence="[IN-SILICO SIMULATION]",
                )
            )
    return pd.DataFrame(records)


def main():
    OUT.mkdir(exist_ok=True)
    grouped().to_csv(OUT / "scheduled.csv", index=False, float_format="%.10g")
    stratification().to_csv(OUT / "occipital.csv", index=False, float_format="%.10g")
    d = pd.DataFrame([solve(h) for h in [1, 3, 7, 10, 14, 21, 30]])
    d.to_csv(OUT / "pulse.csv", index=False, float_format="%.10g")
    print(d.iloc[:, :6].to_string(index=False))
    lag = pd.DataFrame([solve(7, k) for k in [3, 7, 14, 21, 31]])
    sensitivity(pd.concat([d, lag])).to_csv(OUT / "power.csv", index=False, float_format="%.10g")
    lag.to_csv(OUT / "lag.csv", index=False, float_format="%.10g")


if __name__ == "__main__":
    main()
