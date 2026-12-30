// Auxiliary native audit. Replay one contact's unconstrained signed
// increments with z initialized to zero. If this path hits the barrier,
// every larger initial z would be absorbed as well.
void sequence_limit(double *s,const double *m,const double *p,const double *z,
           const double *first,const double *second,const double *wash,double *res,
           double dt,int n1,int n2,int n3){
    s[S_progress]=0.0;
    double sum=0.0,minS=0.0,maxS=0.0,draw=0.0;
    for(int stage=0;stage<3;stage++){
        const double *u=stage==0?first:(stage==1?second:wash);
        int nt=stage==0?n1:(stage==1?n2:n3);
        double local=0.0,peak=0.0,nadir=0.0;
        for(int i=0;i<nt;i++){
            macro_step(s,m,u,p,z,1,dt);
            double flow=s[S_drive]*dt/p[P_eatHours];
            sum+=flow;
            local+=flow;
            peak=fmax(peak,local);
            nadir=fmin(nadir,local);
            minS=fmin(minS,sum);
            maxS=fmax(maxS,sum);
            draw=fmax(draw,sum-minS);
            if(s[S_lost]>0.5){res[0]=1.0;return;}
        }
        res[1+3*stage]=local;
        res[2+3*stage]=peak;
        res[3+3*stage]=nadir;
    }
    res[10]=sum;
    res[11]=minS;
    res[12]=maxS;
    res[13]=draw;
}
