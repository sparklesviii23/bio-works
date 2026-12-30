"""Independent checks for the within-person matched repeat experiment."""
from lab.matched import *
from lab.config import read_csv

def test_mixed_speeds_have_the_proved_margin_with_personal_phases():
    gen=rng(113127,1)
    h=np.geomspace(3.5,90,201)
    p=gen.normal(size=len(h))+1j*gen.normal(size=len(h))
    gain=LOW+gen.uniform(0,5,len(h))
    a=H(h,PERIOD)
    assert min(a.imag)>=BETA-1e-14
    r,actual=read((p,p),(p*gain*a,p*gain*a))
    assert np.allclose(r,abs(p)**2)
    assert np.allclose(actual,gain*r*a)
    bound=LAMBDA*LOW*r
    assert np.all(actual.imag>=2*bound-1e-13)
    assert np.all(actual.imag-LAMBDA*actual.real>=bound-1e-13)
    for k,target in enumerate((a,0,1)):
        z=read((p,p),(p*gain*target,p*gain*target))[1]
        assert np.all(scores(r,z).argmax(-1)==k)
        assert scores(r.mean(),z.mean()).argmax()==k

def test_correlated_errors_cancel_across_independent_repeats():
    p=.8+.23j
    y=.4+.52j
    # Average over independent signs. Same-repeat channels share the sign.
    values=[read((p+a,p+b),(y+1j*a,y+1j*b)) for a in [-1,1] for b in [-1,1]]
    assert np.allclose(np.mean(values,axis=0),[abs(p)**2,p.conjugate()*y])
    same=np.mean([(p+a).conjugate()*(y+1j*a) for a in [-1,1]])
    assert not np.isclose(same,p.conjugate()*y)

def test_repeat_falsifiers_and_confidence_family():
    data=read_csv('matched_repeats')
    assert len(data)==len(SCENES)*len(SIZES)*len(BANDS)
    assert all(int(x['N'])*int(x['groups'])==2097152 for x in data)
    bounds=[float(x['simultaneous_worst_lower']) for x in data if x['simultaneous_worst_lower']]
    assert len(bounds)==14 and min(bounds)>.95
    for x in data:
        if x['scenario'] in ('copy','exposure','no_modulation'):
            assert float(x['ac_accuracy'])==.5
        if x['scenario'] in ('exposure','no_modulation'):
            assert np.isclose(float(x['three_accuracy']),1/3)
        if x['scenario']=='no_modulation':assert float(x['weak_reference_fraction'])>.98
        if x['scenario'] in ('matched','staggered') and x['N']=='1024':
            assert float(x['three_accuracy'])>.95

def test_random_phase_with_linked_repeat_errors():
    # Keep one deterministic pair of disturbances. Assign both input signs.
    r=.18+.33j;y=.3+.05j
    e=np.array([.31+.23j,-.77-.22j])
    f=np.array([-.12j,.69+.13j])
    trials=[read(r+np.array([a,b])*e, y+np.array([a,b])*f) for a in [-1,1] for b in [-1,1]]
    assert np.allclose(np.mean(trials,axis=0),[abs(r)**2,r.conjugate()*y])
    fresh=read_csv('phase_confirmation')
    assert len(fresh)==21 and all(int(t['groups'])==4096 for t in fresh)
    repaired=[r for r in fresh if r['scenario']=='phase_randomized']
    assert min(float(r['simultaneous_worst_lower']) for r in repaired)>.95
    assert min(float(r['three_accuracy']) for r in repaired)>.98
    for t in fresh:
        if t['scenario']=='serial_bias':assert np.isclose(float(t['three_accuracy']),1/3)
        if t['scenario']=='phase_locked_lag':assert abs(float(t['ac_accuracy'])-.5)<.01
