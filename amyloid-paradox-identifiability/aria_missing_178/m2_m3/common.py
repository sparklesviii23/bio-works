"""Evidence classes, file locations and reproducible table output."""

import csv
from pathlib import Path

ROOT = Path(__file__).resolve().parent
DATA = ROOT / "data"
OUT = ROOT / "results"
OUT.mkdir(exist_ok=True)
SIM = "[IN-SILICO SIMULATION]"
OBS = "[OBSERVED HUMAN TRIAL]"
BOUND = "[INFERRED BOUND]"
PATH = "[OBSERVED HUMAN PATHOLOGY]"


def read(name, folder=DATA):
    with (folder / (name + ".csv")).open() as f:
        return list(csv.DictReader(f))


def write(name, rows, label=SIM):
    with (OUT / (name + ".csv")).open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(dict.fromkeys(["label", *rows[0]])))
        w.writeheader()
        w.writerows({"label": label, **row} for row in rows)


def plotted(row):
    return (float(row["y_zero"]) - float(row["y_px"])) / float(row["pixels_per_unit"])
