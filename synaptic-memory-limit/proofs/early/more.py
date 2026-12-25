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
    if Qmax*upper>(q*q-y)*k:return 'neg'
    if D-U*upper<U*H/(q*d2):return '00'
    if rho*(A-U*H)<(U*g+v)*H:return 'last'
    return None

if __name__=='__main__':
    for t in range(735,786,5):
        h=Q(t,1000); l=Q(t-5,1000)
        g=int(1000/eh(h))
        assert 406<g<480
        cover=serial_witness(8,t)
        for q in range(7):
            cover.check(t-5,t,1000,q,20)
        for q in list(range(350,390))+list(range(g,500)):
            cover.check(t-5,t,1000,q,1000)
        search((t-5)*S//1000,t*S//1000,406*S//1000,g*S//1000,0,S//8)
        for i in range(390,406):
            reason=low(l,h,Q(i,1000),Q(i+1,1000))
            if reason:
                raise ValueError((t,i,reason))
        print(t,'PASS',counts,flush=True)
