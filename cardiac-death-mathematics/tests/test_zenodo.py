"""Public aggregate and synthetic regression checks. No subject records needed."""
import json
from pathlib import Path
import numpy as np
import pytest
from scripts.zenodo_analysis import split
from scripts.zenodo_huca import auc,counts,contrast
from scripts.zenodo_serial import summarize
from datetime import datetime
ROOT=Path(__file__).resolve().parents[1]
def test_no_person_crosses_hashed_split():
    ids=[2,2,7,9,13,16,16,99,13]
    tr,te=split(ids)
    assert not {ids[i] for i in tr}&{ids[j] for j in te}
    assert sorted(list(tr)+list(te))==list(range(len(ids)))

def test_rank_auc_and_nonbinary():
    a=np.array([1.,1.,3.,5.])
    y=np.array([0,1,1,0])
    assert auc(a,y)==.375
    with pytest.raises(ValueError):auc(a,y*2)
    with pytest.raises(ValueError):counts(y*2,y)
    with pytest.raises(ValueError):auc(a,y*0)
    assert contrast(np.zeros((1200,12))) is None

def test_time_duplicates_and_separate_days():
    a=datetime(2017,1,1)
    b=datetime(2017,1,1,2)
    c=datetime(2017,1,2)
    v=(2,1,1,0)
    u=(4,2,3,0)
    out,arr=summarize({(1,a):[v,v],(1,b):[u],(1,c):[v],(2,b):[v,u]},5)
    assert out['conflicting_timestamps']==out['exact_target_duplicates']==1
    assert out['paired_people']==1
    assert arr[0].tolist()==[2,1.5,1,1,1]

def test_released_aggregate_consistency():
    hu=json.loads((ROOT/'results/zenodo_huca.json').read_text())
    assert sum(hu['diagnosis_v1_v2'].values())==hu['usable']==363
    assert hu['unique_dat_files']==359
    sensitivity=hu['code2_binary_completions']
    assert sensitivity['count']==2**hu['v1_code_counts'][2]
    assert min(sensitivity['v2_minus_v1_range'])>0
    d=hu['decomposition']
    assert d['reconstructed_v1']==pytest.approx(hu['primary_80ms']['v1']['estimate'])
    assert d['reconstructed_v2']==pytest.approx(hu['primary_80ms']['v2']['estimate'])
    for pair in ['AB','AC','BC']:
        p=d[pair]
        assert p['wins']+p['ties']+p['losses']==p['pairs']
        assert p['estimate']==pytest.approx((p['wins']+p['ties']/2)/p['pairs'])
    first=json.loads((ROOT/'results/zenodo_analysis.json').read_text())
    assert first['checks']['QT_from_QRS_JT']==dict(cells=261,mismatches=0,max_abs_error=0)
    assert first['n_train']+first['n_test']==87
    serial=json.loads((ROOT/'results/zenodo_serial.json').read_text())
    f=serial['flow']
    assert f['one_day_people']+f['paired_people']==f['nominal_people']==102
    assert f['rows']==f['unique_person_timestamps']==1251
