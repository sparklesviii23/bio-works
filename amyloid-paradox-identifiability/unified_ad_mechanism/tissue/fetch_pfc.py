"""[OBSERVED HUMAN SINGLE-CELL/TISSUE] PFC counts via public UCSC files and author deidentified pathology strata."""

import json, gzip, zlib
import numpy as np
import pandas as pd
from fetch import DATA, save, get, ledger

BASE = "https://cells.ucsc.edu/rosmap-ad-aging-brain/ad-aging-brain/"
BROAD = "https://personal.broadinstitute.org/cboix/ad427_data/"


def main():
    conf = json.loads(get("ucsc.json", BASE + "dataset.json").read_bytes())
    offsets = json.loads(get("expidx", BASE + "exprMatrix.json").read_bytes())
    assert conf["matrixArrType"] == "Uint32" and conf["unit"] == "UMI counts"
    n = conf["sampleCount"]

    def col(k, name):
        f = next(r for r in conf["metaFields"] if r["name"] == k)
        b = get(name, BASE + "metaFields/" + k + ".bin.gz").read_bytes()
        v = np.frombuffer(gzip.decompress(b), dtype=f["arrType"].lower())
        assert len(v) == n
        if "valCounts" in f:
            assert np.array_equal(np.bincount(v), [t[1] for t in f["valCounts"]])
            return pd.Categorical.from_codes(v, [t[0] for t in f["valCounts"]])
        return v

    frame = pd.DataFrame(
        {
            "Individual": col("Individual", "ids.gz"),
            "type": col("Cell_Type", "ct.gz"),
            "major": col("Major_Cell_Type", "class.gz"),
            "umi": col("n_counts", "umi.gz"),
        }
    )
    print(frame.umi.describe(), flush=True)
    for g in ["ANO3", "ITPR1", "ANO6", "SLC17A7", "GAD1"]:
        pos, l = offsets[g]
        raw = get(g + ".umi", BASE + "exprMatrix.bin", f"{pos}-{pos + l - 1}").read_bytes()
        assert len(raw) == l
        ledger[-1]["origin"] += f"#bytes={pos}-{pos + l - 1}"
        b = zlib.decompress(raw)
        width = int.from_bytes(b[:2], "little")
        assert b[2 : 2 + width].decode() == g
        values = np.frombuffer(b, dtype="<u4", offset=width + 2)
        assert len(values) == n and np.all(values <= frame.umi)
        frame[g] = values
    counts = (
        frame.assign(nuclei=1)
        .groupby(["Individual", "type", "major"], observed=True)
        .sum()
        .reset_index()
    )
    clinical = pd.read_csv(
        get("ad427.meta", BROAD + "Data/Metadata/individual_metadata_deidentified.tsv"), sep="\t"
    )
    assert set(counts.Individual) == set(clinical.subject)
    clinical["age_bin"] = clinical.age_death.map(
        {"(70,75]": 1, "(75,80]": 2, "(80,85]": 3, "(85,90]": 4, "90+": 5}
    )
    clinical["AD"] = clinical.Pathologic_diagnosis_of_AD.eq("yes").astype(int)
    clinical["donor"] = clinical.subject.map(
        {s: f"P{i:03}" for i, s in enumerate(sorted(set(clinical.subject)))}
    )
    d = counts.merge(clinical, left_on="Individual", right_on="subject", validate="m:1")
    save(
        d[
            [
                "donor",
                "age_bin",
                "msex",
                "AD",
                "major",
                "type",
                "nuclei",
                "umi",
                "ANO3",
                "ITPR1",
                "ANO6",
                "SLC17A7",
                "GAD1",
            ]
        ],
        "pfc",
    )
    pd.DataFrame(ledger).to_csv(DATA / "pfc_sources.csv", index=False)


if __name__ == "__main__":
    main()
