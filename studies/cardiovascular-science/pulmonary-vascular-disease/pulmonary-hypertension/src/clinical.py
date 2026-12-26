"""Small-sample multimodal benchmarking. No individual forecasts exported."""

from common import *
from rvdata import *
from scipy.optimize import linear_sum_assignment
from itertools import combinations


def datasets():
    b = pd.read_csv(PR / "p4/results/linked.csv")
    w = pd.read_excel(PR / "p4/data/tables4.xlsx", sheet_name=9)
    w = w[w.iloc[:, 3].notna()].set_index("Patient ID")
    assert len(b) == len(w) == 71 and w.index.is_unique and b["Patient ID"].is_unique
    for i, k in {
        19: "TAPSE",
        20: "diam",
        21: "RAP",
        23: "CI",
        26: "PVR",
        27: "mPAP",
        28: "BNP",
        29: "age",
        30: "sex",
        31: "GFR",
        35: "sPAP",
    }.items():
        assert np.allclose(
            b[k],
            pd.to_numeric(w.iloc[:, i].reindex(b["Patient ID"]), errors="coerce"),
            equal_nan=True,
        ), k
    b["female"] = b.sex.eq(3).astype(float)
    b["nt"] = np.log(b.BNP)
    b["score"] = sc(b)
    t = pd.read_excel(supp(3), sheet_name=1, header=3)
    h = pd.read_excel(supp(3), sheet_name=2, header=3)
    d = meta(geo(345645))
    d["sample"] = d.title.str.split("_").str[1]
    d["patient_id"] = d["sample"].str[1:].astype(int)
    a = d.merge(t, on="patient_id", validate="1:1").merge(
        h, on=["patient_id", "group"], validate="1:1"
    )
    a = a[a.group != "NF"].reset_index(drop=True)
    a["female"] = a.sex.eq("Female").astype(float)
    a = a.rename(
        columns={"PA_systolic_mmHg": "sPAP", "cardiac_index": "CI", "RAP_mmHg": "RAP"}
    )
    c = (
        pd.read_csv(geo(345645, "gene_counts.csv.gz"), index_col=0)
        .T.loc[a["sample"]]
        .reset_index(drop=True)
    )
    v = np.log2(c.div(c.sum(axis=1), axis=0) * 1e6 + 1)
    a[S] = v[S]
    a["score"] = sc(a)
    return b, a


def dsgn(d, cols):
    return np.c_[np.ones(len(d)), d[cols].values.astype(float)]


def fit(a, b, cols):
    X = dsgn(a, cols)
    w = np.linalg.lstsq(X, a.CI, rcond=None)[0]
    assert np.linalg.matrix_rank(X) == X.shape[1]
    return dsgn(b, cols) @ w


def errors(label, name, y, p):
    y = np.asarray(y)
    e = y - p
    slope = stats.linregress(p, y).slope if np.std(p) > 1e-10 else np.nan
    return dict(
        test=label,
        model=name,
        n=len(y),
        RMSE=np.sqrt(np.mean(e**2)),
        MAE=np.mean(abs(e)),
        bias=np.mean(p - y),
        r2=1 - np.sum(e**2) / np.sum((y - y.mean()) ** 2),
        slope=slope,
        rho=stats.spearmanr(p, y).statistic if np.std(p) > 1e-10 else np.nan,
    )


def compare(b, a):
    baseline = ["age", "female", "sPAP"]
    out = []
    delta = []
    rng = np.random.default_rng(202612)
    for label, cols in [("common", baseline), ("with RAP", baseline + ["RAP"])]:
        for direction, tr, te in [("CTEPH to LVF", b, a), ("LVF to CTEPH", a, b)]:
            j = tr.dropna(subset=["CI"] + cols)
            k = te.dropna(subset=["CI"] + cols)
            p0 = fit(j, k, cols)
            p1 = fit(j, k, cols + ["score"])
            for pred, name in [
                (p0, label),
                (p1, label + " + RNA"),
                (np.full(len(k), j.CI.mean()), label + " training mean"),
            ]:
                out.append(dict(n_train=len(j), **errors(direction, name, k.CI, pred)))
            y = k.CI.values
            r0 = (y - p0) ** 2
            r1 = (y - p1) ** 2
            idx = rng.integers(len(y), size=(10000, len(y)))
            ds = np.sqrt(r1[idx].mean(axis=1)) - np.sqrt(r0[idx].mean(axis=1))
            delta.append(
                dict(
                    test=direction,
                    model=label,
                    n=len(y),
                    change=np.sqrt(r1.mean()) - np.sqrt(r0.mean()),
                    low=np.quantile(ds, 0.025),
                    high=np.quantile(ds, 0.975),
                )
            )
    save(out, "ci_transport")
    print(pd.DataFrame(delta).round(4).to_string(index=False), flush=True)
    labs = ["nt", "GFR"]
    echo = ["TAPSE", "diam"]
    models = {
        "clinical": baseline,
        "clinical + labs": baseline + labs,
        "clinical + echo": baseline + echo,
        "clinical + both": baseline + labs + echo,
        "both + RNA": baseline + labs + echo + ["score"],
    }
    u = b.dropna(subset=["CI"] + baseline + labs + echo).copy()
    out = []
    base = None
    for name, cols in models.items():
        pred = []
        for i in u.index:
            a1 = u.drop(i)
            b1 = u.loc[[i]]
            if "score" in cols:
                # No use of the held-out patient's expression to scale training features.
                b1 = b1.copy()
                a1["score"] = sc(a1)
                b1["score"] = ((b1[S] - a1[S].mean()) / a1[S].std()).mean(axis=1)
            pred.append(fit(a1, b1, cols)[0])
        p = np.array(pred)
        out.append(errors("CTEPH leave-one-out", name, u.CI, p))
        if base is None:
            base = p.copy()
        idx = rng.integers(len(u), size=(10000, len(u)))
        l0 = (u.CI.values - base) ** 2
        l1 = (u.CI.values - p) ** 2
        diff = np.sqrt(l1[idx].mean(axis=1)) - np.sqrt(l0[idx].mean(axis=1))
        delta.append(
            dict(
                test="CTEPH leave-one-out",
                model=name,
                n=len(u),
                change=np.sqrt(l1.mean()) - np.sqrt(l0.mean()),
                low=np.quantile(diff, 0.025),
                high=np.quantile(diff, 0.975),
            )
        )
    save(delta, "ci_rmse_differences")
    save(out, "ci_internal")
    print(
        pd.DataFrame(out)[["model", "n", "RMSE", "r2", "slope"]]
        .round(4)
        .to_string(index=False),
        flush=True,
    )


def near(b):
    # Disjoint pairs selected on loads only. A matching optimizes pair count then total load distance.
    import networkx as nx

    d = b.dropna(subset=["PVR", "mPAP", "CI", "TAPSE", "diam"]).reset_index(drop=True)
    out = []
    for a, l in [(0, 0.05), (1, 0.25), (2, 0.5), (3, 1)]:
        graph = nx.Graph()
        for i, j in combinations(d.index, 2):
            u, v = abs(d.mPAP[i] - d.mPAP[j]), abs(d.PVR[i] - d.PVR[j])
            if u <= a and v <= l:
                graph.add_edge(i, j, weight=4 - u / max(a, 1) - v / l)
        pairs = sorted(nx.max_weight_matching(graph, maxcardinality=True))
        data = np.array(
            [
                [
                    abs(d[k][i] - d[k][j])
                    for k in ["mPAP", "PVR", "CI", "TAPSE", "diam", "score"]
                ]
                for i, j in pairs
            ]
        )
        out.append(
            dict(
                margin_mPAP=a,
                margin_PVR=l,
                eligible=len(d),
                pairs=len(pairs),
                **{
                    "median_gap_" + k: v
                    for k, v in zip(
                        ["mPAP", "PVR", "CI", "TAPSE", "diam", "score"],
                        np.median(data, axis=0) if len(data) else [np.nan] * 6,
                    )
                },
            )
        )
    save(out, "cteph_load_pairs")
    s = b.dropna(subset=["TAPSE", "postTAPSE", "sPAP", "postsPAP"]).copy()
    n = np.log(s.postTAPSE / s.TAPSE)
    den = -np.log(s.postsPAP / s.sPAP)
    assert np.allclose(n + den, np.log((s.postTAPSE / s.postsPAP) / (s.TAPSE / s.sPAP)))
    save(
        [
            dict(
                n=len(n),
                improved=((n + den) > 0).sum(),
                improved_despite_nonincreasing_TAPSE=(((n + den) > 0) & (n <= 0)).sum(),
                mean_log_numerator=n.mean(),
                mean_log_inverse_denominator=den.mean(),
                mean_log_ratio=(n + den).mean(),
            )
        ],
        "tapse_decompose",
    )


def federated(b, a):
    # Center indicators, harmonized units. HC3 sandwich with leverages evaluated locally.
    data = [d.dropna(subset=["age", "female", "sPAP", "CI"]).copy() for d in [b, a]]
    for i, d in enumerate(data):
        d["center"] = i
    X = [dsgn(d, ["center", "age", "female", "sPAP"]) for d in data]
    y = [d.CI.to_numpy() for d in data]
    A = sum(t.T @ t for t in X)
    G = np.linalg.inv(A)
    coef = G @ sum(t.T @ v for t, v in zip(X, y))

    def meat(t, v):
        h = np.sum(t * (t @ G), axis=1)
        w = t * ((v - t @ coef) / (1 - h))[:, None]
        return w.T @ w

    H = G @ sum(meat(t, v) for t, v in zip(X, y)) @ G
    truth = sm.OLS(np.hstack(y), np.vstack(X)).fit(cov_type="HC3")
    assert np.allclose(coef, truth.params, rtol=0, atol=1e-10) and np.allclose(
        H, truth.cov_params(), rtol=0, atol=1e-10
    )
    save(
        [
            dict(
                sites=2,
                n=sum(map(len, y)),
                p=A.shape[0],
                max_coef_error=np.max(abs(coef - truth.params)),
                max_cov_error=np.max(abs(H - truth.cov_params())),
                condition=np.linalg.cond(A),
            )
        ],
        "federated",
    )


if __name__ == "__main__":
    b, a = datasets()
    compare(b, a)
    near(b)
    federated(b, a)
