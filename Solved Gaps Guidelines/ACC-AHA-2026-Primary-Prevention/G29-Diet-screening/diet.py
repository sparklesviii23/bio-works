"""Lafreniere et al. PMID 31387609. External sample only."""
from pathlib import Path
import json
N=3344
def compatible(x,y,v,scale):
    return (2*v-1)*y<=2*scale*x<(2*v+1)*y
def candidates(y,v,s):
    return range(((2*v-1)*y+2*s-1)//(2*s),((2*v+1)*y+2*s-1)//(2*s))
def solve(s):
    out=[]
    for p in range(1,N):
        for tp in candidates(p,73*s//100,s):
            for tn in candidates(N-p,69*s//100,s):
                if not compatible(tp+tn,N,713 if s==1000 else 71,s):continue
                fp,fn=N-p-tn,p-tp
                if compatible(tp,tp+fp,77,100) and compatible(tn,tn+fn,64,100):
                    out.append((tp,fp,fn,tn))
    return out
def span(v):return [min(v),max(v)]
r={}
for s in (1000,100):
    c=solve(s)
    r[str(s)]={'count':len(c)}
    if c:
        r[str(s)].update(dict(zip(['TP','FP','FN','TN'],map(span,zip(*c)))))
        r[str(s)]['miss_cost_ratio_lower']=max(fp/tp for tp,fp,fn,tn in c)
        r[str(s)]['miss_cost_ratio_upper']=min(tn/fn for tp,fp,fn,tn in c)
        r[str(s)]['missed_per_negative']=span([fn/(tn+fn) for tp,fp,fn,tn in c])
print(r)
Path('diet.json').write_text(json.dumps(r,indent=2)+'\n')
