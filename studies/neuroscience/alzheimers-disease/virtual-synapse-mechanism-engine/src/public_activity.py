"""Tier 2. Linkage sensitivity for deposited mouse activity and survival data.

Never join a lipid fluorescence row to a calcium row. Only the optional
--check-public command contacts the repository. No raw table is saved.
"""
from __future__ import annotations
from collections import Counter, defaultdict
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
from urllib.request import urlopen
import argparse, csv, io, json

import numpy as np
from scipy.optimize import linear_sum_assignment

from .io import read, write
from .biological_sources import PUBLIC_SPINE_FILES
from .public_holdout import compact, DATASET, PAPER

INPUTS = {
    'early': PUBLIC_SPINE_FILES[0],
    'lipid': PUBLIC_SPINE_FILES[1],
    'early_long': ['Fig3Data_Activity_change_GCFD_time_sex.csv',
       '272de266-6c98-447e-aebb-7eaceaaa5cc1','2549c346f053d4420db1a07b25a712ed8b41b25b56d68c38ca6e6a94e355b039'],
    'survival': ['Fig4Data_Survival_probability_sex.csv',
       '47d962ed-50cc-4121-86b4-0da9a43e38c3','0e25e9a84f86c46cb506d459075f89c46603924837a6b64a76f7c5af18cec904'],
    'late': ['FigS7Data_Activity_Change_24h.csv',
       '3b4f19c8-6b57-4def-9712-dd65925ca308','f4f969a61244f4f091e5abe87864b18d1292f92fb4297497dc1ad26485ba6953'],
    'late_long': ['FigS7Data_long_PRE_POST_24h.csv',
       'b212e51e-b2ac-47bf-8372-3dc0035d5730','a3a6c5ddcc10fe6846b78084ff424d6b7908b0132e595b63c4cb2a5703d33c7c'],
    'block_early': ['Fig6Data_Activity_Change_EAAT12.csv',
       'bf1e916b-61f5-440f-a87d-6222e4323785','367f0bee96d1e971a627fcca5691e139110a49f380b41ad406e08a956cb1d029'],
    'block_survival': ['Fig7Data_Survival_TBOA.csv',
       '359ccaaf-f8ee-4b45-9ad8-3f4133c2da2c','493c0dfcb507acb8bb8c663ff7f3cbdbf5c847cab5c58eb9a99b0225e79c29be'],
}
ARMS = {'amyloid':'+', 'depleted':'-'}
TOL = 1.e-8  # tie tolerance in Hz, larger than last-digit CSV rounding
BANDS = (5, 10, 20, 25, 50)
MAIN = 20

def fetch(item):
    name, code, digest = item
    for route in ['bitstreams/{}/download','server/api/core/bitstreams/{}/content']:
        try:
            with urlopen('https://datashare.ed.ac.uk/'+route.format(code),timeout=30) as f:
                raw = f.read(480_000)
        except OSError:
            if route.startswith('server'):raise
            continue
        if sha256(raw).hexdigest()!=digest:
            raise ValueError(f'Unrecognized file {name}')
        return list(csv.DictReader(io.StringIO(raw.decode('utf-8-sig'))))

def retrieve():
    with ThreadPoolExecutor(4) as pool:
        return dict(zip(INPUTS,pool.map(fetch,INPUTS.values())))

def section(t):
    return t['Animal_ID'],t['Slice_ID']

def key(t):
    return (*section(t),t['ROI'])

def label(t):
    return t['Slice_ID']+'_'+t['ROI']

def index(rows,fn=key):
    out={fn(t):t for t in rows}
    if len(out)!=len(rows):raise ValueError('Non-unique labels')
    return out

def groups(rows,fn=section):
    g=defaultdict(list)
    for t in rows:g[fn(t)].append(t)
    return g

def check_long(wide,rows,late=False):
    bykey=index(rows,lambda t:(key(t),t['Time']))
    times=['PRE','POST','24h'] if late else ['PRE','POST']
    assert len(bykey)==len(wide)*len(times)
    maxdiff=0.
    for k,t in wide.items():
        for q in times:
            r=bykey[k,q]
            same=['Sex','Abeta','Astrocyte_contact']+(['Slice_ROI'] if late else ['Survived_day2'])
            assert all(t[v]==r[v] for v in same)
            col=q+('_Hz' if late else '_Hz_AVG')
            maxdiff=max(maxdiff,abs(float(t[col])-float(r['Hz'])))
    assert maxdiff<TOL
    return dict(records=len(rows),max_Hz_error=maxdiff)

def survival_check(early,records):
    strata=lambda t:(*section(t),t['Abeta'],t.get('TBOA',''),t['Astrocyte_contact'])
    counts=index(records,strata)
    valid=[t for t in early if t['Astrocyte_contact'] and t['Survived_day2']]
    rows=groups(valid,strata)
    assert rows.keys()==counts.keys()
    diff=[]
    for k,r in counts.items():
        yes,no=int(r['Survived']),int(r['Removed'])
        assert abs(float(r['Survival_probability'])-yes/(yes+no))<TOL
        a=Counter(t['Survived_day2'] for t in rows[k])
        if (a['Y'],a['N'])!=(yes,no):
            diff.append(dict(stratum=list(k),from_spines=[a['Y'],a['N']],from_summary=[yes,no]))
    return dict(strata=len(counts),spine_rows=len(early),complete=len(valid),excluded=len(early)-len(valid),
                from_summary=sum(int(t['Survived'])+int(t['Removed']) for t in records),
                discrepancies=diff,discrepant=len(diff))

def frequencies(t):
    suffix='_Hz_AVG' if 'PRE_Hz_AVG' in t else '_Hz'
    return float(t['PRE'+suffix]),float(t['POST'+suffix])

def eligible(t,direction):
    base,early=frequencies(t)
    if base<=0:return False
    if direction=='rise':return early>=2*base-TOL
    if direction=='fall':return early<=.5*base+TOL
    if direction=='either':return early>=2*base-TOL or early<=.5*base+TOL
    raise ValueError(direction)

def close(base,reading,band=MAIN):
    return abs(reading-base)<=band*.01*base+TOL

def describe(rows,direction):
    selected=[t for t in rows if eligible(t,direction)]
    pairs=[(*frequencies(t),float(t['24h_Hz'])) for t in selected]
    inband={str(v):sum(close(b,c,v) for b,_,c in pairs) for v in BANDS}
    hit=[t for t in selected if close(frequencies(t)[0],float(t['24h_Hz']))]
    # Expected number of coincidences over the complete group of independent
    # permutations of follow-up labels within a slice. No exchangeability assumed.
    sections=groups(rows)
    expected=0.
    for t in selected:
        refs=sections[section(t)]
        expected+=sum(close(frequencies(t)[0],float(r['24h_Hz'])) for r in refs)/len(refs)
    return dict(records=len(rows),zero_baseline=sum(frequencies(t)[0]==0 for t in rows),
                eligible=len(selected),mice=len({t['Animal_ID'] for t in selected}),
                closer=sum(abs(c-b)<abs(a-b)-TOL for b,a,c in pairs),in_band=inband,
                hits=inband[str(MAIN)],hit_mice=len({t['Animal_ID'] for t in hit}),
                within_one_per_min=sum(abs(c-b)<=1/60+TOL for b,_,c in pairs),
                shuffle_expected_hits=expected)

def duplicate_control(rows):
    pairs=[(float(t['PRE_Hz']),float(t['PRE2_Hz'])) for t in rows if t['PRE2_Hz'] and float(t['PRE_Hz'])>0]
    return dict(n=len(pairs),similar=sum(close(b,c) for b,c in pairs),
                early_like=sum(c<=.5*b+TOL or c>=2*b-TOL for b,c in pairs))

def match_extremes(good,eligible_mask):
    """Extrema under maximum-cardinality pairing, free outcomes for unpaired rows."""
    n,m=good.shape
    assert len(eligible_mask)==n and not good[~eligible_mask].any()
    bad=eligible_mask[:,None] & (~good)
    def optimum(matrix,maximize=False):
        i,j=linear_sum_assignment(matrix.astype(int),maximize=maximize)
        return int(matrix[i,j].sum())
    return dict(survivors=n,late=m,assigned=min(n,m),extra=max(0,m-n),
                eligible=int(eligible_mask.sum()),lower=optimum(good),observed_max=optimum(good,True),
                upper=int(eligible_mask.sum())-optimum(bad))

def reassign(early,late,direction,by_near=False,band=MAIN,certificate=False):
    """Discard individual labels, retaining the slice and optionally proximity.

    Each block pairs min(survivors, readings) records. A late value can be used
    at most once. Extra values cannot be assigned. Unmatched survivor outcomes
    are free. The certificate stores only ranks and counts.
    """
    strat=lambda t:(*section(t),t['Astrocyte_contact']) if by_near else section(t)
    valid=groups([t for t in early if t['Survived_day2']=='Y'],strat)
    data=groups(late,strat)
    blocks=[]
    for k in sorted(valid.keys()|data.keys()):
        rows=valid[k]
        freqs=np.array(sorted(float(t['24h_Hz']) for t in data[k]))
        use=np.array([eligible(t,direction) for t in rows],bool)
        bases=np.array([frequencies(t)[0] for t in rows])
        good=close(bases[:,None],freqs[None,:],band) & use[:,None]
        result=match_extremes(good,use)
        if certificate:
            intervals=[]
            for row in good[use]:
                j=np.flatnonzero(row)
                assert not len(j) or len(j)==j[-1]-j[0]+1
                intervals.append([int(j[0]),int(j[-1])+1] if len(j) else [0,0])
            result['intervals']=sorted(intervals)
        blocks.append(result)
    total={k:sum(r[k] for r in blocks) for k in blocks[0] if k!='intervals'}
    total.update(strata=len(blocks),overfull=sum(r['extra']>0 for r in blocks))
    if certificate:total['blocks']=blocks
    return total


def permutation_counts(good):
    """Exact counts for all permutations of n late labels, by number of hits.

    good has one row per eligible baseline and columns for ALL n late slots.
    Recurrence counts placements of compatible pairs in distinct rows and
    columns. Inclusion-exclusion removes any unselected hits.
    """
    from math import comb, factorial
    n=good.shape[1]
    m=len(good)
    assert m<=n
    dp={0:1}
    for col in good.T:
        mask=sum(1<<int(i) for i in np.flatnonzero(col))
        if mask==0:continue
        nxt=dp.copy()
        for used,count in dp.items():
            free=mask & ~used
            while free:
                bit=free & -free
                slot=used|bit
                nxt[slot]=nxt.get(slot,0)+count
                free-=bit
        dp=nxt
    sums=[0]*(m+1)
    for mask,value in dp.items():sums[mask.bit_count()]+=value
    count=[sum((-1)**(j-i)*comb(j,i)*sums[j]*factorial(n-j)
            for j in range(i,m+1)) for i in range(m+1)]
    assert min(count)>=0 and sum(count)==factorial(n)
    return count

def permutation(rows,by_near=False):
    """Condition on strict row selection, early readings and late margins."""
    from math import gcd
    strat=lambda t:(*section(t),t['Astrocyte_contact']) if by_near else section(t)
    counts=[1]
    hits=0
    for g in groups(rows,strat).values():
        selected=[t for t in g if eligible(t,'either')]
        if not selected:continue
        late=np.array([float(t['24h_Hz']) for t in g])
        base=np.array([frequencies(t)[0] for t in selected])
        good=close(base[:,None],late[None,:])
        local=permutation_counts(good)
        divisor=gcd(*local)
        values=[x//divisor for x in local]
        result=[0]*(len(counts)+len(values)-1)
        for i,p in enumerate(counts):
            for j,q in enumerate(values):result[i+j]+=p*q
        counts=result
        hits+=sum(close(frequencies(t)[0],float(t['24h_Hz'])) for t in selected)
    total=sum(counts)
    return dict(observed=hits,expected=sum(i*c for i,c in enumerate(counts))/total,
                at_least=sum(counts[hits:])/total,possible=[min(i for i,c in enumerate(counts) if c),
                 max(i for i,c in enumerate(counts) if c)],
                weights=[str(c) for c in counts],denominator=str(total))

def phenotype(early,late):
    early_ix=index(early)
    linked=[t for t in late if key(t) in early_ix]
    retained=[t for t in linked if early_ix[key(t)]['Survived_day2']=='Y']
    date_ok=lambda t:t['Exp_date']==early_ix[key(t)]['Exp_Date']
    strict=[t for t in retained if date_ok(t)]
    both=set(map(section,strict))-{section(t) for t in late if key(t) not in early_ix
         or early_ix[key(t)]['Survived_day2']!='Y' or not date_ok(t)}
    no_conflict=[t for t in strict if section(t) in both]
    pos=Counter(early_ix[key(t)]['Survived_day2'] for t in linked)
    by_direction={}
    for d in ['rise','fall','either']:
        obs=describe(strict,d)
        cohort=[t for t in early if eligible(t,d)]
        status=Counter(t['Survived_day2'] for t in cohort)
        missing=status['Y']-obs['eligible']
        assert missing>=0
        # The linkage is a conditional sensitivity exercise, never an identity claim.
        by_direction[d]=dict(all_rows=describe(late,d),consistent=obs,
            ignoring_date=describe(retained,d),clean_slices=describe(no_conflict,d),
            cohort=dict(records=len(cohort),survived=status['Y'],lost=status['N'],unknown=status[''],
                missing=missing,fixed_lower=obs['hits'],fixed_upper=obs['hits']+missing),
            free_slice=reassign(early,late,d,certificate=True),
            free_near=reassign(early,late,d,by_near=True),
            bands={str(v):reassign(early,late,d,band=v) for v in BANDS if v!=MAIN})
    kept=by_direction['either']['consistent']
    n=by_direction['either']['cohort']['survived']
    return dict(early=len(early),late=len(late),linked=len(linked),unmatched=len(late)-len(linked),
        retained=pos['Y'],lost=pos['N'],blank=pos[''],strict=len(strict),
        agreeing_slices=len(both),date_mismatch=sum(not date_ok(t) for t in linked),
        permutation=permutation(strict),permutation_near=permutation(strict,True),
        baseline_repeats=duplicate_control(early),
        fixed_low_rate=kept['hits']/n,fixed_high_rate=(kept['hits']+n-kept['eligible'])/n,
        **by_direction)

def mouse_summary(v):
    x=[float(q) for q in v]
    if not x:return dict(n=0)
    mean=float(np.mean(x))
    return dict(n=len(x),values=x,positive=sum(t>1.e-12 for t in x),
                negative=sum(t< -1.e-12 for t in x),mean=mean,percentage_points=100*mean,
                delete_one=[min((sum(x)-t)/(len(x)-1) for t in x),
                            max((sum(x)-t)/(len(x)-1) for t in x)] if len(x)>1 else [])

def transporter(records):
    # Proximity contrast within each slice, then average per animal. Do not
    # treat spines from the same donor as independent experiments.
    v=defaultdict(list)
    by_slice=groups(records)
    complete=0
    for (mouse,_),rows in sorted(by_slice.items()):
        assert len({(t['Abeta'],t['TBOA']) for t in rows})==1
        g=index(rows,lambda r:r['Astrocyte_contact'])
        if set(g)!={'N','Y'}:continue
        complete+=1
        def survival(t):
            return int(t['Survived'])/(int(t['Survived'])+int(t['Removed']))
        v[rows[0]['Abeta'],rows[0]['TBOA'],mouse].append(survival(g['Y'])-survival(g['N']))
    out=dict(complete_slices=complete,slices=len(by_slice),mice=len({m for m,s in by_slice}))
    for name,arm in ARMS.items():
        by_drug=[{m:float(np.mean(ds)) for (a,b,m),ds in v.items() if a==arm and tb==b}
                 for tb in ['-','+']]
        off,on=by_drug
        paired=[on[k]-off[k] for k in sorted(on.keys()&off.keys())]
        out[name]=dict(no_block=mouse_summary(off.values()),block=mouse_summary(on.values()),
            same_mouse_difference=mouse_summary(paired))
    return out

def from_spines(records):
    clean=[t for t in records if t['Astrocyte_contact'] and t['Survived_day2']]
    rows=groups(clean,lambda t:(*section(t),t['Astrocyte_contact']))
    for k,g in sorted(rows.items()):
        a=Counter(t['Survived_day2'] for t in g)
        yield dict(g[0],Survived=a['Y'],Removed=a['N'])

def analyze(tables):
    early,late=tables['early'],tables['late']
    x,y=index(early),index(late)
    assert all(t['Slice_ROI']==label(t) for t in late)
    ids=sorted(x.keys()&y.keys())
    for k in ids:
        assert all(x[k][v]==y[k][v] for v in ['Sex','Abeta','Astrocyte_contact'])
    dates=Counter(x[k]['Exp_Date']+' vs '+y[k]['Exp_date'] for k in ids if x[k]['Exp_Date']!=y[k]['Exp_date'])
    max_hz=max(abs(u-v) for k in ids for u,v in zip(frequencies(x[k]),frequencies(y[k])))
    if max_hz>=TOL:raise ValueError('Matched early fields differ')
    control=survival_check(early,tables['survival'])
    block=survival_check(tables['block_early'],tables['block_survival'])
    counts=Counter(x[k]['Survived_day2'] for k in ids)
    summary={name:phenotype([t for t in early if t['Abeta']==arm],
                            [t for t in late if t['Abeta']==arm])
                   for name,arm in ARMS.items()}
    active=set(section(t) for tab in [early,late,tables['block_early']] for t in tab)
    overlap=active&set(map(section,tables['lipid']))
    meta=dict(tier=2,source=DATASET,paper=PAPER,source_files=INPUTS,
        unit='calcium event Hz',time_h=[0,2,24],rounding_Hz=TOL,band=MAIN,bands=list(BANDS),
        ratios=[.5,2],survival=control,transporter_check=block,
        early_long=check_long(x,tables['early_long']),late_long=check_long(y,tables['late_long'],True),
        early=len(early),late=len(late),mice=len({t['Animal_ID'] for t in late}),
        slices=len(set(map(section,late))),common=len(ids),unmatched=len(y)-len(ids),
        retained=counts['Y'],lost=counts['N'],unknown=counts[''],error_Hz=max_hz,
        dates=dict(dates),date_mismatch=sum(dates.values()),strict=sum(t['strict'] for t in summary.values()),
        activity_lipid_shared_slices=len(overlap),
        rank_fields='half-open interval of compatible day-2 rate ranks, ordered ascending, zero based',
        endpoint='Frequency agreement in mouse slice tables only. Neither restoration nor PS measured jointly.',
        summary_order=['survived','removed'],transporter=transporter(tables['block_survival']),
        transporter_from_spines=transporter(list(from_spines(tables['block_early']))))
    payload=compact(dict(**meta,**summary))
    payload['rounding_Hz']=TOL
    return payload

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check-public',action='store_true')
    parser.add_argument('--write',action='store_true')
    args=parser.parse_args()
    if args.write and not args.check_public:parser.error('--write requires --check-public')
    if args.check_public:
        out=analyze(retrieve())
        if args.write:write('public_activity',out)
        elif json.loads(json.dumps(out))!=read('public_activity'):raise ValueError('Replayed aggregate changed')
        print('Replayed eight source tables, repeated measures and assignment bounds.')
    else:out=read('public_activity')
    print('Follow-up rows',out['late'],'cross-file loss labels',out['lost'])
    for arm in ARMS:
        item=out[arm]['either']
        print(arm,item['cohort'],{k:v for k,v in item['free_slice'].items() if k!='blocks'})

if __name__=='__main__':main()

