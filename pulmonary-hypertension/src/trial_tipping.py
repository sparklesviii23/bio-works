"""Exact sensitivity of a conditional test to changes of the trial contrasts."""
from trial_contrast import trials
from fractions import Fraction as F
import math
from common import np,pd,save

def support():
    d=trials()
    d=d[(d.column=='deaths')&(d.y0+d.y1>0)]
    rows=[]
    for row in d.itertuples():
        m=row.y0+row.y1
        assert m<=min(row.n0,row.n1)
        opts=[(k-row.y1,math.comb(row.n1,k)*math.comb(row.n0,m-k)) for k in range(m+1)]
        rows.append((row.study,F(row.dx),opts))
    rows.sort(key=lambda t:len(t[2]))
    ids=[v[0] for v in rows]; x=[v[1] for v in rows]
    outcomes=[]
    def f(i,q,t,w):
        o=rows[i][2]
        if i+1==len(rows):
            if o[0][0]<=-q<=o[-1][0]:
                a,v=o[-q-o[0][0]]
                outcomes.append((t+[a],w*v))
        else:
            for a,v in o:f(i+1,q+a,t+[a],w*v)
    f(0,0,[],1)
    K=np.array([k for k,w in outcomes],dtype=np.int64)
    W=[w for k,w in outcomes]
    assert len(W)==18273 and (K.sum(axis=1)==0).all()
    return ids,x,K,W

def numerator(x,K):
    L=math.lcm(*[t.denominator for t in x])
    return K@np.array([int(t*L) for t in x],dtype=np.int64),L

def prob(y,W):
    return min(F(1),F(2*min(sum(w for z,w in zip(y,W) if z>=0),
                            sum(w for z,w in zip(y,W) if z<=0)),sum(W)))

def sweep(x,K,W,j,left,right):
    # Enumerate both open intervals and all ties by moving x[j].
    z=x.copy();z[j]=F(0)
    y,L=numerator(z,K)
    roots={left:[0,0],right:[0,0]}
    plus=minus=0
    for v,b,w in zip(y,K[:,j],W):
        if b==0:
            plus+=(v>=0).item()*w;minus+=(v<=0).item()*w
        else:
            r=F(-int(v),int(b)*L)
            if left<=r<=right:roots.setdefault(r,[0,0])[int(b>0)]+=w
            if (r<left)==(b>0):plus+=w
            else:minus+=w
    vals=[];last=None
    for r in sorted(roots):
        down,up=roots[r]
        if last is not None:vals.append(((last+r)/2,plus,minus))
        vals.append((r,plus+up,minus+down))
        plus+=up-down;minus+=down-up
        last=r
    return vals

def bounds(x,K,W,ti,tj,lo1,hi1,lo2,hi2):
    # Conditional tail is nondecreasing in the first component.
    assert (K[:,ti]>=0).all()
    total=sum(W)
    records=[]
    for b in sorted({lo1,hi1}):
        z=x.copy()
        z[ti]=b
        for c,h,l in sweep(z,K,W,tj,lo2,hi2):
            records.append((min(2*h,2*l,total),b,c,h,l))
    mn,a,b,_,_=min(records);mx,g,h,_,_=max(records)
    # Both inclusive tails are upper semicontinuous. If the large tail changes
    # sides, a point has both tails >= 1/2. Find an exact tie on a vertical slice.
    if mx<total and 2*max(v[3] for v in records)>=total and 2*max(v[4] for v in records)>=total:
        for _,r,s,top,bot in records:
            if r==hi1 and 2*top>=total:
                z=x.copy();z[tj]=s
                for c,p,q in sweep(z,K,W,ti,lo1,hi1):
                    if min(p,q)*2>=total:
                        mx,g,h=total,c,s
                        break
                if mx==total:break
        assert mx==total
    for val,u,v in [(mn,a,b),(mx,g,h)]:
        z=x.copy();z[ti]=u;z[tj]=v
        assert prob(numerator(z,K)[0],W)==F(val,total)
    return dict(cases=len(records),min_p=float(F(mn,total)),max_p=float(F(mx,total)),
                min_x1=str(a),min_x18=str(b),max_x1=str(g),max_x18=str(h))

def main():
    ids,x,K,W=support()
    out=[]
    for air in [-335,-105]:
        z=x.copy()
        ti,tj=ids.index(1),ids.index(18)
        z[ids.index(4)]=F(air)
        for tag,i,j in [('fixed',0,0),('first',1,0),('APATH',0,1),('rectangle',1,1)]:
            a,b=(F(-608),F(-184)) if i else (z[ti],z[ti])
            c,d=(F(-306),F(138)) if j else (z[tj],z[tj])
            out.append(dict(AIR=air,variable=tag,**bounds(z,K,W,ti,tj,a,b,c,d)))
    save(out,'trial_tipping')
    print(pd.DataFrame(out).to_string(index=False))
if __name__=="__main__":
    main()

