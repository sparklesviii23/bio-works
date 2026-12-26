"""Definitions shared by independent reanalyses."""

import numpy as np, pandas as pd
from scipy import stats
from pathlib import Path
import statsmodels.api as sm
from statsmodels.stats.multitest import multipletests

S = "YAP1 WWTR1 LOX LOXL2 COL1A1 CCN2 CCN1".split()
A = ["LOX", "LOXL2", "COL1A1"]
B = [g for g in S if g not in A]
F = ["DCN", "LUM", "PDGFRA"]
K = ["TNNT2", "MYH6", "MYH7"]
E = ["PECAM1", "VWF", "CDH5"]
M = ["PPARGC1A", "CPT1B", "ACADM", "PDK4", "CD36"]
N = ["NPPA", "NPPB"]
PANELS = {
    "seven": S,
    "matrix3": A,
    "other4": B,
    "fibroblast": F,
    "myocyte": K,
    "endothelial": E,
    "metabolic": M,
    "natriuretic": N,
}
PR = Path("cache/prior")
R = Path("results")


def standard(x):
    return (x - x.mean()) / x.std(ddof=1)


def sc(x, g=S):
    z = standard(x[g])
    assert np.isfinite(z).all().all(), g
    return z.mean(axis=1)


def estimate(y, grp, x=None):
    if x is None:
        x = np.zeros((len(y), 0))
    X = np.column_stack([np.ones(len(y)), grp, x]).astype(float)
    assert np.isfinite(X).all() and np.isfinite(y).all()
    assert np.linalg.matrix_rank(X) == X.shape[1], X.shape
    m = sm.OLS(np.asarray(y), X).fit(cov_type="HC3", use_t=True)
    lo, hi = m.conf_int()[1]
    return dict(
        n=len(y),
        beta=m.params[1],
        se=m.bse[1],
        low=lo,
        high=hi,
        p=m.pvalues[1],
        std=m.params[1] / np.std(y, ddof=1),
    )


def bh(p):
    p = np.asarray(p)
    o = np.full(p.shape, np.nan)
    where = np.isfinite(p)
    if where.sum():
        o[where] = multipletests(p[where], method="fdr_bh")[1]
    return o


def auc_ci(score, g, rng, n=10000):
    a = np.asarray(score)[np.asarray(g) == 1]
    b = np.asarray(score)[np.asarray(g) == 0]
    kernel = (a[:, None] > b) * 1.0 + 0.5 * (a[:, None] == b)
    u = kernel.mean()
    ra = rng.multinomial(len(a), np.repeat(1 / len(a), len(a)), size=n)
    rb = rng.multinomial(len(b), np.repeat(1 / len(b), len(b)), size=n)
    lo, hi = np.quantile(
        ((ra @ kernel) * rb).sum(axis=1) / (len(a) * len(b)), [0.025, 0.975]
    )
    return dict(auc=u, auc_lo=lo, auc_hi=hi)


def save(d, name):
    pd.DataFrame(d).to_csv(R / (name + ".csv"), index=False, float_format="%.10g")
