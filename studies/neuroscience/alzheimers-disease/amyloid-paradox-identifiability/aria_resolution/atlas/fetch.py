"""[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY] Download public donor matrices to an atlas-only cache."""

import tarfile
import time
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parent
TEMP = ROOT / "tmp"
BASE = "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE163nnn/GSE163577/suppl/"
URL = BASE + "GSE163577_RAW.tar"


def manifest():
    rows = urllib.request.urlopen(BASE + "filelist.txt", timeout=40).read().decode().splitlines()
    offset = 0
    inputs = []
    for row in rows[2:]:
        kind, name, _, size, fmt = row.split("\t")
        assert kind == "File" and fmt == "TAR"
        inputs.append((name, offset, int(size)))
        offset += 512 + ((int(size) + 511) // 512) * 512
    assert len(inputs) == 25
    return inputs


def download(row):
    name, offset, size = row
    f = TEMP / name
    for attempt in range(4):
        try:
            if not (f.exists() and f.stat().st_size == size):
                req = urllib.request.Request(
                    URL, headers={"Range": f"bytes={offset}-{offset + 511 + size}"}
                )
                with urllib.request.urlopen(req, timeout=140) as response:
                    assert response.status == 206
                    item = tarfile.TarInfo.frombuf(response.read(512), "ascii", "strict")
                    assert item.name == name and item.size == size
                    data = response.read()
                    assert len(data) == size
                    f.write_bytes(data)
            print("[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY]", f.stem, f.stat().st_size, flush=True)
            return f
        except Exception as exc:
            print(name, repr(exc), flush=True)
            if attempt == 3:
                raise
            time.sleep(2**attempt)


if __name__ == "__main__":
    TEMP.mkdir(exist_ok=True)
    with ThreadPoolExecutor(3) as pool:
        list(pool.map(download, manifest()))
