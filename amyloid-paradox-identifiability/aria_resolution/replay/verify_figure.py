"""[OBSERVED HUMAN TRIAL] Re-ingest the vector bars in Zimmer et al. eFigure 4."""

import csv
from pathlib import Path
from urllib.request import urlopen

import numpy as np
import pymupdf

url = "https://pmc-oa-opendata.s3.amazonaws.com/PMC11894547.1/jamaneurol-e250065-s002.pdf"
base = Path(__file__).resolve().parent


def extract(data):
    with pymupdf.open(stream=data, filetype="pdf") as doc:
        page = doc[33]
        assert "eFigure 4" in page.get_text()
        paths = page.get_drawings()
    # Vector path groups verified against drawn bar order. Single-event segments
    # are black strokes with no separate fill. Include every outline exactly once.
    assert len(paths) == 74
    axis = paths[65]["items"]
    zero = axis[1][1].y
    scale = (zero - axis[5][1].y) / 200
    stroke = axis[0][1].y - zero
    assert abs(scale - 1.925) < 0.001 and abs(stroke - 0.978) < 0.001
    out = np.zeros((19, 4), int)
    for k, (i, j) in enumerate([(44, 64), (19, 44), (2, 19), (0, 2)]):
        for path in paths[i:j]:
            if path["fill"] is not None:
                continue
            r = path["rect"]
            d = (r.x0 - 127.76) / 19.86
            count = (r.height + stroke) / scale
            assert abs(d - round(d)) < 0.035 and abs(count - round(count)) < 0.08
            assert out[round(d), k] == 0
            out[round(d), k] = round(count)
    assert list(out.sum(0)) == [86, 239, 117, 2]
    assert out[:3].sum() == 259
    return out


if __name__ == "__main__":
    with urlopen(url, timeout=60) as response:
        table = extract(response.read())
    with (base / "data/first_detection.csv").open() as f:
        rows = list(csv.reader(f))[1:]
    assert np.array_equal(table, np.array([r[1:5] for r in rows], int))
    print("[OBSERVED HUMAN TRIAL] All 76 genotype-by-infusion entries verified.")
