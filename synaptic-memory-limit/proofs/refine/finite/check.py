"""Finite-form regression checks, exact arithmetic and no external dependencies."""
from fractions import Fraction as Q
from itertools import product
from math import comb, factorial

def transpose(A):
    return [list(row) for row in zip(*A)]

def dot(v,w):
    return sum(a*b for a,b in zip(v,w))

def mm(A,B):
    Bc=transpose(B)
    return [[dot(row,col) for col in Bc] for row in A]

def mv(A,v):
    return [dot(row,v) for row in A]

def weighted(A,s,B):
    return [[a+s*b for a,b in zip(ra,rb)] for ra,rb in zip(A,B)]

def eye(n):
    return [[Q(i==j) for j in range(n)] for i in range(n)]

def solve(A,v=None):
    """Gauss-Jordan elimination, returning rank if the RHS is missing."""
    n=len(A); assert all(len(row)==n for row in A)
    B=[list(map(Q,row))+([Q(v[i])] if v is not None else []) for i,row in enumerate(A)]
    top=0
    for j in range(n):
        k=next((i for i in range(top,n) if B[i][j]),None)
        if k is None: continue
        B[top],B[k]=B[k],B[top]
        B[top]=[x/B[top][j] for x in B[top]]
        for i in range(n):
            if i!=top and B[i][j]:
                B[i]=[x-B[i][j]*y for x,y in zip(B[i],B[top])]
        top+=1
    if v is None: return top
    assert top==n
    return [row[-1] for row in B]

def spectral_test():
    # A positive stochastic chain with spectrum 1, -2/3, +/-2i/3,
    # and a defective double root 1/3. Add a uniform reset to a cycle
    # with a two-step transient Jordan block.
    I=eye(6); base=[I[1],I[2],I[3],I[0],
                   [(a+b)/2 for a,b in zip(I[4],I[5])],
                   [(a+b)/2 for a,b in zip(I[5],I[0])]]
    K=[[Q(1,18)+Q(2,3)*x for x in row] for row in base]
    assert all(min(row)>0 and sum(row)==1 for row in K)
    J=weighted(K,Q(-1,3),I)
    assert solve(J)==5 and solve(mm(J,J))==4
    a=Q(1,3); b=Q(2,3)
    # Rows of interpolation operator, evaluated on monomials.
    V=[[Q(1)]*6,[(-b)**j for j in range(6)],
       [([1,0,-1,0][j%4])*b**j for j in range(6)],
       [([0,1,0,-1][j%4])*b**j for j in range(6)],
       [a**j for j in range(6)],[0]+[j*a**(j-1) for j in range(1,6)]]
    assert solve(V)==6
    def H(data):
        result=[[Q(0)]*6 for _ in range(6)]
        for x in reversed(solve(V,data)):
            result=weighted(mm(K,result),x,I)
        return result
    assert H([1,1,1,0,1,0])==I
    # Multiplication by z on Hermite data. Checking a basis proves
    # the intertwining identity for every datum, including exp(t(z-1)).
    for d in I:
        zd=[d[0],-b*d[1],-b*d[3],b*d[2],a*d[4],d[4]+a*d[5]]
        assert mm(K,H(d))==H(zd)
    p=solve(transpose(weighted(K,-1,I))[:-1]+[[1]*6],[0]*5+[1])
    assert min(p)>0 and sum(p)==1 and mv(transpose(K),p)==p
    print('PASS 6-state Hermite identity, complex pair and defective real double root')
    return K,p

def prefix_test(K,p):
    # Independent row maximization by bounded integer knapsack. Since
    # capacities and all breakpoints are multiples of 1/18, row vertices
    # at these frequencies are integral after scaling.
    capacities=[[int(x*18) for x in row] for row in K]
    assert all(sum(c)==18 for c in capacities)
    def row_dp(cap,h):
        dp={0:Q(0)}
        for m,v in zip(cap,h):
            new={}
            for n,x in dp.items():
                for j in range(m+1):
                    y=x+j*v
                    if n+j not in new or y>new[n+j]: new[n+j]=y
            dp=new
        return dp
    count=0
    for h in ([5,-3,8,2,2,-1],[-1,-1,0,1,0,0],[1]*6,[0,-3,7,-4,12,15]):
        dp=[row_dp(c,h) for c in capacities]
        order=sorted(range(6),key=lambda j:-h[j])
        bp={0}
        for c in capacities:
            total=0
            for j in order:
                total+=c[j]; bp.add(total)
        results=[]
        for n in range(19):
            f=Q(n,18)
            A=[]
            for i,c in enumerate(capacities):
                row=[Q(0)]*6; left=n
                for j in order:
                    amount=min(c[j],left)
                    row[j]=Q(amount,18)
                    left-=amount
                assert left==0 and dot(row,h)*18==dp[i][n]
                A.append(row)
                count+=1
            V=2*dot(p,mv(weighted(A,-f,K),h))
            results.append(V)
            if 0<n<18:
                P=[[x/f for x in row] for row in A]
                D=[[x/(1-f) for x in row] for row in weighted(K,-1,A)]
                assert all(sum(row)==1 and min(row)>=0 for row in P+D)
                assert V==2*f*(1-f)*dot(p,mv(weighted(P,-1,D),h))
                assert all(sum(0<x<k for x,k in zip(row,cap))<=1 for row,cap in zip(A,K))
                if n in bp:
                    assert any(all(x==0 or x==k for x,k in zip(row,cap)) for row,cap in zip(A,K))
        assert max(results)==max(results[n] for n in bp)
    print('PASS',count,'independent row optima, breakpoints, reconstructed updates')

def two_states():
    # Complete equality case on this grid, including a flat interval in f.
    for n in range(1,13):
        for i,j in product(range(n+1),repeat=2):
            a=Q(i,n); b=Q(j,n); rate=a+b
            if rate==0: continue
            for k in range(n+1):
                f=Q(k,n)
                def gain(x):
                    return min(f*(1-x),(1-f)*x)
                value=4*(b*gain(1-a)+a*gain(b))/rate
                assert value<=4*a*b/rate<=rate
                assert value<=1
                if b<=f<=1-a:
                    assert value==4*a*b/rate
    print('PASS two-state rate bound and equality on all common denominators through 12')

def singular_test():
    # Exact univariate polynomial in x represented by ascending coefficients.
    def derivative(v):
        return [i*y for i,y in enumerate(v)][1:]
    def value(v,x):
        return sum(a*x**i for i,a in enumerate(v))
    p=[(-1)**(4-i)*3**i*comb(4,i) for i in range(5)]
    for j in range(5):
        assert value(p,Q(1,3))==(0 if j<4 else 24*3**4)
        p=derivative(p)
    barrier=[0,1,-1]
    assert value(derivative(barrier),Q(1,2))==0
    assert value(derivative(derivative(barrier)),Q(1,2))==-2
    print('PASS multiplicity-four singular constraint and barrier representative')

def directed_triangle():
    # The angle is theta=sqrt(3)*s/2. Bound y=cos(theta)
    # and z=sqrt(3)*sin(theta)/2 between alternating partial sums.
    for s,sign in ((Q('0.6514114738384'),1),(Q('0.6514114738385'),-1)):
        a=-Q(3,4)*s*s
        y=[sum(a**j/factorial(2*j) for j in range(k)) for k in (10,11)]
        z=[Q(3,4)*s*sum(a**j/factorial(2*j+1) for j in range(k)) for k in (10,11)]
        for Y,Z in product(y,z):
            H=Q(3,2)*Y+Z
            Hp=Q(3,4)*Y-Q(3,2)*Z
            assert sign*((1-Q(3,2)*s)*H+s*Hp)>0
    print('PASS 0.6514114738384 < directed-triangle optimum in scaled time < 0.6514114738385')

if __name__=='__main__':
    if not __debug__: raise RuntimeError('Assertions must be enabled')
    prefix_test(*spectral_test())
    two_states()
    singular_test()
    directed_triangle()
