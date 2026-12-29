"""Bundle all explorer data into one local file."""

import json

from common import OUT, ROOT, read
from dynamics import u


def build():
    source = (ROOT / "lab.template.html").read_text()
    d = dict(
        arms=u.tolist(),
        transient=read("transient", OUT),
        k=float(read("selected", OUT)[0]["release"]),
        scores=[r for r in read("scores", OUT) if r["test"] == "heldout"],
        trial=[
            {k: v for k, v in r.items() if k in ["n", "antibody", "events", "window"]}
            for r in read("trials")
        ],
        fits=[
            r
            for r in read("cross_scores", OUT)
            if r["source"] == "mixed" and r["order"] != "linear"
        ],
        cells=[
            r for r in read("expression", ROOT / "atlas" / "results") if r["rule"] == "reference"
        ],
        first=read("first_detection", ROOT / "replay" / "data"),
        limits=read("frontier", ROOT / "replay" / "results"),
        contrast=read("timing_test", ROOT / "replay" / "results")[0],
    )
    payload = json.dumps(d, separators=(",", ":"), allow_nan=False).replace("</", "<\\/")
    (ROOT / "lab.html").write_text(source.replace("/*DATA*/", payload))


if __name__ == "__main__":
    build()
