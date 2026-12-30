// Tier 2. Integrate the same fast_rhs at fixed input, with an independent PV
// current present throughout and a gated parent current from 3 to 90 ms.
// One additional dimensionless drive entry d[DN] is the GABA weight. It
// equals d[D_pv] except where the two factors are deliberately uncoupled.
// The midpoint predictor treats the conductive neck implicitly. Compensated
// summation limits roundoff in the long current and charge accumulations.
void train_probe(double *y,double *d,double amplitude,int ticks,double *samples){
    double compensation[FN]={0}, k[FN], mid[FN];
    double dt=.05/ticks,h=dt*.5;
    double g=conduct(d[D_radius],d[D_length],d[D_rho]);
    double nh=h*g/(.01*area(d[D_volume])),nd=h*g/120.;
    for(int i=0;i<=2000*ticks;i++){
        if(i%ticks==0){
            for(int j=0;j<FN;j++){samples[(i/ticks)*FN+j]=y[j];}
        }
        if(i==2000*ticks){break;}
        d[D_pulse]=(i>=60*ticks && i<1800*ticks)?amplitude:0.;
        fast_rhs(y,d,k);
        for(int j=0;j<FN;j++){mid[j]=y[j]+h*k[j];}
        double separation=h*(k[F_vh]-k[F_vd])/(1.+nh+nd);
        mid[F_vh]-=nh*separation;
        mid[F_vd]+=nd*separation;
        fast_rhs(mid,d,k);
        for(int j=0;j<FN;j++){
            double diff=dt*k[j]-compensation[j];
            double next=y[j]+diff;
            compensation[j]=(next-y[j])-diff;
            y[j]=next;
        }
    }
}
