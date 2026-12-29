"""Build the interactive results offline."""

import json

from recovery_paths import ROOT, load


def build():
    theme = (
        (ROOT.parent / "template.html")
        .read_text()
        .split("<style>")[1]
        .split("</style>")[0]
    )
    z = load("paths")["scenarios"]
    for case in z.values():
        case.pop("tau_by_draw")
    data = {
        "time": z,
        "recall": load("memory"),
        "blind": load("discrimination"),
        "clinical": load("observed"),
    }
    page = (
        (ROOT / "template.html")
        .read_text()
        .replace("/*THEME*/", theme)
        .replace("/*DATA*/null", json.dumps(data, allow_nan=False))
    )
    (ROOT / "lab.html").write_text(page)


if __name__ == "__main__":
    build()
