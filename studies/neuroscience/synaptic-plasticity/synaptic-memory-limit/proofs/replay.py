"""Run finite checks from any directory.

Flags:
  (none)        Run the 25 core checks.
  --full        Run all 27 original checks (adds 5-stage NumPy check & SymPy generator demo).
  --extensions  Run the 9 Python extension certificates (Sections 38-43).
  --all         Run all 27 original checks plus the 9 Python extension certificates.
"""
from pathlib import Path
import subprocess
import sys
import os

ROOT = Path(__file__).resolve().parent
STEPS = [
    ["early/certify.py"],
    ["early/thresholds.py"],
    ["early/switches.py"],
    ["early/cross.py"],
    ["early/more.py"],
    ["early/bridge.py"],
    ["small/early_lg.py"],
    ["peaks/energy_cert.py"],
    ["peaks/tiny_cert.py"],
    ["sector.py", *["small/approx_"+s+".json" for s in ("low","mid","high","top")]],
    ["small/markov_verify.py","--complete",
     *[str(p.relative_to(ROOT)) for p in sorted((ROOT/"small/nodes").glob("*.json"))]],
    ["ring.py"], ["series.py","--test"],
    ["refine/scalar/verify.py"], ["refine/lower/constant.py"],
    ["refine/finite/check.py"],
    ["refine/late/check.py"], ["refine/clip/check.py"],
    ["refine/eight/scalar_cert.py"],
    ["refine/eight/angular_cert.py","--complete",
     *[str(p.relative_to(ROOT)) for p in sorted((ROOT/"refine/eight/nodes").glob("*.json"))]],
    ["refine/eight/gap_cert.py","--complete",
     *[str(p.relative_to(ROOT)) for p in sorted((ROOT/"refine/eight/gapnodes").glob("*.json"))]],
    ["refine/eight/gap_numeric.py"],
    ["refine/eight/cycle_cert.py"],
    ["refine/eight/scalar_cert.py","refine/eight/four_approx.json","refine/eight/five_approx.json"],
    ["refine/eight/four_cert.py"],
]
FULL_EXTRA = [["refine/eight/five_cert.py"], ["refine/finite/generate.py"]]
EXT_STEPS = [
    ["extensions/cert_eq46_early.py"],
    ["extensions/cert_eq46_late_and_L2.py"],
    ["extensions/audit_all_theorems.py"],
    ["extensions/verify_target1_thermo.py"],
    ["extensions/cert_sharp_C_thermo.py"],
    ["extensions/verify_target2_m8.py"],
    ["extensions/verify_m8_analytical_lemmas.py"],
    ["extensions/cert_3vis_m8_partC1.py"],
    ["extensions/verify_general_m8_theorems.py"],
]
if __name__=="__main__":
    arg = sys.argv[1:]
    if arg == []:
        run_steps = STEPS
    elif arg == ["--full"]:
        run_steps = STEPS + FULL_EXTRA
    elif arg == ["--extensions"]:
        run_steps = EXT_STEPS
    elif arg == ["--all"]:
        run_steps = STEPS + FULL_EXTRA + EXT_STEPS
    else:
        raise SystemExit("usage: python3 replay.py [--full | --extensions | --all]")
    if not __debug__ or os.environ.get("PYTHONOPTIMIZE"):
        raise RuntimeError("Run with Python assertions enabled")
    for step in run_steps:
        print("\n==",step[0],"==",flush=True)
        subprocess.run([sys.executable, "-B",*step],cwd=ROOT,check=True)
    print("\nALL",len(run_steps),"FINITE CHECKS PASSED")
    if not arg:
        print("Use --full for all 27 original checks, --extensions for the 9 Python extension checks, or --all for both.")
