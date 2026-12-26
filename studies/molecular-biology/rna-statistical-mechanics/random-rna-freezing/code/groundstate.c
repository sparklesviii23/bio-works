// Exact ground state of noncrossing matching, integer weights (unit 2^-13), candidate pruning.
// mode 0 Gaussian, 1 exponential, 2 four-letter sequence, equal pairs (weight 2^19 plus a 9-bit tie-breaker; energies are then in units of 2^-19), 6 four-letter sequence with uniform pair weights, 4 heavy tail Pareto(3), 5 uniform. Heights for all dyadic subintervals.
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <stdint.h>
#include <string.h>
typedef int32_t I; static uint64_t key; static I*tab; static int mode; static unsigned char*seq; static I**E;
static inline uint64_t H(uint64_t x){x^=x>>32;x*=0xd6e8feb86659fd93ULL;x^=x>>32;x*=0xd6e8feb86659fd93ULL;x^=x>>32;return x;}
static inline I w(int i,int j){uint64_t h=H(key+((uint64_t)i<<32|(uint32_t)j)*0x9E3779B97F4A7C15ULL); if(mode==2)return seq[i]+seq[j]==3?524288+(I)(h>>55):-100000000; if(mode==6)return seq[i]+seq[j]==3?tab[h>>42]:-100000000; return tab[h>>42];}
static double qn(double p){double a=-12,b=12;for(int i=0;i<60;i++){double m=(a+b)/2;if(.5*erfc(-m/sqrt(2))<p)a=m;else b=m;}return a;}
static inline I en(int i,int j){return j<i?0:E[j][i];}
int main(int c,char**v){int N=atoi(v[1]),R=atoi(v[2]);mode=atoi(v[3]);uint64_t seed=atoll(v[4]);int lo=c>5?atoi(v[5]):125;
 int T=1<<22;tab=malloc(4L*T);for(int i=0;i<T;i++){double p=(i+.5)/T,x=0;if(mode==0){static double g0,g1;int B=256;if(i%B==0){g0=i?g1:qn(p);g1=qn((i+B+.5<T?i+B+.5:T-.25)/T);} x=(i<4096||i>T-4096)?qn(p):g0+(g1-g0)*(i%B)/B;}else if(mode==1)x=-log(1-p);else if(mode==4)x=pow(1-p,-1./3);else x=p;tab[i]=(I)lrint(x*8192);}
 E=malloc(8L*N);seq=malloc(N);for(int j=0;j<N;j++)E[j]=malloc(4L*(j+2)); int*st=malloc(16L*N),*hd=malloc(4L*(N+1));
 for(int r=0;r<R;r++){key=H(seed*1000003ULL+r*7919ULL+N*104729ULL+mode)*0x9E3779B97F4A7C15ULL;for(int i=0;i<N;i++)seq[i]=H(key^(i*0x51ed27ULL+77))>>62; double cand=0;
  for(int j=0;j<N;j++){I*x=E[j]; if(j){memcpy(x,E[j-1],4L*j);} x[j]=0; x[j+1]=0;
   for(int k=j-1;k>=0;k--){I C=w(k,j)+(j-1>=k+1?E[j-1][k+1]:0); if(C>x[k]){x[k]=C;cand++; if(k){I*restrict y=E[k-1];I*restrict z=x;for(int i=0;i<k;i++){I t=y[i]+C;z[i]=t>z[i]?t:z[i];}}}}}
  for(int L=N;L>=lo;L/=2)for(int s=0;s+L<=N;s+=L){memset(hd+s,0,4L*(L+(s+L<N?1:0)));int sp=0;st[sp++]=s;st[sp++]=s+L-1;int hist[18]={0},cnt=0;
   while(sp){int j=st[--sp],i=st[--sp];while(j>i&&E[j][i]==en(i,j-1))j--; if(j<=i)continue;I t=E[j][i];int k;
    for(k=j-1;k>=i;k--)if(w(k,j)+en(k+1,j-1)+en(i,k-1)==t)break; if(k<i){fprintf(stderr,"trace\n");return 1;}
    hd[k]++;hd[j]--;cnt++;hist[31-__builtin_clz(j-k)]++;st[sp++]=i;st[sp++]=k-1;st[sp++]=k+1;st[sp++]=j-1;}
   double h=0,S=0,mx=0,mid=0;for(int i=s;i<s+L;i++){h+=hd[i];S+=h;if(h>mx)mx=h;if(i==s+L/2-1)mid=h;}
   I D=E[s+L-1][s]-E[s+L/2-1][s]-E[s+L-1][s+L/2];
   printf("%d %d %.5f %.4f %.0f %.0f %.5f %d %.2f",r,L,E[s+L-1][s]/8192.,S/L,mid,mx,D/8192.,cnt,cand/N);for(int q=0;q<15;q++)printf(" %d",hist[q]);puts("");}
  fflush(stdout);} }
