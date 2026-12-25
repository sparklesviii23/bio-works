"""Exact certificate for the sector norm, valid for 0 <= sin^2(theta) <= 3/4."""
from fractions import Fraction as Q
from math import comb, factorial
from pathlib import Path


class Poly(dict):
    """Sparse polynomials with rational coefficients indexed by (s power, y power)."""
    def __init__(self, value=0):
        super().__init__(value if isinstance(value, dict) else {(0, 0): Q(value)})

    def __add__(self, other):
        p = self.copy()
        for key, v in Poly(other).items():
            p[key] = p.get(key, 0)+v
        return Poly(p)

    __radd__ = __add__

    def __neg__(self):
        return Poly({k:-v for k,v in self.items()})

    def __sub__(self, other):
        return self + (-other)

    def __rsub__(self, other):
        return (-self) + other

    def __mul__(self, other):
        p = {}
        for (i,j), v in self.items():
            for (a,b), w in Poly(other).items():
                key = (i+a, j+b)
                p[key] = p.get(key, 0)+v*w
        return Poly(p)

    __rmul__ = __mul__

    def weighted(self, shift):
        return Poly({(i,j):(i+shift)*v for (i,j),v in self.items()})

    def at_one(self):
        return Poly({(0,k):sum(v for (i,j),v in self.items() if j == k)
                     for k in set(j for i,j in self)})

    def check(self, name, n=40, m=32):
        assert all(i <= n and j <= m for i,j in self)
        # Convert one variable at a time to the degree-(n,m) Bernstein basis.
        left = [[sum(Q(comb(k,i),comb(n,i))*self.get((i,j),0)
                     for i in range(k+1))
                 for j in range(m+1)] for k in range(n+1)]
        least = min(sum(Q(comb(k,j),comb(m,j))*row[j] for j in range(k+1))
                    for k in range(m+1) for row in left)
        print(name, "min Bernstein coefficient floor times 10^9:", least*10**9//1)
        assert least > 0


data = iter(map(int,Path(__file__).with_name("parameters.txt").read_text().split()))
scale,n,m = next(data),next(data),next(data)
def read():
    return Poly({(i,j):Q(next(data),scale) for i in range(n+1) for j in range(m+1)})
B,G = read(),read()
assert next(data,None) is None
s,u = Poly({(1,0):Q(1)}),Poly({(0,1):Q(3,4)})
Bp,Gp = B.weighted(1),G.weighted(2)
D = B-Gp*Q(1,4)
E = Poly({(i,0):Q(2**i,factorial(i)) for i in range(19)})
H = Poly({(i,0):Q((i+1)*2**(i+2),factorial(i+2)) for i in range(19)})
eps=Q(1,10**10)
assert 2*Q(2**19,factorial(19)) < eps
assert 2*Q(20*2**21,factorial(21)) < eps
(H+u*G).check("c/s^2")
for h in (H,H+eps):
    for e in (E,E+eps):
        k=e+u*Gp*Q(1,4)
        R=(1-u)*(h*(s*s*G-Bp+2*s*D)-u*(G*Bp+D*D))-k*k
        R.check("residual")
(G+2*B-u*B*B+E*(Q(8,5)-Q(16,25)*u)).at_one().check("endpoint",n=0)
print("PASS")

print("M=7, upper angle range")
data = iter(map(int,Path(__file__).with_name("parameters7.txt").read_text().split()))
scale,n,m = next(data),next(data),next(data)
B,G = read(),read()
assert next(data,None) is None
u = Poly({(0,0):Q(65,100),(0,1):Q(17,100)})
Bp,F = B.weighted(1),G.weighted(2)*Q(1,4)
D = B-F
G.check("c/s^2")
((1-u)*(G*(1-Bp)-D*D)-u*F*F).check("residual")
K = 1-Q(2,3)*(u+(2*u-1)*(2*u-1))
(G-B*B-(E+eps)*K*K).at_one().check("endpoint",n=0)
print("PASS")
