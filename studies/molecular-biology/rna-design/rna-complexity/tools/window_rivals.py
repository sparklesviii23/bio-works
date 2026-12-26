"""Rival lists for the local rigidity windows.

A window is a word over letters, the spacer N and the folded block B, with a
target string.  A spacer stands for at least theta unpaired sites with unknown letters.
With need=True every rival arc must enclose a spacer.  The script enumerates all
assignments of the variables, stage by stage, and collects a small list of rival
strings that excludes every assignment outside the claimed pattern.
"""
import itertools, sys
from functools import lru_cache
L='ACGU'; comp={'A':'U','U':'A','C':'G','G':'C'}
def wt_model(kind, perm=None):
    wc=2 if kind=='weighted' else 1; gu=0 if kind=='wc' else 1
    p=perm or {c:c for c in L}
    def f(x,y):
        a,b=p[x],p[y]
        if comp[a]==b: return wc
        if {a,b}=={'G','U'}: return gu
        return 0
    return {(x,y):f(x,y) for x in L for y in L}
PERMS=[{'A':'A','U':'U','C':'C','G':'G'},{'A':'U','U':'A','C':'C','G':'G'},{'A':'C','U':'G','C':'A','G':'U'},{'A':'G','U':'C','C':'U','G':'A'}]
def partner(t):
    st=[];p=[-1]*len(t)
    for i,c in enumerate(t):
        if c=='(': st.append(i)
        elif c==')': j=st.pop(); p[i]=j; p[j]=i
    return p
def score(w,t,wt,need):
    st=[];s=0;z=0
    for c,b in zip(w,t):
        if c in 'NB':
            if b!='.': return None
            z+=c=='N'; continue
        if b=='(': st.append((c,z))
        elif b==')':
            x,z0=st.pop(); q=wt[x,c]
            if q==0 or (need and z0==z): return None
            s+=q
    return s
def best_rival(w,t,wt,need):
    """a structure with score at least that of t, at least one new arc, and few
    new arcs; None when t is a design"""
    n=len(w); p=partner(t); M=10*n
    pre=[0]
    for c in w: pre.append(pre[-1]+(c=='N'))
    T=0
    for i in range(n):
        if p[i]>i:
            q=wt[w[i],w[p[i]]]
            if q==0: return 'illegal'
            T+=q
    NEG=-10**9
    # value = M*score - new arcs ; layer 0: any, layer 1: at least one new arc
    f=[[[0]*(n+1) for _ in range(n+2)],[[NEG]*(n+1) for _ in range(n+2)]]
    ch=[[[None]*(n+1) for _ in range(n+2)] for _ in range(2)]
    for i in range(n-1,-1,-1):
        for j in range(i+1,n+1):
            b=[f[0][i+1][j],f[1][i+1][j]]; c=[None,None]
            if w[i] not in 'NB':
                for k in range(i+1,j):
                    if w[k] in 'NB': continue
                    q=wt[w[i],w[k]]
                    if q and (not need or pre[k]>pre[i+1]):
                        new=p[i]!=k; a=q*M-new
                        v=a+f[0][i+1][k]+f[0][k+1][j]
                        if v>b[0]: b[0]=v;c[0]=(k,0,0)
                        opts=[(0,0)] if new else [(1,0),(0,1)]
                        for l,r in opts:
                            v=a+f[l][i+1][k]+f[r][k+1][j]
                            if v>b[1]: b[1]=v;c[1]=(k,l,r)
            f[0][i][j],f[1][i][j]=b; ch[0][i][j],ch[1][i][j]=c
    if f[1][0][n]<=T*M-M: return None
    s=['.']*n; st=[(0,n,1)]
    while st:
        i,j,y=st.pop()
        if i>=j: continue
        k=ch[y][i][j]
        if k is None: st.append((i+1,j,y))
        else: s[i]='(';s[k[0]]=')';st.append((i+1,k[0],k[1]));st.append((k[0]+1,j,k[2]))
    return ''.join(s)
def alive(w,t,rivals,wt,need):
    k=score(w,t,wt,False)
    if k is None: return False
    for r in rivals:
        s=score(w,r,wt,need)
        if s is not None and s>=k: return False
    return True
def collect(words,t,wts,need,good):
    """words: iterable of words; good(w): claimed pattern"""
    rivals=[]; cnt=0; left=[]
    for wt in wts:
        for w in words():
            cnt+=1
            if good(w): continue
            if not alive(w,t,rivals,wt,need): continue
            r=best_rival(w,t,wt,need)
            if r is None: left.append(w); continue
            rivals.append(r)
    # prune with kill sets
    bad=[(q,w) for q in range(len(wts)) for w in dict.fromkeys(words()) if not good(w) and score(w,t,wts[q],False) is not None]
    kill=[]
    for r in rivals:
        b=0
        for i,(q,w) in enumerate(bad):
            s=score(w,r,wts[q],need)
            if s is not None and s>=score(w,t,wts[q],False): b|=1<<i
        kill.append(b)
    need_all=0
    for b in kill: need_all|=b
    keep=[];cov=0
    while cov!=need_all:
        j=max(range(len(rivals)),key=lambda j:bin(kill[j]&~cov).count('1')); keep.append(rivals[j]); cov|=kill[j]
    return keep,cnt,left
