"""Recheck selected human summary data, optionally downloading the open supplement."""

import csv
import hashlib
import subprocess
import sys
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
FILE = HERE.parent / "private" / "site_H.docx"
URL = "https://pmc-oa-opendata.s3.amazonaws.com/PMC7450927.1/40478_2020_1019_MOESM1_ESM.docx"
SHA = "3211f0303d6d8eac0b59d0c6662d3e51f383960296b8e3eea63c1eab1ea03ce0"


def table():
    if not FILE.exists() and "--fetch" in sys.argv:
        FILE.parent.mkdir(exist_ok=True)
        subprocess.run(
            ["curl", "-fsSL", "--max-time", "60", URL, "-o", str(FILE)], check=True
        )
    if hashlib.sha256(FILE.read_bytes()).hexdigest() != SHA:
        raise ValueError("Supplement changed")
    with zipfile.ZipFile(FILE) as z:
        doc = ET.fromstring(z.read("word/document.xml"))
    t = doc.find(".//{*}tbl")
    cols = ["site", "AD_pct", "control_pct", "reported_ratio", "aqua_standard"]
    data = []
    for r in t.findall("{*}tr"):
        cells = ["".join(c.itertext()) for c in r.findall("{*}tc")]
        if cells[3] == "all" and cells[2] not in ("No phosphorylation", "S184 or S185"):
            data.append(dict(zip(cols, [cells[2], *cells[4:7], cells[-1]])))
    assert len(data) == 14
    return data


if __name__ == "__main__":
    data = table()
    file = HERE / "horie.csv"
    if "--write" in sys.argv:
        with file.open("w") as f:
            writer = csv.DictWriter(f, fieldnames=data[0], lineterminator="\n")
            writer.writeheader()
            writer.writerows(data)
    with file.open() as f:
        assert data == list(csv.DictReader(f))
    print("Horie et al. Table S1 verified", len(data), "sites")
