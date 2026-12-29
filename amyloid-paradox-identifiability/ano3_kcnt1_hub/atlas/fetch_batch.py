"""[OBSERVED HUMAN SINGLE-CELL/TISSUE] Technical controls from the deidentified public ROSMAP browser."""

import gzip
import json

import numpy as np
import pandas as pd

from fetch import DATA, get, ledger, save
from fetch_pfc import BASE, BROAD


def main():
    conf = json.loads(get("ucsc.json", BASE + "dataset.json").read_bytes())

    def col(k, name):
        f = next(r for r in conf["metaFields"] if r["name"] == k)
        b = get(name, BASE + "metaFields/" + k + ".bin.gz").read_bytes()
        v = np.frombuffer(gzip.decompress(b), dtype=f["arrType"].lower())
        assert len(v) == conf["sampleCount"]
        if "valCounts" in f:
            assert np.array_equal(np.bincount(v), [t[1] for t in f["valCounts"]])
            return pd.Categorical.from_codes(v, [t[0] for t in f["valCounts"]])
        return v

    frame = pd.DataFrame(
        {
            "Individual": col("Individual", "ids.gz"),
            "type": col("Cell_Type", "ct.gz"),
            "major": col("Major_Cell_Type", "class.gz"),
            "batch": col("Batch", "batch.gz"),
            "n_genes": col("n_genes", "genes.gz"),
            "mito": col("percent_mito", "mito.gz"),
            "ribo": col("percent_ribo", "ribo.gz"),
        }
    )
    clinical = pd.read_csv(
        get("ad427.meta", BROAD + "Data/Metadata/individual_metadata_deidentified.tsv"), sep="\t"
    )
    assert set(frame.Individual) == set(clinical.subject)
    frame["donor"] = frame.Individual.map(
        {s: f"P{i:03}" for i, s in enumerate(sorted(set(clinical.subject)))}
    )
    t = frame[frame.major.isin(["Inh", "Exc"])].assign(n=1)
    g = (
        t.groupby(["donor", "type", "batch"], observed=True)[["n_genes", "mito", "ribo", "n"]]
        .sum()
        .reset_index()
    )
    print(len(g), g.n.sum(), g.batch.nunique(), g[["n_genes", "mito", "ribo"]].sum() / g.n.sum())
    save(g, "pfc_batch")
    pd.DataFrame(ledger).to_csv(DATA / "batch_sources.csv", index=False)


if __name__ == "__main__":
    main()
