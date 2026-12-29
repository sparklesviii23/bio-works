"""Optional audit against the archived presentations, regulatory review and patent."""

import argparse
import hashlib
import re
import subprocess
from html import unescape

from model import HERE, PET_CL, PET_TIME, PF, read_rows

CACHE = HERE.parent / "private"
CTAD = (
    "https://www.eisaimedicalinformation.com/-/media/Files/EisaiMedicalInformation/"
    "Neurology/Congress-Materials/CTAD-2025/Horie-et-al_Effects-of-LEC-on-PF_CTAD25-final.pdf"
    "?hash=304348d8-7554-4f86-97fb-c184adfe48ae"
)
PMDA = "https://www.pmda.go.jp/files/000267068.pdf"
PATENT = "https://patents.google.com/patent/WO2025260029A1/en"


def check(path, url, fetch, digest=None):
    f = CACHE / path
    if not f.exists() and not fetch:
        raise FileNotFoundError(
            f"Missing {path}. Run with --fetch to cache public sources."
        )
    data = (
        f.read_bytes()
        if f.exists()
        else subprocess.check_output(
            ["curl", "-fsSL", "--retry", "2", "--max-time", "90", url]
        )
    )
    if digest and hashlib.sha256(data).hexdigest() != digest:
        raise ValueError(f"{path} changed. Check the source before reusing data.")
    if not f.exists():
        CACHE.mkdir(mode=0o700, exist_ok=True)
        f.write_bytes(data)
    return f


def page(f, n):
    s = subprocess.check_output(
        ["pdftotext", "-f", str(n), "-l", str(n), str(f), "-"], text=True
    )
    return " ".join(s.replace("−", "-").split())


def require(s, fields):
    for field in fields:
        if field not in s:
            raise ValueError(f"Source mismatch for {field}")


def verify(fetch=False):
    pf = check(
        "horie25.pdf",
        CTAD,
        fetch,
        "7739fec272516d4ef932de715d71cb7f1117e0fd028b799abdee5234253cce7b",
    )
    pet = check(
        "pmda.pdf",
        PMDA,
        fetch,
        "2b108f9184b122a72dea06a5eec6d2c93764f96b7c3d1ade12f4291a02c953f7",
    )
    patent = check("washout-patent.html", PATENT, fetch)
    require(page(pf, 5), ["Total (lecanemab-bound and unbound) PF assay"])
    for row in PF:
        require(
            page(pf, 8),
            [
                row["treated_percent"] + "%, placebo: " + row["placebo_percent"] + "%",
                "p=" + row["p_value"],
                "at " + row["month"] + " month",
            ],
        )
    for t, cl in zip(PET_TIME, PET_CL):
        require(page(pet, 73), ["Table 52.", f"Month {t:.0f}", f"-{cl:.3f} ["])
    text = " ".join(unescape(re.sub("<[^>]+>", " ", patent.read_text())).split())
    for r in read_rows("supplementary.csv"):
        require(
            text,
            [
                "Placebo " + r["month"] + " " + r["placebo_percent"],
                "bi-weekly " + r["month"] + " " + r["treated_percent"],
            ],
        )
    for r in read_rows("correlations.csv"):
        row = re.search(
            "CSF " + re.escape(r["marker"]) + r" [-\d.]+ ([-\d.]+)\* [-\d.]+ ([-\d.]+)",
            text,
        )
        if not row or row.groups() != (r["placebo_r"], r["treated_r"]):
            raise ValueError(f"Check Table 18, {r['marker']}")
    print(
        "CTAD assay, percent changes and p values, PMDA PET contrasts and sponsor "
        "Tables 18–19 match. Figure participant counts checked visually."
    )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--fetch", action="store_true", help="Cache missing public sources"
    )
    verify(parser.parse_args().fetch)
