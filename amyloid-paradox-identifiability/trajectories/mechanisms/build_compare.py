"""Bundle the experiment, including the parent study's typography, into an offline page."""

import json

from beyond import LONG
from extended import DELAYED, EARLY
from models import DELAY, HERE, V


def build():
    def read(name):
        return json.loads((HERE / "results" / f"{name}.json").read_text())

    data = {name: read(name) for name in ("fits", "long", "half_time", "markers")}
    data["visits"] = {name: V[name].tolist() for name in V.dtype.names}
    data.update(
        gaps=DELAY.tolist(), early=EARLY.tolist() + LONG.tolist(), late=DELAYED.tolist()
    )
    data["uncertainty"] = {
        key: [row["FAS_plus"][str(k)]["one_sided_max_tail"] for k in (2, 1)]
        for key, row in read("uncertainty").items()
    }
    css = (
        (HERE.parent / "template.html")
        .read_text()
        .split("<style>")[1]
        .split("</style>")[0]
    )
    html = (HERE / "compare.template.html").read_text()
    text = html.replace("/*THEME*/", css).replace(
        "/*DATA*/null", json.dumps(data, allow_nan=False, separators=(",", ":"))
    )
    (HERE / "compare.html").write_text(text)


if __name__ == "__main__":
    build()
