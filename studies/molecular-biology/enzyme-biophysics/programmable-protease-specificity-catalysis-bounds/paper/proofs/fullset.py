"""Exact order-eight joint feasibility region, using standard-library fractions only."""
from fractions import Fraction as Q
from math import comb

if not __debug__:
    raise RuntimeError("Run without -O so assertions are active")
Y0,Y=Q('.67865'),Q('.74376')
Z,Z1=Q('.13947'),Q('.19305')
a,b,c=Q('.6785'),Q('.68309'),Q('.6835')
# Three maximizing bases and a lower witness at y=Y.
supports=[
    [0,7,8,11,12,13,14,15,17,20],
    [0,7,8,11,13,14,15,16,17,20],
    [7,8,11,13,14,15,16,17,19,20],
    [0,7,8,11,13,14,16,17,18,20],
]

def column(s):
    return [comb(s,j) for j in range(9)]+[int(s>=12)]

def inverse(support):
    # Invert the matrix of ten columns and check the inverse exactly.
    A=list(zip(*map(column,support)))
    R=[list(map(Q,row))+[Q(i==k) for k in range(10)] for i,row in enumerate(A)]
    for j in range(10):
        h=next(i for i in range(j,10) if R[i][j])
        R[j],R[h]=R[h],R[j]
        R[j]=[x/R[j][j] for x in R[j]]
        for k in range(10):
            if k!=j:R[k]=[x-R[k][j]*y for x,y in zip(R[k],R[j])]
    C={s:row[10:] for s,row in zip(support,R)}
    for t,v in C.items():
        assert all(sum(x*y for x,y in zip(v,column(s)))==int(t==s) for s in support)
    return C

def bc(v,l=a,u=c):
    # Bernstein coefficients of v dot (binom(20,j)*p^j for 0<=j<=8, Y)
    # on p in [l,u], including the constant case l=u.
    A=[v[j]*comb(20,j) for j in range(9)]
    A[0]+=v[9]*Y
    B=[sum(A[j]*comb(j,i)*l**(j-i)*(u-l)**i for j in range(i,9)) for i in range(9)]
    return [sum(B[j]*Q(comb(k,j),comb(8,j)) for j in range(k+1)) for k in range(9)]

def sub(f,g):return [x-y for x,y in zip(f,g)]
def gap(v):
    z=list(v);z[0]-=Z
    return z

C=[inverse(s) for s in supports]
U=[[sum(v[j] for s,v in rows.items() if s>=17) for j in range(10)] for rows in C]
H=[u[9] for u in U]

def region():
    assert H[:3]==[Q(1659,31154),Q(33656,23133),Q(491,62)]
    assert 0<H[0]<H[1]<H[2]
    for i in range(3):
        for s in range(21):
            d=sum(x*y for x,y in zip(U[i],column(s)))-int(s>=17)
            assert d==0 if s in supports[i] else d>0
    # Lower witness at y=Y. The upper cap on z and lower cap on y are redundant.
    assert min(min(bc(v)) for v in C[3].values())>0 and max(bc(U[3]))<Z
    assert max(bc(U[0]))<Z1
    assert max(bc(gap(U[1]))) < (Y-Y0)*H[1]
    # Require all masses to be nonnegative where a given majorant is active.
    for l,u in [(a,b),(b,c)]:
        F=[bc(gap(v),l,u) for v in U[:3]]
        for i in range(3):
            # t=Y-y satisfies t>=0, t<=F_i/H_i
            # and (H_i-H_j)t >= F_i-F_j for the active index i.
            lo=[[Q(0)]*9];hi=[[v/H[i] for v in F[i]]]
            for j in range(3):
                if i==j:continue
                q=[v/(H[i]-H[j]) for v in sub(F[i],F[j])]
                (lo if H[i]>H[j] else hi).append(q)
            if l==b and i==0:
                assert max(hi[1])<0  # an impossible active index
                continue
            for s,row in C[i].items():
                f=bc(row,l,u);h=row[9]
                # Each candidate bound gives a valid polynomial lower bound for
                # this mass. One candidate must certify the entire subinterval.
                assert any(min(v-h*z for v,z in zip(f,t))>=0 for t in (hi if h>0 else lo)),(l,i,s)

def bracket(v,sgn):
    beta=bc(v)
    assert all(sgn*(r-l)>0 for l,r in zip(beta,beta[1:]))
    assert sgn*beta[0]<0<sgn*beta[-1]
    scale=10**18
    lo,hi=int(a*scale),int(c*scale)
    while hi-lo>1:
        mid=(lo+hi)//2
        if sgn*bc(v,Q(mid,scale),Q(mid,scale))[0]<0:lo=mid
        else:hi=mid
    l,u=Q(lo,scale),Q(hi,scale)
    assert sgn*bc(v,l,l)[0]<0<sgn*bc(v,u,u)[0]
    print(f'(.{lo:018d}, .{hi:018d})')
    return l,u

def marginal_range():
    assert Q('.63')**8*comb(20,8)<Z*comb(17,8)
    assert max(bc(U[0],Q('.63'),a))<Z and max(bc(U[2],c,Q(1)))<Z
    assert min(bc(U[1]))>Z
    beta=bc(U[1])
    assert all(r<l for l,r in zip(beta,beta[1:]))
    print('Order 8. Outer endpoints and two internal support changes at q12=.74376, in order')
    alpha=bracket(gap(U[0]),1)
    first=bracket(sub(U[0],U[1]),1)
    second=bracket(sub(U[1],U[2]),1)
    omega=bracket(gap(U[2]),-1)
    assert alpha[1]<first[0]<first[1]<second[0]<second[1]<omega[0]
    peak=bc(U[0],*first)
    assert Q('.14931829671097831')<min(peak)<=max(peak)<Q('.14931829671097832')
    print('Peak q17 in (.14931829671097831, .14931829671097832)')
    print('Internal changes for minimum q12 at q17=.13947')
    T=[[x/h for x in gap(u)] for u,h in zip(U[:3],H)]
    left=bracket(sub(T[0],T[1]),1)
    right=bracket(sub(T[1],T[2]),1)
    assert alpha[1]<left[0]<left[1]<right[0]<right[1]<omega[0]
    trough=[Y-v for v in bc(T[0],*left)]
    assert Q('.7318798923371376')<min(trough)<=max(trough)<Q('.7318798923371377')
    print('Least q12 in (.7318798923371376, .7318798923371377)')

if __name__=='__main__':
    region();marginal_range()
    print('Full joint region verified.')
