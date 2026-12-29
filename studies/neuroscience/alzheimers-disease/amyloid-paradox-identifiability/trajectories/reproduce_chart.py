"""Optional check of the CO-20 digitization, using Poppler and Pillow."""

import hashlib
import subprocess

import numpy as np
from PIL import Image

from evidence import HERE
from timing import HASH, LECANEMAB, PLACEBO, SOURCE


def centers(im, blue):
    r, g, b = im.transpose(2, 0, 1)
    mask = ((b - r > 95) & (g - r > 50) & (b > 100)) if blue else (im.max(axis=2) < 60)
    values = []
    for x in [718, 861, 1007, 1153, 1296, 1441]:
        hits = np.where(mask[260:790, x - 14 : x + 14].sum(axis=1) > 13)[0] + 260
        blocks = [
            z for z in np.split(hits, np.where(np.diff(hits) > 1)[0] + 1) if len(z) > 10
        ]
        if len(blocks) != 1:
            raise ValueError(f"Recheck digitization at x={x}")
        values.append(float(blocks[0].mean()))
    return np.array(values)


if __name__ == "__main__":
    folder = HERE / "private"
    folder.mkdir(exist_ok=True, mode=0o700)
    pdf = folder / "briefing.pdf"
    if not pdf.exists():
        subprocess.run(
            ["curl", "-fsSL", "--max-time", "90", SOURCE.split("#")[0], "-o", str(pdf)],
            check=True,
        )
    if hashlib.sha256(pdf.read_bytes()).hexdigest() != HASH:
        raise ValueError("Check slide version")
    subprocess.run(
        [
            "pdftoppm",
            "-f",
            "20",
            "-l",
            "20",
            "-r",
            "144",
            "-singlefile",
            "-png",
            str(pdf),
            str(folder / "co20"),
        ],
        check=True,
    )
    im = np.asarray(Image.open(folder / "co20.png").convert("RGB")).astype(int)
    for blue, reference in [(False, PLACEBO), (True, LECANEMAB)]:
        measured = centers(im, blue)
        print("lecanemab" if blue else "placebo", measured)
        if max(abs(measured - reference)) > 1:
            raise ValueError("Recheck position differences >1 pixel")
