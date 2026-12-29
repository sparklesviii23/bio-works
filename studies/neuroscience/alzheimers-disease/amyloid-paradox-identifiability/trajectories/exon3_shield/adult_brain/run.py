"""Recompute all reported estimates and both figures offline."""
import os
from pathlib import Path
os.environ.setdefault('MPLCONFIGDIR',str(Path(__file__).resolve().parent/'.cache'/'mpl'))
from atlas import gtex,sea,meta,regions
from resilience import resilience,netherlands
from paired import run_pairs
from checks import quality,asym,bulk
from figures import regional,cognition

def build():
    gtex();run_pairs();bulk()
    s,m=sea(),meta()
    regions(s,m)
    resilience(s,m);quality(s,m)
    netherlands();asym()
    regional();cognition()
    print('Rebuilt estimates and figures from local public-data extracts.')
if __name__=='__main__':build()
