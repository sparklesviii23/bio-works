"""Generate one self-contained laboratory. No remote assets."""

import json
from dataclasses import asdict
import pandas as pd
from common import ROOT, data, OUT
from mechanism import Case, ENV, SCALE, recover


def build():
    scenes = {}
    for folder in ("channel", "interfaces"):
        scenes.update(json.loads((ROOT / folder / "results/scenes.json").read_text()))
    tau = pd.read_csv(ROOT / "channel/results/tau_summary.csv")
    charges = pd.read_csv(ROOT / "channel/results/tau_charges.csv")
    for i, r in tau.iterrows():
        tau.at[i, "n"] = int(r.n)
    tab = tau.to_dict("records")
    for r in tab:
        r["q"] = (
            charges[(charges.species == r["species"]) & (charges.form == r["form"])]
            .charge11.round(3)
            .tolist()
        )
    roc = pd.read_csv(OUT / "roc.csv")
    short = roc[roc["size"] <= 4][["task", "scenario", "panel", "auc", "tpr", "fpr"]]
    payload = dict(
        **ENV,
        scenes=scenes,
        tau=tab,
        default=asdict(Case()),
        scale=SCALE,
        base=recover(Case()),
        roc=short.round(5).to_dict("records"),
        observed=data("clarity").treated.to_list(),
    )
    content = (
        (ROOT / "lab.template")
        .read_text()
        .replace("___DATA___", json.dumps(payload, separators=(",", ":"), allow_nan=False))
    )
    content = content.replace("___SOLVER___", (ROOT / "solver.js").read_text())
    (ROOT / "lab.html").write_text(content)


if __name__ == "__main__":
    build()
