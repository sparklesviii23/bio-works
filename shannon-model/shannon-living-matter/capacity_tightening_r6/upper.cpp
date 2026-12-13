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
constexpr int M=20, D=12;
constexpr U CAP=420000000;
vector<Wide> codes;
void forbid(Wide word,int n){
    check(codes.size()<CAP);
    codes.push_back((word<<(2*(M-n)+5))+n);
}
constexpr int st[4][4]={{-100,-144,-128,-88},{-145,-184,-217,-128},
                        {-130,-224,-184,-144},{-58,-130,-145,-100}};
constexpr int hp[]={0,0,0,350,350,330,400,420,430,450,460,474,500,512,510};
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

    for(U prefix=0;prefix<16;prefix++){
    auto begin=codes.size();
    for (U c=0;c<4;c++) if((85*c>>4)==prefix)forbid(85*c,4);
    for (int n=9;n<=20;n++) for (int k=3;2*k+3<=n;k++) {
        int l=n-2*k;
        if(n==20 && k<6)continue;
        for (U a=0;a<(1u<<(2*k));a++) {
            if((a>>(2*(k-2)))!=prefix)continue;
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

    sort(codes.begin()+begin,codes.end());
    codes.erase(unique(codes.begin()+begin,codes.end()),codes.end());
    }
    printf("distinct %zu\n",codes.size());fflush(stdout);
}

constexpr U R=1u<<(2*D),tailBits=2*(M-D);
constexpr Wide mask=(1ULL<<(2*M+5))-1;
constexpr U Q=1000000,start=3700000;
constexpr U unit=512,S=65535*unit;
using Short=uint16_t;
vector<U> pos(R+1),dataw,diff;
vector<Short> links,q;
vector<Wide> z[D+1];
U N;
Wide cnt[M+1]={};
void prepare(){
 N=codes.size();check(N<CAP);
 U a=0;
 for(U i=0;i<=R;i++){
    while(a<N && codes[a]>>(5+tailBits)<i)a++;
    pos[i]=a;
 }
 links.reserve(1100000000);
 Wide matches=0;
 for(U j=0;j<N;j++){
    int n=codes[j]&31;
    cnt[n]++;
    for(int d=1;n-d>D;d++){
        int h=2*(M-n+d)+5;
        Wide val=((codes[j]<<(2*d))&mask)>>h;
        U p=val>>(2*(n-d-D));
        U l=pos[p],r=pos[p+1];
        while(l<r){
            U m=(l+r)/2;
            if(((codes[m]&mask)>>h)<val)l=m+1;else r=m;
        }
        while(r<pos[p+1] && ((codes[r]&mask)>>h)==val)r++;
        if(l<r){
            U off=l-pos[p],len=r-l;
            check(links.size()+3<=1100000000 && off<65536 && len<65536);
            if(off<1023&&len<=64)links.push_back((off<<6)+(len-1));
            else {links.push_back(65535);links.push_back(off);links.push_back(len);}
            codes[j]|=1ULL<<(48+d);
            matches++;
        }
    }
 }
 printf("matched %llu codes %zu\n",matches,links.size());fflush(stdout);
 check(matches<=links.size());
 dataw.resize(N);
 for(U j=0;j<N;j++)
   dataw[j]=(codes[j]&((1u<<(tailBits+5))-1))|((codes[j]>>48)<<(tailBits+5));
 vector<Wide>().swap(codes);
 q.assign(N,65535);diff.resize(N+1);
 for(int i=1;i<=D;i++)z[i].resize(1u<<(2*i));
}
Wide quot(Wide x,U y,bool up){return Wide((Big(x)*Q+(up?y-1:0))/y);}
U iterate(bool down,U den,U old){
 for(int i=1;i<=D;i++)fill(z[i].begin(),z[i].end(),0);
 fill(diff.begin(),diff.end(),0);
 U off=0;
 Wide mult[M+1]={};mult[0]=1ULL<<32;
 for(int i=1;i<=M;i++)mult[i]=quot(mult[i-1],den,down);
 for(U p=0;p<R;p++)for(U j=pos[p];j<pos[p+1];j++){
    U c=dataw[j],n=c&31,x=U(q[j])*unit;
    Wide w=((Wide(p)<<tailBits)+((c>>5)&((1u<<tailBits)-1)))>>(2*(M-n));
    U t=min(n-1,U(D));
    Wide v=(x*mult[n-t]+(down?4294967295ULL:0))>>32;
    z[t][w&((1u<<(2*t))-1)]+=v;
    for(U bits=c>>(tailBits+5);bits;bits&=bits-1){
        U d=__builtin_ctz(bits);
        U add=(x*mult[d]+(down?4294967295ULL:0))>>32;
        U a=links[off++],delta=a>>6,len=(a&63)+1;
        if(a==65535){delta=links[off++];len=links[off++];}
        U id=(w>>(2*(n-d-D)))&(R-1);
        U l=pos[id]+delta;
        diff[l]+=add; diff[l+len]-=add;
    }
 }
 check(off==links.size());
 for(int i=D;i>1;i--){
    U p=1u<<(2*(i-1));
    for(U j=0;j<4*p;j++)z[i-1][j%p]+=quot(z[i][j],den,down);
 }
 for(int i=2;i<=D;i++)for(U j=0;j<z[i].size();j++)z[i][j]+=z[i-1][j/4];
 U run=0; Wide sz[M+1]={};
 for(U p=0;p<R;p++)for(U j=pos[p];j<pos[p+1];j++){
    run+=diff[j];
    U n=dataw[j]&31,t=min(n-1,U(D));
    Wide loss=z[t][p>>(2*(D-t))]+run;
    q[j]=loss>=S?0:(S-loss+(down?0:unit-1))/unit;
    sz[n]+=U(q[j])*unit;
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
 build();prepare();U hi=4*Q,lo=start;

 // Prove 4 - sum N_m x^(1-m) >= x at x=3.7, and sum
 // (m-1) N_m x^(-m) < 1 there. All rounding is upwards.
 Wide x=0,y=0;
 for(int m=M;m>=2;m--){
    x=quot(x+cnt[m]*S,start,true);
    y=quot(y+(m-1)*cnt[m]*S,start,true);
 }
 check(Big(x)*Q<=Big(4*Q-start)*S && Big(y)*Q<Big(start)*S);
 for(int i=0;i<24;i++){
    if(i%2==0)hi=iterate(true,lo,hi);
    else lo=iterate(false,hi,lo);
    check(lo<=hi);
    printf("%d %u %u\n",i,lo,hi);fflush(stdout);
 }
 check(hi<3857450);
}
