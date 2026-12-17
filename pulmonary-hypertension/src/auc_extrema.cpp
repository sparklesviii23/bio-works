// Extremes of the integer numerator of the two-sample DeLong variance.
// Paths run from lower scores to higher scores. Mixed ties are allowed.
#include <algorithm>
#include <cassert>
#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <limits>
#include <string>
#include <vector>
using int64 = std::int64_t;
struct Bound {
    int64 v;
    int a, b;
};
struct Cell {
    Bound v[2] = {{std::numeric_limits<int64>::max(),0,0},{-1,0,0}};
};
int main(int argc, char **argv){
    if(argc < 4) return 2;
    const int m = std::stoi(argv[1]), n = std::stoi(argv[2]);
    assert(m>=2 && m<=10 && n>=2 && n<=160);
    std::vector<std::vector<Cell>> d((m+1)*(n+1));
    auto at = [&](int a,int b)->std::vector<Cell>& {return d[a*(n+1)+b];};
    for(int a=0;a<=m;++a)for(int b=0;b<=n;++b){
        auto &out=at(a,b);
        out.resize(2*a*b+1);
        if(!a && !b){
            out[0].v[0].v=out[0].v[1].v=0;
            continue;
        }
        // A tie with a single class is equivalent to consecutive singleton steps.
        for(int f=0;f<=a;++f)for(int g=(f==1?0:1);g<=(f==0?std::min(b,1):b);++g){
            const int X=2*b-g, Y=2*(m-a)+f, step=f*X;
            const int64 score=int64(m)*(n-1)*f*X*X+int64(n)*(m-1)*g*Y*Y;
            const auto &prior=at(a-f,b-g);
            for(size_t w=0;w<prior.size();++w){
                const auto &u=prior[w];
                if(u.v[1].v<0)continue;
                auto &cur=out[w+step];
                if(u.v[0].v+score<cur.v[0].v) cur.v[0]={u.v[0].v+score,f,g};
                if(u.v[1].v+score>cur.v[1].v) cur.v[1]={u.v[1].v+score,f,g};
            }
        }
    }
    for(int t=3;t<argc;++t){
        const int W=std::stoi(argv[t]);
        assert(W>=0 && W<=2*m*n);
        for(int side=0;side<2;++side){
            int a=m,b=n,w=W;
            const auto &rec=at(a,b)[w].v[side];
            assert(at(a,b)[w].v[1].v>=0);
            std::cout << W << ' ' << side << ' ' << rec.v << ' ';
            while(a || b){
                // Export the steps in descending order. The reader reverses them.
                const Bound z=at(a,b)[w].v[side];
                assert(z.a || z.b);
                std::cout << z.a << ',' << z.b;
                w -= z.a*(2*b-z.b);
                a -= z.a;
                b -= z.b;
                if(a || b)std::cout << '/';
            }
            assert(w==0);
            std::cout << '\n';
        }
    }
}
