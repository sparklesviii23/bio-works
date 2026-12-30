"""Reconcile optical kinetics and ATP mobility in one shared parameter vector.

The first mobility is fixed from the previous rate grid. If it fails, screen
the previously reported narrow-pass set in distance order, changing only
mobility. Keep the primary result separate from the post hoc alternative.
"""
from concurrent.futures import ThreadPoolExecutor
from itertools import product
import os

import numpy as np

from .coherence import impulses
from .empirical_constraints import CRITERIA, evaluate
from .energy_limits import RATES
from .engine import P, S, as_dict, contact, controls, defaults, links, run, series
from .experiments import functional_probe, identity, induction, outcome, stage_states
from .io import budget, read, write
from .native import alternative
from .neptune_discovery import BOUNDS, OPS
from .optical_search import paired, pulse, restart
from .periodic import (HOURS, LENGTH, LOADS, RADII, SECONDS, STEP, freeze,
                       kernel, score, simulate)
from .pulse_order import PURE, physics
from .strict_orders import dose, measure


def vector(d, source):
    p = defaults(**source['candidate']['parameters'])
    p[P['diff']] = d
    assert p[P['kd']] == source['anchor']['ceiling_nM']
    assert all(lo < p[P[k]] < hi for k, (lo, hi, _) in BOUNDS.items())
    assert all(p[P[k]] == 0. for k in OPS)
    return p


def suite(p):
    losses, raw, checks = evaluate(p)
    return dict(diff=p[P['diff']], passed=int(sum(losses == 0.)),
                failed=['C'+str(j+1) for j in np.flatnonzero(losses)],
                slow_slope=raw[6]['slope_ratio'],
                values=[[q['value'] for q in row] for row in checks])


def six_responses(p):
    m = contact()[None, :]
    ref, states = stage_states(p)
    baseline = measure(ref, p, m)
    assert len(baseline) == 6 and states['late'] is not None
    records = {}
    for code in ('74', '47', '--'):
        y = dose(states['late'], code, p, m)
        readings = []
        for day in (14, 28):
            y = run(m, controls(), p, 336., .05, y)
            if y[0, S['lost']]:
                readings.append(dict(day=day, retained=False, strict=False))
                continue
            current = measure(y, p, m)
            delta = {k: current[k] / b - 1. for k, b in baseline.items()}
            worst = max(delta, key=lambda k: abs(delta[k]))
            gap = abs(delta[worst])
            coarse = outcome(y, ref)[0]
            readings.append(dict(day=day, retained=True, proxy=coarse, worst=worst,
                                 max_gap=gap, relative=delta, strict=bool(coarse and gap < .05)))
        records[code] = readings
    return dict(baseline=baseline, orders=records)


def extended_short(p, brief):
    """Keep the original day-14 endpoint. Also check a later, exploratory horizon."""
    m = contact()[None, :]
    initial = run(m, p=p, hours=0.)
    reference = brief['probe']['control']
    out = []
    for factor in (1., .5):
        tagged = run(m, controls(50.), p, 24., .01 * factor, initial)
        path = series(m, controls(), p, [2., 24., 72., 168., 336., 672.], tagged, .025 * factor)
        trials = []
        for day, state in zip((14, 28), path[-2:]):
            if state[0, S['lost']]:
                trials.append(dict(day=day, retained=False, within=False))
                continue
            q = functional_probe(state[0], m[0], p)
            q['paired_increment'] = induction(p, m=m, initial=state)['difference_over_pre']
            delta = {k: v / reference[k] - 1. for k, v in q.items()}
            worst = max(delta, key=lambda k: abs(delta[k]))
            gap = abs(delta[worst])
            if day == 14 and factor == 1.:
                assert max(abs(delta[k] - brief['relative_change'][k]) for k in q) < 1.e-10
            trials.append(dict(day=day, retained=True, worst=worst,
                               max_gap=gap, within=bool(gap < .05)))
        out.append(dict(exposure_step_h=.01 * factor, wash_step_h=.025 * factor, trials=trials))
    return out


def other_checks(p, lib):
    brief = identity(p)
    short = dict(relative=brief['relative_change'], worst=brief['worst_fraction'],
                 within=brief['passes_five_percent'], tag=brief['tag']['comp'],
                 outer=brief['tag']['outer'], progress=brief['tag']['progress'],
                 retained=not bool(brief['wash']['336']['lost']),
                 long_lost=bool(brief['long_after']['lost']))
    ref = run(p=p, hours=0.)
    end = run(p=p, hours=2160., dt=.1, initial=ref)
    standard = pulse(p, lib, PURE, .000125, True)
    fine = pulse(p, lib, PURE, .0000625)
    return dict(healthy_gain=ref[0, S['viability']],
                drift_90d=abs(end[0, S['viability']] - ref[0, S['viability']]),
                same_contact=short, short_extension=extended_short(p, brief),
                six_response=six_responses(p),
                restart=[restart(p, h) for h in (.05, .0125)],
                paired=[paired(p, h) for h in (.05, .0125)],
                pulse=dict(standard=standard, refined=fine))


def frozen_panel(p, local):
    # All slow integration is serial in the optical library's context.
    tables = {r: impulses(p, r) if local else links() for r in RADII}
    states = {(r, a): freeze(p, r, a, table=tables[r]) for r, a in product(RADII, LOADS)}
    for (_, a), (x, _, params) in states.items():
        assert np.array_equal(params, p)
        assert abs(x[S['occ']] - a / (a + p[P['kd']])) < 1.e-10
    return states


def replay(states, pool, dt, spike=1., release=1.):
    # Workers only receive frozen states and an explicit fast event schedule.
    def one(case):
        x = case[0]
        return simulate(case, duration_s=SECONDS, dt_ms=dt, phase=0.,
                        e_hz=x[S['eRate']] * spike, release_hz=x[S['release']] * release)
    return dict(zip(states, pool.map(one, states.values())))


def digest(rows):
    return dict(scores={k: score(rows, k) for k in ('early', 'late')},
                late_atp_mM=[r['late']['ATP_mM'] for r in rows.values()],
                max_drift=max(max(r['residuals'].values()) for r in rows.values()),
                max_storage_error=max(r[t]['storage_error_mM'] for r in rows.values()
                                      for t in ('early', 'late')),
                command_mismatches=sum(r[t]['commands'] != r[t]['spikes']
                                       for r in rows.values() for t in ('early', 'late')))


def resolved(states, pool):
    standard = replay(states, pool, STEP)
    fine = replay(states, pool, STEP / 2)
    differences = {k: max(abs(standard[i][t][k] - fine[i][t][k])
                          for i in states for t in ('early', 'late'))
                   for k in ('ATP_mM', 'pump', 'flip', 'spikes', 'packets')}
    for i in states:
        for k in ('period_ms', 'packet_ms', 'offset_ms'):
            assert standard[i][k] == fine[i][k]
    return dict(slow=score(standard, 'slow'), standard=digest(standard),
                refined=digest(fine), max_step_effect=differences,
                slow_atp_mM=[r['slow']['ATP_mM'] for r in standard.values()])


def rates(states, pool, nominal):
    rows = []
    for e, v in product(RATES, RATES):
        record = nominal if e == v == 1. else digest(replay(states, pool, STEP, e, v))
        q = record['scores']['late']
        rows.append([e, v, *(q[k] for k, *_ in CRITERIA[6]), int(q['all_pass']),
                     record['max_drift']])
    return dict(passed=sum(r[6] for r in rows), tested=len(rows), rows=rows)


def investigate(p, lib, pool, check_rates=False):
    result = dict(parameters=as_dict('P', p), suite=suite(p), **other_checks(p, lib))
    for local, label in ((False, 'shared_table'), (True, 'geometry_tables')):
        states = frozen_panel(p, local)
        test = resolved(states, pool)
        result[label] = test
        print('Joint mobility', p[P['diff']], label, 'standard/refined',
              *(test[k]['scores']['late']['passed'] for k in ('standard', 'refined')), flush=True)
        if check_rates and not local:
            result['rate_check'] = rates(states, pool, test['standard'])
            print('Joint rate grid', result['rate_check']['passed'], flush=True)
    result['joint_pass'] = result['suite']['passed'] == 12 and all(
        result[table][level]['scores']['late']['all_pass']
        for table in ('shared_table', 'geometry_tables') for level in ('standard', 'refined'))
    return result


def main():
    source = read('optical_search')
    d0 = max(read('energy_limits')['all_pass'])
    candidates = sorted(read('energy_bridge')['passes_narrow'], key=lambda d: (abs(d - d0), d))
    assert d0 == 59 and candidates[0] == d0
    off = source['anchor']['off_per_h']
    workers = min(4, max(1, int(os.environ.get('SLICE_JOBS', '4'))))
    lib = physics(off)
    kernel()
    scan, alternatives = [], []
    with alternative(lib), ThreadPoolExecutor(workers) as pool:
        original = investigate(vector(d0, source), lib, pool)
        if not original['joint_pass']:
            for d in candidates:
                row = original['suite'] if d == d0 else suite(vector(d, source))
                scan.append({k: v for k, v in row.items() if k != 'values'})
            for row in scan:
                if row['diff'] == d0 or row['passed'] != 12:
                    continue
                trial = investigate(vector(row['diff'], source), lib, pool, check_rates=True)
                alternatives.append(trial)
                if trial['joint_pass']:
                    break
    protocol = dict(
        exploratory=True, primary_mobility=d0, primary_source='max(energy_limits.all_pass)',
        dependence='Both inputs reuse internal model constraints. The fallback was triggered by the primary failure. Its result is exploratory.',
        fallback_source='energy_bridge.passes_narrow', candidates=candidates,
        selection='After failure, screen the earlier narrow-pass grid. Use the closest full-suite pass that also passes the late resolved C7 checks on both step sizes and impulse tables. Ties favor lower mobility.',
        optical='optical_search.candidate, only diffusion changes. Off rate applies throughout slow dynamics.',
        scope='Numerical compatibility under single-site optical kinetics. A frozen event replay has no feedback to the 72 h exposure. The nine input schedules and six-response tests are extra diagnostics.',
        criterion_fields=['name', 'direction', 'threshold', 'residual_scale'], criteria=CRITERIA,
        c7_order=list(product(RADII, LOADS)), c7_dimensions=['radius_nm', 'level_nM'],
        length_um=LENGTH, exposure_h=HOURS, replay_s=SECONDS, steps_ms=[STEP, STEP / 2],
        early_s=[SECONDS / 4, SECONDS / 2], late_s=[SECONDS / 2, SECONDS],
        shared_table='Reference impulse table shared by original slow suite.',
        geometry_tables='Impulse table recomputed at each radius and the tested mobility.',
        rate_columns=['E_factor', 'release_factor', *(k for k, *_ in CRITERIA[6]),
                      'late_pass', 'max_drift'],
        rates='Shared table, standard step, 20 s replay, fixed phase. Additional check after selection.',
        six_response='Late intervention. Carry Ca. Intact, coarse pass, all six deviations strictly below 5%.',
        identity='Same contact, 50 nM for 24 or 240 h, 336 h wash. Short arm scored on six deviations with reset probe Ca.',
        short_extension='Exploratory day 28 after short exposure. Original day 14 retained, both horizons rechecked at half step.',
        pulse='optical_search 64-pulse protocol, 3 min after both trains, same readout order.')
    data = dict(tier=2, protocol=protocol, optical=source['anchor'],
                primary=original, scan=scan, alternatives=alternatives)
    write('joint_check', data)
    budget()


if __name__ == '__main__':
    main()
