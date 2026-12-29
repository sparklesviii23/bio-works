"""Recompute the analysis and publication figures from local inputs."""
import os
import sys
from pathlib import Path
sys.dont_write_bytecode=True
ROOT=Path(__file__).resolve().parent
os.environ.setdefault('MPLCONFIGDIR',str(ROOT/'.cache/mpl'))
os.environ.setdefault('XDG_CACHE_HOME',str(ROOT/'.cache'))
import match,hybrid,plot
if __name__=='__main__':
    match.run()
    hybrid.run()
    plot.run()
    print('[IN-SILICO SIMULATION] Analysis rebuilt.')
