"""Post hoc ANO3 local shared-signal sensitivity panel, common SNPs only."""

from types import SimpleNamespace
import concurrent.futures as cf
import pandas as pd
from fetch import DATA, TMP, dynamic, gz, sources


def acquire():
    z = pd.read_csv(TMP / "bell.tsv", sep="\t", low_memory=False)
    u = z[
        (z.chromosome == 11)
        & (abs(z.base_pair_location - 26339669) <= 100000)
        & (z.effect_allele_frequency.between(0.05, 0.95))
        & z.effect_allele.str.fullmatch("[ACTG]")
        & z.other_allele.str.fullmatch("[ACTG]")
    ].copy()
    print(len(u), flush=True)
    u["variantId"] = u.variant_alternate_id.str.replace(":", "_", regex=False) + "_b38"
    y = (
        pd.read_csv(DATA / "raw_outcomes_TMP.csv.gz", low_memory=False)
        .query("outcome=='G6_ALZHEIMER'")
        .copy()
    )
    y["variantId"] = (
        "chr" + y.chrom.astype(str) + "_" + y.pos.astype(str) + "_" + y.ref + "_" + y.alt + "_b38"
    )
    items = [
        SimpleNamespace(
            variantId=vid,
            version="v10",
            gene="ANO3",
            datasetId="gtex_v10",
            gencodeId="ENSG00000134343.14",
            tissueSiteDetailId="Brain_Cortex",
        )
        for vid in u.variantId
    ]
    with cf.ThreadPoolExecutor(4) as pool:
        out = list(pool.map(dynamic, items))
    q = pd.DataFrame([x for x in out if x])
    q = u.merge(q, on="variantId", how="left", validate="one_to_one").merge(
        y[["variantId", "beta", "sebeta", "af_alt", "pval"]],
        on="variantId",
        how="left",
        suffixes=["_Bell", "_FG"],
        validate="one_to_one",
    )
    gz(q, "local")
    sources()


if __name__ == "__main__":
    acquire()
