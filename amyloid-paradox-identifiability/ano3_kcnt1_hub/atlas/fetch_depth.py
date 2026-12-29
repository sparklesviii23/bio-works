"""[OBSERVED HUMAN SINGLE-CELL/TISSUE] Independent depth strata to challenge same-nucleus co-detection."""

import gzip
import json
import zlib

import numpy as np
import pandas as pd

from fetch import DATA, get, ledger, save

BASE = "https://cells.ucsc.edu/rosmap-ad-aging-brain/ad-aging-brain/"
BROAD = "https://personal.broadinstitute.org/cboix/ad427_data/"


def main():
    conf = json.loads(get("ucsc.json", BASE + "dataset.json").read_bytes())
    offsets = json.loads(get("expidx", BASE + "exprMatrix.json").read_bytes())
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
    for g in ["ANO3", "KCNT1", "KCNT2", "SV2A"]:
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
    clinical = pd.read_csv(
        get("ad427.meta", BROAD + "Data/Metadata/individual_metadata_deidentified.tsv"), sep="\t"
    )
    assert set(frame.Individual) == set(clinical.subject)
    clinical["donor"] = clinical.subject.map(
        {s: f"P{i:03}" for i, s in enumerate(sorted(set(clinical.subject)))}
    )
    frame = frame[frame.major.eq("Exc")].copy()
    did = frame.Individual.cat.codes.to_numpy(dtype=np.int64)
    donor_names = pd.Series(frame.Individual.cat.categories).map(
        clinical.set_index("subject").donor
    )
    tid = frame.type.cat.codes.to_numpy(dtype=np.int64)
    group = did * 100 + tid
    assert tid.max() < 100 and len(donor_names) == 427
    records = []
    a = frame.ANO3.to_numpy()
    depth = frame.umi.to_numpy(dtype=float)
    for partner in ["KCNT1", "KCNT2", "SV2A"]:
        b = frame[partner].to_numpy()
        for scale, leave in [
            (0, False),
            (2, False),
            (4, False),
            (8, False),
            (16, False),
            (32, False),
            (8, True),
        ]:
            bins = np.floor(scale * np.log2(depth - a - b if leave else depth)).astype("int64")
            assert bins.max() < 1000
            labels, ix = np.unique(group * 1000 + bins, return_inverse=True)
            sizes = np.bincount(ix)
            predicted = np.bincount(ix, weights=a > 0) * np.bincount(ix, weights=b > 0) / sizes
            df = pd.DataFrame(
                dict(
                    donor=donor_names,
                    partner=partner,
                    scale=scale,
                    leave_out=leave,
                    N=np.bincount(did),
                    observed=np.bincount(did, weights=(a > 0) & (b > 0)),
                    expected=np.bincount(labels // 100000, weights=predicted),
                    singleton_n=np.bincount(labels // 100000, weights=sizes == 1),
                )
            )
            records.append(df)
    save(pd.concat(records, ignore_index=True), "depth_checks")
    pd.DataFrame(ledger).to_csv(DATA / "depth_sources.csv", index=False)


if __name__ == "__main__":
    main()
