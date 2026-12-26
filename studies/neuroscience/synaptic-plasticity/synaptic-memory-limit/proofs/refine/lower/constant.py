"""Rational enclosures for the maximum of v*sum_{n odd, n>0} exp(-n^2 v)."""
from fractions import Fraction as Q
from math import factorial, isqrt

# No binary floating point and no external dependencies.
scale=10**50
def down(x): return Q((x*scale).__floor__(),scale)
def up(x): return -down(-x)

def negative_exp(x):
    assert 0<=x<=81
    z=x/128
    p=sum((-z)**j/factorial(j) for j in range(40))
    l=down(p)
    h=up(p+z**40/factorial(40))
    assert 0<l<=h
    return down(l**128),up(h**128)

def D_and_derivative(v):
    assert Q(99,100)<=v<=1
    # n>=11. Individual terms of D and of |(vD)'| are dominated
    # by n^2 e^(-.99 n^2). The successive ratio is less than 1/2.
    tail=Q(242,2**119)
    lo,hi=Q(0),tail
    dl,dh=-tail,Q(0)
    for n in range(1,11,2):
        x=v*n*n
        l,h=negative_exp(x)
        lo+=l; hi+=h
        dl+=min((1-x)*l,(1-x)*h)
        dh+=max((1-x)*l,(1-x)*h)
    return (lo,hi),(dl,dh)

def atan_inv(m):
    p=sum(Q((-1)**j,(2*j+1)*m**(2*j+1)) for j in range(40))
    return p,p+Q(1,81*m**81)

def machine_constants():
    # Machin's identity from the arctangent addition formula.
    a,b=atan_inv(5); c,d=atan_inv(239)
    root=isqrt(3*scale**2)
    return (16*a-4*d,16*b-4*c),(Q(root,scale),Q(root+1,scale))

def enclosures():
    a=Q('0.9972653787252169637707807034')
    b=Q('0.9972653787252169637707807035')
    Da,ga=D_and_derivative(a)
    Db,gb=D_and_derivative(b)
    assert ga[0]>0>gb[1]
    # D is decreasing. Multiply its lower and upper bounds by those on v.
    l=a*Db[0]; h=b*Da[1]
    (p,P),(r,R)=machine_constants()
    return {'v*':(a,b), 'max vD(v)':(l,h),
            'C':(8*l/(3*R*P**2),8*h/(3*r*p**2)),
            'L*':(12*p**2/b,12*P**2/a)}

def decimal(x,n):
    m=10**n
    return f'{x//m}.{x%m:0{n}d}'

if __name__=='__main__':
    if not __debug__: raise RuntimeError('Assertions must be enabled')
    for name,(l,h) in enclosures().items():
        n=27 if name!='L*' else 24
        low=(l*10**n).__floor__()
        high=(h*10**n).__ceil__()
        assert low>0 and high-low<=2
        print(decimal(low,n),'<',name,'<',decimal(high,n))
