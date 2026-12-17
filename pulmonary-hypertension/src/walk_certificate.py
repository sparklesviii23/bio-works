"""Rigorous sign bounds with shared study omissions and rounded odds intervals.

All vertices use rational arithmetic. Decimal logarithms are correctly rounded
and enlarged outwards. All optimization uses interval enclosures.
"""
from trial_prediction import original,save,np,pd
from fractions import Fraction as F
from decimal import Decimal as D, localcontext
from itertools import product,combinations
import mpmath as mp
from functools import lru_cache

iv=mp.iv
iv.dps=35
def around(x,fn):
    with localcontext() as c:
        c.prec=62
        a=D(x.numerator)/D(x.denominator)
        v=fn(a)
        # Input decimal values and offsets are exact at this precision.
        assert F(a)==x and abs(v)<100
        return F(v)-F(1,10**56),F(v)+F(1,10**56)
def log_bounds(q,d):
    return around(q-d,lambda a:a.ln())[0],around(q+d,lambda a:a.ln())[1]
def sd_bounds(q,d):
    return around(q+d,lambda a:1/a.sqrt())[0],around(q-d,lambda a:1/a.sqrt())[1]

def domains(d,ci=True):
    # For 19 ordinary rows, link the published confidence interval and inverse
    # variance weight to y=log odds and s=standard error. Enlarge the domain
    # to include either z=1.96 or the 97.5th normal percentile.
    z0=F(19599639,10**7);z1=F(196,100)
    P=[];X=[]
    for i,r in d.iterrows():
        x,w,o,l,h=[F(str(r[k])) for k in ['change','weight','odds','lo','hi']]
        x1=x-F(1,20);x2=x+F(1,20)
        X.append([x1,x2])
        y1,y2=log_bounds(o,F(1,200))
        if r.censored:
            P.append(list(product([y1,y2],[F(0),F(1,10)])))
            continue
        a,b=sd_bounds(w,F(1,20))
        constraints=[(-1,0,-y1),(1,0,y2),(0,-1,-a),(0,1,b)]
        if ci:
            L,U=log_bounds(l,F(1,200));G,H=log_bounds(h,F(1,200))
            constraints+=[(-1,z0,-L),(1,-z1,U),(-1,-z1,-G),(1,z0,H)]
        points=[]
        for (u,v,r1),(t,z,r2) in combinations(constraints,2):
            determinant=u*z-t*v
            if determinant:
                y=(z*r1-v*r2)/determinant
                s=(u*r2-t*r1)/determinant
                if all(U*y+V*s<=R for U,V,R in constraints):points.append((y,s))
        assert len(points)>=3
        P.append(list(dict.fromkeys(points)))
    return X,P

@lru_cache(maxsize=40000)
def num(x):
    return iv.mpf(x.numerator)/x.denominator
def interval(points):
    return iv.mpf([num(min(points)).a,num(max(points)).b])
def negative(x):return bool(x.b<0)
def positive(x):return bool(x.a>0)
def grad(X,Y,S,blocks,rare):
    # Numerator only. Center coordinates to reduce dependency errors.
    x=[interval(v)-20 for v in X]
    y=[interval(v)+iv.mpf('0.85') for v in Y]
    s=[interval(v) for v in S]
    w=[a if f else 1/a**2 for a,f in zip(s,rare)]
    n=len(x)
    cost=iv.mpf(0)
    gx=[iv.mpf(0)]*n;gy=[iv.mpf(0)]*n;gw=[iv.mpf(0)]*n
    for group in blocks:
        train=[i for i in range(n) if i not in group]
        T=sum(w[i] for i in train)
        m=sum(w[i]*x[i] for i in train)/T
        a=sum(w[i]*y[i] for i in train)/T
        V=sum(w[i]*x[i]**2 for i in train)-T*m**2
        B=sum(w[i]*x[i]*y[i] for i in train)-T*m*a
        assert positive(V)
        b=B/V
        db=iv.mpf(0);dm=iv.mpf(0);da=iv.mpf(0)
        for i in group:
            u=x[i]-m
            v=y[i]-a
            e=b*u-v
            f=b*u*(b*u-2*v)
            cost+=w[i]*f
            gx[i]+=2*w[i]*b*e
            gy[i]-=2*w[i]*b*u
            gw[i]+=f
            db+=2*w[i]*e*u
            dm-=2*w[i]*b*e
            da+=2*w[i]*b*u
        for i in train:
            u=x[i]-m
            v=y[i]-a
            gx[i]+=w[i]*(dm/T+db*(v-2*b*u)/V)
            gy[i]+=w[i]*(da/T+db*u/V)
            gw[i]+=(dm*u+da*v)/T+db*u*(v-b*u)/V
    gs=[g if r else -2*g/v**3 for g,v,r in zip(gw,s,rare)]
    return cost,gx,gy,gs,sum(w)

def value(X,P,blocks,rare):
    return grad(X,[[q[0] for q in t] for t in P],[[q[1] for q in t] for t in P],blocks,rare)

def reduce_bounds(X,P,blocks,rare):
    # At a global maximum on the product of polygons each row lies on the
    # exposed face in the direction of that row's gradient. Remove vertices
    # that cannot belong to this face, then repeat on the smaller hull.
    rounds=0
    while True:
        cost,gx,gy,gs,W=value(X,P,blocks,rare)
        XX=[];PP=[]
        rounds+=1
        for x,t,a,b,c in zip(X,P,gx,gy,gs):
            XX.append([max(x)] if positive(a) else [min(x)] if negative(a) else x)
            PP.append([r for r in t if not any(negative(b*num(r[0]-v[0])+c*num(r[1]-v[1])) for v in t if r!=v)])
        assert all(PP)
        if XX==X and P==PP:break
        X,P=XX,PP
        assert rounds<100
    # Mean value bound from each candidate vertex in the product set. Linear
    # extrema over the convex hull occur at vertices even for uncertain derivatives.
    X0=[];P0=[];correction=iv.mpf(0);candidates=[]
    for x,t,a,b,c in zip(X,P,gx,gy,gs):
        h=[(max((a*num(z-r)).b for z in x),r) for r in x]
        k=[(max((b*num(z[0]-r[0])+c*num(z[1]-r[1])).b for z in t),r) for r in t]
        j=min(h,key=lambda e:float(e[0]))
        i=min(k,key=lambda e:float(e[0]))
        X0.append([j[1]]);P0.append([i[1]])
        correction+=j[0]+i[0]
        if len(x)>1:candidates.append((float(j[0]),"walk",len(X0)-1,0))
        if len(t)>1:
            spread=[(max(v[f] for v in t)-min(v[f] for v in t))*max(abs(float(w.a)),abs(float(w.b))) for f,w in enumerate((b,c))]
            candidates.append((float(i[0]),"joint",len(P0)-1,int(np.argmax(spread))))
    v0=value(X0,P0,blocks,rare)[0]
    bound=(v0+correction)/W
    info=dict(iterations=rounds,free_walk=sum(len(x)>1 for x in X),
        free_pair=sum(len(t)>1 for t in P),remaining_vertices=sum(map(len,P)),
        numerator_center=float(v0.a),allowance=float(correction.b),upper=float(bound.b),
        verified=negative(bound))
    return info,X,P,v0+correction,max(candidates,default=None)

def main():
    d=original()
    X,P=domains(d)
    out=[]
    for key in ["study","drug"]:
        g=d[key].to_numpy()
        blocks=[np.where(g==v)[0].tolist() for v in sorted(set(g))]
        rare=d.censored.tolist()
        total=value(X,P,blocks,rare)[-1]
        leaves=[]
        def prove(x,p,path):
            info,x,p,upper,choice=reduce_bounds(x,p,blocks,rare)
            info['upper']=float((upper/total).b)
            if info['verified']:
                leaves.append(dict(omitted=key,box="root"+path,**info))
                return
            assert len(path)<20 and choice
            _,axis,j,coord=choice
            if axis=="walk":
                left=min(x[j]);right=max(x[j]);mid=(left+right)/2
                for c,z in enumerate([[left,mid],[mid,right]]):
                    prove(x[:j]+[z]+x[j+1:],p,path+str(c))
            else:
                pair=p[j]
                mid=(max(v[coord] for v in pair)+min(v[coord] for v in pair))/2
                cuts=[]
                for l,r in combinations(pair,2):
                    if (l[coord]-mid)*(r[coord]-mid)<0:
                        t=(mid-l[coord])/(r[coord]-l[coord])
                        cuts.append(tuple((1-t)*a+t*b for a,b in zip(l,r)))
                for c,z in enumerate([-1,1]):
                    part=list(dict.fromkeys([v for v in pair if (v[coord]-mid)*z>=0]+cuts))
                    prove(x,p[:j]+[part]+p[j+1:],path+str(c))
        prove(X,P,"")
        print(key,len(leaves),max(v['upper'] for v in leaves),flush=True)
        out.extend(leaves)
    save(out,"trial_sign")

if __name__=="__main__":main()
