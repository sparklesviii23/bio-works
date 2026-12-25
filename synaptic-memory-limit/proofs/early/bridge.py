"""Independent extension from .785 through .812. Run after cross.py."""
from cross import *

def low(l,h,f,g):
    # All arguments rational.
    u=f*(1-f); U=g*(1-g)
    q=1-g; Qmax=1-f
    u0=Q(6,25)
    R0=u0/(1-u0)*sum(Q(3,5)*u0**j*l**(2*j)/factorial(2*j)
                     +u0**(j+1)*l**(2*j+1)/factorial(2*j+1) for j in range(4))
    prod=multiply([f,g],[1-f,1-g])
    core=[x-y+(l+l*l/2)*z for x,y,z in zip([1,2,1],multiply([f,g],[f,g]),prod)]
    delta=max(x/comb(4,i) for i,x in enumerate(multiply(prod,core)))-R0
    A=l+l*l/2-g*eh(l); C=1-g*eh(h); D=1+l-(1-f)*eh(h)
    minus=max(Q(0),(1-f)*eh(h)-1-h*h/2)
    H=max(Q(0),(g*eh(l)-l-l**3/6)/(1-U))
    k=l**3/6
    need=delta+minus*U**2
    if not min(A,C,D,k-minus)>0: return 'sign'
    if need<=0:return None
    x=need/C; y=need/D; z=need/A; v=U*U+need/(k-minus)
    d2=1-(z/q+x)/f**2
    if d2<=0: return 'd2'
    rho=u-x-v/(q*d2)
    if rho<=0:return 'rho'
    upper=minus/(1-U)
    L=l**4/24; N=l**5/120
    if min(q*q-y,q**3-y,q-U*g-v-y)<0:return 'mass'
    if Qmax*upper>(q*q-y)*(k+u*N)+(q**3-y)*(L+N)+(q-U*g-v-y)*u*L:return 'neg'
    if D-U*upper<U*H/(q*d2):return '00'
    if rho*(A-U*H)<(U*g+v)*H:return 'last'
    return None



def outer(n,T):
    c=Cover(n,1000,T,[0,1])
    c.scale*=19
    c.vectors=[tuple(19*x for x in v) for v in c.vectors]
    u=Q(6,25); q=Q(3,5)
    vec=[c.scale*u**(1+i//2)*(q if i%2==0 else u)/(1-u) for i in range(n)]+[Q(0)]
    assert all(x.denominator==1 for x in vec)
    c.vectors.append(tuple(map(int,vec)))
    return c
@lru_cache(maxsize=2048)
def parameters(a,b,c,d):
    l=Q(a,S); h=Q(b,S); f=Q(c,S); g=Q(d,S)
    assert Q(785,1000)<=l<h<=Q(812,1000) and Q(37,100)<=f<g<=Q(480,1000)
    # Bernstein upper bound for delta, using the serial witness on later cells.
    ff=[f,g]; qq=[1-f,1-g]
    prod=multiply(ff,qq)
    time=h if l<Q(6568,10000) else l
    witness=Q(1,4)
    if l>=Q(6568,10000):
        u0=Q(6,25)
        witness=u0/(1-u0)*sum(Q(3,5)*u0**j*l**(2*j)/factorial(2*j)
                             +u0**(j+1)*l**(2*j+1)/factorial(2*j+1) for j in range(4))
    core=[x-y+(time+time*time/2)*z for x,y,z in zip([1,2,1],multiply(ff,ff),prod)]
    delta=ceil(max(x/comb(4,i) for i,x in enumerate(multiply(prod,core)))-witness)
    U=g*(1-g); un=f*(1-f)
    # a is increasing in t, b is decreasing. d is bounded without monotonicity.
    A=floor(l+l*l/2-g*eh(l))
    B=floor(1+h*h/2-(1-f)*eh(h))
    C=floor(1-g*eh(h))
    D=floor(1+l-(1-f)*eh(h))
    K=floor(l**3/6-l**4/24); L=floor(l**4/24)
    assert min(B,C,D,K,L)>0
    assert f*el(h)-h-h**3/6>h**4/24
    H=ceil((g*eh(l)-l-l**3/6)/(1-U))
    return (delta,A,B,C,D,K,L,H, floor(un),ceil(U), floor(1-g), floor(f*f),
            ceil(g*g), floor(f**3), floor(un*f), ceil(U*g), ceil((1-f)**3*g*g),
            ceil(U*U), c)

def search(a,b,c,d,z,Z):
    P=parameters(a,b,c,d)
    key=test(P,z,Z,a,b,c,d)
    if not key and Z-z<20_000_000_000:
        if all(test(P,z,Z,a,b,c,d,i,8) for i in range(8)):
            key='split'
    if key:
        counts[key]+=1
        return
    if (d-c)<5000 and (b-a)<5000 and (Z-z)<50000:
        print('failed cell',a,b,c,d,z,Z,P,counts)
        raise ValueError('failed')
    # Balance the three cell widths, shrinking broad z intervals before f,t.
    if Z-z>max(12*(d-c),3*(b-a)):
        j=(z+Z)//2
        search(a,b,c,d,z,j); search(a,b,c,d,j,Z)
    elif b-a>4*(d-c):
        j=(a+b)//2
        search(a,j,c,d,z,Z); search(j,b,c,d,z,Z)
    else:
        j=(c+d)//2
        search(a,b,c,j,z,Z); search(a,b,j,d,z,Z)



if __name__=='__main__':
    for t in (790,795,800,805,810,812):
        T=Q(t,1000); l=t-5 if t<812 else 810
        g=int(1000/eh(T))
        search(l*S//1000,t*S//1000,416*S//1000,g*S//1000,0,S//8)
        c=outer(7,t)
        for q in list(range(38))+list(range(46,50)): c.check(l,t,1000,q,100)
        for q in range(g,460): c.check(l,t,1000,q,1000)
        print(t,'HIGH PASS',counts,flush=True)
    for t in range(786,813):
        h=Q(t,1000); l=h-Q(1,1000)
        c=outer(7,t)
        start=3845 if t<=794 else 3940
        for q in range(3800,start):
            c.check(t-1,t,1000,q,10000)
        for i in range(start,4160):
            reason=low(l,h,Q(i,10000),Q(i+1,10000))
            if reason: raise ValueError((t,i,reason))
        print(t,'LOW PASS',flush=True)

def upper_vs_or(t,a,b):
    # Positive Bernstein coefficients for (1-u) OR2 minus serial upper numerator.
    f=[a,b]; q=[1-a,1-b]; u=multiply(f,q)
    def elevate(poly):
        m=20-(len(poly)-1)
        return multiply(poly,[comb(m,i) for i in range(m+1)])
    P=[(comb(20,i)-x)*16*(1+t)/27 for i,x in enumerate(elevate(u))]
    power=u
    for j in range(9):
        X=elevate(multiply(power,q))
        power=multiply(power,u)
        Y=elevate(power)
        c=4 if j<8 else 8
        P=[p-c*(t**(2*j)*x/factorial(2*j)+t**(2*j+1)*y/factorial(2*j+1))
           for p,x,y in zip(P,X,Y)]
    if min(P)>0:
        return
    if b-a<Q(1,10**12):
        raise ValueError('serial upper bound failed')
    upper_vs_or(t,a,(a+b)/2)
    upper_vs_or(t,(a+b)/2,b)

if __name__=='__main__':
    from thresholds import serial
    l=Q('0.7922838934'); h=Q('0.7922838936')
    if serial(l,Q('0.40396011'))<=16*(1+l)/27:
        raise ValueError('serial witness failed')
    upper_vs_or(h,Q(0),Q(1,2))
    print('0.7922838934 < serial-OR2 crossing < 0.7922838936')
