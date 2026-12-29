"""Small shared utilities for the synaptic study."""

import json
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "results"
OUT.mkdir(exist_ok=True)
CACHE = ROOT.parent / "private"


def save(stem, obj):
    def as_number(z):
        if isinstance(z, np.ndarray):
            return z.tolist()
        return z.item()

    (OUT / (stem + ".json")).write_text(
        json.dumps(obj, default=as_number, allow_nan=False, indent=2) + "\n"
    )


def load(stem):
    return json.loads((OUT / (stem + ".json")).read_text())


def spread(z):
    return np.percentile(z, [0, 50, 100], axis=0)
