// Pomirleanu Vlad-Andrei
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


using Row=array<U,4>;
constexpr U X=UINT32_MAX;
struct Machine{
 vector<Row> a;
 void add(Wide w,int n){
    U u=1;
    for(int j=n-1;j>=0;j--){
        U c=(w>>(2*j))&3;
        if(!j){a[u][c]=X;return;}
        if(!a[u][c]){
            check(a.size()<150000000);
            a[u][c]=a.size();a.push_back({});
        }
        u=a[u][c];check(u!=X);
    }
 }
 void compile(){
    vector<U> f(a.size()),q{1};
    for(size_t j=0;j<q.size();j++){
        U u=q[j];
        for(U c=0;c<4;c++){
            U v=a[u][c],b=u==1?1:a[f[u]][c];
            if(v==X)a[u][c]=0;
            else if(!v)a[u][c]=b;
            else{check(b);f[v]=b;q.push_back(v);}
        }
    }
    check(q.size()+1==a.size());
 }
 void product(){
    vector<U> head(a.size()),next{0},state{0};
    vector<Row> graph(1);
    auto index=[&](U i,U s){
        if(!i)return U(0);
        U key=128*i+s;
        for(U j=head[i];j;j=next[j])if(state[j]==key)return j;
        U j=state.size();
        state.push_back(key);next.push_back(head[i]);head[i]=j;
        graph.push_back({});return j;
    };
    check(a.size()<(1u<<25));
    index(1,0);
    for(U j=1;j<state.size();j++){
        U key=state[j],s=key%128,chain=s/4,r=s%4;
        for(U c=0;c<4;c++){
            U rr=c==2?r+1:0;
            if(rr>=4)continue;
            U t=chain && chain%10!=0?chain+1:0;
            if(rr==3){
                if(chain>20)continue;
                t=chain?11+10*((chain-1)/10):1;
            }
            U dest=index(a[key/128][c],4*t+rr);
            graph[j][c]=dest;
        }
    }
    a.swap(graph);
 }
 void moment(){
    U weights[4][4];
    for(auto &row:weights)for(auto &v:row)check(scanf("%u",&v)==1 && v<21000000);
    vector<U> last(a.size(),4),x(a.size(),10000000),y(a.size());
    for(auto row:a)for(U i=0;i<4;i++)if(row[i]){
        U& v=last[row[i]];check(v==4||v==i);v=i;
    }
    x[0]=x[1]=0;
    for(int step=1;step<=55;step++){
        Wide hi=0;
        U mn=UINT32_MAX;
        for(U j=2;j<a.size();j++){
            check(last[j]<4);
            Wide v=0;
            for(U c=0;c<4;c++)v+=Wide(x[a[j][c]])*weights[last[j]][c];
            if(x[j])hi=max(hi,(v+x[j]-1)/x[j]);else check(!v);
            mn=min(mn,x[j]);
            check(v/30000000<UINT32_MAX);
            y[j]=1+v/30000000;
        }
        if(step%5==0){
            Wide init=0;for(U i:a[1])init+=x[i];
            printf("M %d %llu %u %llu\n",step,hi,mn,init);
        }
        x.swap(y);
    }
 }
 void run(int span,int tilt,int rounds){
    vector<U> x(a.size(),100000000),y(a.size());
    x[0]=0;
    for(int j=0;j<=rounds;j++){
        Wide lo=UINT64_MAX,hi=0;
        for(U i=1;i<a.size();i++){
            auto z=a[i];
            Wide v=1000ULL*(Wide(x[z[0]])+x[z[3]])+Wide(tilt)*(Wide(x[z[1]])+x[z[2]]);
            U den=2*(1000+tilt);
            if(j==rounds){
                if(x[i]){lo=min(lo,v*1000/x[i]); hi=max(hi,(v*1000+x[i]-1)/x[i]);}else check(v==0);
            }
            y[i]=v?1+v/den:0;
        }
        if(j==rounds){U mn=UINT32_MAX,mx=0;for(U u:x)if(u)mn=min(mn,u),mx=max(mx,u);printf("%u %u %u ",mn,mx,x[1]);}if(j==rounds)printf("%d %zu %d %llu %llu\n",span,a.size(),tilt,lo,hi);
        x.swap(y);
    }
    fflush(stdout);
 }
};
int main(int argc,char**argv){
 check(argc>=4);int span=atoi(argv[1]);
 Machine g;check(span==15||span==17);g.a.resize(2);
 for(U c=0;c<4;c++)g.add(85*c,4);
for (int n=9;n<=span;n++)for(int k=3;2*k+3<=n;k++){
 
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

       if(!shorter(w,n))g.add(w,n);
    }
 }
}
g.compile();if(span==15){g.product();g.moment();}
for(int i=3;i<argc;i++)g.run(span,atoi(argv[i]),atoi(argv[2]));
}
