"""Observed-event decision scores. MESA, PMID 43025043 Tables 2 and 3."""
from itertools import combinations
from pathlib import Path
from fractions import Fraction as F
import csv
# Counts and events per cell, rows PCE and columns PREVENT.
n=[[1657,277,58,2],[224,361,146,9],[54,448,1272,306],[0,4,267,1013]]
e=[[20,8,2,0],[3,10,10,0],[3,20,94,32],[0,2,25,137]]
N=sum(map(sum,n))
pool=sum(sum(row[:2]) for row in n)
cases=sum(sum(row[:2]) for row in e)
assert (N,pool,cases)==(6098,3025,66)
# Published positive totals and events. Unmeasured markers do not trigger.
pos={'hsCRP':(1356,38),'ABI':(37,2),'family':(773,24),'Lp(a)':(581,19),'ApoB':(610,15),'menopause':(283,6)}
def span(values,total):
    return max(values),min(sum(values),total)
def score(tp,fp,p):
    return 1000*(tp-fp*F(p,100-p))/N
out=[]
for k in range(1,7):
 for group in combinations(pos,k):
    lo,hi=span([pos[g][1] for g in group],cases)
    a,b=span([pos[g][0]-pos[g][1] for g in group],pool-cases)
    for p in (3,5,7.5,10):
        p=F(str(p))
        left,right=score(lo,b,p),score(hi,a,p)
        status='positive' if left>0 else 'negative' if right<0 else 'includes zero in interval'
        out.append([' + '.join(group),float(p),lo,hi,a,b,float(left),float(right),status])
with Path('markers.csv').open('w',newline='') as f:
 w=csv.writer(f,lineterminator='\n')
 w.writerow(['rule','utility_threshold_percent','TP_min','TP_max','FP_min','FP_max','lower_per_1000','upper_per_1000','interval'])
 w.writerows(out)
for p in (3,5,7.5,10):
 c=[r for r in out if r[1]==p]
 print(p,[(s,sum(r[-1]==s for r in c)) for s in set(r[-1] for r in c)])
 if p==5:
    print([r for r in c if r[-1]!='negative'])
    print(c[-1])
print('PREVENT minus PCE per 1000 at 5%',float(score(12-25,203-481,5)))
