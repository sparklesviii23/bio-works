"""Cross-check aligned BBJ blood phenotypes with Pan-UKB regional summaries."""

from panuk import TRAITS, download
from genetics import *
import gzip, io


def read(k):
    with gzip.open(download(k), "rb") as f:
        header = next(f)
        data = [
            row for row in f if row.startswith((b"12\t52306027\t", b"12\t52305700\t"))
        ]
    return pd.read_table(io.BytesIO(header + b"".join(data)))


def main():
    rows = []
    extra = list(TRAITS)[2:10]
    turnover = list(TRAITS)[10:]
    for k, name in TRAITS.items():
        d = read(k)
        assert len(d) == 2
        for var, rs in [(lead, "rs2277381"), (proxy, "rs12578436")]:
            _, pos, ref, alt = var.split("_")
            z = d[d.pos == lift(int(pos))].iloc[0].to_dict()
            assert z["ref"] == ref and z["alt"] == alt
            for pop in ["EUR", "AFR", "AMR", "CSA", "EAS", "MID"]:
                af, be, se, nlog, exclude = [
                    z.get(l + "_" + pop, np.nan)
                    for l in ["af", "beta", "se", "neglog10_pval", "low_confidence"]
                ]
                conf = (
                    str(exclude).lower() == "false"
                    and np.isfinite(be)
                    and np.isfinite(se)
                    and se > 0
                )
                rows.append(
                    dict(
                        trait=name,
                        UKB_field=k,
                        pop=pop,
                        rs=rs,
                        allele=alt,
                        family="extension"
                        if k in extra
                        else ("turnover" if k in turnover else "original"),
                        high_confidence=conf,
                        eaf=af,
                        beta=be,
                        se=se,
                        lo=be - 1.96 * se,
                        hi=be + 1.96 * se,
                        p=10 ** (-nlog),
                        wald_p=2 * stats.norm.sf(abs(be / se)) if conf else np.nan,
                    )
                )
    df = pd.DataFrame(rows)
    for (rs, pop, tag), d in df.groupby(["rs", "pop", "family"]):
        if tag == "original":
            continue
        assert len(d) == 8
        pv = d.p.where(d.high_confidence, 1.0).fillna(1.0)
        df.loc[d.index, "holm8"] = multipletests(pv, method="holm")[1]
    bbj = pd.read_csv(R / "genetic_traits.csv")
    check = df[df["pop"] == "EUR"].merge(
        bbj[["trait", "rs", "allele", "beta", "p", "holm8"]],
        on=["trait", "rs", "allele"],
        suffixes=("_EUR", "_BBJ"),
        validate="1:1",
    )
    orig = pd.read_csv(R / "genetic_external.csv")
    for s in orig[orig["pop"] == "EUR"].itertuples():
        t = check[(check.rs == s.rs) & (check.trait == s.trait)].iloc[0]
        assert np.isclose(t.beta_EUR, s.beta) and np.isclose(t.se, s.se)
    check["same_sign"] = check.beta_EUR * check.beta_BBJ > 0
    check["both_Holm"] = (
        check.same_sign & (check.holm8_EUR < 0.05) & (check.holm8_BBJ < 0.05)
    )
    # A conjunction test uses the larger of the two two-sided p values, valid under the union null.
    for rs, d in check[check.family.eq("extension")].groupby("rs"):
        pv = np.where(d.same_sign, np.maximum(d.p_EUR, d.p_BBJ), 1)
        check.loc[d.index, "replication_Holm"] = multipletests(pv, method="holm")[1]
    save(df, "panuk_traits")
    save(check, "cross_population_traits")
    compare = []
    for (rs, trait), g in df[df.high_confidence].groupby(["rs", "trait"]):
        for subgroup, sub in [("all", g), ("non-EUR subset", g[g["pop"] != "EUR"])]:
            if len(sub) < 2:
                continue
            w = 1 / sub.se**2
            z = (sub.beta * w).sum() / w.sum()
            se = w.sum() ** -0.5
            Q = (w * (sub.beta - z) ** 2).sum()
            compare.append(
                dict(
                    rs=rs,
                    trait=trait,
                    group=subgroup,
                    strata=len(sub),
                    inverse_variance_beta=z,
                    se=se,
                    lo=z - 1.96 * se,
                    hi=z + 1.96 * se,
                    p=2 * stats.norm.sf(abs(z / se)),
                    Q=Q,
                    heterogeneity_p=stats.chi2.sf(Q, len(sub) - 1),
                    concordant_strata=(np.sign(z) * sub.beta > 0).sum(),
                )
            )
    save(compare, "panuk_heterogeneity")


if __name__ == "__main__":
    main()
