"""Falsify a causal interpretation by changing fixed, poorly measured rates.

This branch changes existing constitutive coefficients across ALL
experiments together. It cannot change the primary model or its fit.
"""
from functools import lru_cache
from concurrent.futures import ProcessPoolExecutor
from multiprocessing import get_context
from itertools import product
import ctypes as ct
import numpy as np
import os
from .native import source,compile_code,alternative
from .engine import S,run,defaults
from .empirical_constraints import evaluate,matrix
from .memory import decomposition
from .io import budget,write,read

def variant_equations(x):
    for before,after in [
       ('-.66*stress-.78)/.068','-gainPSD*stress-thetaPSD)/.068'),
       ('phase/38.0,(1.0-phase)/16.0','phase/(38.0*lagPSD),(1.0-phase)/(16.0*lagPSD)'),
      ]:
        assert x.count(before)==1
        x=x.replace(before,after)
    return x

def rate_equations(x):
    for a,b in [('(gsk+cdk+.6*tox*fyn)/','phos*(gsk+cdk+.6*tox*fyn)/'),
                ('pp2a/p[P_tauHours]','pp*pp2a/p[P_tauHours]'),
                ('(.4+1.8*tox)/p[P_tauHours]','recruit*(.4+1.8*tox)/p[P_tauHours]'),
                ('.78/p[P_tauHours]','retreat*.78/p[P_tauHours]')]:
        assert x.count(a)==1
        x=x.replace(a,b)
    return x

@lru_cache(maxsize=2)
def challenge_lib(independent_rates=False):
    x=variant_equations(source())
    aux="""static double thetaPSD=0.78, lagPSD=1.0, gainPSD=0.66;
void set_variant(double a,double b,double c){thetaPSD=a;lagPSD=b;gainPSD=c;}
"""
    if independent_rates:
        aux+="""
static double phos=1.0, pp=1.0, recruit=1.0, retreat=1.0;
void set_rates(double a,double b,double c,double d){phos=a;pp=b;recruit=c;retreat=d;}
"""
        x=rate_equations(x)
    lib=compile_code(aux+x)
    if independent_rates:
        lib.set_rates.argtypes=[ct.c_double]*4
        lib.set_rates.restype=None
    lib.set_variant.argtypes=[ct.c_double]*3
    lib.set_variant.restype=None
    return lib

def setup(q):
    theta,lag,slope,tau,diff,*rates=q
    lib=challenge_lib(bool(rates))
    if rates:
        assert len(rates)==4 and min(rates)>0.
        lib.set_rates(*rates)
    lib.set_variant(theta,lag,slope)
    return alternative(lib),defaults(tauHours=tau,diff=diff)

def assess(args):
    q,fine=args
    context,p=setup(q)
    with context:
        health=run(p=p,hours=0.)
        gain=health[0,S['viability']]
        if gain<.80 or health[0,S['lost']]:return [*q,gain,-1,4095,-1.,-1.,-1.,-1.]
        d,r,_=evaluate(p,coarse=not fine)
        mask=sum(1<<j for j,v in enumerate(d) if v)
        return [*q,gain,int(sum(d==0)),mask,r[9]['opposite_min'],r[1]['gain_14d'],
                r[0]['control_LTP'],r[2]['E_ratio']]

def samples():
    return list(product([.78,.87,.94],[1.,2.,3.,4.,5.],
              [.66,.85,1.,1.15,1.3,1.45,1.6,1.75,2.,2.25,2.50],[18.,26.,34.,42.,76.],[95.]))

def batch(rows,fine=False):
    jobs=[(q,fine) for q in rows]
    with ProcessPoolExecutor(max_workers=int(os.environ.get('SLICE_JOBS','5')),
                             mp_context=get_context('spawn')) as pool:
        return list(pool.map(assess,jobs,chunksize=4))

def attribution_job(q):
    context,p=setup(q)
    with context:
        d,r,_=evaluate(p,coarse=False)
        if max(d)>0:return None
        health=run(p=p,hours=0.)
        long=run(p=p,hours=2160.,dt=.10,initial=health)
        drift=abs(long[0,S['viability']]-health[0,S['viability']])
        if drift>.002:return None
        s=decomposition(p,step=.05)
        if s is None:return None
        weights=s['attribution']
        return dict(coeff=q,drift=drift,control=s['control'][0,2],
          reset_tau=s['one_reset']['tau'][0,2],reset_structure=s['one_reset']['structure'][0,2],
          structure=weights['structure'][0,2],tau=weights['tau'][0,2],margin=r[9]['opposite_min'],
          gain=r[1]['gain_14d'],C3=r[2]['E_ratio'])

def recheck(rows):
    jobs=[q[:5] for q in rows if q[6]==12]
    with ProcessPoolExecutor(max_workers=int(os.environ.get('SLICE_JOBS','5')),
                             mp_context=get_context('spawn')) as pool:
        return [r for r in pool.map(attribution_job,jobs,chunksize=1) if r is not None]
def finish(rows,confirmed):
    from .memory import crossing
    from .pause import schedule,summarize
    from .experiments import pair_check
    assert [r[:5] for r in rows]==[list(q) for q in samples()]
    target=read('memory')['selected']['control'][0][2]
    alternative_rows=[r for r in confirmed if r['reset_tau']<0<r['reset_structure']]
    dominant=[r for r in confirmed if r['structure']>r['tau']]
    witness=min(alternative_rows,key=lambda r:abs(r['control']-target))
    context,p=setup(witness['coeff'])
    with context:
        confirm=matrix(p)
        assert confirm['count']==12
        q=decomposition(p,.05)
        fine=decomposition(p,.025)
        pause=summarize(schedule(p,5.,dt=.08))
        pair=pair_check(p,[(7,4),(4,7)],step=.05)
        print('Alternative',witness,flush=True)
        for k in ['tau','structure']:
            assert np.sign(q['one_reset'][k][0,2])==np.sign(fine['one_reset'][k][0,2])
        recovery=crossing(p)
    # Scope guard for every downstream experiment.
    from .locked import selected
    assert matrix(selected())['count']==12
    fields=['threshold','scaffold_rate_divisor','stress_coefficient','tau_h','diffusion_um2_s',
         'warm_gain','passes','failure_bitmask','restart_margin','gain_14d','control_LTP','E_ratio']
    write('structural_screen',dict(tier=2,fields=fields,values=rows,
          screened=len(rows),coarse_pass=sum(r[6]==12 for r in rows)))
    write('structural_fine',dict(tier=2,confirmed=confirmed,count=len(confirmed),
          reversed=len(alternative_rows),structure_larger=len(dominant),selected=witness,
          selection='Smallest difference in the 1.5-day gain contrast among reversed-reset witnesses.',
          matrix=confirm,memory=q,refined=fine,pause=pause,pair=pair,recovery=recovery))
    budget()

if __name__=='__main__':
    screen=batch(samples())
    print('Screened',len(screen),'coarse pass',sum(r[6]==12 for r in screen),flush=True)
    tested=recheck(screen)
    finish(screen,tested)
