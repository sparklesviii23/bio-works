"""PMID 42566217 Table 2. Positive differences favor intervention.
Counts of completions have no probability interpretation.
"""
from fractions import Fraction as F
from math import comb
from pathlib import Path
import json
n=70
def fisher(a,b):
    # Two-sided, conditional on both margins, ordering by probability.
    total=a+b
    weight=lambda x:comb(n,x)*comb(n,total-x)
    return F(sum(weight(x) for x in range(max(0,total-n),min(n,total)+1)
                 if weight(x)<=weight(a)),comb(2*n,total))
def analyze(a,m,b,k):
    pairs=[(x,y) for x in range(m+1) for y in range(k+1)]
    diffs=[a+x-b-y for x,y in pairs]
    nonpositive=[[x,y] for x,y in pairs if a+x<=b+y]
    worst=max(fisher(a+x,b+y) for x,y in pairs)
    return {'points':[100*min(diffs)/n,100*max(diffs)/n],
            'allocations':len(pairs),'nonpositive':nonpositive,
            'maximum_two_sided_fisher_p':float(worst),
            'intervention_successes_for_positive_sign':max(0,b+k-a+1)}
r={'attendance':analyze(49,1,27,1),'bp_control':analyze(26,23,19,9)}
assert len(r['bp_control']['nonpositive'])==6 and not r['attendance']['nonpositive']
assert r['bp_control']['intervention_successes_for_positive_sign']==3
assert r['attendance']['maximum_two_sided_fisher_p']<.001
s=json.dumps(r,indent=2)
Path('handoff.json').write_text(s+'\n')
print(s)
