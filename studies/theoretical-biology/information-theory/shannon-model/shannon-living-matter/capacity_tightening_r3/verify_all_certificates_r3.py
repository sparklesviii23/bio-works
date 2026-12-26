#!/usr/bin/env python3
"""Round 3 proof replay. No floating point or external data.
Python >=3.9 and C++17 (Clang or GCC, 64-bit platform with unsigned __int128).
"""
import tempfile
import subprocess
from pathlib import Path
from fractions import Fraction as Q
import hashlib
def require(ok):
    if not ok: raise ValueError('check failed')
def diag(f):
    b=f.read_bytes()
    require(len(b)==2**17)

    edges=[i*8+c for i,byte in enumerate(b) for c in range(8) if byte>>c&1]
    require(len(edges)==376808)
    r=[[] for _ in range(4**9)]
    for w in edges:r[w>>2].append(w%(4**9))
    A=lambda x:[sum(x[t] for t in g) for g in r]
    x=[1]*len(r)
    for _ in range(65):x=A(x)
    y=A(x)
    require(max(x)>0)

    return x,y
def logs(x):
    z=(x-1)/(x+1)
    y=sum(2*z**k/k for k in range(1,120,2))
    return y,y+2*z**121/(121*(1-z*z))
def certify(f):
    x,y=diag(f)
    require(all(3427270411449*u<=10**12*v<=3427270411478*u for u,v in zip(x,y)))
    a,b=logs(Q(2))
    require(logs(Q(3427270411449,10**12))[0]*10**10>17770600249*b)
    require(logs(Q(3427270411478,10**12))[1]*10**10<17770600250*a)
    r,s=logs(Q(33747,10000))
    require(17547592568*b<10**10*r and 10**10*s<17547592570*a)
    print("Round 2 entropy verified")
ROOT=Path(__file__).resolve().parent
DIGESTS={'charge.txt': '9903206b298f1932f32c62ff101ea088125fc54c72d17676d605b82b5c69d46e', 'envelope.txt': 'a78a44d28eab62a744e4206bfc2b5b2cd11560af07cdbc2ed1cdccc92791d70e', 'graph.bin': '9f76bb677878fc721b70ad04c05f831ed734c41a9e3ba4f668205a08f1d1db9b', 'recipe.json': '7126cd74a5d7e16c1b38f8c0d2f9a6a00d4fda8be93632fa867e522fff56f11f', 'round2.bin': 'e965f2d08bc67f42a677ac1acab7ca1ad59d3b310765d779dfeb83d4758b4f7f'}
TABLE={3:350,4:350,5:330,6:400,7:420,8:430,9:450,10:460,12:500,
       14:510,16:530,18:550,20:570,25:610,30:630}

def hp(n):
    k=max(x for x in TABLE if x<=n)
    return TABLE[k]+((n**2606//k**2606).bit_length()-1)//25

def arithmetic():
    require([hp(n) for n in range(3,14)]==[350,350,330,400,420,430,450,460,474,500,512])
    b=Q(338956,100000)
    require(Q(29886,10000)**5 < b**5*Q(73,100)**2)
    require(Q(43700,10000)**5 < b**5*Q(155,100)**3)
    a,c=logs(Q(2))
    for x,lower,upper in [(b,176109800,176109801),
                          (Q(3860627,10**6),194883517,194883518),
                          (Q(3860641,10**6),194884040,194884041),
                          (Q(3443258,10**6),178377428,178377429),
                          (Q(3443260,10**6),178377512,178377513),
                          (Q(34195,10000),177378538,177378539)]:
        lo,hi=logs(x)
        require(10**8*lo>lower*c and 10**8*hi<upper*a)
    require(b>Q(33747,10000) and Q(3860641,10**6)<Q(1931841,500000))
    # Secant gain in bits per decimal order of live lower-graph states.
    x,y=logs(b/Q(33747,10000))
    l,h=logs(Q(14978,8221))
    e,f=logs(Q(5,2))
    require(x*(e+2*a)*10**6>24330*c*h and y*(f+2*c)*10**6<24331*a*l)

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
int hp[420];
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
vector<char> E(1<<22);
vector<Row> mat(int m){
 vector<U> keys;
 for(U i=0;i<E.size();i++)if(E[i]&&!bad(i,11)&&!bad(i>>2,10)&&!bad(i>>4,9))keys.push_back(i);
 for(int j=12;j<m;j++){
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
// ten-letter histories with the same four successor classes.
vector<U> classes,edges;
vector<Row> base(){
    const U n=1<<20;
    vector<Row> t(n+1);
    U count=0;
    for(U w=0;w<E.size();w++)if(E[w]){
        count++;edges.push_back(w);
        check(!E[rc(w,11)]);
        for(int j=0;j<=8;j++)check(((w>>(2*j))&63)!=42);
        for(int j=0;j<=7;j++)check(((w>>(2*j))&255)%85!=0);
        t[1+w/4][w%4]=1+w%n;
    }
    check(count==1341463);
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
        if(next==cls){classes=cls;return g;}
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
            if(j==rounds)check(Big(100)*y<=Big(bound)*v[i]);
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
constexpr Z P=338956,Q=100000;
constexpr Z C=((Q<<32)+P-1)/P;
Z discount(Z x){return Z((Big(x)*C+0xffffffffULL)>>32);}
// Bound the count in an internal segment of d loop positions.
// Normalize by L after every step. Each ceiling is an upper enclosure.
constexpr Z L=3443260, LD=1000000, UNIT=1ULL<<36;
Z up(Big x,Z d){return small((x+d-1)/d);}
Z norm(Z x){return up(Big(x)*LD,L);}
Z gain[391];
void interior(const vector<Row>& g,const vector<Z>& h){
    check(h.size()==g.size()&&h[0]==0);
    for(U i=1;i<g.size();i++){
        Big v=0;for(U x:g[i])v+=h[x];
        check(h[i]>0 && v*LD<=L*Big(h[i]) && v*LD>=3443258*Big(h[i]));
    }
    const U n=1<<20;
    // The local 13-span automaton stores its last 12 letters.
    vector<U> keys(1),pos(1<<24);
    for(U w:edges)if(!bad(w,11)&&!bad(w>>2,10)&&!bad(w>>4,9)){
        for(U j=4*w;j<4*w+4;j++)if(E[j%E.size()]&&!bad(j,12)){
            pos[j]=keys.size();keys.push_back(j);
        }
    }
    const U N=keys.size();
    vector<Row> t(N);
    vector<Z> x(N),y(N),z(n),p(n);
    for(U i=1;i<N;i++){
        U w=keys[i];
        x[i]=h[classes[1+w%n]];
        for(U b=0;b<4;b++)if(!bad(4*w+b,13))t[i][b]=pos[(4*w+b)%pos.size()];
    }
    gain[0]=100000;
    for(U d=1;d<=370;d++){
        gain[d]=gain[d-1];
        if(d<=12)continue;
        for(U i=1;i<N;i++){
            Row a=t[i];
            y[i]=norm(small(Big(x[a[0]])+x[a[1]]+x[a[2]]+x[a[3]]));
        }
        x.swap(y);
        if(d%5)continue;
        fill(z.begin(),z.end(),0);
        for(U i=1;i<N;i++){
            Z& w=z[keys[i]/16];w=small(Big(w)+x[i]);
        }
        for(Z& a:z)a=norm(norm(a));
        for(int s=0;s<10;s++){
            fill(p.begin(),p.end(),0);
            for(U w:edges){
                Z &v=p[w/4];v=small(Big(v)+z[w%n]);
            }
            for(U i=0;i<n;i++)z[i]=norm(p[i]);
        }
        Z mx=0;
        for(U i=0;i<n;i++){
            U j=classes[i+1];
            if(j)mx=max(mx,up(Big(z[i])*100000,h[j]));
            else check(!z[i]);
        }
        gain[d]=min(mx,gain[d]);
    }
    printf("Internal gain at 350: %llu/100000 on %u contexts.\n",gain[350],N-1);
    fflush(stdout);
}
void lower(const vector<Row>& g,const vector<Z>& r,const vector<Z>& h){
    U n=g.size();
    check(n==14979 && r.size()==n && !r[0]);
    jump.assign(1024,vector<U>(n));
    for(U a=0;a<1024;a++)for(U s=1;s<n;s++){
        U x=s;for(int j=4;j>=0;j--)x=g[x][digit(a,j)];
        jump[a][s]=x;
    }
    vector<Z> z(n),y(n),cost(n);
    U patterns=0,arms=0,maxl=0;
    Z growth[391]={UNIT};
    for(int i=1;i<=390;i++)growth[i]=up(Big(growth[i-1])*L*Q,LD*P);
    for(int k=3;k<=10;k++){
      vector<char> seen(1u<<(2*k));
      for(U w:edges)seen[w%seen.size()]=1;
      for(int u=0;u<(1<<(2*k));u++){
        if(!seen[u]||!seen[rc(u,k)])continue;
        int e=arm(u,k);
        if(e>=-330)continue;
        auto right=force(g,rc(u,k),k);
        if(right.empty())continue;
        auto left=force(g,u,k);
        if(left.empty())continue;
        check(e+hp[391]>=0);
        vector<int> ls;
        for(int l=3;l<=390;l++)if(e+hp[l]<0){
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
        Z tail=0;
        for(int l:ls){
            while(cur<min(20,l)){
                ++cur;
                for(U i=1;i<n;i++){
                    Row a=g[i];
                    Z v=small(Big(z[a[0]])+z[a[1]]+z[a[2]]+z[a[3]]);
                    y[i]=discount(v);
                }
                z.swap(y);
            }
            if(l<=20){
                for(U j=0;j<left.size();j++)
                    sums[j]=small(Big(sums[j])+z[left[j].second]);
            }else{
                int d=l-20;
                tail=small(Big(tail)+up(Big(growth[d])*gain[d],100000));
            }
        }
        if(tail){
            Z ratio=0;
            for(U i=1;i<n;i++)ratio=max(ratio,up(Big(z[i])*UNIT,h[i]));
            Z weight=up(Big(ratio)*tail,UNIT);
            for(U j=0;j<left.size();j++)
                sums[j]=small(Big(sums[j])+up(Big(h[left[j].second])*weight,UNIT));
        }
        for(U j=0;j<left.size();j++){
            Z x=sums[j];
            for(int i=1;i<2*k;i++)x=discount(x);
            U s=left[j].first;
            cost[s]=small(Big(cost[s])+x);
        }
    }
    }
    printf("Arms %u, templates %u, last loop %u.\n",arms,patterns,maxl);
    check(patterns==2736488 && maxl==390);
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
    vector<Z> r(14979),h(14979);
    for(auto &x:r)check(bool(cin>>x));
    for(auto &x:h)check(bool(cin>>x));
    auto g=base();
    check(g.size()==r.size());
    interior(g,h);
    lower(g,r,h);fflush(stdout);
    tilt(g,155,43700,431,60);
    auto restricted=mat(15);
    check(restricted.size()==53786080);
    tilt(restricted,73,29886,299,65);
    tilt(restricted,100,34195,342,58);
}
"""

OVERLAP=r"""
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <vector>
using namespace std;
using U = uint32_t;
using Wide = uint64_t;

using Big=__uint128_t;
void check(bool b){ if(!b){fprintf(stderr,"upper verification failed\n"); exit(2);} }
constexpr int M=19, D=11;
constexpr U CAP=162000000;
vector<Wide> codes;
void forbid(Wide word,int n){
    check(codes.size()<CAP);
    codes.push_back((word<<(2*(M-n)+5))+n);
}
constexpr int st[4][4]={{-100,-144,-128,-88},{-145,-184,-217,-128},
                        {-130,-224,-184,-144},{-58,-130,-145,-100}};
constexpr int hp[]={0,0,0,350,350,330,400,420,430,450,460,474,500,512};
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
    codes.reserve(CAP);

    for (U c=0;c<4;c++) forbid(85*c,4);
    for (int n=9;n<=19;n++) for (int k=3;2*k+3<=n;k++) {
        int l=n-2*k;
        for (U a=0;a<(1u<<(2*k));a++) {
            if(n==19&&(k<5||(k==5&&a>=512)))continue;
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
                if (!shorter(w,n)) forbid(w,n);
            }
        }
    }

    sort(codes.begin(),codes.end());
    codes.erase(unique(codes.begin(),codes.end()),codes.end());
    printf("distinct %zu\n",codes.size());fflush(stdout);
}
constexpr Wide S=1ULL<<30;
constexpr U Q=1000000;
constexpr U start=3700000;
constexpr U R=1u<<(2*D);
using SI=int64_t;
struct Link{U i;unsigned short len;} __attribute__((packed));
vector<Link> lk;
vector<unsigned char> maskv;
vector<U> q;
vector<SI> diff;
vector<Wide> z[D+1];
U N;
void prepare(){
 N=codes.size();
 vector<U> pos(R+1);
 U a=0;
 for(U i=0;i<=R;i++){
    while(a<N && codes[a]>>(5+2*(M-D))<i)a++;
    pos[i]=a;
 }
 maskv.resize(N);
 lk.reserve(390000000);
 for(U j=0;j<N;j++){
    int n=codes[j]&31;
    for(int d=1;n-d>D;d++){
        int h=2*(M-n+d)+5;
        Wide val=(codes[j]<<(2*d))&((1ULL<<(2*M+5))-1);
        val>>=h;
        U p=val>>(2*(n-d-D));
        U l=pos[p],r=pos[p+1];
        while(l<r){
            U m=(l+r)/2;
            if((codes[m]>>h)<val)l=m+1;else r=m;
        }
        while(r<pos[p+1] && (codes[r]>>h)==val)r++;
        if(l<r){
            check(lk.size()<390000000&&r-l<65536);
            lk.push_back({l,(unsigned short)(r-l)});
            maskv[j]|=1u<<d;
        }
    }
 }
 printf("links %zu\n",lk.size());fflush(stdout);
 q.assign(N,S);diff.resize(N+1);
 for(int i=1;i<=D;i++)z[i].resize(1u<<(2*i));
}
Wide quot(Wide x,U y,bool up){
 return Wide((Big(x)*Q+(up?y-1:0))/y);
}
U iterate(bool down,U den,U old){
 // For a lower output, bound subtracted mass from above.
 for(int i=1;i<=D;i++)fill(z[i].begin(),z[i].end(),0);
 fill(diff.begin(),diff.end(),0);
 U off=0;
 Wide mult[M+1]={};mult[0]=1ULL<<32;
 for(int i=1;i<=M;i++)mult[i]=quot(mult[i-1],den,down);
 for(U j=0;j<N;j++){
    int n=codes[j]&31;
    U x=q[j];
    U w=codes[j]>>(5+2*(M-n));
    int t=min(n-1,D);
    Wide v=(x*mult[n-t]+(down?4294967295ULL:0))>>32;
    z[t][w&((1u<<(2*t))-1)]+=v;
    for(U bits=maskv[j];bits;bits&=bits-1){
        int d=__builtin_ctz(bits);
        SI add=(x*mult[d]+(down?4294967295ULL:0))>>32;
        auto a=lk[off++];
        diff[a.i]+=add; diff[a.i+a.len]-=add;
    }
 }
 check(off==lk.size());
 for(int i=D;i>1;i--){
    U p=1u<<(2*(i-1));
    for(U j=0;j<4*p;j++)z[i-1][j%p]+=quot(z[i][j],den,down);
 }
 for(int i=2;i<=D;i++)for(U j=0;j<z[i].size();j++)z[i][j]+=z[i-1][j/4];
 SI run=0; Wide sz[M+1]={};
 for(U j=0;j<N;j++){
    run+=diff[j];
    int n=codes[j]&31,t=min(n-1,D);
    Wide loss=z[t][codes[j]>>(5+2*(M-t))]+run;
    q[j]=loss>=S?0:S-loss;
    sz[n]+=q[j];
 }

 // sign of x + sum c_f x^(1-|f|) - 4, using lower or upper rounding
 auto certified=[&](U x){
    Wide value=0;
    for(int m=M;m>=2;m--)value=quot(value+sz[m],x,!down);
    Big a=Big(value)*Q,b=Big(4*Q-x)*S;
    return down?a>b:a<b;
 };
 U a=start,b=4*Q;
 if(down&&!certified(b))return old;
 if(!down&&!certified(a))return old;
 while(b-a>1){
    U c=(a+b)/2;
    if(certified(c)==down)b=c;else a=c;
 }
 return down?min(old,b):max(old,a);
}
int main(){
 build();prepare();check(N==124415856 && lk.size()==278181012);U hi=4*Q,lo=start;
 Wide cnt[M+1]={};for(Wide c:codes)cnt[c&31]++;
 // Prove 4 - sum N_m x^(1-m) >= x at x=3.7, and sum
 // (m-1) N_m x^(-m) < 1 there. All rounding is upwards.
 Wide x=0,y=0;
 for(int m=M;m>=2;m--){
    x=quot(x+cnt[m]*S,start,true);
    y=quot(y+(m-1)*cnt[m]*S,start,true);
 }
 check(Big(x)*Q<=Big(4*Q-start)*S && Big(y)*Q<Big(start)*S);
 for(int i=0;i<18;i++){
    if(i%2==0)hi=iterate(true,lo,hi);
    else lo=iterate(false,hi,lo);
    check(lo<=hi);
    if(i%4==1) {printf("Overlap pass %d: [%u,%u] / 1000000\n",i+1,lo,hi);fflush(stdout);}
 }
 check(lo==3860627 && hi==3860641);
}
"""

SCALING=r"""
#include <algorithm>
#include <array>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <vector>
using namespace std;
using U = uint32_t;
using Wide = uint64_t;

using Big=__uint128_t;
void check(bool b){ if(!b){fprintf(stderr,"upper verification failed\n"); exit(2);} }
constexpr int M=19, D=11;
constexpr U CAP=60000000;
vector<Wide> codes;
void forbid(Wide word,int n){
    check(codes.size()<CAP);
    codes.push_back((word<<(2*(M-n)+5))+n);
}
constexpr int st[4][4]={{-100,-144,-128,-88},{-145,-184,-217,-128},
                        {-130,-224,-184,-144},{-58,-130,-145,-100}};
constexpr int hp[]={0,0,0,350,350,330,400,420,430,450,460,474,500,512};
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
void build(U group) {
    codes.clear();
    codes.reserve(CAP);

    for (U c=0;c<4;c++) if((85*c>>4)==group)forbid(85*c,4);
    for (int n=9;n<=19;n++) for (int k=3;2*k+3<=n;k++) {
        int l=n-2*k;
        for (U a=0;a<(1u<<(2*k));a++) {
            if((a>>(2*(k-2)))!=group) continue;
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
                if (!shorter(w,n)) forbid(w,n);
            }
        }
    }

    sort(codes.begin(),codes.end());
    codes.erase(unique(codes.begin(),codes.end()),codes.end());

}

int main(){
 Wide cnt[M+1]={},prev[M+1]={},num[M+1]={};
 for(U i=0;i<16;i++){
    build(i);
    for(auto c:codes){
      int n=c&31;
      for(int m=max(17,n);m<=M;m++){
        Wide d=(c>>5)^prev[m];
        check(d || !num[m]);
        int common=num[m]?M-(65-__builtin_clzll(d))/2:0;
        check(common<n); cnt[m]+=n-1-common;num[m]++;prev[m]=c>>5;
      }
    }
 }
 for(int m=17;m<=19;m++)printf("span %d words %llu nodes %llu\n",m,num[m],cnt[m]+1);
 check(cnt[17]+1==98975272 && cnt[18]+1==344853759 && cnt[19]+1==1229129587);
 check(num[17]==24353960 && num[18]==84225460 && num[19]==297031500);
 check(16*(cnt[19]+1)>14000000000ULL);
}
"""


def replay():
    paths=ROOT/'certificates'
    require({p.name for p in paths.iterdir()}==set(DIGESTS))
    for name,value in DIGESTS.items():
        require(hashlib.sha256((paths/name).read_bytes()).hexdigest()==value)
    arithmetic()
    certify(paths/'round2.bin')
    fields=[0]*3+[hp(n) for n in range(3,420)]
    edges=(paths/'graph.bin').read_bytes()
    require(len(edges)==2**19)
    fields.extend(edges)
    for name in ('charge.txt','envelope.txt'):
        v=list(map(int,(paths/name).read_text().split()))
        require(len(v)==14979 and min(v)==0 and max(v)<2**64)
        fields.extend(v)
    with tempfile.TemporaryDirectory() as d:
        for name,src in [('lower',LOWER),('overlap',OVERLAP),('scaling',SCALING)]:
            p=Path(d)/(name+'.cpp')
            exe=Path(d)/name
            p.write_text(src)
            subprocess.run(['c++','-std=c++17','-O3',str(p),'-o',str(exe)],check=True)
            data=' '.join(map(str,fields)) if name=='lower' else ''
            subprocess.run([exe],input=data,text=True,check=True)
            print(name+' checks passed',flush=True)
    print('[EXACT BOUND] 1.76109800 < log2(3.38956) <= C(0) <= log2(3.860641) < 1.94884041')

if __name__=='__main__':
    replay()
