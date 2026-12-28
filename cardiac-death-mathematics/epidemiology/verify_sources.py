"""Reopen audited public documents. No files written, no patient rows printed."""

import csv
import hashlib
import io
import json
import re
import subprocess
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path

HOME = Path(__file__).resolve().parent


def verify():
    sources = list(csv.DictReader((HOME / "source_hashes.csv").open()))
    source = json.loads((HOME / "inputs.json").read_text())
    for row in sources:
        name = row["file"]
        if name == "subject-info.csv":
            continue  # music.py separately checks its hash before any analysis
        if not (
            name.endswith(".xml")
            or name.endswith(".docx")
            or name.startswith("subject-info_")
            or name
            in ["SHA256SUMS.txt", "PMC5010094.txt", "PMC9034059.txt", "PMC12317826.txt"]
        ):
            continue
        b = subprocess.check_output(
            ["curl", "-fsSL", "--retry", "2", "--max-time", "60", row["url"]]
        )
        if hashlib.sha256(b).hexdigest() != row["sha256"]:
            raise ValueError("Public file has changed, inspect " + name)
        if name.endswith(".xml"):
            body = ET.fromstring(b).find("body")
            text = " ".join("".join(body.itertext()).split())
            if name.startswith("PMC1156"):
                rows = [
                    "|".join("".join(k.itertext()) for k in r)
                    for r in body.findall(".//tr")
                ]
                for phase in source["PROFID"]["cif_percent_with_CI"].values():
                    for month, strata in phase.items():
                        cells = [
                            "%.2f%% (%.2f%%, %.2f%%)" % tuple(strata[g])
                            for g in ("ICD", "H", "L")
                        ]
                        if not any(
                            r.strip() == "|".join([month, *cells]) for r in rows
                        ):
                            raise ValueError(cells)
                for x in [
                    "46.5, and 57.6 months",
                    "1193 non-ICD",
                    "1567 non-ICD",
                    "sudden cardiac death/sudden cardiac arrest",
                ]:
                    if x not in text:
                        raise ValueError(x)
            if name.startswith("PMC1270"):
                for x in [
                    "n = 5969",
                    "5869 consecutive",
                    "157/716",
                    "449/716",
                    "110/716",
                ]:
                    if x not in text:
                        raise ValueError(x)
        if name.endswith(".docx"):
            doc = ET.fromstring(
                zipfile.ZipFile(io.BytesIO(b)).read("word/document.xml")
            )

            def vals(r):
                return [
                    "".join(t.text or "" for t in x.findall(".//{*}t")).strip()
                    for x in r.findall("{*}tc")
                ]

            rows = [vals(x) for x in doc.findall(".//{*}tr")]
            if name.startswith("eha"):
                oe = [
                    r[-1]
                    for r in rows
                    if len(r) == 3 and "model" in r[1].lower() and ("ICD" in r[0])
                ]
                expected = [
                    "%.2f (%.2f, %.2f)" % tuple(v)
                    for h in (12, 36)
                    for g in ("ICD", "H", "L")
                    for v in source["PROFID"][f"OE{h}_summary_and_PI"][g]
                ]
                if oe != expected:
                    raise ValueError("Suppl Table 3")
            else:
                observed = [
                    [int(re.match(r"\d+", v)[0]) for v in r[-4:-1]]
                    for r in rows
                    if "Count" in r and r[0] != "Total" and len(r) >= 7
                ]
                expected = [
                    x
                    for table in source["cases"]["Fingesture"][
                        "fibrosis_rows_substantial_moderate_mild_none_by_ef_ascending"
                    ].values()
                    for x in table
                ]
                if observed != expected:
                    raise ValueError(("Fingesture Tables S1–S4", observed))
        if name == "PMC5010094.txt" and "SCD cases 36 7 208 67" not in " ".join(
            b.decode().split()
        ):
            raise ValueError("Table 3")
        if name == "SHA256SUMS.txt":
            for src in sources:
                if (
                    src["file"].startswith("subject-info")
                    and src["sha256"] + " " + src["file"] not in b.decode()
                ):
                    raise ValueError("MUSIC manifest")
        print("verified", name)


if __name__ == "__main__":
    verify()
