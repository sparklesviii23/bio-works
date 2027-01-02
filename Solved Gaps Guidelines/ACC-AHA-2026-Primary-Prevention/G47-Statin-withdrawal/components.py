"""SAGA/SITE Table 2, PMID 42580354. Python 3 standard library.
All differences are stopping minus continuation in percentage points.
The overlap calculation conditions only on the two component margins per arm.
"""
from fractions import Fraction as F
import json
from pathlib import Path
from math import comb,fsum
def cdf(n,k,p):
    return fsum(comb(n,j)*p**j*(1-p)**(n-j) for j in range(k+1))
def solve(n,k,target):
    lo,hi=0.,1.
    for _ in range(70):
        mid=(lo+hi)/2
        if cdf(n,k,mid)>target:lo=mid
        else:hi=mid
    return (lo+hi)/2
def cp(n,k):
    # Four two-sided exact marginal intervals, family error at most .05.
    a=.05/8
    return solve(n,k-1,1-a),solve(n,k,a)
def endpoint(a,b):
    l,u=cp(521,a)
    v,w=cp(639,b)
    return dict(stop=a,continue_count=b,points=100*(a/521-b/639),
                simultaneous_interval=[100*(l-w),100*(u-v)])
def union(n,a,b):
    return {a+b-x for x in range(min(a,b)+1) if n-a-b+x>=0}
stop=union(521,11,14)
cont=union(639,9,12)
d=[100*(F(i,521)-F(j,639)) for i in stop for j in cont]
assert len(d)==120 and min(d)<0<max(d)
assert max(stop)<=26 and max(cont)<=28
result={'MI':endpoint(11,9),'nonfatal_stroke':endpoint(14,12),
        'component_only_union_range_points':[float(min(d)),float(max(d))],
        'overlap_pairs':len(d),'stop_denominator':521,'continue_denominator':639}
s=json.dumps(result,indent=2)
Path('components.json').write_text(s+'\n')
print(s)
