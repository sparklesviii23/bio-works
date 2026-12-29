"""Optional reproducibility audit. Read the original vector graphics, not OCR.
No new web requests unless --fetch is specified.
"""

import argparse
import csv
import hashlib
import subprocess
from pathlib import Path

import numpy as np
import pymupdf

HERE = Path(__file__).resolve().parent
CACHE = HERE.parent / "private"
ROOT = "https://pmc-oa-opendata.s3.amazonaws.com/"
SOURCES = {
    "12089071": (
        "PMC12089071.1/PMC12089071.1.pdf",
        "8e8c38357680b530593898565be000092a8366d4d510246f724f6aff60da6500",
    ),
    "11408257": (
        "PMC11408257.1/PMC11408257.1.pdf",
        "28680c3ddaa919849ef09f5b15c16d59cc61aa0a3ea9ba792cc64cbda52cd1c3",
    ),
    "PMC11408257": (
        "PMC11408257.1/41380_2024_2463_MOESM1_ESM.pdf",
        "b51e175abad007c54310e1c95e36879c7c86f0f8a57ee69212086286a00f84f4",
    ),
    "13720864": (
        "PMC13720864.1/PMC13720864.1.pdf",
        "234888056bfb8a946c00849e4447ec1ac3503fbd056e1b62b45cdbcc162839e1",
    ),
    "lec": (
        "https://www.eisaimedicalinformation.com/-/media/Files/EisaiMedicalInformation/Neurology/Congress-Materials/ADPD-2024/Charil_ADPD2024_Presentation---3Mar2024_-final-secured.pdf?hash=f292ee1e-e4df-4038-94f4-8a0792453f0f",
        "127d5c6e64832dd31a3fb468756eaa68e0380e4de34e6fe347d2211a8b98a289",
    ),
}


def obtain(fetch):
    CACHE.mkdir(exist_ok=True)
    for name, (url, digest) in SOURCES.items():
        path = CACHE / f"hf_{name}.pdf"
        if fetch and not path.exists():
            subprocess.run(
                [
                    "curl",
                    "-fsSL",
                    url if url.startswith("https") else ROOT + url,
                    "-o",
                    str(path),
                ],
                check=True,
            )
        if hashlib.sha256(path.read_bytes()).hexdigest() != digest:
            raise ValueError(f"source version changed: {name}")


def source(name):
    return pymupdf.open(CACHE / f"hf_{name}.pdf")


def extract():
    rows = []

    def panel(study, figure, page, zero, top, units):
        nonlocal r, z, scale
        with source(study) as f:
            r = [g["rect"] for g in f[page - 1].get_drawings()]
        z = r[zero].y0
        scale = units / (z - r[top].y0)
        return figure

    def cell(figure, measure, state, setting, indices, point=False, fixed=False):
        if fixed:
            mean, se = 1.0, "0.0"
        else:
            rects = [r[i] for i in indices]
            upper = min(v.y0 for v in rects)
            lower = max(v.y1 for v in rects)
            mean = (z - (upper + lower) / 2) * scale
            se = "" if point else f"{(lower - upper) / 2 * scale:.6f}"
        rows.append(
            {
                "figure": figure,
                "measure": measure,
                "state": state,
                "condition": setting,
                "mean": f"{mean:.6f}",
                "sem": se,
                "paths": " ".join(map(str, indices)),
            }
        )

    r = []
    z = 0
    scale = 0
    # Buchholz Fig 4E. Each SEM stroke or pair of half strokes is centered on the mean.
    f = panel("12089071", "B4E", 15, 128, 123, 100)
    for state, indices in [("WT", [(164,), (156, 157)]), ("KO", [(149,), (138,)])]:
        for condition, sel in zip(("control", "amyloid"), indices, strict=True):
            cell(f, "active_pct", state, condition, sel)
    # Verify the graphic against the 16 separate symbols. Do not assign arbitrary pairs.
    symbols = []
    for row, idx in zip(
        rows,
        [
            [160, 161, 162, 163],
            [152, 153, 154, 155],
            [141, 143, 145, 147],
            [130, 132, 134, 136],
        ],
        strict=True,
    ):
        a = np.array([(z - (r[i].y0 + r[i].y1) / 2) * scale for i in idx])
        for val, path in zip(a, idx, strict=True):
            symbols.append(
                {
                    "state": row["state"],
                    "condition": row["condition"],
                    "path": str(path),
                    "active_pct": f"{val:.6f}",
                }
            )
        np.testing.assert_allclose(
            [a.mean(), a.std(ddof=1) / 2],
            [float(row["mean"]), float(row["sem"])],
            atol=0.06,
        )
    states = ["WT", "KO_GFP", "2N4R", "1N4R", "0N4R", "2N3R", "1N3R", "0N3R"]
    for condition, zero, top, idx in [
        (
            "control",
            202,
            197,
            [
                (261,),
                (254,),
                (247,),
                (238, 239),
                (230, 231),
                (222, 223),
                (215,),
                (208,),
            ],
        ),
        (
            "amyloid",
            314,
            309,
            [(372,), (361,), (354,), (347,), (340,), (333,), (326,), (320,)],
        ),
    ]:
        f = panel("12089071", "B5BC", 17, zero, top, 100)
        for state, sel in zip(states, idx, strict=True):
            cell(f, "active_pct", state, condition, sel)
    # Ng S7C and S7D. Genotype-specific normalized controls in D are exactly 1 by construction.
    for group, states, lo, hi, base, ctl, a in [
        ("exon1", ["WT", "Het", "KO1", "KO2"], 295, 298, 190, 311, 331),
        ("exon4", ["WT", "Het", "KO"], 390, 393, 245, 403, 415),
    ]:
        f = panel("PMC11408257", "N7C", 18, lo, hi, 1.5)
        for j, state in enumerate(states):
            cell(f, group, state, "depleted", (ctl + j,))
            cell(f, group, state, "whole", (a + j,))
        f = panel(
            "PMC11408257",
            "N7D",
            18,
            177 if group == "exon1" else 235,
            176 if group == "exon1" else 234,
            1.5,
        )
        for j, state in enumerate(states):
            cell(f, group, state, "control", (), fixed=True)
            cell(f, group, state, "amyloid", (base + j,))
    # Ng Figure 3B day 5 symbol centers. Some error bars are hidden. Retain as descriptive.
    for metric, zero, top, span, offset, idx in [
        ("firing", 49406, 49410, 4, 0, [49469, 49455, 49438, 49427]),
        ("burst", 49488, 49491, 15, 0, [49537, 49529, 49512, 49504]),
        ("amplitude", 49556, 49561, 0.5, 0.8, [49632, 49615, 49601, 49584]),
        ("synchrony", 49651, 49656, 5, 0, [49722, 49708, 49700, 49683]),
    ]:
        if metric == "firing":
            f = panel("11408257", "N3B", 7, zero, top, span)
        z = r[zero].y0 + offset * (r[zero].y0 - r[top].y0) / span
        scale = span / (r[zero].y0 - r[top].y0)
        for state, condition, i in zip(
            ["WT", "WT", "KO", "KO"], ["depleted", "whole"] * 2, idx, strict=True
        ):
            cell(f, metric, state, condition, (i,), point=True)
    # Ng Figure 5B. Each genotype has a separate normalized control. Both groups
    # show scatter, so keep the plotted SEM in each half of this comparison.
    for group, states, lo, hi, ctl, ab in [
        ("exon1", ["WT", "Het", "KO1", "KO2"], 171, 170, 177, 205),
        ("exon4", ["WT", "Het", "KO"], 283, 282, 289, 313),
    ]:
        f = panel("11408257", "N5B", 9, lo, hi, 8)
        for j, state in enumerate(states):
            cell(f, group, state, "control", (ctl + 4 * j, ctl + 4 * j + 2))
            cell(f, group, state, "amyloid", (ab + 4 * j, ab + 4 * j + 2))
    return rows, symbols


def audit_patient():
    with source("lec") as doc:
        page = doc[14]
        pix = pymupdf.Pixmap(doc, next(m[0] for m in page.get_images() if m[2] == 1924))
        ink = (
            np.frombuffer(pix.samples, dtype=np.uint8)
            .reshape((903, 1924, 3))
            .max(axis=2)
            < 60
        )
        # Chart baseline pixel spacing across -1.2 and zero, from tick centers.
        xs = np.where(ink[735])[0]
        ticks = [
            a.mean()
            for a in np.split(xs, np.where(np.diff(xs) > 1)[0] + 1)
            if len(a) > 1
        ]
        rate = (ticks[3] - ticks[0]) / 1.2
        with (HERE / "trials.csv").open() as stream:
            rows = {
                r["baseline_tau"]: r
                for r in csv.DictReader(stream)
                if r["drug"] == "lecanemab"
            }
        for label, y, left, right in [
            ("lower", 565, 888, 1238),
            ("higher", 666, 849, 1345),
        ]:
            x = np.where(ink[y, 820:1390])[0] + 820
            segment = max(np.split(x, np.where(np.diff(x) > 1)[0] + 1), key=len)
            assert abs(segment[0] - left) <= 1 and abs(segment[-1] - right) <= 1
            half = round((right - left) / (2 * rate), 3)
            row = rows[label]
            np.testing.assert_allclose(
                [float(row["ci_low"]), float(row["ci_high"])],
                float(row["benefit"]) + np.array([-half, half]),
            )
            print("Lecanemab 95% half width", half)
    with source("13720864") as f:
        text = " ".join(" ".join(page.get_text() for page in f).split())
        with (HERE / "patients.csv").open() as stream:
            for row in csv.DictReader(stream):
                pair = f"{row['mean']} ± {row['sd']}"
                assert pair in text, pair
                assert f"n = {row['n']}" in text, row
        print("All 13 patient means, SDs and group sizes found in the paper.")


if __name__ == "__main__":
    cmd = argparse.ArgumentParser(description=__doc__)
    cmd.add_argument("--fetch", action="store_true")
    cmd.add_argument("--write", action="store_true")
    args = cmd.parse_args()
    obtain(args.fetch)
    rows, symbols = extract()
    audit_patient()
    for name, records in [("neurons.csv", rows), ("symbols.csv", symbols)]:
        if args.write:
            with (HERE / name).open("w") as out:
                w = csv.DictWriter(
                    out, fieldnames=list(records[0]), lineterminator="\n"
                )
                w.writeheader()
                w.writerows(records)
        else:
            with (HERE / name).open() as stream:
                assert list(csv.DictReader(stream)) == records
    print(len(rows), "published neuron means checked.")
