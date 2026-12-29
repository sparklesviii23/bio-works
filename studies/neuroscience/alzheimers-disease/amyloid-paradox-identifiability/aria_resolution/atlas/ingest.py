"""[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] Rebuild compact expression snapshot from GSE163577."""

import csv
import gzip
import hashlib
import tarfile
import urllib.request
from concurrent.futures import ThreadPoolExecutor

import numpy as np
from scipy.io import mmread

from fetch import download, manifest
from markers import DATA, GENES, OBS, ROOT, TARGETS


def parse(path):
    with tarfile.open(path) as tar:
        f = next(t for t in tar if t.name.endswith("/features.tsv.gz"))
        symbols = [
            line.split("\t")[1]
            for line in gzip.decompress(tar.extractfile(f).read()).decode().splitlines()
        ]
        m = next(t for t in tar if t.name.endswith("/matrix.mtx.gz"))
        with gzip.GzipFile(fileobj=tar.extractfile(m)) as fh:
            a = mmread(fh, spmatrix=False)
    assert a.shape[0] == len(symbols) and min(a.data) >= 1
    assert all(symbols.count(g) == 1 for g in TARGETS)
    keep = np.zeros(len(symbols), np.int16) - 1
    mt = np.array([g.startswith("MT-") for g in symbols])
    for j, g in enumerate(GENES):
        assert symbols.count(g) == 1, (path.name, g, symbols.count(g))
        keep[symbols.index(g)] = j
    n = a.shape[1]
    sub = np.zeros((n, len(GENES)), np.int16)
    features = np.bincount(a.col, minlength=n)
    totals = np.bincount(a.col, weights=a.data, minlength=n)
    mito = np.bincount(a.col, weights=a.data * mt[a.row], minlength=n)
    ix = keep[a.row]
    good = ix >= 0
    assert a.data[good].max() < 32768
    sub[a.col[good], ix[good]] = a.data[good]
    assert sub.sum() == a.data[good].sum()
    return np.column_stack((totals, features, mito)).astype(np.int32), sub


def geo_metadata():
    url = "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE163nnn/GSE163577/matrix/GSE163577_series_matrix.txt.gz"
    record = gzip.decompress(urllib.request.urlopen(url, timeout=60).read()).decode()
    rows = {
        r[0]: r[1:]
        for r in csv.reader(record.splitlines(), delimiter="\t")
        if r and r[0] in ("!Sample_title", "!Sample_geo_accession")
    }
    return dict(zip(rows["!Sample_geo_accession"], rows["!Sample_title"], strict=True))


def extract():
    (ROOT / "tmp").mkdir(exist_ok=True)
    table = manifest()
    titles = geo_metadata()
    with ThreadPoolExecutor(3) as pool:
        files = list(pool.map(download, table))
    rows = []
    x = []
    qc = []
    samples = []
    for i, f in enumerate(files):
        library, genes = parse(f)
        gs = f.name.split("_")[0]
        assert int(gs[3:]) == 4982083 + i
        # GEO sample titles. Each region is analysed on its own.
        status, _, region = titles[gs].split()
        status = {"AD": "AD", "Control": "NCI"}[status]
        region = {"Hpc": "HPC", "Ctx": "SFC"}[region]
        rows.append(
            dict(
                label=OBS,
                sample=gs,
                region=region,
                status=status,
                n_barcodes=len(genes),
                all_umi=library[:, 0].sum(),
                file=f.name,
                sha256=hashlib.sha256(f.read_bytes()).hexdigest(),
            )
        )
        print(OBS, gs, status, len(genes), library[:, 0].sum(), flush=True)
        qc.append(library)
        x.append(genes)
        samples.append(np.full(len(genes), i, np.int8))
    if (DATA / "libraries.csv").exists():
        with (DATA / "libraries.csv").open() as h:
            prev = list(csv.DictReader(h))
        assert [{k: str(v) for k, v in row.items()} for row in rows] == prev, (
            "Source manifest changed"
        )
    np.savez_compressed(
        DATA / "panel.npz",
        label=OBS,
        genes=GENES,
        counts=np.vstack(x),
        library=np.vstack(qc),
        sample=np.concatenate(samples),
    )
    with (DATA / "libraries.csv").open("w", newline="") as h:
        w = csv.DictWriter(h, fieldnames=rows[0].keys())
        w.writeheader()
        w.writerows(rows)


if __name__ == "__main__":
    extract()
