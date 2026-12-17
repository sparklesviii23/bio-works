"""Enumerate all null, single-SNV and two-SNV regional models per trait.
An approximate summary-likelihood sensitivity, with explicitly uncertain reference LD.
No individual genetic predictions. Independent study likelihoods are assumed.
"""

from genetics import *
from traits import refs
from itertools import combinations


def marginal(z, d, ii, jj, ld, pi=1e-4):
    # z marginal association, d prior SD / SE. Null relative likelihood 1.
    v = d * d / (1 + d * d)
    b = 0.5 * (-np.log1p(d * d) + v * z * z) + np.log(pi)
    val = z * np.sqrt(v)
    # Pair determinant is (1+d1^2)(1+d2^2)(1-a^2). Positivity at |LD|=1 from finite priors.
    a = ld * np.sqrt(v[ii] * v[jj])
    assert np.max(abs(a)) < 1
    u, w = val[ii], val[jj]
    bc = np.log(pi) - 0.5 * np.log1p(d * d)
    k = (
        bc[ii]
        + bc[jj]
        + 0.5 * ((u * u + w * w - 2 * a * u * w) / (1 - a * a) - np.log1p(-a * a))
    )
    ln = logsumexp([0.0, logsumexp(b), logsumexp(k)])
    q2 = np.exp(k - ln)
    q1 = np.exp(b - ln)
    inclusion = (
        q1
        + np.bincount(ii, q2, minlength=len(z))
        + np.bincount(jj, q2, minlength=len(z))
    )
    assert np.isclose(np.exp(-ln) + q1.sum() + q2.sum(), 1)
    return (np.exp(-ln), q1, q2, inclusion)


def intersection(a, b, ii, jj, kappa):
    # With at most two per trait, double sharing only occurs for identical pairs.
    n = len(a[1])
    both = a[2] * b[2]
    two = both.sum()
    per = np.bincount(ii, both, minlength=n) + np.bincount(jj, both, minlength=n)
    single = a[3] * b[3] - per
    one = single.sum()
    assert min(1 - one - two, two, one) > -1e-10
    check = np.maximum([1 - one - two, one, two], 0) * [1, kappa, kappa**2]
    denom = check.sum()
    probabilities = check / denom
    meet = (kappa * single + kappa**2 * per) / denom
    assert np.isclose(meet.sum(), probabilities[1] + 2 * probabilities[2])
    return probabilities, meet


def selftest():
    rng = np.random.default_rng(991)
    n = 8
    for _ in range(10):
        ii, jj = np.triu_indices(n, 1)
        actual = []
        brute = []
        for t in range(2):
            R = np.corrcoef(rng.normal(size=(n, 12)))
            d = rng.uniform(0.25, 8, n)
            z = rng.normal(size=n) * 2
            actual.append(marginal(z, d, ii, jj, R[ii, jj]))
            raw = []
            for l in [0, 1, 2]:
                for params in combinations(range(n), l):
                    h = np.array(params, dtype=int)
                    S = np.eye(l) + np.diag(d[h]) @ R[np.ix_(h, h)] @ np.diag(d[h])
                    v = z[h] * d[h]
                    bf = np.exp(
                        0.5 * (v @ np.linalg.solve(S, v) - np.linalg.slogdet(S)[1])
                    )
                    raw.append((set(params), bf * 1e-4**l))
            brute.append(raw)
            p = np.array([v[1] for v in raw])
            p /= p.sum()
            assert np.allclose(
                p,
                np.r_[actual[t][0], actual[t][1], actual[t][2]],
                rtol=1e-10,
                atol=1e-13,
            )
        for k in [1, 100, 1000]:
            count = np.zeros(3)
            s = np.zeros(n)
            for x, vx in brute[0]:
                for y, vy in brute[1]:
                    both = x & y
                    w = vx * vy * k ** len(both)
                    count[len(both)] += w
                    for j in both:
                        s[j] += w
            prob, pip = intersection(*actual, ii, jj, k)
            assert np.allclose(count / count.sum(), prob) and np.allclose(
                s / count.sum(), pip
            )


def dataset():
    ref = pd.read_table(a / "pan/q271_ACVRL1.tsv.gz").rename(
        columns={"pos": "position", "gene": "gene_id", "p": "pvalue"}
    )
    b = pd.read_parquet(C / "QTD001000_region.parquet")
    return {
        "GTEx lung": ref.loc[ref.gene_id == gid],
        "INTERVAL blood": b.loc[b.gene_id == gid],
    }


def normalized(x):
    return (x - x.mean(axis=1, keepdims=True)) / np.linalg.norm(
        x - x.mean(axis=1, keepdims=True), axis=1, keepdims=True
    )


def matrix(info, x, M, d, key):
    ix = info.rename_axis("row").reset_index()
    v = d.merge(
        ix[["pos37", "ref", "alt", "row"]], on=["pos37", "ref", "alt"]
    ).reset_index(drop=True)
    ref = x[v.row].astype(float)
    f = ref[:, M["EUR"]].mean(1) / 2
    g = ref[:, M[key]].mean(1) / 2
    # Common variants, strand-compatible alleles and no extreme study-reference discrepancy.
    keep = (abs(f - 0.5) <= 0.475) & (abs(g - 0.5) <= 0.475) & (abs(g - v.eaf) < 0.12)
    sub = v[keep].reset_index(drop=True)
    assert lead in set(sub.variant) and proxy in set(sub.variant)
    assert (
        sub.variant.is_unique
        and np.isfinite(sub[["beta", "se", "by", "sy"]]).all().all()
    )
    return sub, normalized(ref[keep][:, M["EUR"]]), normalized(ref[keep][:, M[key]])


def diagnostics(d, v, x, refname, trait, pop, label):
    # Conditional score under a single dominant driver in a same-sample standardized approximation.
    z = d.beta / d.se if label == "RNA" else d.by / d.sy
    top = z.abs().idxmax()
    mat = v if label == "RNA" else x
    corr = mat @ mat[top]
    good = abs(corr) < 0.95
    adj = (z - corr * z[top]) / np.sqrt(np.maximum(1 - corr**2, 1e-9))
    j = adj[good].abs().idxmax()
    return dict(
        source=refname,
        trait=trait,
        ld_second=pop,
        channel=label,
        n=len(d),
        top=d.variant[top],
        topZ=z[top],
        next=d.variant[j],
        nextZ=z[j],
        reference_r=corr[j],
        conditional_Z=adj[j],
        lead_Z=float(z[d.variant == lead].iloc[0]),
    )


def main():
    selftest()
    info, x, M = refs()
    out = []
    qc = []
    for src, v in dataset().items():
        for pop, refname in [("EUR", "EUR"), ("BBJ", "EAS"), ("BBJ", "JPT")]:
            for trait in ["Ht", "Hb"]:
                full = harmonize(v, gwas(pop, trait))
                d, b1, b2 = matrix(info, x, M, full, refname)
                print(src, refname, trait, len(d), flush=True)
                for label in ["RNA", "blood trait"]:
                    qc.append(diagnostics(d, b1, b2, src, trait, refname, label))
                ii, jj = np.triu_indices(len(d), 1)
                r1 = (b1 @ b1.T)[ii, jj]
                r2 = (b2 @ b2.T)[ii, jj]
                zx = (d.beta / d.se).to_numpy()
                zy = (d.by / d.sy).to_numpy()
                for s, w1, w2 in [
                    (0, 0.15, 0.15),
                    (0.05, 0.15, 0.15),
                    (0.20, 0.15, 0.15),
                    (0.05, 0.1, 0.02),
                ]:
                    a1 = marginal(zx, w1 / d.se.to_numpy(), ii, jj, (1 - s) * r1)
                    a2 = marginal(zy, w2 / d.sy.to_numpy(), ii, jj, (1 - s) * r2)
                    for k in [1, 100, 1000]:
                        p, meet = intersection(a1, a2, ii, jj, k)
                        old = coloc(d, k * 1e-8, w1, w2)

                        # Independent exact check of the max-one-variant limit.
                        def restrict(a):
                            q = a[1] / (a[0] + a[1].sum())
                            return (1 - q.sum(), q, np.zeros(1), q)

                        p0 = intersection(
                            restrict(a1), restrict(a2), np.array([0]), np.array([1]), k
                        )[0]
                        assert np.isclose(p0[1], old["H4"], atol=1e-10)
                        out.append(
                            dict(
                                source=src,
                                trait=trait,
                                pop=pop,
                                ld_second=refname,
                                n=len(d),
                                shrink=s,
                                sd1=w1,
                                sd2=w2,
                                relative_shared_weight=k,
                                p12=k * 1e-8,
                                one_H4=old["H4"],
                                RNA_two_unweighted=a1[2].sum(),
                                trait_two_unweighted=a2[2].sum(),
                                no_shared=p[0],
                                one_shared=p[1],
                                two_shared=p[2],
                                any_shared=p[1:].sum(),
                                top=d.variant[meet.argmax()],
                                top_joint=meet.max(),
                                lead_joint=meet[d.variant == lead].sum(),
                            )
                        )
                    del a1, a2
                del ii, jj, r1, r2
    save(out, "genetic_two_signals")
    save(qc, "genetic_residuals")


if __name__ == "__main__":
    main()
