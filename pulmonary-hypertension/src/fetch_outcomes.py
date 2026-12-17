"""Public registry extracts with checksums supplied by data repositories. No person-level output."""

from geo import grab
from pathlib import Path
import hashlib

FILES = {
    "cmr.xlsx": (
        "https://data.mendeley.com/public-files/datasets/863psf5dcx/files/6d2c47fa-e688-4d40-8efb-f45b2ca47af0/file_downloaded",
        "944895051d2e8932a0e11ba7b4050c1e8e2ea6b5bba561d53ab13399423da40a",
    ),
    "pah.xlsx": (
        "https://zenodo.org/api/records/5574447/files/Database_repository.xlsx/content",
        "8bb1594cf6a35910723e25f8cc1052fa",
    ),
    "aspire_train.csv": (
        "https://ndownloader.figshare.com/files/43164187",
        "d1052e232eb4ec063e04e0af347b96ab",
    ),
    "aspire_test.csv": (
        "https://ndownloader.figshare.com/files/43164184",
        "8ddea096724c808f4d8541c40e86282b",
    ),
    "hivph.xlsx": (
        "https://datadryad.org/api/v2/files/496037/download",
        "449cba09c460f7caba6a0c94ee50c5d45d4dc5c696c710e8a25ba73cfeb0a6cd",
    ),
}


def file(name):
    url, h = FILES[name]
    dest = grab(url, "public_" + name)
    assert (
        hashlib.file_digest(
            dest.open("rb"), "sha256" if len(h) == 64 else "md5"
        ).hexdigest()
        == h
    ), name
    return dest


if __name__ == "__main__":
    for name in [f for f in FILES if f != "hivph.xlsx"]:
        try:
            print(file(name), flush=True)
        except Exception as e:
            print(name, type(e).__name__, e, flush=True)
