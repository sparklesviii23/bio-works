"""[INFERRED BOUND] New repeat-exposure result and its failure conditions."""

import numpy as np
import pytest

from repeat_bound import E, F, N, Q, R, bootstrap, upper_no_second


def test_closure_and_selection():
    for a in [3 / 19, 1.5 / 17.5]:
        y = ((N - F) / (N - E)) ** (1 / (1 - a))
        m = (N - F) / y
        assert N - m * y**a == pytest.approx(E)
        assert N - m * y == pytest.approx(F)
        assert N - m > F - R
        for b in [a, 0.25, 0.9, 1]:
            assert m * (1 - y) * y**b == pytest.approx(upper_no_second(N, F, E, a, b))
    assert 1 - upper_no_second(N, F, E, 3 / 19, 1) / R == pytest.approx(0.3816863551)


def test_jensen_arbitrary_law():
    rng = np.random.default_rng(413)
    for _ in range(500):
        a = rng.uniform(0.02, 0.85)
        b = rng.uniform(a, 1)
        w = rng.dirichlet(np.ones(20))
        y = rng.uniform(0.001, 1, 20) ** 3
        first, early = 1 - w @ y, 1 - w @ (y**a)
        upper = upper_no_second(1, first, early, a, b)
        assert w @ ((1 - y) * y**b) <= upper + 1e-12
        select = rng.uniform(0, 1, 20)
        assert w @ (select * (1 - y) * y**b) <= upper + 1e-12


def test_invalid_ranges_and_completions():
    for a, b in [(0.5, 0.2), (0.5, 1.01), (0, 0.1), (1, 1)]:
        with pytest.raises(ValueError):
            upper_no_second(N, F, E, a, b)
    for x in [Q + 1, E + Q - F - 1]:
        with pytest.raises(ValueError):
            bootstrap(x)
    for x in [Q, E + Q - F]:
        first, early, quiet = bootstrap(x)
        assert np.all((early <= first) & (quiet <= first))
