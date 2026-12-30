/* [SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN] */
function stability(a,c,s) {
  const k=.032*(1-.65*a)*(1-.8*s)+.002, f=.1+.06*a+.025*c;
  const D=.18+.54*(1-a)+.42*s, L=.8+.35*c-.25*s, H=D/L;
  const G=.65*a+.45*c+.30*s-.35*c*c-.55;
  return {k,f,D,L,G,H,fraction:.8*k<.1*f && H<.60 ? Math.max(0,Math.min(1,G)):0};
}
function simulate({a,c,s,b,amyloid,slow,noisy,fate,seed,start=8}) {
  const {min,max,exp,expm1}=Math, relax=d=>-expm1(-1/d);
  function noise(){seed=(1664525*seed+1013904223)>>>0;return seed/2147483648-1;}
  const rows=[], injury=+amyloid, z=(fate===2)*injury, dead=(fate===3)*injury;
  let A=0,tau=.03,C=.055,ATP=.95,PS=.018,E=.96,H=.08,X=.14,I=.12,S=1,dwell=0,lag=0,memory=0;
  let out=.003,inn=.16,indicator=0;
  for(let t=-4;t<=72;t++) {
    const burst=(noise()+1<min(1.6,H))*(noisy?.66:.14), scale=noisy?.085:.026;
    indicator=.18*indicator+.82*(C+.18*E+burst);
    rows.push({t,A,tau,C,ATP,PS,E,H,X,I,survival:S,out,inn,
      calcium:max(0,indicator/(.35+indicator)*exp(-.004*(t+4))+scale*noise()),
      evoked:max(0,E+burst+scale*noise()),spont:max(0,H+scale*noise()),
      probe:max(0,PS+lag+.20*scale*noise()),ref:max(0,lag+.12*scale*noise())});
    const on=+(t>=start&&t<32), u=a*on,v=c*on,w=s*on,block=b*on,insult=injury*(t>=0&&t<32);
    A+=relax(2.4)*(insult*(1-u)-A);
    const delayed=injury*(1-exp(-max(t-24,0)/4));
    if(on)memory+=relax(8)*(.65*u+.45*v+.30*w-.35*v*v-memory);
    const deficit=max(0,1-memory/.68)*delayed;
    const drive=.10+.47*A+.28*H*S+.18*w+.40*block*injury;
    X+=relax(2.2)*(drive+.29*X-.42*I-X);
    I+=relax(3.1)*(.055+.52*X+.32*v-I);
    X=max(.02,X);
    H+=relax(3.4)*((.045+.32*A+.34*X+.86*z*delayed+.44*deficit+.15*w+.22*block*injury)/(1+1.35*v)-H);
    tau+=.009*A+.014*H+.045*(X-.60)*tau;
    C+=relax(1.7)*(.023+.92*A+.38*H+.20*X+.21*tau+.36*dead*delayed-C);
    ATP+=relax(3.6)*(min(1,1.06/(1+1.33*C+.38*tau+1.3*dead*delayed))-ATP);
    out=(1-.80*w)*(.078*C*C/(.28+C*C))+.002+.019*dead*delayed+.009*deficit;
    inn=.211*ATP/(.32+ATP);
    const lam=2*out+inn;
    PS+=(out-lam*PS)*(-expm1(-lam))/lam;
    const target=(slow?.145:.009)*insult;
    lag+=(target>lag?relax(3):slow?relax(48):relax(1))*(target-lag);
    dwell=PS>=.10?dwell+1:dwell*exp(-.5);
    if(t>=start)S*=exp(-(.0008+.033*(1-block)*(1-min(.50,1.8*lag))*(1-exp(-dwell/3))*min(1,PS/.17)));
    const competence=(1-.98*dead*delayed)*(1-.72*z*delayed)*(1-.78*deficit);
    const targetE=min(1,1.12*ATP)*competence/(1+2.7*A+.58*tau+1.15*max(0,H-.22));
    E+=relax(2.8+3*delayed)*((1-.68*injury*(t>=0&&t<24))*targetE-E);
  }
  return rows;
}
