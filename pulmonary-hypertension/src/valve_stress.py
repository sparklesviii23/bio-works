"""Unique count vectors, alternative normalization, batch-restricted contrasts and conditional permutations."""

from valve import *
from scipy.special import comb
from scipy import stats


def main():
    a, b, x, c = read_valve()
    rpm = c.div(c.sum(axis=1), axis=0) * 1e6
    keep = rpm.ge(1).mean() >= 0.25
    d = c.loc[:, keep]
    groups = {}
    for k in d:
        groups.setdefault(d[k].to_numpy(dtype=np.int64).tobytes(), []).append(k)
    reps = [g[0] for g in groups.values()]
    aliases = pd.DataFrame(
        [
            dict(representative=g[0], n=len(g), labels=" | ".join(g))
            for g in groups.values()
            if len(g) > 1
        ]
    )
    save(aliases, "valve_aliases")
    focusmir = ["hsa-miR-550a-3p", "hsa-miR-92b-3p"]
    assert np.array_equal(d["hsa-miR-550a-3p"].values, d["hsa-miR-550b-2-5p"].values)
    dedup = c.T.drop_duplicates().T
    # Retain exact duplicates for the denominator in the first two specifications.
    ref = np.log2(1 + rpm[reps])
    ratios = np.log2(1 + c[reps].div(dedup.sum(axis=1), axis=0) * 1e6)
    clr = np.log2(0.5 + c[reps])
    clr = clr.sub(clr.mean(axis=1), axis=0)
    out = []
    rpt = []
    for label, values in [
        ("unique tests", ref),
        ("unique denominator", ratios),
        ("centered log ratios", clr),
    ]:
        for subset, k in [
            ("all", b.index),
            ("overlap", b[common(b)].index),
            (
                "two most informative batches",
                b[b.batch.isin(["Batch2", "Batch4"])].index,
            ),
        ]:
            v = b.loc[k]
            mat = np.c_[np.ones(len(v)), v.case, adjust(v)]
            beta, se, p = regress_many(mat, values.loc[k])
            z = pd.DataFrame(
                dict(
                    model=label,
                    subset=subset,
                    n=len(v),
                    k=len(p),
                    hits=(bh(p) < 0.05).sum(),
                    label=values.columns,
                    delta=beta,
                    se=se,
                    p=p,
                    q=bh(p),
                )
            )
            out.append(z[z.label.isin(focusmir)])
    save(pd.concat(out), "valve_mirna_unique")
    for batch, v in b[common(b)].groupby("batch"):
        for k in focusmir:
            t = ref.loc[v.index, k]
            g = v.case == 1
            rpt.append(
                dict(
                    batch=batch,
                    marker=k,
                    cases=sum(g),
                    controls=sum(~g),
                    delta=t[g].mean() - t[~g].mean(),
                )
            )
    save(rpt, "valve_mirna_batch")
    # Exact randomization would require exchangeability. Conditional label randomizations here are sensitivity diagnostics.
    z = b[common(b)].copy()
    y = ref.loc[z.index].values
    use = z.groupby(["batch", "male"]).case.transform("nunique") > 1
    y = y[use]
    v = z[use].reset_index(drop=True)
    X = pd.get_dummies(v.batch + "_" + v.male.astype(str), dtype=float)
    r = y - X.values @ np.linalg.lstsq(X.values, y, rcond=None)[0]
    out = []
    g = v.case.values
    groups = [sub.index.values for _, sub in v.groupby(["batch", "male"])]
    rng = np.random.default_rng(5353213)
    yr = r / r.std(0)
    base = g @ yr
    count = np.zeros(len(base), dtype=int)
    maxc = count.copy()
    for _ in range(50):
        new = np.tile(g, (500, 1))
        for ix in groups:
            new[:, ix] = rng.permuted(new[:, ix], axis=1)
        vals = abs(new @ yr)
        count += (vals >= abs(base) - 1e-10).sum(axis=0)
        maxc += (vals.max(axis=1)[:, None] >= abs(base) - 1e-10).sum(axis=0)
    p = (count + 1) / 25001
    raw = pd.DataFrame(
        dict(
            label=reps,
            n=len(v),
            case=sum(g),
            controls=len(v) - sum(g),
            strata=len(groups),
            standardized_statistic=base,
            p=p,
            q=bh(p),
            max_p=(maxc + 1) / 25001,
        )
    )
    save(raw.sort_values("p"), "valve_permutation")
    print(raw[raw.label.isin(focusmir)].round(5).to_string(index=False))


if __name__ == "__main__":
    main()
