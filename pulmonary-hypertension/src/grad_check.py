"""Independent check of the proxy bounds and auxiliary pressures using integers only."""
from fractions import Fraction as Q
from math import isqrt,ceil,floor
from csv import DictReader,DictWriter

S=10**36
N=40


class I:
    """Closed interval [a/S,b/S]. No binary floating point in the proof."""
    def __init__(self,a,b):
        assert type(a)==type(b)==int and a<=b
        self.a=a;self.b=b
    def __add__(self,z):
        z=as_i(z)
        return I(self.a+z.a,self.b+z.b)
    __radd__=__add__
    def __neg__(self):
        return I(-self.b,-self.a)
    def __sub__(self,z):
        return self+(-as_i(z))
    def __rsub__(self,z):
        return (-self)+z
    def __mul__(self,z):
        z=as_i(z)
        v=[x*y for x in (self.a,self.b) for y in (z.a,z.b)]
        return I(min(v)//S,-((-max(v))//S))
    __rmul__=__mul__
    def __truediv__(self,z):
        z=as_i(z)
        assert z.a>0
        lo=self.a*S//(z.b if self.a>=0 else z.a)
        hi=-((-self.b*S)//(z.a if self.b>=0 else z.b))
        return I(lo,hi)
    def root(self):
        assert self.a>0
        return I(isqrt(self.a*S),isqrt(self.b*S)+1)
    def contains(self,z):
        return self.a<=Q(z)*S<=self.b


def as_i(v):
    if isinstance(v,I):return v
    x=Q(v)*S
    return I(floor(x),ceil(x))


def mean(x):
    return sum(x,as_i(0))/N


def sd(x):
    u=mean(x)
    return (sum((k-u)*(k-u) for k in x)/(N-1)).root()


def norm(x):
    u=mean(x);s=sd(x)
    return [(v-u)/s for v in x]


def companion(u,raw,h,m,s):
    centered=[x-mean(raw) for x in raw]
    cov=sum(a*b for a,b in zip(u,centered))/(N-1)
    z=[x-cov*a for x,a in zip(centered,u)]
    base=sd(z)
    orth=[v/base for v in z]
    p=(1-h*h).root()
    return [m+s*(a*h+b*p) for a,b in zip(u,orth)]


def evidence(q,direction,patterns):
    u=[(x-3)/Q(7,10) for x in q]
    rho=as_i((Q("40.4")-Q("23.3")-3*Q("5.86"))*40/39/(Q(".7")*Q("1.87")))
    r=companion(u,patterns[direction,"resistance"],rho,Q("5.86"),Q("1.87"))
    g=[x*y for x,y in zip(q,r)]
    sigma=sd(g)
    h=(Q("9.1")**2-Q("6.7")**2-sigma*sigma)/(2*Q("6.7")*sigma)
    w=companion(norm(g),patterns[direction,"wedge"],h,Q("23.3"),Q("6.7"))
    p=[x+y for x,y in zip(w,g)]
    ci=[Q("1.5")+Q(".3")*v for v in u]
    assert all(x.a>Q("3.92")*S for x in r)
    assert all(x.a>0 for x in w+q+ci)
    assert all(x.a>20*S for x in p)
    largest=0
    for v,m,s in [(q,"3",".7"),(r,"5.86","1.87"),(w,"23.3","6.7"),(p,"40.4","9.1"),(ci,"1.5",".3")]:
        for t,expected in [(mean(v),m),(sd(v),s)]:
            assert t.contains(expected)
            largest=max(largest,t.b-t.a)
    assert largest*10**19<S
    return largest


def check():
    def read(name):
        return list(DictReader(open("results/gradient_"+name+".csv")))
    def chosen(rows,m,d):
        return [r for r in rows if r["assays"]==m and r["side"]==d]
    series=read("ranks");coef=read("dual");rows=read("bounds")
    patterns={(r["direction"],r["vector"]):[int(x) for x in r["coordinates"].split()]
           for r in DictReader(open("input/gradient_angles.tsv"),delimiter="\t")}
    assert len(rows)==6 and len(coef)==240
    result=[]
    for row in rows:
        m=row["assays"];d=row["side"]
        entries=[r for r in series if r["assays"]==m]
        a=[int(r["PA_scaled"]) for r in entries]
        b=[int(r["contrast_scaled"]) for r in entries]
        assert a==sorted(a) and b==sorted(b) and all(j>0 for j in a)
        if d=="minimum":a=a[::-1]
        sign=-1 if d=="minimum" else 1
        z=Q(row["outside"]);v=Q(row["inside"])
        assert min(z,v)==Q(row["lower"]) and max(z,v)==Q(row["upper"]) and abs(z-v)==Q(1,10**8)
        beta=Q(row["valid_sd"])
        u=0 if d=="infimum" else z
        c=0 if d=="infimum" else v
        assert (d=="infimum" and beta==z<v) or (d!="infimum" and beta==Q(".7") and sign*(z-v)>0)
        mult=int(entries[0]["contrast_scale"])
        tau=int(row["shift"])
        assert tau<0
        xy=chosen(coef,m,d)
        assert [int(r["i"]) for r in xy]==list(range(N))
        x=[int(r["alpha"]) for r in xy]
        y=[int(r["beta"]) for r in xy]
        for i in range(N):
            for j in range(N):
                z=sign*a[i]*(b[j]*u.denominator-u.numerator*mult)-tau
                assert x[i]+y[j]>=max(0,z)**2
        diff=(N*3*tau)**2-(9*N+beta*beta*(N-1))*(sum(x)+sum(y))
        assert diff==Q(row["squared_margin"]) and diff>0
        f=[sign*x*(y*c.denominator-c.numerator*mult) for x,y in zip(a,b)]
        g=[as_i(h) for h in f]
        s=v if d=="infimum" else Q(".7")
        q=[3+s*t for t in norm(g)]
        assert all(t.a>0 for t in q)
        assert sum(t*j for t,j in zip(q,f)).a>0
        largest=evidence(q,d,patterns) if d!="infimum" else None
        result.append(dict(assays=m,side=d,dual_cells=N*N,bound_pass=1,primal_pass=1,
                           pressure_witness=int(largest is not None),width_numerator=largest,scale=S))
    return result


if __name__=="__main__":
    data=check()
    with open("results/gradient_check.csv","w") as f:
        writer=DictWriter(f,fieldnames=data[0],lineterminator="\n")
        writer.writeheader();writer.writerows(data)
