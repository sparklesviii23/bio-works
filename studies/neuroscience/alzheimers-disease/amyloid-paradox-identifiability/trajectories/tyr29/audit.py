"""Re-read published plot symbols and check an orthogonal supplement for comparable data."""

import argparse
import csv
import hashlib
import subprocess
from pathlib import Path

import openpyxl
import pymupdf

HERE = Path(__file__).resolve().parent
CACHE = HERE.parent / "private"
SOURCES = {
    "hf_12089071.pdf": (
        "PMC12089071.1/PMC12089071.1.pdf",
        "8e8c38357680b530593898565be000092a8366d4d510246f724f6aff60da6500",
    ),
    "y29_proteins.xlsx": (
        "PMC13750096.1/pr6c00539_si_002.xlsx",
        "b2980d0ef54b1e3868cf99bb3db3dc0374e1779a67b95c79c018594788fd581b",
    ),
}
GROUPS = ("WT", "KO_GFP", "2N4R", "1N4R", "0N4R", "2N3R", "1N3R", "0N3R")


def obtain(fetch):
    CACHE.mkdir(exist_ok=True)
    for name, (key, sha) in SOURCES.items():
        p = CACHE / name
        if not p.exists() and fetch:
            subprocess.run(
                [
                    "curl",
                    "-fsSL",
                    "--max-time",
                    "90",
                    "https://pmc-oa-opendata.s3.amazonaws.com/" + key,
                    "-o",
                    str(p),
                ],
                check=True,
            )
        if hashlib.sha256(p.read_bytes()).hexdigest() != sha:
            raise ValueError(name)


def dots():
    rows = [["panel", "form", "condition", "path", "value"]]
    with pymupdf.open(CACHE / "hf_12089071.pdf") as doc:
        d = doc[16].get_drawings()
        for panel, zero, high, units, cond, spans in [
            (
                "5B",
                202,
                197,
                100,
                "control",
                [
                    (257, 261),
                    (250, 254),
                    (242, 247),
                    (234, 238),
                    (226, 230),
                    (218, 222),
                    (211, 215),
                    (204, 208),
                ],
            ),
            (
                "5C",
                314,
                309,
                100,
                "amyloid",
                [
                    (364, 372, 2),
                    (357, 361),
                    (350, 354),
                    (343, 347),
                    (336, 340),
                    (329, 333),
                    (323, 326),
                    (316, 320),
                ],
            ),
            (
                "5G",
                681,
                678,
                15,
                "basal",
                [
                    (725, 729),
                    (),
                    (718, 722),
                    (711, 715),
                    (703, 707),
                    (696, 700),
                    (690, 693),
                    (683, 687),
                ],
            ),
        ]:
            base = d[zero]["rect"].y0
            scale = units / (base - d[high]["rect"].y0)
            for form, span in zip(GROUPS, spans, strict=True):
                if not span:
                    continue
                for idx in range(*span):
                    point = d[idx]["rect"]
                    assert d[idx]["type"].startswith("f") and 2 < point.height < 4
                    val = (base - (point.y0 + point.y1) / 2) * scale
                    rows.append([panel, form, cond, str(idx), f"{val:.6f}"])
    return rows


def supplement():
    book = openpyxl.load_workbook(
        CACHE / "y29_proteins.xlsx", read_only=True, data_only=True
    )
    data = [
        [
            "sheet",
            "peptide_header_count",
            "protein_header_count",
            "Y29_region_peptide_rows",
        ]
    ]
    for sheet in book.worksheets:
        if not sheet.title.startswith(("1N4R_", "2N4R_")):
            continue
        n = m = hits = 0
        column = None
        for row in sheet.values:
            if "Sequence" in row and "Modifications" in row:
                n += 1
                column = row.index("Sequence")
            if "Accession" in row and "Description" in row:
                m += 1
            if column is not None and "DQGGY" in str(row[column]).upper():
                hits += 1
        data.append([sheet.title, str(n), str(m), str(hits) if n else "NA"])
    book.close()
    return data


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--fetch", action="store_true")
    parser.add_argument("--write", action="store_true")
    args = parser.parse_args()
    obtain(args.fetch)
    for filename, rows in [("points.csv", dots()), ("coverage.csv", supplement())]:
        filepath = HERE / filename
        if args.write:
            with filepath.open("w") as f:
                csv.writer(f, lineterminator="\n").writerows(rows)
        with filepath.open() as f:
            assert list(csv.reader(f)) == rows
        print("Reproduced", filename, len(rows) - 1, "entries")
