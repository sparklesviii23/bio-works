// Empirical bootstrap particle filter. Compile with c++ -std=c++17 -O3.
// Read hp(3),...,hp(2048) from stdin. No particles or words are exported.
#include <cstdint>
#include <cmath>
#include <cstring>
#include <cstdio>
#include <vector>
#include <random>
using namespace std;
constexpr int N=2048, P=4096;
constexpr int st[4][4]={{-100,-144,-128,-88},{-145,-184,-217,-128},{-130,-224,-184,-144},{-58,-130,-145,-100}};
int hp[N+1];
struct History{
 int16_t last[64],gc; unsigned char a[N]{},chain[N]{}; int16_t prev[N]{};
 History():gc(0){memset(last,-1,sizeof last);}
 bool extend(int j,int b){
  if(j>=3 && a[j-1]==b && a[j-2]==b && a[j-3]==b)return false;
  chain[j]=0;
  if(j>=2 && b==2 && a[j-1]==2 && a[j-2]==2){
   chain[j]=1;
   for(int d=4;d<=10 && d<=j;d++)if(chain[j-d]>=chain[j])chain[j]=chain[j-d]+1;
   if(chain[j]>=4)return false;
  }
  a[j]=b;
  if(j>=8){
   int id=63-(16*b+4*a[j-1]+a[j-2]);
   for(int i=last[id];i>=0;i=prev[i]){
    int l=j-i-3;
    if(l<3)continue;
    int e=st[a[i-2]][a[i-1]]+st[a[i-1]][a[i]]+5*(b==0||b==3);
    if(e+hp[l]<0)return false;
    for(int k=3;l>=5 && a[i+k-2]+a[j-k]==3;k++){
     e+=st[a[i+k-3]][a[i+k-2]];l-=2;
     if(e+hp[l]<0)return false;
    }
   }
  }
  if(j>=2){int t=16*a[j-2]+4*a[j-1]+b;prev[j]=last[t];last[t]=j;}
  gc+=(b==1||b==2);return true;
 }
};
int main(){
 for(int i=3;i<=N;i++)if(scanf("%d",hp+i)!=1)return 1;
 printf("seed,n,rate,last_half_slope,mean_gc,pass_gc\n");
 for(int seed=1;seed<=8;seed++){
  mt19937 gen(seed);
  vector<History> pool(P); vector<int> live(P),out(P);
  double logcnt=0,prev=0;
  for(int n=1;n<=N;n++){
   int m=0,k=0;
   for(int i=0;i<P;i++)if(pool[i].extend(n-1,gen()&3))live[m++]=i;else out[k++]=i;
   if(!m)return 2;
   logcnt+=2+log2(double(m)/P);
   if(n>=32 && !(n&(n-1))){
    int good=0,g=0;
    for(int i=0;i<m;i++){int c=pool[live[i]].gc; g+=c;good+=2*n<=5*c && 5*c<=3*n;}
    double total=logcnt+log2(double(good)/m);
    if(n>=64)printf("%d,%d,%.8f,%.8f,%.6f,%.6f\n",seed,n,total/n,2*(total-prev)/n,double(g)/(m*n),double(good)/m);
    prev=total;fflush(stdout);
   }
   for(int i=0;i<k;i++){
    uint32_t t;do{t=gen();}while(t<uint32_t(-m)%m);
    pool[out[i]]=pool[live[t%m]];
   }
  }
 }
}
