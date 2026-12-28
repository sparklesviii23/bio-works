"""Offline checks and descriptive summaries. Python ≥3.10, standard library."""
import csv, json, math, sys
from pathlib import Path
from statistics import NormalDist
from fractions import Fraction
from collections import Counter
import os
os.chdir(Path(__file__).parent)
def read(name,delimiter=','):
    with open(name,newline='',encoding='utf-8') as f:
        rows=list(csv.DictReader(f,delimiter=delimiter))
    assert all(None not in row and None not in row.values() for row in rows),name
    return rows
def write(name,rows):
    with open(name,'w',newline='',encoding='utf-8') as f:
        w=csv.DictWriter(f,fieldnames=rows[0]);w.writeheader();w.writerows(rows)
def keyed(rows,k):
    d={a[k]:a for a in rows}
    assert len(d)==len(rows)
    return d
z=NormalDist().inv_cdf(.975)
def wilson(k,n):
    if not (0<=k<=n and n>0): raise ValueError('bad denominator or numerator')
    p=k/n
    h=z*math.sqrt(p*(1-p)/n+z*z/(4*n*n))
    L=0 if k==0 else (p+z*z/(2*n)-h)/(1+z*z/n)
    U=1 if k==n else (p+z*z/(2*n)+h)/(1+z*z/n)
    # Independent score-equation residual, including boundary roots.
    for q in (L,U):
        assert abs(n*(p-q)**2-z*z*q*(1-q))<1e-10
    assert 0<=L<=p<=U<=1
    return p,L,U
def fisher(k,n,j,m):
    r=k+j
    mass=lambda x: math.comb(n,x)*math.comb(m,r-x)
    nums=[mass(x) for x in range(max(0,r-m),min(n,r)+1)]
    assert sum(nums)==math.comb(n+m,r)
    return float(Fraction(sum(i for i in nums if i<=mass(k)),sum(nums)))
def contrast(k,n,j,m):
    p,l,h=wilson(k,n)
    q,a,b=wilson(j,m)
    d=p-q
    return d,d-math.hypot(p-l,b-q),d+math.hypot(h-p,q-a),fisher(k,n,j,m)
def fmt(x):return f'{x:.8f}'
sources=keyed(read('sources.csv'),'pmid')
assert set(sources)==set(Path('pmids.txt').read_text().split())
assert all(r['doi'] and not r['crossref_title'].startswith('ERROR') for r in sources.values())
studies=keyed(read('evidence.psv','|'),'id')
assert all(r['pmid'] in sources for r in studies.values())
data=keyed(read('counts.psv','|'),'claim')
values={k:(int(r['k']),int(r['n'])) for k,r in data.items()}
out=[]
for k,r in data.items():
    n,d=values[k]; p,lo,hi=wilson(n,d)
    assert r['unit'] in ['episode','person']
    ci=r['unit']=='person'
    out.append(dict(**r,pmid=studies[r['study']]['pmid'],estimate=fmt(p),wilson95_low=fmt(lo) if ci else '',wilson95_high=fmt(hi) if ci else '',assumption='working iid only' if ci else 'withheld: repeated episodes'))
write('intervals.csv',out)
assert sum(values['V'+str(x)][0] for x in (7,8,9))==28
assert values['V3'][0]==values['V5'][1]==19 and values['V4'][0]==20
assert tuple(sum(t) for t in zip(values['G3'],values['G4']))==values['G1']
assert 35+69==104 and 17+58==75 and 5+54==59 and 940+2820==3760 and 1634+10001==11635
assert 25+8+9==42 and 27+25+15==67 and 26+2+14+3==45
assert not any(round(100*(d-2)/d,1)==94.3 for d in [19,20,21,28])
assert wilson(0,6)[1]==0 and wilson(19,19)[2]==1
for k,n in [(-1,5),(5,4),(0,0)]:
    try: wilson(k,n)
    except ValueError: continue
    raise AssertionError('invalid inputs accepted')
out=[]
for a,b in [('B1','B2'),('P1','P2'),('V1','V2')]:
    k,n=values[a];j,m=values[b]
    assert data[a]['study']==data[b]['study'] and data[a]['unit']==data[b]['unit']=='person'
    d,l,h,p=contrast(k,n,j,m)
    assert abs(p-fisher(j,m,k,n))<1e-12
    miss=2 if a in ('B1','P1') else 0
    out.append(dict(first=a,second=b,crude_difference=fmt(d),newcombe95_low=fmt(l),newcombe95_high=fmt(h),fisher_two_sided=fmt(p),excluded_treated=miss,none_event_difference=fmt(k/(n+miss)-j/m) if miss else '',all_event_difference=fmt((k+miss)/(n+miss)-j/m) if miss else ''))
write('contrasts.csv',out)
# Bounds for transitions at fixed paired margins. No imputed participants.
out=[]
for b,a,n,label in [(11,19,20,'M25 baseline to exposed >45% delay'),(8,19,19,'N08 epicardial ARI longer'),(0,4,18,'I23 LGE')]:
    jointlo=max(0,b+a-n);jointhi=min(a,b)
    out.append(dict(contrast=label,n=n,baseline=b,after=a,gained_min=a-jointhi,gained_max=a-jointlo,lost_min=b-jointhi,lost_max=b-jointlo))
write('paired_bounds.csv',out)
# Aggregate arithmetic audits. Values are ms and are not substituted for published ARI.
timing=[]
for label,at,rt,ari in [('Z15 BrS',82,381,318),('Z15 controls',37,311,241),('A22 baseline',65.8,365.7,299.9),('A22 after',105.9,403.4,297.5)]:
    timing.append(dict(group=label,AT=at,RT=rt,ARI=ari,RT_minus_AT_minus_ARI_ms=round(rt-at-ari,6)))
write('timing.csv',timing)
# Exploratory sensitivity in ms. Equal SD errors on two landmarks, independent of latent times.
write('timing_sensitivity.csv',[dict(landmark_sd_ms=s,corr=r,ARI_error_sd_ms=fmt(s*math.sqrt(2-2*r)),AT_ARI_error_cov_ms2=(r-1)*s*s) for s in (5,10,20) for r in (-.5,0,.5,1)])
selected={r['pmid'] for r in studies.values()}
index=keyed(read('discovery/index.csv'),'key')
extra={f'MED:{i}' for i in sources}-set(index)
assert sum(int(r['retrieved']) for r in read('discovery/queries.csv'))==sum(len(v['queries'].split()) for v in index.values())
def decision(i):
    if i in selected:return 'evidence matrix'
    if i in {'40414714','41779156'}:return 'nonclinical model excluded'
    if i=='41177322':return 'insufficient accessible detail'
    if i in sources:return 'context, commentary or notice'
    return 'not advanced in targeted selection'
screen=[]
for key in list(index)+sorted(extra):
    i=key.split(':')[1];screen.append(dict(key=key,channel='discovery' if key in index else 'supplemental',decision=decision(i) if key.startswith('MED:') else 'not advanced in targeted selection'))
write('selection.csv',screen)
summary=dict(indexed_distinct=len(index),supplemental=len(extra),decisions=dict(Counter(r['decision'] for r in screen)),source_checks=len(sources),matrix=len(studies),aggregate_proportions=len(values))
Path('flow.json').write_text(json.dumps(summary,indent=2)+'\n')
print(json.dumps(summary))
# Reconstruct observable second moments from the shared paired summary.
# T=A+R, conditional on the same people/weights and raw scale in every column.
from itertools import product
def correlations(a,t,r):
    return ((t*t-a*a-r*r)/(2*a*r),(t*t+a*a-r*r)/(2*a*t))
joint=[]
for v in read('paired_input.csv'):
    s=[float(v['sd_'+name]) for name in ['AT','RT','ARI']]
    assert abs(float(v['RT'])-float(v['AT'])-float(v['ARI']))<=.151
    ra,ta=correlations(*s)
    # Exact extrema for corr(A,R) on these rounding boxes: increasing in
    # t and decreasing in a,r since t²>|a²-r²| throughout (verified).
    pts=list(product(*[(x-.05,x+.05) for x in s]))
    assert all(t*t>abs(a*a-r*r) for a,t,r in pts)
    vals=[correlations(*x)[0] for x in pts]
    assert -1<=min(vals)<=ra<=max(vals)<=1
    joint.append(dict(**v,r_AT_ARI=fmt(ra),r_AT_RT=fmt(ta),rounding_min=fmt(min(vals)),rounding_max=fmt(max(vals))))
write('paired_moments.csv',joint)
# Reconcile total changes against the two disjoint history strata.
for name in ['AT','RT','ARI']:
    group=joint[3:]
    mean=sum(int(r['n'])*float(r[name]) for r in group)/39
    sd=math.sqrt(sum((int(r['n'])-1)*float(r['sd_'+name])**2+
                     int(r['n'])*(float(r[name])-mean)**2 for r in group)/38)
    assert abs(mean-float(joint[2][name]))<.051 and abs(sd-float(joint[2]['sd_'+name]))<.051
# Publish a directly importable table with a link for each row.
access=keyed(read('access.csv'),'source')
import html, re
def norm(t):return re.sub(r'[\W_]+','',''.join(re.sub('<[^<>]*>','',html.unescape(t)).lower().split()))
for i,r in sources.items():
    assert norm(r['crossref_title']) and norm(r['title']).startswith(norm(r['crossref_title'])),i
    assert 'retract' not in (r['linked_notices']+r['updated_by']).lower()
matrix=[]
for r in studies.values():
    i=r['pmid']; s=sources[i]; full=i in access
    assert full!=r['access_locator'].startswith('Abstract')
    matrix.append(dict(**r,first=s['first'],year=s['year'],doi=s['doi'],pubmed=s['pubmed'],
                       access='full text' if full else 'abstract',url=access[i]['url'] if full else s['pubmed']))
write('evidence_matrix.csv',matrix)
