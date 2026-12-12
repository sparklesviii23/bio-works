#!/usr/bin/env python3
"""Round 2 exact replay. Python 3.9+ and GCC or Clang with C++17 and unsigned 128-bit support."""
from fractions import Fraction as Q
import hashlib
from pathlib import Path
import tempfile
import subprocess

ROOT=Path(__file__).resolve().parent
DIGESTS={'edges.bin': 'e965f2d08bc67f42a677ac1acab7ca1ad59d3b310765d779dfeb83d4758b4f7f', 'weights.txt': '98ca5a73b3c9ce379dfed5d62b2b66d679952a54e48aa48f4ec3498daf8edd72', 'upper.json': '830f4a455a25f3a2f396641948329b6683f4c759949dc9d099c2445efdab6e59'}
B,U=Q(33747,10000),Q(1931841,500000)
table={3:350,4:350,5:330,6:400,7:420,8:430,9:450,10:460,12:500,
       14:510,16:530,18:550,20:570,25:610,30:630}


def check(condition):
    if not condition:
        raise ValueError("certificate check failed")


def hp(n):
    k=max(x for x in table if x<=n)
    return table[k]+((n**2606//k**2606).bit_length()-1)//25


def logs(x):
    z=(x-1)/(x+1)
    y=sum(2*z**k/k for k in range(1,120,2))
    return y,y+2*z**121/(121*(1-z*z))


def arithmetic():
    a,b=logs(Q(2))
    check(10**8*logs(B)[0]>175475925*b and 10**8*logs(U)[1]<194997636*a)
    check(B>Q(321777602,10**8) and U<Q(386587,100000))
    check(Q(2975,1000)**5<B**5*Q(73,100)**2)
    check(Q(4460,1000)**5<B**5*Q(160,100)**3)
    check([hp(n) for n in range(3,13)]==[350,350,330,400,420,430,450,460,474,500])
    # The first-factor union bound for loops beyond 30*2^J.
    t=Q(403,400)
    for row in [(100,144,128,88),(145,184,217,128),(130,224,184,144),(58,130,145,100)]:
        check(sum(t**x for x in row) < 16*Q(93,100))
    check(t**104>Q(13,6))
    # A concrete failure of symbolwise complement symmetry.
    check(-224-128+hp(3)<0<=-217-130+hp(3))


UPPER=r"""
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
constexpr U BAD = UINT32_MAX, CAP = 240000000;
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
constexpr int hp[]={0,0,0,350,350,330,400,420,430,450,460,474,500};
int energy(U a,int k,int l) {
    U first=a>>(2*k-2);
    int e=hp[l]+((first==0||first==3)?5:0);
    for (int i=1;i<k;i++) e+=st[(a>>(2*i))&3][(a>>(2*i-2))&3];
    return e;
}
// Check whether the candidate contains any shorter negative stem.
// p indexes the right end, measured from the rightmost base.
bool shorter(Wide w,int n) {
    for (int p=0;p+9<=n;p++,w>>=2) {
        for (int span=9;span<=n-p;span++) {
            if(span==n) continue;
            int k=0;
            while (2*k+5<=span &&
                 (((w>>(2*k))^(w>>(2*(span-k-1))))&3)==3) {
                ++k;
                if(k>=3 && energy((w>>(2*(span-k)))&((1u<<(2*k))-1),k,span-2*k)<0)
                    return true;
            }
        }
    }
    return false;
}
void build() {
    go.reserve(CAP);
    node();
    for (U c=0;c<4;c++) forbid(85*c,4);
    for (int n=9;n<=18;n++) for (int k=3;2*k+3<=n;k++) {
        int l=n-2*k;
        for (U a=0;a<(1u<<(2*k));a++) {
            if (energy(a,k,l)>=0) continue;
            if (n==18 && k==4 && a>=80) continue;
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
                if (!shorter(w,n)) forbid(w,n);
            }
        }
    }
    check(go.size()==217501951);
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
    check(j==217501951);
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
    for (int it=0;it<=46;it++) {
        for (U i=0;i<N;i++) {
            const Row &a=go[i];
            Wide y=Wide(v[a[0]])+v[a[1]]+v[a[2]]+v[a[3]];
            if (it==46) check(v[i] && 500000*y<=Wide(1931841)*v[i]);
            else w[i]=max(U(1),U(y/4));
        }
        v.swap(w);
    }
    printf("Verified %u upper rows.\n",N);
}
"""
LOWER=r"""
#include <cstdint>
#include <cstdio>
#include <vector>
#include <array>
#include <algorithm>
#include <iostream>
#include <map>
#include <cstdlib>
#include <utility>
#include <limits>
using namespace std;
using U=uint32_t;
using Z=uint64_t;
const int st[4][4]={{-100,-144,-128,-88},{-145,-184,-217,-128},{-130,-224,-184,-144},{-58,-130,-145,-100}};
int hp[340];
bool bad(U x,int m){
 for(int s=9;s<=m;s++){
  int e=0;
  for(int j=0;2*j+5<=s;j++){
   int c=x>>(2*(s-j-1))&3;
   if(c+(x>>(2*j)&3)!=3)break;
   e+=j?st[(x>>(2*(s-j)))&3][c]:5*(c==0||c==3);
   if(e+hp[s-2*j-2]<0)return true;
  }
 }
 return false;
}
using Row=array<U,4>;
vector<char> E(1<<20);
vector<Row> mat(int m){
 vector<U> keys;
 for(U i=0;i<E.size();i++)if(E[i]&&!bad(i,10)&&!bad(i>>2,9))keys.push_back(i);
 for(int j=11;j<m;j++){
  vector<U> next;
  for(U x:keys)for(U y=4*x;y<4*x+4;y++)
    if(E[y% E.size()]&&!bad(y,j))next.push_back(y);
  keys.swap(next);
 }
 U n=keys.size(),M=(1u<<(2*(m-1)))-1;
 vector<Row> g(n+1); U p[4]={};
 for(U i=1;i<=n;i++)for(U c=0;c<4;c++){
  U w=4*keys[i-1]+c;
  if(!E[w%E.size()]||bad(w,m))continue;
  U &t=p[w>>(2*m-2)];
  while(t<n&&keys[t]<(w&M))t++;
  if(t==n||keys[t]!=(w&M))abort();
  g[i][c]=t+1;
 }
 return g;
}

using Big=__uint128_t;
void check(bool b){ if(!b){fprintf(stderr,"failed certificate check\n"); exit(2);} }
Z small(Big x){check(x<(Big(1)<<64));return Z(x);}
int digit(U w,int j){return (w>>(2*j))&3;}
int rc(int w,int k){
    int r=0;
    for(int j=0;j<k;j++)r=4*r+3-digit(w,j);
    return r;
}
int arm(int w,int k){
    int x=digit(w,k-1),e=5*(x==0||x==3);
    for(int j=1;j<k;j++)e+=st[digit(w,j)][digit(w,j-1)];
    return e;
}
// Class zero is the rejecting sink. Every other class consists of
// nine-letter histories with the same four successor classes.
vector<Row> base(){
    const U n=1<<18;
    vector<Row> t(n+1);
    U count=0;
    for(U w=0;w<E.size();w++)if(E[w]){
        count++;
        check(!E[rc(w,10)]);
        for(int j=0;j<=7;j++)check(((w>>(2*j))&63)!=42);
        for(int j=0;j<=6;j++)check(((w>>(2*j))&255)%85!=0);
        t[1+w/4][w%4]=1+w%n;
    }
    check(count==376808);
    vector<U> cls(n+1,1);cls[0]=0;
    for(int h=0;h<100;h++){
        map<Row,U> names;
        vector<Row> g;
        vector<U> next(n+1);
        for(U i=0;i<=n;i++){
            Row r=t[i];for(U &x:r)x=cls[x];
            auto z=names.emplace(r,U(g.size()));
            if(z.second)g.push_back(r);
            next[i]=z.first->second;
        }
        if(next==cls)return g;
        cls.swap(next);
    }
    abort();
}
// Deterministic tilted power iterations. Ceil preserves the support of
// the true power, so zero entries have no paths of the indicated length.
void tilt(const vector<Row>& g,int theta,int bound,int norm,int rounds){
    size_t n=g.size();
    vector<Z> v(n,1ULL<<42),z(n);v[0]=0;
    for(int j=0;j<=rounds;j++){
        for(U i=1;i<n;i++){
            Row a=g[i];
            Z y=small(100*(Big(v[a[0]])+v[a[3]])+theta*(Big(v[a[1]])+v[a[2]]));
            if(j==rounds)check(Big(10)*y<=Big(bound)*v[i]);
            else z[i]=y/norm+(y%norm!=0);
        }
        v.swap(z);
    }
    printf("Verified tilt %d/100 on %zu rows.\n",theta,n-1);fflush(stdout);
}
using Steps=vector<pair<U,U>>;
// Cache five-letter forward maps. This is purely a speedup.

vector<vector<U>> jump;
Steps force(const vector<Row>& g,int a,int k){
    Steps t;
    for(U i=1;i<g.size();i++){
        U x=i;int left=k;
        if(k>=5){left=k-5;x=jump[a>>(2*left)][i];}
        while(x&&left>0){--left;x=g[x][digit(a,left)];}
        if(x)t.push_back({i,x});
    }
    return t;
}
constexpr Z P=33747,Q=10000;
constexpr Z C=((Q<<32)+P-1)/P;
Z discount(Z x){return Z((Big(x)*C+0xffffffffULL)>>32);}
void lower(const vector<Row>& g,const vector<Z>& r){
    U n=g.size();
    check(n==8222 && r.size()==n && !r[0]);
    jump.assign(1024,vector<U>(n));
    for(U a=0;a<1024;a++)for(U s=1;s<n;s++){
        U x=s;for(int j=4;j>=0;j--)x=g[x][digit(a,j)];
        jump[a][s]=x;
    }
    vector<Z> z(n),y(n),cost(n);
    U patterns=0,arms=0,maxl=0;
    for(int k=3;k<=9;k++)for(int u=0;u<(1<<(2*k));u++){
        int e=arm(u,k);
        if(e>=-330)continue;
        auto right=force(g,rc(u,k),k);
        if(right.empty())continue;
        auto left=force(g,u,k);
        if(left.empty())continue;
        check(e+hp[316]>=0);
        vector<int> ls;
        for(int l=3;l<=315;l++)if(e+hp[l]<0){
            bool minimal=true;
            for(int j=3;j<k;j++)for(int a=0;a+j<=k;a++)
                if(arm(u>>(2*a),j)+hp[l+2*a]<0)minimal=false;
            if(minimal)ls.push_back(l);
        }
        if(ls.empty())continue;
        arms++;patterns+=ls.size();maxl=max(maxl,U(ls.back()));
        fill(z.begin(),z.end(),0);
        for(auto ij:right)z[ij.first]=r[ij.second];
        vector<Z> sums(left.size());
        int cur=0;
        for(int l:ls){
            while(cur<l){
                ++cur;
                for(U i=1;i<n;i++){
                    Row a=g[i];
                    Z v=small(Big(z[a[0]])+z[a[1]]+z[a[2]]+z[a[3]]);
                    y[i]=discount(v);
                }
                z.swap(y);
            }
            for(U j=0;j<left.size();j++)
                sums[j]=small(Big(sums[j])+z[left[j].second]);
        }
        for(U j=0;j<left.size();j++){
            Z x=sums[j];
            for(int i=1;i<2*k;i++)x=discount(x);
            U s=left[j].first;
            cost[s]=small(Big(cost[s])+x);
        }
    }
    printf("Arms %u, templates %u, last loop %u.\n",arms,patterns,maxl);
    check(patterns==1002085 && maxl==315);
    for(U i=1;i<n;i++){
        Big v=0;for(U x:g[i])v+=r[x];
        check(r[i]>0 && v*Q>=Big(P)*r[i]+Big(cost[i])*Q);
    }
    printf("Verified %u lower rows.\n",n-1);
}
int main(){
    for(int &x:hp)check(bool(cin>>x));
    for(U i=0;i<E.size();i+=8){
        U b;check(bool(cin>>b)&&b<256);
        for(int j=0;j<8;j++)E[i+j]=(b>>j)&1;
    }
    vector<Z> r(8222);for(auto &x:r)check(bool(cin>>x));
    auto g=base();
    tilt(g,160,4460,445,60);
    tilt(mat(14),73,2975,298,55);
    lower(g,r);
}
"""


def replay():
    arithmetic()
    files={}
    for name,h in DIGESTS.items():
        data=(ROOT/'certificates'/name).read_bytes()
        check(hashlib.sha256(data).hexdigest()==h)
        files[name]=data
    v=list(map(int,files['weights.txt'].split()))
    check(len(v)==8222 and min(v)>=0 and max(v)<2**64 and len(files['edges.bin'])==2**17)
    seq=[0]*3+[hp(n) for n in range(3,340)]+list(files['edges.bin'])+v
    with tempfile.TemporaryDirectory() as d:
        for name,src,inp in [('lower',LOWER,' '.join(map(str,seq))),('upper',UPPER,'')]:
            path=Path(d)/(name+'.cpp')
            exe=Path(d)/name
            path.write_text(src)
            subprocess.run(['c++','-O3','-std=c++17',str(path),'-o',str(exe)],check=True)
            subprocess.run([exe],input=inp,text=True,check=True)
            print(name,'passed',flush=True)
    print('[EXACT BOUND] 1.75475925 < log2(3.3747) <= C(0) <= log2(3.863682) < 1.94997636')


if __name__=='__main__':
    replay()
