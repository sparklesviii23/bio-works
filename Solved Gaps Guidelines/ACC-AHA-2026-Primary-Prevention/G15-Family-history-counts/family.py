"""Ranthe et al. Table 2, PMID 26011129. Positive first-degree histories."""
from fractions import Fraction as F
from itertools import product
from pathlib import Path
import json
cases=[6569,749,44]
time=[5409,249,8] # thousand person-years as printed
def calculate(t):
    pairs=[(cases[i]*t[j]-cases[j]*t[i]) for i,j in [(1,0),(2,0),(2,1)]]
    denom=2*sum(cases)*sum(t)
    return dict(concordance=F(1,2)+F(sum(pairs),denom),
                capped_at_two=F(1,2)+F(sum(pairs[:2]),denom),
                gain_retained=F(sum(pairs[:2]),sum(pairs)),
                gain_third=F(pairs[2],denom))
v=calculate(time)
z=[calculate([2*x+y for x,y in zip(time,corner)]) for corner in product([-1,1],repeat=3)]
out={k:{'point':float(x),'range':[float(min(r[k] for r in z)),float(max(r[k] for r in z))]} for k,x in v.items()}
assert all(r['gain_retained']>F(99,100) for r in z)
out['at_least_two']={'event_share':793/7362,'time_share':257/5666}
Path('family.json').write_text(json.dumps(out,indent=2)+'\n')
print(out)
