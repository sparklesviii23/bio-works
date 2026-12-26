"""Fixed RV test. Run from the ph-audit directory. All values are tissue associations."""

from common import *
from geo import geo, meta
from scipy.spatial import cKDTree

rng = np.random.default_rng(20261215)
d = meta(geo(345645))
d.index = d.title.str.split("_").str[1]
c = pd.read_csv(geo(345645, "gene_counts.csv.gz"), index_col=0).T
assert (
    c.columns.is_unique
    and c.index.is_unique
    and d.index.is_unique
    and set(c.index) == set(d.index)
)
assert c.shape == (142, 30123) and (c >= 0).all().all()
c = c.loc[d.index]
d["group"] = d["disease state"]
d["pool"] = d["library prep_pool"]
d["run"] = d["sequencing run"]
d["batch"] = d.pool + "_" + d.run
d.rin = pd.to_numeric(d.rin)
d["size"] = c.sum(axis=1)
assert d["size"].min() > 0
t = c.div(d["size"], axis=0) * 1e6
raw = np.log2(t + 1)


def mods(a, cols):
    return pd.get_dummies(a[cols], drop_first=True, dtype=float)


def permutations(score, group, batch, it=49999):
    # Under conditional label exchangeability within joint technical strata.
    # Fixed centered statistic is the joint-stratum OLS coefficient numerator.
    y = np.asarray(score - score.groupby(batch).transform("mean"))
    g = np.asarray(group)
    v = abs(g @ y)
    perm = np.zeros(it)
    for k in np.unique(batch):
        i = np.where(batch == k)[0]
        m = int(g[i].sum())
        if m == 0 or m == len(i):
            continue
        chips = rng.random((it, len(i)))
        perm += y[i][np.argpartition(chips, m, axis=1)[:, :m]].sum(axis=1)
    return (1 + (np.abs(perm) >= v - 1e-10).sum()) / (it + 1)


def test(hi, lo):
    ix = d.group.isin([hi, lo])
    dm = d[ix]
    X = raw[ix]
    g = dm.group.eq(hi).astype(float)
    z = mods(dm, ["pool", "run"])
    score = sc(X)
    out = dict(
        contrast=hi + "-" + lo,
        high_n=int(g.sum()),
        low_n=int(len(g) - g.sum()),
        **estimate(score, g, z),
        **auc_ci(score, g, rng),
        perm_p=permutations(score, g, dm.batch),
    )
    return out


tests = pd.DataFrame(
    [test(*pair) for pair in [("RVF", "pRV"), ("pRV", "NF"), ("RVF", "NF")]]
)
tests["q_secondary"] = np.r_[np.nan, bh(tests.p.iloc[1:])]
save(tests, "rv_primary")
print(tests.round(5).to_string(index=False), flush=True)
ix = d.group.ne("NF")
dm = d[ix]
X = raw[ix]
g = dm.group.eq("RVF").astype(float)
z = mods(dm, ["pool", "run"])
s = sc(X)
rob = []


def fit(label, y, z=z, group=g):
    rob.append(dict(model=label, **estimate(y, group, z)))


fit("fixed", s)
fit("unadjusted", s, None)
fit("joint batch", s, mods(dm, ["batch"]))
fit("plus RIN", s, np.c_[z, dm.rin])
fit("plus log library size", s, np.c_[z, np.log(dm["size"])])
for k in ("A", "B"):
    j = (dm.pool == k) & (dm.run == dm.run.mode()[0])
    fit("main run " + k, sc(X.loc[j]), None, g[j])
j = dm.run == dm.run.mode()[0]
fit("main run", sc(X.loc[j]), mods(dm[j], ["pool"]), g[j])
for gene in S:
    fit("omit " + gene, sc(X, [x for x in S if x != gene]))
for name, genes in [
    ("fibroblast", F),
    ("myocyte", K),
    ("endothelial", E),
    ("natriuretic", N),
]:
    fit("plus " + name, s, np.c_[z, sc(X, genes)])
fit("plus 3 markers", s, np.c_[z, sc(X, F), sc(X, K), sc(X, E)])
fit("plus 3 markers + RIN", s, np.c_[z, sc(X, F), sc(X, K), sc(X, E), dm.rin])
fit("include NF in scaling", sc(raw)[ix])
fit("log2 CPM plus 0.1", sc(np.log2(t[ix] + 0.1)))
# Median of count ratios for transcripts strictly positive in every compared sample.
cx = c[ix]
pos = cx.loc[:, cx.min() > 0]
sf = (pos / np.exp(np.log(pos).mean())).median(axis=1)
fit("median ratio", sc(np.log2(cx.div(sf, axis=0) + 1)))
fit("rank transform", sc(X[S].rank()))
save(rob, "rv_sensitivity")
out = []
for k, genes in list(PANELS.items())[1:] + [(j, [j]) for j in S + M + N]:
    y = sc(X, genes)
    out.append(
        dict(
            readout=k,
            **estimate(y, g, z),
            rho=stats.spearmanr(s, y).statistic,
            **auc_ci(y, g, rng),
        )
    )
r = pd.DataFrame(out)
r["q"] = bh(r.p)
save(r, "rv_exploratory")
# Transcript-level expression- and SD-matched benchmark, not a randomization p-value.
valid = (X.std() > 0) & (t[ix].gt(1).mean() >= 0.5)
h = pd.DataFrame({"mean": X.mean()[valid], "sd": X.std()[valid]})
h = standard(h)
pool = h.drop(index=S)
dist, neighbors = cKDTree(pool.to_numpy()).query(h.loc[S], k=120)
J = np.array([rng.choice(u, 12000) for u in neighbors]).T
J = J[np.all(np.diff(np.sort(J, axis=1), axis=1) != 0, axis=1)][:10000]
assert len(J) == 10000
Z = standard(X[pool.index]).values
cov = np.c_[np.ones(len(z)), z]
u = np.asarray(g) - cov @ np.linalg.lstsq(cov, g, rcond=None)[0]
w = u / (u @ u)


def metric(y):
    return (w @ y) / np.std(y, axis=0, ddof=1)


ms = []
for j in np.array_split(J, 25):
    ms.extend(metric(Z[:, j].mean(axis=2)))
obs = metric(s)
save(
    [
        dict(
            n=len(ms),
            obs=obs,
            fraction_ge=np.mean(ms >= obs),
            fraction_abs=np.mean(np.abs(ms) >= abs(obs)),
            median=np.median(ms),
            p025=np.quantile(ms, 0.025),
            p975=np.quantile(ms, 0.975),
            max_match_dist=dist.max(),
        )
    ],
    "rv_matched",
)
save(pd.DataFrame({"std_effect": ms}), "rv_null")
summary = (
    d.groupby(["group", "pool", "run"])
    .agg(
        n=("group", "size"),
        min_library=("size", "min"),
        max_library=("size", "max"),
        rin_min=("rin", "min"),
        rin_max=("rin", "max"),
    )
    .reset_index()
)
save(summary, "rv_qc")
# Group-level display data, rounded only at output. No donor IDs.
save(
    pd.DataFrame(
        {
            "group": dm.group,
            "score": s,
            "matrix3": sc(X, A),
            "other4": sc(X, B),
            "fibro": sc(X, F),
        }
    ).sort_values(["group", "score"]),
    "rv_display",
)
