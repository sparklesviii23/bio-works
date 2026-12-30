"""Compatibility of a single optical kinetic anchor with twelve internal tests.

The pilot suggested changing recognition, progression time and tau turnover.
This is a targeted existence search. Its internal training constraints
support a compatibility claim only. The grid has no population weighting.
"""
from concurrent.futures import ProcessPoolExecutor
from functools import lru_cache
from itertools import product
from multiprocessing import get_context
import os

import numpy as np

from .empirical_constraints import evaluate
from .engine import ACTIONS, P, S, advance, contact, controls, run
from .experiments import outcome, stage_states
from .io import budget, read, write
from .locked import selected
from .native import alternative
from .neptune_discovery import BOUNDS, OPS
from .ordinal_challenge import electrical
from .pause import schedule, summarize
from .pulse_order import (PARTIAL, PURE, SEARCH_DELAY, SMALL, T, hidden, physics,
                          protocol, timeline, vector)
from .schema import as_dict


# Include the original clock and progression time on every slice. Change at
# most one of three recognition inputs. The no-change slice occurs only once.
TAU_H = (76., 80., 86., 94.)
EAT_H = (26., 31., 35., 39., 43., 48.)
RECOGNITION = {
    'shield': (.34, .38, .40, .41, .417),
    'flip': (1.30, 1.45, 1.60, 1.70, 1.78),
    'scramble': (.76, .68, .63, .60, .56),
}


@lru_cache(maxsize=1)
def anchor():
    raw = read('optical_bridge')['timepoint']['raw']
    kd, off = raw['ceiling_nM'], raw['off_per_h']
    assert abs(off * (1. + 500. / kd) - 60. / raw['tau_min']) < 1.e-12
    assert abs(np.exp(-off * .25) - raw['retained']) < 1.e-12
    return kd, off


def grid():
    choices = [('reference', None)]
    choices.extend((k, v) for k, values in RECOGNITION.items() for v in values)
    return [(*choice, t, e) for choice, t, e in product(choices, TAU_H, EAT_H)]


def parameters(job):
    family, value, tau, eat = job
    p = selected()
    p[P['kd']] = anchor()[0]
    p[P['tauHours']], p[P['eatHours']] = tau, eat
    if family != 'reference':
        p[P[family]] = value
    assert all(lo < p[P[k]] < hi for k, (lo, hi, _) in BOUNDS.items())
    assert all(p[P[k]] == 0. for k in OPS)
    return p


def screen(job):
    p = parameters(job)
    with alternative(physics(anchor()[1])):
        losses, raw, _ = evaluate(p)
    mask = sum((1 << j) for j, v in enumerate(losses) if v > 0.)
    return mask, 'unavailable' not in raw[9], bool(raw[11]['brake_first'])


def displacement(job):
    x, ref = parameters(job), selected()
    changed = {k: x[P[k]] for k in BOUNDS if k != 'kd' and x[P[k]] != ref[P[k]]}
    distance = 0.
    for k, value in changed.items():
        lo, hi, log_axis = BOUNDS[k]
        old = ref[P[k]]
        d = np.log(value / old) / np.log(hi / lo) if log_axis else (value - old) / (hi - lo)
        distance += d ** 2
    return changed, float(np.sqrt(distance))


def neighbors(job):
    """Immediate within-slice neighbors. Missing grid sides get no credit."""
    family, value, tau, eat = job
    for index, values in ((1, RECOGNITION.get(family, (None,))), (2, TAU_H), (3, EAT_H)):
        k = values.index(job[index])
        for adj in (k - 1, k + 1):
            if 0 <= adj < len(values):
                q = list(job)
                q[index] = values[adj]
                yield tuple(q)


def summarize_search(jobs, results):
    masks = [q[0] for q in results]
    passed = {q for q, m in zip(jobs, masks) if m == 0}
    successes = lambda job: sum(other in passed for other in neighbors(job))
    edits = {job: displacement(job) for job in jobs}
    def rank(job):
        changes, distance = edits[job]
        return len(changes), -successes(job), distance
    ordered = sorted((j for j in jobs if j in passed), key=rank)
    def group(indices):
        return dict(tested=len(indices), passed=sum(masks[i] == 0 for i in indices))
    report = dict(
        tested=len(jobs), passed=len(passed), tested_at_standard_resolution=True,
        tau_h=TAU_H, progression_h=EAT_H,
        recognition=[(k, v) for k, v, t, e in jobs if t == TAU_H[0] and e == EAT_H[0]],
        enumeration='recognition outer, tau_h middle, progression_h inner. Bit j marks failure of C(j+1).',
        failed_masks=masks,
        failure_counts={'C'+str(j+1): sum(bool(m & (1 << j)) for m in masks) for j in range(12)},
        c10_alive=sum(r[1] for r in results), c12_brake_first=sum(r[2] for r in results),
        c10_and_c12=sum(not (m & ((1 << 9) | (1 << 11))) for m in masks),
        by_changes={str(n): group([i for i, q in enumerate(jobs) if len(edits[q][0]) == n])
                    for n in range(4)},
        by_family={k: group([i for i, q in enumerate(jobs) if q[0] == k])
                   for k in ['reference', *RECOGNITION]},
        selection='Among all passes minimize changes excluding fixed kd, maximize passing axial neighbors, minimize distance scaled by discovery bounds on each original linear/log axis. Ties use grid order.',
    )
    if not ordered:
        return report, None
    best = ordered[0]
    report.update(index=jobs.index(best), changes=edits[best][0], distance=edits[best][1],
                  neighbor_indices=[jobs.index(j) for j in neighbors(best)],
                  passing_neighbors=successes(best))
    return report, best


def search():
    jobs = grid()
    assert len(set(jobs)) == len(jobs)
    workers = min(4, max(1, int(os.environ.get('SLICE_JOBS', '4'))))
    with ProcessPoolExecutor(max_workers=workers, mp_context=get_context('spawn')) as pool:
        results = []
        for i, row in enumerate(pool.map(screen, jobs, chunksize=3), start=1):
            results.append(row)
            if i % 96 == 0:
                print('Optical search', i, 'of', len(jobs), flush=True)
    return summarize_search(jobs, results)


def paired(p, dt):
    """Intervene on identical copies of the late state. Also refine the wash."""
    m = contact()[None, :]
    ref, states = stage_states(p, step=dt)
    late = states['late']
    assert late is not None
    result = dict(step_h=dt, start_h=late[0, S['time']], progress=late[0, S['progress']])
    for k, sequence in [('74', (7, 4)), ('47', (4, 7)), ('sham', (None, None))]:
        state = late.copy()
        progress = []
        for action in sequence:
            u = controls(50., None if action is None else ACTIONS[action])
            advance(state, m, u, p, 24., dt)
            progress.append(state[0, S['progress']])
        advance(state, m, controls(), p, 336., dt)
        ok, gain, ps, final = outcome(state, ref)
        result[k] = dict(passed=ok, retained=bool(state[0, S['locked']]), gain=gain,
                         outer_PS=ps, progress_after_actions=progress, final_progress=final,
                         death_h=state[0, S['death']] if state[0, S['lost']] else None)
    return result


def restart(p, dt):
    trial = schedule(p, 5., dt=dt)
    q = summarize(trial)
    result = dict(step_h=dt, alive=q['alive'], loss_day=q['death_day'],
                  peak_progress=trial['s'][:, 0, S['progress']].max(),
                  mass_error=trial['mass_error'])
    if q['alive']:
        d, r = (q['readouts'][k] for k in ('direct', 'receptors'))
        result.update(direct_abs_area=abs(d['signed_area']), delayed_area=r['signed_area'],
                      opposite_min=min(min(d['daily']), -max(r['daily'])),
                      direct_day=d['daily'], receptor_day=r['daily'])
    return result


def pulse(p, lib, pattern, dt, with_current=False):
    m = contact()[None, :]
    ref, first, middle, second = timeline(lib, p, m, pattern, dt, 2 * dt, PARTIAL, SEARCH_DELAY)
    a, b = vector(first, ref), vector(second, ref)
    both = bool(a[-1, 9] and b[-1, 9] and middle[0, S['locked']])
    result = dict(step_h=dt, rest_step_h=2 * dt, retained_through_last_read=both)
    if not both:
        return result
    occupancy = hidden(pattern, anchor()[1], SEARCH_DELAY, PARTIAL[T], kd=p[P['kd']])
    error = np.max(abs(occupancy - [a[T, 1], b[T, 1]]))
    assert error < 1.e-9
    result.update(first=a[T], second=b[T], points=100. * (b[T, 0] - a[T, 0]),
                  analytical_occupancy=occupancy, occupancy_error=error)
    if with_current:
        result['electrical'] = electrical([ref, first[T], second[T]], m, p)
    return result


def confirm(job, lib):
    p = parameters(job)
    losses, raw, checks = evaluate(p)
    assert len(losses) == 12 and np.all(losses == 0.)
    ref = run(p=p, hours=0.)
    end = run(p=p, hours=2160., dt=.1, initial=ref)
    drift = abs(end[0, S['viability']] - ref[0, S['viability']])
    orders, pause = [], []
    for dt in (.05, .025, .0125):
        order, loop = paired(p, dt), restart(p, dt)
        orders.append(order)
        pause.append(loop)
    assert orders[0]['74']['passed'] and not orders[0]['47']['passed']
    assert abs(pause[0]['opposite_min'] - raw[9]['opposite_min']) < 1.e-10
    stable = all(q['74']['passed'] and not q['47']['passed'] and not q['sham']['passed']
                 for q in orders)
    stable &= all(q['alive'] and q['opposite_min'] >= .0001 and q['direct_abs_area'] <= 1.e-10
                  and q['delayed_area'] >= .001 for q in pause)
    trials = {}
    for name, pattern in [('main', PURE), ('eight', SMALL)]:
        standard = pulse(p, lib, pattern, .000125, True)
        refined = pulse(p, lib, pattern, .0000625)
        trials[name] = dict(protocol=protocol(pattern), standard=standard, refined=refined)
        if 'points' in standard and 'points' in refined:
            trials[name]['change_on_refinement_pp'] = abs(refined['points'] - standard['points'])
    return dict(parameters=as_dict('P', p), count=int(sum(losses == 0.)), checks=checks,
                healthy_gain=ref[0, S['viability']], healthy_drift_90d=drift,
                healthy_retained=bool(end[0, S['locked']]), stable_c10_c12=stable,
                paired=orders, restart=pause, pulses=trials)


def main():
    search_result, winner = search()
    print('Optical passes', search_result['passed'], 'best', winner, flush=True)
    kd, off = anchor()
    lib = physics(off)
    with alternative(lib):
        original = parameters(('reference', None, 76., 48.))
        losses, _, _ = evaluate(original)
        missed = ['C'+str(i+1) for i in np.flatnonzero(losses)]
        assert missed == read('optical_bridge')['suite']['raw']['failed']
        baseline = dict(parameters=as_dict('P', original), count=int(sum(losses == 0.)),
                        failed=missed, restart=restart(original, .05), paired=paired(original, .05))
        candidate = confirm(winner, lib) if winner else None
    data = dict(tier=2, anchor=read('optical_bridge')['timepoint']['raw'],
                scope='One global occupancy equation, fixed raw punctum kinetics. Compatibility with internal benchmarks under a single-site idealization. No independent biological validation.',
                protocol=dict(
                    anchor_source='optical_bridge.timepoint.raw', kd_nM=kd, off_per_h=off,
                    start='locked.selected with fixed optical kd and off rate, all optional operators off',
                    search='Exploratory grid after pilot screens. Every grid point uses all twelve unaltered challenges at standard resolution.',
                    refinement='Repeat C10 timing and C12 stage, order and wash with halved and quartered steps. Healthy warm-up unchanged.',
                    orders={'7': ACTIONS[7], '4': ACTIONS[4]}, late_progress=.85,
                    stage_sample_h=.25, slot_h=24., wash_h=336., pulse_wash_h=PARTIAL[T],
                    pulse_delay_h=SEARCH_DELAY, pulse_last_wash_h=PARTIAL[-1],
                    pulse_order='Interrupted exposure, then same cumulative on-time compact. Same contact and parameters throughout.',
                    pulse_columns=['gain', 'occupancy', 'relative_syn', 'psd', 'tauD', 'glia',
                                   'outer', 'comp', 'progress', 'retained'],
                    electrical_columns=['early_AMPA_fC', 'peak_dendritic_EPSP_mV'],
                    electrical_rows=['baseline', 'interrupted', 'compact']),
                baseline=baseline, search=search_result, candidate=candidate)
    write('optical_search', data)
    budget()


if __name__ == '__main__':
    main()
