"""Fixed genomic lead and proxy in additional traits. LD by aggregate Phase 3 groups."""

from genetics import *
from more_bbj import TRAITS
from ldref import parse


def refs():
    info, x, pop = parse()
    masks = {
        k: (pop.super_pop == k).values for k in ["AFR", "AMR", "EAS", "EUR", "SAS"]
    }
    masks["JPT"] = (pop["pop"] == "JPT").to_numpy()
    return info, x, masks


def transport():
    info, x, pop = refs()
    z = x[info.pos37.isin([52306027, 52305700])][::-1]
    assert z.shape[0] == 2
    assert (
        info.loc[info.pos37.isin([52306027, 52305700]), "ref"]
        + info.loc[info.pos37.isin([52306027, 52305700]), "alt"]
    ).tolist() == ["GA", "CG"]
    out = []
    for group, mask in pop.items():
        u, v = z[:, mask].astype(float)
        assert np.isfinite(u).all()
        w = np.corrcoef(u, v)[0, 1] if u.std() * v.std() > 0 else np.nan
        out.append(
            dict(
                reference=group,
                n=mask.sum(),
                allele_G=u.mean() / 2,
                proxy_A=v.mean() / 2,
                r=w,
                r2=w * w,
                discordant_dosages=(u != v).sum(),
            )
        )
    assert np.isclose(out[3]["r"], rld[proxy])
    save(out, "ld_population")


def extra():
    ref = pd.read_table(a / "pan/q271_ACVRL1.tsv.gz").rename(
        columns={"pos": "position", "gene": "gene_id", "p": "pvalue"}
    )
    ref = ref[(ref.gene_id == gid) & ref.variant.isin([lead, proxy])]
    out = []
    for t in ["Ht", "Hb"] + TRAITS:
        z = harmonize(ref, gwas("BBJ", t))
        assert set(z.variant) == {lead, proxy}
        for v in z.itertuples():
            out.append(
                dict(
                    trait=t,
                    comparison="extension" if t in TRAITS else "initial",
                    variant=v.variant,
                    rs=v.rs,
                    allele=v.alt,
                    eaf=v.eaf,
                    info=v.info,
                    beta=v.by,
                    se=v.sy,
                    lo=v.by - 1.96 * v.sy,
                    hi=v.by + 1.96 * v.sy,
                    p=v.pval,
                )
            )
    q = pd.DataFrame(out)
    for var, g in q[q.comparison == "extension"].groupby("variant"):
        q.loc[g.index, "holm8"] = multipletests(g.p, method="holm")[1]
    save(q, "genetic_traits")


if __name__ == "__main__":
    transport()
    extra()
