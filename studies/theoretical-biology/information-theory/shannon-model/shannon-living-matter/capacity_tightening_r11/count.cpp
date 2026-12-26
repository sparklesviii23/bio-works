#include <algorithm>
#include <array>
#include <vector>
#include <cstdio>
#include <cstdlib>
#include <cstdint>
using namespace std;
using Z=uint64_t;
using Wide=__uint128_t;
constexpr int K=27, M=224*(K-1)+10;
int st[4][4],hp[32];
int pen(int a){return (a==0||a==3)?5:0;}
using Arr=array<Z,M>;
using States=array<array<Arr,4>,4>;
static States x,y;
static Z counts[K+1][602];
static Wide out[K+1][602];
static Z scale=10000;
static Wide rad[M],lower[M];
int main(){
 for(auto &row:st)for(int &s:row)if(scanf("%d",&s)!=1)return 1;
 for(int i=3;i<=31;i++)if(scanf("%d",&hp[i])!=1)return 1;
 // Count loops >=30 only, with directed rounding.
 for(int i=631;i<M;i++){
    Wide w=(i==631?30*scale:rad[i-1]);
    w=(w*100668+99999)/100000;
    if(w>(Wide(1)<<72))return 2;
    rad[i]=w; lower[i]=(Wide(i==631?30*scale:lower[i-1])*100667)/100000;
 }
 for(int a=0;a<4;a++)for(int b=0;b<4;b++){
    x={};
    x[b][1+(a==b)][st[a][b]-pen(a)]=1;
    int drop=st[a][b]-pen(a)+pen(b);
    for(int k=3;k<=K;k++){
        y={};
        for(int i=0;i<4;i++)for(int r=1;r<=3;r++)
        for(int s=0;s<=224*(k-2);s++)if(Z n=x[i][r][s]){
            for(int j=0;j<4;j++)if(i!=j||r!=3){
                int h=s+st[i][j];
                y[j][i==j?r+1:1][h]+=n;
                // For long loops either deletion can remove witnesses.
                for(int t=295;t<601&&h-t>630;t++){
                    int w=h-t;
                    Wide removed=max(Wide(30)*scale,max(lower[w-drop],lower[s-t]>2*scale?lower[s-t]-2*scale:0));
                    if(rad[w]+scale<removed)return 3;
                    out[k][t]+=Wide(rad[w]+scale-removed)*n;
                }
                for(int l=3;l<30;l++){
                    int lo=max({295,h-drop-hp[l],s-hp[l+2]});
                    int hi=min(601,h-hp[l]);
                    if(lo<hi){counts[k][lo]+=n;counts[k][hi]-=n;}
                }
            }
        }
        x=y;
    }
 }
 for(int k=3;k<=K;k++){
    Z total=0;
    for(int t=295;t<601;t++){
        total+=counts[k][t];
        Wide u=out[k][t]+Wide(total)*scale;
        printf("%d %d %llu %llu\n",k,t,Z(u>>64),Z(u));
    }
 }
}
