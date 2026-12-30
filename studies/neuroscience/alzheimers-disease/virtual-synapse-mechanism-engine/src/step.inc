// Stable branch of a two-rate recurrent population with PV feedback.
// The fast inhibitory population is also resolved in the millisecond test.
// E = 8 + extra + .52*w*E - 1.4*I. I = brake*(2 + 1.4*E).
void macro_step(double *s,const double *m,const double *u,const double *p,const double *z,int n,double dt){
    double live=0.0,weight=0.0,tonic=0.0,support=0.0;
    for(int i=0;i<n;i++){
        int b=SN*i;
        double ok=1.0-s[b+S_lost];
        weight+=s[b+S_eGain];
        tonic+=ok*s[b+S_toxin]*(.80+2.60*s[b+S_extSignal])+2.0*s[b+S_fyn]*ok;
        support+=s[b+S_pvSupport]*ok;
        live+=ok;
    }
    // Closed form for the unsaturated fixed point, with a finite rate ceiling.
    double brake=u[C_gaba]*(live>0.0?support/live:1.0);
    brake=brake+u[C_brakePV]*(1.0-brake);
    double w=fmin(weight/n,1.42);
    double ex=saturate((8.0+tonic/n-2.8*brake)/(1.0-.52*w+1.96*brake),0.0,60.0);
    double pv=brake*(2.0+1.4*ex);
    for(int i=0;i<n;i++){
        slow_contact(s,i*SN,m,i*MN,u,p,z,dt,ex,pv,brake);
    }
}
void advance_slice(double *s,const double *m,const double *u,const double *p,const double *z,int n,double dt,int ticks){
    for(int h=0;h<ticks;h++){macro_step(s,m,u,p,z,n,dt);}
}

// Extracellular turnover during a pause. Free-bath concentration in nM.
// Agent activity is dimensionless, externally clamped during the ON period.
// This is an illustrative perturbation of extracellular mass turnover.
void bath_step(double *s,const double *m,double *u,const double *p,const double *z,int n,double dt,
        double *bath,double level,double on,double agentHalfDays,double abHalfHours,double ratio){
    double decay=on>0.0?1.0:exp(-.6931471805599453*dt/(24.0*agentHalfDays));
    double drug=on>0.0?1.0:bath[0];
    double mid=drug*sqrt(decay);
    double multiplier=1.0+ratio*mid;
    double target=level/multiplier;
    double rate=.6931471805599453*multiplier/abHalfHours;
    // The bath relaxation and eliminated amount obey exact mass balance
    // for the frozen midpoint clearance rate in each time step.
    double amount=bath[1];
    double production=.6931471805599453*level*dt/abHalfHours;
    u[C_abeta]=approach(amount,target,.5*dt*rate);
    bath[1]=approach(amount,target,dt*rate);
    bath[0]=drug*decay;
    // Compensated accumulators keep tiny concentration changes visible
    // next to the much larger cumulative production and uptake.
    double pin=production-bath[4];
    double nextP=bath[2]+pin;
    bath[4]=(nextP-bath[2])-pin;
    bath[2]=nextP;
    double sink=(production+(amount-bath[1]))-bath[5];
    double nextS=bath[3]+sink;
    bath[5]=(nextS-bath[3])-sink;
    bath[3]=nextS;
    macro_step(s,m,u,p,z,n,dt);
}
void bath_block(double *s,const double *m,double *u,const double *p,const double *z,int n,double dt,
        double *bath,double level,double on,double agentHalfDays,double abHalfHours,double ratio,int ticks){
    for(int k=0;k<ticks;k++){
        bath_step(s,m,u,p,z,n,dt,bath,level,on,agentHalfDays,abHalfHours,ratio);
    }
}
