from pathlib import Path
import pandas as pd

ROOT = Path(__file__).resolve().parent
DATA, OUT = ROOT / "data", ROOT / "results"
SIM = "[IN-SILICO SIMULATION]"
BOUND = "[INFERRED PHYSICAL BOUND]"


def data(name):
    return pd.read_csv(DATA / (name + ".csv"))


anchors = data("anchors").set_index("id")
V = anchors.value.to_dict()
V["control"] = (V["ctl1"] + V["ctl2"]) / 2


def write(name, rows, tag=SIM):
    out = pd.DataFrame(rows)
    out["evidence"] = tag
    out.to_csv(OUT / (name + ".csv"), index=False, float_format="%.10g")
    return out
