#!/usr/bin/env python3
"""Supplement to verify_all_certificates_r4.py. Only the span conversion."""
from fractions import Fraction as Q

def require(test):
    if not test:
        raise ArithmeticError('span comparison failed')

def main():
    t=Q(100668,100000)
    rho=Q(3127,1000)
    require(t**224>2 and t**2606>=2**25)
    def span(k):
        x=30*t**(224*(k-1)-630)
        return 2*k-(-x.numerator//x.denominator)
    require(span(11)==1356274 and 10**63<span(100)<10**64)
    for b,p,c in [(Q(339,100),19,121),(Q(38,10),8,74)]:
        require(t**224*(rho/b)**p<1)
        require(28/(1-1/b)+2*rho/(1-rho/b)<c)
        print(f'[EXACT BOUND] beta >= {b}, discounted tail < {c} (33/S)^(1/{p}) for S >= S_11')
    require(194774395-176134910==18639485)
    require(194764745-177378539==17386206)

if __name__=='__main__':
    main()
