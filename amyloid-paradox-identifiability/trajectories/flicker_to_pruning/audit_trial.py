"""Optional [OBSERVED HUMAN TRIAL] transcription checks. No file writes.

Read local documents or request public copies in memory. Uses Poppler pdftotext.
Checks printed rows, plus digitizations from manually selected bar endpoints.
"""

import argparse
import hashlib
import subprocess
from pathlib import Path
from urllib.request import urlopen

from fit import DATA, read

FILES = {
    "fda301": (
        "https://www.accessdata.fda.gov/drugsatfda_docs/nda/2024/761269Orig1s001.pdf",
        "e74fb0d9c8a01c058b03d654cd8b9d6a4f2a5d07b8e21149a6e46d5c4609b747",
    ),
    "pmda": (
        "https://www.pmda.go.jp/files/000267068.pdf",
        "2b108f9184b122a72dea06a5eec6d2c93764f96b7c3d1ade12f4291a02c953f7",
    ),
}
PIXELS = {
    "ADAS-Cog14": (
        320,
        47,
        [(268, 286), (258, 277), (187.5, 208), (156.3, 180), (130.75, 156), (42.7, 72)],
        [
            (286.2, 304.4),
            (288.65, 307.75),
            (239.7, 260.15),
            (220.1, 243.9),
            (206.7, 232.8),
            (110.2, 139.5),
        ],
    ),
    "plasma_GFAP": (
        195,
        3.35,
        [(50.5, 85), (36.5, 69.5), (48.5, 93.5)],
        [(238.5, 273), (276, 310), (331.5, 375)],
    ),
}


def check_pixels():
    for ep, (zero, scale, pairs1, pairs2) in PIXELS.items():
        rows = [r for r in DATA if r["endpoint"] == ep]
        for arm, pairs in [("placebo", pairs1), ("treated", pairs2)]:
            for r, (top, bot) in zip(rows, pairs, strict=True):
                value = (zero - (top + bot) / 2) / scale
                tolerance = 0.5 if r["method"] == "digitized" and ep == "plasma_GFAP" else 1 / scale
                assert abs(value - float(r[arm])) <= tolerance, (ep, r["month"], arm, value)
                if r["se_" + arm]:
                    assert abs((bot - top) / (2 * scale) - float(r["se_" + arm])) <= 1 / scale


def document(name, folder):
    url, digest = FILES[name]
    if folder:
        raw = (folder / (name + ".pdf")).read_bytes()
    else:
        with urlopen(url, timeout=100) as response:
            raw = response.read()
    if hashlib.sha256(raw).hexdigest() != digest:
        raise ValueError(f"Source version changed for {name}")
    args = ["pdftotext", "-layout", "-", "-"]
    parts = subprocess.check_output(args, input=raw).decode().replace("−", "-").split("\f")
    return [" ".join(p.split()) for p in parts]


def audit(folder):
    fda = document("fda301", folder)
    pmda = document("pmda", folder)
    check_pixels()
    for r in DATA:
        if r["method"] != "table":
            continue
        ep = r["endpoint"]
        p, t, g = r["placebo"], r["treated"], r["gap"]
        sp, st = r["se_placebo"], r["se_treated"]
        np, nt = r["n_placebo"], r["n_treated"]
        left, right = [f"{-float(r[k]):.3f}" for k in ("hi", "lo")]
        if ep in ("CDR-SB", "ADAS-Cog14"):
            src = " ".join(fda[143:145]) if ep == "CDR-SB" else fda[148]
            bits = [
                f"Week {r['week']} n {np} {nt}",
                f"Adjusted mean {p} {t}",
                f"Standard error {sp} {st}",
                f"Difference from placebo -{g}",
                f"({left}, {right})",
            ]
        elif ep == "plasma_GFAP":
            src = fda[157]
            bits = [f"n={nt} n={np} -{g}", f"{t} {p} (-{r['hi']}, -{r['lo']})"]
        else:
            src = pmda[75 if ep.startswith("plasma") else 74]
            bits = [
                f"Month {r['month']} N = {np} N = {nt}",
                f"{p} ± {sp} {t} ± {st}",
                f"-{g} [{left}, {right}]",
            ]
        for token in bits:
            _, found, src = src.partition(token)
            if not found:
                raise ValueError(f"Check {ep}, {r['source']}, {token}")
    for r in read("stage_trial"):
        for token in [
            f"N = {r['n_placebo']} N = {r['n_treated']}",
            "-" + r["gap"],
            f"{r['placebo']} ± {r['se_placebo']} {r['treated']} ± {r['se_treated']}",
        ]:
            assert token in pmda[70], token
    print(
        "[OBSERVED HUMAN TRIAL] Verified printed contrasts on pinned PDF pages and figure arithmetic."
    )


if __name__ == "__main__":
    args = argparse.ArgumentParser(description=__doc__)
    args.add_argument("--folder", type=Path, help="directory containing fda301.pdf and pmda.pdf")
    audit(args.parse_args().folder)
