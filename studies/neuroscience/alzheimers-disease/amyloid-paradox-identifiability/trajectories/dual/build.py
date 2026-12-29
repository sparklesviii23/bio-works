"""Bundle the live simulation and its public calibration targets for offline use."""

import json

from analysis_dual import OUT, plain
from model import ALL, CAP, FU, HERE, OBS, SLOPE, SOL, V


def build():
    examples = json.loads((OUT / "examples.json").read_text())
    for name in ("matched", "reference"):
        examples[name].pop("paths")
    data = {
        "examples": examples,
        "cap": CAP,
        "slope": SLOPE,
        "t": ALL,
        "gaps": V["gap"],
        "lo": V["low"],
        "hi": V["high"],
        "early": list(V["t"]) + list(FU["early"]),
        "delayed": list(V["p"]) + list(FU["delayed"][:3]),
        "extension": OBS,
        "untreated": 1 + SOL["placebo_percent"] / 100,
        "total": 1 + SOL["treated_percent"] / 100,
    }
    theme = (
        (HERE.parent / "template.html")
        .read_text()
        .split("<style>")[1]
        .split("</style>")[0]
    )
    html = (HERE / "template.html").read_text().replace("/*THEME*/", theme)
    (HERE / "lab.html").write_text(
        html.replace(
            "/*DATA*/null",
            json.dumps(data, default=plain, allow_nan=False, separators=(",", ":")),
        )
    )


if __name__ == "__main__":
    build()
