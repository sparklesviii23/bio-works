"""[OBSERVED HUMAN SINGLE-CELL/TISSUE] Public GTEx v10 brain medians from 13 annotations."""

from fetch import DATA, PANEL, save, get, ledger
import json, pandas as pd


def main():
    rows = []
    for symbol in PANEL + ["ANO3", "ITPR1", "ANO6", "PVALB", "SST", "TREM2"]:
        base = "https://gtexportal.org/api/v2/"

        def api(path):
            z = json.loads(get("GTEx_" + path.replace("/", "_"), base + path).read_bytes())
            assert z["paging_info"]["numberOfPages"] == 1
            return pd.DataFrame(z["data"])

        g = api("reference/gene?geneId=" + symbol + "&gencodeVersion=v39")
        geneid = g.loc[g.geneSymbol == symbol, "gencodeId"].item()
        d = api(
            "expression/medianGeneExpression?datasetId=gtex_v10&gencodeId="
            + geneid
            + "&itemsPerPage=10000"
        )
        rows.append(d[d.tissueSiteDetailId.str.startswith("Brain_")])
    save(pd.concat(rows, ignore_index=True), "gtex")
    pd.DataFrame(ledger).to_csv(DATA / "gtex_sources.csv", index=False)


if __name__ == "__main__":
    main()
