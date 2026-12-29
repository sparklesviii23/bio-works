"""Rebuild a self-contained offline viewer from saved simulation results."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent


def build():
    theme = (
        (ROOT.parent / "template.html")
        .read_text()
        .split("<style>")[1]
        .split("</style>")[0]
    )
    data = json.loads((ROOT / "results/experiment.json").read_text())
    data["local"] = json.loads((ROOT / "results/local.json").read_text())
    data["items"] = json.loads((ROOT / "results/items.json").read_text())
    for panel in data["core"].values():
        panel["contrasts"] = {
            k: v["accuracy"]["mc95"]
            for k, v in panel["contrasts"].items()
            if k.endswith("-damage")
        }
    html = (
        (ROOT / "template.html")
        .read_text()
        .replace("/*THEME*/", theme)
        .replace(
            "/*DATA*/null", json.dumps(data, allow_nan=False, separators=(",", ":"))
        )
    )
    (ROOT / "lab.html").write_text(html)


if __name__ == "__main__":
    build()
