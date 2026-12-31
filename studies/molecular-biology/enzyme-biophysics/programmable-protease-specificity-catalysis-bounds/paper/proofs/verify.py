"""Self-contained rational certificates. Run python3 verify.py (no dependencies)."""
from fractions import Fraction as Q
from math import comb, prod
from pathlib import Path
import json

if not __debug__:
    raise RuntimeError("Run without -O so assertions are active")
n = 20
mu = Q(13,20)
target = {0:Q(1), 17:Q(165,1000), 12:Q(712,1000), 14:Q(1,2), -1:mu}
# Keys 0,-1,-2 stand for 1,x,x^2. Positive k means P{Bin(20,x)>=k}.
def poly(k):
    if k <= 0:
        return [Q(j == -k) for j in range(21)]
    return [Q(0) if j<k else Q((-1)**(j-k)*comb(n,j)*comb(j-1,k-1)) for j in range(21)]
P = {k:poly(k) for k in (0,-1,-2,12,13,14,17)}
def deriv(p):
    return [j*p[j] for j in range(1,len(p))]
def ev(p,x):
    r=Q(0)
    for c in reversed(p): r=r*x+c
    return r
def dot(a,b):
    assert len(a)==len(b)
    return sum(i*j for i,j in zip(a,b))
def near(x, decimal, digits):
    assert abs(x-Q(decimal)) < Q(1,10**digits)/2, (float(x),decimal)

def baseline():
    for k in (12,13,14,17):
        assert deriv(P[k]) == [0 if i<k-1 else k*comb(20,k)*comb(20-k,i-k+1)*(-1)**(i-k+1) for i in range(20)]
    for q,r in [(Q(1,2),'0.819450020591'),(Q(9,10),'0.909786544693')]:
        h=Q(1,2*10**12)
        assert ev(P[17],Q(r)-h)<q<ev(P[17],Q(r)+h)
    # Frozen scalar law, exact decimals. V_i=min(U_i,c_i), U_i independent uniform.
    intervals=[tuple(map(Q,s.split())) for s in (
        '.84405 1.14195 1','.705 1.081 .99','.736 1.0304 .99','.752 1.0528 .99')]
    def moment(j):
        return prod(((c**(j+1)-a**(j+1))/(j+1)+(b-c)*c**j)/(b-a) for a,b,c in intervals)
    m=[moment(j) for j in range(21)]
    # Independently expand the binomial mass function, including all 21 cells.
    pmf=[comb(20,i)*sum((-1)**j*comb(20-i,j)*m[i+j] for j in range(21-i)) for i in range(21)]
    assert sum(pmf)==1 and min(pmf)>0 and sum(i*p for i,p in enumerate(pmf))==20*m[1]
    assert sum(pmf[13:])>Q(1,2)>sum(pmf[14:])
    for k in (12,13,14,17): assert sum(pmf[k:])==dot(P[k],m)
    for label,x,r in [
        ('E[X]',m[1],'.667251185802'),('Var(X)',m[2]-m[1]**2,'.013591081515'),
        ('f(.65)',ev(P[17],mu),'.044375603446'),('f(E[X])',ev(P[17],m[1]),'.061088013309'),
        ('E[f(X)]',sum(pmf[17:]),'.165483746707'),('E[B12(X)]',sum(pmf[12:]),'.719609103211')]:
        near(x,r,12)
        print(f'{label:24s} {r}')

def discrete():
    # Finite laws and the lattice dual polynomials.
    def check(s,w,r,order):
        assert sum(w)==1 and min(w)>=0
        for k,b in ((12,target[12]),(17,r)): assert sum(v for i,v in zip(s,w) if i>=k)==b
        assert sum(v for i,v in zip(s,w) if i>=13)>=Q(1,2)
        assert sum(v for i,v in zip(s,w) if i<=13)>=Q(1,2)
        for j in range(1,order+1): assert dot(w,[comb(i,j) for i in s])==comb(n,j)*mu**j
    q=target[17]
    for s in range(21):
        t=s-13
        assert t*t+5*t>=-6*(t<=-2)-4*(t==-1)+36*(t>=4)
        assert t*(t+1)*(7*t+92)>=156*(t<=-2)+2400*(t>=4)
        assert 12*(s>=12)+(s>=13)+4*(s>=17)<=s<=11+2*(s>=12)+3*(s>=14)+4*(s>=17)
    for s,w,avg in [([0,12,13,17],[288,212,335,165],'.4852'),([11,13,16,20],[288,212,335,165],'.7292')]:
        w=[Q(i,1000) for i in w]
        check(s,w,q,0)
        assert dot(s,w)/n==Q(avg)
    v=20*mu*(1-mu)
    q2=(v+6*Q('.288')+4*Q('.212'))/36
    q3=(7*v*(1-2*mu)+99*v-156*Q('.288'))/2400
    assert q2==Q(3563,18000) and q3==Q(131989,800000)
    check([10,11,12,13,14,17],[Q(j,1000) for j in [112,176,85,349,113,165]],q,2)
    check([10,11,12,13,17],[Q(j,18000) for j in [68,5116,3816,5437,3563]],q2,2)
    check([0,11,12,13,17],[Q(3853,880000),Q(249587,880000),Q(14313,400000),Q(81797,160000),q3],q3,3)
    check([6,11,12,13,16],[Q(j,2000) for j in [37,539,280,605,539]],Q(0),3)
    print('Pair / triple maxima    ',q2,q3)

def weighted():
    # Check row and column normal equations for both sharpness examples.
    def check(q,r,J,A,expected):
        nrow=len(q); ncol=len(q[0])
        assert all(A[i][j]==A[i][0]+A[0][j]-A[0][0] for i in range(nrow) for j in range(ncol))
        w=[[a*b for a,b in zip(u,v)] for u,v in zip(q,r)]
        assert sum(map(sum,w))==sum(map(sum,q))==1
        error=[[j-a for j,a in zip(u,v)] for u,v in zip(J,A)]
        for weights,vals in [(q,J),(w,error)]:
            assert all(dot(u,v)==0 for u,v in zip(weights,vals))
            assert all(dot(u,v)==0 for u,v in zip(zip(*weights),zip(*vals)))
        E=lambda V:sum(dot(u,v) for u,v in zip(w,V))
        E2=lambda V:E([[x*x for x in row] for row in V])
        assert E2(error)==expected*(E2(J)-E(J)**2)
    for h in (Q(1,2),Q(99,100),Q(1,1000)):
        check([[Q(1,4)]*2]*2,[[1+h,1-h]]*2,[[1,-1],[-1,1]],[[h,h],[-h,-h]],1-h*h)
        # Both marginals fixed
        u=[1,1,-1,-1]; v=[1,-1,1,-1]
        check([[Q(1,8)]*4]*2,[[1+h*x*y for y in u] for x in [1,-1]],
              [[x*y for y in v] for x in [1,-1]],[[h*i*j for i,j in zip(u,v)]]*2,1-h*h)
    print('Weighted table witnesses passed')

# Extremizers of the continuous moment problems. Sign +1 proves a lower bound.
# name: (moment keys in order, objective key, sign, endpoint pattern, 12-place result)
box={'box_low':{17:Q('.13947'),12:Q('.67865')},'box_high':{17:Q('.19305'),12:Q('.74376')}}
def binomial_inversion():
    # Compare one-sided tails with 1/80 by integer arithmetic, bracketing
    # each root between adjacent points of the 5-place decimal grid.
    for k,i in [(17,165),(12,712)]:
        def above(p,upper):
            a=p.numerator; b=p.denominator
            indices=range(i,1001) if upper else range(i+1)
            return 80*sum(comb(1000,j)*a**j*(b-a)**(1000-j) for j in indices)>b**1000
        lo,hi=box['box_low'][k],box['box_high'][k]
        step=Q(1,100000)
        assert not above(lo,True) and above(lo+step,True)
        assert not above(hi,False) and above(hi-step,False)
    print('Four binomial tail brackets passed')
cases={
 'box_low':([0,17,12],-1,1,'0*','.529451905044'),
 'box_high':([0,17,12],-1,-1,'**1','.690733589186'),
 'mean_low_no_med':([0,17,12],-1,1,'0*','.556608153364'),
 'mean_low':([0,17,12,14],-1,1,'0**','.583657411693'),
 'mean_high':([0,17,12],-1,-1,'**1','.674299547767'),
 'variance_high_one_tail':([0,17,-1],-2,-1,'0*1','.057000281323'),
 'variance_low_one_tail':([0,17,-1],-2,1,'**','.012650609176'),
 'variance_low':([0,17,12,-1],-2,1,'***','.021030823429'),
 'variance_high':([0,17,12,-1],-2,-1,'0**1','.040287890999')}
radius=Q(1,10**36)
def inverse(A):
    d=len(A)
    rows=[row+[Q(i==j) for j in range(d)] for i,row in enumerate(A)]
    for j in range(d):
        h=next(i for i in range(j,d) if rows[i][j])
        rows[j],rows[h]=rows[h],rows[j]
        rows[j]=[a/rows[j][j] for a in rows[j]]
        for i in range(d):
            if i!=j:
                rows[i]=[a-rows[i][j]*b for a,b in zip(rows[i],rows[j])]
    assert all(row[:d]==[Q(i==j) for j in range(d)] for i,row in enumerate(rows))
    return [row[d:] for row in rows]
def certify_sign(p,error,xs,free):
    # At the certified zero, divide out each known factor x-a. Track l1 errors.
    # A synthetic quotient coefficient is sum_{j>i} p_j a^(j-1-i).
    for i,x in enumerate(xs):
        for _ in range(1+(i in free)):
            d=len(p)-1
            q=[Q(0)]*d
            q[-1]=p[-1]
            for j in range(d-2,-1,-1): q[j]=p[j+1]+x*q[j+1]
            error=d*error+d*d*sum(map(abs,p))*radius
            p=q
    # Endpoint x=1 contributes (x-1), so reverse the sign if present.
    if xs[-1]==1: p=[-t for t in p]
    d=len(p)-1
    bern=[sum(p[j]*Q(comb(k,j),comb(d,j)) for j in range(k+1)) for k in range(d+1)]
    assert min(bern)>error, 'Bernstein positivity inconclusive'

def certify(name,data):
    ks,obj,sgn,pattern,rounded=cases[name]
    rhs={**target,**box.get(name,{})}
    xs,ws,c=([Q(y) for y in data[k]] for k in ('locations','masses','dual'))
    m=len(xs); free=[i for i,t in enumerate(pattern) if t=='*']
    assert len(pattern)==len(ws)==m and len(c)==len(ks)<=4 and m<=4
    assert all(radius<x<1-radius if i in free else x==int(pattern[i]) for i,x in enumerate(xs))
    assert all(x+2*radius<y for x,y in zip(xs,xs[1:]))
    assert all(radius<w<1-radius for w in ws) and max(map(abs,c))+radius<2
    # Square system ordered by interior locations, masses, then multipliers.
    # Rows: moments, contacts, then interior tangencies.
    D=[P[obj][j]-dot(c,[P[k][j] for k in ks]) for j in range(21)]
    F=[]; J=[]
    for k in ks:
        vs=[ev(P[k],x) for x in xs]
        F.append(dot(ws,vs)-rhs[k])
        J.append([ws[i]*ev(deriv(P[k]),xs[i]) for i in free]+vs+[Q(0)]*len(c))
    for ids,p,basis in [(range(m),D,[P[k] for k in ks]),(free,deriv(D),[deriv(P[k]) for k in ks])]:
        for i in ids:
            F.append(ev(p,xs[i]))
            J.append([ev(deriv(p),xs[i]) if j==i else Q(0) for j in free]+[Q(0)]*m+[-ev(a,xs[i]) for a in basis])
    d=len(F)
    assert d==len(free)+m+len(c) and all(len(row)==d for row in J)
    A=inverse(J)
    # Every Hessian entry is < 10^6: basis derivative of order l <= (40)^l
    # for l<=3 on [0,1] and 1+sum |c| < 9. See proof note.
    assert max(abs(dot(row,F)) for row in A)<radius/2
    assert max(sum(map(abs,row)) for row in A)*d*d*10**6*radius<Q(1,2)
    # Unconstrained inequalities in the median problems have slack.
    for k in (13,14):
        tail=dot(ws,[ev(P[k],x) for x in xs])
        if name=='mean_low_no_med' or name.endswith('one_tail') or name in box: continue
        if k==14 and k in ks:
            assert sgn==1 and c[ks.index(k)] < -radius
        else:
            assert (1 if k==13 else -1)*(tail-Q(1,2))>m*41*radius
    err=radius*sum(sum(map(abs,P[k])) for k in ks)
    certify_sign([sgn*t for t in D],err,xs,free)
    if name in box:
        assert all(c[ks.index(k)]>radius for k in (12,17))
        assert (name=='box_low')==(sgn==1)
    value=dot(c,[rhs[k] for k in ks])-(mu**2 if obj==-2 else 0)
    assert abs(value-Q(rounded))+len(ks)*radius<Q(1,2*10**12)
    print(f'{name:24s} {rounded}')

if __name__=='__main__':
    baseline(); discrete(); weighted(); binomial_inversion()
    witnesses=json.loads(Path(__file__).with_name('witnesses.json').read_text())
    for name in cases: certify(name,witnesses[name])
    print('All checks passed.')
