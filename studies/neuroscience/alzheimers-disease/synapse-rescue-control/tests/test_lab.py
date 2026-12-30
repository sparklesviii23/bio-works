"""[SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]"""
import csv
import gzip
import hashlib
from pathlib import Path
import numpy as np
import pytest
from scipy.stats import binomtest
from model import *
import design as d
import early
import cohorts as co


def rows(name):
    with (RESULTS/f'{name}.csv').open() as f:
        return list(csv.DictReader(f))


@pytest.mark.parametrize('k,f',[(0,0),(.02,0),(0,.2),(.01,.08),(.01,.081)])
def test_flux_limits(k,f):
    x=lipid(.2,k,f,10000)
    assert 0<=x<=.5
    assert (x<.1-1.e-10)==(.8*k<.1*f-1.e-10)
    if k==f==0:
        assert x==.2
    assert np.isclose(lipid(lipid(.25,k,f,3),k,f,4),lipid(.25,k,f,7))


def test_alias_and_inverse():
    for k,f in [(.02,.12),(.04,.24)]:
        assert k/(2*k+f)==.125
        assert np.allclose(invert(k*.90-f*.05,k*.40-f*.30),(k,f))
    with pytest.raises(ValueError):
        invert(0,0,.1,.1)


def test_control_equivalence():
    a,c,s=np.random.default_rng(763).random((3,20000))
    lo,tag,hi=interval(a,c)
    assert np.array_equal(window(a,c,s)['fraction']>0,(s>lo)&(s>tag)&(s<hi))
    assert np.isclose(interval(.8,.65)[2],219/380)
    assert np.isclose(window(.8,.65,.55)['fraction'],.279625)
    assert window(.8,.65,1.)['fraction']==0


@pytest.mark.parametrize('f',[1,2,3])
@pytest.mark.parametrize('start',[5,8])
def test_paths(f,start):
    r=list(micro(f,start=start))
    assert r[start+4]['PS']>.1 and r[start+4]['E']<.35
    assert all(0<=v['PS']<=.5 and 0<v['ATP']<=1 and 0<=v['E']<=1 for v in r)
    assert np.all(np.diff([v['survival'] for v in r])<=0)
    assert (r[-1]['E']>.6)==(f==1)
    assert (r[-1]['H']>.6)==(f==2)
    assert (max(v['X'] for v in r)<.60)==(start==5)
    assert (r[-1]['PS']<.1)==(f==1)


def test_slow_probe():
    fast,slow=[list(micro(slow=x,visits=[48]))[0] for x in (False,True)]
    assert slow['probe']>.10>slow['PS']
    assert np.isclose(slow['probe']-slow['ref'],slow['PS'])
    assert slow['survival']>fast['survival']


def test_blockade_and_leak():
    def state(**kw):return next(micro(visits=[48],**kw))
    opts=dict(a=0,c=0,s=0,wash=56)
    untreated,block=state(**opts),state(**opts,b=1)
    for k in ('H','X','tau','survival'):
        assert block[k]>untreated[k]
    assert state(leak=.035)['PS']>.10
    assert state(trem2=0)['survival']>state()['survival']


def test_trio():
    t=json.loads((RESULTS/'trio.json').read_text())
    assert len(t)==3 and all(x['tag']==TAG for x in t)
    for i in [1,2]:
        assert t[0]['rows'][:29]==t[i]['rows'][:29]
        assert t[0]['rows'][-1]!=t[i]['rows'][-1]


def test_numerics():
    for t in (5,8):
        coarse=list(micro(start=t,dt=.25))
        fine=list(micro(start=t,dt=.125))
        for k in ('PS','H','E','X'):
            assert max(abs(p[k]-q[k]) for p,q in zip(coarse,fine))<.035


@pytest.mark.parametrize('bank',co.BANKS)
def test_archive(bank):
    file=ROOT/'charts'/(bank+'.json')
    assert hashlib.sha256(file.read_bytes()).hexdigest()==co.FROZEN[bank]
    catalog=json.loads(file.read_text())
    assert catalog['tag']==TAG
    for i in (0,catalog['sites']-1):
        chart=co.read(bank,i)
        assert chart['id']==i+1 and chart['tag']==TAG and len(chart['rows'])==len(TIMES)
        assert all((r['evoked'] is None)==(r['visible']==0) for r in chart['rows'])
        assert np.all(np.diff([r['visible'] for r in chart['rows']])<=0)
    assert sum(b['tagged8'] for b in catalog['blocks'])==catalog['sites']


@pytest.mark.parametrize('bank',co.BANKS)
def test_compressed(bank):
    with np.load(ROOT/'charts'/(bank+'.npz')) as data:
        assert data['observations'].shape==(co.BANKS[bank][1]*2400,14,8)
        assert str(data['tag'])==TAG
        assert np.array_equal(data['observations'][:2400],co.generate(bank,0)[0][:,:,:8].astype('<f2'),equal_nan=True)


def test_blind_examples():
    r=json.loads((ROOT/'example.json').read_text())
    assert len(r)==len({(a['fate'],a['twin'],a['slow'],a['noisy'],a['rows'][-1]['visible']) for a in r})==48


def test_sign():
    assert d.SIGN[4,4]>.05 and d.SIGN[5,5]<.05
    for n in range(1,25):
        for x in (1,n//2,n):
            assert np.isclose(d.SIGN[n,x],binomtest(x,n,alternative='greater').pvalue)
    assert all(float(r['sign_rejection'])<.05 for r in rows('null'))


def test_realized_power():
    for name in ('confirmation','replication','early_confirmation','early_replication'):
        data=rows(name)
        assert len(data)==8
        for row in data:
            n=int(row['reps'])
            assert int(row['donors'])*int(row['per_donor'])==int(row['total'])
            assert float(row['lower'])>=.95
            assert np.isclose(float(row['lower']),d.lower(int(row['correct']),n))
            assert np.isclose(sum(float(row[k]) for k in ('power','abstain','wrong_trial')),1)
            assert float(row['coverage'])<.5
    assert min(float(r['lower_all32']) for r in rows('joint_bounds'))>=.95
    assert float(d.lower(0,100))==0


def test_grid():
    with gzip.open(RESULTS/'grid.csv.gz','rt') as f:
        grid=list(csv.DictReader(f))
    assert len(grid)==len(d.TIMING)*len(d.DONORS)*len(d.SIZES)*3
    for g,budget in [(grid,192),(rows('early_grid'),168)]:
        assert min(int(r['total']) for r in g if float(r['lower'])>=.95)==budget
    assert all(float(r['lower'])<.95 for r in rows('early_challenges'))


def test_stress():
    a={(r['protocol'],r['stress']):r for r in rows('ablation')}
    assert float(a['Flux','Slow']['power'])<.5
    assert float(a['No sham','Bursts']['power'])<.5
    assert float(a['Full','Combined']['power'])>.95
    assert float(a['Static','Clean']['fate_power'])<.5
    assert float(a['Reference','Clean']['fate_power'])>.9
    assert float(a['Reference','Clean']['power'])==0


def test_wrong_or_inconclusive_is_failure():
    y=np.tile(np.array([1,2,3,1]),(2,6,1))
    p=y.copy()
    p[0,0,1]=1
    p[1,:,2]=0
    z=np.zeros_like(y)
    assays=[np.full((2,6),v) for v in [.02,.12,.12]]
    check=lambda labels:d.score([(y,labels),(y,z)],assays,False,'Full',[6],[4])
    assert check(y)['correct'].item()==2
    assert check(p)['correct'].item()==0
    assert check(p)['abstain'].item()==.5
    assert check(p)['wrong_trial'].item()==.5


def test_browser_and_artifact_inventory():
    r=json.loads((RESULTS/'browser.json').read_text())
    assert r['external_requests']==0 and r['max_abs_error']<1e-6 and r['configurations']>=13
    assert r['individual_records_checked']==48
    assert 'https://' not in (ROOT/'explore.html').read_text()
    assert len(list((ROOT/'figures').glob('*.png')))==6
    assert (ROOT/'figures'/'atlas.pdf').read_bytes()[:4]==b'%PDF'
    assert 'Zero warnings' in (RESULTS/'lean.txt').read_text()


def test_refinement():
    estimates=rows('refinement')
    assert len(estimates)==4
    assert min(float(r['power']) for r in estimates)<.95
    choices=rows('robust_grid')
    assert len(choices)==320
    assert min((int(r['total']),int(r['donors'])) for r in choices if float(r['lower'])>=.95)==(176,22)
    for name in ['robust_confirmation','robust_replication']:
        cells=rows(name)
        assert len(cells)==32
        assert len({(r['dt'],r['mechanism'],r['stress']) for r in cells})==32
        for r in cells:
            assert int(r['total'])==176 and int(r['reps'])==6000
            assert np.isclose(float(r['lower64']),d.lower(int(r['correct']),6000,64))
            assert float(r['lower64'])>=.95
            assert .30<float(r['coverage'])<.46
    assert all(float(r['lower'])<.95 for r in rows('robust_challenges'))


def test_transients():
    for t in (4,5,6,8,12):
        grid=[r for r in rows('transient') if int(r['start'])==t]
        assert len(grid)==4
        fits=all(float(r['min_PS'])>=.1 and float(r['max_E'])<.35 and float(r['peak_X'])<.6 for r in grid)
        assert fits==(t==5)
