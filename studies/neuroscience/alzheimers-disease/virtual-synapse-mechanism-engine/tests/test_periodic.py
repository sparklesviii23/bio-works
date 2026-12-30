"""Independent arithmetic and solver checks for the repeated-release challenge."""
import pytest
from src.periodic import freeze, simulate, replay, validate, STEP, RADII
from src.io import read


def test_periodic_packets_and_midpoint():
    state=freeze()
    for phase in (0.,.5):
        e=simulate(state,duration_s=.40,phase=phase)
        f=simulate(state,duration_s=.40,phase=phase,dt_ms=STEP/2)
        assert e['period_ms']==f['period_ms']
        assert e['offset_ms']==f['offset_ms']
        assert e['offset_ms']==pytest.approx(e['period_ms']*phase,abs=STEP/2+1.e-12)
        for obj in [e,f]:
            assert max(obj['residuals'].values())<1.e-10
            for window,t0,t1 in [('early',100.,200.),('late',200.,400.)]:
                q=obj[window]
                assert 0<q['ATP_min_mM']<=q['ATP_mM']<=q['ATP_max_mM']<3.
                assert q['commands']==sum(t0<=j*obj['period_ms']<t1 for j in range(10))
                assert q['packets']==sum(t0<=j*obj['packet_ms']+obj['offset_ms']<t1 for j in range(10))
                assert abs(q['hydro_mM_s']+q['dATP_mM_s']-q['synth_mM_s']-q['neck_mM_s']-q['ck_mM_s'])<1.e-10
                assert abs(q['dPCr_mM_s']+q['ck_mM_s'])<1.e-10
        assert e['late']['ATP_mM']==pytest.approx(f['late']['ATP_mM'],abs=1.e-4)


def test_periodic_original_ode():
    # The second pulse occurs after the 158.92 ms gap, with all gates carried.
    check=validate(freeze(),duration_s=.20)
    assert check['commands']==2 and check['packets']==1
    assert set(check['methods'])=={'BDF','Radau'}
    for d in check['methods'].values():
        assert d['ATP_error_mM']<5.e-5 and d['bulk_error_uM']<.01


def test_periodic_input_checks():
    with pytest.raises(ValueError):freeze(radius_nm=-2)
    s=freeze()
    for values in [dict(phase=1.),dict(dt_ms=.02),dict(dt_ms=0.),dict(duration_s=-1),
                   dict(release_hz=0.),dict(packet=-1.),dict(e_hz=500.)]:
        with pytest.raises((ValueError,ArithmeticError)):simulate(s,**values)


def test_periodic_compact_panel():
    data=read('periodic')
    assert data['max_drift']<1.e-10
    assert data['matched_slow']['passed']==4
    assert data['max_step_effect']['ATP_mM']<1.e-4
    for series in ['standard','refined','offset']:
        block=data[series]
        for window in ('early','late'):
            b=[block['cases'][str(r)+'_0'][window] for r in RADII]
            y=[block['cases'][str(r)+'_200'][window] for r in RADII]
            for i in b+y:
                a=i['ATP_mM']
                assert abs(i['dATP_mM_s']+i['dPCr_mM_s']+i['hydro_mM_s']-i['neck_mM_s']-i['synth_mM_s'])<1.e-10
                # Both Michaelis functions are concave. Means cannot exceed
                # their values at mean ATP. This checks averaging order.
                assert i['pump']<=a/(.21+a)+1.e-12
                assert i['flip']<=.5*(a/(.20+a)+a/(1.44+a))+1.e-12
            pump=[u['pump']/v['pump'] for u,v in zip(y,b)]
            flip=[u['flip']/v['flip'] for u,v in zip(y,b)]
            values=[a['ATP_mM'] for a in y]
            slope=abs((values[1]-values[0])/(values[3]-values[2]))
            q=block['scores'][window]
            assert q['pump_ratios']==pytest.approx(pump) and q['flip_ratios']==pytest.approx(flip)
            assert q['slope_ratio']==pytest.approx(slope)
            tests=(pump[0]<=.75,flip[0]<=.75,min(pump[2],flip[2])>=.90,slope>=2.)
            assert q['passed']==sum(tests) and q['all_pass']==all(tests)
            assert tests==(False,False,True,True)
    check=replay(duration_s=10.)
    for k in ('ATP_mM','pump','flip','hydro_mM_s','Ca_uM'):
        assert check['late'][k]==pytest.approx(data['standard']['cases']['19_200']['early'][k],abs=1.e-9)

