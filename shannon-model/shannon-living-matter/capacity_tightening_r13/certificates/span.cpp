// Sole author: Pomirleanu Vlad-Andrei
// Round 13. Exact deterministic transfers. C++17.
#include <algorithm>
#include <array>
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <map>
#include <vector>
#include <utility>
#include <queue>
using namespace std;
using I=uint32_t;
using Z=uint64_t;
struct State { array<I,4> to{}; I suffix=0; bool reject=false; };
using Row=array<I,4>;
void need(bool t) { if(!t){fputs("transfer failure\n",stderr);exit(2);} }
static int st[4][4],hp[20];
static vector<State> trie;
static Z generated;
static void insertword(const vector<I> &w) {
    I j=0;
    for(I c:w) {
        if(!trie[j].to[c]){
            need(trie.size()<5000000);
            trie[j].to[c]=I(trie.size());
            trie.emplace_back();
        }
        j=trie[j].to[c];
    }
    trie[j].reject=true;
    ++generated;
}
static void loops(vector<I>& w,int p,int e) {
    if(p==e) {insertword(w);return;}
    for(I v=0;v<4;++v){ w[p]=v;loops(w,p+1,e); }
}
static void arms(vector<I>& w,int k,int i,int score){
    const int n=int(w.size());
    if(i==k){
        if(score>hp[n-2*k]) loops(w,k,n-k);
        return;
    }
    for(I v=0;v<4;++v) {
        w[i]=v; w[n-1-i]=3-v;
        arms(w,k,i+1,score+(i?st[w[i-1]][v]:((v==0||v==3)?-5:0)));
    }
}
static void build(int span) {
    trie.clear();trie.emplace_back();generated=0;
    for(I v=0;v<4;++v) insertword(vector<I>(4,v));
    for(int s=9;s<=span;++s){
        vector<I> w(s);
        for(int k=3;2*k+3<=s;++k)arms(w,k,0,0);
    }
    queue<I> q;
    for(I j:trie[0].to){need(j);q.push(j);}
    while(!q.empty()){
        I j=q.front();q.pop();
        auto &r=trie[j];
        r.reject|=trie[r.suffix].reject;
        for(I v=0;v<4;++v){
            I b=trie[r.suffix].to[v],d=r.to[v];
            if(!d)r.to[v]=b;
            else{trie[d].suffix=b;q.push(d);}
        }
    }
}
struct Key { I u,r,c,age; };
static vector<Row> makegraph(bool gq){
    vector<Key> keys(1);
    vector<Row> a(1);
    map<array<I,4>,I> ids;
    auto id=[&](I u,I r,I c,I age)->I{
        if (trie[u].reject)return 0;
        if(!gq)r=c=age=0;
        if(!c)age=0;
        need(keys.size()<10000000);
        const auto p=ids.emplace(array<I,4>{u,r,c,age},I(keys.size()));
        if(p.second){keys.push_back({u,r,c,age}); a.emplace_back();}
        return p.first->second;
    };
    need(id(0,0,0,0)==1);
    for(I i=1;i<keys.size();++i){
        Key t=keys[i];
        for(I v=0;v<4;++v) {
            I u=trie[t.u].to[v],r=(v==2)?t.r+1:0,c=t.c,d=t.age+1;
            if(trie[u].reject)continue;
            if(gq&&r==3) {
                need(!c||d>=4);
                if(c==3)continue;
                ++c;d=0;
            }else if(d>=10)c=0;
            I j=id(u,r,c,d);
            a[i][v]=j;
        }
    }
    return a;
}
static void scc(const vector<Row>& a) {
    // Kosaraju on nonrejecting reachable states.
    const I n=I(a.size());
    vector<I> ind(n),off(n+1),fin;
    for(I i=1;i<n;i++)for(I j:a[i])if(j)++ind[j];
    for(I i=1;i<n;i++)off[i+1]=off[i]+ind[i];
    vector<I> prev(off[n]),pos=off;
    for(I i=1;i<n;i++)for(I j:a[i])if(j)prev[pos[j]++]=i;
    vector<int> seen(n);
    vector<pair<I,I>> dfs{{1,0}};seen[1]=1;
    while(!dfs.empty()){
        I i=dfs.back().first;
        if(dfs.back().second==4){fin.push_back(i);dfs.pop_back();continue;}
        I j=a[i][dfs.back().second++];
        if(j&&!seen[j]){seen[j]=1;dfs.emplace_back(j,0);}
    }
    need(fin.size()+1==n);
    vector<I> cycles,stack;
    while(!fin.empty()){
        I i=fin.back();fin.pop_back();
        if(!seen[i])continue;
        seen[i]=0;stack.push_back(i);I size=0;
        while(!stack.empty()){
            I u=stack.back();stack.pop_back();++size;
            for(I b=off[u];b<off[u+1];b++)if(seen[prev[b]]){
                seen[prev[b]]=0;stack.push_back(prev[b]);
            }
        }
        if(size>1||find(a[i].begin(),a[i].end(),i)!=a[i].end())cycles.push_back(size);
    }
    sort(cycles.rbegin(),cycles.rend());
    I nc=0;for(auto u:cycles)nc+=u;
    printf("cyclic %zu %u %u\n",cycles.size(),nc,cycles.empty()?0:cycles[0]);
}
static void counts(const vector<Row>& a,int span){
    vector<Z> x(a.size()),y(x);x[1]=1;
    printf("counts");
    for(int n=1;n<=span;++n){
        fill(y.begin(),y.end(),0);
        for(I i=1;i<a.size();++i) if(x[i])for(I j:a[i])if(j)y[j]+=x[i];
        Z v=0; for(Z t:y)v+=t;
        printf(" %llu",(unsigned long long)v);x.swap(y);
    }
    puts("");
}
static void pf(const vector<Row>& a,I tilt,I rounds) {
    vector<I>x(a.size(),1000000000),y(x);x[0]=y[0]=0;
    vector<I> dies;
    for(I it=0;it<=rounds;it++){
        Z low=UINT64_MAX,high=0;
        I lost=0;
        for(I i=1;i<a.size();i++){
            auto z=a[i];
            Z v=1000*(Z(x[z[0]])+x[z[3]])+Z(tilt)*(Z(x[z[1]])+x[z[2]]);
            y[i]=v?1+v/(2000+2*tilt):0;
            if(!x[i])need(v==0);else if(!v)++lost;
            if(it==rounds&&x[i]){
                low=min(low,v*100000/x[i]);high=max(high,(v*100000+x[i]-1)/x[i]);
            }
        }
        if(lost)dies.push_back(lost);
        if(it==rounds){
            need(x[1]&&low);
            printf("pf %u %u %llu %llu\n",tilt,rounds,(unsigned long long)low,(unsigned long long)high);
        }
        x.swap(y);
    }
    if(tilt==1000){printf("pruned");for(I j:dies)printf(" %u",j);puts("");}
}
int main(){
    for(auto &r:st)for(int &j:r)need(scanf("%d",&j)==1&&j>=58&&j<=224);
    for(int j=3;j<=7;j++)need(scanf("%d",&hp[j])==1&&hp[j]>=330&&hp[j]<=460);
    for(int s:{12,13}){
        build(s);
        bool gq=true;
        auto a=makegraph(gq);
        printf("span %d gq %d candidates %llu trie %zu reachable %zu\n",s,int(gq),(unsigned long long)generated,trie.size(),a.size()-1);
        scc(a);counts(a,s);
        for(I tilt:{1000,660,2000})pf(a,tilt,50);
    }
}
