// Tier 2. Streaming pulse-train challenge of fast_rhs with slow drives frozen.
// Time in ms. Fixed step with a linearly implicit neck in the midpoint predictor.
// Every release increments the cleft contents. No gate or reservoir is reset.
static void acct_add(double *x,double *c,double dx){
    double part=dx-*c, sum=*x+part;
    *c=(sum-*x)-part;
    *x=sum;
}

// Independently audit discrete inventories, including the externally delivered
// glutamate. All entries use the same physical units as src.fast.invariants.
static void ledger_periodic(const double *y,double vol,double released,double *z){
    z[0]=.01*area(vol)*y[F_vh]+y[F_qhead]+y[F_qneck];
    z[1]=120.*y[F_vd]+y[F_qdend]-y[F_qneck];
    z[2]=45.*y[F_vp]+y[F_qpv];
    z[3]=z[0]+z[1]+z[2];
    z[4]=y[F_qhead]+(y[F_naNet]+y[F_kNet]-y[F_clNet]+y[F_hNet]-2.*y[F_caBath])/UNIT_Q;
    z[5]=vol*(.18*y[F_nano]+20.685*y[F_bulk]+.18*y[F_er]+.15*y[F_mam]+9.*y[F_matrix])
         +y[F_caBath]+y[F_caShaft];
    z[6]=1000.*vol*y[F_na]-y[F_naNet]-y[F_naNeck];
    z[7]=y[F_glu]+y[F_ann]+y[F_cleared]-released;
    z[8]=y[F_astroNa]-3.*y[F_astroHydro];
    z[9]=y[F_atp]+y[F_adp];
    z[10]=y[F_pcr]+y[F_cr];
    z[11]=y[F_pcr]+y[F_ck];
    z[12]=y[F_atp]+y[F_hydro]-y[F_synth]-y[F_exchange]-y[F_ck];
}

// Four quarter summaries. The second is the last half of the short run,
// and the last two are the last half of the long run. No raw trajectory.
int replay_current(double *y,double *d,double step,int nt,int ap,int packet,int offset,
            int width,double command,double quantum,double mix,double *parts,double *errors){
    if(nt<=0 || nt%4!=0 || ap<=width || packet<=0 || offset<0)return -1;
    double corr[FN]={0}, k[FN], mid[FN], ref[13], now[13], vol=d[D_volume];
    double h=.5*step,g=conduct(d[D_radius],d[D_length],d[D_rho]);
    double nh=h*g/(.01*area(vol)),nd=h*g/120.;
    ledger_periodic(y,vol,0.,ref);
    int pulse_tick=0, release_tick=offset, delivered=0;
    for(int q=0;q<4;q++){
        double *part=parts+20*q;
        double sums[9]={0}, comps[9]={0};
        double ebb=y[F_hydro], rise=y[F_synth], supplied=y[F_exchange];
        double atp=y[F_atp], pcr=y[F_pcr], ck=y[F_ck];
        part[9]=part[10]=atp;
        for(int it=0;it<nt/4;it++){
            if(!release_tick){
                acct_add(&y[F_glu],&corr[F_glu],quantum);
                delivered++;
                part[11]+=1.;
                release_tick=packet;
            }
            release_tick--;
            if(!pulse_tick)part[12]+=1.;
            d[D_pulse]=(pulse_tick<width)?command:0.;
            if(++pulse_tick==ap)pulse_tick=0;
            fast_rhs(y,d,k);
            for(int j=0;j<FN;j++)mid[j]=y[j]+h*k[j];
            double sep=h*(k[F_vh]-k[F_vd])/(1.+nh+nd);
            mid[F_vh]-=nh*sep;
            mid[F_vd]+=nd*sep;
            fast_rhs(mid,d,k);
            double prev=y[F_vd],a=mid[F_atp];
            for(int j=0;j<FN;j++){
                acct_add(y+j,corr+j,step*k[j]);
                if(!isfinite(y[j]))return -2;
            }
            if(prev<0. && y[F_vd]>=0.)part[13]+=1.;
            part[9]=fmin(part[9],y[F_atp]);
            part[10]=fmax(part[10],y[F_atp]);
            // Positive inventories and gates are checked after every step.
            for(int j=F_md;j<=F_excite;j++){
                if(y[j]<-1.e-11 || y[j]>1.+1.e-11)return -3;
            }
            for(int j=F_glu;j<=F_ros;j++)if(y[j]<-1.e-11)return -4;
            double samples[9]={a,pumpATP(a),flippase(a,mix),mid[F_bulk],mid[F_na],
                    mid[F_psi],mid[F_ros],mid[F_er],mid[F_matrix]};
            for(int j=0;j<9;j++)acct_add(sums+j,comps+j,samples[j]);
            ledger_periodic(y,vol,quantum*delivered,now);
            for(int j=0;j<13;j++){
                double v=fabs(now[j]-ref[j]);
                if(v>errors[j])errors[j]=v;
            }
        }
        for(int j=0;j<9;j++)part[j]=sums[j]/(nt/4);
        part[14]=y[F_hydro]-ebb;
        part[15]=y[F_synth]-rise;
        part[16]=y[F_exchange]-supplied;
        part[17]=y[F_ck]-ck;
        part[18]=y[F_atp]-atp;
        part[19]=y[F_pcr]-pcr;
    }
    return 0;
}
