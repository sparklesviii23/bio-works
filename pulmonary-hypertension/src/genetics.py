"""Re-estimate regional overlap in the archived and external summary statistics.
Window and allele handling are explicit. Cross-ancestry comparisons are sensitivity analyses.
"""

from common import *
from scipy.special import logsumexp, softmax
from functools import lru_cache
from pyliftover import LiftOver
from regional import C
import sys

a = PR / "p3/data"
lo = LiftOver(str(a / "chain.gz"))
gid = "ENSG00000139567"
center = 51906908
lead = "chr12_51912243_C_G"
ld = pd.read_table(a / "pan/ld_ACVRL1.tsv.gz", index_col=0)
ld.index = ld.index.str.removesuffix("_b38")
rld = ld.T.corrwith(ld.loc[lead])
nonpal = lambda a, b: (
    len(a) == len(b) == 1 and set([a, b]) not in [{"C", "G"}, {"A", "T"}]
)
proxy = rld[[nonpal(*v.split("_")[2:]) for v in ld.index]].abs().idxmax()
assert proxy == "chr12_51911916_G_A" and np.isclose(rld[proxy], 1)


@lru_cache(None)
def lift(x):
    y = lo.convert_coordinate("chr12", int(x) - 1)
    if len(y) == 1 and y[0][0] == "chr12" and y[0][2] == "+":
        return y[0][1] + 1
    return -1


assert lift(51912243) == 52306027


def logbf(b, se, w):
    r = w * w / (w * w + se**2)
    return 0.5 * (np.log1p(-r) + r * (b / se) ** 2)


def joint(x, y, prior):
    # Enumerate distinct competing causal locations by two log recurrences.
    pre = np.logaddexp.accumulate(y)
    post = np.logaddexp.accumulate(y[::-1])[::-1]
    other = np.logaddexp(np.r_[-np.inf, pre[:-1]], np.r_[post[1:], -np.inf])
    v = np.array(
        [
            0,
            np.log(1e-4) + logsumexp(x),
            np.log(1e-4) + logsumexp(y),
            np.log(1e-8) + logsumexp(x + other),
            np.log(prior) + logsumexp(x + y),
        ]
    )
    return softmax(v)


def gwas(origin, trait):
    if origin == "BBJ":
        z = pd.read_table(C / f"BBJ_{trait}.tsv")
        z = z.loc[z.INFO >= 0.8]
        return z.rename(
            columns=dict(
                ALLELE1="ea",
                ALLELE0="oa",
                A1FREQ="eaf",
                BP="pos37",
                BETA="by",
                SE="sy",
                SNP="rs",
                P_BOLT_LMM_INF="pval",
                INFO="info",
            )
        )[["ea", "oa", "eaf", "pos37", "by", "sy", "rs", "pval", "info"]]
    num = {"Hb": 30020, "Ht": 30030}[trait]
    z = pd.read_table(a / f"pan/{num}_ACVRL1.tsv.gz")
    z = z[z.low_confidence_EUR.astype(str).str.lower().eq("false")]
    z = z.rename(
        columns=dict(
            pos="pos37", ref="oa", alt="ea", beta_EUR="by", se_EUR="sy", af_EUR="eaf"
        )
    )
    z["pval"] = 2 * stats.norm.sf(np.abs(z.by / z.sy))
    z["rs"] = ""
    z["info"] = np.nan
    return z[["ea", "oa", "eaf", "pos37", "by", "sy", "rs", "pval", "info"]]


def harmonize(x, y):
    v = x[["variant", "position", "ref", "alt", "beta", "se"]].copy()
    v = v[
        (v.ref.str.len() == 1)
        & (v.alt.str.len() == 1)
        & (v.se > 0)
        & ((v.position - center).abs() <= 500000)
    ].copy()
    v["pos37"] = v.position.map(lift)
    z = v.merge(y, on="pos37", how="inner")
    same = (z.ref == z.oa) & (z.alt == z.ea)
    rev = (z.ref == z.ea) & (z.alt == z.oa)
    z.loc[rev, "by"] *= -1
    z.loc[rev, "eaf"] = 1 - z.loc[rev, "eaf"]
    z = (
        z.loc[(same | rev) & (z.sy > 0) & np.isfinite(z.by) & np.isfinite(z.beta)]
        .drop_duplicates("variant", keep=False)
        .copy()
    )
    assert ((z.sy > 0) & (z.se > 0)).all()
    z["pal"] = (z.ref + z.alt).isin(["CG", "GC", "AT", "TA"])
    return z


def coloc(d, pr=1e-5, w1=0.15, w2=0.15):
    x = logbf(d.beta.values, d.se.values, w1)
    y = logbf(d.by.values, d.sy.values, w2)
    h = joint(x, y, pr)
    wsp = softmax(x + y)
    order = np.argsort(-wsp)
    j = order[0]
    return dict(
        n=len(d),
        **dict(zip(["H0", "H1", "H2", "H3", "H4"], h)),
        top=d.variant.iloc[j],
        mass=wsp[j],
        n95=np.searchsorted(np.cumsum(wsp[order]), 0.95) + 1,
        lead_mass=wsp[d.variant.values == lead].sum(),
        prior_half=pr * (1 - h[4]) / h[4],
    )


def main():
    ref = pd.read_table(a / "pan/q271_ACVRL1.tsv.gz").rename(
        columns={"pos": "position", "gene": "gene_id", "p": "pvalue"}
    )
    raw = pd.read_csv(PR / "p3/results/coloc.csv")
    raw = raw[(raw.gene == "ACVRL1") & (raw.tissue == "Lung")]
    names = {
        919: "arteriole",
        933: "systemic venous",
        934: "venule",
        935: "alveolar capillary type 2",
        1000: "INTERVAL blood",
        373: "Lepik blood",
        549: "TwinsUK blood",
        356: "GTEx blood",
        1003: "INTERVAL WGS (overlap)",
    }
    look = {
        name: pd.read_parquet(C / f"QTD{k:06d}_region.parquet")
        for k, name in names.items()
        if (C / f"QTD{k:06d}_region.parquet").exists()
    }
    full = {"GTEx lung archive": ref, **look}
    leads = []
    fullcol = []
    external = []
    survey = []
    eqtab = []
    sensitivity = []
    for src, allx in full.items():
        x = allx.loc[allx.gene_id == gid].copy()
        print(src, len(x), flush=True)
        for v in (lead, proxy):
            rr = x[x.variant == v]
            if rr.empty:
                continue
            r = rr.iloc[0]
            leads.append(
                dict(
                    source=src,
                    variant=v,
                    ref=r.ref,
                    alt=r.alt,
                    effect=r.beta,
                    se=r.se,
                    lo=r.beta - 1.96 * r.se,
                    hi=r.beta + 1.96 * r.se,
                    p=r.pvalue,
                    maf=r.maf,
                    n_alleles=r.get("an", np.nan),
                    region_min=x.pvalue.min(),
                )
            )
        for _, r in allx[allx.variant == lead].iterrows():
            eqtab.append(
                dict(source=src, gene=r.gene_id, beta=r.beta, se=r.se, p=r.pvalue)
            )
        for pop in ["EUR", "BBJ"]:
            for tr in ["Ht", "Hb"]:
                y = gwas(pop, tr)
                z = harmonize(x, y)
                if len(z) < 50:
                    continue
                if src == "GTEx lung archive":
                    for v in [lead, proxy]:
                        r = z.loc[z.variant == v].iloc[0]
                        external.append(
                            dict(
                                pop=pop,
                                trait=tr,
                                variant=v,
                                pos37=r.pos37,
                                rs=r.rs
                                if r.rs
                                else ("rs2277381" if v == lead else "rs12578436"),
                                allele=r.alt,
                                beta=r.by,
                                se=r.sy,
                                lo=r.by - 1.96 * r.sy,
                                hi=r.by + 1.96 * r.sy,
                                eaf=r.eaf,
                                info=r["info"],
                                p=r.pval,
                                wald_p=2 * stats.norm.sf(abs(r.by / r.sy)),
                                r_EUR=rld[v],
                            )
                        )
                for fac, zz in [
                    ("full", z),
                    ("exclude_pal", z[~z.pal]),
                    ("100kb", z.loc[(z.position - center).abs() <= 100000]),
                ]:
                    for pr in (1e-6, 1e-5, 1e-4):
                        row = coloc(zz, pr)
                        fullcol.append(
                            dict(
                                source=src, trait=tr, pop=pop, region=fac, p12=pr, **row
                            )
                        )
                        if (
                            src == "GTEx lung archive"
                            and pop == "EUR"
                            and fac == "full"
                        ):
                            target = raw[
                                (raw.outcome == {"Hb": "Hgb", "Ht": "Hct"}[tr])
                                & np.isclose(raw.p12, pr, rtol=1e-8, atol=0)
                            ]
                            assert (
                                len(target) == 1
                                and abs(target.H4.item() - row["H4"]) < 2e-6
                            ), (tr, pr, row, target.H4)
                if src in ["GTEx lung archive", "INTERVAL blood"]:
                    for w1 in (0.05, 0.15, 0.3):
                        for w2 in (0.01, 0.03, 0.15):
                            sensitivity.append(
                                dict(
                                    source=src,
                                    trait=tr,
                                    pop=pop,
                                    w1=w1,
                                    w2=w2,
                                    **coloc(z, 1e-5, w1, w2),
                                )
                            )
                if src == "INTERVAL blood" and pop == "EUR":
                    # Among neighbors use the same analysis window intersection, with coverage stated.
                    for gene, df in allx.groupby("gene_id"):
                        r = harmonize(df, y)
                        if len(r) < 100 or lead not in r.variant.values:
                            continue
                        survey.append(
                            dict(
                                trait=tr,
                                gene=gene,
                                coverage=len(r) / len(z),
                                min_eqtl=df.pvalue.min(),
                                **coloc(r),
                            )
                        )
    leads = pd.DataFrame(leads)
    nat = leads.source.isin(list(names.values())[:4]) & leads.variant.eq(lead)
    leads["holm_4cells"] = np.nan
    if nat.any():
        leads.loc[nat, "holm_4cells"] = multipletests(
            leads.loc[nat, "p"], method="holm"
        )[1]
    save(leads, "genetic_eqtl")
    save(external, "genetic_external")
    save(fullcol, "genetic_coloc")
    save(survey, "genetic_neighbors")
    save(sensitivity, "genetic_prior_scale")
    q = pd.DataFrame(eqtab)
    q["q_all"] = bh(q.p)
    save(q, "genetic_nearby_eqtl")
    print(
        pd.DataFrame(fullcol)
        .query('region=="full" and p12==1e-5')
        .pivot_table(index="source", columns=["pop", "trait"], values="H4")
        .round(5)
        .to_string()
    )


if __name__ == "__main__":
    main()
