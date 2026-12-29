"""[INFERRED PHYSICAL BOUND] Fixed gene list and entry points."""

from pathlib import Path

ROOT = Path(__file__).resolve().parent
DATA = ROOT / "data"
OUT = ROOT / "results"
GENES = "ANO3 KCNT1 KCNT2 ATP11A ATP11C SV2A SCN1A SCN2A SCN8A KCNQ2 KCNQ3 KCNB1 KCNA1 KCNC1 KCNMA1 ITPR1 ANO6 SLC17A7 GAD1 PVALB SST ACTB GAPDH".split()
KEY = ["donor", "region", "method"]
OBS = "[OBSERVED HUMAN SINGLE-CELL/TISSUE]"
BOUND = "[INFERRED PHYSICAL BOUND]"
