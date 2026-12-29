"""Rebuild empirical constraints directly from the frozen source columns."""

import warnings
import numpy as np
import pandas as pd
import openpyxl
from scipy.stats import false_discovery_control, binomtest
from physiology import write, ROOT, DATA, BOUND, PRE, HUM


def shroff():
    t = pd.read_csv(DATA / "shroff2c.csv")
    t["relative"] = 2 * (t.y0 - t.bar_y) / (t.y0 - t.y2)
    write("synapse", t, HUM)
    x = pd.read_excel(ROOT / "structure/data/shroff.xlsx", sheet_name="Supp Table 4")
    x["own_q"] = false_discovery_control(x.PValue)
    x["percentile"] = 100 * x.logFC.rank(pct=True)
    x["fold"] = 2**x.logFC
    z = x.set_index("gene_name")
    genes = "Ano3 Kcnt1 Kcnt2 Kcnn4 Orai1 Itpr1 Ano6 Sv2a Atp11a Atp11c Gapdh".split()
    write("synaptosomes", z.loc[z.index.isin(genes)].reindex(genes).reset_index(), PRE)
    w = pd.read_excel(ROOT / "structure/data/shroff.xlsx", sheet_name="Supp Table 8")
    write("screen", w.loc[w.gene.isin([g.upper() for g in genes])], PRE)


def isoforms():
    x = pd.read_csv(DATA / "forms.csv").iloc[:3]
    fits = []
    rows = []
    for name, y in [
        ("primary", x.ps_percent.values),
        ("discussion", x.alt_ps.values),
        ("background", x.ps_percent.values - [0.5, 0, 0]),
    ]:
        v = x.surface.values
        haz = -np.log1p(-y / 100)
        for k, r in [("shared groove", np.ones(3)), ("surface", v), ("common hazard", v)]:
            t = haz if k == "common hazard" else y
            func = (lambda a: -100 * np.expm1(-a)) if k == "common hazard" else (lambda a: a)
            pred = func(r * (r @ t) / (r @ r))
            loo = func(r * (r @ t - r * t) / (r @ r - r**2))
            fits.append(
                dict(
                    target=name,
                    model=k,
                    rmse=np.mean((pred - y) ** 2) ** 0.5,
                    loo_rmse=np.mean((loo - y) ** 2) ** 0.5,
                    one=pred[0],
                    two=pred[1],
                    three=pred[2],
                )
            )
        ratio = haz[0] * v[2] / (haz[2] * v[0])
        for e in [0, 0.05, 0.1, 0.15, 0.2, 0.25]:
            lo = (
                -np.log1p(-y[0] * (1 - e) / 100)
                * v[2]
                * (1 - e)
                / (-np.log1p(-y[2] * (1 + e) / 100) * v[0] * (1 + e))
            )
            rows.append(
                dict(
                    target=name,
                    relative_error=e,
                    per_surface_1_3=ratio,
                    worst_case_1_3=lo,
                    surface_ratio=v[0] / v[2],
                    raw_ratio=y[0] / y[2],
                    power=np.log(y[0] / y[2]) / np.log(v[0] / v[2]),
                    **{"yield_" + str(i + 1): h for i, h in enumerate(haz / v)},
                )
            )
    write("form_fits", fits, BOUND)
    write("form_bounds", rows, BOUND)


def mouse():
    warnings.filterwarnings(
        "ignore", message="wmf image format is not supported.*", module="openpyxl.reader.drawings"
    )
    f = openpyxl.load_workbook(DATA / "2E-F.xlsx", data_only=True)["Figure 2F"]
    g = openpyxl.load_workbook(DATA / "2G-H.xlsx", data_only=True)
    obs = []
    ps = []

    def col(sh, c, first, last=None):
        return np.array([v.value for v in sh[c][first - 1 : last] if v.value is not None], float)

    for block, letters in enumerate(["BC", "EF", "HI"], 1):
        for c, group in zip(letters, ["negative", "positive"]):
            v = col(f, c, 3, 82)
            ps.append(
                dict(block=block, ps=group, n=len(v), active=(v > 0).sum(), median=np.median(v))
            )
        sh = g["frequency #" + str(block)]
        for arm, abc in zip(["alone", "microglia", "masked"], ["BCD", "FGH", "JKL"]):
            for c, h in zip(abc, [0, 24, 48]):
                z = col(sh, c, 5)
                assert np.median(z) == sh[c + "3"].value
                obs.append(
                    dict(
                        arm=arm,
                        block=block,
                        hour=h,
                        n=len(z),
                        median=np.median(z),
                        mean=z.mean(),
                        active=(z > 0).mean(),
                        above10=(z > 10).mean(),
                    )
                )
    write("ps_active", ps, PRE)
    x = write("mouse_activity", obs, PRE)
    assert x.n.sum() == 2524
    dif = []
    for feature in ["mean", "median", "active", "above10"]:
        wide = x.pivot(index="block", columns=["arm", "hour"], values=feature)
        a = wide.loc[:, "masked"] - wide.loc[:, "microglia"]
        for hour in [24, 48]:
            b = a[hour] - a[0]
            dif.append(
                dict(
                    feature=feature,
                    h=hour,
                    raw=a[hour].mean(),
                    adjusted=b.mean(),
                    low=b.min(),
                    high=b.max(),
                    sign_p=binomtest(sum(b > 0), len(b)).pvalue,
                    **{"block" + str(i): j for i, j in b.items()},
                )
            )
    write("mask_contrasts", dif, BOUND)


if __name__ == "__main__":
    shroff()
    isoforms()
    mouse()
