"""Exact scalar bounds for the near-reversible estimate in tiny.md."""
from fractions import Fraction as Q
from math import comb, factorial, isqrt

# d=x-1. x exp(1-x)>= (1+d)sum_{k=0}^29(-d)^k/k!.
# Polynomial numerator of (.636 d^2 (1+F)-2x(1-F))/d^2.
L = [Q(0)]*31
for k in range(30):
    L[k] += Q((-1)**k,factorial(k))
    L[k+1] += Q((-1)**k,factorial(k))
C = Q(636,1000)
p = [Q(0)]*33
for k,v in enumerate(L):
    p[k+2] += C*v
    p[k] += 2*v
    p[k+1] += 2*v
p[2] += C
p[0] -= 2
p[1] -= 2
assert p[0]==p[1]==0
p = p[2:]
n = len(p)-1
mins = []
for a in range(-1,5):
    q = [sum(comb(k,j)*a**(k-j)*p[k] for k in range(j,n+1))
         for j in range(n+1)]
    bern = [sum(Q(comb(k,j),comb(n,j))*q[j] for j in range(k+1))
            for k in range(n+1)]
    mins.append(min(bern))
print("scalar margins, floored x10^9:",[v*10**9//1 for v in mins])
assert min(mins)>0

# Bound the integral by endpoint maxima on intervals with grid step 1/8.
def exp_low(x):
    return sum((-x)**k/factorial(k) for k in range(30))

def exp_high(x):
    return exp_low(x)+x**30/factorial(30)

def f_upper(x):
    square = (1+x)**2/(1-Q(2,3)*x+x*x)
    return Q(isqrt((10**16*square)//1)+1,10**8)

grid = [Q(j,8) for j in range(49)]+list(map(Q,[7,8,10,12,16,20]))
integral = 3*f_upper(grid[-1])*exp_high(grid[-1]/3)
for a,b in zip(grid,grid[1:]):
    integral += 3*max(f_upper(a),f_upper(b))*(exp_high(a/3)-exp_low(b/3))
print("integral ceil x10^9:",-((-integral*10**9)//1))
assert integral < Q(44,10)

# Bounds for powers and remainder sums of the resolvent expansion.
ehi, pilo, rhi, q = Q(272,100), Q(314,100), Q(1061,1000), Q(1,999)
assert rhi**2>Q(9,8)
assert ehi/pilo*Q(3,4)*Q(44,10)<Q(29,10)
assert ehi/pilo*Q(3,4)*Q(44,10)*rhi<Q(31,10)
for j,target in ((2,21),(3,23),(4,24)):
    assert ehi/pilo*Q(9,4)*rhi**(j-1)/(1-q*rhi*rhi)<Q(target,10)

# Schur complement and completion of the square.
a = Q(565,1000)
assert a*a > C/2
k = 1/(1-Q(21,10)*q)
l = Q(31,10)+k*(a+Q(23,10)*q)*Q(29,10)
b = C+Q(24,10)*q+(k-1)*a*a+k*(2*a*Q(23,10)*q+(Q(23,10)*q)**2)
den = 1-k*q*Q(29,10)**2
assert den>0
result = b+q*l*l/den
print("coefficient ceil x10^9:", -((-result*10**9)//1))
assert result < Q(665,1000) < 2/(3+q)
print("PASS")
