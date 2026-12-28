// Local dimensionless membrane proxies. Independent implementation of the
// Mitchell-Schaeffer equations (2003). No ECG lead model or arrhythmia.
#include <vector>
#include <array>
#include <cmath>
#include <algorithm>
#include <iostream>
#include <iomanip>
#include <stdexcept>
using Vec=std::vector<double>;
struct State {Vec v,h; explicit State(int n):v(n),h(n,1){}};
int main(int argc,char**argv){
 if(argc!=7) return 2;
 int n=std::stoi(argv[1]); double dt=std::stod(argv[2]);
 std::string scheme=argv[3], family=argv[4]; double s=std::stod(argv[5]), L=std::stod(argv[6]);
 double dx=L/n, m=scheme=="mid"?0.5:1.;
 bool heat=family=="heat";
 if(scheme!="mid" && scheme!="heun")return 3;
 if(family!="D"&&family!="S"&&family!="R"&&family!="C"&&family!="equalS"&&!heat)return 3;
 if(!std::isfinite(dt)||!std::isfinite(L)||!std::isfinite(s)||n>100000||dt<1e-6)return 3;
 if(family=="S"&&s*1.35>=1)return 3;
 for(double pos:{5.,15.,25.}){
   double index=pos/dx;
   if(index<1 || index>=n || std::abs(index-std::round(index))>1.e-6)return 3;
 }
 if(dt*.1/(dx*dx)>.45 || dt<=0 || n<10 || s<0 || s>1 || L<30) return 3;
 State a(n),b(n),k(n),p(n);
 Vec edge(n+1), close(n);
 for(int i=0;i<n;i++){
   double x=(i+.5)*dx;
   a.v[i]=heat?std::cos(std::acos(-1.)*x/L):std::clamp((3.-x)/1.5,0.,1.);
   double d=family=="D"||family=="equalS"?s:family=="C"?s/2:0;
   double r=family=="R"?s:family=="C"?s/2:0;
   if(family=="S" && i*dx>=16 && i*dx<24) d=1.35*s;
   edge[i]=i?.1*(1.-d)/(dx*dx):0.;
   close[i]=150*(1.+.32*r);
 }
 auto rhs=[&](const State&u,State&f){
   for(int i=0;i<n;i++){
    double v=u.v[i],h=u.h[i];
    double flux=(i?edge[i]*(u.v[i-1]-v):0)+(i<n-1?edge[i+1]*(u.v[i+1]-v):0);
    f.v[i]=flux+(heat?0.:h*v*v*(1-v)/.3-v/6);
    f.h[i]=heat?0.:(v<.13?(1-h)/120:-h/close[i]);
   }
 };
 auto sample=[&](double x){int i=std::lround(x/dx);return (a.v[i-1]+a.v[i])/2;};
 std::array<double,3> at={-1,-1,-1},rt=at,prev;
 int steps=std::lround((heat?20.:500.)/dt);
 for(int j=0;j<steps;j++){
   for(int z=0;z<3;z++) prev[z]=sample(5+10*z);
   rhs(a,k);
   for(int i=0;i<n;i++){b.v[i]=a.v[i]+m*dt*k.v[i];b.h[i]=a.h[i]+m*dt*k.h[i];}
   rhs(b,p);
   for(int i=0;i<n;i++){
     a.v[i]+=dt*(m==.5?p.v[i]:(p.v[i]+k.v[i])/2);
     a.h[i]+=dt*(m==.5?p.h[i]:(p.h[i]+k.h[i])/2);
     if(!heat && !(a.v[i]>=-1e-8 && a.v[i]<=1.00001 && a.h[i]>=0 && a.h[i]<=1)) return 4;
   }
   for(int z=0;z<3;z++){
     double cur=sample(5+10*z);
     if(!heat && (cur>=.5)!=(prev[z]>=.5)){
       if((cur>=.5 && at[z]>=0) || (cur<.5 && (rt[z]>=0 || at[z]<0)))return 6;
       (cur>=.5?at:rt)[z]=(j+(.5-prev[z])/(cur-prev[z]))*dt;
     }
   }
 }
 std::cout<<std::setprecision(14);
 if(heat){
   double err=0,mass=0,w=std::acos(-1.)/L;
   for(int i=0;i<n;i++){mass+=a.v[i];err=std::max(err,std::abs(a.v[i]-std::cos(w*(i+.5)*dx)*std::exp(-.1*w*w*steps*dt)));}
   std::cout<<err<<" "<<mass*dx<<std::endl;return 0;
 }
 for(int z=0;z<3;z++) if(at[z]<0||rt[z]<=at[z])return 5;
 std::cout<<at[1]-at[0]<<" "<<at[2]-at[1]<<" "<<rt[2]-at[2]<<std::endl;
}
