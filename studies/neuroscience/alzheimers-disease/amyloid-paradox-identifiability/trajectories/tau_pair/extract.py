"""Audit new plot measurements. No network unless --fetch is specified."""

import argparse
import csv
import hashlib
import subprocess
from pathlib import Path

import numpy as np
import pymupdf as pdf
from PIL import Image

HERE = Path(__file__).resolve().parent
CACHE = HERE.parent / "private"
SOURCES = {
    "hf_12089071.pdf": (
        "PMC12089071.1/PMC12089071.1.pdf",
        "8e8c38357680b530593898565be000092a8366d4d510246f724f6aff60da6500",
    ),
    "pairBell1.jpg": (
        "PMC12611310.1/ACEL-24-e70215-g001.jpg",
        "6ea4287a5fe47e79497997914dec8a428a21f478e9eab6cf0b0941ca99abb4db",
    ),
}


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


def buchholz():
    rows = []
    with pdf.open(CACHE / "hf_12089071.pdf") as doc:
        d = doc[12].get_drawings()
        # Central horizontal marks within violins, left to right as labeled.
        for form, index in zip(
            ("0N3R", "0N4R", "1N3R", "1N4R", "2N3R", "2N4R"),
            (151, 148, 144, 140, 137, 133),
        ):
            base = d[163]["rect"].y0
            scale = 15 / (base - d[166]["rect"].y0)
            rows.append(
                [
                    "B3B",
                    form,
                    "baseline",
                    "axonal_enrichment",
                    f"{(base - d[index]['rect'].y0) * scale:.5f}",
                    "",
                    index,
                ]
            )
        for page, ctrl, positive, spec in [
            (
                14,
                "KO",
                "WT",
                [
                    (
                        "B4G",
                        "peaks_min",
                        318,
                        321,
                        6,
                        [(326,), (337, 338), (349,), (356,)],
                    ),
                    (
                        "B4H",
                        "peak_height",
                        244,
                        247,
                        0.6,
                        [(256, 257), (268, 269), (280,), (287,)],
                    ),
                ],
            ),
            (
                16,
                "KO_GFP",
                "1N4R",
                [
                    (
                        "B5E",
                        "peaks_min",
                        449,
                        444,
                        10,
                        [(478, 479), (471,), (465,), (455, 456)],
                    ),
                    (
                        "B5F",
                        "peak_height",
                        507,
                        503,
                        0.8,
                        [(536,), (529,), (523,), (513, 514)],
                    ),
                ],
            ),
        ]:
            d = doc[page].get_drawings()
            for fig, label, zero, high, maximum, sets in spec:
                if page == 14:
                    sets = list(reversed(sets))
                    groups = (positive, ctrl)
                else:
                    groups = (ctrl, positive)
                base = d[zero]["rect"].y0
                scale = maximum / (base - d[high]["rect"].y0)
                for i, paths in enumerate(sets):
                    low = min(d[j]["rect"].y0 for j in paths)
                    high = max(d[j]["rect"].y1 for j in paths)
                    rows.append(
                        [
                            fig,
                            groups[i // 2],
                            ("control", "amyloid")[i % 2],
                            label,
                            f"{(base - (low + high) / 2) * scale:.6f}",
                            f"{(high - low) / 2 * scale:.6f}",
                            " ".join(map(str, paths)),
                        ]
                    )
    return rows


def bell():
    # Pixel positions read from the published raster. Extracted values are approximate.
    image = np.asarray(Image.open(CACHE / "pairBell1.jpg")).astype(int)
    assert image.shape[:2] == (1008, 709)
    r, g, b = image.transpose(2, 0, 1)
    orange = (r - b > 70) & (r > 160) & (g - b > 30)
    for panel, label, zero, unit, x0, xA, xE, y0 in [
        ("BS4e", "axonal", 817, 741, 82, 113, 176, 638),
        ("BS4f", "dendritic", 690, 632, 437, 468, 529, 580),
    ]:
        for i, col in enumerate((x0, xA, xE)):
            if not i:
                y = unit
            else:
                y = (
                    y0
                    + np.flatnonzero(
                        orange[y0:zero, col - 8 : col + 8].sum(axis=1) >= 5
                    )[0]
                )
            yield [
                panel,
                ("0N3R", "1xKXGA", "1xKXGE")[i],
                "baseline",
                label,
                f"{(zero - y) / (zero - unit):.2f}",
                "",
                f"x{col} y{y}",
            ]


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--fetch", action="store_true")
    parser.add_argument("--write", action="store_true")
    args = parser.parse_args()
    obtain(args.fetch)
    rows = (
        [
            [
                "panel",
                "form",
                "condition",
                "measurement",
                "value",
                "sem",
                "source_position",
            ]
        ]
        + buchholz()
        + list(bell())
    )
    target = HERE / "human.csv"
    if args.write:
        with target.open("w") as f:
            csv.writer(f, lineterminator="\n").writerows(rows)
    with target.open() as f:
        assert list(csv.reader(f)) == [list(map(str, row)) for row in rows]
    print("Checked", len(rows) - 1, "plot entries")
