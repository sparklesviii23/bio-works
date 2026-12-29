"""[INFERRED BOUND] A sharp moment bound with arbitrary first-case selection."""

import numpy as np

from kinetics import BOUND, EARLY, SIM, C, K, U, observe, read, write

N, F, E = C.sum(), K.sum(), EARLY
R = sum(int(t["returned"]) for t in read("recurrence"))
Q = R - sum(int(t["recurrence"]) for t in read("recurrence"))


def upper_no_second(n, first, early, a, b):
    """[INFERRED BOUND] Max expected first cases without recurrence.

    Valid for b in [a,1] and any fixed nonnegative susceptibility law
    consistent with both first-event margins. Extremum in closure at
    infinite susceptibility and one finite value.
    """
    if not (0 < a <= b <= 1 and a < 1):
        raise ValueError("Need 0 < a < 1 and a <= b <= 1")
    s1, sa = 1 - first / n, 1 - early / n
    if np.any((s1 <= 0) | (sa < s1) | (sa > s1**a + 1e-12)):
        raise ValueError("Incompatible first-event margins")
    y0 = (s1 / sa) ** (1 / (1 - a))
    return n * s1 * y0 ** (b - 1) * (1 - y0)


def bootstrap(overlap, seed=1789):
    """[IN-SILICO SIMULATION] No assumptions about overlap of R-negative and E
    beyond the chosen empirical 2 x 2 completion among first cases.
    """
    table = np.array([overlap, E - overlap, Q - overlap, F - E - Q + overlap, N - F])
    if (table < 0).any():
        raise ValueError("impossible overlap")
    rng = np.random.default_rng(seed)
    both, e, q, _, none = rng.multinomial(N, table / N, 20000).T
    return N - none, e + both, q + both


def evaluate():
    out = []
    stress = []
    meas = U[0] @ observe()
    for clock, a in [
        ("equal", 3 / 19),
        ("mass", 1.5 / 17.5),
        ("effective_proxy", meas[:6].sum() / meas.sum()),
    ]:
        y0 = ((N - F) / (N - E)) ** (1 / (1 - a))
        for b in [a, 0.25, 0.5, 1.0]:
            max_no = upper_no_second(N, F, E, a, b)
            out.append(
                {
                    "label": BOUND,
                    "clock": clock,
                    "a": a,
                    "b": b,
                    "finite_survival": y0,
                    "limiting_high_risk_mass": 1 - (N - F) / (N * y0),
                    "max_first_without_second": max_no,
                    "min_if_all_return": (F - max_no) / F,
                    "min_selected": max(0, 1 - max_no / R),
                    "min_minus_recorded_count": Q - max_no,
                }
            )
            for overlap in [max(0, E + Q - F), round(E * Q / F), min(E, Q)]:
                first, early, quiet = bootstrap(overlap)
                gap = quiet - upper_no_second(N, first, early, a, b)
                q = np.quantile(gap, [0.025, 0.5, 0.975])
                stress.append(
                    {
                        "label": SIM,
                        "clock": clock,
                        "b": b,
                        "overlap": overlap,
                        "low": q[0],
                        "median": q[1],
                        "high": q[2],
                    }
                )
    write("repeat_bound", out)
    write("repeat_bound_resampling", stress)


if __name__ == "__main__":
    evaluate()
