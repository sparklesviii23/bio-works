"""Verify exclusions for every pair of passive exponential rates.

Two integer interval tests on nonnegative state amplitudes and future decay.
Any active inputs with nonnegative sign are allowed.
"""
from common_flow import np,pd,frac,F,records,decide,save
from decay import mixture,monotone
from functools import lru_cache

N=2**22
S=10**10

@lru_cache(maxsize=16384)
def powers(x):
    return [int(x)**j for j in range(49)]


def box(bounds,u,v,s,t):
    # Fast rate in [u/N,v/N]. Slow rate in [s/N,t/N].
    l,h=bounds;d=len(l)//2;n=len(l)
    a,b,c,f,M=map(powers,(u,v,s,t,N))
    if any(h[0]*f[j]<l[j]*M[j] or l[0]*a[j]>h[j]*M[j] for j in range(1,d)):return 'endpoints'
    # The first measured quiet value is A+B. Upper bounds use the small
    # rates; lower bounds use the large rates. Eliminate A.
    lo,ld=0,1
    hi,hd=h[0],1
    for i in range(d):
        if c[i]*hi>h[i]*M[i]*hd:hi,hd=h[i]*M[i],c[i]
    for j in [d-1,*range(d-1)]:
        for i in range(d):
            m=b[j]*c[i]-a[i]*f[j]
            r=b[j]*h[i]*M[i]-a[i]*l[j]*M[j]
            if m>0 and r*hd<m*hi:hi,hd=r,m
            elif m<0 and r*ld<m*lo:lo,ld=-r,-m
            elif m==0 and r<0:return 'quiet'
            if lo*hd>hi*ld:return 'quiet'
    assert s>=u
    # Later input cannot reduce a component faster than free decay.
    # B_j >= c^j B_0 and z_{j+k} >= a^k l_j + (c^k-a^k) c^j B_0.
    for j in range(d-1,n):
        for k in range(1,n+1-j):
            if (c[k]-a[k])*c[j]*lo>(M[j+k]*h[(j+k)%n]-a[k]*M[j]*l[j])*ld:
                return 'future'
    return ''


def check(y,cap=60000):
    L=[max(0,int(np.floor((z-2)*S))) for z in y]
    U=[int(np.ceil((z+2)*S)) for z in y]
    assert all(F(l,S)<=max(F(0),v-2) and F(h,S)>=v+2 for v,l,h in zip(y,L,U))
    assert min(U)>=0
    queue=[(0,N,0,N)]
    used=0
    count=dict(endpoints=0,quiet=0,future=0)
    while queue:
        used+=1
        a,b,c,d=queue.pop()
        if d<a:continue
        c=max(a,c);b=min(b,d)
        why=box((L,U),a,b,c,d)
        if why:
            count[why]+=1
            continue
        if used>cap or max(b-a,d-c)<=1:return False,(a/N,b/N,c/N,d/N),used,count
        if b-a>d-c:
            h=(a+b)//2
            queue.extend([(a,h,c,d),(h,b,c,d)])
        else:
            h=(c+d)//2
            queue.extend([(a,b,c,h),(a,b,h,d)])
    return True,None,used,count


def allgaps(y):
    d=len(y)//2
    count=dict(order=0,moment=0,boxes=0,endpoints=0,quiet=0,future=0,remaining=0)
    for i in range(len(y)):
        z=y[i:]+y[:i]
        if monotone(z[:d])>2:count['order']+=1;continue
        if mixture(z[:d])[0]>2:count['moment']+=1;continue
        done,region,used,by=check(z)
        count['boxes']+=used
        for key in by:count[key]+=by[key]
        if not done:count['remaining']+=1
    return count




