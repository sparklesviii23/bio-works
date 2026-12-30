/* [SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN] */
(() => {
'use strict';
const $=id=>document.getElementById(id);
const txt=(id,text)=>{$(id).textContent=text};
const attr=(id,props)=>Object.entries(props).forEach(([name,value])=>$(id).setAttribute(name,value));
const unit=x=>Math.max(0,Math.min(x,1));
const pct=x=>(x*100).toFixed(1)+'%';
const fmt=(x,n=3)=>Number.isFinite(x)?x.toFixed(n):'—';
const provenance='[SYNTHETIC SINGLE-SYNAPSE ENVIRONMENT — OPTIMAL DESIGN]';
const teal='#006d65', coral='#bd5132', ink='#1a3741', grey='#51656a', violet='#77539c', blue='#366fb1';
const names=['','Healthy rescue','Hyperactive survival','Structural ghost'];
const markers=[
 ['E','Evoked signal'],['H','Spontaneous noise'],['survival','Survival probability'],
 ['A','Amyloid stress'],['tau','Tau burden'],['ATP','Energy reserve'],['C','Local calcium'],
 ['PS','Outer PS fraction'],['out','Scrambling rate / h'],['inn','Return rate / h'],
 ['X','Circuit excitation'],['I','Circuit inhibition'],
 ['calcium','Measured calcium'],['evoked','Measured evoked'],['spont','Measured noise'],
 ['probe','PS probe'],['ref','Reference lag'],['corrected','Probe minus reference']
];
let seed=123, rows=[],options, idx=28, playing=false, time=0, lastFrame=0, clockBase=0, idxBase=0;
function getOptions(){
 return {
  a:+$('a').value/100, c:+$('c').value/100, s:+$('s').value/100,
  b:+$('b').checked, amyloid:$('amyloid').checked, slow:$('slow').checked,
  noisy:$('noisy').checked, fate:+$('fate').value, start:+$('start').value, seed
 };
}
function svg(w,h,title,contents){
 return `<svg role="img" aria-label="${title}" viewBox="0 0 ${w} ${h}" font-family="system-ui,sans-serif" font-size="12" fill="${grey}"><title>${title} · ${provenance}</title>${contents}</svg>`;
}
const circle=(x,y,r,fill,other='')=>`<circle cx="${x}" cy="${y}" r="${r}" fill="${fill}" ${other}/>`;
const text=(x,y,value,anchor='middle',more='')=>`<text x="${x}" y="${y}" text-anchor="${anchor}" ${more}>${value}</text>`;
const line=(x,y,x2,y2,stroke='#dbe4e1',other='')=>`<path d="M${x} ${y}L${x2} ${y2}" stroke="${stroke}" ${other}/>`;
const path=(d,stroke,w=2,other='')=>`<path d="${d}" stroke="${stroke}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round" fill="none" ${other}/>`;

function checks(start){return start===5?[40,48]:[48,56]}
function map(){
 const w=Math.min(490,Math.max(274,$('phase').clientWidth-20)),h=Math.max(260,Math.round(w*.73));
 const l=48,r=w-16,b=h-49,t=19;
 const max=Math.max(1.2,Math.ceil(Math.max(...rows.map(p=>p.H))*2.5)/2.5);
 const x=v=>l+v*(r-l),y=v=>b-v/max*(b-t);
 let s=`<rect x="${l}" y="${t}" width="${r-l}" height="${b-t}" fill="#f3f6f5" rx="4"/>`;
 s+=`<rect x="${l}" y="${t}" width="${r-l}" height="${y(.54)-t}" fill="#fbede6"/>`;
 s+=`<rect x="${x(.53)}" y="${y(.32)}" width="${r-x(.53)}" height="${b-y(.32)}" fill="#d2eee2"/>`;
 for(let j=0;j<=4;j++){
  const u=j/4;
  s+=line(x(u),t,x(u),b)+line(l,y(max*u),r,y(max*u));
  s+=text(l-8,y(max*u)+4,fmt(max*u,1),'end')+text(x(u),b+17,+fmt(u,2));
 }
 s+=text((l+r)/2,b+39,'Evoked response E →','middle','font-weight="550"');
 s+=text(0,0,'Spontaneous noise H →','middle',`transform="translate(13 ${(t+b)/2}) rotate(-90)" font-weight="550"`);
 s+=text(r-10,t+18,'High noise','end',`fill="${coral}" font-weight="600"`);
 s+=text(x(.765),y(.32)+15,'Quiet + strong','middle',`fill="${teal}" font-size="11" font-weight="600"`);
 const coords=p=>x(p.E)+','+y(p.H);
 s+=path('M'+rows.slice(idx).map(coords).join('L'),grey,1.7,'stroke-dasharray="4 5" opacity=".8"');
 s+=path('M'+rows.slice(0,idx+1).map(coords).join('L'),teal,2.7);
 for(const hour of [-4,options.start,24,32,...checks(options.start),72]){
  const p=rows[hour+4];
  s+=`<g><title>${hour} h · E ${fmt(p.E)} · H ${fmt(p.H)}</title>${circle(x(p.E),y(p.H),3,hour+4<=idx?teal:grey,'stroke="#fff" stroke-width="1"')}</g>`;
 }
 const current=rows[idx];
 s+=circle(x(current.E),y(current.H),10,'#da7131','opacity=".23"');
 s+=circle(x(current.E),y(current.H),5.4,'#da6731','stroke="#fff" stroke-width="1.8"');
 $('phase').innerHTML=svg(w,h,`Trajectory at ${current.t} h. Future hours dashed. Colored regions are visual guides.`,s);
}

function series(id,data,keys,title,live=false){
 const el=$(id), w=Math.max(255,el.clientWidth),h=Math.min(260,Math.max(210,w*.42));
 const l=46,r=w-12,t=22,b=h-35,x=v=>l+(v+4)/76*(r-l);
 const values=data.flatMap(p=>keys.map(([k])=>p[k])).filter(Number.isFinite);
 const step=Math.max(.025,Math.ceil(Math.max(.1,...values)*10)/40);
 const lowStep=Math.floor(Math.min(0,...values)/step), low=lowStep*step;
 const y=v=>b-(v-low)/(4*step-low)*(b-t);
 let s='';
 if(live){
  s+=`<rect x="${x(options.start)}" y="${t}" width="${x(32)-x(options.start)}" height="${b-t}" fill="#eaf3f1"/>`;
  s+=text(x((options.start+32)/2),14,options.start+'–32 h','middle','font-size="11"');
 }
 for(let j=lowStep;j<=4;j++){
  const v=step*j;
  s+=line(l,y(v),r,y(v),j===0?'#99abae':'#dbe4e1');
  s+=text(l-7,y(v)+4,+fmt(v,3),'end',`font-size="${w<350?10:12}"`);
 }
 const start=live?options.start:8;
 const ticks=live&&w<390?[-4,start,24,32,...checks(start),72]:w<390?[-4,8,24,32,48,72]:[-4,start,16,24,32,40,48,56,64,72];
 for(const v of ticks){
  s+=text(x(v),b+20,v+'h','middle','font-size="11"');
 }
 if(live)s+=line(x(rows[idx].t),t,x(rows[idx].t),b,ink,'stroke-width="1.2" stroke-dasharray="2 2"');
 for(const [key,name,color,dash] of keys){
  let d='',prev=false,dots='';
  for(const p of data){
   if(!Number.isFinite(p[key])){prev=false;continue}
   d+=(prev?'L':'M')+x(p.t)+' '+y(p[key]);prev=true;
   if(!live||p.t===rows[idx].t) dots+=`<g><title>${name} · ${p.t} h · ${fmt(p[key])}</title>${circle(x(p.t),y(p[key]),live?3.5:2.6,color,'stroke="#fff" stroke-width="1"')}</g>`;
  }
  s+=path(d,color,dash?1.8:2.3,dash?'stroke-dasharray="5 4"':'')+dots;
 }
 if(!live&&data.some(p=>!p.visible)){
  const lost=data.find(p=>!p.visible);
  s+=text(r,14,'First missing at '+lost.t+' h','end','font-size="11"');
 }
 const legend=keys.map(([key,name,color,dash])=>`<span><i style="border-top-color:${color};border-top-style:${dash?'dashed':'solid'}"></i>${name}${live?' '+fmt(rows[idx][key]):''}</span>`).join('');
 el.innerHTML=svg(w,h,title,s)+`<div class="legend">${legend}</div>`;
 if(live)el.firstElementChild.onclick=e=>{
  const box=e.currentTarget.getBoundingClientRect();
  const fraction=unit(((e.clientX-box.left)*w/box.width-l)/(r-l));
  jump(Math.round(76*fraction)-4);
 };
}
function plots(){
 map();
 series('circuit',rows,[['X',options.start+' h start',teal],['alternate',(13-options.start)+' h start',violet,1],['limit','Limit',coral,1]],'Circuit excitation for both intervention schedules',true);
 series('electric',rows,[['E','True E',teal],['H','True H',coral],['evoked','Observed E',blue,1],['spont','Observed H',violet,1]],'Electrical activity over time',true);
 series('lipid',rows,[['PS','True PS',teal],['probe','Probe',violet],['ref','Reference',coral,1],['corrected','Difference',blue,1]],'Surface PS and probe lag over time',true);
}
function drawCell(){
 const p=rows[idx];
 const hazard=idx===0?0:1-p.survival/rows[idx-1].survival;
 attr('branch',{transform:`translate(${59-48*unit(hazard/.032)} 0)`});
 attr('amyloidPatches',{opacity:unit(p.A*1.6)});
 attr('charge',{width:21*unit(p.ATP)});
 txt('atpText','ATP '+pct(p.ATP));
 txt('flag','Surface PS '+pct(p.PS)+(p.PS>=.10?' · tagged':''));
 let lipids='',rings='';
 const membrane=$('membrane');
 for(let i=0;i<42;i++){
  const u=(i*17)%42, d=192+u*12.3;
  const q=membrane.getPointAtLength(d), q2=membrane.getPointAtLength(d+.4);
  const a=Math.atan2(q2.y-q.y,q2.x-q.x), nx=Math.sin(a),ny=-Math.cos(a);
  const count=140*p.PS;
  if(i<count){
   lipids+=line(q.x,q.y,q.x+nx*7,q.y+ny*7,'#ffc572','stroke-width="1.7"');
   lipids+=circle(q.x+nx*7,q.y+ny*7,3,'#ffcb83');
  }
  if(i<Math.round(98*p.probe))rings+=circle(q.x+nx*14,q.y+ny*14,3.8,'none');
 }
 $('psMolecules').innerHTML=lipids;
 $('probeDots').innerHTML=rings;
 motion();
}
function glyph(id,activity,pulses,phase){
 let d='M0 17';
 for(let i=1;i<=124;i++){
  let v=0;
  for(const beat of pulses){
   const distance=(i+124+phase-beat)%124;
   v+=Math.exp(-distance/(id==='pulse'?5:2.5))-.31*Math.exp(-((distance-6)**2)/9);
  }
  d+=`L${i} ${17-15*unit(activity)*v}`;
 }
 $(id).innerHTML=path(d,'currentColor',1.7);
}
function motion(){
 const p=rows[idx], sec=time/1000;
 const out=(sec*(.32+8*p.out)+.4)%1,inn=(sec*(.35+4*p.inn)+.65)%1;
 attr('outLipid',{cx:117-39*out,cy:175-7*out,opacity:unit(19*p.out)});
 attr('inLipid',{cx:325-36*inn,cy:205+20*inn,opacity:unit(9*p.inn)});
 let release='',noise='';
 for(let i=0;i<7;i++){
  const f=(sec*.88+i*.045)%1;
  release+=circle(168+(i*29)%87,80+77*f,2.4,'#bdf9ff',`opacity="${f<.45?.94:unit(1.7*p.E)}"`);
 }
 for(let i=0;i<Math.round(unit(p.H)*25);i++){
  const f=(sec*(.78+.1*(i%4))+.83*i)%1;
  noise+=circle(139+(i*43)%157,147+(i*13)%82,1+3*f,'#ff967d',`opacity="${1-f}"`);
 }
 $('releaseParticles').innerHTML=release;$('spikeParticles').innerHTML=noise;
 const phase=Math.floor(sec*47)%124;
 glyph('pulse',p.E,[38,95],phase);
 glyph('noise',.5+.45*p.H,[43,84,20,110,37,62,69,106,14,92].slice(0,Math.round(7.7*p.H)),phase);
}
function gates(){
 const z=stability(options.a,options.c,options.s);
 const ps=z.k/(2*z.k+z.f);
 const values=[
  [z.G>0,'Repair margin',z.G,'above 0'],
  [.8*z.k<.1*z.f,'Steady surface PS',ps,'below 0.10'],
  [z.H<.60,'Circuit noise',z.H,'below 0.60']
 ];
 $('gates').innerHTML=values.map(([pass,name,value,requirement])=>
  `<div class="${pass?'pass':'fail'}"><b>${name} · ${fmt(value,4)}</b><span>${pass?'Pass':'Fail'} · must be ${requirement}</span></div>`
 ).join('');
 const feasible=Array.from({length:101},(_,j)=>j).filter(j=>stability(options.a,options.c,j/100).fraction>0);
 txt('spanNote',feasible.length
  ?'At these clearance and calming settings, ANO3 knockdown from '+feasible[0]+'% to '+feasible.at(-1)+'% passes on the whole-percent slider.'
  :'No whole-percent ANO3 setting passes with the current clearance and calming.');
 txt('verdict',(z.fraction>0?'Inside the model window. ':'Outside the model window. ')+
  'With uniformly distributed vulnerability, '+pct(z.fraction)+' meet all three conditions. Values shown are rounded.');
}
function draw(){
 const p=rows[idx];
 $('clock').value=p.t;txt('hour',p.t+' h');
 txt('stage',p.t<0?'Baseline':p.t<options.start?(options.amyloid?'Exposure':'No insult'):p.t<32?'Controls on':'After washout');
 for(const el of document.querySelectorAll('[data-hour]'))el.setAttribute('aria-current',+el.dataset.hour===p.t);
 txt('eNum',fmt(p.E,2));txt('hNum',fmt(p.H,2));txt('survive',pct(p.survival));
 $('variables').innerHTML=markers.map(([key,label])=>`<div><span>${label}</span><b>${fmt(p[key],5)}</b></div>`).join('');
 plots();drawCell();
}
function timing(){
 const [first,second]=checks(options.start);
 for(const [id,h] of [['intervene',options.start],['post1',first],['post2',second]]){
  const button=$(id);
  button.dataset.hour=h;
  button.firstChild.nodeValue=h+' h ';
 }
 const cards=[];
 for(const start of [8,5]){
  const current=start===options.start;
  const key=current?'X':'alternate';
  const peak=rows.reduce((best,p)=>p[key]>best[key]?p:best);
  const x=peak[key], pass=x<.6;
  if(current){
   txt('peak','Peak X '+fmt(x,4)+' at '+peak.t+' h · '+(pass?'Below':'At or above')+' 0.60');
   $('peak').className=pass?'pass':'fail';
  }
  const [a,b]=checks(start);
  const box=document.createElement('div');
  box.setAttribute('aria-current',current);
  box.innerHTML='<b>'+start+' h start · '+(current?'Selected':'Alternative')+'</b>'+
   '<span>Washout at 32 h · Check at '+a+' and '+b+' h</span>'+
   '<span>Peak X '+fmt(x,4)+' at '+peak.t+' h · '+(pass?'Below limit':'Limit reached')+'</span>';
  if(!current){
   const choose=document.createElement('button');
   choose.textContent='Select '+start+' h start';
   choose.onclick=()=>{$('start').value=start;refresh()};
   box.append(choose);
  }
  cards.push(box);
 }
 $('timingResults').replaceChildren(...cards);
}
function refresh(){
 options=getOptions();
 for(const k of ['a','c','s'])txt(k+'Num',$(k).value+'%');
 let note='';
 if(options.slow)note+='A sticky probe can hide PS and glow after washout. ';
 if(options.noisy)note+='Bursts can inflate the measured response.';
 txt('trapNote',note||'Use the switches to test probe lag and bursts during evoked measurements.');
 const other=simulate({...options,start:13-options.start});
 rows=simulate(options).map((p,j)=>({...p,corrected:p.probe-p.ref,alternate:other[j].X,limit:.60}));
 timing();gates();draw();
}
function stop(){
 playing=false;txt('play','▶ Play');attr('play',{'aria-label':'Play timeline'});
}
function jump(t){
 stop();idx=t+4;time=idx*240;draw();
}
function animate(now){
 if(!playing)return;
 const elapsed=now-clockBase;
 const frame=Math.min(76,idxBase+Math.floor(elapsed/240));
 time=idxBase*240+elapsed;
 if(frame!==idx){idx=frame;draw()}
 else if(now-lastFrame>=32){lastFrame=now;motion()}
 if(idx===76){stop();return}
 requestAnimationFrame(animate);
}
$('play').onclick=()=>{
 if(playing){stop();return}
 if(idx===76)jump(-4);
 playing=true;clockBase=performance.now();idxBase=idx;
 txt('play','Ⅱ Pause');attr('play',{'aria-label':'Pause timeline'});
 requestAnimationFrame(animate);
};
$('start').oninput=refresh;
$('clock').oninput=e=>jump(+e.target.value);
document.querySelectorAll('[data-hour]').forEach(el=>{el.onclick=()=>jump(+el.dataset.hour)});
document.querySelectorAll('.controls input,.controls select').forEach(el=>{el.oninput=refresh});
$('reroll').onclick=()=>{seed=(seed+1)>>>0;refresh()};
$('reset').onclick=()=>{
 for(const id of ['a','c','s'])$(id).value=$(id).defaultValue;
 for(const id of ['amyloid','b','slow','noisy'])$(id).checked=$(id).defaultChecked;
 $('fate').value='1';$('start').value='8';seed=123;idx=28;time=0;stop();refresh();
};
function showRecord(){
 const r=RECORDS[+$('record').value];
 series('eRecord',r.rows,[['evoked','Evoked',teal],['spont','Noise',coral]],'Individual electrical recordings');
 series('pRecord',r.rows,[['calcium','Calcium',blue],['probe','PS probe',violet],['ref','Reference',coral,1]],'Individual optical recordings');
 $('visits').innerHTML=r.rows.map(p=>`<tr><td>${p.t}</td><td>${p.visible?'Yes':'No'}</td>${['evoked','spont','calcium','probe','ref'].map(k=>`<td>${fmt(p[k])}</td>`).join('')}</tr>`).join('');
}
function chooseRecord(){
 txt('truth','');txt('reveal','Reveal type');showRecord();
}
$('record').onchange=chooseRecord;
$('next').onclick=()=>{$('record').value=(+$('record').value+1)%RECORDS.length;chooseRecord()};
$('reveal').onclick=()=>{
 const r=RECORDS[+$('record').value], reveal=!$('truth').textContent;
 txt('truth',reveal?'Assigned type '+r.fate+' · '+names[r.fate]+' · '+(r.twin?'Faster inward return':'Reduced scrambling')+' · '+(r.slow?'Slow':'Fast')+' probe · '+(r.noisy?'High':'Low')+' contamination':'');txt('reveal',reveal?'Hide type':'Reveal type');
};
for(const [i,r] of RECORDS.entries())$('record').add(new Option('Spine '+r.id+' · Donor '+r.donor,i));
txt('recordNote',`Browse ${RECORDS.length} fixed examples balanced across assigned types and end-of-study visibility. These data are independent of the sliders. Noise can move a reading below zero. A missing reading leaves a gap. The revealed type describes what was assigned before any loss of contact.`);
window.addEventListener('resize',()=>{plots();showRecord()});
refresh();chooseRecord();
})();
