"""Pack the offline lab from study results and reference C-alpha scenes."""

import json
import numpy as np
import pandas as pd
from physiology import ROOT, OUT


def records(name, cols=None):
    v = pd.read_csv(ROOT / (name + ".csv"))
    return json.loads(
        (v if cols is None else v[cols.split()]).to_json(orient="records", double_precision=10)
    )


def build():
    d = dict(
        rows=records("results/factorial"),
        scenes=json.loads((ROOT / "structure/results/scenes.json").read_text()),
        variants=records(
            "structure/results/variants", "key position region plddt gate_A acid_A groove_A motif_A"
        ),
        primary=records("atlas/results/primary"),
        pooled=records("atlas/results/pooled"),
        nuclei=records("atlas/results/codetection"),
        prep=records("results/synapse"),
    )
    z = np.load(OUT / "traces.npz")["state"].astype(float)
    for i, r in enumerate(d["rows"]):
        r["trace"] = np.round(z[::2, i][:, [0, 1, 2, 4, 5]].T, 3).tolist()
    page = (
        (ROOT / "lab.template")
        .read_text()
        .replace(
            "___DATA___",
            json.dumps(d, separators=(",", ":"), allow_nan=False).replace("</", "<\\/"),
        )
    )
    (ROOT / "lab.html").write_text(page)


if __name__ == "__main__":
    build()
