"""Public blood data in PH associated with corrected valve disease. Label and batch overlap audited explicitly."""

from panels import *
from fetch_extension import *
from perturb import symbol_map
from scipy.special import expit
from scipy import stats


def symbols():
    m = symbol_map()[["ensembl_id", "symbol"]].dropna().drop_duplicates()
    return m[~m.ensembl_id.duplicated(keep=False)].set_index("ensembl_id").symbol


def mapexpr(x, annot):
    y = x.copy()
    y.columns = annot.reindex(x.columns).values
    y = y.T.groupby(level=0).mean().T
    return y


def sample(n, tag):
    a = meta(geo(n)).rename(columns={tag: "condition"})
    a.index = a.description.str.split(": ").str[1]
    assert a.index.is_unique and a.index.notna().all()
    assert (
        a.Sex.isin(["Male", "Female"]).all()
        and a.condition.isin(["Control", "HTP"]).all()
    )
    a["case"] = a.condition.eq("HTP").astype(int)
    a["male"] = a.Sex.eq("Male").astype(int)
    return a


def read_valve():
    a = sample(325715, "sample group")
    b = sample(325416, "cell type")
    fpkm = pd.read_csv(source(325715), sep=";", index_col=0).T
    mir = pd.read_csv(source(325416), sep=";", index_col=0)
    assert (
        fpkm.index.is_unique and mir.index.is_unique and set(mir.index) == set(b.index)
    )
    assert (mir.values >= 0).all() and (fpkm.values >= 0).all()
    old = list(set(a.index) - set(fpkm.index))
    new = list(set(fpkm.index) - set(a.index))
    assert len(old) == len(new) == 1 and old[0] + "B" == new[0]
    fpkm = fpkm.rename(index={new[0]: old[0]}).loc[a.index]
    a["repair"] = a.index == old[0]
    m = mapexpr(np.log2(1 + fpkm), symbols())
    assert set(S + ["BMPR2"]) <= set(m)
    ph = mir.loc[b.index]
    assert set(b.index) <= set(a.index)
    assert (b[["male", "case"]] == a.loc[b.index, ["male", "case"]]).all().all()
    return a, b, m, ph


def adjust(a, cols=["male", "batch"]):
    return pd.get_dummies(a[cols], drop_first=True, dtype=float)


def common(a):
    s = a.groupby("batch").case.nunique()
    return a.batch.isin(s.index[s > 1])


def regress_many(x, y):
    # HC3 for one coefficient evaluated in all columns, df n-rank.
    x = np.array(x, float)
    y = np.array(y, float)
    n, k = x.shape
    assert np.linalg.matrix_rank(x) == k
    proj = np.linalg.inv(x.T @ x) @ x.T
    beta = proj @ y
    h = (x * proj.T).sum(1)
    assert h.max() < 1 - 1e-10
    res = (y - x @ beta) / (1 - h[:, None])
    sd = np.sqrt(proj[1] ** 2 @ (res**2))
    t = np.divide(beta[1], sd, out=np.zeros_like(sd), where=sd > 0)
    p = stats.t.sf(abs(t), n - k) * 2
    return beta[1], sd, p


def check_valve():
    a, b, x, m = read_valve()
    meta_rows = []
    for src, d in [("mRNA", a), ("mRNA literal only", a.loc[~a.repair]), ("miRNA", b)]:
        for batch, sub in d.groupby("batch"):
            meta_rows.append(
                dict(
                    assay=src,
                    batch=batch,
                    n=len(sub),
                    ph=sub.case.sum(),
                    controls=sum(1 - sub.case),
                    male=sub.male.sum(),
                    both_groups=sub.case.nunique() == 2,
                )
            )
    save(meta_rows, "valve_meta")
    s = ~a.repair
    linked = b.index.intersection(a.index[s])
    save(
        [
            dict(
                mrna_metadata=len(a),
                mrna_literal=s.sum(),
                mirna_metadata=len(b),
                literal_cross_assay=len(linked),
                matching_sex_group=len(linked),
                mrna_group_overlap=sum(common(a)),
                mirna_group_overlap=sum(common(b)),
                miRNAs=m.shape[1],
            )
        ],
        "valve_linkage",
    )
    out = []
    qc = []
    eryth = ["HBB", "HBA1", "HBA2", "ALAS2", "AHSP"]
    immune = ["CD3D", "CD14", "S100A8", "MS4A1"]
    platelet = ["PF4", "PPBP"]
    panels = {
        "BMPR2": ["BMPR2"],
        "seven": S,
        "matrix4": AXES["circulating_matrix"],
        "two_collagens": ["COL6A3", "COL18A1"],
        "PUS7": ["PUS7"],
        "TGFBI": ["TGFBI"],
        "BIRC3": ["BIRC3"],
        "erythroid": eryth,
        "platelet": platelet,
        "ID_trio": ["ID1", "ID2", "ID3"],
        "immune": immune,
    }
    for key in list(dict.fromkeys(sum(panels.values(), []))):
        if key in x:
            for grp, j in a.groupby("case").groups.items():
                v = x.loc[j, key]
                qc.append(
                    dict(
                        gene=key,
                        HTP=grp,
                        n=len(v),
                        nonzero=sum(v > 0),
                        median_log2=v.median(),
                        mean_log2=v.mean(),
                        sd=v.std(),
                    )
                )
    save(qc, "valve_detection")
    variants = [
        ("primary", s),
        ("suffix sensitivity", pd.Series(True, index=a.index)),
        ("unadjusted", s),
        ("composition", s),
        ("batches >=5 each", s & a.batch.isin(["Batch1", "Batch2"])),
    ]
    variants += [("omit " + k, s & a.batch.ne(k)) for k in sorted(a.batch.unique())]
    for variant, ix in variants:
        d = a[ix]
        z = x.loc[d.index]
        g = d.case.values
        A = adjust(d) if variant != "unadjusted" else pd.DataFrame(index=d.index)
        if variant == "composition":
            for k, gl in [("eryth", eryth), ("platelet", platelet), ("immune", immune)]:
                if set(gl) <= set(z):
                    A[k] = sc(z, gl)
        for k, gl in panels.items():
            if not set(gl) <= set(z) or (z[gl].std() == 0).any():
                continue
            if variant != "primary" and k not in ["BMPR2", "seven"]:
                continue
            v = sc(z, gl) if len(gl) > 1 else z[gl[0]]
            r = estimate(v, g, A)
            out.append(
                dict(
                    model=variant,
                    marker=k,
                    genes=" ".join(gl),
                    cases=sum(g),
                    controls=sum(1 - g),
                    unit="z mean" if len(gl) > 1 else "log2(FPKM+1)",
                    **r,
                )
            )
    q = pd.DataFrame(out)
    ix = q.model.eq("primary") & q.marker.isin(["BMPR2", "seven"])
    assert ix.sum() == 2
    q.loc[ix, "p_two_bonf"] = np.minimum(1, 2 * q.loc[ix, "p"])
    q["q_all"] = bh(q.p)
    save(q, "valve_mrna")
    # Within-batch effect estimates to see overlap limits. No extrapolation where absent.
    out = []
    for k, j in a[s].groupby("batch").groups.items():
        v = x.loc[j, "BMPR2"]
        g = a.loc[j, "case"] == 1
        out.append(
            dict(
                batch=k,
                n=len(v),
                nt=sum(g),
                nc=sum(~g),
                delta=v[g].mean() - v[~g].mean(),
                p=stats.ttest_ind(v[g], v[~g], equal_var=False).pvalue,
            )
        )
    save(out, "valve_mrna_batch")
    cpm = m.div(m.sum(axis=1), axis=0) * 1e6
    keep = (cpm >= 1).mean() >= 0.25
    y = np.log2(1 + cpm.loc[:, keep])
    rows = []
    for model, d in [("all", b), ("overlap", b[common(b)]), ("unadjusted", b)]:
        A = adjust(d) if model != "unadjusted" else pd.DataFrame(index=d.index)
        X = np.c_[np.ones(len(d)), d.case, A]
        Y = y.loc[d.index]
        beta, se, p = regress_many(X, Y)
        # Verify each fitted column against an independent single-outcome calculation on a sample.
        for j in np.linspace(0, Y.shape[1] - 1, 5, dtype=int):
            r = estimate(Y.iloc[:, j], d.case, A)
            assert np.allclose([r["p"], r["beta"], r["se"]], [p[j], beta[j], se[j]])
        z = pd.DataFrame(
            dict(
                model=model,
                n=len(d),
                cases=d.case.sum(),
                gene=y.columns,
                delta=beta,
                se=se,
                p=p,
                q=bh(p),
            )
        )
        rows.append(z)
    z = pd.concat(rows)
    save(z, "valve_mirna")
    # Residual correlation at matched literal library keys, adjusted for both sequencing batches.
    u = a.loc[linked, ["case", "male", "batch"]].copy()
    u["mi_batch"] = b.loc[linked, "batch"]
    X = np.c_[np.ones(len(u)), pd.get_dummies(u, drop_first=True, dtype=float)]

    def residual(y):
        return y - X @ np.linalg.lstsq(X, y, rcond=None)[0]

    U = residual(y.loc[linked].values)
    v = residual(x.loc[linked, "BMPR2"].values)
    r = (v @ U) / (np.linalg.norm(v) * np.linalg.norm(U, axis=0))
    df = len(linked) - np.linalg.matrix_rank(X) - 1
    p = 2 * stats.t.sf(abs(r) * np.sqrt(df / (1 - r * r)), df)
    t = pd.DataFrame(
        dict(miRNA=y.columns, n=len(linked), partial_r=r, df=df, p=p, q=bh(p))
    )
    save(t.sort_values("p"), "valve_paired_rna")
    summary = []
    for label, d in z.groupby("model"):
        summary.append(
            dict(
                model=label,
                tested=len(d),
                q05=sum(d.q < 0.05),
                p05=sum(d.p < 0.05),
                lowest_p=d.p.min(),
                lowest_q=d.q.min(),
                n=d.n.iloc[0],
            )
        )
    summary.append(
        dict(
            model="residual association with BMPR2",
            tested=len(t),
            q05=sum(t.q < 0.05),
            p05=sum(t.p < 0.05),
            lowest_p=t.p.min(),
            lowest_q=t.q.min(),
            n=len(linked),
        )
    )
    save(summary, "valve_summary")
    print(q[ix].round(5).to_string(index=False), flush=True)


if __name__ == "__main__":
    check_valve()
