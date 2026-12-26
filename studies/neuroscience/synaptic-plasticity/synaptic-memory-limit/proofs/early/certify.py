"""Rigorous weighted history bound. Only exact integers enter the certificate."""
from math import comb, factorial
from functools import lru_cache
from itertools import product
from collections import Counter

# Bits are written most recent first. Each pattern fixes its ones only.
rules = [
    ('1',),
    ('10','01'),
    ('100','011'),
    ('0110','1001','1010','1100'),
    ('011','101','110'),
    ('01011','01100','10100','11000'),
    ('01011','01100','10101','10110','11000'),
    ('010110','011000','101001','101010','101100','110000')
]
# Integers p stand for p/1200. Only trial witnesses for lower bounds.
trials = [[600],[400],list(range(500,513)),[561,562],[600],[579,580],[600],[590,591]]

def classes(rule):
    n = len(rule[0])
    def value(x):
        return int(any(all(not int(b) or a for a,b in zip(x,r)) for r in rule))
    c = {x:value(x) for x in product((0,1), repeat=n)}
    while True:
        v = {x:(c[x], c[(0,)+x[:-1]], c[(1,)+x[:-1]]) for x in c}
        idx = {u:i for i,u in enumerate(sorted(set(v.values())))}
        if len(idx)==len(set(c.values())):
            return len(idx)
        c = {x:idx[v[x]] for x in c}

def mask(pattern):
    return sum(int(a)<<i for i,a in enumerate(pattern))
def subset_values(w):
    v=[0]
    for x in w:
        v += [y+x for y in v]
    return v
def mix(a,b,j):
    return [comb(j,i)*a**(j-i)*b**i for i in range(j+1)]
def multiply(A,B):
    C=[0]*(len(A)+len(B)-1)
    for i,a in enumerate(A):
        for j,b in enumerate(B):
            C[i+j]+=a*b
    return C

class Cover:
    def __init__(self,n,den,num,allowed):
        self.n=n
        self.N=N=n+1
        self.den=den
        self.num=num
        self.count=Counter()
        self.ones=tuple(k.bit_count() for k in range(2**N))
        self.known={}
        self.vectors=[]
        for i in allowed:
            pattern=tuple(map(mask,rules[i]))
            assert len(rules[i][0])<=n
            truth=tuple(k for k in range(2**N) if any(k&p==p for p in pattern))
            self.known[truth]=i
            for p in trials[i]:
                inc=[p**k*(1200-p)**(N-k) for k in self.ones]
                self.vectors.append(tuple(sum(inc[k]*(1200*((k>>j)&1)-p) for k in truth)
                                          for j in range(N)))
        self.scale=1200**(N+1)

    @lru_cache(maxsize=256)
    def vertices(self,a,b,d):
        n = self.n
        h = (n+1)*self.den-self.num
        # Power series tail bounded by t^n/n! * (n+1)/(n+1-T).
        raw = []
        for i in range(n+1):
            factor = h if i<n else (n+1)*self.den
            v = d**(n-i) * factorial(n)//factorial(i) * factor
            raw.append([v*z for z in multiply(mix(a,b,i),mix(1,1,n-i))])
        V=[]
        for w in zip(*raw):
            vals=subset_values(w)
            best=max(sum(x*y for x,y in zip(w,v)) for v in self.vectors)
            V.append((vals,best))
        return V

    @lru_cache(maxsize=512)
    def basis(self,q,m):
        N=self.N
        return [multiply(mix(q,q+1,i),mix(m-q,m-q-1,N-i)) for i in range(N+1)]

    def check(self,a,b,d,q,m):
        self.count['visited']+=1
        N=self.N
        verts=self.vertices(a,b,d)
        candidate=None
        sign_locked=True
        for vals,_ in verts:
            low=q*vals[-1]; high=low+vals[-1]
            if any(low<x*m<high for x in vals):
                sign_locked=False; break
            signs=tuple(i for i,x in enumerate(vals) if x*m>=high)
            if signs not in self.known or (candidate is not None and candidate!=signs):
                sign_locked=False; break
            candidate=signs
        if sign_locked:
            self.count['rule'+str(self.known[candidate])]+=1
            return
        probs=self.basis(q,m)
        scale=m**(N+1)
        # One common lower rule must work for all t-vertices, or convex
        # interpolation of maxima would point the wrong way. Check below.
        maxima=[]
        for vals,_ in verts:
            low=q*vals[-1]; high=low+vals[-1]
            L=[0]*(N+1); R=[0]*(N+1)
            for x,k in zip(vals,self.ones):
                y=x*m
                if y>low:
                    L[k]+=y-low
                    if y>high:
                        R[k]+=y-high
            poly=[0]*(N+2)
            for P,l,r in zip(probs,L,R):
                for i,z in enumerate(P):
                    poly[i]+=z*l
                    poly[i+1]+=z*r
            maxima.append(max((x*self.scale+comb(N+1,i)-1)//comb(N+1,i)
                               for i,x in enumerate(poly)))
        if all(y<=best*scale for y,(_,best) in zip(maxima,verts)):
            for v in self.vectors:
                if all(y<=scale*sum(vals[1<<i]*x for i,x in enumerate(v))
                       for y,(vals,_) in zip(maxima,verts)):
                    self.count['dominated']+=1
                    return
        if m>2**22:
            raise ValueError((a/d,b/d,q/m,(q+1)/m,self.count))
        if (b-a)*m>5*d:
            self.check(2*a,a+b,2*d,q,m)
            self.check(a+b,2*b,2*d,q,m)
        else:
            self.check(a,b,d,2*q,2*m)
            self.check(a,b,d,2*q+1,2*m)

# Times in thousandths. Each tuple lists n, t_left, t_right and valid rules.
intervals = (
    (5,0,811,[0,2]),
    (6,811,812,[1,2]),
    (6,812,815,[1]),
    (6,815,816,[1,3]),
    (6,816,826,[3]),
    (6,826,827,[3,4]),
    (6,827,1296,[4]),
    (7,1296,1297,[4,5]),
    (8,1297,1415,[5]),
    (8,1415,1420,[5,7]),
    (8,1420,1440,[7]),
    (8,1440,1450,[6,7]),
    (8,1450,1670,[6])
)

if __name__=='__main__':
    states=[classes(r) for r in rules]
    print('states',states)
    for n,lo,hi,r in intervals:
        c=Cover(n,1000,hi,r)
        c.check(lo,hi,1000,0,2)
        print(lo,hi,'n',n,'rules',r,'states',max(states[i] for i in r),
              'leaves',(c.count['visited']+1)//2)
    print('PASS')
