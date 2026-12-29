'use strict';
const $=id=>document.getElementById(id), all=selector=>[...document.querySelectorAll(selector)];
const val=id=>+$(id).value, pct=(p,d=1)=>(100*p).toFixed(d)+'%', clamp=(x,l,h)=>Math.max(l,Math.min(x,h));
const colors=['#6be0cf','#b1a3ff','#ffbf69'],fluidColor='#62dff9',z=DATA.zimmer;
const iconPlay='<svg width="16" height="16" viewBox="0 0 16 16" fill="currentColor"><path d="M3 1L15 8L3 15Z"/></svg>';
const iconPause='<svg width="16" height="16" viewBox="0 0 16 16" fill="currentColor"><path d="M3 2H6V14H3ZM10 2H13V14H10Z"/></svg>';
const vessel=createVessel($('vessel'));
const reduced=matchMedia('(prefers-reduced-motion: reduce)').matches;
const sliders={
 localSliders:[
  ['caa','Wall amyloid · CAA',0,1,.05,.65,x=>x.toFixed(2)+' / 1'],
  ['pressure','Pressure gradient',.5,1.5,.05,1,x=>x.toFixed(2)+'×'],
  ['drainage','Fluid drainage',.25,2,.05,1,x=>x.toFixed(2)+'×'],
  ['gap','Pause length',0,10,.25,3,x=>x+' yr']],
 moreSliders:[
  ['plaque','Initial PET plaque',0,120,5,80,x=>x+' CL'],
  ['regrowth','PET regrowth',0,6,.1,2.4,x=>x.toFixed(1)+' CL/yr'],
  ['caaReturn','Wall return rate',0,1,.01,.1,x=>x.toFixed(2)+' /yr'],
  ['halfLife','Protection half-life',.25,10,.25,3,x=>x+' yr']],
 waveSliders:[
  ['clock','Early drive share',.08,.5,.005,.16,x=>pct(x===.16?3/19:x,1)],
  ['fraction','Mixed model · frailty share',0,1,.01,.5,x=>pct(x,0)]],
 biasSliders:[
  ['tilt','Selection against frailty',0,.5,.005,0,x=>x.toFixed(3)],
  ['scar','Residual injury in cases',.5,4,.1,1,x=>x.toFixed(1)+'×']]
};
sliders.sharedSliders=sliders.moreSliders.slice(1).map(([id,...args])=>['second_'+id,...args]);
for(const [id,fields] of Object.entries(sliders)){
  $(id).innerHTML=fields.map(([name,label,min,max,step,v])=>'<div class="field"><label for="'+name+'">'+label+'<output id="'+name+'Label" for="'+name+'"></output></label><input type="range" id="'+name+'" min="'+min+'" max="'+max+'" step="'+step+'" value="'+v+'"></div>').join('');
}
const legends=[['Red cells','#ef4253'],['Vessel wall','#9988cb'],['Wall amyloid','#ffb64c'],['Tissue plaque','#ffdf91'],['Fluid leak',fluidColor],['Astrocytes','#48acaa']];
$('legend').innerHTML=legends.map(([label,c])=>'<span><i style="--dot:'+c+'"></i>'+label+'</span>').join('');
let fieldLimit,fieldCenter;
let page='local',view='cutaway',playing=!reduced,timer,rows,other,current=7,start=208,series;
function colorSlider(el){
  el.style.setProperty('--stop',pct((+el.value-el.min)/(el.max-el.min)));
}
function outputs(){
  for(const [id,,,,,,format] of Object.values(sliders).flat()){
    $(id+'Label').textContent=format(val(id));colorSlider($(id));
  }
  $('gap2').value=val('gap');colorSlider($('gap2'));$('gapOut').textContent=val('gap')+' yr';
}
function read(label,value,unit='',color=''){
  return '<div><span>'+label+'</span><b style="--tone:'+(color||'var(--ink)')+'">'+value+' <small>'+unit+'</small></b></div>';
}
function shared(){
  return {regrowth:val('regrowth'),caaReturn:val('caaReturn'),halfLife:val('halfLife')};
}
function activate(id,key,v){
  for(const b of all('['+id+']'))b.setAttribute('aria-pressed',String(b.dataset[key]===v));
}
function changePage(to){
  stopRun();
  page=to;
  activate('data-page','page',page);
  for(const s of all('section'))s.hidden=s.id!==page;
  if (page==='local') recompute();
  else if (page==='cohort') cohort();
  else human();
  window.scrollTo(0,0);
}
function download(name,rows){
  const csv=[Object.keys(rows[0]),...rows.map(r=>Object.values(r))].map(d=>d.join(',')).join('\n');
  const url=URL.createObjectURL(new Blob([csv],{type:'text/csv'}));
  const a=document.createElement('a');a.href=url;a.download=name+'.csv';a.click();
  setTimeout(()=>URL.revokeObjectURL(url),2000);
}
// SVG axes are laid out in screen pixels so all labels stay legible on mobile.
function plot(id,lines,{height=200,maxY,maxX,ticks,focus,areas=[],yfmt=y=>y.toFixed(1)+'%',baseline=true,descr=''}) {
  const box=$(id), w=box.clientWidth, l=51,r=16,t=18,b=height-30;
  if(w<100)return;
  const x=v=>l+v/maxX*(w-l-r),y=v=>b-v/maxY*(b-t);
  const label=(a,d,text,anchor='middle',fill='#a0b1c5')=>'<text x="'+a+'" y="'+d+'" fill="'+fill+'" text-anchor="'+anchor+'">'+text+'</text>';
  const stroke=(x1,y1,x2,y2,c,dash='')=>'<path d="M'+x1+' '+y1+'L'+x2+' '+y2+'" stroke="'+c+'" stroke-dasharray="'+dash+'"/>';
  let html='<svg role="img" aria-label="'+descr+'" width="'+w+'" height="'+height+'" viewBox="0 0 '+w+' '+height+'">';
  for(const [a,d,c,name] of areas){
    html+='<rect x="'+x(a)+'" y="'+t+'" width="'+(x(d)-x(a))+'" height="'+(b-t)+'" fill="'+c+'"/>';
    if(x(d)-x(a)>name.length*6+5)html+=label((x(d)+x(a))/2,t-6,name);
  }
  for(let i=0;i<5;i++){
    const v=maxY*i/4;
    html+=stroke(l,y(v),w-r,y(v),'#2b3b4e')+label(l-9,y(v)+4,yfmt(v),'end');
  }
  for(const [v,name] of ticks)html+=label(x(v),b+22,name,v===maxX?'end':v===0?'start':'middle');
  for(const [points,c,dash,alpha] of lines){
    const path=points.map(([a,v],i)=>(i?'L':'M')+x(a).toFixed(2)+','+y(v).toFixed(2)).join('');
    if(alpha)html+='<path d="'+path+' L'+x(points.at(-1)[0])+' '+b+' L'+x(points[0][0])+' '+b+' Z" fill="'+c+'" opacity=".08"/>';
    html+='<path d="'+path+'" stroke="'+c+'" stroke-width="2.3" stroke-linejoin="round" fill="none" stroke-dasharray="'+(dash||'')+'"/>';
  }
  if(focus!=null){
    html+=stroke(x(focus),t,x(focus),b,'#c7d7e8','4 4');
    for(const [points,c] of lines){
      const closest=points.reduce((best,d)=>Math.abs(d[0]-focus)<Math.abs(best[0]-focus)?d:best);
      html+='<circle cx="'+x(closest[0])+'" cy="'+y(closest[1])+'" r="4.3" fill="'+c+'" stroke="#0a1019" stroke-width="1.5"/>';
    }
  }
  box.innerHTML=html+'</svg>';
}
function roundTop(y){return Math.max(.04,Math.ceil(y*1.08/(y<.4?.04:y<2?.2:y<7?1:2))*(y<.4?.04:y<2?.2:y<7?1:2));}
function maxAt(data,lo,hi) {
  let index=lo;
  for(let i=lo+1;i<=hi;i++)if(data[i].edema>data[index].edema)index=i;
  return index;
}
function recompute(){
  outputs();
  const options={...shared(),memoryYears:val('halfLife'),gapYears:val('gap'),pressure:val('pressure'),drainage:val('drainage'),caa:val('caa'),plaque:val('plaque'),slow:$('profile').value==='ramp',repair:$('repair').value==='yes'};
  const previous=start;
  start=52+Math.round(52*options.gapYears);
  if(current>=previous)current=start+current-previous;
  else if(current>52)current=Math.min(current,start);
  const paired=$('paired').checked;
  $('altLegend').textContent=paired?'No protection · adjusted drainage and return':'Other protection model';
  rows=simulateMicro(options);
  other=simulateMicro(paired ? {...options,repair:false,drainage:1.258352314570402,caaReturn:.0325534027062986} : {...options,repair:!options.repair});
  fieldLimit=roundTop(Math.max(...rows.map(d=>Math.max(...d.profile))));
  $('week').max=rows.length-1;
  const i=maxAt(rows,0,52),j=maxAt(rows,start,start+24),alt=maxAt(other,0,52);
  const carry=j===start;
  $('insightTitle').textContent=rows[i].edema===0?'No modeled fluid source':carry?'Fluid remains at the restart boundary':'How the two peaks compare';
  $('insight').textContent='The first course reaches '+rows[i].edema.toFixed(3)+'% mean excess fluid at week '+i+'. Switching protection models gives '+other[alt].edema.toFixed(3)+'% at week '+alt+'. The largest value in the next 24 weeks is '+rows[j].edema.toFixed(3)+'% at restart week '+(j-start)+'. '+(carry?'This maximum can reflect carryover from the first course.':'Both models allow acute swelling to clear.');
  if(paired){
    $('insightTitle').textContent='Same peaks, different vessel states';
    $('insight').textContent='The two runs reach the same mean peaks, 1.661% then 0.178%. Without protection, increasing drainage to 1.258× and reducing wall return to 0.03255/year matches both peaks. The first peaks are one week apart. The inner fluid profiles still differ. Changing vessel conditions exits this comparison.';
  }
  refreshLocal();
}
function refreshLocal(){
  current=clamp(current,0,rows.length-1);
  const d=rows[current];
  $('week').value=current;colorSlider($('week'));
  $('weekOut').textContent='Week '+current;
  $('phase').textContent=({initial:'First course',pause:'Off treatment',restart:'Restart'})[d.phase]+' · Week '+d.phaseWeek;
  $('play').innerHTML=playing?iconPause:iconPlay;
  $('play').title=playing?'Pause flow':'Animate flow';
  $('play').setAttribute('aria-label',$('play').title);
  const section=view==='slice';
  $('slice').hidden=!section;$('cameraActions').hidden=section;
  $('vessel').style.visibility=section?'hidden':'visible';
  $('hint').textContent=section?'Select a tissue layer':'Drag to rotate · Scroll to zoom';
  if(section)drawField(d);
  vessel.update({caa:d.caa,plaque:d.plaque,leak:d.leak,damage:d.damage,flow:d.flow,view:section?'cutaway':view,playing:playing&&!section});
  $('localdata').innerHTML=read('Mean fluid excess',d.edema.toFixed(2),'%',fluidColor)+read('Wall amyloid',d.caa.toFixed(3),'index',colors[2])+read('PET plaque',d.cl.toFixed(1),'CL')+read('Blood speed',d.speed.toFixed(2),'mm/s');
  const txt={slice:'The section maps all 40 solved tissue layers around an intact vessel. Select a distance to read the local excess. The scale stays fixed through the course and uses its maximum as a reference.',cutaway:'The opening reveals the wall layers and red cells. It is an artificial cut through the model.',lumen:'Inside the lumen, red cells travel faster near the axis. Cell density and animation speed are reduced for visibility.',tissue:'The tissue view shows astrocytes, plaques and wall deposits. Cyan particles illustrate the modeled leak flux.'};
  $('vesselText').textContent=txt[view]+' At this time the wall shear is '+d.shear.toFixed(2)+' Pa, fluid influx is '+d.flux.toFixed(2)+' μm/week and acquired protection is '+pct(d.protection)+'.';
  const end=rows.length-1;
  const values=data=>data.map(o=>[o.week,o.edema]);
  const top=roundTop(Math.max(...rows.map(u=>u.edema),...other.map(u=>u.edema)));
  const ticks=[[0,'0'],[end,end+' wk']];
  if(52/end*($('fluid').clientWidth-67)>46&&(end-52)/end*($('fluid').clientWidth-67)>60)ticks.push([52,'52']);
  if((start-52)/end*($('fluid').clientWidth-67)>60&&24/end*($('fluid').clientWidth-67)>60)ticks.push([start,start]);
  plot('fluid',[[values(rows),fluidColor,'',true],[values(other),colors[1],'5 5']],{
    height:184,maxY:top,maxX:end,ticks,focus:current,areas:[[0,52,'#63dcfb0b','First course'],[52,start,'#ffffff02','Pause'],[start,end,'#ffb14d13','Restart']],
    descr:'Weekly simulated mean fluid excess compared across protection models',yfmt:v=>v.toFixed(top<1?2:1)+'%'});
  const paired=$('paired').checked;
  const ymax=roundTop(Math.max(...d.profile,...(paired?other[current].profile:[])));
  const curves=[[d.profile.map((u,i)=>[d.radii[i],u]),fluidColor,'',true]];
  if(paired)curves.push([other[current].profile.map((u,i)=>[d.radii[i],u]),colors[1],'5 5']);
  plot('radial',curves,{
    height:166,focus:section?d.radii[val('depth')]:null,maxY:ymax,maxX:200,ticks:[[0,'0'],[100,'100'],[200,'200 μm']],yfmt:v=>v.toFixed(ymax<1?2:1)+'%',descr:'Fluid by distance from vessel'});
}
function drawField(d){
  const canvas=$('fieldmap'),W=canvas.clientWidth,H=canvas.clientHeight,scale=Math.min(2,devicePixelRatio||1);
  canvas.width=W*scale;canvas.height=H*scale;
  const g=canvas.getContext('2d');g.scale(scale,scale);
  const x=W/2,y=H/2,radius=Math.min(W,H)/2-5,unit=radius/222;
  fieldCenter={x,y,unit};
  function ring(rad,fill,edge,width=1){
    g.beginPath();g.arc(x,y,rad,0,Math.PI*2);
    if(fill){g.fillStyle=fill;g.fill();}
    if(edge){g.strokeStyle=edge;g.lineWidth=width;g.stroke();}
  }
  for(let i=39;i>=0;i--){
    const norm=clamp(d.profile[i]/fieldLimit,0,1);
    const color='rgb('+[16+92*norm,37+194*norm,57+193*norm].map(Math.round).join(',')+')';
    ring((22+5*(i+1))*unit,color);
  }
  for(const dist of [50,100,150,200])ring((22+dist)*unit,null,'#ffffff2e');
  ring(22*unit,'#a396de');ring(18*unit,'#732436');
  const index=val('depth'),distance=d.radii[index];
  ring((22+distance)*unit,null,'#ffffff',1.5);
  $('depthLabel').textContent=distance.toFixed(1)+' μm';
  $('localProbe').textContent=d.profile[index].toFixed(3)+'%';
  $('scaleMax').textContent=fieldLimit.toFixed(2)+'%';
  colorSlider($('depth'));
}
$('depth').oninput=()=>refreshLocal();
$('fieldmap').onclick=e=>{
  const r=e.currentTarget.getBoundingClientRect(),{x,y,unit}=fieldCenter;
  const depth=Math.hypot(e.clientX-r.left-x,e.clientY-r.top-y)/unit-22;
  $('depth').value=clamp(Math.floor(depth/5),0,39);refreshLocal();
};
function stopRun(){clearInterval(timer);timer=null;$('timelinePlay').textContent='▶ Run';}
function run(){
  if(timer)return stopRun();
  if(current===rows.length-1)current=0;
  $('timelinePlay').textContent='Ⅱ Stop';
  timer=setInterval(()=>{
    current=Math.min(rows.length-1,current+(current>65&&current<start-7?7:1));refreshLocal();
    if(current===rows.length-1)stopRun();
  },135);
}
function cohort(){
  outputs();
  const a=val('clock')===.16?3/19:val('clock');
  const f=Theory.fit(z,a,$('copies').value,$('marker').value);
  const opts={...shared(),bridge:$('bridge').value,history:$('history').value,k:val('fraction'),tilt:val('tilt'),scar:val('scar')};
  const years=val('gap'),d=Theory.scenario(f,years,opts);
  series=Array.from({length:41},(_,i)=>Theory.scenario(f,i/4,opts));
  const ref=Theory.reference(z,$('copies').value,$('marker').value);
  $('endpoint').textContent='Simulated '+(opts.history==='free'?'first events':'recurrences')+' during one repeat window, scaled from the initial three-infusion challenge. The first-course reference is '+ref.first+'/'+ref.n+' participants. '+(ref.n<100?'Small group. ':'')+'No observed recurrence rate enters the model.';
  $('compare').innerHTML=read('A · Protection',pct(d.A,2),'',colors[0])+read('Mixed · k = '+opts.k.toFixed(2)+'',pct(d.mixed,2),'',colors[1])+read('B · Frailty',pct(d.B,2),'',colors[2]);
  const ymax=Math.max(4,Math.ceil(100*Math.max(...series.flatMap(row=>[row.B,row.A,row.mixed]))/4)*4);
  plot('wave',['A','mixed','B'].map((key,i)=>[series.map(v=>[v.years,100*v[key]]),colors[i],['','4 4','9 3'][i]]),{
    height:236,maxX:10,maxY:ymax,focus:years,ticks:[[0,'0'],[2,'2'],[4,'4'],[6,'6'],[8,'8'],[10,'10 yr']],yfmt:v=>v.toFixed(0)+'%',descr:'Simulated repeat risks across off-treatment years'});
  $('substrate').innerHTML='<span>PET <b>'+d.plaque.toFixed(1)+' CL</b></span><span>Wall load <b>'+pct(d.wall)+' of initial</b></span><span>Challenge <b>'+pct(d.factor)+'</b></span>';
  $('waveNote').textContent='For the same settings, initially event-free groups show '+pct(d.A_free,2)+' in A and '+pct(d.B_free,2)+' in B. '+(opts.bridge==='wall'?'Only wall amyloid scales this challenge. Changing the PET rate alone leaves this result unchanged.':opts.bridge==='matched'?'A fixed challenge isolates the effect of fading protection.':'This deliberately assumes vascular challenge tracks PET, a link the studies do not establish.');
  const ts=Array.from({length:101},(_,i)=>i/100), s=t=>100*(1-f.survive(t));
  const top=Math.max(4,Math.ceil(s(1)/4)*4);
  plot('first',[0,1].map((k,i)=>{const m=Theory.mechanism(f,k);return [ts.map(v=>[v,100*(1-m.survive(v))]),colors[i*2],i?'4 5':''];}),{
    maxX:1,maxY:top,ticks:[[0,'0'],[.5,'Half'],[1,'Full drive']],height:185,focus:a,yfmt:v=>v.toFixed(0)+'%',descr:'Coincident cumulative first-event curves'});
  $('tie').textContent='A and B both give '+s(a).toFixed(1)+'% by the early landmark and '+s(1).toFixed(1)+'% by the end. Every mixture follows this same line. Only the pooled early fraction is observed.';
  const h=Theory.bounds(z.first/z.n,z.byThird/z.first,a);
  $('bounds').innerHTML=[['Prior cases',pct(h.caseLower)+' – '+pct(h.caseUpper)],['Event-free group','≤ '+pct(h.noEventUpper)],['Minimum gap',(100*h.minimumDifference).toFixed(1)+' pp']].map(([l,v])=>'<div>'+l+'<b>'+v+'</b></div>').join('');
}
function human(){
  $('humanStats').innerHTML=read('Early among cases',pct(z.byThird/z.first),'259 / 444')+read('Rechallenged',pct(z.rechallenged/443),'315 / 443')+read('Recurred',pct(z.recurrent/z.rechallenged),'99 / 315');
  for(const [id,k,n,c] of [['genFirst','first','n',colors[0]],['genAgain','recurrent','rechallenged',colors[2]]]){
    $(id).innerHTML=z.byCopies.slice(0,3).map(g=>{
      const p=g[k]/g[n], [lo,hi]=Theory.wilson(g[k],g[n]);
      return '<div class="bar" title="95% Wilson interval '+pct(lo)+' – '+pct(hi)+'"><span>'+g.copies+' ε4</span><div><i style="width:'+pct(2*p)+';background:'+c+'"></i><em style="left:'+pct(2*lo)+';width:'+pct(2*(hi-lo))+'"></em></div><b>'+g[k]+'/'+g[n]+' · '+pct(p)+'</b></div>';
    }).join('')+'<span class="small">Scale 0–50% &nbsp;·&nbsp; whiskers show 95% intervals</span>';
  }
  $('mriTable').innerHTML='<table><thead><tr><th>Baseline MRI</th><th>0 copies</th><th>1 copy</th><th>2 copies</th></tr></thead><tbody>'+Object.values(z.byMRI).map(g=>'<tr><td>'+g.label+'</td>'+[0,1,2].map(i=>'<td>'+g.first[i]+'/'+g.n[i]+'</td>').join('')+'</tr>').join('')+'</tbody></table>';
  let early=10*(1-.8**(3/19));
  for(const g of Object.values(z.byMRI))for(let i=0;i<3;i++)early+=g.n[i]*(1-(1-g.first[i]/g.n[i])**(3/19));
  $('benchmark').textContent='Model check · If those measured groups explained all susceptibility differences and each of 19 intervals exerted equal challenge, about '+early.toFixed(0)+' of 444 cases would appear by interval three. The observed count is 259. Uneven exposure, MRI timing, unmeasured frailty and biological changes could each contribute.';
  $('arms').innerHTML='<table><thead><tr><th>Arm</th><th>N</th><th>24 wk</th><th>52 wk</th><th>76 wk</th></tr></thead><tbody>'+DATA.alz6.arms.map(a=>'<tr><td>'+a.arm+'</td><td>'+a.n+'</td>'+a.events.map(k=>'<td>'+k+'</td>').join('')+'</tr>').join('')+'</tbody></table>';
}
for(const b of all('[data-page],[data-go]'))b.onclick=()=>changePage(b.dataset.page||b.dataset.go);
for(const b of all('[data-view]'))b.onclick=()=>{view=b.dataset.view;activate('data-view','view',view);refreshLocal();};
for(const b of all('[data-time]'))b.onclick=()=>{
  stopRun();
  current=({peak:maxAt(rows,0,52),restart:start,again:maxAt(rows,start,start+24)})[b.dataset.time]??Number(b.dataset.time);
  refreshLocal();
};
$('orient').onclick=()=>vessel.reset();
$('play').onclick=()=>{playing=!playing;refreshLocal();};
$('timelinePlay').onclick=run;
$('week').oninput=()=>{stopRun();current=val('week');refreshLocal();};
$('gap2').oninput=()=>{$('paired').checked=false;$('gap').value=val('gap2');cohort();};
for(const el of all('select,input[type="range"]')){
  if(['week','gap2','depth'].includes(el.id))continue;
  el.oninput=()=>{
    stopRun();
    if(page==='local'||el.id.startsWith('second_'))$('paired').checked=false;
    if(el.id.startsWith('second_'))$(el.id.slice(7)).value=el.value;
    else if($('second_'+el.id))$('second_'+el.id).value=el.value;
    page==='cohort'?cohort():recompute();
  };
}
$('paired').onchange=()=>{
  stopRun();
  if($('paired').checked){
    for(const input of all('#local input[type=range],#sharedSliders input'))input.value=input.defaultValue;
    $('repair').selectedIndex=0;$('profile').selectedIndex=0;current=11;
  }
  recompute();
};
$('reset').onclick=()=>{
  $('paired').checked=false;
  stopRun();for(const el of all('input'))el.value=el.defaultValue;
  for(const el of all('select'))el.selectedIndex=0;
  for(const el of all('details'))el.open=false;
  view='cutaway';playing=!reduced;current=7;activate('data-view','view',view);
  vessel.reset();changePage(page==='human'?'local':page);
};
for(const id of ['fluid','wave']){
  $(id).onclick=e=>{
    const rect=$(id).getBoundingClientRect(), fraction=clamp((e.clientX-rect.left-51)/(rect.width-67),0,1);
    if(id==='fluid'){stopRun();current=Math.round(fraction*(rows.length-1));refreshLocal();}
    else{$('paired').checked=false;$('gap').value=Math.round(fraction*40)/4;cohort();}
  };
}
$('localExport').onclick=()=>download('synthetic_arteriole',rows.map((d,i)=>({
  week:d.week,phase:d.phase,phaseWeek:d.phaseWeek,wallIndex:d.caa,plaqueCL:d.cl,pressure:val('pressure'),drainage:val('drainage'),
  pairedPeakExperiment:$('paired').checked,pattern:$('profile').value,repair:$('repair').value,gapYears:val('gap'),...shared(),
  protection:d.protection,stress:d.damage,speed_mm_s:d.speed,shear_Pa:d.shear,flux_um_week:d.flux,
  fluid_pct:d.edema,other_protection_fluid_pct:other[i].edema,
  ...Object.fromEntries(other[i].profile.map((v,j)=>['other_fluid_pct_at_'+d.radii[j]+'um',v])),
  ...Object.fromEntries(d.profile.map((v,j)=>['fluid_pct_at_'+d.radii[j]+'um',v]))
})));
$('waveExport').onclick=()=>download('synthetic_rechallenge',series.map(d=>({...d,...shared(),copies:$('copies').value,marker:$('marker').value,history:$('history').value,
  bridge:$('bridge').value,k:val('fraction'),earlyShare:val('clock')===.16?3/19:val('clock'),tilt:val('tilt'),scar:val('scar')})));
let resize;
window.addEventListener('resize',()=>{clearTimeout(resize);resize=setTimeout(()=>{if(page==='local')refreshLocal();if(page==='cohort')cohort();},90);});
recompute();
