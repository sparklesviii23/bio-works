#!/usr/bin/env python3
"""Single-command runner for the entire Pulmonary Hypertension Theoretical & In-Silico Lab."""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

SRC = Path(__file__).resolve().parent
SCRIPTS = [
    "wall1_vessel_cure_sim.py",
    "wall2_rv_healing_sim.py",
    "wall3_penetrance_brake_sim.py",
    "wall4_sex_paradox_sim.py",
    "wall5_group2_group3_sim.py",
    "wall6_early_detection_pvod_sim.py",
    "wall7_drug_safety_trial_sim.py",
    "make_master_overview.py",
    "self_audit.py",
]


def main() -> None:
    for s in SCRIPTS:
        print(f"\n>>> Running {s} ...")
        res = subprocess.run([sys.executable, str(SRC / s)], check=False)
        if res.returncode != 0:
            raise SystemExit(f"FAILED: {s} (exit {res.returncode})")
    print("\nALL 7 WALLS + MASTER OVERVIEW + HOSTILE SELF-AUDIT COMPLETED CLEANLY.")


if __name__ == "__main__":
    main()
