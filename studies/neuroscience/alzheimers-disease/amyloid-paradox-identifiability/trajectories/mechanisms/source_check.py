"""Recheck transcription against public FDA documents using pdftotext and pdftoppm."""

import hashlib
import re
import subprocess
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

from models import ADAS, ADL, HERE, PET, V

CACHE = HERE.parent / "private"
FDA = "https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf"
SLIDES = "https://www.fda.gov/media/169338/download"
POSTER = "https://www.eisaimedicalinformation.com/-/media/Files/EisaiMedicalInformation/Neurology/Congress-Materials/AAN-2025/van-Dyck-et-al_Clarity-AD-36M-OLE---AAN-Poster---02APRIL25.pdf?hash=460cecf5-bdf4-4058-9905-d1a6d574e379"


def get(name, url, expected):
    path = CACHE / name
    if not path.is_file():
        CACHE.mkdir(exist_ok=True, mode=0o700)
        content = subprocess.check_output(
            ["curl", "-fsSL", "--retry", "2", "--max-time", "120", url]
        )
        if hashlib.sha256(content).hexdigest() != expected:
            raise ValueError("Check new version of " + url)
        path.write_bytes(content)
    if hashlib.sha256(path.read_bytes()).hexdigest() != expected:
        raise ValueError("PDF mismatch")
    return str(path)


def check_table():
    fda = get(
        "fda301.pdf",
        FDA,
        "e74fb0d9c8a01c058b03d654cd8b9d6a4f2a5d07b8e21149a6e46d5c4609b747",
    )
    text = subprocess.check_output(
        ["pdftotext", "-layout", "-f", "144", "-l", "145", fda, "-"], text=True
    )
    sections = re.split(r"(?m)^\s*Week (?:13|27|39|53|65|79)\s*$", text)[1:]
    if len(sections) != 6:
        raise ValueError("Could not locate Table 6")
    for section, r in zip(sections, V):
        for label, columns in [
            ("n", ["n_p", "n_t"]),
            ("Adjusted mean", ["p", "t", "alt_p", "alt_t"]),
            ("Standard error", ["p_se", "t_se"]),
            ("Difference from placebo", ["gap", "alt_gap"]),
            ("95% CI for difference", ["high", "low", "alt_high", "alt_low"]),
        ]:
            line = next(
                l.strip() for l in section.splitlines() if l.strip().startswith(label)
            )
            raw = re.findall(r"-?\d+(?:\.\d+)?", line[len(label) :])
            direction = -1 if label.startswith(("Difference", "95%")) else 1
            np.testing.assert_allclose(
                np.array(raw[: len(columns)], float) * direction,
                [r[c] for c in columns],
            )
    print(
        "All 6 primary and FDA sensitivity contrasts, intervals and arm means match Table 6."
    )


def check_images():
    slides = get(
        "briefing.pdf",
        SLIDES,
        "63082882e9b7542e965ab317c8c07b77c2ffc055882f4168f0ad27a2ee09d823",
    )
    poster = get(
        "poster.pdf",
        POSTER,
        "ef8702892a7707572d5d6e50166163f187ed1bfe449a9937241f638c4129393e",
    )
    with tempfile.TemporaryDirectory() as work:

        def render(pdf, opts):
            out = Path(work) / "frame"
            subprocess.run(
                ["pdftoppm", *opts, "-singlefile", "-png", pdf, str(out)], check=True
            )
            return np.array(Image.open(out.with_suffix(".png")).convert("RGB")).astype(
                int
            )

        for page, xx, expect, scale, tol in [
            (21, [718, 862, 1153, 1441], PET[1:], 637 / 70, 0.3),
            (22, [718, 862, 1007, 1153, 1296, 1441], ADAS, 637 / 6, 0.03),
            (23, [862, 1153, 1441], ADL, 637 / 6, 0.04),
        ]:
            im = render(slides, ["-f", str(page), "-l", str(page), "-r", "144"])
            r, g, b = im.transpose(2, 0, 1)
            p = im.max(axis=2) < 60
            t = (b - r > 95) & (g - r > 50) & (b > 100)

            def marker(mask, x):
                hits = np.where(mask[235:830, x - 16 : x + 16].sum(axis=1) > 13)[0]
                blocks = [
                    z
                    for z in np.split(hits, np.where(np.diff(hits) > 1)[0] + 1)
                    if len(z) > 10
                ]
                if len(blocks) != 1:
                    raise ValueError("Check markers by eye")
                return blocks[0].mean()

            vals = np.array([abs(marker(t, x) - marker(p, x)) / scale for x in xx])
            print(page, np.round(vals, 3))
            np.testing.assert_allclose(vals, expect, atol=tol)
        im = render(
            poster,
            [
                "-scale-to",
                "9000",
                "-x",
                "2230",
                "-y",
                "1295",
                "-W",
                "1420",
                "-H",
                "1030",
            ],
        )
        r, g, b = im.transpose(2, 0, 1)
        green = (g > 65) & (g > r + 45) & (g > b + 20)
        from extended import DELAY, EARLY

        for x, e, gap in zip([946, 1111, 1276], EARLY, DELAY):
            # Two green lines after crossover. Evaluate the centroid of each
            # trace across +/-20 pixels. Avoid magenta ADNI points and annotation.
            for val in (e, e + gap):
                cy = round(176 + val * 117)
                mask = green[cy - 19 : cy + 20, x - 20 : x + 16]
                center = np.nonzero(mask)[0].mean() + cy - 19
                if mask.sum() < 100 or abs(center - cy) > 5:
                    raise ValueError("Recheck extension centers")
        print("Poster Figure 3 extension centers checked.")


def check_late():
    from beyond import LONG

    path = get(
        "fiveyr.png",
        "https://media-us.eisai.com/image/EisaiImage1_111626.png",
        "accb850963b6ab6b783afd3d0e2ed7299d82bb25554a0da81ab8f9e05447f7ef",
    )
    r, g, b = np.asarray(Image.open(path).convert("RGB")).astype(int).transpose(2, 0, 1)
    cyan = (b > 220) & (g > 145) & (g - r > 80) & (b - g > 25)
    for x, val in zip([917, 1017, 1117, 1218], LONG):
        band = cyan[212:353, x - 8 : x + 9]
        hits = np.flatnonzero(band.sum(axis=1) > 7)
        if len(hits) < 3:
            raise ValueError("Check error bars")
        center = (hits.min() + hits.max()) / 2 + 212
        np.testing.assert_allclose((center - 24.5) / (455 / 8), val, atol=0.04)
    print("CTAD 2026 Figure 1 late observations checked.")


def check_markers():
    from markers import inputs

    pdf = get(
        "pmda.pdf",
        "https://www.pmda.go.jp/files/000267068.pdf",
        "2b108f9184b122a72dea06a5eec6d2c93764f96b7c3d1ade12f4291a02c953f7",
    )
    for marker, table, months, vals in inputs():
        page = str({"52": 73, "54": 74, "55": 75, "56": 76}[table])
        txt = subprocess.check_output(
            ["pdftotext", "-layout", "-f", page, "-l", page, pdf, "-"], text=True
        ).replace("−", "-")
        for m, v in zip(months, vals):
            if f"Month {int(m)}" not in txt or f"-{v:.3f}" not in txt:
                raise ValueError(f"Check {marker} in Table {table}")
        if table == "52":
            np.testing.assert_allclose(vals, PET[2:])
    print("PMDA biomarker table values present.")


if __name__ == "__main__":
    check_table()
    check_images()

    check_late()

    check_markers()
