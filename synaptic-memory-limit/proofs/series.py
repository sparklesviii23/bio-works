"""Exact finite terms in series.md. Only uses Python standard-library rationals."""
from fractions import Fraction as Q
from itertools import product
from math import factorial
from argparse import ArgumentParser


def compositions(k, budget):
    if k == 1:
        yield (budget,)
        return
    for v in range(budget + 1):
        for suffix in compositions(k-1, budget-v):
            yield (v,) + suffix


def balanced(m, d):
    """Enumerate the first m−1 rows. Balance determines the last row."""
    for flat in compositions(m*(m-1)+1, d):
        rows = [flat[i*m:(i+1)*m] for i in range(m-1)]
        last = tuple(sum(row)-sum(r[j] for r in rows) for j, row in enumerate(rows))
        if min(last) >= 0 and sum(last) <= flat[-1]:
            yield rows + [last + (flat[-1]-sum(last),)]


def matvec(a, x):
    return [sum(r*y for r, y in zip(row, x)) for row in a]


def split(rows, h):
    """Return exact greedy score and a maximizing frequency."""
    order = sorted(range(len(h)), key=h.__getitem__, reverse=True)
    total = sum(map(sum, rows))
    breaks = {Q(0), Q(1)}
    for row in rows:
        n = sum(row)
        if n:
            prefix = 0
            for j in order:
                prefix += row[j]
                breaks.add(Q(prefix, n))
    mean = sum(matvec(rows, h))/total
    best = (Q(0), Q(0))
    for f in breaks:
        reward = 0
        for row in rows:
            left = f*sum(row)
            for j in order:
                take = min(row[j], left)
                reward += h[j]*take
                left -= take
                if not left:
                    break
        best = max(best, (2*(reward/total-f*mean), f))
    return best


def finite(m, d, r, t):
    """No symmetry reduction is needed except bit exchange and readout negation."""
    assert m >= 2 and d >= 1 and r >= 0 and t >= 0
    best, witness, count = -1, None, 0
    for rows in balanced(m, d):
        count += 1
        K = [[Q(v,sum(row)) for v in row] if sum(row) else
             [Q(i == j) for j in range(m)] for i,row in enumerate(rows)]
        for rest in product((-1,1), repeat=m-1):
            w = (1,) + rest
            if min(w) == 1:
                continue
            h = list(map(Q,w))
            for k in range(r, 0, -1):
                h = [x+Q(t)*y/k for x,y in zip(w,matvec(K,h))]
            score, f = split(rows, h)
            if score > best:
                best = score
                witness = (rows, w, f)
    return best, witness, count


def bracket(m, d, r, t):
    t = Q(t)
    best, witness, count = finite(m,d,r,t)
    # e^(-t) enclosure from a longer positive exponential series.
    n = max(30, 2*int(t)+2, r)
    partial = sum(t**k/factorial(k) for k in range(n+1))
    rem = t**(n+1)/factorial(n+1)/(1-t/(n+2))
    tail = min(Q(1), t**(r+1)/factorial(r+1))
    lo = max(Q(0), best/(partial+rem)-tail)
    hi = min(Q(1), best/partial+tail+(4+2*t)*2*m**3/d)
    return best, witness, count, lo, hi


def tests():
    assert len(list(balanced(2, 4))) == 9
    assert len(list(balanced(3, 2))) == 9
    assert finite(3,4,0,0)[0] == 1
    assert finite(2,4,10,Q(1,2))[0] == 1
    # Values from independent integer enumeration of a 2-state grid.
    for t in (Q(0),Q(1,2),Q(2)):
        for r in (0,1,2,5):
            direct = Q(0)
            for a in range(5):
                for b in range(5-a):
                    c = 4-a-2*b
                    if c < 0 or not b:
                        continue
                    u,v = Q(b,a+b),Q(b,b+c)
                    # Max covariance with a binary output for a two-point row.
                    for f in [u, 1-v]:
                        s = (a+b)*min(u*(1-f), f*(1-u)) + (b+c)*min(v*f,(1-f)*(1-v))
                        poly = sum((t*(1-u-v))**k/factorial(k) for k in range(r+1))
                        direct = max(direct, s*abs(poly))
            assert finite(2,4,r,t)[0] == direct
    print("PASS balanced arrays, zero age and independent two-state checks")


if __name__ == "__main__":
    p = ArgumentParser(description=__doc__)
    p.add_argument("--test", action="store_true")
    p.add_argument("--states", type=int, default=3)
    p.add_argument("--mass", type=int, default=4)
    p.add_argument("--order", type=int, default=7)
    p.add_argument("--age", type=Q, default=Q(1))
    args = p.parse_args()
    if args.test:
        tests()
    else:
        best, witness, count, lo, hi = bracket(args.states,args.mass,args.order,args.age)
        print("arrays", count, "finite coefficient",best)
        print("witness (integer rows, weights, frequency)",witness)
        print("guaranteed envelope interval",lo,hi)
