#include <cstdio>
#include <vector>
#include <algorithm>
#include <cstdint>
using namespace std;
using U=uint32_t;
using Z=uint64_t;
constexpr U hp[]={0,0,0,350,350,330,400,420,430,450};
constexpr U st[][4]={{100,144,128,88},{145,184,217,128},{130,224,184,144},{58,130,145,100}};
U a[4][4];
bool terminal(U w,int n){
    U r=w&255;
    if(r==0||r==85||r==170||r==255)return false;
    for(int k=3;2*k+3<=n;k++)
        for(int l=3;2*k+l<=n;l++){
            U u=w>>(2*(k+l));
            bool match=true;
            for(int j=0;j<k;j++)
                if(((w>>(2*j))&3)+((u>>(2*(k-1-j)))&3)!=3){match=false;break;}
            if(!match)continue;
            U s=0;
            for(int j=1;j<k;j++)s+=st[(u>>(2*j))&3][(u>>(2*j-2))&3];
            U c=(u>>(2*k-2))&3;
            if(s>hp[l]+5*(c==0||c==3))return false;
        }
    return true;
}
int main(){
 const U N=1<<22;
 vector<unsigned char> e(N/8),edges(N);
 if(fread(e.data(),1,e.size(),stdin)!=e.size())return 1;
 auto in=[&](U x){return (e[(x%N)/8]>>(x%8))&1;};
 for(U w=0;w<4*N;w++){
    U v=0;
    bool ok=true,opp=true;
    int score=0;
    for(int i=0;i<12;i++){
        U z=w>>(2*i);
        if(i<10 && (z&63)==42)ok=false;
        if(i<10 && (z&63)==21)opp=false;
        if(i<9 && (z&255)%85==0)ok=false;
        score+=((z&3)==1)-((z&3)==2);
        v=v*4+3-(z&3);
    }
    if(!ok||w==v)continue;
    int d=in(w)+in(w/4)-in(v)-in(v/4);
    if(!opp||d>0||(d==0&&(score>0||(score==0&&w<v))))edges[w/4]|=1<<(w%4);
 }

 const U M=4*N,u=1477008,v=4089690;
 vector<unsigned char> mask(M);
 vector<U> live;
 for(U i=0;i<M;i++)if(edges[i/4]>>(i%4)&1){
    if(!terminal(i,12)||!terminal(i/4,11)||!terminal(i/16,10)||!terminal(i/64,9))continue;
    for(U c=0;c<4;c++)if((edges[i%N]>>c&1)&&terminal(i*4+c,13))mask[i]|=1<<c;
    if(mask[i])live.push_back(i);
 }
 vector<U> prev(N,UINT32_MAX),q{v};prev[v]=v;
 for(U j=0;j<q.size()&&prev[u]==UINT32_MAX;j++){
    U i=q[j];
    for(U c=0;c<4;c++)if(edges[i]>>c&1){
        U z=(4*i+c)%N;
        if(prev[z]==UINT32_MAX){prev[z]=i;q.push_back(z);}
    }
 }
 if(prev[u]==UINT32_MAX)return 2;
 U distance=0;
 for(U i=u;i!=v;i=prev[i])distance++;
 if(distance!=12)return 5;
 auto path=[&](const char* w){
    U a=0;
    for(int j=0;w[j];j++){
       U b=w[j]-'0';
       if(j>=11&&!(edges[a%N]>>b&1))return false;
       a=(4*a+b)%M;
    }
    return true;
 };
 if(!path("11220212100011001333")||!path("01213211010201033212131122"))return 6;
 vector<Z>x(M),y(M);
 for(U i:live)if(i==1697042)x[i]=1;
 for(U j=0;j<=85;j++){
    Z lo=UINT64_MAX,hi=0;
    for(U i:live){
        Z b=0;
        for(U c=0;c<4;c++)if(mask[i]>>c&1)b+=x[(4*i+c)%M];
        if(x[i])lo=min(lo,b*10000/x[i]);
        hi=max(hi,b);y[i]=b;
    }
    if(!hi)return 3; if(hi>4000000000000ULL)return 4;
    if(j==85){
       if(lo<35072||x[4214911]<158352218858ULL)return 7;
       for(U i:live)if(i==4214911&&x[i])printf("start %u %llu\n",i,x[i]);
       break;
    }
    if(hi>1000000000000ULL)for(U i:live)y[i]/=4;
    x.swap(y);
 }
}
