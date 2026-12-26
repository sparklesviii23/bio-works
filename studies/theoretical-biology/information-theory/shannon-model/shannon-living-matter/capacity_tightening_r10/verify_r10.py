"""Pomirleanu Vlad-Andrei. Integer and rational checks for the threshold theorem."""
from fractions import Fraction as F
from collections import defaultdict
from pathlib import Path
from hashlib import sha256

def check(p):
    if not p:
        raise ValueError("certificate failure")

def ceil(x):
    return -(-x.numerator//x.denominator)

st=((100,144,128,88),(145,184,217,128),(130,224,184,144),(58,130,145,100))
hp={3:350,4:350,5:330,6:400,7:420,8:430,9:450,10:460,12:500,14:510,16:530,18:550,20:570,25:610,30:630}
def cost(n):
    k=max(i for i in hp if i<=n)
    return hp[k]+((n**2606//k**2606).bit_length()-1)//25

q=F(1045,1000)
a=F(245,10000)
g=F(1,2000000)
c=F(18,10)
f=F(172,1000)
b=F(94,10000)
t=F(100668,100000)
z=q*q/16
v=(1023,1507,1533,1000)
L=F(1107,100)
def potential(base,col,bound):
    check(min(col)==1000)
    for x,row in zip(col,st):
        check(sum(base**s*y for s,y in zip(row,col))<=bound*x)
    check(z*bound<1)

def moments():
    check(t**2606>=2**25)
    potential(t,v,L)
    short=[cost(i) for i in range(3,30)]
    check(min(short)==330)
    scale=10**9
    limits=[scale*sum(h<s-400 for h in short) for s in range(-5,1031)]
    # For long loops, count all integers from one to the upper radius.
    x=30*scale
    for s in range(1031,224*45+1):
        x=ceil(x*t)
        limits.append(x)
    states={(i,1,-5*(i in (0,3))):1 for i in range(4)}
    B=D=F(0)
    for k in range(1,46):
        total=0
        nxt=defaultdict(int)
        for (i,r,s),n in states.items():
            total+=n*limits[s+5]
            if k==45:continue
            for j in range(4):
                if i==j and r==3:continue
                nxt[j,r+1 if i==j else 1,s+st[i][j]]+=n
        h=c*z**k*total/scale
        B+=h
        D+=2*k*h
        states=nxt
    R=z*L
    h=c*z*F(sum(v),1000)*30*t**(-1030)*R**45
    B+=h/(1-R)
    D+=2*h*(46/(1-R)+R/(1-R)**2)
    B,D=(1-3*z)*B,(1-3*z)*D-6*z*B
    print('upper moment millionths',ceil(B*10**6),ceil(D*10**6))
    check(B<=b and D<=f)

def main():
    path=Path(__file__).resolve().parent.parent/'formal/DNA/SantaLucia.lean'
    check(sha256(path.read_bytes()).hexdigest()=='1bcb5bdc687735a771ada5ab963d1f5092e819174644ca557f7ae4eed633f789')
    moments()
    check(q*(1-a)*(1-g)**343*(1-2*b)>=1)
    check(64*a*(1-a)**6*(1-g)**(343*36)*(1-f)*(1-2*b)**3>=1)
    check(c*(1-a)**6*(1-g)**(343*64)*(1-f)**2>=1)
    check(g*4**12*(1-a)**3*(1-g)**(343*32)*(1-f)>=q**33)


def baseline():
    start=(0,1,0,0)
    states=[start]
    edges=[]
    for i,r,j,d in states:
        row=[]
        for letter in range(4):
            k=r+1 if i==letter else 1
            if k>3:continue
            if letter==2 and k==3:
                if j==3:continue
                h,u=j+1,0
            elif j and d<9:
                h,u=j,d+1
            else:
                h,u=0,0
            state=(letter,k,h,u)
            if state not in states:states.append(state)
            row.append(states.index(state))
        edges.append(row)
    x=[1]*len(states)
    for _ in range(100):
        x=[sum(x[j] for j in row) for row in edges]
    y=[sum(x[j] for j in row) for row in edges]
    check(len(x)==275 and max(x)<=2*min(x))
    check(all(3951362080211206*s<=10**15*t<=3951362080211207*s for s,t in zip(x,y)))
    print('baseline',len(x),min(10**15*t//s for s,t in zip(x,y)),max(ceil(F(10**15*t,s)) for s,t in zip(x,y)),ceil(F(max(x),min(x))*10000))

def logs(x):
    check(1<=x<=4)
    r=(x-1)/(x+1)
    v=sum(2*r**i/i for i in range(1,140,2))
    return v,v+2*r**141/(141*(1-r*r))

def rate(x):
    a=x*10**20//1
    y=F(a,10**20)
    h=F(a+1,10**20)
    return logs(y)[0]/logs(F(2))[1],logs(h)[1]/logs(F(2))[0]

def other():
    baseline()
    lam=F(3951362080211206,10**15)
    high=lam+F(1,10**15)
    lower=lam*(1-b)
    check(lower>F(3914,1000))
    # Disjoint groups of four in the run constraint
    tilt=F(2,3)
    mass=(2+2*tilt)**4-2-2*tilt**4
    check(mass**5<F(3902,1000)**20*tilt**8)
    check((2+2*tilt)**4<4*mass)
    check(F(3914,3902)**1000>F(3,2)**7)
    check(8*F(3902,3914)**1000<F(1,2))
    u=F(10081,10000)
    y=(1023,1650,1685,1000)
    potential(u,y,F(141,10))
    check(u**2606>=2**30)
    for base in (t,u):
        for d in range(331,632):
            check(2*sum(cost(i)<d for i in range(3,30))<=base**d)
        check(60<=base**630)
    R=z*L
    A=c*z*F(sum(v),2000)/(1-R)
    D=c*z*F(sum(y),2000)/(1-z*F(141,10))
    check(A<F(128,100) and R<F(756,1000))
    check(D<F(8741,1000))
    print('constant D millionths',ceil(D*10**6))
    check(F(30**6)*32<=u**(630*5))
    # Failure at zero of the same moment budget
    from itertools import product
    count=0
    for i,j,k in product(range(4),repeat=3):
        w=st[i][j]+st[j][k]-5*(i in (0,3))
        count+=sum(cost(l)<w for l in range(3,11))
    check(count==52 and 6*count*c*z**3>f)
    print('lower, limit low, limit high (1e-12)',rate(lower)[0]*10**12//1,rate(lam)[0]*10**12//1,ceil(rate(high)[1]*10**12))
    check(rate(lower)[0]>F(1968724578776,10**12))
    check(rate(lam)[0]>F(1982350052691,10**12))
    check(rate(high)[1]<F(1982350052692,10**12))
    for K,limit in [(10,7874281644),(20,478978846),(40,1781068),(80,25)]:
        w=min(b,F(128,100)*t**-400*F(756,1000)**K)
        check(rate(1/(1-w))[1]*10**12<limit)
        print('arm cutoff',K,'rate error in units 1e-12',ceil(rate(1/(1-w))[1]*10**12))
    for tau in (400,600,800,1000,1500,2000):
        w=min(b,D*u**-tau,A*t**-tau)
        print('threshold',tau,'lower in units 1e-10',rate(lam*(1-w))[0]*10**10//1)

if __name__=='__main__':
    main()
    other()
    print('PASS')
