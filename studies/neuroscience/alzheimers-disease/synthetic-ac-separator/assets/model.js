"use strict";
const D = JSON.parse(document.getElementById("data").textContent);
const $=id=>document.getElementById(id);
const fmt=(x,n=1)=>Number(x).toFixed(n);
const pct=x=>x>.9995?">99.9%":x<.0005?"<0.1%":fmt(100*x)+"%";
const clamp=(x,l,h)=>Math.max(l,Math.min(h,x));
const avg=v=>v.reduce((a,b)=>a+b,0)/v.length;
const blend=(a,b,t)=>a.map((v,i)=>v*(1-t)+b[i]*t);
const where=h=>{
  let i=0;
  while(i<D.h.length-2&&D.h[i+1]<h)i++;
  const t=clamp(Math.log(h/D.h[i])/Math.log(D.h[i+1]/D.h[i]),0,1);
  return [i,t];
};
function phi(z){
  if(z>8.3)return 1;if(z< -8.3)return 0;
  const x=Math.abs(z),t=1/(1+.2316419*x);
  const p=.3989422804014327*Math.exp(-x*x/2)*t*(.31938153+t*(-.356563782+t*(1.781477937+t*(-1.821255978+t*1.330274429))));
  return z>=0 ? 1-p : p;
}
function joint(a,b,r){
  if(r>=1-1e-14)return phi(Math.min(a,b));
  if(r<=-1+1e-14)return Math.max(0,phi(a)+phi(b)-1);
  const angle=Math.asin(clamp(r,-1,1))/2;
  let v=0;
  for(let i=0;i<D.nodes.length;i++){
    const t=angle*(1+D.nodes[i]),c=Math.cos(t);
    const e=-.5*((a-b)*(a-b)+2*a*b*(1-Math.sin(t)))/(c*c);
    v+=D.weights[i]*Math.exp(Math.min(0,e));
  }
  return clamp(phi(a)*phi(b)+angle*v/(2*Math.PI),0,1);
}
function predict(id,attack,h,n,f,r){
  const [i,t]=where(h),g=D.data[id][attack];
  const a=blend(g[i],g[i+1],t);
  const s=f*D.entries[id].sigma*D.attacks.find(z=>z.key===attack).scale, q=1-r;
  const mu=[0,1,2].map(j=>[a[0]+q*a[2+2*j],0,a[1]+q*a[3+2*j]]);
  const [x,y,z]=[0,1,2].map(j=>(a[8+j]+q*a[11+j]+q*q*a[14+j]+s*s*a[17+j])/n);
  const V=[[x,0,y],[0,0,0],[y,0,z]];
  function sd(i,j){return Math.sqrt(Math.max(1e-50,V[i][i]+V[j][j]-2*V[i][j]))}
  const recall=[0,1,2].map(i=>{
    const j=(i+1)%3,k=(i+2)%3,m=mu[i];
    const c=(V[i][i]-V[j][i]-V[i][k]+V[j][k])/(sd(i,j)*sd(i,k));
    return joint((m[i]-m[j])/sd(i,j),(m[i]-m[k])/sd(i,k),c);
  });
  const pairs=[[0,2],[0,1],[1,2]].map(([i,j])=>{
    const l=(mu[i][i]-mu[i][j])/sd(i,j),b=(mu[j][j]-mu[j][i])/sd(i,j);
    return [(phi(l)+phi(b))/2,phi((l+b)/Math.SQRT2)];
  });
  return {ac:pairs[0][0],auc:pairs[0][1],abc:avg(recall),auc3:avg(pairs.map(p=>p[1])),
          weak:Math.min(...recall),recall,sigma:s};
}
function ideal(shape,h,r){
  const k=Math.LN2/h;
  const ramp=shape==="ramp",step=shape==="step";
  let span=84,period=shape==="fast"?14:84;
  if(!ramp&&!step)span=period*2;
  const dt=span/400;
  const a=Math.exp(-k*dt);
  const first=(1-Math.exp(-k*period/2))/(1-Math.exp(-k*period));
  let y=(ramp||step)?1:r+(1-r)*first, area=0;
  let u=[1],x=[y],days=[0];
  for(let j=1;j<=400;j++){
    const t=j*dt,t0=(j-1)*dt;
    let v;
    if(ramp)v=r+(1-r)*clamp(Math.abs(t-42)/28-.25,0,1);
    else if(step)v=t<14||t>=56?1:r;
    else v=(j-1)%200<100?r:1;
    const prev=u[u.length-1];
    if(ramp){
      const slope=(v-prev)/dt;
      y=v+(y-prev)*a-slope*(1-a)/k;
      area-=.5*(y+x[j-1])*(v-prev);
    }else{
      area-=y*(v-prev);
      y=v+(y-v)*a;
    }
    days.push(t);x.push(y);u.push(v);
  }
  return {x,u,days,span,area,period};
}
