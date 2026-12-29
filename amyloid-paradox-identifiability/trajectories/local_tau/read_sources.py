"""Optional checks on public PDFs and previously identified plot coordinates."""

import argparse
import csv
import hashlib
import subprocess
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path

import numpy as np
import pymupdf as pdf

HERE = Path(__file__).resolve().parent
CACHE = HERE.parent / "private"
SOURCES = {
    "ts_4209049.pdf": (
        "PMC4209049.1/PMC4209049.1.pdf",
        "c2fd2f0eb769f4c73ee04bb7e94456d4901309ca99adcbb71c0b7d77cf095b10",
    ),
    "lt_m.pdf": (
        "PMC8979934.2/PMC8979934.2.pdf",
        "068b1b8cb3c97f62c445bba2e4dc4cdd6bdc828f0b5c73a5a458b3ea26df69dd",
    ),
    "ts_11652575.pdf": (
        "PMC11652575.1/PMC11652575.1.pdf",
        "2450146b9dba53d0e91f36c1cc30eda68ddac53ad6f9338299dc22c41fa9c1bf",
    ),
    "lt_s.docx": (
        "PMC11652575.1/401_2024_2839_MOESM1_ESM.docx",
        "d5d8d80b6835c727e51a14ea7f4cfa418585f0ea52b7d2ecd831db6fa87845fb",
    ),
    "hf_12089071.pdf": (
        "PMC12089071.1/PMC12089071.1.pdf",
        "8e8c38357680b530593898565be000092a8366d4d510246f724f6aff60da6500",
    ),
}


def check(fetch):
    CACHE.mkdir(exist_ok=True)
    for name, (url, digest) in SOURCES.items():
        path = CACHE / name
        if fetch and not path.exists():
            subprocess.run(
                [
                    "curl",
                    "-fsSL",
                    "https://pmc-oa-opendata.s3.amazonaws.com/" + url,
                    "-o",
                    str(path),
                ],
                check=True,
            )
        assert hashlib.sha256(path.read_bytes()).hexdigest() == digest, name
    with pdf.open(CACHE / "ts_4209049.pdf") as doc:
        text = " ".join((" ".join(x.get_text() for x in doc)).split())
        for s in ["76.0 ± 2.9%", "33.7%/37.5%/", "4.8% (pre-only/post-only/both)"]:
            assert s in text
    with pdf.open(CACHE / "hf_12089071.pdf") as doc:
        text = " ".join((" ".join(x.get_text() for x in doc)).split())
        for s in ["20 minutes", "1 hour at d20", "before staining"]:
            assert s in text, s
    with zipfile.ZipFile(CACHE / "lt_s.docx") as z:
        text = "".join(ET.fromstring(z.read("word/document.xml")).itertext())
        assert "15 minutes, 1 hour, 4 hours, and 24 hours" in text


def raster(pm):
    return (
        np.frombuffer(pm.samples, dtype=np.uint8)
        .reshape((pm.height, pm.width, pm.n))[:, :, :3]
        .mean(axis=-1)
    )


def readings():
    rows = []
    with pdf.open(CACHE / "lt_m.pdf") as doc:
        a = raster(pdf.Pixmap(doc, 184))
        # Fig 8. Manual x in the interior of bar and y at bar top. Axis ticks 0 to 400.
        for region, bottom, top, vals in [
            ("frontal", 269, 90, [(159, 143), (230, 145), (282, 209), (360, 225)]),
            (
                "hippocampal",
                268,
                89,
                [(670, 159.5), (744, 240), (825, 223.5), (883, 223.5)],
            ),
        ]:
            for arm, (x, y) in zip(
                ["control", "amyloid", "preformed_tau", "both"], vals, strict=True
            ):
                assert a[int(y) - 2 : int(y) + 3, x].min() < 200
                rows.append(
                    {
                        "study": "Marcatti",
                        "panel": region,
                        "arm": arm,
                        "x": x,
                        "y": y,
                        "value": f"{(bottom - y) * 400 / (bottom - top):.3f}",
                        "units": "percent_of_basal",
                    }
                )
    with pdf.open(CACHE / "ts_11652575.pdf") as doc:
        pm = doc[15].get_pixmap(matrix=pdf.Matrix(5, 5), clip=(370, 76, 555, 201))
        a = raster(pm)
        # Bottom (linear) section of Fig 4c. All four bars are below the axis break.
        for conc, x, y in [
            (0, 359, 382),
            (2.5, 435, 356),
            (5, 540, 301),
            (10, 642, 304),
        ]:
            assert a[y - 3 : y + 4, x].min() < 170
            rows.append(
                {
                    "study": "Kadamangudi",
                    "panel": "internalized_tau",
                    "arm": f"amyloid_{conc}_uM",
                    "x": x,
                    "y": y,
                    "value": f"{(516.5 - y) * 2.5 / (516.5 - 178.5):.3f}",
                    "units": "relative_fluorescence",
                }
            )
    return rows


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--fetch", action="store_true")
    parser.add_argument("--write", action="store_true")
    a = parser.parse_args()
    check(a.fetch)
    path = HERE / "human_synapses.csv"
    rows = readings()
    if a.write:
        with path.open("w") as stream:
            w = csv.DictWriter(stream, fieldnames=rows[0], lineterminator="\n")
            w.writeheader()
            w.writerows(rows)
    with path.open() as stream:
        assert list(csv.DictReader(stream)) == [
            {k: str(v) for k, v in row.items()} for row in rows
        ]
    print("Five source files checked, including 12 digitized bar heights.")
