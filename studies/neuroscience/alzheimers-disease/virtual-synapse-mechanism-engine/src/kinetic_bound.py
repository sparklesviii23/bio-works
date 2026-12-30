"""Tier 2. Conservative first-day bounds for the selected discrete slice.

The signed removal clock uses the lipid, tag and actin values at the END
of each step. An integral without this detail can overstate protection.
This module distinguishes three objects.

* An exact algebraic speed limit independent of the mesh.
* An integer enclosure for any partition with steps <= 0.05 h, including
  the linear absorption timestamp inside a step. See enclose().
* A floating-point comparison on successively halved uniform grids and
  direct checks against the coupled solver.

Certificates refer to the real-arithmetic equations with the supplied
initial-state intervals. They are not enclosures of the initial warm-up,
the compiled floating-point program, or an organism.
"""
from fractions import Fraction as F
from math import ceil, floor, factorial
from collections import deque
import numpy as np
from .engine import S, M, P, contact, neighbors, controls, run, series
from .locked import selected
from .io import write, budget

HOURS = 24
STEPS = (.05, .025, .0125)
DOSES = (0., 5., 50., 200.)
SCR = F(2097, 10000)                    # 0.0017 + 0.185 + 0.023, per hour
T_TAG, T_EAT = 16, 48                   # hours
SIGMA = F(27, 100)
EPS = F(1, 10**12)                       # normalized pool uncertainty
Q = 10**15                               # integer units per normalized pool
DISPLAY = 10**9


def check_model(p):
    """This comparison uses the specified selected kinetics, without extras."""
    expected = dict(eatHours=T_EAT, tagHours=T_TAG, scramble=1., flip=1.,
                    shield=float(SIGMA), isoformA=.5, coop=0., proof=0.,
                    transducer=0., valve=0., tether=0., shear=0.)
    if any(p[P[k]] != v for k, v in expected.items()):
        raise ValueError('The comparison constants must be rederived for these kinetics')


def ceildiv(x, y):
    return -((-x)//y)


def decimal_lower(num, den=Q):
    """Round down to a decimal with nine places before formatting."""
    return ((num*DISPLAY)//den)/DISPLAY


def exp_floor(x):
    """Floor Q times a rational lower bound on exp(-x) by Taylor remainder."""
    assert isinstance(x, F) and 0 <= x <= 1
    lower = sum((-x)**j/factorial(j) for j in range(6))
    return floor(lower*Q)


def increasing_hill(p, k):
    return ceildiv(Q*p, p+k)


def tag_ceiling(p):
    return ceildiv(Q*p*p, p*p+(115*Q//1000)**2)


def drive_ceiling(p, c, actin, defense):
    """Upper p, c and lower actin, defense. Inputs and result in Q units."""
    h, g = increasing_hill(p, 18*Q//100), increasing_hill(p, 85*Q//1000)
    pro = ceildiv((74*c+26*h)*g, 100*Q)
    brake = (27*defense*(52*Q+48*actin))//(10000*Q)
    return pro-brake


def outward_inputs(state, morphology):
    """One-sided rounding of the observed simulation starting point."""
    exact = lambda v: F.from_float(float(v))
    s = lambda k: exact(state[S[k]])
    assert s('lost') == 0 and s('progress') == 0
    assert 0 <= s('outer') <= F(1, 2) and 0 <= s('comp') <= 1
    assert min(s('inner'), s('actin'), s('monomer')) >= 0
    assert abs(s('inner')+s('outer')-1) <= EPS
    assert abs(s('actin')+s('monomer')-1) <= EPS
    return (ceil(Q*s('outer')), ceil(Q*s('comp')), floor(Q*s('actin')),
            floor(Q*exact(morphology[M['defense']])))


def coarse(initial):
    """Every mesh. P never exceeds half its pool, c is a convex update."""
    p0, c0, _, defense = initial
    pcap = ceil((1+EPS)*Q/2)
    assert p0 <= pcap
    bound = drive_ceiling(pcap, max(c0, tag_ceiling(pcap)), 0, defense)
    assert 0 < bound < Q
    # Positive constant velocity dominates every reflected path.
    return dict(max_drive_Q=bound,
                necessary_z=decimal_lower(Q*T_EAT-HOURS*bound, Q*T_EAT),
                no_loss_before_h=decimal_lower(Q*T_EAT, bound))


def rates(atp, mesh):
    """Steady targets and lower exponential factors, in Q units.

    With ATP >= a mM every inward rate is >= f, and F-actin synthesis
    rate >= g. For a=0 only nonnegativity is used.
    """
    assert isinstance(atp, F) and atp >= 0
    f = F(27, 100)*(atp/(atp+F(1, 5))+atp/(atp+F(36, 25)))
    g = F(1, 8)*atp/(atp+F(1, 4))
    return (ceil(Q*(1+EPS)*SCR/(2*SCR+f)), floor(Q*(1-EPS)*g/(g+F(1, 4))),
            exp_floor(mesh*(2*SCR+f)), exp_floor(mesh*(g+F(1, 4))),
            exp_floor(mesh/T_TAG))


def enclose(initial, atp=F(0), mesh=F(1, 40), cap=F(1, 20)):
    """Integer enclosure for all step sequences with 0 < dt <= cap.

    Let t_j=j*mesh and k=cap/mesh. Extend each exact frozen-rate update
    continuously inside its step. Scalar comparison gives P(t_j) <= U_j
    and actin(t_j) >= A_j, with U increasing and A decreasing. In a mesh
    bin ending at t_j the original step can read as far ahead as t_(j+k).
    Its tag target is bounded by H2(U_(j+k)). Therefore the upper tag
    recursion C_j can freeze this target for the entire bin. We take
    max(C_(j-1), target) so the tag envelope never decreases.

    Progress also uses the end of the original step, so its drive in bin
    j is bounded by drive(U_(j+k), C_(j+k), A_(j+k)). This is a SECOND
    look-ahead, requiring U_(j+2k) for the tag. All look-aheads apply to
    upper comparison curves alone. No future source data are required.
    Floors in the zero-reflected walk cannot invalidate this pointwise
    domination. In particular partial bins before an interpolated crossing
    are covered. cap=0 is a separate aligned uniform mesh case only.
    """
    assert mesh > 0 and cap >= 0 and (cap/mesh).denominator == 1
    assert (HOURS/mesh).denominator == 1
    k = int(cap/mesh)
    peq, aeq, ep, ea, ec = rates(atp, mesh)
    u, c, a, defense = initial
    assert u <= peq and a >= aeq and defense >= 0
    assert 0 <= ep <= Q and 0 <= ea <= Q and 0 <= ec <= Q
    future = deque()
    for _ in range(k):
        u = peq-((peq-u)*ep)//Q
        future.append(u)
    # After the first k tag steps we know the required endpoint ceiling.
    signed = peak = reflected = drawup = 0
    first_day = None
    n_day = int(HOURS/mesh)
    for j in range(1, int(300/mesh)+k+1):
        u = peq-((peq-u)*ep)//Q
        future.append(u)
        target = max(c, tag_ceiling(u))
        c = target-((target-c)*ec)//Q
        a = aeq+((a-aeq)*ea)//Q
        p = future.popleft()
        if j <= k:
            continue
        i = j-k
        speed = drive_ceiling(p, c, a, defense)
        inc = ceildiv(speed*mesh.numerator, T_EAT*mesh.denominator)
        signed += inc
        peak = max(peak, signed)
        before = reflected
        reflected = max(0, reflected+inc)
        drawup = max(drawup, reflected)
        if i == n_day:
            assert drawup < Q
            first_day = dict(peak_Q=peak, drawup_Q=drawup,
                             necessary_z=decimal_lower(Q-peak))
        if reflected >= Q:
            assert first_day is not None and inc > 0
            # The first time an upper walk reaches one, rounded DOWN.
            numer = ((i-1)*inc+Q-before)*mesh.numerator
            denom = inc*mesh.denominator
            return dict(**first_day, no_loss_before_h=decimal_lower(numer, denom),
                        crossing_bin=i, prior_Q=before, crossing_increment_Q=inc)
    raise ArithmeticError('No crossing of the upper comparison within the scan')


def signed_paths(drive, step):
    """Trapezoids would be wrong here. Each bin uses the post-update drive."""
    increments = drive*step/T_EAT
    s = np.vstack([np.zeros((1, drive.shape[1])), np.cumsum(increments, axis=0)])
    return s, s-np.minimum.accumulate(s, axis=0)


def uniform(initial, morph, step):
    """Floating-point comparison using exact frozen-rate formulas."""
    times = (np.arange(round(160/step))+1)[:, None]*step
    n = round(HOURS/step)
    outer = .5-(.5-initial[:, S['outer']])*np.exp(-2*float(SCR)*times)
    target = outer**2/(outer**2+.115**2)
    # Closed weighted sum of the endpoint-driven tag recurrence.
    inc = -np.expm1(-step/T_TAG)
    comp = (initial[:, S['comp']]+inc*np.cumsum(
        np.exp(times/T_TAG)*target, axis=0))*np.exp(-times/T_TAG)
    actin = initial[:, S['actin']]*np.exp(-.25*times)
    pro = (.74*comp+.26*outer/(outer+.18))*outer/(outer+.085)
    floor = float(SIGMA)*morph[:, M['defense']]
    drive = pro-floor*(.52+.48*actin)
    out = {}
    for key, d in [('constant_brake_floor', pro-.52*floor), ('actin', drive)]:
        s, r = signed_paths(d, step)
        idx = np.arange(len(initial))
        hit = np.argmax(r >= 1., axis=0)
        assert np.min(hit) > n
        before = r[hit-1, idx]
        when = (hit-1+(1.-before)/(r[hit, idx]-before))*step
        out[key] = dict(necessary_z=1.-s[:n+1].max(axis=0),
                        peak_zero_start=r[:n+1].max(axis=0),
                        no_loss_before_h=when)
    return out, dict(outer=outer[:n], comp=comp[:n], actin=actin[:n], drive=drive[:n])


def compare_traces(initial, morph, p, step, envelope):
    """Check all per-contact, per-step inequalities on four publicized loads."""
    times = step*(np.arange(round(HOURS/step))+1)
    out = []
    for load in DOSES:
        states = series(morph, controls(load), p, times, initial, step)
        assert not states[:, :, S['lost']].any()
        v = lambda name: states[:, :, S[name]]
        gaps = [np.min((v(key)-e) if key == 'actin' else (e-v(key)))
                for key, e in envelope.items()]
        assert min(gaps) >= -1.e-10
        s, r = signed_paths(v('drive'), step)
        err = np.max(np.abs(v('progress')-r[1:]))
        assert err < 1.e-10
        # The drive path is fixed here. For a group, changing one starting
        # progress can affect its neighbors after a first removal.
        out.append(dict(load_nM=load, minimum_ATP_mM=v('atp').min(), min_gaps=gaps,
                        max_progress_error=err, max_zero_progress=r.max(),
                        first_loss_necessary_z=1.-s.max()))
    return out


def bounds_for(morph, p):
    check_model(p)
    initial = run(morph, p=p, hours=0)
    inputs = [outward_inputs(x, m) for x, m in zip(initial, morph)]
    certs = dict(arbitrary_steps=[coarse(v) for v in inputs],
                 variable=[enclose(v) for v in inputs],
                 uniform=[enclose(v, cap=F(0)) for v in inputs],
                 conditional_ATP=[enclose(v, atp=F(1, 2)) for v in inputs])
    summary = {k:dict(necessary_z=min(v['necessary_z'] for v in rows),
                      no_loss_before_h=min(v['no_loss_before_h'] for v in rows))
               for k, rows in certs.items()}
    uniform_runs = []
    for step in STEPS:
        curves, envelope = uniform(initial, morph, step)
        traces = compare_traces(initial, morph, p, step, envelope)
        uniform_runs.append(dict(step_h=step, traces=traces,
            **{name:{field:float(x.max() if field=='peak_zero_start' else x.min())
                     for field,x in values.items()} for name,values in curves.items()}))
        for key in ['no_loss_before_h', 'necessary_z']:
            num = curves['actin'][key]
            if step == .025:
                certified = np.array([c[key] for c in certs['uniform']])
                assert np.all(certified <= num+1.e-11) and np.max(num-certified) < 1.e-7
            assert np.all([c[key] for c in certs['variable']] <= num+1.e-11)
        assert all(t['minimum_ATP_mM'] >= .5 for t in traces)
        assert all(t['first_loss_necessary_z'] >= summary['conditional_ATP']['necessary_z']
                   for t in traces)
    return dict(count=len(inputs), initial_Q=list(map(list, inputs)), certified=certs, summary=summary,
                numerical=uniform_runs)


def evaluate():
    p = selected()
    return dict(tier=2, hours=HOURS, selected_no_operators=True, steps_h=list(STEPS),
        constants=dict(max_scramble_per_h=float(SCR), shield=float(SIGMA),
                       eat_h=T_EAT, tag_h=T_TAG, pool_tolerance=float(EPS), scale_Q=Q,
                       mesh_h=.025, variable_cap_h=.05, conditional_floor_mM=.5),
        initial_fields=['upper_outer','upper_comp','lower_actin','lower_defense'],
        gap_fields=['outer','comp','actin','drive'],
        index='reference first, neighbors follow the order of engine.neighbors()',
        condition='Nonnegative physical inputs and ATP, ordinary bounded interventions. No optional operators.',
        certificate='Real discrete equations conditional on supplied starts. Integer fields use scale_Q. Displayed lower limits truncated to nine decimal places.',
        meaning='necessary_z is a lower bound on starting progress for loss by 24 h. no_loss_before_h is a lower time bound from zero progress. Neither is sufficient for loss.',
        partitions='arbitrary_steps has no cap. variable and conditional_ATP require dt <= variable_cap_h. uniform requires dt = mesh_h.',
        ATP_condition='conditional_ATP requires the floor throughout the claim horizon up to the loss event. Solver traces check this only to 24 h for the listed inputs.',
        numerical_scope='Floating comparisons use unit-normalized pools. Coupled checks use zero initial progress. First loss refers to the first in the group.',
        reference=bounds_for(contact()[None], p), neighbors=bounds_for(neighbors(), p))


def main():
    result = evaluate()
    for name in ['reference', 'neighbors']:
        print(name, result[name]['summary'])
    write('kinetic_bound', result)
    budget()


if __name__ == '__main__':
    main()
