"""Integer differential inequalities for the dimensionless two-state model.

Every bound uses a common fixed-point unit. Polynomial residuals use exact
integer arithmetic. Stored central times and roots are proposals only.
"""
import csv
from fractions import Fraction
from decimal import Decimal
from common import save, R

U = 10**23
N = 14

def up(a,b):
    return -((-a)//b)

def scaled(s):
    v=Fraction(str(s))*U
    assert v.denominator==1
    return v.numerator

def show(a):
    return str(Decimal(a)/U)

def root(f,a,b):
    """Integer enclosure of a continuous root with opposite endpoint signs."""
    if f(a)==0:return a,a
    if f(b)==0:return b,b
    assert f(a)*f(b)<0
    inc=f(b)>0
    while b-a>1:
        c=(a+b)//2
        v=f(c)
        if not v:return c,c
        if (v>0)==inc:b=c
        else:a=c
    return a,b

def inputs(g,h):
    Q=lambda x:(U*U+x*x)**2-2*g*x*U*U
    def fold(x,y):
        return x-up(g*y*y,U*U+y*y),y-g*x*x//(U*U+x*x)
    mx=fold(*root(Q,0,U//2))
    mn=fold(*root(Q,U//2,2*U))
    assert 0<mn[0]<mx[0]<mx[1]<mx[0]+10
    a=((mx[0]+mn[0])//2,up(mx[1]+mn[1],2))
    b=(mx[0]+h,mx[1]+h)
    assert mn[1]<a[0]<=a[1]<mx[0] and b[0]>mx[1]
    return a,b


def eq(g,a,seed,sign):
    f=lambda x:(x-a)*(U*U+x*x)-g*x*x
    v=scaled(seed)
    x,y=v-U//1000,v+U//1000
    assert 0<x and f(x)*sign<0<f(y)*sign
    return root(f,x,y)


def F(x,upper):
    return (up if upper else int.__floordiv__)(U*x*x,U*U+x*x)


def step(x,y,a,g,tau,h,direction):
    """One upper (+) or lower (-) step. Time on each step is 0 <= s <= 1."""
    assert 0<h<=U//2 and 0<g<=2*U and x>=0
    # Formal series for the candidate polynomials. These coefficients do
    # not require directed rounding. Exact residual bounds follow.
    X=[x];Y=[y];E=[];F0=[]
    for i in range(N):
        E.append(sum(X[j]*X[i-j] for j in range(i+1)))
        f=(U*E[i]-sum(F0[j]*E[i-j] for j in range(i)))//(U*U+E[0])
        F0.append(f)
        z=Y[i] if tau else f
        X.append(h*((a if i==0 else 0)*U+g*z-X[i]*U)//(U*U*(i+1)))
        if tau:Y.append(h*(f-Y[i])//(tau*(i+1)))
    for i in range(N,2*N+1):
        E.append(sum(X[j]*X[i-j] for j in range(i-N,N+1)))
    # E contains D^2 in units U^2.
    if tau:
        # Residual of D in U^3. S = (tau L' + h L) in U^2.
        rd=[U*U*(j+1)*v+h*(U*X[j]-g*Y[j]) for j,v in enumerate(X[1:]+[0])]
        rd[0]-=h*a*U
        sd=sum(map(abs,rd))
        S=[tau*(j+1)*v+h*Y[j] for j,v in enumerate(Y[1:]+[0])]
        coef=h*U
    else:
        # (D'+h(D-a)) in U^2.
        sd=0
        S=[U*(j+1)*v+h*X[j] for j,v in enumerate(X[1:]+[0])]
        S[0]-=h*a
        coef=h*g
    # S*(1+D^2)-coef*D^2 in U^4.
    res=[-coef*v for v in E]+[0]*N
    E[0]+=U*U
    for j,c in enumerate(S):
        if c:
            for k,v in enumerate(E):res[k+j]+=c*v
    sr=sum(map(abs,res))
    if tau:
        delta=max(up(2*sd,U*U),up(sr,tau*U*U))
    else:
        delta=up(2*sr,U**3)
    # Adding +/- delta*s to every dependent variable yields a super- or
    # subsolution on the whole interval. F has global Lipschitz bound one.
    assert x>sum(map(abs,X[1:]))+delta
    return sum(X)+direction*delta,(sum(Y)+direction*delta if tau else 0),delta


def verify_row(r):
    g=scaled(r['gain'])
    tau=scaled(r['perfusion_time'])
    pulse=scaled(r['pulse_drive'])
    extra=min([scaled(v) for v in ['.03','.12','.4']],key=lambda x:abs(inputs(g,x)[1][0]-pulse))
    aa,bb=inputs(g,extra)
    assert abs(pulse-bb[0])<U//10**8
    assert abs(scaled(r['background'])-aa[0])<U//10**8
    T=scaled(r['critical_time'])
    dt=U//10**5
    info=dict(gain=r['gain'],lag=r['perfusion_time'],extra=show(extra),time_lower=show(T-dt),time_upper=show(T+dt),base_low=show(aa[0]),base_high=show(aa[1]),drive_low=show(bb[0]),drive_high=show(bb[1]))
    for idx,direction,label in [(1,1,'below'),(0,-1,'above')]:
        above=direction>0
        a,b=aa[idx],bb[idx]
        x=eq(g,a,r['low'],1)[idx]
        y=F(x,above)
        xs=eq(g,a,r['saddle'],-1)[1-idx]
        ys=F(xs,not above)
        assert 0<x<xs<eq(g,a,r['high'],1)[0]
        stepmax=min(U,tau or U)//5
        t=T-direction*dt
        steps=maxd=0
        while t>0:
            h=min(t,stepmax)
            x,y,d=step(x,y,b,g,tau,h,direction)
            steps+=1
            maxd=max(maxd,d)
            t-=h
        j=0
        while direction*(x-xs)>=0 or (tau and direction*(y-ys)>=0):
            x,y,d=step(x,y,a,g,tau,stepmax,direction)
            steps+=1
            maxd=max(maxd,d)
            j+=1
            assert j*stepmax<1000*U
        info.update({label+'_steps':steps,label+'_after':show(j*stepmax),label+'_Dmargin':show(abs(xs-x)),label+'_Lmargin':show(abs(ys-y)) if tau else '',label+'_max_correction':show(maxd)})
    return info


def run():
    with (R/'reserve_impulses.csv').open() as f:
        rows=[verify_row(r) for r in csv.DictReader(f)]
    assert len(rows)==45
    save(rows,'reserve_certificates')

if __name__=='__main__':run()
