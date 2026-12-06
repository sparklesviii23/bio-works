#include <algorithm>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <string>
#include <vector>

// Untrusted upper-bound witness. Lean reconstructs the literal, word, weights and every inequality.
int main(int argc,char **argv) {
    std::string word,target;
    if(argc!=2 || !(std::cin>>word>>target) || word.size()!=target.size()) return 1;
    const int n=word.size(), stride=n+1;
    std::vector<uint32_t> table(stride*stride);
    std::vector<int> mate(n,-1),stack;
    for(int i=0;i<n;++i) {
        if(target[i]=='(') stack.push_back(i);
        if(target[i]==')') {
            if(stack.empty()) return 1;
            mate[stack.back()]=i;
            stack.pop_back();
        }
    }
    if(!stack.empty()) return 1;
    for(int i=n-1;i>=0;--i) {
        auto row=table.data()+i*stride;
        auto inner=row+stride;
        std::copy(inner+i+1,inner+n+1,row+i+1);
        for(int k=i+1;k<n;++k) {
            std::string xy{word[i],word[k]};
            if(xy!="AU" && xy!="UA" && xy!="CG" && xy!="GC" && xy!="GU" && xy!="UG") continue;
            uint32_t first=n+1+(k!=mate[i])+inner[k];
            auto suffix=table.data()+(k+1)*stride;
            for(int j=k+1;j<=n;++j) row[j]=std::max(row[j],first+suffix[j]);
        }
    }
    std::ofstream out(argv[1],std::ios::binary);
    for(uint32_t v:table) for(int b=0;b<4;++b) out.put(static_cast<char>((v>>(8*b))&255));
    std::cout<<"proposed interval bound "<<table[n]<<'\n';
    return !out;
}
