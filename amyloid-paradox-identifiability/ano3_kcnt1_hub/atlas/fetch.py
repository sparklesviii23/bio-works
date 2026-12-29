"""[OBSERVED HUMAN SINGLE-CELL/TISSUE] Refresh via the previous frozen SEA-AD extraction and public GEO and AWS."""

import hashlib
import subprocess
from pathlib import Path

import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parent
OLD = ROOT.parents[1] / "full_mechanism_lab/adult/data"
DATA = ROOT / "data"
CACHE = ROOT / ".cache"
CACHE.mkdir(exist_ok=True)
DATA.mkdir(exist_ok=True)
E = "[OBSERVED HUMAN SINGLE-CELL/TISSUE]"
from atlas_settings import GENES

keys = ["donor", "region", "method"]
classes = "Pvalb Sst L23-IT L4-IT L5-ET L5-IT L56-NP L6-CT L6-IT L6-IT-Car3 L6b EC-IT DG CA2-4 Sub-CA1".split()
ledger = []


def get(name, url, partial=None):
    f = CACHE / name
    if not f.exists():
        p = ["curl", "-fsSL", "--retry", "4", "--max-time", "360"]
        if partial:
            p += ["--range", partial]
        temp = CACHE / (name + ".part")
        subprocess.run(p + [url, "-o", str(temp)], check=True)
        temp.rename(f)
    note(url, f)
    return f


def note(url, f):
    with open(f, "rb") as s:
        sha = hashlib.file_digest(s, "sha256").hexdigest()
    ledger.append(dict(origin=url, bytes=f.stat().st_size, sha256=sha, evidence=E))


def save(df, name):
    df.assign(evidence=E).to_csv(
        DATA / (name + ".csv.gz"),
        index=False,
        float_format="%.12g",
        compression={"method": "gzip", "mtime": 0},
    )


def load(file):
    note("full_mechanism_lab/adult/data/" + file, OLD / file)
    return pd.read_csv(OLD / file).drop(columns="evidence")


def hread(z):
    if hasattr(z, "keys") and "codes" in z.keys():
        c = z["categories"]
        return np.array(
            pd.Categorical.from_codes(
                z["codes"][:], categories=c.asstr()[:] if c.dtype.kind == "O" else c[:]
            )
        )
    return z.asstr()[:] if z.dtype.kind == "O" else z[:]


def get_class(row):
    import h5py

    name = row.class_name
    f = get(name + ".h5ad", "https://sea-ad-single-cell-profiling.s3.amazonaws.com/" + row.key)
    assert f.stat().st_size == row.bytes
    names = GENES
    cols = {
        "Donor ID": "donor",
        "Brain Region": "region",
        "method": "method",
        "Supertype": "type",
        "Number of nuclei": "nuclei",
    }
    with h5py.File(f) as z:
        a = pd.DataFrame({val: hread(z["obs"][key]) for key, val in cols.items()})
        ids = list(hread(z["var/index"]))
        loc = [ids.index(x) for x in names]
        X = z["X"]
        keep = []
        for start in range(0, len(a), X.chunks[0] * 2):
            chunk = X[start : start + X.chunks[0] * 2, :]
            counts = chunk.astype("int64")
            assert np.array_equal(chunk, counts)
            keep.append(np.c_[counts.sum(axis=1), counts[:, loc]])
    v = pd.concat([a, pd.DataFrame(np.vstack(keep), columns=["UMI"] + names)], axis=1)
    if name == "Sst":
        assert v.donor.nunique() == 84
        pd.Series({d: "S%03d" % (i + 1) for i, d in enumerate(sorted(set(v.donor)))}).to_csv(
            CACHE / "donor_keys.csv"
        )
    mapping = pd.read_csv(CACHE / "donor_keys.csv", index_col=0).iloc[:, 0]
    v.donor = v.donor.map(mapping)
    assert v.donor.notna().all()
    v = (
        v.groupby(keys + ["type"], as_index=False)[["UMI", "nuclei"] + names]
        .sum()
        .assign(parent=name)
    )
    f.unlink()
    return v


def fetch_one(row):
    name = row.class_name
    dest = CACHE / (name + ".csv.gz")
    if not dest.exists():
        v = get_class(row)
        s = next(e for e in ledger if e["origin"].endswith(row.key))
        pd.DataFrame([s]).to_csv(CACHE / (name + ".source"), index=False)
        v.to_csv(dest, index=False)
        print(name, len(v), v.nuclei.sum(), flush=True)
    return pd.read_csv(dest)


def main():
    from concurrent.futures import ThreadPoolExecutor

    objects = load("source_objects.csv").set_index("class_name").loc[classes].reset_index()
    full = load("counts.csv.gz").rename(columns={"class_name": "parent"})
    donors = load("donors.csv.gz")[["donor", "ADNC", "cognition", "braak", "sex", "age", "apoe"]]
    cps = (
        load("pathology.csv.gz")
        .groupby("donor")[["CPS_Global", "CPS_Global_ABeta", "CPS_Global_pTau"]]
        .first()
    )
    save(donors.join(cps, on="donor"), "donors")
    neurons = (
        full[~full.parent.isin(["Astrocyte", "Immune"])].groupby(keys, as_index=False).nuclei.sum()
    )
    save(neurons, "neurons")
    source = pd.DataFrame(ledger)
    details = {row.class_name: row for row in objects.itertuples()}
    fetch_one(details["Sst"])
    with ThreadPoolExecutor(2) as pool:
        v = pd.concat(list(pool.map(fetch_one, details.values())), ignore_index=True)
    dims = keys + ["parent"]
    verify = ["UMI", "nuclei", "ACTB", "GAPDH", "SLC17A7", "PVALB", "ANO6"]
    old = (
        full[full.parent.isin(classes)]
        .groupby(dims, as_index=False)[verify + ["RIN_sum", "RIN_n"]]
        .sum()
    )
    assert len(
        old.merge(v.groupby(dims, as_index=False)[verify].sum(), on=dims + verify, validate="1:1")
    ) == len(old)
    save(old[dims + ["RIN_sum", "RIN_n"]], "quality")
    save(v, "sea")
    samples = [pd.read_csv(CACHE / (name + ".source")) for name in classes]
    pd.concat([source] + samples, ignore_index=True).to_csv(DATA / "sea_sources.csv", index=False)


if __name__ == "__main__":
    main()
