"""Load the previous dual-pathway experiment without changing its code or fitting data."""

import csv
import json
import sys
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
OLD = HERE.parent / "dual"
OUT = HERE / "results"
OUT.mkdir(exist_ok=True)
sys.path.insert(0, str(OLD))
import model as ode
import screen as search


def read(name):
    with (HERE / name).open(encoding="utf-8", newline="") as stream:
        return list(csv.DictReader(stream))


def encode(x):
    return x.tolist() if isinstance(x, np.ndarray) else x.item()


def save(name, v):
    (OUT / name).write_text(
        json.dumps(v, default=encode, indent=2, allow_nan=False) + "\n"
    )


EX = json.loads((OLD / "results/examples.json").read_text())
IDS = np.array(EX["shared_indices"])
KEYS = {"A": ("S", "IS", "IT"), "B": ("S", "R", "IT")}
ASSAYS = read("assays.csv")
GAP = read("phase2.csv")
OBS = np.array([float(r["placebo"]) - float(r["treated"]) for r in GAP])
SE = np.array([np.hypot(float(r["se_p"]), float(r["se_t"])) for r in GAP])


def original(selection=IDS):
    p = search.parameters()
    p = {k: a[selection] if isinstance(a, np.ndarray) else a for k, a in p.items()}
    return ode.calibrate(p)


def matrix(z, t, model):
    return np.stack([z[k][t].T for k in KEYS[model]], axis=-1)


def weights(p):
    z = ode.run(p, end=18)
    return {k: search.solve(matrix(z, ode.CORE, k), ode.V["gap"]) for k in KEYS}
