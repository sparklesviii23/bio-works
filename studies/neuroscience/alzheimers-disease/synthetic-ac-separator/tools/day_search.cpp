// Branch-and-bound search over all allowed optional days. The diagonal
// splitting inequality is checked independently in the Python driver.
#include <cmath>
#include <cstdio>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <algorithm>
#include <array>
#include <cassert>
#include <vector>
#include <iostream>
#include <iomanip>
#include <chrono>
using namespace std;
constexpr int MAXD=192, M=2*MAXD, B=8;
struct System {alignas(64) double Q[M][M], r[M];};
System systems[B+1];
int times[MAXD],N;
uint64_t nodes=0, covered=0, pruned=0, stops[B+1],leaves=0;
double best, split, tolerance,largestBound=0;
int chosen[B],winner[B];
using List=std::vector<int>;
double quad(double a,double b,double c,double x,double y){
    return (c*x*x-2*b*x*y+a*y*y)/(a*c-b*b);
}
void record(double val){
    if(val>best+1e-14){
        best=val;
        copy(chosen,chosen+B,winner);
        cerr<<setprecision(14)<<"Improved "<<sqrt(val)<<" at "<<nodes<<" days";
        for(int i:winner)cerr<<' '<<times[i];
        cerr<<endl;
    }
}
// Residualize one two-channel visit. Other modalities and dates keep full covariance.
double condition(System& s,int add,const List& set,System& out){
    const int j=add*2;
    double a=s.Q[j][j],b=s.Q[j][j+1],c=s.Q[j+1][j+1],x=s.r[j],y=s.r[j+1];
    const double inv=1/(a*c-b*b);
    for(int q:set){
        for(int i=q*2;i<=q*2+1;++i){
            double u=(s.Q[j][i]*c-s.Q[j+1][i]*b)*inv;
            double v=(s.Q[j+1][i]*a-s.Q[j][i]*b)*inv;
            out.r[i]=s.r[i]-u*x-v*y;
            for(int t:set){
                int z=t*2;
                out.Q[i][z]=s.Q[i][z]-u*s.Q[j][z]-v*s.Q[j+1][z];
                ++z;
                out.Q[i][z]=s.Q[i][z]-u*s.Q[j][z]-v*s.Q[j+1][z];
            }
        }
    }
    return quad(a,b,c,x,y);
}
void finish(System& s,const List& left,double base){
    int m=left.size();
    // Count only physically admissible pairs.
    for(int t=0;t<m;t++){
        const int j=left[t]*2;
        double a=s.Q[j][j],b=s.Q[j][j+1],c=s.Q[j+1][j+1],x=s.r[j],y=s.r[j+1];
        const double inv=1/(a*c-b*b);
        double value=base+quad(a,b,c,x,y);
        double top=best-value;int pick=-1;
        for(int u=t+1;u<m;u++){
            const int ii=left[u];
            if(times[ii]-times[left[t]]<3)continue;
            ++leaves;
            int i=ii*2;
            double e=s.Q[j][i],f=s.Q[j+1][i],g=s.Q[j][i+1],h=s.Q[j+1][i+1];
            double p=(e*c-f*b)*inv,q=(f*a-e*b)*inv;
            double l=(g*c-h*b)*inv,r=(h*a-g*b)*inv;
            double score=quad(s.Q[i][i]-p*e-q*f,s.Q[i][i+1]-p*g-q*h,
                              s.Q[i+1][i+1]-l*g-r*h,s.r[i]-p*x-q*y,s.r[i+1]-l*x-r*y);
            if(score>top){top=score;pick=ii;}
        }
        if(pick>=0){chosen[6]=left[t];chosen[7]=pick;record(value+top);}
    }
}
// Pseudopolynomial dynamic program. The input dates remain sorted.
double independent(const List& left,int k,const double* g,const int* pred,int* support){
    const int n=left.size();
    double z[B+1][MAXD+1];fill(z[0],z[0]+n+1,0.);
    for(int count=1;count<=k;count++){
        z[count][0]=-1.e30;
        double m=-1.e30;
        for(int j=0;j<n;j++){
            m=max(m,z[count-1][pred[j]]+g[left[j]]);
            z[count][j+1]=m;
        }
    }
    const double result=z[k][n];
    if(result<0)return -1;
    int j=n;
    while(k>0){
        if(z[k][j]==z[k][j-1])--j;
        else{support[--k]=left[j-1];j=pred[j-1];}
    }
    return result;
}

uint64_t count_set(const List& left,int k){
    uint64_t dp[MAXD+1][B+1]={}; dp[0][0]=1;
    int j=0;
    for(int i=0;i<int(left.size());i++){
        while(times[left[j]]+3<=times[left[i]])j++;
        dp[i+1][0]=1;
        for(int z=1;z<=k;z++)dp[i+1][z]=dp[i][z]+dp[j][z-1];
    }
    return dp[left.size()][k];
}
int nsteps=32;
bool cut(System& s,const List& left,int k,double base,int& pick){
    double g[MAXD],votes[MAXD]={},vals[M]={},v[M],x[2*B];
    int ss[B],pred[MAXD];
    int n=left.size(),j=0;
    for(int i=0;i<n;++i){
        while(times[left[j]]+3<=times[left[i]])j++;
        pred[i]=j;
    }
    const double inv=1/split;
    double energy=0,limit=1.e30;
    for(int iter=0;iter<nsteps;iter++){
        for(int t:left){
            int i=t*2;
            double m=s.r[i]-vals[i],l=s.r[i+1]-vals[i+1];
            g[t]=inv*(m*m+l*l);
        }
        double mx=independent(left,k,g,pred,ss);
        if(mx<0)return true;
        limit=min(limit,base+energy+mx);
        if(limit<best+tolerance-1.e-11){
            largestBound=max(largestBound,limit);
            return true;
        }
        double cross=0;
        for(int i=0;i<k;i++){
            int t=ss[i]*2;
            votes[ss[i]]+=1.;
            for(int q=0;q<2;q++){
                double e=(s.r[t+q]-vals[t+q])*inv;
                x[2*i+q]=e;
                cross+=e*vals[t+q];
            }
        }
        // v=(K-split*I) times a sparse gradient vector.
        for(int t:left){v[2*t]=0;v[2*t+1]=0;}
        for(int i=0;i<k;i++){
            const double a=x[2*i],b=x[2*i+1];
            const double* r0=s.Q[ss[i]*2];
            const double* r1=s.Q[ss[i]*2+1];
            for(int t:left){
                int l=2*t;
                v[l]+=a*r0[l]+b*r1[l];
                v[l+1]+=a*r0[l+1]+b*r1[l+1];
            }
            v[2*ss[i]]-=split*a;
            v[2*ss[i]+1]-=split*b;
        }
        double ssenergy=0,curvature=0;
        for(int i=0;i<k;i++){
            int t=ss[i]*2;
            for(int q=0;q<2;q++){
                double dv=v[t+q]-vals[t+q];
                curvature+=inv*dv*dv;
                ssenergy+=x[2*i+q]*v[t+q];
            }
        }
        double norm=std::max(0.,energy-2*cross+ssenergy);
        if(norm<1.e-18)break;
        double step=norm/(norm+curvature);
        step*=min(.94,4./(iter+4));
        for(int t:left){
            int i=2*t;
            vals[i]+=step*(v[i]-vals[i]);
            vals[i+1]+=step*(v[i+1]-vals[i+1]);
        }
        energy=(1-step)*(1-step)*energy+2*step*(1-step)*cross+step*step*ssenergy;
    }
    pick=-1;
    double top=-1;
    for(int i=0;i<n;i++){
        int t=left[i],z=2*t;
        double val=votes[t]*quad(s.Q[z][z],s.Q[z][z+1],s.Q[z+1][z+1],s.r[z],s.r[z+1]);
        if(val>top){top=val;pick=i;}
    }
    return false;
}
uint64_t cap=20000000;
void visit(List left,int k,double base){
    System& s=systems[k];
    if(k==2){finish(s,left,base);return;}
    while(int(left.size())>=k){
        int i=-1;
        nodes++;
        if(nodes%100000==0)cerr<<"nodes "<<nodes<<" leaves "<<leaves<<" score "<<sqrt(best)<<endl;
        if(nodes>cap)return;
        if(cut(s,left,k,base,i)){stops[k]++;pruned+=count_set(left,k);return;}
        const int chosen_index=left[i];
        left.erase(left.begin()+i);
        List cand;cand.reserve(left.size());
        for(int t:left)if(abs(times[t]-times[chosen_index])>=3)cand.push_back(t);
        if(int(cand.size())>=k-1){
            chosen[B-k]=chosen_index;
            double part=condition(s,chosen_index,cand,systems[k-1]);
            visit(std::move(cand),k-1,base+part);
            if(nodes>cap)return;
        }
    }
}

int main(int argc,char** argv){
    if(argc>1)cap=strtoll(argv[1],nullptr,10);
    if(argc>2)nsteps=atoi(argv[2]);
    double base;
    cin>>N>>base>>best>>split>>tolerance;
    assert(N>=B&&N<=MAXD&&split>0);
    for(int i=0;i<B;i++)cin>>winner[i];
    List all;
    for(int i=0;i<N;i++){cin>>times[i];all.push_back(i);}
    for(int i=0;i<2*N;i++)cin>>systems[B].r[i];
    for(int i=0;i<2*N;i++)for(int j=0;j<2*N;j++)cin>>systems[B].Q[i][j];
    assert(cin.good());
    visit(all,B,base);
    covered=count_set(all,B);
    if(nodes<=cap)assert(covered==leaves+pruned);
    cout<<setprecision(16)<<best<<" "<<largestBound<<" "<<nodes<<" "<<leaves<<" "<<(nodes<=cap)<<" "<<pruned<<" "<<covered<<"\n";
    for(int i:winner)cout<<times[i]<<" ";
    cout<<"\n";
    for(int i=0;i<=B;i++)cout<<stops[i]<<" ";
    cout<<endl;
}
