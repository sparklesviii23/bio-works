"""Adversarial tests for equilibrium, gradient direction and ledger tripwires."""
import numpy as np
import pytest
from audit import dynamics as a
from src import engine, fast
from src.native import library,ptr
from src.schema import F,S


@pytest.mark.parametrize('bulk',[.01,.07,.35,1.])
def test_shaft_is_a_passive_diffusive_reservoir(bulk):
    # Equal and opposite changes alone would pass for anti-diffusion.
    x = fast.initial(bulk=bulk)
    state = fast.drive()
    y = np.empty_like(x)
    library().fast_rhs(ptr(x),ptr(state),ptr(y))
    assert np.sign(y[F['caShaft']]) == np.sign(bulk-.07)
    expected = 350*np.pi*(.05**2)/(.5*1000)*(bulk-.07)
    assert y[F['caShaft']] == pytest.approx(expected,abs=1e-14)


def test_balance_detector_catches_open_calcium_and_charge():
    delta = np.zeros(len(F))
    delta[F['caBath']] = 1.e-6
    drift = a.ledgers(delta,.1)
    assert drift['calcium'] > a.LIMIT
    assert drift['ionic'] > a.LIMIT
    assert drift['sodium'] == 0


@pytest.mark.parametrize('name',['syn','inner','pcr','tauP','ATPproof','locked'])
def test_slow_ledgers_reject_leaks(name):
    y = engine.fresh(engine.contact()[None,:])
    a.slow_balances(y)
    y[0,S[name]] += 1e-7
    with pytest.raises(ArithmeticError):
        a.slow_balances(y)


def test_si_and_off_path():
    assert a.dimensions()['max_relative_error']<1e-13
    assert a.off_path()['max_flux_error']<a.LIMIT

