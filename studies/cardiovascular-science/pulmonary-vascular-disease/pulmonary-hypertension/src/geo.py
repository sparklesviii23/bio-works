"""Small, restartable download helper. Files stay local, checksums recorded separately."""

import gzip, os, re, sys, time, urllib.request, hashlib
from pathlib import Path
import pandas as pd


def grab(url, name=None):
    dst = Path("cache/geo") / (name or url.split("/")[-1])
    dst.parent.mkdir(exist_ok=True, parents=True)
    if not dst.exists():
        temp = dst.with_suffix(dst.suffix + ".part")
        for i in range(4):
            try:
                req = urllib.request.Request(
                    url, headers={"User-Agent": "PH-reanalysis/1.0"}
                )
                with (
                    urllib.request.urlopen(req, timeout=100) as r,
                    temp.open("wb") as f,
                ):
                    length = int(r.headers.get("Content-Length", 0))
                    while True:
                        data = r.read(1024 * 1024)
                        if not data:
                            break
                        f.write(data)
                if length:
                    assert temp.stat().st_size == length
                temp.replace(dst)
                break
            except Exception:
                if i == 3:
                    raise
                time.sleep(2**i)
    row = f"{dst.name}\t{dst.stat().st_size}\t{hashlib.file_digest(dst.open('rb'), 'sha256').hexdigest()}\t{url}\n"
    log = Path("results/downloads.tsv")
    if not log.exists() or row not in log.read_text():
        with log.open("a") as f:
            f.write(row)
    return dst


def geo(s, filename=None):
    s = str(s).removeprefix("GSE")
    tail = (
        f"suppl/GSE{s}_{filename}"
        if filename
        else f"matrix/GSE{s}_series_matrix.txt.gz"
    )
    return grab(f"https://ftp.ncbi.nlm.nih.gov/geo/series/GSE{s[:-3]}nnn/GSE{s}/{tail}")


def meta(path):
    rows = {}
    with gzip.open(path, "rt", errors="replace") as f:
        for i in f:
            if i.startswith("!series_matrix_table_begin"):
                break
            if not i.startswith("!Sample_"):
                continue
            key, *v = [k.strip().strip('"') for k in i.rstrip("\n").split("\t")]
            key = key[8:]
            if key == "characteristics_ch1":
                key = v[0].split(": ")[0]
                v = [k.split(": ", 1)[-1] for k in v]
            if key in rows:
                key += "_" + str(len(rows))
            rows[key] = v
    return pd.DataFrame(rows)


if __name__ == "__main__":
    for s in sys.argv[1:]:
        d = meta(geo(s))
        print(
            s,
            len(d),
            d.title.iloc[:2].tolist(),
            [
                (k, d[k].nunique(), str(d[k].iloc[0])[:45])
                for k in d
                if d[k].nunique() > 1
                and not k.startswith(
                    (
                        "relation",
                        "supplementary",
                        "description",
                        "geo_",
                        "title",
                        "contact",
                        "last_",
                    )
                )
            ][:20],
        )
