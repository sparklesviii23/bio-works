"""Optional source verification. Local files only unless --fetch is requested."""

import argparse
import csv
import hashlib
import json
import subprocess
from pathlib import Path

import numpy as np
import openpyxl
import pymupdf as pdf

HERE = Path(__file__).resolve().parent
CACHE = HERE.parent / "private"
ROOT = "https://pmc-oa-opendata.s3.amazonaws.com/"
SOURCES = {
    "hf_12089071.pdf": (
        "PMC12089071.1/PMC12089071.1.pdf",
        "8e8c38357680b530593898565be000092a8366d4d510246f724f6aff60da6500",
    ),
    "ts_b.xlsx": (
        "PMC8410795.1/41467_2021_25344_MOESM7_ESM.xlsx",
        "121f9ad2c9e6002e68095980bdf35ecd5a66e69e9778d0ea2fc319a1fdcb3bb9",
    ),
    "ts_13516559.pdf": (
        "PMC13516559.1/PMC13516559.1.pdf",
        "29cd1b2913eeec18b5e1ef7aaaa545c7baf2434c7b03b5bb3104c6deb66924f5",
    ),
    "ts_auto.json": ("https://clinicaltrials.gov/api/v2/studies/NCT04619420", None),
}


def obtain(fetch):
    CACHE.mkdir(exist_ok=True)
    for name, (url, digest) in SOURCES.items():
        path = CACHE / name
        if fetch and not path.exists():
            subprocess.run(
                [
                    "curl",
                    "-fsSL",
                    url if url.startswith("https:") else ROOT + url,
                    "-o",
                    str(path),
                ],
                check=True,
            )
        if digest and hashlib.sha256(path.read_bytes()).hexdigest() != digest:
            raise ValueError(name)


def buchholz():
    rows = []
    with pdf.open(CACHE / "hf_12089071.pdf") as doc:
        for page, metric, base, span, sels in [
            (
                14,
                "somatic",
                198.82,
                2 / (198.82 - 101.06),
                {"control": (), "3h": (106, 107), "24h": (96, 97)},
            ),
            (
                16,
                "pS262",
                567.57,
                15 / (567.57 - 456.28),
                {
                    "WT": (),
                    "2N4R": (722,),
                    "1N4R": (715,),
                    "0N4R": (707, 708),
                    "2N3R": (700,),
                    "1N3R": (693,),
                    "0N3R": (687,),
                },
            ),
        ]:
            r = doc[page].get_drawings()
            for group, ids in sels.items():
                if ids:
                    upper = min(r[i]["rect"].y0 for i in ids)
                    lower = max(r[i]["rect"].y1 for i in ids)
                    m, e = (
                        (base - (upper + lower) / 2) * span,
                        (lower - upper) / 2 * span,
                    )
                else:
                    m, e = 1.0, 0.0
                rows.append(
                    {
                        "readout": metric,
                        "group": group,
                        "fold": f"{m:.5f}",
                        "se": f"{e:.5f}",
                        "pdf_paths": " ".join(map(str, ids)),
                    }
                )
    return rows


# Manually read center coordinates of the published symbols at the indicated zoom.
# x,y pairs per group. Calibration uses y positions of the 0 and 2 ticks.
PANELS = [
    (
        "somatic_tau",
        9,
        (181, 499, 291, 582),
        8,
        593,
        144,
        [
            [(247, 369), (267, 369), (286, 369)],
            [(351, 222), (351, 251), (351, 331)],
            [(416, 408), (435, 369), (454, 392)],
            [(501, 331), (520, 370), (539, 338)],
            [(585, 231), (604, 272), (623, 234)],
        ],
    ),
    (
        "Homer1",
        10,
        (175, 371, 258, 448),
        8,
        516,
        78,
        [
            [(232, 297), (251, 297), (270, 297)],
            [(334, 362), (334, 393), (334, 432)],
            [(416, 325), (416, 347), (416, 395)],
            [(498, 194), (498, 355), (498, 389)],
            [(561, 403), (580, 444), (598, 407)],
        ],
    ),
    (
        "polyE",
        9,
        (346, 499, 435, 582),
        6,
        443,
        119,
        [
            [(156, 281), (170, 281), (184, 281)],
            [(216, 162), (230, 235), (244, 173)],
            [(277, 285), (291, 310), (305, 292)],
            [(338, 277), (352, 328), (366, 283)],
            [(399, 189), (412, 136), (426, 177)],
        ],
    ),
]


def al_kabbani():
    rows = []
    with pdf.open(CACHE / "ts_13516559.pdf") as doc:
        for metric, page, box, zoom, base, top, groups in PANELS:
            render = doc[page - 1].get_pixmap(matrix=pdf.Matrix(zoom, zoom), clip=box)
            pixels = np.frombuffer(render.samples, dtype=np.uint8).reshape(
                render.height, render.width, render.n
            )
            for label, pts in zip(
                ["control", "amyloid", "TTLL1", "TTLL4", "TTLL6"], groups, strict=True
            ):
                for x, y in pts:
                    # Check that every marked point coincides with dark ink on the pinned figure.
                    assert pixels[y - 3 : y + 4, x - 3 : x + 4, :3].mean() < 45, (
                        metric,
                        x,
                        y,
                    )
                    rows.append(
                        {
                            "marker": metric,
                            "arm": label,
                            "px": x,
                            "py": y,
                            "fold": f"{2 * (base - y) / (base - top):.6f}",
                        }
                    )
    return rows


def bassil():
    sheet = openpyxl.load_workbook(CACHE / "ts_b.xlsx", data_only=True, read_only=True)[
        "Figure 2"
    ]
    r = list(sheet.values)
    assert r[28][4:28] == r[29][4:28]
    rows = []
    for measure, start, stop in [
        ("p396_404", 28, 34),
        ("synapsin", 39, 44),
        ("CUX2", 6, 12),
        ("MAP2", 17, 23),
        ("NFL", 50, 56),
    ]:
        for i in range(start, stop + 1):
            for j, dose in enumerate([5, 2.5, 1.25, 0.6, 0.32, 0]):
                a = 4 + j * 4
                values = r[i - 1][a : a + 4]
                rows.append(
                    dict(
                        marker=measure,
                        source_row=i,
                        day=r[i - 1][3],
                        label_uM=dose,
                        **{f"well{n + 1}": v for n, v in enumerate(values)},
                    )
                )
    return rows


def patients():
    data = json.loads((CACHE / "ts_auto.json").read_bytes())
    q = data["resultsSection"]["outcomeMeasuresModule"]["outcomeMeasures"]
    rows = []
    for i, cl, label in [(0, 0, "iADRS"), (6, 0, "CDR_SB"), (10, 1, "free_p217")]:
        m = q[i]
        assert "Week 104" in m["timeFrame"]
        v = m["classes"][cl]
        if cl:
            assert "Free" in v["title"]
        for j, (arm, c) in enumerate(
            zip(
                ["1000", "3000", "placebo"],
                v["categories"][0]["measurements"],
                strict=True,
            )
        ):
            assert arm.lower() in m["groups"][j]["title"].lower()
            h = m["denoms"][0]["counts"][j]
            assert h["groupId"] == c["groupId"]
            a = m["analyses"][j] if j != 2 and i != 10 else {}
            if a:
                assert a["groupIds"] == [c["groupId"], m["groups"][2]["id"]]
            rows.append(
                {
                    "measure": label,
                    "arm_mg": arm,
                    "n": h["value"],
                    "change": c["value"],
                    "sd": c["spread"],
                    "adjusted_difference": a.get("paramValue", ""),
                    "low": a.get("ciLowerLimit", ""),
                    "high": a.get("ciUpperLimit", ""),
                }
            )
    return rows


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--fetch", action="store_true")
    parser.add_argument("--write", action="store_true")
    args = parser.parse_args()
    obtain(args.fetch)
    for extract in (buchholz, al_kabbani, bassil, patients):
        file = HERE / (extract.__name__ + ".csv")
        rows = [
            {k: str(v) if v is not None else "" for k, v in row.items()}
            for row in extract()
        ]
        if args.write:
            with file.open("w") as stream:
                writer = csv.DictWriter(stream, fieldnames=rows[0], lineterminator="\n")
                writer.writeheader()
                writer.writerows(rows)
        with file.open() as stream:
            assert list(csv.DictReader(stream)) == rows
        print(len(rows), file.name, "source checks passed")
