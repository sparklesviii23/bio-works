"""[OBSERVED HUMAN SINGLE-CELL/TISSUE] Refresh via the previous frozen SEA-AD extraction and public GEO and AWS."""

from pathlib import Path
import csv, gzip, hashlib, subprocess
import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parent
OLD = ROOT.parents[1] / "full_mechanism_lab/adult/data"
DATA = ROOT / "data"
CACHE = ROOT / ".cache"
CACHE.mkdir(exist_ok=True)
DATA.mkdir(exist_ok=True)
E = "[OBSERVED HUMAN SINGLE-CELL/TISSUE]"
PANEL = "SLC1A2 SLC1A3 C3 APOE CLU GFAP AQP4 SERPINA3".split()
CTRL = "ACTB GAPDH PVALB SST GAD1 TREM2 C1QA ANO6 ANO3 ITPR1".split()
keys = ["donor", "region", "method"]
classes = ["Pvalb", "Sst", "L23-IT"]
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
    names = PANEL + CTRL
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
    assert v.donor.nunique() == 84
    v["donor"] = v.donor.map({d: "S%03d" % (i + 1) for i, d in enumerate(sorted(set(v.donor)))})
    if name == "Immune":
        v = v[v.type.str.startswith("Micro-PVM")]
    v = v.groupby(keys, as_index=False)[["UMI", "nuclei"] + names].sum()
    print(name, len(v), flush=True)
    f.unlink()
    return v.assign(pool="Micro-PVM" if name == "Immune" else name)


def sea():
    objects = load("source_objects.csv")
    save(objects, "aws")
    old = load("counts.csv.gz")
    n = (
        old[~old.class_name.isin(["Immune", "Astrocyte"])]
        .groupby(keys, as_index=False)
        .nuclei.sum()
    )
    save(n, "neurons")
    spec = old[old.class_name.isin(classes)]
    v = spec[keys + ["type", "class_name", "nuclei", "UMI", "ANO6"]].merge(
        load("alternate.csv.gz"), on=keys + ["type", "UMI", "nuclei", "ANO6"], validate="1:1"
    )
    assert len(v) == len(spec)
    save(v, "fine")
    donors = load("donors.csv.gz")[["donor", "ADNC", "cognition", "braak", "sex", "age", "apoe"]]
    cps = (
        load("pathology.csv.gz")
        .groupby("donor")[["CPS_Global", "CPS_Global_ABeta", "CPS_Global_pTau"]]
        .first()
    )
    save(donors.join(cps, on="donor"), "donors")
    add = pd.concat(
        [
            get_class(row)
            for row in objects[
                objects.class_name.isin(["Astrocyte", "Immune", "Sst", "Pvalb"])
            ].itertuples()
        ],
        ignore_index=True,
    )
    base = (
        old[old.class_name.isin(["Immune", "Astrocyte", "Sst", "Pvalb"])]
        .groupby(keys + ["class_name"], as_index=False)
        .sum(numeric_only=True)
    )
    base["pool"] = base.class_name.replace({"Immune": "Micro-PVM"})
    compare = keys + ["pool", "UMI", "nuclei", "C3", "ANO6", "ACTB", "APOE", "SST"]
    assert len(base) == len(add)
    df = add.merge(base[compare + ["RIN_sum", "RIN_n"]], on=compare, validate="1:1")
    assert len(df) == len(add)
    save(df, "pools")


def geo():
    base = "https://ftp.ncbi.nlm.nih.gov/geo/"
    platform = get(
        "gpl.gz", base + "platforms/GPL10nnn/GPL10558/soft/GPL10558_family.soft.gz", "0-23000000"
    )
    probes = {}
    aliases = {
        "C11orf25": "ANO3",
        "TMEM16C": "ANO3",
        "INSP3R1": "ITPR1",
        "TMEM16F": "ANO6",
        "FOX3": "RBFOX3",
        "SLC1A2": "SLC1A2",
    }
    names = PANEL + CTRL + ["SNAP25", "SYP", "RBFOX3", "NEFL", "MAP2"]
    rows = []
    with gzip.open(platform, "rt", errors="replace") as lines:
        for l in lines:
            if l.startswith("!platform_table_end"):
                break
            if not l.startswith("ILMN_"):
                continue
            fields = l.rstrip("\n").split("\t")
            gene = aliases.get(fields[12], fields[12])
            if gene in names:
                probes[fields[0]] = gene
                rows.append(
                    dict(probe=fields[0], gene=gene, symbol=fields[12], accession=fields[7])
                )
        assert l.startswith("!platform_table_end")
    print(pd.Series(probes).value_counts(), flush=True)
    save(pd.DataFrame(rows), "geo_probes")
    matrix = get(
        "gse.gz", base + "series/GSE118nnn/GSE118553/matrix/GSE118553_series_matrix.txt.gz"
    )
    d = {}
    with gzip.open(matrix, "rt") as f:
        for k, *v in filter(bool, csv.reader(f, delimiter="\t")):
            if k == "!Sample_geo_accession":
                d["gsm"] = v
            if k == "!Sample_characteristics_ch1":
                field = v[0].split(":")[0].lower()
                d[field] = [s.split(": ", 1)[1].strip() for s in v]
            if k == "ID_REF":
                assert v == d["gsm"]
            if k in probes:
                d[k] = [float(t) for t in v]
    t = pd.DataFrame(d).rename(
        columns={
            "individual": "donor",
            "disease state": "condition",
            "gender": "sex",
            "tissue": "region",
        }
    )
    assert set(probes) <= set(t)
    save(t[["gsm", "sex", "age", "donor", "region", "condition"] + sorted(probes)], "gse118553")


def main():
    geo()
    sea()
    pd.DataFrame(ledger).to_csv(DATA / "source_ledger.csv", index=False)


if __name__ == "__main__":
    main()
