const palette=["#00776d","#a45c05","#6850ba"], dash=["","8 5","3 4"];
const clean=v=>Math.abs(v)<1e-10?"0":Number(v.toFixed(2)).toString().replace("-","−");
function plot(id,xx,yy,xt,yt,xname,options={}){
  const el=$(id), w=Math.max(el.getBoundingClientRect().width,250);
  const W=Math.round(w),H=options.h||(W<=500?212:225);
  const L=options.left||36, R=W-17, T=15, B=H-41;
  const X=t=>L+(R-L)*(t-xx[0])/(xx[1]-xx[0]);
  const Y=t=>B-(B-T)*(t-yy[0])/(yy[1]-yy[0]);
  const idc=id+"Bounds";
  const label=(x,y,text,align="middle",css="")=>'<text class="'+css+'" x="'+x+'" y="'+y+'" text-anchor="'+align+'">'+text+'</text>';
  const grid=yt.map(y=>'<path class="grid" d="M'+L+','+Y(y)+'H'+R+'"/>'+label(L-7,Y(y)+4,clean(y),"end","axis")).join("");
  const axis=xt.map(t=>label(X(t),B+15,clean(t),"middle","axis")).join("");
  const base='<svg role="img" aria-label="'+options.alt+'" viewBox="0 0 '+W+' '+H+'"><defs><clipPath id="'+idc+'"><rect x="'+(L-5)+'" width="'+(R-L+10)+'" y="'+(T-6)+'" height="'+(B-T+12)+'"/></clipPath></defs>';
  function path(t,v,index,width=2.7,custom={}){
    let d="",pen=false;
    for(let i=0;i<t.length;i++){
      if(v[i]==null||!Number.isFinite(v[i])){pen=false;continue}
      const x=X(t[i]),y=Y(v[i]);
      if(custom.steps&&pen)d+="H"+x.toFixed(2)+"V"+y.toFixed(2);
      else d+=(pen?"L":"M")+x.toFixed(2)+" "+y.toFixed(2);
      pen=true;
    }
    const c=custom.color||palette[index],sd=custom.solid?"":(custom.dash||dash[index]);
    return '<path clip-path="url(#'+idc+')" d="'+d+'" stroke="'+c+'" stroke-width="'+width+'" fill="none" stroke-linecap="round" stroke-linejoin="round" opacity="'+(custom.opacity||1)+'" stroke-dasharray="'+sd+'"/>';
  }
  function dot(t,y,k,sz=4,unfilled=false,title=""){
    if(y===null)return "";
    const color=palette[k]||k;
    return '<circle cx="'+X(t)+'" cy="'+Y(y)+'" r="'+sz+'" fill="'+(unfilled?"#fffefa":color)+'" stroke="'+(unfilled?color:"#fffefa")+'" stroke-width="1.5">'+(title?'<title>'+title+'</title>':'')+'</circle>';
  }
  function rule(x,color="#b1bdb7",pattern="4 4"){
    return '<path d="M'+X(x)+' '+T+'V'+B+'" stroke="'+color+'" stroke-dasharray="'+pattern+'"/>';
  }
  function finish(body){
    el.innerHTML=base+grid+axis+label((L+R)/2,H-4,xname,"middle","axis")+body+"</svg>";
  }
  return {X,Y,L,R,B,T,W,H,label,path,dot,rule,finish};
}
function anchorPlot(){
  const p=plot("anchorPlot",[0,18],[0,.53],[0,6,12,18],[0,.15,.3,.45],"Month",{alt:"Identical six-month fits to the published CDR-SB benefits"});
  let z="";
  const months=D.anchor.map(a=>a[0]), vals=D.anchor.map(a=>a[1]);
  [0,1,2].forEach((k)=>z+=p.path(months,vals,k,[6,3.8,2.4][k]));
  months.forEach((m,j)=>{
    [0,1,2].forEach(k=>z+=p.dot(m,vals[j],k,[7,4.7,2.4][k],false,"A = B = C · "+vals[j]));
    if(j)z+=p.label(p.X(m)-(j===3?4:0),p.Y(vals[j])-13,vals[j].toFixed(3),j===3?"end":"middle","tag");
  });
  p.finish(z);
}
function mechanisms(o){
  const {x,u,days,span,area}=ideal(o.shape,o.h,o.r);
  const index=Number($("clock").value);
  let p=plot("loopPlot",[0,1.04],[0,1.075],[0,.25,.5,.75,1],[0,.25,.5,.75,1],"Effective input",{alt:"Benefit rate plotted against the current input. A makes a loop."});
  let z=p.path([o.r,1],[1,1],1)+p.path([o.r,1],[o.r,1],2);
  if(o.shape==="ramp"){
    z+='<path d="'+u.map((a,i)=>(i?"L":"M")+p.X(a).toFixed(2)+" "+p.Y(x[i]).toFixed(2)).join("")+'Z" fill="#00776d" opacity=".085"/>';
    z+=p.path([1,1],[x.at(-1),x[0]],0,1.4,{dash:"2 3"});
    z+=p.path(u,x,0);
  }else{
    const tx=[u[0]],vx=[x[0]];
    for(let j=1;j<u.length;j++){
      if(u[j]!==u[j-1]){tx.push(u[j]);vx.push(x[j-1])}
      tx.push(u[j]);vx.push(x[j]);
    }
    z+=p.path(tx,vx,0);
  }
  z+=p.dot(u[index],1,1,4.4)+p.dot(u[index],u[index],2,4.4)+p.dot(u[index],x[index],0,5);
  p.finish(z);
  $("loopStat").textContent="Loop area   A "+fmt(Math.max(0,area),3)+"   ·   B 0   ·   C 0";
  $("loopHelp").textContent=o.r===1?"With constant input, there is no excursion and all three models agree.":"A takes a different way back. B stays high. C retraces the same path. Area is for the full plotted trace.";
  const ticks=Array.from({length:5},(_,i)=>span*i/4);
  p=plot("kinkPlot",[0,span],[0,1.075],ticks,[0,.25,.5,.75,1],"Elapsed days",{alt:"The same input and the three rate trajectories over time",h:210});
  z=p.rule(days[index],"#8c9d98","3 3")+p.path([0,span],[1,1],1)+p.path(days,u,2,2.6,{steps:o.shape!=="ramp"})+p.path(days,x,0);
  [x[index],1,u[index]].forEach((v,k)=>z+=p.dot(days[index],v,k,4));
  p.finish(z);
  $("instant").textContent="Day "+fmt(days[index])+"   ·   A "+fmt(x[index],2)+"   ·   B 1.00   ·   C "+fmt(u[index],2);
  $("kinkNote").textContent=({ramp:"As input falls, A retains some benefit. After input turns upward, A needs time to catch up.",step:"At a sharp step, C changes immediately. A bends gradually. B retains its rate even at the low plateau.",fast:"A 14-day cycle can reverse before A has time to move far. C tracks every switch.",slow:"Each half of this 84-day cycle lasts 42 days. A has more time to approach each new level."})[o.shape]+" The vertical axis is the modeled rate relative to full benefit.";
}
function population(o){
  const cfg=D.entries[o.id],d=cfg.days;
  const path=D.paths[cfg.waveform];
  $("days").innerHTML="<b>"+d.length+" planned days</b>"+d.map(t=>"<span>"+clean(t)+"</span>").join("");
  if(!path?.days){
    $("pathTitle").textContent="The coarse schedule";
    $("pathIntro").textContent="The live score uses the separate unforced simulation with noisy half-point records. This display shows the deliberately aligned CDR-SB arms.";
    const p=plot("pathPlot",[0,18],[0,1.8],[0,6,12,18],[0,.5,1,1.5],"Month",{alt:"Forced arm-level means match at all three follow-up visits",h:190});
    const t=[0,6,12,18],m=D.arms;
    let z=p.path(t,m[0],0,2.4,{color:"#526c72"});
    [0,1,2].forEach(k=>z+=p.path(t,m[1],k,[6,3.8,2.3][k]));
    m.forEach((v,j)=>t.forEach((x,i)=>z+=p.dot(x,v[i],j?"#00776d":"#526c72",4)));
    p.finish(z);
    $("pathNote").textContent="Change in CDR-SB, with higher values indicating more decline. Grey is the comparison arm. All three colored fits share the other arm. Printed arm means and adjusted contrasts can differ by 0.001 from rounding.";
    return;
  }
  $("pathTitle").textContent="Between the visits";
  $("pathIntro").textContent="Average latent benefit rate under the selected simulation input, relative to the usual cycle mean. Small dots mark nominal observations. Grey verticals mark input events.";
  const [i,t]=where(o.h),x=blend(path.A[i],path.A[i+1],t).map(v=>1+(1-o.r)*v);
  const c=path.u.map(v=>1+(1-o.r)*v),days=path.days;
  const right=days.at(-1),left=days[0],width=$("pathPlot").getBoundingClientRect().width;
  let ticks=[left,0,28,56,84,112,140,168].filter(a=>a<=right);
  if(width<460)ticks=ticks.filter((a,j)=>j%2===0);
  const p=plot("pathPlot",[left,right],[0,1.45],ticks,[0,.35,.7,1,1.35],"Relative day",{alt:"Population progression rate under A, B and C on the chosen schedule",h:226});
  let z=path.pulse.map(t=>p.rule(t,"#c0cbc4")).join("");
  z+=p.path([left,right],[1,1],1)+p.path(days,c,2,2.7)+p.path(days,x,0);
  for(const a of d){
    const j=a-left;
    [1,c[j],x[j]].forEach((value,v)=>z+=p.dot(a,value,[1,2,0][v],3.7,false,"Day "+a+" · "+fmt(value,3)));
  }
  p.finish(z);
  $("pathNote").textContent="This reference trajectory includes individual exposure differences, missed events and delays. The dots show targets at nominal times. People are actually measured at jittered times. Noise and attacks change the scores, while this view keeps the underlying reference curves for comparison.";
}
function records(){
  const id=$("patient").value,name=$("channel").value;
  const record=D.examples[id][name];
  const dates=record.map(t=>t[0]),values=[1,2,3].map(i=>record.map(r=>r[i]));
  const numbers=values.flat().filter(x=>x!=null);
  const lo=Math.min(...numbers),hi=Math.max(...numbers),pad=Math.max(.08,(hi-lo)*.12);
  const x0=dates[0],x1=dates.at(-1);
  const xt=Array.from({length:5},(_,i)=>Math.round(x0+(x1-x0)*i/4));
  const yt=Array.from({length:4},(_,i)=>lo+i*(hi-lo)/3);
  const p=plot("recordPlot",[x0,x1],[lo-pad,hi+pad],xt,hi===lo?[lo]:yt,"Recorded day",{alt:"Example of an individual synthetic chart with paired potential outcomes",left:49,h:222});
  let z="";
  for(let k=0;k<3;k++){
    z+=p.path(dates,values[k],k,[4.8,3,2.1][k]);
    dates.forEach((d,j)=>z+=p.dot(d,values[k][j],k,[5,3.5,2.1][k]));
  }
  p.finish(z);
  const names={cdr:"CDR-SB points, rounded to the nearest half point. Higher is worse.",digital:"Digital score in point-equivalents. Higher is better.",weekly:"Weekly digital score in point-equivalents. Higher is better.",rapid:"Hypothetical rapid readout in units of full modulation."};
  $("recordNote").textContent=(names[name]||"Illustrative signed change index in percentage points with assumed gain and delay. These are simulated values, with no established conversion to a human biomarker.")+" A, B and C reuse the same person and noise to show what only the mechanism changes.";
  $("recordTable").innerHTML='<table><thead><tr><th>Day</th><th>A</th><th>B</th><th>C</th></tr></thead><tbody>'+record.map(row=>"<tr>"+row.map((x,j)=>"<td>"+(x==null?"Missing":fmt(x,j?3:1))+"</td>").join("")+"</tr>").join("")+"</tbody></table>";
}
