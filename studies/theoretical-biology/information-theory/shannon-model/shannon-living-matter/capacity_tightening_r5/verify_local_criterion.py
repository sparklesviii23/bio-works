#!/usr/bin/env python3
"""Rational comparisons for the conditional theorem and abstract example.
Does not certify the hypotheses for the untruncated DNA system."""
from fractions import Fraction as Q
from math import comb

def require(cond):
    if not cond:
        raise ArithmeticError('comparison failed')

def discounted(K,m,gamma,z):
    rho=Q(3127,1000)
    require(K>=11 and 0<z<1 and gamma*z>rho and m>=1)
    def series(q):
        return q**(K+1)/(1-q)
    return z*gamma**(m-1)*(28*series(1/(gamma*z))+2*series(rho/(gamma*z)))

def main():
    require(comb(10,4)*2**10==215040)
    require(comb(9,4)*2**10==129024)
    require(129024<131072<200000<=215040)
    require(131072**99>Q(319,100)**1000)
    require(Q(319,100)>Q(3127,1000))
    require(discounted(500,20,Q(335,100),Q(999,1000))<Q(489,10**6)<Q(1,1000))
    require(194774395-176264646==18509749)
    require(194764745-177576697==17188048)
    print("Conditional local test and abstract example comparisons passed.")

if __name__=='__main__':
    main()
