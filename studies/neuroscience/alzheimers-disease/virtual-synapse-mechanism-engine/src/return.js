// An independent return experiment. The same compiled equations drive all
// readouts. Reuse the pre-restart state only when the protocol is unchanged.
const returnCache={start:null,case:null,matched:true,queued:0}
function returnStart(){
  if(returnCache.start)return returnCache.start
  const p=copyVec([...VECTORS.p,.78,1,.66,1,1,1,1]),m=copyVec(VECTORS.m)
  const u=copyVec(VECTORS.u),ref=copyVec(VECTORS.s)
  advance_slice(ref,m,u,p,TABLE,1,.1,2400)
  ref[S_time]=0
  let s=ref.slice(),bath=copyVec([1,5/20,0,0,0,0])
  for(let [days,on] of [[28,1],[90,0]]){
    const steps=Math.round(24*days/.0125)
    bath_block(s,m,u,p,TABLE,1,.0125,bath,5,on,7,2,19,steps)
  }
  return returnCache.start={s,p,m,ref,bath,healthyQ:electricalProbe(ref,m,p,false,.00125).ampa3}
}
function returnCase(earlyMinute,lateDay){
  const old=returnCache.case
  if(old&&old.earlyMinute===earlyMinute&&old.lateDay===lateDay)return old
  let pre=returnStart()
  let s=pre.s.slice(),bath=pre.bath.slice(),u=copyVec(VECTORS.u),{p,m,ref}=pre
  function go(h,dt){
    const n=Math.max(1,Math.ceil(h/dt-1e-10))
    bath_block(s,m,u,p,TABLE,1,h/n,bath,5,1,7,2,19,n)
  }
  function load(y){
    return {o:y[S_occ],g:y[S_viability]/ref[S_viability],direct:y[S_direct]}
  }
  function read(y){
    return {...load(y),q:electricalProbe(y,m,p,false,.00125).ampa3/pre.healthyQ}
  }
  go(earlyMinute/60,.00025)
  const first=read(s)
  go(lateDay*24-earlyMinute/60,.0125)
  const begin=load(s)
  u[C_abeta]=5
  const at=t=>{
    const z=s.slice()
    if(t>0){
      const h=t/3600,ticks=Math.max(1,Math.ceil(h/.00025-1e-10))
      advance_slice(z,m,u,p,TABLE,1,h/ticks,ticks)
    }
    return z
  }
  const theta=5/(5+p[P_kd])
  const match=begin.o<first.o&&first.o<theta?3600*Math.log((theta-begin.o)/(theta-first.o))/(24*(1+5/p[P_kd])):null
  const path=Array.from({length:73},(_,j)=>load(at(j*5)))
  return returnCache.case={earlyMinute,lateDay,begin,first,path,match,late:t=>read(at(t))}
}
function returnReadings(early,late,seconds){
  const d=returnCase(early,late)
  const exact=seconds==null&&d.match!=null&&d.match<=360
  const t=exact?d.match:(seconds==null?360:seconds)
  return {first:d.first,second:d.late(t),match:d.match,t,exact,begin:d.begin,path:d.path}
}
function chartReturn(q){
  const mobile=$('returnChart').clientWidth<525
  const w=mobile?360:680,h=mobile?220:254
  const left=mobile?49:64,top=21,x2=w-14,y2=h-46
  const ymin=Math.floor(Math.min(q.first.g,...q.path.map(v=>v.g))*20-0.4)/20
  const ymax=Math.ceil(Math.max(q.first.g,...q.path.map(v=>v.g))*20+.25)/20
  const X=o=>left+(x2-left)*o/.12,Y=g=>top+(y2-top)*(ymax-g)/(ymax-ymin)
  const svg=$('returnChart')
  svg.setAttribute('viewBox','0 0 '+w+' '+h)
  const text=(x,y,msg,align='middle',c='#b3c6d6')=>'<text x="'+x+'" y="'+y+'" font-size="'+(mobile?11.8:13)+'" text-anchor="'+align+'" fill="'+c+'">'+msg+'</text>'
  const line=(x,y,a,b,c='#2c4052',sw=1,dash='')=>'<path d="M'+x+' '+y+' L'+a+' '+b+'" stroke="'+c+'" stroke-width="'+sw+'" stroke-dasharray="'+dash+'"/>'
  let s=''
  for(let k=0;k<5;k++){
    const v=ymin+(ymax-ymin)*k/4
    s+=line(left,Y(v),x2,Y(v))+text(left-7,Y(v)+4,(100*v).toFixed(Number.isInteger(Math.round(v*10000)/100)?0:1)+'%','end')
  }
  for(const a of [0,.03,.06,.09,.12])s+=text(X(a),y2+18,Math.round(a*100)+'%')
  s+=text(left,13,'Gain','start')+text((left+x2)/2,h-5,'Occupied sites')
  s+='<path d="'+q.path.map((v,i)=>(i?'L':'M')+X(v.o)+' '+Y(v.g)).join(' ')+'" stroke="#73e1d0" stroke-width="3" fill="none"/>'
  s+=line(X(q.first.o),Y(q.first.g),X(q.second.o),Y(q.second.g),'#c5d1db',1.6,'4 4')
  for(let [v,c] of [[q.first,'#ffab87'],[q.second,'#73e1d0']]){
    const er=+$('returnError').value/100
    const l=Y(Math.min(ymax,v.g+er)),r=Y(Math.max(ymin,v.g-er))
    s+=line(X(v.o),l,X(v.o),r,c,1.3)+line(X(v.o)-4,l,X(v.o)+4,l,c)+line(X(v.o)-4,r,X(v.o)+4,r,c)
    if(!q.exact)s+=line(X(Math.max(0,v.o-er)),Y(v.g),X(Math.min(.12,v.o+er)),Y(v.g),c,1.3)
    s+='<circle cx="'+X(v.o)+'" cy="'+Y(v.g)+'" r="6" fill="'+c+'" stroke="#081019" stroke-width="2"/>'
  }
  svg.innerHTML=s
}
let currentReturn=null
function drawReturn(){
  const m=+$('earlyMinute').value,d=+$('lateDay').value
  const q=returnReadings(m,d,returnCache.matched?null:+$('repeatSec').value)
  currentReturn=q
  const error=+$('returnError').value/100
  if(returnCache.matched)$('repeatSec').value=q.t
  $('matchBinding').setAttribute('aria-pressed',String(q.exact))
  $('repeatSix').setAttribute('aria-pressed',String(!q.exact&&m===120&&d===14&&q.t===360))
  textAt('earlyTxt',m+' min');textAt('lateTxt',d+' d')
  textAt('pulseTxt',nice(q.t,1)+' s');textAt('errorTxt','±'+nice(error*100,2)+' pp')
  for(let k of ['o','g','q']){
    const a=q.first[k],b=q.second[k]
    textAt(k+'A',nice(100*a,2)+'%')
    textAt(k+'B',nice(100*b,2)+'%')
    textAt(k+'Delta',(b-a>1e-8?'+':'')+(Math.abs(b-a)<1.e-8?'0.00':nice((b-a)*100,2))+' pp')
  }
  const gain=q.second.g-q.first.g,occ=q.second.o-q.first.o
  let msg
  if(q.exact){
    msg=gain>2*error?'At identical simulated binding, gain increased beyond the chosen gain error. The same instantaneous response plus permanent loss cannot explain this.':'At this error level the gain difference cannot establish recovery.'
    msg+=' This comparison treats binding as exactly known in the simulator.'
  }else if(occ>2*error&&gain>2*error){
    msg='Binding and gain both rose beyond the error bands. A direct effect that only weakens the response, combined with permanent loss, cannot do that.'
  }else{
    msg=(returnCache.matched?'The second exposure does not reach that binding level in six minutes. ':'')+'These readings and error bounds do not rule out an immediate effect plus permanent loss.'
  }
  textAt('returnVerdict',msg)
  chartReturn(q)
}
function requestReturn(){
  clearTimeout(returnCache.queued)
  returnCache.queued=setTimeout(drawReturn,60)
}
$('earlyMinute').oninput=$('lateDay').oninput=()=>{returnCache.matched=true;requestReturn()}
$('repeatSec').oninput=()=>{returnCache.matched=false;requestReturn()}
$('returnError').oninput=requestReturn
$('matchBinding').onclick=()=>{returnCache.matched=true;drawReturn()}
$('repeatSix').onclick=()=>{
  returnCache.matched=false;$('earlyMinute').value=120;$('lateDay').value=14;$('repeatSec').value=360;drawReturn()
}
$('returnReset').onclick=()=>{
  returnCache.matched=true;$('earlyMinute').value=10;$('lateDay').value=14;$('returnError').value=1;drawReturn()
}
$('returnTest').ontoggle=()=>{
  if($('returnTest').open){playingNow(false);requestReturn()}
}
$('testReturn').onclick=()=>{
  $('returnTest').open=true
  $('returnTest').scrollIntoView({block:'center'})
}
window.addEventListener('resize',()=>{if(currentReturn&&$('returnTest').open)chartReturn(currentReturn)})
sliceLab.returnReadings=returnReadings
