"""Rebuild harmonized, benefit-oriented aggregate clinical observations from frozen published inputs."""

from pathlib import Path
import math
import pandas as pd
import numpy as np
from scipy.stats import norm

ROOT = Path(__file__).resolve().parent
DATA, OUT = ROOT / "data", ROOT / "results"
TRIAL = "[OBSERVED HUMAN TRIAL]"
BOUND = "[INFERRED PHYSICAL BOUND]"


def read(s):
    return pd.read_csv(DATA / (s + ".csv"))


def phase(v):
    if v == "F90":
        return "off", 3
    if v == "OLE":
        return "off", 24
    if v[0] == "R":
        return "restart", int(v[1:])
    if v[0] == "M":
        return "on", int(v[1:])
    if v[0] == "W":
        return "on", int(v[1:]) * 3 / 13
    raise ValueError(v)


def build():
    rows = []

    def add(
        family,
        study,
        endpoint,
        visit,
        source,
        method,
        placebo=np.nan,
        treated=np.nan,
        sp=np.nan,
        st=np.nan,
        n_p=np.nan,
        n_t=np.nan,
        gap=np.nan,
        lo=np.nan,
        hi=np.nan,
        unit="points",
        confidence=0.95,
        note="",
        ph=None,
        mo=None,
        wk=None,
        comparison="placebo",
        pixel=np.nan,
    ):
        if ph is None:
            ph, mo = phase(visit)
        if wk is None and visit.startswith("W"):
            wk = int(visit[1:])
        sign = 1 if endpoint in ["Ab42/40", "RBANS", "PACC", "APCC"] else -1
        if np.isnan(gap):
            gap = sign * (treated - placebo)
        se = "na"
        s = np.nan
        if np.isfinite(lo + hi):
            s = (hi - lo) / (2 * norm.ppf((1 + confidence) / 2))
            se = "from rounded interval"
        elif np.isfinite(sp + st):
            s = math.hypot(sp, st)
            se = "arm errors combined"
        else:
            confidence = np.nan
        if not np.isfinite(lo + hi):
            confidence = np.nan
        rows.append(
            dict(
                family=family,
                study=study,
                endpoint=endpoint,
                visit=visit,
                phase=ph,
                month=mo,
                week=wk,
                placebo=placebo,
                treated=treated,
                gap=gap,
                se=s,
                lo=lo,
                hi=hi,
                unit=unit,
                source=source,
                method=method,
                comparison=comparison,
                confidence=confidence,
                n_placebo=n_p,
                n_treated=n_t,
                se_placebo=sp,
                se_treated=st,
                se_method=se,
                one_pixel=pixel,
                note=note,
                evidence=TRIAL,
            )
        )

    for r in pd.concat([read("trial"), read("extra")], ignore_index=True).to_dict("records"):
        k = {
            "CSF_neurogranin": "neurogranin",
            "plasma_p-tau181": "p-tau181",
            "plasma_GFAP": "GFAP",
        }.get(r["endpoint"], r["endpoint"])
        src = r["source"] if pd.notna(r["source"]) else "PMDA T56"
        add(
            "clarity",
            "CLARITY",
            k,
            "W" + str(r["week"]),
            src,
            "digitized" if r["method"] == "digitized" else "table",
            *[
                r[x]
                for x in "placebo treated se_placebo se_treated n_placebo n_treated gap lo hi unit".split()
            ],
            ph="on",
            mo=r["month"],
            note="Rounding of arm means and contrast is independent",
        )
    for r in read("gap").itertuples():
        k = {"Amyloid PET": "PET", "Plasma Aβ42/40": "Ab42/40", "Plasma p-tau181": "p-tau181"}.get(
            r.endpoint, r.endpoint
        )
        # Approximate SE caps read from Fig 7B-D at scale 2 (separate PET set from Fig 8).
        armerr = {
            "7B": [(7.0, 7.4), (3.8, 3.8)],
            "7C": [(0.17, 0.26), (0.17, 0.21)],
            "7D": [(0.105, 0.12), (0.14, 0.11)],
        }
        sp, st = (
            armerr[r.figure][int(r.visit == "OLE")]
            if r.figure in armerr
            else (r.se_placebo, r.se_treated)
        )
        add(
            "study201",
            "S201",
            k,
            r.visit,
            "McDade F" + r.figure,
            r.means_source + " means, digitized SE",
            r.placebo,
            r.treated,
            sp,
            st,
            r.n_placebo,
            r.n_treated,
            unit=r.unit,
            note="OLE time pooled across variable gaps" if r.visit == "OLE" else "OLE returnees",
            comparison="prior placebo",
        )
    for r in read("plot").itertuples():
        m = r.figure.startswith(("EPOCH", "APECS"))
        study = r.figure if m else {"7": "S201", "8": "S201_bio", "9": "S201_adj"}[r.figure[0]]
        src = r.figure.split("_")[0] + " F2A" if m else "McDade F" + r.figure
        p, t = [(y - r.y0) / r.pixels_per_unit for y in (r.y_p, r.y_t)]
        sp, st = [a / abs(r.pixels_per_unit) for a in (r.semi_p, r.semi_t)]
        if r.figure == "7F" and r.visit in ["F90", "OLE"]:
            p, t = {"F90": (0.19, 0.07), "OLE": (0.28, 0.18)}[r.visit]
        note = (
            "On-treatment only"
            if m
            else "Core baseline used throughout, ongoing treatment for both groups after restart"
        )
        add(
            "bace" if m else "study201",
            study,
            r.endpoint,
            r.visit,
            src,
            "figure",
            p,
            t,
            sp,
            st,
            r.n_p,
            r.n_t,
            unit={"PET": "CL", "Ab42/40": "standardized", "p-tau181": "standardized"}.get(
                r.endpoint, "points"
            ),
            note=note,
            comparison="placebo" if m else "prior placebo",
            pixel=1 / abs(r.pixels_per_unit),
        )
    for r in read("donanemab").itertuples():
        for sv, t, st, nt, v, vlo, vhi in [
            ("stop", r.t, r.st, r.nt, r.tvp, r.tvpl, r.tvpu),
            ("continue", r.c, r.sc, r.nc, r.cvp, r.cvpl, r.cvpu),
        ]:
            off = sv == "stop" and r.week > 24
            add(
                "donanemab",
                "TB1_" + sv + ("_noE" if r.no_ARIA_E else ""),
                r.endpoint,
                "W" + str(r.week),
                "Pontecorvo eT3",
                "adjusted",
                r.p,
                t,
                r.sp,
                st,
                r.np,
                nt,
                -v,
                -vhi,
                -vlo,
                "log10 U/mL" if r.endpoint == "p-tau217" else "log10 pg/mL",
                ph="off" if off else "on",
                mo=(r.week - 24 * int(off)) * 3 / 13,
                note="Stratified by week 24 decision, selected by PET"
                + (" and excluding ARIA-E" if r.no_ARIA_E else ""),
            )
    for r in read("generation").itertuples():
        ph, mo = {
            "W13": ("on", 3),
            "W26": ("on", 6),
            "last_on": ("on", 7),
            "washout": ("off", 3.5),
            "paired": ("off", 3.5),
        }[r.visit]
        add(
            "bace",
            "GENERATION",
            r.endpoint,
            r.visit,
            "Generation T2",
            "raw",
            r.p,
            r.t,
            r.sd_p / math.sqrt(r.np),
            r.sd_t / math.sqrt(r.nt),
            r.np,
            r.nt,
            ph=ph,
            mo=mo,
            comparison="change since last on" if r.visit == "paired" else "placebo",
            note="Last on pooled average proxy, 3.5 months median between paired visits",
        )
    for r in read("others").itertuples():
        d = r.study == "TB2_early"
        within = r.method == "within_arm"
        src = {
            "TB2": "Zimmer F2C",
            "EARLY": "EARLY Results",
            "EPOCH": "EPOCH T2",
            "APECS": "APECS T2",
        }[r.study.split("_")[0]]
        ph = "off" if r.visit == "paired" else ("mixed" if d else "on")
        note = (
            "Months since randomization. Met stop criteria by week 52. Control count is effective sample size."
            if d
            else (
                "Within treated only, time proxies from overall median exposure and follow-up."
                if within
                else ""
            )
        )
        add(
            "donanemab" if d else "bace",
            r.study,
            r.endpoint,
            r.visit,
            src,
            r.method,
            n_p=r.n_control,
            n_t=r.n_treated,
            gap=r.gap,
            lo=r.lo,
            hi=r.hi,
            confidence=r.confidence,
            ph=ph,
            mo=r.month,
            comparison="weighted ADNI" if d else ("within treated" if within else "placebo"),
            note=note,
        )
    for r in read("pontecorvo").itertuples():
        gap, lo, hi = (
            (r.tvp, r.tvpl, r.tvpu) if r.endpoint == "Ab42/40" else (-r.tvp, -r.tvpu, -r.tvpl)
        )
        unit = {"Ab42/40": "log10 ratio", "p-tau217": "log10 U/mL"}.get(r.endpoint, "log10 pg/mL")
        add(
            "donanemab",
            "TB1_all",
            r.endpoint,
            "W" + str(r.week),
            "Pontecorvo eT2",
            "adjusted",
            r.p,
            r.t,
            r.sp,
            r.st,
            r.np,
            r.nt,
            gap,
            lo,
            hi,
            unit,
            ph="mixed",
            mo=r.week * 3 / 13,
            note="Randomized group. Scheduled sample, unaligned to ARIA timing. Overlaps stop and continue strata.",
        )
    return pd.DataFrame(rows)


def retention(d):
    """Sensitivity to cross-visit covariance, figure errors and multiple endpoints.

    Each ratio is a contrast of marginal means in selected returnees.
    The latent synaptic fraction is not this estimand.
    """
    rows = []
    q = d[d.study == "S201"].set_index(["endpoint", "visit"]).sort_index()
    z = norm.ppf(0.975)
    for ep, v in q.index:
        if v == "M18":
            continue
        start = q.loc[(ep, "M18")]
        end = q.loc[(ep, v)]
        x, y, s, t = start.gap, end.gap, start.se, end.se
        clinical = end.unit == "points"
        p = 2 * norm.sf(abs(y) / t)
        for rho in [-1, 0, 0.5, 0.9, 1]:
            cov = rho * s * t
            se_delta = np.sqrt(max(0, s * s + t * t - 2 * cov))
            # Invert |y-r*x|² <= z² (t² + r²*s² - 2r*cov).
            # These particular denominators exclude zero with nominal figure errors.
            a, b, c = x * x - z * z * s * s, -2 * (x * y - z * z * cov), y * y - z * z * t * t
            assert a > 0 and b * b >= 4 * a * c
            roots = np.sort(np.roots([a, b, c]))
            rows.append(
                dict(
                    endpoint=ep,
                    visit=v,
                    unit=end.unit,
                    rho=rho,
                    gap=y,
                    lower=y - z * t,
                    upper=y + z * t,
                    p_raw=p,
                    p_bonf_6=min(1.0, 6 * p) if clinical else np.nan,
                    lower_if_SE_up_10pct=y - 1.10 * z * t,
                    delta=y - x,
                    delta_lower=y - x - z * se_delta,
                    delta_upper=y - x + z * se_delta,
                    ratio=y / x,
                    ratio_lower=roots[0],
                    ratio_upper=roots[1],
                    evidence=BOUND,
                )
            )
    return pd.DataFrame(rows)


def main():
    OUT.mkdir(exist_ok=True)
    d = build()
    d.to_csv(OUT / "observations.csv", index=False, float_format="%.10g")
    retention(d).to_csv(OUT / "retention.csv", index=False, float_format="%.10g")
    print("Pause evidence", len(d), "observations")


if __name__ == "__main__":
    main()
