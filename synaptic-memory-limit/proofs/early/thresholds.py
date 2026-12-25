"""Proof intervals via rational Bernstein forms and positive Taylor terms."""
from math import comb, factorial
from fractions import Fraction as Q
from certify import multiply

def G(t,f):
    v=t+t*t/2
    return 4*f*(1-f)*(1+f*v-f*f*(1+v))

def bound_star(t,a,b):
    v=t+t*t/2
    F=[a,b]; Qf=[1-a,1-b]
    lin=multiply(F,[1,1])
    sq=multiply(F,F)
    inner=[p+v*z-(1+v)*s for p,z,s in zip([1,2,1],lin,sq)]
    poly=multiply(multiply(F,Qf),inner)
    if all(4*x < comb(4,i) for i,x in enumerate(poly)):
        return
    if b-a<Q(1,10**12):
        raise ValueError('star bound failed')
    bound_star(t,a,(a+b)/2)
    bound_star(t,(a+b)/2,b)

def serial(t,f):
    u=f*(1-f)
    return 4*u/(1-u)*sum((1-f)*u**j*t**(2*j)/factorial(2*j)
                         +u**(j+1)*t**(2*j+1)/factorial(2*j+1) for j in range(7))

if __name__=='__main__':
    lo=Q('0.6320655860')
    hi=Q('0.6320655862')
    bound_star(lo,Q(0),Q(1,2))
    if G(hi,Q('0.41747779'))<=1:
        raise ValueError('G witness failed')
    print('0.6320655860 < t_star < 0.6320655862')
    if serial(Q('0.656661161'),Q('0.39815473'))<=1:
        raise ValueError('serial lower bound failed')
    print('Three-state serial beats exp(-t) for all t >= 0.656661161')

def bound_serial(t,a,b):
    # Positive Bernstein coefficients for 1-u minus upper numerator.
    # After j=6 the ratio within either positive series is below 1/2.
    f=[a,b]; q=[1-a,1-b]; u=multiply(f,q)
    def elevate(poly):
        m=16-(len(poly)-1)
        return multiply(poly,[comb(m,i) for i in range(m+1)])
    P=[comb(16,i)-x for i,x in enumerate(elevate(u))]
    power=u
    for j in range(7):
        X=elevate(multiply(power,q))
        power=multiply(power,u)
        Y=elevate(power)
        c=4 if j<6 else 8
        P=[p-c*(t**(2*j)*x/factorial(2*j)+t**(2*j+1)*y/factorial(2*j+1))
           for p,x,y in zip(P,X,Y)]
    if min(P)>0:
        return
    if b-a<Q(1,10**12):
        raise ValueError('serial upper bound failed')
    bound_serial(t,a,(a+b)/2)
    bound_serial(t,(a+b)/2,b)

if __name__=='__main__':
    bound_serial(Q('0.65666116015'),Q(0),Q(1,2))
    if serial(Q('0.65666116016'),Q('0.39815473'))<=1:
        raise ValueError('serial tighter lower bound failed')
    print('0.65666116015 < t_three < 0.65666116016')
