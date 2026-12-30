"""Input-specific falsification and regression checks for the fast pair."""
import numpy as np
from src.io import read
from src.spiking import POINT,trial,states,selected,DEND,PV,BRANCHES,dual

def test_count_reproducibility_and_ledger():
    arms,params=states(selected())
    assert params['gain']<.25 and params['ratio']>1.5
    results=read('spiking')
    for key in BRANCHES:
        baseline=trial(arms[key],*POINT)
        fine=trial(arms[key],*POINT,.00125)
        assert baseline['drift']<1.e-10 and fine['drift']<1.e-10
        assert baseline['counts']==fine['counts']==results['focal'][key]['counts']
        for field in ('exc','pv'):
            np.testing.assert_allclose(fine[field],results['focal'][key][field],rtol=0.,atol=1.e-8)

def test_drive_not_spontaneous():
    arms,_=states(selected())
    for k in ('healthy','exposed'):
        assert trial(arms[k],0.,0.)['counts']==[0,0]
    assert not dual([trial(arms[k],POINT[0],0.)['counts'][0] for k in ('healthy','exposed')])

def test_clamps_only_act_on_selected_drive():
    from src.engine import D
    arms,_=states(selected())
    for k,index in [('PV_sodium',[D['pv']]),('PV_inhibition',[len(D)]),
                    ('PV_both',[D['pv'],len(D)]),('no_extra',[D['sensitization']])]:
        drive,initial=arms[k]
        np.testing.assert_array_equal(initial,arms['exposed'][1])
        assert np.where(drive!=arms['exposed'][0])[0].tolist()==index

def test_fixed_and_jittered_inputs():
    q=read('spiking')
    assert len(q['grid'])==len(DEND)*len(PV)
    a=q['sensitivity']
    assert 0<a['jittered_dual']<a['reversal']<=a['eligible']
    assert q['metrics']['min_isi_ms']>10.
    assert q['metrics']['max_crossing_error_ms']<.003
    assert q['metrics']['adaptive_drift']<1.e-10
