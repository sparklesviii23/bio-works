"""Optional check of published arm summaries and study text using Poppler."""

import csv
import hashlib
import re
import subprocess

from recovery_paths import ROOT

SOURCES = {
    "PMC11567862.1": "5a98f7380c681847dfef0357ca4ab6b941e2178810676da1abe261cd8b13091b",
    "PMC11848342.1": "f832a718a61757e0c8640445e4439106c4fe6db5d0e0de74dc83b6d15c1e1259",
}


def source(stem):
    folder = ROOT.parent / "private"
    folder.mkdir(exist_ok=True, mode=0o700)
    path = folder / (stem + ".pdf")
    url = f"https://pmc-oa-opendata.s3.amazonaws.com/{stem}/{stem}.pdf"
    content = (
        path.read_bytes()
        if path.exists()
        else subprocess.check_output(["curl", "-fsSL", "--retry", "2", url])
    )
    if hashlib.sha256(content).hexdigest() != SOURCES[stem]:
        raise ValueError("Check source revision")
    if not path.exists():
        path.write_bytes(content)
    return (
        subprocess.check_output(["pdftotext", "-layout", path, "-"], text=True)
        .replace("−", "-")
        .split("\f")
    )


def run():
    pages = source("PMC11567862.1")
    table = pages[8]
    rows = list(csv.DictReader((ROOT / "observations.csv").read_text().splitlines()))

    def numbers(line):
        return list(map(float, re.findall(r"-?\d+(?:\.\d+)?", line)))

    for row in rows:
        segment = table.split("  RBANS total")[int(row["endpoint"] == "RBANS")].split(
            "  CDR-SOB\n"
        )[0]
        key = {
            "last on": "Last visit on treatment",
            "after washout": "Last visit after washout",
            "within-person recovery": "Change from last visit on treatment to last visit after washout",
        }[row["visit"]]
        lines = segment.split(key)[1].strip().splitlines()
        values = numbers(lines[0])
        samples = numbers(lines[1])
        stride = 1 if key.startswith("Change") else 2
        for arm, idx in [("", -1 - stride), ("0", -1)]:
            assert [float(row[k + arm]) for k in ["n", "mean", "sd"]] == [
                samples[idx],
                values[2 * idx],
                values[2 * idx + 1],
            ]
    assert "3.5 months" in pages[4]
    check = " ".join(" ".join(source("PMC11848342.1")).split())
    for v in [
        "25 ± 1 months",
        "-0.51, p = 0.02",
        "-0.52, p = 0.02",
        "aMCI patients",
        "2-year FU",
    ]:
        assert v in check, v
    print("Published numbers checked against both source PDFs")


if __name__ == "__main__":
    run()
