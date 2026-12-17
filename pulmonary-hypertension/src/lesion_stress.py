"""Specificity and robustness of lesion enrichment, exploratory after the paired test."""

from lesions import *
from scipy.spatial import cKDTree


def main():
    z, e, a = data()
    rng = np.random.default_rng(4807)
    j = z["case"] & z.region.isin(["Plx", "Intima+Media"])
    m = z.loc[j]
    df = e.loc[j]
    cpm = np.log2(df.div(m.total, axis=0) * 1e6 + 1)

    def paired(x):
        t = x.groupby([m.id, m.region]).mean()
        h = t.xs("Plx", level=1)
        l = t.xs("Intima+Media", level=1)
        assert h.index.equals(l.index)
        return pd.concat([h, l], ignore_index=True)

    summ = []

    def test(name, y, gl):
        v = (
            sc(paired(y), gl).values
            if isinstance(y, pd.DataFrame)
            else paired(y).values
        )
        d = v[:11] - v[11:]
        summ.append(
            dict(
                test=name,
                genes=" ".join(gl),
                n=11,
                positive=(d > 0).sum(),
                effect=d.mean(),
                p=exact(d),
            )
        )

    test("primary", cpm, S)
    test(
        "remove low signal LOX and LOXL2",
        cpm,
        [k for k in S if k not in ["LOX", "LOXL2"]],
    )
    test(
        "negative mean subtraction",
        np.log2(1 + df[S].sub(m.neg, axis=0).clip(lower=0).div(m.total, axis=0) * 1e6),
        S,
    )
    test(
        "negative mean + 2 SD subtraction",
        np.log2(
            1 + df[S].sub(m.noise, axis=0).clip(lower=0).div(m.total, axis=0) * 1e6
        ),
        S,
    )
    test("rank within region", cpm.rank(axis=1, pct=True), S)
    # A shift in abundance of marker RNAs or depth may explain part of a regional signal.
    # These are log-ratio estimands, not cell-type adjustment or causal residuals.
    for name, panel in [
        ("endothelium", E),
        ("stromal", F),
        ("smooth", ["ACTA2", "TAGLN", "MYH11"]),
        ("housekeeping", ["RPLP0", "PPIA"]),
        ("immune", ["PTPRC", "CD68", "CD3D"]),
    ]:
        test("log ratio vs " + name, cpm[S].mean(axis=1) - cpm[panel].mean(axis=1), S)
    u = paired(cpm)
    v = standard(u).values
    dist = pd.DataFrame(
        {"mean": cpm.mean(), "sd": cpm.std(), "above": df.gt(m.noise, axis=0).mean()}
    )
    f = standard(dist)
    p = f.drop(index=S)
    dis, near = cKDTree(p.values).query(f.loc[S].values, k=100)
    idx = u.columns.get_indexer(p.index)
    J = idx[np.array([rng.choice(q, 23000) for q in near]).T]
    J = J[np.all(np.diff(np.sort(J, axis=1), axis=1) != 0, axis=1)][:20000]
    keep = u.columns.get_indexer(S)
    paired_diff = v[:11] - v[11:]
    mean = paired_diff[:, keep].mean(axis=1)
    random = paired_diff[:, J].mean(axis=2)
    assert np.isfinite(random).all() and len(J) == 20000
    t = lambda v: v.mean(axis=0) / v.std(axis=0, ddof=1) * np.sqrt(v.shape[0])
    save(
        [
            dict(
                n=len(J),
                obs_delta=mean.mean(),
                obs_t=t(mean),
                fraction_delta=np.mean(random.mean(axis=0) >= mean.mean()),
                fraction_t=np.mean(t(random) >= t(mean)),
                fraction_abs_t=np.mean(np.abs(t(random)) >= abs(t(mean))),
                max_distance=dis.max(),
                median_random=np.median(random.mean(axis=0)),
            )
        ],
        "lesion_specificity",
    )
    # Attenuation under mixing with a donor's own intima/media profile, log transformation after physical mixture.
    t = df.div(m.total, axis=0).groupby([m.id, m.region]).mean()
    hi = t.xs("Plx", level=1)
    lo = t.xs("Intima+Media", level=1)
    ref = np.log2(1 + pd.concat([hi, lo])[S] * 1e6).std()
    mix = []
    for f in [0, 0.001, 0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1]:
        d = (
            np.log2(1 + 1e6 * (lo[S] * (1 - f) + hi[S] * f)) - np.log2(1 + 1e6 * lo[S])
        ) / ref
        vals = d.mean(axis=1)
        mix.append(
            dict(
                fraction=f,
                score_difference=vals.mean(),
                min=vals.min(),
                max=vals.max(),
                pos=(vals > 0).sum(),
            )
        )
    save(mix, "lesion_dilution")
    save(summ, "lesion_stress")
    print(
        pd.DataFrame(summ)[["test", "positive", "effect", "p"]]
        .round(5)
        .to_string(index=False)
    )


if __name__ == "__main__":
    main()
