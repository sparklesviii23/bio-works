"""Generate one offline HTML file. Only de-identified public figure points are embedded."""

import csv
import json

from evidence import HERE, RESULTS, load


def build():
    profiles = {
        key: json.loads((RESULTS / f"{key}.json").read_text())
        for key in ["timing", "observed", "simulated", "case_check"]
    }
    with open(HERE / "cases.csv", newline="") as stream:
        profiles["cases"] = list(csv.DictReader(stream))
    a, g, y = load()
    profiles["points"] = [
        [round(x, 3), int(b), *row.round(7).tolist()] for x, b, row in zip(a, g, y)
    ]
    src = (HERE / "template.html").read_text()
    out = src.replace(
        "/*DATA*/null", json.dumps(profiles, separators=(",", ":"), allow_nan=False)
    )
    (HERE / "lab.html").write_text(out)


if __name__ == "__main__":
    build()
