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
