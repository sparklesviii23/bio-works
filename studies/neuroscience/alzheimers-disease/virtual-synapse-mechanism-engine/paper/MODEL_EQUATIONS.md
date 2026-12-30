# Complete model equations and numerical conventions

This technical supplement belongs to the [manuscript](MANUSCRIPT.md). **Tier 1** denotes the conservation identities and established physical quantities. **Tier 2** denotes all numerical parameterizations, mappings and simulated states. The expressions below come from the same scalar functions used by the compiled solver. The [state dictionary](MANUSCRIPT.md#state-and-input-dictionary) gives units and initial values. [Source anchors](PHYSICAL_SOURCES.md) distinguish measured scales from model choices.

## How to read the equations

The code blocks are the complete contact model in execution order. Array indices use a prefix and a descriptive field. `F` contains fast states, `D` the drive for a fast event, `S` the slow states and their diagnostics, `M` morphology, `C` interventions, `P` parameters and `L` electrical event integrals. `b` and `j` are row offsets. `SN`, `MN` and `LN` are row lengths. A numerical constant that is added to a state or used as its half-response has that state’s unit. Ratios inside logarithms, exponentials and powers in gate arguments are dimensionless. Factors of a dimensional product carry the unit of the left side divided by those of the displayed factors.

| Family | Units and signs |
|---|---|
| Geometry | Radius, length and alignment in µm. Area in µm² and volume in µm³. Resistivity in Ω m. Neck conductance in nS. Diffusivity in µm²/s. Exchange rate in s⁻¹. |
| Electrical | Absolute potential and reversal in mV. Outward positive currents in pA, conductance in nS, density in nS/µm², capacitance in pF and charge in fC. A command in pA/pF is multiplied by compartment capacitance. |
| Fast rates | Derivatives per ms. Voltage gates use mV arguments with mV slopes. Rate constants in ms⁻¹ and time constants in ms. The Hodgkin–Huxley conductance coefficients inside the parent and PV capacitance multipliers have unit nS/pF. |
| Calcium and transmitter | Concentration in µM. Integrated amount in µM µm³. Flux in µM µm³/ms. Amount divided by an effective buffered volume gives free concentration. Concentration gates use the concentration unit in their denominator. |
| Fast metabolism | ATP, ADP, PCr, creatine and sodium in mM. Flux in mM/ms after conversion. Creatine kinase’s bilinear coefficient is in mM⁻¹ ms⁻¹. Polarization in mV, oxidant state dimensionless. |
| Event table | Positive inward charge integrals in fC or net charge according to the displayed sign. Calcium uptake in µM µm³ per test. Bulk excess integral in µM ms. Relative ratios dimensionless. |
| Slow rates | The remodeling step is in hours. Transfer rates in h⁻¹, residence times in h, circuit rates in Hz and duty ratios dimensionless. Event charge times events/s gives fC/s. Calcium flux times a residence in seconds gives µM µm³. |
| Slow fuel ledger | Gross ATP terms in mM/s. The exchange term is positive for supply from the shaft. The steady equality holds at each update with frozen drivers. It is not a time integral of stored high-energy bonds between steps. |
| Molecular scores | Occupancy, signaling, binding fractions, normalized readouts, tag and removal progress are dimensionless. Time of absorption is in h. The lipid and receptor pools are fractions of fixed, separate totals. |
| Soluble bath | Aβ in nM, activity dimensionless, clearance rate in h⁻¹ and production in nM/h. Agent half-time uses days and is multiplied by 24 h/day. Integrals in the fixed volume are reported as nM equivalents. |

`UNIT_Q` = 10.3642696563 µM µm³ per fC of monovalent charge. Divalent flux uses half this factor. `PARTICLES` = 602214.08 molecules per mM µm³. The conversion from concentration to amounts uses the local compartment volume. The buffer multipliers in the calcium equations are effective capacities. They should not be read as nonoverlapping geometric fractions.

## Numerical integration and cross-scale projection

The [fast driver](../src/fast.py) splits integration at pulse discontinuities. The event calculation uses one packet at time zero with material in the cleft. Pulse and no-pulse conditions use identical initial states. Seven uptake factors run from 0.10 to 1 in steps of 0.15. Each row is an unforced dendritic release. An additional current-evoked, no-release trial supplies the shared isolated-spike calcium term. The response table is regenerated in memory. `linkAt` interpolates each integral linearly. Changes in alignment, receptor abundance, phosphorylation and extrasynaptic sensitivity rescale these integrals for the averaged map. This approximation neglects nonlinear event overlap and some voltage feedback. Direct post hoc challenges return to the resolved differential equations.

For each slow step, the model computes population rates from the previous snapshot, then updates each contact. A transfer uses the exact solution for a two-pool reversible exchange at frozen rates. The synaptic surface step is split around internalization. The ordering across different blocks is a splitting approximation. The ATP balance uses bracketed Newton steps. The absorbing test uses the end-of-step drive and linear interpolation within the first crossing step. Following absorption, the glial and chemical coordinates are archived. The population rates and clock continue.

The standalone display uses the same scalar functions, the stored seven-row response table and a separate electrical integrator. It uses a linearly implicit midpoint predictor for neck exchange, followed by a full midpoint derivative. That correction enters head and parent with opposite capacitive charge. It solves a 20 ms magnified probe as the slow state changes. The scientific six-readout protocol uses the longer adaptive solve.

### Scaffold sensitivity variant

The alternate challenge changes the threshold, stress coefficient and two exchange times in the phase and exchange assignments. Precisely, the phase numerator becomes `crowding + 0.29 actin + 0.18 kinase − κ stress − θ`. Both exchange time constants are multiplied by $l$. The selected variant uses $\theta=0.94$, $l=5.0$ and $\kappa=2.0$. Parameter $T_\tau$ becomes 18.0 h. [Variant implementation](../src/structural_challenge.py) and [state replacement](../src/memory.py) give the full challenge.

## Executable equations

### Constitutive functions

```c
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

```

### Electrical and chemical derivatives

```c
// Millisecond model. y is a resolved head, its parent dendrite and a PV cell.
// g are nS, voltage mV, current pA with outward positive, elapsed time ms.
// Calcium fluxes use micromolar cubic micrometres per millisecond.
void fast_rhs(const double *y,const double *d,double *dy){
    double vh=y[F_vh],vd=y[F_vd],vp=y[F_vp];
    double vol=d[D_volume],surf=area(vol),cap=0.01*surf;
    double leak=0.004*surf*(vh+68.0);
    double neck=conduct(d[D_radius],d[D_length],d[D_rho])*(vh-vd);
    double mg=magnesium(vh),alignment=alignFactor(d[D_align]);
    double ga=0.40*alignment*d[D_receptor]*y[F_opA];
    double gn=0.065*alignment*mg*y[F_opN]*d[D_psd];
    double gx=0.080*mg*y[F_opX]*d[D_sensitization];
    double gca=0.0028*surf*sq(gate((vh+24.0)/6.0));
    double gp=d[D_pore]*d[D_load]*surf;
    // Open reservoirs hold Na, K, Ca and Cl potentials fixed.
    double gna=ga*sodiumFrac(0.0)+(gn+gx)*sodiumFrac(0.038)+gp*0.52;
    double gk=ga+(gn+gx)*0.962+gp*0.97-gna;
    double ina=gna*(vh-55.0),ik=gk*(vh+90.0);
    double iN=.038*gn*(vh-120.0),iX=.038*gx*(vh-120.0);
    double iV=gca*(vh-120.0),iP=.030*gp*(vh-120.0);
    double caIn=-(iN+iX+iV+iP)*UNIT_Q/2.0;
    double atp=y[F_atp],adp=y[F_adp];
    double c=y[F_bulk],z=y[F_nano],er=y[F_er],j=y[F_mam],mit=y[F_matrix];
    double pump=pumpATP(atp);
    // NCX brings 3 Na inward per Ca exported. PMCA exchanges one Ca with
    // two protons as a declared electroneutral approximation.
    double caNCX=0.062*surf*hill(c,0.65);
    double pmca=0.098*surf*hill(c,0.23)*pump;
    double nka=0.028*surf*pump*hill2(y[F_na],12.0);
    double ncx=-caNCX/UNIT_Q;
    double basal=surf*(0.062*hill(.07,.65)+0.098*hill(.07,.23)*pumpATP(2.0));
    double head=leak+ina+ik+iN+iX+iV+iP+ncx+nka-2.0*basal/UNIT_Q;
    dy[F_vh]=-(head+neck)/cap;
    dy[F_qhead]=head;
    dy[F_qneck]=neck;
    dy[F_qNaA]=-ga*sodiumFrac(0.0)*(vh-55.0);
    dy[F_qNaN]=-gn*sodiumFrac(.038)*(vh-55.0);
    dy[F_qNaX]=-gx*sodiumFrac(.038)*(vh-55.0);
    dy[F_qAMPA]=-ga*vh;
    dy[F_qNMDA]=-gn*vh;
    dy[F_qExtra]=-gx*vh;
    dy[F_qPore]=-gp*(vh-(.52*55.0-.45*90.0+.03*120.0));
    dy[F_qVGCC]=-iV;
    dy[F_caNMDA]=-iN*UNIT_Q/2.0;
    dy[F_caExtra]=-iX*UNIT_Q/2.0;
    dy[F_caVGCC]=-iV*UNIT_Q/2.0;
    dy[F_caPore]=-iP*UNIT_Q/2.0;
    double naNet=-(ina+3.0*nka)*UNIT_Q+3.0*caNCX;
    double naNeck=perm(d[D_radius],d[D_length],300.0,vol)*vol*(12.0-y[F_na]);
    dy[F_naNet]=naNet;
    dy[F_naNeck]=naNeck;
    dy[F_na]=(naNet+naNeck)/(1000.0*vol);
    dy[F_kNet]=-(ik-2.0*nka)*UNIT_Q;
    dy[F_clNet]=leak*UNIT_Q;
    dy[F_hNet]=2.0*pmca;
    // Chemical neck diffusion with counterions is separate from qneck.
    double vN=vol*0.015*12.0,vB=vol*0.985*21.0;
    double vE=vol*0.030*6.0,vJ=vol*0.015*10.0,vM=vol*0.075*120.0;
    double nb=(z-c)*vN/0.18;
    double caNeck=perm(d[D_radius],d[D_length],350.0,vol)*vol*(.07-c)/1000.0;
    double serca=0.15*vol*hill2(c,.25)*pump;
    double ryr=0.00006*vol*hill2(c,1.20)*(er-c);
    double ip=0.000065*vol*(.63+d[D_ip3]*hill2(c,.35))*(er-j);
    double jump=(j-c)*vJ/.16;
    double mcu=0.038*vol*hill2(j,1.4)*unit(y[F_psi]/145.0);
    double pt=gate((mit-1.6)/.13+3.0*y[F_ros]);
    double mexit=vol*(.0007+pt*.50)*(mit-c);
    double influx=caIn+basal-caNCX-pmca;
    dy[F_nano]=(caIn-nb)/vN;
    dy[F_bulk]=(nb+basal+caNeck-pmca-caNCX-serca+ryr+jump+mexit)/vB;
    dy[F_er]=(serca-ryr-ip)/vE;
    dy[F_mam]=(ip-jump-mcu)/vJ;
    dy[F_matrix]=(mcu-mexit)/vM;
    dy[F_caBath]=-influx;
    dy[F_caShaft]=-caNeck;
    dy[F_psi]=(145.0*d[D_mitochondria]-y[F_psi])/120.0-pt*y[F_psi]/2.0-6.0*mcu;
    dy[F_ros]=(.02+.7*hill2(mit,.65)+1.2*pt-y[F_ros])/60.0;
    // Energy in mM/ms. One ATP per three Na extruded, per PMCA Ca,
    // or per two SERCA Ca. Reversible CK and ATP/ADP counterdiffusion.
    double supply=oxRate(adp,d[D_mitochondria],y[F_psi],y[F_ros])/1000.0;
    double cost=(nka*UNIT_Q+pmca+.5*serca)/(1000.0*vol)+(d[D_actinCost]+d[D_flipCost])/1000.0;
    double source=perm(d[D_radius],d[D_length],d[D_diff],vol)*(d[D_shaft]-atp)/1000.0;
    double buffer=.002*(y[F_pcr]*adp-2.0*atp*y[F_cr]);
    dy[F_atp]=supply+source+buffer-cost;
    dy[F_adp]=-dy[F_atp];
    dy[F_pcr]=-buffer;
    dy[F_cr]=buffer;
    dy[F_hydro]=cost;
    dy[F_synth]=supply;
    dy[F_exchange]=source;
    dy[F_ck]=buffer;
    // Cleft -> annulus -> transporter reservoir, all in uM um^3/ms.
    double cl=y[F_glu]/d[D_cleft],ann=y[F_ann]/d[D_annulus];
    double out=6.0*d[D_cleft]*(cl-ann);
    double transporter=d[D_glia]*1.35*hill(ann,32.0);
    double uptake=transporter+.040*y[F_ann];
    dy[F_astroHydro]=transporter;
    dy[F_astroNa]=3.0*transporter;
    dy[F_glu]=-out;
    dy[F_ann]=out-uptake;
    dy[F_cleared]=uptake;
    dy[F_opA]=2.4*hill(cl,300.0)*(1.0-y[F_opA])-y[F_opA]/1.8;
    dy[F_opN]=.39*hill(cl,48.0)*(1.0-y[F_opN])-y[F_opN]/48.0;
    dy[F_opX]=.043*hill(ann,30.0)*(1.0-y[F_opX])-y[F_opX]/95.0;
    // Conductance equations in standard HH form for the dendritic and
    // inhibitory compartments. Faster PV kinetics model a narrow spike.
    double md=y[F_md],hd=y[F_hd],nd=y[F_nd];
    double mp=y[F_mp],hp=y[F_hp],np=y[F_np];
    dy[F_md]=vtrap((vd+40.0)/10.0)*(1.0-md)-4.0*exp(-(vd+65.0)/18.0)*md;
    dy[F_hd]=.07*exp(-(vd+65.0)/20.0)*(1.0-hd)-gate((vd+35.0)/10.0)*hd;
    dy[F_nd]=.1*vtrap((vd+55.0)/10.0)*(1.0-nd)-.125*exp(-(vd+65.0)/80.0)*nd;
    dy[F_mp]=2.3*(vtrap((vp+40.0)/10.0)*(1.0-mp)-4.0*exp(-(vp+65.0)/18.0)*mp);
    dy[F_hp]=2.3*(.07*exp(-(vp+65.0)/20.0)*(1.0-hp)-gate((vp+35.0)/10.0)*hp);
    dy[F_np]=2.3*(.1*vtrap((vp+55.0)/10.0)*(1.0-np)-.125*exp(-(vp+65.0)/80.0)*np);
    dy[F_inhib]=4.0*gate((vp+10.0)/3.0)*(1.0-y[F_inhib])-y[F_inhib]/6.0;
    dy[F_excite]=4.0*gate((vd+10.0)/3.0)*(1.0-y[F_excite])-y[F_excite]/2.0;
    double gaba=14.0*y[F_inhib]*d[D_pv]*(vd+74.0);
    double dent=120.0*(120.0*md*md*md*hd*(vd-50.0)+36.0*sq(sq(nd))*(vd+77.0)+.3*(vd+54.387)-d[D_pulse])+gaba;
    double pv=45.0*(120.0*mp*mp*mp*hp*d[D_pv]*(vp-50.0)+36.0*sq(sq(np))*(vp+77.0)+.3*(vp+54.387)-d[D_stimPV])+
            25.0*y[F_excite]*vp;
    dy[F_vd]=(-dent+neck)/120.0;
    dy[F_vp]=-pv/45.0;
    dy[F_qdend]=dent;
    dy[F_qpv]=pv;
    dy[F_qGABA]=gaba;
}
```

### Slow contact map

```c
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
```

### Shared rates and soluble bath

```c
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
```

### Independent sustained current experiment

The [electrical test](../src/spiking.py) uses the same fast derivatives with a separate dimensionless GABA multiplier at drive index `DN`. Its value equals the sodium availability factor in both primary arms. Only for the fast counterfactuals can the two be set independently. In the GABA assignment `d[D_pv]` becomes `d[DN]`. Excitatory and PV commands are in pA/pF, voltage in mV and the fixed sampling interval is 0.05 ms. Kahan compensation is applied to individual state increments. The two fast runs start from the same clock, each with its own slow state and a single release. Independent adaptive checks integrate deviations from the state at the beginning of each short block, stopping at input changes.

```c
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
```

## Additional algorithms

The [threshold scanner](../src/threshold.inc) accumulates signed increments, running minima, maxima and maximum rises. It does not change the production contact equations. [The proof](../formal/Barrier.lean) treats the corresponding arbitrary walk in exact scaled units. The [independent verifier](../audit/dynamics.py) reconstructs the dimensional checks and integrated ledgers without calling the production report routines.

