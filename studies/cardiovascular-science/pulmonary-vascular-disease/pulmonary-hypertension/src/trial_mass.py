"""Exact lower limits on the upper tail of convex allocation scores."""
from common import np,pd,save
from trial_predict import frames
from fractions import Fraction as F
import itertools,math

def limit(df,tag):
    a=df[df.y1+df.y0>0].reset_index(drop=True)
    y=tuple(map(int,a.y1))
    m=tuple(map(int,a.y1+a.y0))
    assert np.all(np.array(m)<=np.minimum(a.n1.to_numpy(),a.n0.to_numpy()))
    def weight(v):
        return math.prod(math.comb(q.n1,k)*math.comb(q.n0,D-k) for q,D,k in zip(a.itertuples(),m,v))
    w={u:weight(u) for u in itertools.product(*[range(v+1) for v in m]) if sum(u)==sum(y)}
    mid=[j for j in range(len(m)) if 0<y[j]<m[j]]
    cc=[2*sum(m)+1 if y[k]==m[k] else -2*sum(m)-1 if y[k]==0 else 0 for k in range(len(y))]
    mx=0
    pair=''
    if len(mid)==2:
        i,j=mid
        def step(k):
            v=list(y);v[i]+=k;v[j]-=k;return tuple(v)
        left=0;right=0
        while step(-left-1) in w:left+=1
        while step(right+1) in w:right+=1
        # A convex function on a line has one whole side with values at
        # least as large as at its central point. Use the smaller side mass.
        l=sum(w[step(-k)] for k in range(1,left+1))
        r=sum(w[step(k)] for k in range(1,right+1))
        mx=min(l,r)
        cc[i]=1 if r<=l else -1
        pair=' '.join((a.study.iloc[i],a.study.iloc[j]))
    else:assert len(mid)<=1
    # A linear score witnesses the lower bound. The extreme coordinates
    # take priority over a direction along the single free face.
    def value(u):return sum(x*b for x,b in zip(u,cc))
    achieved=sum(v for u,v in w.items() if value(u)>=value(y))
    assert achieved==w[y]+mx
    p=F(w[y],sum(w.values()));b=F(achieved,sum(w.values()))
    return dict(comparison=tag,support=len(w),obs=' '.join(map(str,y)),trials=' '.join(a.study),
                mass_fraction=str(p),point=float(p),convex_fraction=str(b),convex=float(b),
                line=pair,linear_witness=' '.join(map(str,cc)),any_5_percent=p<=F(1,20))
if __name__=="__main__":
    df=pd.DataFrame([limit(d,k) for k,d in frames()])
    print(df.iloc[[0,1,2,9,10],[0,1,4,5,6,7]])
    save(df,'trial_mass')

