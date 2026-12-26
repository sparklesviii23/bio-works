from itertools import product
from functools import lru_cache
from model import st,cost,safe
from fractions import Fraction as Q
def rc(u):return tuple(3-i for i in u[::-1])
def legal(w):
    return all(w[i:i+3]!=(2,2,2) for i in range(len(w)-2)) and safe(w)
def weight(u):
    v=1
    for i,c in enumerate(u):
        v*= (63 if i and u[i-1] in (1,2) else 70) if c in (1,2) else 100
    return v
def strength(u):
    return sum(st[a][b] for a,b in zip(u,u[1:]))-5*(u[0] in (0,3))
@lru_cache(None)
def side(u,j,left):
    return sum(weight(x) for x in product(range(4),repeat=j) if legal(u+x if left else x+u))
def audit():
    # Fixed common denominator for all charges at beta=3.
    D=300**800
    H=[0]*3+[cost(i) for i in range(3,810)]
    scale=[D//300**j for j in range(800)]
    mid=[340**j for j in range(781)]
    pairs={}
    for k,L in [(4,40),(5,176),(6,781)]:
        if H[L]<224*(k-1):raise ValueError("loop bound")
        for u in product(range(4),repeat=k):
            v=rc(u)
            if not legal(u) or not legal(v):continue
            key=min(u,v)
            pairs.setdefault(key,0)
            s=strength(u)
            sub=[(strength(u[i:j]),2*(k-j)) for j in range(3,k+1) for i in range(j-2) if i or j<k]
            total=0
            for l in range(max(3,14-2*k),L):
                if s<=H[l] or any(h>H[l+d] for h,d in sub):continue
                a=min(4,l//2)
                b=min(4,l-a)
                total+=side(u,a,True)*side(v,b,False)*mid[l-a-b]*scale[2*k+l]
            pairs[key]+=3*weight(u)*weight(v)*total
    remaining=sum(pairs.values())
    print('pairs',len(pairs),'positive',sum(x>0 for x in pairs.values()),'initial bits',remaining.bit_length()-D.bit_length(),flush=True)
    order=sorted(pairs,key=lambda u:(-pairs[u],u))
    banned=[]
    for u in order:
        if remaining<D*2//5:break
        if not pairs[u]:continue
        banned.append(u)
        for v in pairs:
            if len(v)>=len(u) and any(t[i:i+len(u)]==u for t in (v,rc(v)) for i in range(len(v)-len(u)+1)):
                remaining-=pairs[v]
                pairs[v]=0
    print('bans',len(banned),'residual millionths',remaining*10**6//D,flush=True)
    if (len(banned),remaining*10**6//D)!=(1048,399436):raise ValueError("rank")
    return banned
if __name__=='__main__':audit()

def transfer(banned):
    # Upper comparison on five-letter states, retaining runs and GGG.
    blocks=set(banned)
    seq=list(product(range(4),repeat=5))
    edges=[[(4*i+c)%1024 for c in range(4) if legal(u+(c,)) and all((u+(c,))[j:] not in blocks for j in range(3))] for i,u in enumerate(seq)]
    out=[]
    for weighted in (True,False):
        x=[10**12]*1024
        for d in range(60):
            y=[sum(x[j]*(weight((i%4,j%4))//weight((i%4,)) if weighted else 100) for j in row) for i,row in enumerate(edges)]
            upper=max((b*10000+a-1)//a for a,b in zip(x,y))
            peak=max(y);x=[1+b*10**12//peak for b in y]
        out.append(upper)
    return out
