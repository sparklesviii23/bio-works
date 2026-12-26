"""Optional symbolic equation generator. Requires SymPy, tested with 1.14.

The public entry points are templates(M), branches(template), systems(M).
They yield lazily. Full enumeration has very large combinatorial cost.
This program generates equations. It does not purport to isolate every
transcendental root numerically.
"""
from dataclasses import dataclass
from itertools import product, combinations
from functools import lru_cache
from math import factorial
from typing import NamedTuple
import sympy as sp

t=sp.Symbol("t",real=True)

def clean(exprs):
    return tuple(dict.fromkeys(sp.expand(f) for f in exprs if f!=0))

class Patch(NamedTuple):
    equations:tuple=()
    columns:tuple=()
    positive:tuple=()
    tests:tuple=()

class Ring:
    """Differentiate formal symbols in a polynomial ring by specified rules."""
    def __init__(self,x,forms):
        self.x=tuple(x)
        self.forms=forms  # symbol -> formal gradient mapping and actual function
        self.symbols=tuple(x)+(t,)+tuple(forms)

    @lru_cache(maxsize=1024)
    def derivative(self,f,j):
        z=self.x[j]
        return sp.expand(sp.diff(f,z)+sum(sp.diff(f,u)*du[z]
                         for u,(du,_) in self.forms.items() if z in du))

    @lru_cache(maxsize=1024)
    def determinant(self,equations,columns):
        if not equations:
            return sp.Integer(1)
        return sp.expand(sp.Matrix([[self.derivative(f,j) for j in columns]
                                   for f in equations]).det(method='domain-ge'))

    def tangent(self,patch,f,j):
        return self.determinant(patch.equations+(f,),patch.columns+(j,))

    def free(self,patch):
        return tuple(j for j in range(len(self.x)) if j not in patch.columns)

    def basis(self,polys):
        return sp.groebner(polys,*self.symbols,domain=sp.QQ,order='grevlex')

    def allowed(self,patch,extra):
        # Only prune identically impossible conditions. Never certify feasibility here.
        tests=patch.equations+patch.tests+extra
        G=self.basis(tests)
        if G.contains(sp.Integer(1)): return False
        for h in patch.positive:
            r=G.reduce(sp.expand(h))[1]
            if r.is_number and r<=0: return False
        return True

    def refine(self,patch,extra):
        """Yield regular patches, including passive equality tests."""
        extra=clean(extra)
        if not self.allowed(patch,extra): return
        free=self.free(patch)
        if not extra or not free:
            yield patch._replace(tests=clean(patch.tests+extra))
            return
        jets=front=extra
        promotions=[]
        while True:
            # Instead of all words, retain distinct formal polynomials.
            G=self.basis(jets)
            new=[]
            step=[]
            for B in front:
                for j in free:
                    d=self.tangent(patch,B,j)
                    if d!=0:
                        new.append(d)
                        step.append((B,j,d))
            if all(G.contains(d) for d in new): break
            promotions.extend(step)
            front=tuple(d for d in clean(new) if d not in jets)
            jets=jets+front
        if self.allowed(patch,jets):
            yield patch._replace(tests=clean(patch.tests+jets))
        for B,j,d in dict.fromkeys(promotions):
            sub=Patch(patch.equations+(B,),patch.columns+(j,),
                      patch.positive+(d*d,),patch.tests)
            yield from self.refine(sub,extra)

    def critical(self,patch,num,den):
        equations=[den*self.tangent(patch,num,j)-num*self.tangent(patch,den,j)
                   for j in self.free(patch)]
        yield from self.refine(patch,equations)

    def sample(self,patch):
        if not self.free(patch):
            yield patch
            return
        barrier=sp.prod(patch.positive)
        for sub in self.critical(patch,barrier,sp.Integer(1)):
            if len(sub.equations)>len(patch.equations):
                yield from self.sample(sub)

    def generate(self,eqs,positive,num,den=sp.Integer(1)):
        """Input positive conditions must include bounds and nonzero denominator."""
        start=Patch(positive=tuple(map(sp.sympify,positive)))
        for patch in self.refine(start,eqs):
            for critical in self.critical(patch,num,den):
                yield from self.sample(critical)

    def evaluate(self,expressions,values):
        functions={u:f for u,(_,f) in self.forms.items()}
        return [sp.simplify(sp.sympify(e).xreplace(functions).subs(values)) for e in expressions]

    def accepts(self,patch,values):
        assert len(patch.equations)==len(self.x)
        return (all(x==0 for x in self.evaluate(patch.equations+patch.tests,values))
               and all(x>0 for x in self.evaluate(patch.positive,values)))

def compositions(n):
    if n==0:
        yield ()
    for first in range(1,n+1):
        for rest in compositions(n-first): yield (first,)+rest

def patterns(M):
    for k in range(M//2+1):
        for r in compositions(M-2*k):
            for c in compositions(k):
                yield r,c

def complex_power(a,b,m):
    r,s=sp.Integer(1),sp.Integer(0)
    for _ in range(m):
        r,s=sp.expand(a*r-b*s),sp.expand(a*s+b*r)
    return r,s

def spectral(K,p,real,pairs):
    """Polynomial interpolation and characteristic constraints for one pattern."""
    M=K.rows
    x=list(K)+list(p)
    z=sp.Symbol('z')
    char=sp.Integer(1)
    E=[]; rows=[]; rhs=[]; positive=[]; forms={}
    for i,mult in enumerate(real+pairs):
        a=sp.Symbol(f'a{i}',real=True)
        b=sp.Symbol(f'b{i}',real=True) if i>=len(real) else sp.Integer(0)
        x.append(a)
        u=sp.Symbol(f'e{i}',real=True)
        forms[u]=({a:t*u},sp.exp(t*(a-1)))
        if b!=0:
            x.append(b)
            positive.append(b)
            char*=((z-a)**2+b*b)**mult
            C=sp.Symbol(f'c{i}',real=True)
            S=sp.Symbol(f's{i}',real=True)
            forms[C]=({b:-t*S},sp.cos(t*b))
            forms[S]=({b:t*C},sp.sin(t*b))
        else:
            char*=(z-a)**mult
            C,S=sp.Integer(1),sp.Integer(0)
        for j in range(mult):
            row=[]
            for m in range(M):
                if m<j: row.append((0,0)); continue
                q=factorial(m)//factorial(m-j)
                row.append(tuple(q*v for v in complex_power(a,b,m-j)))
            rows.append([r for r,s in row]); rhs.append(t**j*u*C)
            if b!=0:
                rows.append([s for r,s in row]); rhs.append(t**j*u*S)
    E.extend(sp.Poly(K.charpoly(z).as_expr()-char,z).all_coeffs())
    V=sp.Matrix(rows)
    assert V.shape==(M,M)
    D=sp.expand(V.det(method='domain-ge'))
    # Nonzero determinant also enforces distinct interpolation nodes.
    positive.extend([D**2,1+M*M+2*M-sum(v*v for v in x)])
    coef=V.adjugate(method='berkowitz')*sp.Matrix(rhs)
    H=sp.zeros(M,M)
    for a in reversed(coef):
        H=K*H+a*sp.eye(M)
    return Ring(x,forms),clean(E),tuple(positive),H,D

@dataclass
class Template:
    ring:Ring
    equations:tuple
    positive:tuple
    weak:tuple
    numerator:object
    denominator:object
    K:object
    p:object
    A:object
    w:object
    f:object

def stochastic_parameters(M):
    K=sp.Matrix(M,M,lambda i,j:sp.Symbol(f'k{i}_{j}',real=True))
    p=sp.Matrix([list(sp.symbols(f'p0:{M}',real=True))])
    return K,p

def templates(M):
    """Enumerate spectral patterns, output signs, prefix and row splits."""
    K,p=stochastic_parameters(M)
    stationary=tuple(K*sp.ones(M,1)-sp.ones(M,1))+(sum(p)-1,)+tuple(p*K-p)
    for real,pairs in patterns(M):
        ring,eq,pos,H,D=spectral(K,p,real,pairs)
        for a,l in product(range(M),range(M+1)):
            f=sum(K[a,j] for j in range(l))
            for splits in product(range(M),repeat=M):
                A=sp.zeros(M,M)
                weak=list(K)+list(p)
                for i,d in enumerate(splits):
                    for j in range(d): A[i,j]=K[i,j]
                    A[i,d]=f-sum(A[i,j] for j in range(d))
                    weak.extend([A[i,d],K[i,d]-A[i,d]])
                for signs in product([-1,1],repeat=M):
                    w=sp.Matrix(signs)
                    N=(2*p*(A-f*K)*H*w)[0,0]
                    yield Template(ring,eq+stationary,pos,clean(weak),N,D,K,p,A,w,f)

def branches(template):
    """Square equations with additional explicit sign and equality tests."""
    a=template
    for strict in product([False,True],repeat=len(a.weak)):
        extra=tuple(h for h,b in zip(a.weak,strict) if not b)
        pos=tuple(h for h,b in zip(a.weak,strict) if b)
        yield from a.ring.generate(a.equations+extra,a.positive+pos,a.numerator,a.denominator)

def systems(M):
    for template in templates(M):
        for patch in branches(template):
            yield template,patch

def root_count_bound(template,patch,age_ceiling):
    """Integer upper bound for accepted simple roots at an age <= age_ceiling.

    Use a nonnegative integer age_ceiling. The chart count replaces pi by 3
    in the denominator to avoid numerical conversion. This can be very loose.
    """
    assert isinstance(age_ceiling,int) and age_ceiling>=0
    ring=template.ring
    assert len(patch.equations)==len(ring.x)
    d0=max(1,max(int(sp.Poly(f,*ring.symbols).total_degree()) for f in patch.equations))
    c=sum(fun.func==sp.sin for du,fun in ring.forms.values())
    k=len(ring.forms)-c
    n=len(ring.x)+k
    d=(1+2*c)*d0
    for j in range(k,0,-1):
        d=max(d,(n-j)*(d-1)+3*j)
    return (1+(age_ceiling+2)//3)**c*(2*n+1)**k*d**n

def demos():
    x,y,u=sp.symbols('x y u',real=True)
    ring=Ring((x,y),{})
    patches=list(ring.generate(((3*y-1)**4,),(x,1-x),sp.Integer(1)))
    assert any(ring.accepts(p,{x:sp.Rational(1,2),y:sp.Rational(1,3)}) for p in patches)
    print('singular example',len(patches),'systems, representative (1/2,1/3)')
    rate=Ring((x,),{u:({x:-t*u},sp.exp(-t*x))})
    patches=list(rate.generate((),(x,1-x),x*u))
    assert any(rate.accepts(p,{t:2,x:sp.Rational(1,2)}) for p in patches)
    print('two-state open rate interval',len(patches),'systems, representative 1/2 at t=2')
    # Recover the two-free-variable ordered split on a+b<1 from
    # a real two-state template, with a generic nonuniform stationary law.
    a=next(tm for tm in templates(2) if tm.w[0]==1 and tm.w[1]==-1
           and tm.f==tm.K[0,0] and tm.A[0,0]==tm.K[0,0] and tm.A[1,0]==tm.K[1,0])
    rate,diff=sp.symbols('rate diff',real=True)
    lo=(rate+diff)/2; hi=(rate-diff)/2
    values=dict(zip(a.ring.x,[1-lo,lo,hi,1-hi,hi/rate,lo/rate,1,1-rate]))
    assert all(v==0 for v in a.ring.evaluate(a.equations,values))
    score=a.ring.evaluate([a.numerator/a.denominator],values)[0]
    assert sp.simplify(score-(rate-diff**2/rate)*sp.exp(-rate*t))==0
    point={rate:1/t,diff:0}
    assert all(sp.simplify(sp.diff(score,v).subs(point))==0 for v in (rate,diff))
    determinant=sp.hessian(score,(rate,diff)).det().subs(point)
    assert sp.simplify(determinant-2*t**2*sp.exp(-2))==0
    print('two-state generic split: critical Hessian determinant 2*t**2/e**2')
    simple=next(systems(1))
    a,patch=simple
    assert a.ring.accepts(patch,{v:1 for v in a.ring.x}|{t:1})
    print('single-state template',patch.equations,'bound',root_count_bound(a,patch,1))
    # A three-state cycle and its conjugate eigenvalue pair.
    K,p=stochastic_parameters(3)
    ring,eq,pos,H,D=spectral(K,p,(1,),(1,))
    cycle=sp.Matrix([[0,1,0],[0,0,1],[1,0,0]])
    val=dict(zip(list(K)+list(p),list(cycle)+[sp.Rational(1,3)]*3))
    val.update(dict(zip(ring.x[12:],[1,sp.Rational(-1,2),sp.sqrt(3)/2])))
    val[t]=0
    assert all(x==0 for x in ring.evaluate(eq,val))
    assert all(x>0 for x in ring.evaluate(pos,val))
    assert ring.evaluate(list(H/D),val)==list(sp.eye(3))
    print('three-state complex interpolation at zero')
if __name__=='__main__': demos()
