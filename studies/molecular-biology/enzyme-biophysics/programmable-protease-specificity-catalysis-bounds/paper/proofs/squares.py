"""Exact shared-square proof on 1 <= kappa < infinity. No dependencies.

Each dict maps (i,j) to the integer coefficient of U^i V^j. In the proof,
h=H/D splits at 7/11, t=V/(1+V) traverses one boundary segment.
All polynomial comparisons here are exact, without sampling or tolerances.
"""
if not __debug__:
    raise RuntimeError("Run with assertions enabled")


class Poly(dict):
    @staticmethod
    def cast(p):
        return p if isinstance(p, Poly) else Poly({(0, 0): p})

    def __add__(self, p):
        result = Poly(self)
        for k, a in self.cast(p).items():
            result[k] = result.get(k, 0) + a
        return Poly({k: a for k, a in result.items() if a})

    __radd__ = __add__

    def __neg__(self):
        return Poly({k: -a for k, a in self.items()})

    def __sub__(self, p):
        return self + -p

    def __rsub__(self, p):
        return p + -self

    def __mul__(self, p):
        result = Poly()
        for (i, j), a in self.items():
            for (k, l), b in self.cast(p).items():
                key = (i+k, j+l)
                result[key] = result.get(key, 0) + a*b
        return Poly({k: a for k, a in result.items() if a})

    __rmul__ = __mul__

    def __pow__(self, n):
        assert n == 2
        return self*self

    def at_end(self, power, at_split=False):
        # t=1 is V=infinity.  Divide out (1+V)^power and take the limit.
        return Poly({(i, 0): a for (i, j), a in self.items()
                     if j == power and (not at_split or i == 0)})


def verify():
    U, V = Poly({(1, 0): 1}), Poly({(0, 1): 1})
    D = 11*(1+U)
    for branch, H in enumerate([7*U, 7+11*U]):
        # Target ratio c/d.
        if branch == 0:
            c, d = 15*(D**2-H**2), 15*D**2-7*H**2
        else:
            c, d = 9*((3*D-H)**2-4*H**2), 9*(3*D-H)**2-4*H**2
        segments = [
            (H*(1+V), -H*V, D*(1+V)),
            (H*V, -H*(1+V), D*(1+V)),
            (H*((3*D+H)*(1+V)-(D+H)*V), 2*H*D*V, D*(3*D+H)*(1+V)),
            (-2*H*D*V, -H*((3*D-H)*(1+V)-(D-H)*V), D*(3*D-H)*(1+V))]
        for i, (X, Y, Z) in enumerate(segments, 1):
            # x=X/Z, y=Y/Z. Scale N-(c/d)W by 7d L(x,y) Z^4.
            L = 15*Z**2-13*Z*(X+Y)+7*X*Y
            P = (Z**2-X**2)*((Z**2-Y**2)+(Z-X-Y)*(3*Z-Y))
            Q = -(Z**2-X**2)*(Z**2-Y**2)
            R = (Z**2-Y**2)*((Z**2-X**2)+(Z-X-Y)*(3*Z-X))
            a = 7*d*(16*P+8*Q+R)-c*L*(7*Z*(4*Z-Y)-(4*X+Y)**2)
            b = 7*d*(4*P+17*Q+4*R)-c*L*(7*Z*(Z-X-Y)-(4*X+Y)*(X+4*Y))
            e = 7*d*(P+8*Q+16*R)-c*L*(7*Z*(4*Z-X)-(X+4*Y)**2)
            tr, det = a+e, a*e-b**2
            # Every retained nonzero coefficient is a positive integer.
            for poly, degree in ((tr, 4), (det, 8)):
                assert poly and all(0 <= j <= degree and v > 0
                                    for (_, j), v in poly.items())
                # V=0 coefficient gives strict positivity at all finite V.
                assert poly.at_end(0, at_split=(branch == 1))
            for split in ([False] if branch == 0 else [False, True]):
                assert tr.at_end(4, split)
                equal = (i in (1, 2) and (branch == 0 or split)) or (i == 4 and branch == 1)
                assert (not det.at_end(8, split)) == equal
                if equal:
                    # Rank one and null vector (1,s).
                    s = -1 if i == 4 else 1
                    assert not (a+s*b).at_end(4, split)
                    assert not (b+s*e).at_end(4, split)
            print('square branch', branch+1, 'segment', i,
                  'positive coefficients (trace, determinant)', len(tr), len(det))
    print('Shared-square constants and all boundary equality cases certified.')


if __name__ == '__main__':
    verify()
