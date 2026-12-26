// Sum two ordered lists around interval thresholds. Emit only ambiguous pairs.
#include <algorithm>
#include <cassert>
#include <cstdint>
#include <iostream>
#include <stdexcept>
#include <vector>
using namespace std;
using I=int64_t;
using List=vector<I>;

static void choose(const List &v,int j,int k,I base,List &out) {
    if(k==0){out.push_back(base);return;}
    if(int(v.size())-j<k)return;
    for(int q=j;q<=int(v.size())-k;++q)
        choose(v,q+1,k-1,base+v[q],out);
}
static List pair_sums(const List &a,const List &b){
    List r;
    r.reserve(a.size()*b.size());
    for(I x:a)for(I y:b)r.push_back(x+y);
    sort(r.begin(),r.end());
    return r;
}
static void count(const List &a,const List &b,const List &shift,I lo,I hi,int key){
    I small=0,big=0,amb=0;
    for(I s:shift){
        size_t l=b.size(),r=b.size();
        for(size_t j=0;j<a.size();){
            I x=a[j]+s;
            size_t k=j+1;
            while(k<a.size()&&a[k]==a[j])++k;
            while(l && b[l-1]+x>=lo)--l;
            while(r && b[r-1]+x>hi)--r;
            small+=I(l)*I(k-j);
            big+=I(b.size()-r)*I(k-j);
            amb+=I(r-l)*I(k-j);
            for(size_t p=l;p<r;){
                size_t z=p+1;
                while(z<r&&b[z]==b[p])++z;
                cout<<"pair "<<key<<" "<<x<<" "<<b[p]<<" "<<I(z-p)*I(k-j)<<"\n";
                p=z;
            }
            j=k;
        }
    }
    assert(small+big+amb==I(a.size())*I(b.size())*I(shift.size()));
    cout<<"count "<<key<<" "<<small<<" "<<amb<<" "<<big<<"\n";
}
int main(){
    ios::sync_with_stdio(false);
    vector<List> g(5);
    for(auto &d:g){
        int n,k;
        if(!(cin>>n>>k)||n>21||k<0||k>n)return 1;
        List v(n);
        for(I &u:v)if(!(cin>>u)||u<0||u>130000000000000000LL)return 2;
        choose(v,0,k,0,d);
    }
    List a=pair_sums(g[1],g[4]),b=pair_sums(g[2],g[3]);
    for(int j=0;j<2;j++){
        I lo,hi;
        if(!(cin>>lo>>hi)||lo>hi)return 3;
        count(a,b,g[0],lo,hi,j);
    }
}
