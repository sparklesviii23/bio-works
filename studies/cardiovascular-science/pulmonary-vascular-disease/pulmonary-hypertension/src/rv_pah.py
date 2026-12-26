"""Cross-check alternate PAH deposition and clinical annotation. Do not equate profiles to donors."""

from common import *
from rvdata import *
import re

rng = np.random.default_rng(8143)
x = meta(geo(240921))
p = geo(240921, "processed-data-human.xlsx")


def cached(path, tab, key):
    dst = Path("cache/" + key + ".parquet")
    if not dst.exists():
        pd.read_excel(path, sheet_name=tab, index_col=0).to_parquet(dst)
    return pd.read_parquet(dst)


c = cached(p, 1, "240921")
u = cached(supp(25), 0, "article240921")
print(
    "same count matrix?",
    c.shape,
    u.shape,
    (c == u).all().all()
    if c.index.equals(u.index) and c.columns.equals(u.columns)
    else "different axes",
)
x.index = x.title.map(
    lambda a: (
        a[3:]
        if a.startswith(("RV-Control_", "RV-Compensated_", "RV-Decompensated_"))
        else a
    )
)
assert set(c.columns) == set(x.index) and c.index.is_unique
x = x.loc[c.columns]
x["group"] = x["primary disease_characterization"].str.split().str[0]
x["series"] = x.index.str.startswith("RV-").astype(int)
x["name"] = np.select(
    [
        x.index.str.contains("Normal|Control"),
        x.index.str.contains("Decompensated|Failing"),
    ],
    ["Normal", "Decompensated"],
    default="Compensated",
)
x["disagree"] = x.name != x.group
m = pd.read_csv(PR / "p4/data/map.csv").set_index("0")["1"]
old = pd.read_csv(PR / "p4/data/GSE198618_Normalized_Counts_RV_ALL.csv.gz", index_col=0)
common = c.index.intersection(old.index)
good = common[
    (c.loc[common].median(axis=1) > 15)
    & (old.loc[common].std(axis=1) > 0.15)
    & (~m.reindex(common).isin(S))
]
Y = np.log2(c.div(c.sum(axis=0), axis=1) * 1e6 + 1)
# Use gene-wise centered, scaled profiles, excluding the full target panel.
x1 = standard(Y.loc[good].T)
x2 = standard(old.loc[good].T)
ok = np.isfinite(x1).all() & np.isfinite(x2).all()
cor = np.corrcoef(x1.loc[:, ok].values, x2.loc[:, ok].values)[: len(x), len(x) :]
x["match"] = cor.max(axis=1)
x["margin"] = x.match - np.sort(cor, axis=1)[:, -2]
x["mutual"] = np.argmax(cor, axis=0)[np.argmax(cor, axis=1)] == np.arange(len(x))
x["flag"] = (x.match > 0.55) & (x.margin > 0.15) & x.mutual
q = (
    x.groupby("series")
    .agg(
        n=("series", "size"),
        conflict=("disagree", "sum"),
        med_corr=("match", "median"),
        min_corr=("match", "min"),
        max_corr=("match", "max"),
        flag=("flag", "sum"),
        med_margin=("margin", "median"),
    )
    .reset_index()
)
q["genes_used"] = ok.sum()
q["matrix_equal"] = c.equals(u)
print(q.to_string(index=False), flush=True)
save(q, "rv_overlap")


def symbols(e):
    m0 = m.reindex(e.index).replace({"CTGF": "CCN2", "CYR61": "CCN1"})
    v = e.copy()
    v.index = m0
    v = v[v.index.notna()]
    return v.loc[~v.index.duplicated(keep=False)].T


y = symbols(Y)
o = symbols(old)
for a in [y, o]:
    assert set(S) <= set(a)
data = []
for name, ix, grp in [
    ("primary", x.group != "Normal", "group"),
    ("name sensitivity", x.group != "Normal", "name"),
    ("drop discordance", (x.group != "Normal") & ~x.disagree, "group"),
    ("low similarity subset", (x.group != "Normal") & ~x.flag, "group"),
    ("series 1", (x.group != "Normal") & (x.series == 0), "group"),
    ("series 2", (x.group != "Normal") & (x.series == 1), "group"),
]:
    sub = x[ix]
    g = sub[grp].eq("Decompensated").astype(int)
    if g.sum() < 2 or len(g) - g.sum() < 2:
        continue
    s = sc(y.loc[ix])
    p = stats.mannwhitneyu(s[g == 1], s[g == 0], method="exact").pvalue
    data.append(
        dict(
            test=name,
            n1=int(g.sum()),
            n0=int(len(g) - g.sum()),
            rho=stats.spearmanr(s, g).statistic,
            p=p,
            **auc_ci(s, g, rng),
            diff=s[g == 1].mean() - s[g == 0].mean(),
        )
    )
g0 = ~o.index.str.startswith("Control")
g = o[g0].index.str.startswith("Decompensated")
for v in [True, False]:
    s = sc(o)[g0] if v else sc(o[g0])
    data.append(
        dict(
            test="198618 " + ("all scaling" if v else "case scaling"),
            n1=g.sum(),
            n0=(~g).sum(),
            rho=stats.spearmanr(s, g).statistic,
            p=stats.mannwhitneyu(s[g], s[~g], method="exact").pvalue,
            **auc_ci(s, g, rng),
            diff=s[g].mean() - s[~g].mean(),
        )
    )
a = pd.DataFrame(data)
print(a.round(5).to_string(index=False))
save(a, "rv_pah")
# Local data only for joint exploratory contrasts. Never released with IDs.
for key, yy, gr in [
    (
        "240921",
        y.loc[x.group != "Normal"],
        x.loc[x.group != "Normal", "group"].eq("Decompensated").values,
    ),
    ("198618", o[g0], g),
]:
    yy.copy().assign(outcome=gr.astype(int)).to_parquet(
        "cache/" + key + "_symbols.parquet"
    )
