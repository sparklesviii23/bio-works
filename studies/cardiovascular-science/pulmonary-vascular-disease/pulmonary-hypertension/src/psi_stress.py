"""Sensitivity of the public lung modification data to site aggregation and global sample shifts."""

from pseudouridine import *
from scipy.spatial import cKDTree


def main():
    m, tags = read()
    rng = np.random.default_rng(5159934)
    h = {}
    dep = {}
    u = {}
    for ch in ["Treat", "Input"]:
        h[ch], dep[ch] = [
            m[[t + "_" + ch + "_" + s for t in tags]].to_numpy(dtype=int)
            for s in ["gap", "depth"]
        ]
        u[ch] = np.divide(
            h[ch],
            dep[ch],
            out=np.full_like(h[ch], np.nan, dtype=float),
            where=dep[ch] > 0,
        )
    a = u["Treat"]
    b = u["Input"]
    d = a - b
    t = m.SYMBOL.eq("TGFBI").fillna(False).to_numpy(bool)
    assert sum(t) == 11
    enough = np.minimum(dep["Input"], dep["Treat"]).min(1)
    ok = enough > 0
    ref = (~t) & ok
    xs = []
    W = perm(10, 5)

    def test1(name, v, sites):
        dist = W @ v
        return dict(
            model=name,
            sites=sites,
            participants=10,
            PH=np.mean(v[:5]),
            control=np.mean(v[5:]),
            contrast=dist[0],
            exact_p=np.mean(abs(dist) >= abs(dist[0]) - 1e-10),
        )

    for lab, ix in [
        ("all", t),
        (
            "3 prime",
            t & m["region annotation"].eq("3' UTR").fillna(False).to_numpy(bool),
        ),
        ("depth 5", t & (enough >= 5)),
    ]:
        for label, y in [("processed", a), ("input", b), ("difference", d)]:
            v = y[ix].mean(0)
            xs.append(test1(lab + " " + label, v, int(ix.sum())))
            xs.append(
                test1(
                    lab + " " + label + " minus global",
                    v - y[ref].mean(0),
                    int(ix.sum()),
                )
            )
    xs.append(test1("global difference without TGFBI", d[ref].mean(0), ref.sum()))
    # Match sites on region annotation and median log depth in each channel. Matching is label blind.
    features = standard(
        pd.DataFrame({ch: np.log1p(np.median(dep[ch], axis=1)) for ch in dep})
    ).values
    neigh = []
    distances = []
    for i in np.flatnonzero(t):
        region = m["region annotation"].iloc[i]
        j = np.flatnonzero(
            ref & m["region annotation"].eq(region).fillna(False).to_numpy(bool)
        )
        distance, index = cKDTree(features[j]).query(features[i], k=100)
        neigh.append(j[index])
        distances.append(distance.max())
    neigh = np.array(neigh)
    bg = d[neigh].mean(axis=(0, 1))
    v = d[t].mean(axis=0)
    xs.append(test1("depth and region matched residual", v - bg, t.sum()))
    save(xs, "psi_averages")
    allout = []
    for r in [1, 5, 10, 20]:
        subset = enough >= r
        y = d[subset]
        z = y / y.std(axis=1, ddof=1)[:, None]
        permuted = W @ z.T
        ss = (permuted**2).mean(axis=1)
        m1 = (abs(permuted)).max(axis=1)
        j = abs(permuted[0]).argmax()
        i = np.flatnonzero(subset)[j]
        info = test1("global at " + str(r), y.mean(axis=0), len(y))
        hi = abs(permuted[0, j])
        # Label-invariant set, descriptive strongest family member. No nucleotide information exported.
        allout.append(
            dict(
                floor=r,
                global_contrast=info["contrast"],
                global_p=info["exact_p"],
                mean_squared=ss[0],
                global_square_p=np.mean(ss >= ss[0] - 1e-10),
                largest_gene=m.SYMBOL.iloc[i],
                largest_row=i + 10,
                largest_abs_z=hi,
                max_p=np.mean(m1 >= hi - 1e-10),
                largest_contrast=W[0] @ d[i],
                input_contrast=W[0] @ b[i],
                processed_contrast=W[0] @ a[i],
                median_minimum_coverage=np.median(
                    np.minimum(dep["Treat"][i], dep["Input"][i])
                ),
            )
        )
    save(allout, "psi_global")
    dist = []
    for j in range(25):
        n = neigh[
            np.arange(len(neigh))[None, :], rng.integers(100, size=(1000, len(neigh)))
        ]
        n = n[(np.diff(np.sort(n, axis=1), axis=1) != 0).all(axis=1)]
        dist.extend((d[n].mean(1) @ W[0]).tolist())
    q = np.array(dist)[:20000]
    # Equal-depth thinning at the minimum of each site and channel across all ten people.
    # This uses a conditional random subset of existing deletion counts, not new subjects.
    thin = {}
    for ch in h:
        x = h[ch][t]
        pop = dep[ch][t]
        size = pop.min(axis=1)[:, None]
        thin[ch] = rng.hypergeometric(x, pop - x, size, size=(2000, 11, 10)) / size
    y = (thin["Treat"] - thin["Input"]).mean(axis=1)
    delta = y @ W[0]
    p = (abs(y @ W.T) >= abs(delta[:, None]) - 1e-10).mean(1)
    save(
        [
            dict(
                matched_sets=len(q),
                matched_ge=np.mean(q >= v @ W[0]),
                median_random=np.median(q),
                largest_matching_distance=max(distances),
                thinning_draws=len(p),
                thinning_delta_median=np.median(delta),
                thinning_lo=np.quantile(delta, 0.025),
                thinning_hi=np.quantile(delta, 0.975),
                thinning_positive=(delta > 0).mean(),
                thinning_nominal=(p < 0.05).mean(),
            )
        ],
        "psi_stress",
    )


if __name__ == "__main__":
    main()
