"""Hamoen et al. BMJ Open 2018 Table 5. Exact arithmetic, Python 3."""
from fractions import Fraction as F
from pathlib import Path
import json
N,E=5359,227
# Four increasing predicted-risk bands. Entries are (children, high BP).
bands={'1':[(2845,73),(682,46),(151,20),(41,9)],
       '3':[(2723,79),(484,35),(112,7),(36,12)],
       '5-6':[(3624,76),(752,51),(188,25),(141,35)]}
def complete(g):
    return g+[(N-sum(n for n,e in g),E-sum(e for n,e in g))]
def order(g,mode):
    if mode=='empirical':return sorted(g,key=lambda p:F(p[1],p[0]),reverse=True)
    if mode=='low_first':return g[3::-1]+[g[4]]
    if mode=='unmeasured_first':return [g[4]]+g[3::-1]
    return [g[i] for i in [3,2,1,4,0]]
def curve(g):
    a=[F(0)]
    for n,e in g:
        start=a[-1]
        a.extend(start+F(i*e,n) for i in range(1,n+1))
    assert len(a)==N+1 and a[-1]==E
    return a
def metrics(c):
    return {'half':next(k for k,y in enumerate(c) if 2*y>=E),
            'yield':{str(k):float(c[k]) for k in (100,500,874,1000,1081,1500,2000,3000)}}
out={}
for mode in ('fixed','empirical','low_first','unmeasured_first'):
    curves={a:curve(order(complete(g),mode)) for a,g in bands.items()}
    row={a:metrics(c) for a,c in curves.items()}
    for age in ['1','3']:
        diff=[x-y for x,y in zip(curves['5-6'],curves[age])]
        best=max(diff)
        row['vs_'+age]={'positive':sum(x>0 for x in diff),'negative':sum(x<0 for x in diff),
                       'max_gap':float(best),'budget':diff.index(best)}
    out[mode]=row
assert out['fixed']['vs_1']['positive']==N-1
out['groups']={a:complete(g) for a,g in bands.items()}

for k,d in out.items():
    if k!='groups':print(k,[d[a]['half'] for a in bands],d['vs_1'],d['vs_3'])

def insert(g,j):
    b=list(reversed(g))
    b.insert(j,complete(g)[-1])
    return curve(b)
paths={a:[insert(g,j) for j in range(5)] for a,g in bands.items()}

def runs(values):
    import itertools
    return [[g[0],g[-1]] for ok,group in itertools.groupby(range(N+1),lambda i:values[i]) if ok and (g:=list(group))]
out['all_placements']={a:[metrics(c)['half'] for c in v] for a,v in paths.items()}
for a in ('1','3'):
    robust=[min(x)>max(y) for x,y in zip(zip(*paths['5-6']),zip(*paths[a]))]
    out['robust_vs_'+a]=runs(robust)
    print(a,runs(robust))
assert out['robust_vs_1']==[[766,2037]] and out['robust_vs_3']==[[729,2466]]
out['at_1000']={a:[float(c[1000]) for c in v] for a,v in paths.items()}
Path('allocation.json').write_text(json.dumps(out,indent=2)+'\n')
