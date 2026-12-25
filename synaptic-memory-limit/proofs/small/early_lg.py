"""Early half of Eq. (19), Lahiri-Ganguli. Python 3, exact integers only.

At each left t, prove the bound for all f in [0,1/2], uniform
over all M<=3 models (two horizons), or all models (single horizon).
Monotonicity then extends through right t. See proof.md.
"""
from fractions import Fraction as F
from itertools import product, combinations
from math import comb, factorial

N = 8
D = 10**9
G = 50  # f steps of 1/G

def lower_exp_minus(t):
    # Taylor remainder has positive sign at order 17.
    return sum((-t)**k / factorial(k) for k in range(18))

def masses(t):
    p = D * lower_exp_minus(t)
    return [int(p * t**k / factorial(k)) for k in range(N)]

def bernstein_count(q, i, j):
    # Numerator at index j for the probability of one specified word of
    # q ones at f=(i+u)/G. Denominator G^N binomial(N,j).
    return sum(comb(q,a) * comb(N-q,j-a)
               * (i+1)**a * i**(q-a)
               * (G-i-1)**(j-a) * (G-i)**(N-q-j+a)
               for a in range(max(0,j-N+q), min(j,q)+1))

def word_scores(a, w, i, two):
    # Scores divided by D*G^2. The omitted, centered tail costs <=1-sum(a)/D.
    m0 = sum(v*b for v,b in zip(a,w)) * G - sum(a) * i
    if not two:
        return [2*m0*G, -2*m0*G]
    m1 = sum(v*b for v,b in zip(a[1:],w)) * G - sum(a) * i
    return [s*m0*G + r*(G-i)*m1 + u*i*(m1+a[0]*G)
            for s,r,u in product((-1,1), repeat=3)]

def prove(left, right, two):
    a = masses(left)
    assert min(a)>=0 and sum(a)<=D
    sets = list(combinations(range(8),3)) if two else [(0,1)]
    words = list(product((0,1),repeat=N))
    # For each word take the larger endpoint score for the allowed states
    # at each endpoint (i or i+1). The chord plus (1/G)^2/2 majorizes the
    # max of quadratics whose f^2 coefficients have magnitude <=2.
    def endpoint(i):
        table = [[0]*(N+1) for _ in sets]
        for word in words:
            q = sum(word)
            scores = word_scores(a, word, i, two)
            for states, row in zip(sets,table):
                row[q] += max(scores[k] for k in states)
        return table
    lhs = endpoint(0)
    ceiling = F(0)
    for i in range(G//2):
        rhs = endpoint(i+1)
        bc = [[bernstein_count(q,i,j) for q in range(N+1)] for j in range(N+1)]
        for j in range(N+2):
            # Multiply interpolation by word probability, in Bernstein form.
            # Coefficient j has denominator binomial(N+1,j)*G^N.
            b = bc[j] if j<=N else [0]*(N+1)
            c = bc[j-1] if j>0 else [0]*(N+1)
            val = max(sum(x*z+y*w for x,y,z,w in zip(l,r,b,c))
                      for l,r in zip(lhs,rhs))
            ceiling = max(ceiling,F(val,comb(N+1,j)*G**(N+2)*D))
        lhs = rhs
    upper = ceiling + F(1,2*G**2) + F(D-sum(a),D)
    lower = lower_exp_minus(right/(2 if two else 3))
    assert upper < lower
    print('M<=3' if two else 'all M', str(left), str(right),
          'upper ceil *10^6', -int((-upper*10**6)//1),
          'benchmark floor *10^6', int(lower*10**6))

if __name__ == '__main__':
    for two,ts in [(True, [100,150,180,195,200]), (False,[100,150,240,300])]:
        for l,r in zip(ts,ts[1:]):
            prove(F(l,100),F(r,100),two)
    print('PASS')
