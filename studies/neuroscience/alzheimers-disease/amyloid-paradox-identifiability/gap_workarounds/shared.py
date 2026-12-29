from pathlib import Path
import pandas as pd

ROOT = Path(__file__).resolve().parent
SIM = "[IN-SILICO SIMULATION]"
BOUND = "[INFERRED PHYSICAL BOUND]"
TRIAL = "[OBSERVED HUMAN TRIAL]"
NEURO = "[OBSERVED HUMAN NEUROPHYSIOLOGY]"
GEN = "[OBSERVED HUMAN GENETICS]"


def read(n):
    return pd.read_csv(ROOT / (n + ".csv"))


def write(n, d, evidence=SIM):
    q = pd.DataFrame(d).copy()
    if evidence:
        q["evidence"] = evidence
    p = ROOT / (n + ".csv")
    p.parent.mkdir(parents=True, exist_ok=True)
    q.to_csv(p, index=False, float_format="%.10g")
    return q
