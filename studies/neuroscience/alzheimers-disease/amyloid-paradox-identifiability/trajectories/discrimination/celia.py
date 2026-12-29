"""Audit CELIA trial transcriptions against public slides. See CELIA.md."""

import argparse
import csv
import hashlib
import io
import itertools
import subprocess
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
CACHE = HERE.parent / "private"
MIRROR = "https://6ix-events-pro.s3.amazonaws.com/decks/p/cdgp1ztz/"
SHA256 = {
    11: "cfb04c620f1a0b176770c706110e7edcaf7f8cab32c08ffee3597cb4c0fe37cc",
    14: "eb50537f123eaae27892bd44c35a2ac3a3d5b580ce84860a6a8ed4721fb0a6b4",
}


def source(page, fetch):
    path = CACHE / f"disc_celia{page}.webp"
    if path.exists():
        data = path.read_bytes()
    elif fetch:
        data = subprocess.check_output(
            ["curl", "-fsSL", "--max-time", "45", MIRROR + f"{page}.webp"]
        )
    else:
        raise FileNotFoundError(f"Run celia.py --fetch to retrieve {path.name}")
    if hashlib.sha256(data).hexdigest() != SHA256[page]:
        raise ValueError(f"Unexpected version of CELIA slide {page}")
    if not path.exists():
        CACHE.mkdir(mode=0o700, exist_ok=True)
        path.write_bytes(data)
    image = np.asarray(Image.open(io.BytesIO(data)).convert("RGB"), dtype=int)
    if image.shape != (901, 1600, 3):
        raise ValueError("Check plot scale")
    return image


def lines(image, x0, x1, top, bottom):
    """Estimate endpoint y for each color from a line segment without the markers."""
    pad = 10
    red, green, blue = image[top:bottom, x0 + pad : x1 - pad].transpose(2, 0, 1)
    masks = [
        (abs(red - green) < 11) & (abs(red - blue) < 11) & (red > 65) & (red < 210),
        (red - green > 60) & (blue < 190),
        (blue - green > 35) & (blue > 105) & (red > 62) & (blue > red + 20),
        (green - red > 45) & (green - blue > 5) & (red < 140),
    ]
    ends = []
    for mask in masks:
        y, x = np.nonzero(mask)
        y, x = y + top, x + pad + x0
        for _ in range(3):
            if len(x) < 12:
                raise ValueError("Color trace absent")
            slope, offset = np.polyfit(x, y, 1)
            keep = abs(slope * x + offset - y) < 2
            x, y = x[keep], y[keep]
        ends.append(slope * np.array([x0, x1]) + offset)
    return np.array(ends)


def check_caps(image, cdr, se):
    # One visible cap per point. Some opposite caps are hidden by overlapping arms.
    # Rows are placebo, 60 mg, 115 mg every 24 w, 115 mg every 12 w.
    caps = np.array(
        [[349, 472, 588], [397, 391, 451], [406, 487, 552], [337, 489, 565]]
    )
    for row in caps:
        for x, y in zip([429, 693, 1000], row):
            band = image[y - 1 : y + 2, x - 4 : x + 5]
            if np.max(np.sum(band.mean(axis=2) < 210, axis=1)) < 5:
                raise ValueError(f"Missing error bar near {x}, {y}")
    np.testing.assert_allclose(abs(caps - (293.5 + 129.6 * cdr)), se * 129.6, atol=2)


def verify(fetch=False):
    with (HERE / "celia.csv").open() as stream:
        rows = list(csv.DictReader(stream))

    def fields(keys):
        return np.array([[float(r[key]) for key in keys] for r in rows])

    if [r["arm"] for r in rows] != ["placebo", "low", "mid", "high"]:
        raise ValueError("Check CELIA arm order")
    np.testing.assert_array_equal(
        fields(["n", "mg", "interval_weeks"]),
        [[115, 0, 12], [60, 60, 24], [115, 115, 24], [116, 115, 12]],
    )
    cdr = fields(["cdr24", "cdr48", "cdr76"])
    se = fields(["se24", "se48", "se76"])
    tau = fields([f"tau{w}" for w in range(12, 73, 12)])
    # Printed values transcribed independently from the AAIC slides and release.
    np.testing.assert_allclose(fields(["gap76"])[:, 0], [0, 0.54, 0.28, 0.18])
    np.testing.assert_allclose([float(r["p76"]) for r in rows[1:]], [0.12, 0.33, 0.53])
    np.testing.assert_allclose(cdr[:, -1], [2.1, 1.5, 1.8, 1.9], atol=0.055)
    np.testing.assert_allclose(se[:, -1], [0.2, 0.3, 0.2, 0.2], atol=0.05)
    np.testing.assert_allclose(cdr[0, -1] - cdr[:, -1], fields(["gap76"])[:, 0])

    # The gray placebo line overlaps orange approaching week 24. Use its outgoing
    # continuation and verify the week 48 point on both adjacent segments.
    slide = source(11, fetch)
    early = lines(slide, 429, 693, 350, 479)
    late = lines(slide, 693, 1000, 406, 566)
    y = np.column_stack((early[:, 0], early[:, 1], late[:, 1]))
    np.testing.assert_allclose(early[:, 1], late[:, 0], atol=2)
    np.testing.assert_allclose(y, 293.5 + 129.6 * cdr, atol=2)
    check_caps(slide, cdr, se)

    slide = source(14, fetch)
    xs = [188, 324, 462, 598, 735, 872, 1008]
    for j, (left, right) in enumerate(itertools.pairwise(xs)):
        segment = lines(slide, left, right, 211, 350 if j < 2 else 394)
        values = np.column_stack((np.ones(4) if j == 0 else tau[:, j - 1], tau[:, j]))
        np.testing.assert_allclose(segment, 474.5 - 246 * values, atol=2)
    print(
        "CELIA charts agree within 2 pixels. Printed week 76 contrasts and group sizes match the transcription."
    )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--fetch", action="store_true", help="Cache missing public slides"
    )
    verify(parser.parse_args().fetch)
