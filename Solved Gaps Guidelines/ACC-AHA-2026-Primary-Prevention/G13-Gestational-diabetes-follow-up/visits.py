"""Clapp et al., Supplement 2, eTables 4 and 5, PMID 39012630.
Endpoints are routine or chronic primary care visits, not diabetes testing.
"""
from fractions import Fraction as F
from math import comb
from pathlib import Path
import csv
# intervention 21 visits among 31, control 9 among 38.
# 4 and 10 had pregestational diabetes. Enumerate their visit counts.
def fisher(a,b):
    s=a+b
    w=lambda j:comb(27,j)*comb(28,s-j)
    return F(sum(w(j) for j in range(max(0,s-28),min(27,s)+1) if w(j)<=w(a)),comb(55,s))
h=F(16,31)-F(7,26)
rows=[]
for i in range(5):
 for j in range(10):
    a,b=21-i,9-j
    d=F(a,27)-F(b,28)
    rows.append([i,j,a,b,float(100*d),float(100*(d-h)),float(fisher(a,b))])
assert len(rows)==50 and min(r[5] for r in rows)>0
with Path('visits.csv').open('w',newline='') as f:
 w=csv.writer(f,lineterminator='\n')
 w.writerow(['preexisting_intervention_visits','preexisting_control_visits','GDM_intervention_visits','GDM_control_visits','GDM_difference_points','GDM_minus_hypertension_points','fisher_two_sided'])
 w.writerows(rows)
print(rows[0],rows[-1],float(h))
for k in (4,5,6):print(min(x[k] for x in rows),max(x[k] for x in rows))
print(max(rows,key=lambda x:x[6]))
