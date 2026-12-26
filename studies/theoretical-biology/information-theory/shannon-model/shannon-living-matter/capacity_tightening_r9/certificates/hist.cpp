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

int main(){
for (int n=9;n<=20;n++)for(int k=3;2*k+3<=n;k++){
 int l=n-2*k;
 Wide h[21]={};
 for(U a=0;a<(1u<<(2*k));a++){
    if(energy(a,k,l)>=0)continue;
    bool redundant=false;
    for(int j=3;j<k;j++)
       if(energy(a%(1u<<(2*j)),j,l)<0)redundant=true;
    if(redundant)continue;
    U rc=0; for(int i=0;i<k;i++)rc=4*rc+3-((a>>(2*i))&3);
    for(U x=0;x<(1u<<(2*l));x++){
       Wide w=(Wide(a)<<(2*l+2*k))+(Wide(x)<<(2*k))+rc;
       Wide d=w^(w>>2);
       Wide same=~(d|(d>>1))&0x5555555555555555ULL;
       if (same&(same>>2)&(same>>4)&((Wide(1)<<(2*(n-3)))-1)) continue;
       if(!shorter(w,n))h[__builtin_popcountll((w^(w>>1))&0x5555555555555555ULL)]++;
    }
 }
 for(int j=0;j<=n;j++)if(h[j])printf("%d %d %d %llu\n",n,k,j,h[j]);
 fflush(stdout);
}
}
