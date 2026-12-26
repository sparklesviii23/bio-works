"""Exploratory analyses of the 2026 adult RV hemodynamic supplement."""

from common import *
from rvdata import *
import itertools

t = pd.read_excel(supp(3), sheet_name=1, header=3)
h = pd.read_excel(supp(3), sheet_name=2, header=3)
d = meta(geo(345645))
d["sample"] = d.title.str.split("_").str[1]
d["patient_id"] = d["sample"].str[1:].astype(int)
b = d.merge(t, on="patient_id", validate="1:1").merge(
    h, on=["patient_id", "group"], validate="1:1"
)
assert len(b) == 142 and b["disease state"].equals(b.group)
assert (np.abs(b.rin.astype(float) - b.RIN) < 1e-4).all()
b = b[b.group != "NF"].reset_index(drop=True)
c = (
    pd.read_csv(geo(345645, "gene_counts.csv.gz"), index_col=0)
    .T.loc[b["sample"]]
    .reset_index(drop=True)
)
Y = np.log2(c.div(c.sum(axis=1), axis=0) * 1e6 + 1)
b["score"] = sc(Y)
b["fem"] = b.sex.eq("Female").astype(float)
b["poolB"] = b["library prep_pool"].eq("B").astype(float)
b["RVF"] = b.group.eq("RVF").astype(float)
b["ICM"] = b.etiology.eq("ICM").astype(float)
b["run2"] = b["sequencing run"].ne(b["sequencing run"].mode()[0]).astype(float)
b["poolInter"] = b.poolB * b.RVF
b["sexInter"] = b.fem * b.RVF
b["maleX"] = b.fem * b.score
b["scoreZ"] = standard(b.score)
b["fibro"] = sc(Y, F)
b["heart"] = sc(Y, K)
b["endo"] = sc(Y, E)
b["logdepth"] = np.log(c.sum(axis=1))
b["nt"] = sc(Y, N)
b["sept"] = b.PA_systolic_mmHg - b.PA_diastolic_mmHg
b["valid_m"] = b.PA_mean_mmHg.between(b.PA_diastolic_mmHg, b.PA_systolic_mmHg)
b["calc"] = (b.PA_mean_mmHg - b.PCWP_mmHg) / b.cardiac_index
b["usable"] = b.valid_m & (b.PVRI > 0) & ((b.calc - b.PVRI).abs() <= 0.05)
b["m_valid"] = b.PA_mean_mmHg.where(b.valid_m)
b["pvri_valid"] = b.PVRI.where(b.usable)
print(
    "data flags",
    len(b),
    b.PA_mean_mmHg.isna().sum(),
    (~b.valid_m & b.PA_mean_mmHg.notna()).sum(),
    (b.PVRI <= 0).sum(),
    b.usable.sum(),
)
save(
    [
        dict(
            n=len(b),
            m_missing=b.PA_mean_mmHg.isna().sum(),
            m_zero=b.PA_mean_mmHg.eq(0).sum(),
            m_outside=(~b.valid_m & b.PA_mean_mmHg.notna()).sum(),
            nonpos_pvri=(b.PVRI <= 0).sum(),
            coherent=b.usable.sum(),
            no_CI=b.cardiac_index.isna().sum(),
            coherent_postcap=(
                b.usable & (b.PCWP_mmHg > 15) & (b.PA_mean_mmHg > 20)
            ).sum(),
        )
    ],
    "rv_hemo_qc",
)
tech = ["poolB", "run2"]
cov = ["age", "fem", "ICM", "RIN"]
both = tech + cov
data = []


def reg(name, y, x, adj, ix=True):
    df = (b if ix is True else b.loc[ix])[[y, x] + adj].dropna()
    a = estimate(df[y], df[x], df[adj])
    data.append(dict(name=name, y=y, x=x, covariates="+".join(adj), **a))


for pool in (0, 1):
    for plus in [False, True]:
        reg(
            ("A", "B")[pool] + (" adjusted" if plus else ""),
            "score",
            "RVF",
            cov if plus else [],
            (b.poolB == pool) & (b.run2 == 0),
        )
reg("interaction main run", "score", "poolInter", ["poolB", "RVF"], b.run2 == 0)
reg("interaction all", "score", "poolInter", tech + ["RVF"])
reg("interaction adjusted", "score", "poolInter", both + ["RVF"])
reg(
    "interaction + markers",
    "score",
    "poolInter",
    both + ["RVF", "fibro", "endo", "heart", "logdepth"],
)
reg("adjusted main", "score", "RVF", both)
reg("sex interaction", "score", "sexInter", both + ["RVF"])
reg("sex difference", "score", "fem", [k for k in both if k != "fem"] + ["RVF"])
reg("CI sex interaction", "cardiac_index", "maleX", both + ["score"])
for f in (
    "cardiac_index",
    "RAP_mmHg",
    "RAP_PCWP_ratio",
    "m_valid",
    "PCWP_mmHg",
    "pvri_valid",
    "PA_systolic_mmHg",
):
    reg("continuous " + f, f, "scoreZ", both)
reg(
    "CI with loading",
    "cardiac_index",
    "scoreZ",
    both + ["PCWP_mmHg", "PA_systolic_mmHg"],
)
reg("CI within label", "cardiac_index", "scoreZ", both + ["RVF"])
for p in (0, 1):
    reg("CI pool " + str(p), "cardiac_index", "scoreZ", cov, b.poolB.eq(p))
reg("CI plus natriuretic", "cardiac_index", "scoreZ", both + ["nt"])
out = pd.DataFrame(data)
out["q"] = bh(out.p)
save(out, "rv_hemo")
print(
    out.iloc[[0, 2, 4, 6, 8, 9, 12, 19]][["name", "n", "beta", "low", "high", "p", "q"]]
    .round(5)
    .to_string(index=False)
)


# Does interaction also appear in unrelated genes? Exploratory specificity check.
def genecheck():
    valid = Y.loc[:, Y.std().gt(0) & Y.gt(1).mean().ge(0.5)]
    X = np.column_stack([np.ones(len(b)), b.poolInter, b[both + ["RVF"]]])
    w = np.linalg.pinv(X)[1]
    sv = (w @ valid) / valid.std().values
    return dict(
        n=len(sv),
        std_interaction=w @ b.score / b.score.std(),
        fraction_as_extreme=np.mean(np.abs(sv) >= abs(w @ b.score / b.score.std())),
        genes_same_sign=np.mean(sv < 0),
        fraction7_same_sign=np.mean(w @ Y[S] < 0),
    )


save([genecheck()], "rv_heterogeneity")
# Observational near-pairs, no outcome claim. Match maximum cardinality, no reuse.
from scipy.optimize import linear_sum_assignment

j = b.loc[b.usable]
pa = j.loc[j.RVF == 1]
pb = j.loc[j.RVF == 0]


def matdiff(k):
    return np.abs(pa[k].values[:, None] - pb[k].values)


u, v = matdiff("PA_mean_mmHg"), matdiff("PVRI")
pairs = []
for a, l in [(0, 0.05), (1, 0.25), (2, 0.5), (3, 1)]:
    cost = u / max(a, 1) + v / l
    cost[(u > a) | (v > l + 1e-10)] = 1e6
    m, n = linear_sum_assignment(cost)
    use = cost[m, n] < 1e5
    aa = pa.iloc[m[use]]
    bb = pb.iloc[n[use]]
    pairs.append(
        dict(
            margin_mPAP=a,
            margin_PVRI=l,
            n_pairs=len(aa),
            cases=len(pa),
            references=len(pb),
            mean_abs_mPAP=u[m[use], n[use]].mean() if use.any() else np.nan,
            mean_abs_PVRI=v[m[use], n[use]].mean() if use.any() else np.nan,
            **{
                "delta_" + k: np.median(aa[k].values - bb[k].values)
                if len(aa)
                else np.nan
                for k in ["cardiac_index", "RAP_mmHg", "PCWP_mmHg", "score"]
            },
        )
    )
save(pairs, "rv_near_pairs")
# Within-study respiration, groups from supplied worksheets, not linked by row.
data = []
for i in [1, 2, 3, 4, 5]:
    file = pd.ExcelFile(supp(35))
    c = pd.read_excel(file, sheet_name=i)
    c.columns = ["NF", "pRV", "RVF"]
    for hi, lo in [("RVF", "pRV"), ("pRV", "NF"), ("RVF", "NF")]:
        u = c[hi].dropna()
        v = c[lo].dropna()
        rr = stats.ttest_ind(u, v, equal_var=False)
        ci = rr.confidence_interval()
        data.append(
            dict(
                endpoint=file.sheet_names[i],
                contrast=hi + "-" + lo,
                n1=len(u),
                n0=len(v),
                mean1=u.mean(),
                mean0=v.mean(),
                delta=u.mean() - v.mean(),
                low=ci.low,
                high=ci.high,
                p=rr.pvalue,
                rank_p=stats.mannwhitneyu(u, v, method="exact").pvalue,
            )
        )
out = pd.DataFrame(data)
out["q"] = bh(out.p)
save(out, "respiration")
