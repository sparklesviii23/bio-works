"""Bundle numerical summaries and presentation in a single offline document."""

import json

from common_study import ROOT, load


def build():
    theme = (
        (ROOT.parent / "template.html")
        .read_text()
        .split("<style>")[1]
        .split("</style>")[0]
    )
    v = load("contrast")
    # Keep one example history for each shared parameter setting, in draw order.
    snap = v["snapshots"]["36"]["all"]
    data = {
        "h": load("human"),
        "decay": load("persistence")["results"],
        "f": load("forecast"),
        "s": {k: snap[k] for k in ["L", "D", "A", "B"]},
        "cases": v["cases"],
        "ids": v["ids"],
    }
    out = (
        (ROOT / "template.html")
        .read_text()
        .replace("/*THEME*/", theme)
        .replace("/*DATA*/null", json.dumps(data, allow_nan=False))
    )
    (ROOT / "lab.html").write_text(out)


if __name__ == "__main__":
    build()
