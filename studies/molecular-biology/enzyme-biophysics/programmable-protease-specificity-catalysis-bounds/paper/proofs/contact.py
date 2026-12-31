"""Sharp stability radius for two tail constraints. Run after verify.py."""
from fractions import Fraction as Q
from functools import lru_cache
from itertools import permutations, product
from math import comb
from pathlib import Path
import json
from verify import P, deriv, ev, radius, certify

if not __debug__:
    raise RuntimeError('Assertions required')
# B12, B14, B17 and identity, as coefficient arrays for increasing powers.
F = tuple(tuple(P[k]) for k in (12,14,17,-1))
FP = tuple(tuple(deriv(p)) for p in F)
A = Q('.652'), Q('.720')
B = Q('.89'), Q('.94')
X0,Y0 = Q('.712'), Q('.165')
R = Q('.041')
def mul(f,g):
    v=[Q(0)]*(len(f)+len(g)-1)
    for i,c in enumerate(f):
        for j,d in enumerate(g):
            v[i+j]+=c*d
    return tuple(v)

@lru_cache(None)
def bern(f,segment):
    """Bernstein coefficients on segment, retaining the padded degree."""
    l,h=segment
    d=len(f)-1
    v=[sum(f[j]*comb(j,i)*l**(j-i) for j in range(i,d+1))*(h-l)**i
       for i in range(d+1)]
    return [sum(v[i]*Q(comb(k,i),comb(d,i)) for i in range(k+1))
            for k in range(d+1)]

def sign(pi):
    return (-1)**sum(a>b for i,a in enumerate(pi) for b in pi[i+1:])

def det3bern(ids):
    # Rows F(a), F'(a), F(b). Laplace expansion by last row.
    terms=[]
    for i,j,k in permutations(ids):
        if i>j:continue
        minor=tuple(u-v for u,v in zip(mul(F[i],FP[j]),mul(F[j],FP[i])))
        s=sign([ids.index(t) for t in (i,j,k)])
        terms.append(([s*v for v in bern(minor,A)],bern(F[k],B)))
    return [sum(r[i]*s[j] for r,s in terms) for i in range(40) for j in range(21)]

def det4bern(t):
    # Rows F(a),F'(a),F(t),F'(t) for fixed t.
    h=[Q(0)]*40
    for i,j,k,l in permutations(range(4)):
        coeff=sign((i,j,k,l))*ev(F[k],t)*ev(FP[l],t)
        for m,c in enumerate(mul(F[i],FP[j])):h[m]+=coeff*c
    return bern(tuple(h),A)

def rows(seg):
    return list(zip(*(bern(f,seg) for f in F[:3])))

def weights(v,w,y):
    # Numerators of the two interior weights and their common denominator.
    return (w[2]/2-y*w[1],y*v[1]-v[2]/2,v[1]*w[2]-v[2]*w[1])

def lower():
    # Contact matrix, numerator of c14, and D'(b) numerator signs.
    assert min(det3bern((0,1,2)))>0
    assert max(det3bern((0,3,2)))<0
    assert max(det4bern(B[0]))<0 and min(det4bern(B[1]))>0
    strips=[('.124','.150','.667'),('.150','.170','.660'),
            ('.170','.190','.655'),('.190','.206','.652')]
    prev=Y0-R
    for lo,hi,left in strips:
        lo,hi,left=map(Q,(lo,hi,left))
        assert lo==prev<hi and A[0]<=left<A[1]
        prev=hi
        av=rows((left,A[1]))
        # At a=left, sign of determinant implies b(a)>.92.
        assert ev_from_bern(det4bern(Q('.92')),(left-A[0])/(A[1]-A[0]))<0
        for y in (lo,hi):
            # All three weight numerators positive over the whole rectangle.
            for v,w in product(av,rows(B)):
                r,s,d=weights(v,w,y)
                assert min(r,s,d-r-s)>0
            # At the two end faces check the 12-tail span after clearing d.
            v=av[0]
            for w in rows((Q('.92'),B[1])):
                r,s,d=weights(v,w,y)
                assert r*v[0]+s*w[0]>(X0+R)*d
            v=av[-1]
            for w in rows(B):
                r,s,d=weights(v,w,y)
                assert r*v[0]+s*w[0]<(X0-R)*d
    assert prev==Y0+R
    print('Lower contact family certified on the closed square of radius .041')

def ev_from_bern(coeffs,u):
    n=len(coeffs)-1
    return sum(c*comb(n,i)*u**i*(1-u)**(n-i) for i,c in enumerate(coeffs))

def sub(u,v):
    return tuple(a-b for a,b in zip(u,v))

def upper_arc():
    # A two-atom upper optimizer beyond the transition.
    seg=(Q('.599'),Q('.5994'))
    one=(Q(1),)+(Q(0),)*20
    h=sub(one,F[3])
    U,V=(sub(one,F[j]) for j in (0,2))
    an=sub(V+(Q(0),)*19,mul(h,FP[2]))
    cn=sub(mul(h,FP[0]),U+(Q(0),)*19)
    # D''(z) after removing -z^10(1-z)^2 and the common denominator.
    # B12'' and B17'' leave factors (1-z)^5(11-19z) and z^5(16-19z).
    f=mul(tuple(Q((-1)**j*comb(5,j)*12*comb(20,12)) for j in range(6)),(11,-19))
    g=(Q(0),)*5+(Q(16*17*comb(20,17)),Q(-19*17*comb(20,17)))
    test=Q(0),seg[1]
    assert min(a*z+c*w for (a,c),(z,w) in product(zip(bern(an,seg),bern(cn,seg)),
                                                    zip(bern(f,test),bern(g,test))))>0
    assert ev(U,seg[0])/ev(V,seg[0])>(1-X0+R)/(1-Y0-R)
    # w=(1-x)/U=(1-y)/V, so 1-Y0-R <= w <= (1-X0+R)/U(.5994).
    wlo,whi=1-Y0-R,(1-X0+R)/ev(U,seg[1])
    assert 0<wlo<whi<1
    assert 1-whi*(1-ev(P[13],seg[0]))>Q(1,2)
    assert 1-wlo*(1-ev(P[14],seg[1]))<Q(1,2)
    print('Two-atom upper branch certified on the entire remaining wedge')

class I:
    # Rational closed interval arithmetic.
    def __init__(self,l,h=None):
        self.l=l
        self.h=l if h is None else h
        assert self.l<=self.h
    def __add__(self,b):
        return I(self.l+b.l,self.h+b.h)
    def __sub__(self,b):
        return I(self.l-b.h,self.h-b.l)
    def __mul__(self,b):
        t=[x*y for x in (self.l,self.h) for y in (b.l,b.h)]
        return I(min(t),max(t))
    def __truediv__(self,b):
        assert b.l>0
        return self*I(1/b.h,1/b.l)

def upper(data):
    node1,node2,_=map(Q,data['locations'])
    assert Q('.599')<node1-radius<node1+radius<Q('.5994')
    def tail(k,a):return I(ev(P[k],a-radius),ev(P[k],a+radius))
    one=I(Q(1))
    u,v=[one-tail(k,node1) for k in (12,17)]
    U,V=[one-tail(k,node2) for k in (12,17)]
    det=u*V-U*v
    assert det.l>0
    threshold=(u*I(1-Y0)-v*I(1-X0))/(u+v)
    print('Stability radius',float(threshold.l),float(threshold.h))
    # Exact comparisons against rational endpoints, not floating output.
    assert Q('.0403687265194')<threshold.l<threshold.h<Q('.0403687265195')<R
    for i,j in product((-1,1), repeat=2):
        X,Y=I(1-X0-i*R),I(1-Y0-j*R)
        u1,u2=(X*V-U*Y)/det,(u*Y-X*v)/det
        assert min(u1.l,(one-u1-u2).l)>0
        for k in (13,14):
            z=one-u1*(one-tail(k,node1))-u2*(one-tail(k,node2))
            if k==13:assert z.l>Q(1,2)
            else:assert z.h<Q(1,2)
    print('Fixed-node upper weights, slack inequalities and first exit certified')

def main():
    data=json.loads(Path(__file__).with_name('witnesses.json').read_text())
    for name in ('mean_low','mean_high'):
        w=data[name]
        certify(name,w)
        dx,dy=(Q(w['dual'][j]) for j in (2,1))
        expected=(('1.103648945322','.367363771779') if name=='mean_low'
                  else ('.248710870210','.304277510914'))
        assert all(abs(q-Q(out))+radius<Q(1,2*10**12)
                   for q,out in zip((dx,dy),expected))
        print(name,'gradient',expected)
    lower()
    upper(data['mean_high'])
    upper_arc()

if __name__=='__main__':main()
