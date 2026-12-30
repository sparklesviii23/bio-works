"""Reproducibility checks spanning the proof, empirical results and offline presentation."""
from lab.config import *
from lab.figures import PdfReader
from lab.stress import BASIC,RAPID
from PIL import Image
import re

def test_proof_inventory():
    ss=list((ROOT/'proof').glob('*.lean'))
    assert len(ss)==8
    q='\n'.join(f.read_text() for f in ss)
    assert len(re.findall(r'^theorem ',q,re.M))==113
    assert not re.search(r'\b(sorry|admit|axiom|unsafe|native_decide)\b',q)
    assert 'Verified 113 theorems' in (OUT/'lean.txt').read_text()

def test_required_design_speed_tables_and_finite_values():
    sizes={'requirements':3,'reference':10,'tolerance':6,'holdout':5,
           'noise_residual':64,'frozen_limits':18}
    for path,n in sizes.items():
        tab=read_csv(path)
        assert len(tab)==len(HS)*len(DESIGNS)*n
        for d in DESIGNS:
            for h in HS:
                assert sum(r['design']==d and float(r['h_days'])==h for r in tab)==n
    for name in ['reference','holdout','adversarial','noise_residual','channels','control_experiment']:
        for row in read_csv(name):
            for k,t in row.items():
                if 'accuracy' in k or 'auc' in k or 'recall' in k or 'power' in k:
                    assert 0<=float(t)<=1.00000000001

def test_no_exposed_counterfactual_truth_in_chart_arrays():
    with np.load(ROOT/'charts/charts.npz',allow_pickle=False) as z:
        assert str(z['label'])==LABEL
        assert list(z['mechanisms'])==list(CLASSES)
        assert z['rapid'].shape==(3,12000,12)
        for key in ['cdr','weekly','digital','rapid','p_tau217','GFAP','YWHAG_NPTX2','TMS_EEG_P30']:
            assert np.array_equal(np.isnan(z[key]),np.broadcast_to(~z[key+'_seen'],z[key].shape))
            assert np.any(np.isnan(z[key]))
        x=z['cdr']
        assert np.all((x[np.isfinite(x)]*2)%1==0)
        assert np.nanmin(x)>=0 and np.nanmax(x)<=18
        assert np.mean(z['pulse_days']==-999)>0
        assert np.quantile(z['CL_L_per_hour'],.95)>2*np.quantile(z['CL_L_per_hour'],.05)
        assert np.all(np.diff(z['digital_day'],axis=1)>0)
    assert all(t['label']==LABEL for t in read_csv('example',ROOT/'charts'))

def test_nominal_and_negative_controls():
    h=read_csv('holdout')
    for d in DESIGNS:
        a=[r for r in h if r['N']=='256' and r['design']==d]
        if d=='D4':
            assert min(float(r['blind_three_accuracy']) for r in a)>.95
        elif d=='D1':
            assert max(abs(float(r['blind_ac_accuracy'])-.5) for r in a)<.025
        else:assert max(float(r['blind_three_accuracy']) for r in a)<.55
    a=read_csv('adversarial')
    assert len(a)==(4*len(BASIC)+len(RAPID))*len(HS)
    for r in a:
        if r['design']!='D4':continue
        if r['scenario']=='input_only':assert abs(float(r['blind_three_accuracy'])-1/3)<.03
        if r['scenario'] in ('alias','input_only','unit_residual'):
            assert abs(float(r['blind_ac_accuracy'])-.5)<.055
    for row in read_csv('selection'):
        assert float(row['gain_early'])>float(row['gain_other'])
        if row['scenario']=='informative':assert float(row['skip_index_among_early'])==1

def test_disjoint_forward_and_held_confirmations():
    for name,n in [('confirmation',352),('confirmation_416',416)]:
        q=[r for r in read_csv(name) if r['rule']=='rank']
        assert len(q)==5
        assert all(int(r['N'])==n and int(r['groups_per_class'])==5120 for r in q)
        assert min(float(r['three_accuracy']) for r in q)>.98
        assert max(float(r['worst_false_declaration']) for r in q)<.05
        for r in q:
            assert float(r['mean_correct_declaration'])<=float(r['three_accuracy'])+1e-10
        bound=min(float(r['simultaneous_min_lower']) for r in q)
        assert bound>.95 if n==416 else .94<bound<.95
    base=[t for t in read_csv('independent_groups') if t['N']=='256']
    assert len(base)==5 and all(int(t['groups_per_class'])==1920 for t in base)
    assert all(float(t['blind_three_accuracy'])>.95 for t in base)
    assert len(read_csv('frozen_accuracy'))>1500

def test_presentation_integrity():
    checks=read_json('browser_verification')
    assert checks['max_abs_error']<1.e-6 and checks['non_file_requests']==0
    assert checks['ordered_replays']==28 and checks['drift_replays']==40 and checks['digital_controls']==300
    assert checks['schedules']==34 and checks['scenario_combinations']==413
    atlas=PdfReader(ROOT/'figures/atlas.pdf')
    assert len(atlas.pages)==18
    for p in atlas.pages:assert LABEL in p.extract_text()
    assert len(list((ROOT/'figures').glob('*.png')))==18
    for path in (ROOT/'figures').glob('*.png'):
        with Image.open(path) as im:assert im.width>=2400 and im.height>1500
    html=(ROOT/'explore.html').read_text(encoding='utf-8')
    assert html.count(LABEL)>=5
    assert not re.search(r'https?://|<script[^>]+src=|fetch\(|WebSocket\(',html)
    assert len(read_csv('evidence',ROOT/'evidence'))==23

def test_compact_rank_confirmation_and_negative_controls():
    r=read_csv('compact_confirmation')
    assert len(r)==10
    for t in r:
        assert float(t['simultaneous_min_lower'])>.95
        assert int(t['groups_per_class'])*int(t['N'])==1310720
        assert float(t['worst_false_declaration'])<.05
        assert float(t['three_accuracy'])>.98
    grid=read_csv('compact_grid')
    for rule,first in [('full',96),('four',224)]:
        sizes=sorted({int(t['N']) for t in grid})
        firstpass=next(n for n in sizes if min(float(t['three_power']) for t in grid
                       if t['rule']==rule and int(t['N'])==n)>.95)
        assert firstpass==first
    for t in read_csv('compact_stress'):
        if t['scenario']=='input_only':
            assert np.isclose(float(t['three_accuracy']),1/3)
        if t['scenario'] in ('input_only','alias'):
            assert np.isclose(float(t['ac_accuracy']),.5)
    assert len(read_csv('compact_boundaries'))==240

def test_sign_certificate_covers_only_eligible_profiles():
    for t in read_csv('paired_signs'):
        assert int(t['eligible'])<=int(t['n'])==12000
        assert 0<float(t['sufficient_bound_both_signs'])<=float(t['exact_latent_both_signs'])
        assert float(t['group_A'])<0<float(t['group_C']) and abs(float(t['group_B']))<.02
    r=read_csv('timing_window')
    assert len(r)==70
    ok=[float(t['post_time']) for t in r if t['h_days']=='3.5' and float(t['A'])<0<float(t['C'])]
    assert ok==[1.5,2.5,3.5,4.5,5.5]

def test_distinct_recalibration_cohort():
    data=read_csv('recalibrated')
    assert len(data)==165
    states={q['scenario'] for q in data}
    assert {'reference','sensor3','input_only','alias'}.issubset(states)
    rows=[r for r in data if r['N']=='256' and r['scenario']=='sensor3']
    assert min(float(r['informed_three_accuracy']) for r in rows)>min(float(r['frozen_three_accuracy']) for r in rows)
    assert all(int(r['N'])*int(r['groups_per_class'])==131072 for r in data)

