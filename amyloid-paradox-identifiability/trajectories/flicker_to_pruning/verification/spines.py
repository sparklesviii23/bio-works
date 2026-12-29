"""Reanalysis of Gobbo et al., Edinburgh DataShare 10.7488/ds/8077, CC BY 4.0."""

import argparse
import hashlib
import itertools
import math
import urllib.request
from pathlib import Path

import numpy as np
import pandas as pd

HERE = Path(__file__).resolve().parent
DATA, OUT = HERE / "data", HERE / "results"
OBS = "[OBSERVED NEURON/PRECLINICAL]"
INF = "[INFERRED BOUND]"
SIM = "[IN-SILICO SIMULATION]"
KEY = ["Animal_ID", "Slice_ID", "ROI"]
EPS = 1e-8
SEED = 41902755


def save(rows, name, label=OBS):
    df = pd.DataFrame(rows).copy()
    df.insert(0, "evidence", label)
    df.to_csv(OUT / (name + ".csv"), index=False, float_format="%.12g")
    return df


def verify(online=False):
    for rec in pd.read_csv(DATA / "manifest.csv").itertuples():
        local = (DATA / rec.file).read_bytes()
        assert (
            len(local) == rec.bytes and hashlib.sha256(local).hexdigest() == rec.sha256
        ), rec.file
        if online:
            with urllib.request.urlopen(rec.url, timeout=60) as res:
                assert local == res.read(), rec.file


def read(part):
    (file,) = DATA.glob(part + "*.csv")
    return pd.read_csv(file).drop(columns=["Unnamed: 0"], errors="ignore")


def compare_long(wide, long, key, times):
    assert set(long.Time) == set(times)
    for t, col in times.items():
        subset = long.loc[long.Time == t].drop(columns="Time")
        common = sorted(set(subset.columns) & set(wide.columns))
        assert set(key) <= set(common)
        pairs = wide.merge(subset, on=common, validate="1:1")
        assert len(pairs) == len(subset) == len(wide)
        np.testing.assert_allclose(
            pairs[col], pairs.Hz, rtol=0, atol=1e-10, equal_nan=True
        )


def source_tables():
    a = read("Fig3Data_GCFD")
    b = read("Fig6Data_Activity_Change_EAA")
    s = read("FigS7Data_Activity")
    w = read("FigS5Data_WT")
    for d in [a, b, s, w]:
        assert not d.duplicated(KEY).any() and not d[KEY].isna().any().any()
        assert d.groupby("Slice_ID").Animal_ID.nunique().max() == 1
    for d, prefix, key in [
        (a, "Fig3Data_Activity", KEY),
        (b, "Fig6Data_Activity_change", KEY[:2] + ["ROI_ID"]),
    ]:
        compare_long(d, read(prefix), key, {"PRE": "PRE_Hz_AVG", "POST": "POST_Hz_AVG"})
    compare_long(
        s, read("FigS7Data_long"), KEY, {x: x + "_Hz" for x in ("PRE", "POST", "24h")}
    )
    for d in [a, w]:
        for stem in ["PRE", "POST"]:
            cols = [stem + n + "_Hz" for n in ("", "2", "3") if stem + n + "_Hz" in d]
            np.testing.assert_allclose(
                d[cols].mean(axis=1), d[stem + "_Hz_AVG"], rtol=0, atol=1e-9
            )
    assert (s.Slice_ROI == s.Slice_ID + "_" + s.ROI).all()
    return a, b, s, w


def audit(a, b, s):
    group = ["Animal_ID", "Slice_ID", "Abeta", "Astrocyte_contact"]
    checks = []
    for d, tag, ref in [(a, "F3", "Fig4Data"), (b, "F6", "Fig7Data")]:
        k = group + (["TBOA"] if tag == "F6" else [])
        x = d.groupby(k).Survived_day2.agg(
            Survived=lambda f: (f == "Y").sum(), Removed=lambda f: (f == "N").sum()
        )
        y = read(ref).set_index(k)[["Survived", "Removed"]]
        assert set(x.index) == set(y.index)
        diff = (x - y).rename(columns=lambda c: c + "_delta")
        checks.append(x.join(diff).reset_index().assign(cohort=tag))
    save(pd.concat(checks, ignore_index=True), "structural_check")
    z = s.rename(columns={"Exp_date": "Exp_Date"}).merge(
        a[
            KEY
            + [
                "Sex",
                "Abeta",
                "Exp_Date",
                "Astrocyte_contact",
                "Survived_day2",
                "PRE_Hz_AVG",
                "POST_Hz_AVG",
            ]
        ],
        on=KEY,
        how="left",
        indicator=True,
        suffixes=["_s7", ""],
        validate="1:1",
    )
    both = z._merge == "both"
    z["date_match"] = z.Exp_Date.eq(z.Exp_Date_s7) & both
    for k in ["Sex", "Abeta", "Astrocyte_contact"]:
        assert z.loc[both, k].fillna("?").eq(z.loc[both, k + "_s7"].fillna("?")).all()
    for k in ["PRE", "POST"]:
        np.testing.assert_allclose(
            z.loc[both, k + "_Hz"], z.loc[both, k + "_Hz_AVG"], rtol=0, atol=EPS
        )
    z["link"] = np.select(
        [
            ~both,
            z.Survived_day2.eq("N").fillna(False),
            z.Survived_day2.eq("Y").fillna(False),
        ],
        ["no_F3_key", "conflict", "retained_key"],
        default="no_fate",
    )
    save(z, "s7_audit")
    return z.loc[both, KEY + ["24h_Hz", "link", "date_match"]]


def assemble():
    a, b, s, w = source_tables()
    links = audit(a, b, s)
    a = a.merge(links, on=KEY, how="left", validate="1:1").assign(cohort="F3")
    a["link"] = a.link.fillna("no_S7")
    w = w.assign(Abeta="+", cohort="S5_WT")
    b = b.assign(cohort=np.where(b.TBOA == "+", "F6_TBOA", "F6_vehicle"))
    d = pd.concat([a, b, w], ignore_index=True)
    d["link"] = d.link.fillna("no_S7")
    d["date_match"] = d.date_match.eq(True)
    assert set(d.Survived_day2.dropna()) == {"Y", "N"}
    d["lost"] = d.Survived_day2.map({"Y": 0.0, "N": 1.0})
    d["eligible"] = d.PRE_Hz_AVG.gt(0) & d.POST_Hz_AVG.notna()
    d["zero"] = d.POST_Hz_AVG.eq(0) & d.eligible
    d["half"] = d.POST_Hz_AVG.le(0.5 * d.PRE_Hz_AVG + EPS) & d.eligible
    d["rise"] = d.POST_Hz_AVG.gt(d.PRE_Hz_AVG + EPS) & d.eligible
    d["first_zero"] = d.PRE_Hz_AVG.gt(0) & d.POST_n.eq(0)
    d["return_repeat"] = d.first_zero & d.POST2_n.gt(0)
    d["return_day"] = (
        d.zero & d.date_match & d.link.eq("retained_key") & d["24h_Hz"].gt(0)
    )
    cols = (
        ["cohort", "Abeta"]
        + KEY
        + [
            "Sex",
            "PRE_Hz_AVG",
            "POST_Hz_AVG",
            "PRE_n",
            "PRE2_n",
            "POST_n",
            "POST2_n",
            "POST3_n",
            "Survived_day2",
            "Astrocyte_contact",
            "24h_Hz",
            "link",
            "date_match",
            "eligible",
            "zero",
            "half",
            "rise",
            "first_zero",
            "return_repeat",
            "return_day",
        ]
    )
    save(d[cols], "trajectories")
    save(d.loc[d.first_zero | d.zero, cols], "quiet_cases")
    return d


def summarize(d):
    rows = []
    for (cohort, ab), g in d.groupby(["cohort", "Abeta"]):
        e = g[g.eligible]
        conditions = {
            "all": g,
            "positive_pre_measured_post": e,
            "zero": e[e.zero],
            "positive_post": e[~e.zero],
            "at_most_quarter": e[e.POST_Hz_AVG <= e.PRE_Hz_AVG * 0.25 + EPS],
            "at_most_half": e[e.half],
            "above_half": e[~e.half],
            "rise": e[e.rise],
            "no_rise": e[~e.rise],
        }
        if cohort in ("F3", "S5_WT"):
            conditions.update(
                first_zero=g[g.first_zero],
                first_zero_with_second=g[g.first_zero & g.POST2_n.notna()],
                return_on_repeat=g[g.return_repeat],
                first_positive=g[(g.PRE_Hz_AVG > 0) & (g.POST_n > 0)],
                two_measured_post=g[
                    (g.PRE_Hz_AVG > 0) & g.POST_n.notna() & g.POST2_n.notna()
                ],
            )
        for name, x in conditions.items():
            n = len(x)
            unk = x.lost.isna().sum()
            conflict = x.link.eq("conflict").sum()
            losses = int(x.lost.sum())
            day_ok = x.link.eq("retained_key") & x.date_match
            rows.append(
                {
                    "cohort": cohort,
                    "Abeta": ab,
                    "subset": name,
                    "spines": n,
                    "animals": x.Animal_ID.nunique(),
                    "slices": x.Slice_ID.nunique(),
                    "retained": (x.lost == 0).sum(),
                    "absent": losses,
                    "unscored": unk,
                    "absent_known": x.lost.mean(),
                    "S7_conflicts": conflict,
                    "min_absent": (losses - conflict) / n if n else np.nan,
                    "max_absent": (losses + unk) / n if n else np.nan,
                    "retained_date_matched": day_ok.sum(),
                    "retained_S7_positive": (day_ok & (x["24h_Hz"] > 0)).sum(),
                    "retained_S7_above_2h": (
                        day_ok & (x["24h_Hz"] > x.POST_Hz_AVG + EPS)
                    ).sum(),
                    "retained_S7_at_least_pre": (
                        day_ok & (x["24h_Hz"] >= x.PRE_Hz_AVG - EPS)
                    ).sum(),
                }
            )
    save(rows, "counts")
    a = d[d.cohort == "F3"]
    rows = []
    for f, t in [("PRE_n", "PRE2_n"), ("POST_n", "POST2_n")]:
        for arm, x in a.groupby("Abeta"):
            q = x[(x[f] > 0) & x[t].notna()]
            zero = q[q[t] == 0]
            rows.append(
                {
                    "earlier": f,
                    "later": t,
                    "Abeta": arm,
                    "first_positive_with_second": len(q),
                    "second_zero": len(zero),
                    "zero_then_positive_post1": (zero.POST_n > 0).sum()
                    if f == "PRE_n"
                    else np.nan,
                }
            )
    save(rows, "repeat_controls")


def paired_stats(x):
    """Descriptive animal-level bootstrap and exact paired sign-flip reference."""
    x = np.asarray(x, float) * 100
    n = len(x)
    assert 0 < n <= 18
    draws = np.random.default_rng(SEED).choice(x, size=(20000, n)).mean(axis=1)
    lo, hi = np.quantile(draws, [0.025, 0.975]) if n >= 5 else (np.nan, np.nan)
    loo = (x.sum() - x) / (n - 1) if n > 1 else np.array([np.nan])
    ref = np.array([0.0])
    for dx in x:
        ref = np.r_[ref + dx, ref - dx]
    return {
        "mice": n,
        "positive": (x > 0).sum(),
        "diff_pp": x.mean(),
        "lo": lo,
        "hi": hi,
        "loo_min": loo.min(),
        "loo_max": loo.max(),
        "p_flip": (np.abs(ref) >= abs(x.sum()) - 1e-10).mean(),
    }


def by_mouse(x, flag):
    sub = x[["Animal_ID", "Slice_ID", "lost"]].assign(exposed=flag)
    by_slice = (
        sub.groupby(["Animal_ID", "Slice_ID", "exposed"])
        .lost.mean()
        .unstack()
        .reindex(columns=[False, True])
        .dropna()
    )
    paired = by_slice.groupby("Animal_ID").mean()
    return paired[True] - paired[False]


def effects(d):
    stats = []
    unit = []

    def record(cohort, ab, name, v):
        if len(v) == 0:
            return
        label = {"cohort": cohort, "Abeta": ab, "comparison": name}
        stats.append(dict(**label, **paired_stats(v)))
        unit.extend(
            dict(**label, animal=animal, diff_pp=dx * 100) for animal, dx in v.items()
        )

    p = read("Fig5Data_PsVue_changes")
    assert not p.duplicated(KEY).any() and not set(p.Slice_ID) & set(d.Slice_ID)
    p["lost"] = p.Survived_at_24h.map({"Y": 0.0, "N": 1.0})
    p["cohort"] = "F5_PS"
    p["high"] = p.DelPsVue_Pre > p.groupby("Slice_ID").DelPsVue_Pre.transform("median")
    np.testing.assert_allclose(
        p.DelPsVue_Pre, p.PSVue_2h_mean / p.PSVue_PRE_mean - 1, atol=1e-9
    )
    for ab, x in p.groupby("Abeta"):
        record("F5_PS", ab, "PS_change_high_minus_low", by_mouse(x, x.high))
    ps = {ab: by_mouse(x, x.high) for ab, x in p.groupby("Abeta")}
    record("F5_PS", "paired", "high_low_interaction", (ps["+"] - ps["-"]).dropna())
    for cohort, x in pd.concat([d, p]).groupby("cohort"):
        # Slice proportions first. Each animal then has equal weight regardless of slice yield.
        z = (
            x.groupby(["Animal_ID", "Slice_ID", "Abeta"])
            .lost.mean()
            .groupby(["Animal_ID", "Abeta"])
            .mean()
            .unstack()
            .dropna()
        )
        if len(z.columns) == 2:
            record(cohort, "both", "Abeta_plus_minus_depleted", z["+"] - z["-"])
    for (cohort, ab), x in d[d.eligible & d.lost.notna()].groupby(["cohort", "Abeta"]):
        for name in ["half", "rise", "zero"]:
            record(cohort, ab, name, by_mouse(x, x[name]))
        if cohort == "F3":
            record(
                cohort, ab, "first_zero", by_mouse(x[x.POST_n.notna()], x.first_zero)
            )
            # Alternative resolution of all suspected conflicts in favor of S7.
            y = x.assign(lost=x.lost.where(x.link != "conflict", 0.0))
            for name in ["half", "rise", "first_zero"]:
                g = y[y.POST_n.notna()] if name == "first_zero" else y
                record(cohort, ab, name + "_S7_priority", by_mouse(g, g[name]))
    save(stats, "paired", INF)
    save(unit, "paired_animals", INF)
    sensitivity(d, p)


def adjusted(x, indicator, pre_col):
    """Pooled within-slice risk differences. Cluster bootstrap recomputes all slopes."""
    src = x.dropna(subset=["lost", "Astrocyte_contact"]).copy()
    base = src[pre_col] / src[pre_col].mean()
    reg = pd.DataFrame(
        {
            "test": src[indicator].astype(float),
            "baseline": base,
            "quadratic": base**2,
            "astro": src.Astrocyte_contact.eq("Y").astype(float),
            "outcome": src.lost,
        }
    )
    z = reg - reg.groupby(src.Slice_ID).transform("mean")
    gram = np.stack(
        [g.to_numpy().T @ g.to_numpy() for _, g in z.groupby(src.Animal_ID)]
    )

    def fit(m):
        return 100 * (np.linalg.pinv(m[..., :-1, :-1]) @ m[..., :-1, -1:])[..., 0, 0]

    rng = np.random.default_rng(SEED)
    weights = rng.multinomial(
        len(gram), np.repeat(1 / len(gram), len(gram)), size=10000
    )
    bs = (weights @ gram.reshape((len(gram), -1))).reshape((-1, 5, 5))
    ids = np.linalg.matrix_rank(bs[:, :-1, :-1]) == 4
    lo, hi = np.quantile(fit(bs[ids]), [0.025, 0.975])
    loo = fit(gram.sum(axis=0) - gram)
    return {
        "n": len(src),
        "mice": len(gram),
        "diff_pp": fit(gram.sum(axis=0)),
        "lo": lo,
        "hi": hi,
        "loo_min": loo.min(),
        "loo_max": loo.max(),
        "full_rank": ids.sum(),
    }


def sensitivity(d, p):
    rows = []
    for (cohort, ab), x in d[d.eligible & (d.cohort != "S5_WT")].groupby(
        ["cohort", "Abeta"]
    ):
        for k in ["half", "rise"]:
            rows.append(
                dict(cohort=cohort, Abeta=ab, var=k, **adjusted(x, k, "PRE_Hz_AVG"))
            )
    for ab, x in p.groupby("Abeta"):
        rows.append(
            dict(
                cohort="F5_PS",
                Abeta=ab,
                var="high",
                **adjusted(x, "high", "PSVue_PRE_mean"),
            )
        )
    save(rows, "adjusted", INF)


def causal_examples():
    """Two data-generating mechanisms reproduce both post-treatment arm means."""
    df = pd.read_csv(HERE / "contact/data/depletion.csv")
    x = df[(df.injury == "Spine-PD") & (df.visit == "Post")]
    rates = x.groupby("arm").loss_pct.mean() / 100
    assert 0 < rates.PLX < rates.Control < 1
    rows = []
    for arm, a in rates.items():
        for model in ["failure_prevented", "clearance_delayed"]:
            failed = a if model == "failure_prevented" else rates.Control
            cleared = a / failed
            rows.append(
                {
                    "model": model,
                    "arm": arm,
                    "mean_disappearance": a,
                    "true_failure": failed,
                    "prob_cleared_given_failure": cleared,
                    "predicted_absence": failed * cleared,
                    "visible_but_failed": failed * (1 - cleared),
                    "still_working": 1 - failed,
                }
            )
    save(rows, "same_observations", SIM)


def rate_checks():
    rows = []
    for f, r, h in itertools.product(
        [0.1, 0.65, 1.0], [0.001, 0.01, 0.1], [0.25, 1.0, 24.0]
    ):
        annual = -math.log(0.94) / 2
        # Balance losses per survivor-year with the flux of all exits from the stalled pool.
        rescued = r * 8766 * math.log(2) / h
        lost = annual * f
        q = lost / (lost + rescued)
        rows.append(
            {
                "fraction_attributed": f,
                "occupancy": r,
                "recovery_half_h": h,
                "losses_per_survivor_year": lost,
                "recoveries_per_survivor_year": rescued,
                "p_per_entry": q,
                "one_in": 1 / q,
            }
        )
    save(rows, "rate_rebuilt", SIM)
    q = 1 / 3020
    n = math.ceil(math.log(0.05) / math.log1p(-q))
    save(
        [
            {
                "independent_complete_entries": k,
                "nominal_rate": q,
                "expected_losses": k * q,
                "chance_any_loss": -math.expm1(k * math.log1p(-q)),
                "upper95_if_no_loss": -math.expm1(math.log(0.05) / k),
            }
            for k in [3, 11, 100, 1000, 3020, n, 30200]
        ],
        "rare_event_design",
        INF,
    )


def main(online=False):
    OUT.mkdir(exist_ok=True)
    verify(online)
    d = assemble()
    summarize(d)
    effects(d)
    rate_checks()
    causal_examples()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--fetch",
        action="store_true",
        help="Also compare the public files byte for byte",
    )
    main(parser.parse_args().fetch)
