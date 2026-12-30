"""Remove a grouping ambiguity in diagnostic state replacement."""
from concurrent.futures import ProcessPoolExecutor
from multiprocessing import get_context
import numpy as np
import os
from .memory import BLOCKS,decomposition
from .structural_challenge import setup
from .io import read,write,budget

SPLIT={k:v for k,v in BLOCKS.items() if k!='structure'}
SPLIT.update(actin=['actin','monomer'],scaffold=['psd','scaffold'])

def run_one(coeff,step=.05):
    context,p=setup(coeff)
    with context:return decomposition(p,step=step,groups=SPLIT)

def summary(coeff):
    data=run_one(coeff)
    contrasts={k:v[0,2] for k,v in data['one_reset'].items()}
    dominant=max(data['attribution'],key=lambda k:abs(data['attribution'][k][0,2]))
    return dict(control=data['control'][0,2],coeff=coeff,dominant=dominant,
             isolated=contrasts,actin=contrasts['actin'],scaffold=contrasts['scaffold'],
             tau=contrasts['tau'])

def main():
    q=read('structural_fine')
    jobs=[r['coeff'] for r in q['confirmed']]
    workers=int(os.environ.get('SLICE_JOBS','5'))
    with ProcessPoolExecutor(max_workers=workers,mp_context=get_context('spawn')) as pool:
        out=list(pool.map(summary,jobs,chunksize=1))
    wins=sum(r['tau']<0<r['scaffold'] for r in out)
    print('Isolated scaffold reversal',wins,'of',len(out))
    selected=run_one((.78,1.,.66,76.,95.))
    variant=run_one(q['selected']['coeff'])
    assert selected['one_reset']['scaffold'][0,2]<0<selected['one_reset']['tau'][0,2]
    assert variant['one_reset']['tau'][0,2]<0<variant['one_reset']['scaffold'][0,2]
    write('separate',dict(tier=2,groups=SPLIT,subsets=2**len(SPLIT),
            selected=selected,variant=variant,isolated_reversals=wins,all=out))
    budget()

if __name__=='__main__':main()
