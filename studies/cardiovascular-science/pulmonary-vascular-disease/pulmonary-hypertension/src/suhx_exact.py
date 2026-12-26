"""Sharp permutation tails with a missing marker and a missing animal."""
from missing_panel import data,assignment,S
from fractions import Fraction as F
from common import np,pd,save
from math import isqrt,comb,sqrt
import itertools

D=10**14
SQUARE=11
directions={
    'unrestricted':[29211,35145,33282,18155,25597,9723,-34979,-25764,-20111,-13171,0,-57089],
    'within range':[0,28466,51117,0,25383,27364,-27364,-11894,-34159,0,-3083,-55830]}
minimum=[-1]*6+[1]*6

def normalize(x):
    a=list(map(F,x));m=sum(a)/len(a)
    h=[q-m for q in a];sq=sum(q*q for q in h)
    assert len(h)==12 and sq>0
    z=[]
    for q in h:
        f=11*q*q/sq
        t=isqrt(int(D*D*f))
        z.append((t,t+1) if q>=0 else (-t-1,-t))
    return z

def load(x):
    # The finite input is the decimal representation of the aggregate value in each animal.
    totals=np.zeros((12,2),dtype=object)
    for name in S:
        if name not in ("YAP1","WWTR1"):
            totals+=np.asarray(normalize(map(str,x[name])),dtype=object)
    a=[F(str(p)) if np.isfinite(p) else None for p in x.WWTR1]
    obs=[v for v in a if v is not None]
    m=sum(obs)/11
    assert a[-1] is None and all(t>m for t in a[:6]) and all(t<m for t in a[6:-1])
    return totals,a[:-1],m

def thresholds(base,known,point,H):
    # None denotes the positive limiting value. Bounds are integers in units 1/D.
    value=[0]*11+[1] if point is None else known+[point]
    Y=base+np.asarray(normalize(value),dtype=object)
    return (np.maximum(H,0).astype(object)@Y + np.minimum(H,0).astype(object)@Y[:,::-1]).astype(np.int64)

def normals():
    # A row places +1 on displaced cases and -1 on displaced controls.
    a=assignment()
    H=np.rint((a[0]-a)*3).astype(np.int64)
    assert H.shape==(924,12) and len({tuple(x) for x in H})==924
    assert (H[:,:6]>=0).all() and (H[:,6:]<=0).all() and (H[0]==0).all()
    assert (H.sum(axis=1)==0).all()
    return H

def witness(H,need,w):
    # w is a raw direction for MINUS the missing standardized YAP1 vector.
    t=np.asarray(normalize(w),dtype=object)
    l=np.maximum(H,0).astype(object)@t+np.minimum(H,0).astype(object)@t[:,::-1]
    diff=l-need[:,::-1].astype(object)
    assert (diff[-1,1]<0) and (diff[0]==0).all()
    yes=(diff[1:,0]>0);no=(diff[1:,1]<0)
    assert (yes|no).all()
    return int(yes.sum())+1,min(np.maximum(diff[1:,0],-diff[1:,1]))/D

def certificate(H,need,limit,collect=None):
    # Upper bound in the radius-sqrt(11) ball by an exhaustive partition.
    TT=list(map(int,need[:,0]))
    length=list(map(int,(H*H).sum(1)))
    ok=[j for j in range(1,len(H)) if TT[j]<=0 or TT[j]**2<=11*D**2*length[j]]
    scale=np.sqrt(np.maximum(1,length))
    A=H/scale[:,None]
    b=need[:,0]/(D*scale*sqrt(11))
    ok.sort(key=lambda i:-b[i])
    nodes=0;deep=0;drops=0;empty=0;farthest=0
    def branch(sel,items,count):
        nonlocal nodes,deep,drops,empty,farthest
        nodes+=1; deep=max(deep,len(sel))
        if count>limit:
            if collect is not None:
                collect.append(tuple(sel));return
            raise ValueError("Upper bound is too small")
        if sel:
            # Floating point only chooses a nonnegative combination.
            z=np.zeros(12);wt=np.zeros(len(sel))
            for _ in range(34):
                gain=0.
                for i,j in enumerate(sel):
                    delta=max(-wt[i],b[j]-A[j]@z)
                    z+=delta*A[j];wt[i]+=delta
                    gain=max(abs(delta),gain)
                if gain<1e-10:break
            lam=[max(0,int(round(wt[i]/scale[j]*10**9))) for i,j in enumerate(sel)]
            q=[sum(k*int(H[j,a]) for k,j in zip(lam,sel)) for a in range(12)]
            B=sum(k*TT[j] for k,j in zip(lam,sel))
            Q=sum(k*k for k in q)
            assert B>0 and Q>0
            rho=11*D*D*Q-B*B
            if rho<0:
                empty+=1;return
            def reject(j):
                # Exact support of the ball cut by q.z >= B/D.
                n=length[j];m=sum(k*int(v) for k,v in zip(q,H[j]))
                if m>=0 and 11*D*D*m*m>=B*B*n:return False
                v=Q*TT[j]-m*B
                return v>0 and v*v>rho*(Q*n-m*m)
            left=[j for j in items if not reject(j)]
            drops+=len(items)-len(left)
            if count+len(left)<=limit:
                farthest=max(farthest,count+len(left));return
            # The order affects speed only. It never removes an inequality.
            cosine=A[left]@(np.array(q)/sqrt(Q))
            offset=B/(sqrt(Q*11)*D)
            gap=np.where(cosine>=offset,1.,
                         cosine*offset+np.sqrt(np.maximum(0,(1-offset**2)*(1-cosine**2))))-b[left]
            items=[left[i] for i in np.argsort(gap,kind="stable")]
        while count+len(items)>limit:
            branch(sel+[items[0]],items[1:],count+1)
            items=items[1:]
        farthest=max(farthest,count+len(items))
    branch([],ok,1)
    return dict(possible=len(ok)+1,root_pruned=len(H)-len(ok)-1,nodes=nodes,max_depth=deep,removed=drops,
                empty_nodes=empty,upper=max(farthest,limit if len(ok)+1>limit else len(ok)+1))

def main():
    H=normals()
    x=data()
    base,known,m=load(x)
    obsmax=max(known);obsmin=min(known)
    # The high endpoint is farther from the mean and favours all swaps.
    assert obsmax-m>=m-obsmin
    rows=[];ws=[]
    for mode in directions:
        extremum=None if mode=='unrestricted' else obsmax
        relaxed=thresholds(base,known,extremum,H)
        assert relaxed[-1,0]>0 and int(relaxed[-1,0])**2>11*D*D*12
        lower=thresholds(base,known,obsmin,H)
        point=F(10**6) if extremum is None else extremum
        upper=thresholds(base,known,point,H)
        a,e=witness(H,lower,minimum)
        b,f=witness(H,upper,directions[mode])
        assert a==1 and b==(85 if extremum is None else 24)
        for tag,k,p,w,gap in [('minimum',a,obsmin,minimum,e),('maximum',b,point,directions[mode],f)]:
            ws.append(dict(assumption=mode,endpoint=tag,one_sided=k,score_margin=gap,
                      WWTR1_fill=float(p),YAP1_raw_direction=' '.join(str(-i) for i in w)))
        cert=certificate(H,relaxed,b)
        assert cert['upper']==b
        rows.append(dict(assumption=mode,denominator=len(H),min_count=2*a,max_count=2*b,pmin=2*a/924,
                         pmax=2*b/924,**cert))
        print(rows[-1],flush=True)
    save(rows,"suhx_exact");save(ws,"suhx_exact_witness")
if __name__=="__main__":
    main()

