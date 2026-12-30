// Between bursts. Time h for remodeling, ATP flux mM/s, electrical rate Hz.
// State vector s is a flat array of contacts. b points to its current row.
double linkAt(const double *z,int k,double g){
    // Table from seven 60 ms current integrations at fixed uptake.
    double u=saturate((g-.10)/.15,0.0,6.0);
    int left=floor(fmin(5.0,u));
    return z[left*LN+k]+(u-left)*(z[(left+1)*LN+k]-z[left*LN+k]);
}
double transfer(double a,double b,double ka,double kb,double dt){
    // Exact reversible a -> b transfer for frozen nonnegative per-hour rates.
    double h=ka+kb;
    return h>0.0?(a*ka-b*kb)/h*(-expm1(-h*dt)):0.0;
}
double fuelRoot(double shaft,double K,double make,double na,double ca,double act,double flip,double mix,double initial){
    // Strictly decreasing net. The bracket [0,3] is the adenylate pool.
    double lo=0.0,hi=3.0,a=saturate(initial,0.0,3.0);
    for(int iter=0;iter<60;iter++){
        double f=K*(shaft-a)+make*hill(3.0-a,.32)-na*pumpATP(a)-ca*hill(a,.32)
              -act*hill(a,.15)-flip*flippase(a,mix);
        if(fabs(f)<2.e-12){return a;}
        if(f<0.0){hi=a;}else{lo=a;}
        double mag=K+make*.32/sq(3.32-a)+na*.21/sq(.21+a)+ca*.32/sq(.32+a)
                   +act*.15/sq(.15+a)+flip*(mix*.2/sq(.2+a)+(1.0-mix)*1.44/sq(1.44+a));
        double t=a+f/mag;
        a=(t>lo && t<hi)?t:.5*(lo+hi);
    }
    return a;
}
void slow_contact(double *s,int b,const double *m,int j,const double *u,const double *p,const double *z,double dt,double exc,double inh,double brake){
    double t=s[b+S_time];
    s[b+S_time]=t+dt;
    s[b+S_eRate]=exc;
    s[b+S_iRate]=inh;
    if(s[b+S_lost]>0.5){return;}
    double vol=m[j+M_volume],r=m[j+M_radius],len=m[j+M_length];
    double load=u[C_abeta]*(1.0-u[C_clearance]);
    double target=hill(load,p[P_kd]);
    // Free-bath stimulus. Effective on/off kinetics, no explicit drug model.
    double occ=approach(s[b+S_occ],target,dt*24.0*(1.0+load/p[P_kd]));
    double tox=unit(occ*u[C_packing]);
    double tauD=s[b+S_tauD];
    double fyn=tauD*(1.0-u[C_uncouple]);
    double direct=1.0-.28*occ;
    double glia=approach(s[b+S_glia],saturate(u[C_uptake]*(1.0-.82*tox),.10,1.0),dt/1.5);
    double receptor=direct*s[b+S_syn]/.60;
    double shear=p[P_shear]*.10*tox;
    double align=alignFactor(m[j+M_align]+shear)/alignFactor(.035);
    double gA=receptor*align;
    double gN=align*s[b+S_psd]*(1.0-.26*tox);
    double gX=(1.0-u[C_blockX])*(1.0+p[P_tauGain]*fyn);
    double caN=linkAt(z,L_caN,glia)*gN,caX=linkAt(z,L_caX,glia)*gX;
    double xratio=caX/fmax(1.e-8,z[6*LN+L_caN]);
    // Average release rate is below the burst peak rate. Stimulus duty is
    // exposed separately so a test burst need not be sustained continuously.
    double rel=.11*exc*u[C_baselineStimulation]+u[C_induce]*u[C_duty];
    double poreG=p[P_poreG]*tox*area(vol);
    double qNa=linkAt(z,L_naA,glia)*gA+linkAt(z,L_naN,glia)*gN+linkAt(z,L_naX,glia)*gX;
    double caLeak=.03*poreG*185.0*UNIT_Q*.5*1000.0;
    double caFlux=(caN+caX)*rel+exc*z[6*LN+L_caV]+caLeak;
    double naFlux=UNIT_Q*(rel*qNa+1000.0*poreG*.52*120.0);
    // Convert uM um^3/s to mM/s. Model demand includes ion restoration
    // and basal exchange. The glial uptake cost belongs to a different cell.
    double na=.22+naFlux/(3000.0*vol);
    double ca=.12+caFlux/(1000.0*vol);
    double act=.11+.10*(1.0-s[b+S_actin])+.04*s[b+S_kinase];
    // 250,000 accessible PS per um^2 and one ATP per returned lipid are
    // declared hypotheses. Convert molecules per hour into mM per second.
    double lipid=.54*250000.0*area(vol)*s[b+S_outer]*p[P_flip]*(1.0+3.0*u[C_boostFlip])/(3600.0*PARTICLES*vol);
    double pit=s[b+S_pore],ros=s[b+S_ros];
    double reserve=u[C_reserve]*m[j+M_capacity];
    double support=reserve*s[b+S_mito]*(1.0+2.5*u[C_energy]+p[P_tether]*tox);
    double make=.18+.85*support*unit(s[b+S_psi]/145.0)/(1.0+ros);
    double diff=p[P_diff]/(1.0+8.0*p[P_valve]*tox);
    double K=perm(r,len,diff,vol);
    // Optional energy-consuming recognition cycle. At most 100 catalytic
    // sites per reference contact, one ATP per forward transition.
    double costQ=p[P_proof]*100.0*s[b+S_comp]*(1.0-s[b+S_checkpoint])/(24.0*3600.0*vol*PARTICLES);
    double a=fuelRoot(u[C_shaft],K,make,na+costQ,ca,act,lipid,p[P_isoformA],s[b+S_atp]);
    double pump=pumpATP(a),flip=flippase(a,p[P_isoformA]);
    double adp=3.0-a,pc=10.0*a/(3.0+a);
    s[b+S_atp]=a;
    s[b+S_adp]=adp;
    s[b+S_pcr]=pc;
    s[b+S_cr]=5.0-pc;
    s[b+S_ATPmade]=make*hill(adp,.32);
    s[b+S_ATPneck]=K*(u[C_shaft]-a);
    s[b+S_ATPna]=na*pump;
    s[b+S_ATPca]=ca*hill(a,.32);
    s[b+S_ATPact]=act*hill(a,.15);
    s[b+S_ATPlipid]=lipid*flip;
    s[b+S_ATPproof]=costQ*pump;
    s[b+S_ATPdemand]=s[b+S_ATPna]+s[b+S_ATPca]+s[b+S_ATPact]+s[b+S_ATPlipid]+s[b+S_ATPproof];
    s[b+S_balance]=s[b+S_ATPmade]+s[b+S_ATPneck]-s[b+S_ATPdemand];
    s[b+S_exchangeRate]=K;
    // Cycle-mean calcium is influx times a buffered clearance time. The
    // 18 ms bulk residence is checked against an isolated dendritic spike.
    double home=0.07+.018*caFlux/(21.0*vol)*pumpATP(2.0)/fmax(.06,pump);
    double hot=home+.00018*(caFlux+u[C_induce]*caN)/(12.0*.015*vol);
    double overload=hill2(fmax(home-.115,0.0),.24);
    double scarcity=unit(1.0-pump/pumpATP(2.0));
    double stress=unit(p[P_bioGain]*(.34*tox+.33*overload+.33*fyn+.27*scarcity+.21*ros));
    double prone=gate((hot-.85)/.115+1.6*ros+1.0*pit);
    double pore=approach(pit,prone,dt/.12);
    double capacity=unit(1.0-.65*tauD+.4*u[C_energy]);
    double mito=approach(s[b+S_mito],capacity,dt/24.0);
    double psi=approach(s[b+S_psi],145.0*(1.0-.78*pore)*(.56+.44*mito),dt/.20);
    ros=approach(ros,unit(.01+.29*overload+.39*pore+.23*tox),dt/.7);
    // Detached tau and dendritic redistribution. Two exact reversible
    // transfers preserve the available tau, including the zero-tau case.
    double tb=s[b+S_tauBound],tp=s[b+S_tauP],td=tauD;
    double gsk=tox*(1.0+.45*overload),cdk=.55*tox+.3*overload;
    double pp2a=1.0/(1.0+1.5*tox);
    double phosphorylate=transfer(tb,tp,(gsk+cdk+.6*tox*fyn)/p[P_tauHours],pp2a/p[P_tauHours],dt);
    tb-=phosphorylate;
    tp+=phosphorylate;
    double relocate=transfer(tp,td,(.4+1.8*tox)/p[P_tauHours],.78/p[P_tauHours],dt);
    td+=relocate;
    tp-=relocate;
    // A rapid burst above the slower activity background can engage CaMKII.
    // Lower peaks recruit calcineurin. Neither train carries an outcome label.
    double peak=.018*u[C_induce]*caN/(21.0*vol);
    double kinaseTarget=hill2(sq(peak),sq(.23))/(1.0+10.0*tox+2.6*stress);
    double canTarget=unit(1.1*hill2(peak,.028)*(1.0-hill2(peak,.16))+.94*stress);
    double kinase=approach(s[b+S_kinase],kinaseTarget,dt*60.0);
    double phosphatase=approach(s[b+S_phosphatase],canTarget,dt*38.0);
    double rise=14.0*kinase;
    double fall=3.0*phosphatase*hill(u[C_induce],.25)+.38*stress;
    double plastic=approach(s[b+S_plasticity],(rise-fall)/(rise+fall+.17),dt*(rise+fall+.17));
    // Cofilin-associated actin loss and a bounded condensate fraction.
    // The sigmoid is an effective phase boundary, without molecular detail.
    double actin=s[b+S_actin],monomer=s[b+S_monomer];
    double turnover=transfer(monomer,actin,.125*hill(a,.25),.25*sq(stress),dt);
    monomer-=turnover;
    actin+=turnover;
    double psd=s[b+S_psd],freePool=s[b+S_scaffold];
    double phase=gate((m[j+M_crowding]+.29*actin+.18*kinase-.66*stress-.78)/.068);
    double exchange=transfer(freePool,psd,phase/38.0,(1.0-phase)/16.0,dt);
    freePool-=exchange;
    psd+=exchange;
    // AMPARs move synaptic <-> surface reserve <-> endosomal.
    double syn=s[b+S_syn],extra=s[b+S_extra],endo=s[b+S_endo];
    double capture=2.4*psd*actin*exp(1.35*plastic);
    double release=1.0+1.75*phosphatase;
    double exo=1.6*hill(a,.30)/hill(2.0,.30)*(1.0+2.0*kinase);
    double endocytosis=.96+3.1*phosphatase;
    double move=transfer(syn,extra,release,capture,.5*dt);
    syn-=move;
    extra+=move;
    double internal=transfer(extra,endo,endocytosis,exo,dt);
    extra-=internal;
    endo+=internal;
    move=transfer(syn,extra,release,capture,.5*dt);
    syn-=move;
    extra+=move;
    // ANO3/IP3R coupling is provisional. The model also includes an
    // independent calcium-sensitive contribution and a basal exchange.
    double ip3=hot*(1.0+.45*tox+.65*fyn);
    double active=hill2(fmax(0.0,ip3-.10),.41);
    double switchOn=hill2(sq(fmax(0.0,ip3-.10)),sq(.41));
    // Conditional curvature sensor. For a cylindrical neck with r in um,
    // a 100 nm^2 patch and bending modulus 20 kBT give 1000/r_nm^2.
    double bend=1000.0/sq(1000.0*r);
    double curvature=exp(p[P_transducer]*tox*bend);
    double ano3=(1.0-u[C_blockScr])*.185*((1.0-p[P_coop])*active+p[P_coop]*switchOn);
    double scramble=p[P_scramble]*(.0017+ano3+.023*hill(hot,1.1))*curvature;
    double inward=.54*p[P_flip]*(1.0+3.0*u[C_boostFlip])*flip;
    double inner=s[b+S_inner],outer=s[b+S_outer];
    double moved=transfer(inner,outer,scramble,scramble+inward,dt);
    inner-=moved;
    outer+=moved;
    // Local C1q/C3 tag interacting with PS and the CD47/SIRP brake.
    // CR3 and TREM2 weights are model hypotheses. A signed progression
    // speed integrates against a reflecting zero and an absorbing endpoint.
    double tag=hill2(outer,.115);
    double comp=approach(s[b+S_comp],tag,dt/p[P_tagHours]);
    double shield=p[P_shield]*m[j+M_defense]*(.52+.48*actin);
    double oldQ=s[b+S_checkpoint];
    double checkpoint=oldQ+transfer(1.0-oldQ,oldQ,s[b+S_comp]*pump/24.0,(1.0-s[b+S_comp])/24.0,dt);
    double complement=(1.0-p[P_proof])*comp+p[P_proof]*checkpoint;
    double pro=(.74*complement+.26*hill(outer,.18))*hill(outer,.085);
    double drive=pro*(1.0-u[C_immune])-shield;
    double prog=s[b+S_progress]+dt*drive/p[P_eatHours];
    if(prog>=1.0){
        s[b+S_lost]=1.0;
        s[b+S_death]=t+p[P_eatHours]*(1.0-s[b+S_progress])/drive;
    }
    double intact=1.0-s[b+S_lost];
    double pvVulnerable=unit(p[P_pvLoss]*(.22*tox+.92*td+.28*scarcity));
    double pv=approach(s[b+S_pvSupport],1.0-pvVulnerable,dt/9.0);
    s[b+S_occ]=occ;
    s[b+S_direct]=direct;
    s[b+S_glia]=glia;
    s[b+S_tauBound]=tb;
    s[b+S_tauP]=tp;
    s[b+S_tauD]=td;
    s[b+S_kinase]=kinase;
    s[b+S_phosphatase]=phosphatase;
    s[b+S_plasticity]=plastic;
    s[b+S_syn]=syn;
    s[b+S_extra]=extra;
    s[b+S_endo]=endo;
    s[b+S_inner]=inner;
    s[b+S_outer]=outer;
    s[b+S_actin]=actin;
    s[b+S_monomer]=monomer;
    s[b+S_psd]=psd;
    s[b+S_scaffold]=freePool;
    s[b+S_mito]=mito;
    s[b+S_psi]=psi;
    s[b+S_pore]=pore;
    s[b+S_ros]=ros;
    s[b+S_comp]=comp;
    s[b+S_shield]=shield;
    s[b+S_progress]=unit(prog);
    s[b+S_checkpoint]=checkpoint;
    s[b+S_pvSupport]=pv;
    s[b+S_ca]=home;
    s[b+S_hot]=hot;
    s[b+S_eGain]=intact*direct*syn/.60*align;
    s[b+S_inhibitory]=brake;
    s[b+S_release]=intact*rel;
    s[b+S_synSignal]=intact*caN/z[6*LN+L_caN];
    s[b+S_extSignal]=intact*xratio;
    s[b+S_toxin]=tox;
    s[b+S_fyn]=fyn;
    s[b+S_pump]=pump;
    s[b+S_flipDrive]=flip;
    s[b+S_scramble]=scramble;
    s[b+S_flipRate]=inward;
    s[b+S_stress]=stress;
    s[b+S_drive]=drive;
    s[b+S_alignment]=align;
    s[b+S_viability]=intact*syn/.60*direct*align*linkAt(z,L_probe,glia)/z[6*LN+L_probe];
    s[b+S_locked]=intact;
}
