#include <cstdio>
#include <vector>
#include <cstdint>
#include <algorithm>
#include <cstdlib>
using namespace std;
using U=uint32_t;
using W=uint64_t;

void check(bool a){if(!a)abort();}
constexpr int m=12;
constexpr U N=1u<<(2*m);
constexpr W unit=1000000;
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
    unsigned mode;check(scanf("%u",&mode)==1);
    for(auto &row:a)for(auto &z:row)check(scanf("%u",&z)==1&&z<21000000&&z>0);
    vector<U> x(N),y(N);
    vector<unsigned char> mask(N);
    for(U i=0;i<N;i++){
        bool ok=true;
        for(int j=0;j<=m-4;j++)if(!terminal(i>>(2*j),m-j)){ok=false;break;}
        if(mode)for(int j=0;j<=9;j++)if(((i>>(2*j))&63)==42)ok=false;
        if(!ok)continue;
        x[i]=unit;
        for(U j=0;j<4;j++)if(terminal(i*4+j,m+1)&&(!mode||((i*4+j)&63)!=42))mask[i]|=1<<j;
    }
    for(int j=0;j<36;j++){
        W top=0,bottom=UINT64_MAX,peak=0;
        for(U i=0;i<N;i++)if(x[i]){
            W v=0;
            for(U c=0;c<4;c++)if((mask[i]>>c)&1)
                v+=W(a[i%4][c])*x[(4*i+c)%N];
            top=max(top,(v+x[i]-1)/x[i]);
            bottom=min(bottom,v/x[i]);
            peak=max(peak,v);
            y[i]=v/100000+1;
        }
        if(j==35){
            U lo=UINT32_MAX,hi=0;
            for(U z:x)if(z){lo=min(lo,z);hi=max(hi,z);}
            printf("%llu %llu %u %u\n",bottom,top,lo,hi);
        }
        W d=peak/100000000000ULL+1;
        for(U &z:y)if(z)z=1+z/d;
        x.swap(y);
    }
}
