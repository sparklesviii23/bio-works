function interp(a,x){
 for(let i=1;i<a.length;i++) if(x<=a[i][0]){
  let [u,v]=a[i-1],[t,w]=a[i];return v+(w-v)*(x-u)/(t-u)
 }return a.at(-1)[1]
}
function solve(p){
 const {exp,log,sqrt,min,max}=Math,v=D.v,drive=p.stress*(1-p.clearance)*p.iso,po=p.po<0?v[p.psen]:p.po
 const scram=.18*(p.route=='lipid'?.46+.54*p.ano:1),flip=log(2)/p.recovery
 let g=0,ip=0,c=0,x=0,ps=0,ca=0,er=1,ca_peak=0,ps_peak=0,cal=[],lip=[]
 for(let t=0;t<3600;t+=2){
  let g0=drive*(.25+.75*p.activity)*(1-.55*p.brake)*(t%120<12?1:.04)
  g+=(g0/p.eaat-g)*(1-exp(-2*p.eaat/4))
  ip+=(g*g/(.36+g*g)-ip)*(1-exp(-.2))
  let flux=.012*po*p.ip*ip*(p.route=='calcium'?p.ano:1)*er
  er+=(1-er)*(1-exp(-.05))-2*flux
  c+=(.32*g/(.65+g)+520*flux-c)*(1-exp(-2/3))
  let k=scram*c/(p.khalf+c)
  x+=(k/(2*k+flip)-x)*(1-exp(-(2*k+flip)/30))
  ps+=x/1800;ca+=c/1800;ca_peak=max(c,ca_peak);ps_peak=max(x,ps_peak)
  if(t<600){cal.push(c);lip.push(x)}
 }
 let kd=p.apo=='E4'?v.kd4:v.kd3,e=p.ambient/(kd*(p.r47?v.kd4h/v.kd4:1)),a=p.oligomer*(1-p.clearance)/v.kda,s=24*ps/(p.r47?p.ps_factor:1)
 let w=1-p.overlap,Z=1+e+a+s+w*(e+a)*s,ps_occ=s*(1+w*(e+a))/Z,apo_occ=e*(1+w*s)/Z,ab_occ=a*(1+w*s)/Z
 let dual=w*(e+a)*s/Z
 let h=1,q=0,lq=0,lx=0,area=0,hist=[],quiet=[],noisy=[],act=[]
 x=0;e=0
 let signal=p.gate*(.76*ps_occ+.24*p.c3*ps/(ps+.06)),gain=(1-p.brake)*p.activity
 for(let i=0;i<96;i++){
  let exc=gain*max(0,(4*x-.86*q)/(h+q+x)+.40*e)
  area+=exc/96;e+=(exc/(1+exc)-e)*(1-exp(-.5/14))
  let hit=h*(1-exp(-.5*.24*ca*(1+.35*exc))),n=min(.85,.18+.22*gain+.09*exc)
  let glia=.27*signal*(1-exp(-max(0,.5*i-15)/7))
  let rq=.042,rx=.013+.048*p.efficacy*p.brake,dq=.0018+.2*glia,dx=.0018+glia
  let aq=q*(1-exp(-.5*(rq+dq))),ax=x*(1-exp(-.5*(rx+dx)))
  h+=-hit+aq*rq/(rq+dq)+ax*rx/(rx+dx)
  q+=hit*(1-n)-aq;x+=hit*n-ax;lq+=aq*dq/(rq+dq);lx+=ax*dx/(rx+dx)
  hist.push(h);quiet.push(q);noisy.push(x);act.push(exc)
 }
 let excess=gain*max(0,(4*x-.86*q)/(h+q+x)+.40*e)
 let f=p.apo=='Ch'?1/D.ratios[p.assay]:1
 if(p.coupling=='compete')f=1/f
 if(p.coupling=='null')f=1
 let u=.96*p.uptake*(.4+.6*f),clear=log(2)*365/v.ext,r=22*p.release*(1+.8*area),b=p.template-.55
 let r0=(p.template+r*u/(clear+u))/.55,growth=.5*(b-clear-u+sqrt((b+clear+u)**2+4*r*u))
 let unforced=(p.template+22*p.release*u/(clear+u))/.55
 let T=.1,F=0,t=[]
 for(let i=1;i<=540;i++){
  T+=((p.template*T+u*F+.18*ca)*(1-T)-.55*T)/360
  F+=(r*T-(clear+u)*F)/360
  if(i%90==0)t.push(T)
 }
 let recover=interp(D.mem.silent,p.loss)*p.archive+interp(D.mem.core,p.loss)*(1-p.archive)
 return {ps,ca,ca_peak,ps_peak,er,dual:dual,empty:1/Z,logZ:log(Z),ps_occ,apo_occ,ab_occ,healthy:h,quiet:q,noisy:x,loss_q:lq,loss_x:lx,excess,mean_excess:area,useful:h*(1-p.brake*p.tax),signal,r0,growth,entry:u,release_flux:r,clear,recover,t,t18:t[5],neural_ml:D.volume[2]*p.neural,cal,lip,hist,qs:quiet,xs:noisy,act,unforced}
}
function cost(p,z,i){
 return .28*z.ca+.23*(1-z.useful)+.17*z.mean_excess+.32*z.t[i]+p.tax*p.brake*(1-Math.min(1,p.activity*.5))
}
function compare(p,reference){
 let z=solve(p),a=solve(reference),frac=D.placebo.map((v,i)=>D.scale*(1+z.recover)/(1+D.base)*(1-cost(p,z,i)/Math.max(1e-10,cost(reference,a,i))))
 return {...z,slow:frac[5],cdr:D.placebo.map((v,i)=>v*(1-frac[i]))}
}
