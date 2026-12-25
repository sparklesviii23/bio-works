"""Run finite checks from any directory. Add --full for NumPy and SymPy checks."""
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
if __name__=="__main__":
    if sys.argv[1:]==["--full"]:
        STEPS += [["refine/eight/five_cert.py"], ["refine/finite/generate.py"]]
    elif sys.argv[1:]:
        raise SystemExit("usage: python3 replay.py [--full]")
    if not __debug__ or os.environ.get("PYTHONOPTIMIZE"):
        raise RuntimeError("Run with Python assertions enabled")
    for step in STEPS:
        print("\n==",step[0],"==",flush=True)
        subprocess.run([sys.executable, "-B",*step],cwd=ROOT,check=True)
    print("ALL",len(STEPS),"FINITE CHECKS PASSED")
    if "--full" not in sys.argv:
        print("Use --full to include the five-stage NumPy verification and SymPy generator demo.")
