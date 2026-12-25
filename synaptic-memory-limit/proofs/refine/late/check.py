"""Exact regression for the tree derivative and forest root formulas."""
from fractions import Fraction as Q
from itertools import product
from math import prod

def solve(A,y):
    n=len(y)
    B=[list(map(Q,r))+[Q(b)] for r,b in zip(A,y)]
    for i in range(n):
        k=next(k for k in range(i,n) if B[k][i])
        B[i],B[k]=B[k],B[i]
        B[i]=[x/B[i][i] for x in B[i]]
        for k in range(n):
            if k!=i:
                B[k]=[x-B[k][i]*z for x,z in zip(B[k],B[i])]
    return [r[-1] for r in B]

def test(q,s):
    n=len(q)
    I=range(n)
    A=[[sum(q[i]) if j==i else -q[i][j] for j in I] for i in I]
    h=[Q(1-2*(i%2),1+i) for i in I]
    f=solve([[A[i][j]+int(i==j) for j in I] for i in I],h)
    p=solve(list(zip(*A))[:-1]+[[1]*n],[0]*(n-1)+[1])
    if not all(x>0 for x in p):raise ValueError
    tr=[Q(0)]*n
    score=tr[:]
    z=tr[:]
    d=0
    for a in product(*[[j for j in I if i==j or q[i][j]] for i in I]):
        roots=[]
        for i in I:
            v=i
            for _ in I:v=a[v]
            if a[v]!=v:break
            roots.append(v)
        if len(roots)!=n:continue
        wt=prod(q[i][j] for i,j in enumerate(a) if i!=j)
        d+=wt
        for i in I:z[i]+=wt*h[roots[i]]
        if len(set(roots))==1:
            tr[roots[0]]+=wt
            score[roots[0]]+=wt*sum(s[i][j] for i,j in enumerate(a) if i!=j)
    assert [x/d for x in z]==f
    assert [x/sum(tr) for x in tr]==p
    for j in I:
        left=sum(p[i]*score[i]/tr[i]*A[i][j] for i in I)
        right=sum(p[i]*q[i][j]*s[i][j]-p[j]*q[j][i]*s[j][i] for i in I)
        assert left==right

if __name__=="__main__":
    assert __debug__
    for n in range(2,7):
        for j in range(3):
            rates=[[Q(3**(i+1),2**(k+1)) if i!=k and
                    (k==(i+1)%n or (i+k)%3<j) else Q(0)
                    for k in range(n)] for i in range(n)]
            test(rates,[[(-1)**(2*i+3*k+i*k+j) for k in range(n)] for i in range(n)])
    print("PASS 15 rational examples with two to six states")
