"""Independent graph/counting checks on compressed public activity aggregates."""
from math import isclose
import numpy as np
from scipy.sparse import csr_matrix
from scipy.sparse.csgraph import maximum_bipartite_matching
from src.io import read

def cardinality(edges):
    if not edges.any():return 0
    return int(np.count_nonzero(maximum_bipartite_matching(csr_matrix(edges))>=0))

def independent_bounds(n,m,ranges):
    # The full pairing graph is complete. A largest matching using only zero
    # cost edges always extends to a matching of size K on the full graph.
    K=min(n,m)
    e=len(ranges)
    assert e<=n
    hit=np.zeros((n,m),bool)
    for i,(l,r) in enumerate(ranges):
        assert 0<=l<=r<=m
        hit[i,l:r]=True
    avoid_bad=hit.copy()
    avoid_bad[e:,:]=True
    return K-cardinality(~hit),cardinality(hit),e-K+cardinality(avoid_bad)

def approx(a,b):
    assert isclose(a,b,abs_tol=1.2e-7),(a,b)

def verify():
    d=read('public_activity')
    assert d['tier']==2 and d['activity_lipid_shared_slices']==0
    assert len({file[2] for file in d['source_files'].values()})==8
    assert d['early_long']['records']==2*d['early'] and d['late_long']['records']==3*d['late']
    assert d['early_long']['max_Hz_error']==d['late_long']['max_Hz_error']==d['error_Hz']==0
    assert d['survival']['complete']==d['survival']['from_summary'] and not d['survival']['discrepant']
    assert d['lost']+d['unknown']+d['retained']==d['common']==d['late']-d['unmatched']
    assert d['date_mismatch']==sum(d['dates'].values())
    arms=['amyloid','depleted']
    for k in ['early','late','lost','retained','strict','date_mismatch','unmatched']:
        assert d[k]==sum(d[a][k] for a in arms)
    certificates=0
    for a in arms:
        arm=d[a]
        assert arm['strict']<=arm['retained']<=arm['linked']
        assert arm['linked']==arm['lost']+arm['retained']+arm['blank']
        for field in ['all_rows','consistent','clean_slices','ignoring_date']:
            for key in ['hits','eligible','closer','within_one_per_min']:
                assert arm['either'][field][key]==sum(arm[z][field][key] for z in ['rise','fall'])
            row=arm['either'][field]
            counts=[row['in_band'][str(q)] for q in d['bands']]
            assert 0<=row['hits']<=row['eligible']<=row['records']
            assert counts==sorted(counts) and row['in_band'][str(d['band'])]==row['hits']
        for which in ['rise','fall','either']:
            f=arm[which]
            c=f['cohort']
            assert c['records']==c['survived']+c['lost']+c['unknown']
            assert c['missing']==c['survived']-f['consistent']['eligible']
            assert c['fixed_lower']==f['consistent']['hits']
            assert c['fixed_upper']==c['fixed_lower']+c['missing']<=c['survived']
            s=f['free_slice']
            assert s['eligible']==c['survived']
            assert s['assigned']+s['extra']==s['late']==arm['late']
            for row in s['blocks']:
                assert row['eligible']==len(row['intervals'])
                actual=independent_bounds(row['survivors'],row['late'],row['intervals'])
                assert actual==(row['lower'],row['observed_max'],row['upper'])
                certificates+=1
            for field in ['lower','upper','assigned','observed_max','survivors','late','eligible','extra']:
                assert sum(r[field] for r in s['blocks'])==s[field]
            for k in ['lower','observed_max','upper']:
                vals=[(s if band==d['band'] else f['bands'][str(band)])[k] for band in d['bands']]
                assert vals==sorted(vals)
        for k in ['permutation','permutation_near']:
            per=arm[k]
            assert per['observed']==arm['either']['consistent']['hits']
            counts=list(map(int,per['weights']))
            total=int(per['denominator'])
            assert min(counts)>=0 and sum(counts)==total and counts[per['observed']]>0
            approx(sum(i*n for i,n in enumerate(counts))/total,per['expected'])
            approx(sum(counts[per['observed']:])/total,per['at_least'])
            if k=='permutation':approx(per['expected'],arm['either']['consistent']['shuffle_expected_hits'])
        for source in ['transporter','transporter_from_spines']:
            for group in d[source][a].values():
                values=group['values']
                assert len(values)==group['n']
                assert sum(v< -1e-7 for v in values)==group['negative']
                approx(sum(values)/len(values),group['mean'])
                assert abs(group['mean']*100-group['percentage_points'])<.000006
                omissions=[np.mean(values[:i]+values[i+1:]) for i in range(len(values))]
                for v,b in zip([min(omissions),max(omissions)],group['delete_one']):approx(v,b)
    return dict(certificate_blocks=certificates,checks='graph cardinalities and aggregate consistency',
                raw_replay='optional via ./run.sh public',linkage_assumed=False)

if __name__=='__main__':print(verify())
