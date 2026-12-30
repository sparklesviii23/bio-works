"""Independent dimensional, differential, refinement and homeostasis checks."""
import math
import numpy as np
import pytest
from src.engine import *
from src import units as v
from src.verify_physics import fast_checks,healthy,pool_errors,refinement

def test_units_and_absolute_scales():
    q=v.checks()
    assert q['ohmic_current_pA']==q['capacitive_current_pA']==1.
    assert math.isclose(q['ATP_amount_to_particles'],602214.076,rel_tol=1.e-12)
    assert math.isclose(q['flux_charge_to_uM_um3'],10.36426965626,rel_tol=1.e-9)
    assert math.isclose(q['megohm_conductance_to_nS'],1000.)
    assert math.isclose((v.mM/v.uM).ratio(v.one),1.e3)
    assert (v.mM*v.um**3/v.s).ratio(v.uM*v.um**3/v.ms)==pytest.approx(1.)
    with pytest.raises(ValueError): (v.pA*v.ms).ratio(v.uM)
    neck=v.geometry()
    assert neck['neck_R_MOhm']==pytest.approx(95.49297,abs=1.e-4)
    assert neck['molecules_per_s_per_mM']==pytest.approx(946000.,rel=.001)
    assert neck['exchange_per_s']==pytest.approx(5*math.pi)
    with pytest.raises(ValueError):v.geometry(length_um=0.)

def test_fast_current_basis_and_ion_stoichiometry():
    # Evaluate arbitrary off-trajectory states. Check ionic charge directly,
    # including NCX stoichiometry, PMCA exchange and the neck opposite sign.
    rng=np.random.default_rng(8145)
    for _ in range(50):
        d=fast.drive(load=rng.random(),pulse=rng.random()*19.,glia=rng.random())
        x=fast.initial()
        x[[F[k] for k in ('vh','vd','vp')]]=rng.uniform(-78.,38.,3)
        x[[F[k] for k in ('opA','opN','opX','inhib','excite')]]=rng.uniform(size=5)
        x[F['bulk']]=rng.uniform(.02,5)
        dy=np.zeros_like(x)
        library().fast_rhs(ptr(x),ptr(d),ptr(dy))
        j=lambda name:dy[F[name]]
        assert abs(j('glu')+j('ann')+j('cleared'))<1.e-12
        h=v.geometry(volume_um3=d[D['volume']])['head_pF']
        ionic=(j('naNet')+j('kNet')+j('hNet')-j('clNet')-2*j('caBath'))/v.QUM
        assert abs(h*j('vh')+j('qneck')-ionic)<1.e-10
        assert abs(120*j('vd')+j('qdend')-j('qneck'))<1.e-10
        assert abs(45*j('vp')+j('qpv'))<1.e-10
        assert j('astroNa')==3*j('astroHydro')
        assert abs(j('atp')+j('adp'))+abs(j('pcr')+j('cr'))<1.e-14
        assert abs(j('bulk')*.985*21+j('nano')*.015*12+j('er')*.03*6+
                   j('mam')*.015*10+j('matrix')*.075*120+(j('caBath')+j('caShaft'))/d[D['volume']])<1.e-10

def test_bdf_and_radau_tolerance_and_step():
    runs,ap=fast_checks()
    assert len({k['method'] for k in runs})==2
    assert max(r['max_drift'] for r in runs)<1.e-10
    assert min(r['peak_pv_mV'] for r in runs)>0
    assert min(r['peak_head_mV'] for r in runs)>0
    assert 12.<ap['time_to_e_ms']<20.
    assert max(q['errors']['calcium_uM'] for q in runs)<1.e-4

def test_conserved_membrane_and_energy_over_exposure_and_return():
    m=neighbors()
    p=defaults()
    x=run(m,hours=0)
    for level in [20.,0.,200.,0.]:
        y=series(m,controls(level),p,np.arange(1.,193.),x)
        assert max(pool_errors(y).values())<1.e-10
        assert np.min(np.diff(y[:,:,S['lost']],axis=0))>=0.
        assert np.max(abs(y[:,:,S['balance']]))<1.e-10
        assert np.max(abs(y[:,:,S['viability']]*y[:,:,S['lost']]))==0.
        x=y[-1]
    assert x[:,S['lost']].sum()>0

def test_healthy_induction_and_recovery():
    d=healthy()
    assert d['months']['max_absolute_function_drift']<.002
    assert d['LTP']['ratio_half_hour']>1.1>d['LTD']['ratio_half_hour']
    assert d['LTD']['ratio_half_hour']<.96

def test_step_refinement():
    q,err=refinement()
    assert abs(q[-1]['gain_20min']-q[-2]['gain_20min'])<.002
    assert abs(q[-1]['absorption_h']-q[-2]['absorption_h'])<.02
    assert max(err.values())<1.e-10

def test_input_validation():
    with pytest.raises(ValueError):controls(clearance=1.1)
    with pytest.raises(ValueError):controls(shaft=4)
    with pytest.raises(ValueError):run(u=controls(tauSupply=0.),initial=fresh(contact()[None,:]))


def test_all_passive_neck_transfers_are_downhill():
    for bulk,a,na in [(.02,.85,7.),(.07,2.,12.),(.55,2.7,30.)]:
        d=fast.drive()
        x=fast.initial(atp=a,bulk=bulk)
        x[F['na']]=na
        dx=np.empty_like(x)
        library().fast_rhs(ptr(x),ptr(d),ptr(dx))
        # caShaft is positive for transfer OUT of the head. The ATP and
        # sodium ledgers are positive for transfer INTO the head.
        assert np.sign(dx[F['caShaft']])==np.sign(bulk-.07)
        assert np.sign(dx[F['naNeck']])==np.sign(12.-na)
        assert np.sign(dx[F['exchange']])==np.sign(2.-a)


def test_unsampled_event_segment_still_advances():
    from src.fast import trajectory
    import numpy as np
    # Neither coarse observation falls inside the imposed pulse.
    coarse,x=trajectory(duration=20.,sample=20.,tol=1.e-8)
    fine,y=trajectory(duration=20.,sample=.025,tol=1.e-8)
    assert np.array_equal(coarse,fine[[0,-1]])
    assert np.max(abs(x-y[[0,-1]]))<1.e-12

