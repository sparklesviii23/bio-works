"""Generate one self-contained notebook with embedded computed summaries."""

import json

import numpy as np

from bridge import HERE, KEYS, OUT


def load(stem):
    return json.loads((OUT / (stem + ".json")).read_text())


def build():
    tm = load("timing")
    data = {
        "coupling": load("coupling"),
        "timing": tm["summaries"],
        "screen": load("screen")["sweep"],
        "assays": load("assays")["assays"],
        "constant": load("challenges")["constant_rmse"],
    }
    for mode in ("sustained_fraction", "pulse_fraction"):
        data[mode] = {
            k: np.median(r[mode], axis=0).round(6).tolist()
            for k, r in tm["times"].items()
        }
    v = load("phase2")
    data.update(obs=v["observed"], se=v["se"], cases={})
    for c in v["cases"].values():
        if c["gap"] != 24:
            continue
        row = {"retained": c["plaque_retained"]}
        for mode, metric in [("anchored", "anchor_error"), ("raw", "raw_error")]:
            row[mode] = {k: np.median(c[k][mode], axis=0).tolist() for k in KEYS}
            row[mode]["scores"] = c["scores"][metric]
        data["cases"][str(c["wash"])] = row
    theme = (
        (HERE.parent / "template.html")
        .read_text()
        .split("<style>")[1]
        .split("</style>")[0]
    )
    target = (
        (HERE / "template.html")
        .read_text()
        .replace("/*THEME*/", theme)
        .replace("/*DATA*/null", json.dumps(data, allow_nan=False))
    )
    (HERE / "lab.html").write_text(target)


if __name__ == "__main__":
    build()
