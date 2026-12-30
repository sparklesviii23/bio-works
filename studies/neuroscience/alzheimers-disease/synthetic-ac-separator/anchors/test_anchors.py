"""Audit generated chart files independently of the builder."""
import csv
from fractions import Fraction as Q
import math
from pathlib import Path
import numpy as np


D=Path(__file__).resolve().parent


def rows(filename):
    with (D/filename).open(encoding='utf-8', newline='') as f:
        return list(csv.DictReader(f))


def test_source_and_common_background():
    source=rows('public.csv')
    anchors=rows('matched.csv')
    assert len(anchors)==len(source)==18
    assert sum(int(x['six_month_grid']) for x in anchors)==12
    for x,s in zip(anchors,source):
        sign=1 if x['endpoint']=='ADCS ADL-MCI' else -1
        exact=sign*Q(s['difference_treated_minus_placebo'])
        assert Q(x['target'])==Q(x['A'])==Q(x['B'])==Q(x['C'])==exact
        assert Q(x['gain_exact'])*int(x['day'])+Q(x['offset_exact'])==exact
        assert int(x['day'])==7*(int(s['study_week'])-1)
        assert abs(exact-sign*(Q(s['treated'])-Q(s['placebo'])))<=Q('0.001')


def test_discrete_chart_sums_and_corrections():
    expected=rows('arms.csv')
    assert len(expected)==12
    with np.load(D/'coarse.npz',allow_pickle=False) as data:
        raw,shift,final=data['raw2'],data['shift2'],data['scores2']
        assert np.array_equal(raw+shift,final)
        assert final.shape==(2,2,12000,4)
        assert 0<=final.min()<=final.max()<=36 and np.abs(shift).max()==1
        assert not shift[...,0].any()
        assert tuple(data['mechanisms'])==('A','B','C')
        for s in expected:
            i,j,t=[list(data[k]).index(v) for k,v in (
                ('analysis',s['analysis']),('arm',s['arm']),('month',int(s['month'])))]
            a=final[i,j,:,t]-final[i,j,:,0]
            before=raw[i,j,:,t]-raw[i,j,:,0]
            assert Q(int(a.sum()),2*len(a))==Q(s['target'])
            assert int(abs(a-before).sum())==abs(int(a.sum())-int(before.sum()))


def test_pulse_memory():
    examples=[r for r in rows('probe.csv') if int(r['day'])==210]
    assert len(examples)==5
    for r in examples:
        assert float(r['C'])<float(r['A'])<float(r['B'])
        assert math.isclose(float(r['x_A']),2**(-28/float(r['half_days'])))
        assert float(r['x_B'])==float(r['x_C'])==1.
        assert math.isclose(float(r['B'])-float(r['C']),.451*28/546,abs_tol=1.e-13)


def test_archived_rate():
    r,=rows('benchmark.csv')
    assert Q(int(r['correct_A'])+int(r['correct_C']),2*int(r['truth_draws_each']))==Q('.514')
    assert Q(r['balanced_accuracy'])==Q('.514')

