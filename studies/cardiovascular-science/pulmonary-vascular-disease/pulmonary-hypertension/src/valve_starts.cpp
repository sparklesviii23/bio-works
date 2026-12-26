// Counts for the 236 mature human miRNA references in GSE325416 and the
// specified orientation controls. Output contains totals only.
#include <array>
#include <cassert>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iostream>
#include <limits>
#include <stdexcept>
#include <string>
#include <string_view>
#include <vector>
#include <zlib.h>

using namespace std;
struct Reference {
    string name, bases;
    bool main, window;
    long long first=0, later=0;
};
struct Reader {
    gzFile input;
    static constexpr int size=1<<20;
    char data[size+1024];
    int i=0, n=0;
    explicit Reader(const char *file){
        input=gzopen(file,"rb");
        if (!input || gzbuffer(input, 1<<18)) throw runtime_error("input");
    }
    bool line(string_view &s) {
        while(true){
            auto newline=(const char*)memchr(data+i,'\n',n-i);
            if(newline){
                s=string_view(data+i,newline-(data+i));
                i=int(newline-data+1); return true;
            }
            if(n-i>1024)throw runtime_error("unexpected record length");
            n-=i;
            memmove(data,data+i,n);
            i=0;
            int k=gzread(input,data+n,size);
            if (k<0) throw runtime_error("compressed stream");
            if (k==0){
                if(n!=0 || !gzeof(input))throw runtime_error("partial record");
                return false;
            }
            n+=k;
        }
    }
    void close(){ if (gzclose(input)!=Z_OK) throw runtime_error("trailer"); }
};
static int code(string_view s){
    if (s.size()<8) return -1;
    int x=0;
    for(int i=0;i<8;i++){
        x*=4;
        switch(s[i]) {
            case 'A': break;
            case 'C': x+=1;break;
            case 'G': x+=2;break;
            case 'T': x+=3;break;
            default: return -1;
        }
    }
    return x;
}
int main(int argc,char **argv){
    if(argc!=4)return 10;
    long long nfirst=stoll(argv[3]);
    vector<Reference> refs;
    vector<vector<int>> index(1<<16);
    vector<int> windows;
    ifstream plan(argv[1]);
    string name,bases,kind;
    int panel=0;
    while(plan>>name>>bases>>kind){
        int c=code(bases);
        if(c<0 || bases.size()<18 || bases.size()>30)return 11;
        if(kind=="window") windows.push_back(refs.size());
        else index[c].push_back(refs.size());
        if (kind=="panel")++panel;
        refs.push_back({name,bases,kind=="panel",kind=="window"});
    }
    if(panel!=236 || windows.size()!=4)return 12;
    auto stream=new Reader(argv[2]);
    string_view heading,seq,plus,quality;
    long long n=0,total[2]={},counts[2]={};
    while(stream->line(heading)){
        if(heading.empty() || heading[0]!='@' || !stream->line(seq))return 13;
        const int time=n>=nfirst;
        ++total[time];
        int len=int(seq.size()), c=code(seq);
        bool has=false;
        if(c>=0)for(int j:index[c]){
            auto &r=refs[j];
            if(len>=int(r.bases.size()) && memcmp(seq.data(),r.bases.data(),r.bases.size())==0){
                ++(time ? r.later:r.first);
                has|=r.main;
            }
        }
        counts[time]+=has;
        seq=seq.substr(0,30);
        for(int j:windows){
            auto &r=refs[j];
            if(seq.find(r.bases)!=string_view::npos)++(time ? r.later:r.first);
        }
        if(!stream->line(plus)||plus.empty()||plus[0]!='+'||!stream->line(quality)||len!=int(quality.size()))return 14;
        ++n;
    }
    stream->close();
    delete stream;
    if(total[0]!=nfirst||total[1]<=0)return 15;
    cout<<"n "<<total[0]<<' '<<total[1]<<'\n';
    cout<<"denominator "<<counts[0]<<' '<<counts[1]<<'\n';
    for(auto &r:refs)cout<<r.name<<' '<<r.first<<' '<<r.later<<'\n';
    return 0;
}
