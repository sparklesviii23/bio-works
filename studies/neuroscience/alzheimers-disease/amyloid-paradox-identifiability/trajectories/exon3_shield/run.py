"""Recompute the complete analysis offline using the packaged measurements."""
import os
from pathlib import Path
import sys
sys.dont_write_bytecode=True
ROOT=Path(__file__).resolve().parent
os.environ.setdefault('MPLCONFIGDIR',str(ROOT/'.cache/mpl'))
os.environ.setdefault('XDG_CACHE_HOME',str(ROOT/'.cache'))
import analyze,brain,challenges,figures

def main():
    analyze.audit()
    best=analyze.comparison()
    analyze.stress(best)
    pars,drops=analyze.propagate()
    brain.run(best,pars,drops)
    challenges.run()
    figures.cultures()
    figures.molecules()
    figures.brain()
    print('[IN-SILICO SIMULATION] Rebuilt tables and three PNG/SVG figure pairs.')
if __name__=='__main__':
    main()
