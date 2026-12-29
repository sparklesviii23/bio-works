"""Recompute the evidence assays, coupled experiments and presentation outputs."""
import subprocess,sys,warnings
from pathlib import Path
from observations import ROOT,mouse
from circuit import evaluate
from memory import build as engrams
from bridge import progression,trial,sensitivity,couple
from figures_lab import build as figures
from build_lab import build as web

def run():
    for part in ['molecular','adult','clinical']:
        subprocess.run([sys.executable,str(ROOT/part/'run.py')],check=True,cwd=ROOT)
    with warnings.catch_warnings():
        # The Excel drawings are never read. The parser reads worksheet cells only.
        warnings.filterwarnings('ignore',message='wmf image format is not supported.*')
        mouse()
    print('Recomputing the circuit and structured memory experiments.',flush=True)
    cases=evaluate()
    engrams()
    progression();trial();sensitivity(cases);couple()
    figures();web()
if __name__=='__main__':run()
