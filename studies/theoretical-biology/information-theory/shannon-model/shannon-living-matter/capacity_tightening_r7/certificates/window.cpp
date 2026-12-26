#include <cstdio>
#include <vector>
#include <algorithm>
#include <cstdint>
using namespace std;
using U=uint32_t;
using Z=uint64_t;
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
 vector<Z>x(N,1000000000000ULL),y(N);
 for(int j=0;j<=70;j++){
    Z lo=UINT64_MAX,hi=0;
    for(U i=0;i<N;i++){
        Z v=0;
        for(int c=0;c<4;c++)if((edges[i]>>c)&1)v+=x[(4*i+c)%N];
        if(v>UINT64_MAX/1000001 || (v && v<4))return 1;
        if(x[i]){
            lo=min(lo,v*1000000/x[i]);
            hi=max(hi,(v*1000000+x[i]-1)/x[i]);
        }else if(v)hi=UINT64_MAX;
        y[i]=v*10/35;
    }
    if(j==70){
        if(lo!=3540550||hi!=3540551)return 1;
        printf("%llu %llu\n",lo,hi);
        for(U a=0;a<N;a++)if(x[a]){
            U v=0;
            for(int t=0;t<11;t++)v=4*v+3-((a>>(2*t))&3);
            if(!x[v])continue;
            bool l=false,r=false;
            for(int t=0;t<4;t++){
                l|=edges[a/4+t*(N/4)]>>(a%4)&1;
                r|=edges[v/4+t*(N/4)]>>(v%4)&1;
            }
            if(l&&r&&a%256==102){printf("%u %u\n",a,v);return 0;}
        }
        return 1;
    }
    x.swap(y);
 }
}
