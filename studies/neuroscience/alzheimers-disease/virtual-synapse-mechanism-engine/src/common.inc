// Scalar laws used by both time scales. All exponent arguments are dimensionless.
double sq(double x){return x*x;}
double hill(double x,double k){return x/(k+x);}
double hill2(double x,double k){return sq(x)/(sq(x)+sq(k));}
double gate(double x){return 1.0/(1.0+exp(-fmax(-60.0,fmin(60.0,x))));}
double unit(double x){return fmax(0.0,fmin(1.0,x));}
double approach(double value,double target,double speed){return value+(target-value)*(-expm1(-speed));}
double saturate(double x,double floorV,double ceiling){return fmax(floorV,fmin(ceiling,x));}
double vtrap(double u){return fabs(u)<1.e-7?1.0+0.5*u:u/(-expm1(-u));}
double area(double vol){return pow(36.0*PI*vol*vol,1.0/3.0);}
double conduct(double r,double length,double rho){return 1000.0*PI*r*r/(length*rho);}
double perm(double r,double length,double diff,double vol){return diff*PI*r*r/(length*vol);}
double alignFactor(double dist){return exp(-0.5*sq(dist/0.115));}
double magnesium(double v){return 1.0/(1.0+exp(-0.062*v)/3.57);}
double pumpATP(double a){return hill(fmax(a,0.0),0.21);}
double flippase(double a,double mix){return mix*hill(a,.20)+(1.0-mix)*hill(a,1.44);}
double oxRate(double mgADP,double capacity,double psi,double ros){
    // Local net synthesis in mM per second. The mitochondrial contribution
    // represents supply from the parent segment and the spine apparatus.
    return (0.18+0.85*capacity*unit(psi/145.0)/(1.0+ros))*hill(fmax(0.0,mgADP),0.32);
}
double sodiumFrac(double a){return (90.0-210.0*a)/145.0;}

