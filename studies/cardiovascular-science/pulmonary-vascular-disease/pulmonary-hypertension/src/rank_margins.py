"""Blackwell join and exact AUC bounds. Observations are binary trial margins.

The exact population construction is a probability law. Artificial count
tables certify the finite-sample extrema under the listed constraints.
"""
from common import np,pd,save
from itertools import product,combinations
from fractions import Fraction as F
from functools import lru_cache

def det(a,b,c):
    return (b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0])

def one_minus(v):
    return tuple(1-x for x in v)

def join(pairs):
    # Input is (false positive rate, true positive rate) for each indicator.
    points={(F(0),F(0)),(F(1),F(1)),*pairs,*(one_minus(v) for v in pairs)}
    upper=[]
    for p in sorted(points):
        while len(upper)>1 and det(upper[-2],upper[-1],p)>=0:upper.pop()
        upper.append(p)
    n=len(upper)-1
    edges=[tuple(s-r for s,r in zip(b,a)) for a,b in zip(upper,upper[1:])]
    assert all(min(j)>=0 for j in edges)
    v=sum((b[0]-a[0])*(b[1]+a[1])/2 for a,b in zip(upper,upper[1:]))
    # Represent each binary test by a mixture of initial segments and their complements.
    vecs={}
    for i,p in enumerate(upper):
        a=tuple(F(k<i) for k in range(n))
        vecs[p]=a
        vecs[one_minus(p)]=one_minus(a)
    def express(p):
        if p in vecs:return vecs[p]
        if n==1:
            assert p[0]==p[1]
            return (p[0],)
        for a,b,c in combinations(vecs.keys(),3):
            s=det(a,b,c)
            if s:
                k=det(p,b,c)/s
                m=det(a,p,c)/s
                l=1-k-m
                if min(k,l,m)>=0:
                    return tuple(k*x+m*y+l*z for x,y,z in zip(vecs[a],vecs[b],vecs[c]))
        raise ValueError("outside polygon")
    weights=[express(q) for q in pairs]
    cells=list(product([0,1],repeat=len(pairs)))
    joint=[]
    for bits in cells:
        dist=[F(0),F(0)]
        for j,edge in enumerate(edges):
            w=F(1)
            for i,yes in enumerate(bits):
                w*=weights[i][j] if yes else 1-weights[i][j]
            dist=[a+w*b for a,b in zip(dist,edge)]
        joint.append(dist)
    for k in (0,1):
        assert sum(t[k] for t in joint)==1
        for i,p in enumerate(pairs):
            assert sum(t[k] for t,b in zip(joint,cells) if b[i])==p[k]
    auc=(1+sum(abs(x[0]*y[1]-x[1]*y[0]) for x,y in combinations(joint,2)))/2
    assert auc==v
    return v,upper,joint

@lru_cache(None)
def tables(n,totals):
    # Arrays are in lexicographic bit order. Split each cell into a 0 then a 1.
    if not totals:return np.array([[n]],dtype=np.int16)
    old=tables(n,totals[:-1])
    target=totals[-1]
    result=[]
    for row in old:
        capacities=np.r_[np.cumsum(row[::-1])[::-1],0]
        build=[]
        def parts(i,remaining):
            if i==len(row):
                assert remaining==0
                result.append(tuple(build))
                return
            for j in range(max(0,remaining-capacities[i+1]),min(remaining,row[i])+1):
                build.extend([row[i]-j,j])
                parts(i+1,remaining-j)
                del build[-2:]
        parts(0,target)
    ans=np.array(result,dtype=np.int16)
    assert (ans>=0).all() and (ans.sum(1)==n).all()
    assert (ans@np.array(list(product([0,1],repeat=len(totals))))==totals).all()
    assert np.unique(ans,axis=0).shape==ans.shape
    return ans

def calculate(cohort,outcome,traits,ny,nn,y,n):
    p=[(F(j,nn),F(i,ny)) for i,j in zip(y,n)]
    pop,upper,joint=join(p)
    w=[(1+abs(a-b))/2 for a,b in p]
    assert max(w)<=pop
    cases=tables(ny,tuple(y));controls=tables(nn,tuple(n))
    k=cases.shape[1];r=ny*nn
    assert r<8000
    bounds=[r+1,-1]
    witnesses={}
    columns=list(combinations(range(k),2))
    for a in range(0,len(cases),64):
        g=cases[a:a+64]
        val=np.zeros((len(g),len(controls)),dtype=np.int32)
        for i,j in columns:
            val+=abs(g[:,None,i]*controls[None,:,j]-g[:,None,j]*controls[None,:,i])
        for h,b in enumerate((np.argmin(val),np.argmax(val))):
            i,j=np.unravel_index(b,val.shape)
            if (val[i,j]<bounds[h]) if h==0 else (val[i,j]>bounds[h]):
                bounds[h]=int(val[i,j])
                witnesses[h]=(g[i],controls[j])
    exact=[F(r+x,2*r) for x in bounds]
    assert pop<=exact[0]<=exact[1]<=1
    entry=dict(cohort=cohort,outcome=outcome,traits=traits,ny=ny,nn=nn,
                case_margins=" ".join(map(str,y)),control_margins=" ".join(map(str,n)),
                best_one=float(max(w)),continuous=float(pop),continuous_exact=str(pop),
                table_lo=float(exact[0]),table_hi=float(exact[1]),lo_exact=str(exact[0]),hi_exact=str(exact[1]),
                case_tables=len(cases),control_tables=len(controls),comparisons=len(cases)*len(controls),
                vertices=" ".join(str(a)+","+str(b) for a,b in upper))
    rows=[]
    for j,bits in enumerate(product([0,1],repeat=len(y))):
        rows.append(dict(cohort=cohort,outcome=outcome,traits=traits,cell="c"+"".join(map(str,bits)),
                         min_pop_noncase=str(joint[j][0]),min_pop_case=str(joint[j][1]),
                         lower_cases=witnesses[0][0][j],lower_non_cases=witnesses[0][1][j],
                         upper_cases=witnesses[1][0][j],upper_non_cases=witnesses[1][1][j]))
    print(cohort,outcome,traits,len(cases),len(controls),str(pop),str(exact[0]),str(exact[1]),flush=True)
    return entry,rows

def main():
    rows=[];extremes=[]
    def add(*args):
        v,t=calculate(*args)
        rows.append(v)
        extremes.extend(t)
    for a,b,c in [(4,4,[(F(0),F(1)),(F(1,2),F(1,2))]),(3,2,[(F(1,3),F(1,3)),(F(1,2),F(1,2))])]:
        join(c)
    add("STELLAR","epistaxis","infusion antithrombotic",36,127,[16,32],[49,106])
    # EMA Tables 36 and 38. One of the 86 active participants has no eGFR
    # class and none of these four reported events. Code as no documented low eGFR.
    for outcome,N,a,b in [("epistaxis",39,7,19),("telangiectasia",22,5,11),
                          ("hemoglobin AEOI",13,4,8),("thrombocytopenia AEOI",13,3,7)]:
        add("ZENITH",outcome,"classIV eGFRlow",N,86-N,[a,b],[20-a,37-b])
    for outcome,N,a,b,t in [("epistaxis",39,7,19,32),("thrombocytopenia AEOI",13,3,7,12)]:
        add("ZENITH",outcome,"classIV eGFRlow triple",N,86-N,[a,b,t],[20-a,37-b,65-t])
    # The AEOI category in the EMA review, separately from the preferred term.
    add("ZENITH","thrombocytopenia AEOI","classIV eGFRlow infusion",13,73,[3,7,13],[17,30,40])
    save(rows,"safety_rank")
    save(extremes,"safety_rank_witness")
if __name__=="__main__":main()
