"""China Kadoorie Biobank, PMID 39081880, eFigure 4C and Table 1.
First passage to >=10% before the first planned return. Model reconstruction.
Units are years and probabilities. Python standard library.
"""
from pathlib import Path
from math import exp
import json
# Mean time and exit shares [forward, backward, ASCVD, other death]
mid=[(10.3,[.96,0,.026,.010]),(2.9,[.893,.079,.019,.007]),(2.3,[.860,.107,.021,.006])]
limits=[(10.1,10.6,.951,.965,0,0),(2.8,3,.879,.903,.070,.089),
        (2.2,2.4,.843,.875,.093,.124)]
weights=[273.89+153.51,90.16,61.46]
def inputs(mode):
    rows=[]
    for i,(m,p) in enumerate(mid):
        if mode=='range':
            lo,hi,fl,fh,bl,bh=limits[i]
            rows.append([(t,f,b,0) for t in (lo,hi) for f in (fl,fh) for b in (bl,bh)])
        elif mode=='normalized':rows.append([(m,p[0]/sum(p),p[1]/sum(p),0)])
        elif mode=='terminal':rows.append([(m,p[0],p[1],0)])
        elif mode=='direct':rows.append([(m,p[0],p[1],1-sum(p))])
    return rows
# rate 1 uniformization. For interval propagation, infeasible combinations
# f+b>1 are retained only in the affine extrema, then clipped to [0,1].
def passage(t,mode,op=min):
    rows=inputs(mode)
    v=[0.,0.,0.]
    prob=exp(-t)
    acc=[0.,0.,0.]
    for j in range(1,81):
        def step(i,m,f,b,d):
            return v[i]+(f*(v[i+1] if i<2 else 1)+b*(v[i-1] if i else 0)+d-v[i])/m
        v=[min(1.,max(0.,op(step(i,*x) for x in row))) for i,row in enumerate(rows)]
        prob*=t/j
        acc=[a+prob*y for a,y in zip(acc,v)]
    return acc
def compare(a,b):
    # first-return schedule only. Balanced initial populations.
    return sum(w*(x-y) for w,x,y in zip(weights,a,b))/sum(weights)
out={}
for name,mode,op in [('normalized','normalized',min),('terminal','terminal',min),('direct','direct',min),
                     ('lower','range',min),('upper','range',max)]:
    f={t:passage(t,mode,op) for t in (1,2,3,4,5,6)}
    a=[f[t][i] for i,t in enumerate([6,3,2])]
    b=f[3]
    out[name]=dict(schedule=a,three_year=b,curve=f,weighted_change=compare(a,b))
    print(name,a,b,compare(a,b))
l=out['lower'];u=out['upper']
# middle stratum cancels for every fixed model
delta=lambda x,y:(weights[0]*(x['schedule'][0]-y['three_year'][0])+weights[2]*(x['schedule'][2]-y['three_year'][2]))/sum(weights)
out['paired_outer']=[delta(l,u),delta(u,l)]
print(out['paired_outer'])
Path('crossing.json').write_text(json.dumps(out,indent=2)+'\n')
