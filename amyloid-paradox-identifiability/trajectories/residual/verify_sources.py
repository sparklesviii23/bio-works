"""Optional checks against hashed source PDFs, in the parent folder's ignored cache."""

import hashlib
import subprocess
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

from bridge import ASSAYS, GAP, HERE

FILES = {
    "pmda.pdf": (
        "https://www.pmda.go.jp/files/000267068.pdf",
        "2b108f9184b122a72dea06a5eec6d2c93764f96b7c3d1ade12f4291a02c953f7",
    ),
    "PMC11047064-open.pdf": (
        "https://pmc-oa-opendata.s3.amazonaws.com/PMC11047064.1/PMC11047064.1.pdf",
        "6aabc774498c51eb34f0b6c644897abd8296f167678bc9f6c1bcc7abbdfcf080",
    ),
    "gapstudy.pdf": (
        "https://pmc-oa-opendata.s3.amazonaws.com/PMC9768996.1/PMC9768996.1.pdf",
        "6fb38cd31c111be2da9c695cbb533a6b21da3c28227e6ca42efd6c4ee2afe983",
    ),
}


def fetch(name):
    folder = HERE.parent / "private"
    folder.mkdir(mode=0o700, exist_ok=True)
    file = folder / name
    url, sha = FILES[name]
    stream = (
        file.read_bytes()
        if file.exists()
        else subprocess.check_output(["curl", "-fsSL", "--retry", "2", url])
    )
    if hashlib.sha256(stream).hexdigest() != sha:
        raise ValueError("Check updated source " + name)
    if not file.exists():
        file.write_bytes(stream)
    return str(file)


def crop(pdf, page, dpi, x, y, width, height):
    with tempfile.TemporaryDirectory() as work:
        stem = Path(work) / "out"
        cmd = [
            "pdftoppm",
            "-f",
            page,
            "-l",
            page,
            "-r",
            dpi,
            "-x",
            x,
            "-y",
            y,
            "-W",
            width,
            "-H",
            height,
            "-png",
            "-singlefile",
            pdf,
            stem,
        ]
        subprocess.run(list(map(str, cmd)), check=True)
        return np.asarray(Image.open(stem.with_suffix(".png")).convert("RGB")).astype(
            int
        )


def run():
    pmda = fetch("pmda.pdf")
    s = subprocess.check_output(
        ["pdftotext", "-f", "16", "-l", "16", "-layout", pmda, "-"], text=True
    )
    s = s.split("3.1.1.7")[1]
    for row in ASSAYS[:2]:
        for key in ["control", "amyloid", "with_antibody"]:
            if "+" + row[key] + "%" not in s:
                raise ValueError("Recheck PMDA table")
    print("PMDA LTP values present")
    panel = crop(fetch("PMC11047064-open.pdf"), 3, 600, 944, 2440, 3560, 360)
    # Anchor measurements at the top-center of the colored bars. Tolerate
    # antialiasing and the small reported mean vs plotted bar asymmetry.
    for row, (x1, x2, top, bottom) in zip(
        ASSAYS[2:],
        [
            (225, 303, 41, 326),
            (711, 786, 31, 324),
            (2968, 3041, 47, 315),
            (3429, 3503, 40, 306),
        ],
    ):
        for x, key in [(x1, "amyloid"), (x2, "with_antibody")]:
            y = round(bottom - (bottom - top) * float(row[key]) / 100)
            r, g, b = panel[y - 6 : y + 7, x - 24 : x + 24].transpose(2, 0, 1)
            if np.sum((r > g + 40) & (r > b + 90)) < 30:
                raise ValueError("Recheck Singh " + row["id"])
    print("Four synaptic marker bar pairs checked against Fig. 2")
    phase = fetch("gapstudy.pdf")
    im = crop(phase, 15, 500, 925, 625, 2440, 1030)
    r, g, b = im.transpose(2, 0, 1)
    for row, (xp, xt) in zip(
        GAP,
        [
            (934, 947),
            (1000, 1011),
            (1717, 1726),
            (1889, 1897),
            (2060, 2074),
            (2233, 2245),
        ],
    ):
        for x, arm, mask in [
            (xp, "placebo", (r < 60) & (b < 60)),
            (xt, "treated", (b - r > 65) & (g < 120)),
        ]:
            y = round(935 - float(row[arm]) * 201)
            if mask[y - 9 : y + 10, x - 9 : x + 10].sum() < 105:
                raise ValueError("Recheck Figure 9 points")
            key = "se_p" if arm == "placebo" else "se_t"
            for side in (-1, 1):
                u = round(y + 201 * side * float(row[key]))
                if mask[u - 4 : u + 5, x - 23 : x + 24].sum(axis=1).max() < 16:
                    raise ValueError("Recheck error bar " + row["visit"])
    print("Six phase 2 point pairs and arm error bars checked against Fig. 9A")


if __name__ == "__main__":
    run()
