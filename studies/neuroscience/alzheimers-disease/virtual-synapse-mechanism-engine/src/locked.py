"""Re-run the complete experiment under one search-selected parameter vector."""
from .experiments import *
from .landscape import grid_run,divergence,signature,commitment
from .pause import run_pause,schedule,summarize
from .io import write,read,budget

def selected():
    q=read('neptune')['optimal']['params']
    return defaults(**q)

def main():
    p=selected()
    assert as_dict('P',p)==read('candidate')['parameters']
    signal=identity(p)
    write('selected_contact',signal)
    print('Maximum paired response difference',signal['worst_fraction'],flush=True)
    order=sequences(p)
    write('selected_orders',order)
    for k,g in order['stages'].items():
        print('Order',k,g['hour'],[(i,v['passed'],len(v['reversed_pairs']))
             for i,v in g['lengths'].items()],flush=True)
    pause=run_pause(p,'selected_pause')
    grid=grid_run(p)
    pair=divergence(p)
    crossing=signature(p)
    print('Same branch',pair['loss'],'dual',grid['dual_cells'],crossing,flush=True)
    boundaries=[]
    for step in [.1,.05,.025]:
        b=commitment(p,step)
        print('Fate',step,b['last_safe_h'],b['first_unsafe_h'],b['absorption_h'],flush=True)
        boundaries.append(b)
    write('selected_landscape',dict(tier=2,grid=grid,pair=pair,signatures=crossing,boundary=boundaries))
    budget()

if __name__=='__main__':main()

