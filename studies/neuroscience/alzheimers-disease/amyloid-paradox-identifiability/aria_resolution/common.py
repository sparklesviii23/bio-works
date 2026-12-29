"""Common evidence classes and CSV readers."""

import csv
from pathlib import Path

ROOT = Path(__file__).resolve().parent
DATA = ROOT / "data"
OUT = ROOT / "results"
FIG = ROOT / "figures"
for d in (DATA, OUT, FIG):
    d.mkdir(exist_ok=True)
OBS = "[OBSERVED HUMAN TRIAL]"
CELL = "[OBSERVED HUMAN SINGLE-CELL/PATHOLOGY]"
BIO = "[OBSERVED BIOCHEMISTRY]"
BOUND = "[INFERRED PHYSICAL BOUND]"
SIM = "[IN-SILICO SIMULATION]"


def read(stem, folder=DATA):
    with (folder / f"{stem}.csv").open() as f:
        return list(csv.DictReader(f))


def save(stem, rows, label=SIM, folder=OUT):
    rows = list(rows)
    with (folder / f"{stem}.csv").open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(dict.fromkeys(["label", *rows[0]])))
        w.writeheader()
        for row in rows:
            w.writerow(dict({"label": label}, **row))
