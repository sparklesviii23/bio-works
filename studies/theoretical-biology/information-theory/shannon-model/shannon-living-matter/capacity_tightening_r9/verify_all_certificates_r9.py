#!/usr/bin/env python3
"""Replay Round 9 lower proof with Python 3.9+ and C++17 using unsigned 128-bit intermediates.
No floating point. Uses local certificates and locked Lean input only."""
from pathlib import Path
from fractions import Fraction as Q
import hashlib
import tempfile
import subprocess

ROOT=Path(__file__).resolve().parent
DIGESTS={'core.cpp': '7cb8c8882bd50e73507f86c061c9796478f740cf57af054457c22d516cd2b341', 'window.cpp': '22eb06d8fc7593578130d0efef63ee02c9b7032ebbc0a7d2cb7b55d9d5be411d', 'envelope.txt': '7a06d4524ddce3bc7fadfe4dcddfd7eed3a304a0c19799960178e595bdf19662', 'charge.txt': 'a8b6f00612a11aff56e96c5280c4b7607bb73f0517e71589d13dbc11d25fa366', 'model.py': 'af97163009c4c5e96c63712409e2b0443c4fef8bd14b13e8036963c470fbf593', 'graph.bin': 'de39616250224e0043009fc1001629fe03b7770c0e0ec0724399d631297636b8', 'weighted.txt': '3d1a356623a46908c9eee317e7ce9cdaf145d06fa7b9111ba018ef2df33876cb', 'rank.py': '58b801c01384c58614d9b96bea1d7bcc615149662bec9e6698e684c638fcffcb', 'hist.cpp': '5f95f8a1f88cf086a448760f37f9c77f4a9e280629007f36500a54873ba76045', 'twoside.cpp': '051eb8ea1857779f90271822321f3bdafba5117803d644bda5db6783df1f0f6e', 'tilt.cpp': '27e4c448045bb3d8f2287f9b173472146b9bd1535ebcea81e73fdcb1e3107dfa'}
TABLE={3:350,4:350,5:330,6:400,7:420,8:430,9:450,10:460,12:500,
       14:510,16:530,18:550,20:570,25:610,30:630}

def require(ok):
    if not ok: raise ValueError('check failed')

def hp(n):
    k=max(x for x in TABLE if x<=n)
    return TABLE[k]+((n**2606//k**2606).bit_length()-1)//25

def logs(x):
    z=(x-1)/(x+1)
    y=sum(2*z**k/k for k in range(1,120,2))
    return y,y+2*z**121/(121*(1-z*z))


def arithmetic():
    require([hp(n) for n in range(3,14)]==[350,350,330,400,420,430,450,460,474,500,512])
    b=Q(339332,100000)
    require(Q(29913,10000)**5 < b**5*Q(73,100)**2)
    require(Q(43700,10000)**5 < b**5*Q(155,100)**3)
    a,c=logs(Q(2))
    for x,lower,upper in [(b,176269748,176269749),
                          (Q(3450245,10**6),178669881,178669882),
                          (Q(3450247,10**6),178669964,178669965),
                          (Q(3424200,10**6),177576696,177576697)]:
        lo,hi=logs(x)
        require(10**8*lo>lower*c and 10**8*hi<upper*a)
    require(b>Q(339015,100000))
    # Global GC exception constants, including the first 14 low-tail letters.
    high=14828*2**22*Q(431,437)**60
    low=Q(29900,29913)**55/Q(29913,10000)**14
    require(high<2**36 and 3*Q(299,100)**14*low <= 3)  # mass uses 100^14 units
    hi=(Q(43700,10000)/b)**5/Q(155,100)**3
    lo=(Q(29913,10000)/b)**5/Q(73,100)**2
    require(2**36*hi**1656+3*lo**1656<Q(1,2))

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
vector<U> keys;
vector<Row> mat(int m){
 keys.clear();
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

// Forced completion of an n-letter stem whose first j letters are known.
// Here n-j is at most 2. Only arm lengths >=3 can be negative.
bool pending(Z w,int j,int n){
    Z prefix=w;
    for(int p=n-j-1;p>=0;p--)w=(w<<2)+(3-((prefix>>(2*(j-1-p)))&3));
    int e=0;
    for(int i=0;2*i+5<=n;i++){
        int c=(w>>(2*(n-1-i)))&3;
        if(c+int((w>>(2*i))&3)!=3)break;
        e+=i?st[(w>>(2*(n-i)))&3][c]:5*(c==0||c==3);
        if(e+hp[n-2*i-2]<0)return true;
    }
    return false;
}
struct Extra{U w,back;};
vector<Row> compressed(){
    auto t=mat(15);
    U base=t.size();if(base!=56013888)abort();
    vector<Extra> more;
    t.reserve(82000000);
    for(U i=1;i<base;i++)for(U c=0;c<4;c++)if(t[i][c]){
        U w=4*keys[i-1]+c;
        if(pending(w,15,16)||pending(w,15,17)){
            more.push_back({w,t[i][c]});
            t[i][c]=base+more.size()-1;
        }
    }
    U n15=more.size();
    t.resize(base+n15);
    for(U i=0;i<n15;i++){
        auto a=more[i];
        Row row=t[a.back];
        U c=3-(a.w>>28);
        if(pending(a.w,15,16))row[c]=0;
        if(pending(a.w,15,17)){
            U b=3-((a.w>>26)&3);
            if(row[b]){
                more.push_back({4*a.w+b,row[b]});
                row[b]=base+more.size()-1;
            }
        }
        t[base+i]=row;
    }
    for(U i=n15;i<more.size();i++){
        auto a=more[i];if(a.back>=base+n15)abort();
        Row row=t[a.back];
        if(!pending(a.w,16,17))abort();
        row[3-(a.w>>30)]=0;
        t.push_back(row);
    }
    if(n15!=5064680 || more.size()!=7706032)abort();
    printf("Contexts %u + %u + %u = %zu.\n",base-1,n15,U(more.size())-n15,t.size()-1);
    fflush(stdout);
    keys.reserve(t.size());
    for(auto a:more)keys.push_back(a.w);
    return t;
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
    check(count==1385609);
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
        if(j==rounds && theta==73){
            // Sum initial GC weights times q_j rounded up in units of 2^39.
            Big coeff[15];
            for(int gc=0;gc<=14;gc++){
                coeff[gc]=1;
                for(int p=0;p<14;p++)coeff[gc]*=(p<gc?73:100);
            }
            Big mass=0;
            for(U i=1;i<=56013887;i++){
                U w=keys[i-1];int gc=0;
                for(int p=0;p<14;p++,w>>=2)gc+=((w&3)==1 || (w&3)==2);
                Z q=(v[i]>>39)+bool(v[i]&((1ULL<<39)-1));
                check(q<=1024); // 10^28 * 1024 fits below 2^104
                Big term=coeff[gc]*q;
                check(mass+term>=mass);mass+=term;
            }
            // Use an integral base for a conservative comparison.
            // Compare instead to 24 * 299^14, a smaller integer.
            Big limit=24;
            for(int p=0;p<14;p++)limit*=299;
            check(mass<=limit);
            puts("Verified length-14 weighted initial mass.");fflush(stdout);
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
constexpr Z P=339344950,Q=100000000;
constexpr Z C=((Q<<32)+P-1)/P;
Z discount(Z x){return Z((Big(x)*C+0xffffffffULL)>>32);}
// Bound the count in an internal segment of d loop positions.
// Normalize by L after every step. Each ceiling is an upper enclosure.
constexpr Z L=3450247, LD=1000000, UNIT=1ULL<<36;
Z up(Big x,Z d){return small((x+d-1)/d);}
Z norm(Z x){return up(Big(x)*LD,L);}
Z gain[391];
void interior(const vector<Row>& g,const vector<Z>& h){
    check(h.size()==g.size()&&h[0]==0);
    for(U i=1;i<g.size();i++){
        Big v=0;for(U x:g[i])v+=h[x];
        check(h[i]>0 && v*LD<=L*Big(h[i]) && v*LD>=3450245*Big(h[i]));
    }
    const U n=1<<20;
    auto t=compressed();
    check(t.size()==63719920);
    tilt(t,73,29913,299,55);

    const U N=t.size();
    vector<Z> x(N),y(N),z(n),p(n);
    for(U i=1;i<N;i++)x[i]=h[classes[1+keys[i-1]%n]];
    gain[0]=100000;
    constexpr U cut=75;
    for(U d=1;d<=cut;d++){
        gain[d]=gain[d-1];
        if(d<=14)continue;
        for(U i=1;i<N;i++){
            Row a=t[i];
            Z v=small(Big(x[a[0]])+x[a[1]]+x[a[2]]+x[a[3]]);
            y[i]=norm(v);
        }
        x.swap(y);
        if(d%5 && d!=cut)continue;
        fill(z.begin(),z.end(),0);
        for(U i=1;i<=56013887;i++){
            Z& w=z[keys[i-1]/256];w=small(Big(w)+x[i]);
        }
        for(Z& a:z)for(int j=0;j<4;j++)a=norm(a);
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
        if(d==cut)gain[d]=mx;
    }
    constexpr Z MU=3424200;
    for(U i=1;i<N;i++){
        Row a=t[i];
        Big v=Big(x[a[0]])+x[a[1]]+x[a[2]]+x[a[3]];
        check(v*LD<=Big(MU)*x[i]);
    }
    for(U d=cut+1;d<=390;d++)gain[d]=up(Big(gain[d-1])*MU,L);
    printf("Internal gain at 350: %llu/100000 on %u contexts.\n",gain[350],N-1);
    fflush(stdout);
}
Z discount_floor(Z x){return Z((Big(x)*((Q<<32)/P))>>32);}
void lower(const vector<Row>& g,const vector<Z>& r,const vector<Z>& h){
    U n=g.size();
    check(n==14829 && r.size()==n && !r[0]);
    jump.assign(1024,vector<U>(n));
    for(U a=0;a<1024;a++)for(U s=1;s<n;s++){
        U x=s;for(int j=4;j>=0;j--)x=g[x][digit(a,j)];
        jump[a][s]=x;
    }
    vector<Z> z(n),y(n),cost(n);
    vector<vector<Z>> below(6,vector<Z>(n)),above(6,vector<Z>(n));
    vector<Z> low(n),next(n);
    map<pair<int,int>,Steps> mem;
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
        constexpr int T=18,B=9; Z ratios[T+1]={};
        vector<Z> sums(left.size()),agg(n);
        struct Test{int j,a,w;};
        vector<Test> tests;
        auto step=[&](int j,bool first){
            below[(j-1)%6]=low;above[(j-1)%6]=z;
            for(U i=1;i<n;i++){
                Row a=g[i];
                y[i]=discount(small(Big(z[a[0]])+z[a[1]]+z[a[2]]+z[a[3]]));
                next[i]=discount_floor(small(Big(low[a[0]])+low[a[1]]+low[a[2]]+low[a[3]]));
            }
            // Only admit mutually incompatible overlapping matches.
            for(int len=3;len<=min({5,k,j});len++)for(int i=0;i+len<=k;i++){
                int gap=(first?B-j:j-len)+i;
                int w=(u>>(2*i))&((1<<(2*len))-1);
                if(gap<3 || arm(w,len)+hp[gap]>=0)continue;
                if(first)w=rc(w,len);
                bool accept=true;
                for(auto q:tests){
                    int d=j-q.j;
                    if(d>=len)continue;
                    int h=min(len-d,q.a);
                    if(((w>>(2*(len-d-h)))&((1<<(2*h))-1))==
                       ((q.w>>(2*(q.a-h)))&((1<<(2*h))-1))){
                        accept=false;break;
                    }
                }
                if(!accept)continue;
                tests.push_back({j,len,w});
                auto key=make_pair(len,w);
                if(!mem.count(key))mem[key]=force(g,w,len);
                for(auto ij:mem[key]){
                    Z a=below[(j-len)%6][ij.second];
                    Z b=above[(j-len)%6][ij.second];
                    for(int t=0;t<len;t++){a=discount_floor(a);b=discount(b);}
                    check(y[ij.first]>=a);
                    y[ij.first]-=a;
                    auto &v=next[ij.first];v=v>b?v-b:0;
                }
            }
            z.swap(y);low.swap(next);
        };
        low=z;
        for(int j=1;j<=min(T,ls.back());j++){
            step(j,false);
            if(j>=10 && ls.back()>B+14)
                for(U i=1;i<n;i++)ratios[j]=max(ratios[j],up(Big(z[i])*UNIT,h[i]));
            if(j<B+3&&binary_search(ls.begin(),ls.end(),j))
                for(U t=0;t<left.size();t++)sums[t]=small(Big(sums[t])+z[left[t].second]);
            if(j>=3&&j<=14&&binary_search(ls.begin(),ls.end(),j+B))
                for(U t=1;t<n;t++)agg[t]=small(Big(agg[t])+z[t]);
        }
        if(ls.back()>14+B){
            Z weight=0;
            for(int l:ls)if(l>14+B){
                Z best=UINT64_MAX;
                for(int j=10;j<=min(T,l-B);j++){
                    int d=l-j-B;
                    Z factor=up(Big(growth[d])*gain[d],100000);
                    best=min(best,up(Big(ratios[j])*factor,UNIT));
                }
                weight=small(Big(weight)+best);
            }
            for(U t=1;t<n;t++)agg[t]=small(Big(agg[t])+up(Big(h[t])*weight,UNIT));
        }
        if(ls.back()>=B+3){
            // Treat the rounded upper column as exact input to this
            // positive map, including in the lower side of every subtraction.
            z.swap(agg);low=z;tests.clear();
            for(int j=1;j<=B;j++)step(j,true);
            for(U t=0;t<left.size();t++)sums[t]=small(Big(sums[t])+z[left[t].second]);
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
    check(patterns==2828877 && maxl==344);
    // Freeze the envelope charges, then decrease endpoint weights.
    auto certify=[&](Z b){
        vector<Z> f=r,trial=r;
        for(int it=0;it<250;it++){
            for(U i=1;i<n;i++){
                Big v=0;for(U x:g[i])v+=f[x];
                if(v<=cost[i])return false;
                trial[i]=min(Big(r[i]),(v-cost[i])*100000000/b);
            }
            if(trial==f)break;
            f.swap(trial);
        }
        for(U i=1;i<n;i++){
            Big v=0;for(U x:g[i])v+=f[x];
            if(!f[i]||f[i]>r[i]||v*100000000<Big(b)*f[i]+Big(cost[i])*100000000)return false;
        }
        return true;
    };
    Z lo=339344950,hi=345024700;
    check(certify(lo));
    while(hi-lo>1){
        Z b=(lo+hi)/2;
        if(certify(b))lo=b;else hi=b;
    }
    check(certify(lo));
    cout<<"RESULT "<<lo<<endl;
    printf("Verified %u lower rows.\n",n-1);
}
int main(){
    for(int &x:hp)check(bool(cin>>x));
    for(U i=0;i<E.size();i+=8){
        U b;check(bool(cin>>b)&&b<256);
        for(int j=0;j<8;j++)E[i+j]=(b>>j)&1;
    }
    vector<Z> r(14829),h(14829);
    for(auto &x:r)check(bool(cin>>x));
    for(auto &x:h)check(bool(cin>>x));
    auto g=base();
    check(g.size()==r.size());
    interior(g,h);
    lower(g,r,h);fflush(stdout);
    tilt(g,155,43700,431,60);

}
"""

def replay():
    paths=ROOT/'certificates'
    require({p.name for p in paths.iterdir()}==set(DIGESTS))
    for name,value in DIGESTS.items():
        require(hashlib.sha256((paths/name).read_bytes()).hexdigest()==value)
    arithmetic()
    fields=[0]*3+[hp(n) for n in range(3,420)]
    edges=(paths/'graph.bin').read_bytes()
    require(len(edges)==2**19)
    fields.extend(edges)
    for name in ('charge.txt','envelope.txt'):
        v=list(map(int,(paths/name).read_text().split()))
        require(len(v)==14829 and min(v)==0 and max(v)<2**64)
        fields.extend(v)
    with tempfile.TemporaryDirectory() as d:

        p=Path(d)/'lower.cpp'
        exe=Path(d)/'lower'
        p.write_text(LOWER)
        subprocess.run(['c++','-std=c++17','-O3',str(p),'-o',str(exe)],check=True)
        out=subprocess.check_output([exe],input=' '.join(map(str,fields)),text=True)
        print(out)
        b=Q(int(out.split('RESULT ')[1].split()[0]),10**8)
        require(b>Q(339344950,10**8))
        print('Lower rate in units of 1e-8:',10**8*logs(b)[0]//logs(Q(2))[1])
    hi=(Q(43700,10000)/b)**5/Q(155,100)**3
    lo=(Q(29913,10000)/b)**5/Q(73,100)**2
    left,right=14,1656
    while left<right:
        m=(left+right)//2
        if 2**36*hi**m+3*lo**m<Q(1,2):right=m
        else:left=m+1
    require(2**36*hi**left+3*lo**left<Q(1,2))
    print('[EXACT BOUND] N(n) >= (%s)^n / 2 for n >=' % b,5*left)

import sys,shutil
LEAN='1bcb5bdc687735a771ada5ab963d1f5092e819174644ca557f7ae4eed633f789'
def integrity():
    paths=ROOT/'certificates'
    lean=ROOT.parent/'formal/DNA/SantaLucia.lean'
    require(hashlib.sha256(lean.read_bytes()).hexdigest()==LEAN)
    require(set(p.name for p in paths.iterdir())==set(DIGESTS))
    for name,value in DIGESTS.items():
        require(hashlib.sha256((paths/name).read_bytes()).hexdigest()==value)
    with tempfile.TemporaryDirectory() as td:
        r=Path(td)/'round'
        shutil.copytree(paths,r/'certificates')
        lock=r.parent/'formal/DNA/SantaLucia.lean'
        lock.parent.mkdir(parents=True)
        shutil.copyfile(lean,lock)
        script=r/Path(__file__).name
        shutil.copyfile(__file__,script)
        for idx,f in enumerate([lock]+list((r/'certificates').iterdir())+[r/'certificates/weighted.txt']):
            data=f.read_bytes()
            bad=data.replace(b'3247590',b'3247591') if idx==len(DIGESTS)+1 else bytes([data[0]^1])+data[1:]
            require(bad!=data)
            f.write_bytes(bad)
            require(subprocess.run([sys.executable,'-B',str(script)],stderr=subprocess.DEVNULL).returncode==1)
            f.write_bytes(data)
        print('[EXACT BOUND] Integrity and tamper checks passed.',flush=True)

def extra():
    sys.dont_write_bytecode=True
    p=ROOT/'certificates'
    sys.path.insert(0,str(p))
    from rank import audit,transfer,strength,rc,legal
    from model import st,cost
    banned=audit()
    require(transfer(banned)==[2933673,3281420])
    require(transfer(banned[:500])==[3158414,3635644])
    with tempfile.TemporaryDirectory() as d:
        for name in ['core','window']:
            subprocess.run(['c++','-O3','-std=c++17',str(p/(name+'.cpp')),'-o',str(Path(d)/name)],check=True)
        ans=subprocess.check_output([str(Path(d)/'window')],input=(p/'graph.bin').read_bytes())
        require(list(map(int,ans.split()))==[3540550,3540551,23142,1676991])
        require(logs(Q(3540550,10**6))[0]*10**8>182397349*logs(Q(2))[1])
        u=tuple(23142>>(2*i)&3 for i in reversed(range(11)))
        require(legal(u) and legal(rc(u)) and strength(u)==1806 and cost(50000)==1745)
        require(max(strength(u[i:j]) for j in range(3,12) for i in range(j-2) if i or j<11)==1706)
        require(3540550**50000>3393320**50000*4**21)
        def core(mode,mat):
            s=' '.join(map(str,[mode]+mat))
            return list(map(int,subprocess.check_output([str(Path(d)/'core')],input=s,text=True).split()))
        table=[list(map(int,l.split())) for l in (p/'weighted.txt').read_text().splitlines() if l.strip()]
        require([r[0] for r in table]==[70,75,80,85,90,95,98])
        for a,*row in table:
            m=[1000000 if j not in (1,2) else 100*a*(90 if i in (1,2) else 100) for i in range(4) for j in range(4)]
            require(core(1,m)==row)
            if a==70:base=m
        require(max(table,key=lambda r:Q(r[1]**5,r[0]**2))[0]==98)
        require(Q(3247590,3100000)**29>Q(976583,256877))
        t=Q(100668,100000)
        require(t**2606>=2**25)
        mat=[-(-10**6*Q(base[4*i+j],10**6)**3*t**(2*st[i][j])//1) for i in range(4) for j in range(4)]
        require(core(0,mat)==[13845224,13846120,161158,996124])
        r=Q(2402,1000)
        require(r**3>Q(13846120,10**6) and 996124<20*161158)
        v=[Q(1)]*4
        for _ in range(11):v=[sum(v[j]*t**(2*s) for j,s in enumerate(line)) for line in st]
        require(2700*20*sum(v)<100**3*t**1260*r**36)
        x=r/3
        # (302+j)^2 <= 302^2 (1+j)^2
        tail=28*Q(1,3)**301/(1-Q(1,3))+100*302**2*x**301*(1+x)/(1-x)**3
        require(3*Q(31,10)**28*tail<Q(1,10))
        print('[EXACT BOUND] Weighted tail, pruning and width 12 passed.',flush=True)

from collections import Counter
def universal(data):
    H=Counter({(4,0):2,(4,4):2})
    for line in data.splitlines():
        n,k,g,c=map(int,line.split())
        H[n,g]+=c
    def rtest(a,r):
        A=2+2*a
        loss=sum(c*a**g/r**(n-1) for (n,g),c in H.items())
        loss+=a**12/r**11*sum((A/r)**j for j in range(1,8))**3
        return r+loss<=A
    B=Q(365,100)
    for i in range(35,91):
        a=Q(i,100)
        p=Q(379,100) if i==35 else Q(370,100)
        l,h=1,400000
        while l<h:
            m=(l+h)//2
            if Q(m,100000)**5>=p**5*a**2:h=m
            else:l=m+1
        require(rtest(a,Q(l,100000)))
        require(p**5*a**2>B**5*Q(i+1,100)**2)
    U=Q(3824,1000)
    require(Q(3238028,10**6)**5<U**5*Q(66,100)**2)
    require(Q(379,100)**5/U**4>B)
    require((Q(35,100)*(Q(35,66)**4))**2*B**5<1)
    require(Q(90,100)**7>Q(66,100)**2)
    require(Q(370,100)**7>B**5*U**2)
    print('[EXACT BOUND] Full span 20 including NoGQ, low side above 3.65.',flush=True)

from concurrent.futures import ThreadPoolExecutor

def threshold(rows):
    # Work in fifth powers for exact comparisons.
    def score(a,v):
        return Q(v,10**6)**5/Q(a,1000)**(2 if a<1000 else 3)
    for s in sorted(rows):
        for high in [False,True]:
            a=min((a for a in rows[s] if (a>1000)==high),key=lambda a:score(a,rows[s][a][1]))
            print('[EXACT BOUND] grid',s,a,rows[s][a][1],flush=True)
    require(rows[13][660][1]<=3238028)
    for a,b,c,num,lower in [(655,665,685,3233115,3805),(1950,2100,2300,5770487,3689)]:
        lo,hi=rows[20][b]
        require(hi==num and Q(a,b)**2<=Q(b,c) and Q(b,c)**2<=Q(a,b))
        L=score(b,lo)
        V=score(b,hi)
        for t in (a,c):
            require(score(t,rows[20][t][0])>V)
            require(L**3>score(t,rows[20][t][1])**2*Q(lower,1000)**5)
        require(min(score(k,w) for R in rows.values() for k,(_,w) in R.items() if (k>1000)==(b>1000))==V)
        # Natural log via range reduction to [1,2].
        m=V; e=0
        while m>=2:m/=2;e+=1
        left,right=logs(m)
        l=(e+left/logs(Q(2))[1])/5
        h=(e+right/logs(Q(2))[0])/5
        B=Q(339349964,10**8)
        d=l-logs(B)[1]/logs(Q(2))[0]
        D=h-logs(B)[0]/logs(Q(2))[1]
        print('[EXACT BOUND] units 1e-10',b,l*10**10//1,-(-h*10**10//1),d*10**10//1,-(-D*10**10//1))

def pressure():
    p=ROOT/'certificates'
    with tempfile.TemporaryDirectory() as d:
        for name in ['tilt','hist','twoside']:
            subprocess.run(['c++','-std=c++17','-O3',str(p/(name+'.cpp')),'-o',str(Path(d)/name)],check=True)
        def ac(s,it,grid):
            out=subprocess.check_output([str(Path(d)/'tilt'),str(s),str(it),*map(str,grid)],text=True)
            print(out,flush=True)
            R={}
            for line in out.splitlines():
                span,n,a,l,h=map(int,line.split())
                require(span==s and 1<n<150000000 and 0<l<=h)
                R[a]=l,h
            require(set(R)==set(grid))
            return R
        def hist():
            universal(subprocess.check_output([str(Path(d)/'hist')],text=True))
            return {13:ac(13,40,[640,650,660,670,680,1950,1980,1990,2000,2050]),
                    15:ac(15,38,[650,660,670,680,1950,2050,2150])}
        def medium():
            return {s:ac(s,32,[655,665,675,2050,2150,2250]) for s in [17,19]}
        def width():
            extra()
            from rank import rc,legal,strength
            from model import cost
            w=tuple(map(int,'11220212100011001333'))
            z=tuple(map(int,'01213211010201033212131122'))
            u=w[:11]
            require(legal(w) and legal(z) and rc(u)==z[-11:])
            require(strength(u)==1753 and cost(50000)==1745)
            require(max(strength(u[i:j]) for j in range(3,12) for i in range(j-2) if i or j<11)==1653)
            subprocess.run([str(Path(d)/'twoside')],input=(p/'graph.bin').read_bytes(),check=True)
            require(158352218858*Q(35072,10000)**49903>10**50*Q(349,100)**50021)
            replay()
        with ThreadPoolExecutor(max_workers=4) as pool:
            long=pool.submit(ac,20,40,[655,665,675,685,1950,2100,2200,2300])
            short=pool.submit(hist)
            mid=pool.submit(medium)
            base=pool.submit(width)
            base.result()
            threshold({**short.result(),**mid.result(),20:long.result()})

if __name__=='__main__':
    try:
        integrity()
        pressure()
    except Exception as exc:
        sys.exit('Verification failed: '+str(exc))
