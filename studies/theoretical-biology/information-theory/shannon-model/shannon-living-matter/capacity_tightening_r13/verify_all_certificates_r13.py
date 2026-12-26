#!/usr/bin/env python3
"""Round 13. Sole author: Pomirleanu Vlad-Andrei."""
import hashlib
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
from functools import lru_cache
from fractions import Fraction as Q
from itertools import product

ROOT=Path(__file__).resolve().parent
LOCK='1bcb5bdc687735a771ada5ab963d1f5092e819174644ca557f7ae4eed633f789'
CODE='b700ac2b328210e71ea172a466929549ecbaf632f262667de0efb56201ecbd5b'
H=((100,144,128,88),(145,184,217,128),(130,224,184,144),(58,130,145,100))
TABLE={3:350,4:350,5:330,6:400,7:420,8:430,9:450,10:460,12:500,14:510,16:530,18:550,20:570,25:610,30:630}

def check(ok,why="check"):
    if not ok: raise ValueError(why)
@lru_cache(None)
def hp(n):
    k=max(x for x in TABLE if x<=n)
    return TABLE[k]+((n**2606//k**2606).bit_length()-1)//25
def gc(w):
    return sum(c==1 or c==2 for c in w)
def quad(w):
    pos=[i for i in range(len(w)-2) if w[i:i+3]==(2,2,2)]
    def test(i,d):
        return d==4 or any(test(j,d+1) for j in pos if i+4<=j<=i+10)
    return any(test(i,1) for i in pos)
def rc(w):
    return tuple(3-c for c in reversed(w))
def score(u):
    return sum(H[a][b] for a,b in zip(u,u[1:]))-5*(u[0] in (0,3))
def failures(w,last=False,maxspan=None):
    """Literal interval/arm enumeration. Include every negative witness."""
    end=len(w)
    for j in ([end] if last else range(9,end+1)):
        for i in range(max(0,j-maxspan) if maxspan else 0,j-8):
            for k in range(3,(j-i-3)//2+1):
                u=w[i:i+k]
                if rc(u)!=w[j-k:j]:continue
                h=score(u)
                if h>hp(j-i-2*k):
                    yield (j-i,k,h,hp(j-i-2*k))
def local(w):
    return all(len(set(w[i:i+4]))>1 for i in range(len(w)-3)) and not quad(w)
def dig(s):
    return tuple(map(int,s))
def witness():
    check([hp(n) for n in range(3,15)]==[350,350,330,400,420,430,450,460,474,500,512,510])
    check(quad(dig("2220"*3+"222")) and not quad(dig("222"+"0"*8+"2220"*2+"222")))
    w=dig("2321333213032131321312302031013230210")
    check(len(w)==37 and gc(w)==18 and local(w) and not list(failures(w)))
    expected=[[(33,5,592,591),(33,6,650,577)],[(38,5,641,627)],[(23,5,625,512)],[(28,5,580,550)]]
    for c,br in enumerate(("22122011301320232","22013223031230203","13123230320111203","23211100213313212")):
        v=w+(c,)
        check(local(v) and list(failures(v))==expected[c])
        period=v+dig(br)
        check(2*len(period)<=5*gc(period)<=3*len(period))
        z=period*2
        check(local(z) and not list(failures(z,maxspan=22)))
        arms={z[i:i+7] for i in range(len(period))}
        check(arms.isdisjoint(map(rc,arms)))
    p=dig("1031231021131200133112011")
    for s,span in zip(("3120","1202","0221","2213"),(18,19,21,22)):
        v=p+dig(s)
        check(local(v) and not list(failures(v[:-1])))
        check([t[:2] for t in failures(v)]==[(span,4)])
    check(Q("3.230125")**5>Q("3.814")**5*Q(".66")**2)
    check(4/Q("3.876078")**3>Q("3.876078")-Q("3.814"))
    print("Both obstructions reproduced. All negative witnesses on extensions:",expected)
def independent():
    # A small dictionary, independently counting run-safe words, then direct
    # subtractions of exact sets of words. No assumptions on longer contexts.
    short=[{()}]
    for n in range(1,10):
        short.append({v+(c,) for v in short[-1] for c in range(4)
                      if v[-3:]!=(c,c,c) and not list(failures(v+(c,),last=True))})
    check([len(d) for d in short[1:]]==[4,16,64,252,996,3936,15552,61452,242078])
    check(sum(2*9<=5*gc(v)<=3*9 for v in short[9])==124662)
    # Strict equality must be accepted. Test a real integer equality if
    # available and the other terminal charge convention as a negative control.
    eq=terminal=False
    for k in range(3,6):
        for u in product(range(4),repeat=k):
            for l in range(3,31):
                h=score(u)
                if h==hp(l):eq=True
                if u[0] in (0,3) and h<=hp(l)<h+5:terminal=True
    check(eq and terminal)
    print("Independent enumeration through length 9 passed.")

def components(g):
    # Kosaraju on the binary graph. Recursion depth at most 384.
    rev={i:[] for i in g}
    for i in g:
        for j in g[i]:rev[j].append(i)
    order=[]
    def visit(i,adj,seen,out):
        if i not in seen:
            seen.add(i)
            for j in adj[i]:visit(j,adj,seen,out)
            out.append(i)
    seen=set()
    for i in g:visit(i,g,seen,order)
    seen=set()
    for i in reversed(order):
        if i not in seen:
            out=[]
            visit(i,rev,seen,out)
            yield out

def polynomial(g,component):
    # Newton identities from exact power traces. Return det(I-zA).
    loc={v:i for i,v in enumerate(component)}
    r=[[loc[v] for v in g[u] if v in loc] for u in component]
    n=len(r)
    power=[[int(i==j) for j in range(n)] for i in range(n)]
    traces=[0]
    coeff=[1]
    for k in range(1,n+1):
        power=[[sum(power[j][c] for j in r[i]) for c in range(n)] for i in range(n)]
        traces.append(sum(power[i][i] for i in range(n)))
        t=-sum(coeff[k-i]*traces[i] for i in range(1,k+1))
        check(t%k==0)
        coeff.append(t//k)
    return tuple((i,a) for i,a in enumerate(coeff) if a)

def face():
    # Relax NoGQ for this upper bound only.
    g={v:[] for v in product((1,2),repeat=11) if local(v) and not list(failures(v))}
    check(len(g)==384)
    for u in g:
        for c in (1,2):
            v=u[1:]+(c,)
            if v in g and not list(failures(u+(c,),last=True)):g[u].append(v)
    polys=sorted((len(t),polynomial(g,t)) for t in components(g) if len(t)>1 or t[0] in g[t[0]])
    check(polys==[(20,((0,1),(3,-1),(4,-1)))]*2+[(40,((0,1),(15,-3),(16,-1)))]*2)
    check(Q(6,5)**4<Q(6,5)+1 and Q(6,5)**16>3*Q(6,5)+1)
    check(Q("1.22074408")**4<Q("2.22074408") and Q("1.22074409")**4>Q("2.22074409"))
    # Independent check on all length-three windows of the lower construction.
    tri=set()
    for a,b in product(((2,1,1),(2,1,1,1)),repeat=2):
        tri.update((a+b)[i:i+3] for i in range(len(a)))
    check(tri.isdisjoint(map(rc,tri)))
    print("All-GC cyclic components and det(I-zA):",polys)
def log2_bounds(x):
    def series(v):
        z=(v-1)/(v+1)
        check(0<=z<=Q(1,3))
        y=sum(2*z**k/k for k in range(1,50,2))
        return y,y+2*z**51/(51*(1-z*z))
    a,b=series(x)
    c,d=series(Q(2))
    return a/d,b/c

EXPECTED="""span 12 gq 1 candidates 106884 trie 400596 reachable 718680
cyclic 1 688052 688052
counts 4 16 64 252 996 3936 15552 61452 242078 950766 3715406 14470730
pf 1000 50 389724389 389724408
pruned
pf 660 50 324518607 324518612
pf 2000 50 568139419 568141037
span 13 gq 1 candidates 413444 trie 1505330 reachable 1657303
cyclic 1 1511868 1511868
counts 4 16 64 252 996 3936 15552 61452 242078 950766 3715406 14470730 56230648
pf 1000 50 388840525 388840574
pruned
pf 660 50 323802588 323802595
pf 2000 50 566439168 566443114"""

def transfer(exe):
    data=" ".join(map(str,[j for row in H for j in row]+[hp(i) for i in range(3,8)]))
    rows=subprocess.check_output([str(exe)],input=data,text=True).strip()
    check(rows==EXPECTED,"transfer output")
    print(rows)
    pf={}
    for line in rows.splitlines():
        p=line.split()
        if p[0]=="span":s=int(p[1])
        if p[0]=="pf":pf[s,int(p[1])]=tuple(int(x) for x in p[-2:])
    for tilt,l,u in ((660,31866,31868),(1000,32754,32758),(2000,43139,43282)):
        a,b=pf[12,tilt]
        c,d=pf[13,tilt]
        check(Q(l,10**7)<log2_bounds(Q(a,d))[0]<=log2_bounds(Q(b,c))[1]<Q(u,10**7))
    # Bound a finite cancellation and the positive untilted loss.
    check(Q(32754-31868,10**7)>Q("0.000088"))
    check(Q(43139-32758,10**7)>Q("0.00103"))

def arbitrary_history():
    t=Q(100668,100000)
    v=(1011,2317,2415,1000)
    L=Q("35.8")
    check(t**2606>2**25)
    for i in range(4):
        check(sum(t**(2*H[i][j])*v[j] for j in range(4))<L*v[i])
    check(2700*t**(-1260)*sum(v)/(min(v)*L)<Q(1,2)**3)
    check(L<Q("3.30")**3 and Q("3.30")<Q("3.39349964"))
    print("Arbitrary-history moment passed.")

def main():
    model=ROOT.parent/"formal"/"DNA"/"SantaLucia.lean"
    source=ROOT/"certificates"/"span.cpp"
    for p,h in ((model,LOCK),(source,CODE)):
        check(hashlib.sha256(p.read_bytes()).hexdigest()==h,"input digest")
    arbitrary_history()
    witness()
    independent()
    face()
    with tempfile.TemporaryDirectory() as name:
        d=Path(name)
        r=d/"capacity_tightening_r13"
        (r/"certificates").mkdir(parents=True)
        (d/"formal"/"DNA").mkdir(parents=True)
        script=r/Path(__file__).name
        shutil.copyfile(__file__,script)
        inputs=[]
        for p in (model,source):
            t=d/p.relative_to(ROOT.parent)
            shutil.copyfile(p,t)
            inputs.append(t)
        for t in inputs:
            a=t.read_bytes()
            t.write_bytes(bytes([a[0]^1])+a[1:])
            result=subprocess.run([sys.executable,"-I","-B",str(script)],capture_output=True)
            check(result.returncode==1 and b"input digest" in result.stderr,"tamper test")
            t.write_bytes(a)
        exe=d/"span"
        subprocess.run(["c++","-std=c++17","-O3","-Wall","-Wextra",str(source),"-o",str(exe)],check=True)
        transfer(exe)
    print("PASS R13. Both one-bit input mutations returned status 1.")
if __name__=="__main__":main()
