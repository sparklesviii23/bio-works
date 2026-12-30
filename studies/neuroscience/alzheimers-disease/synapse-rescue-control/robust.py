"""[SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]
Check whether the hour-5 budget survives numerical refinement.
"""
from design import *
from early import EARLY

STEPS=(1.,.5,.25,.125)
BUDGET_SEED=259048
VERIFY_SEEDS=(310205,357090)
JOINT=len(STEPS)*CELLS


def compare():
    for step in STEPS:
        cells=evaluate(EARLY,485503,1200,[14],[6],dt=step)
        yield dict(dt=step,**worst(cells))


def budgets():
    # Keep the selected 5/32/40/48 schedule, varying budget and numerical resolution.
    bysize={}
    for step in STEPS:
        cells=evaluate(EARLY,BUDGET_SEED,1200,DONORS,SIZES,dt=step)
        for r in cells:
            bysize.setdefault((r['donors'],r['per_donor']),[]).append(dict(dt=step,**r))
    for (d,m),cells in bysize.items():
        w=min(cells,key=lambda x:x['correct'])
        yield dict(donors=d,per_donor=m,total=d*m,worst_dt=w['dt'],stress=w['stress'],
                   mechanism=w['mechanism'],power=w['power'],lower=float(lower(w['correct'],1200,JOINT)))


def confirm_grid(seed,d,m,n=6000):
    for step in STEPS:
        for r in evaluate(EARLY,seed,n,[d],[m//2],dt=step):
            yield dict(dt=step,**r,lower32=float(lower(r['correct'],n,JOINT)),
                       lower64=float(lower(r['correct'],n,JOINT*2)))


def run_holdout():
    for seed,name in zip(VERIFY_SEEDS,('robust_confirmation','robust_replication')):
        observed=list(confirm_grid(seed,22,8))
        print(name,min(observed,key=lambda r:r['lower64']),flush=True)
        report(name,observed)


def challenges():
    # Separate model violations, outside the two-route decision model.
    for name,kw in [('Rare ghosts',dict(rare=True)),('Reference gain 0.4',dict(refgain=.4)),
                    ('Flux offset +0.010',dict(fluxshift=.010))]:
        for step in (1.,.125):
            rows=evaluate(EARLY,187682,1200,[22],[4],dt=step,**kw)
            yield dict(challenge=name,dt=step,**worst(rows))


def omissions():
    for step in (1.,.125):
        rows=evaluate(EARLY,513621,1200,[22],[4],PROTOCOLS,dt=step)
        for protocol,stress in product(PROTOCOLS,STRESS):
            yield dict(dt=step,protocol=protocol,stress=stress,**worst(
                        [r for r in rows if r['protocol']==protocol and r['stress']==stress]))


def main():
    report('refinement',compare())
    grid=list(budgets())
    report('robust_grid',grid)
    winner=min((r for r in grid if r['lower']>=.95),key=lambda r:(r['total'],r['donors']))
    assert (winner['donors'],winner['per_donor'])==(22,8)
    print('Four-resolution design',winner,flush=True)
    run_holdout()
    report('robust_challenges',challenges())
    report('robust_omissions',omissions())


if __name__=='__main__':
    main()
