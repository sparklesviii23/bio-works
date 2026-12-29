"""[OBSERVED HUMAN SINGLE-CELL/TISSUE] PFC counts via public UCSC files and author deidentified pathology strata."""

import gzip
import json
import zlib

import numpy as np
import pandas as pd

from fetch import DATA, GENES, get, ledger, save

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
    print("Absent in browser index", set(GENES) - set(offsets), flush=True)
    for g in GENES:
        if g not in offsets:
            continue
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
    present = [g for g in GENES if g in frame]
    save(d[["donor", "age_bin", "msex", "AD", "major", "type", "nuclei", "umi"] + present], "pfc")
    # Detection in the same nucleus versus an independence null in the same donor and subtype.
    for scale in [0, 8]:
        group = frame[["Individual", "type"]].copy()
        group["depth"] = np.floor(scale * np.log2(frame.umi)).astype("int32")
        cells = group.groupby(["Individual", "type", "depth"], observed=True).ngroup().to_numpy()
        identifiers = group.drop_duplicates().copy()
        identifiers["bin"] = cells[identifiers.index]
        identifiers = identifiers.sort_values("bin").reset_index(drop=True)
        assert np.array_equal(identifiers.bin, np.arange(len(identifiers)))
        n = np.bincount(cells)
        a = (frame.ANO3 > 0).to_numpy()
        a1 = np.bincount(cells, weights=a)
        rows = []
        for gene in ["KCNT1", "KCNT2", "ANO6", "SV2A", "GAPDH", "SLC17A7", "ITPR1"]:
            if gene not in present:
                continue
            b = (frame[gene] > 0).to_numpy()
            b1 = np.bincount(cells, weights=b)
            observed = np.bincount(cells, weights=(a & b))
            expected = a1 * b1 / n
            variance = expected * (n - a1) * (n - b1) / (n * np.maximum(1, n - 1))
            table = identifiers[["Individual", "type"]].assign(
                N=n, A=a1, B=b1, both=observed, null=expected, var_null=variance
            )
            summary = table.groupby(["Individual", "type"], observed=True, as_index=False).sum()
            rows.append(summary.assign(partner=gene))
        result = pd.concat(rows).merge(
            clinical, left_on="Individual", right_on="subject", validate="m:1"
        )
        save(
            result[["donor", "type", "partner", "N", "A", "B", "both", "null", "var_null"]],
            f"codetection{scale}",
        )
    pd.DataFrame(ledger).to_csv(DATA / "pfc_sources.csv", index=False)


if __name__ == "__main__":
    main()
