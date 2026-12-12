#!/usr/bin/env python3
"""Replay the two growth inequalities and the Phase 6 ceiling audit.
Uses Python 3.9+ (standard library) and a C++17 compiler for the large integer loop.
No project files, network, floating point, numerical solvers or Python assertions.
"""
import hashlib
import itertools
import json
from fractions import Fraction as Q
from pathlib import Path
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
ABC = "ACGT"
B = Q(321777602, 100000000)
U = Q(386587, 100000)
L = Q(3235432, 1000000)
TABLE = {3:350, 4:350, 5:330, 6:400, 7:420, 8:430, 9:450, 10:460,
         12:500, 14:510, 16:530, 18:550, 20:570, 25:610, 30:630}
ENERGIES = [(-100,-144,-128,-88), (-145,-184,-217,-128),
            (-130,-224,-184,-144), (-58,-130,-145,-100)]


def require(ok, message):
    if not ok:
        raise ValueError(message)


def hp(n):
    x = max(i for i in TABLE if i <= n)
    return TABLE[x] + ((n**2606 // x**2606).bit_length()-1)//25


def arm(u):
    v = [ABC.index(c) for c in u]
    return (5 if v[0] in (0, 3) else 0) + sum(
        ENERGIES[a][b] for a, b in zip(v, v[1:]))


def rc(s):
    return ''.join(ABC[3-ABC.index(c)] for c in reversed(s))


def log_interval(x):
    # For 1 <= x <= 4, ln(x) = 2 atanh(z). Bound the omitted
    # positive terms by a geometric series with denominator >= 121.
    require(1 <= x <= 4, "log range")
    z = (x-1)/(x+1)
    low = sum(2*z**k/k for k in range(1, 120, 2))
    return low, low + 2*z**121/(121*(1-z*z))


def rates():
    a, b = log_interval(Q(2))
    for x, lo, hi in [(B,168606390,168606391), (U,195079312,195079313),
                      (L,169395800,169395900),
                      (Q(64033713646312613,20000000000000000),167883100,167883200),
                      (Q(3127943232870404859,10**18),164521400,164521500),
                      (Q(38973,10000),196247400,196247500)]:
        u, v = log_interval(x)
        require(lo*b < 10**8*u and 10**8*v < hi*a, "log bracket "+str(x))
    require(Q(1693959,10**6) - Q(57,10000)/b < Q(168574,10**5), "ceiling")
    require(B > Q(64033713646312613,20000000000000000) and U < Q(38973,10000),
            "baseline comparison")


def apply(graph, v):
    return [sum(v[t] for t in row) for row in graph]


def power(graph, v, p):
    for _ in range(p):
        v = apply(graph, v)
    return v


def parry(graph):
    # P = A^36. Bound every entry relative to the product of its
    # row and column sums. The two Perron vectors may have zeros.
    n, p = len(graph), 36
    r = power(graph, [1]*n, p)
    ar = apply(graph, r)
    require(min(r) >= 0 and max(r) > 0, "power vector")
    require(all(3*x <= y and y*L.denominator <= x*L.numerator
                for x,y in zip(r, ar)), "envelope")
    # Ar <= Lr and r=A^p 1 imply rho <= L even on zero rows.
    back = [[] for _ in graph]
    for i, row in enumerate(graph):
        for j in row:
            back[j].append(i)
    left = power(back, [1]*n, p)
    total = sum(r)
    # A row sum is <=4^36, so 80-bit lanes cannot carry.
    packed = power(graph, [1 << (80*i) for i in range(n)], p)
    for i, z in enumerate(packed):
        data = z.to_bytes(10*n, 'little')
        for j, y in enumerate(left):
            a = int.from_bytes(data[10*j:10*j+10], 'little') * total
            b = r[i]*y
            require(10000*abs(a-b) <= b, "Perron enclosure")
    require(sum(x*y for x,y in zip(left,r)) > 0, "nonempty core")
    return left, r


def verify_lower():
    raw = (HERE/'certificates/lower.json').read_bytes()
    require(hashlib.sha256(raw).hexdigest() ==
            '4dc7785e152eb13913f1fa9a0bf2b5bd0e55b3d93d01e1182484d454ffafb0c7',
            "changed certificate")
    obj = json.loads(raw)
    words = obj['windows']
    require(words == sorted(set(words)) and len(words) == 1757, "edge set")
    ws = set(words)
    for w in words:
        require(len(w)==6 and set(w)<=set(ABC) and 'GGG' not in w
                and all(c*4 not in w for c in ABC) and rc(w) not in ws, "unsafe edge")
    states = sorted({w[:5] for w in ws} | {w[1:] for w in ws})
    n = len(states)
    require(n == 592, "state set")
    index = dict(zip(states, range(n)))
    nxt = [{c:index[s[1:]+c] for c in ABC if s+c in ws} for s in states]
    g = [list(row.values()) for row in nxt]
    for key in ('r','qL','qH'):
        v = obj[key]
        require(len(v)==n and all(type(x) is int and x>=0 for x in v), key)
    r = obj['r']
    require(max(r)>0, "empty weight")
    for key, theta, lam, e in [('qL',Q(16,25),Q(1328908796803,500000000000),2),
                               ('qH',Q(97,50),Q(926466452203,200000000000),3)]:
        q = obj[key]
        require(min(q)>0 and (0<theta<1 if e==2 else theta>1), "tilt")
        for i,row in enumerate(nxt):
            require(sum(q[t]*(theta if c in 'GC' else 1) for c,t in row.items())
                    <= lam*q[i], "tilt row")
        require(lam**5 < B**5 * theta**e, "tilt rate")
    left, right = parry(g)

    def force(v, u):
        for c in reversed(u):
            v = [v[row[c]] if c in row else 0 for row in nxt]
        return v

    # Check all arm lengths, including the infinite loop tail.
    H = {l:hp(l) for l in range(3, 172)}
    require(min(H.values())>=330 and min(map(min,ENERGIES))>=-224, "short arms")
    defects, mass = {}, Q(0)
    full_count = count = 0
    for k in range(3,6):
        for tup in itertools.product(ABC, repeat=k):
            u = ''.join(tup)
            a = arm(u)
            require(a+H[161]>=0, "unbounded loop tail")
            lengths = [l for l in range(3,161) if a+H[l]<0]
            if not lengths:
                continue
            z, y = force(r,rc(u)), force(right,rc(u))
            if not any(z) and not any(y):
                continue
            if not any(force([1]*n,u)):
                continue
            # Every proper contiguous sub-arm retains the matching
            # antiparallel segment. Moving its inner end widens the loop.
            sub = [(arm(u[i:j]),2*(k-j)) for i in range(k)
                   for j in range(i+3,k+1) if i or j!=k]
            for l in range(1,max(lengths)+1):
                z, y = apply(g,z), apply(g,y)
                if l not in lengths:
                    continue
                m = 2*k+l
                f = force(y,u)
                mass += sum(x*t for x,t in zip(left,f)) / L**m
                h = force(z,u)
                if any(h):
                    full_count += 1
                    if any(e+H[l+extra]<0 for e,extra in sub):
                        continue
                    count += 1
                    row = defects.setdefault(m,[0]*n)
                    for i,t in enumerate(h):
                        row[i] += t
    print('Nonzero weighted patterns, original and reduced:', full_count, count,
          'maximum retained span:', max(defects))
    require((full_count,count,max(defects)) == (2081,1476,42), "pattern audit")
    mass /= sum(x*y for x,y in zip(left,right))
    require(mass * Q(9999,10001)**2 > Q(57,10000), "Parry mass")
    print('[EXACT BOUND] h - mu/ln(2) < 1.68574 for Phase 6 W=6')
    # Clear all denominators at once.
    p, q = B.numerator, B.denominator
    M = max(defects)
    scale = q*p**(M-1)
    costs = [(q**m*p**(M-m), v) for m,v in sorted(defects.items())]
    for i,x in enumerate(apply(g,r)):
        require(x*scale >= p**M*r[i]+sum(c*v[i] for c,v in costs),
                'lower inequality at '+states[i])
    print('[EXACT BOUND] C(0) >= log2(3.21777602) > 1.68606390',flush=True)

# The native kernel is part of the verifier. No source or code is loaded
# from certificate data. Inputs are fixed by the proposition below.
KERNEL = r'''
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <vector>
using namespace std;
using U = uint32_t;
using Wide = uint64_t;
using Row = array<U,4>;
constexpr U BAD = UINT32_MAX, CAP = 160000000;
vector<Row> go;
void check(bool b) {
    if (!b) { fprintf(stderr,"Upper check failed\n"); exit(1); }
}
U node() {
    check(go.size()<CAP);
    go.push_back({});
    return U(go.size()-1);
}
// Words are big-endian base four, with A,C,G,T encoded 0,1,2,3.
// Final letters mark forbidden transitions, never terminal states.
void forbid(Wide word,int n) {
    U s=0;
    for (int i=n-1;i>0;--i) {
        U &t=go[s][(word>>(2*i))&3];
        if (t==BAD) return;
        if (!t) t=node(); // reserve(CAP) keeps references valid
        s=t;
    }
    go[s][word&3]=BAD;
}
constexpr int st[4][4]={{-100,-144,-128,-88},{-145,-184,-217,-128},
                        {-130,-224,-184,-144},{-58,-130,-145,-100}};
constexpr int hp[]={0,0,0,350,350,330,400,420,430,450,460,474};
int energy(U a,int k,int l) {
    U first=a>>(2*k-2);
    int e=hp[l]+((first==0||first==3)?5:0);
    for (int i=1;i<k;i++) e+=st[(a>>(2*i))&3][(a>>(2*i-2))&3];
    return e;
}
void build() {
    go.reserve(CAP);
    node();
    for (U c=0;c<4;c++) forbid(85*c,4);
    for (int n=9;n<=17;n++) for (int k=3;2*k+3<=n;k++) {
        int l=n-2*k;
        for (U a=0;a<(1u<<(2*k));a++) {
            if (energy(a,k,l)>=0) continue;
            // A shorter negative suffix arm with the same loop suffices.
            bool redundant=false;
            for (int j=3;j<k;j++)
                if (energy(a% (1u<<(2*j)),j,l)<0) redundant=true;
            if (redundant) continue;
            U rc=0;
            for (int i=0;i<k;i++) rc=4*rc+3-((a>>(2*i))&3);
            for (U x=0;x<(1u<<(2*l));x++) {
                Wide w=(Wide(a)<<(2*l+2*k))+(Wide(x)<<(2*k))+rc;
                // Discard words containing a four-run. Each 01 lane of
                // 'same' marks equality of the adjacent two-bit digits.
                Wide d=w^(w>>2);
                Wide same=~(d|(d>>1))&0x5555555555555555ULL;
                if (same&(same>>2)&(same>>4)&((Wide(1)<<(2*(n-3)))-1)) continue;
                forbid(w,n);
            }
        }
    }
    // Complete missing arcs in breadth-first order. A failure target
    // represents the longest proper suffix still in the live trie.
    vector<U> fail(go.size()),q;
    q.reserve(go.size());
    for (U t:go[0]) { check(t && t!=BAD); q.push_back(t); }
    for (size_t p=0;p<q.size();p++) {
        U s=q[p];
        for (U c=0;c<4;c++) {
            U &t=go[s][c], f=go[fail[s]][c];
            if (t==BAD || f==BAD) t=BAD;
            else if (!t) t=f;
            else { fail[t]=f; q.push_back(t); }
        }
    }
    // Compact the reachable rows, using the old failure array as a map.
    fill(fail.begin(),fail.end(),0);
    for (U s:q) fail[s]=1;
    U j=1;
    for (U i=1;i<go.size();i++) if (fail[i]) fail[i]=j++;
    check(j==q.size()+1);
    check(go.size()==137897345 && j==118852716);
    for (U i=0;i<go.size();i++) if (!i || fail[i]) {
        Row r=go[i];
        for (U &t:r) {
            if (t==BAD) t=j;
            else { check(t<go.size() && (!t||fail[t])); t=fail[t]; }
        }
        go[fail[i]]=r;
    }
    go.resize(j);
}
int main() {
    build();
    U N=go.size();
    vector<U> v(N+1,1u<<31),w(N+1);
    v[N]=0; // the omitted edge contributes zero
    for (int it=0;it<=40;it++) {
        for (U i=0;i<N;i++) {
            const Row &a=go[i];
            Wide y=Wide(v[a[0]])+v[a[1]]+v[a[2]]+v[a[3]];
            if (it==40) {
                check(v[i]>0 && y*100000 <= Wide(386587)*v[i]);
            } else {
                w[i]=max(U(1),U(y/4));
            }
        }
        v.swap(w);
    }
    printf("Verified %u upper rows.\n",N);
}
'''


def verify_upper():
    recipe = json.loads((HERE/'certificates/upper.json').read_bytes())
    require(all(type(x) is int for x in recipe.values()) and recipe == {
        'span':17, 'initial':2**31, 'steps':40, 'raw_states':137897345,
        'live_states':118852716, 'numerator':U.numerator,
        'denominator':U.denominator}, 'upper recipe')
    require([hp(i) for i in range(3,12)] == [350,350,330,400,420,430,450,460,474],
            'loop table')
    with tempfile.TemporaryDirectory() as tmp:
        src = Path(tmp)/'check.cpp'
        exe = Path(tmp)/'check'
        src.write_text(KERNEL)
        subprocess.run(['c++','-std=c++17','-O3',str(src),'-o',str(exe)],check=True)
        subprocess.run([str(exe)],check=True)
    print('[EXACT BOUND] C(0) <= log2(3.86587) < 1.95079313')


if __name__ == '__main__':
    rates()
    verify_lower()
    verify_upper()
    print('All certificates verified.')
