"""[OBSERVED HUMAN TRIAL] Verify evidence transcriptions against public source files."""

import argparse
import hashlib
from io import BytesIO
from urllib.request import urlopen

import numpy as np
import pymupdf
from openpyxl import load_workbook
from PIL import Image

from common import OBS, PATH, ROOT, read, write

BASE = "https://pmc-oa-opendata.s3.amazonaws.com/"
FILES = {
    "alz4.pdf": "PMC12089073.1/PMC12089073.1.pdf",
    "alz6-s002.pdf": "PMC11963282.1/ALZ-21-e70062-s002.pdf",
    "cd4_ESM.xlsx": "PMC12960807.1/41467_2026_68921_MOESM4_ESM.xlsx",
}


def confirm_excel(data):
    tab = load_workbook(BytesIO(data), data_only=True, read_only=True)["Fig1 i j"]
    donors = {}
    for patient, status, subset, count in tab.iter_rows(
        min_row=2, min_col=7, max_col=10, values_only=True
    ):
        if not patient:
            continue
        donors.setdefault((patient, status), {})[subset] = int(count)
    assert len(donors) == 6
    for (_, status), cells in donors.items():
        assert status in ("ARIA+", "ARIA-")
    for ((_, status), cells), r in zip(donors.items(), read("cd8"), strict=True):
        assert (status == "ARIA+") == bool(int(r["aria"]))
        assert int(r["all_t"]) == sum(cells.values())
        assert int(r["cd8_subsets"]) == sum(v for k, v in cells.items() if k.endswith(" CD8"))
        assert int(r["tem"]) == cells["TEM CD8"]
        assert int(r["temra"]) == cells["TEMRA CD8"]
    return "6 donor rows and 4 count columns verified"


def confirm_pdf(data, study):
    page = 9 if study == "ALZ4" else 18
    colors = dict(
        Standard=[15, 58, 133], Modified=[225, 37, 27], Skipping=[20, 75, 45], Cmax=[82, 18, 7]
    )
    with pymupdf.open(stream=data, filetype="pdf") as doc:
        raw = doc.extract_image(doc[page].get_images()[0][0])["image"]
        pix = np.asarray(Image.open(BytesIO(raw)).convert("RGB")).astype(int)
        assert pix.shape[:2] == ((1051, 2100) if study == "ALZ4" else (962, 1739))
    n = 0
    for item in read("curve_readings"):
        if item["study"] != study:
            continue
        n += 1
        day = int(item["day"])
        x = int(item["x_px"])
        target = 208.5 + 3.161 * day if study == "ALZ4" else 271 + 2.715 * day
        assert abs(target - x) < 1
        red, green, blue = pix[round(float(item["y_px"])), x]
        if study == "ALZ6":
            assert np.max(abs(np.array(colors[item["arm"]]) - [red, green, blue])) < 6
        elif item["arm"] == "Donanemab":
            assert red > 180 and green < 100 and blue < 100
        else:
            assert 95 < red < 180 and red <= green <= blue + 5 and blue - red < 40
    return f"{n} coordinate and line colors verified"


def run(download):
    hashes = []
    for f, source in FILES.items():
        if download:
            with urlopen(BASE + source, timeout=60) as response:
                data = response.read()
        else:
            data = (ROOT / "tmp" / f).read_bytes()
        excel = f.endswith("xlsx")
        checked = (
            confirm_excel(data)
            if excel
            else confirm_pdf(data, "ALZ4" if f == "alz4.pdf" else "ALZ6")
        )
        hashes.append(
            dict(
                label=PATH if excel else OBS,
                url=BASE + source,
                sha256=hashlib.sha256(data).hexdigest(),
                checks=checked,
            )
        )
        print(hashes[-1]["label"], checked)
    write("sources_checked", hashes, OBS)


if __name__ == "__main__":
    cli = argparse.ArgumentParser()
    cli.add_argument(
        "--download", action="store_true", help="Use public PMC files directly in memory"
    )
    run(cli.parse_args().download)
